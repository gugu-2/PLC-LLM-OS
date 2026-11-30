# scratch/st_phase1_tmr.py
"""
Phase 1: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting Architecture
"""

def generate_phase1():
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================== *)")
    add("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    add("(* ==================================================================================================== *)")
    add("(* Implements 4 distinct Triple Modular Redundant (TMR) sensor voting triads with 25 [ms] dwell timers *)")
    add("(* Bumpless degradation from 2oo3 to 1oo2 upon single-channel divergence, and safe fallback on dual loss *)")
    add("")

    triads = [
        (1, "Main Ram Forming Tonnage Piezoelectric Load Cell Triad",
         "rRamTonnage_Piezo_SensorA", "rRamTonnage_Piezo_SensorB", "rRamTonnage_Piezo_SensorC",
         "rVoted_RamTonnage_kN", "[kN]", 1500.0, 0.0),
        (2, "Die Cushion Central Hydraulic Manifold Pressure Triad",
         "rCushionPressure_SensorA", "rCushionPressure_SensorB", "rCushionPressure_SensorC",
         "rVoted_CushionPressure_bar", "[bar]", 15.0, 0.0),
        (3, "Electronic Transfer Rail Absolute Linear Optical Encoder Triad",
         "rTransfer_AdvancePos_SensorA", "rTransfer_AdvancePos_SensorB", "rTransfer_AdvancePos_SensorC",
         "rVoted_TransferAdvancePos_mm", "[mm]", 0.50, 0.0),
        (4, "Main Hydraulic Power Unit (HPU) Supply Line Pressure Triad",
         "rHPUSupplyPressure_SensorA", "rHPUSupplyPressure_SensorB", "rHPUSupplyPressure_SensorC",
         "rVoted_HPUSupplyPressure_bar", "[bar]", 12.0, 210.0)
    ]

    for t_idx, name, sA, sB, sC, vOut, unit, tol, default_val in triads:
        add(f"(* ---------------------------------------------------------------------------------------------------- *)")
        add(f"(* TRIAD {t_idx}: {name} {unit} *)")
        add(f"(* ---------------------------------------------------------------------------------------------------- *)")
        add(f"(* Pairwise residual divergence calculation *)")
        add(f"rTMR{t_idx}_DiffAB := ABS({sA} - {sB});")
        add(f"rTMR{t_idx}_DiffBC := ABS({sB} - {sC});")
        add(f"rTMR{t_idx}_DiffCA := ABS({sC} - {sA});")
        add("")
        add(f"(* Discrepancy dwell timer integration: pair A-B *)")
        add(f"IF rTMR{t_idx}_DiffAB > rTMR{t_idx}_Tolerance THEN")
        add(f"    rTMR{t_idx}_TimerAB := rTMR{t_idx}_TimerAB + rCycleDeltaT_s;")
        add(f"ELSE")
        add(f"    rTMR{t_idx}_TimerAB := 0.0;")
        add(f"END_IF;")
        add("")
        add(f"(* Discrepancy dwell timer integration: pair B-C *)")
        add(f"IF rTMR{t_idx}_DiffBC > rTMR{t_idx}_Tolerance THEN")
        add(f"    rTMR{t_idx}_TimerBC := rTMR{t_idx}_TimerBC + rCycleDeltaT_s;")
        add(f"ELSE")
        add(f"    rTMR{t_idx}_TimerBC := 0.0;")
        add(f"END_IF;")
        add("")
        add(f"(* Discrepancy dwell timer integration: pair C-A *)")
        add(f"IF rTMR{t_idx}_DiffCA > rTMR{t_idx}_Tolerance THEN")
        add(f"    rTMR{t_idx}_TimerCA := rTMR{t_idx}_TimerCA + rCycleDeltaT_s;")
        add(f"ELSE")
        add(f"    rTMR{t_idx}_TimerCA := 0.0;")
        add(f"END_IF;")
        add("")
        add(f"(* Divergence correlation logic: identify anomalous channel after dwell timeout *)")
        add(f"IF (rTMR{t_idx}_TimerAB >= rTMR_DwellTimeLimit) AND (rTMR{t_idx}_TimerCA >= rTMR_DwellTimeLimit) THEN")
        add(f"    bTMR{t_idx}_ChannelAFault := TRUE;")
        add(f"END_IF;")
        add(f"IF (rTMR{t_idx}_TimerAB >= rTMR_DwellTimeLimit) AND (rTMR{t_idx}_TimerBC >= rTMR_DwellTimeLimit) THEN")
        add(f"    bTMR{t_idx}_ChannelBFault := TRUE;")
        add(f"END_IF;")
        add(f"IF (rTMR{t_idx}_TimerBC >= rTMR_DwellTimeLimit) AND (rTMR{t_idx}_TimerCA >= rTMR_DwellTimeLimit) THEN")
        add(f"    bTMR{t_idx}_ChannelCFault := TRUE;")
        add(f"END_IF;")
        add("")
        add(f"(* Bumpless degradation arbitration and voting logic *)")
        add(f"IF (NOT bTMR{t_idx}_ChannelAFault) AND (NOT bTMR{t_idx}_ChannelBFault) AND (NOT bTMR{t_idx}_ChannelCFault) THEN")
        add(f"    (* All 3 channels healthy: exact median voting *)")
        add(f"    {vOut} := {sA} + {sB} + {sC} - MIN({sA}, MIN({sB}, {sC})) - MAX({sA}, MAX({sB}, {sC}));")
        add(f"    bTMR{t_idx}_DegradedMode := FALSE;")
        add(f"    bTMR{t_idx}_CriticalFailure := FALSE;")
        add(f"ELSIF bTMR{t_idx}_ChannelAFault AND (NOT bTMR{t_idx}_ChannelBFault) AND (NOT bTMR{t_idx}_ChannelCFault) THEN")
        add(f"    (* Channel A faulted: degraded 1oo2 arithmetic mean of channels B and C *)")
        add(f"    {vOut} := ({sB} + {sC}) * 0.5;")
        add(f"    bTMR{t_idx}_DegradedMode := TRUE;")
        add(f"    bTMR{t_idx}_CriticalFailure := FALSE;")
        add(f"ELSIF (NOT bTMR{t_idx}_ChannelAFault) AND bTMR{t_idx}_ChannelBFault AND (NOT bTMR{t_idx}_ChannelCFault) THEN")
        add(f"    (* Channel B faulted: degraded 1oo2 arithmetic mean of channels A and C *)")
        add(f"    {vOut} := ({sA} + {sC}) * 0.5;")
        add(f"    bTMR{t_idx}_DegradedMode := TRUE;")
        add(f"    bTMR{t_idx}_CriticalFailure := FALSE;")
        add(f"ELSIF (NOT bTMR{t_idx}_ChannelAFault) AND (NOT bTMR{t_idx}_ChannelBFault) AND bTMR{t_idx}_ChannelCFault THEN")
        add(f"    (* Channel C faulted: degraded 1oo2 arithmetic mean of channels A and B *)")
        add(f"    {vOut} := ({sA} + {sB}) * 0.5;")
        add(f"    bTMR{t_idx}_DegradedMode := TRUE;")
        add(f"    bTMR{t_idx}_CriticalFailure := FALSE;")
        add(f"ELSE")
        add(f"    (* Dual or triple sensor failure: trip critical failure latch and hold safe default value *)")
        add(f"    bTMR{t_idx}_CriticalFailure := TRUE;")
        add(f"    bTMR{t_idx}_DegradedMode := TRUE;")
        add(f"    {vOut} := {default_val:.2f};")
        add(f"END_IF;")
        add("")

    return "\n".join(lines)

if __name__ == "__main__":
    p1 = generate_phase1()
    print("Phase 1 length:", len(p1))
