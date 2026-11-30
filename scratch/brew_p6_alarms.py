#!/usr/bin/env python3
"""
scratch/brew_p6_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
for FB_FoodBev_Brewery_MashLauterTun_WortClarification.
Features 16 distinct process alarms across HH, H, L, LL, and diagnostic tiers:
- First-out alarm capture
- Debounce time filtering
- Hysteresis deadband suppression of chattering
- Manual operator acknowledge & unlatch
"""

def generate_alarm_block(tag, desc, cond_expr, clear_expr, debounce_ms, alm_id_hex, is_critical):
    lines = []
    lines.append(f"    (* ----------------------------------------------------------------------------------------- *)")
    lines.append(f"    (* ALARM TAG: {tag} â€” {desc} *)")
    lines.append(f"    (* ----------------------------------------------------------------------------------------- *)")
    lines.append(f"    IF {cond_expr} THEN")
    lines.append(f"        IF udiAlmDebounce_{tag}_ms < 60000 THEN")
    lines.append(f"            udiAlmDebounce_{tag}_ms := udiAlmDebounce_{tag}_ms + 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF {clear_expr} THEN")
    lines.append(f"        IF udiAlmDebounce_{tag}_ms > 0 THEN")
    lines.append(f"            udiAlmDebounce_{tag}_ms := udiAlmDebounce_{tag}_ms - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    IF udiAlmDebounce_{tag}_ms >= {debounce_ms} THEN")
    lines.append(f"        bAlmActive_{tag} := TRUE;")
    lines.append(f"        bAlmLatched_{tag} := TRUE;")
    lines.append(f"        IF dwFirstOutCaptureID = 16#00000000 THEN")
    lines.append(f"            dwFirstOutCaptureID := {alm_id_hex}; (* First-out timestamped ID *)")
    lines.append(f"        END_IF;")
    if is_critical:
        lines.append(f"        (* Critical trip action *)")
        lines.append(f"        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN")
        lines.append(f"            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)")
        lines.append(f"        END_IF;")
    lines.append(f"    ELSIF {clear_expr} THEN")
    lines.append(f"        bAlmActive_{tag} := FALSE;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Operator Alarm Acknowledgment & Reset Logic *)")
    lines.append(f"    IF bAckAlarms AND (NOT bAlmActive_{tag}) THEN")
    lines.append(f"        bAlmLatched_{tag} := FALSE;")
    lines.append(f"        IF dwFirstOutCaptureID = {alm_id_hex} THEN")
    lines.append(f"            dwFirstOutCaptureID := 16#00000000;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")
    return lines

def generate_phase5_alarms():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & FIRST-OUT            *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("(* Evaluates 16 independent process conditions with configurable deadbands and debounce timers:      *)")
    lines.append("(*  1. Bed Differential Pressure High-High Trip (dP > 45.0 mbar)                                    *)")
    lines.append("(*  2. Bed Differential Pressure High Warning (dP > 35.0 mbar)                                      *)")
    lines.append("(*  3. Clarified Wort Turbidity High-High Divert (Turb > 50.0 EBC)                                  *)")
    lines.append("(*  4. Clarified Wort Turbidity High Warning (Turb > 25.0 EBC)                                      *)")
    lines.append("(*  5. Sparging Water Temperature High-High Tannin Trip (T > 80.5 deg C)                            *)")
    lines.append("(*  6. Sparging Water Temperature Low-Low Viscosity Alarm (T < 74.0 deg C)                          *)")
    lines.append("(*  7. Lauter Rake Machine Drive Torque High-High Anti-Torque Trip (Torque > 450.0 Nm)              *)")
    lines.append("(*  8. Lauter Rake Machine Drive Torque High Warning (Torque > 380.0 Nm)                             *)")
    lines.append("(*  9. Mash Infeed Transfer Pump High-High Cavitation Trip (Torque > 125.0 Nm)                      *)")
    lines.append("(* 10. Clarified Wort Runoff Pump Low-Low Dry-Run Flow (Flow < 15.0 hl/h)                           *)")
    lines.append("(* 11. Spent Grain Bottom Sluicing Door Seal Pressure Loss / Leak                                   *)")
    lines.append("(* 12. False Bottom Wedge Wire Screen Severe Blindage (Permeability < 0.25 Darcy)                    *)")
    lines.append("(* 13. Wort Boil Kettle Overfill Permissive Lost Risk                                               *)")
    lines.append("(* 14. Spent Grain Downstream Storage Silo High Level (Level > 95.0 %)                              *)")
    lines.append("(* 15. Multi-Channel TMR Sensor Triad Discrepancy Fault                                              *)")
    lines.append("(* 16. ISO 13849-1 Category 4 PL e Safety Loop Trip                                                 *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")

    # 1. dP HH
    lines.extend(generate_alarm_block(
        tag="Bed_DP_HH",
        desc="Grain Bed Differential Pressure High-High Emergency Trip",
        cond_expr="rVoted_Bed_DiffPress_mbar >= rAlmSP_Bed_DiffPress_HH_mbar",
        clear_expr="rVoted_Bed_DiffPress_mbar < (rAlmSP_Bed_DiffPress_HH_mbar - rAlmDB_Bed_DiffPress_mbar)",
        debounce_ms=500,
        alm_id_hex="16#00010001",
        is_critical=True
    ))

    # 2. dP H
    lines.extend(generate_alarm_block(
        tag="Bed_DP_H",
        desc="Grain Bed Differential Pressure High Warning",
        cond_expr="rVoted_Bed_DiffPress_mbar >= rAlmSP_Bed_DiffPress_H_mbar",
        clear_expr="rVoted_Bed_DiffPress_mbar < (rAlmSP_Bed_DiffPress_H_mbar - rAlmDB_Bed_DiffPress_mbar)",
        debounce_ms=1500,
        alm_id_hex="16#00020002",
        is_critical=False
    ))

    # 3. Turbidity HH
    lines.extend(generate_alarm_block(
        tag="Turb_HH",
        desc="Wort Optical Turbidity High-High Divert",
        cond_expr="rVoted_WortTurbidity_EBC >= rAlmSP_Turbidity_HH_EBC",
        clear_expr="rVoted_WortTurbidity_EBC < (rAlmSP_Turbidity_HH_EBC - rAlmDB_Turbidity_EBC)",
        debounce_ms=1000,
        alm_id_hex="16#00010003",
        is_critical=False
    ))

    # 4. Turbidity H
    lines.extend(generate_alarm_block(
        tag="Turb_H",
        desc="Wort Optical Turbidity High Warning",
        cond_expr="rVoted_WortTurbidity_EBC >= rAlmSP_Turbidity_H_EBC",
        clear_expr="rVoted_WortTurbidity_EBC < (rAlmSP_Turbidity_H_EBC - rAlmDB_Turbidity_EBC)",
        debounce_ms=2000,
        alm_id_hex="16#00020004",
        is_critical=False
    ))

    # 5. Sparge Temp HH
    lines.extend(generate_alarm_block(
        tag="Temp_HH",
        desc="Sparging Water Temperature High-High Tannin Risk Trip",
        cond_expr="rVoted_SpargeWaterTemp_degC >= rAlmSP_SpargeTemp_HH_degC",
        clear_expr="rVoted_SpargeWaterTemp_degC < (rAlmSP_SpargeTemp_HH_degC - rAlmDB_SpargeTemp_degC)",
        debounce_ms=500,
        alm_id_hex="16#00010005",
        is_critical=False
    ))

    # 6. Sparge Temp LL
    lines.extend(generate_alarm_block(
        tag="Temp_LL",
        desc="Sparging Water Temperature Low-Low Viscosity Alarm",
        cond_expr="rVoted_SpargeWaterTemp_degC <= rAlmSP_SpargeTemp_LL_degC",
        clear_expr="rVoted_SpargeWaterTemp_degC > (rAlmSP_SpargeTemp_LL_degC + rAlmDB_SpargeTemp_degC)",
        debounce_ms=2000,
        alm_id_hex="16#00030006",
        is_critical=False
    ))

    # 7. Rake Torque HH
    lines.extend(generate_alarm_block(
        tag="RakeTorq_HH",
        desc="Lauter Rake Planetary Drive Torque High-High Anti-Torque Trip",
        cond_expr="rMT_RakeDriveTorque_Nm >= rAlmSP_RakeTorque_HH_Nm",
        clear_expr="rMT_RakeDriveTorque_Nm < (rAlmSP_RakeTorque_HH_Nm - rAlmDB_RakeTorque_Nm)",
        debounce_ms=200,
        alm_id_hex="16#00010007",
        is_critical=True
    ))

    # 8. Rake Torque H
    lines.extend(generate_alarm_block(
        tag="RakeTorq_H",
        desc="Lauter Rake Planetary Drive Torque High Warning",
        cond_expr="rMT_RakeDriveTorque_Nm >= rAlmSP_RakeTorque_H_Nm",
        clear_expr="rMT_RakeDriveTorque_Nm < (rAlmSP_RakeTorque_H_Nm - rAlmDB_RakeTorque_Nm)",
        debounce_ms=1000,
        alm_id_hex="16#00020008",
        is_critical=False
    ))

    # 9. Mash Pump Torque HH
    lines.extend(generate_alarm_block(
        tag="MashTorq_HH",
        desc="Mash Infeed Pump Torque High-High Cavitation or Jam Trip",
        cond_expr="rMT_MashPumpTorque_Nm >= rAlmSP_MashPumpTorque_HH_Nm",
        clear_expr="rMT_MashPumpTorque_Nm < (rAlmSP_MashPumpTorque_HH_Nm - 10.0)",
        debounce_ms=300,
        alm_id_hex="16#00010009",
        is_critical=True
    ))

    # 10. Wort Runoff Flow LL
    lines.extend(generate_alarm_block(
        tag="Runoff_LL",
        desc="Wort Runoff Pump Low-Low Dry-Run Alarm",
        cond_expr="(rCmd_WortRunoffPump_Speed_pct > 30.0) AND (rFT_WortRunoff_hlh <= rAlmSP_RunoffLowFlow_LL_hlh)",
        clear_expr="(rFT_WortRunoff_hlh > (rAlmSP_RunoffLowFlow_LL_hlh + rAlmDB_RunoffFlow_hlh)) OR (rCmd_WortRunoffPump_Speed_pct <= 10.0)",
        debounce_ms=3000,
        alm_id_hex="16#0003000A",
        is_critical=False
    ))

    # 11. Spent Grain Door Leak
    lines.extend(generate_alarm_block(
        tag="DoorLeak",
        desc="Spent Grain Hydraulic Gate Seal Pressure Loss / Leak",
        cond_expr="(NOT bCmd_SpentGrain_HydraulicGate_Open) AND ((NOT bSpentGrain_DoorClosed_LS1) OR (NOT bSpentGrain_DoorClosed_LS2))",
        clear_expr="bSpentGrain_DoorClosed_LS1 AND bSpentGrain_DoorClosed_LS2",
        debounce_ms=1000,
        alm_id_hex="16#0001000B",
        is_critical=True
    ))

    # 12. Screen Blind HH
    lines.extend(generate_alarm_block(
        tag="ScreenBlind",
        desc="False Bottom Slotted Screen Severe Blinding Index HH",
        cond_expr="(rGrainBed_Permeability_Darcy <= 0.250) AND (iCurrentPackML_State >= 6) AND (iCurrentPackML_State <= 9)",
        clear_expr="rGrainBed_Permeability_Darcy > 0.400",
        debounce_ms=2000,
        alm_id_hex="16#0001000C",
        is_critical=True
    ))

    # 13. Kettle Overfill Risk
    lines.extend(generate_alarm_block(
        tag="KettleOver",
        desc="Wort Boil Kettle Overfill Permissive Lost Alarm",
        cond_expr="(NOT bKettle_Ready_Receive) AND (iCurrentPackML_State = 6 OR iCurrentPackML_State = 9)",
        clear_expr="bKettle_Ready_Receive",
        debounce_ms=500,
        alm_id_hex="16#0001000D",
        is_critical=True
    ))

    # 14. Silo Full
    lines.extend(generate_alarm_block(
        tag="SiloFull",
        desc="External Spent Grain Storage Silo High Level Alarm",
        cond_expr="rLT_SpentGrainSiloLevel_pct >= 95.0",
        clear_expr="rLT_SpentGrainSiloLevel_pct < 90.0",
        debounce_ms=2000,
        alm_id_hex="16#0002000E",
        is_critical=False
    ))

    # 15. TMR Discrepancy
    lines.extend(generate_alarm_block(
        tag="TMR_Discrep",
        desc="Redundant Sensor Triad Discrepancy Warning",
        cond_expr="bTMR1_Degraded_2oo2 OR bTMR2_Degraded_2oo2 OR bTMR3_Degraded_2oo2 OR bTMR4_Degraded_2oo2 OR bTMR5_Degraded_2oo2",
        clear_expr="(NOT bTMR1_Degraded_2oo2) AND (NOT bTMR2_Degraded_2oo2) AND (NOT bTMR3_Degraded_2oo2) AND (NOT bTMR4_Degraded_2oo2) AND (NOT bTMR5_Degraded_2oo2)",
        debounce_ms=500,
        alm_id_hex="16#0002000F",
        is_critical=False
    ))

    # 16. Safety Loop Trip
    lines.extend(generate_alarm_block(
        tag="SafetyPL_e",
        desc="ISO 13849-1 Category 4 PL e Safety Interlock Interrupted",
        cond_expr="bSafetyLoopTripped OR (NOT bEmergencyStopCircuit_OK)",
        clear_expr="(NOT bSafetyLoopTripped) AND bEmergencyStopCircuit_OK",
        debounce_ms=10,
        alm_id_hex="16#00010010",
        is_critical=True
    ))

    # Alarm and Warning Rollup
    lines.append("    (* Master Alarm & Warning Rollup Status *)")
    lines.append("    bAlarmActive := bAlmLatched_Bed_DP_HH OR bAlmLatched_Turb_HH OR bAlmLatched_Temp_HH OR")
    lines.append("                    bAlmLatched_RakeTorq_HH OR bAlmLatched_MashTorq_HH OR bAlmLatched_DoorLeak OR")
    lines.append("                    bAlmLatched_ScreenBlind OR bAlmLatched_KettleOver OR bAlmLatched_SafetyPL_e;")
    lines.append("")
    lines.append("    bWarningActive := bAlmActive_Bed_DP_H OR bAlmActive_Turb_H OR bAlmActive_Temp_LL OR")
    lines.append("                      bAlmActive_RakeTorq_H OR bAlmActive_Runoff_LL OR bAlmActive_SiloFull OR")
    lines.append("                      bAlmActive_TMR_Discrep;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase5_alarms()
    print(f"Generated {len(content)} characters in brew_p6_alarms.py")
