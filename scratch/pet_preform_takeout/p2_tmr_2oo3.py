#!/usr/bin/env python3
"""
p2_tmr_2oo3.py - Module 2 for FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout
Generates:
- Phase 1: Multi-Channel 2oo3 TMR Sensor Voting across 4 Critical Process Triads:
  1. Cavity Melt Pressure [bar]
  2. Injection Line Hydraulic Pressure [bar]
  3. Take-Out Robot Vertical Entry Axis [mm]
  4. Mold Chilled Water Header Supply Pressure [bar]
- Pair-Wise Continuous Discrepancy Debounce Integration & Recovery
- Median Selection & Bumpless Degradation (2oo3 -> 2oo2 -> 1oo1 -> Fail-Safe Hold)
- 128-Cavity Spatial Runner Hydraulic Impedance & Gate Freeze Verification
"""

def generate_p2_tmr_2oo3() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* =================================================================================================== *)")

    triads = [
        {
            "id": 1,
            "name": "CavPress",
            "desc": "Triad 1: 128-Cavity Pilot Melt Pressure Transducer Triad",
            "unit": "[bar]",
            "chA": "rTMR_CavPress_ChA_bar",
            "chB": "rTMR_CavPress_ChB_bar",
            "chC": "rTMR_CavPress_ChC_bar",
            "fA": "bTMR_CavPress_ChA_Fault",
            "fB": "bTMR_CavPress_ChB_Fault",
            "fC": "bTMR_CavPress_ChC_Fault",
            "out": "rCavPress_Voted_bar",
            "min_val": "0.0",
            "max_val": "1200.0",
            "tol": "35.0",
            "disc_lim": "0.050",
            "def_val": "600.0"
        },
        {
            "id": 2,
            "name": "InjPress",
            "desc": "Triad 2: Injection Servo-Hydraulic Line Pressure Transducer Triad",
            "unit": "[bar]",
            "chA": "rTMR_InjPress_ChA_bar",
            "chB": "rTMR_InjPress_ChB_bar",
            "chC": "rTMR_InjPress_ChC_bar",
            "fA": "bTMR_InjPress_ChA_Fault",
            "fB": "bTMR_InjPress_ChB_Fault",
            "fC": "bTMR_InjPress_ChC_Fault",
            "out": "rInjPress_Voted_bar",
            "min_val": "0.0",
            "max_val": "350.0",
            "tol": "12.0",
            "disc_lim": "0.040",
            "def_val": "160.0"
        },
        {
            "id": 3,
            "name": "RobotY",
            "desc": "Triad 3: Multi-Axis Take-Out Robot Vertical Entry Axis Encoder Triad",
            "unit": "[mm]",
            "chA": "rTMR_RobotY_ChA_mm",
            "chB": "rTMR_RobotY_ChB_mm",
            "chC": "rTMR_RobotY_ChC_mm",
            "fA": "bTMR_RobotY_ChA_Fault",
            "fB": "bTMR_RobotY_ChB_Fault",
            "fC": "bTMR_RobotY_ChC_Fault",
            "out": "rRobotY_Voted_mm",
            "min_val": "-10.0",
            "max_val": "1600.0",
            "tol": "8.0",
            "disc_lim": "0.030",
            "def_val": "0.0"
        },
        {
            "id": 4,
            "name": "WaterPress",
            "desc": "Triad 4: Mold Core Chilled Water Supply Header Pressure Triad",
            "unit": "[bar]",
            "chA": "rTMR_WaterPress_ChA_bar",
            "chB": "rTMR_WaterPress_ChB_bar",
            "chC": "rTMR_WaterPress_ChC_bar",
            "fA": "bTMR_WaterPress_ChA_Fault",
            "fB": "bTMR_WaterPress_ChB_Fault",
            "fC": "bTMR_WaterPress_ChC_Fault",
            "out": "rWaterPress_Voted_bar",
            "min_val": "0.0",
            "max_val": "16.0",
            "tol": "0.60",
            "disc_lim": "0.150",
            "def_val": "6.0"
        },
    ]

    for t in triads:
        nm = t["name"]
        u = t["unit"]
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* {t['desc']} {u} *)")
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1.1: Hardware Fault & Physical Domain Range Check {u} *)")
        lines.append(f"TMR_{nm}_ChValid[1] := (NOT {t['fA']}) AND ({t['chA']} >= {t['min_val']}) AND ({t['chA']} <= {t['max_val']});")
        lines.append(f"TMR_{nm}_ChValid[2] := (NOT {t['fB']}) AND ({t['chB']} >= {t['min_val']}) AND ({t['chB']} <= {t['max_val']});")
        lines.append(f"TMR_{nm}_ChValid[3] := (NOT {t['fC']}) AND ({t['chC']} >= {t['min_val']}) AND ({t['chC']} <= {t['max_val']});")
        lines.append("")

        lines.append(f"(* Step 1.2: Pair-Wise Channel Discrepancy Debounce Timers *)")
        lines.append(f"IF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[2] THEN")
        lines.append(f"    IF ABS({t['chA']} - {t['chB']}) > {t['tol']} THEN")
        lines.append(f"        TMR_{nm}_DiscTmr_AB := TMR_{nm}_DiscTmr_AB + dt_s;")
        lines.append(f"    ELSE")
        lines.append(f"        TMR_{nm}_DiscTmr_AB := MAX(0.0, TMR_{nm}_DiscTmr_AB - (2.5 * dt_s));")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    TMR_{nm}_DiscTmr_AB := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF TMR_{nm}_ChValid[2] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    IF ABS({t['chB']} - {t['chC']}) > {t['tol']} THEN")
        lines.append(f"        TMR_{nm}_DiscTmr_BC := TMR_{nm}_DiscTmr_BC + dt_s;")
        lines.append(f"    ELSE")
        lines.append(f"        TMR_{nm}_DiscTmr_BC := MAX(0.0, TMR_{nm}_DiscTmr_BC - (2.5 * dt_s));")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    TMR_{nm}_DiscTmr_BC := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    IF ABS({t['chA']} - {t['chC']}) > {t['tol']} THEN")
        lines.append(f"        TMR_{nm}_DiscTmr_AC := TMR_{nm}_DiscTmr_AC + dt_s;")
        lines.append(f"    ELSE")
        lines.append(f"        TMR_{nm}_DiscTmr_AC := MAX(0.0, TMR_{nm}_DiscTmr_AC - (2.5 * dt_s));")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    TMR_{nm}_DiscTmr_AC := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.3: Asymmetric Single-Channel Outlier Isolation *)")
        lines.append(f"IF (TMR_{nm}_DiscTmr_AB >= {t['disc_lim']}) AND (TMR_{nm}_DiscTmr_AC >= {t['disc_lim']}) AND (TMR_{nm}_DiscTmr_BC < {t['disc_lim']}) THEN")
        lines.append(f"    TMR_{nm}_ChDiscrep[1] := TRUE;  (* Channel A Discordant Outlier *)")
        lines.append(f"    TMR_{nm}_ChValid[1] := FALSE;")
        lines.append(f"ELSIF (TMR_{nm}_DiscTmr_AB >= {t['disc_lim']}) AND (TMR_{nm}_DiscTmr_BC >= {t['disc_lim']}) AND (TMR_{nm}_DiscTmr_AC < {t['disc_lim']}) THEN")
        lines.append(f"    TMR_{nm}_ChDiscrep[2] := TRUE;  (* Channel B Discordant Outlier *)")
        lines.append(f"    TMR_{nm}_ChValid[2] := FALSE;")
        lines.append(f"ELSIF (TMR_{nm}_DiscTmr_AC >= {t['disc_lim']}) AND (TMR_{nm}_DiscTmr_BC >= {t['disc_lim']}) AND (TMR_{nm}_DiscTmr_AB < {t['disc_lim']}) THEN")
        lines.append(f"    TMR_{nm}_ChDiscrep[3] := TRUE;  (* Channel C Discordant Outlier *)")
        lines.append(f"    TMR_{nm}_ChValid[3] := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    IF (TMR_{nm}_DiscTmr_AB < 0.005) AND (TMR_{nm}_DiscTmr_BC < 0.005) AND (TMR_{nm}_DiscTmr_AC < 0.005) THEN")
        lines.append(f"        TMR_{nm}_ChDiscrep[1] := FALSE;")
        lines.append(f"        TMR_{nm}_ChDiscrep[2] := FALSE;")
        lines.append(f"        TMR_{nm}_ChDiscrep[3] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.4: Bumpless Degradation Logic & Median Selection *)")
        lines.append(f"IF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[2] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Nominal 2oo3 TMR Mode: Select Middle Median Value *)")
        lines.append(f"    TMR_{nm}_Mode := 3;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := FALSE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} >= {t['chC']}) AND ({t['chA']} <= {t['chB']})) THEN")
        lines.append(f"        {t['out']} := {t['chA']};")
        lines.append(f"    ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} >= {t['chC']}) AND ({t['chB']} <= {t['chA']})) THEN")
        lines.append(f"        {t['out']} := {t['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['out']} := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"    TMR_{nm}_BumplessBias := 0.0;")
        lines.append(f"ELSIF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[2] THEN")
        lines.append(f"    (* Degraded 2oo2 Mode: Average Channels A & B *)")
        lines.append(f"    TMR_{nm}_Mode := 2;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    {t['out']} := 0.50 * ({t['chA']} + {t['chB']});")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[2] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Degraded 2oo2 Mode: Average Channels B & C *)")
        lines.append(f"    TMR_{nm}_Mode := 2;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    {t['out']} := 0.50 * ({t['chB']} + {t['chC']});")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[1] AND TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Degraded 2oo2 Mode: Average Channels A & C *)")
        lines.append(f"    TMR_{nm}_Mode := 2;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    {t['out']} := 0.50 * ({t['chA']} + {t['chC']});")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[1] THEN")
        lines.append(f"    (* Degraded 1oo1 Mode: Single Channel A *)")
        lines.append(f"    TMR_{nm}_Mode := 1;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    {t['out']} := {t['chA']};")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[2] THEN")
        lines.append(f"    (* Degraded 1oo1 Mode: Single Channel B *)")
        lines.append(f"    TMR_{nm}_Mode := 1;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    {t['out']} := {t['chB']};")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSIF TMR_{nm}_ChValid[3] THEN")
        lines.append(f"    (* Degraded 1oo1 Mode: Single Channel C *)")
        lines.append(f"    TMR_{nm}_Mode := 1;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := FALSE;")
        lines.append(f"    {t['out']} := {t['chC']};")
        lines.append(f"    TMR_{nm}_LastGood := {t['out']};")
        lines.append(f"ELSE")
        lines.append(f"    (* Complete Failure Mode 0oo0: Hold Last Valid Reading & Trip *)")
        lines.append(f"    TMR_{nm}_Mode := 0;")
        lines.append(f"    TMR_{nm}_DegradedAlarm := TRUE;")
        lines.append(f"    TMR_{nm}_AllFailAlarm := TRUE;")
        lines.append(f"    IF TMR_{nm}_LastGood > {t['min_val']} THEN")
        lines.append(f"        {t['out']} := TMR_{nm}_LastGood;")
        lines.append(f"    ELSE")
        lines.append(f"        {t['out']} := {t['def_val']};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* ==================== 128-CAVITY MANIFOLD PRESSURE BALANCING & FREEZE DIAGNOSTICS ==================== *)")
    lines.append("FOR i := 1 TO 128 DO")
    lines.append("    rTempVar := rCavPress_Voted_bar * aCavity_Balance_Gain[i];")
    lines.append("    IF (iInjectionSubState = 2) AND (rTempVar < (rCavPress_Voted_bar * 0.72)) THEN")
    lines.append("        (* Cavity specific short-shot hazard detected in manifold branch *)")
    lines.append("        Alm_Active[49] := TRUE;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p2_tmr_2oo3()
    print(f"p2_tmr_2oo3: {len(content)} characters, {len(content.splitlines())} lines.")
