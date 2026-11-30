# scratch/hemming/make_p2.py
"""
Generates scratch/hemming/hemming_p2_tmr.py for 2oo3 TMR voting logic.
"""

def build_p2():
    code = '''# scratch/hemming/hemming_p2_tmr.py
"""
P2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Failover
Covers 8 sensor triads:
1. Robot 1 Roller Force Piezo Load Cells
2. Robot 2 Roller Force Piezo Load Cells
3. Robot 1 Roller Tangential Velocity Encoders
4. Robot 2 Roller Tangential Velocity Encoders
5. Bed Tooling Hydraulic Clamping Pressure Transducers
6. Coaxial Optical Laser Crease Flushness
7. Coaxial Optical Laser Crease Edge Gap
8. Anvil Bed Multi-Point Structural Deflection LVDTs
"""

def generate_p2():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    lines.append("(* ARCHITECTURE: 8x TRIPLE MODULAR REDUNDANCY SENSOR TRIADS WITH DYNAMIC TOLERANCE, PERSISTENT TIMERS & SAFE DEGRADE     *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    triads_info = [
        {
            "id": 1,
            "name": "ROBOT 1 SERVO ROLLER TOOL PIEZO NORMAL FORCE LOAD CELLS",
            "tag": "Force_R1",
            "unit": "kN",
            "chA": "rForce_R1_LoadCell_ChA",
            "chB": "rForce_R1_LoadCell_ChB",
            "chC": "rForce_R1_LoadCell_ChC",
            "voted": "rVotedForce_Robot1",
            "max_slew": "85.0", # kN/s
            "desc": "High-dynamic piezoelectric load washer embedded inside Robot 1 roller spindle head housing."
        },
        {
            "id": 2,
            "name": "ROBOT 2 SERVO ROLLER TOOL PIEZO NORMAL FORCE LOAD CELLS",
            "tag": "Force_R2",
            "unit": "kN",
            "chA": "rForce_R2_LoadCell_ChA",
            "chB": "rForce_R2_LoadCell_ChB",
            "chC": "rForce_R2_LoadCell_ChC",
            "voted": "rVotedForce_Robot2",
            "max_slew": "85.0", # kN/s
            "desc": "High-dynamic piezoelectric load washer embedded inside Robot 2 roller spindle head housing."
        },
        {
            "id": 3,
            "name": "ROBOT 1 ROLLER TOOL TANGENTIAL VELOCITY OPTICAL ENCODERS",
            "tag": "Speed_R1",
            "unit": "mm/s",
            "chA": "rSpeed_R1_Roller_ChA",
            "chB": "rSpeed_R1_Roller_ChB",
            "chC": "rSpeed_R1_Roller_ChC",
            "voted": "rVotedSpeed_Robot1",
            "max_slew": "1500.0", # mm/s^2
            "desc": "Heavy-duty optical incremental quadrature resolvers measuring hemming wheel circumferential speed."
        },
        {
            "id": 4,
            "name": "ROBOT 2 ROLLER TOOL TANGENTIAL VELOCITY OPTICAL ENCODERS",
            "tag": "Speed_R2",
            "unit": "mm/s",
            "chA": "rSpeed_R2_Roller_ChA",
            "chB": "rSpeed_R2_Roller_ChB",
            "chC": "rSpeed_R2_Roller_ChC",
            "voted": "rVotedSpeed_Robot2",
            "max_slew": "1500.0", # mm/s^2
            "desc": "Heavy-duty optical incremental quadrature resolvers measuring hemming wheel circumferential speed."
        },
        {
            "id": 5,
            "name": "HEMMING BED TOOLING HYDRAULIC CLAMPING PRESSURE TRANSMITTERS",
            "tag": "HydBed",
            "unit": "bar",
            "chA": "rPress_HydraulicBed_ChA",
            "chB": "rPress_HydraulicBed_ChB",
            "chC": "rPress_HydraulicBed_ChC",
            "voted": "rVotedHydraulicBedPressure",
            "max_slew": "250.0", # bar/s
            "desc": "Piezoresistive pressure transducers mounted directly on the 80 bar swing clamp hydraulic manifold."
        },
        {
            "id": 6,
            "name": "COAXIAL OPTICAL LASER TRIANGULATION CREASE FLUSHNESS TRANSDUCERS",
            "tag": "LaserFlush",
            "unit": "mm",
            "chA": "rLaser_Flush_ChA",
            "chB": "rLaser_Flush_ChB",
            "chC": "rLaser_Flush_ChC",
            "voted": "rVotedLaserFlush",
            "max_slew": "2.50", # mm/s
            "desc": "Blue-laser high-resolution line scanners measuring step height between outer skin and inner reinforcement."
        },
        {
            "id": 7,
            "name": "COAXIAL OPTICAL LASER TRIANGULATION CREASE GAP TRANSDUCERS",
            "tag": "LaserGap",
            "unit": "mm",
            "chA": "rLaser_CreaseGap_ChA",
            "chB": "rLaser_CreaseGap_ChB",
            "chC": "rLaser_CreaseGap_ChC",
            "voted": "rVotedLaserCreaseGap",
            "max_slew": "3.50", # mm/s
            "desc": "Optical triangulation sensors measuring outer sheet folded hem edge gap clearance."
        },
        {
            "id": 8,
            "name": "HEMMING BED ANVIL MULTI-POINT STRUCTURAL DEFLECTION LVDTS",
            "tag": "Deflect",
            "unit": "um",
            "chA": "rDeflect_BedAnvil_ChA",
            "chB": "rDeflect_BedAnvil_ChB",
            "chC": "rDeflect_BedAnvil_ChC",
            "voted": "rVotedBedDeflection",
            "max_slew": "500.0", # um/s
            "desc": "Linear Variable Differential Transformers measuring elastic downward deflection of the bed tooling nest."
        }
    ]

    for item in triads_info:
        idx = item["id"]
        name = item["name"]
        tag = item["tag"]
        unit = item["unit"]
        chA = item["chA"]
        chB = item["chB"]
        chC = item["chC"]
        voted = item["voted"]
        max_slew = item["max_slew"]
        desc = item["desc"]

        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* SENSOR TRIAD {idx}: {name} [{unit}] *)")
        lines.append(f"(* DESCRIPTION: {desc} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1: Pairwise absolute difference computation between redundant channels *)")
        lines.append(f"rDiff_{tag}_AB := ABS({chA} - {chB});")
        lines.append(f"rDiff_{tag}_BC := ABS({chB} - {chC});")
        lines.append(f"rDiff_{tag}_CA := ABS({chC} - {chA});")
        lines.append("")
        lines.append(f"(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)")
        lines.append(f"tDiscTimer_{tag}_AB(IN := (rDiff_{tag}_AB > rTol_{tag}), PT := T#50MS);")
        lines.append(f"tDiscTimer_{tag}_BC(IN := (rDiff_{tag}_BC > rTol_{tag}), PT := T#50MS);")
        lines.append(f"tDiscTimer_{tag}_CA(IN := (rDiff_{tag}_CA > rTol_{tag}), PT := T#50MS);")
        lines.append("")
        lines.append(f"(* Step 3: Divergent channel fault identification and persistent latching *)")
        lines.append(f"IF tDiscTimer_{tag}_AB.Q AND tDiscTimer_{tag}_CA.Q THEN")
        lines.append(f"    bFault_{tag}_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF tDiscTimer_{tag}_AB.Q AND tDiscTimer_{tag}_BC.Q THEN")
        lines.append(f"    bFault_{tag}_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF tDiscTimer_{tag}_BC.Q AND tDiscTimer_{tag}_CA.Q THEN")
        lines.append(f"    bFault_{tag}_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)")
        lines.append(f"IF (NOT bFault_{tag}_ChA) AND (NOT bFault_{tag}_ChB) AND (NOT bFault_{tag}_ChC) THEN")
        lines.append(f"    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)")
        lines.append(f"    bTriadDegraded_{tag} := FALSE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    IF ({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} <= {chB} AND {chA} >= {chC}) THEN")
        lines.append(f"        {voted} := {chA};")
        lines.append(f"    ELSIF ({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} <= {chA} AND {chB} >= {chC}) THEN")
        lines.append(f"        {voted} := {chB};")
        lines.append(f"    ELSE")
        lines.append(f"        {voted} := {chC};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bFault_{tag}_ChA AND (NOT bFault_{tag}_ChB) AND (NOT bFault_{tag}_ChC) THEN")
        lines.append(f"    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    {voted} := ({chB} + {chC}) * 0.5;")
        lines.append(f"ELSIF bFault_{tag}_ChB AND (NOT bFault_{tag}_ChA) AND (NOT bFault_{tag}_ChC) THEN")
        lines.append(f"    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    {voted} := ({chA} + {chC}) * 0.5;")
        lines.append(f"ELSIF bFault_{tag}_ChC AND (NOT bFault_{tag}_ChA) AND (NOT bFault_{tag}_ChB) THEN")
        lines.append(f"    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    {voted} := ({chA} + {chB}) * 0.5;")
        lines.append(f"ELSIF (NOT bFault_{tag}_ChA) AND bFault_{tag}_ChB AND bFault_{tag}_ChC THEN")
        lines.append(f"    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    {voted} := {chA};")
        lines.append(f"ELSIF bFault_{tag}_ChA AND (NOT bFault_{tag}_ChB) AND bFault_{tag}_ChC THEN")
        lines.append(f"    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    {voted} := {chB};")
        lines.append(f"ELSIF bFault_{tag}_ChA AND bFault_{tag}_ChB AND (NOT bFault_{tag}_ChC) THEN")
        lines.append(f"    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    {voted} := {chC};")
        lines.append(f"ELSE")
        lines.append(f"    (* Triad Catastrophic Failure: All 3 channels compromised *)")
        lines.append(f"    bTriadDegraded_{tag} := TRUE;")
        lines.append(f"    bTriadFaulted_{tag} := TRUE;")
        lines.append(f"    (* Hold last known voted sample to avoid discontinuous actuator shock *)")
        lines.append(f"    {voted} := rVotedPrev_{tag};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)")
        lines.append(f"IF rDeltaTimeSec > 0.0001 THEN")
        lines.append(f"    rSlewRate_{tag} := ABS({voted} - rVotedPrev_{tag}) / rDeltaTimeSec;")
        lines.append(f"ELSE")
        lines.append(f"    rSlewRate_{tag} := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"rVotedPrev_{tag} := {voted};")
        lines.append("")
        lines.append(f"IF rSlewRate_{tag} > {max_slew} THEN")
        lines.append(f"    bTriadDegraded_{tag} := TRUE; (* Flag transient impulse anomaly *)")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 6: Manual fault reset unlatching upon supervisory operator command *)")
        lines.append(f"IF bResetFault THEN")
        lines.append(f"    bFault_{tag}_ChA := FALSE;")
        lines.append(f"    bFault_{tag}_ChB := FALSE;")
        lines.append(f"    bFault_{tag}_ChC := FALSE;")
        lines.append(f"    bTriadFaulted_{tag} := FALSE;")
        lines.append(f"    bTriadDegraded_{tag} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p2()
    print(f"Generated Phase 2 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p2_tmr.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Created scratch/hemming/hemming_p2_tmr.py successfully.")

if __name__ == "__main__":
    build_p2()
