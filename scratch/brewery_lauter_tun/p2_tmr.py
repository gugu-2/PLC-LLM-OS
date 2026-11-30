# scratch/brewery_lauter_tun/p2_tmr.py
"""
Phase 1: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
         with Discrepancy Timers, Fault Latching, and Bumpless Degradation
System: Commercial Brewery Automated 12-Meter Lauter Tun
Covers all 6 primary process sensor triads:
  1. DiffPress (PDT-LT101A/B/C) [mbar]
  2. TempSparge (TT-LT102A/B/C) [deg C]
  3. FlowRunoff (FT-LT103A/B/C) [hL/h]
  4. Turbidity (AT-LT104A/B/C) [EBC]
  5. RakePos (ZT-LT105A/B/C) [mm]
  6. RakeSpeed (ST-LT106A/B/C) [rpm]
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                       *)")
    a("(* ==================================================================================================================== *)")
    a("(* Scan time conditioning & deterministic execution counter *)")
    a("IF (rPLCScanCycleTimeMs >= 1.0) AND (rPLCScanCycleTimeMs <= 200.0) THEN")
    a("    rDtSec := rPLCScanCycleTimeMs / 1000.0;")
    a("ELSE")
    a("    rDtSec := 0.020; (* Fallback nominal 20.0 ms scan interval [s] *)")
    a("END_IF;")
    a("rScanExecCounter := rScanExecCounter + 1;")
    a("")

    triads = [
        {
            "name": "DiffPress",
            "desc": "False Bottom Differential Pressure [mbar]",
            "unit": "mbar",
            "chA": "rDiffPressFalseBottom_PDT101A",
            "chB": "rDiffPressFalseBottom_PDT101B",
            "chC": "rDiffPressFalseBottom_PDT101C",
            "fltA": "bDiffPress_Fault_ChA",
            "fltB": "bDiffPress_Fault_ChB",
            "fltC": "bDiffPress_Fault_ChC",
            "out": "rVotedDiffPress_Mbar",
            "min_rng": "-20.0",
            "max_rng": "350.0",
            "safe_val": "95.0",
        },
        {
            "name": "TempSparge",
            "desc": "Sparging Water Header Temperature [deg C]",
            "unit": "deg C",
            "chA": "rTempSpargeWater_TT102A",
            "chB": "rTempSpargeWater_TT102B",
            "chC": "rTempSpargeWater_TT102C",
            "fltA": "bTempSparge_Fault_ChA",
            "fltB": "bTempSparge_Fault_ChB",
            "fltC": "bTempSparge_Fault_ChC",
            "out": "rVotedSpargeTemp_DegC",
            "min_rng": "0.0",
            "max_rng": "110.0",
            "safe_val": "78.0",
        },
        {
            "name": "FlowRunoff",
            "desc": "Main Wort Run-Off Volumetric Flow [hL/h]",
            "unit": "hL/h",
            "chA": "rFlowWortRunoff_FT103A",
            "chB": "rFlowWortRunoff_FT103B",
            "chC": "rFlowWortRunoff_FT103C",
            "fltA": "bFlowRunoff_Fault_ChA",
            "fltB": "bFlowRunoff_Fault_ChB",
            "fltC": "bFlowRunoff_Fault_ChC",
            "out": "rVotedRunoffFlow_HLH",
            "min_rng": "0.0",
            "max_rng": "900.0",
            "safe_val": "0.0",
        },
        {
            "name": "Turbidity",
            "desc": "Inline Optical Wort Turbidity Photometer [EBC]",
            "unit": "EBC",
            "chA": "rTurbidityWort_AT104A",
            "chB": "rTurbidityWort_AT104B",
            "chC": "rTurbidityWort_AT104C",
            "fltA": "bTurbidity_Fault_ChA",
            "fltB": "bTurbidity_Fault_ChB",
            "fltC": "bTurbidity_Fault_ChC",
            "out": "rVotedTurbidity_EBC",
            "min_rng": "0.0",
            "max_rng": "250.0",
            "safe_val": "35.0",
        },
        {
            "name": "RakePos",
            "desc": "Hydraulic Rake Lifting Cylinder Elevation [mm]",
            "unit": "mm",
            "chA": "rRakeLiftPos_ZT105A",
            "chB": "rRakeLiftPos_ZT105B",
            "chC": "rRakeLiftPos_ZT105C",
            "fltA": "bRakeLiftPos_Fault_ChA",
            "fltB": "bRakeLiftPos_Fault_ChB",
            "fltC": "bRakeLiftPos_Fault_ChC",
            "out": "rVotedRakeHeight_Mm",
            "min_rng": "0.0",
            "max_rng": "650.0",
            "safe_val": "600.0",
        },
        {
            "name": "RakeSpeed",
            "desc": "Rotary Cutting Knife & Rake Drive Speed [rpm]",
            "unit": "rpm",
            "chA": "rRakeRotSpeed_ST106A",
            "chB": "rRakeRotSpeed_ST106B",
            "chC": "rRakeRotSpeed_ST106C",
            "fltA": "bRakeRotSpeed_Fault_ChA",
            "fltB": "bRakeRotSpeed_Fault_ChB",
            "fltC": "bRakeRotSpeed_Fault_ChC",
            "out": "rVotedRakeSpeed_Rpm",
            "min_rng": "-0.5",
            "max_rng": "6.0",
            "safe_val": "0.0",
        },
    ]

    for idx, t in enumerate(triads, start=1):
        n = t["name"]
        u = t["unit"]
        chA, chB, chC = t["chA"], t["chB"], t["chC"]
        fA, fB, fC = t["fltA"], t["fltB"], t["fltC"]
        out = t["out"]
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* TMR Triad {idx}: {t['desc']} *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"IF bLauterResetPB AND NOT {fA} AND ({chA} >= {t['min_rng']}) AND ({chA} <= {t['max_rng']}) THEN")
        a(f"    bTMR_{n}_LatchedFaultA := FALSE;")
        a(f"    rTMR_{n}_TimerChA := 0.0;")
        a(f"END_IF;")
        a(f"IF bLauterResetPB AND NOT {fB} AND ({chB} >= {t['min_rng']}) AND ({chB} <= {t['max_rng']}) THEN")
        a(f"    bTMR_{n}_LatchedFaultB := FALSE;")
        a(f"    rTMR_{n}_TimerChB := 0.0;")
        a(f"END_IF;")
        a(f"IF bLauterResetPB AND NOT {fC} AND ({chC} >= {t['min_rng']}) AND ({chC} <= {t['max_rng']}) THEN")
        a(f"    bTMR_{n}_LatchedFaultC := FALSE;")
        a(f"    rTMR_{n}_TimerChC := 0.0;")
        a(f"END_IF;")
        a("")
        a(f"(* Out-of-range hardware diagnostic check *)")
        a(f"IF {fA} OR ({chA} < {t['min_rng']}) OR ({chA} > {t['max_rng']}) THEN")
        a(f"    bTMR_{n}_LatchedFaultA := TRUE;")
        a(f"END_IF;")
        a(f"IF {fB} OR ({chB} < {t['min_rng']}) OR ({chB} > {t['max_rng']}) THEN")
        a(f"    bTMR_{n}_LatchedFaultB := TRUE;")
        a(f"END_IF;")
        a(f"IF {fC} OR ({chC} < {t['min_rng']}) OR ({chC} > {t['max_rng']}) THEN")
        a(f"    bTMR_{n}_LatchedFaultC := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Pairwise absolute deviation computation [{u}] *)")
        a(f"rTMR_{n}_DiffAB := ABS({chA} - {chB});")
        a(f"rTMR_{n}_DiffBC := ABS({chB} - {chC});")
        a(f"rTMR_{n}_DiffCA := ABS({chC} - {chA});")
        a("")
        a(f"(* Discrepancy isolation when all 3 channels are nominally online *)")
        a(f"IF (NOT bTMR_{n}_LatchedFaultA) AND (NOT bTMR_{n}_LatchedFaultB) AND (NOT bTMR_{n}_LatchedFaultC) THEN")
        a(f"    IF (rTMR_{n}_DiffAB > rTMR_{n}_Tolerance) AND (rTMR_{n}_DiffCA > rTMR_{n}_Tolerance) AND (rTMR_{n}_DiffBC <= rTMR_{n}_Tolerance) THEN")
        a(f"        rTMR_{n}_TimerChA := rTMR_{n}_TimerChA + rDtSec;")
        a(f"    ELSE")
        a(f"        rTMR_{n}_TimerChA := MAX(0.0, rTMR_{n}_TimerChA - 0.5 * rDtSec);")
        a(f"    END_IF;")
        a(f"    IF (rTMR_{n}_DiffAB > rTMR_{n}_Tolerance) AND (rTMR_{n}_DiffBC > rTMR_{n}_Tolerance) AND (rTMR_{n}_DiffCA <= rTMR_{n}_Tolerance) THEN")
        a(f"        rTMR_{n}_TimerChB := rTMR_{n}_TimerChB + rDtSec;")
        a(f"    ELSE")
        a(f"        rTMR_{n}_TimerChB := MAX(0.0, rTMR_{n}_TimerChB - 0.5 * rDtSec);")
        a(f"    END_IF;")
        a(f"    IF (rTMR_{n}_DiffBC > rTMR_{n}_Tolerance) AND (rTMR_{n}_DiffCA > rTMR_{n}_Tolerance) AND (rTMR_{n}_DiffAB <= rTMR_{n}_Tolerance) THEN")
        a(f"        rTMR_{n}_TimerChC := rTMR_{n}_TimerChC + rDtSec;")
        a(f"    ELSE")
        a(f"        rTMR_{n}_TimerChC := MAX(0.0, rTMR_{n}_TimerChC - 0.5 * rDtSec);")
        a(f"    END_IF;")
        a(f"    IF (rTMR_{n}_TimerChA >= rTMR_{n}_TripDelaySec) THEN bTMR_{n}_LatchedFaultA := TRUE; END_IF;")
        a(f"    IF (rTMR_{n}_TimerChB >= rTMR_{n}_TripDelaySec) THEN bTMR_{n}_LatchedFaultB := TRUE; END_IF;")
        a(f"    IF (rTMR_{n}_TimerChC >= rTMR_{n}_TripDelaySec) THEN bTMR_{n}_LatchedFaultC := TRUE; END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Build 3-bit channel health mask *)")
        a(f"byTMR_{n}_HealthMask := 16#00;")
        a(f"IF NOT bTMR_{n}_LatchedFaultA THEN byTMR_{n}_HealthMask := byTMR_{n}_HealthMask OR 16#01; END_IF;")
        a(f"IF NOT bTMR_{n}_LatchedFaultB THEN byTMR_{n}_HealthMask := byTMR_{n}_HealthMask OR 16#02; END_IF;")
        a(f"IF NOT bTMR_{n}_LatchedFaultC THEN byTMR_{n}_HealthMask := byTMR_{n}_HealthMask OR 16#04; END_IF;")
        a("")
        a(f"(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)")
        a(f"bTMR_{n}_Degraded2oo2 := FALSE;")
        a(f"bTMR_{n}_Degraded1oo1 := FALSE;")
        a(f"bTMR_{n}_TripleFail := FALSE;")
        a(f"IF (byTMR_{n}_HealthMask = 16#07) THEN")
        a(f"    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)")
        a(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} <= {chB}) AND ({chA} >= {chC})) THEN")
        a(f"        {out} := {chA};")
        a(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} <= {chA}) AND ({chB} >= {chC})) THEN")
        a(f"        {out} := {chB};")
        a(f"    ELSE")
        a(f"        {out} := {chC};")
        a(f"    END_IF;")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSIF (byTMR_{n}_HealthMask = 16#03) THEN")
        a(f"    (* Degraded 2oo2: Channels A & B *)")
        a(f"    bTMR_{n}_Degraded2oo2 := TRUE;")
        a(f"    {out} := 0.5 * ({chA} + {chB});")
        a(f"    IF (rTMR_{n}_DiffAB > 2.5 * rTMR_{n}_Tolerance) THEN")
        a(f"        {out} := rTMR_{n}_PrevVoted;")
        a(f"    END_IF;")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSIF (byTMR_{n}_HealthMask = 16#05) THEN")
        a(f"    (* Degraded 2oo2: Channels A & C *)")
        a(f"    bTMR_{n}_Degraded2oo2 := TRUE;")
        a(f"    {out} := 0.5 * ({chA} + {chC});")
        a(f"    IF (rTMR_{n}_DiffCA > 2.5 * rTMR_{n}_Tolerance) THEN")
        a(f"        {out} := rTMR_{n}_PrevVoted;")
        a(f"    END_IF;")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSIF (byTMR_{n}_HealthMask = 16#06) THEN")
        a(f"    (* Degraded 2oo2: Channels B & C *)")
        a(f"    bTMR_{n}_Degraded2oo2 := TRUE;")
        a(f"    {out} := 0.5 * ({chB} + {chC});")
        a(f"    IF (rTMR_{n}_DiffBC > 2.5 * rTMR_{n}_Tolerance) THEN")
        a(f"        {out} := rTMR_{n}_PrevVoted;")
        a(f"    END_IF;")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSIF (byTMR_{n}_HealthMask = 16#01) THEN")
        a(f"    (* Degraded 1oo1: Channel A only *)")
        a(f"    bTMR_{n}_Degraded1oo1 := TRUE;")
        a(f"    {out} := {chA};")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSIF (byTMR_{n}_HealthMask = 16#02) THEN")
        a(f"    (* Degraded 1oo1: Channel B only *)")
        a(f"    bTMR_{n}_Degraded1oo1 := TRUE;")
        a(f"    {out} := {chB};")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSIF (byTMR_{n}_HealthMask = 16#04) THEN")
        a(f"    (* Degraded 1oo1: Channel C only *)")
        a(f"    bTMR_{n}_Degraded1oo1 := TRUE;")
        a(f"    {out} := {chC};")
        a(f"    rTMR_{n}_HoldValue := {out};")
        a(f"ELSE")
        a(f"    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)")
        a(f"    bTMR_{n}_TripleFail := TRUE;")
        a(f"    IF bFirstScanInitDone THEN")
        a(f"        {out} := rTMR_{n}_HoldValue;")
        a(f"    ELSE")
        a(f"        {out} := {t['safe_val']};")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Bumpless rate-of-change conditioning across degradation transitions *)")
        a(f"IF bFirstScanInitDone THEN")
        a(f"    IF ({out} - rTMR_{n}_PrevVoted) > (rTMR_{n}_MaxSlewRate * rDtSec) THEN")
        a(f"        {out} := rTMR_{n}_PrevVoted + (rTMR_{n}_MaxSlewRate * rDtSec);")
        a(f"    ELSIF (rTMR_{n}_PrevVoted - {out}) > (rTMR_{n}_MaxSlewRate * rDtSec) THEN")
        a(f"        {out} := rTMR_{n}_PrevVoted - (rTMR_{n}_MaxSlewRate * rDtSec);")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"rTMR_{n}_PrevVoted := {out};")
        a("")

    a("(* Radial False-Bottom Zone dP Cross-Validation & Channeling Dispersion Index *)")
    a("rZoneMeanDiffPress := 0.25 * (rDiffPressZone1_Mbar + rDiffPressZone2_Mbar + rDiffPressZone3_Mbar + rDiffPressZone4_Mbar);")
    a("rChannelingIndex := MAX(ABS(rDiffPressZone1_Mbar - rZoneMeanDiffPress), ABS(rDiffPressZone2_Mbar - rZoneMeanDiffPress));")
    a("rChannelingIndex := MAX(rChannelingIndex, ABS(rDiffPressZone3_Mbar - rZoneMeanDiffPress));")
    a("rChannelingIndex := MAX(rChannelingIndex, ABS(rDiffPressZone4_Mbar - rZoneMeanDiffPress));")
    a("IF bTMR_DiffPress_TripleFail THEN")
    a("    (* Fallback to radial zone manifold mean if all 3 primary PDT-LT101 sensors fail *)")
    a("    rVotedDiffPress_Mbar := MAX(0.0, rZoneMeanDiffPress);")
    a("END_IF;")
    a("")

    return "\n".join(lines)
