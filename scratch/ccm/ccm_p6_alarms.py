# scratch/ccm/ccm_p6_alarms.py
# -*- coding: utf-8 -*-
"""
Module 6: Phase 5 ANSI/ISA-18.2 Multi-Tiered Process Alarms & Diagnostics
Implements:
- HH, H, L, LL trips with deadband hysteresis
- Debounce filtering on analog thresholds
- Bit-packed ISA-18.2 alarm registers dwAlarmWord1..8
"""

def generate_phase5_alarms():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE   *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # Initialize Alarm Words
    for i in range(1, 9):
        lines.append(f"dwAlarmWord{i} := 16#00000000;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 5.1 Mold Meniscus Level Alarms (HH, H, L, LL)
    # -------------------------------------------------------------------------
    lines.append("(* --- 5.1 MOLD MENISCUS LEVEL MULTI-TIER TRIPS --- *)")
    lines.append("rTemp1 := rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm; (* Level Error [mm] *)")
    lines.append("(* Level High-High (Emergency Overflow Risk) *)")
    lines.append("IF rTemp1 >= rAlarm_MoldLevel_HH_mm THEN")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        nDebounce_MoldLevel_HH_ms := nDebounce_MoldLevel_HH_ms + 1;")
    lines.append("    END_IF;")
    lines.append("    IF nDebounce_MoldLevel_HH_ms >= 150 THEN")
    lines.append("        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Mold Level HH *)")
    lines.append("    END_IF;")
    lines.append("ELSIF rTemp1 < (rAlarm_MoldLevel_HH_mm - rAlarm_MoldLevel_Hyst_mm) THEN")
    lines.append("    nDebounce_MoldLevel_HH_ms := 0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Level High Operating Warning *)")
    lines.append("IF rTemp1 >= rAlarm_MoldLevel_H_mm THEN")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Mold Level H *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Level Low Operating Warning *)")
    lines.append("IF rTemp1 <= rAlarm_MoldLevel_L_mm THEN")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; (* Bit 2: Mold Level L *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Level Low-Low (Slag Entrainment & Vortex Trip) *)")
    lines.append("IF rTemp1 <= rAlarm_MoldLevel_LL_mm THEN")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        nDebounce_MoldLevel_LL_ms := nDebounce_MoldLevel_LL_ms + 1;")
    lines.append("    END_IF;")
    lines.append("    IF nDebounce_MoldLevel_LL_ms >= 150 THEN")
    lines.append("        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; (* Bit 3: Mold Level LL *)")
    lines.append("    END_IF;")
    lines.append("ELSIF rTemp1 > (rAlarm_MoldLevel_LL_mm + rAlarm_MoldLevel_Hyst_mm) THEN")
    lines.append("    nDebounce_MoldLevel_LL_ms := 0;")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 5.2 Mold Oscillator Following Error Alarms
    # -------------------------------------------------------------------------
    lines.append("(* --- 5.2 MOLD OSCILLATOR TRACKING ERROR TRIPS --- *)")
    lines.append("rTemp2 := ABS(rVoted_Osc_LVDT_mm - rOsc_Instantaneous_Pos_mm);")
    lines.append("IF rTemp2 >= rAlarm_OscError_HH_mm THEN")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        nDebounce_OscError_ms := nDebounce_OscError_ms + 1;")
    lines.append("    END_IF;")
    lines.append("    IF nDebounce_OscError_ms >= 200 THEN")
    lines.append("        dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Bit 0: Osc Error HH *)")
    lines.append("    END_IF;")
    lines.append("ELSIF rTemp2 < (rAlarm_OscError_HH_mm - rAlarm_OscError_Hyst_mm) THEN")
    lines.append("    nDebounce_OscError_ms := 0;")
    lines.append("END_IF;")
    lines.append("IF rTemp2 >= rAlarm_OscError_H_mm THEN")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Bit 1: Osc Error H *)")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 5.3 Tundish Weight & Superheat Temperature Alarms
    # -------------------------------------------------------------------------
    lines.append("(* --- 5.3 TUNDISH WEIGHT & SUPERHEAT MONITORING --- *)")
    lines.append("IF rVoted_Tundish_Weight_ton <= rAlarm_Tundish_LL_ton THEN")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        nDebounce_Tundish_LL_ms := nDebounce_Tundish_LL_ms + 1;")
    lines.append("    END_IF;")
    lines.append("    IF nDebounce_Tundish_LL_ms >= 500 THEN")
    lines.append("        dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Bit 4: Tundish Weight LL *)")
    lines.append("    END_IF;")
    lines.append("ELSIF rVoted_Tundish_Weight_ton > (rAlarm_Tundish_LL_ton + rAlarm_Tundish_Hyst_ton) THEN")
    lines.append("    nDebounce_Tundish_LL_ms := 0;")
    lines.append("END_IF;")
    lines.append("IF rVoted_Tundish_Weight_ton <= rAlarm_Tundish_L_ton THEN")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Bit 5: Tundish Weight L *)")
    lines.append("END_IF;")
    lines.append("IF (rTundish_SteelTemp_degC - rSteel_LiquidSol_Temp_degC) < 10.0 THEN")
    lines.append("    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* Bit 6: Liquid Steel Low Superheat Freezing Risk *)")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 5.4 Strand Pinch Roll Slippage
    # -------------------------------------------------------------------------
    lines.append("(* --- 5.4 STRAND WITHDRAWAL PINCH ROLL MOTOR SLIPPAGE --- *)")
    lines.append("rTemp3 := ABS(rVoted_Strand_Speed_m_min - rStrand_Withdrawal_Speed_Cmd);")
    lines.append("IF rTemp3 >= rAlarm_SpeedSlip_HH_m_min THEN")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        nDebounce_SpeedSlip_ms := nDebounce_SpeedSlip_ms + 1;")
    lines.append("    END_IF;")
    lines.append("    IF nDebounce_SpeedSlip_ms >= 400 THEN")
    lines.append("        dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Bit 2: Roll Slippage HH *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    nDebounce_SpeedSlip_ms := 0;")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 5.5 Secondary Cooling Nozzle Clogged Alarms (dwAlarmWord4)
    # -------------------------------------------------------------------------
    lines.append("(* --- 5.5 SECONDARY AIR-MIST SPRAY NOZZLE CLOG TRIPS (ZONES 1..10) --- *)")
    for z in range(1, 11):
        bit_val = 1 << (z - 1)
        hex_val = f"16#{bit_val:08X}"
        lines.append(f"IF aSecCool_NozzleClogged_Flag[{z}] THEN")
        lines.append(f"    dwAlarmWord4 := dwAlarmWord4 OR {hex_val}; (* Zone {z} Nozzle Clogged *)")
        lines.append(f"END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 5.6 BOEW Sticker Breakout Latched & Sensor Triad Alarms
    # -------------------------------------------------------------------------
    lines.append("(* --- 5.6 BREAKOUT EARLY WARNING & TMR SENSOR DISCREPANCIES --- *)")
    lines.append("IF bBOEW_Sticker_Warning_Latched THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: CRITICAL BOEW STICKER BREAKOUT TRIP *)")
    lines.append("END_IF;")
    lines.append("IF NOT bMold_Level_Healthy THEN")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; (* Bit 0: Mold Level TMR Discrepancy Fault *)")
    lines.append("END_IF;")
    lines.append("IF NOT bOsc_LVDT_Healthy THEN")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; (* Bit 1: Osc LVDT TMR Discrepancy Fault *)")
    lines.append("END_IF;")
    lines.append("IF NOT bMold_WaterRTD_Healthy THEN")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; (* Bit 2: Water RTD TMR Discrepancy Fault *)")
    lines.append("END_IF;")
    lines.append("IF NOT bStrand_Speed_Healthy THEN")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; (* Bit 3: Speed Tacho TMR Discrepancy Fault *)")
    lines.append("END_IF;")
    lines.append("IF NOT bTundish_Weight_Healthy THEN")
    lines.append("    dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; (* Bit 4: Tundish Load Cell TMR Discrepancy Fault *)")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase5_alarms()
    print(f"Phase 5 Alarms length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
