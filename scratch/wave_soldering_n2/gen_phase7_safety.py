# -*- coding: utf-8 -*-
"""
gen_phase7_safety.py - Phase 7: ISO 13849-1 Category 4 / PL e Safety Instrumented System (SIS / SIF).
Dual-Channel Cross-Monitoring, 50 ms Discrepancy Timers, Redundant Safety Outputs,
Emergency Contactor Tripping, and Fail-Safe Nitrogen Isolation.
"""

def generate_phase7_safety():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Safety Instrumented Functions (SIFs) under ISO 13849-1 Category 4 / PL e Architecture:")
    lines.append("   Dual-Channel Redundant Input Pairs:")
    lines.append("     - SIF 01: Master Emergency Stop Pushbuttons (bSafetyEmergencyStopChannelA, bSafetyEmergencyStopChannelB)")
    lines.append("     - SIF 02: Tunnel Maintenance Enclosure Hood Switches (bSafetyHoodAccessSwitchChannelA, bSafetyHoodAccessSwitchChannelB)")
    lines.append("     - SIF 03: Solder Pot Hardware Thermal Cutout Thermostats (bSafetySolderPotThermalCutoutChA, bSafetySolderPotThermalCutoutChB)")
    lines.append("     - SIF 04: Exhaust Ventilation Duct Airflow Switches (bSafetyExhaustAirflowSwitchChA, bSafetyExhaustAirflowSwitchChB)")
    lines.append("     - SIF 05: Ambient Area N2 Oxygen Depletion Safety Monitors (bSafetyO2DepletionAreaMonitorChA, bSafetyO2DepletionAreaMonitorChB)")
    lines.append("   Discrepancy Monitoring: Maximum allowable cross-channel divergence window = 50 ms.")
    lines.append("   Fail-Safe Action: De-energizes dual safety master contactors, hardware heater drop, closes N2 infeed, engages STO.")
    lines.append("*)")
    lines.append("")

    sifs = [
        {
            "id": 1,
            "name": "MASTER EMERGENCY STOP PUSHBUTTONS",
            "ch_a": "bSafetyEmergencyStopChannelA",
            "ch_b": "bSafetyEmergencyStopChannelB",
            "timer": "tSafetyDiscrepancyTimer_1",
            "fault": "bSafetyChannelFaultLatched_1"
        },
        {
            "id": 2,
            "name": "TUNNEL ENCLOSURE MAINTENANCE HOOD SWITCHES",
            "ch_a": "bSafetyHoodAccessSwitchChannelA",
            "ch_b": "bSafetyHoodAccessSwitchChannelB",
            "timer": "tSafetyDiscrepancyTimer_2",
            "fault": "bSafetyChannelFaultLatched_2"
        },
        {
            "id": 3,
            "name": "SOLDER POT HARDWARE INDEPENDENT THERMAL CUTOUT",
            "ch_a": "bSafetySolderPotThermalCutoutChA",
            "ch_b": "bSafetySolderPotThermalCutoutChB",
            "timer": "tSafetyDiscrepancyTimer_3",
            "fault": "bSafetyChannelFaultLatched_3"
        },
        {
            "id": 4,
            "name": "EXHAUST DUCT VENTILATION AIRFLOW DIFFERENTIAL SWITCHES",
            "ch_a": "bSafetyExhaustAirflowSwitchChA",
            "ch_b": "bSafetyExhaustAirflowSwitchChB",
            "timer": "tSafetyDiscrepancyTimer_4",
            "fault": "bSafetyChannelFaultLatched_4"
        },
        {
            "id": 5,
            "name": "AMBIENT FACTORY AREA N2 OXYGEN DEPLETION SAFETY MONITORS",
            "ch_a": "bSafetyO2DepletionAreaMonitorChA",
            "ch_b": "bSafetyO2DepletionAreaMonitorChB",
            "timer": "tSafetyDiscrepancyTimer_5",
            "fault": "bSafetyChannelFaultLatched_5"
        }
    ]

    for s in sifs:
        lines.append(f"(* --- SIF {s['id']:02d}: {s['name']} --- *)")
        lines.append(f"IF ({s['ch_a']} XOR {s['ch_b']}) THEN")
        lines.append(f"    {s['timer']} := {s['timer']} + tCycleScanDeltaT;")
        lines.append(f"    IF {s['timer']} >= tSafetyMaxDiscrepancyAllowed THEN")
        lines.append(f"        {s['fault']} := TRUE; (* Category 4 channel discrepancy fault latched *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {s['timer']} := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Reset discrepancy fault latch when both channels are verified healthy and closed *)")
        lines.append(f"IF bResetFaultCmd AND {s['ch_a']} AND {s['ch_b']} THEN")
        lines.append(f"    {s['fault']} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Step 7.2: Comprehensive Safety Circuit Interlock Evaluation *)")
    lines.append("IF (NOT bSafetyEmergencyStopChannelA) OR (NOT bSafetyEmergencyStopChannelB) OR")
    lines.append("   (NOT bSafetyHoodAccessSwitchChannelA) OR (NOT bSafetyHoodAccessSwitchChannelB) OR")
    lines.append("   (NOT bSafetySolderPotThermalCutoutChA) OR (NOT bSafetySolderPotThermalCutoutChB) OR")
    lines.append("   (NOT bSafetyExhaustAirflowSwitchChA) OR (NOT bSafetyExhaustAirflowSwitchChB) OR")
    lines.append("   (NOT bSafetyO2DepletionAreaMonitorChA) OR (NOT bSafetyO2DepletionAreaMonitorChB) OR")
    lines.append("   bSafetyChannelFaultLatched_1 OR bSafetyChannelFaultLatched_2 OR")
    lines.append("   bSafetyChannelFaultLatched_3 OR bSafetyChannelFaultLatched_4 OR bSafetyChannelFaultLatched_5 THEN")
    lines.append("    (* Fail-Safe De-Energization of Redundant Safety Actuators *)")
    lines.append("    bSafetySystemCircuitHealthy       := FALSE;")
    lines.append("    bSafetyMasterContactorA_Cmd       := FALSE;")
    lines.append("    bSafetyMasterContactorB_Cmd       := FALSE;")
    lines.append("    bSafetySolderHeatersDropContactor := FALSE;")
    lines.append("    bSafetyN2EmergencyShutoffValve    := FALSE;")
    lines.append("    bSafetyWavePumpsSafeTorqueOff     := TRUE;")
    lines.append("    bSafetyConveyorSafeTorqueOff      := TRUE;")
    lines.append("ELSE")
    lines.append("    (* All Safety Channels Dual-Closed and Healthy *)")
    lines.append("    bSafetySystemCircuitHealthy       := TRUE;")
    lines.append("    bSafetyMasterContactorA_Cmd       := TRUE;")
    lines.append("    bSafetyMasterContactorB_Cmd       := TRUE;")
    lines.append("    bSafetySolderHeatersDropContactor := TRUE;")
    lines.append("    bSafetyN2EmergencyShutoffValve    := TRUE;")
    lines.append("    bSafetyWavePumpsSafeTorqueOff     := FALSE;")
    lines.append("    bSafetyConveyorSafeTorqueOff      := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)
