"""
scratch/waferclean/waferclean_p7_safety.py
Generates Phase 7: ISO 13849-1 Category 4 PL e / SIL 3 Safety Instrumented Functions (SIF).
Covers:
  - Dual-Channel E-Stop Circuit Evaluation with Cross-Monitoring (< 20 ms)
  - Dual-Channel Chamber Door Interlock Evaluation with Discrepancy Filter (< 30 ms)
  - Chemical Manifold Emergency Pneumatic Fail-Closed Dump Valves (< 30 ms trip)
  - Ozone Generator High-Voltage Emergency Crowbar Trip Relay
  - Safe Torque Off (STO) Mag-Lev Spindle Inverter Hardware Pulse Inhibit
  - Category 4 Fault Latching & Manual Reset Pushbutton Interlock
"""

def generate_phase7_safety() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 7: ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF)")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("(* 1. Dual-Channel Hardware Emergency Stop Loop Evaluation *)")
    lines.append("IF bEmergencyStopChannelA <> bEmergencyStopChannelB THEN")
    lines.append("    tEStopDiscrepancyTimer := tEStopDiscrepancyTimer + tTaskScanTime;")
    lines.append("ELSE")
    lines.append("    tEStopDiscrepancyTimer := T#0S;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF (tEStopDiscrepancyTimer > T#20MS) OR (NOT bEmergencyStopChannelA) OR (NOT bEmergencyStopChannelB) THEN")
    lines.append("    bSafeDualLoop_EStopHealthy := FALSE;")
    lines.append("    bSafetyCriticalFaultTrip := TRUE;")
    lines.append("ELSE")
    lines.append("    bSafeDualLoop_EStopHealthy := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    
    lines.append("(* 2. Dual-Channel Process Chamber Door Safety Interlock Evaluation *)")
    lines.append("IF bChamberDoorClosedChA <> bChamberDoorClosedChB THEN")
    lines.append("    tDoorDiscrepancyTimer := tDoorDiscrepancyTimer + tTaskScanTime;")
    lines.append("ELSE")
    lines.append("    tDoorDiscrepancyTimer := T#0S;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF (tDoorDiscrepancyTimer > T#30MS) OR (NOT bChamberDoorClosedChA) OR (NOT bChamberDoorClosedChB) THEN")
    lines.append("    bSafeDualLoop_DoorLocked := FALSE;")
    lines.append("    IF ePackMLState = 10 THEN (* Door opened during high-speed chemical spin *)")
    lines.append("        bSafetyCriticalFaultTrip := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bSafeDualLoop_DoorLocked := TRUE;")
    lines.append("END_IF;")
    lines.append("bSIF_ChamberDoorLock_Active := (ePackMLState = 10) OR (rFiltered_ChuckSpeed > 10.0);")
    lines.append("")
    
    lines.append("(* 3. Chemical Manifold Emergency Fail-Closed Dump Valves (< 30 ms response) *)")
    lines.append("IF bSafetyCriticalFaultTrip OR (NOT bSafeDualLoop_EStopHealthy) OR bAlarmLatched_ExhaustOzone_HH OR bAlarmLatched_AcidVapor_HH THEN")
    lines.append("    bSIF_ChemicalEmergencyDumpAct := TRUE;")
    lines.append("    rChemical_SC1_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DHF_ControlValve_pct := 0.0;")
    lines.append("    rChemical_UPW_ControlValve_pct := 0.0;")
    lines.append("    rChemical_DIO3_ControlValve_pct := 0.0;")
    lines.append("ELSE")
    lines.append("    bSIF_ChemicalEmergencyDumpAct := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    
    lines.append("(* 4. Ozone Generator High-Voltage Emergency Crowbar Trip Relay *)")
    lines.append("IF bAlarmLatched_ExhaustOzone_HH OR (NOT bExhaustScrubberDuctHealthy) OR bSafetyCriticalFaultTrip THEN")
    lines.append("    bSIF_OzoneCrowbarRelay_Tripped := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF_OzoneCrowbarRelay_Tripped := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    
    lines.append("(* 5. Safe Torque Off (STO) Mag-Lev Spindle Drive Hardware Pulse Inhibit *)")
    lines.append("IF (NOT bSafeDualLoop_EStopHealthy) OR (NOT bSafeDualLoop_DoorLocked AND (ePackMLState = 10)) OR bAlarmLatched_ChuckVibration_HH THEN")
    lines.append("    bSIF_SpindleSTO_Engaged := TRUE;")
    lines.append("    rChuck_Speed_Setpoint_rpm := 0.0;")
    lines.append("    rChuck_MotorTorque_Cmd_Nm := 0.0;")
    lines.append("ELSE")
    lines.append("    bSIF_SpindleSTO_Engaged := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    
    lines.append("(* 6. Latching Category 4 Trip & Supervisory Reset Permissive *)")
    lines.append("bSafetySystemTripped := bSafetyCriticalFaultTrip OR (NOT bSafeDualLoop_EStopHealthy);")
    lines.append("IF bMasterReset AND bSafeDualLoop_EStopHealthy AND bSafeDualLoop_DoorLocked AND (NOT bAlarmLatched_ExhaustOzone_HH) THEN")
    lines.append("    bSafetyCriticalFaultTrip := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase7_safety()
    print(f"Generated Phase 7 length: {len(code):,} chars, {len(code.splitlines()):,} lines")
