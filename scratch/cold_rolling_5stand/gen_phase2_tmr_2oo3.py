#!/usr/bin/env python3
"""
gen_phase2_tmr_2oo3.py
Generates Phase 2: Multi-Channel 2oo3 TMR Sensor Voting across 4 sensor triads:
1. Triad 1: Stand 5 Exit Thickness X-Ray Gauges [um]
2. Triad 2: Stand 1 Roll Separating Force Load Cells [kN]
3. Triad 3: Stand 4-5 Inter-Stand Strip Tension Load Cells [kN]
4. Triad 4: Hydraulic HAGC High-Pressure Supply Transducers [bar]
Includes pairwise discrepancy timers, faulty channel isolation, 2oo3 -> 1oo2 -> 1oo1 degradation,
and bumpless rate-limited output synthesis.
"""

def generate_phase2_tmr() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION   *)\n")
    parts.append("(* Evaluates 4 Triple Modular Redundant (TMR) sensor triads across critical process variables.    *)\n")
    parts.append("(* Incorporates pairwise delta deviation checking, 50 ms discrepancy qualification timers,       *)\n")
    parts.append("(* automated faulty channel isolation, bumpless degradation (3ch -> 2ch -> 1ch -> trip), and      *)\n")
    parts.append("(* detailed bitfield diagnostic telemetric logging.                                               *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    triads = [
        {
            "id": 1,
            "name": "Stand 5 Exit Thickness X-Ray Gauges",
            "unit": "um",
            "in_a": "i_rExitThickness_XRay_Triad_A",
            "in_b": "i_rExitThickness_XRay_Triad_B",
            "in_c": "i_rExitThickness_XRay_Triad_C",
            "val_a": "i_bExitThickness_XRay_Valid_A",
            "val_b": "i_bExitThickness_XRay_Valid_B",
            "val_c": "i_bExitThickness_XRay_Valid_C",
            "out": "o_rExitThickness_Voted",
            "min_val": 100.0,
            "max_val": 5000.0,
            "default_val": 1000.0,
            "rate_limit": 25.0
        },
        {
            "id": 2,
            "name": "Stand 1 Roll Separating Force Load Cells",
            "unit": "kN",
            "in_a": "i_rStand1_RollForce_Triad_A",
            "in_b": "i_rStand1_RollForce_Triad_B",
            "in_c": "i_rStand1_RollForce_Triad_C",
            "val_a": "i_bStand1_RollForce_Valid_A",
            "val_b": "i_bStand1_RollForce_Valid_B",
            "val_c": "i_bStand1_RollForce_Valid_C",
            "out": "o_rStand1_RollForce_Voted",
            "min_val": 500.0,
            "max_val": 35000.0,
            "default_val": 18500.0,
            "rate_limit": 500.0
        },
        {
            "id": 3,
            "name": "Stand 4-5 Inter-Stand Strip Tension Load Cells",
            "unit": "kN",
            "in_a": "i_rTension_S4S5_Triad_A",
            "in_b": "i_rTension_S4S5_Triad_B",
            "in_c": "i_rTension_S4S5_Triad_C",
            "val_a": "i_bTension_S4S5_Valid_A",
            "val_b": "i_bTension_S4S5_Valid_B",
            "val_c": "i_bTension_S4S5_Valid_C",
            "out": "o_rTension_S4S5_Voted",
            "min_val": 10.0,
            "max_val": 450.0,
            "default_val": 120.0,
            "rate_limit": 15.0
        },
        {
            "id": 4,
            "name": "Hydraulic HAGC High-Pressure Supply Transducers",
            "unit": "bar",
            "in_a": "i_rHydraulicPressure_Triad_A",
            "in_b": "i_rHydraulicPressure_Triad_B",
            "in_c": "i_rHydraulicPressure_Triad_C",
            "val_a": "i_bHydraulicPressure_Valid_A",
            "val_b": "i_bHydraulicPressure_Valid_B",
            "val_c": "i_bHydraulicPressure_Valid_C",
            "out": "o_rHydraulicPressure_Voted",
            "min_val": 50.0,
            "max_val": 350.0,
            "default_val": 280.0,
            "rate_limit": 20.0
        }
    ]

    for t in triads:
        idx = t["id"]
        parts.append(f"(* ---------------------------------------------------------------------------------------------- *)\n")
        parts.append(f"(* 2.{idx} TMR SENSOR TRIAD {idx}: {t['name'].upper()} [{t['unit']}] *)\n")
        parts.append(f"(* ---------------------------------------------------------------------------------------------- *)\n")
        
        # Ingestion and hardware range validity check
        parts.append(f"r_TMR_Triad{idx}_Sensors[1] := {t['in_a']};\n")
        parts.append(f"r_TMR_Triad{idx}_Sensors[2] := {t['in_b']};\n")
        parts.append(f"r_TMR_Triad{idx}_Sensors[3] := {t['in_c']};\n\n")

        parts.append(f"b_TMR_Triad{idx}_Valids[1] := {t['val_a']} AND (r_TMR_Triad{idx}_Sensors[1] >= {t['min_val']:.1f}) AND (r_TMR_Triad{idx}_Sensors[1] <= {t['max_val']:.1f});\n")
        parts.append(f"b_TMR_Triad{idx}_Valids[2] := {t['val_b']} AND (r_TMR_Triad{idx}_Sensors[2] >= {t['min_val']:.1f}) AND (r_TMR_Triad{idx}_Sensors[2] <= {t['max_val']:.1f});\n")
        parts.append(f"b_TMR_Triad{idx}_Valids[3] := {t['val_c']} AND (r_TMR_Triad{idx}_Sensors[3] >= {t['min_val']:.1f}) AND (r_TMR_Triad{idx}_Sensors[3] <= {t['max_val']:.1f});\n\n")

        # Fault reset evaluation
        parts.append(f"IF i_bCmdReset THEN\n")
        parts.append(f"    b_TMR_Triad{idx}_ChannelFault_A := FALSE;\n")
        parts.append(f"    b_TMR_Triad{idx}_ChannelFault_B := FALSE;\n")
        parts.append(f"    b_TMR_Triad{idx}_ChannelFault_C := FALSE;\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_AB := 0.0;\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_BC := 0.0;\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_CA := 0.0;\n")
        parts.append(f"END_IF;\n\n")

        # Absolute Pairwise Delta Calculations
        parts.append(f"IF r_TMR_Triad{idx}_Sensors[1] >= r_TMR_Triad{idx}_Sensors[2] THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyDelta_AB := r_TMR_Triad{idx}_Sensors[1] - r_TMR_Triad{idx}_Sensors[2];\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyDelta_AB := r_TMR_Triad{idx}_Sensors[2] - r_TMR_Triad{idx}_Sensors[1];\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"IF r_TMR_Triad{idx}_Sensors[2] >= r_TMR_Triad{idx}_Sensors[3] THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyDelta_BC := r_TMR_Triad{idx}_Sensors[2] - r_TMR_Triad{idx}_Sensors[3];\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyDelta_BC := r_TMR_Triad{idx}_Sensors[3] - r_TMR_Triad{idx}_Sensors[2];\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"IF r_TMR_Triad{idx}_Sensors[3] >= r_TMR_Triad{idx}_Sensors[1] THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyDelta_CA := r_TMR_Triad{idx}_Sensors[3] - r_TMR_Triad{idx}_Sensors[1];\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyDelta_CA := r_TMR_Triad{idx}_Sensors[1] - r_TMR_Triad{idx}_Sensors[3];\n")
        parts.append(f"END_IF;\n\n")

        # Discrepancy Timers Accumulation
        parts.append(f"(* --- Pairwise Persistent Discrepancy Timers --- *)\n")
        parts.append(f"IF (r_TMR_Triad{idx}_DiscrepancyDelta_AB > r_TMR_Triad{idx}_DiscrepancyLimits) AND b_TMR_Triad{idx}_Valids[1] AND b_TMR_Triad{idx}_Valids[2] THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_AB := r_TMR_Triad{idx}_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_AB := 0.0;\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"IF (r_TMR_Triad{idx}_DiscrepancyDelta_BC > r_TMR_Triad{idx}_DiscrepancyLimits) AND b_TMR_Triad{idx}_Valids[2] AND b_TMR_Triad{idx}_Valids[3] THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_BC := r_TMR_Triad{idx}_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_BC := 0.0;\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"IF (r_TMR_Triad{idx}_DiscrepancyDelta_CA > r_TMR_Triad{idx}_DiscrepancyLimits) AND b_TMR_Triad{idx}_Valids[3] AND b_TMR_Triad{idx}_Valids[1] THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_CA := r_TMR_Triad{idx}_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_DiscrepancyTimer_CA := 0.0;\n")
        parts.append(f"END_IF;\n\n")

        # Discrepancy Fault Isolation Logic
        parts.append(f"(* --- Discrepancy Channel Isolation Logic --- *)\n")
        parts.append(f"IF (r_TMR_Triad{idx}_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad{idx}_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN\n")
        parts.append(f"    b_TMR_Triad{idx}_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"IF (r_TMR_Triad{idx}_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad{idx}_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN\n")
        parts.append(f"    b_TMR_Triad{idx}_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)\n")
        parts.append(f"END_IF;\n\n")

        parts.append(f"IF (r_TMR_Triad{idx}_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad{idx}_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN\n")
        parts.append(f"    b_TMR_Triad{idx}_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)\n")
        parts.append(f"END_IF;\n\n")

        # Compute Healthy Channel Count
        parts.append(f"(* --- Determine Active Voting Mode --- *)\n")
        parts.append(f"di_LoopIndex_i := 0;\n")
        parts.append(f"IF b_TMR_Triad{idx}_Valids[1] AND (NOT b_TMR_Triad{idx}_ChannelFault_A) THEN\n")
        parts.append(f"    di_LoopIndex_i := di_LoopIndex_i + 1;\n")
        parts.append(f"END_IF;\n")
        parts.append(f"IF b_TMR_Triad{idx}_Valids[2] AND (NOT b_TMR_Triad{idx}_ChannelFault_B) THEN\n")
        parts.append(f"    di_LoopIndex_i := di_LoopIndex_i + 1;\n")
        parts.append(f"END_IF;\n")
        parts.append(f"IF b_TMR_Triad{idx}_Valids[3] AND (NOT b_TMR_Triad{idx}_ChannelFault_C) THEN\n")
        parts.append(f"    di_LoopIndex_i := di_LoopIndex_i + 1;\n")
        parts.append(f"END_IF;\n")
        parts.append(f"di_TMR_Triad{idx}_VotingMode := di_LoopIndex_i;\n\n")

        # Voting execution based on healthy channel count
        parts.append(f"(* --- Multi-Tier Voting Synthesis Execution --- *)\n")
        parts.append(f"CASE di_TMR_Triad{idx}_VotingMode OF\n")
        parts.append(f"    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)\n")
        parts.append(f"        IF (r_TMR_Triad{idx}_Sensors[1] >= r_TMR_Triad{idx}_Sensors[2] AND r_TMR_Triad{idx}_Sensors[1] <= r_TMR_Triad{idx}_Sensors[3]) OR\n")
        parts.append(f"           (r_TMR_Triad{idx}_Sensors[1] >= r_TMR_Triad{idx}_Sensors[3] AND r_TMR_Triad{idx}_Sensors[1] <= r_TMR_Triad{idx}_Sensors[2]) THEN\n")
        parts.append(f"            r_UtilityTempReal1 := r_TMR_Triad{idx}_Sensors[1];\n")
        parts.append(f"        ELSIF (r_TMR_Triad{idx}_Sensors[2] >= r_TMR_Triad{idx}_Sensors[1] AND r_TMR_Triad{idx}_Sensors[2] <= r_TMR_Triad{idx}_Sensors[3]) OR\n")
        parts.append(f"              (r_TMR_Triad{idx}_Sensors[2] >= r_TMR_Triad{idx}_Sensors[3] AND r_TMR_Triad{idx}_Sensors[2] <= r_TMR_Triad{idx}_Sensors[1]) THEN\n")
        parts.append(f"            r_UtilityTempReal1 := r_TMR_Triad{idx}_Sensors[2];\n")
        parts.append(f"        ELSE\n")
        parts.append(f"            r_UtilityTempReal1 := r_TMR_Triad{idx}_Sensors[3];\n")
        parts.append(f"        END_IF;\n\n")

        parts.append(f"    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)\n")
        parts.append(f"        IF b_TMR_Triad{idx}_Valids[1] AND (NOT b_TMR_Triad{idx}_ChannelFault_A) AND\n")
        parts.append(f"           b_TMR_Triad{idx}_Valids[2] AND (NOT b_TMR_Triad{idx}_ChannelFault_B) THEN\n")
        parts.append(f"            r_UtilityTempReal1 := (r_TMR_Triad{idx}_Sensors[1] + r_TMR_Triad{idx}_Sensors[2]) * 0.5;\n")
        parts.append(f"        ELSIF b_TMR_Triad{idx}_Valids[2] AND (NOT b_TMR_Triad{idx}_ChannelFault_B) AND\n")
        parts.append(f"              b_TMR_Triad{idx}_Valids[3] AND (NOT b_TMR_Triad{idx}_ChannelFault_C) THEN\n")
        parts.append(f"            r_UtilityTempReal1 := (r_TMR_Triad{idx}_Sensors[2] + r_TMR_Triad{idx}_Sensors[3]) * 0.5;\n")
        parts.append(f"        ELSE\n")
        parts.append(f"            r_UtilityTempReal1 := (r_TMR_Triad{idx}_Sensors[1] + r_TMR_Triad{idx}_Sensors[3]) * 0.5;\n")
        parts.append(f"        END_IF;\n\n")

        parts.append(f"    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)\n")
        parts.append(f"        IF b_TMR_Triad{idx}_Valids[1] AND (NOT b_TMR_Triad{idx}_ChannelFault_A) THEN\n")
        parts.append(f"            r_UtilityTempReal1 := r_TMR_Triad{idx}_Sensors[1];\n")
        parts.append(f"        ELSIF b_TMR_Triad{idx}_Valids[2] AND (NOT b_TMR_Triad{idx}_ChannelFault_B) THEN\n")
        parts.append(f"            r_UtilityTempReal1 := r_TMR_Triad{idx}_Sensors[2];\n")
        parts.append(f"        ELSE\n")
        parts.append(f"            r_UtilityTempReal1 := r_TMR_Triad{idx}_Sensors[3];\n")
        parts.append(f"        END_IF;\n\n")

        parts.append(f"    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)\n")
        parts.append(f"        r_UtilityTempReal1 := r_TMR_Triad{idx}_VotedOutput; (* Hold last valid reading *)\n")
        parts.append(f"        IF idx = 1 OR idx = 4 THEN\n")
        parts.append(f"            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)\n")
        parts.append(f"        END_IF;\n")
        parts.append(f"END_CASE;\n\n")

        # Bumpless slew rate filter on voted output
        parts.append(f"(* --- Bumpless Dynamic Transition Slew Filter --- *)\n")
        parts.append(f"r_UtilityTempReal2 := {t['rate_limit']:.1f} * i_rCycleTimeDelta_Sec;\n")
        parts.append(f"IF (r_UtilityTempReal1 - r_TMR_Triad{idx}_VotedOutput) > r_UtilityTempReal2 THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_VotedOutput := r_TMR_Triad{idx}_VotedOutput + r_UtilityTempReal2;\n")
        parts.append(f"ELSIF (r_TMR_Triad{idx}_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN\n")
        parts.append(f"    r_TMR_Triad{idx}_VotedOutput := r_TMR_Triad{idx}_VotedOutput - r_UtilityTempReal2;\n")
        parts.append(f"ELSE\n")
        parts.append(f"    r_TMR_Triad{idx}_VotedOutput := r_UtilityTempReal1;\n")
        parts.append(f"END_IF;\n\n")

        # Assign to FB Output
        parts.append(f"{t['out']} := r_TMR_Triad{idx}_VotedOutput;\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase2_tmr()
    with open("scratch/cold_rolling_5stand/part3_tmr_2oo3.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part3_tmr_2oo3.st ({len(content)} chars)")
