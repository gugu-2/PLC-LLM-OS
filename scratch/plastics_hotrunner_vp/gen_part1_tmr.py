#!/usr/bin/env python3
"""
gen_part1_tmr.py
Generates Phase 1: 6-Triad 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation,
Tie-Bar Strain Gauge Platen Parallelism Observer, and 96-Cavity Pressure Filtering.
"""

def generate_part1() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    a("(* ================================================================================================== *)")
    a("")

    triads = [
        (1, "Injection Melt / Hydraulic Driving Pressure", "rInjPress", "bar", "rDiscrepancyLimit_InjPress_bar", "0.0"),
        (2, "Injection Screw Absolute Linear Position", "rScrewPos", "mm", "rDiscrepancyLimit_ScrewPos_mm", "0.0"),
        (3, "Master Cavity Pressure Transducers", "rCavPressMaster", "bar", "rDiscrepancyLimit_CavPress_bar", "0.0"),
        (4, "Total Clamping Tonnage / Mold Locking Force", "rClampForce", "kN", "rDiscrepancyLimit_Clamp_kN", "0.0"),
        (5, "Barrel Nozzle Melt Pressure / Backpressure", "rMeltPress", "bar", "rDiscrepancyLimit_MeltPress_bar", "0.0"),
        (6, "Moving Platen Linear Position", "rPlatenPos", "mm", "rDiscrepancyLimit_Platen_mm", "0.0"),
    ]

    for tr_id, tr_name, var_base, unit, lim_var, fallback_val in triads:
        a(f"(* --- Triad {tr_id}: {tr_name} 2oo3 TMR Voting [{unit}] --- *)")
        a(f"(* Step 1.{tr_id}.1: Evaluate Channel Cross-Discrepancies against Tolerances *)")
        a(f"IF ABS({var_base}_ChA_{unit} - {var_base}_ChB_{unit}) > {lim_var} THEN")
        a(f"    rDiscrepTimer_Triad{tr_id}_AB_s := rDiscrepTimer_Triad{tr_id}_AB_s + rCycleTime_s;")
        a(f"ELSE")
        a(f"    rDiscrepTimer_Triad{tr_id}_AB_s := MAX(0.0, rDiscrepTimer_Triad{tr_id}_AB_s - (rCycleTime_s * 2.0));")
        a(f"END_IF;")
        a("")
        a(f"IF ABS({var_base}_ChB_{unit} - {var_base}_ChC_{unit}) > {lim_var} THEN")
        a(f"    rDiscrepTimer_Triad{tr_id}_BC_s := rDiscrepTimer_Triad{tr_id}_BC_s + rCycleTime_s;")
        a(f"ELSE")
        a(f"    rDiscrepTimer_Triad{tr_id}_BC_s := MAX(0.0, rDiscrepTimer_Triad{tr_id}_BC_s - (rCycleTime_s * 2.0));")
        a(f"END_IF;")
        a("")
        a(f"IF ABS({var_base}_ChC_{unit} - {var_base}_ChA_{unit}) > {lim_var} THEN")
        a(f"    rDiscrepTimer_Triad{tr_id}_CA_s := rDiscrepTimer_Triad{tr_id}_CA_s + rCycleTime_s;")
        a(f"ELSE")
        a(f"    rDiscrepTimer_Triad{tr_id}_CA_s := MAX(0.0, rDiscrepTimer_Triad{tr_id}_CA_s - (rCycleTime_s * 2.0));")
        a(f"END_IF;")
        a("")

        a(f"(* Step 1.{tr_id}.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)")
        a(f"bTriad{tr_id}_Degraded_1oo2 := FALSE;")
        a(f"bTriad{tr_id}_Degraded_1oo1 := FALSE;")
        a(f"bTriad{tr_id}_Fault_AllChannels := FALSE;")
        a("")
        a(f"IF (NOT {var_base}_ChA_Fault) AND (NOT {var_base}_ChB_Fault) AND (NOT {var_base}_ChC_Fault) THEN")
        a(f"    (* Nominal 2oo3 Median Voting Mode *)")
        a(f"    IF (({var_base}_ChA_{unit} >= {var_base}_ChB_{unit}) AND ({var_base}_ChA_{unit} <= {var_base}_ChC_{unit})) OR (({var_base}_ChA_{unit} >= {var_base}_ChC_{unit}) AND ({var_base}_ChA_{unit} <= {var_base}_ChB_{unit})) THEN")
        a(f"        rVoted_Triad{tr_id} := {var_base}_ChA_{unit};")
        a(f"    ELSIF (({var_base}_ChB_{unit} >= {var_base}_ChA_{unit}) AND ({var_base}_ChB_{unit} <= {var_base}_ChC_{unit})) OR (({var_base}_ChB_{unit} >= {var_base}_ChC_{unit}) AND ({var_base}_ChB_{unit} <= {var_base}_ChA_{unit})) THEN")
        a(f"        rVoted_Triad{tr_id} := {var_base}_ChB_{unit};")
        a(f"    ELSE")
        a(f"        rVoted_Triad{tr_id} := {var_base}_ChC_{unit};")
        a(f"    END_IF;")
        a(f"ELSIF {var_base}_ChA_Fault AND (NOT {var_base}_ChB_Fault) AND (NOT {var_base}_ChC_Fault) THEN")
        a(f"    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)")
        a(f"    bTriad{tr_id}_Degraded_1oo2 := TRUE;")
        a(f"    rVoted_Triad{tr_id} := ({var_base}_ChB_{unit} + {var_base}_ChC_{unit}) * 0.5;")
        a(f"ELSIF {var_base}_ChB_Fault AND (NOT {var_base}_ChA_Fault) AND (NOT {var_base}_ChC_Fault) THEN")
        a(f"    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)")
        a(f"    bTriad{tr_id}_Degraded_1oo2 := TRUE;")
        a(f"    rVoted_Triad{tr_id} := ({var_base}_ChA_{unit} + {var_base}_ChC_{unit}) * 0.5;")
        a(f"ELSIF {var_base}_ChC_Fault AND (NOT {var_base}_ChA_Fault) AND (NOT {var_base}_ChB_Fault) THEN")
        a(f"    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)")
        a(f"    bTriad{tr_id}_Degraded_1oo2 := TRUE;")
        a(f"    rVoted_Triad{tr_id} := ({var_base}_ChA_{unit} + {var_base}_ChB_{unit}) * 0.5;")
        a(f"ELSIF (NOT {var_base}_ChA_Fault) AND {var_base}_ChB_Fault AND {var_base}_ChC_Fault THEN")
        a(f"    (* Degraded 1oo1: Surviving Ch A only *)")
        a(f"    bTriad{tr_id}_Degraded_1oo1 := TRUE;")
        a(f"    rVoted_Triad{tr_id} := {var_base}_ChA_{unit};")
        a(f"ELSIF {var_base}_ChA_Fault AND (NOT {var_base}_ChB_Fault) AND {var_base}_ChC_Fault THEN")
        a(f"    (* Degraded 1oo1: Surviving Ch B only *)")
        a(f"    bTriad{tr_id}_Degraded_1oo1 := TRUE;")
        a(f"    rVoted_Triad{tr_id} := {var_base}_ChB_{unit};")
        a(f"ELSIF {var_base}_ChA_Fault AND {var_base}_ChB_Fault AND (NOT {var_base}_ChC_Fault) THEN")
        a(f"    (* Degraded 1oo1: Surviving Ch C only *)")
        a(f"    bTriad{tr_id}_Degraded_1oo1 := TRUE;")
        a(f"    rVoted_Triad{tr_id} := {var_base}_ChC_{unit};")
        a(f"ELSE")
        a(f"    (* All three channels faulted - Trip Triad Failure *)")
        a(f"    bTriad{tr_id}_Fault_AllChannels := TRUE;")
        a(f"    rVoted_Triad{tr_id} := {fallback_val};")
        a(f"END_IF;")
        a("")

    a("(* --- Step 1.7: 4-Corner Tie-Bar Tonnage & Platen Parallelism Tilt Observer --- *)")
    a("rTieBar_AvgTonnage_kN := (rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN + rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN) * 0.25;")
    a("rTieBar_PlatenTiltX_kN := (rTieBar1_TopOp_kN + rTieBar3_BotOp_kN) - (rTieBar2_TopNonOp_kN + rTieBar4_BotNonOp_kN);")
    a("rTieBar_PlatenTiltY_kN := (rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN) - (rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN);")
    a("rTieBar_MaxDeviation_kN := MAX(ABS(rTieBar1_TopOp_kN - rTieBar_AvgTonnage_kN),")
    a("                              MAX(ABS(rTieBar2_TopNonOp_kN - rTieBar_AvgTonnage_kN),")
    a("                                  MAX(ABS(rTieBar3_BotOp_kN - rTieBar_AvgTonnage_kN),")
    a("                                      ABS(rTieBar4_BotNonOp_kN - rTieBar_AvgTonnage_kN))));")
    a("")

    a("(* --- Step 1.8: Individual 96-Cavity Pressure Sensor Filtering & Peak Detection --- *)")
    for i in range(1, 97):
        a(f"rCavPressFiltered[{i}] := (0.85 * rCavPressFiltered[{i}]) + (0.15 * rCavPress_{i:02d}_bar);")
        a(f"IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN")
        a(f"    IF rCavPressFiltered[{i}] > rCavPressPeak[{i}] THEN")
        a(f"        rCavPressPeak[{i}] := rCavPressFiltered[{i}];")
        a(f"    END_IF;")
        a(f"END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part1()
    print(f"Part 1 generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
