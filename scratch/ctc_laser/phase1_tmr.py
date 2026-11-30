# -*- coding: utf-8 -*-
"""
phase1_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers
& Bumpless Degradation for 4 distinct sensor triads.
"""

def generate_phase1():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* In accordance with IEC 61508 SIL 3 and ISO 13849-1 Category 4 architecture requirements, all primary  *)")
    lines.append("(* mission-critical process transducers are configured in redundant Triple Modular Redundant (TMR)      *)")
    lines.append("(* 2oo3 triads. Transducer telemetry undergoes:                                                        *)")
    lines.append("(*  1. Range boundary verification [Engineering Units]                                                  *)")
    lines.append("(*  2. Slew rate-of-change (d/dt) spike anomaly rejection                                               *)")
    lines.append("(*  3. Pairwise cross-channel discrepancy error evaluation                                              *)")
    lines.append("(*  4. Dedicated TON debounce dwell timers to filter fast electromagnetic transients                    *)")
    lines.append("(*  5. Bumpless degradation state transitions: Mode 0 (2oo3) -> Mode 1 (1oo2) -> Mode 2 (Hold) -> 3     *)")
    lines.append("(*  6. Low-pass exponential rate-limited smoothing to prevent downstream MPC derivative kick            *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "name": "OCT_KeyholeDepth",
            "desc": "TRIAD 1: COAXIAL OPTICAL COHERENCE TOMOGRAPHY (OCT) KEYHOLE PENETRATION DEPTH [um]",
            "prefix": "OCT",
            "unit": "um",
            "chA": "rOCT_KeyholeDepth_ChA_um",
            "chB": "rOCT_KeyholeDepth_ChB_um",
            "chC": "rOCT_KeyholeDepth_ChC_um",
            "validA": "bOCT_SignalValid_ChA",
            "validB": "bOCT_SignalValid_ChB",
            "validC": "bOCT_SignalValid_ChC",
            "output": "rVotedOCT_KeyholeDepth_um",
            "degMode": "iTMR_OCT_DegradationMode",
            "timer12": "tonTMR_OCT_Discrepancy_12",
            "timer23": "tonTMR_OCT_Discrepancy_23",
            "timer31": "tonTMR_OCT_Discrepancy_31",
            "prevVal": "rOCT_PrevVal",
            "minRange": "0.0",
            "maxRange": "2500.0",
            "tolerance": "45.0",
            "maxSpike": "600.0",
            "dwellTime": "T#15MS",
            "maxSlew": "85.0",
            "defaultSafe": "850.0"
        },
        {
            "name": "Photodiode_IR_Plume",
            "desc": "TRIAD 2: COAXIAL InGaAs FAST PHOTODIODE INFRARED PLUME RADIATION [mV]",
            "prefix": "Plume",
            "unit": "mV",
            "chA": "rPhotodiode_IR_Plume_ChA_mV",
            "chB": "rPhotodiode_IR_Plume_ChB_mV",
            "chC": "rPhotodiode_IR_Plume_ChC_mV",
            "validA": "bPhotodiode_Valid_ChA",
            "validB": "bPhotodiode_Valid_ChB",
            "validC": "bPhotodiode_Valid_ChC",
            "output": "rVotedPhotodiodeIR_mV",
            "degMode": "iTMR_Plume_DegradationMode",
            "timer12": "tonTMR_Plume_Discrepancy_12",
            "timer23": "tonTMR_Plume_Discrepancy_23",
            "timer31": "tonTMR_Plume_Discrepancy_31",
            "prevVal": "rPlume_PrevVal",
            "minRange": "0.0",
            "maxRange": "5000.0",
            "tolerance": "180.0",
            "maxSpike": "950.0",
            "dwellTime": "T#10MS",
            "maxSlew": "250.0",
            "defaultSafe": "1420.0"
        },
        {
            "name": "ArgonFlow_MassRate",
            "desc": "TRIAD 3: INERT SHROUD SHIELDING ARGON GAS MASS FLOW RATE [l/min]",
            "prefix": "Argon",
            "unit": "lpm",
            "chA": "rArgonFlow_MassRate_ChA_lpm",
            "chB": "rArgonFlow_MassRate_ChB_lpm",
            "chC": "rArgonFlow_MassRate_ChC_lpm",
            "validA": "bArgonFlow_Valid_ChA",
            "validB": "bArgonFlow_Valid_ChB",
            "validC": "bArgonFlow_Valid_ChC",
            "output": "rVotedArgonFlow_lpm",
            "degMode": "iTMR_Argon_DegradationMode",
            "timer12": "tonTMR_Argon_Discrepancy_12",
            "timer23": "tonTMR_Argon_Discrepancy_23",
            "timer31": "tonTMR_Argon_Discrepancy_31",
            "prevVal": "rArgon_PrevVal",
            "minRange": "0.0",
            "maxRange": "80.0",
            "tolerance": "3.5",
            "maxSpike": "8.0",
            "dwellTime": "T#25MS",
            "maxSlew": "3.0",
            "defaultSafe": "32.0"
        },
        {
            "name": "Chiller_WaterTemp",
            "desc": "TRIAD 4: LASER CAVITY DEIONIZED COOLING WATER TEMPERATURE [deg C]",
            "prefix": "Chiller",
            "unit": "degC",
            "chA": "rChiller_WaterTemp_ChA_degC",
            "chB": "rChiller_WaterTemp_ChB_degC",
            "chC": "rChiller_WaterTemp_ChC_degC",
            "validA": "bChiller_WaterTemp_Valid_ChA",
            "validB": "bChiller_WaterTemp_Valid_ChB",
            "validC": "bChiller_WaterTemp_Valid_ChC",
            "output": "rVotedChillerTemp_degC",
            "degMode": "iTMR_Chiller_DegradationMode",
            "timer12": "tonTMR_Chiller_Discrepancy_12",
            "timer23": "tonTMR_Chiller_Discrepancy_23",
            "timer31": "tonTMR_Chiller_Discrepancy_31",
            "prevVal": "rChiller_PrevVal",
            "minRange": "5.0",
            "maxRange": "45.0",
            "tolerance": "1.2",
            "maxSpike": "2.0",
            "dwellTime": "T#50MS",
            "maxSlew": "0.5",
            "defaultSafe": "21.5"
        }
    ]

    for t in triads:
        p = t["prefix"]
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* {t['desc']} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        
        # 1. Range Check
        lines.append(f"(* Sub-Step 1.1: Physical Measurement Range Boundary Verification *)")
        lines.append(f"IF ({t['chA']} >= {t['minRange']}) AND ({t['chA']} <= {t['maxRange']}) THEN")
        lines.append(f"    bTMR_{p}_ChA_RangeOk := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChA_RangeOk := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['chB']} >= {t['minRange']}) AND ({t['chB']} <= {t['maxRange']}) THEN")
        lines.append(f"    bTMR_{p}_ChB_RangeOk := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChB_RangeOk := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ({t['chC']} >= {t['minRange']}) AND ({t['chC']} <= {t['maxRange']}) THEN")
        lines.append(f"    bTMR_{p}_ChC_RangeOk := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChC_RangeOk := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # 2. Spike Detection
        lines.append(f"(* Sub-Step 1.2: Dynamic Spike Rate-of-Change (d/dt) Anomaly Rejection *)")
        lines.append(f"IF ABS({t['chA']} - {t['prevVal']}) > {t['maxSpike']} THEN")
        lines.append(f"    bTMR_{p}_ChA_SpikeDetected := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChA_SpikeDetected := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ABS({t['chB']} - {t['prevVal']}) > {t['maxSpike']} THEN")
        lines.append(f"    bTMR_{p}_ChB_SpikeDetected := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChB_SpikeDetected := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF ABS({t['chC']} - {t['prevVal']}) > {t['maxSpike']} THEN")
        lines.append(f"    bTMR_{p}_ChC_SpikeDetected := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    bTMR_{p}_ChC_SpikeDetected := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

        # 3. Overall Channel Health
        lines.append(f"(* Sub-Step 1.3: Aggregate Individual Channel Health Status *)")
        lines.append(f"bTMR_{p}_ChA_Healthy := {t['validA']} AND bTMR_{p}_ChA_RangeOk AND (NOT bTMR_{p}_ChA_SpikeDetected);")
        lines.append(f"bTMR_{p}_ChB_Healthy := {t['validB']} AND bTMR_{p}_ChB_RangeOk AND (NOT bTMR_{p}_ChB_SpikeDetected);")
        lines.append(f"bTMR_{p}_ChC_Healthy := {t['validC']} AND bTMR_{p}_ChC_RangeOk AND (NOT bTMR_{p}_ChC_SpikeDetected);")
        lines.append("")

        # 4. Pairwise Discrepancies
        lines.append(f"(* Sub-Step 1.4: Cross-Channel Differential Discrepancy Calculations *)")
        lines.append(f"rTMR_{p}_Diff_AB := ABS({t['chA']} - {t['chB']});")
        lines.append(f"rTMR_{p}_Diff_BC := ABS({t['chB']} - {t['chC']});")
        lines.append(f"rTMR_{p}_Diff_CA := ABS({t['chC']} - {t['chA']});")
        lines.append("")
        lines.append(f"bTMR_{p}_Discrepancy_AB := (rTMR_{p}_Diff_AB > {t['tolerance']});")
        lines.append(f"bTMR_{p}_Discrepancy_BC := (rTMR_{p}_Diff_BC > {t['tolerance']});")
        lines.append(f"bTMR_{p}_Discrepancy_CA := (rTMR_{p}_Diff_CA > {t['tolerance']});")
        lines.append("")

        # 5. TON Debounce Timers
        lines.append(f"(* Sub-Step 1.5: Discrepancy Debounce Integration Timers *)")
        lines.append(f"{t['timer12']}(IN := (bTMR_{p}_ChA_Healthy AND bTMR_{p}_ChB_Healthy AND bTMR_{p}_Discrepancy_AB), PT := {t['dwellTime']});")
        lines.append(f"{t['timer23']}(IN := (bTMR_{p}_ChB_Healthy AND bTMR_{p}_ChC_Healthy AND bTMR_{p}_Discrepancy_BC), PT := {t['dwellTime']});")
        lines.append(f"{t['timer31']}(IN := (bTMR_{p}_ChC_Healthy AND bTMR_{p}_ChA_Healthy AND bTMR_{p}_Discrepancy_CA), PT := {t['dwellTime']});")
        lines.append("")
        lines.append(f"bTMR_{p}_Fault_AB := {t['timer12']}.Q;")
        lines.append(f"bTMR_{p}_Fault_BC := {t['timer23']}.Q;")
        lines.append(f"bTMR_{p}_Fault_CA := {t['timer31']}.Q;")
        lines.append("")

        # 6. Degradation & Voting Decision Tree
        lines.append(f"(* Sub-Step 1.6: 2oo3 Majority Voting & Deterministic Bumpless Degradation Logic *)")
        lines.append(f"IF bTMR_{p}_ChA_Healthy AND bTMR_{p}_ChB_Healthy AND bTMR_{p}_ChC_Healthy THEN")
        lines.append(f"    (* All 3 Channels Healthy: Check Pairwise Faults *)")
        lines.append(f"    IF (NOT bTMR_{p}_Fault_AB) AND (NOT bTMR_{p}_Fault_BC) AND (NOT bTMR_{p}_Fault_CA) THEN")
        lines.append(f"        (* Full 2oo3 Triple Modular Redundancy: Classical Median Selection *)")
        lines.append(f"        IF (({t['chA']} <= {t['chB']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chC']} <= {t['chB']}) AND ({t['chB']} <= {t['chA']})) THEN")
        lines.append(f"            rTMR_{p}_RawVoted := {t['chB']};")
        lines.append(f"        ELSIF (({t['chB']} <= {t['chA']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chC']} <= {t['chA']}) AND ({t['chA']} <= {t['chB']})) THEN")
        lines.append(f"            rTMR_{p}_RawVoted := {t['chA']};")
        lines.append(f"        ELSE")
        lines.append(f"            rTMR_{p}_RawVoted := {t['chC']};")
        lines.append(f"        END_IF;")
        lines.append(f"        {t['degMode']} := 0; (* Mode 0: Full 2oo3 TMR Operative *)")
        lines.append(f"    ELSIF bTMR_{p}_Fault_AB AND bTMR_{p}_Fault_CA THEN")
        lines.append(f"        (* Channel A deviates from both B and C -> Channel A isolated *)")
        lines.append(f"        rTMR_{p}_RawVoted := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"        {t['degMode']} := 1; (* Mode 1: Degraded 1oo2 (ChB + ChC) *)")
        lines.append(f"    ELSIF bTMR_{p}_Fault_AB AND bTMR_{p}_Fault_BC THEN")
        lines.append(f"        (* Channel B deviates from both A and C -> Channel B isolated *)")
        lines.append(f"        rTMR_{p}_RawVoted := 0.5 * ({t['chA']} + {t['chC']});")
        lines.append(f"        {t['degMode']} := 1; (* Mode 1: Degraded 1oo2 (ChA + ChC) *)")
        lines.append(f"    ELSIF bTMR_{p}_Fault_BC AND bTMR_{p}_Fault_CA THEN")
        lines.append(f"        (* Channel C deviates from both A and B -> Channel C isolated *)")
        lines.append(f"        rTMR_{p}_RawVoted := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"        {t['degMode']} := 1; (* Mode 1: Degraded 1oo2 (ChA + ChB) *)")
        lines.append(f"    ELSE")
        lines.append(f"        (* Single pair discrepancy: Take average of non-faulted adjacent pair *)")
        lines.append(f"        IF NOT bTMR_{p}_Fault_AB THEN")
        lines.append(f"            rTMR_{p}_RawVoted := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"        ELSIF NOT bTMR_{p}_Fault_BC THEN")
        lines.append(f"            rTMR_{p}_RawVoted := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"        ELSE")
        lines.append(f"            rTMR_{p}_RawVoted := 0.5 * ({t['chC']} + {t['chA']});")
        lines.append(f"        END_IF;")
        lines.append(f"        {t['degMode']} := 1;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bTMR_{p}_ChA_Healthy AND bTMR_{p}_ChB_Healthy THEN")
        lines.append(f"    (* Channel C Failed Hardware / Range Check *)")
        lines.append(f"    IF NOT bTMR_{p}_Fault_AB THEN")
        lines.append(f"        rTMR_{p}_RawVoted := 0.5 * ({t['chA']} + {t['chB']});")
        lines.append(f"        {t['degMode']} := 1;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{p}_RawVoted := {t['prevVal']};")
        lines.append(f"        {t['degMode']} := 2; (* Mode 2: Safe Hold *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bTMR_{p}_ChB_Healthy AND bTMR_{p}_ChC_Healthy THEN")
        lines.append(f"    (* Channel A Failed Hardware / Range Check *)")
        lines.append(f"    IF NOT bTMR_{p}_Fault_BC THEN")
        lines.append(f"        rTMR_{p}_RawVoted := 0.5 * ({t['chB']} + {t['chC']});")
        lines.append(f"        {t['degMode']} := 1;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{p}_RawVoted := {t['prevVal']};")
        lines.append(f"        {t['degMode']} := 2;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bTMR_{p}_ChC_Healthy AND bTMR_{p}_ChA_Healthy THEN")
        lines.append(f"    (* Channel B Failed Hardware / Range Check *)")
        lines.append(f"    IF NOT bTMR_{p}_Fault_CA THEN")
        lines.append(f"        rTMR_{p}_RawVoted := 0.5 * ({t['chC']} + {t['chA']});")
        lines.append(f"        {t['degMode']} := 1;")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{p}_RawVoted := {t['prevVal']};")
        lines.append(f"        {t['degMode']} := 2;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bTMR_{p}_ChA_Healthy THEN")
        lines.append(f"    (* Only Channel A Healthy: Degraded Single Channel Fallback *)")
        lines.append(f"    rTMR_{p}_RawVoted := {t['chA']};")
        lines.append(f"    {t['degMode']} := 2;")
        lines.append(f"ELSIF bTMR_{p}_ChB_Healthy THEN")
        lines.append(f"    (* Only Channel B Healthy: Degraded Single Channel Fallback *)")
        lines.append(f"    rTMR_{p}_RawVoted := {t['chB']};")
        lines.append(f"    {t['degMode']} := 2;")
        lines.append(f"ELSIF bTMR_{p}_ChC_Healthy THEN")
        lines.append(f"    (* Only Channel C Healthy: Degraded Single Channel Fallback *)")
        lines.append(f"    rTMR_{p}_RawVoted := {t['chC']};")
        lines.append(f"    {t['degMode']} := 2;")
        lines.append(f"ELSE")
        lines.append(f"    (* All 3 Transducers Faulted: Catastrophic Common-Cause Failure *)")
        lines.append(f"    rTMR_{p}_RawVoted := {t['defaultSafe']};")
        lines.append(f"    {t['degMode']} := 3; (* Mode 3: Failsafe Trip *)")
        lines.append(f"END_IF;")
        lines.append("")

        # 7. Slew-rate limiting and final output
        lines.append(f"(* Sub-Step 1.7: Low-Pass Rate-Limited Output Filtering & Scan Memory Update *)")
        lines.append(f"rTMR_{p}_Delta := rTMR_{p}_RawVoted - {t['prevVal']};")
        lines.append(f"IF ABS(rTMR_{p}_Delta) > {t['maxSlew']} THEN")
        lines.append(f"    IF rTMR_{p}_Delta > 0.0 THEN")
        lines.append(f"        {t['output']} := {t['prevVal']} + {t['maxSlew']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['output']} := {t['prevVal']} - {t['maxSlew']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['output']} := rTMR_{p}_RawVoted;")
        lines.append(f"END_IF;")
        lines.append(f"{t['prevVal']} := {t['output']};")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase1()
    print("Phase 1 chars:", len(txt))
