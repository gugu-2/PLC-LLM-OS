#!/usr/bin/env python3
"""Part 2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting
"""

def generate_p2_tmr() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS       *)")
    lines.append("(*   4 Redundant Sensor Triads: Shaft Torque, Lube Oil Press, Stator Temp, Axle Speed *)")
    lines.append("(*   Architectural Modes: 2oo3 Normal -> 2oo2 Degraded -> 1oo1 Degraded -> Fail-Safe *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")

    triads = [
        (1, "High-Speed Dynamic Shaft Flange Torque [Nm]",
            "rTorqueTriad_ChA_Nm", "rTorqueTriad_ChB_Nm", "rTorqueTriad_ChC_Nm",
            "bTorqueTriad_ChA_Healthy", "bTorqueTriad_ChB_Healthy", "bTorqueTriad_ChC_Healthy",
            "rVotedTorque_Nm", "12.0", "80.0", "Nm", "-400.0", "400.0", "50.0"),
        (2, "Gearbox Lubrication Gallery Oil Pressure [bar]",
            "rOilPressTriad_ChA_bar", "rOilPressTriad_ChB_bar", "rOilPressTriad_ChC_bar",
            "bOilPressTriad_ChA_Healthy", "bOilPressTriad_ChB_Healthy", "bOilPressTriad_ChC_Healthy",
            "rVotedOilPress_bar", "0.45", "100.0", "bar", "0.0", "16.0", "1.5"),
        (3, "Stator Housing Core Internal Temperature [deg C]",
            "rStatorTempTriad_ChA_degC", "rStatorTempTriad_ChB_degC", "rStatorTempTriad_ChC_degC",
            "bStatorTempTriad_ChA_Healthy", "bStatorTempTriad_ChB_Healthy", "bStatorTempTriad_ChC_Healthy",
            "rVotedStatorTemp_degC", "3.5", "200.0", "deg C", "10.0", "165.0", "5.0"),
        (4, "Differential Output Axle Rotational Speed [rpm]",
            "rAxleSpeedTriad_ChA_RPM", "rAxleSpeedTriad_ChB_RPM", "rAxleSpeedTriad_ChC_RPM",
            "bAxleSpeedTriad_ChA_Healthy", "bAxleSpeedTriad_ChB_Healthy", "bAxleSpeedTriad_ChC_Healthy",
            "rVotedAxleSpeed_RPM", "40.0", "60.0", "rpm", "0.0", "2800.0", "300.0")
    ]

    for tid, name, chA, chB, chC, hA, hB, hC, outVar, tol, maxDisp, unit, minVal, maxVal, maxSlew in triads:
        lines.append(f"(* ---------------------------------------------------------------------------- *)")
        lines.append(f"(* Triad #{tid}: {name} *)")
        lines.append(f"(* ---------------------------------------------------------------------------- *)")
        lines.append(f"arrTmrRaw[{tid}, 1] := {chA};")
        lines.append(f"arrTmrRaw[{tid}, 2] := {chB};")
        lines.append(f"arrTmrRaw[{tid}, 3] := {chC};")
        lines.append(f"arrTmrHealth[{tid}, 1] := {hA};")
        lines.append(f"arrTmrHealth[{tid}, 2] := {hB};")
        lines.append(f"arrTmrHealth[{tid}, 3] := {hC};")
        lines.append(f"arrTmrDevTol[{tid}] := {tol};")
        lines.append(f"arrTmrMaxDiscrep_ms[{tid}] := {maxDisp};")
        lines.append("")

        lines.append(f"(* Sensor Integrity Verification & Range Clamping [{unit}] *)")
        lines.append(f"IF (arrTmrRaw[{tid}, 1] < {minVal}) OR (arrTmrRaw[{tid}, 1] > {maxVal}) THEN")
        lines.append(f"    arrTmrHealth[{tid}, 1] := FALSE; (* Channel A out of physical range [{unit}] *)")
        lines.append(f"END_IF;")
        lines.append(f"IF (arrTmrRaw[{tid}, 2] < {minVal}) OR (arrTmrRaw[{tid}, 2] > {maxVal}) THEN")
        lines.append(f"    arrTmrHealth[{tid}, 2] := FALSE; (* Channel B out of physical range [{unit}] *)")
        lines.append(f"END_IF;")
        lines.append(f"IF (arrTmrRaw[{tid}, 3] < {minVal}) OR (arrTmrRaw[{tid}, 3] > {maxVal}) THEN")
        lines.append(f"    arrTmrHealth[{tid}, 3] := FALSE; (* Channel C out of physical range [{unit}] *)")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Cross-Channel Deviation Discrepancy Monitoring *)")
        lines.append(f"rDiffA := ABS(arrTmrRaw[{tid}, 1] - arrTmrRaw[{tid}, 2]);")
        lines.append(f"rDiffB := ABS(arrTmrRaw[{tid}, 2] - arrTmrRaw[{tid}, 3]);")
        lines.append(f"rDiffC := ABS(arrTmrRaw[{tid}, 3] - arrTmrRaw[{tid}, 1]);")
        lines.append("")

        lines.append(f"IF arrTmrHealth[{tid}, 1] AND arrTmrHealth[{tid}, 2] AND arrTmrHealth[{tid}, 3] THEN")
        lines.append(f"    (* All 3 channels electrically healthy - evaluate deviation discrepancies *)")
        lines.append(f"    IF (rDiffA > arrTmrDevTol[{tid}]) OR (rDiffB > arrTmrDevTol[{tid}]) OR (rDiffC > arrTmrDevTol[{tid}]) THEN")
        lines.append(f"        arrTmrDiscrepTimer_ms[{tid}] := arrTmrDiscrepTimer_ms[{tid}] + rCycleTime_ms;")
        lines.append(f"        IF arrTmrDiscrepTimer_ms[{tid}] >= arrTmrMaxDiscrep_ms[{tid}] THEN")
        lines.append(f"            (* Identify divergent channel using majority consensus *)")
        lines.append(f"            IF (rDiffA > arrTmrDevTol[{tid}]) AND (rDiffC > arrTmrDevTol[{tid}]) THEN")
        lines.append(f"                arrTmrHealth[{tid}, 1] := FALSE; (* Channel A isolated as divergent *)")
        lines.append(f"            ELSIF (rDiffA > arrTmrDevTol[{tid}]) AND (rDiffB > arrTmrDevTol[{tid}]) THEN")
        lines.append(f"                arrTmrHealth[{tid}, 2] := FALSE; (* Channel B isolated as divergent *)")
        lines.append(f"            ELSIF (rDiffB > arrTmrDevTol[{tid}]) AND (rDiffC > arrTmrDevTol[{tid}]) THEN")
        lines.append(f"                arrTmrHealth[{tid}, 3] := FALSE; (* Channel C isolated as divergent *)")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSE")
        lines.append(f"        arrTmrDiscrepTimer_ms[{tid}] := 0.0;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    arrTmrDiscrepTimer_ms[{tid}] := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Deterministic TMR Voting Logic with Bumpless Degradation *)")
        lines.append(f"IF arrTmrHealth[{tid}, 1] AND arrTmrHealth[{tid}, 2] AND arrTmrHealth[{tid}, 3] THEN")
        lines.append(f"    (* Mode 3: 2oo3 Triple Modular Redundancy Median Voting *)")
        lines.append(f"    arrTmrMode[{tid}] := 3;")
        lines.append(f"    arrTmrDegraded[{tid}] := FALSE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    IF ((arrTmrRaw[{tid}, 1] >= arrTmrRaw[{tid}, 2]) AND (arrTmrRaw[{tid}, 1] <= arrTmrRaw[{tid}, 3])) OR")
        lines.append(f"       ((arrTmrRaw[{tid}, 1] >= arrTmrRaw[{tid}, 3]) AND (arrTmrRaw[{tid}, 1] <= arrTmrRaw[{tid}, 2])) THEN")
        lines.append(f"        arrTmrVoted[{tid}] := arrTmrRaw[{tid}, 1]; (* Channel A is median *)")
        lines.append(f"    ELSIF ((arrTmrRaw[{tid}, 2] >= arrTmrRaw[{tid}, 1]) AND (arrTmrRaw[{tid}, 2] <= arrTmrRaw[{tid}, 3])) OR")
        lines.append(f"          ((arrTmrRaw[{tid}, 2] >= arrTmrRaw[{tid}, 3]) AND (arrTmrRaw[{tid}, 2] <= arrTmrRaw[{tid}, 1])) THEN")
        lines.append(f"        arrTmrVoted[{tid}] := arrTmrRaw[{tid}, 2]; (* Channel B is median *)")
        lines.append(f"    ELSE")
        lines.append(f"        arrTmrVoted[{tid}] := arrTmrRaw[{tid}, 3]; (* Channel C is median *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF arrTmrHealth[{tid}, 1] AND arrTmrHealth[{tid}, 2] THEN")
        lines.append(f"    (* Mode 2: 2oo2 Dual Redundancy (Channel C Failed) *)")
        lines.append(f"    arrTmrMode[{tid}] := 2;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    arrTmrVoted[{tid}] := 0.5 * (arrTmrRaw[{tid}, 1] + arrTmrRaw[{tid}, 2]);")
        lines.append(f"ELSIF arrTmrHealth[{tid}, 2] AND arrTmrHealth[{tid}, 3] THEN")
        lines.append(f"    (* Mode 2: 2oo2 Dual Redundancy (Channel A Failed) *)")
        lines.append(f"    arrTmrMode[{tid}] := 2;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    arrTmrVoted[{tid}] := 0.5 * (arrTmrRaw[{tid}, 2] + arrTmrRaw[{tid}, 3]);")
        lines.append(f"ELSIF arrTmrHealth[{tid}, 1] AND arrTmrHealth[{tid}, 3] THEN")
        lines.append(f"    (* Mode 2: 2oo2 Dual Redundancy (Channel B Failed) *)")
        lines.append(f"    arrTmrMode[{tid}] := 2;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    arrTmrVoted[{tid}] := 0.5 * (arrTmrRaw[{tid}, 1] + arrTmrRaw[{tid}, 3]);")
        lines.append(f"ELSIF arrTmrHealth[{tid}, 1] THEN")
        lines.append(f"    (* Mode 1: 1oo1 Simplex Degraded (Only Channel A Healthy) *)")
        lines.append(f"    arrTmrMode[{tid}] := 1;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    arrTmrVoted[{tid}] := arrTmrRaw[{tid}, 1];")
        lines.append(f"ELSIF arrTmrHealth[{tid}, 2] THEN")
        lines.append(f"    (* Mode 1: 1oo1 Simplex Degraded (Only Channel B Healthy) *)")
        lines.append(f"    arrTmrMode[{tid}] := 1;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    arrTmrVoted[{tid}] := arrTmrRaw[{tid}, 2];")
        lines.append(f"ELSIF arrTmrHealth[{tid}, 3] THEN")
        lines.append(f"    (* Mode 1: 1oo1 Simplex Degraded (Only Channel C Healthy) *)")
        lines.append(f"    arrTmrMode[{tid}] := 1;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := FALSE;")
        lines.append(f"    arrTmrVoted[{tid}] := arrTmrRaw[{tid}, 3];")
        lines.append(f"ELSE")
        lines.append(f"    (* Mode 0: All 3 Channels Defective - Fail-Safe Default Latch *)")
        lines.append(f"    arrTmrMode[{tid}] := 0;")
        lines.append(f"    arrTmrDegraded[{tid}] := TRUE;")
        lines.append(f"    arrTmrFault[{tid}] := TRUE;")
        lines.append(f"    arrTmrVoted[{tid}] := {minVal}; (* Clamped to fail-safe minimum [{unit}] *)")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Bumpless Slew Rate Limiter on Voted Signal [{unit}] *)")
        lines.append(f"rTmp1 := arrTmrVoted[{tid}] - {outVar};")
        lines.append(f"IF rTmp1 > ({maxSlew} * rCycleTime_ms * 0.001) THEN")
        lines.append(f"    {outVar} := {outVar} + ({maxSlew} * rCycleTime_ms * 0.001);")
        lines.append(f"ELSIF rTmp1 < -({maxSlew} * rCycleTime_ms * 0.001) THEN")
        lines.append(f"    {outVar} := {outVar} - ({maxSlew} * rCycleTime_ms * 0.001);")
        lines.append(f"ELSE")
        lines.append(f"    {outVar} := arrTmrVoted[{tid}];")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_p2_tmr()
    print(f"Generated p2_tmr: {len(content):,} characters")
