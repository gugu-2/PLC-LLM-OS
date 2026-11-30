# scratch/p2_phase1_tmr.py
# -*- coding: utf-8 -*-
"""
Part 2: Phase 1 Multi-Channel 2oo3 TMR Voting for 4 Triads
Target: ~35,000 to 45,000 characters of detailed, unrolled IEC 61131-3 code.
"""

def get_phase1_tmr():
    triads = [
        {
            "name": "RollGap",
            "desc": "Strand Guide Segment Dynamic Roll Gap LVDT Position Triad",
            "unit": "mm",
            "chA": "fRollGapLVDT_Triad1_ChA_mm",
            "chB": "fRollGapLVDT_Triad1_ChB_mm",
            "chC": "fRollGapLVDT_Triad1_ChC_mm",
            "voted": "fVoted_RollGap_mm",
            "prev": "fRollGap_Prev_mm",
            "state": "nRollGap_TMR_State",
            "hA": "bRollGap_ChA_Healthy",
            "hB": "bRollGap_ChB_Healthy",
            "hC": "bRollGap_ChC_Healthy",
            "tA": "tRollGap_DiscrepancyTimer_A_ms",
            "tB": "tRollGap_DiscrepancyTimer_B_ms",
            "tC": "tRollGap_DiscrepancyTimer_C_ms",
            "min_val": "220.00000000",
            "max_val": "280.00000000",
            "dev_lim": "0.65000000",
            "max_slew": "0.25000000",
            "disc_lim": "500.00000000",
            "alarm_bit": "16#00000001",
            "default_val": "250.00000000"
        },
        {
            "name": "HydrPress",
            "desc": "Segment Clamping Cylinder Hydraulic Pressure Transducer Triad",
            "unit": "bar",
            "chA": "fHydrPress_Triad2_ChA_bar",
            "chB": "fHydrPress_Triad2_ChB_bar",
            "chC": "fHydrPress_Triad2_ChC_bar",
            "voted": "fVoted_HydrPress_bar",
            "prev": "fHydrPress_Prev_bar",
            "state": "nHydrPress_TMR_State",
            "hA": "bHydrPress_ChA_Healthy",
            "hB": "bHydrPress_ChB_Healthy",
            "hC": "bHydrPress_ChC_Healthy",
            "tA": "tHydrPress_DiscrepancyTimer_A_ms",
            "tB": "tHydrPress_DiscrepancyTimer_B_ms",
            "tC": "tHydrPress_DiscrepancyTimer_C_ms",
            "min_val": "20.00000000",
            "max_val": "350.00000000",
            "dev_lim": "8.50000000",
            "max_slew": "15.00000000",
            "disc_lim": "400.00000000",
            "alarm_bit": "16#00000002",
            "default_val": "210.00000000"
        },
        {
            "name": "Pyrometer",
            "desc": "Slab Surface Optical Pyrometer Temperature Triad (Unbending Zone)",
            "unit": "deg C",
            "chA": "fPyrometer_Triad3_ChA_degC",
            "chB": "fPyrometer_Triad3_ChB_degC",
            "chC": "fPyrometer_Triad3_ChC_degC",
            "voted": "fVoted_Pyrometer_degC",
            "prev": "fPyrometer_Prev_degC",
            "state": "nPyrometer_TMR_State",
            "hA": "bPyrometer_ChA_Healthy",
            "hB": "bPyrometer_ChB_Healthy",
            "hC": "bPyrometer_ChC_Healthy",
            "tA": "tPyrometer_DiscrepancyTimer_A_ms",
            "tB": "tPyrometer_DiscrepancyTimer_B_ms",
            "tC": "tPyrometer_DiscrepancyTimer_C_ms",
            "min_val": "500.00000000",
            "max_val": "1350.00000000",
            "dev_lim": "25.00000000",
            "max_slew": "20.00000000",
            "disc_lim": "600.00000000",
            "alarm_bit": "16#00000004",
            "default_val": "920.00000000"
        },
        {
            "name": "CoolFlow",
            "desc": "Secondary Cooling Main Water Supply Header Flow Meter Triad",
            "unit": "l/min",
            "chA": "fCoolFlow_Triad4_ChA_lpmin",
            "chB": "fCoolFlow_Triad4_ChB_lpmin",
            "chC": "fCoolFlow_Triad4_ChC_lpmin",
            "voted": "fVoted_CoolFlow_lpmin",
            "prev": "fCoolFlow_Prev_lpmin",
            "state": "nCoolFlow_TMR_State",
            "hA": "bCoolFlow_ChA_Healthy",
            "hB": "bCoolFlow_ChB_Healthy",
            "hC": "bCoolFlow_ChC_Healthy",
            "tA": "tCoolFlow_DiscrepancyTimer_A_ms",
            "tB": "tCoolFlow_DiscrepancyTimer_B_ms",
            "tC": "tCoolFlow_DiscrepancyTimer_C_ms",
            "min_val": "100.00000000",
            "max_val": "5500.00000000",
            "dev_lim": "65.00000000",
            "max_slew": "150.00000000",
            "disc_lim": "500.00000000",
            "alarm_bit": "16#00000008",
            "default_val": "2400.00000000"
        }
    ]

    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS          *)")
    lines.append("(* IMPLEMENTS TRIPLE MODULAR REDUNDANCY ACROSS 4 CRITICAL PROCESS SENSOR TRIADS:  *)")
    lines.append("(* 1. Strand Guide Roll Gap LVDT Position Transducers [mm]                        *)")
    lines.append("(* 2. Segment Clamping Cylinder Hydraulic Pressure Transducers [bar]             *)")
    lines.append("(* 3. Slab Surface Optical Pyrometers at Unbending Straightener [deg C]          *)")
    lines.append("(* 4. Main Secondary Cooling Water Supply Header Flow Meters [l/min]              *)")
    lines.append("(* ARCHITECTURE: Bumpless Rate-Limited Degradation: 2oo3 -> 1oo2 -> 1oo1 -> Trip *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    for t in triads:
        prefix = t["name"]
        lines.append(f"(* ------------------------------------------------------------------------------ *)")
        lines.append(f"(* TRIAD EXECUTION: {t['desc']} [{t['unit']}] *)")
        lines.append(f"(* ------------------------------------------------------------------------------ *)")
        
        # 1. Range Validation
        lines.append(f"(* Sub-Step 1.1: Physical Rail Boundary Verification for Channels A, B, C *)")
        lines.append(f"IF ({t['chA']} >= {t['min_val']}) AND ({t['chA']} <= {t['max_val']}) THEN")
        lines.append(f"    {t['hA']} := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    {t['hA']} := FALSE;")
        lines.append(f"    {t['tA']} := {t['disc_lim']} + 10.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['chB']} >= {t['min_val']}) AND ({t['chB']} <= {t['max_val']}) THEN")
        lines.append(f"    {t['hB']} := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    {t['hB']} := FALSE;")
        lines.append(f"    {t['tB']} := {t['disc_lim']} + 10.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['chC']} >= {t['min_val']}) AND ({t['chC']} <= {t['max_val']}) THEN")
        lines.append(f"    {t['hC']} := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    {t['hC']} := FALSE;")
        lines.append(f"    {t['tC']} := {t['disc_lim']} + 10.0;")
        lines.append(f"END_IF;")
        lines.append("")

        # 2. Pairwise Difference Computations
        lines.append(f"(* Sub-Step 1.2: Pairwise Differential Deviation Computation *)")
        lines.append(f"fTempDiff := ABS({t['chA']} - {t['chB']});")
        lines.append(f"fTempFlux := ABS({t['chB']} - {t['chC']});")
        lines.append(f"fTempSum := ABS({t['chA']} - {t['chC']});")
        lines.append("")

        # 3. Discrepancy Timer Accumulations
        lines.append(f"(* Sub-Step 1.3: Dynamic Discrepancy Timer Accumulation & Filtering *)")
        lines.append(f"(* Channel A Deviation Isolation *)")
        lines.append(f"IF (fTempDiff > {t['dev_lim']}) AND (fTempSum > {t['dev_lim']}) AND (fTempFlux <= {t['dev_lim']}) THEN")
        lines.append(f"    {t['tA']} := {t['tA']} + (fCycleTime_s * 1000.00000000);")
        lines.append(f"ELSE")
        lines.append(f"    IF {t['tA']} > 0.00000000 THEN")
        lines.append(f"        {t['tA']} := {t['tA']} - (fCycleTime_s * 500.00000000);")
        lines.append(f"        IF {t['tA']} < 0.00000000 THEN {t['tA']} := 0.00000000; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Channel B Deviation Isolation *)")
        lines.append(f"IF (fTempDiff > {t['dev_lim']}) AND (fTempFlux > {t['dev_lim']}) AND (fTempSum <= {t['dev_lim']}) THEN")
        lines.append(f"    {t['tB']} := {t['tB']} + (fCycleTime_s * 1000.00000000);")
        lines.append(f"ELSE")
        lines.append(f"    IF {t['tB']} > 0.00000000 THEN")
        lines.append(f"        {t['tB']} := {t['tB']} - (fCycleTime_s * 500.00000000);")
        lines.append(f"        IF {t['tB']} < 0.00000000 THEN {t['tB']} := 0.00000000; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Channel C Deviation Isolation *)")
        lines.append(f"IF (fTempFlux > {t['dev_lim']}) AND (fTempSum > {t['dev_lim']}) AND (fTempDiff <= {t['dev_lim']}) THEN")
        lines.append(f"    {t['tC']} := {t['tC']} + (fCycleTime_s * 1000.00000000);")
        lines.append(f"ELSE")
        lines.append(f"    IF {t['tC']} > 0.00000000 THEN")
        lines.append(f"        {t['tC']} := {t['tC']} - (fCycleTime_s * 500.00000000);")
        lines.append(f"        IF {t['tC']} < 0.00000000 THEN {t['tC']} := 0.00000000; END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Disqualification checks
        lines.append(f"(* Sub-Step 1.4: Channel Disqualification Based on Accumulation Threshold *)")
        lines.append(f"IF {t['tA']} >= {t['disc_lim']} THEN {t['hA']} := FALSE; END_IF;")
        lines.append(f"IF {t['tB']} >= {t['disc_lim']} THEN {t['hB']} := FALSE; END_IF;")
        lines.append(f"IF {t['tC']} >= {t['disc_lim']} THEN {t['hC']} := FALSE; END_IF;")
        lines.append("")

        # 4. Multi-Tier Voting Logic
        lines.append(f"(* Sub-Step 1.5: 2oo3 / 1oo2 / 1oo1 Voting Core Algorithm *)")
        lines.append(f"IF {t['hA']} AND {t['hB']} AND {t['hC']} THEN")
        lines.append(f"    (* All 3 Channels Healthy: Exact Median Extraction *)")
        lines.append(f"    IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} >= {t['chC']}) AND ({t['chA']} <= {t['chB']})) THEN")
        lines.append(f"        fTempCand := {t['chA']};")
        lines.append(f"    ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} >= {t['chC']}) AND ({t['chB']} <= {t['chA']})) THEN")
        lines.append(f"        fTempCand := {t['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        fTempCand := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['state']} := 3; (* Full 2oo3 TMR Operational Mode *)")
        lines.append(f"ELSIF {t['hA']} AND {t['hB']} AND (NOT {t['hC']}) THEN")
        lines.append(f"    (* Channel C Degraded: Dual-Channel A-B Mean *)")
        lines.append(f"    fTempCand := 0.50000000 * ({t['chA']} + {t['chB']});")
        lines.append(f"    {t['state']} := 2; (* 1oo2 Degraded Mode (Ch C Inactive) *)")
        lines.append(f"ELSIF {t['hA']} AND (NOT {t['hB']}) AND {t['hC']} THEN")
        lines.append(f"    (* Channel B Degraded: Dual-Channel A-C Mean *)")
        lines.append(f"    fTempCand := 0.50000000 * ({t['chA']} + {t['chC']});")
        lines.append(f"    {t['state']} := 2; (* 1oo2 Degraded Mode (Ch B Inactive) *)")
        lines.append(f"ELSIF (NOT {t['hA']}) AND {t['hB']} AND {t['hC']} THEN")
        lines.append(f"    (* Channel A Degraded: Dual-Channel B-C Mean *)")
        lines.append(f"    fTempCand := 0.50000000 * ({t['chB']} + {t['chC']});")
        lines.append(f"    {t['state']} := 2; (* 1oo2 Degraded Mode (Ch A Inactive) *)")
        lines.append(f"ELSIF {t['hA']} AND (NOT {t['hB']}) AND (NOT {t['hC']}) THEN")
        lines.append(f"    (* Double Channel Failure: Single Channel A Fallback *)")
        lines.append(f"    fTempCand := {t['chA']};")
        lines.append(f"    {t['state']} := 1; (* 1oo1 Critical Fallback Mode (Ch A Sole Survivor) *)")
        lines.append(f"ELSIF (NOT {t['hA']}) AND {t['hB']} AND (NOT {t['hC']}) THEN")
        lines.append(f"    (* Double Channel Failure: Single Channel B Fallback *)")
        lines.append(f"    fTempCand := {t['chB']};")
        lines.append(f"    {t['state']} := 1; (* 1oo1 Critical Fallback Mode (Ch B Sole Survivor) *)")
        lines.append(f"ELSIF (NOT {t['hA']}) AND (NOT {t['hB']}) AND {t['hC']} THEN")
        lines.append(f"    (* Double Channel Failure: Single Channel C Fallback *)")
        lines.append(f"    fTempCand := {t['chC']};")
        lines.append(f"    {t['state']} := 1; (* 1oo1 Critical Fallback Mode (Ch C Sole Survivor) *)")
        lines.append(f"ELSE")
        lines.append(f"    (* Total Sensor Triad Collapse: Fail-Safe Default Clamping *)")
        lines.append(f"    fTempCand := {t['default_val']};")
        lines.append(f"    {t['state']} := 0; (* Fail-Safe Trip / Total Disqualification *)")
        lines.append(f"    dwAlarmWord2 := dwAlarmWord2 OR {t['alarm_bit']};")
        lines.append(f"END_IF;")
        lines.append("")

        # 5. Bumpless Output Rate Limiting
        lines.append(f"(* Sub-Step 1.6: Bumpless Slew-Rate Limiting on Voted Output *)")
        lines.append(f"fTempGrad := fTempCand - {t['prev']};")
        lines.append(f"IF fTempGrad > {t['max_slew']} THEN")
        lines.append(f"    {t['voted']} := {t['prev']} + {t['max_slew']};")
        lines.append(f"ELSIF fTempGrad < -{t['max_slew']} THEN")
        lines.append(f"    {t['voted']} := {t['prev']} - {t['max_slew']};")
        lines.append(f"ELSE")
        lines.append(f"    {t['voted']} := fTempCand;")
        lines.append(f"END_IF;")
        lines.append(f"{t['prev']} := {t['voted']};")
        lines.append("")

        # 6. Diagnostics & Bit Telemetry
        lines.append(f"(* Sub-Step 1.7: Triad Statistical Metric & Bit Telemetry Encoding *)")
        lines.append(f"IF {t['state']} = 3 THEN")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR {t['alarm_bit']};")
        lines.append(f"ELSIF {t['state']} = 2 THEN")
        lines.append(f"    dwStatusWord2 := (dwStatusWord2 AND NOT {t['alarm_bit']}) OR ({t['alarm_bit']} * 16#00000010);")
        lines.append(f"ELSIF {t['state']} = 1 THEN")
        lines.append(f"    dwStatusWord2 := (dwStatusWord2 AND NOT {t['alarm_bit']}) OR ({t['alarm_bit']} * 16#00000100);")
        lines.append(f"ELSE")
        lines.append(f"    dwStatusWord2 := (dwStatusWord2 AND NOT {t['alarm_bit']}) OR ({t['alarm_bit']} * 16#00001000);")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines) + "\n"
