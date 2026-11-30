# scratch/slab_caster_cooling/gen_p1_tmr_voting.py
"""
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 8 sensor triads with hardware electrical range checks, pairwise discrepancy debouncing,
median selection (2oo3), dual-channel averaging (1oo2), single-channel fallback (1oo1),
and fail-safe last-good-value hold.
"""

def generate_phase1() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    a("(* ==================================================================================================== *)")
    a("")

    triads = [
        ("TundishSuperheat", "Tundish Molten Steel Superheat Temperature", "[deg C]",
         "rTundishSuperheat_Ch1", "rTundishSuperheat_Ch2", "rTundishSuperheat_Ch3",
         "rVoted_TundishSuperheat", 0.0, 80.0, 12.0, 500, 0.20),
        ("StrandSpeed", "Strand Withdrawal Casting Speed", "[m/min]",
         "rStrandSpeed_Ch1", "rStrandSpeed_Ch2", "rStrandSpeed_Ch3",
         "rVoted_StrandSpeed", 0.0, 3.50, 0.10, 400, 0.35),
        ("MouldHeatFlux", "Copper Mould Cooling Heat Flux Density", "[kW/m2]",
         "rMouldHeatFlux_Ch1", "rMouldHeatFlux_Ch2", "rMouldHeatFlux_Ch3",
         "rVoted_MouldHeatFlux", 200.0, 3500.0, 180.0, 600, 0.25),
        ("SprayMainWaterPres", "Main Secondary Spray Water Ring Header Pressure", "[bar]",
         "rSprayMainWaterPres_Ch1", "rSprayMainWaterPres_Ch2", "rSprayMainWaterPres_Ch3",
         "rVoted_SprayMainWaterPres", 1.0, 20.0, 1.20, 500, 0.30),
        ("Pyrometer_Unbend", "Unbending Zone (Zone 7) Optical Surface Temperature", "[deg C]",
         "rPyrometer_Unbend_Ch1", "rPyrometer_Unbend_Ch2", "rPyrometer_Unbend_Ch3",
         "rVoted_Pyrometer_Unbend", 500.0, 1350.0, 35.0, 800, 0.25),
        ("Pyrometer_Crater", "Final Solidification Crater Exit (Zone 13) Surface Temp", "[deg C]",
         "rPyrometer_Crater_Ch1", "rPyrometer_Crater_Ch2", "rPyrometer_Crater_Ch3",
         "rVoted_Pyrometer_Crater", 400.0, 1200.0, 40.0, 800, 0.25),
        ("SprayMainAirPres", "Secondary Spray Compressed Atomization Air Pressure", "[bar]",
         "rSprayMainAirPres_Ch1", "rSprayMainAirPres_Ch2", "rSprayMainAirPres_Ch3",
         "rVoted_SprayMainAirPres", 1.0, 10.0, 0.80, 500, 0.30),
        ("SegmentClampPres", "DSR Dynamic Soft Reduction Segment Clamping Pressure", "[bar]",
         "rSegmentClampPres_Ch1", "rSegmentClampPres_Ch2", "rSegmentClampPres_Ch3",
         "rVoted_SegmentClampPres", 10.0, 320.0, 15.0, 400, 0.40)
    ]

    for idx, (name, desc, unit, ch1, ch2, ch3, out_var, min_v, max_v, tol, disc_ms, filter_k) in enumerate(triads):
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"(* TRIAD {idx+1:02d}: {desc} {unit} *)")
        a(f"(* ---------------------------------------------------------------------------------------------------- *)")
        a(f"rTMR_{name}_RawCh1 := {ch1};")
        a(f"rTMR_{name}_RawCh2 := {ch2};")
        a(f"rTMR_{name}_RawCh3 := {ch3};")
        a(f"rTMR_{name}_Tolerance := {tol:.2f};")
        a(f"tTMR_{name}_DiscrepancyLimit := DINT_TO_TIME({disc_ms});")
        a("")
        a(f"(* Electrical Plausibility / Range Health Checks *)")
        a(f"IF (rTMR_{name}_RawCh1 >= {min_v:.2f}) AND (rTMR_{name}_RawCh1 <= {max_v:.2f}) THEN")
        a(f"    bTMR_{name}_Ch1_Valid := TRUE;")
        a(f"ELSE")
        a(f"    bTMR_{name}_Ch1_Valid := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"IF (rTMR_{name}_RawCh2 >= {min_v:.2f}) AND (rTMR_{name}_RawCh2 <= {max_v:.2f}) THEN")
        a(f"    bTMR_{name}_Ch2_Valid := TRUE;")
        a(f"ELSE")
        a(f"    bTMR_{name}_Ch2_Valid := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"IF (rTMR_{name}_RawCh3 >= {min_v:.2f}) AND (rTMR_{name}_RawCh3 <= {max_v:.2f}) THEN")
        a(f"    bTMR_{name}_Ch3_Valid := TRUE;")
        a(f"ELSE")
        a(f"    bTMR_{name}_Ch3_Valid := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Pairwise Discrepancy Checks *)")
        a(f"IF ABS(rTMR_{name}_RawCh1 - rTMR_{name}_RawCh2) > rTMR_{name}_Tolerance THEN")
        a(f"    bTMR_{name}_Disc_12 := TRUE;")
        a(f"    tTMR_{name}_Timer_12 := tTMR_{name}_Timer_12 + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF tTMR_{name}_Timer_12 >= tTMR_{name}_DiscrepancyLimit THEN")
        a(f"        tTMR_{name}_Timer_12 := tTMR_{name}_DiscrepancyLimit;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    bTMR_{name}_Disc_12 := FALSE;")
        a(f"    IF tTMR_{name}_Timer_12 > T#0s THEN")
        a(f"        tTMR_{name}_Timer_12 := tTMR_{name}_Timer_12 - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"        IF tTMR_{name}_Timer_12 < T#0s THEN")
        a(f"            tTMR_{name}_Timer_12 := T#0s;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"IF ABS(rTMR_{name}_RawCh2 - rTMR_{name}_RawCh3) > rTMR_{name}_Tolerance THEN")
        a(f"    bTMR_{name}_Disc_23 := TRUE;")
        a(f"    tTMR_{name}_Timer_23 := tTMR_{name}_Timer_23 + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF tTMR_{name}_Timer_23 >= tTMR_{name}_DiscrepancyLimit THEN")
        a(f"        tTMR_{name}_Timer_23 := tTMR_{name}_DiscrepancyLimit;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    bTMR_{name}_Disc_23 := FALSE;")
        a(f"    IF tTMR_{name}_Timer_23 > T#0s THEN")
        a(f"        tTMR_{name}_Timer_23 := tTMR_{name}_Timer_23 - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"        IF tTMR_{name}_Timer_23 < T#0s THEN")
        a(f"            tTMR_{name}_Timer_23 := T#0s;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"IF ABS(rTMR_{name}_RawCh3 - rTMR_{name}_RawCh1) > rTMR_{name}_Tolerance THEN")
        a(f"    bTMR_{name}_Disc_31 := TRUE;")
        a(f"    tTMR_{name}_Timer_31 := tTMR_{name}_Timer_31 + REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"    IF tTMR_{name}_Timer_31 >= tTMR_{name}_DiscrepancyLimit THEN")
        a(f"        tTMR_{name}_Timer_31 := tTMR_{name}_DiscrepancyLimit;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    bTMR_{name}_Disc_31 := FALSE;")
        a(f"    IF tTMR_{name}_Timer_31 > T#0s THEN")
        a(f"        tTMR_{name}_Timer_31 := tTMR_{name}_Timer_31 - REAL_TO_TIME(rCycleTimeDeltaT * 1000.0);")
        a(f"        IF tTMR_{name}_Timer_31 < T#0s THEN")
        a(f"            tTMR_{name}_Timer_31 := T#0s;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Channel Fault Isolation via Discrepancy Timers *)")
        a(f"IF (tTMR_{name}_Timer_12 >= tTMR_{name}_DiscrepancyLimit) AND (tTMR_{name}_Timer_31 >= tTMR_{name}_DiscrepancyLimit) THEN")
        a(f"    bTMR_{name}_Ch1_FaultLatched := TRUE;")
        a(f"END_IF;")
        a(f"IF (tTMR_{name}_Timer_12 >= tTMR_{name}_DiscrepancyLimit) AND (tTMR_{name}_Timer_23 >= tTMR_{name}_DiscrepancyLimit) THEN")
        a(f"    bTMR_{name}_Ch2_FaultLatched := TRUE;")
        a(f"END_IF;")
        a(f"IF (tTMR_{name}_Timer_23 >= tTMR_{name}_DiscrepancyLimit) AND (tTMR_{name}_Timer_31 >= tTMR_{name}_DiscrepancyLimit) THEN")
        a(f"    bTMR_{name}_Ch3_FaultLatched := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"IF bResetLatchedAlarmsCmd THEN")
        a(f"    bTMR_{name}_Ch1_FaultLatched := FALSE;")
        a(f"    bTMR_{name}_Ch2_FaultLatched := FALSE;")
        a(f"    bTMR_{name}_Ch3_FaultLatched := FALSE;")
        a(f"    tTMR_{name}_Timer_12 := T#0s;")
        a(f"    tTMR_{name}_Timer_23 := T#0s;")
        a(f"    tTMR_{name}_Timer_31 := T#0s;")
        a(f"END_IF;")
        a("")
        a(f"(* Healthy Channel Counting *)")
        a(f"nTMR_{name}_HealthyCount := 0;")
        a(f"IF bTMR_{name}_Ch1_Valid AND NOT bTMR_{name}_Ch1_FaultLatched THEN")
        a(f"    nTMR_{name}_HealthyCount := nTMR_{name}_HealthyCount + 1;")
        a(f"END_IF;")
        a(f"IF bTMR_{name}_Ch2_Valid AND NOT bTMR_{name}_Ch2_FaultLatched THEN")
        a(f"    nTMR_{name}_HealthyCount := nTMR_{name}_HealthyCount + 1;")
        a(f"END_IF;")
        a(f"IF bTMR_{name}_Ch3_Valid AND NOT bTMR_{name}_Ch3_FaultLatched THEN")
        a(f"    nTMR_{name}_HealthyCount := nTMR_{name}_HealthyCount + 1;")
        a(f"END_IF;")
        a("")
        a(f"(* Voted Output Selection Based on Health State *)")
        a(f"IF nTMR_{name}_HealthyCount = 3 THEN")
        a(f"    (* 2oo3 Median Voting Selection *)")
        a(f"    IF ((rTMR_{name}_RawCh1 >= rTMR_{name}_RawCh2) AND (rTMR_{name}_RawCh1 <= rTMR_{name}_RawCh3)) OR ((rTMR_{name}_RawCh1 >= rTMR_{name}_RawCh3) AND (rTMR_{name}_RawCh1 <= rTMR_{name}_RawCh2)) THEN")
        a(f"        rMathTemp_A := rTMR_{name}_RawCh1;")
        a(f"    ELSIF ((rTMR_{name}_RawCh2 >= rTMR_{name}_RawCh1) AND (rTMR_{name}_RawCh2 <= rTMR_{name}_RawCh3)) OR ((rTMR_{name}_RawCh2 >= rTMR_{name}_RawCh3) AND (rTMR_{name}_RawCh2 <= rTMR_{name}_RawCh1)) THEN")
        a(f"        rMathTemp_A := rTMR_{name}_RawCh2;")
        a(f"    ELSE")
        a(f"        rMathTemp_A := rTMR_{name}_RawCh3;")
        a(f"    END_IF;")
        a(f"ELSIF nTMR_{name}_HealthyCount = 2 THEN")
        a(f"    (* 1oo2 Degraded Dual-Channel Average *)")
        a(f"    IF NOT (bTMR_{name}_Ch1_Valid AND NOT bTMR_{name}_Ch1_FaultLatched) THEN")
        a(f"        rMathTemp_A := 0.5 * (rTMR_{name}_RawCh2 + rTMR_{name}_RawCh3);")
        a(f"    ELSIF NOT (bTMR_{name}_Ch2_Valid AND NOT bTMR_{name}_Ch2_FaultLatched) THEN")
        a(f"        rMathTemp_A := 0.5 * (rTMR_{name}_RawCh1 + rTMR_{name}_RawCh3);")
        a(f"    ELSE")
        a(f"        rMathTemp_A := 0.5 * (rTMR_{name}_RawCh1 + rTMR_{name}_RawCh2);")
        a(f"    END_IF;")
        a(f"ELSIF nTMR_{name}_HealthyCount = 1 THEN")
        a(f"    (* 1oo1 Emergency Fallback *)")
        a(f"    IF bTMR_{name}_Ch1_Valid AND NOT bTMR_{name}_Ch1_FaultLatched THEN")
        a(f"        rMathTemp_A := rTMR_{name}_RawCh1;")
        a(f"    ELSIF bTMR_{name}_Ch2_Valid AND NOT bTMR_{name}_Ch2_FaultLatched THEN")
        a(f"        rMathTemp_A := rTMR_{name}_RawCh2;")
        a(f"    ELSE")
        a(f"        rMathTemp_A := rTMR_{name}_RawCh3;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Total Failure: Fail-Safe Hold Last Known Good Value *)")
        a(f"    rMathTemp_A := rTMR_{name}_LastGoodValue;")
        a(f"END_IF;")
        a("")
        a(f"(* Bumpless Low-Pass Slew Filter *)")
        a(f"IF rTMR_{name}_LastGoodValue = 0.0 THEN")
        a(f"    rTMR_{name}_LastGoodValue := rMathTemp_A;")
        a(f"END_IF;")
        a(f"rTMR_{name}_VotedOutput := rTMR_{name}_LastGoodValue + ({filter_k:.2f} * (rMathTemp_A - rTMR_{name}_LastGoodValue));")
        a(f"rTMR_{name}_LastGoodValue := rTMR_{name}_VotedOutput;")
        a(f"{out_var} := rTMR_{name}_VotedOutput;")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* OVERALL TMR SENSOR SYSTEM INTEGRITY & DIAGNOSTICS BITMASK EVALUATION                                *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("bTMR_AllChannelsHealthy := TRUE;")
    a("bTMR_AnyChannelDegraded := FALSE;")
    a("dwTMR_DiscrepancyBitmask := 16#00000000;")
    a("")
    for idx, (name, _, _, _, _, _, _, _, _, _, _, _) in enumerate(triads):
        a(f"IF nTMR_{name}_HealthyCount < 3 THEN")
        a(f"    bTMR_AllChannelsHealthy := FALSE;")
        a(f"    bTMR_AnyChannelDegraded := TRUE;")
        a(f"    dwTMR_DiscrepancyBitmask := dwTMR_DiscrepancyBitmask OR SHL(DWORD#1, {idx});")
        a(f"END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase1()
    print(f"Phase 1 generated: {len(code):,d} characters, {len(code.splitlines()):,d} lines")
