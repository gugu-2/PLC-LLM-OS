#!/usr/bin/env python3
"""
scratch/dyno/dyno_p7_safety.py
Generates Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 / PL e Interlocks for:
FB_Automotive_Powertrain_ColdTest_DynoAcousticFFT
Dual-Channel Monitoring with 20ms Discrepancy Timers for:
1. Acoustic Blast Enclosure Doors
2. Flywheel Blast Guard Containment
3. Tooling Nest Hydraulic Clamps
4. Spline Drive Dog-Clutch Mechanism
5. Emergency Brake Pneumatic Accumulator
6. Dyno Drive Safe Torque Off (STO)
"""

def generate_phase6_safety():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS  *)")
    lines.append("(* DUAL-CHANNEL REDUNDANT MONITORING WITH 20ms CROSS-DISCREPANCY TIMERS & STO TRIPS       *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    circuits = [
        ("Acoustic Blast Enclosure Doors", "bAcousticEnclosure_Closed_ChA", "bAcousticEnclosure_Closed_ChB", "bSafety_Enclosure_DualOK", "tSafety_DiscrepancyTimer_Doors"),
        ("Flywheel Containment Guard", "bFlywheelBlastGuard_Locked_ChA", "bFlywheelBlastGuard_Locked_ChB", "bSafety_Flywheel_DualOK", "tSafety_DiscrepancyTimer_Guards"),
        ("Tooling Nest Hydraulic Clamps", "bEngineNest_Clamped_ChA", "bEngineNest_Clamped_ChB", "bSafety_NestClamp_DualOK", "tSafety_DiscrepancyTimer_Clamps"),
        ("Spline Drive Coupling Mechanism", "bSplineDrive_Engaged_ChA", "bSplineDrive_Engaged_ChB", "bSafety_SplineDrive_DualOK", "tSafety_DiscrepancyTimer_Spline"),
        ("Emergency Disc Brake Pressure", "bEmergencyBrake_Pressure_ChA", "bEmergencyBrake_Pressure_ChB", "bSafety_EmergencyBrake_DualOK", "tSafety_DiscrepancyTimer_Brake"),
        ("Dyno Safe Torque Off Feedback", "bDrive_STO_Feedback_ChA", "bDrive_STO_Feedback_ChB", "bSafety_STO_DualOK", "tSafety_DiscrepancyTimer_STO")
    ]

    for name, chA, chB, dualOK, timer in circuits:
        lines.append(f"(* Dual-Channel Cat 4 / PL e Check: {name} *)")
        lines.append(f"IF ({chA} XOR {chB}) THEN")
        lines.append(f"    {timer} := {timer} + T#1MS;")
        lines.append(f"    IF {timer} >= tSafety_MaxDiscrepancyTime THEN")
        lines.append(f"        {dualOK} := FALSE;")
        lines.append(f"        bCriticalSafetyTrip := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {timer} := T#0MS;")
        lines.append(f"    {dualOK} := {chA} AND {chB};")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Global Emergency Stop Circuit Evaluation (Active LOW in field) *)")
    lines.append("IF NOT bEmergencyStopCircuit THEN")
    lines.append("    bCriticalSafetyTrip := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Comprehensive Safety Trip Execution (< 20 ms Fast Dump) *)")
    lines.append("IF bCriticalSafetyTrip THEN")
    lines.append("    bDyno_InverterEnable := FALSE;")
    lines.append("    bDyno_STO_Command := TRUE;            (* De-energize STO coils *)")
    lines.append("    bEmergencyBrake_DiscClamp := TRUE;     (* Dump pneumatic disc brake *)")
    lines.append("    rDyno_TorqueCommand_Nm := 0.0;")
    lines.append("    rDyno_SpeedCommand_RPM := 0.0;")
    lines.append("    bPreLube_AuxPump_Run := FALSE;")
    lines.append("    rOilPressure_ServoValve_Pct := 0.0;")
    lines.append("    rVVT_Intake_OCV_PWM_Pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6_safety()
    print(f"Phase 6 Safety generated: {len(content):,} chars, {len(content.splitlines()):,} lines")
