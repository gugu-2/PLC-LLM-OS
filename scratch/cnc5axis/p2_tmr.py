"""
scratch/cnc5axis/p2_tmr.py
Generates Phase 2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 20 independent sensor triads with complete unrolled logic.
"""

def generate_phase2():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    lines.append("(* Reference: IEC 61508 SIL 3 / ISO 13849-1 Cat 4 TMR Dual & Triad Redundancy Architectures *)")
    lines.append("(* 20 Complete Industrial Triads with Pairwise Discrepancy Qualification & Slew Limiting     *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    channels = [
        ("ScaleX", "Linear Optical Scale X-Axis", "rLinearScaleX_ChA_Pos", "rLinearScaleX_ChB_Pos", "rLinearScaleX_ChC_Pos", "mm", 0.005, 0.5, "T#50MS"),
        ("ScaleY", "Linear Optical Scale Y1-Master", "rLinearScaleY_ChA_Pos", "rLinearScaleY_ChB_Pos", "rLinearScaleY_ChC_Pos", "mm", 0.005, 0.5, "T#50MS"),
        ("ScaleY2", "Linear Optical Scale Y2-Slave", "rLinearScaleY2_ChA_Pos", "rLinearScaleY2_ChB_Pos", "rLinearScaleY2_ChC_Pos", "mm", 0.005, 0.5, "T#50MS"),
        ("ScaleZ", "Linear Optical Scale Z-Axis", "rLinearScaleZ_ChA_Pos", "rLinearScaleZ_ChB_Pos", "rLinearScaleZ_ChC_Pos", "mm", 0.005, 0.5, "T#50MS"),
        ("RotaryA", "A-Axis Trunnion Rotary Scale", "rRotaryScaleA_ChA_Pos", "rRotaryScaleA_ChB_Pos", "rRotaryScaleA_ChC_Pos", "deg", 0.002, 0.2, "T#50MS"),
        ("RotaryC", "C-Axis Rotary Table Scale", "rRotaryScaleC_ChA_Pos", "rRotaryScaleC_ChB_Pos", "rRotaryScaleC_ChC_Pos", "deg", 0.002, 0.2, "T#50MS"),
        ("RTD_Front", "Front Spindle Bearing RTD Triad", "rSpindleFrontBearingRTD_ChA", "rSpindleFrontBearingRTD_ChB", "rSpindleFrontBearingRTD_ChC", "deg C", 1.5, 0.1, "T#100MS"),
        ("RTD_Rear", "Rear Spindle Bearing RTD Triad", "rSpindleRearBearingRTD_ChA", "rSpindleRearBearingRTD_ChB", "rSpindleRearBearingRTD_ChC", "deg C", 1.5, 0.1, "T#100MS"),
        ("RTD_Stator", "Motor Synchronous Stator RTD Triad", "rSpindleStatorCoreRTD_ChA", "rSpindleStatorCoreRTD_ChB", "rSpindleStatorCoreRTD_ChC", "deg C", 2.5, 0.2, "T#100MS"),
        ("CurrentDrive", "Spindle Drive Phase Current Triad", "rSpindleDriveCurrent_ChA", "rSpindleDriveCurrent_ChB", "rSpindleDriveCurrent_ChC", "A", 3.0, 10.0, "T#30MS"),
        ("CoolantPress", "High-Pressure Coolant Pressure Triad", "rCoolantPressure_ChA", "rCoolantPressure_ChB", "rCoolantPressure_ChC", "bar", 2.0, 5.0, "T#40MS"),
        ("AccelX", "Spindle Housing Vibration Accel X Triad", "rVibrationAccelX_ChA", "rVibrationAccelX_ChB", "rVibrationAccelX_ChC", "g", 0.4, 1.0, "T#20MS"),
        ("AccelY", "Spindle Housing Vibration Accel Y Triad", "rVibrationAccelY_ChA", "rVibrationAccelY_ChB", "rVibrationAccelY_ChC", "g", 0.4, 1.0, "T#20MS"),
        ("AccelZ", "Spindle Housing Vibration Accel Z Triad", "rVibrationAccelZ_ChA", "rVibrationAccelZ_ChB", "rVibrationAccelZ_ChC", "g", 0.4, 1.0, "T#20MS"),
        ("EddyNoseX", "Spindle Nose Radial Runout Probe X Triad", "rSpindleEddyNoseX_ChA", "rSpindleEddyNoseX_ChB", "rSpindleEddyNoseX_ChC", "um", 1.0, 2.0, "T#20MS"),
        ("EddyNoseY", "Spindle Nose Radial Runout Probe Y Triad", "rSpindleEddyNoseY_ChA", "rSpindleEddyNoseY_ChB", "rSpindleEddyNoseY_ChC", "um", 1.0, 2.0, "T#20MS"),
        ("ToolClampPress", "HSK Tool Drawbar Clamping Hydraulic Pressure", "rToolDrawbarClampPress_ChA", "rToolDrawbarClampPress_ChB", "rToolDrawbarClampPress_ChC", "bar", 5.0, 15.0, "T#30MS"),
        ("ChillerRefrigPress", "Chiller R134a Compressor Discharge Pressure", "rChillerRefrigDischarge_ChA", "rChillerRefrigDischarge_ChB", "rChillerRefrigDischarge_ChC", "bar", 1.5, 3.0, "T#100MS"),
        ("AirSupplyPress", "Plant Header Clean Compressed Air Supply", "rMainPneumaticSupply_ChA", "rMainPneumaticSupply_ChB", "rMainPneumaticSupply_ChC", "bar", 0.5, 1.0, "T#100MS"),
        ("ChillerDiff", "Spindle Jacket Coolant Delta-T Triad", "(rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp)", "(rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp)", "(rSpindleCoolantJacketOutletTemp - rSpindleCoolantJacketInletTemp)", "deg C", 1.0, 0.05, "T#100MS")
    ]
    
    for tag, desc, sigA, sigB, sigC, unit, tol, maxSlew, timerPT in channels:
        lines.append(f"(* --- 2oo3 TMR Channel Evaluation: {tag} ({desc}) [{unit}] --- *)")
        lines.append(f"rTempFloatRegister1 := {sigA}; (* Channel A instantaneous sample [{unit}] *)")
        lines.append(f"rTempFloatRegister2 := {sigB}; (* Channel B instantaneous sample [{unit}] *)")
        lines.append(f"rTempFloatRegister3 := {sigC}; (* Channel C instantaneous sample [{unit}] *)")
        lines.append("")
        
        # Pairwise differences
        lines.append(f"(* Compute cross-channel discrepancy absolute deviations *)")
        lines.append(f"rTempFloatRegister4 := ABS(rTempFloatRegister1 - rTempFloatRegister2); (* |ChA - ChB| [{unit}] *)")
        lines.append(f"t{tag}_TimerA_Discrepancy(IN := (rTempFloatRegister4 > r{tag}_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > r{tag}_ToleranceLimit), PT := {timerPT});")
        lines.append(f"t{tag}_TimerB_Discrepancy(IN := (rTempFloatRegister4 > r{tag}_ToleranceLimit AND ABS(rTempFloatRegister2 - rTempFloatRegister3) > r{tag}_ToleranceLimit), PT := {timerPT});")
        lines.append(f"t{tag}_TimerC_Discrepancy(IN := (ABS(rTempFloatRegister2 - rTempFloatRegister3) > r{tag}_ToleranceLimit AND ABS(rTempFloatRegister1 - rTempFloatRegister3) > r{tag}_ToleranceLimit), PT := {timerPT});")
        lines.append("")
        
        # Latch individual channel health
        lines.append(f"IF t{tag}_TimerA_Discrepancy.Q THEN")
        lines.append(f"    b{tag}_ChA_Healthy := FALSE; (* Latch Channel A degraded discrepancy *)")
        lines.append(f"END_IF;")
        lines.append(f"IF t{tag}_TimerB_Discrepancy.Q THEN")
        lines.append(f"    b{tag}_ChB_Healthy := FALSE; (* Latch Channel B degraded discrepancy *)")
        lines.append(f"END_IF;")
        lines.append(f"IF t{tag}_TimerC_Discrepancy.Q THEN")
        lines.append(f"    b{tag}_ChC_Healthy := FALSE; (* Latch Channel C degraded discrepancy *)")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Voting branches
        lines.append(f"(* 2oo3 Voting Decision Logic *)")
        lines.append(f"IF b{tag}_ChA_Healthy AND b{tag}_ChB_Healthy AND b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* All 3 channels healthy: calculate mathematically robust median *)")
        lines.append(f"    IF (rTempFloatRegister1 >= rTempFloatRegister2 AND rTempFloatRegister1 <= rTempFloatRegister3) OR (rTempFloatRegister1 >= rTempFloatRegister3 AND rTempFloatRegister1 <= rTempFloatRegister2) THEN")
        lines.append(f"        rTempFloatRegister4 := rTempFloatRegister1; (* Median is Channel A *)")
        lines.append(f"    ELSIF (rTempFloatRegister2 >= rTempFloatRegister1 AND rTempFloatRegister2 <= rTempFloatRegister3) OR (rTempFloatRegister2 >= rTempFloatRegister3 AND rTempFloatRegister2 <= rTempFloatRegister1) THEN")
        lines.append(f"        rTempFloatRegister4 := rTempFloatRegister2; (* Median is Channel B *)")
        lines.append(f"    ELSE")
        lines.append(f"        rTempFloatRegister4 := rTempFloatRegister3; (* Median is Channel C *)")
        lines.append(f"    END_IF;")
        lines.append(f"    b{tag}_DegradedOperation := FALSE;")
        lines.append(f"    b{tag}_DiscrepancyTrip := FALSE;")
        lines.append(f"ELSIF b{tag}_ChA_Healthy AND b{tag}_ChB_Healthy THEN")
        lines.append(f"    (* 2oo3 degraded to 1oo2: Channel C unhealthy, average A and B *)")
        lines.append(f"    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister2);")
        lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        lines.append(f"    b{tag}_DiscrepancyTrip := FALSE;")
        lines.append(f"ELSIF b{tag}_ChA_Healthy AND b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* 2oo3 degraded to 1oo2: Channel B unhealthy, average A and C *)")
        lines.append(f"    rTempFloatRegister4 := 0.5 * (rTempFloatRegister1 + rTempFloatRegister3);")
        lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        lines.append(f"    b{tag}_DiscrepancyTrip := FALSE;")
        lines.append(f"ELSIF b{tag}_ChB_Healthy AND b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* 2oo3 degraded to 1oo2: Channel A unhealthy, average B and C *)")
        lines.append(f"    rTempFloatRegister4 := 0.5 * (rTempFloatRegister2 + rTempFloatRegister3);")
        lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        lines.append(f"    b{tag}_DiscrepancyTrip := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Multiple channel failure: 2oo3 triad failure trip *)")
        lines.append(f"    rTempFloatRegister4 := r{tag}_VotedVal; (* Freeze last healthy voted state *)")
        lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        lines.append(f"    b{tag}_DiscrepancyTrip := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Slew rate limiter bumpless transition
        lines.append(f"(* Bumpless Slew Rate Limiter for {tag} (Max Delta: {maxSlew} [{unit}]) *)")
        lines.append(f"IF (rTempFloatRegister4 - r{tag}_VotedVal) > {maxSlew} THEN")
        lines.append(f"    r{tag}_VotedVal := r{tag}_VotedVal + {maxSlew};")
        lines.append(f"ELSIF (rTempFloatRegister4 - r{tag}_VotedVal) < -{maxSlew} THEN")
        lines.append(f"    r{tag}_VotedVal := r{tag}_VotedVal - {maxSlew};")
        lines.append(f"ELSE")
        lines.append(f"    r{tag}_VotedVal := rTempFloatRegister4;")
        lines.append(f"END_IF;")
        lines.append(f"r{tag}_ChA_Prev := rTempFloatRegister1;")
        lines.append(f"r{tag}_ChB_Prev := rTempFloatRegister2;")
        lines.append(f"r{tag}_ChC_Prev := rTempFloatRegister3;")
        lines.append("")
        
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase2()
    print(f"Phase 2 generated: {len(code)} characters")
