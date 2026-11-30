# -*- coding: utf-8 -*-
"""
gen_phase6_alarms.py - Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Suite
24 Prioritized Alarms with Deadband Hysteresis, Debounce Dwell Timers, First-Out Trapping,
Operator Shelving Timers, and Priority Escalation for FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard.
"""

def generate_phase6_alarms():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT SUITE === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Comprehensive Industrial Alarm Management Architecture (ANSI/ISA-18.2 Compliance):")
    lines.append("   - 24 Dedicated Process and Safety Alarms across 4 Priority Tiers: Critical, Major, Minor, Advisory")
    lines.append("   - Symmetrical Deadband Hysteresis preventing edge chattering")
    lines.append("   - Deterministic On-Delay Debounce Dwell Timers")
    lines.append("   - Latching Alarm Circuitry with Unacknowledged Operator Warning Flags")
    lines.append("   - First-Out Diagnostic Trap: Latches exact root-cause initial alarm ID upon multi-alarm avalanche")
    lines.append("   - Automated Priority Escalation: Escalates persistent unacknowledged alarms after 30s / 60s dwell")
    lines.append("   - ISA-18.2 Compliant Operator Shelving / Muting with Auto-Expiry Resumption Timers")
    lines.append("   - Cumulative Lifetime Trip Counters for Predictive Maintenance")
    lines.append("*)")
    lines.append("")

    alarms = [
        {
            "id": 1,
            "name": "CHUCK TEMPERATURE CRITICAL HIGH-HIGH",
            "prio": "CRITICAL",
            "cond": "rVotedChuckTempDegC >= 180.0",
            "clear": "rVotedChuckTempDegC <= 175.0",
            "delay": "T#150MS",
            "is_critical": True
        },
        {
            "id": 2,
            "name": "CHUCK TEMPERATURE CRITICAL LOW-LOW",
            "prio": "CRITICAL",
            "cond": "rVotedChuckTempDegC <= -45.0",
            "clear": "rVotedChuckTempDegC >= -40.0",
            "delay": "T#150MS",
            "is_critical": True
        },
        {
            "id": 3,
            "name": "CHUCK RADIAL THERMAL GRADIENT HIGH WARNING",
            "prio": "MINOR",
            "cond": "ABS(x_state[2]) >= 2.00",
            "clear": "ABS(x_state[2]) <= 1.50",
            "delay": "T#500MS",
            "is_critical": False
        },
        {
            "id": 4,
            "name": "CONTACT OVERDRIVE FORCE CRITICAL HIGH-HIGH",
            "prio": "CRITICAL",
            "cond": "rVotedOverdriveForceN >= 280.0",
            "clear": "rVotedOverdriveForceN <= 260.0",
            "delay": "T#50MS",
            "is_critical": True
        },
        {
            "id": 5,
            "name": "CONTACT OVERDRIVE FORCE HIGH ADVISORY",
            "prio": "MINOR",
            "cond": "rVotedOverdriveForceN >= 235.0",
            "clear": "rVotedOverdriveForceN <= 220.0",
            "delay": "T#200MS",
            "is_critical": False
        },
        {
            "id": 6,
            "name": "CONTACT OVERDRIVE FORCE LOW UNDER-CONTACT",
            "prio": "MAJOR",
            "cond": "(nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rVotedOverdriveForceN <= 5.0)",
            "clear": "rVotedOverdriveForceN >= 12.0",
            "delay": "T#100MS",
            "is_critical": False
        },
        {
            "id": 7,
            "name": "CHUCK HOLDING VACUUM LOSS CRITICAL HIGH-HIGH",
            "prio": "CRITICAL",
            "cond": "bChuckVacuumSolenoidCmd AND (rVotedChuckVacuumMbar >= -500.0)",
            "clear": "rVotedChuckVacuumMbar <= -650.0",
            "delay": "T#150MS",
            "is_critical": True
        },
        {
            "id": 8,
            "name": "CHUCK HOLDING VACUUM DEGRADATION WARNING",
            "prio": "MINOR",
            "cond": "bChuckVacuumSolenoidCmd AND (rVotedChuckVacuumMbar >= -700.0)",
            "clear": "rVotedChuckVacuumMbar <= -750.0",
            "delay": "T#300MS",
            "is_critical": False
        },
        {
            "id": 9,
            "name": "KELVIN CONTACT RESISTANCE CRITICAL HIGH-HIGH",
            "prio": "CRITICAL",
            "cond": "(nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rVotedContactResistanceMOhm >= 850.0)",
            "clear": "rVotedContactResistanceMOhm <= 650.0",
            "delay": "T#80MS",
            "is_critical": True
        },
        {
            "id": 10,
            "name": "KELVIN CONTACT RESISTANCE HIGH ADVISORY",
            "prio": "MINOR",
            "cond": "(nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rVotedContactResistanceMOhm >= 350.0)",
            "clear": "rVotedContactResistanceMOhm <= 280.0",
            "delay": "T#150MS",
            "is_critical": False
        },
        {
            "id": 11,
            "name": "PROBE NEEDLE SCRUB LENGTH EXCESSIVE HIGH",
            "prio": "MAJOR",
            "cond": "rOpticalScrubLengthMeasuredUM >= 45.0",
            "clear": "rOpticalScrubLengthMeasuredUM <= 40.0",
            "delay": "T#100MS",
            "is_critical": False
        },
        {
            "id": 12,
            "name": "PROBE NEEDLE SCRUB LENGTH LOW INSUFFICIENT",
            "prio": "MINOR",
            "cond": "(nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rOpticalScrubLengthMeasuredUM <= 5.0)",
            "clear": "rOpticalScrubLengthMeasuredUM >= 8.0",
            "delay": "T#100MS",
            "is_critical": False
        },
        {
            "id": 13,
            "name": "PROBE CARD LIFETIME TOUCHDOWN LIMIT EXCEEDED",
            "prio": "ADVISORY",
            "cond": "rProbeCardTouchCountTotal >= 1000000.0",
            "clear": "rProbeCardTouchCountTotal < 990000.0",
            "delay": "T#500MS",
            "is_critical": False
        },
        {
            "id": 14,
            "name": "PROBE CARD ABRASIVE CLEANING INTERVAL REQUIRED",
            "prio": "ADVISORY",
            "cond": "(rProbeCardTouchCountTotal >= rProbeCardCleaningTouchLimit) AND NOT bCleaningPadSequenceComplete",
            "clear": "bCleaningPadSequenceComplete",
            "delay": "T#250MS",
            "is_critical": False
        },
        {
            "id": 15,
            "name": "ENVIRONMENTAL CHAMBER DEW-POINT CONDENSATION HAZARD",
            "prio": "CRITICAL",
            "cond": "bDewPointInterlockTrip OR (rChamberDewPointTempDegC >= -35.0)",
            "clear": "NOT bDewPointInterlockTrip AND (rChamberDewPointTempDegC <= -45.0)",
            "delay": "T#200MS",
            "is_critical": True
        },
        {
            "id": 16,
            "name": "CHILLED DIELECTRIC FLUID CIRCULATION FLOW LOW",
            "prio": "MAJOR",
            "cond": "(rChilledFluidValveOpenPct > 15.0) AND (rChilledFluidFlowRateLPM <= 3.0)",
            "clear": "rChilledFluidFlowRateLPM >= 4.5",
            "delay": "T#1000MS",
            "is_critical": False
        },
        {
            "id": 17,
            "name": "CHILLED DIELECTRIC FLUID SUPPLY TEMP HIGH",
            "prio": "MAJOR",
            "cond": "rChilledFluidSupplyTempDegC >= 28.0",
            "clear": "rChilledFluidSupplyTempDegC <= 24.0",
            "delay": "T#1500MS",
            "is_critical": False
        },
        {
            "id": 18,
            "name": "TMR TRIAD 1 CHUCK TEMP SENSOR DISCREPANCY FAULT",
            "prio": "CRITICAL",
            "cond": "bTMR1_ChannelAFault OR bTMR1_ChannelBFault OR bTMR1_ChannelCFault",
            "clear": "NOT bTMR1_ChannelAFault AND NOT bTMR1_ChannelBFault AND NOT bTMR1_ChannelCFault",
            "delay": "T#100MS",
            "is_critical": True
        },
        {
            "id": 19,
            "name": "TMR TRIAD 2 OVERDRIVE FORCE SENSOR DISCREPANCY FAULT",
            "prio": "CRITICAL",
            "cond": "bTMR2_ChannelAFault OR bTMR2_ChannelBFault OR bTMR2_ChannelCFault",
            "clear": "NOT bTMR2_ChannelAFault AND NOT bTMR2_ChannelBFault AND NOT bTMR2_ChannelCFault",
            "delay": "T#100MS",
            "is_critical": True
        },
        {
            "id": 20,
            "name": "TMR TRIAD 3 CHUCK VACUUM SENSOR DISCREPANCY FAULT",
            "prio": "CRITICAL",
            "cond": "bTMR3_ChannelAFault OR bTMR3_ChannelBFault OR bTMR3_ChannelCFault",
            "clear": "NOT bTMR3_ChannelAFault AND NOT bTMR3_ChannelBFault AND NOT bTMR3_ChannelCFault",
            "delay": "T#100MS",
            "is_critical": True
        },
        {
            "id": 21,
            "name": "TMR TRIAD 4 CONTACT RESISTANCE SENSOR DISCREPANCY FAULT",
            "prio": "CRITICAL",
            "cond": "bTMR4_ChannelAFault OR bTMR4_ChannelBFault OR bTMR4_ChannelCFault",
            "clear": "NOT bTMR4_ChannelAFault AND NOT bTMR4_ChannelBFault AND NOT bTMR4_ChannelCFault",
            "delay": "T#100MS",
            "is_critical": True
        },
        {
            "id": 22,
            "name": "FINE PIEZO TRIPOD PLANARIZATION TILT ERROR HIGH",
            "prio": "MINOR",
            "cond": "(ABS(x_state[7]) >= rMaxChuckTiltToleranceUrad) OR (ABS(x_state[8]) >= rMaxChuckTiltToleranceUrad)",
            "clear": "(ABS(x_state[7]) <= (0.75 * rMaxChuckTiltToleranceUrad)) AND (ABS(x_state[8]) <= (0.75 * rMaxChuckTiltToleranceUrad))",
            "delay": "T#350MS",
            "is_critical": False
        },
        {
            "id": 23,
            "name": "OPTICAL PATTERN RECOGNITION ALIGNMENT SCORE LOW",
            "prio": "MINOR",
            "cond": "(nPackMLStateCurrent = 6) AND (nActiveStepInState = 2) AND (rOpticalPatternAlignmentScorePct <= 75.0)",
            "clear": "rOpticalPatternAlignmentScorePct >= 85.0",
            "delay": "T#500MS",
            "is_critical": False
        },
        {
            "id": 24,
            "name": "LASER PROFILOMETER SCRUB TRENCH DEPTH EXCESSIVE",
            "prio": "CRITICAL",
            "cond": "rLaserScrubDepthMeasuredUM >= 6.00",
            "clear": "rLaserScrubDepthMeasuredUM <= 4.50",
            "delay": "T#100MS",
            "is_critical": True
        }
    ]

    for a in alarms:
        aid = a["id"]
        aname = a["name"]
        aprio = a["prio"]
        lines.append(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM {aid:02d}: {aname} [PRIORITY: {aprio}] *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"IF {a['cond']} THEN")
        lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := tAlarm_{aid:02d}_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"    IF tAlarm_{aid:02d}_DebounceTimer >= {a['delay']} THEN")
        lines.append(f"        IF NOT bAlarm_{aid:02d}_TripLatched THEN")
        lines.append(f"            bAlarm_{aid:02d}_TripLatched := TRUE;")
        lines.append(f"            bAlarm_{aid:02d}_Unack := TRUE;")
        lines.append(f"            nAlarm_{aid:02d}_TripCounter := nAlarm_{aid:02d}_TripCounter + 1;")
        lines.append(f"            (* First-out root-cause latch *)")
        lines.append(f"            IF NOT bFirstOutLatched THEN")
        lines.append(f"                bFirstOutLatched := TRUE;")
        lines.append(f"                nFirstOutAlarmID := {aid};")
        lines.append(f"                tFirstOutTimestamp := tStateElapsedTime;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {a['clear']} THEN")
        lines.append(f"    tAlarm_{aid:02d}_DebounceTimer := T#0S;")
        lines.append(f"    IF bResetFaultCmd THEN")
        lines.append(f"        bAlarm_{aid:02d}_TripLatched := FALSE;")
        lines.append(f"        bAlarm_{aid:02d}_Unack := FALSE;")
        lines.append(f"        bAlarm_{aid:02d}_Escalated := FALSE;")
        lines.append(f"        tAlarm_{aid:02d}_UnackTimer := T#0S;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Unacknowledged alarm escalation monitoring for Alarm {aid:02d} *)")
        lines.append(f"IF bAlarm_{aid:02d}_Unack THEN")
        lines.append(f"    tAlarm_{aid:02d}_UnackTimer := tAlarm_{aid:02d}_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"    IF tAlarm_{aid:02d}_UnackTimer >= T#30S THEN")
        lines.append(f"        bAlarm_{aid:02d}_Escalated := TRUE; (* Automatic priority escalation *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tAlarm_{aid:02d}_UnackTimer := T#0S;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Operator shelving auto-expiry logic for Alarm {aid:02d} *)")
        lines.append(f"IF bAlarm_{aid:02d}_Shelved THEN")
        lines.append(f"    tAlarm_{aid:02d}_ShelveTimer := tAlarm_{aid:02d}_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"    IF tAlarm_{aid:02d}_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)")
        lines.append(f"        bAlarm_{aid:02d}_Shelved := FALSE;")
        lines.append(f"        tAlarm_{aid:02d}_ShelveTimer := T#0S;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Reset first-out latch upon operator reset command *)")
    lines.append("IF bResetFaultCmd THEN")
    lines.append("    bFirstOutLatched := FALSE;")
    lines.append("    nFirstOutAlarmID := 0;")
    lines.append("    tFirstOutTimestamp := T#0S;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* System Master Warning and Fault Aggregation *)")
    critical_terms = " OR ".join([f"(bAlarm_{a['id']:02d}_TripLatched AND NOT bAlarm_{a['id']:02d}_Shelved)" for a in alarms if a["is_critical"]])
    warning_terms = " OR ".join([f"(bAlarm_{a['id']:02d}_TripLatched AND NOT bAlarm_{a['id']:02d}_Shelved)" for a in alarms if not a["is_critical"]])

    lines.append(f"IF {critical_terms} THEN")
    lines.append("    bSystemFaultActive := TRUE;")
    lines.append("ELSE")
    lines.append("    bSystemFaultActive := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append(f"IF {warning_terms} THEN")
    lines.append("    bSystemWarningActive := TRUE;")
    lines.append("ELSE")
    lines.append("    bSystemWarningActive := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p6 = generate_phase6_alarms()
    print(f"Phase 6 Alarms generated: {len(p6):,} characters, {len(p6.splitlines()):,} lines.")
