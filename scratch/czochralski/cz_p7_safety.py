"""
scratch/czochralski/cz_p7_safety.py
Generates Phase 7: ISO 13849-1 Category 4 PL e / SIL 3 Safety Instrumented Functions (SIF).
Includes:
  - SIF 1: Chamber Overpressure Burst Disc & Pressure Relief
  - SIF 2: 1,500 kW Graphite Resistance Heater Emergency Shunt Contactor & Crowbar
  - SIF 3: Double-Walled Water Cooling Jacket Breach & Steam Explosion Prevention
  - SIF 4: Fail-Safe Ingress Mitigation Argon Purge Valve
  - SIF 5: Upper Ingot Receiver Isolation Gate Valve Mechanical Anti-Shear Lock
  - SIF 6: SIL 3 Dual-Channel Hardwired Emergency Stop Cross-Monitoring & Manual Reset
"""

def generate_phase7_safety() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 7: ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED FUNCTIONS (SIF)")
    lines.append("=========================================================================================")
    lines.append("*)")
    
    # 1. Hardware E-Stop Dual-Channel Cross-Monitoring
    lines.append("(* Dual-Channel Hardware Emergency Stop Cross-Channel Discrepancy Debounce *)")
    lines.append("tSafetyDiscrepancyTimerChA_B(")
    lines.append("    IN := (bEmergencyStopChannelA XOR bEmergencyStopChannelB),")
    lines.append("    PT := T#250MS")
    lines.append(");")
    lines.append("")
    lines.append("IF tSafetyDiscrepancyTimerChA_B.Q THEN")
    lines.append("    bSafetyManualResetRequired := TRUE; (* Lockout on wiring fault or contact discrepancy *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF (NOT bEmergencyStopChannelA) OR (NOT bEmergencyStopChannelB) THEN")
    lines.append("    bSIF6_HardwareEStopDualChTrip := TRUE;")
    lines.append("    bSafetyManualResetRequired   := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF6_HardwareEStopDualChTrip := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 2. SIF 1: Chamber Overpressure Burst Protection
    lines.append("(* SIF 1: Vacuum Chamber Overpressure Burst Protection *)")
    lines.append("(* Tripped if chamber absolute pressure exceeds atmospheric threshold (> 1050 mbar) *)")
    lines.append("IF (rVotedChamberVacuum_mbar > 1050.0) THEN")
    lines.append("    bSIF1_ChamberOverpressureTrip := TRUE;")
    lines.append("    bSafetyManualResetRequired   := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF1_ChamberOverpressureTrip := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 3. SIF 2: 1,500 kW Graphite Heater Rapid Crowbar Shunt
    lines.append("(* SIF 2: 1,500 kW Graphite Heater Vacuum Breaker Contactor & SCR Crowbar Shunt *)")
    lines.append("IF bSIF6_HardwareEStopDualChTrip OR bSIF1_ChamberOverpressureTrip OR bAlarm_MeltTempRunaway_HH_Active OR (NOT bCoolingWaterFlowSwitchOk) THEN")
    lines.append("    bHeaterMainContactorTrip  := TRUE;  (* Force open primary medium-voltage vacuum contactor *)")
    lines.append("    bHeaterCrowbarShuntActive := TRUE;  (* Fire SCR crowbar to dump inductive energy in < 10 ms *)")
    lines.append("    rHeaterPowerSetpoint_kW   := 0.0;")
    lines.append("    bSIF2_HeaterEmergencyCrowbar := TRUE;")
    lines.append("ELSE")
    lines.append("    bHeaterMainContactorTrip  := FALSE;")
    lines.append("    bHeaterCrowbarShuntActive := FALSE;")
    lines.append("    bSIF2_HeaterEmergencyCrowbar := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 4. SIF 3: Double-Walled Water Cooling Jacket Collapse Prevention
    lines.append("(* SIF 3: Water Cooling Jacket Steam Explosion Risk Interlock *)")
    lines.append("(* Prevents catastrophic steam generation if inner furnace water jacket collapses into 1,450 C melt *)")
    lines.append("IF (rCoolingWaterFlowTotal_Lmin < 350.0) OR (rCoolingWaterTempReturn_C > 65.0) THEN")
    lines.append("    bSIF3_WaterCollapseInterlock := TRUE;")
    lines.append("    bSafetyManualResetRequired  := TRUE;")
    lines.append("    bHeaterMainContactorTrip    := TRUE;")
    lines.append("ELSE")
    lines.append("    bSIF3_WaterCollapseInterlock := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 5. SIF 4: Ingress Mitigation Emergency Argon Purge
    lines.append("(* SIF 4: Atmospheric Ingress Mitigation Inert Gas Flood *)")
    lines.append("(* Injects 5,000 sccm argon blanket if vacuum is lost while silicon melt is liquid *)")
    lines.append("IF (rVotedChamberVacuum_mbar > 20.0) AND (rVotedMeltSurfaceTemp_C > 1400.0) THEN")
    lines.append("    bArgonEmergencyPurgeValveCmd := TRUE; (* Open emergency flood solenoid *)")
    lines.append("    bSIF4_ArgonEmergencyPurgeTrip:= TRUE;")
    lines.append("ELSE")
    lines.append("    bArgonEmergencyPurgeValveCmd := FALSE;")
    lines.append("    bSIF4_ArgonEmergencyPurgeTrip:= FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 6. SIF 5: Upper Chamber Isolation Gate Valve Anti-Shear Interlock
    lines.append("(* SIF 5: Gate Valve Mechanical Ingot Anti-Shear Safety Lock *)")
    lines.append("(* Prevents physical closure of 400 mm gate valve if seed shaft or crystal ingot is across seal plane *)")
    lines.append("IF (rVotedSeedPosition_mm < 2700.0) AND (rVotedSeedPosition_mm > 50.0) THEN")
    lines.append("    bSIF5_GateValveLockoutTrip := TRUE; (* Ingot crosses gate throat: INHIBIT GATE CLOSURE *)")
    lines.append("ELSE")
    lines.append("    bSIF5_GateValveLockoutTrip := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 7. Manual Safety Reset Qualification Timer
    lines.append("(* Deliberate 2.0-Second Manual Hold Required for Safety Circuit Reset *)")
    lines.append("tSafetyResetHoldTimer(")
    lines.append("    IN := bMasterReset AND bEmergencyStopChannelA AND bEmergencyStopChannelB AND (NOT tSafetyDiscrepancyTimerChA_B.Q) AND (NOT bSIF1_ChamberOverpressureTrip) AND (NOT bSIF3_WaterCollapseInterlock),")
    lines.append("    PT := T#2000MS")
    lines.append(");")
    lines.append("")
    lines.append("IF tSafetyResetHoldTimer.Q THEN")
    lines.append("    bSafetyManualResetRequired := FALSE; (* Reset latched fault *)")
    lines.append("END_IF;")
    lines.append("")

    # 8. Master Safety Circuit Summary Status
    lines.append("(* Master Safety Circuit Summary *)")
    lines.append("bSafetyLoopHealthy :=")
    lines.append("    bEmergencyStopChannelA")
    lines.append("AND bEmergencyStopChannelB")
    lines.append("AND (NOT tSafetyDiscrepancyTimerChA_B.Q)")
    lines.append("AND (NOT bSafetyManualResetRequired)")
    lines.append("AND (NOT bSIF1_ChamberOverpressureTrip)")
    lines.append("AND (NOT bSIF3_WaterCollapseInterlock);")
    lines.append("")
    lines.append("bSafetyCircuitArmed := bSafetyLoopHealthy;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase7_safety()
    print(f"Generated Phase 7 Safety: {len(code):,} characters, {len(code.splitlines())} lines.")
