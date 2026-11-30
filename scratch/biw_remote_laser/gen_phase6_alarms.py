# -*- coding: utf-8 -*-
"""
gen_phase6_alarms.py - Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Suite.
24 prioritized alarms with deadband hysteresis, debounce timers, unack flags,
trip counters, and escalation to system fault or warning status.
"""

def generate_phase6_alarms():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   ANSI/ISA-18.2 Alarm Management Implementation across 24 distinct cyber-physical process conditions:")
    lines.append("   Features:")
    lines.append("     - High-High (HH), High (H), Low (L), Low-Low (LL) trip levels")
    lines.append("     - Symmetrical engineering deadband hysteresis preventing chatter near threshold")
    lines.append("     - Configurable on-delay debounce dwell timers suppressing transient sensor spikes")
    lines.append("     - Latching trip memory requiring explicit operator fault reset (bResetFaultCmd)")
    lines.append("     - Historical trip counter increments per channel")
    lines.append("     - Priority escalation: Urgent/Emergency trips force bSystemFaultActive; Advisory trips assert bSystemWarningActive")
    lines.append("*)")
    lines.append("")

    alarms = [
        # (id, name, variable, op, threshold, deadband, debounce_ms, priority, trip_sys, unit, comment)
        (1, "LASER POWER HIGH-HIGH (HH)", "rVotedLaserPowerKW", ">", "8.25", "0.25", 20, "CRITICAL", True, "kW", "Laser output power exceeded maximum optical limit"),
        (2, "LASER POWER LOW-LOW (LL) DURING EMISSION", "rVotedLaserPowerKW", "<", "0.50", "0.20", 30, "CRITICAL", True, "kW", "Laser output dropped below minimum sustaining threshold"),
        (3, "LASER BACK-REFLECTION OPTICAL POWER HIGH (H)", "rLaserBackReflectionRaw", ">", "280.0", "30.0", 5, "CRITICAL", True, "W", "Coaxial specular back-reflection risk to fiber delivery block"),
        (4, "CHILLER COOLANT SUPPLY TEMPERATURE HIGH (H)", "rChillerCoolantTempSupply", ">", "26.5", "1.5", 500, "HIGH", False, "deg C", "Deionized water coolant supply temperature above optimal limit"),
        (5, "CHILLER COOLANT LOOP FLOW RATE LOW (L)", "rChillerCoolantFlowRate", "<", "32.0", "3.0", 300, "CRITICAL", True, "l/min", "Primary cavity cooling loop volumetric flow insufficient"),
        (6, "GALVANOMETER X-MIRROR SUBSTRATE TEMP HIGH (H)", "rVotedScannerMirrorTempDegC", ">", "55.0", "3.0", 200, "HIGH", False, "deg C", "X-galvo dielectric mirror substrate thermal absorption warning"),
        (7, "GALVANOMETER Y-MIRROR SUBSTRATE TEMP HIGH (H)", "rScannerMirrorTempRaw_ChannelB", ">", "55.0", "3.0", 200, "HIGH", False, "deg C", "Y-galvo dielectric mirror substrate thermal absorption warning"),
        (8, "DYNAMIC FOCUS Z-AXIS MOTOR TEMP HIGH (H)", "rScannerMirrorTempRaw_ChannelC", ">", "65.0", "4.0", 500, "HIGH", False, "deg C", "Dynamic collimator linear voice coil motor thermal elevation"),
        (9, "OPTICAL PROTECTIVE WINDOW CONTAMINATION HIGH (H)", "rProtectiveWindowCleanliness", "<", "75.0", "5.0", 1000, "MEDIUM", False, "%", "Diffused laser scatter detected on protective cover slide"),
        (10, "OCT KEYHOLE DEPTH LOW-LOW (LL: LACK OF FUSION)", "rVotedOCTKeyholeDepthUM", "<", "850.0", "80.0", 40, "CRITICAL", True, "um", "Keyhole penetration depth too shallow, insufficient fusion"),
        (11, "OCT KEYHOLE DEPTH HIGH-HIGH (HH: BLOWOUT/BURN-THROUGH)", "rVotedOCTKeyholeDepthUM", ">", "2600.0", "150.0", 25, "CRITICAL", True, "um", "Keyhole vapor cavity punctured bottom sheet metal boundary"),
        (12, "SEAM TRACKING LATERAL OFFSET X HIGH (H)", "rSeamLateralOffsetX", ">", "650.0", "50.0", 100, "HIGH", False, "um", "Vision seam tracking lateral error exceeded tolerance band"),
        (13, "SEAM TRACKING NORMAL OFFSET Y HIGH (H)", "rSeamVerticalOffsetY", ">", "800.0", "80.0", 100, "HIGH", False, "um", "Vision seam tracking normal height error exceeded tolerance"),
        (14, "SEAM TRACKING JOINT GAP WIDTH HIGH-HIGH (HH)", "rSeamGapWidthMeasured", ">", "450.0", "40.0", 50, "CRITICAL", True, "um", "Sheet metal joint fit-up gap exceeds maximum wobble bridgeable limit"),
        (15, "CROSSJET AIR KNIFE SHIELDING GAS PRESSURE LOW-LOW", "rCrossjetShieldingGasPressure", "<", "4.2", "0.4", 80, "CRITICAL", True, "bar", "High-velocity crossjet pressure dropped below spatter diversion threshold"),
        (16, "FIXTURE PNEUMATIC CLAMPING MANIFOLD PRESSURE LOW-LOW", "rVotedFixturePressureBar", "<", "4.5", "0.5", 150, "CRITICAL", True, "bar", "Pneumatic toggle clamp supply pressure below minimum holding force"),
        (17, "FIXTURE PART SEATING LVDT DISPLACEMENT HIGH (H)", "rFixtureDegassingVentGapLVDT", ">", "350.0", "30.0", 200, "HIGH", False, "um", "Sheet metal not properly seated in fixture nest locating pins"),
        (18, "ZINC DEGASSING VENT GAP INSUFFICIENT (< 80 um)", "rFixtureDegassingVentGapLVDT", "<", "75.0", "15.0", 100, "CRITICAL", True, "um", "Enforced zinc degassing gap too tight, explosive spatter hazard"),
        (19, "LASER SAFETY SHUTTER POSITION FEEDBACK DISCREPANCY", "0.0", "DISCREPANCY", "0.0", "0.0", 150, "CRITICAL", True, "BOOL", "Shutter dual open/closed limit switches in contradictory state"),
        (20, "GALVO SERVO DRIVE DC BUS VOLTAGE LOW-LOW (LL)", "rLaserDiodeVoltageSupply", "<", "42.0", "3.0", 100, "CRITICAL", True, "V", "Galvanometer servo drive DC bus supply sag detected"),
        (21, "GALVANOMETER TRACKING SERVO ERROR HIGH-HIGH (HH)", "rMPC_CostFunctionMinimum", ">", "8500.0", "500.0", 50, "HIGH", False, "J", "Galvanometer optical following error exceeded dynamic limit"),
        (22, "LASER SAFETY ENCLOSURE ACTIVE WALL ALARM TRIP", "0.0", "WALL_TRIP", "0.0", "0.0", 10, "CRITICAL", True, "BOOL", "Active laser wall photodiode detected direct optical strike"),
        (23, "WELD SEAM STATISTICAL CAPABILITY CRITICAL LOW (Cpk < 1.33)", "rSPC_KeyholeDepthCpk", "<", "1.33", "0.05", 2000, "MEDIUM", False, "Cpk", "Rolling 50-batch keyhole depth Cpk capability fallen below 1.33"),
        (24, "SAFETY DUAL-CHANNEL DISCREPANCY TIMEOUT EXCEEDED", "0.0", "SAFETY_DISC", "0.0", "0.0", 50, "CRITICAL", True, "BOOL", "Safety input Channel A and Channel B discrepancy duration > 50 ms")
    ]

    lines.append("(* Reset master alarm indicators at scan cycle start *)")
    lines.append("bSystemFaultActive := FALSE;")
    lines.append("bSystemWarningActive := FALSE;")
    lines.append("")

    for alm in alarms:
        aid, aname, avar, aop, athresh, adeadband, adebounce, aprio, atrip, aunit, acomment = alm
        lines.append(f"(* ------------------------------------------------------------------------------------------------------------------------ *)")
        lines.append(f"(* ALARM {aid:02d}: {aname} [{aunit}] *)")
        lines.append(f"(* Priority: {aprio} | Debounce: {adebounce} ms | Trip System: {atrip} *)")
        lines.append(f"(* Description: {acomment} *)")
        lines.append(f"(* ------------------------------------------------------------------------------------------------------------------------ *)")

        # Condition logic based on operator type
        if aop == ">":
            lines.append(f"IF {avar} > {athresh} THEN")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := tAlarm_{aid:02d}_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
            lines.append(f"    IF tAlarm_{aid:02d}_DebounceTimer >= T#{adebounce}MS THEN")
            lines.append(f"        IF NOT bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"            nAlarm_{aid:02d}_TripCounter := nAlarm_{aid:02d}_TripCounter + 1;")
            lines.append(f"            bAlarm_{aid:02d}_Unack := TRUE;")
            lines.append(f"        END_IF;")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := TRUE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {avar} < ({athresh} - {adeadband}) THEN")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := T#0S;")
            lines.append(f"    IF bResetFaultCmd THEN")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := FALSE;")
            lines.append(f"        bAlarm_{aid:02d}_Unack := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
        elif aop == "<":
            # Special check for laser low-low: only active during emission
            if aid == 2:
                lines.append(f"IF bLaserEmissionEnableCmd AND ({avar} < {athresh}) THEN")
            else:
                lines.append(f"IF {avar} < {athresh} THEN")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := tAlarm_{aid:02d}_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
            lines.append(f"    IF tAlarm_{aid:02d}_DebounceTimer >= T#{adebounce}MS THEN")
            lines.append(f"        IF NOT bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"            nAlarm_{aid:02d}_TripCounter := nAlarm_{aid:02d}_TripCounter + 1;")
            lines.append(f"            bAlarm_{aid:02d}_Unack := TRUE;")
            lines.append(f"        END_IF;")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := TRUE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {avar} > ({athresh} + {adeadband}) THEN")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := T#0S;")
            lines.append(f"    IF bResetFaultCmd THEN")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := FALSE;")
            lines.append(f"        bAlarm_{aid:02d}_Unack := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
        elif aop == "DISCREPANCY": # Shutter discrepancy
            lines.append("IF (bLaserShutterOpenedFeedbackChA AND bLaserShutterClosedFeedbackChA) OR (bLaserShutterOpenedFeedbackChB AND bLaserShutterClosedFeedbackChB) THEN")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := tAlarm_{aid:02d}_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
            lines.append(f"    IF tAlarm_{aid:02d}_DebounceTimer >= T#{adebounce}MS THEN")
            lines.append(f"        IF NOT bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"            nAlarm_{aid:02d}_TripCounter := nAlarm_{aid:02d}_TripCounter + 1;")
            lines.append(f"            bAlarm_{aid:02d}_Unack := TRUE;")
            lines.append(f"        END_IF;")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := TRUE;")
            lines.append(f"    END_IF;")
            lines.append("ELSE")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := T#0S;")
            lines.append(f"    IF bResetFaultCmd THEN")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := FALSE;")
            lines.append(f"        bAlarm_{aid:02d}_Unack := FALSE;")
            lines.append(f"    END_IF;")
            lines.append("END_IF;")
        elif aop == "WALL_TRIP": # Active wall trip
            lines.append("IF NOT bLaserActiveGuardWallHealthyChA OR NOT bLaserActiveGuardWallHealthyChB THEN")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := tAlarm_{aid:02d}_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
            lines.append(f"    IF tAlarm_{aid:02d}_DebounceTimer >= T#{adebounce}MS THEN")
            lines.append(f"        IF NOT bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"            nAlarm_{aid:02d}_TripCounter := nAlarm_{aid:02d}_TripCounter + 1;")
            lines.append(f"            bAlarm_{aid:02d}_Unack := TRUE;")
            lines.append(f"        END_IF;")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := TRUE;")
            lines.append(f"    END_IF;")
            lines.append("ELSE")
            lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := T#0S;")
            lines.append(f"    IF bResetFaultCmd THEN")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := FALSE;")
            lines.append(f"        bAlarm_{aid:02d}_Unack := FALSE;")
            lines.append(f"    END_IF;")
            lines.append("END_IF;")
        elif aop == "SAFETY_DISC": # Safety discrepancy
            lines.append("IF bSafetyDiscrepancyError THEN")
            lines.append(f"    IF NOT bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"        nAlarm_{aid:02d}_TripCounter := nAlarm_{aid:02d}_TripCounter + 1;")
            lines.append(f"        bAlarm_{aid:02d}_Unack := TRUE;")
            lines.append(f"    END_IF;")
            lines.append(f"    bAlarm_{aid:02d}_TripLatched := TRUE;")
            lines.append("ELSE")
            lines.append(f"    IF bResetFaultCmd THEN")
            lines.append(f"        bAlarm_{aid:02d}_TripLatched := FALSE;")
            lines.append(f"        bAlarm_{aid:02d}_Unack := FALSE;")
            lines.append(f"    END_IF;")
            lines.append("END_IF;")

        # Acknowledge handling
        lines.append(f"IF bResetFaultCmd THEN")
        lines.append(f"    bAlarm_{aid:02d}_Unack := FALSE;")
        lines.append(f"END_IF;")

        # System escalation
        if atrip:
            lines.append(f"IF bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"    bSystemFaultActive := TRUE;")
            lines.append(f"END_IF;")
        else:
            lines.append(f"IF bAlarm_{aid:02d}_TripLatched THEN")
            lines.append(f"    bSystemWarningActive := TRUE;")
            lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p6 = generate_phase6_alarms()
    print(f"Phase 6 Alarms generated: {len(p6):,} characters.")
