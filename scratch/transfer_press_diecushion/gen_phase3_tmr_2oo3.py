#!/usr/bin/env python3
"""
gen_phase3_tmr_2oo3.py
Generates Phase 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting with
discrepancy timers, failure latching, bumpless degradation to 1oo2, and failsafe trip.
"""

def generate_tmr_2oo3() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)\n")
    lines.append("(* Transducer Triads:                                                                            *)\n")
    lines.append("(*  Triad 1: Main Press Gross Tie-Rod Stamping Tonnage [kN]                                       *)\n")
    lines.append("(*  Triad 2: Common Cushion Hydraulic Accumulator Header Pressure [bar]                           *)\n")
    lines.append("(*  Triad 3: Optical Linear Scale Ram Vertical Absolute Position [mm]                            *)\n")
    lines.append("(*  Triad 4: Master Electronic Cam Crankshaft Resolver Angle [deg]                                *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    triads = [
        (1, "Gross Stamping Tonnage", "r_PressTotalTonnage_TMR_ChA", "r_PressTotalTonnage_TMR_ChB", "r_PressTotalTonnage_TMR_ChC", "kN", 0.0, 32000.0),
        (2, "Cushion Accumulator Pressure", "r_CushionManifoldPressure_TMR_ChA", "r_CushionManifoldPressure_TMR_ChB", "r_CushionManifoldPressure_TMR_ChC", "bar", 0.0, 400.0),
        (3, "Slide Optical Linear Position", "r_SlideLinearEncoderPos_TMR_ChA", "r_SlideLinearEncoderPos_TMR_ChB", "r_SlideLinearEncoderPos_TMR_ChC", "mm", 0.0, 1200.0),
        (4, "Master Crank Resolver Angle", "r_TransferFeederSyncAngle_TMR_ChA", "r_TransferFeederSyncAngle_TMR_ChB", "r_TransferFeederSyncAngle_TMR_ChC", "deg", 0.0, 360.0)
    ]

    for tr_id, tr_name, ch_a, ch_b, ch_c, unit, min_val, max_val in triads:
        lines.append(f"(* ============================================================================================== *)\n")
        lines.append(f"(* TRIAD {tr_id}: {tr_name.upper()} [{unit}] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)\n")
        lines.append(f"(* ============================================================================================== *)\n")

        # Range clamping & raw input mapping
        lines.append(f"(* --- {tr_id}.1 Range Verification & Channel Signal Conditioning --- *)\n")
        lines.append(f"IF ({ch_a} < {min_val:.1f}) THEN\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChA_Value := {min_val:.1f};\n")
        lines.append(f"ELSIF ({ch_a} > {max_val:.1f}) THEN\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChA_Value := {max_val:.1f};\n")
        lines.append(f"ELSE\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChA_Value := {ch_a};\n")
        lines.append(f"END_IF;\n\n")

        lines.append(f"IF ({ch_b} < {min_val:.1f}) THEN\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChB_Value := {min_val:.1f};\n")
        lines.append(f"ELSIF ({ch_b} > {max_val:.1f}) THEN\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChB_Value := {max_val:.1f};\n")
        lines.append(f"ELSE\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChB_Value := {ch_b};\n")
        lines.append(f"END_IF;\n\n")

        lines.append(f"IF ({ch_c} < {min_val:.1f}) THEN\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChC_Value := {min_val:.1f};\n")
        lines.append(f"ELSIF ({ch_c} > {max_val:.1f}) THEN\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChC_Value := {max_val:.1f};\n")
        lines.append(f"ELSE\n")
        lines.append(f"    r_TMR_Triad{tr_id}_ChC_Value := {ch_c};\n")
        lines.append(f"END_IF;\n\n")

        # Pairwise discrepancy checks with timers
        lines.append(f"(* --- {tr_id}.2 Pairwise Discrepancy Differential Evaluation --- *)\n")
        lines.append(f"(* Differential ChA vs ChB *)\n")
        lines.append(f"IF ABS(r_TMR_Triad{tr_id}_ChA_Value - r_TMR_Triad{tr_id}_ChB_Value) > r_TMR_Triad{tr_id}_DiscrepancyThreshold THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_DiscrepancyActive_AB := TRUE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_AB := r_TMR_Triad{tr_id}_Timer_AB + r_TaskScanTime_DeltaT;\n")
        lines.append(f"ELSE\n")
        lines.append(f"    b_TMR_Triad{tr_id}_DiscrepancyActive_AB := FALSE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_AB := 0.0;\n")
        lines.append(f"END_IF;\n\n")

        lines.append(f"(* Differential ChB vs ChC *)\n")
        lines.append(f"IF ABS(r_TMR_Triad{tr_id}_ChB_Value - r_TMR_Triad{tr_id}_ChC_Value) > r_TMR_Triad{tr_id}_DiscrepancyThreshold THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_DiscrepancyActive_BC := TRUE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_BC := r_TMR_Triad{tr_id}_Timer_BC + r_TaskScanTime_DeltaT;\n")
        lines.append(f"ELSE\n")
        lines.append(f"    b_TMR_Triad{tr_id}_DiscrepancyActive_BC := FALSE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_BC := 0.0;\n")
        lines.append(f"END_IF;\n\n")

        lines.append(f"(* Differential ChC vs ChA *)\n")
        lines.append(f"IF ABS(r_TMR_Triad{tr_id}_ChC_Value - r_TMR_Triad{tr_id}_ChA_Value) > r_TMR_Triad{tr_id}_DiscrepancyThreshold THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_DiscrepancyActive_CA := TRUE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_CA := r_TMR_Triad{tr_id}_Timer_CA + r_TaskScanTime_DeltaT;\n")
        lines.append(f"ELSE\n")
        lines.append(f"    b_TMR_Triad{tr_id}_DiscrepancyActive_CA := FALSE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_Timer_CA := 0.0;\n")
        lines.append(f"END_IF;\n\n")

        # Discrepancy diagnosis & failure latching
        lines.append(f"(* --- {tr_id}.3 Channel Hardware Fault Latching --- *)\n")
        lines.append(f"IF (r_TMR_Triad{tr_id}_Timer_AB > r_TMR_Triad{tr_id}_DiscrepancyMaxDuration) AND (r_TMR_Triad{tr_id}_Timer_CA > r_TMR_Triad{tr_id}_DiscrepancyMaxDuration) THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)\n")
        lines.append(f"END_IF;\n\n")

        lines.append(f"IF (r_TMR_Triad{tr_id}_Timer_AB > r_TMR_Triad{tr_id}_DiscrepancyMaxDuration) AND (r_TMR_Triad{tr_id}_Timer_BC > r_TMR_Triad{tr_id}_DiscrepancyMaxDuration) THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)\n")
        lines.append(f"END_IF;\n\n")

        lines.append(f"IF (r_TMR_Triad{tr_id}_Timer_BC > r_TMR_Triad{tr_id}_DiscrepancyMaxDuration) AND (r_TMR_Triad{tr_id}_Timer_CA > r_TMR_Triad{tr_id}_DiscrepancyMaxDuration) THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)\n")
        lines.append(f"END_IF;\n\n")

        # Manual fault reset
        lines.append(f"IF b_ResetAlarmsCommand THEN\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChA := FALSE;\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChB := FALSE;\n")
        lines.append(f"    b_TMR_Triad{tr_id}_ChannelFailed_ChC := FALSE;\n")
        lines.append(f"END_IF;\n\n")

        # Degraded state determination
        lines.append(f"(* --- {tr_id}.4 Degraded Voting Mode Determination --- *)\n")
        lines.append(f"di_LoopIndex_i := 0;\n")
        lines.append(f"IF b_TMR_Triad{tr_id}_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;\n")
        lines.append(f"IF b_TMR_Triad{tr_id}_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;\n")
        lines.append(f"IF b_TMR_Triad{tr_id}_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;\n\n")

        lines.append(f"IF (di_LoopIndex_i = 0) THEN\n")
        lines.append(f"    di_TMR_Triad{tr_id}_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)\n")
        lines.append(f"ELSIF (di_LoopIndex_i = 1) THEN\n")
        lines.append(f"    di_TMR_Triad{tr_id}_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)\n")
        lines.append(f"ELSE\n")
        lines.append(f"    di_TMR_Triad{tr_id}_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)\n")
        lines.append(f"END_IF;\n\n")

        # Voting execution
        lines.append(f"(* --- {tr_id}.5 Median / Averaging Voter Execution --- *)\n")
        lines.append(f"IF (di_TMR_Triad{tr_id}_DegradedMode = 0) THEN\n")
        lines.append(f"    (* Nominal 2oo3 Median Selection *)\n")
        lines.append(f"    IF ((r_TMR_Triad{tr_id}_ChA_Value >= r_TMR_Triad{tr_id}_ChB_Value) AND (r_TMR_Triad{tr_id}_ChA_Value <= r_TMR_Triad{tr_id}_ChC_Value)) OR\n")
        lines.append(f"       ((r_TMR_Triad{tr_id}_ChA_Value <= r_TMR_Triad{tr_id}_ChB_Value) AND (r_TMR_Triad{tr_id}_ChA_Value >= r_TMR_Triad{tr_id}_ChC_Value)) THEN\n")
        lines.append(f"        r_TMR_Triad{tr_id}_VotedValue := r_TMR_Triad{tr_id}_ChA_Value;\n")
        lines.append(f"    ELSIF ((r_TMR_Triad{tr_id}_ChB_Value >= r_TMR_Triad{tr_id}_ChA_Value) AND (r_TMR_Triad{tr_id}_ChB_Value <= r_TMR_Triad{tr_id}_ChC_Value)) OR\n")
        lines.append(f"          ((r_TMR_Triad{tr_id}_ChB_Value <= r_TMR_Triad{tr_id}_ChA_Value) AND (r_TMR_Triad{tr_id}_ChB_Value >= r_TMR_Triad{tr_id}_ChC_Value)) THEN\n")
        lines.append(f"        r_TMR_Triad{tr_id}_VotedValue := r_TMR_Triad{tr_id}_ChB_Value;\n")
        lines.append(f"    ELSE\n")
        lines.append(f"        r_TMR_Triad{tr_id}_VotedValue := r_TMR_Triad{tr_id}_ChC_Value;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"ELSIF (di_TMR_Triad{tr_id}_DegradedMode = 1) THEN\n")
        lines.append(f"    (* 1oo2 Degraded Average of Two Healthy Channels *)\n")
        lines.append(f"    IF b_TMR_Triad{tr_id}_ChannelFailed_ChA THEN\n")
        lines.append(f"        r_TMR_Triad{tr_id}_VotedValue := (r_TMR_Triad{tr_id}_ChB_Value + r_TMR_Triad{tr_id}_ChC_Value) * 0.50;\n")
        lines.append(f"    ELSIF b_TMR_Triad{tr_id}_ChannelFailed_ChB THEN\n")
        lines.append(f"        r_TMR_Triad{tr_id}_VotedValue := (r_TMR_Triad{tr_id}_ChA_Value + r_TMR_Triad{tr_id}_ChC_Value) * 0.50;\n")
        lines.append(f"    ELSE\n")
        lines.append(f"        r_TMR_Triad{tr_id}_VotedValue := (r_TMR_Triad{tr_id}_ChA_Value + r_TMR_Triad{tr_id}_ChB_Value) * 0.50;\n")
        lines.append(f"    END_IF;\n")
        lines.append(f"ELSE\n")
        lines.append(f"    (* Multi-channel fault: trigger failsafe clamp and alarm *)\n")
        lines.append(f"    b_EmergencyAbortActive := TRUE;\n")
        lines.append(f"    r_TMR_Triad{tr_id}_VotedValue := (r_TMR_Triad{tr_id}_ChA_Value + r_TMR_Triad{tr_id}_ChB_Value + r_TMR_Triad{tr_id}_ChC_Value) / 3.0;\n")
        lines.append(f"END_IF;\n\n")

    # Map voted values to primary variables
    lines.append("(* --- 2.6 Map Consolidated 2oo3 Transducer Readings to Primary System Registers --- *)\n")
    lines.append("r_EstimatedPressTotalTonnage := r_TMR_Triad1_VotedValue;\n")
    lines.append("r_SlideCornerPosition_LF := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_LF) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_LF);\n")
    lines.append("r_SlideCornerPosition_RF := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_RF) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_RF);\n")
    lines.append("r_SlideCornerPosition_LR := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_LR) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_LR);\n")
    lines.append("r_SlideCornerPosition_RR := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_RR) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_RR);\n\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_tmr_2oo3()
    with open("scratch/transfer_press_diecushion/part3_tmr_2oo3.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part3_tmr_2oo3.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
