"""
Module 2: Phase 1 - Multi-Channel 2oo3 TMR Sensor Voting & 64-Zone Pyrometer Supervision
"""

def _emit_triad(
    tname: str,
    desc: str,
    unit: str,
    in_a: str,
    in_b: str,
    in_c: str,
    min_rng: float,
    max_rng: float,
    disc_tol: float,
    disc_time_ms: float,
    slew_max: float,
    safe_fallback: float,
    is_angular_360: bool = False,
) -> list:
    L = []
    L.append(f"(* --- 2oo3 TMR Triad: {desc} [{unit}] --- *)")
    L.append(f"r{tname}_PrevVoted := r{tname}_Voted;")
    L.append(f"r{tname}_RawA := {in_a};")
    L.append(f"r{tname}_RawB := {in_b};")
    L.append(f"r{tname}_RawC := {in_c};")
    L.append("")
    L.append(f"(* Hardware Range & Wire-Break Supervision [{min_rng} .. {max_rng} {unit}] *)")
    for ch in ("A", "B", "C"):
        L.append(f"IF (r{tname}_Raw{ch} < {min_rng:.2f}) OR (r{tname}_Raw{ch} > {max_rng:.2f}) THEN")
        L.append(f"    b{tname}_Fault{ch} := TRUE;")
        L.append(f"ELSE")
        L.append(f"    (* Check if discrepancy cleared during reset *)")
        L.append(f"    IF bCmd_Clear AND (r{tname}_DiscTimerAB_ms <= 0.0) AND (r{tname}_DiscTimerBC_ms <= 0.0) AND (r{tname}_DiscTimerAC_ms <= 0.0) THEN")
        L.append(f"        b{tname}_Fault{ch} := FALSE;")
        L.append(f"    END_IF;")
        L.append(f"END_IF;")
    L.append("")
    L.append(f"(* Pairwise Discrepancy & Persistent Fault Timers (Tol={disc_tol:.2f} {unit}, Dwell={disc_time_ms:.1f} ms) *)")
    if is_angular_360:
        L.append(f"rTempCalc := ABS(r{tname}_RawA - r{tname}_RawB);")
        L.append(f"IF rTempCalc > 180.0 THEN rTempCalc := 360.0 - rTempCalc; END_IF;")
        L.append(f"IF rTempCalc > {disc_tol:.2f} THEN")
    else:
        L.append(f"IF ABS(r{tname}_RawA - r{tname}_RawB) > {disc_tol:.2f} THEN")
    L.append(f"    r{tname}_DiscTimerAB_ms := r{tname}_DiscTimerAB_ms + rScanTime_ms;")
    L.append(f"ELSE")
    L.append(f"    r{tname}_DiscTimerAB_ms := 0.0;")
    L.append(f"END_IF;")
    if is_angular_360:
        L.append(f"rTempCalc := ABS(r{tname}_RawB - r{tname}_RawC);")
        L.append(f"IF rTempCalc > 180.0 THEN rTempCalc := 360.0 - rTempCalc; END_IF;")
        L.append(f"IF rTempCalc > {disc_tol:.2f} THEN")
    else:
        L.append(f"IF ABS(r{tname}_RawB - r{tname}_RawC) > {disc_tol:.2f} THEN")
    L.append(f"    r{tname}_DiscTimerBC_ms := r{tname}_DiscTimerBC_ms + rScanTime_ms;")
    L.append(f"ELSE")
    L.append(f"    r{tname}_DiscTimerBC_ms := 0.0;")
    L.append(f"END_IF;")
    if is_angular_360:
        L.append(f"rTempCalc := ABS(r{tname}_RawA - r{tname}_RawC);")
        L.append(f"IF rTempCalc > 180.0 THEN rTempCalc := 360.0 - rTempCalc; END_IF;")
        L.append(f"IF rTempCalc > {disc_tol:.2f} THEN")
    else:
        L.append(f"IF ABS(r{tname}_RawA - r{tname}_RawC) > {disc_tol:.2f} THEN")
    L.append(f"    r{tname}_DiscTimerAC_ms := r{tname}_DiscTimerAC_ms + rScanTime_ms;")
    L.append(f"ELSE")
    L.append(f"    r{tname}_DiscTimerAC_ms := 0.0;")
    L.append(f"END_IF;")
    L.append("")
    L.append(f"(* Isolate Outlier Channel When Pairwise Discrepancy Exceeds {disc_time_ms:.1f} ms *)")
    L.append(f"IF (r{tname}_DiscTimerAB_ms >= {disc_time_ms:.1f}) AND (r{tname}_DiscTimerAC_ms >= {disc_time_ms:.1f}) AND (r{tname}_DiscTimerBC_ms < {disc_time_ms:.1f}) THEN")
    L.append(f"    b{tname}_FaultA := TRUE;")
    L.append(f"END_IF;")
    L.append(f"IF (r{tname}_DiscTimerAB_ms >= {disc_time_ms:.1f}) AND (r{tname}_DiscTimerBC_ms >= {disc_time_ms:.1f}) AND (r{tname}_DiscTimerAC_ms < {disc_time_ms:.1f}) THEN")
    L.append(f"    b{tname}_FaultB := TRUE;")
    L.append(f"END_IF;")
    L.append(f"IF (r{tname}_DiscTimerAC_ms >= {disc_time_ms:.1f}) AND (r{tname}_DiscTimerBC_ms >= {disc_time_ms:.1f}) AND (r{tname}_DiscTimerAB_ms < {disc_time_ms:.1f}) THEN")
    L.append(f"    b{tname}_FaultC := TRUE;")
    L.append(f"END_IF;")
    L.append("")
    L.append(f"(* Median-Select 3oo3 & Bumpless Degradation 2oo3 -> 1oo2 -> 1oo1 -> Safe Trip *)")
    L.append(f"IF (NOT b{tname}_FaultA) AND (NOT b{tname}_FaultB) AND (NOT b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 3;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    (* Exact 3-input Median Selection *)")
    L.append(f"    IF ((r{tname}_RawA >= r{tname}_RawB) AND (r{tname}_RawA <= r{tname}_RawC)) OR ((r{tname}_RawA <= r{tname}_RawB) AND (r{tname}_RawA >= r{tname}_RawC)) THEN")
    L.append(f"        rTempCalc := r{tname}_RawA;")
    L.append(f"    ELSIF ((r{tname}_RawB >= r{tname}_RawA) AND (r{tname}_RawB <= r{tname}_RawC)) OR ((r{tname}_RawB <= r{tname}_RawA) AND (r{tname}_RawB >= r{tname}_RawC)) THEN")
    L.append(f"        rTempCalc := r{tname}_RawB;")
    L.append(f"    ELSE")
    L.append(f"        rTempCalc := r{tname}_RawC;")
    L.append(f"    END_IF;")
    L.append(f"ELSIF (b{tname}_FaultA) AND (NOT b{tname}_FaultB) AND (NOT b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 2;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    rTempCalc := 0.5 * (r{tname}_RawB + r{tname}_RawC);")
    L.append(f"ELSIF (NOT b{tname}_FaultA) AND (b{tname}_FaultB) AND (NOT b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 2;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    rTempCalc := 0.5 * (r{tname}_RawA + r{tname}_RawC);")
    L.append(f"ELSIF (NOT b{tname}_FaultA) AND (NOT b{tname}_FaultB) AND (b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 2;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    rTempCalc := 0.5 * (r{tname}_RawA + r{tname}_RawB);")
    L.append(f"ELSIF (NOT b{tname}_FaultA) AND (b{tname}_FaultB) AND (b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 1;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    rTempCalc := r{tname}_RawA;")
    L.append(f"ELSIF (b{tname}_FaultA) AND (NOT b{tname}_FaultB) AND (b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 1;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    rTempCalc := r{tname}_RawB;")
    L.append(f"ELSIF (b{tname}_FaultA) AND (b{tname}_FaultB) AND (NOT b{tname}_FaultC) THEN")
    L.append(f"    i{tname}_VoteMode := 1;")
    L.append(f"    b{tname}_TripAllFault := FALSE;")
    L.append(f"    rTempCalc := r{tname}_RawC;")
    L.append(f"ELSE")
    L.append(f"    i{tname}_VoteMode := 0;")
    L.append(f"    b{tname}_TripAllFault := TRUE;")
    L.append(f"    rTempCalc := {safe_fallback:.2f};")
    L.append(f"END_IF;")
    L.append("")
    L.append(f"(* Bumpless Transfer Slew-Rate Limiting [{slew_max:.2f} {unit}/scan] *)")
    if is_angular_360:
        L.append(f"r{tname}_Voted := rTempCalc;")
    else:
        L.append(f"IF (rTempCalc - r{tname}_PrevVoted) > {slew_max:.2f} THEN")
        L.append(f"    r{tname}_Voted := r{tname}_PrevVoted + {slew_max:.2f};")
        L.append(f"ELSIF (rTempCalc - r{tname}_PrevVoted) < -{slew_max:.2f} THEN")
        L.append(f"    r{tname}_Voted := r{tname}_PrevVoted - {slew_max:.2f};")
        L.append(f"ELSE")
        L.append(f"    r{tname}_Voted := rTempCalc;")
        L.append(f"END_IF;")
    L.append("")
    return L


def generate_p2() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* EXECUTION BODY START — DETERMINISTIC 2 ms SCAN CYCLE                         *)")
    L.append("(* ============================================================================ *)")
    L.append("diScanCounter := diScanCounter + 1;")
    L.append("IF rScanTime_ms < 0.5 THEN")
    L.append("    rDt_s := 0.002;")
    L.append("ELSE")
    L.append("    rDt_s := rScanTime_ms * 0.001;")
    L.append("END_IF;")
    L.append("")
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & 64-ZONE IR SUPERVISION       *)")
    L.append("(* ============================================================================ *)")
    L.extend(_emit_triad(
        "T1_Air", "Station 2 6-bar Compressed Air Forming Supply", "bar",
        "rIn_AirPress_ChA_bar", "rIn_AirPress_ChB_bar", "rIn_AirPress_ChC_bar",
        0.0, 8.5, 0.25, 100.0, 0.35, 0.0
    ))
    L.extend(_emit_triad(
        "T2_Vac", "Station 2 Vacuum Manifold Absolute Pressure", "mbar",
        "rIn_VacPress_ChA_mbar", "rIn_VacPress_ChB_mbar", "rIn_VacPress_ChC_mbar",
        5.0, 1050.0, 25.0, 120.0, 45.0, 1013.25
    ))
    L.extend(_emit_triad(
        "T3_Clamp", "Station 2 350 kN Toggle Clamping Tie-Bar Force", "kN",
        "rIn_ClampForce_ChA_kN", "rIn_ClampForce_ChB_kN", "rIn_ClampForce_ChC_kN",
        -10.0, 400.0, 12.0, 80.0, 25.0, 0.0
    ))
    L.extend(_emit_triad(
        "T4_Temp", "Station 1 Exit Master Sheet Pyrometer Bus", "deg C",
        "rIn_ExitTemp_ChA_degC", "rIn_ExitTemp_ChB_degC", "rIn_ExitTemp_ChC_degC",
        20.0, 320.0, 4.5, 200.0, 3.0, 25.0
    ))
    L.extend(_emit_triad(
        "T5_Turret", "Rotary Turret Master Index Angle Encoder", "deg",
        "rIn_TurretAngle_ChA_deg", "rIn_TurretAngle_ChB_deg", "rIn_TurretAngle_ChC_deg",
        0.0, 360.0, 1.2, 40.0, 12.0, 0.0, is_angular_360=True
    ))
    L.extend(_emit_triad(
        "T6_Trim", "Station 3 Rotary Steel-Rule Trim Press Force", "kN",
        "rIn_TrimForce_ChA_kN", "rIn_TrimForce_ChB_kN", "rIn_TrimForce_ChC_kN",
        -5.0, 180.0, 6.0, 60.0, 15.0, 0.0
    ))

    # Explicit unrolled 64-zone pyrometer filtering & element supervision (8 banks x 8 zones)
    L.append("(* --- Station 1: 64-Zone Ceramic IR Pyrometer Filtering & Element Diagnostics --- *)")
    L.append("iIR_FaultZoneCount := 0;")
    for bank in range(1, 9):
        L.append(f"(* Bank {bank}: Zones {(bank-1)*8 + 1} .. {bank*8} [deg C, A] *)")
        L.append(f"rIR_BankMeanTemp_degC[{bank}] := 0.0;")
        for offset in range(1, 9):
            z = (bank - 1) * 8 + offset
            L.append(f"abIR_ZonePyroFault[{z}] := (arIR_Pyrometer_degC[{z}] < 15.0) OR (arIR_Pyrometer_degC[{z}] > 380.0);")
            L.append(f"IF NOT abIR_ZonePyroFault[{z}] THEN")
            L.append(f"    arIR_ZoneFiltTemp_degC[{z}] := (0.85*arIR_ZoneFiltTemp_degC[{z}]) + (0.15*arIR_Pyrometer_degC[{z}]);")
            L.append(f"END_IF;")
            L.append(f"abIR_ZoneOpenFault[{z}] := (arOut_IR_HeaterDuty_pct[{z}] > 50.0) AND (arIR_HeaterCurrent_A[{z}] < 0.40);")
            L.append(f"abIR_ZoneShortFault[{z}] := (arOut_IR_HeaterDuty_pct[{z}] < 2.0) AND (arIR_HeaterCurrent_A[{z}] > 1.80);")
            L.append(f"IF abIR_ZonePyroFault[{z}] OR abIR_ZoneOpenFault[{z}] OR abIR_ZoneShortFault[{z}] THEN iIR_FaultZoneCount := iIR_FaultZoneCount + 1; END_IF;")
            L.append(f"rIR_BankMeanTemp_degC[{bank}] := rIR_BankMeanTemp_degC[{bank}] + arIR_ZoneFiltTemp_degC[{z}];")
        L.append(f"rIR_BankMeanTemp_degC[{bank}] := rIR_BankMeanTemp_degC[{bank}] * 0.125;")
        L.append("")

    return "\n".join(L)
