# scratch/biw_framing/gen_p2_tmr.py
"""
Generates Phase 2: Multi-channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 10 sensor triads with complete unrolled logic, TON timer calls, median selection,
deviation tracking, and bumpless failover degradation.
"""

def generate_p2():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION          *)")
    lines.append("(* Mathematical Principle: For each sensor triad (ChA, ChB, ChC), evaluate pairwise absolute deltas:    *)")
    lines.append("(* Delta_AB = |ChA - ChB|, Delta_BC = |ChB - ChC|, Delta_CA = |ChC - ChA|.                             *)")
    lines.append("(* Run dedicated IEC 61131-3 TON discrepancy debounce timers. Determine exact mathematical median for    *)")
    lines.append("(* bumpless failover across operational states: 2oo3 (Triple Modular Redundant) -> 1oo2 (Dual Modular   *)")
    lines.append("(* Average) -> 1oo1 (Last Healthy Channel) -> Failsafe Trip.                                           *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "id": 1,
            "name": "Gate 1 (LH) X-Axis Linear Absolute Optical Scale",
            "tag": "TMR_Gate1_X",
            "chA": "rGate1_LH_EncX_ChA", "chB": "rGate1_LH_EncX_ChB", "chC": "rGate1_LH_EncX_ChC",
            "unit": "mm",
            "threshold": "0.050",
            "time_pt": "T#30MS"
        },
        {
            "id": 2,
            "name": "Gate 1 (LH) Y-Axis Linear Absolute Optical Scale",
            "tag": "TMR_Gate1_Y",
            "chA": "rGate1_LH_EncY_ChA", "chB": "rGate1_LH_EncY_ChB", "chC": "rGate1_LH_EncY_ChC",
            "unit": "mm",
            "threshold": "0.050",
            "time_pt": "T#30MS"
        },
        {
            "id": 3,
            "name": "Gate 2 (RH) X-Axis Linear Absolute Optical Scale",
            "tag": "TMR_Gate2_X",
            "chA": "rGate2_RH_EncX_ChA", "chB": "rGate2_RH_EncX_ChB", "chC": "rGate2_RH_EncX_ChC",
            "unit": "mm",
            "threshold": "0.050",
            "time_pt": "T#30MS"
        },
        {
            "id": 4,
            "name": "Gate 2 (RH) Y-Axis Linear Absolute Optical Scale",
            "tag": "TMR_Gate2_Y",
            "chA": "rGate2_RH_EncY_ChA", "chB": "rGate2_RH_EncY_ChB", "chC": "rGate2_RH_EncY_ChC",
            "unit": "mm",
            "threshold": "0.050",
            "time_pt": "T#30MS"
        },
        {
            "id": 5,
            "name": "Gate 3 (Roof) Z-Axis Linear Absolute Optical Scale",
            "tag": "TMR_Gate3_Z",
            "chA": "rGate3_Roof_EncZ_ChA", "chB": "rGate3_Roof_EncZ_ChB", "chC": "rGate3_Roof_EncZ_ChC",
            "unit": "mm",
            "threshold": "0.050",
            "time_pt": "T#30MS"
        },
        {
            "id": 6,
            "name": "Gate 4 (End) X-Axis Linear Absolute Optical Scale",
            "tag": "TMR_Gate4_X",
            "chA": "rGate4_End_EncX_ChA", "chB": "rGate4_End_EncX_ChB", "chC": "rGate4_End_EncX_ChC",
            "unit": "mm",
            "threshold": "0.050",
            "time_pt": "T#30MS"
        },
        {
            "id": 7,
            "name": "Main Pneumatic Clamping Manifold Pressure Transmitters",
            "tag": "TMR_ManifoldPress",
            "chA": "rManifoldPress_PT_A", "chB": "rManifoldPress_PT_B", "chC": "rManifoldPress_PT_C",
            "unit": "bar",
            "threshold": "0.350",
            "time_pt": "T#50MS"
        },
        {
            "id": 8,
            "name": "Master Locating Pin #1 Insertion Strain-Gauge Load Cells",
            "tag": "TMR_Pin1_Force",
            "chA": "rPin1_UnderbodyFrontLH_Force_ChA", "chB": "rPin1_UnderbodyFrontLH_Force_ChB", "chC": "rPin1_UnderbodyFrontLH_Force_ChC",
            "unit": "kN",
            "threshold": "0.200",
            "time_pt": "T#20MS"
        },
        {
            "id": 9,
            "name": "Master Locating Pin #2 Insertion Strain-Gauge Load Cells",
            "tag": "TMR_Pin2_Force",
            "chA": "rPin2_UnderbodyFrontRH_Force_ChA", "chB": "rPin2_UnderbodyFrontRH_Force_ChB", "chC": "rPin2_UnderbodyFrontRH_Force_ChC",
            "unit": "kN",
            "threshold": "0.200",
            "time_pt": "T#20MS"
        },
        {
            "id": 10,
            "name": "Optical Laser Triangulation Primary Datum #1 Head Triad",
            "tag": "TMR_LaserDatum1",
            "chA": "rLaserDatum1_MeasX", "chB": "rLaserDatum2_MeasX", "chC": "rLaserDatum3_MeasX",
            "unit": "mm",
            "threshold": "0.080",
            "time_pt": "T#40MS"
        }
    ]

    for t in triads:
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* TRIAD #{t['id']:02d}: {t['name'].upper()} [{t['unit']}] *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1: Pairwise deviation computation *)")
        lines.append(f"r{t['tag']}_DevA := ABS({t['chA']} - {t['chB']}); (* Delta ChA - ChB [{t['unit']}] *)")
        lines.append(f"r{t['tag']}_DevB := ABS({t['chB']} - {t['chC']}); (* Delta ChB - ChC [{t['unit']}] *)")
        lines.append(f"r{t['tag']}_DevC := ABS({t['chC']} - {t['chA']}); (* Delta ChC - ChA [{t['unit']}] *)")
        lines.append("")
        lines.append(f"(* Step 2: Discrepancy condition evaluation *)")
        lines.append(f"rTempSum := SEL(r{t['tag']}_DevA > {t['threshold']}, 0.0, 1.0) + SEL(r{t['tag']}_DevB > {t['threshold']}, 0.0, 1.0) + SEL(r{t['tag']}_DevC > {t['threshold']}, 0.0, 1.0);")
        lines.append(f"ton{t['tag']}_Discrepancy(IN := (rTempSum < 3.0), PT := {t['time_pt']});")
        lines.append("")
        lines.append(f"(* Step 3: Fault isolation and discrepancy latching *)")
        lines.append(f"IF ton{t['tag']}_Discrepancy.Q THEN")
        lines.append(f"    IF (r{t['tag']}_DevA > {t['threshold']}) AND (r{t['tag']}_DevC > {t['threshold']}) THEN")
        lines.append(f"        b{t['tag']}_ChA_Fault := TRUE; (* Channel A identified as drifting outlier *)")
        lines.append(f"        b{t['tag']}_Degraded := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF (r{t['tag']}_DevA > {t['threshold']}) AND (r{t['tag']}_DevB > {t['threshold']}) THEN")
        lines.append(f"        b{t['tag']}_ChB_Fault := TRUE; (* Channel B identified as drifting outlier *)")
        lines.append(f"        b{t['tag']}_Degraded := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"    IF (r{t['tag']}_DevB > {t['threshold']}) AND (r{t['tag']}_DevC > {t['threshold']}) THEN")
        lines.append(f"        b{t['tag']}_ChC_Fault := TRUE; (* Channel C identified as drifting outlier *)")
        lines.append(f"        b{t['tag']}_Degraded := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Manual reset of latched faults *)")
        lines.append(f"IF bResetPB THEN")
        lines.append(f"    b{t['tag']}_ChA_Fault := FALSE;")
        lines.append(f"    b{t['tag']}_ChB_Fault := FALSE;")
        lines.append(f"    b{t['tag']}_ChC_Fault := FALSE;")
        lines.append(f"    b{t['tag']}_Degraded := FALSE;")
        lines.append(f"    b{t['tag']}_CriticalTrip := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 4: Bumpless median voting algorithm *)")
        lines.append(f"IF (NOT b{t['tag']}_ChA_Fault) AND (NOT b{t['tag']}_ChB_Fault) AND (NOT b{t['tag']}_ChC_Fault) THEN")
        lines.append(f"    (* Nominal 2oo3 state: calculate exact mathematical median *)")
        lines.append(f"    IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} >= {t['chC']}) AND ({t['chA']} <= {t['chB']})) THEN")
        lines.append(f"        r{t['tag']}_Voted := {t['chA']}; (* ChA is true median [{t['unit']}] *)")
        lines.append(f"    ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} >= {t['chC']}) AND ({t['chB']} <= {t['chA']})) THEN")
        lines.append(f"        r{t['tag']}_Voted := {t['chB']}; (* ChB is true median [{t['unit']}] *)")
        lines.append(f"    ELSE")
        lines.append(f"        r{t['tag']}_Voted := {t['chC']}; (* ChC is true median [{t['unit']}] *)")
        lines.append(f"    END_IF;")
        lines.append(f"    b{t['tag']}_Degraded := FALSE;")
        lines.append(f"    b{t['tag']}_CriticalTrip := FALSE;")
        lines.append(f"ELSIF b{t['tag']}_ChA_Fault AND (NOT b{t['tag']}_ChB_Fault) AND (NOT b{t['tag']}_ChC_Fault) THEN")
        lines.append(f"    (* Degraded 1oo2 state: ChA isolated, average ChB and ChC *)")
        lines.append(f"    r{t['tag']}_Voted := 0.5 * ({t['chB']} + {t['chC']}); (* 1oo2 dual-modular average [{t['unit']}] *)")
        lines.append(f"    b{t['tag']}_Degraded := TRUE;")
        lines.append(f"ELSIF b{t['tag']}_ChB_Fault AND (NOT b{t['tag']}_ChA_Fault) AND (NOT b{t['tag']}_ChC_Fault) THEN")
        lines.append(f"    (* Degraded 1oo2 state: ChB isolated, average ChA and ChC *)")
        lines.append(f"    r{t['tag']}_Voted := 0.5 * ({t['chA']} + {t['chC']}); (* 1oo2 dual-modular average [{t['unit']}] *)")
        lines.append(f"    b{t['tag']}_Degraded := TRUE;")
        lines.append(f"ELSIF b{t['tag']}_ChC_Fault AND (NOT b{t['tag']}_ChA_Fault) AND (NOT b{t['tag']}_ChB_Fault) THEN")
        lines.append(f"    (* Degraded 1oo2 state: ChC isolated, average ChA and ChB *)")
        lines.append(f"    r{t['tag']}_Voted := 0.5 * ({t['chA']} + {t['chB']}); (* 1oo2 dual-modular average [{t['unit']}] *)")
        lines.append(f"    b{t['tag']}_Degraded := TRUE;")
        lines.append(f"ELSIF (NOT b{t['tag']}_ChA_Fault) AND b{t['tag']}_ChB_Fault AND b{t['tag']}_ChC_Fault THEN")
        lines.append(f"    (* Degraded 1oo1 state: only ChA healthy *)")
        lines.append(f"    r{t['tag']}_Voted := {t['chA']}; (* 1oo1 single channel [{t['unit']}] *)")
        lines.append(f"    b{t['tag']}_Degraded := TRUE;")
        lines.append(f"ELSIF b{t['tag']}_ChA_Fault AND (NOT b{t['tag']}_ChB_Fault) AND b{t['tag']}_ChC_Fault THEN")
        lines.append(f"    (* Degraded 1oo1 state: only ChB healthy *)")
        lines.append(f"    r{t['tag']}_Voted := {t['chB']}; (* 1oo1 single channel [{t['unit']}] *)")
        lines.append(f"    b{t['tag']}_Degraded := TRUE;")
        lines.append(f"ELSIF b{t['tag']}_ChA_Fault AND b{t['tag']}_ChB_Fault AND (NOT b{t['tag']}_ChC_Fault) THEN")
        lines.append(f"    (* Degraded 1oo1 state: only ChC healthy *)")
        lines.append(f"    r{t['tag']}_Voted := {t['chC']}; (* 1oo1 single channel [{t['unit']}] *)")
        lines.append(f"    b{t['tag']}_Degraded := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Total sensor failure across all 3 channels *)")
        lines.append(f"    b{t['tag']}_CriticalTrip := TRUE;")
        lines.append(f"    bGeneralStationFault := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p2()
    print(f"Phase 2 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
