#!/usr/bin/env python3
"""
part2_tmr_voting.py — Phase 1: 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
for 4 Physical Sensor Triads with Discrepancy Timers & Bumpless Degradation.
"""

def _emit_tmr_triad(
    idx: int,
    name: str,
    unit: str,
    chA: str,
    chB: str,
    chC: str,
    min_lim: float,
    max_lim: float,
    discrep_dwell_ms: float,
    freeze_dwell_ms: float,
    freeze_eps: float,
    safe_default: float,
    extra_active_guard: str = "TRUE",
) -> list:
    p = f"rTMR{idx}"
    b = f"bTMR{idx}"
    i = f"iTMR{idx}"
    lines = []
    a = lines.append

    a(f"(* ---------------------------------------------------------------------------- *)")
    a(f"(* TMR TRIAD {idx}: {name} [{unit}] *)")
    a(f"(* Range Bounds: [{min_lim:.3f}, {max_lim:.3f}] {unit} | Discrepancy Dwell: {discrep_dwell_ms:.1f} ms *)")
    a(f"(* ---------------------------------------------------------------------------- *)")
    a(f"(* Step 1.{idx}.1: Out-of-Range & Wire-Break Validation for Channels A, B, C *)")
    a(f"IF ({chA} < {min_lim:.4f}) OR ({chA} > {max_lim:.4f}) THEN")
    a(f"    {b}_FaultChA := TRUE;")
    a(f"ELSE")
    a(f"    IF ABS({chA} - {p}_PrevA) <= {freeze_eps:.6f} THEN")
    a(f"        IF {extra_active_guard} THEN")
    a(f"            {p}_FreezeTimerA_ms := {p}_FreezeTimerA_ms + rSampleTime_ms;")
    a(f"        ELSE")
    a(f"            {p}_FreezeTimerA_ms := 0.0;")
    a(f"        END_IF;")
    a(f"    ELSE")
    a(f"        {p}_FreezeTimerA_ms := 0.0;")
    a(f"    END_IF;")
    a(f"    IF {p}_FreezeTimerA_ms >= {freeze_dwell_ms:.1f} THEN")
    a(f"        {b}_FaultChA := TRUE;")
    a(f"    END_IF;")
    a(f"END_IF;")
    a(f"{p}_PrevA := {chA};")
    a("")
    a(f"IF ({chB} < {min_lim:.4f}) OR ({chB} > {max_lim:.4f}) THEN")
    a(f"    {b}_FaultChB := TRUE;")
    a(f"ELSE")
    a(f"    IF ABS({chB} - {p}_PrevB) <= {freeze_eps:.6f} THEN")
    a(f"        IF {extra_active_guard} THEN")
    a(f"            {p}_FreezeTimerB_ms := {p}_FreezeTimerB_ms + rSampleTime_ms;")
    a(f"        ELSE")
    a(f"            {p}_FreezeTimerB_ms := 0.0;")
    a(f"        END_IF;")
    a(f"    ELSE")
    a(f"        {p}_FreezeTimerB_ms := 0.0;")
    a(f"    END_IF;")
    a(f"    IF {p}_FreezeTimerB_ms >= {freeze_dwell_ms:.1f} THEN")
    a(f"        {b}_FaultChB := TRUE;")
    a(f"    END_IF;")
    a(f"END_IF;")
    a(f"{p}_PrevB := {chB};")
    a("")
    a(f"IF ({chC} < {min_lim:.4f}) OR ({chC} > {max_lim:.4f}) THEN")
    a(f"    {b}_FaultChC := TRUE;")
    a(f"ELSE")
    a(f"    IF ABS({chC} - {p}_PrevC) <= {freeze_eps:.6f} THEN")
    a(f"        IF {extra_active_guard} THEN")
    a(f"            {p}_FreezeTimerC_ms := {p}_FreezeTimerC_ms + rSampleTime_ms;")
    a(f"        ELSE")
    a(f"            {p}_FreezeTimerC_ms := 0.0;")
    a(f"        END_IF;")
    a(f"    ELSE")
    a(f"        {p}_FreezeTimerC_ms := 0.0;")
    a(f"    END_IF;")
    a(f"    IF {p}_FreezeTimerC_ms >= {freeze_dwell_ms:.1f} THEN")
    a(f"        {b}_FaultChC := TRUE;")
    a(f"    END_IF;")
    a(f"END_IF;")
    a(f"{p}_PrevC := {chC};")
    a("")
    a(f"(* Step 1.{idx}.2: Pairwise Cross-Channel Discrepancy Detection & Debounce Timers *)")
    a(f"{p}_DeltaAB := ABS({chA} - {chB});")
    a(f"{p}_DeltaBC := ABS({chB} - {chC});")
    a(f"{p}_DeltaCA := ABS({chC} - {chA});")
    a("")
    a(f"IF {p}_DeltaAB > {p}_DiscrepLimit THEN")
    a(f"    {p}_TimerAB_ms := {p}_TimerAB_ms + rSampleTime_ms;")
    a(f"ELSE")
    a(f"    {p}_TimerAB_ms := MAX(0.0, {p}_TimerAB_ms - (2.0 * rSampleTime_ms));")
    a(f"END_IF;")
    a("")
    a(f"IF {p}_DeltaBC > {p}_DiscrepLimit THEN")
    a(f"    {p}_TimerBC_ms := {p}_TimerBC_ms + rSampleTime_ms;")
    a(f"ELSE")
    a(f"    {p}_TimerBC_ms := MAX(0.0, {p}_TimerBC_ms - (2.0 * rSampleTime_ms));")
    a(f"END_IF;")
    a("")
    a(f"IF {p}_DeltaCA > {p}_DiscrepLimit THEN")
    a(f"    {p}_TimerCA_ms := {p}_TimerCA_ms + rSampleTime_ms;")
    a(f"ELSE")
    a(f"    {p}_TimerCA_ms := MAX(0.0, {p}_TimerCA_ms - (2.0 * rSampleTime_ms));")
    a(f"END_IF;")
    a("")
    a(f"(* Step 1.{idx}.3: Fault Isolation via 2oo3 Cross-Pair Discrepancy Logic *)")
    a(f"IF ({p}_TimerAB_ms >= {discrep_dwell_ms:.1f}) AND ({p}_TimerCA_ms >= {discrep_dwell_ms:.1f}) AND ({p}_TimerBC_ms < {discrep_dwell_ms:.1f}) THEN")
    a(f"    {b}_FaultChA := TRUE;")
    a(f"END_IF;")
    a(f"IF ({p}_TimerAB_ms >= {discrep_dwell_ms:.1f}) AND ({p}_TimerBC_ms >= {discrep_dwell_ms:.1f}) AND ({p}_TimerCA_ms < {discrep_dwell_ms:.1f}) THEN")
    a(f"    {b}_FaultChB := TRUE;")
    a(f"END_IF;")
    a(f"IF ({p}_TimerBC_ms >= {discrep_dwell_ms:.1f}) AND ({p}_TimerCA_ms >= {discrep_dwell_ms:.1f}) AND ({p}_TimerAB_ms < {discrep_dwell_ms:.1f}) THEN")
    a(f"    {b}_FaultChC := TRUE;")
    a(f"END_IF;")
    a("")
    a(f"(* Operator Reset Recovery if Channel Returns Within Physical Range & Coherence *)")
    a(f"IF bCmdReset OR bCmdClear THEN")
    a(f"    IF ({chA} >= {min_lim:.4f}) AND ({chA} <= {max_lim:.4f}) THEN")
    a(f"        {b}_FaultChA := FALSE;")
    a(f"        {p}_FreezeTimerA_ms := 0.0;")
    a(f"    END_IF;")
    a(f"    IF ({chB} >= {min_lim:.4f}) AND ({chB} <= {max_lim:.4f}) THEN")
    a(f"        {b}_FaultChB := FALSE;")
    a(f"        {p}_FreezeTimerB_ms := 0.0;")
    a(f"    END_IF;")
    a(f"    IF ({chC} >= {min_lim:.4f}) AND ({chC} <= {max_lim:.4f}) THEN")
    a(f"        {b}_FaultChC := FALSE;")
    a(f"        {p}_FreezeTimerC_ms := 0.0;")
    a(f"    END_IF;")
    a(f"    {p}_TimerAB_ms := 0.0;")
    a(f"    {p}_TimerBC_ms := 0.0;")
    a(f"    {p}_TimerCA_ms := 0.0;")
    a(f"END_IF;")
    a("")
    a(f"(* Step 1.{idx}.4: Exact 2oo3 Median Voting & Bumpless Graceful Degradation *)")
    a(f"IF (NOT {b}_FaultChA) AND (NOT {b}_FaultChB) AND (NOT {b}_FaultChC) THEN")
    a(f"    {i}_VoteMode := 3; (* Full 2oo3 TMR Median Selection *)")
    a(f"    IF ({chA} <= {chB} AND {chB} <= {chC}) OR ({chC} <= {chB} AND {chB} <= {chA}) THEN")
    a(f"        {p}_ValOut := {chB};")
    a(f"    ELSIF ({chB} <= {chA} AND {chA} <= {chC}) OR ({chC} <= {chA} AND {chA} <= {chB}) THEN")
    a(f"        {p}_ValOut := {chA};")
    a(f"    ELSE")
    a(f"        {p}_ValOut := {chC};")
    a(f"    END_IF;")
    a(f"    {p}_LastGood := {p}_ValOut;")
    a(f"    {p}_HealthScore_pct := 100.0 - MIN(15.0, ({p}_DeltaAB + {p}_DeltaBC + {p}_DeltaCA) * 0.05);")
    a(f"ELSIF (NOT {b}_FaultChA) AND (NOT {b}_FaultChB) AND {b}_FaultChC THEN")
    a(f"    {i}_VoteMode := 2; (* Degraded 1oo2 AB Averaging w/ Bumpless Blend *)")
    a(f"    IF {p}_TimerAB_ms < {discrep_dwell_ms:.1f} THEN")
    a(f"        {p}_ValOut := {p}_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * ({chA} + {chB})) - {p}_LastGood);")
    a(f"        {p}_LastGood := {p}_ValOut;")
    a(f"        {p}_HealthScore_pct := 66.7;")
    a(f"    ELSE")
    a(f"        {i}_VoteMode := 0;")
    a(f"        {p}_ValOut := {p}_LastGood;")
    a(f"        {p}_HealthScore_pct := 0.0;")
    a(f"    END_IF;")
    a(f"ELSIF (NOT {b}_FaultChB) AND (NOT {b}_FaultChC) AND {b}_FaultChA THEN")
    a(f"    {i}_VoteMode := 2; (* Degraded 1oo2 BC Averaging w/ Bumpless Blend *)")
    a(f"    IF {p}_TimerBC_ms < {discrep_dwell_ms:.1f} THEN")
    a(f"        {p}_ValOut := {p}_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * ({chB} + {chC})) - {p}_LastGood);")
    a(f"        {p}_LastGood := {p}_ValOut;")
    a(f"        {p}_HealthScore_pct := 66.7;")
    a(f"    ELSE")
    a(f"        {i}_VoteMode := 0;")
    a(f"        {p}_ValOut := {p}_LastGood;")
    a(f"        {p}_HealthScore_pct := 0.0;")
    a(f"    END_IF;")
    a(f"ELSIF (NOT {b}_FaultChA) AND (NOT {b}_FaultChC) AND {b}_FaultChB THEN")
    a(f"    {i}_VoteMode := 2; (* Degraded 1oo2 AC Averaging w/ Bumpless Blend *)")
    a(f"    IF {p}_TimerCA_ms < {discrep_dwell_ms:.1f} THEN")
    a(f"        {p}_ValOut := {p}_LastGood + rTMR_DegradeBlendAlpha * ((0.5 * ({chA} + {chC})) - {p}_LastGood);")
    a(f"        {p}_LastGood := {p}_ValOut;")
    a(f"        {p}_HealthScore_pct := 66.7;")
    a(f"    ELSE")
    a(f"        {i}_VoteMode := 0;")
    a(f"        {p}_ValOut := {p}_LastGood;")
    a(f"        {p}_HealthScore_pct := 0.0;")
    a(f"    END_IF;")
    a(f"ELSIF (NOT {b}_FaultChA) AND {b}_FaultChB AND {b}_FaultChC THEN")
    a(f"    {i}_VoteMode := 1; (* Degraded 1oo1 Channel A Only *)")
    a(f"    {p}_ValOut := {p}_LastGood + rTMR_DegradeBlendAlpha * ({chA} - {p}_LastGood);")
    a(f"    {p}_LastGood := {p}_ValOut;")
    a(f"    {p}_HealthScore_pct := 33.3;")
    a(f"ELSIF {b}_FaultChA AND (NOT {b}_FaultChB) AND {b}_FaultChC THEN")
    a(f"    {i}_VoteMode := 1; (* Degraded 1oo1 Channel B Only *)")
    a(f"    {p}_ValOut := {p}_LastGood + rTMR_DegradeBlendAlpha * ({chB} - {p}_LastGood);")
    a(f"    {p}_LastGood := {p}_ValOut;")
    a(f"    {p}_HealthScore_pct := 33.3;")
    a(f"ELSIF {b}_FaultChA AND {b}_FaultChB AND (NOT {b}_FaultChC) THEN")
    a(f"    {i}_VoteMode := 1; (* Degraded 1oo1 Channel C Only *)")
    a(f"    {p}_ValOut := {p}_LastGood + rTMR_DegradeBlendAlpha * ({chC} - {p}_LastGood);")
    a(f"    {p}_LastGood := {p}_ValOut;")
    a(f"    {p}_HealthScore_pct := 33.3;")
    a(f"ELSE")
    a(f"    {i}_VoteMode := 0; (* Complete Triad Loss - Fail-Safe Hold *)")
    a(f"    IF {p}_LastGood > {min_lim:.4f} THEN")
    a(f"        {p}_ValOut := {p}_LastGood;")
    a(f"    ELSE")
    a(f"        {p}_ValOut := {safe_default:.4f};")
    a(f"    END_IF;")
    a(f"    {p}_HealthScore_pct := 0.0;")
    a(f"END_IF;")
    a("")
    return lines

def generate_part2() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)")
    a("(*          & BUMPLESS DEGRADATION ACROSS 4 CRITICAL CTP SENSOR TRIADS          *)")
    a("(* ============================================================================ *)")
    a("")
    lines.extend(_emit_tmr_triad(
        idx=1,
        name="Pneumatic Cell Terminal Clamping Force LVDT",
        unit="kN",
        chA="rClamp_ForceChA_kN",
        chB="rClamp_ForceChB_kN",
        chC="rClamp_ForceChC_kN",
        min_lim=0.0,
        max_lim=5.0,
        discrep_dwell_ms=40.0,
        freeze_dwell_ms=1500.0,
        freeze_eps=0.0001,
        safe_default=0.0,
        extra_active_guard="bCmdClamp_EngageSolenoid",
    ))
    lines.extend(_emit_tmr_triad(
        idx=2,
        name="Coaxial OCT Keyhole Vapor Capillary Depth Profiler (< 10 um)",
        unit="um",
        chA="rOCT_KeyholeDepthChA_um",
        chB="rOCT_KeyholeDepthChB_um",
        chC="rOCT_KeyholeDepthChC_um",
        min_lim=-50.0,
        max_lim=3500.0,
        discrep_dwell_ms=15.0,
        freeze_dwell_ms=250.0,
        freeze_eps=0.05,
        safe_default=0.0,
        extra_active_guard="bLaserEmissionActive",
    ))
    lines.extend(_emit_tmr_triad(
        idx=3,
        name="Multi-Channel Coaxial High-Speed Melt Pool IR Pyrometer",
        unit="deg C",
        chA="rPyro_MeltTempChA_degC",
        chB="rPyro_MeltTempChB_degC",
        chC="rPyro_MeltTempChC_degC",
        min_lim=10.0,
        max_lim=3200.0,
        discrep_dwell_ms=20.0,
        freeze_dwell_ms=300.0,
        freeze_eps=0.1,
        safe_default=25.0,
        extra_active_guard="bLaserEmissionActive",
    ))
    lines.extend(_emit_tmr_triad(
        idx=4,
        name="Pneumatic Clamping Manifold Supply Pressure",
        unit="bar",
        chA="rClamp_PressChA_bar",
        chB="rClamp_PressChB_bar",
        chC="rClamp_PressChC_bar",
        min_lim=0.0,
        max_lim=12.0,
        discrep_dwell_ms=50.0,
        freeze_dwell_ms=2000.0,
        freeze_eps=0.001,
        safe_default=0.0,
        extra_active_guard="bCmdClamp_EngageSolenoid",
    ))
    a("(* Map Voted Outputs to External Diagnostics & State-Space Measurement Vector *)")
    a("rVotedClampForce_kN := rTMR1_ValOut;")
    a("rVotedClampPress_bar := rTMR4_ValOut;")
    a("rY_Meas_1 := rTMR2_ValOut; (* Voted OCT Keyhole Depth [um] *)")
    a("rY_Meas_2 := rTMR3_ValOut; (* Voted Melt Pool Temp [deg C] *)")
    a("rY_Meas_3 := rTMR1_ValOut; (* Voted LVDT Clamp Force [kN] *)")
    a("rY_Meas_4 := (rCoverGlassTemp_degC - 25.0) * 1.45 + (rCoverGlassScatter_pct * 2.10); (* Cover-glass thermal focal drift [um] *)")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part2()
    print(f"Part 2 length: {len(s):,} chars")
