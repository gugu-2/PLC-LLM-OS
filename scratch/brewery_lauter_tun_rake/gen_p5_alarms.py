# scratch/brewery_lauter_tun_rake/gen_p5_alarms.py
"""
Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix
System: Heavy Industrial Commercial Brewhouse 12-Meter Diameter Lauter Tun
Architecture: 32 Distinct Alarm Points (HH, H, L, LL) with Debounce, Deadband Hysteresis,
              Priority Escalation, and Bit-Packed Alarm Words (dwAlarmWord1, dwAlarmWord2)
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & BIT-PACKING                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* Alarm Priority Levels: 1=Low (Advisory), 2=Medium, 3=High, 4=Emergency (Interlock Trip)                              *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 32 Alarms configuration:
    # (id, name, desc, signal, op, trip_limit, deadband, debounce_ms, priority)
    alarms_cfg = [
        (1, "DiffPress_HH", "False bottom bed differential pressure critical high-high trip", "rVotedDiffPress_Mbar", ">", "rMaxAllowedBedDiffPressMbar", 10.0, 200.0, 4),
        (2, "DiffPress_H", "False bottom bed differential pressure high warning (compaction risk)", "rVotedDiffPress_Mbar", ">", "rRecipeMaxDifferentialPressMbar", 8.0, 500.0, 3),
        (3, "DiffPress_LL", "False bottom differential pressure low-low void / bed channeling", "rVotedDiffPress_Mbar", "<", "2.5", 1.5, 2000.0, 2),
        (4, "SpargeTemp_HH", "Sparging liquor temperature critical high-high (tannin risk)", "rVotedSpargeTemp_DegC", ">", "80.5", 0.6, 1000.0, 3),
        (5, "SpargeTemp_LL", "Sparging liquor temperature low-low (viscosity increase risk)", "rVotedSpargeTemp_DegC", "<", "73.5", 0.8, 1500.0, 2),
        (6, "SpargeTemp_H", "Sparging liquor temperature high warning", "rVotedSpargeTemp_DegC", ">", "(rRecipeSpargeTempSP_DegC + 1.2)", 0.4, 1000.0, 2),
        (7, "SpargeTemp_L", "Sparging liquor temperature low warning", "rVotedSpargeTemp_DegC", "<", "(rRecipeSpargeTempSP_DegC - 1.5)", 0.4, 1000.0, 2),
        (8, "Turbidity_HH", "Wort run-off optical turbidity critical high-high breakthrough", "rVotedTurbidity_EBC", ">", "45.0", 5.0, 600.0, 4),
        (9, "Turbidity_H", "Wort run-off optical turbidity high (revert to Vorlauf)", "rVotedTurbidity_EBC", ">", "18.0", 3.0, 1200.0, 3),
        (10, "RunoffFlow_HH", "Main wort run-off volumetric flow rate critical high-high", "rVotedRunoffFlow_HLH", ">", "720.0", 25.0, 800.0, 3),
        (11, "RunoffFlow_LL", "Main wort run-off flow rate low-low during active suction", "rVotedRunoffFlow_HLH", "<", "35.0", 10.0, 3000.0, 2),
        (12, "RakeHydraulicPress_HH", "Hydraulic rake lifting cylinder pressure critical high-high (mechanical jam)", "rVotedHydraulicPress_Bar", ">", "rMaxRakeHydraulicPressBar", 10.0, 300.0, 4),
        (13, "RakeHydraulicPress_H", "Hydraulic rake lifting cylinder pressure high drag warning", "rVotedHydraulicPress_Bar", ">", "(rMaxRakeHydraulicPressBar * 0.85)", 8.0, 800.0, 3),
        (14, "RakeDriveTorque_HH", "Rake planetary gearbox rotational drive torque critical high-high", "rRakeDriveTorque_Nm", ">", "18500.0", 1200.0, 400.0, 4),
        (15, "RakeDriveTorque_H", "Rake planetary gearbox rotational drive torque high warning", "rRakeDriveTorque_Nm", ">", "14200.0", 800.0, 1000.0, 3),
        (16, "RakeHeight_LL", "Rake vertical stroke low-low floor collision envelope trip", "rVotedRakeHeight_Mm", "<", "rMinRakeSafetyFloorMm", 3.0, 100.0, 4),
        (17, "RakeHeight_HH", "Rake vertical stroke upper mechanical over-travel trip", "rVotedRakeHeight_Mm", ">", "rMaxRakeHeightMm", 5.0, 200.0, 3),
        (18, "GrantLevel_HH", "Gravity grant receiver buffer tank level high-high overflow", "rGrantSiphonLevel_Mm", ">", "920.0", 40.0, 1000.0, 3),
        (19, "GrantLevel_LL", "Gravity grant receiver buffer tank level low-low air suction", "rGrantSiphonLevel_Mm", "<", "85.0", 25.0, 1200.0, 3),
        (20, "SuctionPressure_LL", "Wort run-off pump suction pressure critical low vacuum collapse", "rGrantSuctionPressure_Bar", "<", "-0.38", 0.05, 400.0, 4),
        (21, "SpargeSupplyPress_LL", "Sparging water supply header pressure low-low", "rSpargeSupplyPressure_Bar", "<", "1.80", 0.30, 2000.0, 2),
        (22, "Ring1_DiffPress_Imbalance", "Ring 1 inner manifold radial differential pressure imbalance", "ABS(rZoneDiffPress_Mbar_1 - rRing1_AvgDiffPress_Mbar)", ">", "32.0", 6.0, 2500.0, 2),
        (23, "Ring2_DiffPress_Imbalance", "Ring 2 mid manifold radial differential pressure imbalance", "ABS(rZoneDiffPress_Mbar_7 - rRing2_AvgDiffPress_Mbar)", ">", "32.0", 6.0, 2500.0, 2),
        (24, "Ring3_DiffPress_Imbalance", "Ring 3 outer manifold radial differential pressure imbalance", "ABS(rZoneDiffPress_Mbar_14 - rRing3_AvgDiffPress_Mbar)", ">", "32.0", 6.0, 2500.0, 2),
        (25, "PlowDoor1_Fault", "Spent grain discharge chute door 1 actuator position discrepancy", "0.0", ">", "1.0", 0.0, 5000.0, 3),
        (26, "PlowDoor2_Fault", "Spent grain discharge chute door 2 actuator position discrepancy", "0.0", ">", "1.0", 0.0, 5000.0, 3),
        (27, "HPU_OilTemp_HH", "Hydraulic power unit oil temperature high-high thermal overload", "rHydraulicHPU_OilTemp_DegC", ">", "68.0", 3.0, 2000.0, 3),
        (28, "HPU_OilPressure_LL", "Hydraulic power unit main pump pressure low-low hydraulic loss", "rHydraulicHPU_OilPressure_Bar", "<", "85.0", 8.0, 1000.0, 3),
        (29, "TMR_Discrepancy_Latched", "2oo3 TMR sensor triad persistent discrepancy fault", "0.0", ">", "1.0", 0.0, 500.0, 2),
        (30, "LauterCycleDuration_Timeout", "Lautering total batch cycle duration high warning (> 140 min)", "rLauteringDurationMinutes", ">", "140.0", 5.0, 5000.0, 2),
        (31, "SafetyInterlock_Tripped", "ISO 13849-1 Cat 4 PL e dual-channel safety system trip active", "0.0", ">", "1.0", 0.0, 50.0, 4),
        (32, "CIP_ChemicalHeader_Active", "CIP chemical supply header energized during lautering mode", "0.0", ">", "1.0", 0.0, 100.0, 4)
    ]

    for alm_id, name, desc, sig, op, limit, deadband, debounce, prio in alarms_cfg:
        a(f"(* --- Alarm {alm_id:02d}: {name} (Priority {prio}) --- *)")
        a(f"(* Description: {desc} *)")
        a(f"iAlarmPriority_{alm_id} := {prio};")

        # Custom logic for special alarms:
        if alm_id == 25:
            cond = "(bSpentGrainPlowDoor1_Cmd AND NOT bSafetyPlowGateInterlock_ChA)"
        elif alm_id == 26:
            cond = "(bSpentGrainPlowDoor2_Cmd AND NOT bSafetyPlowGateInterlock_ChB)"
        elif alm_id == 29:
            cond = "(bTMR_DiffPress_Discrepancy_AB OR bTMR_DiffPress_Discrepancy_BC OR bTMR_Turbidity_Discrepancy_AB OR bTMR_SpargeTemp_Discrepancy_AB)"
        elif alm_id == 31:
            cond = "(NOT bSafetySystemHealthy OR bEmergencyStopTripped)"
        elif alm_id == 32:
            cond = "(bCIPSupplyHeaderReady AND (iPackMLState = 6) AND NOT bLauterCIPModeSelect)"
        else:
            if op == ">":
                cond = f"({sig} > {limit})"
            else:
                cond = f"({sig} < {limit})"

        a(f"IF {cond} THEN")
        a(f"    tAlarmDebounceMs_{alm_id} := tAlarmDebounceMs_{alm_id} + rPLCScanCycleTimeMs;")
        a(f"    IF (tAlarmDebounceMs_{alm_id} >= {debounce:.1f}) THEN")
        a(f"        bAlarmActive_{alm_id} := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        if op == ">" and isinstance(limit, str) and not "(" in limit and not "r" in limit:
            clr_cond = f"({sig} < ({limit} - {deadband:.1f}))"
        elif op == "<" and isinstance(limit, str) and not "(" in limit and not "r" in limit:
            clr_cond = f"({sig} > ({limit} + {deadband:.1f}))"
        else:
            clr_cond = "TRUE"
        a(f"    tAlarmDebounceMs_{alm_id} := MAX(0.0, tAlarmDebounceMs_{alm_id} - (rPLCScanCycleTimeMs * 0.5));")
        a(f"    IF {clr_cond} THEN")
        a(f"        bAlarmActive_{alm_id} := FALSE;")
        a(f"        bAlarmAck_{alm_id} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"IF bLauterAlarmAckPB AND bAlarmActive_{alm_id} THEN")
        a(f"    bAlarmAck_{alm_id} := TRUE;")
        a(f"END_IF;")
        a("")

    a("(* -------------------------------------------------------------------------------------------------------------------- *)")
    a("(* BIT-PACKING 32 ALARMS INTO 32-BIT SCADA / DCS REGISTERS (dwAlarmWord1, dwAlarmWord2)                                 *)")
    a("(* -------------------------------------------------------------------------------------------------------------------- *)")
    a("dwAlarmWord1 := 16#00000000;")
    a("dwAlarmAckWord1 := 16#00000000;")
    for i in range(1, 17):
        bit_shift = i - 1
        a(f"IF bAlarmActive_{i} THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, {bit_shift}); END_IF;")
        a(f"IF bAlarmAck_{i} THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, {bit_shift}); END_IF;")
    a("")

    a("dwAlarmWord2 := 16#00000000;")
    a("dwAlarmAckWord2 := 16#00000000;")
    for i in range(17, 33):
        bit_shift = i - 17
        a(f"IF bAlarmActive_{i} THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, {bit_shift}); END_IF;")
        a(f"IF bAlarmAck_{i} THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, {bit_shift}); END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_alarms()
    print(f"gen_p5_alarms generated: {len(txt):,} characters, {len(txt.splitlines()):,} lines")
