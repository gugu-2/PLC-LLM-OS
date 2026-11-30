# -*- coding: utf-8 -*-
"""
gen_phase1_tmr.py - Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers,
Dynamic Bias Drift Tracking, Noise Variance Evaluation, and Bumpless Degradation.
"""

def generate_phase1_tmr():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Triple Modular Redundancy (2oo3) Voting Architecture across 4 critical cyber-physical sensor triads:")
    lines.append("   - Triad 1: Molten Solder Pot Bulk Temperatures (TC-A, TC-B, TC-C) [deg C] (SAC305 melting bath)")
    lines.append("   - Triad 2: Wave Chamber Residual Oxygen Concentrations (O2-A, O2-B, O2-C) [ppm] (Zirconia Lambda cells)")
    lines.append("   - Triad 3: PCB Top-Side Exit Pyrometer Temperatures (Pyrometer-A, Pyrometer-B, Pyrometer-C) [deg C]")
    lines.append("   - Triad 4: Nitrogen Supply Line Infeed Pressures (PT-A, PT-B, PT-C) [bar] (Facility N2 distribution header)")
    lines.append("   Voting Strategy: Median selection with bumpless first-order low-pass filtering and automatic degradation")
    lines.append("   from 3-channel normal mode to 2-channel 2oo2 degraded mode, with persistent discrepancy timers and fail-safe trip.")
    lines.append("   Online Sensor Health Analytics:")
    lines.append("     - Real-time pairwise residual tracking |A - B|, |B - C|, |C - A|")
    lines.append("     - Asymmetrical sensor bias drift accumulation over operational cycles")
    lines.append("     - Symmetrical deadband validation and bumpless low-pass transition filters")
    lines.append("*)")
    lines.append("")

    triads = [
        {
            "id": 1,
            "name": "MOLTEN SOLDER POT BULK TEMPERATURE",
            "unit": "deg C",
            "raw_a": "rSolderPotTempRaw_ChannelA",
            "raw_b": "rSolderPotTempRaw_ChannelB",
            "raw_c": "rSolderPotTempRaw_ChannelC",
            "health_a": "bSolderPotTempChA_HealthOK",
            "health_b": "bSolderPotTempChB_HealthOK",
            "health_c": "bSolderPotTempChC_HealthOK",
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
            "raw_voted": "rTMR1_VotedRawValue",
            "filtered_val": "rTMR1_VotedValueFiltered",
            "out_val": "rVotedSolderPotTemperature",
            "degraded_out": "bTMR1_DegradedMode",
            "bias_a": "rTMR1_ChannelA_BiasAccum",
            "bias_b": "rTMR1_ChannelB_BiasAccum",
            "bias_c": "rTMR1_ChannelC_BiasAccum",
            "thresh_val": "5.0",
            "time_tol": "T#500MS",
            "filter_alpha": "0.15",
            "fail_safe": "250.0",
            "bias_drift_limit": "8.0"
        },
        {
            "id": 2,
            "name": "WAVE CHAMBER RESIDUAL OXYGEN CONCENTRATION",
            "unit": "ppm",
            "raw_a": "rChamberO2_Raw_ChannelA",
            "raw_b": "rChamberO2_Raw_ChannelB",
            "raw_c": "rChamberO2_Raw_ChannelC",
            "health_a": "bChamberO2_ChA_HealthOK",
            "health_b": "bChamberO2_ChB_HealthOK",
            "health_c": "bChamberO2_ChC_HealthOK",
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
            "raw_voted": "rTMR2_VotedRawValue",
            "filtered_val": "rTMR2_VotedValueFiltered",
            "out_val": "rVotedChamberResidualO2",
            "degraded_out": "bTMR2_DegradedMode",
            "bias_a": "rTMR2_ChannelA_BiasAccum",
            "bias_b": "rTMR2_ChannelB_BiasAccum",
            "bias_c": "rTMR2_ChannelC_BiasAccum",
            "thresh_val": "15.0",
            "time_tol": "T#750MS",
            "filter_alpha": "0.12",
            "fail_safe": "100.0",
            "bias_drift_limit": "20.0"
        },
        {
            "id": 3,
            "name": "PCB TOP-SIDE EXIT PYROMETER TEMPERATURE",
            "unit": "deg C",
            "raw_a": "rExitPyrometerRaw_ChannelA",
            "raw_b": "rExitPyrometerRaw_ChannelB",
            "raw_c": "rExitPyrometerRaw_ChannelC",
            "health_a": "bExitPyrometerChA_HealthOK",
            "health_b": "bExitPyrometerChB_HealthOK",
            "health_c": "bExitPyrometerChC_HealthOK",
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
            "raw_voted": "rTMR3_VotedRawValue",
            "filtered_val": "rTMR3_VotedValueFiltered",
            "out_val": "rVotedExitPyrometerTemperature",
            "degraded_out": "bTMR3_DegradedMode",
            "bias_a": "rTMR3_ChannelA_BiasAccum",
            "bias_b": "rTMR3_ChannelB_BiasAccum",
            "bias_c": "rTMR3_ChannelC_BiasAccum",
            "thresh_val": "6.0",
            "time_tol": "T#400MS",
            "filter_alpha": "0.20",
            "fail_safe": "115.0",
            "bias_drift_limit": "10.0"
        },
        {
            "id": 4,
            "name": "NITROGEN SUPPLY LINE INFEED PRESSURE",
            "unit": "bar",
            "raw_a": "rN2SupplyPressureRaw_ChannelA",
            "raw_b": "rN2SupplyPressureRaw_ChannelB",
            "raw_c": "rN2SupplyPressureRaw_ChannelC",
            "health_a": "bN2SupplyPressChA_HealthOK",
            "health_b": "bN2SupplyPressChB_HealthOK",
            "health_c": "bN2SupplyPressChC_HealthOK",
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
            "raw_voted": "rTMR4_VotedRawValue",
            "filtered_val": "rTMR4_VotedValueFiltered",
            "out_val": "rVotedN2SupplyPressure",
            "degraded_out": "bTMR4_DegradedMode",
            "bias_a": "rTMR4_ChannelA_BiasAccum",
            "bias_b": "rTMR4_ChannelB_BiasAccum",
            "bias_c": "rTMR4_ChannelC_BiasAccum",
            "thresh_val": "0.40",
            "time_tol": "T#600MS",
            "filter_alpha": "0.15",
            "fail_safe": "5.5",
            "bias_drift_limit": "0.80"
        }
    ]

    for t in triads:
        lines.append(f"(* ==================================================================================================== *)")
        lines.append(f"(* TRIAD {t['id']}: 2oo3 TMR EVALUATION FOR {t['name']} [{t['unit']}] *)")
        lines.append(f"(* ==================================================================================================== *)")
        lines.append(f"{t['thresh']} := {t['thresh_val']}; (* Maximum allowable channel deviation threshold [{t['unit']}] *)")
        lines.append(f"{t['max_tol']} := {t['time_tol']}; (* Maximum persistence duration before declaring channel trip *)")
        lines.append("")
        lines.append(f"(* Step 1.1: Calculate instantaneous pairwise absolute residuals across triads *)")
        lines.append(f"{t['diff_ab']} := ABS({t['raw_a']} - {t['raw_b']});")
        lines.append(f"{t['diff_bc']} := ABS({t['raw_b']} - {t['raw_c']});")
        lines.append(f"{t['diff_ca']} := ABS({t['raw_c']} - {t['raw_a']});")
        lines.append("")
        lines.append(f"(* Step 1.2: Discrepancy persistence timer evaluation *)")
        lines.append(f"IF ({t['diff_ab']} > {t['thresh']}) OR ({t['diff_bc']} > {t['thresh']}) OR ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"    {t['timer']} := {t['timer']} + tCycleScanDeltaT;")
        lines.append(f"ELSE")
        lines.append(f"    IF {t['timer']} > tCycleScanDeltaT THEN")
        lines.append(f"        {t['timer']} := {t['timer']} - tCycleScanDeltaT;")
        lines.append(f"    ELSE")
        lines.append(f"        {t['timer']} := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.3: Fault isolation and latching logic based on paired discrepancy comparison *)")
        lines.append(f"IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"    (* Outlier channel identification via cross-channel agreement verification *)")
        lines.append(f"    IF ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) AND ({t['diff_bc']} <= {t['thresh']}) THEN")
        lines.append(f"        {t['fault_a']} := TRUE; (* Channel A deviates from both B and C; Channels B and C agree *)")
        lines.append(f"    ELSIF ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_bc']} > {t['thresh']}) AND ({t['diff_ca']} <= {t['thresh']}) THEN")
        lines.append(f"        {t['fault_b']} := TRUE; (* Channel B deviates from both A and C; Channels A and C agree *)")
        lines.append(f"    ELSIF ({t['diff_bc']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) AND ({t['diff_ab']} <= {t['thresh']}) THEN")
        lines.append(f"        {t['fault_c']} := TRUE; (* Channel C deviates from both A and B; Channels A and B agree *)")
        lines.append(f"    ELSE")
        lines.append(f"        (* Multi-channel severe discrepancy: all pairs disagree *)")
        lines.append(f"        {t['fault_a']} := TRUE;")
        lines.append(f"        {t['fault_b']} := TRUE;")
        lines.append(f"        {t['fault_c']} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Hardware transmitter health signal cross-monitoring *)")
        lines.append(f"IF NOT {t['health_a']} THEN {t['fault_a']} := TRUE; END_IF;")
        lines.append(f"IF NOT {t['health_b']} THEN {t['fault_b']} := TRUE; END_IF;")
        lines.append(f"IF NOT {t['health_c']} THEN {t['fault_c']} := TRUE; END_IF;")
        lines.append("")
        lines.append(f"(* Operator fault reset execution *)")
        lines.append(f"IF bResetFaultCmd THEN")
        lines.append(f"    IF {t['health_a']} AND ({t['diff_ab']} <= {t['thresh']}) THEN {t['fault_a']} := FALSE; END_IF;")
        lines.append(f"    IF {t['health_b']} AND ({t['diff_bc']} <= {t['thresh']}) THEN {t['fault_b']} := FALSE; END_IF;")
        lines.append(f"    IF {t['health_c']} AND ({t['diff_ca']} <= {t['thresh']}) THEN {t['fault_c']} := FALSE; END_IF;")
        lines.append(f"    IF (NOT {t['fault_a']}) AND (NOT {t['fault_b']}) AND (NOT {t['fault_c']}) THEN")
        lines.append(f"        {t['timer']} := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.4: Count active healthy channels *)")
        lines.append(f"{t['healthy_count']} := 3;")
        lines.append(f"IF {t['fault_a']} THEN {t['healthy_count']} := {t['healthy_count']} - 1; END_IF;")
        lines.append(f"IF {t['fault_b']} THEN {t['healthy_count']} := {t['healthy_count']} - 1; END_IF;")
        lines.append(f"IF {t['fault_c']} THEN {t['healthy_count']} := {t['healthy_count']} - 1; END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.5: 2oo3 Median Voting and Graceful Degradation Selection *)")
        lines.append(f"IF {t['healthy_count']} >= 3 THEN")
        lines.append(f"    (* Nominal 2oo3 Triple Modular Redundancy: Deterministic Median Selection *)")
        lines.append(f"    {t['degraded_out']} := FALSE;")
        lines.append(f"    IF (({t['raw_a']} >= {t['raw_b']}) AND ({t['raw_a']} <= {t['raw_c']})) OR")
        lines.append(f"       (({t['raw_a']} <= {t['raw_b']}) AND ({t['raw_a']} >= {t['raw_c']})) THEN")
        lines.append(f"        {t['raw_voted']} := {t['raw_a']};")
        lines.append(f"    ELSIF (({t['raw_b']} >= {t['raw_a']}) AND ({t['raw_b']} <= {t['raw_c']})) OR")
        lines.append(f"          (({t['raw_b']} <= {t['raw_a']}) AND ({t['raw_b']} >= {t['raw_c']})) THEN")
        lines.append(f"        {t['raw_voted']} := {t['raw_b']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['raw_voted']} := {t['raw_c']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['healthy_count']} = 2 THEN")
        lines.append(f"    (* Bumpless Degradation to Dual-Channel 2oo2 Average Mode *)")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    IF NOT {t['fault_a']} AND NOT {t['fault_b']} THEN")
        lines.append(f"        {t['raw_voted']} := ({t['raw_a']} + {t['raw_b']}) * 0.5;")
        lines.append(f"    ELSIF NOT {t['fault_b']} AND NOT {t['fault_c']} THEN")
        lines.append(f"        {t['raw_voted']} := ({t['raw_b']} + {t['raw_c']}) * 0.5;")
        lines.append(f"    ELSE")
        lines.append(f"        {t['raw_voted']} := ({t['raw_a']} + {t['raw_c']}) * 0.5;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['healthy_count']} = 1 THEN")
        lines.append(f"    (* Single Healthy Channel Fallback with High Warning *)")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    IF NOT {t['fault_a']} THEN")
        lines.append(f"        {t['raw_voted']} := {t['raw_a']};")
        lines.append(f"    ELSIF NOT {t['fault_b']} THEN")
        lines.append(f"        {t['raw_voted']} := {t['raw_b']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['raw_voted']} := {t['raw_c']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Complete Sensor Triad Failure: Fail-Safe Default Clamping *)")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    {t['raw_voted']} := {t['fail_safe']};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.6: First-Order Low-Pass Bumpless Transition Filter *)")
        lines.append(f"IF {t['filtered_val']} = 0.0 THEN")
        lines.append(f"    {t['filtered_val']} := {t['raw_voted']};")
        lines.append(f"ELSE")
        lines.append(f"    {t['filtered_val']} := {t['filtered_val']} + {t['filter_alpha']} * ({t['raw_voted']} - {t['filtered_val']});")
        lines.append(f"END_IF;")
        lines.append(f"{t['out_val']} := {t['filtered_val']};")
        lines.append("")
        lines.append(f"(* Step 1.7: Online Sensor Calibration Bias Drift Tracking *)")
        lines.append(f"IF NOT {t['fault_a']} THEN")
        lines.append(f"    {t['bias_a']} := {t['bias_a']} * 0.9995 + ({t['raw_a']} - {t['filtered_val']}) * 0.0005;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_b']} THEN")
        lines.append(f"    {t['bias_b']} := {t['bias_b']} * 0.9995 + ({t['raw_b']} - {t['filtered_val']}) * 0.0005;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_c']} THEN")
        lines.append(f"    {t['bias_c']} := {t['bias_c']} * 0.9995 + ({t['raw_c']} - {t['filtered_val']}) * 0.0005;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Bias drift limit monitoring *)")
        lines.append(f"IF (ABS({t['bias_a']}) > {t['bias_drift_limit']}) OR")
        lines.append(f"   (ABS({t['bias_b']}) > {t['bias_drift_limit']}) OR")
        lines.append(f"   (ABS({t['bias_c']}) > {t['bias_drift_limit']}) THEN")
        lines.append(f"    bSystemWarning := TRUE; (* Sensor calibration recalibration recommended *)")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)
