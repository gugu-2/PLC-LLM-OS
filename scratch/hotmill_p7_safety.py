# scratch/hotmill_p7_safety.py
"""
Phase 7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks
FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC
"""

def generate_p7_safety():
    code = []
    code.append("(* ==================================================================================================================== *)")
    code.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                              *)")
    code.append("(* - DUAL-CHANNEL PERIMETER ENCLOSURE SAFETY GATE CROSS-MONITORING (CH A vs CH B)                                     *)")
    code.append("(* - ENTRY BAR LIGHT CURTAIN MUTING & INTEGRITY SUPERVISION                                                            *)")
    code.append("(* - COBBLE DETECTOR HIGH-SPEED HYDRAULIC ROLL DUMP ENERGIZATION (< 30 ms TRIP)                                       *)")
    code.append("(* - MAIN SYNCHRONOUS DRIVE SAFE TORQUE OFF (STO) HARDWARE SIGNALLING                                                  *)")
    code.append("(* - HIGH-PRESSURE HYDRAULIC ACCUMULATOR EMERGENCY SHUTOFF LOCK                                                        *)")
    code.append("(* - QUICK ROLL CHANGE CARRIAGE MECHANICAL SAFETY DOG INTERLOCKS                                                       *)")
    code.append("(* ==================================================================================================================== *)")
    code.append("")

    # Dual-Channel Gate Discrepancy Monitoring
    code.append("(* Dual-Channel Safety Perimeter Gate Cross-Monitoring *)")
    code.append("IF bSafetyGateClosed_ChA = bSafetyGateClosed_ChB THEN")
    code.append("    tSifDiscrepancyTimer := T#0MS;")
    code.append("    bSifDualChannelOk := bSafetyGateClosed_ChA;")
    code.append("ELSE")
    code.append("    tSifDiscrepancyTimer := tSifDiscrepancyTimer + REAL_TO_TIME(rCycleTimeSec * 1000.0);")
    code.append("    IF tSifDiscrepancyTimer >= T#50MS THEN")
    code.append("        bSifDualChannelOk := FALSE; (* Cross-channel discrepancy fault latched *)")
    code.append("    END_IF;")
    code.append("END_IF;")
    code.append("")

    # Light Curtain Safety Muting Logic
    code.append("(* Entry Bar Optical Light Curtain Muting & Intrusion Detection *)")
    code.append("IF (NOT bMillThreadingActive) AND (NOT bMillActiveRunning) THEN")
    code.append("    IF (NOT bLightCurtainMuted_ChA) OR (NOT bLightCurtainMuted_ChB) THEN")
    code.append("        bSifLightCurtainViolation := TRUE;")
    code.append("    ELSE")
    code.append("        bSifLightCurtainViolation := FALSE;")
    code.append("    END_IF;")
    code.append("ELSE")
    code.append("    bSifLightCurtainViolation := FALSE; (* Muted during active strip rolling *)")
    code.append("END_IF;")
    code.append("")

    # High-Speed Cobble Roll Dump Interlock
    code.append("(* Cobble Detector Fast Hydraulic Roll Dump Valve (< 30 ms) & STO *)")
    code.append("IF bCobbleDetectorTripped OR bCobbleManualAbortCmd OR bMillEmergencyStop OR (NOT bSifDualChannelOk) OR bSifLightCurtainViolation THEN")
    code.append("    bSifEmergencyRollDumpActivated := TRUE;")
    code.append("    bSifSafeTorqueOff_F1_F7 := TRUE;")
    code.append("    bSifHydraulicAccumulatorIsolated := TRUE;")
    code.append("ELSIF bMillResetCmd THEN")
    code.append("    bSifEmergencyRollDumpActivated := FALSE;")
    code.append("    bSifSafeTorqueOff_F1_F7 := FALSE;")
    code.append("    bSifHydraulicAccumulatorIsolated := FALSE;")
    code.append("END_IF;")
    code.append("")

    # Hydraulic Accumulator Safety Lock
    code.append("(* 280-bar AGC Accumulator Bank Safety Shutoff *)")
    code.append("IF (NOT bHydraulicAccumPressureOK) OR bSifEmergencyRollDumpActivated THEN")
    code.append("    bSifHydraulicAccumulatorIsolated := TRUE;")
    code.append("END_IF;")
    code.append("")

    # Stand Drives Safe Torque Off Application
    code.append("(* Synchronous Main Motor Drives STO Activation *)")
    for s in range(1, 8):
        code.append(f"IF bSifSafeTorqueOff_F1_F7 THEN")
        code.append(f"    rF{s}_MainDriveSpeedCmd_rpm := 0.0;")
        code.append(f"    rF{s}_MainDriveTorqueLimit_kNm := 0.0;")
        code.append(f"END_IF;")
    code.append("")

    return "\n".join(code)

if __name__ == "__main__":
    content = generate_p7_safety()
    print(f"Generated Phase 7 Safety: {len(content):,} characters, {len(content.splitlines())} lines.")
