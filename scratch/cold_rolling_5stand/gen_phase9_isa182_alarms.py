#!/usr/bin/env python3
"""
gen_phase9_isa182_alarms.py
Generates Phase 9: ANSI/ISA-18.2 Multi-Tier Process Alarm Management
Monitors 16 continuous cyber-physical process variables across 4 tiers (HH, H, L, LL).
Includes deadband hysteresis, 50 ms debounce delay timers, first-out fault latching,
mode-dependent suppression (during crawl/thread), operator acknowledgements,
and bitfield packing into DWORD alarm words.
"""

def generate_phase9_alarms() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 9: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & FIRST-OUT TRIP ENGINE            *)\n")
    parts.append("(* Continuous monitoring of 16 critical process variables against HH, H, L, LL trip points with   *)\n")
    parts.append("(* deadband hysteresis, qualification debounce timers, shelving/suppression, and first-out root  *)\n")
    parts.append("(* cause latching.                                                                               *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # Ingestion of process variables
    parts.append("(* --- 9.1 Ingestion of Continuous Process Channels into Alarm Monitoring Array --- *)\n")
    pv_sources = [
        "o_rExitThickness_Deviation",
        "o_rExitThickness_Deviation",
        "o_rStand1_RollForce_Voted",
        "0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS)",
        "i_rInterStandTension_S1S2_Meas",
        "i_rInterStandTension_S2S3_Meas",
        "i_rInterStandTension_S3S4_Meas",
        "o_rTension_S4S5_Voted",
        "o_rFlatness_Residual_RMS",
        "o_rFlatness_Poly_Lambda4_Quartic",
        "o_rHydraulicPressure_Voted",
        "i_rEmulsionHeaderPressure",
        "i_rStand5_ExitStripTemperature",
        "0.5 * (i_rStand5_WorkRollTemp_DS + i_rStand5_WorkRollTemp_OS)",
        "i_rStand5_MotorCurrent_Pct",
        "i_rStand1_MotorCurrent_Pct"
    ]
    for ch in range(1, 17):
        parts.append(f"r_Alarm_ProcessValues[{ch}] := {pv_sources[ch-1]};\n")
    parts.append("\n")

    # Suppression logic
    parts.append("(* --- 9.2 Dynamic Alarm Shelving & State Suppression --- *)\n")
    parts.append("IF i_bModeThreading OR (di_PackML_CurrentState = 3) OR (di_PackML_CurrentState = 2) THEN\n")
    parts.append("    (* Suppress tension and flatness alarms during crawl and threading *)\n")
    parts.append("    b_Alarm_Suppressed[5] := TRUE;\n")
    parts.append("    b_Alarm_Suppressed[6] := TRUE;\n")
    parts.append("    b_Alarm_Suppressed[7] := TRUE;\n")
    parts.append("    b_Alarm_Suppressed[8] := TRUE;\n")
    parts.append("    b_Alarm_Suppressed[9] := TRUE;\n")
    parts.append("    b_Alarm_Suppressed[10] := TRUE;\n")
    parts.append("ELSE\n")
    parts.append("    b_Alarm_Suppressed[5] := FALSE;\n")
    parts.append("    b_Alarm_Suppressed[6] := FALSE;\n")
    parts.append("    b_Alarm_Suppressed[7] := FALSE;\n")
    parts.append("    b_Alarm_Suppressed[8] := FALSE;\n")
    parts.append("    b_Alarm_Suppressed[9] := FALSE;\n")
    parts.append("    b_Alarm_Suppressed[10] := FALSE;\n")
    parts.append("END_IF;\n\n")

    # Alarm evaluation loop for channels 1 to 16
    parts.append("(* --- 9.3 Four-Tier (HH, H, L, LL) Alarm Qualification & Hysteresis Evaluation --- *)\n")
    parts.append("FOR di_LoopIndex_i := 1 TO 16 DO\n")
    parts.append("    IF NOT b_Alarm_Suppressed[di_LoopIndex_i] THEN\n")
    
    # High-High (HH)
    parts.append("        (* High-High Trip Evaluation *)\n")
    parts.append("        IF r_Alarm_ProcessValues[di_LoopIndex_i] >= r_Alarm_TripPoint_HH[di_LoopIndex_i] THEN\n")
    parts.append("            r_Alarm_DebounceTimer_HH[di_LoopIndex_i] := r_Alarm_DebounceTimer_HH[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;\n")
    parts.append("            IF r_Alarm_DebounceTimer_HH[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN\n")
    parts.append("                b_Alarm_State_HH[di_LoopIndex_i] := TRUE;\n")
    parts.append("                IF di_Alarm_FirstOutIndex = 0 THEN\n")
    parts.append("                    di_Alarm_FirstOutIndex := di_LoopIndex_i; (* Latch First-Out Cause *)\n")
    parts.append("                END_IF;\n")
    parts.append("            END_IF;\n")
    parts.append("        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] < (r_Alarm_TripPoint_HH[di_LoopIndex_i] - r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN\n")
    parts.append("            r_Alarm_DebounceTimer_HH[di_LoopIndex_i] := 0.0;\n")
    parts.append("            b_Alarm_State_HH[di_LoopIndex_i] := FALSE;\n")
    parts.append("        END_IF;\n\n")

    # High (H)
    parts.append("        (* High Warning Evaluation *)\n")
    parts.append("        IF r_Alarm_ProcessValues[di_LoopIndex_i] >= r_Alarm_TripPoint_H[di_LoopIndex_i] THEN\n")
    parts.append("            r_Alarm_DebounceTimer_H[di_LoopIndex_i] := r_Alarm_DebounceTimer_H[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;\n")
    parts.append("            IF r_Alarm_DebounceTimer_H[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN\n")
    parts.append("                b_Alarm_State_H[di_LoopIndex_i] := TRUE;\n")
    parts.append("            END_IF;\n")
    parts.append("        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] < (r_Alarm_TripPoint_H[di_LoopIndex_i] - r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN\n")
    parts.append("            r_Alarm_DebounceTimer_H[di_LoopIndex_i] := 0.0;\n")
    parts.append("            b_Alarm_State_H[di_LoopIndex_i] := FALSE;\n")
    parts.append("        END_IF;\n\n")

    # Low (L)
    parts.append("        (* Low Warning Evaluation *)\n")
    parts.append("        IF r_Alarm_ProcessValues[di_LoopIndex_i] <= r_Alarm_TripPoint_L[di_LoopIndex_i] THEN\n")
    parts.append("            r_Alarm_DebounceTimer_L[di_LoopIndex_i] := r_Alarm_DebounceTimer_L[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;\n")
    parts.append("            IF r_Alarm_DebounceTimer_L[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN\n")
    parts.append("                b_Alarm_State_L[di_LoopIndex_i] := TRUE;\n")
    parts.append("            END_IF;\n")
    parts.append("        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] > (r_Alarm_TripPoint_L[di_LoopIndex_i] + r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN\n")
    parts.append("            r_Alarm_DebounceTimer_L[di_LoopIndex_i] := 0.0;\n")
    parts.append("            b_Alarm_State_L[di_LoopIndex_i] := FALSE;\n")
    parts.append("        END_IF;\n\n")

    # Low-Low (LL)
    parts.append("        (* Low-Low Trip Evaluation *)\n")
    parts.append("        IF r_Alarm_ProcessValues[di_LoopIndex_i] <= r_Alarm_TripPoint_LL[di_LoopIndex_i] THEN\n")
    parts.append("            r_Alarm_DebounceTimer_LL[di_LoopIndex_i] := r_Alarm_DebounceTimer_LL[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;\n")
    parts.append("            IF r_Alarm_DebounceTimer_LL[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN\n")
    parts.append("                b_Alarm_State_LL[di_LoopIndex_i] := TRUE;\n")
    parts.append("                IF di_Alarm_FirstOutIndex = 0 THEN\n")
    parts.append("                    di_Alarm_FirstOutIndex := di_LoopIndex_i;\n")
    parts.append("                END_IF;\n")
    parts.append("            END_IF;\n")
    parts.append("        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] > (r_Alarm_TripPoint_LL[di_LoopIndex_i] + r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN\n")
    parts.append("            r_Alarm_DebounceTimer_LL[di_LoopIndex_i] := 0.0;\n")
    parts.append("            b_Alarm_State_LL[di_LoopIndex_i] := FALSE;\n")
    parts.append("        END_IF;\n")
    parts.append("    END_IF;\n")
    parts.append("END_FOR;\n\n")

    # Reset First-Out on operator reset
    parts.append("IF i_bCmdReset THEN\n")
    parts.append("    di_Alarm_FirstOutIndex := 0;\n")
    parts.append("END_IF;\n\n")

    # Bit-packing into DWORD alarm registers
    parts.append("(* --- 9.4 Telemetric Bit-Packing of Alarm States into 32-Bit Industrial Registers --- *)\n")
    parts.append("o_dwAlarmWord_HH := 16#00000000;\n")
    parts.append("o_dwAlarmWord_H  := 16#00000000;\n")
    parts.append("o_dwAlarmWord_L  := 16#00000000;\n")
    parts.append("o_dwAlarmWord_LL := 16#00000000;\n\n")
    for ch in range(1, 17):
        bit_mask = f"16#{1 << (ch-1):08X}"
        parts.append(f"IF b_Alarm_State_HH[{ch}] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR {bit_mask}; END_IF;\n")
        parts.append(f"IF b_Alarm_State_H[{ch}]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR {bit_mask}; END_IF;\n")
        parts.append(f"IF b_Alarm_State_L[{ch}]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR {bit_mask}; END_IF;\n")
        parts.append(f"IF b_Alarm_State_LL[{ch}] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR {bit_mask}; END_IF;\n")
    parts.append("\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase9_alarms()
    with open("scratch/cold_rolling_5stand/part10_isa182_alarms.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part10_isa182_alarms.st ({len(content)} chars)")
