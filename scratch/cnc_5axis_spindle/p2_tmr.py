"""
scratch/cnc_5axis_spindle/p2_tmr.py
Generates Phase 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION.
Covers 20 complete industrial sensor triads with fully unrolled logic.
"""

def generate_phase2():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    lines.append("(* Standard: IEC 61508 SIL 3 / ISO 13849-1 Cat 4 Fault-Tolerant Redundancy Architecture      *)")
    lines.append("(* 20 Industrial Sensor Triads with Discrepancy Debouncing, Bumpless Transfer & Slew Limiting *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    triads = [
        ("ScaleX", "Linear Optical Scale X-Axis", "rLinearScaleX_ChA_Pos", "rLinearScaleX_ChB_Pos", "rLinearScaleX_ChC_Pos", "mm", "T#50MS"),
        ("ScaleY", "Linear Optical Scale Y1-Master", "rLinearScaleY_ChA_Pos", "rLinearScaleY_ChB_Pos", "rLinearScaleY_ChC_Pos", "mm", "T#50MS"),
        ("ScaleY2", "Linear Optical Scale Y2-Slave", "rLinearScaleY2_ChA_Pos", "rLinearScaleY2_ChB_Pos", "rLinearScaleY2_ChC_Pos", "mm", "T#50MS"),
        ("ScaleZ", "Linear Optical Scale Z-Axis", "rLinearScaleZ_ChA_Pos", "rLinearScaleZ_ChB_Pos", "rLinearScaleZ_ChC_Pos", "mm", "T#50MS"),
        ("RotaryA", "A-Axis Trunnion Rotary Scale", "rRotaryScaleA_ChA_Pos", "rRotaryScaleA_ChB_Pos", "rRotaryScaleA_ChC_Pos", "deg", "T#50MS"),
        ("RotaryC", "C-Axis Rotary Table Scale", "rRotaryScaleC_ChA_Pos", "rRotaryScaleC_ChB_Pos", "rRotaryScaleC_ChC_Pos", "deg", "T#50MS"),
        ("RTD_Front", "Front Spindle Bearing RTD Triad", "rSpindleFrontBearingRTD_ChA", "rSpindleFrontBearingRTD_ChB", "rSpindleFrontBearingRTD_ChC", "deg C", "T#100MS"),
        ("RTD_Rear", "Rear Spindle Bearing RTD Triad", "rSpindleRearBearingRTD_ChA", "rSpindleRearBearingRTD_ChB", "rSpindleRearBearingRTD_ChC", "deg C", "T#100MS"),
        ("RTD_Stator", "Motor Synchronous Stator RTD Triad", "rSpindleStatorCoreRTD_ChA", "rSpindleStatorCoreRTD_ChB", "rSpindleStatorCoreRTD_ChC", "deg C", "T#100MS"),
        ("RTD_Nose", "Spindle Structural Nose Flange RTD Triad", "rSpindleHousingNoseRTD_ChA", "rSpindleHousingNoseRTD_ChB", "rSpindleHousingNoseRTD_ChC", "deg C", "T#100MS"),
        ("FBG_Rotor", "Spindle Shaft Internal FBG Triad", "rSpindleRotorCoreFBG_ChA", "rSpindleRotorCoreFBG_ChB", "rSpindleRotorCoreFBG_ChC", "deg C", "T#100MS"),
        ("FBG_Tool", "HSK Toolholder Clamping FBG Triad", "rSpindleToolHolderFBG_ChA", "rSpindleToolHolderFBG_ChB", "rSpindleToolHolderFBG_ChC", "deg C", "T#100MS"),
        ("RTD_Ambient", "Work Zone Ambient Reference Air RTD Triad", "rAmbientReferenceRTD_ChA", "rAmbientReferenceRTD_ChB", "rAmbientReferenceRTD_ChC", "deg C", "T#200MS"),
        ("RTD_Bed", "Machine Bed Polymer-Concrete RTD Triad", "rMachineBedColumnRTD_ChA", "rMachineBedColumnRTD_ChB", "rMachineBedColumnRTD_ChC", "deg C", "T#200MS"),
        ("AccelX", "Spindle Housing Vibration Accel X Triad", "rVibrationAccelX_ChA", "rVibrationAccelX_ChB", "rVibrationAccelX_ChC", "g", "T#20MS"),
        ("AccelY", "Spindle Housing Vibration Accel Y Triad", "rVibrationAccelY_ChA", "rVibrationAccelY_ChB", "rVibrationAccelY_ChC", "g", "T#20MS"),
        ("AccelZ", "Spindle Housing Vibration Accel Z Triad", "rVibrationAccelZ_ChA", "rVibrationAccelZ_ChB", "rVibrationAccelZ_ChC", "g", "T#20MS"),
        ("CartridgeZ", "Spindle Bearing Cartridge Vibration Z Triad", "rSpindleCartridgeVibZ_ChA", "rSpindleCartridgeVibZ_ChB", "rSpindleCartridgeVibZ_ChC", "g", "T#20MS"),
        ("EddyNoseX", "Spindle Nose Radial Runout Probe X Triad", "rSpindleEddyNoseX_ChA", "rSpindleEddyNoseX_ChB", "rSpindleEddyNoseX_ChC", "um", "T#20MS"),
        ("EddyNoseY", "Spindle Nose Radial Runout Probe Y Triad", "rSpindleEddyNoseY_ChA", "rSpindleEddyNoseY_ChB", "rSpindleEddyNoseY_ChC", "um", "T#20MS"),
    ]

    for tag, desc, sigA, sigB, sigC, unit, timerPT in triads:
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* 2oo3 TMR EVALUATION: {tag} ({desc}) [{unit}] *)")
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"rTempFloatRegister01 := {sigA}; (* Instantaneous sample Channel A [{unit}] *)")
        lines.append(f"rTempFloatRegister02 := {sigB}; (* Instantaneous sample Channel B [{unit}] *)")
        lines.append(f"rTempFloatRegister03 := {sigC}; (* Instantaneous sample Channel C [{unit}] *)")
        lines.append("")
        
        # Calculate pairwise deviations
        lines.append(f"(* Pairwise channel cross-difference calculations *)")
        lines.append(f"rTempFloatRegister04 := ABS(rTempFloatRegister01 - rTempFloatRegister02); (* |ChA - ChB| [{unit}] *)")
        lines.append(f"rTempFloatRegister05 := ABS(rTempFloatRegister02 - rTempFloatRegister03); (* |ChB - ChC| [{unit}] *)")
        lines.append(f"rTempFloatRegister06 := ABS(rTempFloatRegister01 - rTempFloatRegister03); (* |ChA - ChC| [{unit}] *)")
        lines.append("")

        # Discrepancy qualification debounce timers
        lines.append(f"(* Discrepancy qualification debounce timers *)")
        lines.append(f"t{tag}_TimerA_Discrepancy(IN := (rTempFloatRegister04 > r{tag}_ToleranceLimit AND rTempFloatRegister06 > r{tag}_ToleranceLimit), PT := {timerPT});")
        lines.append(f"t{tag}_TimerB_Discrepancy(IN := (rTempFloatRegister04 > r{tag}_ToleranceLimit AND rTempFloatRegister05 > r{tag}_ToleranceLimit), PT := {timerPT});")
        lines.append(f"t{tag}_TimerC_Discrepancy(IN := (rTempFloatRegister05 > r{tag}_ToleranceLimit AND rTempFloatRegister06 > r{tag}_ToleranceLimit), PT := {timerPT});")
        lines.append("")

        # Latch individual channel degradation
        lines.append(f"(* Latch channel discrepancy faults *)")
        lines.append(f"IF t{tag}_TimerA_Discrepancy.Q THEN")
        lines.append(f"    b{tag}_ChA_Healthy := FALSE; (* Latch Channel A degraded *)")
        lines.append(f"END_IF;")
        lines.append(f"IF t{tag}_TimerB_Discrepancy.Q THEN")
        lines.append(f"    b{tag}_ChB_Healthy := FALSE; (* Latch Channel B degraded *)")
        lines.append(f"END_IF;")
        lines.append(f"IF t{tag}_TimerC_Discrepancy.Q THEN")
        lines.append(f"    b{tag}_ChC_Healthy := FALSE; (* Latch Channel C degraded *)")
        lines.append(f"END_IF;")
        lines.append("")

        # Voting decision logic
        lines.append(f"(* Voting and degraded fallback selection *)")
        lines.append(f"IF b{tag}_ChA_Healthy AND b{tag}_ChB_Healthy AND b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* All 3 channels qualified: calculate exact mathematical median *)")
        lines.append(f"    IF (rTempFloatRegister01 >= rTempFloatRegister02 AND rTempFloatRegister01 <= rTempFloatRegister03) OR (rTempFloatRegister01 >= rTempFloatRegister03 AND rTempFloatRegister01 <= rTempFloatRegister02) THEN")
        lines.append(f"        rTempFloatRegister07 := rTempFloatRegister01; (* ChA is median *)")
        lines.append(f"    ELSIF (rTempFloatRegister02 >= rTempFloatRegister01 AND rTempFloatRegister02 <= rTempFloatRegister03) OR (rTempFloatRegister02 >= rTempFloatRegister03 AND rTempFloatRegister02 <= rTempFloatRegister01) THEN")
        lines.append(f"        rTempFloatRegister07 := rTempFloatRegister02; (* ChB is median *)")
        lines.append(f"    ELSE")
        lines.append(f"        rTempFloatRegister07 := rTempFloatRegister03; (* ChC is median *)")
        lines.append(f"    END_IF;")
        lines.append(f"    b{tag}_Degraded_1oo2 := FALSE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSIF b{tag}_ChA_Healthy AND b{tag}_ChB_Healthy THEN")
        lines.append(f"    (* ChC degraded: calculate 1oo2 arithmetic average of ChA and ChB *)")
        lines.append(f"    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister02) * 0.5;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSIF b{tag}_ChA_Healthy AND b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* ChB degraded: calculate 1oo2 arithmetic average of ChA and ChC *)")
        lines.append(f"    rTempFloatRegister07 := (rTempFloatRegister01 + rTempFloatRegister03) * 0.5;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSIF b{tag}_ChB_Healthy AND b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* ChA degraded: calculate 1oo2 arithmetic average of ChB and ChC *)")
        lines.append(f"    rTempFloatRegister07 := (rTempFloatRegister02 + rTempFloatRegister03) * 0.5;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSIF b{tag}_ChA_Healthy THEN")
        lines.append(f"    (* 2 channels degraded: single channel fallback ChA *)")
        lines.append(f"    rTempFloatRegister07 := rTempFloatRegister01;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSIF b{tag}_ChB_Healthy THEN")
        lines.append(f"    (* 2 channels degraded: single channel fallback ChB *)")
        lines.append(f"    rTempFloatRegister07 := rTempFloatRegister02;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSIF b{tag}_ChC_Healthy THEN")
        lines.append(f"    (* 2 channels degraded: single channel fallback ChC *)")
        lines.append(f"    rTempFloatRegister07 := rTempFloatRegister03;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Common cause failure: 0oo3 all channels failed - hold previous value & raise trip *)")
        lines.append(f"    rTempFloatRegister07 := r{tag}_PrevFilteredValue;")
        lines.append(f"    b{tag}_Degraded_1oo2 := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        # Bumpless slew rate limiting filter
        lines.append(f"(* Bumpless slew rate limiting filter *)")
        lines.append(f"rTempFloatRegister08 := rTempFloatRegister07 - r{tag}_PrevFilteredValue;")
        lines.append(f"IF rTempFloatRegister08 > r{tag}_MaxSlewRate THEN")
        lines.append(f"    r{tag}_VotedValue := r{tag}_PrevFilteredValue + r{tag}_MaxSlewRate;")
        lines.append(f"ELSIF rTempFloatRegister08 < -r{tag}_MaxSlewRate THEN")
        lines.append(f"    r{tag}_VotedValue := r{tag}_PrevFilteredValue - r{tag}_MaxSlewRate;")
        lines.append(f"ELSE")
        lines.append(f"    r{tag}_VotedValue := rTempFloatRegister07;")
        lines.append(f"END_IF;")
        lines.append(f"r{tag}_PrevFilteredValue := r{tag}_VotedValue;")
        lines.append("")

        # Fault reset handshake
        lines.append(f"(* Operator fault latch manual reset *)")
        lines.append(f"IF bSafetyResetPushbutton THEN")
        lines.append(f"    b{tag}_ChA_Healthy := TRUE;")
        lines.append(f"    b{tag}_ChB_Healthy := TRUE;")
        lines.append(f"    b{tag}_ChC_Healthy := TRUE;")
        lines.append(f"    b{tag}_FaultTrip_0oo3 := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p2 = generate_phase2()
    print(f"Phase 2 generated. Character count: {len(p2):,}")
