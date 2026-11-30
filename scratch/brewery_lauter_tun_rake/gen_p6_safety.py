# scratch/brewery_lauter_tun_rake/gen_p6_safety.py
"""
Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
System: Heavy Industrial Commercial Brewhouse 12-Meter Diameter Lauter Tun
"""

def generate_safety():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("")

    safety_sifs = [
        ("ManwayCover", "bSafetyManwayCover_ChA", "bSafetyManwayCover_ChB", 40.0, "Vessel Manway Safety Hatch Dual-Channel Circuit"),
        ("EStop", "bSafetyEStop_ChA", "bSafetyEStop_ChB", 20.0, "Brewhouse Operator Emergency Stop Dual-Channel Pushbuttons"),
        ("RakeZeroSpeed", "bSafetyRakeZeroSpeed_ChA", "bSafetyRakeZeroSpeed_ChB", 50.0, "Rake Drive Planetary Gearbox Safe Zero-Speed Relay"),
        ("CIPIsolation", "bSafetyCIPIsolation_ChA", "bSafetyCIPIsolation_ChB", 60.0, "CIP Chemical Block-and-Bleed Physical Swing Elbow"),
        ("PlowGateInterlock", "bSafetyPlowGateInterlock_ChA", "bSafetyPlowGateInterlock_ChB", 50.0, "Spent Grain Chute Pneumatic Door Safety Switches"),
        ("HydraulicDump", "bSafetyHydraulicDump_ChA", "bSafetyHydraulicDump_ChB", 40.0, "Hydraulic Rake Cylinder Safety Lowering Dump Valve")
    ]

    for name, cha, chb, disc_limit, desc in safety_sifs:
        a(f"(* --- SIF: {desc} --- *)")
        a(f"bSafety_{name}_ChA_Filtered := {cha};")
        a(f"bSafety_{name}_ChB_Filtered := {chb};")
        a(f"IF (bSafety_{name}_ChA_Filtered <> bSafety_{name}_ChB_Filtered) THEN")
        a(f"    tSafety_{name}_DiscTimerMs := tSafety_{name}_DiscTimerMs + rPLCScanCycleTimeMs;")
        a(f"    IF (tSafety_{name}_DiscTimerMs >= {disc_limit:.1f}) THEN")
        a(f"        bSafety_{name}_DiscrepancyFault := TRUE;")
        a(f"        bSafety_{name}_TripLatch := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    tSafety_{name}_DiscTimerMs := 0.0;")
        a(f"END_IF;")
        a(f"IF (NOT bSafety_{name}_ChA_Filtered OR NOT bSafety_{name}_ChB_Filtered) THEN")
        a(f"    bSafety_{name}_TripLatch := TRUE;")
        a(f"END_IF;")
        a(f"IF bLauterClearPB AND bSafety_{name}_ChA_Filtered AND bSafety_{name}_ChB_Filtered AND (tSafety_{name}_DiscTimerMs = 0.0) THEN")
        a(f"    bSafety_{name}_TripLatch := FALSE;")
        a(f"    bSafety_{name}_DiscrepancyFault := FALSE;")
        a(f"END_IF;")
        a("")

    a("(* --- Critical False-Bottom Anti-Collapse Vacuum Trip (SIF-LT-07) --- *)")
    a("IF (rVotedDiffPress_Mbar >= rMaxAllowedBedDiffPressMbar) OR (rGrantSuctionPressure_Bar <= -0.42) THEN")
    a("    bCriticalBedVacuumTrip := TRUE;")
    a("    (* Instantaneous actuator emergency safe state cut *)")
    a("    rWortRunoffPumpVFD_Pct := 0.0;")
    a("    rMasterRunoffThrottlingValve_Pct := 0.0;")
    a("    bGravitySiphonDecoupleActive := TRUE; (* Open gravity relief *)")
    a("END_IF;")
    a("IF bLauterClearPB AND (rVotedDiffPress_Mbar < (rRecipeMaxDifferentialPressMbar * 0.70)) AND (rGrantSuctionPressure_Bar > -0.15) THEN")
    a("    bCriticalBedVacuumTrip := FALSE;")
    a("END_IF;")
    a("")

    a("(* Master Safety System Trip Evaluation & Interlock Summary *)")
    a("bEmergencyStopTripped := bSafety_EStop_TripLatch;")
    a("bSafetyMasterTripLatch := bSafety_ManwayCover_TripLatch OR")
    a("                          bSafety_EStop_TripLatch OR")
    a("                          bSafety_CIPIsolation_TripLatch OR")
    a("                          bSafety_HydraulicDump_TripLatch OR")
    a("                          bCriticalBedVacuumTrip;")
    a("")
    a("bSafetySystemHealthy := NOT bSafetyMasterTripLatch AND")
    a("                        NOT bSafety_ManwayCover_DiscrepancyFault AND")
    a("                        NOT bSafety_EStop_DiscrepancyFault AND")
    a("                        NOT bSafety_RakeZeroSpeed_DiscrepancyFault AND")
    a("                        NOT bSafety_CIPIsolation_DiscrepancyFault AND")
    a("                        NOT bSafety_PlowGateInterlock_DiscrepancyFault AND")
    a("                        NOT bSafety_HydraulicDump_DiscrepancyFault;")
    a("")
    a("IF NOT bSafetySystemHealthy THEN")
    a("    (* Hard PL e Interlock Cut: De-energize all motion, heating and pumping *)")
    a("    rWortRunoffPumpVFD_Pct := 0.0;")
    a("    rHydraulicRakeLiftServo_Pct := 0.0;")
    a("    rRakeDriveSpeedSP_Rpm := 0.0;")
    a("    bRakeDriveForwardRunCmd := FALSE;")
    a("    bRakeDriveReverseRotationCmd := FALSE;")
    a("    rSpargeSteamValve_Pct := 0.0;")
    a("    rSpargeColdTrimValve_Pct := 0.0;")
    a("    rSpargeWaterFlowSP_M3H := 0.0;")
    a("    bVorlaufRecircValveCmd := FALSE;")
    a("    bKettleTransferValveCmd := FALSE;")
    a("    bCIPSupplyValveCmd := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_safety()
    print(f"gen_p6_safety generated: {len(txt):,} characters, {len(txt.splitlines()):,} lines")
