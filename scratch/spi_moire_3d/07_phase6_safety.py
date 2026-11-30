"""Generates Phase 6: ISO 13849-1 Category 4 PL e Safety Instrumented System (SIS/SIF) Dual-Channel Interlocks."""

def generate() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS/SIF) DUAL-CHANNEL INTERLOCKS & STO EDM           *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("bSif_ResetEdge := bSafety_ResetPB AND NOT bSif_ResetPrev;")
    lines.append("bSif_ResetPrev := bSafety_ResetPB;")
    lines.append("")

    groups = [
        ("EStop", "EStop", "Emergency Stop Mushroom Loop"),
        ("FrontGate", "FrontGate", "Front Inspection Hood Solenoid Guard"),
        ("RearGate", "RearGate", "Rear Maintenance Door Solenoid Guard"),
        ("LaserCover", "LaserCover", "Class-1 DLP Optical Projector Cover"),
        ("L1Curtain", "L1Curtain", "Lane 1 Entry/Exit Muting Light Curtain"),
        ("L2Curtain", "L2Curtain", "Lane 2 Entry/Exit Muting Light Curtain"),
    ]
    for grp, inp, desc in groups:
        lines.append(f"(* --- Dual-Channel Cat 4 Cross-Monitoring: {desc} (500 [ms] Discrepancy Window) --- *)")
        lines.append(f"tonSif_{grp}_Disc(IN := (bSafety_{inp}_ChA XOR bSafety_{inp}_ChB), PT := T#500MS);")
        lines.append(f"IF tonSif_{grp}_Disc.Q THEN")
        lines.append(f"    bSif_{grp}_DiscFault := TRUE;")
        lines.append(f"ELSIF bSif_ResetEdge AND bSafety_{inp}_ChA AND bSafety_{inp}_ChB THEN")
        lines.append(f"    bSif_{grp}_DiscFault := FALSE;")
        lines.append(f"END_IF;")
        lines.append(f"bSif_{grp}_Ok := bSafety_{inp}_ChA AND bSafety_{inp}_ChB AND NOT bSif_{grp}_DiscFault;")
        lines.append("")

    lines.append("(* --- External Device Monitoring (EDM) for Dual-Redundant STO Safety Contactors --- *)")
    lines.append("(* When STO is disabled (bSafety_STO_EnableCmd=FALSE), EDM NC feedback must be TRUE within 150 [ms] *)")
    lines.append("tonSif_EDM_Check(IN := (NOT bSafety_STO_EnableCmd AND NOT bSafety_EDM_ContactorFb) OR (bSafety_STO_EnableCmd AND bSafety_EDM_ContactorFb), PT := T#150MS);")
    lines.append("IF tonSif_EDM_Check.Q THEN")
    lines.append("    bSif_EDM_Fault := TRUE;")
    lines.append("ELSIF bSif_ResetEdge AND bSafety_EDM_ContactorFb AND NOT bSafety_STO_EnableCmd THEN")
    lines.append("    bSif_EDM_Fault := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("bSif_AllHealthy := bSif_EStop_Ok AND bSif_FrontGate_Ok AND bSif_RearGate_Ok AND bSif_LaserCover_Ok AND bSif_L1Curtain_Ok AND bSif_L2Curtain_Ok AND NOT bSif_EDM_Fault;")
    lines.append("bSafety_InterlockTrip := NOT bSif_AllHealthy;")
    lines.append("")
    lines.append("IF bSafety_InterlockTrip OR (iFsm_State = 14) OR (iFsm_State = 15) THEN")
    lines.append("    bSafety_SafeStateActive := TRUE;")
    lines.append("    bSafety_STO_EnableCmd := FALSE;")
    lines.append("    bSafety_GuardLockCmd := FALSE;")
    lines.append("ELSE")
    lines.append("    bSafety_SafeStateActive := FALSE;")
    lines.append("    bSafety_STO_EnableCmd := (iFsm_State = 1) OR (iFsm_State = 2) OR (iFsm_State = 3) OR (iFsm_State = 4) OR (iFsm_State = 5) OR (iFsm_State = 7) OR (iFsm_State = 9) OR (iFsm_State = 12) OR (iFsm_State = 13);")
    lines.append("    (* Solenoid safety guard locks energized whenever gantry is moving or DLP is active *)")
    lines.append("    bSafety_GuardLockCmd := bSafety_STO_EnableCmd AND (ABS(rGantryX_VelAct_mm_s) > 0.5 OR ABS(rGantryY_VelAct_mm_s) > 0.5 OR bInspectionActive);")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    out = generate()
    print(f"07_phase6_safety length: {len(out):,} chars")
