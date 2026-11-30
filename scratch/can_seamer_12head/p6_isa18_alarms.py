"""
Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms
Implements HH, H, L, LL thresholds with deadband hysteresis, on/off debounce timers,
shelving, acknowledgement, priority escalation, and individual 12-head seam reject triggers.
"""

def _emit_global_alarm(aname: str, pv: str, hh: float, h: float, l: float, ll: float,
                       db: float, deb_crit_ms: float, deb_warn_ms: float,
                       unit: str, desc: str) -> list:
    L = []
    L.append(f"(* --- ISA-18.2 Alarm Channel: {desc} [{unit}] --- *)")
    L.append(f"IF bCmdAlarmShelveEn AND (ePackMLMode = 2) THEN")
    L.append(f"    bAlm_{aname}_Shelved := TRUE;")
    L.append("ELSE")
    L.append(f"    bAlm_{aname}_Shelved := FALSE;")
    L.append("END_IF;")
    L.append("")
    # HH Trip
    L.append(f"IF (NOT bAlm_{aname}_Shelved) THEN")
    L.append(f"    IF ({pv} >= {hh:.4f}) THEN")
    L.append(f"        rAlm_{aname}_DebHH_ms := rAlm_{aname}_DebHH_ms + rScanTime_ms;")
    L.append(f"        IF rAlm_{aname}_DebHH_ms >= {deb_crit_ms:.1f} THEN")
    L.append(f"            bAlm_{aname}_HH := TRUE;")
    L.append(f"            bAlm_{aname}_Ack := FALSE;")
    L.append("        END_IF;")
    L.append(f"    ELSIF ({pv} <= ({hh:.4f} - {db:.4f})) THEN")
    L.append(f"        rAlm_{aname}_DebHH_ms := 0.0;")
    L.append(f"        IF bCmdAlarmAckAll THEN")
    L.append(f"            bAlm_{aname}_HH := FALSE;")
    L.append("        END_IF;")
    L.append("    END_IF;")
    L.append("")
    # H Warning
    L.append(f"    IF ({pv} >= {h:.4f}) THEN")
    L.append(f"        rAlm_{aname}_DebH_ms := rAlm_{aname}_DebH_ms + rScanTime_ms;")
    L.append(f"        IF rAlm_{aname}_DebH_ms >= {deb_warn_ms:.1f} THEN")
    L.append(f"            bAlm_{aname}_H := TRUE;")
    L.append(f"            bAlm_{aname}_Ack := FALSE;")
    L.append("        END_IF;")
    L.append(f"    ELSIF ({pv} <= ({h:.4f} - {db:.4f})) THEN")
    L.append(f"        rAlm_{aname}_DebH_ms := 0.0;")
    L.append(f"        bAlm_{aname}_H := FALSE;")
    L.append("    END_IF;")
    L.append("")
    # L Warning
    L.append(f"    IF ({pv} <= {l:.4f}) THEN")
    L.append(f"        rAlm_{aname}_DebL_ms := rAlm_{aname}_DebL_ms + rScanTime_ms;")
    L.append(f"        IF rAlm_{aname}_DebL_ms >= {deb_warn_ms:.1f} THEN")
    L.append(f"            bAlm_{aname}_L := TRUE;")
    L.append(f"            bAlm_{aname}_Ack := FALSE;")
    L.append("        END_IF;")
    L.append(f"    ELSIF ({pv} >= ({l:.4f} + {db:.4f})) THEN")
    L.append(f"        rAlm_{aname}_DebL_ms := 0.0;")
    L.append(f"        bAlm_{aname}_L := FALSE;")
    L.append("    END_IF;")
    L.append("")
    # LL Trip
    L.append(f"    IF ({pv} <= {ll:.4f}) THEN")
    L.append(f"        rAlm_{aname}_DebLL_ms := rAlm_{aname}_DebLL_ms + rScanTime_ms;")
    L.append(f"        IF rAlm_{aname}_DebLL_ms >= {deb_crit_ms:.1f} THEN")
    L.append(f"            bAlm_{aname}_LL := TRUE;")
    L.append(f"            bAlm_{aname}_Ack := FALSE;")
    L.append("        END_IF;")
    L.append(f"    ELSIF ({pv} >= ({ll:.4f} + {db:.4f})) THEN")
    L.append(f"        rAlm_{aname}_DebLL_ms := 0.0;")
    L.append(f"        IF bCmdAlarmAckAll THEN")
    L.append(f"            bAlm_{aname}_LL := FALSE;")
    L.append("        END_IF;")
    L.append("    END_IF;")
    L.append("ELSE")
    L.append(f"    bAlm_{aname}_HH := FALSE; bAlm_{aname}_H := FALSE;")
    L.append(f"    bAlm_{aname}_L := FALSE;  bAlm_{aname}_LL := FALSE;")
    L.append("END_IF;")
    L.append("")
    L.append(f"IF bCmdAlarmAckAll THEN")
    L.append(f"    bAlm_{aname}_Ack := TRUE;")
    L.append("END_IF;")
    L.append("")
    return L


def generate_isa18_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND & DEBOUNCE    *)")
    lines.append("(* ============================================================================ *)")

    specs = [
        ("TurretSpd", "rTMR_TurretSpd_Voted", 190.0, 178.0, -1.0, -5.0, 2.0, 20.0, 100.0, "rpm", "Rotary Turret Overspeed/Underspeed"),
        ("SyncErr", "ABS(rTMR_FillerPhs_Voted - rSpFillerSyncPhaseOffset_deg)", 4.5, 2.0, -1.0, -5.0, 0.25, 15.0, 60.0, "deg", "Filler-Seamer Electronic Cam Phase Error"),
        ("ChuckAx", "rTMR_ChuckAx_Voted", 3.20, 2.60, 0.80, 0.35, 0.08, 25.0, 80.0, "kN", "Chuck Axial Clamping Force"),
        ("GasPress", "rTMR_GasPress_Voted", 2.20, 1.50, 0.25, 0.10, 0.04, 100.0, 250.0, "bar", "Under-Cover CO2/Steam-Vac Pressure"),
        ("SteamTemp", "rSteamSupplyTemp_degC", 155.0, 140.0, 105.0, 95.0, 2.0, 500.0, 1000.0, "degC", "Culinary Steam Header Temperature"),
        ("HeadO2", "rOutEstHeadspaceO2_pct", 2.50, 1.20, -0.5, -1.0, 0.08, 200.0, 500.0, "%", "Residual Headspace Oxygen Concentration"),
        ("LiftFrc", "rTMR_LiftFrc_Voted", 2100.0, 1650.0, 750.0, 500.0, 35.0, 50.0, 150.0, "N", "Lifter Cam In-Feed Spring Preload"),
        ("DrvTrq", "rMainDriveTorque_Nm", 580.0, 460.0, -50.0, -150.0, 15.0, 20.0, 80.0, "Nm", "Main Turret Servo Shaft Torque"),
        ("OilTemp", "rTMR_OilTemp_Voted", 88.0, 74.0, 15.0, 5.0, 2.0, 500.0, 1500.0, "degC", "Turret Gearbox & Spindle Oil Temp"),
        ("DCBus", "rServoDCBusVolt_V", 780.0, 720.0, 550.0, 500.0, 12.0, 15.0, 100.0, "V", "Common Servo DC Bus Voltage"),
        ("HydPress", "rHydClampPress_bar", 165.0, 145.0, 98.0, 85.0, 3.0, 40.0, 150.0, "bar", "Hydraulic Turret Height Clamp Pressure"),
        ("AirPress", "rPlantAirPress_bar", 9.0, 7.8, 5.2, 4.4, 0.2, 100.0, 300.0, "bar", "Plant Instrument & Reject Air Supply"),
        ("InfeedTrq", "rInfeedStarTorque_Nm", 65.0, 42.0, -5.0, -15.0, 2.0, 10.0, 50.0, "Nm", "Infeed Starwheel Can-Jam Torque"),
        ("DischBack", "rDischargeBackPress_pct", 95.0, 80.0, -5.0, -10.0, 4.0, 250.0, 600.0, "%", "Discharge Mass Conveyor Accumulation"),
        ("PiezoNoise", "rPiezoNoiseFloor_mV", 25.0, 12.0, -1.0, -2.0, 1.0, 100.0, 400.0, "mV", "Piezo Charge Amp Noise Floor"),
        ("CoolFlow", "rSpindleCoolantFlow_m3h", 8.5, 6.5, 2.4, 1.6, 0.2, 200.0, 500.0, "m3/h", "Turret Heat Exchanger Coolant Flow"),
    ]
    for sp in specs:
        lines.extend(_emit_global_alarm(*sp))

    lines.append("(* --- 5.2 Individual 12-Head Seam Quality & Mechanical ISA-18.2 Alarms --- *)")
    lines.append("bOutRejectDiverterPulse := FALSE;")
    for h in range(1, 13):
        hs = f"{h:02d}"
        lines.append(f"(* Head {hs} Per-Cycle Piezo & Seam Integrity Evaluation *)")
        lines.append(f"bOutH{hs}_RejectFlag := FALSE;")
        lines.append(f"IF bH{hs}_CycleCaptured AND (ePackMLState = 6) AND (ePackMLMode = 1) THEN")
        lines.append(f"    (* Check 1st-Op curl force HH/LL *)")
        lines.append(f"    IF rH{hs}_Op1PeakHold_kN > (rSpOp1RadialForce_kN + 0.55) THEN")
        lines.append(f"        bAlm_H{hs}_Op1HH := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_Op1HH := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    IF rH{hs}_Op1PeakHold_kN < (rSpOp1RadialForce_kN - 0.45) THEN")
        lines.append(f"        bAlm_H{hs}_Op1LL := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_Op1LL := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    (* Check 2nd-Op ironing force HH/LL *)")
        lines.append(f"    IF rH{hs}_Op2PeakHold_kN > (rSpOp2RadialForce_kN + 0.65) THEN")
        lines.append(f"        bAlm_H{hs}_Op2HH := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_Op2HH := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    IF rH{hs}_Op2PeakHold_kN < (rSpOp2RadialForce_kN - 0.50) THEN")
        lines.append(f"        bAlm_H{hs}_Op2LL := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_Op2LL := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    (* Check Seam Thickness & Overlap & Cover Hook Wrinkle *)")
        lines.append(f"    IF (ABS(rH{hs}_EstSeamThick_um - rSpSeamThicknessNom_um) > 45.0) OR (rH{hs}_EstOverlap_um < rSpOverlapMin_um) THEN")
        lines.append(f"        bAlm_H{hs}_ThickOut := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_ThickOut := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    IF rH{hs}_WrinkleIndex >= 6.5 THEN")
        lines.append(f"        bAlm_H{hs}_WrinkleHH := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_WrinkleHH := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    IF rH{hs}_LifterSpring_N < (rSpLifterPreload_N - 250.0) THEN")
        lines.append(f"        bAlm_H{hs}_SpringLL := TRUE;")
        lines.append("    ELSE")
        lines.append(f"        bAlm_H{hs}_SpringLL := FALSE;")
        lines.append("    END_IF;")
        lines.append(f"    (* Increment production counters & trigger high-speed air-knife reject *)")
        lines.append("    udiOutTotalCansSeamed := udiOutTotalCansSeamed + 1;")
        lines.append(f"    IF bAlm_H{hs}_Op1HH OR bAlm_H{hs}_Op1LL OR bAlm_H{hs}_Op2HH OR bAlm_H{hs}_Op2LL OR bAlm_H{hs}_ThickOut OR bAlm_H{hs}_WrinkleHH OR bAlm_H{hs}_SpringLL THEN")
        lines.append(f"        bOutH{hs}_RejectFlag := TRUE;")
        lines.append("        bOutRejectDiverterPulse := TRUE;")
        lines.append("        udiOutTotalCansRejected := udiOutTotalCansRejected + 1;")
        lines.append(f"        iAlm_H{hs}_ConsecBad := iAlm_H{hs}_ConsecBad + 1;")
        lines.append("    ELSE")
        lines.append(f"        iAlm_H{hs}_ConsecBad := 0;")
        lines.append("    END_IF;")
        lines.append("END_IF;")
        lines.append("")

    lines.append("(* --- 5.3 Aggregate ISA-18.2 Priority Escalation & Global Trip Flags --- *)")
    lines.append("bOutAnyCriticalHHLLAlarm := bAlm_TurretSpd_HH OR bAlm_SyncErr_HH OR bAlm_ChuckAx_HH OR bAlm_ChuckAx_LL OR")
    lines.append("                            bAlm_DrvTrq_HH OR bAlm_OilTemp_HH OR bAlm_DCBus_HH OR bAlm_DCBus_LL OR")
    lines.append("                            bAlm_HydPress_LL OR bAlm_AirPress_LL OR bAlm_InfeedTrq_HH OR bAlm_CoolFlow_LL OR")
    lines.append("                            (iAlm_H01_ConsecBad >= 3) OR (iAlm_H02_ConsecBad >= 3) OR (iAlm_H03_ConsecBad >= 3) OR")
    lines.append("                            (iAlm_H04_ConsecBad >= 3) OR (iAlm_H05_ConsecBad >= 3) OR (iAlm_H06_ConsecBad >= 3) OR")
    lines.append("                            (iAlm_H07_ConsecBad >= 3) OR (iAlm_H08_ConsecBad >= 3) OR (iAlm_H09_ConsecBad >= 3) OR")
    lines.append("                            (iAlm_H10_ConsecBad >= 3) OR (iAlm_H11_ConsecBad >= 3) OR (iAlm_H12_ConsecBad >= 3);")
    lines.append("")
    lines.append("bOutAnyWarningHLAlarm := bAlm_TurretSpd_H OR bAlm_SyncErr_H OR bAlm_ChuckAx_H OR bAlm_ChuckAx_L OR")
    lines.append("                         bAlm_GasPress_H OR bAlm_GasPress_L OR bAlm_SteamTemp_H OR bAlm_SteamTemp_L OR")
    lines.append("                         bAlm_HeadO2_H OR bAlm_LiftFrc_H OR bAlm_LiftFrc_L OR bAlm_DrvTrq_H OR")
    lines.append("                         bAlm_OilTemp_H OR bAlm_DCBus_H OR bAlm_DCBus_L OR bAlm_HydPress_L OR")
    lines.append("                         bAlm_AirPress_L OR bAlm_InfeedTrq_H OR bAlm_DischBack_H OR bAlm_PiezoNoise_H OR bAlm_CoolFlow_L;")
    lines.append("")
    lines.append("IF bOutAnyCriticalHHLLAlarm THEN")
    lines.append("    iOutHighestAlarmPriority := 1; (* Emergency / Critical Trip *)")
    lines.append("ELSIF bOutAnyWarningHLAlarm THEN")
    lines.append("    iOutHighestAlarmPriority := 2; (* High / Process Warning *)")
    lines.append("ELSIF bTMR_TurretSpd_Degraded OR bTMR_FillerPhs_Degraded OR bTMR_ChuckAx_Degraded OR")
    lines.append("      bTMR_GasPress_Degraded OR bTMR_LiftFrc_Degraded OR bTMR_OilTemp_Degraded THEN")
    lines.append("    iOutHighestAlarmPriority := 4; (* Diagnostic / Redundancy Degraded *)")
    lines.append("ELSE")
    lines.append("    iOutHighestAlarmPriority := 0; (* Healthy *)")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_isa18_alarms()
    print(f"p6_isa18_alarms chars: {len(s)}")
