#!/usr/bin/env python3
"""
scratch/transmission/trans_p2_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.

5 Sensor Triads:
1. Input Shaft High-Speed Optical Resolvers (-16000..16000 rpm)
2. Dyno 1 Left Axle Dynamic Torque Flanges (-2500..2500 Nm)
3. Dyno 2 Right Axle Dynamic Torque Flanges (-2500..2500 Nm)
4. Transmission Sump Oil Temperature Pt100 RTDs (-20..150 deg C)
5. Main Line Hydraulic Pressure Transducers (0..40 bar)
"""

def generate_phase1_tmr():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & DEGRADATION      *)")
    lines.append("(* ISO 13849-1 CATEGORY 4 / IEC 62061 SIL 3 ARCHITECTURE ACROSS 5 MISSION-CRITICAL TRIADS    *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    triads = [
        {
            "name": "Triad 1: Input Shaft High-Speed Optical Resolvers",
            "desc": "Input Shaft Motoring/Regenerative Speed Sensing Triad [rpm]",
            "unit": "rpm",
            "chA": "rInputShaftSpeed_ChA",
            "chB": "rInputShaftSpeed_ChB",
            "chC": "rInputShaftSpeed_ChC",
            "healthA": "bInputSpeedHealth_ChA",
            "healthB": "bInputSpeedHealth_ChB",
            "healthC": "bInputSpeedHealth_ChC",
            "devAB": "rDev_Speed_AB",
            "devBC": "rDev_Speed_BC",
            "devCA": "rDev_Speed_CA",
            "timerAB": "tTimer_SpeedDiscrepancy_AB",
            "timerBC": "tTimer_SpeedDiscrepancy_BC",
            "timerCA": "tTimer_SpeedDiscrepancy_CA",
            "faultA": "bFault_Speed_ChA",
            "faultB": "bFault_Speed_ChB",
            "faultC": "bFault_Speed_ChC",
            "mode": "diDegradationMode_Speed",
            "voted": "rVoted_InputShaftSpeed_RPM",
            "tol": "18.0",
            "maxTimer": "T#50ms",
            "fallback": "0.0"
        },
        {
            "name": "Triad 2: Dyno 1 Left Axle Output Torque Flanges",
            "desc": "Left Axle High-Precision Dynamic Telemetry Torque Flange Triad [Nm]",
            "unit": "Nm",
            "chA": "rDyno1_LeftTorque_ChA",
            "chB": "rDyno1_LeftTorque_ChB",
            "chC": "rDyno1_LeftTorque_ChC",
            "healthA": "bDyno1TorqueHealth_ChA",
            "healthB": "bDyno1TorqueHealth_ChB",
            "healthC": "bDyno1TorqueHealth_ChC",
            "devAB": "rDev_LeftTorque_AB",
            "devBC": "rDev_LeftTorque_BC",
            "devCA": "rDev_LeftTorque_CA",
            "timerAB": "tTimer_LeftTorqueDiscrepancy_AB",
            "timerBC": "tTimer_LeftTorqueDiscrepancy_BC",
            "timerCA": "tTimer_LeftTorqueDiscrepancy_CA",
            "faultA": "bFault_LeftTorque_ChA",
            "faultB": "bFault_LeftTorque_ChB",
            "faultC": "bFault_LeftTorque_ChC",
            "mode": "diDegradationMode_LeftTorque",
            "voted": "rVoted_Dyno1_LeftTorque_Nm",
            "tol": "12.5",
            "maxTimer": "T#40ms",
            "fallback": "0.0"
        },
        {
            "name": "Triad 3: Dyno 2 Right Axle Output Torque Flanges",
            "desc": "Right Axle High-Precision Dynamic Telemetry Torque Flange Triad [Nm]",
            "unit": "Nm",
            "chA": "rDyno2_RightTorque_ChA",
            "chB": "rDyno2_RightTorque_ChB",
            "chC": "rDyno2_RightTorque_ChC",
            "healthA": "bDyno2TorqueHealth_ChA",
            "healthB": "bDyno2TorqueHealth_ChB",
            "healthC": "bDyno2TorqueHealth_ChC",
            "devAB": "rDev_RightTorque_AB",
            "devBC": "rDev_RightTorque_BC",
            "devCA": "rDev_RightTorque_CA",
            "timerAB": "tTimer_RightTorqueDiscrepancy_AB",
            "timerBC": "tTimer_RightTorqueDiscrepancy_BC",
            "timerCA": "tTimer_RightTorqueDiscrepancy_CA",
            "faultA": "bFault_RightTorque_ChA",
            "faultB": "bFault_RightTorque_ChB",
            "faultC": "bFault_RightTorque_ChC",
            "mode": "diDegradationMode_RightTorque",
            "voted": "rVoted_Dyno2_RightTorque_Nm",
            "tol": "12.5",
            "maxTimer": "T#40ms",
            "fallback": "0.0"
        },
        {
            "name": "Triad 4: Transmission Sump Oil Temperature RTDs",
            "desc": "4-Wire Pt100 RTD Conditioning Sump Temperature Triad [deg C]",
            "unit": "deg C",
            "chA": "rOilTemp_Sump_ChA",
            "chB": "rOilTemp_Sump_ChB",
            "chC": "rOilTemp_Sump_ChC",
            "healthA": "bOilTempHealth_ChA",
            "healthB": "bOilTempHealth_ChB",
            "healthC": "bOilTempHealth_ChC",
            "devAB": "rDev_OilTemp_AB",
            "devBC": "rDev_OilTemp_BC",
            "devCA": "rDev_OilTemp_CA",
            "timerAB": "tTimer_OilTempDiscrepancy_AB",
            "timerBC": "tTimer_OilTempDiscrepancy_BC",
            "timerCA": "tTimer_OilTempDiscrepancy_CA",
            "faultA": "bFault_OilTemp_ChA",
            "faultB": "bFault_OilTemp_ChB",
            "faultC": "bFault_OilTemp_ChC",
            "mode": "diDegradationMode_OilTemp",
            "voted": "rVoted_OilTemp_Sump_degC",
            "tol": "1.25",
            "maxTimer": "T#250ms",
            "fallback": "80.0"
        },
        {
            "name": "Triad 5: Main Line Hydraulic Pressure Transducers",
            "desc": "Electro-Proportional Main Circuit Hydraulic Line Pressure Triad [bar]",
            "unit": "bar",
            "chA": "rMainLinePress_ChA",
            "chB": "rMainLinePress_ChB",
            "chC": "rMainLinePress_ChC",
            "healthA": "bMainLinePressHealth_ChA",
            "healthB": "bMainLinePressHealth_ChB",
            "healthC": "bMainLinePressHealth_ChC",
            "devAB": "rDev_MainLinePress_AB",
            "devBC": "rDev_MainLinePress_BC",
            "devCA": "rDev_MainLinePress_CA",
            "timerAB": "tTimer_MainLineDiscrepancy_AB",
            "timerBC": "tTimer_MainLineDiscrepancy_BC",
            "timerCA": "tTimer_MainLineDiscrepancy_CA",
            "faultA": "bFault_MainLinePress_ChA",
            "faultB": "bFault_MainLinePress_ChB",
            "faultC": "bFault_MainLinePress_ChC",
            "mode": "diDegradationMode_MainLine",
            "voted": "rVoted_MainLinePress_bar",
            "tol": "0.95",
            "maxTimer": "T#50ms",
            "fallback": "0.0"
        }
    ]

    for idx, t in enumerate(triads, 1):
        lines.append(f"(* --------------------------------------------------------------------------------------- *)")
        lines.append(f"(* SECTION 1.{idx}: {t['name'].upper()} *)")
        lines.append(f"(* {t['desc']} *)")
        lines.append(f"(* --------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1.{idx}.1: Calculate Pairwise Absolute Channel Discrepancies [{t['unit']}] *)")
        lines.append(f"{t['devAB']} := ABS({t['chA']} - {t['chB']});")
        lines.append(f"{t['devBC']} := ABS({t['chB']} - {t['chC']});")
        lines.append(f"{t['devCA']} := ABS({t['chC']} - {t['chA']});")
        lines.append("")

        lines.append(f"(* Step 1.{idx}.2: Cross-Channel Persistent Discrepancy Debounce Timers *)")
        lines.append(f"IF ({t['devAB']} > {t['tol']}) THEN")
        lines.append(f"    {t['timerAB']} := {t['timerAB']} + T#1ms;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timerAB']} := T#0ms;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF ({t['devBC']} > {t['tol']}) THEN")
        lines.append(f"    {t['timerBC']} := {t['timerBC']} + T#1ms;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timerBC']} := T#0ms;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF ({t['devCA']} > {t['tol']}) THEN")
        lines.append(f"    {t['timerCA']} := {t['timerCA']} + T#1ms;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timerCA']} := T#0ms;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.{idx}.3: Individual Channel Discrepancy Fault Detection & Hardware Health *)")
        lines.append(f"IF (NOT {t['healthA']}) OR (({t['timerAB']} >= {t['maxTimer']}) AND ({t['timerCA']} >= {t['maxTimer']})) THEN")
        lines.append(f"    {t['faultA']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF (NOT {t['healthB']}) OR (({t['timerAB']} >= {t['maxTimer']}) AND ({t['timerBC']} >= {t['maxTimer']})) THEN")
        lines.append(f"    {t['faultB']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF (NOT {t['healthC']}) OR (({t['timerBC']} >= {t['maxTimer']}) AND ({t['timerCA']} >= {t['maxTimer']})) THEN")
        lines.append(f"    {t['faultC']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.{idx}.4: Bumpless Degradation Logic & Median 2oo3 Voting Structure *)")
        lines.append(f"IF (NOT {t['faultA']}) AND (NOT {t['faultB']}) AND (NOT {t['faultC']}) THEN")
        lines.append(f"    (* Mode 3: 3oo3 Healthy — Deterministic Mid-Value Selection *)")
        lines.append(f"    {t['mode']} := 3;")
        lines.append(f"    IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} >= {t['chC']}) AND ({t['chA']} <= {t['chB']})) THEN")
        lines.append(f"        {t['voted']} := {t['chA']};")
        lines.append(f"    ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} >= {t['chC']}) AND ({t['chB']} <= {t['chA']})) THEN")
        lines.append(f"        {t['voted']} := {t['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['voted']} := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF (NOT {t['faultA']}) AND (NOT {t['faultB']}) THEN")
        lines.append(f"    (* Mode 2A: Channel C Discrepant — Bumpless 1oo2 Dual Redundant Average of A & B *)")
        lines.append(f"    {t['mode']} := 2;")
        lines.append(f"    {t['voted']} := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"ELSIF (NOT {t['faultB']}) AND (NOT {t['faultC']}) THEN")
        lines.append(f"    (* Mode 2B: Channel A Discrepant — Bumpless 1oo2 Dual Redundant Average of B & C *)")
        lines.append(f"    {t['mode']} := 2;")
        lines.append(f"    {t['voted']} := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"ELSIF (NOT {t['faultA']}) AND (NOT {t['faultC']}) THEN")
        lines.append(f"    (* Mode 2C: Channel B Discrepant — Bumpless 1oo2 Dual Redundant Average of A & C *)")
        lines.append(f"    {t['mode']} := 2;")
        lines.append(f"    {t['voted']} := 0.5 * ({t['chA']} + {t['chC']});")
        lines.append(f"ELSIF NOT {t['faultA']} THEN")
        lines.append(f"    (* Mode 1A: Channels B & C Tripped — Degraded Single Channel A Fallback *)")
        lines.append(f"    {t['mode']} := 1;")
        lines.append(f"    {t['voted']} := {t['chA']};")
        lines.append(f"ELSIF NOT {t['faultB']} THEN")
        lines.append(f"    (* Mode 1B: Channels A & C Tripped — Degraded Single Channel B Fallback *)")
        lines.append(f"    {t['mode']} := 1;")
        lines.append(f"    {t['voted']} := {t['chB']};")
        lines.append(f"ELSIF NOT {t['faultC']} THEN")
        lines.append(f"    (* Mode 1C: Channels A & B Tripped — Degraded Single Channel C Fallback *)")
        lines.append(f"    {t['mode']} := 1;")
        lines.append(f"    {t['voted']} := {t['chC']};")
        lines.append(f"ELSE")
        lines.append(f"    (* Mode 0: All Channels Tripped — Strict Fail-Safe Lockout *)")
        lines.append(f"    {t['mode']} := 0;")
        lines.append(f"    {t['voted']} := {t['fallback']};")
        lines.append(f"    bSafetyInterlockTripped := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase1_tmr()
    print(f"trans_p2_tmr.py generated {len(content)} characters, {len(content.splitlines())} lines.")
