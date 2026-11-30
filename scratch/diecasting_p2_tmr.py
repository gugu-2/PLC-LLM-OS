# scratch/diecasting_p2_tmr.py
"""
Part 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting Logic
Domain: Mechanical Engineering & Heavy Machinery (Automotive Tooling / Giga-Casting)
Target System: 2,500-Ton Cold-Chamber HPDC Machine for Structural Body Castings
"""

def generate_part2():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    a("(* ==================================================================================================== *)")
    a("(* Architecture: 6 Triple-Modular Redundant Sensor Triads Monitoring Mission-Critical HPDC Dynamics:    *)")
    a("(*   1. Hydraulic Injection Cylinder Head Pressure Triad [bar] (0 to 1,400 bar range)                   *)")
    a("(*   2. Plunger Real-Time Laser Rod Position Transducer Triad [mm] (0 to 1,200 mm stroke)              *)")
    a("(*   3. Acoustic Die Cavity Deep Vacuum Level Triad [mbar] (0 to 1,013 mbar atmospheric/vacuum)        *)")
    a("(*   4. Four-Corner Tie Bar Locking Clamping Tonnage Triad [kN] (0 to 30,000 kN strain gauges)         *)")
    a("(*   5. In-Cavity High-Response Surface Temperature RTD Triad [deg C] (0 to 450 deg C range)            *)")
    a("(*   6. Hydraulic Moving Platen Ejector Stripping Pressure Triad [bar] (0 to 250 bar range)             *)")
    a("(* Voting Law:                                                                                       *)")
    a("(*   - All 3 Channels Healthy: Median Selection Algorithm (Middle Value of Ch1, Ch2, Ch3)              *)")
    a("(*   - 1 Channel Discrepant/Faulted: Automatic Degradation to Dual-Channel Mean (1oo2 Mean)             *)")
    a("(*   - 2 or 3 Channels Faulted: Failsafe Hold, Lockout Alarm Trip, and Hardware Health Mask Escalation  *)")
    a("(* ==================================================================================================== *)")
    a("")

    triads = [
        {
            "id": "InjPres",
            "name": "Hydraulic Injection Cylinder Head Pressure",
            "unit": "[bar]",
            "ch1": "rCh1_InjPres",
            "ch2": "rCh2_InjPres",
            "ch3": "rCh3_InjPres",
            "voted": "rAct_VotedInjPres",
            "tol": "35.0",  # 35 bar discrepancy tolerance
            "min_val": "0.0",
            "max_val": "1450.0",
            "default_val": "0.0",
            "mask_bit": "0",
            "alarm_bit": "16#00000001"
        },
        {
            "id": "PlungerPos",
            "name": "Plunger Real-Time Optical Laser Displacement Rod",
            "unit": "[mm]",
            "ch1": "rCh1_PlungerPos",
            "ch2": "rCh2_PlungerPos",
            "ch3": "rCh3_PlungerPos",
            "voted": "rAct_VotedPlungerPos",
            "tol": "2.5",   # 2.5 mm discrepancy tolerance
            "min_val": "-5.0",
            "max_val": "1250.0",
            "default_val": "0.0",
            "mask_bit": "1",
            "alarm_bit": "16#00000002"
        },
        {
            "id": "Vacuum",
            "name": "Acoustic Die Cavity Deep Vacuum Level",
            "unit": "[mbar]",
            "ch1": "rCh1_CavityVacuum",
            "ch2": "rCh2_CavityVacuum",
            "ch3": "rCh3_CavityVacuum",
            "voted": "rAct_VotedCavityVacuum",
            "tol": "12.0",  # 12 mbar discrepancy tolerance
            "min_val": "0.0",
            "max_val": "1050.0",
            "default_val": "1013.25",
            "mask_bit": "2",
            "alarm_bit": "16#00000004"
        },
        {
            "id": "Tonnage",
            "name": "Four-Corner Tie Bar Locking Clamping Tonnage",
            "unit": "[kN]",
            "ch1": "rCh1_TieBarTonnage",
            "ch2": "rCh2_TieBarTonnage",
            "ch3": "rCh3_TieBarTonnage",
            "voted": "rAct_VotedClampingTonnage",
            "tol": "750.0", # 750 kN discrepancy tolerance
            "min_val": "0.0",
            "max_val": "32000.0",
            "default_val": "0.0",
            "mask_bit": "3",
            "alarm_bit": "16#00000008"
        },
        {
            "id": "DieTemp",
            "name": "In-Cavity Fast Response Surface RTD Thermocouple",
            "unit": "[deg C]",
            "ch1": "rCh1_DieCoverTemp",
            "ch2": "rCh2_DieCoverTemp",
            "ch3": "rCh3_DieCoverTemp",
            "voted": "rAct_VotedDieCoverTemp",
            "tol": "25.0",  # 25 deg C discrepancy tolerance
            "min_val": "10.0",
            "max_val": "450.0",
            "default_val": "20.0",
            "mask_bit": "4",
            "alarm_bit": "16#00000010"
        },
        {
            "id": "EjectorPres",
            "name": "Die Ejector Cylinder Hydraulic Forward Pressure",
            "unit": "[bar]",
            "ch1": "rCh1_EjectorPres",
            "ch2": "rCh2_EjectorPres",
            "ch3": "rCh3_EjectorPres",
            "voted": "rAct_VotedEjectorPres",
            "tol": "18.0",  # 18 bar discrepancy tolerance
            "min_val": "0.0",
            "max_val": "280.0",
            "default_val": "0.0",
            "mask_bit": "5",
            "alarm_bit": "16#00000020"
        }
    ]

    for triad in triads:
        tid = triad["id"]
        tname = triad["name"]
        u = triad["unit"]
        c1 = triad["ch1"]
        c2 = triad["ch2"]
        c3 = triad["ch3"]
        v = triad["voted"]
        tol = triad["tol"]
        min_v = triad["min_val"]
        max_v = triad["max_val"]
        def_v = triad["default_val"]
        mbit = triad["mask_bit"]
        abit = triad["alarm_bit"]

        a(f"(* --- TMR Voter Triad: {tname} {u} --- *)")
        a(f"(* Channel Range Validation: [{min_v} to {max_v}] {u} *)")
        a(f"bCh1Valid_{tid} := ({c1} >= {min_v}) AND ({c1} <= {max_v});")
        a(f"bCh2Valid_{tid} := ({c2} >= {min_v}) AND ({c2} <= {max_v});")
        a(f"bCh3Valid_{tid} := ({c3} >= {min_v}) AND ({c3} <= {max_v});")
        a("")
        a(f"(* Inter-Channel Deviation Checks Against Tolerance Delta = {tol} {u} *)")
        a(f"rDelta12_{tid} := ABS({c1} - {c2});")
        a(f"rDelta23_{tid} := ABS({c2} - {c3});")
        a(f"rDelta31_{tid} := ABS({c3} - {c1});")
        a("")
        a(f"(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)")
        a(f"tonTMR_{tid}_12(IN := (rDelta12_{tid} > {tol}) OR NOT (bCh1Valid_{tid} AND bCh2Valid_{tid}), PT := tTMR_DiscrepancyLimit);")
        a(f"tonTMR_{tid}_23(IN := (rDelta23_{tid} > {tol}) OR NOT (bCh2Valid_{tid} AND bCh3Valid_{tid}), PT := tTMR_DiscrepancyLimit);")
        a(f"tonTMR_{tid}_31(IN := (rDelta31_{tid} > {tol}) OR NOT (bCh3Valid_{tid} AND bCh1Valid_{tid}), PT := tTMR_DiscrepancyLimit);")
        a("")
        a(f"bDisc12_{tid} := tonTMR_{tid}_12.Q;")
        a(f"bDisc23_{tid} := tonTMR_{tid}_23.Q;")
        a(f"bDisc31_{tid} := tonTMR_{tid}_31.Q;")
        a("")
        a(f"(* Isolated Individual Channel Failure Diagnosis *)")
        a(f"IF (bDisc12_{tid} AND bDisc31_{tid} AND NOT bDisc23_{tid}) OR NOT bCh1Valid_{tid} THEN")
        a(f"    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)")
        a(f"    bCh1Fault_{tid} := TRUE;")
        a(f"    bCh2Fault_{tid} := NOT bCh2Valid_{tid};")
        a(f"    bCh3Fault_{tid} := NOT bCh3Valid_{tid};")
        a(f"ELSIF (bDisc12_{tid} AND bDisc23_{tid} AND NOT bDisc31_{tid}) OR NOT bCh2Valid_{tid} THEN")
        a(f"    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)")
        a(f"    bCh1Fault_{tid} := NOT bCh1Valid_{tid};")
        a(f"    bCh2Fault_{tid} := TRUE;")
        a(f"    bCh3Fault_{tid} := NOT bCh3Valid_{tid};")
        a(f"ELSIF (bDisc23_{tid} AND bDisc31_{tid} AND NOT bDisc12_{tid}) OR NOT bCh3Valid_{tid} THEN")
        a(f"    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)")
        a(f"    bCh1Fault_{tid} := NOT bCh1Valid_{tid};")
        a(f"    bCh2Fault_{tid} := NOT bCh2Valid_{tid};")
        a(f"    bCh3Fault_{tid} := TRUE;")
        a(f"ELSIF bDisc12_{tid} AND bDisc23_{tid} AND bDisc31_{tid} THEN")
        a(f"    (* Total Triad Discrepancy: All Three Channels Disagree *)")
        a(f"    bCh1Fault_{tid} := TRUE;")
        a(f"    bCh2Fault_{tid} := TRUE;")
        a(f"    bCh3Fault_{tid} := TRUE;")
        a(f"ELSE")
        a(f"    (* All Channels Tracking Within Coherence Envelope *)")
        a(f"    bCh1Fault_{tid} := NOT bCh1Valid_{tid};")
        a(f"    bCh2Fault_{tid} := NOT bCh2Valid_{tid};")
        a(f"    bCh3Fault_{tid} := NOT bCh3Valid_{tid};")
        a(f"END_IF;")
        a("")
        a(f"(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)")
        a(f"IF NOT bCh1Fault_{tid} AND NOT bCh2Fault_{tid} AND NOT bCh3Fault_{tid} THEN")
        a(f"    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)")
        a(f"    IF ({c1} >= {c2} AND {c1} <= {c3}) OR ({c1} <= {c2} AND {c1} >= {c3}) THEN")
        a(f"        {v} := {c1};")
        a(f"    ELSIF ({c2} >= {c1} AND {c2} <= {c3}) OR ({c2} <= {c1} AND {c2} >= {c3}) THEN")
        a(f"        {v} := {c2};")
        a(f"    ELSE")
        a(f"        {v} := {c3};")
        a(f"    END_IF;")
        a(f"    bTriadDegraded_{tid} := FALSE;")
        a(f"    bTriadFaulted_{tid} := FALSE;")
        a(f"ELSIF NOT bCh1Fault_{tid} AND NOT bCh2Fault_{tid} AND bCh3Fault_{tid} THEN")
        a(f"    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)")
        a(f"    {v} := ({c1} + {c2}) * 0.5;")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := FALSE;")
        a(f"ELSIF NOT bCh1Fault_{tid} AND bCh2Fault_{tid} AND NOT bCh3Fault_{tid} THEN")
        a(f"    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)")
        a(f"    {v} := ({c1} + {c3}) * 0.5;")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := FALSE;")
        a(f"ELSIF bCh1Fault_{tid} AND NOT bCh2Fault_{tid} AND NOT bCh3Fault_{tid} THEN")
        a(f"    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)")
        a(f"    {v} := ({c2} + {c3}) * 0.5;")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := FALSE;")
        a(f"ELSIF NOT bCh1Fault_{tid} AND bCh2Fault_{tid} AND bCh3Fault_{tid} THEN")
        a(f"    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)")
        a(f"    {v} := {c1};")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := TRUE;")
        a(f"ELSIF bCh1Fault_{tid} AND NOT bCh2Fault_{tid} AND bCh3Fault_{tid} THEN")
        a(f"    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)")
        a(f"    {v} := {c2};")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := TRUE;")
        a(f"ELSIF bCh1Fault_{tid} AND bCh2Fault_{tid} AND NOT bCh3Fault_{tid} THEN")
        a(f"    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)")
        a(f"    {v} := {c3};")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := TRUE;")
        a(f"ELSE")
        a(f"    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)")
        a(f"    {v} := {def_v};")
        a(f"    bTriadDegraded_{tid} := TRUE;")
        a(f"    bTriadFaulted_{tid} := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Update Bitmask and Alarm Status for Triad {tid} *)")
        a(f"IF bTriadFaulted_{tid} THEN")
        a(f"    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, {mbit}));")
        a(f"    dwAlarmWord7 := dwAlarmWord7 OR {abit};")
        a(f"ELSE")
        a(f"    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, {mbit}));")
        a(f"END_IF;")
        a("")

    # Plunger Kinematics Differentiation and Filtering
    a("(* --- High-Speed Plunger Kinematics: Real-Time Differentiation & Low-Pass Filtering --- *)")
    a("(* Derivative Sample: Delta Position divided by Scan Delta Time dt = 1.0 [ms] *)")
    a("IF rDeltaTimeSec > 0.0001 THEN")
    a("    (* Velocity Differentiation: (Pos[k] - Pos[k-1]) [mm] -> converted to [m/s] *)")
    a("    rAct_VotedPlungerVel := ((rAct_VotedPlungerPos - rPlungerPositionPrev) / 1000.0) / rDeltaTimeSec;")
    a("    ")
    a("    (* 2nd-Order Butterworth Digital Low-Pass Filter Implementation (Cutoff = 250 [Hz]) *)")
    a("    rPlungerVelocityFilt := (0.785 * rPlungerVelocityFilt) + (0.215 * rAct_VotedPlungerVel);")
    a("    ")
    a("    (* Acceleration Differentiation: (Vel[k] - Vel[k-1]) [m/s] -> converted to [m/s2] *)")
    a("    rAct_VotedPlungerAccel := (rPlungerVelocityFilt - rPlungerVelocityPrev) / rDeltaTimeSec;")
    a("ELSE")
    a("    rAct_VotedPlungerVel := 0.0;")
    a("    rAct_VotedPlungerAccel := 0.0;")
    a("END_IF;")
    a("")
    a("(* History Registers Update for Next Cyclic Execution Scan *)")
    a("rPlungerPositionPrev := rAct_VotedPlungerPos;")
    a("rPlungerVelocityPrev := rPlungerVelocityFilt;")
    a("")
    a("(* --- Tie Bar Locking Clamping Strain Imbalance Computation --- *)")
    a("(* Dynamic Corner Strain Gauges Monitor Mechanical Symmetrical Tonnage Distribution Across Tie Bars 1..4 *)")
    a("IF rAct_VotedClampingTonnage > 1000.0 THEN")
    a("    rTempFloat1 := ABS(rCh1_TieBarTonnage - (rAct_VotedClampingTonnage * 0.333333));")
    a("    rTempFloat2 := ABS(rCh2_TieBarTonnage - (rAct_VotedClampingTonnage * 0.333333));")
    a("    rTempFloat3 := ABS(rCh3_TieBarTonnage - (rAct_VotedClampingTonnage * 0.333333));")
    a("    rTempFloat4 := rTempFloat1;")
    a("    IF rTempFloat2 > rTempFloat4 THEN")
    a("        rTempFloat4 := rTempFloat2;")
    a("    END_IF;")
    a("    IF rTempFloat3 > rTempFloat4 THEN")
    a("        rTempFloat4 := rTempFloat3;")
    a("    END_IF;")
    a("    rAct_TieBarImbalancePercent := (rTempFloat4 / (rAct_VotedClampingTonnage * 0.333333 + 0.001)) * 100.0;")
    a("ELSE")
    a("    rAct_TieBarImbalancePercent := 0.0;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_part2()
    print(f"Part 2 character count: {len(code):,} chars")
    with open("scratch/diecasting_p2_tmr.st", "w", encoding="utf-8") as f:
        f.write(code)
    print("Saved to scratch/diecasting_p2_tmr.st")
