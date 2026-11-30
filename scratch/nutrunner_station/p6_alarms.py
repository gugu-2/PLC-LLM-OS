"""
p6_alarms.py — Module 6: Phase 5 ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
"""

def generate_p6_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS,   *)")
    lines.append("(*          DEBOUNCE TIMERS, OPERATOR ACKNOWLEDGEMENT & PRIORITY ESCALATION     *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")

    station_pv_map = [
        ("ALM_ClampPress", "rTMR_ClampPress_Voted", "bar", "120.0"),
        ("ALM_SpindleTemp", "rTMR_SpindleTemp_Voted", "deg C", "250.0"),
        ("ALM_DCBusLoad", "rTMR_DCBusLoad_Voted", "%", "100.0"),
        ("ALM_DatumForce", "rTMR_DatumForce_Voted", "kN", "150.0"),
        ("ALM_CycleTime", "rActualCycleTime_ms", "ms", "100.0"),
        ("ALM_ObsResidual", "rObserverResidualNorm_Nm", "Nm", "80.0"),
        ("ALM_TwistImbal", "ABS(rMPC_SubframeTwistErr_Nm)", "Nm", "60.0"),
        ("ALM_TMR_Loss", "INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip))", "cnt", "40.0"),
    ]

    for aname, pv_expr, unit, deb_ms in station_pv_map:
        lines.append(f"(* --- ISA-18.2 Station Group: {aname} [{unit}] --- *)")
        lines.append(f"IF ({pv_expr} >= r{aname}_H_Lim) OR ({pv_expr} <= r{aname}_L_Lim) THEN")
        lines.append(f"    r{aname}_DebTmr_ms := r{aname}_DebTmr_ms + rScanTime_ms;")
        lines.append(f"ELSE")
        lines.append(f"    IF r{aname}_DebTmr_ms > rScanTime_ms THEN")
        lines.append(f"        r{aname}_DebTmr_ms := r{aname}_DebTmr_ms - rScanTime_ms;")
        lines.append(f"    ELSE")
        lines.append(f"        r{aname}_DebTmr_ms := 0.0;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [{unit}] *)")
        lines.append(f"IF (NOT b{aname}_HH_Act) AND ({pv_expr} >= r{aname}_HH_Lim) AND (r{aname}_DebTmr_ms >= {deb_ms}) THEN")
        lines.append(f"    b{aname}_HH_Act := TRUE;")
        lines.append(f"    b{aname}_Acked := FALSE;")
        lines.append(f"ELSIF b{aname}_HH_Act AND ({pv_expr} < (r{aname}_HH_Lim - r{aname}_Deadband)) THEN")
        lines.append(f"    b{aname}_HH_Act := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* High Advisory Alarm Evaluation with Deadband Hysteresis [{unit}] *)")
        lines.append(f"IF (NOT b{aname}_H_Act) AND ({pv_expr} >= r{aname}_H_Lim) AND (r{aname}_DebTmr_ms >= {deb_ms}) THEN")
        lines.append(f"    b{aname}_H_Act := TRUE;")
        lines.append(f"    b{aname}_Acked := FALSE;")
        lines.append(f"ELSIF b{aname}_H_Act AND ({pv_expr} < (r{aname}_H_Lim - r{aname}_Deadband)) THEN")
        lines.append(f"    b{aname}_H_Act := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Low Advisory Alarm Evaluation with Deadband Hysteresis [{unit}] *)")
        lines.append(f"IF (r{aname}_L_Lim > 0.0) THEN")
        lines.append(f"    IF (NOT b{aname}_L_Act) AND ({pv_expr} <= r{aname}_L_Lim) AND (r{aname}_DebTmr_ms >= {deb_ms}) THEN")
        lines.append(f"        b{aname}_L_Act := TRUE;")
        lines.append(f"        b{aname}_Acked := FALSE;")
        lines.append(f"    ELSIF b{aname}_L_Act AND ({pv_expr} > (r{aname}_L_Lim + r{aname}_Deadband)) THEN")
        lines.append(f"        b{aname}_L_Act := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    b{aname}_L_Act := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [{unit}] *)")
        lines.append(f"IF (r{aname}_LL_Lim > 0.0) THEN")
        lines.append(f"    IF (NOT b{aname}_LL_Act) AND ({pv_expr} <= r{aname}_LL_Lim) AND (r{aname}_DebTmr_ms >= {deb_ms}) THEN")
        lines.append(f"        b{aname}_LL_Act := TRUE;")
        lines.append(f"        b{aname}_Acked := FALSE;")
        lines.append(f"    ELSIF b{aname}_LL_Act AND ({pv_expr} > (r{aname}_LL_Lim + r{aname}_Deadband)) THEN")
        lines.append(f"        b{aname}_LL_Act := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    b{aname}_LL_Act := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* ISA-18.2 Operator Acknowledge & Priority Escalation *)")
        lines.append(f"IF bAckAllAlarms THEN b{aname}_Acked := TRUE; END_IF;")
        lines.append(f"IF b{aname}_HH_Act OR b{aname}_LL_Act THEN")
        lines.append(f"    i{aname}_Priority := 1; (* Priority 1: Critical Trip *)")
        lines.append(f"ELSIF b{aname}_H_Act OR b{aname}_L_Act THEN")
        lines.append(f"    i{aname}_Priority := 2; (* Priority 2: High Advisory *)")
        lines.append(f"ELSE")
        lines.append(f"    i{aname}_Priority := 0;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* --- Per-Spindle (1..8) ISA-18.2 Fastening & Drive Alarm Evaluations --- *)")
    for s in range(1, 9):
        lines.append(f"(* Spindle {s} Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)")
        lines.append(f"IF (rSp{s}_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp{s}_TightenStage = 5) AND (rSp{s}_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN")
        lines.append(f"    rALM_Sp{s}_TorqDeb_ms := rALM_Sp{s}_TorqDeb_ms + rScanTime_ms;")
        lines.append(f"ELSE")
        lines.append(f"    rALM_Sp{s}_TorqDeb_ms := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"IF rSp{s}_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN")
        lines.append(f"    bALM_Sp{s}_OverTorque_HH := TRUE;")
        lines.append(f"    bALM_Sp{s}_Acked := FALSE;")
        lines.append(f"ELSIF rSp{s}_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN")
        lines.append(f"    bALM_Sp{s}_OverTorque_HH := FALSE;")
        lines.append(f"END_IF;")
        lines.append(f"IF (iSp{s}_TightenStage = 5) AND (rALM_Sp{s}_TorqDeb_ms >= 50.0) AND (rSp{s}_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN")
        lines.append(f"    bALM_Sp{s}_UnderTorque_LL := TRUE;")
        lines.append(f"    bALM_Sp{s}_Acked := FALSE;")
        lines.append(f"ELSIF iSp{s}_TightenStage = 0 THEN")
        lines.append(f"    bALM_Sp{s}_UnderTorque_LL := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {s} Stator Winding Thermal Protection [deg C] *)")
        lines.append(f"IF rSp{s}_MotorTemp_degC >= 95.0 THEN")
        lines.append(f"    rALM_Sp{s}_TempDeb_ms := rALM_Sp{s}_TempDeb_ms + rScanTime_ms;")
        lines.append(f"ELSE")
        lines.append(f"    rALM_Sp{s}_TempDeb_ms := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"IF (rSp{s}_MotorTemp_degC >= 115.0) AND (rALM_Sp{s}_TempDeb_ms >= 200.0) THEN")
        lines.append(f"    bALM_Sp{s}_MotorOverTemp_HH := TRUE;")
        lines.append(f"    bALM_Sp{s}_Acked := FALSE;")
        lines.append(f"ELSIF rSp{s}_MotorTemp_degC < 105.0 THEN")
        lines.append(f"    bALM_Sp{s}_MotorOverTemp_HH := FALSE;")
        lines.append(f"END_IF;")
        lines.append(f"IF (rSp{s}_MotorTemp_degC >= 95.0) AND (rALM_Sp{s}_TempDeb_ms >= 200.0) THEN")
        lines.append(f"    bALM_Sp{s}_MotorOverTemp_H := TRUE;")
        lines.append(f"ELSIF rSp{s}_MotorTemp_degC < 88.0 THEN")
        lines.append(f"    bALM_Sp{s}_MotorOverTemp_H := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Spindle {s} Stick-Slip Chatter & Vision Socket Alignment Alarms *)")
        lines.append(f"bALM_Sp{s}_StickSlip_H := (rSp{s}_StickSlipIndex > 18.0) AND (iSp{s}_TightenStage >= 2) AND (iSp{s}_TightenStage <= 4);")
        lines.append(f"bALM_Sp{s}_VisionAlign_H := (iStationSubStep = 20) AND ((rSp{s}_VisionConf_pct < 88.0) OR (rSp{s}_VisionOffset_mm > 0.85));")
        lines.append(f"IF bAckAllAlarms THEN bALM_Sp{s}_Acked := TRUE; END_IF;")
        lines.append("")

    lines.append("(* Global ISA-18.2 Station Critical Trip & Any-Alarm Aggregation *)")
    crit_terms = [
        "bALM_ClampPress_LL_Act", "bALM_ClampPress_HH_Act",
        "bALM_SpindleTemp_HH_Act", "bALM_DCBusLoad_HH_Act",
        "bALM_DatumForce_LL_Act", "bALM_TMR_Loss_HH_Act"
    ] + [f"bALM_Sp{s}_OverTorque_HH OR bALM_Sp{s}_MotorOverTemp_HH" for s in range(1, 9)]
    lines.append("bAlarmCriticalTrip := " + " OR ".join(crit_terms) + ";")

    any_terms = [
        "bAlarmCriticalTrip",
        "bALM_ClampPress_H_Act", "bALM_ClampPress_L_Act",
        "bALM_SpindleTemp_H_Act", "bALM_DCBusLoad_H_Act",
        "bALM_DatumForce_H_Act", "bALM_DatumForce_L_Act",
        "bALM_CycleTime_H_Act", "bALM_ObsResidual_H_Act",
        "bALM_TwistImbal_H_Act"
    ] + [f"bALM_Sp{s}_UnderTorque_LL OR bALM_Sp{s}_MotorOverTemp_H OR bALM_Sp{s}_StickSlip_H OR bALM_Sp{s}_VisionAlign_H" for s in range(1, 9)]
    lines.append("bAlarmActiveAny := " + " OR ".join(any_terms) + ";")
    lines.append("")
    return "\n".join(lines)
