#!/usr/bin/env python3
"""
scratch/battery_busbar/p7_safety.py
Generates Phase 6 ST: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e
Interlocks for EV Battery Module Busbar Laser Wobble Welding Cell.
Includes:
- Active Optical Laser Enclosure Wall Photodiodes Dual-Channel Interlocks (< 10 ms Beam Dump)
- Dual-Channel Maintenance Access Door Safety Switches with Discrepancy Monitoring
- Fast Safety Beam Dump Shutter Dynamic Closure External Device Monitoring (EDM)
- Cartesian Robot Gantry Anti-Collision Dual-Channel Bumper Interlocks
- Emergency Stop Loop Health & Master Safety Tripping Permissive
"""

def generate_phase7_safety() -> str:
    lines = []
    
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)")
    lines.append("(* CLASS 4 ACTIVE LASER ENCLOSURE, DUAL-CHANNEL DOOR INTERLOCKS, & 10 ms FAST SHUTTER CLOSURE EDM       *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # SIF 1: Active Laser Barrier Wall
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SIF FUNCTION 1: CLASS 4 ACTIVE OPTICAL LASER ENCLOSURE WALL PHOTODIODE BARRIER (PL e / SIL 3)        *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF (NOT bSafety_LaserEnclosureWall_CH1) OR (NOT bSafety_LaserEnclosureWall_CH2) THEN")
    lines.append("    bSafety_EnclosureWallTripped := TRUE;")
    lines.append("    bSafety_EmergencyBeamDumpLatched := TRUE;")
    lines.append("ELSIF bProcess_FaultResetCmd AND bSafety_LaserEnclosureWall_CH1 AND bSafety_LaserEnclosureWall_CH2 THEN")
    lines.append("    bSafety_EnclosureWallTripped := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 2: Dual-Channel Door Interlock & Discrepancy
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SIF FUNCTION 2: DUAL-CHANNEL ACCESS DOOR INTERLOCK SWITCHES & DISCREPANCY SUPERVISION                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF (NOT bSafety_AccessDoor_Interlock_CH1) OR (NOT bSafety_AccessDoor_Interlock_CH2) THEN")
    lines.append("    bSafety_AccessDoorTripped := TRUE;")
    lines.append("    bSafety_EmergencyBeamDumpLatched := TRUE;")
    lines.append("ELSIF bProcess_FaultResetCmd AND bSafety_AccessDoor_Interlock_CH1 AND bSafety_AccessDoor_Interlock_CH2 THEN")
    lines.append("    bSafety_AccessDoorTripped := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Dual-Channel Asynchrony / Discrepancy Monitoring (Max 50 ms allowed during transition) *)")
    lines.append("IF (bSafety_AccessDoor_Interlock_CH1 XOR bSafety_AccessDoor_Interlock_CH2) THEN")
    lines.append("    tSafety_DualChannelDiscrepTimer := tSafety_DualChannelDiscrepTimer + fCycleTime_s;")
    lines.append("    IF tSafety_DualChannelDiscrepTimer >= 0.050 THEN")
    lines.append("        bSafety_DualChannelDiscrepFault := TRUE;")
    lines.append("        bSafety_EmergencyBeamDumpLatched := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tSafety_DualChannelDiscrepTimer := 0.0;")
    lines.append("    IF bProcess_FaultResetCmd THEN")
    lines.append("        bSafety_DualChannelDiscrepFault := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 3: Fast Shutter EDM
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SIF FUNCTION 3: FAST SAFETY BEAM DUMP SHUTTER CLOSURE DYNAMIC EDM VERIFICATION (< 10 ms)             *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bLaser_FastShutter_OpenCmd THEN")
    lines.append("    (* Shutter commanded closed - verify both closed reed switches engage within 10 ms *)")
    lines.append("    IF (NOT bSafety_FastShutter_Closed_FB1) OR (NOT bSafety_FastShutter_Closed_FB2) THEN")
    lines.append("        tSafety_ShutterClosingTimer := tSafety_ShutterClosingTimer + fCycleTime_s;")
    lines.append("        IF tSafety_ShutterClosingTimer >= 0.010 THEN")
    lines.append("            bSafety_ShutterClosureFault := TRUE;")
    lines.append("            bSafety_EmergencyBeamDumpLatched := TRUE;")
    lines.append("        END_IF;")
    lines.append("    ELSE")
    lines.append("        tSafety_ShutterClosingTimer := 0.0;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tSafety_ShutterClosingTimer := 0.0;")
    lines.append("    IF bProcess_FaultResetCmd THEN")
    lines.append("        bSafety_ShutterClosureFault := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # SIF 4: Robot Gantry Anti-Collision Bumper
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SIF FUNCTION 4: CARTESIAN ROBOT GANTRY ANTI-COLLISION DUAL-CHANNEL BUMPER INTERLOCK                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF (NOT bSafety_RobotGantry_NoCollision_CH1) OR (NOT bSafety_RobotGantry_NoCollision_CH2) THEN")
    lines.append("    bSafety_GantryCollisionTripped := TRUE;")
    lines.append("    bSafety_EmergencyBeamDumpLatched := TRUE;")
    lines.append("ELSIF bProcess_FaultResetCmd AND bSafety_RobotGantry_NoCollision_CH1 AND bSafety_RobotGantry_NoCollision_CH2 THEN")
    lines.append("    bSafety_GantryCollisionTripped := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Master Safety Summary
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* MASTER SAFETY SYSTEM CONSOLIDATION & SAFE OUTPUT PERMISSIVE                                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("bSafety_SystemSafe := (NOT bSafety_EnclosureWallTripped) AND")
    lines.append("                      (NOT bSafety_AccessDoorTripped) AND")
    lines.append("                      (NOT bSafety_EmergencyBeamDumpLatched) AND")
    lines.append("                      (NOT bSafety_GantryCollisionTripped) AND")
    lines.append("                      (NOT bSafety_DualChannelDiscrepFault) AND")
    lines.append("                      (NOT bSafety_ShutterClosureFault) AND")
    lines.append("                      bProcess_EmergencyStopClear;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase7_safety()
    print(f"Generated Phase 7 Safety: {len(content):,} characters")
