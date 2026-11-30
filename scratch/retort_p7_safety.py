# scratch/retort_p7_safety.py
"""
Phase 7: ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Safety Instrumented System (SIS)
System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line
Interlocks:
  1. Door Mechanical Clamp Dual-Channel Cross-Monitoring (< 20 ms)
  2. Door Wedge Lock Dual-Channel Interlock (< 20 ms)
  3. ASME Section VIII Safety Rupture Disk Dynamic Loop Integrity
  4. Emergency Blowdown Dump Valve External Device Monitoring (EDM)
  5. Dual-Channel Emergency Stop Pushbutton Circuit (< 25 ms)
  6. Perimeter Optical Safety Light Curtains (< 20 ms)
  7. Rotor Shear Overload Breakaway Clutch Proximity Sensors (< 25 ms)
  8. Master PL e Safety Circuit Healthy Evaluation & Fail-Safe Depressurization
  9. Door Interlock Permissive (Strict Pressure <= Patm + 0.02 bar and Temp <= 40 C)
"""

def generate_safety():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time dual-channel cross-monitoring, discrepancy persistence timers, ASME Section VIII rupture disk surveillance,  *)")
    a("(* positive mechanical door clamp interlocking, and fail-safe energy dump management.                                   *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # SIF 1: Door Clamp Closed Dual-Channel Monitoring
    a("(* SIF 1: Retort Autoclave Access Door Clamp Closed Dual-Channel Monitoring (< 20 ms) *)")
    a("IF (bSafetyDoorClampClosed_ChA <> bSafetyDoorClampClosed_ChB) THEN")
    a("    tSafetyDoorDiscrepancyTimer := tSafetyDoorDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);")
    a("ELSE")
    a("    tSafetyDoorDiscrepancyTimer := T#0MS;")
    a("END_IF;")
    a("IF (tSafetyDoorDiscrepancyTimer >= T#20MS) THEN")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("END_IF;")
    a("")

    # SIF 2: Door Positive Mechanical Wedge Lock Dual-Channel Monitoring
    a("(* SIF 2: Retort Door Positive Mechanical Wedge Lock Dual-Channel Monitoring (< 20 ms) *)")
    a("IF (bSafetyDoorMechanicalLock_ChA <> bSafetyDoorMechanicalLock_ChB) THEN")
    a("    tSafetyLockDiscrepancyTimer := tSafetyLockDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);")
    a("ELSE")
    a("    tSafetyLockDiscrepancyTimer := T#0MS;")
    a("END_IF;")
    a("IF (tSafetyLockDiscrepancyTimer >= T#20MS) THEN")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("END_IF;")
    a("")

    # SIF 3: ASME Section VIII Rupture Disk Burst Sensor Dynamic Surveillance
    a("(* SIF 3: ASME Section VIII Rupture Disk Burst Sensor Loop Surveillance *)")
    a("IF (NOT bRuptureDiskBurstSensor_ChA) OR (NOT bRuptureDiskBurstSensor_ChB) THEN")
    a("    bEmergencyDepressurization_Latched := TRUE;")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("    bEmergencyBlowdownValve_Trip := TRUE; (* Force immediate full pressure blowdown dump *)")
    a("END_IF;")
    a("")

    # SIF 4: Emergency Blowdown Valve Position Feedback EDM
    a("(* SIF 4: Emergency Blowdown Valve External Device Monitoring (EDM) Cross-Check *)")
    a("IF (NOT bEmergencyBlowdownValve_Trip) THEN")
    a("    (* Valve commanded closed: Feedback must confirm closed *)")
    a("    bEDM_BlowdownValve_ChA_Feedback := bEmergencyBlowdownFeedback_ChA;")
    a("    bEDM_BlowdownValve_ChB_Feedback := bEmergencyBlowdownFeedback_ChB;")
    a("    IF (NOT bEmergencyBlowdownFeedback_ChA) OR (NOT bEmergencyBlowdownFeedback_ChB) THEN")
    a("        bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    # SIF 5: Dual-Channel Emergency Stop Mushroom Pushbutton Circuit
    a("(* SIF 5: Dual-Channel Emergency Stop Mushroom Pushbutton Circuit (< 25 ms) *)")
    a("IF (bEmergencyStopPB_ChA <> bEmergencyStopPB_ChB) THEN")
    a("    tEStopDiscrepancyTimer := tEStopDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);")
    a("ELSE")
    a("    tEStopDiscrepancyTimer := T#0MS;")
    a("END_IF;")
    a("IF (NOT bEmergencyStopPB_ChA) OR (NOT bEmergencyStopPB_ChB) OR (tEStopDiscrepancyTimer >= T#25MS) THEN")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("END_IF;")
    a("")

    # SIF 6: Perimeter Optical Safety Light Curtain Monitoring
    a("(* SIF 6: Infeed/Discharge Perimeter Optical Safety Light Curtain Monitoring (< 20 ms) *)")
    a("IF (bPerimeterLightCurtain_ChA <> bPerimeterLightCurtain_ChB) THEN")
    a("    tPerimeterDiscrepancyTimer := tPerimeterDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);")
    a("ELSE")
    a("    tPerimeterDiscrepancyTimer := T#0MS;")
    a("END_IF;")
    a("IF (NOT bPerimeterLightCurtain_ChA) OR (NOT bPerimeterLightCurtain_ChB) OR (tPerimeterDiscrepancyTimer >= T#20MS) THEN")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("END_IF;")
    a("")

    # SIF 7: Drive Mechanical Shear Clutch Breakaway Prox Sensors
    a("(* SIF 7: Retort Reel Drive Shear Clutch Overload Breakaway Sensors (< 25 ms) *)")
    a("IF (bShearClutchDisengaged_ChA <> bShearClutchDisengaged_ChB) THEN")
    a("    tShearClutchDiscrepancyTimer := tShearClutchDiscrepancyTimer + REAL_TO_TIME(rPLCScanCycleTimeMs);")
    a("ELSE")
    a("    tShearClutchDiscrepancyTimer := T#0MS;")
    a("END_IF;")
    a("IF bShearClutchDisengaged_ChA OR bShearClutchDisengaged_ChB OR (tShearClutchDiscrepancyTimer >= T#25MS) THEN")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("END_IF;")
    a("")

    # SIF 8: Master PL e Hardware Health & Emergency Depressurization Management
    a("(* SIF 8: Master PL e Health Synthesis & Safety Reset Latch Management *)")
    a("IF bEmergencyStopPB_ChA AND bEmergencyStopPB_ChB AND")
    a("   bSafetyDoorClampClosed_ChA AND bSafetyDoorClampClosed_ChB AND")
    a("   bSafetyDoorMechanicalLock_ChA AND bSafetyDoorMechanicalLock_ChB AND")
    a("   bRuptureDiskBurstSensor_ChA AND bRuptureDiskBurstSensor_ChB AND")
    a("   bPerimeterLightCurtain_ChA AND bPerimeterLightCurtain_ChB AND")
    a("   (NOT bShearClutchDisengaged_ChA) AND (NOT bShearClutchDisengaged_ChB) AND")
    a("   (tSafetyDoorDiscrepancyTimer < T#20MS) AND (tSafetyLockDiscrepancyTimer < T#20MS) AND")
    a("   (tEStopDiscrepancyTimer < T#25MS) AND (tPerimeterDiscrepancyTimer < T#20MS) AND")
    a("   (tShearClutchDiscrepancyTimer < T#25MS) THEN")
    a("    IF bRetortFaultResetPB AND (NOT bEmergencyDepressurization_Latched) THEN")
    a("        bSafetyCircuitHealthy_PL_e := TRUE;")
    a("        bEmergencyTripActive := FALSE;")
    a("    END_IF;")
    a("ELSE")
    a("    bSafetyCircuitHealthy_PL_e := FALSE;")
    a("    bEmergencyTripActive := TRUE;")
    a("END_IF;")
    a("")

    # SIF 9: Door Interlock Permissive
    a("(* SIF 9: Vessel Door Access Interlock Permissive Equation *)")
    a("(* Statutory safety rule: Door cannot be unlocked unless vessel is depressurized and cooled *)")
    a("IF (rVotedVesselPressure_Bar <= (rAtmosphericPressureBar + 0.020)) AND")
    a("   (rVotedVesselTemperature_DegC <= 40.0) AND")
    a("   (iPackMLState = 0) THEN")
    a("    bSafetyDoorInterlockPermissive := TRUE;")
    a("ELSE")
    a("    bSafetyDoorInterlockPermissive := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_safety()
    print(f"Generated Safety logic: {len(code):,} characters, {len(code.splitlines())} lines.")
