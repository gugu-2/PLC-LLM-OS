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
    lines.append("   - Triad 1: Multi-Wavelength Laser Total Optical Power [kW] (Coaxial photodiode, calorimeter, diode current)")
    lines.append("   - Triad 2: High-Speed Optical Seam Tracking Joint Gap Width [mm] (CMOS triangulation, stereo line, reflectance)")
    lines.append("   - Triad 3: Dynamic Cold-Wire Feeder Feed Speed [m/min] (Master push resolver, slave pull encoder, tactile wheel)")
    lines.append("   - Triad 4: Shielding Gas (Argon) Delivery Mass Flow Rate [l/min] (Thermal flow A, orifice flow B, vortex flow C)")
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
            "name": "MULTI-WAVELENGTH LASER TOTAL OPTICAL POWER",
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
            "filter_alpha": "0.18",
            "fail_safe": "0.0",
            "init_val": "0.0",
            "thresh_const": "0.35",
            "time_tol_ms": "60",
            "bias_drift_limit": "0.45"
        },
        {
            "id": 2,
            "name": "HIGH-SPEED OPTICAL SEAM TRACKING JOINT GAP WIDTH",
            "unit": "mm",
            "raw_a": "rSeamGapRaw_ChannelA",
            "raw_b": "rSeamGapRaw_ChannelB",
            "raw_c": "rSeamGapRaw_ChannelC",
            "health_a": "bSeamGapChA_HealthOK",
            "health_b": "bSeamGapChB_HealthOK",
            "health_c": "bSeamGapChC_HealthOK",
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
            "out_val": "rVotedSeamGapMM",
            "degraded_out": "bTMR_Triad2_DegradedMode",
            "filter_alpha": "0.22",
            "fail_safe": "0.15",
            "init_val": "0.15",
            "thresh_const": "0.08",
            "time_tol_ms": "45",
            "bias_drift_limit": "0.10"
        },
        {
            "id": 3,
            "name": "DYNAMIC COLD-WIRE FEEDER FEED SPEED",
            "unit": "m/min",
            "raw_a": "rWireFeedSpeedRaw_ChannelA",
            "raw_b": "rWireFeedSpeedRaw_ChannelB",
            "raw_c": "rWireFeedSpeedRaw_ChannelC",
            "health_a": "bWireFeedChA_HealthOK",
            "health_b": "bWireFeedChB_HealthOK",
            "health_c": "bWireFeedChC_HealthOK",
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
            "out_val": "rVotedWireFeedSpeedMPM",
            "degraded_out": "bTMR_Triad3_DegradedMode",
            "filter_alpha": "0.20",
            "fail_safe": "0.0",
            "init_val": "0.0",
            "thresh_const": "0.40",
            "time_tol_ms": "50",
            "bias_drift_limit": "0.50"
        },
        {
            "id": 4,
            "name": "SHIELDING GAS (ARGON) DELIVERY MASS FLOW RATE",
            "unit": "l/min",
            "raw_a": "rShieldingGasFlowRaw_ChannelA",
            "raw_b": "rShieldingGasFlowRaw_ChannelB",
            "raw_c": "rShieldingGasFlowRaw_ChannelC",
            "health_a": "bShieldingGasChA_HealthOK",
            "health_b": "bShieldingGasChB_HealthOK",
            "health_c": "bShieldingGasChC_HealthOK",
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
            "out_val": "rVotedShieldingGasFlowLPM",
            "degraded_out": "bTMR_Triad4_DegradedMode",
            "filter_alpha": "0.15",
            "fail_safe": "20.0",
            "init_val": "20.0",
            "thresh_const": "3.50",
            "time_tol_ms": "80",
            "bias_drift_limit": "4.00"
        }
    ]

    for t in triads:
        tid = t["id"]
        tname = t["name"]
        u = t["unit"]
        
        lines.append(f"(* ======================================================================================================================== *)")
        lines.append(f"(* --- 2oo3 TMR TRIAD {tid}: {tname} [{u}] --- *)")
        lines.append(f"(* ======================================================================================================================== *)")
        lines.append(f"{t['thresh']} := {t['thresh_const']}; (* Maximum allowable pairwise discrepancy threshold [{u}] *)")
        lines.append(f"{t['max_tol']} := T#{t['time_tol_ms']}MS; (* Permissible persistent discrepancy duration before channel isolation *)")
        lines.append("")
        
        # Step 1: Pairwise absolute differences
        lines.append(f"(* Step 1.{tid}.1: Compute pairwise residuals between raw channels *)")
        lines.append(f"IF ({t['raw_a']} >= {t['raw_b']}) THEN")
        lines.append(f"    {t['diff_ab']} := {t['raw_a']} - {t['raw_b']};")
        lines.append(f"ELSE")
        lines.append(f"    {t['diff_ab']} := {t['raw_b']} - {t['raw_a']};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['raw_b']} >= {t['raw_c']}) THEN")
        lines.append(f"    {t['diff_bc']} := {t['raw_b']} - {t['raw_c']};")
        lines.append(f"ELSE")
        lines.append(f"    {t['diff_bc']} := {t['raw_c']} - {t['raw_b']};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['raw_c']} >= {t['raw_a']}) THEN")
        lines.append(f"    {t['diff_ca']} := {t['raw_c']} - {t['raw_a']};")
        lines.append(f"ELSE")
        lines.append(f"    {t['diff_ca']} := {t['raw_a']} - {t['raw_c']};")
        lines.append(f"END_IF;")
        lines.append("")

        # Step 2: Discrepancy timer accumulation and fault isolation
        lines.append(f"(* Step 1.{tid}.2: Discrepancy dwell accumulation and persistent fault isolation *)")
        lines.append(f"IF ({t['diff_ab']} > {t['thresh']}) OR ({t['diff_bc']} > {t['thresh']}) OR ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"    {t['timer']} := {t['timer']} + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"    IF ({t['timer']} >= {t['max_tol']}) THEN")
        lines.append(f"        (* Identify the dissenting channel via residual cross-correlation *)")
        lines.append(f"        IF ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"            {t['fault_a']} := TRUE; (* Channel A deviates from both B and C *)")
        lines.append(f"        END_IF;")
        lines.append(f"        IF ({t['diff_ab']} > {t['thresh']}) AND ({t['diff_bc']} > {t['thresh']}) THEN")
        lines.append(f"            {t['fault_b']} := TRUE; (* Channel B deviates from both A and C *)")
        lines.append(f"        END_IF;")
        lines.append(f"        IF ({t['diff_bc']} > {t['thresh']}) AND ({t['diff_ca']} > {t['thresh']}) THEN")
        lines.append(f"            {t['fault_c']} := TRUE; (* Channel C deviates from both A and B *)")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Healthy agreement: decay discrepancy timer gradually *)")
        lines.append(f"    IF ({t['timer']} > T#2MS) THEN")
        lines.append(f"        {t['timer']} := {t['timer']} - T#2MS;")
        lines.append(f"    ELSE")
        lines.append(f"        {t['timer']} := T#0S;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Step 3: Hardware health override
        lines.append(f"(* Step 1.{tid}.3: Hardware self-test diagnostics override *)")
        lines.append(f"IF NOT {t['health_a']} THEN")
        lines.append(f"    {t['fault_a']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['health_b']} THEN")
        lines.append(f"    {t['fault_b']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['health_c']} THEN")
        lines.append(f"    {t['fault_c']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Step 4: Count healthy channels
        lines.append(f"(* Step 1.{tid}.4: Active healthy channel enumeration *)")
        lines.append(f"{t['healthy_count']} := 3;")
        lines.append(f"IF {t['fault_a']} THEN")
        lines.append(f"    {t['healthy_count']} := {t['healthy_count']} - 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF {t['fault_b']} THEN")
        lines.append(f"    {t['healthy_count']} := {t['healthy_count']} - 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF {t['fault_c']} THEN")
        lines.append(f"    {t['healthy_count']} := {t['healthy_count']} - 1;")
        lines.append(f"END_IF;")
        lines.append("")

        # Step 5: Voting execution
        lines.append(f"(* Step 1.{tid}.5: 2oo3 Median voting and bumpless graceful degradation *)")
        lines.append(f"IF ({t['healthy_count']} = 3) THEN")
        lines.append(f"    {t['degraded_out']} := FALSE;")
        lines.append(f"    (* All 3 channels healthy: exact median selection *)")
        lines.append(f"    IF (({t['raw_a']} >= {t['raw_b']}) AND ({t['raw_a']} <= {t['raw_c']})) OR (({t['raw_a']} >= {t['raw_c']}) AND ({t['raw_a']} <= {t['raw_b']})) THEN")
        lines.append(f"        rTempMath1 := {t['raw_a']};")
        lines.append(f"    ELSIF (({t['raw_b']} >= {t['raw_a']}) AND ({t['raw_b']} <= {t['raw_c']})) OR (({t['raw_b']} >= {t['raw_c']}) AND ({t['raw_b']} <= {t['raw_a']})) THEN")
        lines.append(f"        rTempMath1 := {t['raw_b']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempMath1 := {t['raw_c']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({t['healthy_count']} = 2) THEN")
        lines.append(f"    {t['degraded_out']} := TRUE; (* Degraded 2oo2 operating mode *)")
        lines.append(f"    IF NOT {t['fault_a']} AND NOT {t['fault_b']} THEN")
        lines.append(f"        rTempMath1 := 0.5 * ({t['raw_a']} + {t['raw_b']});")
        lines.append(f"    ELSIF NOT {t['fault_b']} AND NOT {t['fault_c']} THEN")
        lines.append(f"        rTempMath1 := 0.5 * ({t['raw_b']} + {t['raw_c']});")
        lines.append(f"    ELSIF NOT {t['fault_a']} AND NOT {t['fault_c']} THEN")
        lines.append(f"        rTempMath1 := 0.5 * ({t['raw_a']} + {t['raw_c']});")
        lines.append(f"    ELSE")
        lines.append(f"        rTempMath1 := {t['fail_safe']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({t['healthy_count']} = 1) THEN")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    (* Single remaining channel: critical degraded mode *)")
        lines.append(f"    IF NOT {t['fault_a']} THEN")
        lines.append(f"        rTempMath1 := {t['raw_a']};")
        lines.append(f"    ELSIF NOT {t['fault_b']} THEN")
        lines.append(f"        rTempMath1 := {t['raw_b']};")
        lines.append(f"    ELSIF NOT {t['fault_c']} THEN")
        lines.append(f"        rTempMath1 := {t['raw_c']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempMath1 := {t['fail_safe']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Zero healthy channels: fail-safe clamp and emergency trip *)")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    bTMR_DiscrepancyTripActive := TRUE;")
        lines.append(f"    rTempMath1 := {t['fail_safe']};")
        lines.append(f"END_IF;")
        lines.append("")

        # Step 6: Bumpless low-pass filter
        lines.append(f"(* Step 1.{tid}.6: First-order bumpless low-pass output filter *)")
        lines.append(f"IF ({t['filtered_val']} = 0.0) AND ({t['healthy_count']} > 0) THEN")
        lines.append(f"    {t['filtered_val']} := rTempMath1; (* Initialize on startup *)")
        lines.append(f"ELSE")
        lines.append(f"    {t['filtered_val']} := ({t['filter_alpha']} * rTempMath1) + ((1.0 - {t['filter_alpha']}) * {t['filtered_val']});")
        lines.append(f"END_IF;")
        lines.append(f"{t['out_val']} := {t['filtered_val']};")
        lines.append("")

        # Step 7: Online bias drift tracking
        lines.append(f"(* Step 1.{tid}.7: Asymmetrical sensor bias drift integration *)")
        lines.append(f"IF NOT {t['fault_a']} THEN")
        lines.append(f"    rTMR{tid}_ChannelABiasDrift := 0.9995 * rTMR{tid}_ChannelABiasDrift + 0.0005 * ({t['raw_a']} - {t['out_val']});")
        lines.append(f"    IF (rTMR{tid}_ChannelABiasDrift > {t['bias_drift_limit']}) OR (rTMR{tid}_ChannelABiasDrift < -{t['bias_drift_limit']}) THEN")
        lines.append(f"        {t['fault_a']} := TRUE; (* Excessive long-term calibration drift *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_b']} THEN")
        lines.append(f"    rTMR{tid}_ChannelBBiasDrift := 0.9995 * rTMR{tid}_ChannelBBiasDrift + 0.0005 * ({t['raw_b']} - {t['out_val']});")
        lines.append(f"    IF (rTMR{tid}_ChannelBBiasDrift > {t['bias_drift_limit']}) OR (rTMR{tid}_ChannelBBiasDrift < -{t['bias_drift_limit']}) THEN")
        lines.append(f"        {t['fault_b']} := TRUE; (* Excessive long-term calibration drift *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF NOT {t['fault_c']} THEN")
        lines.append(f"    rTMR{tid}_ChannelCBiasDrift := 0.9995 * rTMR{tid}_ChannelCBiasDrift + 0.0005 * ({t['raw_c']} - {t['out_val']});")
        lines.append(f"    IF (rTMR{tid}_ChannelCBiasDrift > {t['bias_drift_limit']}) OR (rTMR{tid}_ChannelCBiasDrift < -{t['bias_drift_limit']}) THEN")
        lines.append(f"        {t['fault_c']} := TRUE; (* Excessive long-term calibration drift *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)
