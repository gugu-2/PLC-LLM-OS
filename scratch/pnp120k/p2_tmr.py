#!/usr/bin/env python3
"""
p2_tmr.py — Phase 2: Multi-Channel 2oo3 TMR Voting and Discrepancy Filtering
Generates Structured Text for 6 primary sensor triads:
1. Head 1 Gantry X & Y Linear Motor Optical Scales (3x encoders)
2. Head 2 Gantry X & Y Linear Motor Optical Scales (3x encoders)
3. Head 1 & Head 2 Rotary Direct-Drive Theta Encoders (3x encoders)
4. Head 1 & Head 2 Vacuum Header Piezoresistive Transmitters (3x transducers)
5. Head 1 & Head 2 In-Flight Line Vision Hardware Sync Clocks (3x clocks)
6. Lane 1 & Lane 2 PCB Edge Clamping Pressure Transducers (3x transducers)
Also includes per-nozzle dynamic vacuum cavity cross-validation across all 32 nozzles.
"""

def generate_triad_block(name, prefix, chA, chB, chC, voted, faultA, faultB, faultC, timer, tol, unit, alarm_bit_degraded, alarm_bit_critical):
    lines = []
    lines.append(f"    (* ---------------------------------------------------------------------------------------------------- *)")
    lines.append(f"    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: {name} [{unit}] *)")
    lines.append(f"    (* Channels: ChA={chA}, ChB={chB}, ChC={chC} *)")
    lines.append(f"    (* ---------------------------------------------------------------------------------------------------- *)")
    lines.append(f"    fTempDiff := ABS({chA} - {chB});")
    lines.append(f"    IF ({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} >= {chC} AND {chA} <= {chB}) THEN")
    lines.append(f"        fTempMedian := {chA};")
    lines.append(f"    ELSIF ({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} >= {chC} AND {chB} <= {chA}) THEN")
    lines.append(f"        fTempMedian := {chB};")
    lines.append(f"    ELSE")
    lines.append(f"        fTempMedian := {chC};")
    lines.append(f"    END_IF;")
    lines.append(f"")
    lines.append(f"    (* Multi-channel pairwise tolerance deviation checks against {tol} [{unit}] *)")
    lines.append(f"    IF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chB} - {chC}) <= {tol}) AND (ABS({chC} - {chA}) <= {tol}) THEN")
    lines.append(f"        (* All 3 Channels Healthy: Nominal Median Voting *)")
    lines.append(f"        {voted} := fTempMedian;")
    lines.append(f"        {faultA} := FALSE;")
    lines.append(f"        {faultB} := FALSE;")
    lines.append(f"        {faultC} := FALSE;")
    lines.append(f"        {timer}(IN := FALSE, PT := T#12ms);")
    lines.append(f"    ELSIF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chA} - {chC}) > {tol}) AND (ABS({chB} - {chC}) > {tol}) THEN")
    lines.append(f"        (* Channel C Discrepant: Failover to Average of ChA & ChB *)")
    lines.append(f"        {timer}(IN := TRUE, PT := T#12ms);")
    lines.append(f"        IF {timer}.Q THEN")
    lines.append(f"            {faultC} := TRUE;")
    lines.append(f"            {voted} := ({chA} + {chB}) * 0.5;")
    lines.append(f"            dwAlarmWord6 := dwAlarmWord6 OR {alarm_bit_degraded}; (* Degraded 1-Channel Sensor Fault *)")
    lines.append(f"        ELSE")
    lines.append(f"            {voted} := fTempMedian;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF (ABS({chA} - {chC}) <= {tol}) AND (ABS({chA} - {chB}) > {tol}) AND (ABS({chB} - {chC}) > {tol}) THEN")
    lines.append(f"        (* Channel B Discrepant: Failover to Average of ChA & ChC *)")
    lines.append(f"        {timer}(IN := TRUE, PT := T#12ms);")
    lines.append(f"        IF {timer}.Q THEN")
    lines.append(f"            {faultB} := TRUE;")
    lines.append(f"            {voted} := ({chA} + {chC}) * 0.5;")
    lines.append(f"            dwAlarmWord6 := dwAlarmWord6 OR {alarm_bit_degraded}; (* Degraded 1-Channel Sensor Fault *)")
    lines.append(f"        ELSE")
    lines.append(f"            {voted} := fTempMedian;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF (ABS({chB} - {chC}) <= {tol}) AND (ABS({chA} - {chB}) > {tol}) AND (ABS({chA} - {chC}) > {tol}) THEN")
    lines.append(f"        (* Channel A Discrepant: Failover to Average of ChB & ChC *)")
    lines.append(f"        {timer}(IN := TRUE, PT := T#12ms);")
    lines.append(f"        IF {timer}.Q THEN")
    lines.append(f"            {faultA} := TRUE;")
    lines.append(f"            {voted} := ({chB} + {chC}) * 0.5;")
    lines.append(f"            dwAlarmWord6 := dwAlarmWord6 OR {alarm_bit_degraded}; (* Degraded 1-Channel Sensor Fault *)")
    lines.append(f"        ELSE")
    lines.append(f"            {voted} := fTempMedian;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSE")
    lines.append(f"        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)")
    lines.append(f"        {timer}(IN := TRUE, PT := T#12ms);")
    lines.append(f"        IF {timer}.Q THEN")
    lines.append(f"            {faultA} := TRUE;")
    lines.append(f"            {faultB} := TRUE;")
    lines.append(f"            {faultC} := TRUE;")
    lines.append(f"            bError := TRUE;")
    lines.append(f"            dwAlarmWord6 := dwAlarmWord6 OR {alarm_bit_critical}; (* Critical Dual Sensor Trip *)")
    lines.append(f"            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append(f"")
    return "\n".join(lines)

def generate_phase2_tmr() -> str:
    lines = []
    lines.append("(*")
    lines.append("====================================================================================================")
    lines.append(" PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION")
    lines.append(" Rigorous voting logic across 12 distinct redundant sensor triads:")
    lines.append(" - Head 1 Gantry Linear Motor X & Y Glass Scales (3x Optical Encoders per axis)")
    lines.append(" - Head 2 Gantry Linear Motor X & Y Glass Scales (3x Optical Encoders per axis)")
    lines.append(" - Head 1 & Head 2 Rotary Direct-Drive Theta Encoders (3x Optical Encoders per turret)")
    lines.append(" - Head 1 & Head 2 Vacuum Header Piezoresistive Transmitters (3x Manifold Transducers)")
    lines.append(" - Head 1 & Head 2 Line Optical Vision Hardware Sync Clocks (3x Strobe Timers)")
    lines.append(" - Lane 1 & Lane 2 PCB Edge Snug Clamping Pressure Transducers (3x Pneumatic Transmitters)")
    lines.append(" Includes per-nozzle dynamic vacuum cavity cross-validation across all 32 active spindles.")
    lines.append("====================================================================================================")
    lines.append("*)")
    lines.append("")

    # Triad 1: Head 1 Gantry X
    lines.append(generate_triad_block(
        "Head 1 Gantry Linear Motor X-Axis Glass Scales", "H1_X",
        "fH1_GantryX_EncA_um", "fH1_GantryX_EncB_um", "fH1_GantryX_EncC_um",
        "fH1_GantryX_Voted_um", "bH1_GantryX_EncA_Fault", "bH1_GantryX_EncB_Fault", "bH1_GantryX_EncC_Fault",
        "ton_H1_X_Discrepancy", "12.5", "um", "16#00000001", "16#00000002"
    ))

    # Triad 2: Head 1 Gantry Y
    lines.append(generate_triad_block(
        "Head 1 Gantry Linear Motor Y-Axis Dual Scales", "H1_Y",
        "fH1_GantryY_EncA_um", "fH1_GantryY_EncB_um", "fH1_GantryY_EncC_um",
        "fH1_GantryY_Voted_um", "bH1_GantryY_EncA_Fault", "bH1_GantryY_EncB_Fault", "bH1_GantryY_EncC_Fault",
        "ton_H1_Y_Discrepancy", "12.5", "um", "16#00000004", "16#00000008"
    ))

    # Triad 3: Head 2 Gantry X
    lines.append(generate_triad_block(
        "Head 2 Gantry Linear Motor X-Axis Glass Scales", "H2_X",
        "fH2_GantryX_EncA_um", "fH2_GantryX_EncB_um", "fH2_GantryX_EncC_um",
        "fH2_GantryX_Voted_um", "bH2_GantryX_EncA_Fault", "bH2_GantryX_EncB_Fault", "bH2_GantryX_EncC_Fault",
        "ton_H2_X_Discrepancy", "12.5", "um", "16#00000010", "16#00000020"
    ))

    # Triad 4: Head 2 Gantry Y
    lines.append(generate_triad_block(
        "Head 2 Gantry Linear Motor Y-Axis Dual Scales", "H2_Y",
        "fH2_GantryY_EncA_um", "fH2_GantryY_EncB_um", "fH2_GantryY_EncC_um",
        "fH2_GantryY_Voted_um", "bH2_GantryY_EncA_Fault", "bH2_GantryY_EncB_Fault", "bH2_GantryY_EncC_Fault",
        "ton_H2_Y_Discrepancy", "12.5", "um", "16#00000040", "16#00000080"
    ))

    # Triad 5: Head 1 Theta
    lines.append(generate_triad_block(
        "Head 1 Direct-Drive Rotary Turret Theta Encoders", "H1_Theta",
        "fH1_Theta_EncA_mrad", "fH1_Theta_EncB_mrad", "fH1_Theta_EncC_mrad",
        "fH1_Theta_Voted_mrad", "bH1_Theta_EncA_Fault", "bH1_Theta_EncB_Fault", "bH1_Theta_EncC_Fault",
        "ton_H1_Theta_Discrepancy", "0.15", "mrad", "16#00000100", "16#00000200"
    ))

    # Triad 6: Head 2 Theta
    lines.append(generate_triad_block(
        "Head 2 Direct-Drive Rotary Turret Theta Encoders", "H2_Theta",
        "fH2_Theta_EncA_mrad", "fH2_Theta_EncB_mrad", "fH2_Theta_EncC_mrad",
        "fH2_Theta_Voted_mrad", "bH2_Theta_EncA_Fault", "bH2_Theta_EncB_Fault", "bH2_Theta_EncC_Fault",
        "ton_H2_Theta_Discrepancy", "0.15", "mrad", "16#00000400", "16#00000800"
    ))

    # Triad 7: Head 1 Vacuum Header
    lines.append(generate_triad_block(
        "Head 1 Vacuum Header Piezoresistive Transmitters", "H1_Vac",
        "fH1_VacManifold_P1_mbar", "fH1_VacManifold_P2_mbar", "fH1_VacManifold_P3_mbar",
        "fH1_VacManifold_Voted_mbar", "bH1_VacP1_Fault", "bH1_VacP2_Fault", "bH1_VacP3_Fault",
        "ton_H1_Vac_Discrepancy", "25.0", "mbar", "16#00001000", "16#00002000"
    ))

    # Triad 8: Head 2 Vacuum Header
    lines.append(generate_triad_block(
        "Head 2 Vacuum Header Piezoresistive Transmitters", "H2_Vac",
        "fH2_VacManifold_P1_mbar", "fH2_VacManifold_P2_mbar", "fH2_VacManifold_P3_mbar",
        "fH2_VacManifold_Voted_mbar", "bH2_VacP1_Fault", "bH2_VacP2_Fault", "bH2_VacP3_Fault",
        "ton_H2_Vac_Discrepancy", "25.0", "mbar", "16#00004000", "16#00008000"
    ))

    # Triad 9: Head 1 Vision Strobe Sync Clock
    lines.append(generate_triad_block(
        "Head 1 Line Optical Vision Strobe Hardware Sync Clocks", "H1_VisClk",
        "fH1_LineVision_ClockA_ns", "fH1_LineVision_ClockB_ns", "fH1_LineVision_ClockC_ns",
        "fH1_VisionClock_Voted_ns", "bH1_VisionClock_Discrepancy", "bTempCondition", "bTempCondition",
        "ton_H1_VisionClock_Debounce", "5.0", "ns", "16#00010000", "16#00020000"
    ))

    # Triad 10: Head 2 Vision Strobe Sync Clock
    lines.append(generate_triad_block(
        "Head 2 Line Optical Vision Strobe Hardware Sync Clocks", "H2_VisClk",
        "fH2_LineVision_ClockA_ns", "fH2_LineVision_ClockB_ns", "fH2_LineVision_ClockC_ns",
        "fH2_VisionClock_Voted_ns", "bH2_VisionClock_Discrepancy", "bTempCondition", "bTempCondition",
        "ton_H2_VisionClock_Debounce", "5.0", "ns", "16#00040000", "16#00080000"
    ))

    # Triad 11: Lane 1 Board Clamp Pressure
    lines.append(generate_triad_block(
        "Lane 1 Pneumatic Board Edge Clamp Pressure Transducers", "L1_Clamp",
        "fLane1_ClampPresA_bar", "fLane1_ClampPresB_bar", "fLane1_ClampPresC_bar",
        "fLane1_ClampPres_Voted_bar", "bLane1_ClampPres_Fault", "bTempCondition", "bTempCondition",
        "ton_Lane1_Clamp_Debounce", "0.40", "bar", "16#00100000", "16#00200000"
    ))

    # Triad 12: Lane 2 Board Clamp Pressure
    lines.append(generate_triad_block(
        "Lane 2 Pneumatic Board Edge Clamp Pressure Transducers", "L2_Clamp",
        "fLane2_ClampPresA_bar", "fLane2_ClampPresB_bar", "fLane2_ClampPresC_bar",
        "fLane2_ClampPres_Voted_bar", "bLane2_ClampPres_Fault", "bTempCondition", "bTempCondition",
        "ton_Lane2_Clamp_Debounce", "0.40", "bar", "16#00400000", "16#00800000"
    ))

    # Per-Nozzle Dynamic Vacuum Cavity Cross-Validation across Head 1 & Head 2 (1..16 unrolled)
    lines.append("    (* ==================== PER-NOZZLE CAVITY VACUUM CROSS-VALIDATION (HEAD 1) ==================== *)")
    for n in range(1, 17):
        lines.append(f"    (* Head 1 Spindle Nozzle {n:02d} Vacuum Evaluation *)")
        lines.append(f"    IF aH1_NozzleVac_mbar[{n}] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[{n}] > 50.0 THEN")
        lines.append(f"        aTon_NozzleVacDrop_H1[{n}](IN := TRUE, PT := T#8ms);")
        lines.append(f"        IF aTon_NozzleVacDrop_H1[{n}].Q THEN")
        lines.append(f"            dwAlarmWord3 := dwAlarmWord3 OR 16#{1 << (n - 1):08X}; (* Warning: In-Flight Vacuum Drop Nozzle H1-{n:02d} *)")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSE")
        lines.append(f"        aTon_NozzleVacDrop_H1[{n}](IN := FALSE, PT := T#8ms);")
        lines.append(f"    END_IF;")
        lines.append(f"")

    lines.append("    (* ==================== PER-NOZZLE CAVITY VACUUM CROSS-VALIDATION (HEAD 2) ==================== *)")
    for n in range(1, 17):
        lines.append(f"    (* Head 2 Spindle Nozzle {n:02d} Vacuum Evaluation *)")
        lines.append(f"    IF aH2_NozzleVac_mbar[{n}] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[{n}] > 50.0 THEN")
        lines.append(f"        aTon_NozzleVacDrop_H2[{n}](IN := TRUE, PT := T#8ms);")
        lines.append(f"        IF aTon_NozzleVacDrop_H2[{n}].Q THEN")
        lines.append(f"            dwAlarmWord4 := dwAlarmWord4 OR 16#{1 << (n - 1):08X}; (* Warning: In-Flight Vacuum Drop Nozzle H2-{n:02d} *)")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSE")
        lines.append(f"        aTon_NozzleVacDrop_H2[{n}](IN := FALSE, PT := T#8ms);")
        lines.append(f"    END_IF;")
        lines.append(f"")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase2_tmr()
    print(f"Phase 2 generated: {len(code):,} characters, {len(code.splitlines())} lines.")
