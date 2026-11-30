#!/usr/bin/env python3
"""
scratch/canfiller/p2_tmr.py
Generates Phase 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
with Pairwise Discrepancy Integration Timers, Bumpless Degradation, and Rate-of-Change Filtering.
Covers 5 critical sensor triads: Bowl Pressure, Bowl Level, CO2 Supply, Product Temp, Dissolved O2.
"""

def generate_triad_st(
    name: str,
    unit: str,
    chA: str, chB: str, chC: str,
    voted_out: str, filtered_var: str,
    tol_var: str, tol_val: float,
    timer_AB: str, timer_BC: str, timer_CA: str,
    fail_A: str, fail_B: str, fail_C: str,
    degraded_flag: str, critical_flag: str,
    alarm_word: str, alarm_bit_degraded: int, alarm_bit_critical: int,
    filter_alpha: float, max_slew_rate: float
) -> str:
    lines = []
    lines.append(f"(* ========================================================================= *)")
    lines.append(f"(* 2oo3 TMR SENSOR TRIAD: {name.upper()} [{unit}] *)")
    lines.append(f"(* ========================================================================= *)")
    lines.append(f"(* Step 1: Calculate instantaneous pairwise absolute discrepancies *)")
    lines.append(f"rTempCalc1 := ABS({chA} - {chB}); (* Pairwise discrepancy |ChA - ChB| *)")
    lines.append(f"rTempCalc2 := ABS({chB} - {chC}); (* Pairwise discrepancy |ChB - ChC| *)")
    lines.append(f"rTempCalc3 := ABS({chC} - {chA}); (* Pairwise discrepancy |ChC - ChA| *)")
    lines.append("")
    lines.append(f"(* Step 2: Rate of change (slew) sanity verification on raw channels *)")
    lines.append(f"IF (ABS({chA} - {filtered_var}) / rDeltaT_sec) > {max_slew_rate:.2f} THEN")
    lines.append(f"    (* Excessive rate of change detected on Channel A: suppress single scan spike *)")
    lines.append(f"    rTempCalc1 := rTempCalc1 + ({tol_var} * 0.50);")
    lines.append(f"END_IF;")
    lines.append(f"IF (ABS({chB} - {filtered_var}) / rDeltaT_sec) > {max_slew_rate:.2f} THEN")
    lines.append(f"    (* Excessive rate of change detected on Channel B: suppress single scan spike *)")
    lines.append(f"    rTempCalc2 := rTempCalc2 + ({tol_var} * 0.50);")
    lines.append(f"END_IF;")
    lines.append(f"IF (ABS({chC} - {filtered_var}) / rDeltaT_sec) > {max_slew_rate:.2f} THEN")
    lines.append(f"    (* Excessive rate of change detected on Channel C: suppress single scan spike *)")
    lines.append(f"    rTempCalc3 := rTempCalc3 + ({tol_var} * 0.50);")
    lines.append(f"END_IF;")
    lines.append("")
    lines.append(f"(* Step 3: Leaky integrator discrepancy timers for debounce qualification *)")
    lines.append(f"IF rTempCalc1 > {tol_var} THEN")
    lines.append(f"    {timer_AB} := {timer_AB} + rDeltaT_sec;")
    lines.append(f"ELSE")
    lines.append(f"    {timer_AB} := MAX(0.0, {timer_AB} - (rDeltaT_sec * 2.0));")
    lines.append(f"END_IF;")
    lines.append("")
    lines.append(f"IF rTempCalc2 > {tol_var} THEN")
    lines.append(f"    {timer_BC} := {timer_BC} + rDeltaT_sec;")
    lines.append(f"ELSE")
    lines.append(f"    {timer_BC} := MAX(0.0, {timer_BC} - (rDeltaT_sec * 2.0));")
    lines.append(f"END_IF;")
    lines.append("")
    lines.append(f"IF rTempCalc3 > {tol_var} THEN")
    lines.append(f"    {timer_CA} := {timer_CA} + rDeltaT_sec;")
    lines.append(f"ELSE")
    lines.append(f"    {timer_CA} := MAX(0.0, {timer_CA} - (rDeltaT_sec * 2.0));")
    lines.append(f"END_IF;")
    lines.append("")
    lines.append(f"(* Step 4: Individual channel fault isolation via Boolean coincidence *)")
    lines.append(f"{fail_A} := ({timer_AB} >= rTMR_DiscrepTime_sec) AND ({timer_CA} >= rTMR_DiscrepTime_sec);")
    lines.append(f"{fail_B} := ({timer_AB} >= rTMR_DiscrepTime_sec) AND ({timer_BC} >= rTMR_DiscrepTime_sec);")
    lines.append(f"{fail_C} := ({timer_BC} >= rTMR_DiscrepTime_sec) AND ({timer_CA} >= rTMR_DiscrepTime_sec);")
    lines.append("")
    lines.append(f"(* Step 5: 2oo3 Voting Arbitration & Bumpless Degradation Logic *)")
    lines.append(f"IF NOT {fail_A} AND NOT {fail_B} AND NOT {fail_C} THEN")
    lines.append(f"    (* Nominal 2oo3 Mode: All three channels healthy -> Select mathematical median *)")
    lines.append(f"    {degraded_flag} := FALSE;")
    lines.append(f"    {critical_flag} := FALSE;")
    lines.append(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} >= {chC}) AND ({chA} <= {chB})) THEN")
    lines.append(f"        {voted_out} := {chA};")
    lines.append(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} >= {chC}) AND ({chB} <= {chA})) THEN")
    lines.append(f"        {voted_out} := {chB};")
    lines.append(f"    ELSE")
    lines.append(f"        {voted_out} := {chC};")
    lines.append(f"    END_IF;")
    lines.append(f"ELSIF {fail_A} AND NOT {fail_B} AND NOT {fail_C} THEN")
    lines.append(f"    (* Degraded 1oo2 Mode: Channel A failed -> Arithmetic mean of Channel B and C *)")
    lines.append(f"    {degraded_flag} := TRUE;")
    lines.append(f"    {critical_flag} := FALSE;")
    lines.append(f"    {voted_out} := ({chB} + {chC}) * 0.50;")
    lines.append(f"    {alarm_word} := {alarm_word} OR 16#{1 << alarm_bit_degraded:08X};")
    lines.append(f"ELSIF {fail_B} AND NOT {fail_A} AND NOT {fail_C} THEN")
    lines.append(f"    (* Degraded 1oo2 Mode: Channel B failed -> Arithmetic mean of Channel A and C *)")
    lines.append(f"    {degraded_flag} := TRUE;")
    lines.append(f"    {critical_flag} := FALSE;")
    lines.append(f"    {voted_out} := ({chA} + {chC}) * 0.50;")
    lines.append(f"    {alarm_word} := {alarm_word} OR 16#{1 << alarm_bit_degraded:08X};")
    lines.append(f"ELSIF {fail_C} AND NOT {fail_A} AND NOT {fail_B} THEN")
    lines.append(f"    (* Degraded 1oo2 Mode: Channel C failed -> Arithmetic mean of Channel A and B *)")
    lines.append(f"    {degraded_flag} := TRUE;")
    lines.append(f"    {critical_flag} := FALSE;")
    lines.append(f"    {voted_out} := ({chA} + {chB}) * 0.50;")
    lines.append(f"    {alarm_word} := {alarm_word} OR 16#{1 << alarm_bit_degraded:08X};")
    lines.append(f"ELSE")
    lines.append(f"    (* Critical 0oo3 Mode: Multiple channels in disagreement -> Freeze last valid value *)")
    lines.append(f"    {degraded_flag} := FALSE;")
    lines.append(f"    {critical_flag} := TRUE;")
    lines.append(f"    {voted_out} := {filtered_var};")
    lines.append(f"    {alarm_word} := {alarm_word} OR 16#{1 << alarm_bit_critical:08X};")
    lines.append(f"    bError := TRUE;")
    lines.append(f"END_IF;")
    lines.append("")
    lines.append(f"(* Step 6: First-Order Low-Pass Bumpless Lag Filter *)")
    lines.append(f"{filtered_var} := {filtered_var} + ({filter_alpha:.4f} * ({voted_out} - {filtered_var}));")
    lines.append("")
    return "\n".join(lines)

def generate_phase2_tmr() -> str:
    parts = []
    parts.append("(* ========================================================================= *)")
    parts.append("(* PHASE 1 & 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & DISCREPANCY TIMERS    *)")
    parts.append("(* Reference: IEC 61508 SIL 3 Architecture / IEC 61131-3 Redundancy Model   *)")
    parts.append("(* ========================================================================= *)")
    parts.append("")
    
    # 1. Bowl Pressure
    parts.append(generate_triad_st(
        name="Isobaric Product Bowl Pressure",
        unit="bar",
        chA="rBowlPress_ChA", chB="rBowlPress_ChB", chC="rBowlPress_ChC",
        voted_out="rBowlPress_Voted", filtered_var="rBowlPress_Filtered",
        tol_var="rTMR_DevTol_BowlPress", tol_val=0.25,
        timer_AB="rTMR_Timer_BowlPress_AB", timer_BC="rTMR_Timer_BowlPress_BC", timer_CA="rTMR_Timer_BowlPress_CA",
        fail_A="bTMR_Fail_BowlPress_ChA", fail_B="bTMR_Fail_BowlPress_ChB", fail_C="bTMR_Fail_BowlPress_ChC",
        degraded_flag="bTMR_Degraded_BowlPress", critical_flag="bTMR_Critical_BowlPress",
        alarm_word="dwAlarmWord3", alarm_bit_degraded=0, alarm_bit_critical=1,
        filter_alpha=0.1500, max_slew_rate=25.0
    ))

    # 2. Bowl Liquid Level
    parts.append(generate_triad_st(
        name="Product Bowl Liquid Level",
        unit="mm",
        chA="rBowlLevel_ChA", chB="rBowlLevel_ChB", chC="rBowlLevel_ChC",
        voted_out="rBowlLevel_Voted", filtered_var="rBowlLevel_Filtered",
        tol_var="rTMR_DevTol_BowlLevel", tol_val=35.0,
        timer_AB="rTMR_Timer_BowlLevel_AB", timer_BC="rTMR_Timer_BowlLevel_BC", timer_CA="rTMR_Timer_BowlLevel_CA",
        fail_A="bTMR_Fail_BowlLevel_ChA", fail_B="bTMR_Fail_BowlLevel_ChB", fail_C="bTMR_Fail_BowlLevel_ChC",
        degraded_flag="bTMR_Degraded_BowlLevel", critical_flag="bTMR_Critical_BowlLevel",
        alarm_word="dwAlarmWord3", alarm_bit_degraded=2, alarm_bit_critical=3,
        filter_alpha=0.1200, max_slew_rate=300.0
    ))

    # 3. CO2 Supply Manifold Pressure
    parts.append(generate_triad_st(
        name="CO2 Supply Manifold Pressure",
        unit="bar",
        chA="rCO2SupplyPress_ChA", chB="rCO2SupplyPress_ChB", chC="rCO2SupplyPress_ChC",
        voted_out="rCO2SupplyPress_Voted", filtered_var="rCO2Supply_Filtered",
        tol_var="rTMR_DevTol_CO2Supply", tol_val=0.40,
        timer_AB="rTMR_Timer_CO2Supply_AB", timer_BC="rTMR_Timer_CO2Supply_BC", timer_CA="rTMR_Timer_CO2Supply_CA",
        fail_A="bTMR_Fail_CO2Supply_ChA", fail_B="bTMR_Fail_CO2Supply_ChB", fail_C="bTMR_Fail_CO2Supply_ChC",
        degraded_flag="bTMR_Degraded_CO2Supply", critical_flag="bTMR_Critical_CO2Supply",
        alarm_word="dwAlarmWord3", alarm_bit_degraded=4, alarm_bit_critical=5,
        filter_alpha=0.2000, max_slew_rate=40.0
    ))

    # 4. Beverage Product Feed Temperature
    parts.append(generate_triad_st(
        name="Beverage Liquid Infeed Temperature",
        unit="deg C",
        chA="rFeedTemp_ChA", chB="rFeedTemp_ChB", chC="rFeedTemp_ChC",
        voted_out="rFeedTemp_Voted", filtered_var="rFeedTemp_Filtered",
        tol_var="rTMR_DevTol_FeedTemp", tol_val=0.80,
        timer_AB="rTMR_Timer_FeedTemp_AB", timer_BC="rTMR_Timer_FeedTemp_BC", timer_CA="rTMR_Timer_FeedTemp_CA",
        fail_A="bTMR_Fail_FeedTemp_ChA", fail_B="bTMR_Fail_FeedTemp_ChB", fail_C="bTMR_Fail_FeedTemp_ChC",
        degraded_flag="bTMR_Degraded_FeedTemp", critical_flag="bTMR_Critical_FeedTemp",
        alarm_word="dwAlarmWord3", alarm_bit_degraded=6, alarm_bit_critical=7,
        filter_alpha=0.0800, max_slew_rate=5.0
    ))

    # 5. Dissolved Oxygen DO in Header
    parts.append(generate_triad_st(
        name="Dissolved Oxygen (DO) Concentration",
        unit="ppb",
        chA="rDissolvedO2_ChA", chB="rDissolvedO2_ChB", chC="rDissolvedO2_ChC",
        voted_out="rDissolvedO2_Voted", filtered_var="rDissolvedO2_Filtered",
        tol_var="rTMR_DevTol_DissolvedO2", tol_val=5.0,
        timer_AB="rTMR_Timer_DissolvedO2_AB", timer_BC="rTMR_Timer_DissolvedO2_BC", timer_CA="rTMR_Timer_DissolvedO2_CA",
        fail_A="bTMR_Fail_DissolvedO2_ChA", fail_B="bTMR_Fail_DissolvedO2_ChB", fail_C="bTMR_Fail_DissolvedO2_ChC",
        degraded_flag="bTMR_Degraded_DissolvedO2", critical_flag="bTMR_Critical_DissolvedO2",
        alarm_word="dwAlarmWord3", alarm_bit_degraded=8, alarm_bit_critical=9,
        filter_alpha=0.1000, max_slew_rate=15.0
    ))

    return "\n".join(parts)

if __name__ == "__main__":
    code = generate_phase2_tmr()
    print(f"Phase 2 Code Generated: {len(code):,} chars, {len(code.splitlines())} lines")
