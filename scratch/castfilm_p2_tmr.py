# scratch/castfilm_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation
Sensor Triads:
1. Radiometric Beta-Gauge Web Thickness Sensors [um]
2. Primary Cast Roll Surface Temperature RTD Transducers [deg C]
3. 7-Layer Co-Extrusion Feedblock Melt Pressure Transducers [bar]
4. Multi-Chamber Vacuum Box Static Depression Manometers [mbar]
5. Chill Roll Exit Web Tension Load Cells [N]
"""

def generate_phase2_tmr() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    lines.append("(* Internal Power-Up Cold Start Initialization *)")
    lines.append("IF NOT bSystemInitialized THEN")
    lines.append("    rVoted_Thickness_um        := rTargetFilmThickness_um;")
    lines.append("    rVoted_CastRollTemp_degC   := rTargetCastRollTemp_degC;")
    lines.append("    rVoted_FeedblockPress_bar  := rTargetFeedblockPressure_bar;")
    lines.append("    rVoted_VacuumPressure_mbar := rTargetVacuumDepression_mbar;")
    lines.append("    rVoted_WebTension_N        := rTargetWebTension_N;")
    lines.append("    bSystemInitialized         := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    triads = [
        {
            "num": 1,
            "name": "RADIOMETRIC BETA-GAUGE WEB THICKNESS SENSOR TRIAD",
            "unit": "um",
            "prefix": "BetaGauge",
            "inA": "rBetaGauge_Thick_ChA", "inB": "rBetaGauge_Thick_ChB", "inC": "rBetaGauge_Thick_ChC",
            "hlthA": "bBetaGauge_Healthy_ChA", "hlthB": "bBetaGauge_Healthy_ChB", "hlthC": "bBetaGauge_Healthy_ChC",
            "out": "rVoted_Thickness_um",
            "timer": "rTMR_BetaGauge_Discrepancy_Timer",
            "deg": "bTMR_BetaGauge_Degraded",
            "flt": "bTMR_BetaGauge_Faulted",
            "min_val": "5.0", "max_val": "250.0",
            "tol": "1.20",
            "time_limit": "0.50",
            "default_val": "50.0"
        },
        {
            "num": 2,
            "name": "PRIMARY CAST ROLL SURFACE RTD SENSOR TRIAD",
            "unit": "deg C",
            "prefix": "CastRoll",
            "inA": "rCastRoll_Temp_ChA", "inB": "rCastRoll_Temp_ChB", "inC": "rCastRoll_Temp_ChC",
            "hlthA": "bCastRoll_Temp_Healthy_ChA", "hlthB": "bCastRoll_Temp_Healthy_ChB", "hlthC": "bCastRoll_Temp_Healthy_ChC",
            "out": "rVoted_CastRollTemp_degC",
            "timer": "rTMR_CastRoll_Discrepancy_Timer",
            "deg": "bTMR_CastRoll_Degraded",
            "flt": "bTMR_CastRoll_Faulted",
            "min_val": "5.0", "max_val": "85.0",
            "tol": "0.80",
            "time_limit": "1.00",
            "default_val": "18.5"
        },
        {
            "num": 3,
            "name": "7-LAYER CO-EXTRUSION FEEDBLOCK MELT PRESSURE SENSOR TRIAD",
            "unit": "bar",
            "prefix": "Feedblock",
            "inA": "rFeedblock_Press_ChA", "inB": "rFeedblock_Press_ChB", "inC": "rFeedblock_Press_ChC",
            "hlthA": "bFeedblock_Press_Healthy_ChA", "hlthB": "bFeedblock_Press_Healthy_ChB", "hlthC": "bFeedblock_Press_Healthy_ChC",
            "out": "rVoted_FeedblockPress_bar",
            "timer": "rTMR_Feedblock_Discrepancy_Timer",
            "deg": "bTMR_Feedblock_Degraded",
            "flt": "bTMR_Feedblock_Faulted",
            "min_val": "10.0", "max_val": "450.0",
            "tol": "5.00",
            "time_limit": "0.40",
            "default_val": "145.0"
        },
        {
            "num": 4,
            "name": "MULTI-CHAMBER VACUUM BOX STATIC DEPRESSION MANOMETER TRIAD",
            "unit": "mbar",
            "prefix": "VacuumBox",
            "inA": "rVacuumBox_Press_ChA", "inB": "rVacuumBox_Press_ChB", "inC": "rVacuumBox_Press_ChC",
            "hlthA": "bVacuumBox_Press_Healthy_ChA", "hlthB": "bVacuumBox_Press_Healthy_ChB", "hlthC": "bVacuumBox_Press_Healthy_ChC",
            "out": "rVoted_VacuumPressure_mbar",
            "timer": "rTMR_VacuumBox_Discrepancy_Timer",
            "deg": "bTMR_VacuumBox_Degraded",
            "flt": "bTMR_VacuumBox_Faulted",
            "min_val": "-25.0", "max_val": "2.0",
            "tol": "0.40",
            "time_limit": "0.60",
            "default_val": "-4.50"
        },
        {
            "num": 5,
            "name": "CHILL ROLL EXIT WEB TENSION PRECISION LOAD CELL TRIAD",
            "unit": "N",
            "prefix": "WebTension",
            "inA": "rWebTension_Exit_ChA", "inB": "rWebTension_Exit_ChB", "inC": "rWebTension_Exit_ChC",
            "hlthA": "bWebTension_Healthy_ChA", "hlthB": "bWebTension_Healthy_ChB", "hlthC": "bWebTension_Healthy_ChC",
            "out": "rVoted_WebTension_N",
            "timer": "rTMR_WebTension_Discrepancy_Timer",
            "deg": "bTMR_WebTension_Degraded",
            "flt": "bTMR_WebTension_Faulted",
            "min_val": "10.0", "max_val": "2500.0",
            "tol": "25.0",
            "time_limit": "0.30",
            "default_val": "450.0"
        }
    ]

    for t in triads:
        p = t["prefix"]
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* TRIAD {t['num']}: {t['name']} [{t['unit']}] *)")
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Local Channel Validity Verification *)")
        lines.append(f"IF ({t['inA']} < {t['min_val']}) OR ({t['inA']} > {t['max_val']}) OR (NOT {t['hlthA']}) THEN")
        lines.append(f"    bTMR_{p}_ChA_Valid := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChA_Valid := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['inB']} < {t['min_val']}) OR ({t['inB']} > {t['max_val']}) OR (NOT {t['hlthB']}) THEN")
        lines.append(f"    bTMR_{p}_ChB_Valid := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChB_Valid := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['inC']} < {t['min_val']}) OR ({t['inC']} > {t['max_val']}) OR (NOT {t['hlthC']}) THEN")
        lines.append(f"    bTMR_{p}_ChC_Valid := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChC_Valid := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Cross-Channel Absolute Discrepancy Computations *)")
        lines.append(f"rDiff_{p}_AB := ABS({t['inA']} - {t['inB']});")
        lines.append(f"rDiff_{p}_BC := ABS({t['inB']} - {t['inC']});")
        lines.append(f"rDiff_{p}_CA := ABS({t['inC']} - {t['inA']});")
        lines.append("")
        lines.append(f"(* Discrepancy Timer Accumulation Logic *)")
        lines.append(f"IF (bTMR_{p}_ChA_Valid AND bTMR_{p}_ChB_Valid AND bTMR_{p}_ChC_Valid) THEN")
        lines.append(f"    IF (rDiff_{p}_AB > {t['tol']}) OR (rDiff_{p}_BC > {t['tol']}) OR (rDiff_{p}_CA > {t['tol']}) THEN")
        lines.append(f"        {t['timer']} := {t['timer']} + rDeltaTime_Scan_s;")
        lines.append(f"    ELSE")
        lines.append(f"        IF ({t['timer']} > 0.0) THEN")
        lines.append(f"            {t['timer']} := {t['timer']} - (rDeltaTime_Scan_s * 0.5);")
        lines.append(f"            IF ({t['timer']} < 0.0) THEN")
        lines.append(f"                {t['timer']} := 0.0;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timer']} := {t['time_limit']} + 0.1;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* 2oo3 Voting & Bumpless Degradation Decision Tree *)")
        lines.append(f"IF (bTMR_{p}_ChA_Valid AND bTMR_{p}_ChB_Valid AND bTMR_{p}_ChC_Valid AND ({t['timer']} <= {t['time_limit']})) THEN")
        lines.append(f"    (* All 3 Channels Healthy: Optimal Median Selector *)")
        lines.append(f"    IF (({t['inA']} <= {t['inB']} AND {t['inB']} <= {t['inC']}) OR ({t['inC']} <= {t['inB']} AND {t['inB']} <= {t['inA']})) THEN")
        lines.append(f"        {t['out']} := {t['inB']};")
        lines.append(f"    ELSIF (({t['inB']} <= {t['inA']} AND {t['inA']} <= {t['inC']}) OR ({t['inC']} <= {t['inA']} AND {t['inA']} <= {t['inB']})) THEN")
        lines.append(f"        {t['out']} := {t['inA']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['out']} := {t['inC']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['deg']} := FALSE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSIF (bTMR_{p}_ChA_Valid AND bTMR_{p}_ChB_Valid AND (NOT bTMR_{p}_ChC_Valid OR (rDiff_{p}_AB <= {t['tol']}))) THEN")
        lines.append(f"    (* Channel C Degraded: 1oo2 Average of Channels A and B *)")
        lines.append(f"    {t['out']} := ({t['inA']} + {t['inB']}) * 0.5;")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSIF (bTMR_{p}_ChB_Valid AND bTMR_{p}_ChC_Valid AND (NOT bTMR_{p}_ChA_Valid OR (rDiff_{p}_BC <= {t['tol']}))) THEN")
        lines.append(f"    (* Channel A Degraded: 1oo2 Average of Channels B and C *)")
        lines.append(f"    {t['out']} := ({t['inB']} + {t['inC']}) * 0.5;")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSIF (bTMR_{p}_ChA_Valid AND bTMR_{p}_ChC_Valid AND (NOT bTMR_{p}_ChB_Valid OR (rDiff_{p}_CA <= {t['tol']}))) THEN")
        lines.append(f"    (* Channel B Degraded: 1oo2 Average of Channels A and C *)")
        lines.append(f"    {t['out']} := ({t['inA']} + {t['inC']}) * 0.5;")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSIF (bTMR_{p}_ChA_Valid AND (NOT bTMR_{p}_ChB_Valid) AND (NOT bTMR_{p}_ChC_Valid)) THEN")
        lines.append(f"    (* Severe Degradation: Fallback to Sole Channel A *)")
        lines.append(f"    {t['out']} := {t['inA']};")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSIF (bTMR_{p}_ChB_Valid AND (NOT bTMR_{p}_ChA_Valid) AND (NOT bTMR_{p}_ChC_Valid)) THEN")
        lines.append(f"    (* Severe Degradation: Fallback to Sole Channel B *)")
        lines.append(f"    {t['out']} := {t['inB']};")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSIF (bTMR_{p}_ChC_Valid AND (NOT bTMR_{p}_ChA_Valid) AND (NOT bTMR_{p}_ChB_Valid)) THEN")
        lines.append(f"    (* Severe Degradation: Fallback to Sole Channel C *)")
        lines.append(f"    {t['out']} := {t['inC']};")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Total Sensor Triad Failure: Hold Last Valid or Safe Constant *)")
        lines.append(f"    IF ({t['out']} <= 0.0) THEN")
        lines.append(f"        {t['out']} := {t['default_val']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['deg']} := TRUE;")
        lines.append(f"    {t['flt']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_tmr()
    print(f"Generated Phase 2: {len(content):,} characters, {content.count(chr(10))+1} lines")
