#!/usr/bin/env python3
"""
part6_alarms_isa18.py — Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with
Deadband Hysteresis, Debounce Qualification, Priority Escalation & Shelving for
FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl.
"""

def generate_part6() -> str:
    lines = []
    a = lines.append

    a("(* ========================================================================================= *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE       *)")
    a("(*          10 Critical Industrial Machine Metrics (HH, H, L, LL, Hysteresis, Debounce)      *)")
    a("(* ========================================================================================= *)")
    a("")

    a("(* Step 5.1: Master Alarm Summary Clears Prior to Evaluation *)")
    a("bStatus_FaultActive := FALSE;")
    a("bStatus_WarningActive := FALSE;")
    a("")

    alarms = [
        ("Tension", "rAct_VotedSeparatorTension_N", "Separator Web Longitudinal Tension", "N"),
        ("DancerPos", "rAct_VotedDancerPosition_mm", "Dynamic Dancer Linear Displacement", "mm"),
        ("AnodeOverhang", "rAct_OverhangMargin_Anode_um", "Anode Foil Edge Overhang Margin", "um"),
        ("CathodeOverhang", "rAct_OverhangMargin_Cathode_um", "Cathode-to-Separator Margin", "um"),
        ("PressForce", "rAct_VotedPressForce_kN", "Compaction Press Clamping Force", "kN"),
        ("StackThickness", "((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0)", "Stack Height Deviation", "um"),
        ("TackEnergy", "rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001)", "Ultrasonic Tab Tack Energy", "J"),
        ("SonotrodeTemp", "rUltrasonic_SonotrodeTemp_degC", "Ultrasonic Horn IR Temperature", "deg C"),
        ("MotorTemp", "MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC)", "Linear Motor Stator Temperature", "deg C"),
        ("VacuumLevel", "MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar)", "Vacuum Suction Gripper Pressure", "mbar"),
    ]

    for name, expr, desc, unit in alarms:
        a(f"(* ----------------------------------------------------------------------------------------- *)")
        a(f"(* PROCESS ALARM GROUP: {name.upper()} — {desc} [{unit}] *)")
        a(f"(* ----------------------------------------------------------------------------------------- *)")

        # LL Evaluation
        a(f"(* Low-Low Critical Trip Evaluation: {name} *)")
        a(f"IF ({expr} <= rAlarm_{name}_Lim_LL) AND NOT rAlarm_{name}_Shelved THEN")
        a(f"    rAlarm_{name}_Timer_LL := rAlarm_{name}_Timer_LL + rSampleTime_s;")
        a(f"    IF rAlarm_{name}_Timer_LL >= rAlarm_{name}_Debounce_s THEN")
        a(f"        bAlarm_{name}_Active_LL := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {expr} >= (rAlarm_{name}_Lim_LL + rAlarm_{name}_Deadband) THEN")
        a(f"    rAlarm_{name}_Timer_LL := 0.0;")
        a(f"    bAlarm_{name}_Active_LL := FALSE;")
        a(f"    bAlarm_{name}_Ack_LL := FALSE;")
        a(f"END_IF;")
        a("")

        # L Evaluation
        a(f"(* Low Advisory Warning Evaluation: {name} *)")
        a(f"IF ({expr} <= rAlarm_{name}_Lim_L) AND ({expr} > rAlarm_{name}_Lim_LL) AND NOT rAlarm_{name}_Shelved THEN")
        a(f"    rAlarm_{name}_Timer_L := rAlarm_{name}_Timer_L + rSampleTime_s;")
        a(f"    IF rAlarm_{name}_Timer_L >= rAlarm_{name}_Debounce_s THEN")
        a(f"        bAlarm_{name}_Active_L := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {expr} >= (rAlarm_{name}_Lim_L + rAlarm_{name}_Deadband) THEN")
        a(f"    rAlarm_{name}_Timer_L := 0.0;")
        a(f"    bAlarm_{name}_Active_L := FALSE;")
        a(f"    bAlarm_{name}_Ack_L := FALSE;")
        a(f"END_IF;")
        a("")

        # H Evaluation
        a(f"(* High Advisory Warning Evaluation: {name} *)")
        a(f"IF ({expr} >= rAlarm_{name}_Lim_H) AND ({expr} < rAlarm_{name}_Lim_HH) AND NOT rAlarm_{name}_Shelved THEN")
        a(f"    rAlarm_{name}_Timer_H := rAlarm_{name}_Timer_H + rSampleTime_s;")
        a(f"    IF rAlarm_{name}_Timer_H >= rAlarm_{name}_Debounce_s THEN")
        a(f"        bAlarm_{name}_Active_H := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {expr} <= (rAlarm_{name}_Lim_H - rAlarm_{name}_Deadband) THEN")
        a(f"    rAlarm_{name}_Timer_H := 0.0;")
        a(f"    bAlarm_{name}_Active_H := FALSE;")
        a(f"    bAlarm_{name}_Ack_H := FALSE;")
        a(f"END_IF;")
        a("")

        # HH Evaluation
        a(f"(* High-High Critical Trip Evaluation: {name} *)")
        a(f"IF ({expr} >= rAlarm_{name}_Lim_HH) AND NOT rAlarm_{name}_Shelved THEN")
        a(f"    rAlarm_{name}_Timer_HH := rAlarm_{name}_Timer_HH + rSampleTime_s;")
        a(f"    IF rAlarm_{name}_Timer_HH >= rAlarm_{name}_Debounce_s THEN")
        a(f"        bAlarm_{name}_Active_HH := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF {expr} <= (rAlarm_{name}_Lim_HH - rAlarm_{name}_Deadband) THEN")
        a(f"    rAlarm_{name}_Timer_HH := 0.0;")
        a(f"    bAlarm_{name}_Active_HH := FALSE;")
        a(f"    bAlarm_{name}_Ack_HH := FALSE;")
        a(f"END_IF;")
        a("")

        # Acknowledgment & Aggregation
        a(f"IF bCmd_Reset THEN")
        a(f"    bAlarm_{name}_Ack_LL := TRUE;")
        a(f"    bAlarm_{name}_Ack_L := TRUE;")
        a(f"    bAlarm_{name}_Ack_H := TRUE;")
        a(f"    bAlarm_{name}_Ack_HH := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Aggregate into Master Fault & Warning Flags *)")
        a(f"IF bAlarm_{name}_Active_LL OR bAlarm_{name}_Active_HH THEN")
        a(f"    bStatus_FaultActive := TRUE;")
        a(f"END_IF;")
        a(f"IF bAlarm_{name}_Active_L OR bAlarm_{name}_Active_H THEN")
        a(f"    bStatus_WarningActive := TRUE;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_part6()
    print(f"Generated Part 6: {len(content):,} characters, {content.count(chr(10))} lines")
