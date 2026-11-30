"""
Module 6: Phase 5 - ANSI/ISA-18.2 Multi-Tiered Process Alarm Matrix
with Deadband Hysteresis, On/Off Debounce, Latching & Priority Escalation.
"""

def _emit_analog_hi_alarm(idx: int, name: str, expr: str, clear_expr: str, on_ms: float, off_ms: float, prio: int, escalate_to_1: bool = False) -> list:
    L = []
    L.append(f"(* ISA-18.2 Alarm {idx:02d}: {name} [Priority {prio}] *)")
    L.append(f"IF (NOT bAlm{idx:02d}_Shelved) AND ({expr}) THEN")
    L.append(f"    rAlm{idx:02d}_OffTimer_ms := 0.0;")
    L.append(f"    rAlm{idx:02d}_OnTimer_ms := rAlm{idx:02d}_OnTimer_ms + rScanTime_ms;")
    L.append(f"    IF rAlm{idx:02d}_OnTimer_ms >= {on_ms:.1f} THEN")
    L.append(f"        IF NOT bAlm{idx:02d}_Active THEN")
    L.append(f"            bAlm{idx:02d}_Acked := FALSE;")
    L.append(f"        END_IF;")
    L.append(f"        bAlm{idx:02d}_Active := TRUE;")
    L.append(f"        bAlm{idx:02d}_Latched := TRUE;")
    if escalate_to_1:
        L.append(f"        IF rAlm{idx:02d}_OnTimer_ms >= 5000.0 THEN")
        L.append(f"            iAlm{idx:02d}_Priority := 1; (* Escalated to P1 Critical *)")
        L.append(f"        ELSE")
        L.append(f"            iAlm{idx:02d}_Priority := {prio};")
        L.append(f"        END_IF;")
    else:
        L.append(f"        iAlm{idx:02d}_Priority := {prio};")
    L.append(f"    END_IF;")
    L.append(f"ELSIF ({clear_expr}) OR bAlm{idx:02d}_Shelved THEN")
    L.append(f"    rAlm{idx:02d}_OnTimer_ms := 0.0;")
    L.append(f"    rAlm{idx:02d}_OffTimer_ms := rAlm{idx:02d}_OffTimer_ms + rScanTime_ms;")
    L.append(f"    IF rAlm{idx:02d}_OffTimer_ms >= {off_ms:.1f} THEN")
    L.append(f"        bAlm{idx:02d}_Active := FALSE;")
    L.append(f"        iAlm{idx:02d}_Priority := {prio};")
    L.append(f"    END_IF;")
    L.append(f"END_IF;")
    L.append(f"IF bCmd_AlarmAckAll THEN")
    L.append(f"    bAlm{idx:02d}_Acked := TRUE;")
    L.append(f"    IF NOT bAlm{idx:02d}_Active THEN bAlm{idx:02d}_Latched := FALSE; END_IF;")
    L.append(f"END_IF;")
    L.append("")
    return L


def generate_p6() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIERED PROCESS ALARMS & PRIORITY ESCALATION     *)")
    L.append("(* ============================================================================ *)")
    L.append("")

    alarms = [
        (1,  "Station 1 Sheet Mean Temp HH [deg C]",
             "rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC + 15.0)",
             "rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC + 12.0)", 100.0, 200.0, 1, False),
        (2,  "Station 1 Sheet Mean Temp H [deg C]",
             "rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC + 6.0)",
             "rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC + 4.0)", 300.0, 400.0, 2, True),
        (3,  "Station 1 Sheet Mean Temp L [deg C]",
             "(iPackML_CurrState = 6) AND (NOT bCmd_DryCycleMode) AND (rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC - 6.0))",
             "rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC - 4.0)", 300.0, 400.0, 2, True),
        (4,  "Station 1 Sheet Mean Temp LL [deg C]",
             "(iPackML_CurrState = 6) AND (NOT bCmd_DryCycleMode) AND (rOut_SheetMeanTemp_degC < (rSP_SheetFormTemp_degC - 15.0))",
             "rOut_SheetMeanTemp_degC > (rSP_SheetFormTemp_degC - 12.0)", 120.0, 250.0, 1, False),
        (5,  "Station 1 64-Zone Spatial Temp Spread H [deg C]",
             "(iPackML_CurrState = 6) AND (rOut_SheetTempSpread_degC > 12.0)",
             "rOut_SheetTempSpread_degC < 10.0", 500.0, 500.0, 2, False),
        (6,  "Station 1 IR Heater Zone Fault Count H [pcs]",
             "iIR_FaultZoneCount >= 3",
             "iIR_FaultZoneCount = 0", 200.0, 300.0, 2, True),
        (7,  "Station 1 IR Oven Exhaust Flow L [m3/h]",
             "rIn_OvenExhaustFlow_m3h < 450.0",
             "rIn_OvenExhaustFlow_m3h > 485.0", 400.0, 500.0, 2, False),
        (8,  "Station 1 Sheet Catenary Sag Excess HH [mm]",
             "(NOT bCmd_DryCycleMode) AND (rIn_SheetSagLaser_mm > 38.0)",
             "rIn_SheetSagLaser_mm < 34.0", 80.0, 200.0, 1, False),
        (9,  "Station 1 Sheet Web Break / Tension Loss [N]",
             "(iPackML_CurrState = 6) AND (NOT bCmd_DryCycleMode) AND (bIn_SheetWebBreak OR (rIn_SheetUnwindTension_N < 15.0))",
             "(NOT bIn_SheetWebBreak) AND (rIn_SheetUnwindTension_N > 25.0)", 40.0, 200.0, 1, False),
        (10, "Station 1 Polymer Sheet Splice Detected [bool]",
             "bIn_SheetSpliceDetected",
             "NOT bIn_SheetSpliceDetected", 20.0, 500.0, 3, False),
        (11, "Station 2 Forming Air Supply Pressure HH [bar]",
             "rT1_Air_Voted > 7.20",
             "rT1_Air_Voted < 6.95", 60.0, 200.0, 1, False),
        (12, "Station 2 Forming Air Supply Pressure L [bar]",
             "(iPackML_CurrState = 6) AND (rT1_Air_Voted < 5.10)",
             "rT1_Air_Voted > 5.30", 150.0, 300.0, 2, True),
        (13, "Station 2 Forming Air Supply Pressure LL [bar]",
             "(iPackML_CurrState = 6) AND (rT1_Air_Voted < 4.50)",
             "rT1_Air_Voted > 4.75", 60.0, 250.0, 1, False),
        (14, "Station 2 Vacuum Manifold Pressure H (Loss) [mbar]",
             "(iPackML_CurrState = 6) AND (rT2_Vac_Voted > 380.0)",
             "rT2_Vac_Voted < 340.0", 200.0, 300.0, 2, False),
        (15, "Station 2 Toggle Clamp Tie-Bar Overload HH [kN]",
             "rT3_Clamp_Voted > 365.0",
             "rT3_Clamp_Voted < 355.0", 20.0, 150.0, 1, False),
        (16, "Station 2 Toggle Clamp Under-Force L [kN]",
             "(iPackML_CurrState = 6) AND (iSt2_SubState >= 3) AND (iSt2_SubState <= 5) AND (rT3_Clamp_Voted < 290.0)",
             "rT3_Clamp_Voted > 305.0", 40.0, 150.0, 2, True),
        (17, "Station 2 Servo Plug Assist Following Error H [mm]",
             "(iPackML_CurrState = 6) AND (ABS(rOut_PlugPosCmd_mm - rIn_PlugPos_mm) > 6.5)",
             "ABS(rOut_PlugPosCmd_mm - rIn_PlugPos_mm) < 5.0", 30.0, 100.0, 2, False),
        (18, "Station 2 Servo Plug Assist Motor Temp HH [deg C]",
             "rIn_PlugMotorTemp_degC > 115.0",
             "rIn_PlugMotorTemp_degC < 108.0", 250.0, 500.0, 1, False),
        (19, "Station 2 Mold Cooling Water Flow L [L/min]",
             "(iPackML_CurrState = 6) AND (rIn_MoldCoolingFlow_Lmin < 18.0)",
             "rIn_MoldCoolingFlow_Lmin > 20.5", 300.0, 400.0, 2, False),
        (20, "Station 2 Mold Cooling Water Temp H [deg C]",
             "rIn_MoldCoolingTemp_degC > 22.0",
             "rIn_MoldCoolingTemp_degC < 20.5", 500.0, 500.0, 3, False),
        (21, "Rotary Turret Cam Following Error HH [deg]",
             "(iPackML_CurrState = 6) AND (ABS(rOut_TurretCamRef_deg - rT5_Turret_Voted) > 3.5) AND (ABS(rOut_TurretCamRef_deg - rT5_Turret_Voted) < 356.5)",
             "ABS(rOut_TurretCamRef_deg - rT5_Turret_Voted) < 2.5", 20.0, 100.0, 1, False),
        (22, "Station 3 Rotary Trim Press Overload HH [kN]",
             "rT6_Trim_Voted > 145.0",
             "rT6_Trim_Voted < 138.0", 16.0, 150.0, 1, False),
        (23, "Station 3 Rotary Trim Press Under-Force L [kN]",
             "(iPackML_CurrState = 6) AND (iSt3_SubState = 2) AND (rT6_Trim_Voted < 65.0)",
             "rT6_Trim_Voted > 75.0", 30.0, 150.0, 3, False),
        (24, "Station 3 Stacking Robot Vacuum Grip Loss [mbar]",
             "(iPackML_CurrState = 6) AND bOut_RobotVacCupEnable AND (rIn_RobotVacGrip_mbar > 650.0)",
             "rIn_RobotVacGrip_mbar < 550.0", 60.0, 150.0, 2, False),
        (25, "Station 3 Stacking Robot Fault / Not Ready [bool]",
             "(iPackML_CurrState = 6) AND (NOT bIn_RobotReady)",
             "bIn_RobotReady", 40.0, 200.0, 2, False),
        (26, "TMR Triads 1..3 Degraded Voting Mode [-]",
             "(iT1_Air_VoteMode < 3) OR (iT2_Vac_VoteMode < 3) OR (iT3_Clamp_VoteMode < 3)",
             "(iT1_Air_VoteMode = 3) AND (iT2_Vac_VoteMode = 3) AND (iT3_Clamp_VoteMode = 3)", 100.0, 300.0, 3, False),
        (27, "TMR Triads 4..6 Degraded Voting Mode [-]",
             "(iT4_Temp_VoteMode < 3) OR (iT5_Turret_VoteMode < 3) OR (iT6_Trim_VoteMode < 3)",
             "(iT4_Temp_VoteMode = 3) AND (iT5_Turret_VoteMode = 3) AND (iT6_Trim_VoteMode = 3)", 100.0, 300.0, 3, False),
        (28, "TMR Total Triad Sensor Loss Trip [-]",
             "bT1_Air_TripAllFault OR bT3_Clamp_TripAllFault OR bT5_Turret_TripAllFault",
             "(NOT bT1_Air_TripAllFault) AND (NOT bT3_Clamp_TripAllFault) AND (NOT bT5_Turret_TripAllFault)", 10.0, 200.0, 1, False),
        (29, "State-Space Observer Residual Norm High [-]",
             "(iPackML_CurrState = 6) AND (rSS_ObserverResidualNorm > 28.0)",
             "rSS_ObserverResidualNorm < 22.0", 400.0, 500.0, 3, False),
        (30, "MPC Receding-Horizon Cost Divergence [-]",
             "bCmd_MPC_Enable AND (rOut_MPC_CostTotal > 25000.0)",
             "rOut_MPC_CostTotal < 22000.0", 500.0, 500.0, 4, False),
        (31, "ISO 13849-1 Cat 4 PL e Safety Discrepancy [bool]",
             "bSafe_ChannelFault OR (NOT bSafe_PerimeterOK)",
             "(NOT bSafe_ChannelFault) AND bSafe_PerimeterOK", 10.0, 200.0, 1, False),
        (32, "Downstream Outfeed / Scrap Winder Blocked [bool]",
             "(iPackML_CurrState = 6) AND ((NOT bIn_OutfeedConveyorReady) OR (NOT bIn_ScrapRewindReady))",
             "bIn_OutfeedConveyorReady AND bIn_ScrapRewindReady", 200.0, 300.0, 3, False),
    ]

    for tup in alarms:
        L.extend(_emit_analog_hi_alarm(*tup))

    L.append("(* --- Aggregate Active ISA-18.2 Alarm Count & Highest Active Priority --- *)")
    L.append("iOut_ActiveAlarmCount := 0;")
    L.append("iOut_HighestAlarmPrio := 99;")
    for idx in range(1, 33):
        L.append(f"IF bAlm{idx:02d}_Active OR (NOT bAlm{idx:02d}_Acked) THEN")
        L.append(f"    iOut_ActiveAlarmCount := iOut_ActiveAlarmCount + 1;")
        L.append(f"    IF iAlm{idx:02d}_Priority < iOut_HighestAlarmPrio THEN iOut_HighestAlarmPrio := iAlm{idx:02d}_Priority; END_IF;")
        L.append(f"END_IF;")
    L.append("IF iOut_ActiveAlarmCount = 0 THEN iOut_HighestAlarmPrio := 0; END_IF;")
    L.append("")
    return "\n".join(L)
