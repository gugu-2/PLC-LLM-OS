#!/usr/bin/env python3
"""
part6_alarms_isa18.py — Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix
(HH, H, L, LL, Deadband Hysteresis, Debounce Timers, Shelving, Priority Escalation).
"""

def _emit_isa18_alarm(tag: str, pv_expr: str, unit: str, active_guard: str, desc: str) -> list:
    lines = []
    a = lines.append

    a(f"(* ---------------------------------------------------------------------------- *)")
    a(f"(* ISA-18.2 ALARM BLOCK: {tag} — {desc} [{unit}] *)")
    a(f"(* ---------------------------------------------------------------------------- *)")
    a(f"IF (NOT b{tag}_Shelved) AND ({active_guard}) THEN")
    a(f"    (* High-High (HH) Priority 1 Trip & Deadband Hysteresis *)")
    a(f"    IF {pv_expr} >= r{tag}_HH_Lim THEN")
    a(f"        r{tag}_TmrHH_ms := r{tag}_TmrHH_ms + rSampleTime_ms;")
    a(f"        IF r{tag}_TmrHH_ms >= r{tag}_Debounce_ms THEN")
    a(f"            IF NOT b{tag}_HH THEN")
    a(f"                b{tag}_Ack := FALSE;")
    a(f"            END_IF;")
    a(f"            b{tag}_HH := TRUE;")
    a(f"        END_IF;")
    a(f"    ELSIF {pv_expr} <= (r{tag}_HH_Lim - r{tag}_Deadband) THEN")
    a(f"        r{tag}_TmrHH_ms := 0.0;")
    a(f"        IF b{tag}_Ack THEN")
    a(f"            b{tag}_HH := FALSE;")
    a(f"        END_IF;")
    a(f"    END_IF;")
    a("")
    a(f"    (* High (H) Priority 2 Trip & Deadband Hysteresis *)")
    a(f"    IF {pv_expr} >= r{tag}_H_Lim THEN")
    a(f"        r{tag}_TmrH_ms := r{tag}_TmrH_ms + rSampleTime_ms;")
    a(f"        IF r{tag}_TmrH_ms >= r{tag}_Debounce_ms THEN")
    a(f"            IF NOT b{tag}_H THEN")
    a(f"                b{tag}_Ack := FALSE;")
    a(f"            END_IF;")
    a(f"            b{tag}_H := TRUE;")
    a(f"        END_IF;")
    a(f"    ELSIF {pv_expr} <= (r{tag}_H_Lim - r{tag}_Deadband) THEN")
    a(f"        r{tag}_TmrH_ms := 0.0;")
    a(f"        IF b{tag}_Ack THEN")
    a(f"            b{tag}_H := FALSE;")
    a(f"        END_IF;")
    a(f"    END_IF;")
    a("")
    a(f"    (* Low (L) Priority 3 Trip & Deadband Hysteresis *)")
    a(f"    IF {pv_expr} <= r{tag}_L_Lim THEN")
    a(f"        r{tag}_TmrL_ms := r{tag}_TmrL_ms + rSampleTime_ms;")
    a(f"        IF r{tag}_TmrL_ms >= r{tag}_Debounce_ms THEN")
    a(f"            IF NOT b{tag}_L THEN")
    a(f"                b{tag}_Ack := FALSE;")
    a(f"            END_IF;")
    a(f"            b{tag}_L := TRUE;")
    a(f"        END_IF;")
    a(f"    ELSIF {pv_expr} >= (r{tag}_L_Lim + r{tag}_Deadband) THEN")
    a(f"        r{tag}_TmrL_ms := 0.0;")
    a(f"        IF b{tag}_Ack THEN")
    a(f"            b{tag}_L := FALSE;")
    a(f"        END_IF;")
    a(f"    END_IF;")
    a("")
    a(f"    (* Low-Low (LL) Priority 1 Trip & Deadband Hysteresis *)")
    a(f"    IF {pv_expr} <= r{tag}_LL_Lim THEN")
    a(f"        r{tag}_TmrLL_ms := r{tag}_TmrLL_ms + rSampleTime_ms;")
    a(f"        IF r{tag}_TmrLL_ms >= r{tag}_Debounce_ms THEN")
    a(f"            IF NOT b{tag}_LL THEN")
    a(f"                b{tag}_Ack := FALSE;")
    a(f"            END_IF;")
    a(f"            b{tag}_LL := TRUE;")
    a(f"        END_IF;")
    a(f"    ELSIF {pv_expr} >= (r{tag}_LL_Lim + r{tag}_Deadband) THEN")
    a(f"        r{tag}_TmrLL_ms := 0.0;")
    a(f"        IF b{tag}_Ack THEN")
    a(f"            b{tag}_LL := FALSE;")
    a(f"        END_IF;")
    a(f"    END_IF;")
    a(f"ELSE")
    a(f"    r{tag}_TmrHH_ms := 0.0;")
    a(f"    r{tag}_TmrH_ms  := 0.0;")
    a(f"    r{tag}_TmrL_ms  := 0.0;")
    a(f"    r{tag}_TmrLL_ms := 0.0;")
    a(f"    IF bCmdAlarmAck OR b{tag}_Shelved THEN")
    a(f"        b{tag}_HH := FALSE;")
    a(f"        b{tag}_H  := FALSE;")
    a(f"        b{tag}_L  := FALSE;")
    a(f"        b{tag}_LL := FALSE;")
    a(f"    END_IF;")
    a(f"END_IF;")
    a("")
    a(f"(* Operator Acknowledge & Priority Escalation Calculation *)")
    a(f"IF bCmdAlarmAck THEN")
    a(f"    b{tag}_Ack := TRUE;")
    a(f"END_IF;")
    a(f"IF b{tag}_HH OR b{tag}_LL THEN")
    a(f"    i{tag}_Priority := 1; (* Priority 1: Critical / Emergency *)")
    a(f"    bAlarmActiveCritical := TRUE;")
    a(f"    bAlarmActiveAny := TRUE;")
    a(f"ELSIF b{tag}_H THEN")
    a(f"    i{tag}_Priority := 2; (* Priority 2: High Process Deviation *)")
    a(f"    bAlarmActiveAny := TRUE;")
    a(f"ELSIF b{tag}_L THEN")
    a(f"    i{tag}_Priority := 3; (* Priority 3: Medium Warning *)")
    a(f"    bAlarmActiveAny := TRUE;")
    a(f"ELSE")
    a(f"    i{tag}_Priority := 0;")
    a(f"END_IF;")
    a(f"IF (i{tag}_Priority > 0) AND ((iHighestAlarmPriority = 0) OR (i{tag}_Priority < iHighestAlarmPriority)) THEN")
    a(f"    iHighestAlarmPriority := i{tag}_Priority;")
    a(f"END_IF;")
    a("")
    return lines

def generate_part6() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS    *)")
    a("(*          DEBOUNCE TIMERS, SHELVING, AND PRIORITY ESCALATION                  *)")
    a("(* ============================================================================ *)")
    a("")
    a("bAlarmActiveCritical := FALSE;")
    a("bAlarmActiveAny := FALSE;")
    a("iHighestAlarmPriority := 0;")
    a("")
    a("(* Alarm Shelving Rules During Dry-Run or Maintenance Mode *)")
    a("bALM01_KeyholeDepth_Shelved := bCmdDryRunMode OR bCmdManualMode;")
    a("bALM02_MeltPoolTemp_Shelved := bCmdDryRunMode OR bCmdManualMode;")
    a("bALM05_CorePower_Shelved    := bCmdDryRunMode;")
    a("bALM06_RingPower_Shelved    := bCmdDryRunMode;")
    a("bALM13_PlasmaVolt_Shelved   := bCmdDryRunMode;")
    a("bALM14_SpatterRate_Shelved  := bCmdDryRunMode;")
    a("")

    specs = [
        ("ALM01_KeyholeDepth", "rTMR2_ValOut", "um", "(iFSM_State = 6) AND (iFSM_ExecSubState = 5)", "OCT Keyhole Capillary Depth"),
        ("ALM02_MeltPoolTemp", "rTMR3_ValOut", "deg C", "(iFSM_State = 6) AND (iFSM_ExecSubState = 5)", "Coaxial Melt Pool Pyrometer Temp"),
        ("ALM03_ClampForce", "rTMR1_ValOut", "kN", "bCmdClamp_EngageSolenoid AND (iFSM_ExecSubState >= 2)", "Pneumatic Terminal Clamp Force"),
        ("ALM04_ClampPress", "rTMR4_ValOut", "bar", "bCmdClamp_EngageSolenoid", "Clamping Manifold Supply Pressure"),
        ("ALM05_CorePower", "rLaserCorePowerFb_kW", "kW", "bLaserEmissionActive", "8kW Core Fiber Beam Optical Power"),
        ("ALM06_RingPower", "rLaserRingPowerFb_kW", "kW", "bLaserEmissionActive", "Ring Fiber Beam Optical Power"),
        ("ALM07_BackRefl", "rLaserBackRefl_W", "W", "TRUE", "1070nm Optical Back-Reflection"),
        ("ALM08_CoverGlassT", "rCoverGlassTemp_degC", "deg C", "TRUE", "Protective Cover-Glass Temp"),
        ("ALM09_CoverScatter", "rCoverGlassScatter_pct", "%", "TRUE", "Cover-Glass Spatter Scatter Loss"),
        ("ALM10_ChillerFlow", "rLaserChillerFlow_Lmin", "L/min", "TRUE", "Resonator DI Coolant Flow Rate"),
        ("ALM11_ChillerTemp", "rLaserChillerTemp_degC", "deg C", "TRUE", "Resonator DI Coolant Temp"),
        ("ALM12_TerminalGap", "rOCT_TerminalGap_um", "um", "(iFSM_State = 6) AND (iFSM_ExecSubState = 2)", "Busbar-to-Terminal Air Gap"),
        ("ALM13_PlasmaVolt", "rPyro_PlasmaEmission_V", "V", "(iFSM_State = 6) AND (iFSM_ExecSubState = 5)", "Plasma Plume UV/Vis Photodiode"),
        ("ALM14_SpatterRate", "rPyro_SpatterEvents_Hz", "Hz", "(iFSM_State = 6) AND (iFSM_ExecSubState = 5)", "High-Speed Spatter Ejection Rate"),
        ("ALM15_ShieldFlow", "rShieldGas_FlowFb_Lmin", "L/min", "(iFSM_State = 6) AND (iFSM_ExecSubState >= 3)", "Coaxial Shielding Gas Flow Rate"),
        ("ALM16_FumeExtractDP", "rSafe_FumeExtract_dP_Pa", "Pa", "(iFSM_State = 6) OR (iFSM_State = 3)", "HEPA Laser Plume Extraction dP"),
    ]
    for tag, pv, unit, guard, desc in specs:
        lines.extend(_emit_isa18_alarm(tag, pv, unit, guard, desc))

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part6()
    print(f"Part 6 length: {len(s):,} chars")
