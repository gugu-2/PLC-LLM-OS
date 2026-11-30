"""
scratch/cnc_5axis_thermal_spindle/gen_p1_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting across 22 triads
with pairwise discrepancy debounce timers, latched channel health,
bumpless degradation, and rate limiting.
Target size: ~45,000 - 55,000 characters.
"""

def generate_p1():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    lines.append("(* Reference: 22 Sensor Triads (Linear/Rotary Scales, 16-Zone RTD, Cutting Force, Accel, TSC) *)")
    lines.append("(* Triple Modular Redundancy (TMR) ensures high-integrity avionics-grade fail-operational state *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    triads = [
        ("ScaleX", "rLinearScaleX_ChA_Pos", "rLinearScaleX_ChB_Pos", "rLinearScaleX_ChC_Pos", "X-Axis Linear Direct Optical Scale [mm]", 0.050),
        ("ScaleY1", "rLinearScaleY1_ChA_Pos", "rLinearScaleY1_ChB_Pos", "rLinearScaleY1_ChC_Pos", "Y1-Axis Master Gantry Optical Scale [mm]", 0.050),
        ("ScaleY2", "rLinearScaleY2_ChA_Pos", "rLinearScaleY2_ChB_Pos", "rLinearScaleY2_ChC_Pos", "Y2-Axis Slave Gantry Optical Scale [mm]", 0.050),
        ("ScaleZ", "rLinearScaleZ_ChA_Pos", "rLinearScaleZ_ChB_Pos", "rLinearScaleZ_ChC_Pos", "Z-Axis Vertical Ram Optical Scale [mm]", 0.050),
        ("ScaleA", "rRotaryScaleA_ChA_Pos", "rRotaryScaleA_ChB_Pos", "rRotaryScaleA_ChC_Pos", "A-Axis Tilting Trunnion Rotary Scale [deg]", 0.020),
        ("ScaleC", "rRotaryScaleC_ChA_Pos", "rRotaryScaleC_ChB_Pos", "rRotaryScaleC_ChC_Pos", "C-Axis Rotary Table Optical Scale [deg]", 0.020),
        ("RTD_FrontBrgUpper", "rRTD_FrontBrgUpper_ChA", "rRTD_FrontBrgUpper_ChB", "rRTD_FrontBrgUpper_ChC", "Front Hybrid Bearing Upper RTD [deg C]", 2.5),
        ("RTD_FrontBrgLower", "rRTD_FrontBrgLower_ChA", "rRTD_FrontBrgLower_ChB", "rRTD_FrontBrgLower_ChC", "Front Hybrid Bearing Lower RTD [deg C]", 2.5),
        ("RTD_RearBrg", "rRTD_RearBrg_ChA", "rRTD_RearBrg_ChB", "rRTD_RearBrg_ChC", "Rear Cylindrical Bearing RTD [deg C]", 2.5),
        ("RTD_StatorFront", "rRTD_StatorCoreFront_ChA", "rRTD_StatorCoreFront_ChB", "rRTD_StatorCoreFront_ChC", "Stator Core Front Winding RTD [deg C]", 4.0),
        ("RTD_StatorMid", "rRTD_StatorCoreMid_ChA", "rRTD_StatorCoreMid_ChB", "rRTD_StatorCoreMid_ChC", "Stator Core Mid Iron RTD [deg C]", 4.0),
        ("RTD_StatorRear", "rRTD_StatorCoreRear_ChA", "rRTD_StatorCoreRear_ChB", "rRTD_StatorCoreRear_ChC", "Stator Core Rear Winding RTD [deg C]", 4.0),
        ("RTD_CoolingSleeve", "rRTD_RotorCoolingSleeve_ChA", "rRTD_RotorCoolingSleeve_ChB", "rRTD_RotorCoolingSleeve_ChC", "Rotor Cooling Return Sleeve RTD [deg C]", 2.0),
        ("RTD_ColumnBase", "rRTD_ColumnBaseRef_ChA", "rRTD_ColumnBaseRef_ChB", "rRTD_ColumnBaseRef_ChC", "Machine Base Column Reference RTD [deg C]", 1.5),
        ("Force_Fx", "rCuttingForceFx_ChA", "rCuttingForceFx_ChB", "rCuttingForceFx_ChC", "Triaxial Cutting Force Fx [N]", 100.0),
        ("Force_Fy", "rCuttingForceFy_ChA", "rCuttingForceFy_ChB", "rCuttingForceFy_ChC", "Triaxial Cutting Force Fy [N]", 100.0),
        ("Force_Fz", "rCuttingForceFz_ChA", "rCuttingForceFz_ChB", "rCuttingForceFz_ChC", "Triaxial Cutting Force Fz [N]", 100.0),
        ("Vib_Ax", "rSpindleAccelAx_ChA", "rSpindleAccelAx_ChB", "rSpindleAccelAx_ChC", "Spindle Vibration Accel Ax [g]", 0.50),
        ("Vib_Ay", "rSpindleAccelAy_ChA", "rSpindleAccelAy_ChB", "rSpindleAccelAy_ChC", "Spindle Vibration Accel Ay [g]", 0.50),
        ("Vib_Az", "rSpindleAccelAz_ChA", "rSpindleAccelAz_ChB", "rSpindleAccelAz_ChC", "Spindle Vibration Accel Az [g]", 0.50),
        ("TSC_Pressure", "rTSCDeliveryPressure_ChA", "rTSCDeliveryPressure_ChB", "rTSCDeliveryPressure_ChC", "70-bar TSC Line Pressure [bar]", 5.0),
        ("TSC_Temp", "rTSCCoolantTemp_ChA", "rTSCCoolantTemp_ChB", "rTSCCoolantTemp_ChC", "TSC Coolant Delivery Temp [deg C]", 2.0)
    ]

    for tag, chA, chB, chC, desc, max_rate in triads:
        lines.append(f"(* --- 2oo3 TMR Voting Block: {tag} ({desc}) --- *)")
        lines.append(f"bDiscrepancyAB_{tag} := (ABS({chA} - {chB}) > cTolDiscrepancy_{tag});")
        lines.append(f"bDiscrepancyBC_{tag} := (ABS({chB} - {chC}) > cTolDiscrepancy_{tag});")
        lines.append(f"bDiscrepancyCA_{tag} := (ABS({chC} - {chA}) > cTolDiscrepancy_{tag});")
        lines.append("")

        # Discrepancy Debounce Timers
        lines.append(f"(* Discrepancy qualification timer channel A *)")
        lines.append(f"IF bDiscrepancyAB_{tag} AND bDiscrepancyCA_{tag} THEN")
        lines.append(f"    rTimerDiscrepancyA_{tag} := rTimerDiscrepancyA_{tag} + rSampleTimeCycle_Ts;")
        lines.append(f"    IF rTimerDiscrepancyA_{tag} >= 0.100 THEN")
        lines.append(f"        bFaultChannelA_{tag} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    rTimerDiscrepancyA_{tag} := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Discrepancy qualification timer channel B *)")
        lines.append(f"IF bDiscrepancyAB_{tag} AND bDiscrepancyBC_{tag} THEN")
        lines.append(f"    rTimerDiscrepancyB_{tag} := rTimerDiscrepancyB_{tag} + rSampleTimeCycle_Ts;")
        lines.append(f"    IF rTimerDiscrepancyB_{tag} >= 0.100 THEN")
        lines.append(f"        bFaultChannelB_{tag} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    rTimerDiscrepancyB_{tag} := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Discrepancy qualification timer channel C *)")
        lines.append(f"IF bDiscrepancyBC_{tag} AND bDiscrepancyCA_{tag} THEN")
        lines.append(f"    rTimerDiscrepancyC_{tag} := rTimerDiscrepancyC_{tag} + rSampleTimeCycle_Ts;")
        lines.append(f"    IF rTimerDiscrepancyC_{tag} >= 0.100 THEN")
        lines.append(f"        bFaultChannelC_{tag} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    rTimerDiscrepancyC_{tag} := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        # Health status and Voting logic
        lines.append(f"(* 2oo3 Voting & Bumpless Degradation for {tag} *)")
        lines.append(f"IF (NOT bFaultChannelA_{tag}) AND (NOT bFaultChannelB_{tag}) AND (NOT bFaultChannelC_{tag}) THEN")
        lines.append(f"    nHealthStatus_{tag} := 3; (* Triple Healthy *)")
        lines.append(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} >= {chC}) AND ({chA} <= {chB})) THEN")
        lines.append(f"        rVoted_{tag} := {chA};")
        lines.append(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} >= {chC}) AND ({chB} <= {chA})) THEN")
        lines.append(f"        rVoted_{tag} := {chB};")
        lines.append(f"    ELSE")
        lines.append(f"        rVoted_{tag} := {chC};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bFaultChannelA_{tag} AND (NOT bFaultChannelB_{tag}) AND (NOT bFaultChannelC_{tag}) THEN")
        lines.append(f"    nHealthStatus_{tag} := 2; (* Channel A Faulted, Degraded to B-C Average *)")
        lines.append(f"    rVoted_{tag} := 0.5 * ({chB} + {chC});")
        lines.append(f"ELSIF bFaultChannelB_{tag} AND (NOT bFaultChannelA_{tag}) AND (NOT bFaultChannelC_{tag}) THEN")
        lines.append(f"    nHealthStatus_{tag} := 2; (* Channel B Faulted, Degraded to A-C Average *)")
        lines.append(f"    rVoted_{tag} := 0.5 * ({chA} + {chC});")
        lines.append(f"ELSIF bFaultChannelC_{tag} AND (NOT bFaultChannelA_{tag}) AND (NOT bFaultChannelB_{tag}) THEN")
        lines.append(f"    nHealthStatus_{tag} := 2; (* Channel C Faulted, Degraded to A-B Average *)")
        lines.append(f"    rVoted_{tag} := 0.5 * ({chA} + {chB});")
        lines.append(f"ELSIF (NOT bFaultChannelA_{tag}) AND bFaultChannelB_{tag} AND bFaultChannelC_{tag} THEN")
        lines.append(f"    nHealthStatus_{tag} := 1; (* Channels B and C Faulted, Single Channel A Fallback *)")
        lines.append(f"    rVoted_{tag} := {chA};")
        lines.append(f"ELSIF (NOT bFaultChannelB_{tag}) AND bFaultChannelA_{tag} AND bFaultChannelC_{tag} THEN")
        lines.append(f"    nHealthStatus_{tag} := 1; (* Channels A and C Faulted, Single Channel B Fallback *)")
        lines.append(f"    rVoted_{tag} := {chB};")
        lines.append(f"ELSIF (NOT bFaultChannelC_{tag}) AND bFaultChannelA_{tag} AND bFaultChannelB_{tag} THEN")
        lines.append(f"    nHealthStatus_{tag} := 1; (* Channels A and B Faulted, Single Channel C Fallback *)")
        lines.append(f"    rVoted_{tag} := {chC};")
        lines.append(f"ELSE")
        lines.append(f"    nHealthStatus_{tag} := 0; (* All Channels Faulted, Hold Last Valid Output *)")
        lines.append(f"    rVoted_{tag} := rPrevVoted_{tag};")
        lines.append(f"END_IF;")
        lines.append("")

        # Slew rate limiter to ensure bumpless output
        lines.append(f"(* Bumpless Slew Rate Limiter for {tag} *)")
        lines.append(f"IF bFirstScanExecuted THEN")
        lines.append(f"    IF (rVoted_{tag} - rPrevVoted_{tag}) > {max_rate} THEN")
        lines.append(f"        rVoted_{tag} := rPrevVoted_{tag} + {max_rate};")
        lines.append(f"    ELSIF (rPrevVoted_{tag} - rVoted_{tag}) > {max_rate} THEN")
        lines.append(f"        rVoted_{tag} := rPrevVoted_{tag} - {max_rate};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"rPrevVoted_{tag} := rVoted_{tag};")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p1()
    print(f"P1 character count: {len(s):,}")
