#!/usr/bin/env python3
"""
gen_phase8_isa182_alarms.py
Generates Phase 7: ANSI/ISA-18.2 Multi-Tier Process Alarms with deadband hysteresis,
debounce timers, priority escalation, and bit-packed alarm words.
"""

def generate_isa182_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 7: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE         *)\n")
    lines.append("(* 16 Comprehensive Industrial Process Alarms across Hydraulic, Mechanical & Cushion Domains    *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    alarms = [
        (1, "r_EstimatedPressTotalTonnage", "Gross Stamping Tonnage", "kN"),
        (2, "r_SlideCornerTonnage_LF", "Slide Corner Tonnage LF", "kN"),
        (3, "r_SlideCornerTonnage_RF", "Slide Corner Tonnage RF", "kN"),
        (4, "r_SlideCornerTonnage_LR", "Slide Corner Tonnage LR", "kN"),
        (5, "r_SlideCornerTonnage_RR", "Slide Corner Tonnage RR", "kN"),
        (6, "r_ReverseTonnageMeasured", "Reverse Shock Tonnage", "kN"),
        (7, "r_HydraulicMainLinePressure", "HPU Main Header Pressure", "bar"),
        (8, "r_HydraulicReturnLinePressure", "Return Line Backpressure", "bar"),
        (9, "r_HydraulicOilTemperature", "Hydraulic Oil Temperature", "deg C"),
        (10, "r_HydraulicFluidLevelPercent", "Hydraulic Fluid Level", "%"),
        (11, "r_NitrogenAccumulatorPrecharge", "Nitrogen Accumulator Pressure", "bar"),
        (12, "r_EstimatedCushionTotalForce", "Net Active Cushion Force", "kN"),
        (13, "r_TMR_Triad2_VotedValue", "Cushion Manifold Pressure", "bar"),
        (14, "r_SlideTiltAngle_Roll_X", "Slide Roll Tilt Angle", "mm/m"),
        (15, "r_SlideTiltAngle_Pitch_Y", "Slide Pitch Tilt Angle", "mm/m"),
        (16, "r_EstimatedSlideParallelismAngle", "Slide Parallelism Angle", "arcsec")
    ]

    for alm_id, pv, desc, unit in alarms:
        lines.append(f"(* --- Alarm {alm_id:02d}: {desc} [{unit}] --- *)\n")

        # High-High Trip
        lines.append(f"IF ({pv} >= r_Alarm{alm_id:02d}_Threshold_HH) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_HH := r_Alarm{alm_id:02d}_DebounceTimer_HH + r_TaskScanTime_DeltaT;\n")
        lines.append(f"    IF (r_Alarm{alm_id:02d}_DebounceTimer_HH >= 0.030) THEN\n")
        lines.append(f"        b_Alarm{alm_id:02d}_Trip_HH := TRUE;\n")
        lines.append(f"        b_Alarm{alm_id:02d}_Latched := TRUE;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"ELSIF ({pv} < (r_Alarm{alm_id:02d}_Threshold_HH - r_Alarm{alm_id:02d}_HysteresisBand)) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_HH := 0.0;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Trip_HH := FALSE;\n")
        lines.append(f"END_IF;\n\n")

        # High Warning
        lines.append(f"IF ({pv} >= r_Alarm{alm_id:02d}_Threshold_H) AND ({pv} < r_Alarm{alm_id:02d}_Threshold_HH) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_H := r_Alarm{alm_id:02d}_DebounceTimer_H + r_TaskScanTime_DeltaT;\n")
        lines.append(f"    IF (r_Alarm{alm_id:02d}_DebounceTimer_H >= 0.050) THEN\n")
        lines.append(f"        b_Alarm{alm_id:02d}_Warn_H := TRUE;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"ELSIF ({pv} < (r_Alarm{alm_id:02d}_Threshold_H - r_Alarm{alm_id:02d}_HysteresisBand)) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_H := 0.0;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Warn_H := FALSE;\n")
        lines.append(f"END_IF;\n\n")

        # Low Warning
        lines.append(f"IF ({pv} <= r_Alarm{alm_id:02d}_Threshold_L) AND ({pv} > r_Alarm{alm_id:02d}_Threshold_LL) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_L := r_Alarm{alm_id:02d}_DebounceTimer_L + r_TaskScanTime_DeltaT;\n")
        lines.append(f"    IF (r_Alarm{alm_id:02d}_DebounceTimer_L >= 0.050) THEN\n")
        lines.append(f"        b_Alarm{alm_id:02d}_Warn_L := TRUE;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"ELSIF ({pv} > (r_Alarm{alm_id:02d}_Threshold_L + r_Alarm{alm_id:02d}_HysteresisBand)) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_L := 0.0;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Warn_L := FALSE;\n")
        lines.append(f"END_IF;\n\n")

        # Low-Low Trip
        lines.append(f"IF ({pv} <= r_Alarm{alm_id:02d}_Threshold_LL) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_LL := r_Alarm{alm_id:02d}_DebounceTimer_LL + r_TaskScanTime_DeltaT;\n")
        lines.append(f"    IF (r_Alarm{alm_id:02d}_DebounceTimer_LL >= 0.030) THEN\n")
        lines.append(f"        b_Alarm{alm_id:02d}_Trip_LL := TRUE;\n")
        lines.append(f"        b_Alarm{alm_id:02d}_Latched := TRUE;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"ELSIF ({pv} > (r_Alarm{alm_id:02d}_Threshold_LL + r_Alarm{alm_id:02d}_HysteresisBand)) THEN\n")
        lines.append(f"    r_Alarm{alm_id:02d}_DebounceTimer_LL := 0.0;\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Trip_LL := FALSE;\n")
        lines.append(f"END_IF;\n\n")

        # Reset latched alarm
        lines.append(f"IF b_ResetAlarmsCommand AND (NOT b_Alarm{alm_id:02d}_Trip_HH) AND (NOT b_Alarm{alm_id:02d}_Trip_LL) THEN\n")
        lines.append(f"    b_Alarm{alm_id:02d}_Latched := FALSE;\n")
        lines.append(f"END_IF;\n\n")

    # Alarm Escalation to Emergency Abort
    lines.append("(* --- Alarm Priority Escalation to Emergency Shutdown --- *)\n")
    critical_trips = " OR ".join([f"b_Alarm{alm_id:02d}_Trip_HH" for alm_id in [1, 2, 3, 4, 5, 6, 7, 11, 13]])
    lines.append(f"IF ({critical_trips}) THEN\n")
    lines.append("    b_EmergencyAbortActive := TRUE;\n")
    lines.append("END_IF;\n\n")

    # Assemble 32-bit bit-packed alarm words
    lines.append("(* --- Bit-Packed Alarm Words Construction --- *)\n")
    lines.append("dw_ISA182_ActiveAlarmWord1 := 16#00000000;\n")
    for alm_id in range(1, 17):
        bit_idx = alm_id - 1
        lines.append(f"IF b_Alarm{alm_id:02d}_Trip_HH OR b_Alarm{alm_id:02d}_Warn_H OR b_Alarm{alm_id:02d}_Warn_L OR b_Alarm{alm_id:02d}_Trip_LL THEN\n")
        lines.append(f"    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, {bit_idx});\n")
        lines.append("END_IF;\n")
    lines.append("\n")

    lines.append("dw_ISA182_ActiveAlarmWord2 := 16#00000000;\n")
    lines.append("IF (b_TonnageEnvelopeExceeded) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000001; END_IF;\n")
    lines.append("IF (b_FastReliefLatched) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000002; END_IF;\n")
    lines.append("IF (b_TransferInterferenceViolationRisk) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000004; END_IF;\n")
    lines.append("IF (b_TransferEmergencyAbortLatched) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000008; END_IF;\n")
    lines.append("IF (b_EmergencyAbortActive) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000010; END_IF;\n")
    lines.append("IF (b_RamDropDetectionFault) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000020; END_IF;\n\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_isa182_alarms()
    with open("scratch/transfer_press_diecushion/part8_isa182_alarms.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part8_isa182_alarms.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
