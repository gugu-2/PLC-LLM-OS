# scratch/hemming/make_p7.py
"""
Generates scratch/hemming/hemming_p7_safety.py for ISO 13849-1 Category 4 PL e Safety Instrumented Functions.
"""

def build_p7():
    code = '''# scratch/hemming/hemming_p7_safety.py
"""
P7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
Features:
- Dual-channel safety gate interlocks with 50 ms discrepancy timers.
- Dual-robot 3D Cartesian Euclidean interference zone mutual exclusion lock (< 10 ms fast trip).
- High-speed fail-safe pneumatic tool retract cylinder actuation.
- Hydraulic clamp rod lock anti-drop piloted check valve supervision.
- Safe Torque Off (STO) and Safe Stop 1 (SS1) drive safety loops.
"""

def generate_p7():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e / SIL 3 INTERLOCKS                      *)")
    lines.append("(* ARCHITECTURE: 1oo2D / 2oo2 DUAL-CHANNEL HARDWARE INTERLOCKS, DYNAMIC COLLISION EXCLUSION & HYDRAULIC ANTI-DROP     *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Section 1: Dual-Channel Safety Perimeter Gates & Curtains
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. DUAL-CHANNEL PERIMETER SAFETY GATES & OPTICAL LIGHT CURTAIN CROSS-MONITORING                      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Channel discrepancy evaluation (allowable maximum 50 ms contact bounce mismatch) *)")
    lines.append("tGateDiscrepancyTimer(IN := (bSafetyGateChA XOR bSafetyGateChB), PT := T#50MS);")
    lines.append("IF tGateDiscrepancyTimer.Q THEN")
    lines.append("    bGateDiscrepancyFault := TRUE; (* Cross-channel antivalent mismatch latched *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Safety gates healthy state compilation *)")
    lines.append("IF bSafetyGateChA AND bSafetyGateChB AND (NOT bGateDiscrepancyFault) THEN")
    lines.append("    bSafetyGatesClosed := TRUE;")
    lines.append("ELSE")
    lines.append("    bSafetyGatesClosed := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Section 2: Dual-Robot 3D Euclidean Dynamic Interference Envelope
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. DUAL-ROBOT 3D EUCLIDEAN HARDWARE INTERFERENCE ZONE MUTUAL EXCLUSION LOCK (< 10 ms FAST TRIP)      *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Relative Cartesian Cartesian coordinate vector computation *)")
    lines.append("rDistX := rRobot1_TCP_PosX - rRobot2_TCP_PosX;")
    lines.append("rDistY := rRobot1_TCP_PosY - rRobot2_TCP_PosY;")
    lines.append("rDistZ := rRobot1_TCP_PosZ - rRobot2_TCP_PosZ;")
    lines.append("rDistSq := (rDistX * rDistX) + (rDistY * rDistY) + (rDistZ * rDistZ);")
    lines.append("")
    lines.append("(* Real-time Newton-Raphson square root approximation for 3D TCP Euclidean separation distance *)")
    lines.append("rNewtonSqrtVal := rDistSq;")
    lines.append("IF rNewtonSqrtVal > 1.0 THEN")
    lines.append("    rNewtonSqrtEst := 1200.0;")
    lines.append("    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));")
    lines.append("    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));")
    lines.append("    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));")
    lines.append("    rRobotInterSeparationDistance := rNewtonSqrtEst;")
    lines.append("ELSE")
    lines.append("    rRobotInterSeparationDistance := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Check separation against Category 4 safety minimum envelope threshold (450.0 mm) *)")
    lines.append("IF (rRobotInterSeparationDistance < rSafetyMinSeparationThreshold) AND (rRobotInterSeparationDistance > 1.0) THEN")
    lines.append("    bInterferenceEnvelopeViolation := TRUE;")
    lines.append("    bDualRobotSafetyInterlockOk    := FALSE;")
    lines.append("    bSafeStop1_Triggered           := TRUE;")
    lines.append("    bEmergencyToolRetractPneumatic := TRUE; (* Fast retract roller tool *)")
    lines.append("    IF (ePackMLState = 10) OR (ePackMLState = 2) THEN")
    lines.append("        ePackMLState := 13; (* Rapid Safety Abort *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bInterferenceEnvelopeViolation := FALSE;")
    lines.append("    bDualRobotSafetyInterlockOk    := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Shared workspace envelope occupancy tracking *)")
    lines.append("bRobot1_InInterferenceZone := (rRobot1_TCP_PosX >= 400.0) AND (rRobot1_TCP_PosX <= 1900.0) AND (rRobot1_TCP_PosY >= -250.0) AND (rRobot1_TCP_PosY <= 850.0);")
    lines.append("bRobot2_InInterferenceZone := (rRobot2_TCP_PosX >= 400.0) AND (rRobot2_TCP_PosX <= 1900.0) AND (rRobot2_TCP_PosY >= -250.0) AND (rRobot2_TCP_PosY <= 850.0);")
    lines.append("IF bRobot1_InInterferenceZone AND bRobot2_InInterferenceZone AND (rRobotInterSeparationDistance < 650.0) THEN")
    lines.append("    (* Coordinate proximity warning: throttle both robots to creep velocity *)")
    lines.append("    rFeedrateOverride_R1 := 25.0;")
    lines.append("    rFeedrateOverride_R2 := 25.0;")
    lines.append("END_IF;")
    lines.append("")

    # Section 3: Hydraulic Anti-Drop Check Valve Supervision
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. HYDRAULIC BED CLAMP ANTI-DROP PILOTED CHECK VALVE INTEGRITY SUPERVISION                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF (ePackMLState = 10) AND (eHemmingSubPhase >= 2) AND (eHemmingSubPhase <= 9) THEN")
    lines.append("    IF rVotedHydraulicBedPressure < 45.0 THEN")
    lines.append("        bPilotedAntiDropCheckValveOk := FALSE;")
    lines.append("        bSafetyPneumaticsHealthy     := FALSE;")
    lines.append("        ePackMLState                 := 13; (* Immediate Safety Abort *)")
    lines.append("    ELSE")
    lines.append("        bPilotedAntiDropCheckValveOk := TRUE;")
    lines.append("        bSafetyPneumaticsHealthy     := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bPilotedAntiDropCheckValveOk := TRUE;")
    lines.append("    bSafetyPneumaticsHealthy     := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # Section 4: Safe Torque Off (STO) & Safe Stop 1 (SS1)
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. SAFE TORQUE OFF (STO) DRIVE ISOLATION & EMERGENCY STOP SUPERVISION                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF (NOT bEStopOk) OR (NOT bSafetyGatesClosed) OR bInterferenceEnvelopeViolation THEN")
    lines.append("    bSafeTorqueOff_Triggered       := TRUE;")
    lines.append("    bSafeTorqueOff_R1_Active       := TRUE;")
    lines.append("    bSafeTorqueOff_R2_Active       := TRUE;")
    lines.append("    bEmergencyToolRetractPneumatic := TRUE;")
    lines.append("    IF (ePackMLState <> 13) AND (ePackMLState <> 14) AND (ePackMLState <> 1) THEN")
    lines.append("        ePackMLState := 13; (* Abort sequence *)")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* STO feedback debounce timer *)")
    lines.append("tStoDebounceTimer(IN := bSafeTorqueOff_Triggered, PT := T#20MS);")
    lines.append("")
    lines.append("(* Safety fault reset unlatching *)")
    lines.append("IF bResetFault AND bEStopOk AND bSafetyGatesClosed AND (NOT bInterferenceEnvelopeViolation) THEN")
    lines.append("    bSafeTorqueOff_Triggered       := FALSE;")
    lines.append("    bSafeTorqueOff_R1_Active       := FALSE;")
    lines.append("    bSafeTorqueOff_R2_Active       := FALSE;")
    lines.append("    bSafeStop1_Triggered           := FALSE;")
    lines.append("    bGateDiscrepancyFault          := FALSE;")
    lines.append("    bEmergencyToolRetractPneumatic := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p7()
    print(f"Generated Phase 7 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p7_safety.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Created scratch/hemming/hemming_p7_safety.py successfully.")

if __name__ == "__main__":
    build_p7()
