"""
p7_safety.py
Generates Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks.
"""

def generate_safety() -> str:
    lines = []
    lines.append("(* ============================================================================================================ *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                       *)")
    lines.append("(* ============================================================================================================ *)")
    safety_pairs = [
        ("EStop", "bSafetyEStop_ChA", "bSafetyEStop_ChB", 30.0, "Master Dual-Channel Emergency Stop Loop"),
        ("AOPDFront", "bLightCurtainFront_ChA", "bLightCurtainFront_ChB", 40.0, "Front Type 4 AOPD Light Curtain"),
        ("AOPDRear", "bLightCurtainRear_ChA", "bLightCurtainRear_ChB", 40.0, "Rear Type 4 AOPD Light Curtain"),
        ("GuardDoors", "bSafetyGateDoors_ChA", "bSafetyGateDoors_ChB", 50.0, "Die Area Interlocked Safety Guard Doors"),
        ("DualValve", "bDualValveFbk_ChA", "bDualValveFbk_ChB", 24.0, "Dual Clutch/Brake Safety Valve Spool Monitor"),
        ("WedgeLocks", "bWedgeLockRetract_ChA", "bWedgeLockRetract_ChB", 50.0, "Mechanical Ram Locking Wedge Blocks"),
        ("BolsterClamp", "bBolsterClamped_ChA", "bBolsterClamped_ChB", 50.0, "Moving Bolster Hydraulic Lock Interlock"),
    ]

    for nm, chA, chB, lim_ms, desc in safety_pairs:
        lines.append(f"(* --- Cat 4 Dual-Channel Cross-Monitor: {desc} (Max Discrepancy <= {lim_ms} [ms]) --- *)")
        lines.append(f"IF ({chA} XOR {chB}) THEN")
        lines.append(f"    rSIF_{nm}_DiscTmr_ms := rSIF_{nm}_DiscTmr_ms + rCycleTime_ms;")
        lines.append(f"    IF rSIF_{nm}_DiscTmr_ms >= {lim_ms:.1f} THEN")
        lines.append(f"        bSIF_{nm}_DiscFault := TRUE;")
        lines.append("    END_IF;")
        lines.append("ELSE")
        lines.append(f"    rSIF_{nm}_DiscTmr_ms := 0.0;")
        lines.append("END_IF;")
        lines.append(f"bSIF_{nm}_Healthy := {chA} AND {chB} AND (NOT bSIF_{nm}_DiscFault);")
        lines.append("")

    lines.append("(* --- Dual Press Clutch/Brake Valve Dynamic Cycle-by-Cycle Self-Test --- *)")
    lines.append("IF bStrokeWrapPulse THEN")
    lines.append("    bSIF_DualValveCycleCheckOK := bDualValveFbk_ChA AND bDualValveFbk_ChB;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- Safe Limited Speed (SLS <= 10 [spm] = 60.0 [deg/s]) Enforcement in Inching Mode --- *)")
    lines.append("IF iPackMLMode = 3 THEN")
    lines.append("    bCmdSafeLimitedSpeed := TRUE;")
    lines.append("    IF ABS(rCmdMainServoSpeed_deg_s) > 60.0 THEN")
    lines.append("        bSIF_SLS_SpeedViolation := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bCmdSafeLimitedSpeed := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- Instantaneous Over-Tonnage & Eccentric Moment Cat 4 Hardware Trip --- *)")
    lines.append("IF (rTotalTonnage_kN > 26250.0) OR (rAbsEccMomentX_kNm > 3500.0) OR (rAbsEccMomentY_kNm > 3100.0) THEN")
    lines.append("    bSIF_OverTonnageHardwareTrip := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- Dynamic Brake Stopping Time (<= 120 [ms]) & Overrun Angle Monitor --- *)")
    lines.append("IF (iPackMLState = 8) AND (ABS(rSlideVel_mm_s) > 5.0) THEN")
    lines.append("    IF rSIF_BrakeStopTmr_ms = 0.0 THEN")
    lines.append("        rSIF_StopStartAngle_deg := rVotedCrankAngle_deg;")
    lines.append("    END_IF;")
    lines.append("    rSIF_BrakeStopTmr_ms := rSIF_BrakeStopTmr_ms + rCycleTime_ms;")
    lines.append("    rSIF_BrakeOverrun_deg := ABS(rVotedCrankAngle_deg - rSIF_StopStartAngle_deg);")
    lines.append("    IF rSIF_BrakeStopTmr_ms > 120.0 THEN")
    lines.append("        bSIF_BrakeTestFault := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF ABS(rSlideVel_mm_s) <= 5.0 THEN")
    lines.append("        rSIF_BrakeStopTmr_ms := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- Master Cat 4 / PL e Safety Permissive & Latched Trip Logic --- *)")
    lines.append("IF (NOT bSIF_EStop_Healthy) OR (NOT bSIF_GuardDoors_Healthy) OR (NOT bSIF_DualValveCycleCheckOK) OR bSIF_BrakeTestFault OR bSIF_OverTonnageHardwareTrip OR bSIF_SLS_SpeedViolation THEN")
    lines.append("    bSafetyTripLatched := TRUE;")
    lines.append("END_IF;")
    lines.append("IF (iPackMLState = 6) AND ((NOT bSIF_AOPDFront_Healthy) OR (NOT bSIF_AOPDRear_Healthy)) THEN")
    lines.append("    bSafetyTripLatched := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Dedicated Rising-Edge Blue Safety Reset Arbitration *)")
    lines.append("IF bSafetyResetPulse AND (NOT bPrevSafetyResetPulse) THEN")
    lines.append("    IF bSafetyEStop_ChA AND bSafetyEStop_ChB AND bLightCurtainFront_ChA AND bLightCurtainFront_ChB AND bLightCurtainRear_ChA AND bLightCurtainRear_ChB AND bSafetyGateDoors_ChA AND bSafetyGateDoors_ChB THEN")
    lines.append("        bSIF_EStop_DiscFault := FALSE;")
    lines.append("        bSIF_AOPDFront_DiscFault := FALSE;")
    lines.append("        bSIF_AOPDRear_DiscFault := FALSE;")
    lines.append("        bSIF_GuardDoors_DiscFault := FALSE;")
    lines.append("        bSIF_DualValve_DiscFault := FALSE;")
    lines.append("        bSIF_WedgeLocks_DiscFault := FALSE;")
    lines.append("        bSIF_BolsterClamp_DiscFault := FALSE;")
    lines.append("        bSIF_BrakeTestFault := FALSE;")
    lines.append("        bSIF_DualValveCycleCheckOK := TRUE;")
    lines.append("        bSIF_OverTonnageHardwareTrip := FALSE;")
    lines.append("        bSIF_SLS_SpeedViolation := FALSE;")
    lines.append("        bSafetyTripLatched := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("bPrevSafetyResetPulse := bSafetyResetPulse;")
    lines.append("")
    lines.append("bSafetyPermissiveOK := bSIF_EStop_Healthy AND bSIF_AOPDFront_Healthy AND bSIF_AOPDRear_Healthy AND bSIF_GuardDoors_Healthy AND bSIF_BolsterClamp_Healthy AND (NOT bSafetyTripLatched);")
    lines.append("bCmdDualSafetyValveOut := bSafetyPermissiveOK AND ((iPackMLState = 3) OR (iPackMLState = 6) OR (iPackMLState = 7) OR (iPackMLState = 12) OR (iPackMLState = 14) OR (iPackMLState = 16));")
    lines.append("bCmdWedgeLockEngage := (NOT bSafetyPermissiveOK) OR (iPackMLState = 2) OR (iPackMLState = 9) OR (iPackMLMode = 5);")
    lines.append("bCmdSafeTorqueOff := (NOT bSafetyPermissiveOK) OR (iPackMLState = 8) OR (iPackMLState = 9);")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_safety()
    print(f"p7_safety length: {len(s):,} chars")
