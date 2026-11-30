# scratch/generate_phase5.py
# ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
import sys
import os

def get_phase5_alarms():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE       *)")
    lines.append("(* Tiers: Critical Emergency / High-High (HH), High (H), Low (L), Low-Low (LL), Priority Escalation   *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    lines.append("(* Pre-process Peak Servo Motor Currents across 6 Robot Articulation Axes *)")
    lines.append("rRobotA_MaxCurrent_A := MAX(rRobotA_JointCurrent_A1,")
    lines.append("                        MAX(rRobotA_JointCurrent_A2,")
    lines.append("                        MAX(rRobotA_JointCurrent_A3,")
    lines.append("                        MAX(rRobotA_JointCurrent_A4,")
    lines.append("                        MAX(rRobotA_JointCurrent_A5, rRobotA_JointCurrent_A6)))));")
    lines.append("")
    lines.append("rRobotB_MaxCurrent_A := MAX(rRobotB_JointCurrent_A1,")
    lines.append("                        MAX(rRobotB_JointCurrent_A2,")
    lines.append("                        MAX(rRobotB_JointCurrent_A3,")
    lines.append("                        MAX(rRobotB_JointCurrent_A4,")
    lines.append("                        MAX(rRobotB_JointCurrent_A5, rRobotB_JointCurrent_A6)))));")
    lines.append("")

    alarm_channels = [
        ("RollerForce", "rVoted_RollerForce_kN", "Normal forming force boundary monitoring", True, True),
        ("FlangeRollIn", "rEstimated_RollIn_mm", "Flange roll-in edge pull-in defect", True, False),
        ("RobotTrackingLag", "rRobotTrackingLag_mm", "Robot cooperative trajectory tracking error", True, False),
        ("ClampPressure", "rVoted_ClampPressure_bar", "Framing geo-clamp manifold hydraulic/pneumatic pressure", True, True),
        ("SpindleVibration", "rRollerSpindleVibration_RMS", "Roller wheel spindle bearing vibration velocity", True, False),
        ("SheetThickness", "rEffectiveThickness_t", "Outer sheet metal thickness variation", True, True),
        ("LaserBrazingGap", "rVoted_LaserGap_mm", "Roof ditch laser brazing joint optical seam gap", True, True),
        ("PiezoTemperature", "rPiezoActuatorTemp_degC", "Active dynamic piezo force actuator core temperature", True, False),
        ("RobotA_Current", "rRobotA_MaxCurrent_A", "Lead hemming robot 6-axis servo drive maximum phase current", True, False),
        ("RobotB_Current", "rRobotB_MaxCurrent_A", "Follower seam tracking robot 6-axis servo drive current", True, False)
    ]

    for tag, sig, desc, has_high, has_low in alarm_channels:
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ISA-18.2 ALARM CHANNEL: {tag.upper()} ({desc}) *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        
        # High-High Trip Check
        lines.append(f"(* High-High (HH) Critical Process Trip with Debounce & Deadband Hysteresis *)")
        lines.append(f"IF {sig} >= rLimit_HH_{tag} THEN")
        lines.append(f"    tDebounceTimer_HH_{tag} := tDebounceTimer_HH_{tag} + tTaskCycleTime;")
        lines.append(f"    IF tDebounceTimer_HH_{tag} >= tAlarmDebounceLimit THEN")
        lines.append(f"        bTrip_HH_{tag} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {sig} < (rLimit_HH_{tag} - rDeadband_{tag}) THEN")
        lines.append(f"    tDebounceTimer_HH_{tag} := T#0MS;")
        lines.append(f"    IF bAck_HH_{tag} THEN")
        lines.append(f"        bTrip_HH_{tag} := FALSE;")
        lines.append(f"        bAck_HH_{tag} := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # High Warning Check
        lines.append(f"(* High (H) Process Warning with Debounce & Deadband Hysteresis *)")
        lines.append(f"IF {sig} >= rLimit_H_{tag} THEN")
        lines.append(f"    tDebounceTimer_H_{tag} := tDebounceTimer_H_{tag} + tTaskCycleTime;")
        lines.append(f"    IF tDebounceTimer_H_{tag} >= tAlarmDebounceLimit THEN")
        lines.append(f"        bTrip_H_{tag} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {sig} < (rLimit_H_{tag} - rDeadband_{tag}) THEN")
        lines.append(f"    tDebounceTimer_H_{tag} := T#0MS;")
        lines.append(f"    IF bAck_H_{tag} THEN")
        lines.append(f"        bTrip_H_{tag} := FALSE;")
        lines.append(f"        bAck_H_{tag} := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        if has_low:
            # Low Warning Check
            lines.append(f"(* Low (L) Process Warning with Debounce & Deadband Hysteresis *)")
            lines.append(f"IF {sig} <= rLimit_L_{tag} THEN")
            lines.append(f"    tDebounceTimer_L_{tag} := tDebounceTimer_L_{tag} + tTaskCycleTime;")
            lines.append(f"    IF tDebounceTimer_L_{tag} >= tAlarmDebounceLimit THEN")
            lines.append(f"        bTrip_L_{tag} := TRUE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {sig} > (rLimit_L_{tag} + rDeadband_{tag}) THEN")
            lines.append(f"    tDebounceTimer_L_{tag} := T#0MS;")
            lines.append(f"    IF bAck_L_{tag} THEN")
            lines.append(f"        bTrip_L_{tag} := FALSE;")
            lines.append(f"        bAck_L_{tag} := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append("")

            # Low-Low Trip Check
            lines.append(f"(* Low-Low (LL) Critical Process Trip with Debounce & Deadband Hysteresis *)")
            lines.append(f"IF {sig} <= rLimit_LL_{tag} THEN")
            lines.append(f"    tDebounceTimer_LL_{tag} := tDebounceTimer_LL_{tag} + tTaskCycleTime;")
            lines.append(f"    IF tDebounceTimer_LL_{tag} >= tAlarmDebounceLimit THEN")
            lines.append(f"        bTrip_LL_{tag} := TRUE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF {sig} > (rLimit_LL_{tag} + rDeadband_{tag}) THEN")
            lines.append(f"    tDebounceTimer_LL_{tag} := T#0MS;")
            lines.append(f"    IF bAck_LL_{tag} THEN")
            lines.append(f"        bTrip_LL_{tag} := FALSE;")
            lines.append(f"        bAck_LL_{tag} := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append("")

        # Priority Escalation Logic
        lines.append(f"(* Priority Escalation Timer for Unacknowledged Alarms on {tag} *)")
        lines.append(f"IF (bTrip_HH_{tag} AND NOT bAck_HH_{tag}) OR (bTrip_LL_{tag} AND NOT bAck_LL_{tag}) THEN")
        lines.append(f"    tEscalationTimer_{tag} := tEscalationTimer_{tag} + tTaskCycleTime;")
        lines.append(f"    IF tEscalationTimer_{tag} >= tAlarmEscalationLimit THEN")
        lines.append(f"        bEscalated_{tag} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tEscalationTimer_{tag} := T#0MS;")
        lines.append(f"    bEscalated_{tag} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Acknowledge logic
        lines.append(f"(* Operator Pushbutton Alarm Acknowledgment Latch for {tag} *)")
        lines.append(f"IF bAckFault THEN")
        lines.append(f"    bAck_HH_{tag} := TRUE;")
        lines.append(f"    bAck_H_{tag} := TRUE;")
        lines.append(f"    bAck_L_{tag} := TRUE;")
        lines.append(f"    bAck_LL_{tag} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

print("Phase 5 generator ready.")
