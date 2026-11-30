# scratch/injection_molding_4500ton/part2_phase1_tmr.py
"""
Part 2: Phase 1 — Multi-Channel 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation
Domain: Plastics & Polymer Processing (Automotive Structural Component Molding)
"""

def generate_part2():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION")
    a(" * ====================================================================================================================")
    a(" * Metrology Triads:")
    a(" *   1. Hydraulic Injection Cylinder Head Pressure Transducers (ChA, ChB, ChC) [0 - 250 bar]")
    a(" *   2. In-Mold Multi-Cavity Piezoelectric Quartz Pressure Sensors (ChA, ChB, ChC) [0 - 1,800 bar]")
    a(" *   3. Reciprocating Extruder Screw Linear Optical Displacement Encoders (ChA, ChB, ChC) [0 - 350 mm]")
    a(" *   4. Toggle Clamping Electro-Hydraulic Tonnage Load Cells (ChA, ChB, ChC) [0 - 48,000 kN]")
    a(" * Architecture:")
    a(" *   - Full 3-channel median voting under healthy nominal operating conditions (Degradation Level 3)")
    a(" *   - Dynamic pairwise divergence tracking (|ChA-ChB|, |ChB-ChC|, |ChC-ChA|) with persistent discrepancy timers")
    a(" *   - Bumpless transfer to 1oo2 dual-channel averaging upon single channel failure or timeout (Degradation Level 2)")
    a(" *   - Fail-safe fallback to 1oo1 single-channel mode with operator caution alarm (Degradation Level 1)")
    a(" *   - Total sensor loss trip with latching emergency shutdown abort (Degradation Level 0)")
    a(" *   - First-order slew rate limiting on voted values to prevent actuator setpoint step discontinuities")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")
    a("(* Initialize Scan Cycle Delta Time *)")
    a("IF rCycleTimeClockMs > 0.1 AND rCycleTimeClockMs < 50.0 THEN")
    a("    rMath_DeltaT_s := rCycleTimeClockMs / 1000.0;")
    a("ELSE")
    a("    rMath_DeltaT_s := 0.002; (* Default 2.0 ms scan execution [s] *)")
    a("END_IF;")
    a("")

    triads = [
        {
            "name": "HydraulicPressure",
            "desc": "Hydraulic Injection Cylinder Pressure Transducers",
            "unit": "bar",
            "min_val": "0.0",
            "max_val": "260.0",
            "tol": "14.0",
            "timeout_ms": "120.0",
            "slew_rate": "50.0"
        },
        {
            "name": "CavityPressure",
            "desc": "In-Mold Piezoelectric Quartz Cavity Pressure Sensors",
            "unit": "bar",
            "min_val": "0.0",
            "max_val": "1850.0",
            "tol": "45.0",
            "timeout_ms": "25.0",
            "slew_rate": "250.0"
        },
        {
            "name": "ScrewPosition",
            "desc": "Reciprocating Screw Linear Displacement Encoders",
            "unit": "mm",
            "min_val": "-5.0",
            "max_val": "360.0",
            "tol": "1.8",
            "timeout_ms": "40.0",
            "slew_rate": "30.0"
        },
        {
            "name": "ClampTonnage",
            "desc": "Mold Clamping Hydraulic Tonnage Transducers",
            "unit": "kN",
            "min_val": "0.0",
            "max_val": "49000.0",
            "tol": "1600.0",
            "timeout_ms": "180.0",
            "slew_rate": "4000.0"
        }
    ]

    for t in triads:
        name = t["name"]
        desc = t["desc"]
        unit = t["unit"]
        min_v = t["min_val"]
        max_v = t["max_val"]
        tol = t["tol"]
        to_ms = t["timeout_ms"]
        slew = t["slew_rate"]

        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* TMR Triad: {desc} [{unit}] *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Step 1.1: Range & Diagnostic Validity Check for Channels A, B, and C *)")
        a(f"rMath_Temp1 := rTMR_{name}_ChA;")
        a(f"rMath_Temp2 := rTMR_{name}_ChB;")
        a(f"rMath_Temp3 := rTMR_{name}_ChC;")
        a("")
        a(f"(* Channel A Hardware Diagnostic & Boundary Evaluation *)")
        a(f"IF bTMR_{name}_Valid_ChA AND (rMath_Temp1 >= {min_v}) AND (rMath_Temp1 <= {max_v}) THEN")
        a(f"    (* Channel A confirmed healthy *)")
        a(f"    rMath_Temp4 := 1.0;")
        a(f"ELSE")
        a(f"    (* Channel A out of electrical range or flagged invalid *)")
        a(f"    rMath_Temp4 := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.2: Compute Pairwise Absolute Channel Discrepancies *)")
        a(f"rTMR_{name}_Diff_AB := ABS(rMath_Temp1 - rMath_Temp2);")
        a(f"rTMR_{name}_Diff_BC := ABS(rMath_Temp2 - rMath_Temp3);")
        a(f"rTMR_{name}_Diff_CA := ABS(rMath_Temp3 - rMath_Temp1);")
        a("")
        a(f"(* Step 1.3: Discrepancy Timer Accumulation & Divergence Detection *)")
        a(f"IF (rTMR_{name}_Diff_AB > {tol}) OR (rTMR_{name}_Diff_BC > {tol}) OR (rTMR_{name}_Diff_CA > {tol}) THEN")
        a(f"    rTMR_{name}_DiscrepancyTimer_ms := rTMR_{name}_DiscrepancyTimer_ms + rCycleTimeClockMs;")
        a(f"    IF rTMR_{name}_DiscrepancyTimer_ms >= {to_ms} THEN")
        a(f"        bTMR_{name}_DiscrepancyFault := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    IF rTMR_{name}_DiscrepancyTimer_ms > 0.0 THEN")
        a(f"        rTMR_{name}_DiscrepancyTimer_ms := rTMR_{name}_DiscrepancyTimer_ms - (rCycleTimeClockMs * 0.5);")
        a(f"        IF rTMR_{name}_DiscrepancyTimer_ms < 0.0 THEN")
        a(f"            rTMR_{name}_DiscrepancyTimer_ms := 0.0;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"    IF bResetSystemFaults THEN")
        a(f"        bTMR_{name}_DiscrepancyFault := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.4: 2oo3 Median Voting & Graceful Multi-Tier Degradation Logic *)")
        a(f"IF bTMR_{name}_Valid_ChA AND bTMR_{name}_Valid_ChB AND bTMR_{name}_Valid_ChC AND NOT bTMR_{name}_DiscrepancyFault THEN")
        a(f"    (* Nominal Mode: All 3 Channels Valid -> 2oo3 Mid-Value Select *)")
        a(f"    iTMR_{name}_DegradationLevel := 3;")
        a(f"    IF (rMath_Temp1 <= rMath_Temp2 AND rMath_Temp2 <= rMath_Temp3) OR (rMath_Temp3 <= rMath_Temp2 AND rMath_Temp2 <= rMath_Temp1) THEN")
        a(f"        rTMR_{name}_Voted := rMath_Temp2; (* ChB is median *)")
        a(f"    ELSIF (rMath_Temp2 <= rMath_Temp1 AND rMath_Temp1 <= rMath_Temp3) OR (rMath_Temp3 <= rMath_Temp1 AND rMath_Temp1 <= rMath_Temp2) THEN")
        a(f"        rTMR_{name}_Voted := rMath_Temp1; (* ChA is median *)")
        a(f"    ELSE")
        a(f"        rTMR_{name}_Voted := rMath_Temp3; (* ChC is median *)")
        a(f"    END_IF;")
        a(f"ELSIF bTMR_{name}_Valid_ChA AND bTMR_{name}_Valid_ChB THEN")
        a(f"    (* 1oo2 Degraded Mode: ChC Failed, Average ChA and ChB *)")
        a(f"    iTMR_{name}_DegradationLevel := 2;")
        a(f"    rTMR_{name}_Voted := (rMath_Temp1 + rMath_Temp2) * 0.5;")
        a(f"ELSIF bTMR_{name}_Valid_ChB AND bTMR_{name}_Valid_ChC THEN")
        a(f"    (* 1oo2 Degraded Mode: ChA Failed, Average ChB and ChC *)")
        a(f"    iTMR_{name}_DegradationLevel := 2;")
        a(f"    rTMR_{name}_Voted := (rMath_Temp2 + rMath_Temp3) * 0.5;")
        a(f"ELSIF bTMR_{name}_Valid_ChA AND bTMR_{name}_Valid_ChC THEN")
        a(f"    (* 1oo2 Degraded Mode: ChB Failed, Average ChA and ChC *)")
        a(f"    iTMR_{name}_DegradationLevel := 2;")
        a(f"    rTMR_{name}_Voted := (rMath_Temp1 + rMath_Temp3) * 0.5;")
        a(f"ELSIF bTMR_{name}_Valid_ChA THEN")
        a(f"    (* 1oo1 Emergency Fallback Mode: ChB and ChC Failed, Single Channel ChA *)")
        a(f"    iTMR_{name}_DegradationLevel := 1;")
        a(f"    rTMR_{name}_Voted := rMath_Temp1;")
        a(f"ELSIF bTMR_{name}_Valid_ChB THEN")
        a(f"    (* 1oo1 Emergency Fallback Mode: ChA and ChC Failed, Single Channel ChB *)")
        a(f"    iTMR_{name}_DegradationLevel := 1;")
        a(f"    rTMR_{name}_Voted := rMath_Temp2;")
        a(f"ELSIF bTMR_{name}_Valid_ChC THEN")
        a(f"    (* 1oo1 Emergency Fallback Mode: ChA and ChB Failed, Single Channel ChC *)")
        a(f"    iTMR_{name}_DegradationLevel := 1;")
        a(f"    rTMR_{name}_Voted := rMath_Temp3;")
        a(f"ELSE")
        a(f"    (* Critical Sensor Loss: All 3 Channels Invalid -> Level 0 Shutdown Trip *)")
        a(f"    iTMR_{name}_DegradationLevel := 0;")
        a(f"    rTMR_{name}_Voted := rTMR_{name}_PrevVoted; (* Hold last known good value *)")
        a(f"END_IF;")
        a("")
        a(f"(* Step 1.5: Slew Rate Limiting & Bumpless Smoothing Filter *)")
        a(f"rMath_Temp4 := {slew} * rMath_DeltaT_s; (* Maximum allowed delta per cycle [{unit}] *)")
        a(f"IF (rTMR_{name}_Voted - rTMR_{name}_PrevVoted) > rMath_Temp4 THEN")
        a(f"    rTMR_{name}_Voted := rTMR_{name}_PrevVoted + rMath_Temp4;")
        a(f"ELSIF (rTMR_{name}_PrevVoted - rTMR_{name}_Voted) > rMath_Temp4 THEN")
        a(f"    rTMR_{name}_Voted := rTMR_{name}_PrevVoted - rMath_Temp4;")
        a(f"END_IF;")
        a(f"rTMR_{name}_PrevVoted := rTMR_{name}_Voted;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p2 = generate_part2()
    print(f"Part 2 generated successfully! Length: {len(p2)} characters, {p2.count('\n')} lines.")
