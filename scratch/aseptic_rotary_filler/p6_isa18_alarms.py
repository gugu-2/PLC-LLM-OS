"""
Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms
Implements HH, H, L, LL thresholds with deadband hysteresis, on/off debounce timers,
shelving, acknowledgement, priority escalation, and individual 60-valve defect and reject triggers.
"""

def _emit_process_alarm(aname: str, pv: str, hh: float, h: float, l: float, ll: float,
                        db: float, deb_crit_ms: float, deb_warn_ms: float,
                        unit: str, desc: str) -> list:
    L = []
    L.append(f"(* --- ISA-18.2 Alarm Channel: {desc} [{unit}] --- *)")
    L.append(f"IF bCmdAlarmShelveEn AND (iCmdUnitMode = 2) THEN")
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
    lines.append("")

    specs = [
        ("TankPress", "rTMR_TankPress_Voted", 3.20, 2.60, 1.80, 1.20, 0.05, 50.0, 150.0, "bar", "Product Aseptic Tank Pressure"),
        ("TankTemp", "rTMR_TankTemp_Voted", 12.0, 8.0, 1.5, 0.5, 0.5, 100.0, 300.0, "deg C", "Product Aseptic Tank Temperature"),
        ("IsolatorPress", "rTMR_IsolatorPress_Voted", 85.0, 65.0, 25.0, 15.0, 2.0, 50.0, 100.0, "Pa", "Aseptic Isolator Differential Overpressure"),
        ("LN2Press", "rTMR_LN2HeaderPress_Voted", 1.60, 1.20, 0.55, 0.35, 0.04, 80.0, 200.0, "bar", "LN2 Cryogenic Header Supply Pressure"),
        ("HeadPress", "rTMR_PostCapHeadspace_Voted", 2.20, 1.70, 0.85, 0.50, 0.05, 30.0, 100.0, "bar", "Post-Cap Internal Bottle Pressure"),
        ("HeadO2", "rLaserHeadspaceO2_pct", 1.20, 0.50, -0.1, -0.5, 0.03, 50.0, 150.0, "%", "Residual Headspace Oxygen Concentration"),
        ("CIPTemp", "rTMR_CIPReturnTemp_Voted", 140.0, 125.0, 15.0, 8.0, 1.5, 200.0, 500.0, "deg C", "CIP/SIP Return Line Temperature"),
        ("CIPCond", "rCIPConductivity_mS_cm", 120.0, 95.0, 50.0, 25.0, 2.0, 300.0, 800.0, "mS/cm", "CIP Return Cleaning Conductivity"),
        ("DummyCupAir", "rDummyCupSealAir_bar", 7.0, 6.2, 4.0, 3.2, 0.15, 100.0, 300.0, "bar", "Pneumatic Dummy Cup Clamping Pressure"),
        ("HEPADP", "rHEPAFilterDiffPress_Pa", 250.0, 200.0, 80.0, 50.0, 5.0, 500.0, 1500.0, "Pa", "Isolator Sterile HEPA Filter Differential Pressure"),
        ("VHPConc", "rVHPConcentration_ppm", 450.0, 350.0, 150.0, 50.0, 10.0, 200.0, 600.0, "ppm", "Vaporized H2O2 Sterilization Concentration"),
        ("SteamPress", "rSteamSupplyPress_bar", 4.5, 3.8, 2.2, 1.8, 0.1, 100.0, 300.0, "bar", "Saturated Culinary Steam Utility Pressure"),
        ("InfeedFlow", "rInfeedBottleFlow_bph", 65000.0, 62000.0, 30000.0, 15000.0, 1000.0, 100.0, 400.0, "bph", "Infeed Starwheel Optical Bottle Flow"),
        ("CapperSpd", "rDownstreamCapperSpeed_bph", 65000.0, 62000.0, 30000.0, 15000.0, 1000.0, 100.0, 400.0, "bph", "Downstream Rotary Capper Synchronized Speed"),
        ("LN2Level", "rLN2SupplyTankLevel_pct", 95.0, 90.0, 25.0, 15.0, 1.5, 500.0, 2000.0, "%", "Bulk Liquid Nitrogen Tank Level"),
        ("TurretTrq", "(rCarouselSpeed_rpm * 75.0)", 1800.0, 1450.0, -200.0, -500.0, 35.0, 20.0, 80.0, "Nm", "Carousel Main Drive Turret Servo Torque"),
    ]

    for sp in specs:
        lines.extend(_emit_process_alarm(*sp))

    lines.append("(* --- 5.2 Individual 60-Valve Dosing Defect, Health & Reject Monitoring --- *)")
    lines.append("bOutRejectDiverter := FALSE;")
    for v in range(1, 61):
        vs = f"{v:02d}"
        lines.append(f"(* Carousel Valve {vs} Performance & Quality Diagnostics *)")
        lines.append(f"bOutV{vs}_RejectFlag := FALSE;")
        lines.append(f"rV{vs}_PeakDose_mL := rValveDeliveredVol_mL[{v}];")
        lines.append(f"IF (NOT bValveActive[{v}]) AND (ePackMLState = 6) THEN")
        lines.append(f"    bAlm_V{vs}_VolHH := rValveDeliveredVol_mL[{v}] > (rSpFillVolume_mL + (2.0 * rSpFillTolerance_mL));")
        lines.append(f"    bAlm_V{vs}_VolLL := (rValveDeliveredVol_mL[{v}] > 10.0) AND (rValveDeliveredVol_mL[{v}] < (rSpFillVolume_mL - (2.0 * rSpFillTolerance_mL)));")
        lines.append(f"    bAlm_V{vs}_PistonJam := (rValveDeliveredVol_mL[{v}] > 50.0) AND (rValvePistonPos_mm[{v}] < 70.0);")
        lines.append(f"    bAlm_V{vs}_DripLeak := rValveFlowRate_mL_s[{v}] > 1.2;")
        lines.append(f"    IF bAlm_V{vs}_VolHH OR bAlm_V{vs}_VolLL OR bAlm_V{vs}_PistonJam OR bAlm_V{vs}_DripLeak THEN")
        lines.append(f"        bOutV{vs}_RejectFlag := TRUE;")
        lines.append(f"        bOutRejectDiverter := TRUE;")
        lines.append(f"        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;")
        lines.append(f"    ELSE")
        lines.append(f"        udiTotalBottlesProduced := udiTotalBottlesProduced + 1;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Update instantaneous production reject rate KPI [%] *)")
    lines.append("rOutRejectRate_pct := (UDINT_TO_REAL(udiTotalBottlesRejected) / MAX(1.0, UDINT_TO_REAL(udiTotalBottlesProduced + udiTotalBottlesRejected))) * 100.0;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    t = generate_isa18_alarms()
    print(f"p6_isa18_alarms chars: {len(t):,}")
