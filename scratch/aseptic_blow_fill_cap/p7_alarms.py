# -*- coding: utf-8 -*-
"""
p7_alarms.py - Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms
with Deadband Hysteresis, Debounce Escalation, Bit Packing & Diagnostics
for FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock.
"""

def generate_p7_alarms() -> str:
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE ESCALATION              *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* Implements 24 industrial alarms across Priority 1 (Emergency/Critical), Priority 2 (Warning), and Priority 3 (Advisory):*)")
    lines.append("(* Each alarm includes:                                                                                                     *)")
    lines.append("(*   1. Directional threshold comparison (HH, H, L, LL) with deadband hysteresis to prevent chatter                         *)")
    lines.append("(*   2. Deterministic on-delay debounce integration over cycle scan time Ts                                                 *)")
    lines.append("(*   3. Persistent fault latching and unacknowledged operator notification                                                  *)")
    lines.append("(*   4. Historical activation trip counting                                                                                 *)")
    lines.append("(*   5. Bit-packing into 32-bit registers dwActiveAlarms_01 and dwActiveAlarms_02                                           *)")
    lines.append("(*   6. Dynamic alarm priority escalation to bCriticalAlarmActive and bWarningAlarmActive                                   *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("")

    # Alarm table definition
    # (id, name, desc, var, trip_val, rec_val, is_high, debounce_ms, priority, unit)
    alarms = [
        (1, "P2Blow_HH", "P2 Final Blow Pressure High-High Critical Trip", "rVotedP2BlowPress_bar", 42.0, 41.2, True, 20.0, 1, "bar"),
        (2, "P2Blow_LL", "P2 Final Blow Pressure Low-Low Critical Trip", "rVotedP2BlowPress_bar", 34.0, 34.8, False, 30.0, 1, "bar"),
        (3, "P2Blow_H", "P2 Final Blow Pressure High Warning", "rVotedP2BlowPress_bar", 40.2, 39.6, True, 50.0, 2, "bar"),
        (4, "P2Blow_L", "P2 Final Blow Pressure Low Warning", "rVotedP2BlowPress_bar", 36.8, 37.4, False, 50.0, 2, "bar"),
        (5, "IsolatorPress_LL", "Sterile Isolator Barrier Overpressure Low-Low Aseptic Breach Trip", "rVotedIsolatorPress_Pa", 30.0, 36.0, False, 25.0, 1, "Pa"),
        (6, "IsolatorPress_L", "Sterile Isolator Barrier Overpressure Low Warning", "rVotedIsolatorPress_Pa", 42.0, 44.5, False, 80.0, 2, "Pa"),
        (7, "PreformTemp_HH", "Infrared Preform Heating Temperature High-High Degradation Trip", "rVotedPreformTemp_degC", 125.0, 122.0, True, 30.0, 1, "deg C"),
        (8, "PreformTemp_LL", "Infrared Preform Heating Temperature Low-Low Crystallization Trip", "rVotedPreformTemp_degC", 100.0, 103.5, False, 30.0, 1, "deg C"),
        (9, "PreformTemp_H", "Infrared Preform Heating Temperature High Warning", "rVotedPreformTemp_degC", 120.0, 117.5, True, 60.0, 2, "deg C"),
        (10, "PreformTemp_L", "Infrared Preform Heating Temperature Low Warning", "rVotedPreformTemp_degC", 108.0, 110.5, False, 60.0, 2, "deg C"),
        (11, "ProductPress_HH", "Sanitary Dosing Product Manifold Pressure High-High Trip", "rVotedProductPress_bar", 3.20, 3.00, True, 25.0, 1, "bar"),
        (12, "ProductPress_LL", "Sanitary Dosing Product Manifold Pressure Low-Low Cavitation Trip", "rVotedProductPress_bar", 1.60, 1.85, False, 25.0, 1, "bar"),
        (13, "ProductPress_H", "Sanitary Dosing Product Manifold Pressure High Warning", "rVotedProductPress_bar", 2.80, 2.65, True, 50.0, 2, "bar"),
        (14, "ProductPress_L", "Sanitary Dosing Product Manifold Pressure Low Warning", "rVotedProductPress_bar", 2.00, 2.15, False, 50.0, 2, "bar"),
        (15, "AirRecovPress_L", "Dynamic Air Recovery System Receiver Tank Pressure Low Advisory", "rAirRecoveryTankPress_bar", 12.0, 13.2, False, 150.0, 3, "bar"),
        (16, "HEPAFilter_H", "Cleanroom HEPA H14 Filter High Differential Pressure Loading Warning", "rHEPAFilterDP_Pa", 250.0, 230.0, True, 500.0, 3, "Pa"),
        (17, "TMR_P2_Fault", "TMR Triad 1 (P2 Blow Press) Sensor Discrepancy / Channel Hardware Fault", "bTMR_P2BlowPress_Degraded OR bTMR_P2BlowPress_Tripped", True, False, "BOOL", 15.0, 2, "BOOL"),
        (18, "TMR_Iso_Fault", "TMR Triad 2 (Isolator Press) Sensor Discrepancy / Channel Hardware Fault", "bTMR_IsolatorPress_Degraded OR bTMR_IsolatorPress_Tripped", True, False, "BOOL", 15.0, 2, "BOOL"),
        (19, "TMR_Temp_Fault", "TMR Triad 3 (Preform Temp) Sensor Discrepancy / Channel Hardware Fault", "bTMR_PreformTemp_Degraded OR bTMR_PreformTemp_Tripped", True, False, "BOOL", 15.0, 2, "BOOL"),
        (20, "TMR_Prod_Fault", "TMR Triad 4 (Product Press) Sensor Discrepancy / Channel Hardware Fault", "bTMR_ProductPress_Degraded OR bTMR_ProductPress_Tripped", True, False, "BOOL", 15.0, 2, "BOOL"),
        (21, "CapperHighTorque", "Rotary Capper Stripped Thread / Excessive Application Torque Alert", "bRejectCappedBottle", True, False, "BOOL", 20.0, 2, "BOOL"),
        (22, "CapperLooseCap", "Rotary Capper Under-Torqued / Hermetic Seal Integrity Failure Alert", "bRejectCappedBottle", True, False, "BOOL", 20.0, 2, "BOOL"),
        (23, "InfeedStarve_L", "Preform Infeed Singulation Gravity Track Starvation Advisory", "rInfeedBottlePresence_Pct", 20.0, 45.0, False, 200.0, 3, "%"),
        (24, "OutfeedBacklog_H", "Finished Bottle Outfeed Discharge Conveyor Backlog Jam Advisory", "rOutfeedBottleBacklog_Pct", 80.0, 50.0, True, 200.0, 3, "%"),
    ]

    for alm in alarms:
        i, tag, desc, var, trip_val, rec_val, is_high, debounce_ms, priority, unit = alm
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM {i:02d}: [{tag}] - {desc} *)")
        lines.append(f"(* Priority: {priority} (1=Emergency/Critical, 2=Warning, 3=Advisory), Debounce: {debounce_ms:.1f} ms *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        
        if is_high == "BOOL":
            lines.append(f"(* Boolean Event Evaluation *)")
            lines.append(f"IF ({var}) THEN")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := rAlarm_{i:02d}_DebounceTimer_ms + rScanTime_ms;")
            lines.append(f"    IF rAlarm_{i:02d}_DebounceTimer_ms >= {debounce_ms:.1f} THEN")
            lines.append(f"        IF NOT bAlarm_{i:02d}_TripLatched THEN")
            lines.append(f"            bAlarm_{i:02d}_TripLatched := TRUE;")
            lines.append(f"            bAlarm_{i:02d}_Unack := TRUE;")
            lines.append(f"            nAlarm_{i:02d}_TripCounter := nAlarm_{i:02d}_TripCounter + 1;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := 0.0;")
            lines.append(f"    IF NOT bAlarm_{i:02d}_Unack THEN")
            lines.append(f"        bAlarm_{i:02d}_TripLatched := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
        elif is_high:
            lines.append(f"(* High-Going Threshold Evaluation: Trip >= {trip_val:.2f} {unit}, Reset < {rec_val:.2f} {unit} *)")
            lines.append(f"IF ({var} >= {trip_val:.4f}) THEN")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := rAlarm_{i:02d}_DebounceTimer_ms + rScanTime_ms;")
            lines.append(f"    IF rAlarm_{i:02d}_DebounceTimer_ms >= {debounce_ms:.1f} THEN")
            lines.append(f"        IF NOT bAlarm_{i:02d}_TripLatched THEN")
            lines.append(f"            bAlarm_{i:02d}_TripLatched := TRUE;")
            lines.append(f"            bAlarm_{i:02d}_Unack := TRUE;")
            lines.append(f"            nAlarm_{i:02d}_TripCounter := nAlarm_{i:02d}_TripCounter + 1;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({var} < {rec_val:.4f}) THEN")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := 0.0;")
            lines.append(f"    IF NOT bAlarm_{i:02d}_Unack THEN")
            lines.append(f"        bAlarm_{i:02d}_TripLatched := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    (* Inside deadband hysteresis band [{rec_val:.2f} .. {trip_val:.2f}] - retain current state *)")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := rAlarm_{i:02d}_DebounceTimer_ms;")
            lines.append(f"END_IF;")
        else:
            lines.append(f"(* Low-Going Threshold Evaluation: Trip <= {trip_val:.2f} {unit}, Reset > {rec_val:.2f} {unit} *)")
            lines.append(f"IF ({var} <= {trip_val:.4f}) THEN")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := rAlarm_{i:02d}_DebounceTimer_ms + rScanTime_ms;")
            lines.append(f"    IF rAlarm_{i:02d}_DebounceTimer_ms >= {debounce_ms:.1f} THEN")
            lines.append(f"        IF NOT bAlarm_{i:02d}_TripLatched THEN")
            lines.append(f"            bAlarm_{i:02d}_TripLatched := TRUE;")
            lines.append(f"            bAlarm_{i:02d}_Unack := TRUE;")
            lines.append(f"            nAlarm_{i:02d}_TripCounter := nAlarm_{i:02d}_TripCounter + 1;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({var} > {rec_val:.4f}) THEN")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := 0.0;")
            lines.append(f"    IF NOT bAlarm_{i:02d}_Unack THEN")
            lines.append(f"        bAlarm_{i:02d}_TripLatched := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    (* Inside deadband hysteresis band [{trip_val:.2f} .. {rec_val:.2f}] - retain current state *)")
            lines.append(f"    rAlarm_{i:02d}_DebounceTimer_ms := rAlarm_{i:02d}_DebounceTimer_ms;")
            lines.append(f"END_IF;")

        lines.append(f"(* Operator Acknowledge Handling *)")
        lines.append(f"IF bCmdAlarmAckAll THEN")
        lines.append(f"    bAlarm_{i:02d}_Unack := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* 6.2 BIT-PACKING INTO 32-BIT INDUSTRIAL ALARM REGISTERS (dwActiveAlarms_01 & dwActiveAlarms_02)                           *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("dwActiveAlarms_01 := 16#00000000;")
    for i in range(1, 17):
        bit_pos = i - 1
        lines.append(f"IF bAlarm_{i:02d}_TripLatched THEN")
        lines.append(f"    dwActiveAlarms_01 := dwActiveAlarms_01 OR 16#{1 << bit_pos:08X}; (* Bit {bit_pos:02d} *)")
        lines.append(f"END_IF;")

    lines.append("")
    lines.append("dwActiveAlarms_02 := 16#00000000;")
    for i in range(17, 25):
        bit_pos = i - 17
        lines.append(f"IF bAlarm_{i:02d}_TripLatched THEN")
        lines.append(f"    dwActiveAlarms_02 := dwActiveAlarms_02 OR 16#{1 << bit_pos:08X}; (* Bit {bit_pos:02d} *)")
        lines.append(f"END_IF;")

    lines.append("")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* 6.3 MASTER ALARM PRIORITY ESCALATION & TRIP EVALUATION                                                                   *)")
    lines.append("(* Priority 1 Alarms: 01, 02, 05, 07, 08, 11, 12                                                                            *)")
    lines.append("(* Priority 2 Alarms: 03, 04, 06, 09, 10, 13, 14, 17, 18, 19, 20, 21, 22                                                    *)")
    lines.append("(* ======================================================================================================================== *)")
    p1_alarms = [1, 2, 5, 7, 8, 11, 12]
    p1_cond = " OR ".join([f"bAlarm_{a:02d}_TripLatched" for a in p1_alarms])
    lines.append(f"IF {p1_cond} THEN")
    lines.append(f"    bCriticalAlarmActive := TRUE;")
    lines.append(f"ELSE")
    lines.append(f"    bCriticalAlarmActive := FALSE;")
    lines.append(f"END_IF;")
    lines.append("")

    p2_alarms = [3, 4, 6, 9, 10, 13, 14, 17, 18, 19, 20, 21, 22]
    p2_cond = " OR ".join([f"bAlarm_{a:02d}_TripLatched" for a in p2_alarms])
    lines.append(f"IF {p2_cond} THEN")
    lines.append(f"    bWarningAlarmActive := TRUE;")
    lines.append(f"ELSE")
    lines.append(f"    bWarningAlarmActive := FALSE;")
    lines.append(f"END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p7 = generate_p7_alarms()
    print(f"p7_alarms generated: {len(p7):,} characters")
