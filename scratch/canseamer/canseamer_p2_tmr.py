#!/usr/bin/env python3
"""
canseamer_p2_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation.

Covers 5 Critical Industrial Sensor Triads:
1. Turret Main Drive Angular Resolvers (3x absolute optical encoders) [deg]
2. Rotary Lifter Table Axial Load Cells (3x piezo load cells) [kN]
3. Under-Cover CO2 Gassing (UCG) Manifold Pressure Transmitters (3x piezoresistive) [bar]
4. EMAT Seam Resonance Acoustic Transducers (3x ultrasonic EMAT coils) [kHz]
5. Oil Header Main Bearing Lubrication Pressure Transmitters (3x piezoresistive) [bar]
"""

def generate_triad_block(triad_num, name, unit, var_prefix, thresh_val, timer_ms, is_angle=False):
    lines = []
    lines.append(f"(* ==================================================================================================================== *)")
    lines.append(f"(* SENSOR TRIAD {triad_num}: {name.upper()} (2oo3 TRIPLE MODULAR REDUNDANCY) [{unit}] *)")
    lines.append(f"(* ==================================================================================================================== *)")
    
    chA = f"{var_prefix}_ChA" if not is_angle else f"{var_prefix}_ChA_deg"
    chB = f"{var_prefix}_ChB" if not is_angle else f"{var_prefix}_ChB_deg"
    chC = f"{var_prefix}_ChC" if not is_angle else f"{var_prefix}_ChC_deg"
    
    voted_out = f"rVoted_{name}" if not is_angle else "rVoted_TurretAngle_deg"
    degraded_out = f"bTMR_{name}Degraded" if not is_angle else "bTMR_TurretResolverDegraded"
    
    timer_var = f"rTimer_Tr{triad_num}_Discrepancy_ms"
    fA = f"bFault_Tr{triad_num}_ChA"
    fB = f"bFault_Tr{triad_num}_ChB"
    fC = f"bFault_Tr{triad_num}_ChC"
    h_count = f"iHealthyChCount_Tr{triad_num}"
    
    # Pairwise discrepancies
    lines.append(f"(* Step {triad_num}.1: Calculate Pairwise Channel Discrepancies *)")
    if is_angle:
        lines.append(f"rTemp1 := ABS({chA} - {chB});")
        lines.append("IF rTemp1 > 180.0 THEN")
        lines.append("    rTemp1 := 360.0 - rTemp1; (* Account for 0..360 deg circular boundary wrap *)")
        lines.append("END_IF;")
        lines.append(f"rTemp2 := ABS({chB} - {chC});")
        lines.append("IF rTemp2 > 180.0 THEN")
        lines.append("    rTemp2 := 360.0 - rTemp2;")
        lines.append("END_IF;")
        lines.append(f"rTemp3 := ABS({chC} - {chA});")
        lines.append("IF rTemp3 > 180.0 THEN")
        lines.append("    rTemp3 := 360.0 - rTemp3;")
        lines.append("END_IF;")
    else:
        lines.append(f"rTemp1 := ABS({chA} - {chB});")
        lines.append(f"rTemp2 := ABS({chB} - {chC});")
        lines.append(f"rTemp3 := ABS({chC} - {chA});")
    lines.append("")

    # Discrepancy Debounce Timer Integration
    lines.append(f"(* Step {triad_num}.2: Dynamic Discrepancy Accumulator with Linear Recovery *)")
    lines.append(f"IF (rTemp1 > {thresh_val}) OR (rTemp2 > {thresh_val}) OR (rTemp3 > {thresh_val}) THEN")
    lines.append(f"    {timer_var} := {timer_var} + 1.0;")
    lines.append("ELSE")
    lines.append(f"    IF {timer_var} > 0.0 THEN")
    lines.append(f"        {timer_var} := {timer_var} - 0.5; (* Dual-rate bumpless leak-down *)")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Fault Channel Isolation
    healthA = f"bResolverHealth_ChA" if is_angle else ("bLifterLoadCellHealth_ChA" if triad_num==2 else ("bUCG_TransmitterHealth_ChA" if triad_num==3 else ("bEMAT_TransducerHealth_ChA" if triad_num==4 else "bOilPressureTransmitter_ChA_OK")))
    healthB = f"bResolverHealth_ChB" if is_angle else ("bLifterLoadCellHealth_ChB" if triad_num==2 else ("bUCG_TransmitterHealth_ChB" if triad_num==3 else ("bEMAT_TransducerHealth_ChB" if triad_num==4 else "bOilPressureTransmitter_ChB_OK")))
    healthC = f"bResolverHealth_ChC" if is_angle else ("bLifterLoadCellHealth_ChC" if triad_num==2 else ("bUCG_TransmitterHealth_ChC" if triad_num==3 else ("bEMAT_TransducerHealth_ChC" if triad_num==4 else "bOilPressureTransmitter_ChC_OK")))

    lines.append(f"(* Step {triad_num}.3: Individual Channel Fault Isolation Logic *)")
    lines.append(f"{fA} := NOT {healthA} OR (({timer_var} >= {timer_ms}) AND (rTemp1 > {thresh_val}) AND (rTemp3 > {thresh_val}));")
    lines.append(f"{fB} := NOT {healthB} OR (({timer_var} >= {timer_ms}) AND (rTemp1 > {thresh_val}) AND (rTemp2 > {thresh_val}));")
    lines.append(f"{fC} := NOT {healthC} OR (({timer_var} >= {timer_ms}) AND (rTemp2 > {thresh_val}) AND (rTemp3 > {thresh_val}));")
    lines.append("")

    # Healthy Channel Count
    lines.append(f"(* Step {triad_num}.4: Healthy Channel Tally & Mode Assessment *)")
    lines.append(f"{h_count} := 0;")
    lines.append(f"IF NOT {fA} THEN")
    lines.append(f"    {h_count} := {h_count} + 1;")
    lines.append("END_IF;")
    lines.append(f"IF NOT {fB} THEN")
    lines.append(f"    {h_count} := {h_count} + 1;")
    lines.append("END_IF;")
    lines.append(f"IF NOT {fC} THEN")
    lines.append(f"    {h_count} := {h_count} + 1;")
    lines.append("END_IF;")
    lines.append("")

    # Voting & Bumpless Failover Execution
    lines.append(f"(* Step {triad_num}.5: Bumpless Failover Multi-Tier Voting Engine *)")
    lines.append(f"IF {h_count} = 3 THEN")
    lines.append("    (* All 3 Channels Healthy: Exact Middle-Value Selection (Median 2oo3) *)")
    lines.append(f"    {degraded_out} := FALSE;")
    lines.append(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} <= {chB}) AND ({chA} >= {chC})) THEN")
    lines.append(f"        {voted_out} := {chA};")
    lines.append(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} <= {chA}) AND ({chB} >= {chC})) THEN")
    lines.append(f"        {voted_out} := {chB};")
    lines.append("    ELSE")
    lines.append(f"        {voted_out} := {chC};")
    lines.append("    END_IF;")
    lines.append(f"ELSIF {h_count} = 2 THEN")
    lines.append(f"    (* Exactly 2 Channels Healthy: Degraded Dual-Channel Arithmetic Mean (1oo2 Failover) *)")
    lines.append(f"    {degraded_out} := TRUE;")
    lines.append(f"    IF NOT {fA} AND NOT {fB} THEN")
    if is_angle:
        lines.append(f"        IF ABS({chA} - {chB}) > 180.0 THEN")
        lines.append(f"            rTemp4 := ({chA} + {chB} + 360.0) * 0.5;")
        lines.append("            IF rTemp4 >= 360.0 THEN")
        lines.append("                rTemp4 := rTemp4 - 360.0;")
        lines.append("            END_IF;")
        lines.append(f"            {voted_out} := rTemp4;")
        lines.append("        ELSE")
        lines.append(f"            {voted_out} := ({chA} + {chB}) * 0.5;")
        lines.append("        END_IF;")
    else:
        lines.append(f"        {voted_out} := ({chA} + {chB}) * 0.5;")
    lines.append(f"    ELSIF NOT {fB} AND NOT {fC} THEN")
    if is_angle:
        lines.append(f"        IF ABS({chB} - {chC}) > 180.0 THEN")
        lines.append(f"            rTemp4 := ({chB} + {chC} + 360.0) * 0.5;")
        lines.append("            IF rTemp4 >= 360.0 THEN")
        lines.append("                rTemp4 := rTemp4 - 360.0;")
        lines.append("            END_IF;")
        lines.append(f"            {voted_out} := rTemp4;")
        lines.append("        ELSE")
        lines.append(f"            {voted_out} := ({chB} + {chC}) * 0.5;")
        lines.append("        END_IF;")
    else:
        lines.append(f"        {voted_out} := ({chB} + {chC}) * 0.5;")
    lines.append("    ELSE")
    if is_angle:
        lines.append(f"        IF ABS({chC} - {chA}) > 180.0 THEN")
        lines.append(f"            rTemp4 := ({chC} + {chA} + 360.0) * 0.5;")
        lines.append("            IF rTemp4 >= 360.0 THEN")
        lines.append("                rTemp4 := rTemp4 - 360.0;")
        lines.append("            END_IF;")
        lines.append(f"            {voted_out} := rTemp4;")
        lines.append("        ELSE")
        lines.append(f"            {voted_out} := ({chC} + {chA}) * 0.5;")
        lines.append("        END_IF;")
    else:
        lines.append(f"        {voted_out} := ({chC} + {chA}) * 0.5;")
    lines.append("    END_IF;")
    lines.append(f"ELSIF {h_count} = 1 THEN")
    lines.append(f"    (* Critical Degradation: Single Remaining Healthy Channel Fallback *)")
    lines.append(f"    {degraded_out} := TRUE;")
    lines.append(f"    IF NOT {fA} THEN")
    lines.append(f"        {voted_out} := {chA};")
    lines.append(f"    ELSIF NOT {fB} THEN")
    lines.append(f"        {voted_out} := {chB};")
    lines.append("    ELSE")
    lines.append(f"        {voted_out} := {chC};")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append(f"    (* Complete Sensor Loss: Hold Last Known Valid Value and Assert System Fault *)")
    lines.append(f"    {degraded_out} := TRUE;")
    lines.append("    bSystemFaulted := TRUE;")
    lines.append(f"    dwAlarmWord7.%X{triad_num-1} := TRUE; (* Triad complete failure alarm bit *)")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

def generate_phase1_tmr():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                       *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Triad 1: Turret Resolvers
    lines.append(generate_triad_block(1, "TurretAngle", "deg", "rTurretAngle", "0.50", "5.0", is_angle=True))
    
    # Triad 2: Lifter Table Load Cells
    lines.append(generate_triad_block(2, "LifterAxialForce_kN", "kN", "rLifterAxialForce", "0.25", "8.0", is_angle=False))

    # Triad 3: UCG CO2 Manifold Pressure
    lines.append(generate_triad_block(3, "UCG_CO2_Press_bar", "bar", "rUCG_CO2_ManifoldPress", "0.35", "10.0", is_angle=False))

    # Triad 4: EMAT Acoustic Resonance Transducers
    lines.append(generate_triad_block(4, "EMAT_ResonanceFreq_kHz", "kHz", "rEMAT_ResonanceFreq", "2.50", "6.0", is_angle=False))

    # Triad 5: Lubrication Oil Header Pressure
    lines.append(generate_triad_block(5, "OilHeaderPressure_bar", "bar", "rOilHeaderPressure", "0.40", "15.0", is_angle=False))

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_phase1_tmr()
    print(f"Phase 1 TMR character count: {len(text):,} chars | {len(text.splitlines()):,} lines")
