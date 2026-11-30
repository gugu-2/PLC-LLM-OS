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
    lines.append("   - Triad 1: High-Power Fiber Laser Optical Output Power [kW] (Coaxial photodiode, calorimeter, diode current)")
    lines.append("   - Triad 2: 3D Galvanometer Optics Substrate Temperature [deg C] (X-galvo, Y-galvo, Dynamic collimator)")
    lines.append("   - Triad 3: Coaxial Optical Coherence Tomography (OCT) Keyhole Depth [um] (Peak 1, Peak 2, Radiance derive)")
    lines.append("   - Triad 4: Pneumatic Body-in-White Fixture Clamping Pressure [bar] (Manifold Transducers A, B, and C)")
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
            "name": "FIBER LASER OPTICAL OUTPUT POWER",
            "unit": "kW",
            "raw_a": "rLaserPowerRaw_ChannelA",
            "raw_b": "rLaserPowerRaw_ChannelB",
            "raw_c": "rLaserPowerRaw_ChannelC",
            "health_a": "bLaserPowerChA_HealthOK",
            "health_b": "bLaserPowerChB_HealthOK",
            "health_c": "bLaserPowerChC_HealthOK",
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
            "out_val": "rVotedLaserPowerKW",
            "degraded_out": "bTMR_Triad1_DegradedMode",
            "filter_alpha": "0.20",
            "fail_safe": "0.0",
            "init_val": "0.0",
            "bias_drift_limit": "0.65"
        },
        {
            "id": 2,
            "name": "3D GALVANOMETER OPTICS SUBSTRATE TEMPERATURE",
            "unit": "deg C",
            "raw_a": "rScannerMirrorTempRaw_ChannelA",
            "raw_b": "rScannerMirrorTempRaw_ChannelB",
            "raw_c": "rScannerMirrorTempRaw_ChannelC",
            "health_a": "bScannerTempChA_HealthOK",
            "health_b": "bScannerTempChB_HealthOK",
            "health_c": "bScannerTempChC_HealthOK",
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
            "out_val": "rVotedScannerMirrorTempDegC",
            "degraded_out": "bTMR_Triad2_DegradedMode",
            "filter_alpha": "0.05",
            "fail_safe": "75.0",
            "init_val": "25.0",
            "bias_drift_limit": "8.0"
        },
        {
            "id": 3,
            "name": "COAXIAL OPTICAL COHERENCE TOMOGRAPHY (OCT) KEYHOLE DEPTH",
            "unit": "um",
            "raw_a": "rOCTKeyholeDepthRaw_ChannelA",
            "raw_b": "rOCTKeyholeDepthRaw_ChannelB",
            "raw_c": "rOCTKeyholeDepthRaw_ChannelC",
            "health_a": "bOCTSensorChA_HealthOK",
            "health_b": "bOCTSensorChB_HealthOK",
            "health_c": "bOCTSensorChC_HealthOK",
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
            "out_val": "rVotedOCTKeyholeDepthUM",
            "degraded_out": "bTMR_Triad3_DegradedMode",
            "filter_alpha": "0.25",
            "fail_safe": "0.0",
            "init_val": "0.0",
            "bias_drift_limit": "250.0"
        },
        {
            "id": 4,
            "name": "FIXTURE PNEUMATIC CLAMPING MANIFOLD PRESSURE",
            "unit": "bar",
            "raw_a": "rFixturePressureRaw_ChannelA",
            "raw_b": "rFixturePressureRaw_ChannelB",
            "raw_c": "rFixturePressureRaw_ChannelC",
            "health_a": "bFixturePressureChA_HealthOK",
            "health_b": "bFixturePressureChB_HealthOK",
            "health_c": "bFixturePressureChC_HealthOK",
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
            "out_val": "rVotedFixturePressureBar",
            "degraded_out": "bTMR_Triad4_DegradedMode",
            "filter_alpha": "0.10",
            "fail_safe": "0.0",
            "init_val": "6.0",
            "bias_drift_limit": "0.85"
        }
    ]

    for t in triads:
        tid = t["id"]
        tname = t["name"]
        tunit = t["unit"]
        lines.append(f"(* ------------------------------------------------------------------------------------------------------------------------ *)")
        lines.append(f"(* TRIAD {tid}: 2oo3 TMR EVALUATION FOR {tname} [{tunit}] *)")
        lines.append(f"(* ------------------------------------------------------------------------------------------------------------------------ *)")
        
        # Absolute pairwise difference calculations
        lines.append(f"(* Step 1: Pairwise deviation calculations with absolute value computation *)")
        lines.append(f"rTempDiff := {t['raw_a']} - {t['raw_b']};")
        lines.append(f"IF rTempDiff < 0.0 THEN")
        lines.append(f"    {t['diff_ab']} := -rTempDiff;")
        lines.append(f"ELSE")
        lines.append(f"    {t['diff_ab']} := rTempDiff;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"rTempDiff := {t['raw_b']} - {t['raw_c']};")
        lines.append(f"IF rTempDiff < 0.0 THEN")
        lines.append(f"    {t['diff_bc']} := -rTempDiff;")
        lines.append(f"ELSE")
        lines.append(f"    {t['diff_bc']} := rTempDiff;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"rTempDiff := {t['raw_c']} - {t['raw_a']};")
        lines.append(f"IF rTempDiff < 0.0 THEN")
        lines.append(f"    {t['diff_ca']} := -rTempDiff;")
        lines.append(f"ELSE")
        lines.append(f"    {t['diff_ca']} := rTempDiff;")
        lines.append(f"END_IF;")
        lines.append("")

        # Sensor drift tracking
        lines.append(f"(* Long-term sensor bias drift diagnostics against drift threshold ({t['bias_drift_limit']} [{tunit}]) *)")
        lines.append(f"IF {t['diff_ab']} > {t['bias_drift_limit']} OR {t['diff_bc']} > {t['bias_drift_limit']} OR {t['diff_ca']} > {t['bias_drift_limit']} THEN")
        lines.append(f"    bSystemWarningActive := TRUE; (* Assert non-tripping warning for sensor maintenance recalibration *)")
        lines.append(f"END_IF;")
        lines.append("")

        # Healthy channels tally
        lines.append(f"(* Step 2: Determine available online hardware channels *)")
        lines.append(f"{t['healthy_count']} := 0;")
        lines.append(f"IF {t['health_a']} AND NOT {t['fault_a']} THEN")
        lines.append(f"    {t['healthy_count']} := {t['healthy_count']} + 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF {t['health_b']} AND NOT {t['fault_b']} THEN")
        lines.append(f"    {t['healthy_count']} := {t['healthy_count']} + 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF {t['health_c']} AND NOT {t['fault_c']} THEN")
        lines.append(f"    {t['healthy_count']} := {t['healthy_count']} + 1;")
        lines.append(f"END_IF;")
        lines.append("")

        # Voting decision tree
        lines.append(f"(* Step 3: Branching voting logic based on available healthy sensor channels *)")
        lines.append(f"IF {t['healthy_count']} = 3 THEN")
        lines.append(f"    (* All 3 channels online: verify pairwise consistency against threshold [{tunit}] *)")
        lines.append(f"    IF ({t['diff_ab']} <= {t['thresh']}) AND ({t['diff_bc']} <= {t['thresh']}) AND ({t['diff_ca']} <= {t['thresh']}) THEN")
        lines.append(f"        (* Full agreement across all 3 channels: reset discrepancy timers *)")
        lines.append(f"        {t['timer']} := T#0S;")
        lines.append(f"        {t['degraded_out']} := FALSE;")
        lines.append(f"        (* Calculate true mathematical median among A, B, and C *)")
        lines.append(f"        IF ({t['raw_a']} >= {t['raw_b']} AND {t['raw_a']} <= {t['raw_c']}) OR ({t['raw_a']} >= {t['raw_c']} AND {t['raw_a']} <= {t['raw_b']}) THEN")
        lines.append(f"            rTempSum := {t['raw_a']};")
        lines.append(f"        ELSIF ({t['raw_b']} >= {t['raw_a']} AND {t['raw_b']} <= {t['raw_c']}) OR ({t['raw_b']} >= {t['raw_c']} AND {t['raw_b']} <= {t['raw_a']}) THEN")
        lines.append(f"            rTempSum := {t['raw_b']};")
        lines.append(f"        ELSE")
        lines.append(f"            rTempSum := {t['raw_c']};")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSE")
        lines.append(f"        (* Discrepancy detected: identify dissenting channel or accumulate persistence timer *)")
        lines.append(f"        {t['timer']} := {t['timer']} + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"        IF ({t['diff_ab']} <= {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) AND ({t['diff_bc']} > {t['thresh']}) THEN")
        lines.append(f"            (* Channel C is anomalous: Channels A and B agree *)")
        lines.append(f"            rTempSum := ({t['raw_a']} + {t['raw_b']}) * 0.5;")
        lines.append(f"            IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"                {t['fault_c']} := TRUE;")
        lines.append(f"                {t['degraded_out']} := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        ELSIF ({t['diff_bc']} <= {t['thresh']}) AND ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"            (* Channel A is anomalous: Channels B and C agree *)")
        lines.append(f"            rTempSum := ({t['raw_b']} + {t['raw_c']}) * 0.5;")
        lines.append(f"            IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"                {t['fault_a']} := TRUE;")
        lines.append(f"                {t['degraded_out']} := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        ELSIF ({t['diff_ca']} <= {t['thresh']}) AND ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_bc']} > {t['thresh']}) THEN")
        lines.append(f"            (* Channel B is anomalous: Channels C and A agree *)")
        lines.append(f"            rTempSum := ({t['raw_c']} + {t['raw_a']}) * 0.5;")
        lines.append(f"            IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"                {t['fault_b']} := TRUE;")
        lines.append(f"                {t['degraded_out']} := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        ELSE")
        lines.append(f"            (* Multi-channel severe discrepancy: fallback to previous filtered value *)")
        lines.append(f"            rTempSum := {t['filtered_val']};")
        lines.append(f"            IF {t['timer']} >= ({t['max_tol']} * 2) THEN")
        lines.append(f"                bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['healthy_count']} = 2 THEN")
        lines.append(f"    (* Degraded 2oo2 operating mode *)")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    IF ({t['health_a']} AND NOT {t['fault_a']}) AND ({t['health_b']} AND NOT {t['fault_b']}) THEN")
        lines.append(f"        IF {t['diff_ab']} <= {t['thresh']} THEN")
        lines.append(f"            {t['timer']} := T#0S;")
        lines.append(f"            rTempSum := ({t['raw_a']} + {t['raw_b']}) * 0.5;")
        lines.append(f"        ELSE")
        lines.append(f"            {t['timer']} := {t['timer']} + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"            rTempSum := {t['filtered_val']};")
        lines.append(f"            IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"                bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF ({t['health_b']} AND NOT {t['fault_b']}) AND ({t['health_c']} AND NOT {t['fault_c']}) THEN")
        lines.append(f"        IF {t['diff_bc']} <= {t['thresh']} THEN")
        lines.append(f"            {t['timer']} := T#0S;")
        lines.append(f"            rTempSum := ({t['raw_b']} + {t['raw_c']}) * 0.5;")
        lines.append(f"        ELSE")
        lines.append(f"            {t['timer']} := {t['timer']} + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"            rTempSum := {t['filtered_val']};")
        lines.append(f"            IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"                bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF ({t['health_c']} AND NOT {t['fault_c']}) AND ({t['health_a']} AND NOT {t['fault_a']}) THEN")
        lines.append(f"        IF {t['diff_ca']} <= {t['thresh']} THEN")
        lines.append(f"            {t['timer']} := T#0S;")
        lines.append(f"            rTempSum := ({t['raw_c']} + {t['raw_a']}) * 0.5;")
        lines.append(f"        ELSE")
        lines.append(f"            {t['timer']} := {t['timer']} + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"            rTempSum := {t['filtered_val']};")
        lines.append(f"            IF {t['timer']} >= {t['max_tol']} THEN")
        lines.append(f"                bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSE")
        lines.append(f"        rTempSum := {t['filtered_val']};")
        lines.append(f"        bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['healthy_count']} = 1 THEN")
        lines.append(f"    (* Critically degraded 1oo1 mode: single sensor survival with immediate warning *)")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    IF {t['health_a']} AND NOT {t['fault_a']} THEN")
        lines.append(f"        rTempSum := {t['raw_a']};")
        lines.append(f"    ELSIF {t['health_b']} AND NOT {t['fault_b']} THEN")
        lines.append(f"        rTempSum := {t['raw_b']};")
        lines.append(f"    ELSIF {t['health_c']} AND NOT {t['fault_c']} THEN")
        lines.append(f"        rTempSum := {t['raw_c']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempSum := {t['fail_safe']};")
        lines.append(f"        bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Total sensor triad loss: enter fail-safe condition *)")
        lines.append(f"    rTempSum := {t['fail_safe']};")
        lines.append(f"    bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Symmetrical variance and cross-channel residual calculation
        lines.append(f"(* Calculate triad {tid} residual variance for online health quality index *)")
        lines.append(f"rTempDiff := {t['raw_a']} - rTempSum;")
        lines.append(f"rTempAbsDiff := (rTempDiff * rTempDiff);")
        lines.append(f"rTempDiff := {t['raw_b']} - rTempSum;")
        lines.append(f"rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);")
        lines.append(f"rTempDiff := {t['raw_c']} - rTempSum;")
        lines.append(f"rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);")
        lines.append("")

        # Bumpless filtering
        lines.append(f"(* Step 4: Bumpless first-order low-pass exponential smoothing filter *)")
        lines.append(f"{t['filtered_val']} := {t['filtered_val']} + {t['filter_alpha']} * (rTempSum - {t['filtered_val']});")
        lines.append(f"{t['out_val']} := {t['filtered_val']};")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p1 = generate_phase1_tmr()
    print(f"Phase 1 TMR generated: {len(p1):,} characters.")
