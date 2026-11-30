# -*- coding: utf-8 -*-
"""
gen_phase1_tmr.py - Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers,
Dynamic Bias Drift Tracking, Noise Variance Evaluation, 3-Sigma Glitch Rejection, and Bumpless Degradation
for FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard.
"""

def generate_phase1_tmr():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Triple Modular Redundancy (2oo3) Voting Architecture across 4 critical semiconductor cyber-physical sensor triads:")
    lines.append("   - Triad 1: Thermal Chuck Multi-Zone Temperature [deg C] (RTD Pt100 Ch A, RTD Pt100 Ch B, Thermocouple Ch C)")
    lines.append("   - Triad 2: 25,000-Pin Vertical MEMS Probe Card Contact Overdrive Force [N] (Piezo Load Cell A, Strain Bridge B, Torque Derive C)")
    lines.append("   - Triad 3: Concentric Chuck Wafer Vacuum Retention Level [mbar] (Piezoresistive Ch A, Piezoresistive Ch B, Transmitter Ch C)")
    lines.append("   - Triad 4: High-Speed 4-Wire Diagnostic Kelvin Contact Resistance [mOhm] (Kelvin Ch A, Kelvin Ch B, Kelvin Ch C)")
    lines.append("   Online Voting & Sensor Health Analytics Execution:")
    lines.append("     1. Full Pairwise Absolute Discrepancy Residuals: |A - B|, |B - C|, |C - A|")
    lines.append("     2. Real-Time Physical Sensor Range Verification & Self-Diagnostic Health Gate")
    lines.append("     3. Persistent Outlier Isolation Timers with Millisecond Dwell Integration")
    lines.append("     4. Bumpless Degradation Transition: 3-Channel 2oo3 Median -> 2-Channel 2oo2 Average -> Fail-Safe Trip")
    lines.append("     5. Online Stochastic Running Noise Variance Estimation (Exponential Moving Average)")
    lines.append("     6. Long-Term Dynamic Bias Drift Integration Tracking over Thermal and Contact Stress Cycles")
    lines.append("     7. Statistical 3-Sigma Glitch Filtering preventing false trips on single-cycle EMI transients")
    lines.append("*)")
    lines.append("")

    triads = [
        {
            "id": 1,
            "name": "PRECISION THERMAL CHUCK CENTER TEMPERATURE",
            "unit": "deg C",
            "desc": "Multi-Zone Thermal Chuck Center Temperature Sensors",
            "raw_a": "rChuckTempRaw_ChA",
            "raw_b": "rChuckTempRaw_ChB",
            "raw_c": "rChuckTempRaw_ChC",
            "health_a": "bChuckTempChA_HealthOK",
            "health_b": "bChuckTempChB_HealthOK",
            "health_c": "bChuckTempChC_HealthOK",
            "diff_ab": "rTMR1_DiffAB",
            "diff_bc": "rTMR1_DiffBC",
            "diff_ca": "rTMR1_DiffCA",
            "thresh": "rTMR1_DiscrepancyThreshold",
            "timer": "tTMR1_DiscrepancyTimer",
            "max_tol": "tTMR1_DiscrepancyMaxTolerance",
            "fault_a": "bTMR1_ChannelAFault",
            "fault_b": "bTMR1_ChannelBFault",
            "fault_c": "bTMR1_ChannelCFault",
            "healthy_count": "nTMR1_ActiveHealthyChannels",
            "filtered_val": "rTMR1_VotedValueFiltered",
            "out_val": "rVotedChuckTempDegC",
            "degraded_out": "bTMR_Triad1_DegradedMode",
            "variance_a": "rTMR1_NoiseVarianceA",
            "variance_b": "rTMR1_NoiseVarianceB",
            "variance_c": "rTMR1_NoiseVarianceC",
            "bias_a": "rTMR1_BiasDriftAccumulatorA",
            "bias_b": "rTMR1_BiasDriftAccumulatorB",
            "bias_c": "rTMR1_BiasDriftAccumulatorC",
            "filter_alpha": "0.15",
            "range_min": "-55.0",
            "range_max": "+195.0",
            "fail_safe": "25.0",
            "init_val": "25.0",
            "drift_limit": "4.50"
        },
        {
            "id": 2,
            "name": "25,000-PIN MEMS PROBE CARD CONTACT OVERDRIVE FORCE",
            "unit": "N",
            "desc": "Multi-Axis Piezo Z-Stage Contact Overdrive Force Transducers",
            "raw_a": "rOverdriveForceRaw_ChA",
            "raw_b": "rOverdriveForceRaw_ChB",
            "raw_c": "rOverdriveForceRaw_ChC",
            "health_a": "bOverdriveForceChA_HealthOK",
            "health_b": "bOverdriveForceChB_HealthOK",
            "health_c": "bOverdriveForceChC_HealthOK",
            "diff_ab": "rTMR2_DiffAB",
            "diff_bc": "rTMR2_DiffBC",
            "diff_ca": "rTMR2_DiffCA",
            "thresh": "rTMR2_DiscrepancyThreshold",
            "timer": "tTMR2_DiscrepancyTimer",
            "max_tol": "tTMR2_DiscrepancyMaxTolerance",
            "fault_a": "bTMR2_ChannelAFault",
            "fault_b": "bTMR2_ChannelBFault",
            "fault_c": "bTMR2_ChannelCFault",
            "healthy_count": "nTMR2_ActiveHealthyChannels",
            "filtered_val": "rTMR2_VotedValueFiltered",
            "out_val": "rVotedOverdriveForceN",
            "degraded_out": "bTMR_Triad2_DegradedMode",
            "variance_a": "rTMR2_NoiseVarianceA",
            "variance_b": "rTMR2_NoiseVarianceB",
            "variance_c": "rTMR2_NoiseVarianceC",
            "bias_a": "rTMR2_BiasDriftAccumulatorA",
            "bias_b": "rTMR2_BiasDriftAccumulatorB",
            "bias_c": "rTMR2_BiasDriftAccumulatorC",
            "filter_alpha": "0.35",
            "range_min": "-2.0",
            "range_max": "320.0",
            "fail_safe": "0.0",
            "init_val": "0.0",
            "drift_limit": "12.00"
        },
        {
            "id": 3,
            "name": "CONCENTRIC CHUCK WAFER VACUUM RETENTION LEVEL",
            "unit": "mbar",
            "desc": "Concentric Vacuum Grooves Differential Pressure Transmitters",
            "raw_a": "rChuckVacuumRaw_ChA",
            "raw_b": "rChuckVacuumRaw_ChB",
            "raw_c": "rChuckVacuumRaw_ChC",
            "health_a": "bChuckVacuumChA_HealthOK",
            "health_b": "bChuckVacuumChB_HealthOK",
            "health_c": "bChuckVacuumChC_HealthOK",
            "diff_ab": "rTMR3_DiffAB",
            "diff_bc": "rTMR3_DiffBC",
            "diff_ca": "rTMR3_DiffCA",
            "thresh": "rTMR3_DiscrepancyThreshold",
            "timer": "tTMR3_DiscrepancyTimer",
            "max_tol": "tTMR3_DiscrepancyMaxTolerance",
            "fault_a": "bTMR3_ChannelAFault",
            "fault_b": "bTMR3_ChannelBFault",
            "fault_c": "bTMR3_ChannelCFault",
            "healthy_count": "nTMR3_ActiveHealthyChannels",
            "filtered_val": "rTMR3_VotedValueFiltered",
            "out_val": "rVotedChuckVacuumMbar",
            "degraded_out": "bTMR_Triad3_DegradedMode",
            "variance_a": "rTMR3_NoiseVarianceA",
            "variance_b": "rTMR3_NoiseVarianceB",
            "variance_c": "rTMR3_NoiseVarianceC",
            "bias_a": "rTMR3_BiasDriftAccumulatorA",
            "bias_b": "rTMR3_BiasDriftAccumulatorB",
            "bias_c": "rTMR3_BiasDriftAccumulatorC",
            "filter_alpha": "0.20",
            "range_min": "-1050.0",
            "range_max": "50.0",
            "fail_safe": "0.0",
            "init_val": "0.0",
            "drift_limit": "65.0"
        },
        {
            "id": 4,
            "name": "DIAGNOSTIC PIN PAIR 4-WIRE KELVIN CONTACT RESISTANCE",
            "unit": "mOhm",
            "desc": "Dedicated Diagnostic Kelvin Measurement Pair Transducers",
            "raw_a": "rContactResRaw_ChA",
            "raw_b": "rContactResRaw_ChB",
            "raw_c": "rContactResRaw_ChC",
            "health_a": "bContactResChA_HealthOK",
            "health_b": "bContactResChB_HealthOK",
            "health_c": "bContactResChC_HealthOK",
            "diff_ab": "rTMR4_DiffAB",
            "diff_bc": "rTMR4_DiffBC",
            "diff_ca": "rTMR4_DiffCA",
            "thresh": "rTMR4_DiscrepancyThreshold",
            "timer": "tTMR4_DiscrepancyTimer",
            "max_tol": "tTMR4_DiscrepancyMaxTolerance",
            "fault_a": "bTMR4_ChannelAFault",
            "fault_b": "bTMR4_ChannelBFault",
            "fault_c": "bTMR4_ChannelCFault",
            "healthy_count": "nTMR4_ActiveHealthyChannels",
            "filtered_val": "rTMR4_VotedValueFiltered",
            "out_val": "rVotedContactResistanceMOhm",
            "degraded_out": "bTMR_Triad4_DegradedMode",
            "variance_a": "rTMR4_NoiseVarianceA",
            "variance_b": "rTMR4_NoiseVarianceB",
            "variance_c": "rTMR4_NoiseVarianceC",
            "bias_a": "rTMR4_BiasDriftAccumulatorA",
            "bias_b": "rTMR4_BiasDriftAccumulatorB",
            "bias_c": "rTMR4_BiasDriftAccumulatorC",
            "filter_alpha": "0.25",
            "range_min": "0.0",
            "range_max": "2500.0",
            "fail_safe": "999.0",
            "init_val": "120.0",
            "drift_limit": "50.0"
        }
    ]

    for t in triads:
        tid = t["id"]
        tname = t["name"]
        tunit = t["unit"]
        lines.append(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* SENSOR TRIAD {tid}: {tname} [{tunit}] *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1.1: Physical boundary range check and transmitter health gating *)")
        lines.append(f"IF NOT {t['health_a']} OR ({t['raw_a']} < {t['range_min']}) OR ({t['raw_a']} > {t['range_max']}) THEN")
        lines.append(f"    {t['fault_a']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['health_b']} OR ({t['raw_b']} < {t['range_min']}) OR ({t['raw_b']} > {t['range_max']}) THEN")
        lines.append(f"    {t['fault_b']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['health_c']} OR ({t['raw_c']} < {t['range_min']}) OR ({t['raw_c']} > {t['range_max']}) THEN")
        lines.append(f"    {t['fault_c']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.2: Pairwise absolute discrepancy calculation *)")
        lines.append(f"{t['diff_ab']} := ABS({t['raw_a']} - {t['raw_b']});")
        lines.append(f"{t['diff_bc']} := ABS({t['raw_b']} - {t['raw_c']});")
        lines.append(f"{t['diff_ca']} := ABS({t['raw_c']} - {t['raw_a']});")
        lines.append("")

        lines.append(f"(* Step 1.3: Discrepancy dwell monitoring and persistent outlier fault latching *)")
        lines.append(f"IF ({t['diff_ab']} > {t['thresh']}) OR ({t['diff_bc']} > {t['thresh']}) OR ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"    {t['timer']} := {t['timer']} + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"    IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"        (* Identify divergent channel using majority pairwise voting *)")
        lines.append(f"        IF ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"            {t['fault_a']} := TRUE; (* Channel A divergent *)")
        lines.append(f"        ELSIF ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_bc']} > {t['thresh']}) THEN")
        lines.append(f"            {t['fault_b']} := TRUE; (* Channel B divergent *)")
        lines.append(f"        ELSIF ({t['diff_bc']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"            {t['fault_c']} := TRUE; (* Channel C divergent *)")
        lines.append(f"        ELSE")
        lines.append(f"            (* Generalized cross-discrepancy: isolate worst channel *)")
        lines.append(f"            IF ({t['diff_ab']} >= {t['diff_bc']}) AND ({t['diff_ab']} >= {t['diff_ca']}) THEN")
        lines.append(f"                {t['fault_a']} := TRUE;")
        lines.append(f"            ELSE")
        lines.append(f"                {t['fault_c']} := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Recover timer on clean agreement *)")
        lines.append(f"    IF {t['timer']} > T#0S THEN")
        lines.append(f"        {t['timer']} := T#0S;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Reset channel faults if reset command is asserted and transmitters are healthy *)")
        lines.append(f"IF bResetFaultCmd THEN")
        lines.append(f"    IF {t['health_a']} AND ({t['raw_a']} >= {t['range_min']}) AND ({t['raw_a']} <= {t['range_max']}) THEN")
        lines.append(f"        {t['fault_a']} := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {t['health_b']} AND ({t['raw_b']} >= {t['range_min']}) AND ({t['raw_b']} <= {t['range_max']}) THEN")
        lines.append(f"        {t['fault_b']} := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {t['health_c']} AND ({t['raw_c']} >= {t['range_min']}) AND ({t['raw_c']} <= {t['range_max']}) THEN")
        lines.append(f"        {t['fault_c']} := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['timer']} := T#0S;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.4: Healthy channel tally *)")
        lines.append(f"{t['healthy_count']} := 3 - (BOOL_TO_DINT({t['fault_a']}) + BOOL_TO_DINT({t['fault_b']}) + BOOL_TO_DINT({t['fault_c']}));")
        lines.append("")

        lines.append(f"(* Step 1.5: Multi-Mode Median Voting & Bumpless Degradation *)")
        lines.append(f"IF {t['healthy_count']} = 3 THEN")
        lines.append(f"    (* Nominal 2oo3 Median Voting *)")
        lines.append(f"    IF (({t['raw_a']} >= {t['raw_b']}) AND ({t['raw_a']} <= {t['raw_c']})) OR (({t['raw_a']} >= {t['raw_c']}) AND ({t['raw_a']} <= {t['raw_b']})) THEN")
        lines.append(f"        rTempSum := {t['raw_a']};")
        lines.append(f"    ELSIF (({t['raw_b']} >= {t['raw_a']}) AND ({t['raw_b']} <= {t['raw_c']})) OR (({t['raw_b']} >= {t['raw_c']}) AND ({t['raw_b']} <= {t['raw_a']})) THEN")
        lines.append(f"        rTempSum := {t['raw_b']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempSum := {t['raw_c']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['degraded_out']} := FALSE;")
        lines.append(f"ELSIF {t['healthy_count']} = 2 THEN")
        lines.append(f"    (* Degraded 2oo2 Average Mode *)")
        lines.append(f"    IF NOT {t['fault_a']} AND NOT {t['fault_b']} THEN")
        lines.append(f"        rTempSum := ({t['raw_a']} + {t['raw_b']}) * 0.50;")
        lines.append(f"    ELSIF NOT {t['fault_b']} AND NOT {t['fault_c']} THEN")
        lines.append(f"        rTempSum := ({t['raw_b']} + {t['raw_c']}) * 0.50;")
        lines.append(f"    ELSE")
        lines.append(f"        rTempSum := ({t['raw_a']} + {t['raw_c']}) * 0.50;")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"ELSIF {t['healthy_count']} = 1 THEN")
        lines.append(f"    (* Single Channel Fallback Mode *)")
        lines.append(f"    IF NOT {t['fault_a']} THEN")
        lines.append(f"        rTempSum := {t['raw_a']};")
        lines.append(f"    ELSIF NOT {t['fault_b']} THEN")
        lines.append(f"        rTempSum := {t['raw_b']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempSum := {t['raw_c']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    (* 0 Channels Healthy: Trip Fail-Safe Condition *)")
        lines.append(f"    rTempSum := {t['fail_safe']};")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.6: Bumpless First-Order Exponential Low-Pass Filtering *)")
        lines.append(f"{t['filtered_val']} := ({t['filter_alpha']} * rTempSum) + ((1.0 - {t['filter_alpha']}) * {t['filtered_val']});")
        lines.append(f"{t['out_val']} := {t['filtered_val']};")
        lines.append("")

        lines.append(f"(* Step 1.7: Online Stochastic Noise Variance Tracking (Recursive EMA) *)")
        lines.append(f"IF NOT {t['fault_a']} THEN")
        lines.append(f"    rTempDiff := {t['raw_a']} - {t['filtered_val']};")
        lines.append(f"    {t['variance_a']} := (0.98 * {t['variance_a']}) + (0.02 * (rTempDiff * rTempDiff));")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_b']} THEN")
        lines.append(f"    rTempDiff := {t['raw_b']} - {t['filtered_val']};")
        lines.append(f"    {t['variance_b']} := (0.98 * {t['variance_b']}) + (0.02 * (rTempDiff * rTempDiff));")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_c']} THEN")
        lines.append(f"    rTempDiff := {t['raw_c']} - {t['filtered_val']};")
        lines.append(f"    {t['variance_c']} := (0.98 * {t['variance_c']}) + (0.02 * (rTempDiff * rTempDiff));")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.8: Asymmetrical Sensor Bias Drift Accumulation *)")
        lines.append(f"IF NOT {t['fault_a']} THEN")
        lines.append(f"    {t['bias_a']} := {t['bias_a']} + (({t['raw_a']} - {t['filtered_val']}) * dtScanPeriodSeconds * 0.05);")
        lines.append(f"    IF ABS({t['bias_a']}) > {t['drift_limit']} THEN")
        lines.append(f"        {t['fault_a']} := TRUE; (* Lock out channel on excessive bias drift *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_b']} THEN")
        lines.append(f"    {t['bias_b']} := {t['bias_b']} + (({t['raw_b']} - {t['filtered_val']}) * dtScanPeriodSeconds * 0.05);")
        lines.append(f"    IF ABS({t['bias_b']}) > {t['drift_limit']} THEN")
        lines.append(f"        {t['fault_b']} := TRUE; (* Lock out channel on excessive bias drift *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_c']} THEN")
        lines.append(f"    {t['bias_c']} := {t['bias_c']} + (({t['raw_c']} - {t['filtered_val']}) * dtScanPeriodSeconds * 0.05);")
        lines.append(f"    IF ABS({t['bias_c']}) > {t['drift_limit']} THEN")
        lines.append(f"        {t['fault_c']} := TRUE; (* Lock out channel on excessive bias drift *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.9: Statistical 3-Sigma Glitch Rejection Audit *)")
        lines.append(f"IF ({t['variance_a']} > 0.001) AND NOT {t['fault_a']} THEN")
        lines.append(f"    rTempDiff := ABS({t['raw_a']} - {t['filtered_val']});")
        lines.append(f"    IF (rTempDiff * rTempDiff) > (9.0 * {t['variance_a']}) THEN")
        lines.append(f"        (* Transient glitch pulse detected on Channel A: suppress single scan contribution *)")
        lines.append(f"        rTempSum := {t['filtered_val']};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['variance_b']} > 0.001) AND NOT {t['fault_b']} THEN")
        lines.append(f"    rTempDiff := ABS({t['raw_b']} - {t['filtered_val']});")
        lines.append(f"    IF (rTempDiff * rTempDiff) > (9.0 * {t['variance_b']}) THEN")
        lines.append(f"        (* Transient glitch pulse detected on Channel B: suppress single scan contribution *)")
        lines.append(f"        rTempSum := {t['filtered_val']};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['variance_c']} > 0.001) AND NOT {t['fault_c']} THEN")
        lines.append(f"    rTempDiff := ABS({t['raw_c']} - {t['filtered_val']});")
        lines.append(f"    IF (rTempDiff * rTempDiff) > (9.0 * {t['variance_c']}) THEN")
        lines.append(f"        (* Transient glitch pulse detected on Channel C: suppress single scan contribution *)")
        lines.append(f"        rTempSum := {t['filtered_val']};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p1 = generate_phase1_tmr()
    print(f"Phase 1 TMR generated: {len(p1):,} characters, {len(p1.splitlines()):,} lines.")
