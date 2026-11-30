# scratch/generate_all.py
# Python generator to assemble FB_Automotive_BIW_RollerHemmingFramingStation
import os
import sys

def build_phase1_tmr():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* Sensors: Roller Force Transducers, Robot TCP Encoders, Clamp Header Pressure, Laser Seam Gap         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    lines.append("(* Convert PLC deterministic scan period to real seconds *)")
    lines.append("rScanCycleSeconds := TIME_TO_REAL(tTaskCycleTime) / 1000.0;")
    lines.append("IF rScanCycleSeconds <= 0.0001 THEN")
    lines.append("    rScanCycleSeconds := 0.010; (* Fallback 10 ms deterministic scan *)")
    lines.append("END_IF;")
    lines.append("")

    # Triads configuration
    triads = [
        ("Force", "rRollerForce_ChA", "rRollerForce_ChB", "rRollerForce_ChC", "rVoted_RollerForce_kN", "rTMR_Force_Tolerance", "kN", -0.20, 12.50, 25.0, True),
        ("TCP", "rRobotTCP_Z_ChA", "rRobotTCP_Z_ChB", "rRobotTCP_Z_ChC", "rVoted_RobotTCP_Z_mm", "rTMR_TCP_Tolerance", "mm", -100.0, 800.0, 150.0, False),
        ("Clamp", "rClampPressure_ChA", "rClampPressure_ChB", "rClampPressure_ChC", "rVoted_ClampPressure_bar", "rTMR_Clamp_Tolerance", "bar", 0.0, 12.0, 15.0, False),
        ("Laser", "rLaserGap_ChA", "rLaserGap_ChB", "rLaserGap_ChC", "rVoted_LaserGap_mm", "rTMR_Laser_Tolerance", "mm", 0.0, 8.0, 50.0, False)
    ]

    for tag, chA, chB, chC, voted, tol, unit, rmin, rmax, maxdrift, has_tare in triads:
        lines.append(f"(* --- 2oo3 TMR VOTING: {tag} ({unit}) --- *)")
        if has_tare:
            lines.append(f"(* Auto-tare offset subtraction for {tag} *)")
            lines.append(f"rCorr_{tag}_ChA := {chA} - rTare_Offset_{tag}_ChA;")
            lines.append(f"rCorr_{tag}_ChB := {chB} - rTare_Offset_{tag}_ChB;")
            lines.append(f"rCorr_{tag}_ChC := {chC} - rTare_Offset_{tag}_ChC;")
            valA, valB, valC = f"rCorr_{tag}_ChA", f"rCorr_{tag}_ChB", f"rCorr_{tag}_ChC"
        else:
            valA, valB, valC = chA, chB, chC

        lines.append(f"(* Raw physical limit plausibility check *)")
        lines.append(f"bValid_{tag}_A := ({valA} >= {rmin:.2f}) AND ({valA} <= {rmax:.2f});")
        lines.append(f"bValid_{tag}_B := ({valB} >= {rmin:.2f}) AND ({valB} <= {rmax:.2f});")
        lines.append(f"bValid_{tag}_C := ({valC} >= {rmin:.2f}) AND ({valC} <= {rmax:.2f});")
        lines.append("")
        lines.append(f"(* Calculate absolute pairwise channel deltas *)")
        lines.append(f"rDiff_{tag}_AB := ABS({valA} - {valB});")
        lines.append(f"rDiff_{tag}_BC := ABS({valB} - {valC});")
        lines.append(f"rDiff_{tag}_CA := ABS({valC} - {valA});")
        lines.append("")
        lines.append(f"(* Evaluate pairwise channel tolerance agreement *)")
        lines.append(f"bAgree_{tag}_AB := (rDiff_{tag}_AB <= {tol}) AND bValid_{tag}_A AND bValid_{tag}_B;")
        lines.append(f"bAgree_{tag}_BC := (rDiff_{tag}_BC <= {tol}) AND bValid_{tag}_B AND bValid_{tag}_C;")
        lines.append(f"bAgree_{tag}_CA := (rDiff_{tag}_CA <= {tol}) AND bValid_{tag}_C AND bValid_{tag}_A;")
        lines.append("")
        lines.append(f"(* Dynamic rate-of-change drift monitoring *)")
        lines.append(f"rDriftRate_{tag}_ChA := ABS({valA} - rPrev_{tag}_ChA) / rScanCycleSeconds;")
        lines.append(f"rDriftRate_{tag}_ChB := ABS({valB} - rPrev_{tag}_ChB) / rScanCycleSeconds;")
        lines.append(f"rDriftRate_{tag}_ChC := ABS({valC} - rPrev_{tag}_ChC) / rScanCycleSeconds;")
        lines.append(f"rPrev_{tag}_ChA := {valA};")
        lines.append(f"rPrev_{tag}_ChB := {valB};")
        lines.append(f"rPrev_{tag}_ChC := {valC};")
        lines.append(f"bDriftFault_{tag}_A := (rDriftRate_{tag}_ChA > {maxdrift:.1f});")
        lines.append(f"bDriftFault_{tag}_B := (rDriftRate_{tag}_ChB > {maxdrift:.1f});")
        lines.append(f"bDriftFault_{tag}_C := (rDriftRate_{tag}_ChC > {maxdrift:.1f});")
        lines.append("")
        lines.append(f"(* 2oo3 Decision Matrix with Bumpless Degradation & Discrepancy Timers *)")
        lines.append(f"IF bAgree_{tag}_AB AND bAgree_{tag}_BC AND bAgree_{tag}_CA THEN")
        lines.append(f"    (* Nominal 2oo3 State: All 3 channels congruent -> Median / Mean of 3 *)")
        lines.append(f"    {voted} := ({valA} + {valB} + {valC}) / 3.0;")
        lines.append(f"    tDiscrep_Timer_{tag}_A := T#0MS;")
        lines.append(f"    tDiscrep_Timer_{tag}_B := T#0MS;")
        lines.append(f"    tDiscrep_Timer_{tag}_C := T#0MS;")
        lines.append(f"    bTMR_{tag}_Degraded_AB := FALSE;")
        lines.append(f"    bTMR_{tag}_Degraded_BC := FALSE;")
        lines.append(f"    bTMR_{tag}_Degraded_CA := FALSE;")
        lines.append(f"    bTMR_{tag}_Tripped := FALSE;")
        lines.append(f"ELSIF bAgree_{tag}_AB AND NOT bAgree_{tag}_BC AND NOT bAgree_{tag}_CA THEN")
        lines.append(f"    (* Channels A & B agree; Channel C deviates *)")
        lines.append(f"    {voted} := ({valA} + {valB}) / 2.0;")
        lines.append(f"    tDiscrep_Timer_{tag}_C := tDiscrep_Timer_{tag}_C + tTaskCycleTime;")
        lines.append(f"    tDiscrep_Timer_{tag}_A := T#0MS;")
        lines.append(f"    tDiscrep_Timer_{tag}_B := T#0MS;")
        lines.append(f"    IF tDiscrep_Timer_{tag}_C >= tTMR_Discrepancy_Limit THEN")
        lines.append(f"        bTMR_{tag}_Degraded_AB := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bAgree_{tag}_BC AND NOT bAgree_{tag}_AB AND NOT bAgree_{tag}_CA THEN")
        lines.append(f"    (* Channels B & C agree; Channel A deviates *)")
        lines.append(f"    {voted} := ({valB} + {valC}) / 2.0;")
        lines.append(f"    tDiscrep_Timer_{tag}_A := tDiscrep_Timer_{tag}_A + tTaskCycleTime;")
        lines.append(f"    tDiscrep_Timer_{tag}_B := T#0MS;")
        lines.append(f"    tDiscrep_Timer_{tag}_C := T#0MS;")
        lines.append(f"    IF tDiscrep_Timer_{tag}_A >= tTMR_Discrepancy_Limit THEN")
        lines.append(f"        bTMR_{tag}_Degraded_BC := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF bAgree_{tag}_CA AND NOT bAgree_{tag}_AB AND NOT bAgree_{tag}_BC THEN")
        lines.append(f"    (* Channels C & A agree; Channel B deviates *)")
        lines.append(f"    {voted} := ({valC} + {valA}) / 2.0;")
        lines.append(f"    tDiscrep_Timer_{tag}_B := tDiscrep_Timer_{tag}_B + tTaskCycleTime;")
        lines.append(f"    tDiscrep_Timer_{tag}_A := T#0MS;")
        lines.append(f"    tDiscrep_Timer_{tag}_C := T#0MS;")
        lines.append(f"    IF tDiscrep_Timer_{tag}_B >= tTMR_Discrepancy_Limit THEN")
        lines.append(f"        bTMR_{tag}_Degraded_CA := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Critical Discrepancy: No two channels agree within tolerance *)")
        lines.append(f"    tDiscrep_Timer_{tag}_A := tDiscrep_Timer_{tag}_A + tTaskCycleTime;")
        lines.append(f"    tDiscrep_Timer_{tag}_B := tDiscrep_Timer_{tag}_B + tTaskCycleTime;")
        lines.append(f"    tDiscrep_Timer_{tag}_C := tDiscrep_Timer_{tag}_C + tTaskCycleTime;")
        lines.append(f"    IF (tDiscrep_Timer_{tag}_A >= tTMR_Discrepancy_Limit) OR")
        lines.append(f"       (tDiscrep_Timer_{tag}_B >= tTMR_Discrepancy_Limit) OR")
        lines.append(f"       (tDiscrep_Timer_{tag}_C >= tTMR_Discrepancy_Limit) THEN")
        lines.append(f"        bTMR_{tag}_Tripped := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Bumpless hold: Maintain previous valid voted output value *)")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

print("build_phase1_tmr defined.")
