#!/usr/bin/env python3
"""
scratch/extruder_p7_safety.py
Generates Phase 7: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 Dual-Channel
Safety Interlocks with Discrepancy Debounce Timers & Safe Torque Off (STO).
"""

def generate_p7_safety() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   *)")
    lines.append("(* Safety Functions:                                                                        *)")
    lines.append("(* 1. SIF-01: Train Emergency Stop (Dual Redundant Pushbuttons)                              *)")
    lines.append("(* 2. SIF-02: Barrel Overpressure Burst Rupture Disks (Zone 11 / Adapter)                   *)")
    lines.append("(* 3. SIF-03: Main Feed Hopper Guard Access Interlock                                       *)")
    lines.append("(* 4. SIF-04: Side-Stuffer Mineral Talc / Glass Guard Switches                              *)")
    lines.append("(* 5. SIF-05: Underwater Pelletizer Cutting Chamber Interlock                               *)")
    lines.append("(* 6. SIF-06: Gearbox Mechanical Overload Slip Clutch Trip                                  *)")
    lines.append("(* 7. SIF-07: Gearbox Forced Lubrication Oil Pressure Redundant Switches                     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    sifs = [
        ("EStop", "SIF-01 Train Emergency Stop", "bSafety_EStop_ChA", "bSafety_EStop_ChB", "rSafety_EStop_DiscrepTimer", "bSafety_EStop_LatchedTrip", "16#00000001"),
        ("Rupture", "SIF-02 Barrel Rupture Disk Burst", "bSafety_RuptureDisk_ChA", "bSafety_RuptureDisk_ChB", "rSafety_Rupture_DiscrepTimer", "bSafety_Rupture_LatchedTrip", "16#00000002"),
        ("Hopper", "SIF-03 Main Feed Hopper Interlock", "bSafety_HopperInterlock_ChA", "bSafety_HopperInterlock_ChB", "rSafety_Hopper_DiscrepTimer", "bSafety_Hopper_LatchedTrip", "16#00000004"),
        ("SideFeeder", "SIF-04 Side Stuffer Guard Safety", "bSafety_SideFeederGuard_ChA", "bSafety_SideFeederGuard_ChB", "rSafety_SideFeeder_DiscrepTimer", "bSafety_SideFeeder_LatchedTrip", "16#00000008"),
        ("Pellet", "SIF-05 Pelletizer Cutting Chamber", "bSafety_PelletizerInterlock_ChA", "bSafety_PelletizerInterlock_ChB", "rSafety_Pellet_DiscrepTimer", "bSafety_Pellet_LatchedTrip", "16#00000010"),
        ("TorqueSlip", "SIF-06 Torque Limiter Slip Clutch", "bSafety_TorqueLimiterSlip_ChA", "bSafety_TorqueLimiterSlip_ChB", "rSafety_TorqueSlip_DiscrepTimer", "bSafety_TorqueSlip_LatchedTrip", "16#00000020"),
        ("LubeOil", "SIF-07 Gearbox Lube Oil Pressure", "bSafety_LubeOilPressure_ChA", "bSafety_LubeOilPressure_ChB", "rSafety_LubeOil_DiscrepTimer", "bSafety_LubeOil_LatchedTrip", "16#00000040")
    ]

    for tag, desc, chA, chB, timer, latch, mask in sifs:
        lines.append(f"(* --- {desc} --- *)")
        lines.append(f"(* Cross-Monitoring Discrepancy Detection (Window = 50ms) *)")
        lines.append(f"IF ({chA} XOR {chB}) THEN")
        lines.append(f"    {timer} := {timer} + rCycleDeltaSec;")
        lines.append(f"    IF {timer} >= rSafety_DiscrepMaxSec THEN")
        lines.append(f"        {latch} := TRUE;")
        lines.append(f"        dwAlarmWord7 := dwAlarmWord7 OR {mask};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {timer} := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Direct Signal Assertion *)")
        lines.append(f"IF NOT {chA} OR NOT {chB} THEN")
        lines.append(f"    {latch} := TRUE;")
        lines.append(f"    dwAlarmWord7 := dwAlarmWord7 OR {mask};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Reset Condition *)")
        lines.append(f"IF bReset AND {chA} AND {chB} AND ({timer} < rSafety_DiscrepMaxSec) THEN")
        lines.append(f"    {latch} := FALSE;")
        lines.append(f"    dwAlarmWord7 := dwAlarmWord7 AND NOT {mask};")
        lines.append(f"END_IF;")
        lines.append("")

    # Master Safety Synthesis
    lines.append("(* --- Master Safety Integrity Synthesis (Cat 4 / PL e) --- *)")
    healthy_terms = " AND ".join([f"NOT {latch}" for _, _, _, _, _, latch, _ in sifs])
    lines.append(f"bSafety_Healthy := {healthy_terms};")
    lines.append("")
    lines.append("IF NOT bSafety_Healthy THEN")
    lines.append("    bSafeTorqueOff_Active := TRUE;")
    lines.append("    rScrewSpeed_Cmd := 0.0;")
    lines.append("    rGearPump_Speed_Cmd := 0.0;")
    lines.append("    rPelletizer_Speed_Cmd := 0.0;")
    lines.append("    nPackML_State_Next := 16; (* Force to Safe Torque Off state *)")
    lines.append("ELSE")
    lines.append("    IF nPackML_State_Current <> 16 THEN")
    lines.append("        bSafeTorqueOff_Active := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p7_safety()
    print(f"Phase 7 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
