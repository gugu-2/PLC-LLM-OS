#!/usr/bin/env python3
"""
blowmold_p2_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 6 distinct industrial blow molding sensor triads:
1. Die Mandrel Servo Tooling LVDT Position Transducers (3x LVDTs) [mm]
2. Accumulator Head Melt Pressure Transmitters (3x piezoresistive) [bar]
3. Mold Cavity Internal Blow Pressure Transducers (3x piezoresistive) [bar]
4. Mold Platen Clamping Tonnage Load Cells (3x strain gauge triads) [kN]
5. Mold Conformal Cooling Differential Temperature Sensors (3x sensors) [deg C]
6. Parison Optical Infrared Laser Curtain Sag Length (3x optical sensors) [mm]
"""

def generate_phase1_tmr():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION*)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    triads = [
        {
            "id": 1,
            "name": "Die Mandrel Servo Tooling LVDT Position Transducers",
            "unit": "mm",
            "cha": "rMandrelPos_LVDT_ChA",
            "chb": "rMandrelPos_LVDT_ChB",
            "chc": "rMandrelPos_LVDT_ChC",
            "voted": "rVoted_MandrelPos_mm",
            "timer": "tTMR_MandrelPos_DiscrepTimer_s",
            "fault_a": "bTMR_MandrelPos_Fault_ChA",
            "fault_b": "bTMR_MandrelPos_Fault_ChB",
            "fault_c": "bTMR_MandrelPos_Fault_ChC",
            "degraded": "bTMR_MandrelPos_Degraded",
            "tol": "0.15",
            "min_val": "0.00",
            "max_val": "15.00",
            "max_time": "0.08"
        },
        {
            "id": 2,
            "name": "Accumulator Head Melt Pressure Transmitters",
            "unit": "bar",
            "cha": "rDieMeltPress_ChA",
            "chb": "rDieMeltPress_ChB",
            "chc": "rDieMeltPress_ChC",
            "voted": "rVoted_DieMeltPress_bar",
            "timer": "tTMR_DiePress_DiscrepTimer_s",
            "fault_a": "bTMR_DiePress_Fault_ChA",
            "fault_b": "bTMR_DiePress_Fault_ChB",
            "fault_c": "bTMR_DiePress_Fault_ChC",
            "degraded": "bTMR_DiePress_Degraded",
            "tol": "15.0",
            "min_val": "0.0",
            "max_val": "380.0",
            "max_time": "0.15"
        },
        {
            "id": 3,
            "name": "Mold Cavity Internal Blow Pressure Transducers",
            "unit": "bar",
            "cha": "rBlowNeedlePress_ChA",
            "chb": "rBlowNeedlePress_ChB",
            "chc": "rBlowNeedlePress_ChC",
            "voted": "rVoted_BlowNeedlePress_bar",
            "timer": "tTMR_BlowPress_DiscrepTimer_s",
            "fault_a": "bTMR_BlowPress_Fault_ChA",
            "fault_b": "bTMR_BlowPress_Fault_ChB",
            "fault_c": "bTMR_BlowPress_Fault_ChC",
            "degraded": "bTMR_BlowPress_Degraded",
            "tol": "0.80",
            "min_val": "0.0",
            "max_val": "18.0",
            "max_time": "0.10"
        },
        {
            "id": 4,
            "name": "Mold Clamping Toggle Tonnage Strain Gauge Load Cells",
            "unit": "kN",
            "cha": "rClampTonnage_ChA",
            "chb": "rClampTonnage_ChB",
            "chc": "rClampTonnage_ChC",
            "voted": "rVoted_ClampTonnage_kN",
            "timer": "tTMR_ClampTonn_DiscrepTimer_s",
            "fault_a": "bTMR_ClampTonn_Fault_ChA",
            "fault_b": "bTMR_ClampTonn_Fault_ChB",
            "fault_c": "bTMR_ClampTonn_Fault_ChC",
            "degraded": "bTMR_ClampTonn_Degraded",
            "tol": "75.0",
            "min_val": "0.0",
            "max_val": "2800.0",
            "max_time": "0.12"
        },
        {
            "id": 5,
            "name": "Mold Conformal Cooling Differential Temperature Sensors",
            "unit": "deg C",
            "cha": "rMoldCoolDeltaT_ChA",
            "chb": "rMoldCoolDeltaT_ChB",
            "chc": "rMoldCoolDeltaT_ChC",
            "voted": "rVoted_MoldCoolDeltaT_degC",
            "timer": "tTMR_MoldDeltaT_DiscrepTimer_s",
            "fault_a": "bTMR_MoldDeltaT_Fault_ChA",
            "fault_b": "bTMR_MoldDeltaT_Fault_ChB",
            "fault_c": "bTMR_MoldDeltaT_Fault_ChC",
            "degraded": "bTMR_MoldDeltaT_Degraded",
            "tol": "1.50",
            "min_val": "-2.0",
            "max_val": "55.0",
            "max_time": "0.50"
        },
        {
            "id": 6,
            "name": "Parison Optical Infrared Laser Curtain Sag Length",
            "unit": "mm",
            "cha": "rParisonSagLen_ChA",
            "chb": "rParisonSagLen_ChB",
            "chc": "rParisonSagLen_ChC",
            "voted": "rVoted_ParisonSagLen_mm",
            "timer": "tTMR_SagLen_DiscrepTimer_s",
            "fault_a": "bTMR_SagLen_Fault_ChA",
            "fault_b": "bTMR_SagLen_Fault_ChB",
            "fault_c": "bTMR_SagLen_Fault_ChC",
            "degraded": "bTMR_SagLen_Degraded",
            "tol": "25.0",
            "min_val": "0.0",
            "max_val": "2400.0",
            "max_time": "0.08"
        }
    ]

    for t in triads:
        lines.append(f"(* --- SENSOR TRIAD {t['id']}: {t['name'].upper()} [{t['unit']}] --- *)")
        lines.append(f"(* 1. Out-of-Range Boundary Health Validation *)")
        lines.append(f"IF ({t['cha']} < {t['min_val']}) OR ({t['cha']} > {t['max_val']}) THEN")
        lines.append(f"    {t['fault_a']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['chb']} < {t['min_val']}) OR ({t['chb']} > {t['max_val']}) THEN")
        lines.append(f"    {t['fault_b']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['chc']} < {t['min_val']}) OR ({t['chc']} > {t['max_val']}) THEN")
        lines.append(f"    {t['fault_c']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* 2. Channel Pairwise Discrepancy Evaluation *)")
        lines.append(f"IF (ABS({t['cha']} - {t['chb']}) > {t['tol']}) OR (ABS({t['cha']} - {t['chc']}) > {t['tol']}) OR (ABS({t['chb']} - {t['chc']}) > {t['tol']}) THEN")
        lines.append(f"    {t['timer']} := {t['timer']} + (rScanTime_ms / 1000.0);")
        lines.append(f"    IF {t['timer']} >= {t['max_time']} THEN")
        lines.append(f"        (* Identify individual faulty channel through residual divergence *)")
        lines.append(f"        IF (ABS({t['cha']} - {t['chb']}) > {t['tol']}) AND (ABS({t['cha']} - {t['chc']}) > {t['tol']}) THEN")
        lines.append(f"            {t['fault_a']} := TRUE;")
        lines.append(f"        ELSIF (ABS({t['chb']} - {t['cha']}) > {t['tol']}) AND (ABS({t['chb']} - {t['chc']}) > {t['tol']}) THEN")
        lines.append(f"            {t['fault_b']} := TRUE;")
        lines.append(f"        ELSIF (ABS({t['chc']} - {t['cha']}) > {t['tol']}) AND (ABS({t['chc']} - {t['chb']}) > {t['tol']}) THEN")
        lines.append(f"            {t['fault_c']} := TRUE;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['timer']} := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* 3. 2oo3 Median Voting & Bumpless Failover *)")
        lines.append(f"IF (NOT {t['fault_a']}) AND (NOT {t['fault_b']}) AND (NOT {t['fault_c']}) THEN")
        lines.append(f"    (* All 3 channels healthy: True 2oo3 Median Selection *)")
        lines.append(f"    IF (({t['cha']} >= {t['chb']}) AND ({t['cha']} <= {t['chc']})) OR (({t['cha']} <= {t['chb']}) AND ({t['cha']} >= {t['chc']})) THEN")
        lines.append(f"        {t['voted']} := {t['cha']};")
        lines.append(f"    ELSIF (({t['chb']} >= {t['cha']}) AND ({t['chb']} <= {t['chc']})) OR (({t['chb']} <= {t['cha']}) AND ({t['chb']} >= {t['chc']})) THEN")
        lines.append(f"        {t['voted']} := {t['chb']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['voted']} := {t['chc']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['degraded']} := FALSE;")
        lines.append(f"ELSIF {t['fault_a']} AND (NOT {t['fault_b']}) AND (NOT {t['fault_c']}) THEN")
        lines.append(f"    (* Channel A failed: 1oo2 average of B & C *)")
        lines.append(f"    {t['voted']} := 0.50 * ({t['chb']} + {t['chc']});")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"ELSIF {t['fault_b']} AND (NOT {t['fault_a']}) AND (NOT {t['fault_c']}) THEN")
        lines.append(f"    (* Channel B failed: 1oo2 average of A & C *)")
        lines.append(f"    {t['voted']} := 0.50 * ({t['cha']} + {t['chc']});")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"ELSIF {t['fault_c']} AND (NOT {t['fault_a']}) AND (NOT {t['fault_b']}) THEN")
        lines.append(f"    (* Channel C failed: 1oo2 average of A & B *)")
        lines.append(f"    {t['voted']} := 0.50 * ({t['cha']} + {t['chb']});")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Critical multi-channel failure: fail-safe latching *)")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    bSafetyTripActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase1_tmr()
    print(f"Phase 1 TMR generated: {len(content):,} characters, {len(content.splitlines()):,} lines.")
