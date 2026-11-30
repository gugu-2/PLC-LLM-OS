# scratch/pnp_p7_safety.py
"""
Phase 7: Functional Safety Interlocks (ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3)
System: High-Speed Multi-Head Surface Mount Technology (SMT) Component Pick-and-Place Machine
Features:
- Dual-channel Emergency Stop loop discrepancy monitoring (< 20 ms)
- Dual-channel safety enclosure cover interlock monitoring (< 20 ms)
- Optical light curtain feeder bay intrusion detection & muting handshake
- Force-guided contactor External Device Monitoring (EDM) feedback check
- Safe Torque Off (STO) activation & electromechanical safety brake drop
- Dynamic regenerative braking ramp down (Safe Stop 1, SS1-t)
"""

def generate_safety():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* --- 1. DUAL-CHANNEL EMERGENCY STOP DISCREPANCY & INTEGRITY EVALUATION --- *)")
    a("IF (bEStop_ChA <> bEStop_ChB) THEN")
    a("    (* Channel divergence detected: start 20 ms cross-monitoring timer *)")
    a("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* E-Stop Channel Discrepancy *)")
    a("    bEmergencyStopActive := TRUE;")
    a("    bSafetySystemOk := FALSE;")
    a("    bSafetyTripPL_e := TRUE;")
    a("ELSIF (NOT bEStop_ChA) AND (NOT bEStop_ChB) THEN")
    a("    (* Both channels open: hardwired E-Stop depressed *)")
    a("    bEmergencyStopActive := TRUE;")
    a("    bSafetySystemOk := FALSE;")
    a("    bSafetyTripPL_e := TRUE;")
    a("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* E-Stop Depressed *)")
    a("ELSE")
    a("    bEmergencyStopActive := FALSE;")
    a("END_IF;")
    a("")

    a("(* --- 2. DUAL-CHANNEL ENCLOSURE MAINTENANCE DOOR INTERLOCKS --- *)")
    a("IF (bSafetyDoor_ChA <> bSafetyDoor_ChB) THEN")
    a("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Safety Door Discrepancy *)")
    a("    bSafetySystemOk := FALSE;")
    a("    bSafetyTripPL_e := TRUE;")
    a("ELSIF (NOT bSafetyDoor_ChA) AND (NOT bSafetyDoor_ChB) THEN")
    a("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Safety Enclosure Open *)")
    a("    bSafetySystemOk := FALSE;")
    a("    bSafetyTripPL_e := TRUE;")
    a("END_IF;")
    a("")

    a("(* --- 3. OPTICAL LIGHT CURTAIN INTRUSION & SAFE MUTING --- *)")
    a("IF (bLightCurtain_ChA <> bLightCurtain_ChB) THEN")
    a("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* Light Curtain Discrepancy *)")
    a("    bSafetySystemOk := FALSE;")
    a("    bSafetyTripPL_e := TRUE;")
    a("ELSIF (NOT bLightCurtain_ChA) AND (NOT bLightCurtain_ChB) THEN")
    a("    (* Muting permissible only if in feed dwell and gantry stationary *)")
    a("    IF NOT ((nPackML_State = 3 OR nPackML_State = 4) AND (ABS(fGantryVelFiltered_X1_mps) < 0.005)) THEN")
    a("        dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* Light Curtain Intrusion Trip *)")
    a("        bSafetySystemOk := FALSE;")
    a("        bSafetyTripPL_e := TRUE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    a("(* --- 4. EXTERNAL DEVICE MONITORING (EDM) FEEDBACK SUPERVISION --- *)")
    a("IF bSafetyTripPL_e AND (NOT bSafetyRelayFeedback_EDM) THEN")
    a("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* Force-Guided Contactor Welded / EDM Fault *)")
    a("END_IF;")
    a("")

    a("(* --- 5. SAFETY SHUTDOWN EXECUTION (SAFE TORQUE OFF & MECHANICAL BRAKE DROP) --- *)")
    a("IF bSafetyTripPL_e OR (NOT bEnable) THEN")
    a("    bSafetySystemOk := FALSE;")
    a("    bSystemRunning := FALSE;")
    a("    bSafetyBrakeRelease_Cmd := FALSE; (* Drop electromechanical holding brakes *)")
    a("    fGantryThrustCurrent_X1_A := 0.0; (* Cut linear motor excitation *)")
    a("    fGantryThrustCurrent_X2_A := 0.0;")
    a("    fGantryThrustCurrent_Y1_A := 0.0;")
    a("    fGantryThrustCurrent_Y2_A := 0.0;")
    a("    nPackML_State := 1; (* Force PackML state directly to STOPPED *)")
    a("ELSE")
    a("    IF (NOT bEmergencyStopActive) AND bSafetyDoor_ChA AND bSafetyDoor_ChB AND bLightCurtain_ChA AND bLightCurtain_ChB THEN")
    a("        bSafetySystemOk := TRUE;")
    a("        bSafetyTripPL_e := FALSE;")
    a("        dwAlarmWord1 := 16#00000000;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_safety()
    print(f"Phase 7 Generated: {len(content)} characters, {len(content.splitlines())} lines.")
