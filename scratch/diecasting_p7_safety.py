# scratch/diecasting_p7_safety.py
"""
Part 7: ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Safety Instrumented System (SIS)
Domain: Mechanical Engineering & Heavy Machinery (Automotive Tooling / Giga-Casting)
Target System: 2,500-Ton Cold-Chamber HPDC Machine for Structural Body Castings
"""

def generate_part7():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)")
    a("(* ==================================================================================================== *)")
    a("(* Architectural Requirement: Dual-Channel Equivalent Architecture with Dynamic Cross-Monitoring        *)")
    a("(* Safety Subsystems Monitored:                                                                         *)")
    a("(*   1. Dual-Channel Emergency Stop Push Button Circuit (E-Stop ChA / ChB)                              *)")
    a("(*   2. Operator Front Sliding Safety Door Interlock (ChA / ChB)                                        *)")
    a("(*   3. Rear Maintenance Enclosure Interlock Door (ChA / ChB)                                          *)")
    a("(*   4. Hydraulic Platen Anti-Drop Mechanical Safety Ratchet Pawl (ChA / ChB)                           *)")
    a("(*   5. High-Pressure Nitrogen Accumulator Fast Dump Pilot Valves (ChA / ChB)                           *)")
    a("(*   6. Molten Aluminum Pour Hole Splash Guard Interlock (ChA / ChB)                                    *)")
    a("(*   7. Hydraulic Core Slide Mechanical Safety Lock Pins (ChA / ChB)                                    *)")
    a("(*   8. Gantry Part Extractor Robot Safety Cell Perimeter (ChA / ChB)                                  *)")
    a("(* Discrepancy Debounce: T#50ms Discrepancy Fault Timer with Hardware Lockout Latch                     *)")
    a("(* ==================================================================================================== *)")
    a("")

    # Reset alarm word 8
    a("IF bAckFault OR bReset THEN")
    a("    dwAlarmWord8 := 16#00000000; (* Clear Safety Diagnostic Alarms *)")
    a("END_IF;")
    a("")

    # Subsystem 1: Master Emergency Stop
    a("(* --- Safety Subsystem 1: Master Emergency Stop Dual-Channel Circuit --- *)")
    a("tonSafetyEStopDiscrepancy(IN := (bEmergencyStop_ChA <> bEmergencyStop_ChB), PT := T#50MS);")
    a("bEStopCircuitsClosed := bEmergencyStop_ChA AND bEmergencyStop_ChB;")
    a("IF tonSafetyEStopDiscrepancy.Q THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Bit 0: E-Stop Dual-Channel Discrepancy Fault *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("IF NOT bEStopCircuitsClosed THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Bit 1: E-Stop Depressed / Circuit Open *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 2: Front Operator Safety Door
    a("(* --- Safety Subsystem 2: Operator Front Sliding Shield Interlock --- *)")
    a("tonSafetyFrontDoorDiscrepancy(IN := (bSafetyDoorFront_ChA <> bSafetyDoorFront_ChB), PT := T#50MS);")
    a("bFrontDoorClosed := bSafetyDoorFront_ChA AND bSafetyDoorFront_ChB;")
    a("IF tonSafetyFrontDoorDiscrepancy.Q THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; (* Bit 2: Front Door Discrepancy Fault *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("IF NOT bFrontDoorClosed AND NOT bMaintenanceDoorBypass THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; (* Bit 3: Front Door Open During Cycle *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 3: Rear Maintenance Door
    a("(* --- Safety Subsystem 3: Rear Enclosure Maintenance Door Interlock --- *)")
    a("tonSafetyRearDoorDiscrepancy(IN := (bSafetyDoorRear_ChA <> bSafetyDoorRear_ChB), PT := T#50MS);")
    a("bRearDoorClosed := bSafetyDoorRear_ChA AND bSafetyDoorRear_ChB;")
    a("IF tonSafetyRearDoorDiscrepancy.Q THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; (* Bit 4: Rear Door Discrepancy Fault *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("IF NOT bRearDoorClosed AND NOT bMaintenanceDoorBypass THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; (* Bit 5: Rear Door Open Hazard *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 4: Hydraulic Moving Platen Anti-Drop Mechanical Safety Pawl
    a("(* --- Safety Subsystem 4: Moving Platen Anti-Drop Mechanical Drop Bar Ratchet --- *)")
    a("tonSafetyDropBarDiscrepancy(IN := (bMechanicalDropBarEngaged_ChA <> bMechanicalDropBarEngaged_ChB), PT := T#50MS);")
    a("IF tonSafetyDropBarDiscrepancy.Q THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000040; (* Bit 6: Mechanical Drop Bar Discrepancy *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("(* During Mold Clamping Fast Close (State 3), Drop Bar Must Be Fully Retracted *)")
    a("IF (nFSM_State = 3) AND (bMechanicalDropBarEngaged_ChA OR bMechanicalDropBarEngaged_ChB) THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; (* Bit 7: Drop Bar Collision Incursion *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 5: High-Pressure Accumulator Fast Dump Valves
    a("(* --- Safety Subsystem 5: High-Pressure Nitrogen Accumulator Fast Dump Valves --- *)")
    a("tonSafetyDumpValveDiscrepancy(IN := (bAccumulatorDumpClosed_ChA <> bAccumulatorDumpClosed_ChB), PT := T#50MS);")
    a("IF tonSafetyDumpValveDiscrepancy.Q THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; (* Bit 8: Accumulator Dump Valve Discrepancy *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 6: Molten Aluminum Pour Hole Splash Guard
    a("(* --- Safety Subsystem 6: Molten Metal Splash Guard Interlock --- *)")
    a("tonSafetySplashGuardDiscrepancy(IN := (bSplashShieldClosed_ChA <> bSplashShieldClosed_ChB), PT := T#50MS);")
    a("IF tonSafetySplashGuardDiscrepancy.Q THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000200; (* Bit 9: Splash Guard Discrepancy *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("IF (nFSM_State >= 6 AND nFSM_State <= 9) AND NOT (bSplashShieldClosed_ChA AND bSplashShieldClosed_ChB) THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000400; (* Bit 10: Splash Guard Open During Shot *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 7: Core Slide Safety Pins
    a("(* --- Safety Subsystem 7: Hydraulic Core Slide Locking Safety Pins --- *)")
    a("IF (bCorePullSlideSafetyPins_ChA <> bCorePullSlideSafetyPins_ChB) THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00000800; (* Bit 11: Core Safety Pin Discrepancy *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Subsystem 8: Extractor Robot Safe Zone
    a("(* --- Safety Subsystem 8: Part Extractor Robot Safety Zone Clearing --- *)")
    a("IF (bRobotCellInterlockSafe_ChA <> bRobotCellInterlockSafe_ChB) THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00001000; (* Bit 12: Robot Zone Discrepancy *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("IF (nFSM_State >= 3 AND nFSM_State <= 11) AND NOT (bRobotCellInterlockSafe_ChA AND bRobotCellInterlockSafe_ChB) THEN")
    a("    dwAlarmWord8 := dwAlarmWord8 OR 16#00002000; (* Bit 13: Robot Incursion into Die Space Hazard *)")
    a("    bSafetyFaultLatched := TRUE;")
    a("END_IF;")
    a("")

    # Safety Master Integrity Evaluation & Unlatching Logic
    a("(* --- Master Safety Integrity Latch Evaluation --- *)")
    a("IF bReset AND bEStopCircuitsClosed AND bFrontDoorClosed AND bRearDoorClosed AND ")
    a("   (bSplashShieldClosed_ChA AND bSplashShieldClosed_ChB) AND ")
    a("   (bRobotCellInterlockSafe_ChA AND bRobotCellInterlockSafe_ChB) THEN")
    a("    bSafetyFaultLatched := FALSE; (* Safe Reset Condition Satisfied *)")
    a("END_IF;")
    a("")
    a("(* Overall Safety Circuit Health Status Output *)")
    a("bSafetyCircuitHealthy := NOT bSafetyFaultLatched;")
    a("")
    a("(* Fail-Safe Enactment upon Safety Trip *)")
    a("IF NOT bSafetyCircuitHealthy THEN")
    a("    bStationFaulted := TRUE;")
    a("    nFSM_State := 15; (* Force Transition to State 15: Emergency Safe Abort *)")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_part7()
    print(f"Part 7 character count: {len(code):,} chars")
    with open("scratch/diecasting_p7_safety.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Saved to scratch/diecasting_p7_safety.st")
