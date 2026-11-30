#!/usr/bin/env python3
"""
gen_part3_tmr_2oo3.py
Generates part3_tmr_2oo3.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Contains:
- Phase 2: 2oo3 Triple Modular Redundancy (TMR) Voting Architecture across 4 sensor triads:
  1. Stand 7 Exit Gamma-Ray Thickness Triad [mm]
  2. Stand 4 Roll Force Load Cell Triad [kN]
  3. Looper 3 Inter-Stand Strip Tension Triad [kN]
  4. F7 Exit Finishing Delivery Pyrometer Triad [deg C]
- Real-time pairwise discrepancy timers (50 ms trip)
- Median calculation, bumpless degradation (3oo3 -> 2oo3 -> 1oo2 -> Fail-Safe)
- Slew rate clamping on voted outputs
"""

def generate_part3():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* 4 Mission-Critical Sensor Triads: Thickness, Roll Force, Looper Tension, Finishing Temperature      *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "tag": "TMR1_Thickness",
            "name": "TRIAD 1: F7 EXIT GAMMA-RAY STRIP THICKNESS GAUGE",
            "cha": "fTMR_ExitThickness_ChA",
            "chb": "fTMR_ExitThickness_ChB",
            "chc": "fTMR_ExitThickness_ChC",
            "hla": "bTMR_ExitThickHealthy_ChA",
            "hlb": "bTMR_ExitThickHealthy_ChB",
            "hlc": "bTMR_ExitThickHealthy_ChC",
            "out": "fExitStripThicknessVoted",
            "unit": "mm",
            "limit": "0.075",
            "failsafe": "fRefExitThickness",
            "slew_max": "0.010"
        },
        {
            "tag": "TMR2_F4Force",
            "name": "TRIAD 2: STAND F4 HEAVY ROLL FORCE LOAD CELL TRIAD",
            "cha": "fTMR_F4_RollForce_ChA",
            "chb": "fTMR_F4_RollForce_ChB",
            "chc": "fTMR_F4_RollForce_ChC",
            "hla": "bTMR_F4_ForceHealthy_ChA",
            "hlb": "bTMR_F4_ForceHealthy_ChB",
            "hlc": "bTMR_F4_ForceHealthy_ChC",
            "out": "fF4_TotalRollForce_kN",
            "unit": "kN",
            "limit": "1500.0",
            "failsafe": "28500.0",
            "slew_max": "500.0"
        },
        {
            "tag": "TMR3_L3Tension",
            "name": "TRIAD 3: LOOPER L3 CRITICAL INTER-STAND STRIP TENSION TRIAD",
            "cha": "fTMR_L3_Tension_ChA",
            "chb": "fTMR_L3_Tension_ChB",
            "chc": "fTMR_L3_Tension_ChC",
            "hla": "bTMR_L3_TensionHealthy_ChA",
            "hlb": "bTMR_L3_TensionHealthy_ChB",
            "hlc": "bTMR_L3_TensionHealthy_ChC",
            "out": "fL3_StripTensionLoadCell",
            "unit": "kN",
            "limit": "10.0",
            "failsafe": "65.0",
            "slew_max": "5.0"
        },
        {
            "tag": "TMR4_ExitPyrometer",
            "name": "TRIAD 4: F7 FINISHING DELIVERY TEMPERATURE (FDT) PYROMETER TRIAD",
            "cha": "fTMR_ExitTempFDT_ChA",
            "chb": "fTMR_ExitTempFDT_ChB",
            "chc": "fTMR_ExitTempFDT_ChC",
            "hla": "bTMR_ExitTempHealthy_ChA",
            "hlb": "bTMR_ExitTempHealthy_ChB",
            "hlc": "bTMR_ExitTempHealthy_ChC",
            "out": "fExitFinishingTempVoted_degC",
            "unit": "deg C",
            "limit": "25.0",
            "failsafe": "fRefFinishingTemp_FDT",
            "slew_max": "15.0"
        }
    ]

    for t in triads:
        tag = t["tag"]
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* {t['name']} [{t['unit']}] *)")
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        
        # Discrepancy evaluations between channels A, B, C
        lines.append(f"(* Pairwise Channel Difference Absolute Computations *)")
        lines.append(f"fTempRealCalc1 := ABS({t['cha']} - {t['chb']}); (* Delta AB *)")
        lines.append(f"fTempRealCalc2 := ABS({t['chb']} - {t['chc']}); (* Delta BC *)")
        lines.append(f"fTempRealCalc3 := ABS({t['chc']} - {t['cha']}); (* Delta CA *)")
        lines.append("")

        # Discrepancy Debounce Timers (50 ms persistence required)
        lines.append(f"(* Channel A vs Channel B Discrepancy Filter *)")
        lines.append(f"IF (fTempRealCalc1 > {tag}_DiscrepancyLimit) AND {t['hla']} AND {t['hlb']} THEN")
        lines.append(f"    {tag}_DiscrepTimer_AB := {tag}_DiscrepTimer_AB + fCycleTime_dt;")
        lines.append(f"    IF {tag}_DiscrepTimer_AB >= 0.050 THEN")
        lines.append(f"        b{tag}_DiscrepAlarm_AB := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {tag}_DiscrepTimer_AB := 0.0;")
        lines.append(f"    IF bReset THEN")
        lines.append(f"        b{tag}_DiscrepAlarm_AB := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Channel B vs Channel C Discrepancy Filter *)")
        lines.append(f"IF (fTempRealCalc2 > {tag}_DiscrepancyLimit) AND {t['hlb']} AND {t['hlc']} THEN")
        lines.append(f"    {tag}_DiscrepTimer_BC := {tag}_DiscrepTimer_BC + fCycleTime_dt;")
        lines.append(f"    IF {tag}_DiscrepTimer_BC >= 0.050 THEN")
        lines.append(f"        b{tag}_DiscrepAlarm_BC := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {tag}_DiscrepTimer_BC := 0.0;")
        lines.append(f"    IF bReset THEN")
        lines.append(f"        b{tag}_DiscrepAlarm_BC := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Channel C vs Channel A Discrepancy Filter *)")
        lines.append(f"IF (fTempRealCalc3 > {tag}_DiscrepancyLimit) AND {t['hlc']} AND {t['hla']} THEN")
        lines.append(f"    {tag}_DiscrepTimer_CA := {tag}_DiscrepTimer_CA + fCycleTime_dt;")
        lines.append(f"    IF {tag}_DiscrepTimer_CA >= 0.050 THEN")
        lines.append(f"        b{tag}_DiscrepAlarm_CA := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {tag}_DiscrepTimer_CA := 0.0;")
        lines.append(f"    IF bReset THEN")
        lines.append(f"        b{tag}_DiscrepAlarm_CA := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

        # Voting Logic & Bumpless Degradation
        lines.append(f"(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)")
        lines.append(f"IF {t['hla']} AND {t['hlb']} AND {t['hlc']} AND (NOT b{tag}_DiscrepAlarm_AB) AND (NOT b{tag}_DiscrepAlarm_BC) AND (NOT b{tag}_DiscrepAlarm_CA) THEN")
        lines.append(f"    (* All 3 Channels Healthy & Agreeing — Median Computation *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 3;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    IF ({t['cha']} >= {t['chb']} AND {t['cha']} <= {t['chc']}) OR ({t['cha']} >= {t['chc']} AND {t['cha']} <= {t['chb']}) THEN")
        lines.append(f"        {tag}_VotedValue := {t['cha']};")
        lines.append(f"    ELSIF ({t['chb']} >= {t['cha']} AND {t['chb']} <= {t['chc']}) OR ({t['chb']} >= {t['chc']} AND {t['chb']} <= {t['cha']}) THEN")
        lines.append(f"        {tag}_VotedValue := {t['chb']};")
        lines.append(f"    ELSE")
        lines.append(f"        {tag}_VotedValue := {t['chc']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['hla']} AND {t['hlb']} AND ((NOT {t['hlc']}) OR b{tag}_DiscrepAlarm_BC OR b{tag}_DiscrepAlarm_CA) AND (NOT b{tag}_DiscrepAlarm_AB) THEN")
        lines.append(f"    (* Degraded Mode 2: Channel C Faulty, Average A and B *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 2;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    {tag}_VotedValue := ({t['cha']} + {t['chb']}) * 0.5;")
        lines.append(f"ELSIF {t['hlb']} AND {t['hlc']} AND ((NOT {t['hla']}) OR b{tag}_DiscrepAlarm_AB OR b{tag}_DiscrepAlarm_CA) AND (NOT b{tag}_DiscrepAlarm_BC) THEN")
        lines.append(f"    (* Degraded Mode 2: Channel A Faulty, Average B and C *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 2;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    {tag}_VotedValue := ({t['chb']} + {t['chc']}) * 0.5;")
        lines.append(f"ELSIF {t['hla']} AND {t['hlc']} AND ((NOT {t['hlb']}) OR b{tag}_DiscrepAlarm_AB OR b{tag}_DiscrepAlarm_BC) AND (NOT b{tag}_DiscrepAlarm_CA) THEN")
        lines.append(f"    (* Degraded Mode 2: Channel B Faulty, Average A and C *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 2;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    {tag}_VotedValue := ({t['cha']} + {t['chc']}) * 0.5;")
        lines.append(f"ELSIF {t['hla']} AND (NOT {t['hlb']}) AND (NOT {t['hlc']}) THEN")
        lines.append(f"    (* Degraded Mode 1: Sole Channel A Healthy *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 1;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    {tag}_VotedValue := {t['cha']};")
        lines.append(f"ELSIF {t['hlb']} AND (NOT {t['hla']}) AND (NOT {t['hlc']}) THEN")
        lines.append(f"    (* Degraded Mode 1: Sole Channel B Healthy *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 1;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    {tag}_VotedValue := {t['chb']};")
        lines.append(f"ELSIF {t['hlc']} AND (NOT {t['hla']}) AND (NOT {t['hlb']}) THEN")
        lines.append(f"    (* Degraded Mode 1: Sole Channel C Healthy *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 1;")
        lines.append(f"    b{tag}_TriadFaultAlarm := FALSE;")
        lines.append(f"    {tag}_VotedValue := {t['chc']};")
        lines.append(f"ELSE")
        lines.append(f"    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)")
        lines.append(f"    n{tag}_OperatingDegradeMode := 0;")
        lines.append(f"    b{tag}_TriadFaultAlarm := TRUE;")
        lines.append(f"    {tag}_VotedValue := {t['failsafe']};")
        lines.append(f"END_IF;")
        lines.append("")

        # Output assignment with slew clamping
        lines.append(f"(* Slew Rate Limiting & Assignment to Functional Output *)")
        lines.append(f"fTempRealCalc4 := {tag}_VotedValue - {t['out']};")
        lines.append(f"IF fTempRealCalc4 > {t['slew_max']} THEN")
        lines.append(f"    {t['out']} := {t['out']} + {t['slew_max']};")
        lines.append(f"ELSIF fTempRealCalc4 < -({t['slew_max']}) THEN")
        lines.append(f"    {t['out']} := {t['out']} - {t['slew_max']};")
        lines.append(f"ELSE")
        lines.append(f"    {t['out']} := {tag}_VotedValue;")
        lines.append(f"END_IF;")
        lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part3_tmr_2oo3.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part3()
