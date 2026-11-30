# scratch/pnp_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation
System: High-Speed Multi-Head Surface Mount Technology (SMT) Component Pick-and-Place Machine
Covers 5 Sensor Triads:
1. Gantry Linear Optical Scales (Axes X1, X2, Y1, Y2)
2. Head Z-Axis Voice Coil Encoders (Heads 1..16)
3. Nozzle Vacuum Pressure Transducers (Heads 1..16)
4. Feeder Tape Pitch Optical Detectors (Feeders 1..16)
5. Machine Base Accelerometers (Axes X, Y, Z)
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                       *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. Gantry Linear Optical Scales
    gantry_axes = [
        ("GantryX1", "fGantryX1_PosRaw_ChA_um", "fGantryX1_PosRaw_ChB_um", "fGantryX1_PosRaw_ChC_um", "fGantryX1_Voted_um", "wTMR_Status_GantryX1", 15.0),
        ("GantryX2", "fGantryX2_PosRaw_ChA_um", "fGantryX2_PosRaw_ChB_um", "fGantryX2_PosRaw_ChC_um", "fGantryX2_Voted_um", "wTMR_Status_GantryX2", 15.0),
        ("GantryY1", "fGantryY1_PosRaw_ChA_um", "fGantryY1_PosRaw_ChB_um", "fGantryY1_PosRaw_ChC_um", "fGantryY1_Voted_um", "wTMR_Status_GantryY1", 15.0),
        ("GantryY2", "fGantryY2_PosRaw_ChA_um", "fGantryY2_PosRaw_ChB_um", "fGantryY2_PosRaw_ChC_um", "fGantryY2_Voted_um", "wTMR_Status_GantryY2", 15.0),
    ]

    for name, chA, chB, chC, voted, status, tol in gantry_axes:
        a(f"(* --- 2oo3 TMR VOTING: {name} Linear Optical Scale Metrology --- *)")
        a(f"IF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chB} - {chC}) <= {tol}) AND (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    (* All three optical scale channels congruent within {tol} [um] tolerance *)")
        a(f"    IF (({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} <= {chB} AND {chA} >= {chC})) THEN")
        a(f"        {voted} := {chA};")
        a(f"    ELSIF (({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} <= {chA} AND {chB} >= {chC})) THEN")
        a(f"        {voted} := {chB};")
        a("    ELSE")
        a(f"        {voted} := {chC};")
        a("    END_IF;")
        a(f"    {status} := 16#0007; (* Triad Channels A, B, C fully operational *)")
        a(f"ELSIF (ABS({chA} - {chB}) <= {tol}) THEN")
        a(f"    (* Channel C diverging: degrade to 2oo2 average of A and B *)")
        a(f"    {voted} := 0.5 * ({chA} + {chB});")
        a(f"    {status} := 16#0003; (* Channel C isolated *)")
        a(f"ELSIF (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    (* Channel B diverging: degrade to 2oo2 average of A and C *)")
        a(f"    {voted} := 0.5 * ({chA} + {chC});")
        a(f"    {status} := 16#0005; (* Channel B isolated *)")
        a(f"ELSIF (ABS({chB} - {chC}) <= {tol}) THEN")
        a(f"    (* Channel A diverging: degrade to 2oo2 average of B and C *)")
        a(f"    {voted} := 0.5 * ({chB} + {chC});")
        a(f"    {status} := 16#0006; (* Channel A isolated *)")
        a("ELSE")
        a(f"    (* Severe Common-Cause Multi-Channel Discrepancy on {name} *)")
        a(f"    {status} := 16#0000; (* All channels suspect *)")
        a(f"    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Gantry Optical Metrology Fault *)")
        a("END_IF;")
        a("")

    # 2. Machine Base Accelerometers (X, Y, Z)
    accel_axes = [
        ("BaseAccelX", "fBaseAccelX_ChA_mps2", "fBaseAccelX_ChB_mps2", "fBaseAccelX_ChC_mps2", "fBaseAccelX_Voted_mps2", "wTMR_Status_BaseAccel", 0.5),
        ("BaseAccelY", "fBaseAccelY_ChA_mps2", "fBaseAccelY_ChB_mps2", "fBaseAccelY_ChC_mps2", "fBaseAccelY_Voted_mps2", "wTMR_Status_BaseAccel", 0.5),
        ("BaseAccelZ", "fBaseAccelZ_ChA_mps2", "fBaseAccelZ_ChB_mps2", "fBaseAccelZ_ChC_mps2", "fBaseAccelZ_Voted_mps2", "wTMR_Status_BaseAccel", 0.5),
    ]

    for name, chA, chB, chC, voted, status, tol in accel_axes:
        a(f"(* --- 2oo3 TMR VOTING: {name} Machine Granite Base Inertial Accelerometer --- *)")
        a(f"IF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chB} - {chC}) <= {tol}) AND (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    IF (({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} <= {chB} AND {chA} >= {chC})) THEN")
        a(f"        {voted} := {chA};")
        a(f"    ELSIF (({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} <= {chA} AND {chB} >= {chC})) THEN")
        a(f"        {voted} := {chB};")
        a("    ELSE")
        a(f"        {voted} := {chC};")
        a("    END_IF;")
        a(f"ELSIF (ABS({chA} - {chB}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chB});")
        a(f"ELSIF (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chC});")
        a(f"ELSIF (ABS({chB} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chB} + {chC});")
        a("ELSE")
        a(f"    {voted} := {chA}; (* Default fallback to primary channel *)")
        a(f"    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; (* Base Accelerometer Discrepancy *)")
        a("END_IF;")
        a("")

    # 3. 16-Head Voice Coil Z-Axis Encoders
    for i in range(1, 17):
        chA = f"fHeadZ_PosRaw_H{i:02d}_ChA_um"
        chB = f"fHeadZ_PosRaw_H{i:02d}_ChB_um"
        chC = f"fHeadZ_PosRaw_H{i:02d}_ChC_um"
        voted = f"fHeadZ_Voted_H{i:02d}_um"
        status = f"wTMR_Status_HeadZ_H{i:02d}"
        tol = 10.0
        a(f"(* --- 2oo3 TMR VOTING: Head {i:02d} Voice Coil Z-Axis Linear Optical Encoder --- *)")
        a(f"IF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chB} - {chC}) <= {tol}) AND (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    IF (({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} <= {chB} AND {chA} >= {chC})) THEN")
        a(f"        {voted} := {chA};")
        a(f"    ELSIF (({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} <= {chA} AND {chB} >= {chC})) THEN")
        a(f"        {voted} := {chB};")
        a("    ELSE")
        a(f"        {voted} := {chC};")
        a("    END_IF;")
        a(f"    {status} := 16#0007;")
        a(f"ELSIF (ABS({chA} - {chB}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chB});")
        a(f"    {status} := 16#0003;")
        a(f"ELSIF (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chC});")
        a(f"    {status} := 16#0005;")
        a(f"ELSIF (ABS({chB} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chB} + {chC});")
        a(f"    {status} := 16#0006;")
        a("ELSE")
        a(f"    {status} := 16#0000;")
        a(f"    {voted} := {chA};")
        a(f"    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Head {i:02d} Z Linear Scale Discrepancy *)")
        a("END_IF;")
        a("")

    # 4. 16-Head Nozzle Vacuum Pressure Transducers
    for i in range(1, 17):
        chA = f"fNozzleVacRaw_H{i:02d}_ChA_mbar"
        chB = f"fNozzleVacRaw_H{i:02d}_ChB_mbar"
        chC = f"fNozzleVacRaw_H{i:02d}_ChC_mbar"
        voted = f"fNozzleVac_Voted_H{i:02d}_mbar"
        status = f"wTMR_Status_Vac_H{i:02d}"
        timer = f"tTimer_TMR_Vac_H{i:02d}"
        tol = 50.0
        a(f"(* --- 2oo3 TMR VOTING: Head {i:02d} Nozzle Vacuum Pressure Transducer --- *)")
        a(f"IF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chB} - {chC}) <= {tol}) AND (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    IF (({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} <= {chB} AND {chA} >= {chC})) THEN")
        a(f"        {voted} := {chA};")
        a(f"    ELSIF (({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} <= {chA} AND {chB} >= {chC})) THEN")
        a(f"        {voted} := {chB};")
        a("    ELSE")
        a(f"        {voted} := {chC};")
        a("    END_IF;")
        a(f"    {status} := 16#0007;")
        a(f"    {timer} := T#0MS;")
        a(f"ELSIF (ABS({chA} - {chB}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chB});")
        a(f"    {status} := 16#0003;")
        a(f"    {timer} := T#0MS;")
        a(f"ELSIF (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chC});")
        a(f"    {status} := 16#0005;")
        a(f"    {timer} := T#0MS;")
        a(f"ELSIF (ABS({chB} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chB} + {chC});")
        a(f"    {status} := 16#0006;")
        a(f"    {timer} := T#0MS;")
        a("ELSE")
        a(f"    (* Multi-channel vacuum transducer discrepancy debounce *)")
        a(f"    {timer} := {timer} + REAL_TO_TIME(LREAL_TO_REAL(fDeltaT_s * 1000.0));")
        a(f"    IF {timer} >= T#20MS THEN")
        a(f"        {status} := 16#0000;")
        a(f"        {voted} := {chA};")
        if i <= 8:
            a(f"        dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, {i-1}); (* Head {i:02d} Vacuum Sensor Discrepancy *)")
        else:
            a(f"        dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, {i-9}); (* Head {i:02d} Vacuum Sensor Discrepancy *)")
        a("    ELSE")
        a(f"        {voted} := 0.333333 * ({chA} + {chB} + {chC});")
        a("    END_IF;")
        a("END_IF;")
        a("")

    # 5. Tape Feeder Pitch Optical Detectors
    for i in range(1, 17):
        chA = f"fFeederPitchRaw_F{i:02d}_ChA_um"
        chB = f"fFeederPitchRaw_F{i:02d}_ChB_um"
        chC = f"fFeederPitchRaw_F{i:02d}_ChC_um"
        voted = f"fFeederPitch_Voted_F{i:02d}_um"
        status = f"wTMR_Status_Feeder_F{i:02d}"
        tol = 25.0
        a(f"(* --- 2oo3 TMR VOTING: Feeder {i:02d} Sprocket Tape Pitch Detector --- *)")
        a(f"IF (ABS({chA} - {chB}) <= {tol}) AND (ABS({chB} - {chC}) <= {tol}) AND (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    IF (({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} <= {chB} AND {chA} >= {chC})) THEN")
        a(f"        {voted} := {chA};")
        a(f"    ELSIF (({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} <= {chA} AND {chB} >= {chC})) THEN")
        a(f"        {voted} := {chB};")
        a("    ELSE")
        a(f"        {voted} := {chC};")
        a("    END_IF;")
        a(f"    {status} := 16#0007;")
        a(f"ELSIF (ABS({chA} - {chB}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chB});")
        a(f"    {status} := 16#0003;")
        a(f"ELSIF (ABS({chA} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chA} + {chC});")
        a(f"    {status} := 16#0005;")
        a(f"ELSIF (ABS({chB} - {chC}) <= {tol}) THEN")
        a(f"    {voted} := 0.5 * ({chB} + {chC});")
        a(f"    {status} := 16#0006;")
        a("ELSE")
        a(f"    {status} := 16#0000;")
        a(f"    {voted} := {chA};")
        a(f"    dwAlarmWord6 := dwAlarmWord6 OR SHL(DWORD#1, {i-1}); (* Feeder {i:02d} Pitch Sensor Discrepancy *)")
        a("END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_tmr()
    print(f"Phase 2 Generated: {len(content)} characters, {len(content.splitlines())} lines.")
