# scratch/thermoforming_multistation/gen_p1_tmr.py
"""
Part 1: Phase 1 — Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation
Asset: High-Speed Multi-Station Continuous Inline Thermoforming Packaging Machine
Block: FB_Plastics_Thermoforming_MultiStation_InlineTrim_ServoPlug
"""

def generate_part1():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION")
    a(" * ====================================================================================================================")
    a(" * Architecture Overview:")
    a(" *   Six critical sensor triads are monitored with high-integrity 2-out-of-3 (2oo3) Triple Modular Redundancy:")
    a(" *     Triad 1: Top IR Sheet Pyrometer Temperature Sensors (Tolerance: 3.5 [deg C], Discrepancy Dwell: 50 [ms])")
    a(" *     Triad 2: Mold Clamping Press 800 kN Dynamic Tonnage Transducers (Tolerance: 25.0 [kN], Discrepancy Dwell: 20 [ms])")
    a(" *     Triad 3: Forming Cavity Dynamic Air Pressure Transducers (Tolerance: 0.18 [bar], Discrepancy Dwell: 10 [ms])")
    a(" *     Triad 4: Servo Plug-Assist Linear Absolute Optical Encoders (Tolerance: 0.35 [mm], Discrepancy Dwell: 6 [ms])")
    a(" *     Triad 5: Sheet Sag Laser Triangulation Distance Sensors (Tolerance: 1.40 [mm], Discrepancy Dwell: 25 [ms])")
    a(" *     Triad 6: Servo Pin Chain Index Registration Encoders (Tolerance: 0.45 [mm], Discrepancy Dwell: 15 [ms])")
    a(" *")
    a(" * Diagnostic & Voting Algorithm per Triad:")
    a(" *   1. Hardware validity gate and physical plausible range bounding.")
    a(" *   2. Symmetric pairwise divergence calculations: |ChA - ChB|, |ChB - ChC|, |ChC - ChA|.")
    a(" *   3. Independent continuous discrepancy dwell timers with leaky integrator recovery.")
    a(" *   4. Deterministic fault latching for isolated deviant channels.")
    a(" *   5. Bumpless multi-mode degradation state machine: 3oo3 (Full) -> 1oo2 (Degraded) -> 1oo1 (Advisory) -> Fail-Safe Trip.")
    a(" *   6. Dynamic assignment to voted process variables and bit-mapped health telemetry.")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    triads = [
        {
            "id": 1,
            "name": "Top IR Sheet Pyrometer Temperature Metrology",
            "sig": "TopSheetTemp",
            "unit": "deg C",
            "out": "rVoted_TopSheetTemp_degC",
            "chA": "rTMR_TopSheetTemp_ChA",
            "chB": "rTMR_TopSheetTemp_ChB",
            "chC": "rTMR_TopSheetTemp_ChC",
            "valA": "bTMR_TopSheetTemp_Valid_ChA",
            "valB": "bTMR_TopSheetTemp_Valid_ChB",
            "valC": "bTMR_TopSheetTemp_Valid_ChC",
            "tol": "3.50",
            "timeout": "0.050",
            "min_val": "20.0",
            "max_val": "260.0",
            "default_val": "142.5"
        },
        {
            "id": 2,
            "name": "Mold Clamping Press 800 kN Dynamic Tonnage Transducers",
            "sig": "ClampTonnage",
            "unit": "kN",
            "out": "rVoted_ClampTonnage_kN",
            "chA": "rTMR_ClampTonnage_ChA",
            "chB": "rTMR_ClampTonnage_ChB",
            "chC": "rTMR_ClampTonnage_ChC",
            "valA": "bTMR_ClampTonnage_Valid_ChA",
            "valB": "bTMR_ClampTonnage_Valid_ChB",
            "valC": "bTMR_ClampTonnage_Valid_ChC",
            "tol": "25.00",
            "timeout": "0.020",
            "min_val": "0.0",
            "max_val": "950.0",
            "default_val": "0.0"
        },
        {
            "id": 3,
            "name": "Forming Cavity Dynamic Air Pressure Metrology",
            "sig": "CavityPressure",
            "unit": "bar",
            "out": "rVoted_CavityPressure_bar",
            "chA": "rTMR_CavityPressure_ChA",
            "chB": "rTMR_CavityPressure_ChB",
            "chC": "rTMR_CavityPressure_ChC",
            "valA": "bTMR_CavityPressure_Valid_ChA",
            "valB": "bTMR_CavityPressure_Valid_ChB",
            "valC": "bTMR_CavityPressure_Valid_ChC",
            "tol": "0.18",
            "timeout": "0.010",
            "min_val": "-1.00",
            "max_val": "9.50",
            "default_val": "0.00"
        },
        {
            "id": 4,
            "name": "Servo Plug-Assist Linear Absolute Optical Encoders",
            "sig": "PlugPosition",
            "unit": "mm",
            "out": "rVoted_PlugPosition_mm",
            "chA": "rTMR_PlugPosition_ChA",
            "chB": "rTMR_PlugPosition_ChB",
            "chC": "rTMR_PlugPosition_ChC",
            "valA": "bTMR_PlugPosition_Valid_ChA",
            "valB": "bTMR_PlugPosition_Valid_ChB",
            "valC": "bTMR_PlugPosition_Valid_ChC",
            "tol": "0.35",
            "timeout": "0.006",
            "min_val": "-5.0",
            "max_val": "220.0",
            "default_val": "0.0"
        },
        {
            "id": 5,
            "name": "Sheet Sag Laser Triangulation Distance Sensors",
            "sig": "SheetSag",
            "unit": "mm",
            "out": "rVoted_SheetSag_mm",
            "chA": "rTMR_SheetSag_ChA",
            "chB": "rTMR_SheetSag_ChB",
            "chC": "rTMR_SheetSag_ChC",
            "valA": "bTMR_SheetSag_Valid_ChA",
            "valB": "bTMR_SheetSag_Valid_ChB",
            "valC": "bTMR_SheetSag_Valid_ChC",
            "tol": "1.40",
            "timeout": "0.025",
            "min_val": "0.0",
            "max_val": "65.0",
            "default_val": "5.0"
        },
        {
            "id": 6,
            "name": "Servo Pin Chain Index Registration Encoders",
            "sig": "IndexPosition",
            "unit": "mm",
            "out": "rVoted_IndexPosition_mm",
            "chA": "rTMR_IndexPosition_ChA",
            "chB": "rTMR_IndexPosition_ChB",
            "chC": "rTMR_IndexPosition_ChC",
            "valA": "bTMR_IndexPosition_Valid_ChA",
            "valB": "bTMR_IndexPosition_Valid_ChB",
            "valC": "bTMR_IndexPosition_Valid_ChC",
            "tol": "0.45",
            "timeout": "0.015",
            "min_val": "-10.0",
            "max_val": "1500.0",
            "default_val": "0.0"
        }
    ]

    for t in triads:
        tid = t["id"]
        tname = t["name"]
        a(f"(* ----------------------------------------------------------------------------------------------------------------")
        a(f" * TRIAD {tid}: {tname.upper()} [{t['unit']}]")
        a(f" * ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Step {tid}.1: Plausibility Range Verification & Hardware Signal Validation *)")
        a(f"IF ({t['chA']} < {t['min_val']}) OR ({t['chA']} > {t['max_val']}) THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChA := TRUE;")
        a(f"END_IF;")
        a(f"IF ({t['chB']} < {t['min_val']}) OR ({t['chB']} > {t['max_val']}) THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChB := TRUE;")
        a(f"END_IF;")
        a(f"IF ({t['chC']} < {t['min_val']}) OR ({t['chC']} > {t['max_val']}) THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChC := TRUE;")
        a(f"END_IF;")
        a(f"IF NOT {t['valA']} THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChA := TRUE;")
        a(f"END_IF;")
        a(f"IF NOT {t['valB']} THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChB := TRUE;")
        a(f"END_IF;")
        a(f"IF NOT {t['valC']} THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChC := TRUE;")
        a(f"END_IF;")
        a("")

        a(f"(* Step {tid}.2: Pairwise Discrepancy Computation & Leaky Dwell Timers *)")
        a(f"rTMR_Triad{tid}_DiffAB := ABS({t['chA']} - {t['chB']});")
        a(f"rTMR_Triad{tid}_DiffBC := ABS({t['chB']} - {t['chC']});")
        a(f"rTMR_Triad{tid}_DiffCA := ABS({t['chC']} - {t['chA']});")
        a("")
        a(f"(* Channel A vs Channel B Discrepancy Integrator *)")
        a(f"IF (rTMR_Triad{tid}_DiffAB > {t['tol']}) AND NOT bTMR_Triad{tid}_Fault_ChA AND NOT bTMR_Triad{tid}_Fault_ChB THEN")
        a(f"    rTMR_Triad{tid}_TimerAB_s := rTMR_Triad{tid}_TimerAB_s + rCycleClockDeltaT_s;")
        a(f"ELSE")
        a(f"    IF rTMR_Triad{tid}_TimerAB_s > (rCycleClockDeltaT_s * 2.0) THEN")
        a(f"        rTMR_Triad{tid}_TimerAB_s := rTMR_Triad{tid}_TimerAB_s - (rCycleClockDeltaT_s * 2.0);")
        a(f"    ELSE")
        a(f"        rTMR_Triad{tid}_TimerAB_s := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Channel B vs Channel C Discrepancy Integrator *)")
        a(f"IF (rTMR_Triad{tid}_DiffBC > {t['tol']}) AND NOT bTMR_Triad{tid}_Fault_ChB AND NOT bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    rTMR_Triad{tid}_TimerBC_s := rTMR_Triad{tid}_TimerBC_s + rCycleClockDeltaT_s;")
        a(f"ELSE")
        a(f"    IF rTMR_Triad{tid}_TimerBC_s > (rCycleClockDeltaT_s * 2.0) THEN")
        a(f"        rTMR_Triad{tid}_TimerBC_s := rTMR_Triad{tid}_TimerBC_s - (rCycleClockDeltaT_s * 2.0);")
        a(f"    ELSE")
        a(f"        rTMR_Triad{tid}_TimerBC_s := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Channel C vs Channel A Discrepancy Integrator *)")
        a(f"IF (rTMR_Triad{tid}_DiffCA > {t['tol']}) AND NOT bTMR_Triad{tid}_Fault_ChC AND NOT bTMR_Triad{tid}_Fault_ChA THEN")
        a(f"    rTMR_Triad{tid}_TimerCA_s := rTMR_Triad{tid}_TimerCA_s + rCycleClockDeltaT_s;")
        a(f"ELSE")
        a(f"    IF rTMR_Triad{tid}_TimerCA_s > (rCycleClockDeltaT_s * 2.0) THEN")
        a(f"        rTMR_Triad{tid}_TimerCA_s := rTMR_Triad{tid}_TimerCA_s - (rCycleClockDeltaT_s * 2.0);")
        a(f"    ELSE")
        a(f"        rTMR_Triad{tid}_TimerCA_s := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Step {tid}.3: Fault Isolation Logic Based on Paired Timeouts *)")
        a(f"IF (rTMR_Triad{tid}_TimerAB_s >= {t['timeout']}) AND (rTMR_Triad{tid}_TimerCA_s >= {t['timeout']}) THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChA := TRUE; (* Channel A diverging from both B and C *)")
        a(f"END_IF;")
        a(f"IF (rTMR_Triad{tid}_TimerAB_s >= {t['timeout']}) AND (rTMR_Triad{tid}_TimerBC_s >= {t['timeout']}) THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChB := TRUE; (* Channel B diverging from both A and C *)")
        a(f"END_IF;")
        a(f"IF (rTMR_Triad{tid}_TimerBC_s >= {t['timeout']}) AND (rTMR_Triad{tid}_TimerCA_s >= {t['timeout']}) THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChC := TRUE; (* Channel C diverging from both A and B *)")
        a(f"END_IF;")
        a("")

        a(f"(* Step {tid}.4: Determine Operational Health State & Bumpless Voting Mode *)")
        a(f"IF NOT bTMR_Triad{tid}_Fault_ChA AND NOT bTMR_Triad{tid}_Fault_ChB AND NOT bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 3; (* Full 3oo3 Operational Redundancy *)")
        a(f"    (* Median Voting Implementation across 3 Healthy Channels *)")
        a(f"    IF ({t['chA']} >= {t['chB']} AND {t['chA']} <= {t['chC']}) OR ({t['chA']} >= {t['chC']} AND {t['chA']} <= {t['chB']}) THEN")
        a(f"        rTMR_Triad{tid}_Median := {t['chA']};")
        a(f"    ELSIF ({t['chB']} >= {t['chA']} AND {t['chB']} <= {t['chC']}) OR ({t['chB']} >= {t['chC']} AND {t['chB']} <= {t['chA']}) THEN")
        a(f"        rTMR_Triad{tid}_Median := {t['chB']};")
        a(f"    ELSE")
        a(f"        rTMR_Triad{tid}_Median := {t['chC']};")
        a(f"    END_IF;")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSIF bTMR_Triad{tid}_Fault_ChA AND NOT bTMR_Triad{tid}_Fault_ChB AND NOT bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 2; (* Degraded 1oo2: Channel A Excluded, Average B & C *)")
        a(f"    rTMR_Triad{tid}_Median := ({t['chB']} + {t['chC']}) * 0.50;")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSIF NOT bTMR_Triad{tid}_Fault_ChA AND bTMR_Triad{tid}_Fault_ChB AND NOT bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 2; (* Degraded 1oo2: Channel B Excluded, Average A & C *)")
        a(f"    rTMR_Triad{tid}_Median := ({t['chA']} + {t['chC']}) * 0.50;")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSIF NOT bTMR_Triad{tid}_Fault_ChA AND NOT bTMR_Triad{tid}_Fault_ChB AND bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 2; (* Degraded 1oo2: Channel C Excluded, Average A & B *)")
        a(f"    rTMR_Triad{tid}_Median := ({t['chA']} + {t['chB']}) * 0.50;")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSIF NOT bTMR_Triad{tid}_Fault_ChA AND bTMR_Triad{tid}_Fault_ChB AND bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 1; (* Highly Degraded 1oo1: Only Channel A Survives *)")
        a(f"    rTMR_Triad{tid}_Median := {t['chA']};")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSIF bTMR_Triad{tid}_Fault_ChA AND NOT bTMR_Triad{tid}_Fault_ChB AND bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 1; (* Highly Degraded 1oo1: Only Channel B Survives *)")
        a(f"    rTMR_Triad{tid}_Median := {t['chB']};")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSIF bTMR_Triad{tid}_Fault_ChA AND bTMR_Triad{tid}_Fault_ChB AND NOT bTMR_Triad{tid}_Fault_ChC THEN")
        a(f"    iTMR_Triad{tid}_HealthState := 1; (* Highly Degraded 1oo1: Only Channel C Survives *)")
        a(f"    rTMR_Triad{tid}_Median := {t['chC']};")
        a(f"    {t['out']} := rTMR_Triad{tid}_Median;")
        a(f"ELSE")
        a(f"    iTMR_Triad{tid}_HealthState := 0; (* Complete Redundancy Loss: Fail-Safe Fallback *)")
        a(f"    {t['out']} := {t['default_val']};")
        a(f"    bSystemFaultActive := TRUE;")
        a(f"END_IF;")
        a("")

        a(f"(* Step {tid}.5: Operator Fault Reset Handling for Triad {tid} *)")
        a(f"IF bResetSystemFaults THEN")
        a(f"    bTMR_Triad{tid}_Fault_ChA := FALSE;")
        a(f"    bTMR_Triad{tid}_Fault_ChB := FALSE;")
        a(f"    bTMR_Triad{tid}_Fault_ChC := FALSE;")
        a(f"    rTMR_Triad{tid}_TimerAB_s := 0.0;")
        a(f"    rTMR_Triad{tid}_TimerBC_s := 0.0;")
        a(f"    rTMR_Triad{tid}_TimerCA_s := 0.0;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part1()
    print(f"Generated Part 1: {len(s):,} characters, {s.count(chr(10))+1:,} lines")
