"""
scratch/cnc_5axis_spindle/p6_alarms.py
Generates Phase 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE.
Covers 32 independent alarm trip points with complete unrolled qualification logic.
"""

def generate_phase6():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE      *)")
    lines.append("(* Standard: ANSI/ISA-18.2 Management of Alarm Systems for the Process Industries           *)")
    lines.append("(* 32 Fully Unrolled Alarm Points with TON Debounce, Deadband Hysteresis & Bit-Packing       *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    lines.append("(* Clear summary alarm registers prior to scan evaluation *)")
    lines.append("bAnyAlarmActive := FALSE;")
    lines.append("bCriticalTripActive := FALSE;")
    lines.append("dwAlarmWord1 := 16#00000000;")
    lines.append("dwAlarmWord2 := 16#00000000;")
    lines.append("")

    # Map 32 alarms with signal names, types (HIGH or LOW), and bit positions
    alarms = [
        # Word 1 (Alarms 1 to 16)
        (1, "SpindleThermalGrowth_HH", "rThermalGrowthOffsetZ", "HIGH", "T#50MS", "T#100MS", 1, 0),
        (2, "SpindleThermalGrowth_H", "rThermalGrowthOffsetZ", "HIGH", "T#100MS", "T#200MS", 1, 1),
        (3, "FrontBearingTemp_HH", "rRTD_Front_VotedValue", "HIGH", "T#50MS", "T#100MS", 1, 2),
        (4, "FrontBearingTemp_H", "rRTD_Front_VotedValue", "HIGH", "T#100MS", "T#200MS", 1, 3),
        (5, "RearBearingTemp_HH", "rRTD_Rear_VotedValue", "HIGH", "T#50MS", "T#100MS", 1, 4),
        (6, "RearBearingTemp_H", "rRTD_Rear_VotedValue", "HIGH", "T#100MS", "T#200MS", 1, 5),
        (7, "StatorWindingTemp_HH", "rRTD_Stator_VotedValue", "HIGH", "T#50MS", "T#100MS", 1, 6),
        (8, "StatorWindingTemp_H", "rRTD_Stator_VotedValue", "HIGH", "T#100MS", "T#200MS", 1, 7),
        (9, "HousingVibration_HH", "rAccelZ_VotedValue", "HIGH", "T#20MS", "T#50MS", 1, 8),
        (10, "HousingVibration_H", "rAccelZ_VotedValue", "HIGH", "T#50MS", "T#100MS", 1, 9),
        (11, "CartridgeVibration_HH", "rCartridgeZ_VotedValue", "HIGH", "T#20MS", "T#50MS", 1, 10),
        (12, "SpindleNoseRunout_HH", "rEddyNoseX_VotedValue", "HIGH", "T#20MS", "T#50MS", 1, 11),
        (13, "SpindleNoseRunout_H", "rEddyNoseX_VotedValue", "HIGH", "T#50MS", "T#100MS", 1, 12),
        (14, "CoolantPressure_LL", "rCoolantPressure_ChA", "LOW", "T#50MS", "T#100MS", 1, 13),
        (15, "CoolantPressure_L", "rCoolantPressure_ChA", "LOW", "T#100MS", "T#200MS", 1, 14),
        (16, "ToolClampingPress_LL", "rToolDrawbarClampPress_ChA", "LOW", "T#30MS", "T#100MS", 1, 15),

        # Word 2 (Alarms 17 to 32)
        (17, "ChillerRefrigPress_HH", "rChillerRefrigDischarge_ChA", "HIGH", "T#100MS", "T#200MS", 2, 0),
        (18, "ChillerCoolantDeltaT_HH", "(rChillerCoolantReturnTemp - rChillerCoolantSupplyTemp)", "HIGH", "T#100MS", "T#200MS", 2, 1),
        (19, "MainAirPressure_LL", "rMainPneumaticSupply_ChA", "LOW", "T#50MS", "T#100MS", 2, 2),
        (20, "CuttingForce_HH", "rEstimatedTangentialForce", "HIGH", "T#30MS", "T#50MS", 2, 3),
        (21, "CuttingForce_H", "rEstimatedTangentialForce", "HIGH", "T#50MS", "T#100MS", 2, 4),
        (22, "ChatterInstability_HH", "rChatterVibrationEnergyRMS", "HIGH", "T#20MS", "T#50MS", 2, 5),
        (23, "PiezoVoltageSat_H", "rPiezoFastToolVoltageCmdZ", "HIGH", "T#50MS", "T#100MS", 2, 6),
        (24, "ToolFlankWear_HH", "rEstimatedToolFlankWear", "HIGH", "T#200MS", "T#500MS", 2, 7),
        (25, "ToolFlankWear_H", "rEstimatedToolFlankWear", "HIGH", "T#200MS", "T#500MS", 2, 8),
        (26, "DriveCurrentOverload_H", "rSpindleDriveCurrent_ChA", "HIGH", "T#50MS", "T#100MS", 2, 9),
        (27, "GantrySkewDeviation_HH", "ABS(rScaleY_VotedValue - rScaleY2_VotedValue)", "HIGH", "T#20MS", "T#50MS", 2, 10),
        (28, "RTCPTrackingError_H", "ABS(rKinematicOffsetDeltaZ)", "HIGH", "T#50MS", "T#100MS", 2, 11),
        (29, "BearingBPFO_Harmonic_H", "rBearingBPFO_PeakEnergy", "HIGH", "T#100MS", "T#200MS", 2, 12),
        (30, "BearingBPFI_Harmonic_H", "rBearingBPFI_PeakEnergy", "HIGH", "T#100MS", "T#200MS", 2, 13),
        (31, "TMR_CommonCauseTrip_HH", "1.0", "HIGH", "T#10MS", "T#50MS", 2, 14),
        (32, "SafetyInterlockMismatch_HH", "1.0", "HIGH", "T#10MS", "T#50MS", 2, 15),
    ]

    for idx, tag, sig, mode, pt_ton, pt_tof, word_idx, bit_pos in alarms:
        lines.append(f"(* --- Alarm Evaluation Point {idx:02d}: {tag} --- *)")
        
        # Dedicated check for special synthetic signals
        if idx == 31:
            lines.append(f"rTempFloatRegister19 := SEL(bScaleX_FaultTrip_0oo3 OR bScaleY_FaultTrip_0oo3 OR bScaleZ_FaultTrip_0oo3 OR bRTD_Front_FaultTrip_0oo3, 0.0, 2.0);")
        elif idx == 32:
            lines.append(f"rTempFloatRegister19 := SEL(bSafetyCrossDiscrepancy, 0.0, 2.0);")
        else:
            lines.append(f"rTempFloatRegister19 := {sig};")

        # Threshold checking
        if mode == "HIGH":
            lines.append(f"tAlarm_{tag}_DebounceTON(IN := (rTempFloatRegister19 > rAlarm_{tag}_TripPoint), PT := {pt_ton});")
            lines.append(f"tAlarm_{tag}_ResetTOF(IN := (rTempFloatRegister19 > (rAlarm_{tag}_TripPoint - rAlarm_{tag}_Deadband)), PT := {pt_tof});")
        else:
            lines.append(f"tAlarm_{tag}_DebounceTON(IN := (rTempFloatRegister19 < rAlarm_{tag}_TripPoint), PT := {pt_ton});")
            lines.append(f"tAlarm_{tag}_ResetTOF(IN := (rTempFloatRegister19 < (rAlarm_{tag}_TripPoint + rAlarm_{tag}_Deadband)), PT := {pt_tof});")

        # Active & Latched Logic
        lines.append(f"IF tAlarm_{tag}_DebounceTON.Q THEN")
        lines.append(f"    bAlarm_{tag}_Active := TRUE;")
        lines.append(f"    bAlarm_{tag}_Latched := TRUE;")
        lines.append(f"ELSIF NOT tAlarm_{tag}_ResetTOF.Q THEN")
        lines.append(f"    bAlarm_{tag}_Active := FALSE;")
        lines.append(f"END_IF;")
        lines.append(f"IF bAcknowledgeAlarms AND NOT bAlarm_{tag}_Active THEN")
        lines.append(f"    bAlarm_{tag}_Latched := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Bit packing into telemetry word
        hex_mask = f"16#{1 << bit_pos:08X}"
        lines.append(f"IF bAlarm_{tag}_Active OR bAlarm_{tag}_Latched THEN")
        lines.append(f"    bAnyAlarmActive := TRUE;")
        lines.append(f"    dwAlarmWord{word_idx} := dwAlarmWord{word_idx} OR {hex_mask};")
        if idx in [1, 3, 5, 7, 9, 11, 12, 14, 16, 17, 19, 20, 22, 24, 27, 31, 32]:
            lines.append(f"    bCriticalTripActive := TRUE; (* Priority 4 Critical Emergency Trip *)")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p6 = generate_phase6()
    print(f"Phase 6 generated. Character count: {len(p6):,}")
