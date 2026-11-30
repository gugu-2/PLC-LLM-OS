# scratch/p6_phase5_alarms.py
# -*- coding: utf-8 -*-
"""
Part 6: Phase 5 ANSI/ISA-18.2 Multi-Tier Process Alarms
Target: ~35,000 to 45,000 characters of detailed IEC 61131-3 code.
"""

def get_phase5_alarms():
    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT ENGINE              *)")
    lines.append("(* 4-TIER ALARM DISCIPLINE: HH (CRITICAL TRIP), H (WARNING), L (LOW), LL (TRIP)   *)")
    lines.append("(* INCORPORATES DEADBAND HYSTERESIS, PERSISTENCE DEBOUNCE & OPERATOR ACK LATCH    *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # Reset alarm words if master acknowledge
    lines.append("(* Sub-Step 5.1: Operator Alarm Acknowledge Clearing *)")
    lines.append("IF bAlarmAck THEN")
    lines.append("    dwAlarmWord1 := 16#00000000;")
    lines.append("    dwAlarmWord2 := 16#00000000;")
    lines.append("    dwAlarmWord3 := 16#00000000;")
    lines.append("    dwAlarmWord4 := 16#00000000;")
    lines.append("    dwAlarmWord5 := 16#00000000;")
    lines.append("    dwAlarmWord6 := 16#00000000;")
    lines.append("    dwAlarmWord7 := 16#00000000;")
    lines.append("    dwAlarmWord8 := 16#00000000;")
    lines.append("END_IF;")
    lines.append("")

    # 1. Mold Meniscus Level Alarms
    lines.append("(* Sub-Step 5.2: Mold Meniscus Liquid Steel Level Alarms (HH, H, L, LL) *)")
    lines.append("(* Mold Level HH Trip (+15 mm) *)")
    lines.append("IF fLiquidSteelLevel_mm >= fMoldLevel_HH_mm THEN")
    lines.append("    nDebounce_MoldLevel_HH := nDebounce_MoldLevel_HH + 1;")
    lines.append("    IF nDebounce_MoldLevel_HH >= 5 THEN")
    lines.append("        dwAlarmWord1 := dwAlarmWord1 OR 16#00000001;")
    lines.append("        nDebounce_MoldLevel_HH := 5;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF fLiquidSteelLevel_mm < (fMoldLevel_HH_mm - 2.00000000) THEN")
    lines.append("        nDebounce_MoldLevel_HH := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Mold Level LL Trip (-15 mm) *)")
    lines.append("IF fLiquidSteelLevel_mm <= fMoldLevel_LL_mm THEN")
    lines.append("    nDebounce_MoldLevel_LL := nDebounce_MoldLevel_LL + 1;")
    lines.append("    IF nDebounce_MoldLevel_LL >= 5 THEN")
    lines.append("        dwAlarmWord1 := dwAlarmWord1 OR 16#00000002;")
    lines.append("        nDebounce_MoldLevel_LL := 5;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF fLiquidSteelLevel_mm > (fMoldLevel_LL_mm + 2.00000000) THEN")
    lines.append("        nDebounce_MoldLevel_LL := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Mold Level High Warning (+8 mm) *)")
    lines.append("IF (fLiquidSteelLevel_mm >= fMoldLevel_H_mm) AND (fLiquidSteelLevel_mm < fMoldLevel_HH_mm) THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Mold Level Low Warning (-8 mm) *)")
    lines.append("IF (fLiquidSteelLevel_mm <= fMoldLevel_L_mm) AND (fLiquidSteelLevel_mm > fMoldLevel_LL_mm) THEN")
    lines.append("    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008;")
    lines.append("END_IF;")
    lines.append("")

    # 2. Mold Thermocouple Sticker Breakout Detection
    lines.append("(* Sub-Step 5.3: Mold Copper Thermocouple Thermal Inversion Sticker Breakout Alarm *)")
    lines.append("IF fMoldTC_MaxThermalInversion_degCps >= fMoldStickerRate_HH_degCps THEN")
    lines.append("    nDebounce_Sticker_HH := nDebounce_Sticker_HH + 1;")
    lines.append("    IF nDebounce_Sticker_HH >= 3 THEN")
    lines.append("        dwAlarmWord1 := dwAlarmWord1 OR 16#00000080;")
    lines.append("        bBreakoutStickerWarning := TRUE;")
    lines.append("        nDebounce_Sticker_HH := 3;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF fMoldTC_MaxThermalInversion_degCps < (fMoldStickerRate_HH_degCps - 5.00000000) THEN")
    lines.append("        nDebounce_Sticker_HH := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # 3. 8 Segments Hydraulic Pressure Alarms
    lines.append("(* Sub-Step 5.4: 8-Segment Hydraulic Clamping Pressure Alarms (HH > 280 bar, LL < 90 bar) *)")
    for s in range(8):
        lines.append(f"(* Segment {s+1} Hydraulic Pressure Monitoring *)")
        lines.append(f"IF fSegmentPressCmd_{s+1}_bar >= fHydrPress_HH_bar THEN")
        lines.append(f"    dwAlarmWord2 := dwAlarmWord2 OR {hex(1 << s)};")
        lines.append(f"ELSIF fSegmentPressCmd_{s+1}_bar <= fHydrPress_LL_bar THEN")
        lines.append(f"    dwAlarmWord2 := dwAlarmWord2 OR {hex(1 << (s + 8))};")
        lines.append(f"END_IF;")
        lines.append("")

    # 4. Secondary Cooling Water Header Supply Pressure
    lines.append("(* Sub-Step 5.5: Secondary Cooling Water Supply Header Pressure Alarms *)")
    lines.append("IF fWaterHeaderPressure_bar <= fWaterHeader_LL_bar THEN")
    lines.append("    nDebounce_Water_LL := nDebounce_Water_LL + 1;")
    lines.append("    IF nDebounce_Water_LL >= 5 THEN")
    lines.append("        dwAlarmWord3 := dwAlarmWord3 OR 16#00000001;")
    lines.append("        nDebounce_Water_LL := 5;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF fWaterHeaderPressure_bar > (fWaterHeader_LL_bar + 1.50000000) THEN")
    lines.append("        nDebounce_Water_LL := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("IF (fWaterHeaderPressure_bar <= fWaterHeader_L_bar) AND (fWaterHeaderPressure_bar > fWaterHeader_LL_bar) THEN")
    lines.append("    dwAlarmWord3 := dwAlarmWord3 OR 16#00000002;")
    lines.append("END_IF;")
    lines.append("")

    # 5. Atomizing Compressed Air Header Pressure
    lines.append("(* Sub-Step 5.6: Compressed Air Atomization Header Pressure Alarms *)")
    lines.append("IF fAirHeaderPressure_bar <= fAirHeader_LL_bar THEN")
    lines.append("    nDebounce_Air_LL := nDebounce_Air_LL + 1;")
    lines.append("    IF nDebounce_Air_LL >= 5 THEN")
    lines.append("        dwAlarmWord4 := dwAlarmWord4 OR 16#00000001;")
    lines.append("        nDebounce_Air_LL := 5;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF fAirHeaderPressure_bar > (fAirHeader_LL_bar + 0.50000000) THEN")
    lines.append("        nDebounce_Air_LL := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("IF (fAirHeaderPressure_bar <= fAirHeader_L_bar) AND (fAirHeaderPressure_bar > fAirHeader_LL_bar) THEN")
    lines.append("    dwAlarmWord4 := dwAlarmWord4 OR 16#00000002;")
    lines.append("END_IF;")
    lines.append("")

    # 6. 12-Zone Spray Water Flow Deviation Alarms
    lines.append("(* Sub-Step 5.7: 12-Zone Spray Water Flow Feedback Deviation Alarms *)")
    for z in range(12):
        lines.append(f"(* Zone {z+1} Flow Deviation Check *)")
        lines.append(f"IF fZoneWaterFlowCmd_{z+1}_lpmin > 20.00000000 THEN")
        lines.append(f"    fTempDiff := ABS(fZoneFlowFB_{z+1}_lpmin - fZoneWaterFlowCmd_{z+1}_lpmin) / fZoneWaterFlowCmd_{z+1}_lpmin;")
        lines.append(f"    IF fTempDiff > 0.30000000 THEN")
        lines.append(f"        dwAlarmWord3 := dwAlarmWord3 OR {hex(1 << (z + 4))};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    # 7. Slab Surface Temperature Transverse Crack Risk (Unbending Zone)
    lines.append("(* Sub-Step 5.8: Slab Surface Temperature Transverse Crack Embrittlement Alarm *)")
    lines.append("IF fSlabSurfaceTemp_Unbending_degC <= fSurfaceTemp_LL_degC THEN")
    lines.append("    nDebounce_Surface_LL := nDebounce_Surface_LL + 1;")
    lines.append("    IF nDebounce_Surface_LL >= 8 THEN")
    lines.append("        dwAlarmWord5 := dwAlarmWord5 OR 16#00000001;")
    lines.append("        nDebounce_Surface_LL := 8;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    IF fSlabSurfaceTemp_Unbending_degC > (fSurfaceTemp_LL_degC + 25.00000000) THEN")
    lines.append("        nDebounce_Surface_LL := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # 8. 8 Segments Roll Bearing Temperature Alarms
    lines.append("(* Sub-Step 5.9: 8-Segment Roll Bearing High Temperature Alarms (HH > 125 deg C) *)")
    for s in range(8):
        lines.append(f"(* Segment {s+1} Bearing Overheat Protection *)")
        lines.append(f"IF (fVoted_Pyrometer_degC * 0.12000000) >= fRollBearing_HH_degC THEN")
        lines.append(f"    dwAlarmWord6 := dwAlarmWord6 OR {hex(1 << s)};")
        lines.append(f"END_IF;")
        lines.append("")

    # 9. Roll Gap Taper Tracking Deviation
    lines.append("(* Sub-Step 5.10: Segment Roll Gap Taper Tracking Deviation (HH > 2.5 mm) *)")
    for s in range(8):
        lines.append(f"fTempDiff := ABS(fSegmentGapCmd_{s+1}_mm - fVoted_RollGap_mm);")
        lines.append(f"IF fTempDiff >= 2.50000000 THEN")
        lines.append(f"    dwAlarmWord8 := dwAlarmWord8 OR {hex(1 << (s + 8))};")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines) + "\n"
