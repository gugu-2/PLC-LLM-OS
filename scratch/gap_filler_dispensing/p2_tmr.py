"""p2_tmr.py — Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers,
Bumpless Degradation & 3D Laser Profilometer Validation
"""

def generate_p2_tmr() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    a("(*          Triad 1: Part A Delivery Pressure [bar]                                                     *)")
    a("(*          Triad 2: Part B Delivery Pressure [bar]                                                     *)")
    a("(*          Triad 3: Dynamic / Static Mixer Discharge Pressure [bar]                                    *)")
    a("(*          Triad 4: Degas Chamber Vacuum Pressure [mbar]                                               *)")
    a("(*          Profilometry: Real-Time 3D Laser Signal Quality, Glint Rejection & Dropout Hold             *)")
    a("(* ==================================================================================================== *)")
    a("")

    triads = [
        {
            "name": "Part A Delivery Pressure",
            "tag": "Press_PartA",
            "unit": "bar",
            "ch1": "rIn_Press_PartA_PT01_bar",
            "ch2": "rIn_Press_PartA_PT02_bar",
            "ch3": "rIn_Press_PartA_PT03_bar",
            "voted": "rVoted_Press_PartA_bar",
            "tol": "rTol_Press_PartA_bar",
            "timer": "rDiscrepancyTimer_Press_PartA_ms",
            "healthy": "bTMR_Press_PartA_Healthy",
            "degraded": "bDegraded_Press_PartA",
            "failed": "bFailed_Press_PartA",
            "fault1": "bCh1_Fault_Press_PartA",
            "fault2": "bCh2_Fault_Press_PartA",
            "fault3": "bCh3_Fault_Press_PartA",
            "fallback": "vecX_hat[3] * (rIn_TargetMixRatio_A_to_B / (1.0 + rIn_TargetMixRatio_A_to_B))",
            "clamp_min": "0.0",
            "clamp_max": "180.0"
        },
        {
            "name": "Part B Delivery Pressure",
            "tag": "Press_PartB",
            "unit": "bar",
            "ch1": "rIn_Press_PartB_PT01_bar",
            "ch2": "rIn_Press_PartB_PT02_bar",
            "ch3": "rIn_Press_PartB_PT03_bar",
            "voted": "rVoted_Press_PartB_bar",
            "tol": "rTol_Press_PartB_bar",
            "timer": "rDiscrepancyTimer_Press_PartB_ms",
            "healthy": "bTMR_Press_PartB_Healthy",
            "degraded": "bDegraded_Press_PartB",
            "failed": "bFailed_Press_PartB",
            "fault1": "bCh1_Fault_Press_PartB",
            "fault2": "bCh2_Fault_Press_PartB",
            "fault3": "bCh3_Fault_Press_PartB",
            "fallback": "vecX_hat[3] * (1.0 / (1.0 + rIn_TargetMixRatio_A_to_B))",
            "clamp_min": "0.0",
            "clamp_max": "180.0"
        },
        {
            "name": "Dynamic Mix Head Discharge Pressure",
            "tag": "Press_MixHead",
            "unit": "bar",
            "ch1": "rIn_Press_MixHead_PT01_bar",
            "ch2": "rIn_Press_MixHead_PT02_bar",
            "ch3": "rIn_Press_MixHead_PT03_bar",
            "voted": "rVoted_Press_MixHead_bar",
            "tol": "rTol_Press_MixHead_bar",
            "timer": "rDiscrepancyTimer_Press_MixHead_ms",
            "healthy": "bTMR_Press_MixHead_Healthy",
            "degraded": "bDegraded_Press_MixHead",
            "failed": "bFailed_Press_MixHead",
            "fault1": "bCh1_Fault_Press_MixHead",
            "fault2": "bCh2_Fault_Press_MixHead",
            "fault3": "bCh3_Fault_Press_MixHead",
            "fallback": "vecX_hat[3]",
            "clamp_min": "0.0",
            "clamp_max": "160.0"
        },
        {
            "name": "Degassing Vacuum Chamber Pressure",
            "tag": "Vac_Degas",
            "unit": "mbar",
            "ch1": "rIn_Vac_DegasChamber_PT01_mbar",
            "ch2": "rIn_Vac_DegasChamber_PT02_mbar",
            "ch3": "rIn_Vac_DegasChamber_PT03_mbar",
            "voted": "rVoted_Vac_Degas_mbar",
            "tol": "rTol_Vac_Degas_mbar",
            "timer": "rDiscrepancyTimer_Vac_Degas_ms",
            "healthy": "bTMR_Vac_Degas_Healthy",
            "degraded": "bDegraded_Vac_Degas",
            "failed": "bFailed_Vac_Degas",
            "fault1": "bCh1_Fault_Vac_Degas",
            "fault2": "bCh2_Fault_Vac_Degas",
            "fault3": "bCh3_Fault_Vac_Degas",
            "fallback": "vecX_hat[8]",
            "clamp_min": "0.05",
            "clamp_max": "1050.0"
        }
    ]

    for t in triads:
        a(f"(* -------------------------------------------------------------------------------------------------- *)")
        a(f"(* TRIAD: {t['name'].upper()} [{t['unit']}] (2oo3 TMR EVALUATION) *)")
        a(f"(* -------------------------------------------------------------------------------------------------- *)")
        a(f"(* Pairwise Residual Error Calculations *)")
        a(f"IF ({t['ch1']} >= {t['ch2']}) THEN")
        a(f"    rDiff12 := {t['ch1']} - {t['ch2']}; (* Diff Ch1-Ch2 [{t['unit']}] *)")
        a(f"ELSE")
        a(f"    rDiff12 := {t['ch2']} - {t['ch1']}; (* Diff Ch2-Ch1 [{t['unit']}] *)")
        a(f"END_IF;")
        a(f"IF ({t['ch2']} >= {t['ch3']}) THEN")
        a(f"    rDiff23 := {t['ch2']} - {t['ch3']}; (* Diff Ch2-Ch3 [{t['unit']}] *)")
        a(f"ELSE")
        a(f"    rDiff23 := {t['ch3']} - {t['ch2']}; (* Diff Ch3-Ch2 [{t['unit']}] *)")
        a(f"END_IF;")
        a(f"IF ({t['ch3']} >= {t['ch1']}) THEN")
        a(f"    rDiff31 := {t['ch3']} - {t['ch1']}; (* Diff Ch3-Ch1 [{t['unit']}] *)")
        a(f"ELSE")
        a(f"    rDiff31 := {t['ch1']} - {t['ch3']}; (* Diff Ch1-Ch3 [{t['unit']}] *)")
        a(f"END_IF;")
        a("")
        a(f"(* Pairwise Tolerance Checks against Threshold {t['tol']} *)")
        a(f"bMatch12 := (rDiff12 <= {t['tol']}) AND (NOT {t['fault1']}) AND (NOT {t['fault2']});")
        a(f"bMatch23 := (rDiff23 <= {t['tol']}) AND (NOT {t['fault2']}) AND (NOT {t['fault3']});")
        a(f"bMatch31 := (rDiff31 <= {t['tol']}) AND (NOT {t['fault3']}) AND (NOT {t['fault1']});")
        a("")
        a(f"(* Multi-Branch 2oo3 Redundancy Logic *)")
        a(f"IF bMatch12 AND bMatch23 AND bMatch31 THEN")
        a(f"    (* All 3 channels match within tolerance: Full 2oo3 health *)")
        a(f"    {t['voted']} := ({t['ch1']} + {t['ch2']} + {t['ch3']}) / 3.0;")
        a(f"    {t['healthy']} := TRUE;")
        a(f"    {t['degraded']} := FALSE;")
        a(f"    {t['failed']} := FALSE;")
        a(f"    IF {t['timer']} > 0.0 THEN")
        a(f"        {t['timer']} := MAX(0.0, {t['timer']} - (rTs * 1000.0 * 2.0)); (* Rapid recovery *)")
        a(f"    END_IF;")
        a(f"ELSIF bMatch12 AND (NOT bMatch23) AND (NOT bMatch31) THEN")
        a(f"    (* Channels 1 and 2 match; Channel 3 has diverged *)")
        a(f"    {t['voted']} := ({t['ch1']} + {t['ch2']}) / 2.0;")
        a(f"    {t['healthy']} := FALSE;")
        a(f"    {t['degraded']} := TRUE;")
        a(f"    {t['failed']} := FALSE;")
        a(f"    {t['timer']} := {t['timer']} + (rTs * 1000.0);")
        a(f"    IF {t['timer']} >= rMaxDiscrepancyTime_ms THEN")
        a(f"        {t['fault3']} := TRUE; (* Lockout faulty Channel 3 *)")
        a(f"    END_IF;")
        a(f"ELSIF bMatch23 AND (NOT bMatch12) AND (NOT bMatch31) THEN")
        a(f"    (* Channels 2 and 3 match; Channel 1 has diverged *)")
        a(f"    {t['voted']} := ({t['ch2']} + {t['ch3']}) / 2.0;")
        a(f"    {t['healthy']} := FALSE;")
        a(f"    {t['degraded']} := TRUE;")
        a(f"    {t['failed']} := FALSE;")
        a(f"    {t['timer']} := {t['timer']} + (rTs * 1000.0);")
        a(f"    IF {t['timer']} >= rMaxDiscrepancyTime_ms THEN")
        a(f"        {t['fault1']} := TRUE; (* Lockout faulty Channel 1 *)")
        a(f"    END_IF;")
        a(f"ELSIF bMatch31 AND (NOT bMatch12) AND (NOT bMatch23) THEN")
        a(f"    (* Channels 3 and 1 match; Channel 2 has diverged *)")
        a(f"    {t['voted']} := ({t['ch3']} + {t['ch1']}) / 2.0;")
        a(f"    {t['healthy']} := FALSE;")
        a(f"    {t['degraded']} := TRUE;")
        a(f"    {t['failed']} := FALSE;")
        a(f"    {t['timer']} := {t['timer']} + (rTs * 1000.0);")
        a(f"    IF {t['timer']} >= rMaxDiscrepancyTime_ms THEN")
        a(f"        {t['fault2']} := TRUE; (* Lockout faulty Channel 2 *)")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Complete Discrepancy Breakdown: No two channels agree *)")
        a(f"    {t['healthy']} := FALSE;")
        a(f"    {t['timer']} := {t['timer']} + (rTs * 1000.0 * 2.0); (* Accelerated penalty *)")
        a(f"    IF {t['timer']} >= rMaxDiscrepancyTime_ms THEN")
        a(f"        {t['failed']} := TRUE;")
        a(f"        {t['degraded']} := FALSE;")
        a(f"        (* Dynamic Fallback: Engage observer model estimate *)")
        a(f"        {t['voted']} := {t['fallback']};")
        a(f"    ELSE")
        a(f"        (* Mid-value selection during transient discrepancy *)")
        a(f"        IF (({t['ch1']} >= {t['ch2']}) AND ({t['ch1']} <= {t['ch3']})) OR (({t['ch1']} <= {t['ch2']}) AND ({t['ch1']} >= {t['ch3']})) THEN")
        a(f"            {t['voted']} := {t['ch1']};")
        a(f"        ELSIF (({t['ch2']} >= {t['ch1']}) AND ({t['ch2']} <= {t['ch3']})) OR (({t['ch2']} <= {t['ch1']}) AND ({t['ch2']} >= {t['ch3']})) THEN")
        a(f"            {t['voted']} := {t['ch2']};")
        a(f"        ELSE")
        a(f"            {t['voted']} := {t['ch3']};")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Physical Range Sanity Clamping [{t['clamp_min']} .. {t['clamp_max']} {t['unit']}] *)")
        a(f"IF {t['voted']} < {t['clamp_min']} THEN")
        a(f"    {t['voted']} := {t['clamp_min']};")
        a(f"ELSIF {t['voted']} > {t['clamp_max']} THEN")
        a(f"    {t['voted']} := {t['clamp_max']};")
        a(f"END_IF;")
        a("")
        a(f"(* Alarm Reset & Re-qualification Logic for Triad {t['tag']} *)")
        a(f"IF bCmd_ResetAlarms THEN")
        a(f"    IF {t['fault1']} AND (ABS({t['ch1']} - {t['voted']}) <= {t['tol']}) THEN")
        a(f"        {t['fault1']} := FALSE; (* Re-qualify Channel 1 *)")
        a(f"    END_IF;")
        a(f"    IF {t['fault2']} AND (ABS({t['ch2']} - {t['voted']}) <= {t['tol']}) THEN")
        a(f"        {t['fault2']} := FALSE; (* Re-qualify Channel 2 *)")
        a(f"    END_IF;")
        a(f"    IF {t['fault3']} AND (ABS({t['ch3']} - {t['voted']}) <= {t['tol']}) THEN")
        a(f"        {t['fault3']} := FALSE; (* Re-qualify Channel 3 *)")
        a(f"    END_IF;")
        a(f"    IF (NOT {t['fault1']}) AND (NOT {t['fault2']}) AND (NOT {t['fault3']}) THEN")
        a(f"        {t['failed']} := FALSE;")
        a(f"        {t['timer']} := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    a("(* -------------------------------------------------------------------------------------------------- *)")
    a("(* REAL-TIME 3D LASER PROFILOMETER SIGNAL QUALIFICATION & TRANSIENT GLINT FILTER                     *)")
    a("(* -------------------------------------------------------------------------------------------------- *)")
    a("(* Verify optical reception intensity (15% to 98%) and sensor health *)")
    a("IF bIn_LaserProfilometer_Valid AND (NOT bIn_LaserProfilometer_Error) AND")
    a("   (rIn_LaserProfilometer_Intensity_Pct >= 15.0) AND (rIn_LaserProfilometer_Intensity_Pct <= 98.0) THEN")
    a("    (* Signal is optically valid: Validate physical plausibility *)")
    a("    IF (rIn_LaserProfilometer_Width_mm >= 3.0) AND (rIn_LaserProfilometer_Width_mm <= 35.0) AND")
    a("       (rIn_LaserProfilometer_Height_mm >= 0.5) AND (rIn_LaserProfilometer_Height_mm <= 18.0) THEN")
    a("        (* Apply Exponential Moving Average (EMA) glint suppression filter *)")
    a("        rOut_BeadWidthError_mm := rIn_LaserProfilometer_Width_mm - rIn_TargetBeadWidth_mm;")
    a("        rOut_BeadHeightError_mm := rIn_LaserProfilometer_Height_mm - rIn_TargetBeadHeight_mm;")
    a("        rOut_BeadCrossSectionArea_mm2 := (0.85 * rOut_BeadCrossSectionArea_mm2) + (0.15 * rIn_LaserProfilometer_Area_mm2);")
    a("    ELSE")
    a("        (* Plausibility limit violated: Hold prior valid measurements *)")
    a("        rOut_BeadWidthError_mm := rOut_BeadWidthError_mm;")
    a("        rOut_BeadHeightError_mm := rOut_BeadHeightError_mm;")
    a("    END_IF;")
    a("ELSE")
    a("    (* Optical dropout or reflection glint: Hold model estimated bead geometry *)")
    a("    rOut_BeadWidthError_mm := vecX_hat[4] - rIn_TargetBeadWidth_mm;")
    a("    rOut_BeadHeightError_mm := vecX_hat[5] - rIn_TargetBeadHeight_mm;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p2_tmr()
    print(f"p2_tmr: {len(content):,} chars, {len(content.splitlines()):,} lines")
