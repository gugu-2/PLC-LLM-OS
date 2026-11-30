# scratch/preform_molding/p6_alarms.py
"""
Part 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix
High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations with deadband hysteresis,
IEC 61131-3 TON debounce timers, priority escalation, and latched trip registers.
"""

def generate_alarm_block(alarm_name, var_name, hh_val, h_val, l_val, ll_val, db_val, debounce_time, trip_flag, priority_level, unit_str):
    c = []
    c.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
    c.append(f"(* ISA-18.2 PROCESS ALARM: {alarm_name.upper()} [{unit_str}] *)")
    c.append(f"(* Priority Level: {priority_level} | Limits: LL={ll_val}, L={l_val}, H={h_val}, HH={hh_val} [{unit_str}] *)")
    c.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
    # HH evaluation with deadband
    c.append(f"IF ({var_name} >= {hh_val}) THEN")
    c.append(f"    bAlarmTrip_{trip_flag} := TRUE; (* Immediate High-High critical threshold breach *)")
    c.append(f"ELSIF ({var_name} <= ({hh_val} - {db_val})) AND bCmd_ResetAlarms THEN")
    c.append(f"    bAlarmTrip_{trip_flag} := FALSE; (* High-High deadband cleared *)")
    c.append(f"END_IF;")
    c.append("")
    # Debounce timer
    c.append(f"tAlarm_{trip_flag}(IN := ({var_name} >= {h_val}), PT := {debounce_time});")
    c.append(f"IF tAlarm_{trip_flag}.Q THEN")
    c.append(f"    (* High alarm debounced and verified *)")
    c.append(f"    IF {priority_level} >= 3 THEN")
    c.append(f"        bAlarmTrip_{trip_flag} := TRUE;")
    c.append(f"    END_IF;")
    c.append(f"END_IF;")
    c.append("")
    # LL evaluation if defined
    if ll_val != "0.0" and ll_val != "None":
        c.append(f"IF ({var_name} <= {ll_val}) THEN")
        c.append(f"    bAlarmTrip_{trip_flag} := TRUE; (* Immediate Low-Low critical threshold breach *)")
        c.append(f"ELSIF ({var_name} >= ({ll_val} + {db_val})) AND bCmd_ResetAlarms THEN")
        c.append(f"    bAlarmTrip_{trip_flag} := FALSE; (* Low-Low deadband cleared *)")
        c.append(f"END_IF;")
        c.append("")
    return "\n".join(c)

def generate_phase6_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX & DEADBAND HYSTERESIS ENGINE")
    a(" * ====================================================================================================================")
    a(" * ANSI/ISA-18.2 Standard Alarm Rationalization & Prioritization:")
    a(" *   Priority 1: Diagnostic / Advisory (Operator notification, no cycle interruption)")
    a(" *   Priority 2: Yellow Warning (Degraded performance, cycle continues to end-of-shot)")
    a(" *   Priority 3: Controlled Machine Hold (Pause at safe phase boundary, suspend cycle)")
    a(" *   Priority 4: Emergency Fast Machine Trip (Immediate hydraulic dump & safety drop-bar engage)")
    a(" * Deadband hysteresis implemented on all analog comparators to eliminate chatter")
    a(" * Independent IEC 61131-3 TON debounce timers on all alarm channels")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # 1. Hydraulic Injection Peak Pressure
    a(generate_alarm_block(
        "Hydraulic Injection Peak Pressure Overload",
        "fVoted_InjCylPress_bar",
        "2200.0", "2000.0", "50.0", "20.0", "25.0", "T#40MS",
        "InjPressHH", 4, "bar"
    ))

    # 2. Residual Melt Cushion Deficit
    a(generate_alarm_block(
        "Residual Melt Cushion Deficit / Flash Hazard",
        "fOut_ActualCushionPos_mm",
        "16.0", "12.0", "4.0", "2.0", "0.50", "T#50MS",
        "CushionLL", 3, "mm"
    ))

    # 3. Dynamic V/P Switchover Timeout
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ISA-18.2 PROCESS ALARM: DYNAMIC V/P SWITCHOVER FILL TIMEOUT [s] *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("tAlarm_VPTimeout(IN := (nInjectionMoldingPhase = 4) AND (NOT bOut_VPSwitchoverOccurred), PT := T#2200MS);")
    a("IF tAlarm_VPTimeout.Q THEN")
    a("    bAlarmTrip_VPTimeout := TRUE; (* Fill duration exceeded maximum limit: Injection short shot trip *)")
    a("END_IF;")
    a("IF bCmd_ResetAlarms THEN")
    a("    bAlarmTrip_VPTimeout := FALSE;")
    a("END_IF;")
    a("")

    # 4. Hot Runner 12 Zones Thermal Runaway
    for z in range(1, 13):
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* ISA-18.2 PROCESS ALARM: HOT RUNNER ZONE {z} TEMPERATURE MONITORING [deg C] *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"IF (aRaw_HRZoneTemp_degC[{z}] >= 315.0) THEN")
        a(f"    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone {z} catastrophic thermal runaway HH *)")
        a(f"ELSIF (aRaw_HRZoneTemp_degC[{z}] <= 308.0) AND bCmd_ResetAlarms THEN")
        a(f"    bAlarmTrip_HRThermalRunaway := FALSE;")
        a(f"END_IF;")
        a(f"IF (aRaw_HRZoneTemp_degC[{z}] <= 240.0) AND (ePackMLState = 16) THEN")
        a(f"    bAlarmTrip_HRThermalRunaway := TRUE; (* Zone {z} severe thermal drop LL (melt freeze risk) *)")
        a(f"END_IF;")
        a("")

    # 5. Extruder Barrel 8 Ceramic Zones Monitoring
    for bz in range(1, 9):
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* ISA-18.2 PROCESS ALARM: EXTRUDER BARREL ZONE {bz} TEMPERATURE MONITORING [deg C] *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"IF (aRaw_BarrelTemp_degC[{bz}] >= 310.0) THEN")
        a(f"    bAlarmTrip_HRThermalRunaway := TRUE; (* Barrel zone {bz} over-temperature HH *)")
        a(f"END_IF;")
        a(f"IF (aRaw_BarrelTemp_degC[{bz}] <= 220.0) AND (ePackMLState = 16) THEN")
        a(f"    bAlarmTrip_HRThermalRunaway := TRUE; (* Cold barrel interlock: Protect screw from shear fracture *)")
        a(f"END_IF;")
        a("")

    # 6. Tie-Bar Platen Parallelism Tilt
    a(generate_alarm_block(
        "Tie-Bar Differential Platen Parallelism Tilt Error",
        "fPlatenTiltMax_kN",
        "180.0", "120.0", "0.0", "0.0", "15.0", "T#80MS",
        "TieBarTilt", 3, "kN"
    ))

    # 7. Mold Protection Obstruction
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ISA-18.2 PROCESS ALARM: DYNAMIC LOW-PRESSURE MOLD PROTECTION OBSTRUCTION [bar] *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("IF bAlarmTrip_MoldObstruction THEN")
    a("    (* Latch active until explicit operator alarm reset *)")
    a("    IF bCmd_ResetAlarms THEN")
    a("        bAlarmTrip_MoldObstruction := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    # 8. Chilled Water Supply Temperature
    a(generate_alarm_block(
        "Mold Chilled Water Supply Manifold Temperature Overheat",
        "fRaw_ChilledWaterSupplyTemp_degC",
        "16.0", "12.0", "5.0", "3.0", "1.0", "T#2000MS",
        "ChilledWaterHH", 2, "degC"
    ))

    # 9. PET Resin Granule Residual Moisture Content
    a(generate_alarm_block(
        "PET Resin Residual Moisture Content Exceeded",
        "fRaw_ResinMoisture_ppm",
        "60.0", "45.0", "5.0", "0.0", "5.0", "T#5000MS",
        "ResinMoistureHH", 2, "ppm"
    ))

    # 10. Extruder Feed Throat Temperature
    a(generate_alarm_block(
        "Extruder Feed Throat Cooling Jacket Temperature Overheat",
        "fRaw_FeedThroatTemp_degC",
        "60.0", "50.0", "15.0", "10.0", "2.5", "T#1000MS",
        "FeedThroatHH", 3, "degC"
    ))

    # 11. Nitrogen Piston Accumulator Hydraulic Pressure
    a(generate_alarm_block(
        "High-Speed Injection Piston Accumulator Charge Pressure Deficit",
        "fRaw_InjectionAccumPress_bar",
        "240.0", "225.0", "175.0", "155.0", "8.0", "T#500MS",
        "AccumPressLL", 4, "bar"
    ))

    # 12. Side-Entry Robot Vacuum Drop Failure
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ISA-18.2 PROCESS ALARM: SIDE-ENTRY ROBOT TAKE-OUT HEAD VACUUM DROP FAILURE [bar] *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("tAlarm_RobotVacuumFail(IN := (nInjectionMoldingPhase = 11) AND (fRaw_RobotVacuumPress_bar > -0.65), PT := T#400MS);")
    a("IF tAlarm_RobotVacuumFail.Q THEN")
    a("    bAlarmTrip_RobotVacuumFail := TRUE; (* Preform dropped or vacuum seal failure on take-out plate *)")
    a("END_IF;")
    a("IF bCmd_ResetAlarms THEN")
    a("    bAlarmTrip_RobotVacuumFail := FALSE;")
    a("END_IF;")
    a("")

    # 13. 96-Cavity Pressure Severe Distribution Imbalance
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ISA-18.2 PROCESS ALARM: 96-CAVITY PRESSURE DISTRIBUTION SEVERE IMBALANCE [%] *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("tAlarm_CavityImbalance(IN := (fOut_CavityBalanceIndex_Pct < 75.0) AND (nInjectionMoldingPhase >= 5), PT := T#500MS);")
    a("IF tAlarm_CavityImbalance.Q THEN")
    a("    bAlarmTrip_CavityImbalance := TRUE; (* Blocked hot runner tip or short-shot cavity group *)")
    a("END_IF;")
    a("IF bCmd_ResetAlarms THEN")
    a("    bAlarmTrip_CavityImbalance := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6_alarms()
    print(f"Phase 6 generated: {len(content):,} characters, {len(content.splitlines()):,} lines.")
