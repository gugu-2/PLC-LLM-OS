# scratch/caster/gen_p2_tmr.py
"""
Generates Phase 2: Multi-channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 10 sensor triads with complete unrolled logic, TON timer calls, median selection,
deviation tracking, and bumpless failover degradation.
"""

def generate_phase2() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION          *)")
    lines.append("(* Mathematical Principle: For each triad (c1, c2, c3), compute pairwise deltas, evaluate median,     *)")
    lines.append("(* execute discrepancy debounce timers (TON), isolate faulty channels, and degrade bumplessly         *)")
    lines.append("(* from 2oo3 (Triple Modular) to 1oo2 (Dual Modular Average) to 1oo1 (Last Valid Single Channel).       *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "id": 1,
            "name": "Optical Glass Scale Left Cylinder Linear Position",
            "tag": "PosLeft",
            "ch1": "rPos_Left_Cyl_Ch1", "ch2": "rPos_Left_Cyl_Ch2", "ch3": "rPos_Left_Cyl_Ch3",
            "v1": "bPos_Left_Cyl_Ch1_Valid", "v2": "bPos_Left_Cyl_Ch2_Valid", "v3": "bPos_Left_Cyl_Ch3_Valid",
            "out": "rVoted_Pos_Left",
            "disc_latch": "bTMR_Discrepancy_PosLeft",
            "timer": "tonTMR_PosLeft",
            "unit": "mm",
            "threshold": "0.12",  # 0.12 mm tolerance
            "time_pt": "T#40MS",
            "status_bit_triad": 0, "status_bit_degraded": 1, "status_bit_failed": 2
        },
        {
            "id": 2,
            "name": "Optical Glass Scale Right Cylinder Linear Position",
            "tag": "PosRight",
            "ch1": "rPos_Right_Cyl_Ch1", "ch2": "rPos_Right_Cyl_Ch2", "ch3": "rPos_Right_Cyl_Ch3",
            "v1": "bPos_Right_Cyl_Ch1_Valid", "v2": "bPos_Right_Cyl_Ch2_Valid", "v3": "bPos_Right_Cyl_Ch3_Valid",
            "out": "rVoted_Pos_Right",
            "disc_latch": "bTMR_Discrepancy_PosRight",
            "timer": "tonTMR_PosRight",
            "unit": "mm",
            "threshold": "0.12",
            "time_pt": "T#40MS",
            "status_bit_triad": 3, "status_bit_degraded": 4, "status_bit_failed": 5
        },
        {
            "id": 3,
            "name": "Left Cylinder Hydraulic Bore Pressure (A-Port)",
            "tag": "PressLeftA",
            "ch1": "rPress_Left_A_Ch1", "ch2": "rPress_Left_A_Ch2", "ch3": "rPress_Left_A_Ch3",
            "v1": "bPress_Left_A_Ch1_Valid", "v2": "bPress_Left_A_Ch2_Valid", "v3": "bPress_Left_A_Ch3_Valid",
            "out": "rVoted_Press_Left_A",
            "disc_latch": "bTMR_Discrepancy_PressLeftA",
            "timer": "tonTMR_PressLeftA",
            "unit": "bar",
            "threshold": "6.0",  # 6.0 bar
            "time_pt": "T#50MS",
            "status_bit_triad": 6, "status_bit_degraded": 7, "status_bit_failed": 8
        },
        {
            "id": 4,
            "name": "Left Cylinder Hydraulic Rod Pressure (B-Port)",
            "tag": "PressLeftB",
            "ch1": "rPress_Left_B_Ch1", "ch2": "rPress_Left_B_Ch2", "ch3": "rPress_Left_B_Ch3",
            "v1": "bPress_Left_B_Ch1_Valid", "v2": "bPress_Left_B_Ch2_Valid", "v3": "bPress_Left_B_Ch3_Valid",
            "out": "rVoted_Press_Left_B",
            "disc_latch": "bTMR_Discrepancy_PressLeftB",
            "timer": "tonTMR_PressLeftB",
            "unit": "bar",
            "threshold": "6.0",
            "time_pt": "T#50MS",
            "status_bit_triad": 9, "status_bit_degraded": 10, "status_bit_failed": 11
        },
        {
            "id": 5,
            "name": "Right Cylinder Hydraulic Bore Pressure (A-Port)",
            "tag": "PressRightA",
            "ch1": "rPress_Right_A_Ch1", "ch2": "rPress_Right_A_Ch2", "ch3": "rPress_Right_A_Ch3",
            "v1": "bPress_Right_A_Ch1_Valid", "v2": "bPress_Right_A_Ch2_Valid", "v3": "bPress_Right_A_Ch3_Valid",
            "out": "rVoted_Press_Right_A",
            "disc_latch": "bTMR_Discrepancy_PressRightA",
            "timer": "tonTMR_PressRightA",
            "unit": "bar",
            "threshold": "6.0",
            "time_pt": "T#50MS",
            "status_bit_triad": 12, "status_bit_degraded": 13, "status_bit_failed": 14
        },
        {
            "id": 6,
            "name": "Right Cylinder Hydraulic Rod Pressure (B-Port)",
            "tag": "PressRightB",
            "ch1": "rPress_Right_B_Ch1", "ch2": "rPress_Right_B_Ch2", "ch3": "rPress_Right_B_Ch3",
            "v1": "bPress_Right_B_Ch1_Valid", "v2": "bPress_Right_B_Ch2_Valid", "v3": "bPress_Right_B_Ch3_Valid",
            "out": "rVoted_Press_Right_B",
            "disc_latch": "bTMR_Discrepancy_PressRightB",
            "timer": "tonTMR_PressRightB",
            "unit": "bar",
            "threshold": "6.0",
            "time_pt": "T#50MS",
            "status_bit_triad": 15, "status_bit_degraded": 16, "status_bit_failed": 17
        },
        {
            "id": 7,
            "name": "Cobalt-60 Radioactive Gamma Scintillation Rate",
            "tag": "Co60",
            "ch1": "rCo60_GammaCount_Ch1", "ch2": "rCo60_GammaCount_Ch2", "ch3": "rCo60_GammaCount_Ch3",
            "v1": "bCo60_Ch1_Valid", "v2": "bCo60_Ch2_Valid", "v3": "bCo60_Ch3_Valid",
            "out": "rVoted_Co60_GammaCount",
            "disc_latch": "bTMR_Discrepancy_Co60",
            "timer": "tonTMR_Co60",
            "unit": "counts/s",
            "threshold": "350.0",  # 350 counts/s discrepancy
            "time_pt": "T#80MS",
            "status_bit_triad": 18, "status_bit_degraded": 19, "status_bit_failed": 20
        },
        {
            "id": 8,
            "name": "Primary Mold Cooling Water Return Delta-T RTDs",
            "tag": "DeltaT",
            "ch1": "rMoldWater_DeltaT_Ch1", "ch2": "rMoldWater_DeltaT_Ch2", "ch3": "rMoldWater_DeltaT_Ch3",
            "v1": "bMoldWater_DeltaT_Ch1_Valid", "v2": "bMoldWater_DeltaT_Ch2_Valid", "v3": "bMoldWater_DeltaT_Ch3_Valid",
            "out": "rVoted_MoldWater_DeltaT",
            "disc_latch": "bTMR_Discrepancy_DeltaT",
            "timer": "tonTMR_DeltaT",
            "unit": "deg C",
            "threshold": "1.2",  # 1.2 deg C discrepancy
            "time_pt": "T#150MS",
            "status_bit_triad": 21, "status_bit_degraded": 22, "status_bit_failed": 23
        },
        {
            "id": 9,
            "name": "Tundish Stopper Rod Dual-Coil LVDT Position Encoders",
            "tag": "Stopper",
            "ch1": "rStopperRod_Pos_Ch1", "ch2": "rStopperRod_Pos_Ch2", "ch3": "rStopperRod_Pos_Ch3",
            "v1": "bStopperRod_Pos_Ch1_Valid", "v2": "bStopperRod_Pos_Ch2_Valid", "v3": "bStopperRod_Pos_Ch3_Valid",
            "out": "rVoted_StopperRod_Pos",
            "disc_latch": "bTMR_Discrepancy_Stopper",
            "timer": "tonTMR_Stopper",
            "unit": "mm",
            "threshold": "0.35",  # 0.35 mm
            "time_pt": "T#60MS",
            "status_bit_triad": 24, "status_bit_degraded": 25, "status_bit_failed": 26
        },
        {
            "id": 10,
            "name": "Strand Withdrawal Pinch Roll Speed Pulse Encoders",
            "tag": "StrandSpeed",
            "ch1": "rStrandSpeed_Ch1", "ch2": "rStrandSpeed_Ch2", "ch3": "rStrandSpeed_Ch3",
            "v1": "bStrandSpeed_Ch1_Valid", "v2": "bStrandSpeed_Ch2_Valid", "v3": "bStrandSpeed_Ch3_Valid",
            "out": "rVoted_StrandSpeed",
            "disc_latch": "bTMR_Discrepancy_StrandSpeed",
            "timer": "tonTMR_StrandSpeed",
            "unit": "m/min",
            "threshold": "0.08",  # 0.08 m/min
            "time_pt": "T#100MS",
            "status_bit_triad": 27, "status_bit_degraded": 28, "status_bit_failed": 29
        }
    ]

    for t in triads:
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* TRIAD #{t['id']:02d}: {t['name'].upper()} [{t['unit']}] *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Pairwise delta calculations for Triad #{t['id']} *)")
        lines.append(f"rTemp_Calc1 := ABS({t['ch1']} - {t['ch2']}); (* Delta Ch1-Ch2 [{t['unit']}] *)")
        lines.append(f"rTemp_Calc2 := ABS({t['ch2']} - {t['ch3']}); (* Delta Ch2-Ch3 [{t['unit']}] *)")
        lines.append(f"rTemp_Calc3 := ABS({t['ch3']} - {t['ch1']}); (* Delta Ch3-Ch1 [{t['unit']}] *)")
        lines.append("")
        lines.append(f"(* Validity status count evaluation *)")
        lines.append(f"bTemp_Bool1 := ({t['v1']} AND {t['v2']} AND {t['v3']}); (* All 3 channels valid *)")
        lines.append(f"bTemp_Bool2 := (rTemp_Calc1 > {t['threshold']} OR rTemp_Calc2 > {t['threshold']} OR rTemp_Calc3 > {t['threshold']}); (* Raw discrepancy trigger *)")
        lines.append("")
        lines.append(f"(* Discrepancy debounce timer evaluation *)")
        lines.append(f"{t['timer']}(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := {t['time_pt']});")
        lines.append(f"IF {t['timer']}.Q THEN")
        lines.append(f"    {t['disc_latch']} := TRUE; (* Latch discrepancy fault *)")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Reset discrepancy on manual operator reset *)")
        lines.append(f"IF bResetLatchedAlarms THEN")
        lines.append(f"    {t['disc_latch']} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* 2oo3 Median voting and bumpless degradation branches *)")
        lines.append(f"IF {t['v1']} AND {t['v2']} AND {t['v3']} THEN")
        lines.append(f"    (* All 3 channels healthy: evaluate exact median *)")
        lines.append(f"    IF ({t['ch1']} >= {t['ch2']} AND {t['ch1']} <= {t['ch3']}) OR ({t['ch1']} >= {t['ch3']} AND {t['ch1']} <= {t['ch2']}) THEN")
        lines.append(f"        {t['out']} := {t['ch1']}; (* Channel 1 is median [{t['unit']}] *)")
        lines.append(f"    ELSIF ({t['ch2']} >= {t['ch1']} AND {t['ch2']} <= {t['ch3']}) OR ({t['ch2']} >= {t['ch3']} AND {t['ch2']} <= {t['ch1']}) THEN")
        lines.append(f"        {t['out']} := {t['ch2']}; (* Channel 2 is median [{t['unit']}] *)")
        lines.append(f"    ELSE")
        lines.append(f"        {t['out']} := {t['ch3']}; (* Channel 3 is median [{t['unit']}] *)")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Check for individual channel outlier drift relative to voted output *)")
        lines.append(f"    IF ABS({t['ch1']} - {t['out']}) > {t['threshold']} THEN")
        lines.append(f"        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #{t['id']} Channel 1 drift warning *)")
        lines.append(f"    END_IF;")
        lines.append(f"    IF ABS({t['ch2']} - {t['out']}) > {t['threshold']} THEN")
        lines.append(f"        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #{t['id']} Channel 2 drift warning *)")
        lines.append(f"    END_IF;")
        lines.append(f"    IF ABS({t['ch3']} - {t['out']}) > {t['threshold']} THEN")
        lines.append(f"        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #{t['id']} Channel 3 drift warning *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['v1']} AND {t['v2']} AND NOT {t['v3']} THEN")
        lines.append(f"    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)")
        lines.append(f"    {t['out']} := 0.5 * ({t['ch1']} + {t['ch2']}); (* Bumpless average [{t['unit']}] *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_degraded']}));")
        lines.append(f"ELSIF {t['v1']} AND NOT {t['v2']} AND {t['v3']} THEN")
        lines.append(f"    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)")
        lines.append(f"    {t['out']} := 0.5 * ({t['ch1']} + {t['ch3']}); (* Bumpless average [{t['unit']}] *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_degraded']}));")
        lines.append(f"ELSIF NOT {t['v1']} AND {t['v2']} AND {t['v3']} THEN")
        lines.append(f"    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)")
        lines.append(f"    {t['out']} := 0.5 * ({t['ch2']} + {t['ch3']}); (* Bumpless average [{t['unit']}] *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_degraded']}));")
        lines.append(f"ELSIF {t['v1']} AND NOT {t['v2']} AND NOT {t['v3']} THEN")
        lines.append(f"    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)")
        lines.append(f"    {t['out']} := {t['ch1']}; (* Fallback single channel [{t['unit']}] *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_degraded']}));")
        lines.append(f"ELSIF NOT {t['v1']} AND {t['v2']} AND NOT {t['v3']} THEN")
        lines.append(f"    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)")
        lines.append(f"    {t['out']} := {t['ch2']}; (* Fallback single channel [{t['unit']}] *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_degraded']}));")
        lines.append(f"ELSIF NOT {t['v1']} AND NOT {t['v2']} AND {t['v3']} THEN")
        lines.append(f"    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)")
        lines.append(f"    {t['out']} := {t['ch3']}; (* Fallback single channel [{t['unit']}] *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_degraded']}));")
        lines.append(f"ELSE")
        lines.append(f"    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)")
        lines.append(f"    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, {t['status_bit_failed']}));")
        lines.append(f"    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, {t['id'] + 10})); (* Critical Sensor Loss Alarm *)")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Physical Voted Parameter Cross-Coupling & Synchronous Tilt Calculation *)")
    lines.append("rActual_MoldPosition := 0.5 * (rVoted_Pos_Left + rVoted_Pos_Right); (* Centerline Mean Mold Displacement [mm] *)")
    lines.append("rActual_SynchronousTilt := rVoted_Pos_Left - rVoted_Pos_Right; (* Dynamic Synchronous Tilt Error [mm] *)")
    lines.append("rActual_CastingSpeed := rVoted_StrandSpeed; (* Strand Solidification Withdrawal Rate [m/min] *)")
    lines.append("")
    lines.append("(* Linear Meniscus Conversion: Radioactive Counts to Meniscus Level [mm] *)")
    lines.append("(* High Count = Low Molten Steel Level (Less Radiation Attenuation); Low Count = High Steel Level *)")
    lines.append("(* Calibration Curve: rActual_MeniscusLevel = rMeniscusLevel_Setpoint + (rVoted_Co60_GammaCount - 1250.0) * 0.0825 *)")
    lines.append("rActual_MeniscusLevel := rMeniscusLevel_Setpoint + (rVoted_Co60_GammaCount - 1250.0) * 0.0825; (* Meniscus Depth From Top [mm] *)")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2()
    print(f"Generated Phase 2. Length: {len(content)} characters. Lines: {len(content.splitlines())}")
