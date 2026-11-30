# scratch/cnc5axis/cnc_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting,
Discrepancy Debounce Timers, and Bumpless Degradation Logic.
Covers:
- Linear optical scales (X, Y, Z, A, C)
- Spindle bearing RTD triads (Front bearing, Rear bearing, Stator winding)
- Spindle drive current Hall effect sensors (Phase U, V, W current magnitude)
- Through-Spindle Coolant piezoresistive pressure transmitters
- Triaxial piezoelectric chattering accelerometers (X, Y, Z axes)
"""

def generate_part2():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")
    lines.append("(* One-shot startup initialization *)")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    arrU_Prev[1] := 0.0;")
    lines.append("    arrU_Prev[2] := 100.0;")
    lines.append("    arrU_Prev[3] := 0.0;")
    lines.append("    arrU_Prev[4] := 70.0;")
    lines.append("    ePackMLStateCurrent := cPackML_STOPPED;")
    lines.append("    ePackMLStatePrevious := cPackML_STOPPED;")
    lines.append("    ePackMLStateNext := cPackML_STOPPED;")
    lines.append("    bDualChannelSafetyHealthy := TRUE;")
    lines.append("    bInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # Triad Helper Function in ST
    def generate_tmr_triad(name, tagA, tagB, tagC, tagVoted, tagDegraded, tagFault, tagTon, thresh, unit, desc):
        code = []
        code.append(f"(* --- 2oo3 TMR Triad: {desc} ({unit}) --- *)")
        code.append(f"rAuxMath1 := ABS({tagA} - {tagB});")
        code.append(f"rAuxMath2 := ABS({tagB} - {tagC});")
        code.append(f"rAuxMath3 := ABS({tagC} - {tagA});")
        code.append("")
        code.append(f"IF (rAuxMath1 <= {thresh}) AND (rAuxMath2 <= {thresh}) AND (rAuxMath3 <= {thresh}) THEN")
        code.append(f"    (* All three channels healthy: take true median value *)")
        code.append(f"    IF (({tagA} >= {tagB} AND {tagA} <= {tagC}) OR ({tagA} >= {tagC} AND {tagA} <= {tagB})) THEN")
        code.append(f"        {tagVoted} := {tagA};")
        code.append(f"    ELSIF (({tagB} >= {tagA} AND {tagB} <= {tagC}) OR ({tagB} >= {tagC} AND {tagB} <= {tagA})) THEN")
        code.append(f"        {tagVoted} := {tagB};")
        code.append(f"    ELSE")
        code.append(f"        {tagVoted} := {tagC};")
        code.append(f"    END_IF;")
        code.append(f"    {tagDegraded} := FALSE;")
        code.append(f"    {tagFault} := FALSE;")
        code.append(f"    {tagTon}(IN := FALSE, PT := tDiscrepancyDebounce);")
        code.append(f"ELSIF (rAuxMath1 <= {thresh}) AND ((rAuxMath2 > {thresh}) OR (rAuxMath3 > {thresh})) THEN")
        code.append(f"    (* Channel C deviates significantly: 2oo3 degrades bumplessly to 1oo2 average of A and B *)")
        code.append(f"    {tagVoted} := ({tagA} + {tagB}) * 0.5;")
        code.append(f"    {tagDegraded} := TRUE;")
        code.append(f"    {tagTon}(IN := TRUE, PT := tDiscrepancyDebounce);")
        code.append(f"    IF {tagTon}.Q THEN")
        code.append(f"        {tagFault} := FALSE; (* Persisting degraded mode *)")
        code.append(f"    END_IF;")
        code.append(f"ELSIF (rAuxMath2 <= {thresh}) AND ((rAuxMath1 > {thresh}) OR (rAuxMath3 > {thresh})) THEN")
        code.append(f"    (* Channel A deviates significantly: 2oo3 degrades bumplessly to 1oo2 average of B and C *)")
        code.append(f"    {tagVoted} := ({tagB} + {tagC}) * 0.5;")
        code.append(f"    {tagDegraded} := TRUE;")
        code.append(f"    {tagTon}(IN := TRUE, PT := tDiscrepancyDebounce);")
        code.append(f"    IF {tagTon}.Q THEN")
        code.append(f"        {tagFault} := FALSE; (* Persisting degraded mode *)")
        code.append(f"    END_IF;")
        code.append(f"ELSIF (rAuxMath3 <= {thresh}) AND ((rAuxMath1 > {thresh}) OR (rAuxMath2 > {thresh})) THEN")
        code.append(f"    (* Channel B deviates significantly: 2oo3 degrades bumplessly to 1oo2 average of A and C *)")
        code.append(f"    {tagVoted} := ({tagA} + {tagC}) * 0.5;")
        code.append(f"    {tagDegraded} := TRUE;")
        code.append(f"    {tagTon}(IN := TRUE, PT := tDiscrepancyDebounce);")
        code.append(f"    IF {tagTon}.Q THEN")
        code.append(f"        {tagFault} := FALSE; (* Persisting degraded mode *)")
        code.append(f"    END_IF;")
        code.append(f"ELSE")
        code.append(f"    (* Multiple simultaneous channel failures: total loss of consensus *)")
        code.append(f"    {tagDegraded} := TRUE;")
        code.append(f"    {tagTon}(IN := TRUE, PT := tDiscrepancyDebounce);")
        code.append(f"    IF {tagTon}.Q THEN")
        code.append(f"        {tagFault} := TRUE;")
        code.append(f"    END_IF;")
        code.append(f"    (* Hold last best-known estimate to prevent control step jump *)")
        code.append(f"END_IF;")
        code.append("")
        return code

    # Optical scales
    lines.extend(generate_tmr_triad(
        "ScaleX", "rScaleX_ChA", "rScaleX_ChB", "rScaleX_ChC",
        "rScaleX_Voted", "bScaleX_Degraded", "bScaleX_Fault",
        "tonScaleX_Discrepancy", "cScale_MaxDiscrepancy", "mm", "X-Axis Optical Linear Encoder"
    ))
    lines.extend(generate_tmr_triad(
        "ScaleY", "rScaleY_ChA", "rScaleY_ChB", "rScaleY_ChC",
        "rScaleY_Voted", "bScaleY_Degraded", "bScaleY_Fault",
        "tonScaleY_Discrepancy", "cScale_MaxDiscrepancy", "mm", "Y-Axis Optical Linear Encoder"
    ))
    lines.extend(generate_tmr_triad(
        "ScaleZ", "rScaleZ_ChA", "rScaleZ_ChB", "rScaleZ_ChC",
        "rScaleZ_Voted", "bScaleZ_Degraded", "bScaleZ_Fault",
        "tonScaleZ_Discrepancy", "cScale_MaxDiscrepancy", "mm", "Z-Axis Optical Linear Encoder"
    ))

    # Thermal RTD triads
    lines.extend(generate_tmr_triad(
        "FrontBearingTemp", "rFrontBearingTemp_ChA", "rFrontBearingTemp_ChB", "rFrontBearingTemp_ChC",
        "rFrontBearingTemp_Voted", "bFrontBearingTemp_Degraded", "bFrontBearingTemp_Fault",
        "tonFrontBearing_Discrepancy", "cThermal_MaxDiscrepancy", "deg C", "Front Bearing Ceramic Core RTD"
    ))
    lines.extend(generate_tmr_triad(
        "RearBearingTemp", "rRearBearingTemp_ChA", "rRearBearingTemp_ChB", "rRearBearingTemp_ChC",
        "rRearBearingTemp_Voted", "bRearBearingTemp_Degraded", "bRearBearingTemp_Fault",
        "tonRearBearing_Discrepancy", "cThermal_MaxDiscrepancy", "deg C", "Rear Bearing Ceramic Core RTD"
    ))
    lines.extend(generate_tmr_triad(
        "StatorWindingTemp", "rStatorWindingTemp_ChA", "rStatorWindingTemp_ChB", "rStatorWindingTemp_ChC",
        "rStatorWindingTemp_Voted", "bStatorWindingTemp_Degraded", "bStatorWindingTemp_Fault",
        "tonStatorWinding_Discrepancy", "cThermal_MaxDiscrepancy", "deg C", "Motor Stator Copper Winding RTD"
    ))

    # Spindle drive current Hall effect transducers
    lines.extend(generate_tmr_triad(
        "SpindleCurrent", "rSpindleDriveCurrent_ChA", "rSpindleDriveCurrent_ChB", "rSpindleDriveCurrent_ChC",
        "rSpindleDriveCurrent_Voted", "bSpindleCurrent_Degraded", "bSpindleCurrent_Fault",
        "tonSpindleCurrent_Discrepancy", "cCurrent_MaxDiscrepancy", "A", "Spindle Drive Phase Current Hall Sensor"
    ))

    # High pressure coolant transmitters
    lines.extend(generate_tmr_triad(
        "CoolantPressure", "rCoolantPressure_ChA", "rCoolantPressure_ChB", "rCoolantPressure_ChC",
        "rCoolantPressure_Voted", "bCoolantPress_Degraded", "bCoolantPress_Fault",
        "tonCoolantPress_Discrepancy", "cCoolantPress_MaxDiscrepancy", "bar", "High-Pressure Coolant Piezoresistive Transducer"
    ))

    # Spindle nose vibration accelerometers X, Y, Z
    lines.extend(generate_tmr_triad(
        "SpindleVibX", "rSpindleVibX_ChA", "rSpindleVibX_ChB", "rSpindleVibX_ChC",
        "rSpindleVibX_Voted", "bSpindleVib_Degraded", "bSpindleVib_Fault",
        "tonSpindleVib_Discrepancy", "cVib_MaxDiscrepancy", "g", "Spindle Nose Piezoelectric Accelerometer X"
    ))
    lines.extend(generate_tmr_triad(
        "SpindleVibY", "rSpindleVibY_ChA", "rSpindleVibY_ChB", "rSpindleVibY_ChC",
        "rSpindleVibY_Voted", "bSpindleVib_Degraded", "bSpindleVib_Fault",
        "tonSpindleVib_Discrepancy", "cVib_MaxDiscrepancy", "g", "Spindle Nose Piezoelectric Accelerometer Y"
    ))
    lines.extend(generate_tmr_triad(
        "SpindleVibZ", "rSpindleVibZ_ChA", "rSpindleVibZ_ChB", "rSpindleVibZ_ChC",
        "rSpindleVibZ_Voted", "bSpindleVib_Degraded", "bSpindleVib_Fault",
        "tonSpindleVib_Discrepancy", "cVib_MaxDiscrepancy", "g", "Spindle Nose Piezoelectric Accelerometer Z"
    ))

    # Triaxial vibration Euclidean norm and RMS computation
    lines.append("(* --- Tri-Axial Vibration Magnitude Norm & RMS Filtering --- *)")
    lines.append("rNormVib := SQRT((rSpindleVibX_Voted * rSpindleVibX_Voted) + ")
    lines.append("                 (rSpindleVibY_Voted * rSpindleVibY_Voted) + ")
    lines.append("                 (rSpindleVibZ_Voted * rSpindleVibZ_Voted));")
    lines.append("")
    lines.append("(* Exponential first-order low-pass filter for chatter RMS estimation *)")
    lines.append("rChatterAmplitudeRMS := (0.05 * rNormVib) + (0.95 * rChatterAmplitudeRMS);")
    lines.append("")

    # Spindle Cutting Torque & Cutting Force Estimation
    lines.append("(* --- Motor Electromechanical Torque & Tangential Cutting Force Observers --- *)")
    lines.append("(* Spindle motor torque constant Kt = 1.62 Nm/A, efficiency eta = 0.94 *)")
    lines.append("rCuttingTorqueEst_Tc := rSpindleDriveCurrent_Voted * 1.62 * 0.94;")
    lines.append("")
    lines.append("(* Tangential cutting force Fc = (2 * Tc) / Tool_Diameter *)")
    lines.append("IF rToolDiameter > 1.0 THEN")
    lines.append("    rCuttingForceEst_Fc := (2000.0 * rCuttingTorqueEst_Tc) / rToolDiameter;")
    lines.append("ELSE")
    lines.append("    rCuttingForceEst_Fc := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # Measurement Vector arrY initialization
    lines.append("(* --- Map Voted Measurements into State-Space Innovation Vector arrY[1..6] --- *)")
    lines.append("arrY[1] := rFrontBearingTemp_Voted - rAmbientTempBaseline; (* Measurement 1: Front bearing delta T [deg C] *)")
    lines.append("arrY[2] := rRearBearingTemp_Voted - rAmbientTempBaseline;  (* Measurement 2: Rear bearing delta T [deg C] *)")
    lines.append("arrY[3] := rStatorWindingTemp_Voted - rAmbientTempBaseline;(* Measurement 3: Stator delta T [deg C] *)")
    lines.append("arrY[4] := rCuttingForceEst_Fc;                             (* Measurement 4: Tangential cutting force [N] *)")
    lines.append("arrY[5] := rChatterAmplitudeRMS;                            (* Measurement 5: Vibration RMS [g] *)")
    lines.append("arrY[6] := rCoolantPressure_Voted;                          (* Measurement 6: Coolant line pressure [bar] *)")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part2()
    print(f"P2 character count: {len(content):,}")
    print(f"P2 line count: {len(content.splitlines()):,}")
