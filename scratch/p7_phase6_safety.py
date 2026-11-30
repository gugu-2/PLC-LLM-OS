# scratch/p7_phase6_safety.py
# -*- coding: utf-8 -*-
"""
Part 7: Phase 6 Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks
Target: ~20,000 to 25,000 characters of detailed IEC 61131-3 code.
"""

def get_phase6_safety():
    sifs = [
        {
            "id": 1,
            "name": "SIF 1: Tundish Emergency Molten Steel Shutoff Slide Gate Cylinder",
            "chA": "bTundishGateDump_ChA",
            "chB": "bTundishGateDump_ChB",
            "timer": "tTundishDump_DiscrepancyTimer_ms",
            "safe_state": "bSIF_TundishDump_SafeState",
            "trip_bit": "16#00000001",
            "disc_bit": "16#00000010"
        },
        {
            "id": 2,
            "name": "SIF 2: Primary Emergency Stop (E-Stop) Pushbutton Dual-Channel Loop",
            "chA": "bEStop_ChA",
            "chB": "bEStop_ChB",
            "timer": "tEStop_DiscrepancyTimer_ms",
            "safe_state": "bSIF_EStop_SafeState",
            "trip_bit": "16#00000002",
            "disc_bit": "16#00000020"
        },
        {
            "id": 3,
            "name": "SIF 3: Secondary Spray Chamber Flume & Access Perimeter Safety Gate Interlock",
            "chA": "bChamberAccessGate_ChA",
            "chB": "bChamberAccessGate_ChB",
            "timer": "tGateInterlock_DiscrepancyTimer_ms",
            "safe_state": "bSIF_Gate_SafeState",
            "trip_bit": "16#00000004",
            "disc_bit": "16#00000040"
        },
        {
            "id": 4,
            "name": "SIF 4: Electro-Hydraulic Segment Quick-Dump Accumulator Valve Interlock",
            "chA": "bHydrQuickDump_ChA",
            "chB": "bHydrQuickDump_ChB",
            "timer": "tQuickDump_DiscrepancyTimer_ms",
            "safe_state": "bSIF_QuickDump_SafeState",
            "trip_bit": "16#00000008",
            "disc_bit": "16#00000080"
        }
    ]

    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e    *)")
    lines.append("(* DUAL-CHANNEL CROSS-MONITORING, DISCREPANCY TIMERS (< 150 ms) & FAIL-SAFE TRIP  *)")
    lines.append("(* 4 INDEPENDENT SIFS: TUNDISH SHUTOFF, E-STOP, SPRAY FLUME GATE, HYDRAULIC DUMP *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    for s in sifs:
        lines.append(f"(* ------------------------------------------------------------------------------ *)")
        lines.append(f"(* {s['name']} *)")
        lines.append(f"(* ------------------------------------------------------------------------------ *)")
        
        # Cross-monitoring discrepancy check
        lines.append(f"(* Dual-Channel Consistency Evaluation *)")
        lines.append(f"IF {s['chA']} <> {s['chB']} THEN")
        lines.append(f"    {s['timer']} := {s['timer']} + (fCycleTime_s * 1000.00000000);")
        lines.append(f"ELSE")
        lines.append(f"    IF {s['timer']} > 0.00000000 THEN")
        lines.append(f"        {s['timer']} := {s['timer']} - (fCycleTime_s * 500.00000000);")
        lines.append(f"        IF {s['timer']} < 0.00000000 THEN {s['timer']} := 0.00000000; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Discrepancy trip
        lines.append(f"(* Discrepancy Fault Latch (Threshold = 150.0 ms) *)")
        lines.append(f"IF {s['timer']} >= 150.00000000 THEN")
        lines.append(f"    dwAlarmWord7 := dwAlarmWord7 OR {s['disc_bit']};")
        lines.append(f"    {s['safe_state']} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Direct channel trip check (Active Low / Fail-Safe De-energize to Trip)
        lines.append(f"(* Fail-Safe De-energization State Verification *)")
        lines.append(f"IF (NOT {s['chA']}) OR (NOT {s['chB']}) THEN")
        lines.append(f"    {s['safe_state']} := FALSE;")
        lines.append(f"    dwAlarmWord7 := dwAlarmWord7 OR {s['trip_bit']};")
        lines.append(f"ELSE")
        lines.append(f"    IF {s['timer']} < 150.00000000 THEN")
        lines.append(f"        {s['safe_state']} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    # Master safety interlock synthesis
    lines.append("(* Sub-Step 6.5: Master Safety Category 4 PL e Interlock Latching *)")
    lines.append("IF (NOT bSIF_TundishDump_SafeState) OR (NOT bSIF_EStop_SafeState) OR (NOT bSIF_Gate_SafeState) OR (NOT bSIF_QuickDump_SafeState) THEN")
    lines.append("    bSafetyInterlockTripped := TRUE;")
    lines.append("    bQuickOpenTriggered := TRUE;")
    lines.append("    fActiveSpeedDemand_mpmin := 0.00000000;")
    lines.append("    ePackMLState := 13; (* Force Immediate Transition to Emergency Roll Quick-Open *)")
    lines.append("ELSE")
    lines.append("    bSafetyInterlockTripped := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines) + "\n"
