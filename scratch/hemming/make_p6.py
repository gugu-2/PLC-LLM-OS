# scratch/hemming/make_p6.py
"""
Generates scratch/hemming/hemming_p6_alarms.py for the ANSI/ISA-18.2 Process Alarm Engine.
"""

def build_p6():
    code = '''# scratch/hemming/hemming_p6_alarms.py
"""
P6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Engine
Features:
- 20 High-High, High, Low, Low-Low limit evaluations.
- Symmetrical deadband hysteresis for chattering elimination.
- Persistent TON debounce delay filtering (50 ms).
- ISA-18.2 state transitions: Unacknowledged Active, Acknowledged Active, Return-to-Normal.
- Priority escalation and safety trip triggering for Critical (HH/LL) events.
"""

def generate_p6():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE WITH DEADBAND HYSTERESIS & DEBOUNCE                          *)")
    lines.append("(* PRIORITY TIERS: CRITICAL (IMMEDIATE CELL TRIP TO ABORTING), HIGH (PROCESS HOLD), MEDIUM (WARNING), LOW (ADVISORY)   *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    alarms = [
        {
            "tag": "ForceOverload_HH",
            "pv": "rVotedForce_Robot1",
            "type": "HIGH",
            "prio": "CRITICAL",
            "desc": "Robot 1 roller normal force exceeds maximum permissible structural limit (> 11.5 kN)."
        },
        {
            "tag": "ForceHigh_H",
            "pv": "rVotedForce_Robot1",
            "type": "HIGH",
            "prio": "MEDIUM",
            "desc": "Robot 1 roller normal force exceeds warning threshold (> 10.5 kN)."
        },
        {
            "tag": "ForceLow_L",
            "pv": "rVotedForce_Robot1",
            "type": "LOW",
            "prio": "MEDIUM",
            "desc": "Robot 1 roller normal force drops below process operating window (< 2.0 kN)."
        },
        {
            "tag": "ForceUnderload_LL",
            "pv": "rVotedForce_Robot1",
            "type": "LOW",
            "prio": "HIGH",
            "desc": "Robot 1 roller under-force severe loss of sheet contact (< 1.2 kN)."
        },
        {
            "tag": "SheetFracture_HH",
            "pv": "rEffectiveFlowStress",
            "type": "HIGH",
            "prio": "CRITICAL",
            "desc": "Effective flow stress exceeds ultimate tensile strength (fracture risk > 480 N/mm2)."
        },
        {
            "tag": "SheetWrinkle_H",
            "pv": "rEstHemWavinessAmplitude",
            "type": "HIGH",
            "prio": "MEDIUM",
            "desc": "Outer crease waviness / orange-peel amplitude exceeds cosmetic limit (> 15 um)."
        },
        {
            "tag": "AdhesiveThin_HH",
            "pv": "rState_x5",
            "type": "LOW",
            "prio": "CRITICAL",
            "desc": "Structural adhesive layer over-squeezed below critical standoff (< 0.080 mm)."
        },
        {
            "tag": "AdhesiveThick_H",
            "pv": "rState_x5",
            "type": "HIGH",
            "prio": "LOW",
            "desc": "Structural adhesive squeeze-out gap exceeds upper nominal tolerance (> 0.350 mm)."
        },
        {
            "tag": "BedPressLoss_LL",
            "pv": "rVotedHydraulicBedPressure",
            "type": "LOW",
            "prio": "CRITICAL",
            "desc": "Bed hydraulic clamping main pressure collapse below locking pressure (< 45.0 bar)."
        },
        {
            "tag": "BedPressLow_L",
            "pv": "rVotedHydraulicBedPressure",
            "type": "LOW",
            "prio": "MEDIUM",
            "desc": "Bed hydraulic clamping pressure degraded below nominal operating band (< 65.0 bar)."
        },
        {
            "tag": "BedDeflect_HH",
            "pv": "rVotedBedDeflection",
            "type": "HIGH",
            "prio": "CRITICAL",
            "desc": "Anvil bed dynamic downward deflection exceeds elastic tool limit (> 150 um)."
        },
        {
            "tag": "BedDeflect_H",
            "pv": "rVotedBedDeflection",
            "type": "HIGH",
            "prio": "MEDIUM",
            "desc": "Anvil bed dynamic downward deflection exceeds nominal stiffness band (> 95 um)."
        },
        {
            "tag": "TrackingError_HH",
            "pv": "rRobot1_TCP_TrackingError",
            "type": "HIGH",
            "prio": "CRITICAL",
            "desc": "Robot 1 Tool Center Point dynamic contour trajectory tracking error (> 1.20 mm)."
        },
        {
            "tag": "TrackingError_H",
            "pv": "rRobot1_TCP_TrackingError",
            "type": "HIGH",
            "prio": "MEDIUM",
            "desc": "Robot 1 Tool Center Point path deviation exceeds precision band (> 0.60 mm)."
        },
        {
            "tag": "FlushTol_HH",
            "pv": "ABS(rVotedLaserFlush)",
            "type": "HIGH",
            "prio": "HIGH",
            "desc": "Coaxial optical laser hem flushness deviation exceeds scrap rejection limit (> 0.080 mm)."
        },
        {
            "tag": "FlushTol_H",
            "pv": "ABS(rVotedLaserFlush)",
            "type": "HIGH",
            "prio": "LOW",
            "desc": "Coaxial optical laser hem flushness deviation exceeds process capability warning (> 0.050 mm)."
        },
        {
            "tag": "RollerSlip_HH",
            "pv": "ABS(rRollerTangentialSlip)",
            "type": "HIGH",
            "prio": "HIGH",
            "desc": "Contact patch tangential micro-slip velocity exceeds cosmetic scuffing limit (> 45 mm/s)."
        },
        {
            "tag": "RollerSlip_H",
            "pv": "ABS(rRollerTangentialSlip)",
            "type": "HIGH",
            "prio": "LOW",
            "desc": "Contact patch tangential micro-slip velocity exceeds traction warning (> 20 mm/s)."
        },
        {
            "tag": "BearingTemp_HH",
            "pv": "rRollerBearingTemp_R1",
            "type": "HIGH",
            "prio": "CRITICAL",
            "desc": "Robot 1 roller spindle bearing core temperature exceeds thermal damage trip (> 75 deg C)."
        },
        {
            "tag": "BearingTemp_H",
            "pv": "rRollerBearingTemp_R1",
            "type": "HIGH",
            "prio": "MEDIUM",
            "desc": "Robot 1 roller spindle bearing core temperature exceeds warning threshold (> 60 deg C)."
        }
    ]

    for item in alarms:
        tag = item["tag"]
        pv = item["pv"]
        typ = item["type"]
        prio = item["prio"]
        desc = item["desc"]

        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM: {tag} | PRIORITY: {prio} *)")
        lines.append(f"(* DESCRIPTION: {desc} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")

        if typ == "HIGH":
            lines.append(f"(* Trip Condition Evaluation with TON Debounce (50 ms) *)")
            lines.append(f"tDebounce_{tag}(IN := ({pv} > rLimit_{tag}), PT := T#50MS);")
            lines.append(f"IF tDebounce_{tag}.Q THEN")
            lines.append(f"    bAlm_{tag}   := TRUE;")
            lines.append(f"    bUnack_{tag} := TRUE;")
            lines.append(f"END_IF;")
            lines.append("")
            lines.append(f"(* Acknowledgment from HMI operator *)")
            lines.append(f"IF bAckAlarm THEN")
            lines.append(f"    bUnack_{tag} := FALSE;")
            lines.append(f"END_IF;")
            lines.append("")
            lines.append(f"(* Return to Normal with Deadband Hysteresis *)")
            lines.append(f"IF ({pv} < (rLimit_{tag} - rDeadband_{tag})) AND (NOT bUnack_{tag}) THEN")
            lines.append(f"    bAlm_{tag} := FALSE;")
            lines.append(f"END_IF;")
            lines.append("")
            lines.append(f"(* Master System Fault Reset *)")
            lines.append(f"IF bResetFault AND ({pv} < (rLimit_{tag} - rDeadband_{tag})) THEN")
            lines.append(f"    bAlm_{tag}   := FALSE;")
            lines.append(f"    bUnack_{tag} := FALSE;")
            lines.append(f"END_IF;")
        else:
            lines.append(f"(* Trip Condition Evaluation with TON Debounce (50 ms) *)")
            lines.append(f"tDebounce_{tag}(IN := ({pv} < rLimit_{tag}), PT := T#50MS);")
            lines.append(f"IF tDebounce_{tag}.Q THEN")
            lines.append(f"    bAlm_{tag}   := TRUE;")
            lines.append(f"    bUnack_{tag} := TRUE;")
            lines.append(f"END_IF;")
            lines.append("")
            lines.append(f"(* Acknowledgment from HMI operator *)")
            lines.append(f"IF bAckAlarm THEN")
            lines.append(f"    bUnack_{tag} := FALSE;")
            lines.append(f"END_IF;")
            lines.append("")
            lines.append(f"(* Return to Normal with Deadband Hysteresis *)")
            lines.append(f"IF ({pv} > (rLimit_{tag} + rDeadband_{tag})) AND (NOT bUnack_{tag}) THEN")
            lines.append(f"    bAlm_{tag} := FALSE;")
            lines.append(f"END_IF;")
            lines.append("")
            lines.append(f"(* Master System Fault Reset *)")
            lines.append(f"IF bResetFault AND ({pv} > (rLimit_{tag} + rDeadband_{tag})) THEN")
            lines.append(f"    bAlm_{tag}   := FALSE;")
            lines.append(f"    bUnack_{tag} := FALSE;")
            lines.append(f"END_IF;")

        lines.append("")

    # Escalation to ABORTING
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* CRITICAL ALARM PRIORITY ESCALATION TO PackML ABORTING                                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF bAlm_ForceOverload_HH OR")
    lines.append("   bAlm_SheetFracture_HH OR")
    lines.append("   bAlm_AdhesiveThin_HH OR")
    lines.append("   bAlm_BedPressLoss_LL OR")
    lines.append("   bAlm_BedDeflect_HH OR")
    lines.append("   bAlm_TrackingError_HH OR")
    lines.append("   bAlm_BearingTemp_HH THEN")
    lines.append("    IF (ePackMLState = 10) OR (ePackMLState = 2) THEN")
    lines.append("        ePackMLState := 13; (* Rapid Safety Abort *)")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p6()
    print(f"Generated Phase 6 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p6_alarms.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Created scratch/hemming/hemming_p6_alarms.py successfully.")

if __name__ == "__main__":
    build_p6()
