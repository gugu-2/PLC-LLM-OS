"""
Module: p2_tmr.py
Generates Phase 1 of execution: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 7 critical sensor triads:
1. Suction Melt Pressure (PT_101A, B, C) [bar]
2. Die Head Melt Pressure (PT_102A, B, C) [bar]
3. Zone 8 Melt Core Temperature (TT_108A, B, C) [deg C]
4. Main Drive Motor Torque (TQ_101A, B, C) [Nm]
5. Vacuum Vent Header Pressure (PV_101A, B, C) [mbar]
6. Feeder 1 Polymer Resin Load Cells (LC_101A, B, C) [kg]
7. Feeder 2 Glass Fiber Load Cells (LC_102A, B, C) [kg]
"""

def generate_p2_tmr() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    lines.append("(* IEC 61508 / IEC 61511 TRIPLE MODULAR REDUNDANCY FAULT ARBITRATION & FILTERING             *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    triads = [
        {
            "tag": "MeltPressSuct",
            "desc": "GEAR PUMP INLET MELT PRESSURE TRANSDUCERS (PT-101A/B/C)",
            "unit": "bar",
            "inA": "rPT101A_MeltPressSuct",
            "inB": "rPT101B_MeltPressSuct",
            "inC": "rPT101C_MeltPressSuct",
            "valA": "bPT101A_Valid",
            "valB": "bPT101B_Valid",
            "valC": "bPT101C_Valid",
            "thresh": 5.0,
            "t_ms": 500,
            "max_rate": 25.0,  # bar/s
            "fallback": 40.0
        },
        {
            "tag": "MeltPressDie",
            "desc": "DIE HEAD MELT PRESSURE TRANSDUCERS (PT-102A/B/C)",
            "unit": "bar",
            "inA": "rPT102A_MeltPressDie",
            "inB": "rPT102B_MeltPressDie",
            "inC": "rPT102C_MeltPressDie",
            "valA": "bPT102A_Valid",
            "valB": "bPT102B_Valid",
            "valC": "bPT102C_Valid",
            "thresh": 8.0,
            "t_ms": 500,
            "max_rate": 35.0,  # bar/s
            "fallback": 150.0
        },
        {
            "tag": "MeltTempZ8",
            "desc": "BARREL ZONE 8 IMMERSION MELT THERMOCOUPLES (TT-108A/B/C)",
            "unit": "deg C",
            "inA": "rTT108A_MeltTempZ8",
            "inB": "rTT108B_MeltTempZ8",
            "inC": "rTT108C_MeltTempZ8",
            "valA": "bTT108A_Valid",
            "valB": "bTT108B_Valid",
            "valC": "bTT108C_Valid",
            "thresh": 6.0,
            "t_ms": 1000,
            "max_rate": 5.0,  # deg C/s
            "fallback": 220.0
        },
        {
            "tag": "MotorTorque",
            "desc": "MAIN DRIVE MOTOR ELECTROMAGNETIC TORQUE ESTIMATORS (TQ-101A/B/C)",
            "unit": "Nm",
            "inA": "rTQ101A_MotorTorque",
            "inB": "rTQ101B_MotorTorque",
            "inC": "rTQ101C_MotorTorque",
            "valA": "bTQ101A_Valid",
            "valB": "bTQ101B_Valid",
            "valC": "bTQ101C_Valid",
            "thresh": 120.0,
            "t_ms": 200,
            "max_rate": 800.0,  # Nm/s
            "fallback": 1500.0
        },
        {
            "tag": "VacuumPress",
            "desc": "VACUUM DEVOLATILIZATION VENT HEADER TRANSMITTERS (PV-101A/B/C)",
            "unit": "mbar",
            "inA": "rPV101A_VacuumPress",
            "inB": "rPV101B_VacuumPress",
            "inC": "rPV101C_VacuumPress",
            "valA": "bPV101A_Valid",
            "valB": "bPV101B_Valid",
            "valC": "bPV101C_Valid",
            "thresh": 40.0,
            "t_ms": 500,
            "max_rate": 150.0,  # mbar/s
            "fallback": 50.0
        },
        {
            "tag": "Feeder1LoadCell",
            "desc": "FEEDER 1 BASE RESIN LOSS-IN-WEIGHT LOAD CELLS (LC-101A/B/C)",
            "unit": "kg",
            "inA": "rLC101A_BaseResinMass",
            "inB": "rLC101B_BaseResinMass",
            "inC": "rLC101C_BaseResinMass",
            "valA": "bFeeder1_RefillValveClosed",
            "valB": "bFeeder1_RefillValveClosed",
            "valC": "bFeeder1_RefillValveClosed",
            "thresh": 8.0,
            "t_ms": 500,
            "max_rate": 20.0,  # kg/s
            "fallback": 450.0
        },
        {
            "tag": "Feeder2LoadCell",
            "desc": "FEEDER 2 GLASS FIBER SIDE-FEEDER LOAD CELLS (LC-102A/B/C)",
            "unit": "kg",
            "inA": "rLC102A_GlassFiberMass",
            "inB": "rLC102B_GlassFiberMass",
            "inC": "rLC102C_GlassFiberMass",
            "valA": "bFeeder2_RefillValveClosed",
            "valB": "bFeeder2_RefillValveClosed",
            "valC": "bFeeder2_RefillValveClosed",
            "thresh": 6.0,
            "t_ms": 500,
            "max_rate": 15.0,  # kg/s
            "fallback": 250.0
        }
    ]

    for item in triads:
        tag = item["tag"]
        desc = item["desc"]
        unit = item["unit"]
        inA = item["inA"]
        inB = item["inB"]
        inC = item["inC"]
        valA = item["valA"]
        valB = item["valB"]
        valC = item["valC"]
        thresh = item["thresh"]
        t_ms = item["t_ms"]
        max_rate = item["max_rate"]
        fallback = item["fallback"]

        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* 2oo3 TMR SUB-SYSTEM: {desc} [{unit}] *)")
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1.1: Pairwise Discrepancy Computation for {tag} *)")
        lines.append(f"rTMR_{tag}_DiffAB := ABS({inA} - {inB});")
        lines.append(f"rTMR_{tag}_DiffBC := ABS({inB} - {inC});")
        lines.append(f"rTMR_{tag}_DiffCA := ABS({inC} - {inA});")
        lines.append("")
        
        lines.append(f"(* Step 1.2: Channel Discrepancy Debounce Integration Timers *)")
        lines.append(f"IF (rTMR_{tag}_DiffAB > rTMR_{tag}_Threshold) THEN")
        lines.append(f"    tTMR_{tag}_TimerAB := tTMR_{tag}_TimerAB + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tTMR_{tag}_TimerAB > rTMR_{tag}_TripDelay) THEN")
        lines.append(f"        tTMR_{tag}_TimerAB := rTMR_{tag}_TripDelay;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF (tTMR_{tag}_TimerAB > REAL_TO_TIME(rCycleTime * 1000.0)) THEN")
        lines.append(f"        tTMR_{tag}_TimerAB := tTMR_{tag}_TimerAB - REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    ELSE")
        lines.append(f"        tTMR_{tag}_TimerAB := T#0ms;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF (rTMR_{tag}_DiffBC > rTMR_{tag}_Threshold) THEN")
        lines.append(f"    tTMR_{tag}_TimerBC := tTMR_{tag}_TimerBC + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tTMR_{tag}_TimerBC > rTMR_{tag}_TripDelay) THEN")
        lines.append(f"        tTMR_{tag}_TimerBC := rTMR_{tag}_TripDelay;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF (tTMR_{tag}_TimerBC > REAL_TO_TIME(rCycleTime * 1000.0)) THEN")
        lines.append(f"        tTMR_{tag}_TimerBC := tTMR_{tag}_TimerBC - REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    ELSE")
        lines.append(f"        tTMR_{tag}_TimerBC := T#0ms;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"IF (rTMR_{tag}_DiffCA > rTMR_{tag}_Threshold) THEN")
        lines.append(f"    tTMR_{tag}_TimerCA := tTMR_{tag}_TimerCA + REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    IF (tTMR_{tag}_TimerCA > rTMR_{tag}_TripDelay) THEN")
        lines.append(f"        tTMR_{tag}_TimerCA := rTMR_{tag}_TripDelay;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF (tTMR_{tag}_TimerCA > REAL_TO_TIME(rCycleTime * 1000.0)) THEN")
        lines.append(f"        tTMR_{tag}_TimerCA := tTMR_{tag}_TimerCA - REAL_TO_TIME(rCycleTime * 1000.0);")
        lines.append(f"    ELSE")
        lines.append(f"        tTMR_{tag}_TimerCA := T#0ms;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.3: Fault Isolation Logic for {tag} Triad *)")
        lines.append(f"bTMR_{tag}_ChA_Discrepant := (tTMR_{tag}_TimerAB >= rTMR_{tag}_TripDelay) AND (tTMR_{tag}_TimerCA >= rTMR_{tag}_TripDelay) AND (tTMR_{tag}_TimerBC < rTMR_{tag}_TripDelay);")
        lines.append(f"bTMR_{tag}_ChB_Discrepant := (tTMR_{tag}_TimerAB >= rTMR_{tag}_TripDelay) AND (tTMR_{tag}_TimerBC >= rTMR_{tag}_TripDelay) AND (tTMR_{tag}_TimerCA < rTMR_{tag}_TripDelay);")
        lines.append(f"bTMR_{tag}_ChC_Discrepant := (tTMR_{tag}_TimerBC >= rTMR_{tag}_TripDelay) AND (tTMR_{tag}_TimerCA >= rTMR_{tag}_TripDelay) AND (tTMR_{tag}_TimerAB < rTMR_{tag}_TripDelay);")
        lines.append("")

        lines.append(f"(* Step 1.4: Channel Health Evaluation & Degradation Count *)")
        lines.append(f"iTMR_{tag}_HealthyCount := 0;")
        lines.append(f"IF ({valA} AND NOT bTMR_{tag}_ChA_Discrepant) THEN")
        lines.append(f"    iTMR_{tag}_HealthyCount := iTMR_{tag}_HealthyCount + 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({valB} AND NOT bTMR_{tag}_ChB_Discrepant) THEN")
        lines.append(f"    iTMR_{tag}_HealthyCount := iTMR_{tag}_HealthyCount + 1;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({valC} AND NOT bTMR_{tag}_ChC_Discrepant) THEN")
        lines.append(f"    iTMR_{tag}_HealthyCount := iTMR_{tag}_HealthyCount + 1;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.5: Median / Mean Voting Algorithm & Bumpless Failover for {tag} *)")
        lines.append(f"IF (iTMR_{tag}_HealthyCount = 3) THEN")
        lines.append(f"    bTMR_{tag}_Degraded := FALSE;")
        lines.append(f"    bTMR_{tag}_CriticalFail := FALSE;")
        lines.append(f"    (* 2oo3 Median Voting across all 3 healthy channels *)")
        lines.append(f"    IF (({inA} >= {inB} AND {inA} <= {inC}) OR ({inA} >= {inC} AND {inA} <= {inB})) THEN")
        lines.append(f"        rTempAcc := {inA};")
        lines.append(f"    ELSIF (({inB} >= {inA} AND {inB} <= {inC}) OR ({inB} >= {inC} AND {inB} <= {inA})) THEN")
        lines.append(f"        rTempAcc := {inB};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempAcc := {inC};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF (iTMR_{tag}_HealthyCount = 2) THEN")
        lines.append(f"    bTMR_{tag}_Degraded := TRUE;")
        lines.append(f"    bTMR_{tag}_CriticalFail := FALSE;")
        lines.append(f"    (* 1oo2 Average Voting between the 2 remaining healthy channels *)")
        lines.append(f"    IF (NOT {valA} OR bTMR_{tag}_ChA_Discrepant) THEN")
        lines.append(f"        rTempAcc := ({inB} + {inC}) * 0.5;")
        lines.append(f"    ELSIF (NOT {valB} OR bTMR_{tag}_ChB_Discrepant) THEN")
        lines.append(f"        rTempAcc := ({inA} + {inC}) * 0.5;")
        lines.append(f"    ELSE")
        lines.append(f"        rTempAcc := ({inA} + {inB}) * 0.5;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF (iTMR_{tag}_HealthyCount = 1) THEN")
        lines.append(f"    bTMR_{tag}_Degraded := TRUE;")
        lines.append(f"    bTMR_{tag}_CriticalFail := FALSE;")
        lines.append(f"    (* Single healthy sensor remaining - degraded fallback *)")
        lines.append(f"    IF ({valA} AND NOT bTMR_{tag}_ChA_Discrepant) THEN")
        lines.append(f"        rTempAcc := {inA};")
        lines.append(f"    ELSIF ({valB} AND NOT bTMR_{tag}_ChB_Discrepant) THEN")
        lines.append(f"        rTempAcc := {inB};")
        lines.append(f"    ELSE")
        lines.append(f"        rTempAcc := {inC};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Critical Sensor Triad Failure: All 3 channels discrepant or invalid *)")
        lines.append(f"    bTMR_{tag}_Degraded := TRUE;")
        lines.append(f"    bTMR_{tag}_CriticalFail := TRUE;")
        lines.append(f"    rTempAcc := {fallback:.1f}; (* Safe fallback state *)")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Step 1.6: Dynamic Slew Rate Limiter & First-Order Filter for {tag} *)")
        lines.append(f"rTempDelta := rTempAcc - rTMR_{tag}_VotedVal;")
        lines.append(f"IF (rTempDelta > ({max_rate:.1f} * rCycleTime)) THEN")
        lines.append(f"    rTMR_{tag}_VotedVal := rTMR_{tag}_VotedVal + ({max_rate:.1f} * rCycleTime);")
        lines.append(f"ELSIF (rTempDelta < -({max_rate:.1f} * rCycleTime)) THEN")
        lines.append(f"    rTMR_{tag}_VotedVal := rTMR_{tag}_VotedVal - ({max_rate:.1f} * rCycleTime);")
        lines.append(f"ELSE")
        lines.append(f"    (* Low-pass bumpless filter: alpha = 0.85 *)")
        lines.append(f"    rTMR_{tag}_VotedVal := (0.15 * rTMR_{tag}_VotedVal) + (0.85 * rTempAcc);")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    st_text = generate_p2_tmr()
    print(f"P2 generated. Length: {len(st_text)} characters, Lines: {st_text.count(chr(10)) + 1}")
