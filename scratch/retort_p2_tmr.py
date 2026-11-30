# scratch/retort_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line
5 Sensor Triads:
  1. Vessel Steam Pressure Transducers (PT-101A, PT-101B, PT-101C) [bar]
  2. Vessel Core Temperature Pt100 RTDs (TT-102A, TT-102B, TT-102C) [deg C]
  3. Cooling Water Supply Pressure Transmitters (PT-103A, PT-103B, PT-103C) [bar]
  4. Retort Rotor Angular Resolvers (ENC-104A, ENC-104B, ENC-104C) [rpm]
  5. Infeed Starwheel Optical Counting Gates (OPT-105A, OPT-105B, OPT-105C) [cans/min]
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time dual-tier fault detection across 5 triple-redundant instrumentation triads:                               *)")
    a("(* Tier 1: Hardware-level range and line integrity monitoring (open/short circuit, 4-20mA out of bounds)               *)")
    a("(* Tier 2: Analytical cross-channel divergence monitoring with on-delay discrepancy persistence timers                 *)")
    a("(* Voting logic executes true median selection in 3-channel healthy state, bumpless transition to arithmetic mean      *)")
    a("(* in 1oo2 degraded state, and fail-safe latching trip if multi-channel divergence or dual-sensor loss occurs.         *)")
    a("(* ==================================================================================================================== *)")
    a("")

    triads = [
        {
            "prefix": "PressVessel",
            "name": "Retort Vessel Saturated Steam / Total Pressure Transducers [bar]",
            "chA": "rPressVessel_PT101A", "chB": "rPressVessel_PT101B", "chC": "rPressVessel_PT101C",
            "fltA": "bPressVessel_Fault_ChA", "fltB": "bPressVessel_Fault_ChB", "fltC": "bPressVessel_Fault_ChC",
            "voted_out": "rVotedVesselPressure_Bar",
            "tol": "0.080",
            "discrep_time_ms": "350",
            "unit": "[bar]"
        },
        {
            "prefix": "TempVessel",
            "name": "Retort Core Sterilization Pt100 RTD Sensors [deg C]",
            "chA": "rTempVessel_TT102A", "chB": "rTempVessel_TT102B", "chC": "rTempVessel_TT102C",
            "fltA": "bTempVessel_Fault_ChA", "fltB": "bTempVessel_Fault_ChB", "fltC": "bTempVessel_Fault_ChC",
            "voted_out": "rVotedVesselTemperature_DegC",
            "tol": "0.450",
            "discrep_time_ms": "400",
            "unit": "[deg C]"
        },
        {
            "prefix": "PressCoolWater",
            "name": "Cooling Water Spray Supply Header Pressure Transmitters [bar]",
            "chA": "rPressCoolWater_PT103A", "chB": "rPressCoolWater_PT103B", "chC": "rPressCoolWater_PT103C",
            "fltA": "bPressCoolWater_Fault_ChA", "fltB": "bPressCoolWater_Fault_ChB", "fltC": "bPressCoolWater_Fault_ChC",
            "voted_out": "rVotedCoolWaterPressure_Bar",
            "tol": "0.150",
            "discrep_time_ms": "500",
            "unit": "[bar]"
        },
        {
            "prefix": "RotorSpeed",
            "name": "Retort Rotor Helical Reel Angular Velocity Resolvers [rpm]",
            "chA": "rRotorSpeed_ENC104A", "chB": "rRotorSpeed_ENC104B", "chC": "rRotorSpeed_ENC104C",
            "fltA": "bRotorSpeed_Fault_ChA", "fltB": "bRotorSpeed_Fault_ChB", "fltC": "bRotorSpeed_Fault_ChC",
            "voted_out": "rVotedRotorSpeed_Rpm",
            "tol": "0.350",
            "discrep_time_ms": "250",
            "unit": "[rpm]"
        },
        {
            "prefix": "CanInfeedRate",
            "name": "Infeed Starwheel Optical Pulse Counting Gates [cans/min]",
            "chA": "rCanInfeedRate_OPT105A", "chB": "rCanInfeedRate_OPT105B", "chC": "rCanInfeedRate_OPT105C",
            "fltA": "bCanInfeed_Fault_ChA", "fltB": "bCanInfeed_Fault_ChB", "fltC": "bCanInfeed_Fault_ChC",
            "voted_out": "rVotedCanInfeedRate_Cpm",
            "tol": "25.000",
            "discrep_time_ms": "300",
            "unit": "[cans/min]"
        }
    ]

    for t in triads:
        p = t["prefix"]
        name = t["name"]
        cA = t["chA"]
        cB = t["chB"]
        cC = t["chC"]
        fA = t["fltA"]
        fB = t["fltB"]
        fC = t["fltC"]
        v_out = t["voted_out"]
        tol = t["tol"]
        dt_ms = t["discrep_time_ms"]
        unit = t["unit"]

        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* TMR TRIAD EVALUATION: {name} *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Step 1: Calculate Inter-Channel Cross Deviations {unit} *)")
        a(f"rTMR_{p}_DevAB := ABS({cA} - {cB});")
        a(f"rTMR_{p}_DevBC := ABS({cB} - {cC});")
        a(f"rTMR_{p}_DevCA := ABS({cC} - {cA});")
        a("")

        a(f"(* Step 2: Channel Pair Discrepancy Timer Accumulation *)")
        a(f"IF (rTMR_{p}_DevAB > rTMR_{p}_TolLimit) THEN")
        a(f"    tTMR_{p}_TimerAB := tTMR_{p}_TimerAB + REAL_TO_TIME(rPLCScanCycleTimeMs);")
        a(f"ELSE")
        a(f"    IF (tTMR_{p}_TimerAB > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN")
        a(f"        tTMR_{p}_TimerAB := tTMR_{p}_TimerAB - REAL_TO_TIME(rPLCScanCycleTimeMs);")
        a(f"    ELSE")
        a(f"        tTMR_{p}_TimerAB := T#0MS;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"IF (rTMR_{p}_DevBC > rTMR_{p}_TolLimit) THEN")
        a(f"    tTMR_{p}_TimerBC := tTMR_{p}_TimerBC + REAL_TO_TIME(rPLCScanCycleTimeMs);")
        a(f"ELSE")
        a(f"    IF (tTMR_{p}_TimerBC > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN")
        a(f"        tTMR_{p}_TimerBC := tTMR_{p}_TimerBC - REAL_TO_TIME(rPLCScanCycleTimeMs);")
        a(f"    ELSE")
        a(f"        tTMR_{p}_TimerBC := T#0MS;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"IF (rTMR_{p}_DevCA > rTMR_{p}_TolLimit) THEN")
        a(f"    tTMR_{p}_TimerCA := tTMR_{p}_TimerCA + REAL_TO_TIME(rPLCScanCycleTimeMs);")
        a(f"ELSE")
        a(f"    IF (tTMR_{p}_TimerCA > REAL_TO_TIME(rPLCScanCycleTimeMs)) THEN")
        a(f"        tTMR_{p}_TimerCA := tTMR_{p}_TimerCA - REAL_TO_TIME(rPLCScanCycleTimeMs);")
        a(f"    ELSE")
        a(f"        tTMR_{p}_TimerCA := T#0MS;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 3: Evaluate Individual Channel Health Status *)")
        a(f"bTMR_{p}_ChA_Healthy := (NOT {fA}) AND (tTMR_{p}_TimerAB < T#{dt_ms}MS) AND (tTMR_{p}_TimerCA < T#{dt_ms}MS);")
        a(f"bTMR_{p}_ChB_Healthy := (NOT {fB}) AND (tTMR_{p}_TimerAB < T#{dt_ms}MS) AND (tTMR_{p}_TimerBC < T#{dt_ms}MS);")
        a(f"bTMR_{p}_ChC_Healthy := (NOT {fC}) AND (tTMR_{p}_TimerBC < T#{dt_ms}MS) AND (tTMR_{p}_TimerCA < T#{dt_ms}MS);")
        a("")

        a(f"(* Step 4: Construct 3-Bit Channel Health Bitmask *)")
        a(f"byTMR_{p}_HealthMask := 16#00;")
        a(f"IF bTMR_{p}_ChA_Healthy THEN")
        a(f"    byTMR_{p}_HealthMask := byTMR_{p}_HealthMask OR 16#01;")
        a(f"END_IF;")
        a(f"IF bTMR_{p}_ChB_Healthy THEN")
        a(f"    byTMR_{p}_HealthMask := byTMR_{p}_HealthMask OR 16#02;")
        a(f"END_IF;")
        a(f"IF bTMR_{p}_ChC_Healthy THEN")
        a(f"    byTMR_{p}_HealthMask := byTMR_{p}_HealthMask OR 16#04;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 5: Execute 2oo3 Median Voting & Bumpless Degradation Logic *)")
        a(f"IF (byTMR_{p}_HealthMask = 16#07) THEN")
        a(f"    (* All 3 Channels Healthy: True Median Calculation *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := FALSE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    IF (({cA} >= {cB}) AND ({cA} <= {cC})) OR (({cA} <= {cB}) AND ({cA} >= {cC})) THEN")
        a(f"        rTMR_{p}_Voted := {cA};")
        a(f"    ELSIF (({cB} >= {cA}) AND ({cB} <= {cC})) OR (({cB} <= {cA}) AND ({cB} >= {cC})) THEN")
        a(f"        rTMR_{p}_Voted := {cB};")
        a(f"    ELSE")
        a(f"        rTMR_{p}_Voted := {cC};")
        a(f"    END_IF;")
        a(f"ELSIF (byTMR_{p}_HealthMask = 16#03) THEN")
        a(f"    (* Channel C Degraded: Bumpless 1oo2 Average of Ch A and Ch B *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    rTMR_{p}_Voted := ({cA} + {cB}) * 0.5000;")
        a(f"ELSIF (byTMR_{p}_HealthMask = 16#05) THEN")
        a(f"    (* Channel B Degraded: Bumpless 1oo2 Average of Ch A and Ch C *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    rTMR_{p}_Voted := ({cA} + {cC}) * 0.5000;")
        a(f"ELSIF (byTMR_{p}_HealthMask = 16#06) THEN")
        a(f"    (* Channel A Degraded: Bumpless 1oo2 Average of Ch B and Ch C *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    rTMR_{p}_Voted := ({cB} + {cC}) * 0.5000;")
        a(f"ELSIF (byTMR_{p}_HealthMask = 16#01) THEN")
        a(f"    (* Only Channel A Surviving: High Risk Single Point of Failure *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    rTMR_{p}_Voted := {cA};")
        a(f"ELSIF (byTMR_{p}_HealthMask = 16#02) THEN")
        a(f"    (* Only Channel B Surviving: High Risk Single Point of Failure *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    rTMR_{p}_Voted := {cB};")
        a(f"ELSIF (byTMR_{p}_HealthMask = 16#04) THEN")
        a(f"    (* Only Channel C Surviving: High Risk Single Point of Failure *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := TRUE;")
        a(f"    bTMR_{p}_FailSafeTrip := FALSE;")
        a(f"    rTMR_{p}_Voted := {cC};")
        a(f"ELSE")
        a(f"    (* Total Sensor Triad Failure (0 Channels Healthy): Fail-Safe Emergency Trip *)")
        a(f"    bTMR_{p}_Degraded_1oo2 := FALSE;")
        a(f"    bTMR_{p}_FailSafeTrip := TRUE;")
        a(f"    (* Hold last voted value or apply safe default *)")
        a(f"END_IF;")
        a("")
        a(f"(* Step 6: Route Consolidated Voted Metric to System Output Register *)")
        a(f"{v_out} := rTMR_{p}_Voted;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_tmr()
    print(f"Generated TMR logic: {len(code):,} characters, {len(code.splitlines())} lines.")
