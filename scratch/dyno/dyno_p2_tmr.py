#!/usr/bin/env python3
"""
scratch/dyno/dyno_p2_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
5 Sensor Triads:
1. Dynamometer Main Shaft Torque Flange (ChA, ChB, ChC [Nm])
2. Crankshaft Optical Quadrature Encoders (ChA, ChB, ChC [deg])
3. Engine Main Oil Gallery Pressure Transducers (ChA, ChB, ChC [bar])
4. Dynamometer Servo Motor Speed Resolvers (ChA, ChB, ChC [rpm])
5. Intake Manifold Absolute Pressure (MAP) Transducers (ChA, ChB, ChC [mbar])
"""

def generate_phase1_tmr():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & DEGRADATION      *)")
    lines.append("(* ISO 13849-1 CATEGORY 4 / IEC 62061 SIL 3 ARCHITECTURE FOR 5 CRITICAL TEST TRANSDUCERS    *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    triads = [
        {
            "name": "Dynamometer Main Shaft Torque Flange",
            "tag": "Torque",
            "unit": "Nm",
            "chA": "rTorqueFlange_ChA",
            "chB": "rTorqueFlange_ChB",
            "chC": "rTorqueFlange_ChC",
            "healthA": "bTorqueHealth_ChA",
            "healthB": "bTorqueHealth_ChB",
            "healthC": "bTorqueHealth_ChC",
            "voted": "rVoted_TorqueFlange_Nm",
            "timerAB": "tDiscrepancyTimer_Torque_AB",
            "timerBC": "tDiscrepancyTimer_Torque_BC",
            "timerCA": "tDiscrepancyTimer_Torque_CA",
            "faultA": "bTorque_ChA_Fault",
            "faultB": "bTorque_ChB_Fault",
            "faultC": "bTorque_ChC_Fault",
            "mode": "iTorque_DegradationMode",
            "tol": 5.0,
            "maxTime": 40,
            "fallback": "0.0"
        },
        {
            "name": "Crankshaft Optical Quadrature Angle Encoder",
            "tag": "Angle",
            "unit": "deg",
            "chA": "rCrankAngle_ChA",
            "chB": "rCrankAngle_ChB",
            "chC": "rCrankAngle_ChC",
            "healthA": "bEncoderHealth_ChA",
            "healthB": "bEncoderHealth_ChB",
            "healthC": "bEncoderHealth_ChC",
            "voted": "rVoted_CrankAngle_deg",
            "timerAB": "tDiscrepancyTimer_Angle_AB",
            "timerBC": "tDiscrepancyTimer_Angle_BC",
            "timerCA": "tDiscrepancyTimer_Angle_CA",
            "faultA": "bAngle_ChA_Fault",
            "faultB": "bAngle_ChB_Fault",
            "faultC": "bAngle_ChC_Fault",
            "mode": "iAngle_DegradationMode",
            "tol": 0.5,
            "maxTime": 25,
            "fallback": "0.0"
        },
        {
            "name": "Engine Main Lubrication Oil Gallery Pressure",
            "tag": "Oil",
            "unit": "bar",
            "chA": "rOilGalleryPress_ChA",
            "chB": "rOilGalleryPress_ChB",
            "chC": "rOilGalleryPress_ChC",
            "healthA": "bOilPressHealth_ChA",
            "healthB": "bOilPressHealth_ChB",
            "healthC": "bOilPressHealth_ChC",
            "voted": "rVoted_OilGalleryPress_bar",
            "timerAB": "tDiscrepancyTimer_Oil_AB",
            "timerBC": "tDiscrepancyTimer_Oil_BC",
            "timerCA": "tDiscrepancyTimer_Oil_CA",
            "faultA": "bOil_ChA_Fault",
            "faultB": "bOil_ChB_Fault",
            "faultC": "bOil_ChC_Fault",
            "mode": "iOil_DegradationMode",
            "tol": 0.25,
            "maxTime": 50,
            "fallback": "0.0"
        },
        {
            "name": "Dynamometer Servo Motor Speed Resolver",
            "tag": "Speed",
            "unit": "rpm",
            "chA": "rDynoSpeed_ChA",
            "chB": "rDynoSpeed_ChB",
            "chC": "rDynoSpeed_ChC",
            "healthA": "bDynoSpeedHealth_ChA",
            "healthB": "bDynoSpeedHealth_ChB",
            "healthC": "bDynoSpeedHealth_ChC",
            "voted": "rVoted_DynoSpeed_RPM",
            "timerAB": "tDiscrepancyTimer_Speed_AB",
            "timerBC": "tDiscrepancyTimer_Speed_BC",
            "timerCA": "tDiscrepancyTimer_Speed_CA",
            "faultA": "bSpeed_ChA_Fault",
            "faultB": "bSpeed_ChB_Fault",
            "faultC": "bSpeed_ChC_Fault",
            "mode": "iSpeed_DegradationMode",
            "tol": 15.0,
            "maxTime": 30,
            "fallback": "0.0"
        },
        {
            "name": "Intake Manifold Absolute Pressure (MAP)",
            "tag": "MAP",
            "unit": "mbar",
            "chA": "rIntakeManifoldPress_ChA",
            "chB": "rIntakeManifoldPress_ChB",
            "chC": "rIntakeManifoldPress_ChC",
            "healthA": "bManifoldHealth_ChA",
            "healthB": "bManifoldHealth_ChB",
            "healthC": "bManifoldHealth_ChC",
            "voted": "rVoted_IntakeManifold_mbar",
            "timerAB": "tDiscrepancyTimer_MAP_AB",
            "timerBC": "tDiscrepancyTimer_MAP_BC",
            "timerCA": "tDiscrepancyTimer_MAP_CA",
            "faultA": "bMAP_ChA_Fault",
            "faultB": "bMAP_ChB_Fault",
            "faultC": "bMAP_ChC_Fault",
            "mode": "iMAP_DegradationMode",
            "tol": 35.0,
            "maxTime": 60,
            "fallback": "1013.25"
        }
    ]

    for idx, t in enumerate(triads, 1):
        lines.append(f"(* --------------------------------------------------------------------------------------- *)")
        lines.append(f"(* SENSOR TRIAD {idx}: {t['name'].upper()} [{t['unit']}] *)")
        lines.append(f"(* --------------------------------------------------------------------------------------- *)")
        
        # 1. Hardware health check
        lines.append(f"IF NOT {t['healthA']} THEN")
        lines.append(f"    {t['faultA']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['healthB']} THEN")
        lines.append(f"    {t['faultB']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['healthC']} THEN")
        lines.append(f"    {t['faultC']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # 2. Pairwise discrepancy timers
        lines.append(f"(* Pairwise Discrepancy Monitoring: Threshold = {t['tol']} {t['unit']}, Cutoff = {t['maxTime']} ms *)")
        lines.append(f"IF ABS({t['chA']} - {t['chB']}) > {t['tol']} THEN")
        lines.append(f"    {t['timerAB']} := {t['timerAB']} + T#1MS;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timerAB']} := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        
        lines.append(f"IF ABS({t['chB']} - {t['chC']}) > {t['tol']} THEN")
        lines.append(f"    {t['timerBC']} := {t['timerBC']} + T#1MS;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timerBC']} := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF ABS({t['chC']} - {t['chA']}) > {t['tol']} THEN")
        lines.append(f"    {t['timerCA']} := {t['timerCA']} + T#1MS;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timerCA']} := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")

        # 3. Fault isolation based on discrepancy timers
        lines.append(f"(* Discrepancy Fault Isolation *)")
        lines.append(f"IF ({t['timerAB']} >= T#{t['maxTime']}MS) AND ({t['timerCA']} >= T#{t['maxTime']}MS) THEN")
        lines.append(f"    {t['faultA']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['timerAB']} >= T#{t['maxTime']}MS) AND ({t['timerBC']} >= T#{t['maxTime']}MS) THEN")
        lines.append(f"    {t['faultB']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['timerBC']} >= T#{t['maxTime']}MS) AND ({t['timerCA']} >= T#{t['maxTime']}MS) THEN")
        lines.append(f"    {t['faultC']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # 4. Voting & Degradation Logic
        lines.append(f"(* Dynamic 2oo3 -> 1oo2 -> Fail-Safe Degradation Voting *)")
        lines.append(f"IF (NOT {t['faultA']}) AND (NOT {t['faultB']}) AND (NOT {t['faultC']}) THEN")
        lines.append(f"    (* Mode 0: All 3 Channels Healthy — True Mid-Value Median Selection *)")
        lines.append(f"    {t['mode']} := 0;")
        lines.append(f"    IF (({t['chA']} <= {t['chB']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chC']} <= {t['chB']}) AND ({t['chB']} <= {t['chA']})) THEN")
        lines.append(f"        {t['voted']} := {t['chB']};")
        lines.append(f"    ELSIF (({t['chB']} <= {t['chA']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chC']} <= {t['chA']}) AND ({t['chA']} <= {t['chB']})) THEN")
        lines.append(f"        {t['voted']} := {t['chA']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['voted']} := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF (NOT {t['faultA']}) AND (NOT {t['faultB']}) THEN")
        lines.append(f"    (* Mode 1A: Channel C Faulty — 1oo2 Dual Redundant Mean of A & B *)")
        lines.append(f"    {t['mode']} := 1;")
        lines.append(f"    {t['voted']} := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"ELSIF (NOT {t['faultB']}) AND (NOT {t['faultC']}) THEN")
        lines.append(f"    (* Mode 1B: Channel A Faulty — 1oo2 Dual Redundant Mean of B & C *)")
        lines.append(f"    {t['mode']} := 1;")
        lines.append(f"    {t['voted']} := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"ELSIF (NOT {t['faultA']}) AND (NOT {t['faultC']}) THEN")
        lines.append(f"    (* Mode 1C: Channel B Faulty — 1oo2 Dual Redundant Mean of A & C *)")
        lines.append(f"    {t['mode']} := 1;")
        lines.append(f"    {t['voted']} := 0.5 * ({t['chA']} + {t['chC']});")
        lines.append(f"ELSIF NOT {t['faultA']} THEN")
        lines.append(f"    (* Mode 2A: Channels B & C Faulty — Single Channel A Fallback *)")
        lines.append(f"    {t['mode']} := 2;")
        lines.append(f"    {t['voted']} := {t['chA']};")
        lines.append(f"ELSIF NOT {t['faultB']} THEN")
        lines.append(f"    (* Mode 2B: Channels A & C Faulty — Single Channel B Fallback *)")
        lines.append(f"    {t['mode']} := 2;")
        lines.append(f"    {t['voted']} := {t['chB']};")
        lines.append(f"ELSIF NOT {t['faultC']} THEN")
        lines.append(f"    (* Mode 2C: Channels A & B Faulty — Single Channel C Fallback *)")
        lines.append(f"    {t['mode']} := 2;")
        lines.append(f"    {t['voted']} := {t['chC']};")
        lines.append(f"ELSE")
        lines.append(f"    (* Mode 3: All Channels Tripped — Strict Fail-Safe Lockout *)")
        lines.append(f"    {t['mode']} := 3;")
        lines.append(f"    {t['voted']} := {t['fallback']};")
        lines.append(f"    bCriticalSafetyTrip := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase1_tmr()
    print(f"Phase 1 TMR generated: {len(content):,} chars, {len(content.splitlines()):,} lines")
