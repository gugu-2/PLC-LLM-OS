# scratch/retort_rotary_sterilizer/gen_p1_tmr_voting.py
"""
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 4 critical sensor triads:
  Triad 1: Retort Vessel Steam Temperature Triad [deg C]
  Triad 2: Retort Vessel Shell Total Static Pressure Triad [bar]
  Triad 3: Quench Cold Water Spray Manifold Pressure Triad [bar]
  Triad 4: Infeed Rotary Airlock Differential Pressure Triad [mbar]
"""

def generate_phase1() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    a("(* Architecture: Triple Modular Redundancy (2oo3) with dynamic median selection across 4 sensor triads.  *)")
    a("(* Fault Isolation: Pairwise absolute difference cross-comparison (|A-B|, |B-C|, |C-A|).                *)")
    a("(* Degradation Hierarchy: 2oo3 Healthy -> 1oo2 Degraded Mode (Single Fault) -> Fail-Safe Trip (2 Faults)*)")
    a("(* Standards: IEC 61508 SIL-3 Architectural Constraints & ISO 13849-1 Category 4 Architecture         *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* --- CYCLE TIMING SYNCHRONIZATION --- *)")
    a("IF tCycleScanTime_ms > T#0MS THEN")
    a("    rCycleDt_sec := TIME_TO_LREAL(tCycleScanTime_ms) / 1000.0;")
    a("ELSE")
    a("    rCycleDt_sec := 0.100; (* Default nominal 100ms deterministic PLC scan cycle *)")
    a("END_IF;")
    a("")

    triads = [
        {
            "idx": 1,
            "name": "TRIAD 1: RETORT VESSEL STEAM TEMPERATURE TRANSMITTERS",
            "unit": "deg C",
            "in_A": "rTT_01A_VesselTemp_degC",
            "in_B": "rTT_01B_VesselTemp_degC",
            "in_C": "rTT_01C_VesselTemp_degC",
            "out_voted": "rOut_VotedVesselTemp_degC",
            "tol_default": "1.25", # deg C discrepancy limit
            "time_default": "2.50", # sec max discrepancy time
            "range_min": "10.0",
            "range_max": "150.0",
            "conservative_bias": "MIN" # Take minimum temperature to prevent under-processing
        },
        {
            "idx": 2,
            "name": "TRIAD 2: RETORT VESSEL TOTAL PRESSURE TRANSMITTERS",
            "unit": "bar",
            "in_A": "rPT_01A_VesselPress_bar",
            "in_B": "rPT_01B_VesselPress_bar",
            "in_C": "rPT_01C_VesselPress_bar",
            "out_voted": "rOut_VotedVesselPress_bar",
            "tol_default": "0.080", # bar discrepancy limit
            "time_default": "1.50", # sec max discrepancy time
            "range_min": "0.50",
            "range_max": "6.00",
            "conservative_bias": "MIN" # Take minimum pressure to ensure overpressure margin is not overestimated
        },
        {
            "idx": 3,
            "name": "TRIAD 3: QUENCH WATER SPRAY HEADER PRESSURE TRANSMITTERS",
            "unit": "bar",
            "in_A": "rPT_02A_QuenchPress_bar",
            "in_B": "rPT_02B_QuenchPress_bar",
            "in_C": "rPT_02C_QuenchPress_bar",
            "out_voted": "rOut_VotedQuenchPress_bar",
            "tol_default": "0.150", # bar discrepancy limit
            "time_default": "2.00", # sec max discrepancy time
            "range_min": "0.00",
            "range_max": "8.00",
            "conservative_bias": "MIN" # Ensure water delivery is not overestimated
        },
        {
            "idx": 4,
            "name": "TRIAD 4: INFEED ROTARY AIRLOCK DIFFERENTIAL PRESSURE TRANSMITTERS",
            "unit": "mbar",
            "in_A": "rDPT_01A_AirlockDiff_mbar",
            "in_B": "rDPT_01B_AirlockDiff_mbar",
            "in_C": "rDPT_01C_AirlockDiff_mbar",
            "out_voted": "rOut_VotedAirlockDiff_mbar",
            "tol_default": "35.0", # mbar discrepancy limit
            "time_default": "3.00", # sec max discrepancy time
            "range_min": "-500.0",
            "range_max": "2500.0",
            "conservative_bias": "MAX" # Overpressure differential leak protection
        }
    ]

    for t in triads:
        idx = t["idx"]
        name = t["name"]
        unit = t["unit"]
        in_A = t["in_A"]
        in_B = t["in_B"]
        in_C = t["in_C"]
        out_v = t["out_voted"]
        tol_def = t["tol_default"]
        time_def = t["time_default"]
        rmin = t["range_min"]
        rmax = t["range_max"]
        bias = t["conservative_bias"]

        a(f"(* ==================================================================================================== *)")
        a(f"(* {name} [{unit}] *)")
        a(f"(* ==================================================================================================== *)")
        a(f"aTMR_ChA[{idx}] := {in_A};")
        a(f"aTMR_ChB[{idx}] := {in_B};")
        a(f"aTMR_ChC[{idx}] := {in_C};")
        a(f"aTMR_DiscrepancyLimit[{idx}] := {tol_def}; (* Discrepancy Tolerance [{unit}] *)")
        a(f"aTMR_MaxDiscrepancyTime[{idx}] := {time_def}; (* Maximum Discrepancy Debounce Persistence [sec] *)")
        a("")

        a(f"(* Hardware Gross Out-of-Range Checking for Triad #{idx} *)")
        a(f"IF aTMR_ChA[{idx}] < {rmin} OR aTMR_ChA[{idx}] > {rmax} THEN")
        a(f"    aTMR_ChFault[{idx}, 1] := TRUE; (* Channel A Out of Range Gross Fault *)")
        a(f"END_IF;")
        a(f"IF aTMR_ChB[{idx}] < {rmin} OR aTMR_ChB[{idx}] > {rmax} THEN")
        a(f"    aTMR_ChFault[{idx}, 2] := TRUE; (* Channel B Out of Range Gross Fault *)")
        a(f"END_IF;")
        a(f"IF aTMR_ChC[{idx}] < {rmin} OR aTMR_ChC[{idx}] > {rmax} THEN")
        a(f"    aTMR_ChFault[{idx}, 3] := TRUE; (* Channel C Out of Range Gross Fault *)")
        a(f"END_IF;")
        a("")

        a(f"(* Pairwise Inter-Channel Discrepancy Evaluation for Triad #{idx} *)")
        a(f"(* Calculate absolute deviation deltas *)")
        a(f"(* Pair A-B *)")
        a(f"IF ABS(aTMR_ChA[{idx}] - aTMR_ChB[{idx}]) > aTMR_DiscrepancyLimit[{idx}] THEN")
        a(f"    aTMR_DiscrepancyTimer[{idx}, 1] := aTMR_DiscrepancyTimer[{idx}, 1] + rCycleDt_sec;")
        a(f"ELSE")
        a(f"    IF aTMR_DiscrepancyTimer[{idx}, 1] > (2.0 * rCycleDt_sec) THEN")
        a(f"        aTMR_DiscrepancyTimer[{idx}, 1] := aTMR_DiscrepancyTimer[{idx}, 1] - (2.0 * rCycleDt_sec);")
        a(f"    ELSE")
        a(f"        aTMR_DiscrepancyTimer[{idx}, 1] := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Pair B-C *)")
        a(f"IF ABS(aTMR_ChB[{idx}] - aTMR_ChC[{idx}]) > aTMR_DiscrepancyLimit[{idx}] THEN")
        a(f"    aTMR_DiscrepancyTimer[{idx}, 2] := aTMR_DiscrepancyTimer[{idx}, 2] + rCycleDt_sec;")
        a(f"ELSE")
        a(f"    IF aTMR_DiscrepancyTimer[{idx}, 2] > (2.0 * rCycleDt_sec) THEN")
        a(f"        aTMR_DiscrepancyTimer[{idx}, 2] := aTMR_DiscrepancyTimer[{idx}, 2] - (2.0 * rCycleDt_sec);")
        a(f"    ELSE")
        a(f"        aTMR_DiscrepancyTimer[{idx}, 2] := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Pair C-A *)")
        a(f"IF ABS(aTMR_ChC[{idx}] - aTMR_ChA[{idx}]) > aTMR_DiscrepancyLimit[{idx}] THEN")
        a(f"    aTMR_DiscrepancyTimer[{idx}, 3] := aTMR_DiscrepancyTimer[{idx}, 3] + rCycleDt_sec;")
        a(f"ELSE")
        a(f"    IF aTMR_DiscrepancyTimer[{idx}, 3] > (2.0 * rCycleDt_sec) THEN")
        a(f"        aTMR_DiscrepancyTimer[{idx}, 3] := aTMR_DiscrepancyTimer[{idx}, 3] - (2.0 * rCycleDt_sec);")
        a(f"    ELSE")
        a(f"        aTMR_DiscrepancyTimer[{idx}, 3] := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Isolated Single Sensor Fault Latching based on Discrepancy Signatures for Triad #{idx} *)")
        a(f"(* If A disagrees with both B and C -> A is faulty *)")
        a(f"IF (aTMR_DiscrepancyTimer[{idx}, 1] >= aTMR_MaxDiscrepancyTime[{idx}]) AND (aTMR_DiscrepancyTimer[{idx}, 3] >= aTMR_MaxDiscrepancyTime[{idx}]) THEN")
        a(f"    aTMR_ChFault[{idx}, 1] := TRUE; (* Channel A Latched Fault *)")
        a(f"END_IF;")
        a("")
        a(f"(* If B disagrees with both A and C -> B is faulty *)")
        a(f"IF (aTMR_DiscrepancyTimer[{idx}, 1] >= aTMR_MaxDiscrepancyTime[{idx}]) AND (aTMR_DiscrepancyTimer[{idx}, 2] >= aTMR_MaxDiscrepancyTime[{idx}]) THEN")
        a(f"    aTMR_ChFault[{idx}, 2] := TRUE; (* Channel B Latched Fault *)")
        a(f"END_IF;")
        a("")
        a(f"(* If C disagrees with both A and B -> C is faulty *)")
        a(f"IF (aTMR_DiscrepancyTimer[{idx}, 2] >= aTMR_MaxDiscrepancyTime[{idx}]) AND (aTMR_DiscrepancyTimer[{idx}, 3] >= aTMR_MaxDiscrepancyTime[{idx}]) THEN")
        a(f"    aTMR_ChFault[{idx}, 3] := TRUE; (* Channel C Latched Fault *)")
        a(f"END_IF;")
        a("")

        a(f"(* Triad #{idx} Voting Execution & Bumpless Mode Transition *)")
        a(f"IF NOT aTMR_ChFault[{idx}, 1] AND NOT aTMR_ChFault[{idx}, 2] AND NOT aTMR_ChFault[{idx}, 3] THEN")
        a(f"    (* Nominal 2oo3 Operation: All 3 Channels Healthy -> Exact Mid-Value / Median Selection *)")
        a(f"    aTMR_Degraded_1oo2[{idx}] := FALSE;")
        a(f"    aTMR_Failed_Trip[{idx}] := FALSE;")
        a(f"    IF (aTMR_ChA[{idx}] <= aTMR_ChB[{idx}] AND aTMR_ChB[{idx}] <= aTMR_ChC[{idx}]) OR (aTMR_ChC[{idx}] <= aTMR_ChB[{idx}] AND aTMR_ChB[{idx}] <= aTMR_ChA[{idx}]) THEN")
        a(f"        aTMR_VotedValue[{idx}] := aTMR_ChB[{idx}]; (* Channel B is Median *)")
        a(f"    ELSIF (aTMR_ChB[{idx}] <= aTMR_ChA[{idx}] AND aTMR_ChA[{idx}] <= aTMR_ChC[{idx}]) OR (aTMR_ChC[{idx}] <= aTMR_ChA[{idx}] AND aTMR_ChA[{idx}] <= aTMR_ChB[{idx}]) THEN")
        a(f"        aTMR_VotedValue[{idx}] := aTMR_ChA[{idx}]; (* Channel A is Median *)")
        a(f"    ELSE")
        a(f"        aTMR_VotedValue[{idx}] := aTMR_ChC[{idx}]; (* Channel C is Median *)")
        a(f"    END_IF;")
        a(f"ELSIF aTMR_ChFault[{idx}, 1] AND NOT aTMR_ChFault[{idx}, 2] AND NOT aTMR_ChFault[{idx}, 3] THEN")
        a(f"    (* Single Fault: Channel A Failed -> Degrade to 1oo2 across B and C *)")
        a(f"    aTMR_Degraded_1oo2[{idx}] := TRUE;")
        a(f"    aTMR_Failed_Trip[{idx}] := FALSE;")
        a(f"    IF ABS(aTMR_ChB[{idx}] - aTMR_ChC[{idx}]) <= (1.5 * aTMR_DiscrepancyLimit[{idx}]) THEN")
        if bias == "MIN":
            a(f"        IF aTMR_ChB[{idx}] < aTMR_ChC[{idx}] THEN")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChB[{idx}]; (* Conservative MIN Selection *)")
            a(f"        ELSE")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChC[{idx}];")
            a(f"        END_IF;")
        else:
            a(f"        IF aTMR_ChB[{idx}] > aTMR_ChC[{idx}] THEN")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChB[{idx}]; (* Conservative MAX Selection *)")
            a(f"        ELSE")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChC[{idx}];")
            a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        (* Secondary Discrepancy in Degraded Mode -> Immediate Triad Trip *)")
        a(f"        aTMR_Failed_Trip[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF NOT aTMR_ChFault[{idx}, 1] AND aTMR_ChFault[{idx}, 2] AND NOT aTMR_ChFault[{idx}, 3] THEN")
        a(f"    (* Single Fault: Channel B Failed -> Degrade to 1oo2 across A and C *)")
        a(f"    aTMR_Degraded_1oo2[{idx}] := TRUE;")
        a(f"    aTMR_Failed_Trip[{idx}] := FALSE;")
        a(f"    IF ABS(aTMR_ChA[{idx}] - aTMR_ChC[{idx}]) <= (1.5 * aTMR_DiscrepancyLimit[{idx}]) THEN")
        if bias == "MIN":
            a(f"        IF aTMR_ChA[{idx}] < aTMR_ChC[{idx}] THEN")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChA[{idx}]; (* Conservative MIN Selection *)")
            a(f"        ELSE")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChC[{idx}];")
            a(f"        END_IF;")
        else:
            a(f"        IF aTMR_ChA[{idx}] > aTMR_ChC[{idx}] THEN")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChA[{idx}]; (* Conservative MAX Selection *)")
            a(f"        ELSE")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChC[{idx}];")
            a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        aTMR_Failed_Trip[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF NOT aTMR_ChFault[{idx}, 1] AND NOT aTMR_ChFault[{idx}, 2] AND aTMR_ChFault[{idx}, 3] THEN")
        a(f"    (* Single Fault: Channel C Failed -> Degrade to 1oo2 across A and B *)")
        a(f"    aTMR_Degraded_1oo2[{idx}] := TRUE;")
        a(f"    aTMR_Failed_Trip[{idx}] := FALSE;")
        a(f"    IF ABS(aTMR_ChA[{idx}] - aTMR_ChB[{idx}]) <= (1.5 * aTMR_DiscrepancyLimit[{idx}]) THEN")
        if bias == "MIN":
            a(f"        IF aTMR_ChA[{idx}] < aTMR_ChB[{idx}] THEN")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChA[{idx}]; (* Conservative MIN Selection *)")
            a(f"        ELSE")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChB[{idx}];")
            a(f"        END_IF;")
        else:
            a(f"        IF aTMR_ChA[{idx}] > aTMR_ChB[{idx}] THEN")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChA[{idx}]; (* Conservative MAX Selection *)")
            a(f"        ELSE")
            a(f"            aTMR_VotedValue[{idx}] := aTMR_ChB[{idx}];")
            a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        aTMR_Failed_Trip[{idx}] := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Multi-Channel Failure: Two or more sensors failed in Triad #{idx} -> Latch Triad Failure *)")
        a(f"    aTMR_Degraded_1oo2[{idx}] := FALSE;")
        a(f"    aTMR_Failed_Trip[{idx}] := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Latch Process Output for Triad #{idx} *)")
        a(f"{out_v} := aTMR_VotedValue[{idx}];")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p1 = generate_phase1()
    print(f"Phase 1 generated: {len(p1):,d} characters, {len(p1.splitlines()):,d} lines")
