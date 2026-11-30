# scratch/electrolyte_p2_tmr.py
"""
Lumina IEC 61131-3 Synthetic Data Generator - Phase 2: Multi-Channel 2oo3 TMR Voting
Target: FB_Automotive_EV_BatteryCell_VacuumElectrolyteInjection
"""

def get_part2_lines():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION      *)")
    lines.append("(* Five Sensor Triads:                                                                                *)")
    lines.append("(*   1. Vacuum Chamber Capacitance Manometer Pressure [mbar]                                          *)")
    lines.append("(*   2. Dual-Tube Coriolis Liquid Mass Flow Rate [g/s]                                                *)")
    lines.append("(*   3. Cell Wetting Dynamic Impedance Spectroscopy (1 kHz EIS) [mOhm]                                *)")
    lines.append("(*   4. Glovebox Inert Atmosphere Trace Oxygen Analyzer [ppm]                                         *)")
    lines.append("(*   5. Glovebox Inert Atmosphere Trace Moisture Analyzer [ppm]                                       *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")
    
    # Pre-computation of scan delta in seconds
    lines.append("(* Convert execution task scan delta time to REAL seconds *)")
    lines.append("rScanDeltaSec := TIME_TO_REAL(tCycleScanDelta) / 1000.0;")
    lines.append("IF rScanDeltaSec <= 0.0001 THEN")
    lines.append("    rScanDeltaSec := 0.010; (* Default to 10 ms fallback if zero *)")
    lines.append("END_IF;")
    lines.append("")

    triads = [
        {
            "id": "VacManometer",
            "name": "Chamber Vacuum Capacitance Manometers",
            "unit": "mbar",
            "raw_inputs": ("rChamberPressureSensor_A", "rChamberPressureSensor_B", "rChamberPressureSensor_C"),
            "valid_inputs": ("bChamberPressureValid_A", "bChamberPressureValid_B", "bChamberPressureValid_C"),
            "discrepancy_limit": "0.08",
            "max_slew": "50.0", # mbar per scan
            "min_valid": "0.0001",
            "max_valid": "1200.0",
            "failsafe_val": "1013.25",
            "out_var": "rVotedChamberPressure_mbar"
        },
        {
            "id": "MassFlow",
            "name": "Dual Coriolis Liquid Electrolyte Mass Flow",
            "unit": "g/s",
            "raw_inputs": ("rCoriolisMassFlowSensor_A", "rCoriolisMassFlowSensor_B", "rCoriolisMassFlowSensor_C"),
            "valid_inputs": ("bCoriolisMeterValid_A", "bCoriolisMeterValid_B", "bCoriolisMeterValid_C"),
            "discrepancy_limit": "0.05",
            "max_slew": "2.5", # g/s per scan
            "min_valid": "-0.05",
            "max_valid": "25.0",
            "failsafe_val": "0.0",
            "out_var": "rVotedCoriolisMassFlow_gps"
        },
        {
            "id": "CellImpedance",
            "name": "Cell Wetting Dynamic EIS Charge Transfer Impedance Rct",
            "unit": "mOhm",
            "raw_inputs": ("rCellImpedanceReal_A", "rCellImpedanceReal_B", "rCellImpedanceReal_C"),
            "valid_inputs": ("bCellImpedanceValid_A", "bCellImpedanceValid_B", "bCellImpedanceValid_C"),
            "discrepancy_limit": "0.15",
            "max_slew": "1.0", # mOhm per scan
            "min_valid": "0.05",
            "max_valid": "50.0",
            "failsafe_val": "25.0",
            "out_var": "rVotedCellImpedanceRct_mOhm"
        },
        {
            "id": "GloveboxO2",
            "name": "Glovebox Inert Atmosphere Trace Oxygen (O2)",
            "unit": "ppm",
            "raw_inputs": ("rGloveboxO2_PPM_Sensor_A", "rGloveboxO2_PPM_Sensor_B", "rGloveboxO2_PPM_Sensor_C"),
            "valid_inputs": ("bGloveboxO2_Valid_A", "bGloveboxO2_Valid_B", "bGloveboxO2_Valid_C"),
            "discrepancy_limit": "0.20",
            "max_slew": "0.5", # ppm per scan
            "min_valid": "0.0",
            "max_valid": "100.0",
            "failsafe_val": "20.9", # failsafe high
            "out_var": "rVotedGloveboxO2_ppm"
        },
        {
            "id": "GloveboxH2O",
            "name": "Glovebox Inert Atmosphere Trace Moisture (H2O)",
            "unit": "ppm",
            "raw_inputs": ("rGloveboxH2O_PPM_Sensor_A", "rGloveboxH2O_PPM_Sensor_B", "rGloveboxH2O_PPM_Sensor_C"),
            "valid_inputs": ("bGloveboxH2O_Valid_A", "bGloveboxH2O_Valid_B", "bGloveboxH2O_Valid_C"),
            "discrepancy_limit": "0.20",
            "max_slew": "0.5", # ppm per scan
            "min_valid": "0.0",
            "max_valid": "100.0",
            "failsafe_val": "50.0", # failsafe high
            "out_var": "rVotedGloveboxH2O_ppm"
        }
    ]

    for t in triads:
        tid = t["id"]
        tname = t["name"]
        tunit = t["unit"]
        rawA, rawB, rawC = t["raw_inputs"]
        valA, valB, valC = t["valid_inputs"]
        dlim = t["discrepancy_limit"]
        mslew = t["max_slew"]
        min_v = t["min_valid"]
        max_v = t["max_valid"]
        fail_v = t["failsafe_val"]
        out_v = t["out_var"]

        lines.append(f"(* ===================================================================================== *)")
        lines.append(f"(* 2oo3 TMR PROCESSING MODULE: {tname} [{tunit}] *)")
        lines.append(f"(* ===================================================================================== *)")
        lines.append(f"rTMR_{tid}_ChA := {rawA};")
        lines.append(f"rTMR_{tid}_ChB := {rawB};")
        lines.append(f"rTMR_{tid}_ChC := {rawC};")
        lines.append("")

        # Sensor validity and sanity limits check
        lines.append(f"(* Sensor Channel Diagnostics & Range Boundary Checking *)")
        lines.append(f"IF (NOT {valA}) OR (rTMR_{tid}_ChA < {min_v}) OR (rTMR_{tid}_ChA > {max_v}) THEN")
        lines.append(f"    bTMR_{tid}_FaultChA := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF (NOT {valB}) OR (rTMR_{tid}_ChB < {min_v}) OR (rTMR_{tid}_ChB > {max_v}) THEN")
        lines.append(f"    bTMR_{tid}_FaultChB := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF (NOT {valC}) OR (rTMR_{tid}_ChC < {min_v}) OR (rTMR_{tid}_ChC > {max_v}) THEN")
        lines.append(f"    bTMR_{tid}_FaultChC := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Cross-channel difference computation
        lines.append(f"(* Inter-Channel Cross-Discrepancy Absolute Differences *)")
        lines.append(f"rTMR_{tid}_DiffAB := ABS(rTMR_{tid}_ChA - rTMR_{tid}_ChB);")
        lines.append(f"rTMR_{tid}_DiffBC := ABS(rTMR_{tid}_ChB - rTMR_{tid}_ChC);")
        lines.append(f"rTMR_{tid}_DiffCA := ABS(rTMR_{tid}_ChC - rTMR_{tid}_ChA);")
        lines.append("")

        # Discrepancy accumulation timers
        lines.append(f"(* Discrepancy Persistence Integration Timers *)")
        lines.append(f"IF (rTMR_{tid}_DiffAB > rTMR_{tid}_DiscrepancyLimit) AND (NOT bTMR_{tid}_FaultChA) AND (NOT bTMR_{tid}_FaultChB) THEN")
        lines.append(f"    tTMR_{tid}_TimerAB := tTMR_{tid}_TimerAB + tCycleScanDelta;")
        lines.append(f"ELSE")
        lines.append(f"    IF tTMR_{tid}_TimerAB > tCycleScanDelta THEN")
        lines.append(f"        tTMR_{tid}_TimerAB := tTMR_{tid}_TimerAB - tCycleScanDelta;")
        lines.append(f"    ELSE")
        lines.append(f"        tTMR_{tid}_TimerAB := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF (rTMR_{tid}_DiffBC > rTMR_{tid}_DiscrepancyLimit) AND (NOT bTMR_{tid}_FaultChB) AND (NOT bTMR_{tid}_FaultChC) THEN")
        lines.append(f"    tTMR_{tid}_TimerBC := tTMR_{tid}_TimerBC + tCycleScanDelta;")
        lines.append(f"ELSE")
        lines.append(f"    IF tTMR_{tid}_TimerBC > tCycleScanDelta THEN")
        lines.append(f"        tTMR_{tid}_TimerBC := tTMR_{tid}_TimerBC - tCycleScanDelta;")
        lines.append(f"    ELSE")
        lines.append(f"        tTMR_{tid}_TimerBC := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF (rTMR_{tid}_DiffCA > rTMR_{tid}_DiscrepancyLimit) AND (NOT bTMR_{tid}_FaultChC) AND (NOT bTMR_{tid}_FaultChA) THEN")
        lines.append(f"    tTMR_{tid}_TimerCA := tTMR_{tid}_TimerCA + tCycleScanDelta;")
        lines.append(f"ELSE")
        lines.append(f"    IF tTMR_{tid}_TimerCA > tCycleScanDelta THEN")
        lines.append(f"        tTMR_{tid}_TimerCA := tTMR_{tid}_TimerCA - tCycleScanDelta;")
        lines.append(f"    ELSE")
        lines.append(f"        tTMR_{tid}_TimerCA := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Fault isolation logic
        lines.append(f"(* Fault Isolation: Correlated Discrepancy Triangulation *)")
        lines.append(f"IF (tTMR_{tid}_TimerAB >= tTMR_{tid}_FaultTimeout) AND (tTMR_{tid}_TimerCA >= tTMR_{tid}_FaultTimeout) THEN")
        lines.append(f"    bTMR_{tid}_FaultChA := TRUE; (* Channel A is the common outlier *)")
        lines.append(f"END_IF;")
        lines.append(f"IF (tTMR_{tid}_TimerAB >= tTMR_{tid}_FaultTimeout) AND (tTMR_{tid}_TimerBC >= tTMR_{tid}_FaultTimeout) THEN")
        lines.append(f"    bTMR_{tid}_FaultChB := TRUE; (* Channel B is the common outlier *)")
        lines.append(f"END_IF;")
        lines.append(f"IF (tTMR_{tid}_TimerBC >= tTMR_{tid}_FaultTimeout) AND (tTMR_{tid}_TimerCA >= tTMR_{tid}_FaultTimeout) THEN")
        lines.append(f"    bTMR_{tid}_FaultChC := TRUE; (* Channel C is the common outlier *)")
        lines.append(f"END_IF;")
        lines.append("")

        # Fault reset unlatch
        lines.append(f"(* Fault Unlatch on System Reset Request *)")
        lines.append(f"IF bResetFaults THEN")
        lines.append(f"    IF {valA} AND (rTMR_{tid}_ChA >= {min_v}) AND (rTMR_{tid}_ChA <= {max_v}) THEN")
        lines.append(f"        bTMR_{tid}_FaultChA := FALSE;")
        lines.append(f"        tTMR_{tid}_TimerAB := T#0MS;")
        lines.append(f"        tTMR_{tid}_TimerCA := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {valB} AND (rTMR_{tid}_ChB >= {min_v}) AND (rTMR_{tid}_ChB <= {max_v}) THEN")
        lines.append(f"        bTMR_{tid}_FaultChB := FALSE;")
        lines.append(f"        tTMR_{tid}_TimerAB := T#0MS;")
        lines.append(f"        tTMR_{tid}_TimerBC := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF {valC} AND (rTMR_{tid}_ChC >= {min_v}) AND (rTMR_{tid}_ChC <= {max_v}) THEN")
        lines.append(f"        bTMR_{tid}_FaultChC := FALSE;")
        lines.append(f"        tTMR_{tid}_TimerBC := T#0MS;")
        lines.append(f"        tTMR_{tid}_TimerCA := T#0MS;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Degradation Mode and Voting Selection
        lines.append(f"(* 2oo3 -> 1oo2 -> 1oo1 -> 0oo3 Multi-Tier Bumpless Degradation FSM *)")
        lines.append(f"IF (NOT bTMR_{tid}_FaultChA) AND (NOT bTMR_{tid}_FaultChB) AND (NOT bTMR_{tid}_FaultChC) THEN")
        lines.append(f"    (* All 3 channels fully functional: True Median Selection *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 0; (* Nominal 2oo3 *)")
        lines.append(f"    IF (rTMR_{tid}_ChA >= rTMR_{tid}_ChB AND rTMR_{tid}_ChA <= rTMR_{tid}_ChC) OR (rTMR_{tid}_ChA >= rTMR_{tid}_ChC AND rTMR_{tid}_ChA <= rTMR_{tid}_ChB) THEN")
        lines.append(f"        rTempFloat1 := rTMR_{tid}_ChA;")
        lines.append(f"    ELSIF (rTMR_{tid}_ChB >= rTMR_{tid}_ChA AND rTMR_{tid}_ChB <= rTMR_{tid}_ChC) OR (rTMR_{tid}_ChB >= rTMR_{tid}_ChC AND rTMR_{tid}_ChB <= rTMR_{tid}_ChA) THEN")
        lines.append(f"        rTempFloat1 := rTMR_{tid}_ChB;")
        lines.append(f"    ELSE")
        lines.append(f"        rTempFloat1 := rTMR_{tid}_ChC;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bTMR_{tid}_FaultChA AND (NOT bTMR_{tid}_FaultChB) AND (NOT bTMR_{tid}_FaultChC) THEN")
        lines.append(f"    (* Ch A failed: Degraded 1oo2 between Ch B and Ch C *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 1; (* Degraded 1oo2 *)")
        lines.append(f"    rTempFloat1 := (rTMR_{tid}_ChB + rTMR_{tid}_ChC) * 0.5;")
        lines.append(f"ELSIF bTMR_{tid}_FaultChB AND (NOT bTMR_{tid}_FaultChA) AND (NOT bTMR_{tid}_FaultChC) THEN")
        lines.append(f"    (* Ch B failed: Degraded 1oo2 between Ch A and Ch C *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 1; (* Degraded 1oo2 *)")
        lines.append(f"    rTempFloat1 := (rTMR_{tid}_ChA + rTMR_{tid}_ChC) * 0.5;")
        lines.append(f"ELSIF bTMR_{tid}_FaultChC AND (NOT bTMR_{tid}_FaultChA) AND (NOT bTMR_{tid}_FaultChB) THEN")
        lines.append(f"    (* Ch C failed: Degraded 1oo2 between Ch A and Ch B *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 1; (* Degraded 1oo2 *)")
        lines.append(f"    rTempFloat1 := (rTMR_{tid}_ChA + rTMR_{tid}_ChB) * 0.5;")
        lines.append(f"ELSIF (NOT bTMR_{tid}_FaultChA) AND bTMR_{tid}_FaultChB AND bTMR_{tid}_FaultChC THEN")
        lines.append(f"    (* Only Ch A healthy: Severely Degraded 1oo1 *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 2; (* Degraded 1oo1 *)")
        lines.append(f"    rTempFloat1 := rTMR_{tid}_ChA;")
        lines.append(f"ELSIF bTMR_{tid}_FaultChA AND (NOT bTMR_{tid}_FaultChB) AND bTMR_{tid}_FaultChC THEN")
        lines.append(f"    (* Only Ch B healthy: Severely Degraded 1oo1 *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 2; (* Degraded 1oo1 *)")
        lines.append(f"    rTempFloat1 := rTMR_{tid}_ChB;")
        lines.append(f"ELSIF bTMR_{tid}_FaultChA AND bTMR_{tid}_FaultChB AND (NOT bTMR_{tid}_FaultChC) THEN")
        lines.append(f"    (* Only Ch C healthy: Severely Degraded 1oo1 *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 2; (* Degraded 1oo1 *)")
        lines.append(f"    rTempFloat1 := rTMR_{tid}_ChC;")
        lines.append(f"ELSE")
        lines.append(f"    (* Complete Triad Failure: 0oo3 Fail-Safe Lockout *)")
        lines.append(f"    nTMR_{tid}_DegradedMode := 3; (* Failsafe Lockout *)")
        lines.append(f"    rTempFloat1 := {fail_v}; (* Safe physical fallback constant *)")
        lines.append(f"END_IF;")
        lines.append("")

        # Bumpless rate-of-change filter
        lines.append(f"(* Bumpless Dynamic Slew-Rate Clamping Filter *)")
        lines.append(f"IF NOT bFirstScanInitDone THEN")
        lines.append(f"    rTMR_{tid}_VotedPrev := rTempFloat1;")
        lines.append(f"    rTMR_{tid}_VotedOutput := rTempFloat1;")
        lines.append(f"    rTMR_{tid}_RateOfChange := 0.0;")
        lines.append(f"ELSE")
        lines.append(f"    rTempFloat2 := (rTempFloat1 - rTMR_{tid}_VotedPrev) / rScanDeltaSec;")
        lines.append(f"    rTMR_{tid}_RateOfChange := rTempFloat2;")
        lines.append(f"    IF (rTempFloat1 - rTMR_{tid}_VotedPrev) > ({mslew} * rScanDeltaSec * 10.0) THEN")
        lines.append(f"        rTMR_{tid}_VotedOutput := rTMR_{tid}_VotedPrev + ({mslew} * rScanDeltaSec * 10.0);")
        lines.append(f"    ELSIF (rTMR_{tid}_VotedPrev - rTempFloat1) > ({mslew} * rScanDeltaSec * 10.0) THEN")
        lines.append(f"        rTMR_{tid}_VotedOutput := rTMR_{tid}_VotedPrev - ({mslew} * rScanDeltaSec * 10.0);")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{tid}_VotedOutput := rTempFloat1;")
        lines.append(f"    END_IF;")
        lines.append(f"    rTMR_{tid}_VotedPrev := rTMR_{tid}_VotedOutput;")
        lines.append(f"END_IF;")
        lines.append(f"{out_v} := rTMR_{tid}_VotedOutput;")
        lines.append("")

    # Additional measurement mappings
    lines.append("(* Additional Voted Measurement Direct Bindings *)")
    lines.append("rVotedChamberPressure := rTMR_VacManometer_VotedOutput;")
    lines.append("rVotedMassFlowRate := rTMR_MassFlow_VotedOutput;")
    lines.append("rVotedCellImpedanceRct := rTMR_CellImpedance_VotedOutput;")
    lines.append("rVotedGloveboxO2 := rTMR_GloveboxO2_VotedOutput;")
    lines.append("rVotedGloveboxH2O := rTMR_GloveboxH2O_VotedOutput;")
    lines.append("rVotedCellImpedanceR0_mOhm := (rCellImpedanceReal_A + rCellImpedanceReal_B + rCellImpedanceReal_C) / 3.0;")
    lines.append("rVotedCellImpedanceR0 := rVotedCellImpedanceR0_mOhm;")
    lines.append("")

    return lines

if __name__ == "__main__":
    code = "\n".join(get_part2_lines())
    print(f"Phase 2 Line Count: {len(get_part2_lines()):,}")
    print(f"Phase 2 Character Count: {len(code):,}")
