"""
part6_isa182_alarms.py
Generates Phase 5:
- ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix (48 Tags: 16 Top + 16 Bot + 16 Process/Safety)
- HH, H, L, LL Trip Points, Deadband Hysteresis, On-Delay Debounce, Latch/Ack, Priority Escalation
"""

def generate_part6() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH HYSTERESIS & DEBOUNCE  *)")
    a("(* ============================================================================ *)")
    a("IF bAlarmAckAll THEN")
    a("    FOR idx_i := 1 TO 48 DO")
    a("        bAlm_Acked[idx_i] := TRUE;")
    a("    END_FOR;")
    a("END_IF;")
    a("")

    # Map all 48 alarm tags to their exact physical process values
    pv_map = []
    for z in range(1, 17):
        zstr = f"{z:02d}"
        pv_map.append((z, f"rZone{zstr}_Top_Filt_degC", f"Zone {zstr} Top Temp [deg C]"))
    for z in range(1, 17):
        zstr = f"{z:02d}"
        pv_map.append((16 + z, f"rZone{zstr}_Bot_Filt_degC", f"Zone {zstr} Bot Temp [deg C]"))
    pv_map.extend([
        (33, "rCool1_AirTemp_degC", "Cooling Zone 1 Temp [deg C]"),
        (34, "rCool2_AirTemp_degC", "Cooling Zone 2 Temp [deg C]"),
        (35, "rVoted_O2_Peak_ppm", "Peak Zone 2oo3 O2 [ppm]"),
        (36, "rVoted_O2_Pre_ppm", "Pre-Reflow 2oo3 O2 [ppm]"),
        (37, "rVoted_N2_Press_Pa", "N2 Supply Pressure [Pa]"),
        (38, "(rMeshBelt_SpeedCmd_mm_s - rBeltSpeedFilt_mm_s)", "Mesh Belt Sync Err [mm/s]"),
        (39, "(rBeltSpeedFilt_mm_s - rLane1SpeedFilt_mm_s)", "Lane 1 Sync Err [mm/s]"),
        (40, "(rLane1SpeedFilt_mm_s - rLane2SpeedFilt_mm_s)", "Lane 2 Sync Err [mm/s]"),
        (41, "rChillerFlow_L_min", "Chiller Water Flow [L/min]"),
        (42, "(rChillerSupplyTemp_degC - rAmbientDewpoint_degC)", "Dewpoint Margin [deg C]"),
        (43, "rFluxCondenserDeltaP_Pa", "Flux Condenser DeltaP [Pa]"),
        (44, "rFluxCondenserTemp_degC", "Flux Trap Temp [deg C]"),
        (45, "rExhaustHeaderPress_Pa", "Exhaust Draft Press [Pa]"),
        (46, "rObs_BoardPeakTemp_degC", "Board Peak Temp [deg C]"),
        (47, "rObs_BoardTAL_s", "Board TAL [s]"),
        (48, "SEL(bSafe_ChainHealthy, 2.0, 0.0)", "Safety Chain Fault [-]"),
    ])

    for idx, pv_expr, desc in pv_map:
        a(f"(* ISA-18.2 Tag {idx:02d}: {desc} *)")
        a(f"rTmpVal := {pv_expr};")
        a(f"IF (rTmpVal >= rAlm_HH_Limit[{idx}]) OR (rTmpVal >= rAlm_H_Limit[{idx}]) OR (rTmpVal <= rAlm_LL_Limit[{idx}]) OR (rTmpVal <= rAlm_L_Limit[{idx}]) THEN")
        a(f"    rAlm_Timer_ms[{idx}] := MIN(60000.0, rAlm_Timer_ms[{idx}] + rCycleTime_ms);")
        a(f"ELSE")
        a(f"    rAlm_Timer_ms[{idx}] := 0.0;")
        a(f"END_IF;")
        a(f"IF rAlm_Timer_ms[{idx}] >= rAlm_OnDelay_ms[{idx}] THEN")
        a(f"    IF rTmpVal >= rAlm_HH_Limit[{idx}] THEN bAlm_HH_Active[{idx}] := TRUE; bAlm_Acked[{idx}] := FALSE; END_IF;")
        a(f"    IF rTmpVal >= rAlm_H_Limit[{idx}] THEN bAlm_H_Active[{idx}] := TRUE; END_IF;")
        a(f"    IF rTmpVal <= rAlm_LL_Limit[{idx}] THEN bAlm_LL_Active[{idx}] := TRUE; bAlm_Acked[{idx}] := FALSE; END_IF;")
        a(f"    IF rTmpVal <= rAlm_L_Limit[{idx}] THEN bAlm_L_Active[{idx}] := TRUE; END_IF;")
        a(f"END_IF;")
        a(f"(* Deadband Hysteresis Recovery *)")
        a(f"IF bAlm_HH_Active[{idx}] AND (rTmpVal < (rAlm_HH_Limit[{idx}] - rAlm_Deadband[{idx}])) AND bAlm_Acked[{idx}] THEN bAlm_HH_Active[{idx}] := FALSE; END_IF;")
        a(f"IF bAlm_H_Active[{idx}] AND (rTmpVal < (rAlm_H_Limit[{idx}] - rAlm_Deadband[{idx}])) THEN bAlm_H_Active[{idx}] := FALSE; END_IF;")
        a(f"IF bAlm_LL_Active[{idx}] AND (rTmpVal > (rAlm_LL_Limit[{idx}] + rAlm_Deadband[{idx}])) AND bAlm_Acked[{idx}] THEN bAlm_LL_Active[{idx}] := FALSE; END_IF;")
        a(f"IF bAlm_L_Active[{idx}] AND (rTmpVal > (rAlm_L_Limit[{idx}] + rAlm_Deadband[{idx}])) THEN bAlm_L_Active[{idx}] := FALSE; END_IF;")
        a("")

    a("(* Aggregate Active ISA-18.2 Alarm Count & Highest Priority Escalation *)")
    a("iActiveAlarmCount     := 0;")
    a("iHighestAlarmPriority := 0;")
    a("FOR idx_i := 1 TO 48 DO")
    a("    IF bAlm_HH_Active[idx_i] OR bAlm_H_Active[idx_i] OR bAlm_L_Active[idx_i] OR bAlm_LL_Active[idx_i] THEN")
    a("        iActiveAlarmCount := iActiveAlarmCount + 1;")
    a("        IF (iHighestAlarmPriority = 0) OR (iAlm_Priority[idx_i] < iHighestAlarmPriority) THEN")
    a("            iHighestAlarmPriority := iAlm_Priority[idx_i];")
    a("        END_IF;")
    a("        (* Priority Escalation if HH/LL unacknowledged during production *)")
    a("        IF (bAlm_HH_Active[idx_i] OR bAlm_LL_Active[idx_i]) AND (NOT bAlm_Acked[idx_i]) AND (iHighestAlarmPriority > 1) THEN")
    a("            iHighestAlarmPriority := 1;")
    a("        END_IF;")
    a("    END_IF;")
    a("END_FOR;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part6()
    print(f"Part 6 length: {len(txt):,} chars")
