#!/usr/bin/env python3
"""
gen_p6_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms
for FB_Plastics_BlowMolding_MultiParison_HydraulicServo.

Covers 32 Process Channels:
1. Extrusion Melt Pressure [bar]
2. Moog Servo Mandrel Tooling Following Error [mm]
3. 5-Point Toggle Mold Clamping Tonnage [kN]
4. Mold Platen Left/Right Parallelism Skew [mm]
5. Main Blow Cavity Expansion Air Pressure [bar]
6. Carriage Shuttle Position Following Error [mm]
7. Chilled Mold Conformal Cooling Water Delta-T [deg C]
8. Hydraulic Power Unit Fluid Reservoir Temperature [deg C]
9..32. Barrel zones 1-6, manifold, melt immersion pyrometer, motor current,
       torque, thrust bearing, gear melt pump inlet, gravimetric mass flow,
       pre-blow pressure, guillotine blade temp, hydraulic pressure, fluid level,
       mold water flow, parison sag length timeout, multi-head weight imbalance,
       blow pin stroke, Cat 4 PL e discrepancy, drop bar latency, total cycle time.

Each channel evaluates:
- High-High (HH) trip with deadband hysteresis
- High (H) pre-warning with deadband hysteresis
- Low (L) pre-warning with deadband hysteresis
- Low-Low (LL) trip with deadband hysteresis
- Debounce filtering timers (TON 100 ms anti-chatter)
- Latched shutdown lockout on priority 4 trip alarms
- Operator fault acknowledge and latch clear logic.
"""

def generate_p6_alarms():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    channel_vars = [
        (1, "Extruder Melt Pressure", "bar", "rVoted_ExtruderMeltPress_bar"),
        (2, "Moog Mandrel Tooling Following Error", "mm", "rWDS_FollowingError_mm"),
        (3, "Mold Clamping Tonnage Lockup", "kN", "rVoted_ClampTonnage_kN"),
        (4, "Mold Platen Parallelism Skew", "mm", "rPlatenParallelismError_mm"),
        (5, "Main Blow Cavity Expansion Air Pressure", "bar", "rVoted_CavityBlowPress_bar"),
        (6, "Carriage Shuttle Position Following Error", "mm", "(rVoted_CarriagePos_mm - 680.0)"),
        (7, "Chilled Mold Cooling Water Delta-T", "deg C", "rMoldCool_DeltaT_Cavity_degC"),
        (8, "Hydraulic Fluid Reservoir Temperature", "deg C", "rHydOilTemperature_degC"),
        (9, "Extruder Barrel Zone 1 Feed Temperature", "deg C", "rBarrelTemp_Zone1_degC"),
        (10, "Extruder Barrel Zone 2 Compression Temp", "deg C", "rBarrelTemp_Zone2_degC"),
        (11, "Extruder Barrel Zone 3 Transition Temp", "deg C", "rBarrelTemp_Zone3_degC"),
        (12, "Extruder Barrel Zone 4 Metering 1 Temp", "deg C", "rBarrelTemp_Zone4_degC"),
        (13, "Extruder Barrel Zone 5 Metering 2 Temp", "deg C", "rBarrelTemp_Zone5_degC"),
        (14, "Extruder Barrel Zone 6 Adapter Temp", "deg C", "rBarrelTemp_Zone6_degC"),
        (15, "Die Head Distribution Manifold Temp", "deg C", "rDieHeadTemp_Manifold_degC"),
        (16, "Melt Immersion Pyrometer Stream Temp", "deg C", "rExtruderMeltTemp_Immersion_degC"),
        (17, "Extruder AC Vector Motor Load Current", "A", "rExtruderMotorCurrent_A"),
        (18, "Extruder Gearbox Shaft Dynamic Torque", "Nm", "rExtruderShaftTorque_Nm"),
        (19, "Extruder Heavy Thrust Bearing Temp", "deg C", "rExtruderThrustBearingTemp_degC"),
        (20, "Gear Melt Pump Suction Inlet Pressure", "bar", "rMeltPumpInletPress_bar"),
        (21, "Gravimetric Hopper Polymer Mass Flow", "kg/h", "rThroughputMassFlow_kg_h"),
        (22, "Regulated Pre-Blow Air Pressure", "bar", "rPreBlowAirActualPress_bar"),
        (23, "Guillotine Flash Knife Blade Temp", "deg C", "rGuillotineKnifeTemp_degC"),
        (24, "Hydraulic Power Unit System Pressure", "bar", "rHydSysPressure_Main_bar"),
        (25, "Hydraulic Fluid Reservoir Level", "%", "rHydOilLevel_pct"),
        (26, "Mold Conformal Cooling Circuit Water Flow", "l/min", "rMoldCoolSupplyFlow_l_min"),
        (27, "Parison Sag Optical Laser Length Timeout", "s", "rCurrentCycleDuration_s"),
        (28, "Multi-Parison Weight Imbalance across Heads", "%", "((rParisonSagLen_Head1_mm - rParisonSagLen_Head4_mm) / 4.6)"),
        (29, "Calibrated Blow Pin Plunge Stroke Position", "mm", "(rBlowPinVerticalPos_mm - 145.0)"),
        (30, "Cat 4 PL e Dual Safety Channel Discrepancy", "ms", "(SEL(bSafetyPLe_DiscrepFault, 0.0, 50.0))"),
        (31, "Hydraulic Clamp Safety Drop Bar Latency", "ms", "(SEL(bDropBar_MechanicallyEngaged, 0.0, 95.0))"),
        (32, "Total Blown Container Cycle Over-Time", "s", "rCurrentCycleDuration_s")
    ]

    for ch, desc, unit, expr in channel_vars:
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM CHANNEL {ch:2d}: {desc.upper()} [{unit}] *)")
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Anti-chatter Debounce Timer Execution *)")
        lines.append(f"aAlarm_DebounceTimer[{ch:2d}](IN := (({expr} >= aAlarm_Threshold_H[{ch:2d}]) OR ({expr} <= aAlarm_Threshold_L[{ch:2d}])), PT := T#100MS);")
        lines.append("")
        lines.append(f"(* High-High (HH) Limit Trip Evaluation with Hysteresis Deadband *)")
        lines.append(f"IF ({expr} >= aAlarm_Threshold_HH[{ch:2d}]) THEN")
        lines.append(f"    aAlarm_HH_Active[{ch:2d}] := TRUE;")
        lines.append(f"    aAlarm_Unack[{ch:2d}]     := TRUE;")
        lines.append(f"    IF aAlarm_Priority[{ch:2d}] >= 4 THEN")
        lines.append(f"        aAlarm_Latched[{ch:2d}] := TRUE; (* Lockout machine trip *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({expr} < (aAlarm_Threshold_HH[{ch:2d}] - aAlarm_Deadband[{ch:2d}])) THEN")
        lines.append(f"    aAlarm_HH_Active[{ch:2d}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* High (H) Pre-Warning Evaluation with Hysteresis Deadband *)")
        lines.append(f"IF ({expr} >= aAlarm_Threshold_H[{ch:2d}]) AND NOT aAlarm_HH_Active[{ch:2d}] THEN")
        lines.append(f"    IF aAlarm_DebounceTimer[{ch:2d}].Q THEN")
        lines.append(f"        aAlarm_H_Active[{ch:2d}] := TRUE;")
        lines.append(f"        aAlarm_Unack[{ch:2d}]    := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({expr} < (aAlarm_Threshold_H[{ch:2d}] - aAlarm_Deadband[{ch:2d}])) THEN")
        lines.append(f"    aAlarm_H_Active[{ch:2d}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Low (L) Pre-Warning Evaluation with Hysteresis Deadband *)")
        lines.append(f"IF ({expr} <= aAlarm_Threshold_L[{ch:2d}]) AND NOT aAlarm_LL_Active[{ch:2d}] THEN")
        lines.append(f"    IF aAlarm_DebounceTimer[{ch:2d}].Q THEN")
        lines.append(f"        aAlarm_L_Active[{ch:2d}] := TRUE;")
        lines.append(f"        aAlarm_Unack[{ch:2d}]    := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({expr} > (aAlarm_Threshold_L[{ch:2d}] + aAlarm_Deadband[{ch:2d}])) THEN")
        lines.append(f"    aAlarm_L_Active[{ch:2d}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Low-Low (LL) Limit Trip Evaluation with Hysteresis Deadband *)")
        lines.append(f"IF ({expr} <= aAlarm_Threshold_LL[{ch:2d}]) THEN")
        lines.append(f"    aAlarm_LL_Active[{ch:2d}] := TRUE;")
        lines.append(f"    aAlarm_Unack[{ch:2d}]     := TRUE;")
        lines.append(f"    IF aAlarm_Priority[{ch:2d}] >= 4 THEN")
        lines.append(f"        aAlarm_Latched[{ch:2d}] := TRUE; (* Lockout machine trip *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({expr} > (aAlarm_Threshold_LL[{ch:2d}] + aAlarm_Deadband[{ch:2d}])) THEN")
        lines.append(f"    aAlarm_LL_Active[{ch:2d}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Operator Reset & Fault Acknowledgment Latch Clear *)")
        lines.append(f"IF bCmd_FaultReset AND NOT (aAlarm_HH_Active[{ch:2d}] OR aAlarm_LL_Active[{ch:2d}]) THEN")
        lines.append(f"    aAlarm_Latched[{ch:2d}] := FALSE;")
        lines.append(f"    aAlarm_Unack[{ch:2d}]   := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_p6_alarms()
    print(f"P6 Alarms: {len(out):,} chars, {len(out.splitlines())} lines")
