"""
Module: p7_safety.py
Generates Phase 6 of execution: ISO 13849-1 Category 4 / PL e Safety Instrumented Functions (SIF)
Covers dual-channel cross-monitored loops, discrepancy timers, rupture discs, mechanical torque clutch,
feed throat cooling trip, cutting chamber interlock, and Safe Torque Off (STO) drive interlocks.
"""

def generate_p7_safety() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   *)")
    lines.append("(* DUAL-CHANNEL REDUNDANCY, CROSS-MONITORING, FAST CLUTCH & HARDWARE SAFE TORQUE OFF (STO)  *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # 1. Dual-Channel Emergency Stop Loop Cross-Monitoring
    lines.append("(* SIF 1: Dual-Channel Emergency Stop Monitoring with 50ms Discrepancy Gate *)")
    lines.append("IF (bEstopChA_Healthy <> bEstopChB_Healthy) THEN")
    lines.append("    tSafe_EstopDiscrepTimer := tSafe_EstopDiscrepTimer + REAL_TO_TIME(rCycleTime * 1000.0);")
    lines.append("    IF (tSafe_EstopDiscrepTimer >= T#50ms) THEN")
    lines.append("        bSafeDual_EstopOk := FALSE; (* Discrepancy fault latch *)")
    lines.append("        bEmergencyStopActive := TRUE;")
    lines.append("        bSafetyTripped := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tSafe_EstopDiscrepTimer := T#0ms;")
    lines.append("    bSafeDual_EstopOk := bEstopChA_Healthy AND bEstopChB_Healthy;")
    lines.append("    IF NOT bSafeDual_EstopOk THEN")
    lines.append("        bEmergencyStopActive := TRUE;")
    lines.append("        bSafetyTripped := TRUE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Dual-Channel Safety Access Gate Monitoring
    lines.append("(* SIF 2: Enclosure Safety Access Guards Dual-Switch Monitoring *)")
    lines.append("IF (bSafetyGate1_Closed <> bSafetyGate2_Closed) THEN")
    lines.append("    tSafe_GateDiscrepTimer := tSafe_GateDiscrepTimer + REAL_TO_TIME(rCycleTime * 1000.0);")
    lines.append("    IF (tSafe_GateDiscrepTimer >= T#100ms) THEN")
    lines.append("        bSafeDual_GatesOk := FALSE;")
    lines.append("        bSafetyTripped := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    tSafe_GateDiscrepTimer := T#0ms;")
    lines.append("    bSafeDual_GatesOk := bSafetyGate1_Closed AND bSafetyGate2_Closed;")
    lines.append("    IF NOT bSafeDual_GatesOk THEN")
    lines.append("        bSafetyTripped := TRUE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # 3. High-Pressure Rupture Disc Burst Sensors
    lines.append("(* SIF 3: Barrel & Die Head Rupture Disc Burst Detection *)")
    lines.append("IF (NOT bRuptureDisc1_Intact) OR (NOT bRuptureDisc2_Intact) THEN")
    lines.append("    bSafe_RuptureDiscTripped := TRUE;")
    lines.append("    bSafetyTripped := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 4. Fast Mechanical Torque Limiter Slip Clutch Disengagement
    lines.append("(* SIF 4: High-Torque Mechanical Slip Clutch Disengagement Interlock *)")
    lines.append("IF (NOT bTorqueLimiterClutch_Engaged) OR (rTMR_MotorTorque_VotedVal >= 5800.0) THEN")
    lines.append("    bSafe_TorqueLimiterDisengaged := TRUE;")
    lines.append("    bTorqueLimiterTripCmd := TRUE;")
    lines.append("    bSafetyTripped := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 5. Feed Throat Thermal Runaway / Cooling Loss Trip
    lines.append("(* SIF 5: Feed Throat Zone 0 Thermal Runaway / Bridge Meltdown Protection *)")
    lines.append("IF (rFeedThroat_WaterTemp >= 55.0) OR (rFeedThroat_WaterFlow <= 6.0) THEN")
    lines.append("    bSafe_FeedThroatTempRunaway := TRUE;")
    lines.append("    bSafetyTripped := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 6. Underwater Pelletizer Cutting Chamber Clamping Loss
    lines.append("(* SIF 6: Underwater Pelletizer Hydraulic Chamber Lock Failure *)")
    lines.append("IF (NOT bPelletizer_ChamberLocked) AND bDiverterValve_PelletizePos THEN")
    lines.append("    bSafe_PelletChamberBreached := TRUE;")
    lines.append("    bDiverterValve_PelletizePos := FALSE; (* Immediate bypass *)")
    lines.append("    bSafetyTripped := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 7. Safe Torque Off (STO) Fast Trip Logic
    lines.append("(* SIF 7: Safe Torque Off (STO) Hardware Contact Dispatch *)")
    lines.append("IF bSafetyTripped OR (NOT bDriveSTO_Healthy) THEN")
    lines.append("    bDriveSTO_TripCmd := TRUE;")
    lines.append("    bMainDrive_RunCmd := FALSE;")
    lines.append("    rMainScrew_SpeedCmd := 0.0;")
    lines.append("    bGearPump_RunCmd := FALSE;")
    lines.append("    rGearPump_SpeedCmd := 0.0;")
    lines.append("    bFeederMaster_RunCmd := FALSE;")
    lines.append("    rFeeder1_DosingRateCmd := 0.0;")
    lines.append("    rFeeder2_DosingRateCmd := 0.0;")
    lines.append("    rFeeder3_DosingRateCmd := 0.0;")
    lines.append("    rFeeder4_DosingRateCmd := 0.0;")
    lines.append("    bSafe_STO_Dispatched := TRUE;")
    lines.append("ELSE")
    lines.append("    bDriveSTO_TripCmd := FALSE;")
    lines.append("    bSafe_STO_Dispatched := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    st_text = generate_p7_safety()
    print(f"P7 generated. Length: {len(st_text)} characters, Lines: {st_text.count(chr(10)) + 1}")
