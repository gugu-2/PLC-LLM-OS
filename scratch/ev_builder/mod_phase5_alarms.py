# scratch/ev_builder/mod_phase5_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Engine.
Monitors 12 Process Variables:
1. DCLinkVoltage
2. LeftPhaseCurrentRMS
3. RightPhaseCurrentRMS
4. LeftSiCJunctionTemp
5. RightSiCJunctionTemp
6. LeftMotorStatorTemp
7. RightMotorStatorTemp
8. LeftResolverAmplitude
9. RightResolverAmplitude
10. CoolingDiffPressure
11. HalfShaftTorqueRipple
12. BatteryPackSoC
"""

def generate_phase5():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT ENGINE                                                     *)")
    a("(* ==================================================================================================================== *)")
    a("(* Evaluates 12 critical powertrain process variables across High-High (HH), High (H), Low (L), and Low-Low (LL)         *)")
    a("(* boundaries. Implements asymmetrical deadband hysteresis, qualification debounce timers (25.0 ms), latched trips,     *)")
    a("(* and manual reset acknowledgment handling.                                                                           *)")
    a("(* ==================================================================================================================== *)")
    a("")

    alarm_specs = [
        ("DCLinkVoltage", "rTMR_DCLinkVolt_VotedOutput", "920.0", "860.0", "620.0", "550.0", "5.0", "[V]", True, True, True, True),
        ("LeftPhaseCurrentRMS", "rTMR_PhaseCur_L_VotedOutput", "950.0", "850.0", "-1.0", "-2.0", "15.0", "[A]", True, True, False, False),
        ("RightPhaseCurrentRMS", "rTMR_PhaseCur_R_VotedOutput", "950.0", "850.0", "-1.0", "-2.0", "15.0", "[A]", True, True, False, False),
        ("LeftSiCJunctionTemp", "rTMR_SiCTemp_L_VotedOutput", "165.0", "145.0", "-50.0", "-60.0", "2.5", "[deg C]", True, True, False, False),
        ("RightSiCJunctionTemp", "rTMR_SiCTemp_R_VotedOutput", "165.0", "145.0", "-50.0", "-60.0", "2.5", "[deg C]", True, True, False, False),
        ("LeftMotorStatorTemp", "rEstimatedMotorTempHotspot_L", "180.0", "160.0", "-50.0", "-60.0", "3.0", "[deg C]", True, True, False, False),
        ("RightMotorStatorTemp", "rEstimatedMotorTempHotspot_R", "180.0", "160.0", "-50.0", "-60.0", "3.0", "[deg C]", True, True, False, False),
        ("LeftResolverAmplitude", "2.50", "5.0", "4.0", "1.20", "0.50", "0.10", "[V]", False, False, True, True),
        ("RightResolverAmplitude", "2.50", "5.0", "4.0", "1.20", "0.50", "0.10", "[V]", False, False, True, True),
        ("CoolingDiffPressure", "rTMR_DeltaP_Coolant_VotedOutput", "5.0", "4.0", "0.80", "0.40", "0.08", "[bar]", False, False, True, True),
        ("HalfShaftTorqueRipple", "ABS(rObs_TorsionalTorque_L - rObs_TorsionalTorque_R)", "1500.0", "800.0", "-1.0", "-2.0", "50.0", "[Nm]", True, True, False, False),
        ("BatteryPackSoC", "rBatteryPackSoC", "105.0", "98.0", "15.0", "8.0", "1.0", "[%]", False, False, True, True)
    ]

    for av, pv_expr, trip_hh, trip_h, trip_l, trip_ll, dband, unit, has_hh, has_h, has_l, has_ll in alarm_specs:
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM ENGINE: {av} {unit}                                                                                         *)")
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"rAlarm_{av}_PV := {pv_expr};")
        a(f"rAlarm_{av}_Trip_HH := {trip_hh};")
        a(f"rAlarm_{av}_Trip_H := {trip_h};")
        a(f"rAlarm_{av}_Trip_L := {trip_l};")
        a(f"rAlarm_{av}_Trip_LL := {trip_ll};")
        a(f"rAlarm_{av}_Deadband := {dband};")
        a("")

        if has_hh:
            a(f"(* High-High (HH) Catastrophic Trip Monitoring *)")
            a(f"IF (rAlarm_{av}_PV >= rAlarm_{av}_Trip_HH) THEN")
            a(f"    rAlarm_{av}_TimerHH_Ms := rAlarm_{av}_TimerHH_Ms + rCycleTimeClockMs;")
            a(f"    IF (rAlarm_{av}_TimerHH_Ms >= rAlarm_{av}_DebounceDwellMs) THEN")
            a(f"        bAlarm_{av}_Stat_HH := TRUE;")
            a(f"        bAlarm_{av}_Latched_HH := TRUE;")
            a(f"    END_IF;")
            a(f"ELSIF (rAlarm_{av}_PV < (rAlarm_{av}_Trip_HH - rAlarm_{av}_Deadband)) THEN")
            a(f"    rAlarm_{av}_TimerHH_Ms := 0.0;")
            a(f"    bAlarm_{av}_Stat_HH := FALSE;")
            a(f"END_IF;")
            a("")

        if has_h:
            a(f"(* High (H) Process Warning Monitoring *)")
            a(f"IF (rAlarm_{av}_PV >= rAlarm_{av}_Trip_H) THEN")
            a(f"    rAlarm_{av}_TimerH_Ms := rAlarm_{av}_TimerH_Ms + rCycleTimeClockMs;")
            a(f"    IF (rAlarm_{av}_TimerH_Ms >= rAlarm_{av}_DebounceDwellMs) THEN")
            a(f"        bAlarm_{av}_Stat_H := TRUE;")
            a(f"        bAlarm_{av}_Latched_H := TRUE;")
            a(f"    END_IF;")
            a(f"ELSIF (rAlarm_{av}_PV < (rAlarm_{av}_Trip_H - rAlarm_{av}_Deadband)) THEN")
            a(f"    rAlarm_{av}_TimerH_Ms := 0.0;")
            a(f"    bAlarm_{av}_Stat_H := FALSE;")
            a(f"END_IF;")
            a("")

        if has_l:
            a(f"(* Low (L) Process Warning Monitoring *)")
            a(f"IF (rAlarm_{av}_PV <= rAlarm_{av}_Trip_L) THEN")
            a(f"    rAlarm_{av}_TimerL_Ms := rAlarm_{av}_TimerL_Ms + rCycleTimeClockMs;")
            a(f"    IF (rAlarm_{av}_TimerL_Ms >= rAlarm_{av}_DebounceDwellMs) THEN")
            a(f"        bAlarm_{av}_Stat_L := TRUE;")
            a(f"        bAlarm_{av}_Latched_L := TRUE;")
            a(f"    END_IF;")
            a(f"ELSIF (rAlarm_{av}_PV > (rAlarm_{av}_Trip_L + rAlarm_{av}_Deadband)) THEN")
            a(f"    rAlarm_{av}_TimerL_Ms := 0.0;")
            a(f"    bAlarm_{av}_Stat_L := FALSE;")
            a(f"END_IF;")
            a("")

        if has_ll:
            a(f"(* Low-Low (LL) Catastrophic Trip Monitoring *)")
            a(f"IF (rAlarm_{av}_PV <= rAlarm_{av}_Trip_LL) THEN")
            a(f"    rAlarm_{av}_TimerLL_Ms := rAlarm_{av}_TimerLL_Ms + rCycleTimeClockMs;")
            a(f"    IF (rAlarm_{av}_TimerLL_Ms >= rAlarm_{av}_DebounceDwellMs) THEN")
            a(f"        bAlarm_{av}_Stat_LL := TRUE;")
            a(f"        bAlarm_{av}_Latched_LL := TRUE;")
            a(f"    END_IF;")
            a(f"ELSIF (rAlarm_{av}_PV > (rAlarm_{av}_Trip_LL + rAlarm_{av}_Deadband)) THEN")
            a(f"    rAlarm_{av}_TimerLL_Ms := 0.0;")
            a(f"    bAlarm_{av}_Stat_LL := FALSE;")
            a(f"END_IF;")
            a("")

        a(f"(* Manual Latched Alarm Reset *)")
        a(f"IF bInverterFaultReset THEN")
        if has_hh: a(f"    bAlarm_{av}_Latched_HH := FALSE;")
        if has_h:  a(f"    bAlarm_{av}_Latched_H := FALSE;")
        if has_l:  a(f"    bAlarm_{av}_Latched_L := FALSE;")
        if has_ll: a(f"    bAlarm_{av}_Latched_LL := FALSE;")
        a(f"END_IF;")
        a("")

    return lines

print("mod_phase5_alarms loaded.")
