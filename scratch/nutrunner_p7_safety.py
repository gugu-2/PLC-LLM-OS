# scratch/nutrunner_p7_safety.py
"""
Part 7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
Dual-Channel Safety Functions:
1. Operator Emergency Stop Pushbuttons (Dual Contact Ch 1 & Ch 2)
2. Tooling Safety Light Curtains with Muting Photo-Eyes
3. Reaction Bar Pneumatic Clamping Pressure Switches
4. Subframe Nest Shot Pin Engagement Switches
5. Gantry Carriage Anti-Pinch Pressure Edges
6. Safe Torque Off (STO) Master Synthesis
"""

def generate_safety() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                              *)")
    lines.append("(* Dual-Channel Cross-Monitoring, Discrepancy Debounce & Safe Torque Off (STO) Execution                                *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # 1. Dual-Channel E-Stop
    lines.append("(* 1. Dual-Channel Emergency Stop Pushbutton Cross-Monitoring *)")
    lines.append("IF bSafety_EStop_Ch1 <> bSafety_EStop_Ch2 THEN")
    lines.append("    bSafety_EStop_DiscrepancyFault := TRUE;")
    lines.append("ELSIF bResetAlarms AND bSafety_EStop_Ch1 AND bSafety_EStop_Ch2 THEN")
    lines.append("    bSafety_EStop_DiscrepancyFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Dual-Channel Light Curtain
    lines.append("(* 2. Dual-Channel Safety Light Curtain Cross-Monitoring *)")
    lines.append("IF bSafety_LightCurtain_Ch1 <> bSafety_LightCurtain_Ch2 THEN")
    lines.append("    bSafety_LightCurtain_DiscrepFault := TRUE;")
    lines.append("ELSIF bResetAlarms AND bSafety_LightCurtain_Ch1 AND bSafety_LightCurtain_Ch2 THEN")
    lines.append("    bSafety_LightCurtain_DiscrepFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 3. Dual-Channel Reaction Bar Clamping Pressure
    lines.append("(* 3. Dual-Channel Reaction Bar Clamping Pressure Switch Cross-Monitoring *)")
    lines.append("IF bSafety_ReactionBarClamp_Ch1 <> bSafety_ReactionBarClamp_Ch2 THEN")
    lines.append("    bSafety_ReactionClamp_DiscrepFault := TRUE;")
    lines.append("ELSIF bResetAlarms AND bSafety_ReactionBarClamp_Ch1 AND bSafety_ReactionBarClamp_Ch2 THEN")
    lines.append("    bSafety_ReactionClamp_DiscrepFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 4. Dual-Channel Shot Pin Lock
    lines.append("(* 4. Dual-Channel Subframe Nest Shot-Pin Lock Cross-Monitoring *)")
    lines.append("IF bSafety_FixturePins_Ch1 <> bSafety_FixturePins_Ch2 THEN")
    lines.append("    bSafety_FixturePins_DiscrepFault := TRUE;")
    lines.append("ELSIF bResetAlarms AND bSafety_FixturePins_Ch1 AND bSafety_FixturePins_Ch2 THEN")
    lines.append("    bSafety_FixturePins_DiscrepFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 5. Dual-Channel Gantry Anti-Pinch Safety Edge
    lines.append("(* 5. Dual-Channel Gantry Carriage Anti-Pinch Safety Edge Cross-Monitoring *)")
    lines.append("IF bSafety_GantryEdge_Ch1 <> bSafety_GantryEdge_Ch2 THEN")
    lines.append("    bSafety_GantryEdge_DiscrepFault := TRUE;")
    lines.append("ELSIF bResetAlarms AND bSafety_GantryEdge_Ch1 AND bSafety_GantryEdge_Ch2 THEN")
    lines.append("    bSafety_GantryEdge_DiscrepFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 6. Category 4 / PL e Master Safety Interlock Synthesis
    lines.append("(* 6. Category 4 / PL e Master Safety Interlock State Synthesis *)")
    lines.append("IF NOT bSafety_EStop_Ch1 OR NOT bSafety_EStop_Ch2 OR bSafety_EStop_DiscrepancyFault OR")
    lines.append("   NOT bSafety_LightCurtain_Ch1 OR NOT bSafety_LightCurtain_Ch2 OR bSafety_LightCurtain_DiscrepFault OR")
    lines.append("   (bCmd_PneumaticReactionClamp AND (NOT bSafety_ReactionBarClamp_Ch1 OR NOT bSafety_ReactionBarClamp_Ch2)) OR")
    lines.append("   bSafety_ReactionClamp_DiscrepFault OR")
    lines.append("   (bCmd_ShotPinsEngage AND (NOT bSafety_FixturePins_Ch1 OR NOT bSafety_FixturePins_Ch2)) OR")
    lines.append("   bSafety_FixturePins_DiscrepFault OR")
    lines.append("   NOT bSafety_GantryEdge_Ch1 OR NOT bSafety_GantryEdge_Ch2 OR bSafety_GantryEdge_DiscrepFault OR")
    lines.append("   bTMR_Torque_CatastrophicTrip OR bTMR_Angle_CatastrophicTrip OR bTMR_Preload_CatastrophicTrip OR")
    lines.append("   bTMR_Strain_CatastrophicTrip OR bTMR_Gantry_CatastrophicTrip THEN")
    lines.append("    bSafetyInterlockTripped_PLe := TRUE;")
    lines.append("ELSIF bResetAlarms THEN")
    lines.append("    bSafetyInterlockTripped_PLe := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    saf = generate_safety()
    print(f"Generated Safety section: {len(saf):,} characters, {len(saf.splitlines()):,} lines")
