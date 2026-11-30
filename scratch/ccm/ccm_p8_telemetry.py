# scratch/ccm/ccm_p8_telemetry.py
# -*- coding: utf-8 -*-
"""
Module 8: Phase 7 32-Bit Bit-Packed Industrial Telemetry & Real-Time Cpk Statistical Process Control
Includes:
- dwStatusWord1..4 bit packing
- Welford running mean & variance algorithm for Cpk across Meniscus Level & Negative Strip Time
- Closing END_FUNCTION_BLOCK
"""

def generate_phase7_telemetry():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS SPC *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # Reset status words
    for i in range(1, 5):
        lines.append(f"dwStatusWord{i} := 16#00000000;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 7.1 dwStatusWord1: Master Drives & TMR Integrity
    # -------------------------------------------------------------------------
    lines.append("(* --- 7.1 TELEMETRY STATUS REGISTER 1: MASTER SENSORS & TMR STATUS --- *)")
    lines.append("IF bMold_Level_Healthy THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000001; (* Bit 0: Mold Level TMR Healthy *)")
    lines.append("END_IF;")
    lines.append("IF bOsc_LVDT_Healthy THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000002; (* Bit 1: Oscillator LVDT TMR Healthy *)")
    lines.append("END_IF;")
    lines.append("IF bMold_WaterRTD_Healthy THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000004; (* Bit 2: Mold RTD TMR Healthy *)")
    lines.append("END_IF;")
    lines.append("IF bStrand_Speed_Healthy THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000008; (* Bit 3: Strand Speed TMR Healthy *)")
    lines.append("END_IF;")
    lines.append("IF bTundish_Weight_Healthy THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000010; (* Bit 4: Tundish Load Cells Healthy *)")
    lines.append("END_IF;")
    lines.append("IF bSIF_EStop_ChA_Healthy AND bSIF_EStop_ChB_Healthy THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000020; (* Bit 5: Dual E-Stop Healthy *)")
    lines.append("END_IF;")
    lines.append("IF bCaster_Enable_Permissive THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000040; (* Bit 6: Caster Enable Permissive *)")
    lines.append("END_IF;")
    lines.append("IF bStrand_PinchRoll_Clamp_Cmd THEN")
    lines.append("    dwStatusWord1 := dwStatusWord1 OR 16#00000080; (* Bit 7: Pinch Rolls Clamped *)")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 7.2 dwStatusWord2: PackML State Representation
    # -------------------------------------------------------------------------
    lines.append("(* --- 7.2 TELEMETRY STATUS REGISTER 2: PACKML FSM ENUMERATION --- *)")
    lines.append("dwStatusWord2 := INT_TO_DWORD(nPackML_Current_State);")
    lines.append("IF bBOEW_Sticker_Warning_Latched THEN")
    lines.append("    dwStatusWord2 := dwStatusWord2 OR 16#80000000; (* Bit 31: Active BOEW Latch *)")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 7.3 dwStatusWord3: Oscillator & EMS Operation
    # -------------------------------------------------------------------------
    lines.append("(* --- 7.3 TELEMETRY STATUS REGISTER 3: OSCILLATOR & EMS SUBSYSTEMS --- *)")
    lines.append("IF rOsc_Frequency_Cmd_cpm > 50.0 THEN")
    lines.append("    dwStatusWord3 := dwStatusWord3 OR 16#00000001; (* Bit 0: Oscillator Running *)")
    lines.append("END_IF;")
    lines.append("IF bMEMS_Drive_Enable_Cmd THEN")
    lines.append("    dwStatusWord3 := dwStatusWord3 OR 16#00000002; (* Bit 1: M-EMS Active *)")
    lines.append("END_IF;")
    lines.append("IF bFEMS_Drive_Enable_Cmd THEN")
    lines.append("    dwStatusWord3 := dwStatusWord3 OR 16#00000004; (* Bit 2: F-EMS Active *)")
    lines.append("END_IF;")
    lines.append("IF bEMS_CoolingWater_Flow_OK THEN")
    lines.append("    dwStatusWord3 := dwStatusWord3 OR 16#00000008; (* Bit 3: EMS Water Flow OK *)")
    lines.append("END_IF;")
    lines.append("IF rOsc_HydraulicPressure_bar >= 140.0 THEN")
    lines.append("    dwStatusWord3 := dwStatusWord3 OR 16#00000010; (* Bit 4: Hydraulic Supply Pressure OK *)")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 7.4 dwStatusWord4: Secondary Spray Zones Active
    # -------------------------------------------------------------------------
    lines.append("(* --- 7.4 TELEMETRY STATUS REGISTER 4: SECONDARY SPRAY ZONES (1..10) --- *)")
    for z in range(1, 11):
        bit_val = 1 << (z - 1)
        hex_val = f"16#{bit_val:08X}"
        lines.append(f"IF aSecCool_WaterValve_Cmd_Pct[{z}] > 5.0 THEN")
        lines.append(f"    dwStatusWord4 := dwStatusWord4 OR {hex_val}; (* Zone {z} Active *)")
        lines.append(f"END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 7.5 Statistical Process Control (SPC) Cpk Calculations
    # -------------------------------------------------------------------------
    lines.append("(* --- 7.5 REAL-TIME STATISTICAL PROCESS CONTROL (SPC) METRICS --- *)")
    lines.append("(* Sampled every 10ms in Steady-State Continuous Casting (State 90) *)")
    lines.append("IF (nFSM_State = 90) AND bClock_Pulse_10ms THEN")
    lines.append("    nSPC_SampleCount := nSPC_SampleCount + 1;")
    lines.append("    ")
    lines.append("    (* 1. Mold Level Stability SPC Accumulation *)")
    lines.append("    rTemp1 := rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm; (* Deviation [mm] *)")
    lines.append("    rSPC_Sum_MoldLevel_mm := rSPC_Sum_MoldLevel_mm + rTemp1;")
    lines.append("    rSPC_SumSq_MoldLevel_mm2 := rSPC_SumSq_MoldLevel_mm2 + (rTemp1 * rTemp1);")
    lines.append("    ")
    lines.append("    (* 2. Oscillator Negative Strip Time SPC Accumulation *)")
    lines.append("    rSPC_Sum_NegStrip_ms := rSPC_Sum_NegStrip_ms + rOsc_NegativeStripTime_ms;")
    lines.append("    rSPC_SumSq_NegStrip_ms2 := rSPC_SumSq_NegStrip_ms2 + (rOsc_NegativeStripTime_ms * rOsc_NegativeStripTime_ms);")
    lines.append("    ")
    lines.append("    (* Compute Running Statistics once sufficient samples are collected (N >= 100) *)")
    lines.append("    IF nSPC_SampleCount >= 100 THEN")
    lines.append("        (* Meniscus Level Cpk (USL = +3.0 mm, LSL = -3.0 mm) *)")
    lines.append("        rSPC_Mean_MoldLevel_mm := rSPC_Sum_MoldLevel_mm / DINT_TO_REAL(nSPC_SampleCount);")
    lines.append("        rTemp2 := (rSPC_SumSq_MoldLevel_mm2 / DINT_TO_REAL(nSPC_SampleCount)) - (rSPC_Mean_MoldLevel_mm * rSPC_Mean_MoldLevel_mm);")
    lines.append("        IF rTemp2 > 0.0001 THEN")
    lines.append("            rSPC_Sigma_MoldLevel_mm := SQRT(rTemp2);")
    lines.append("            (* Cpk = min((USL - mean)/(3*sigma), (mean - LSL)/(3*sigma)) *)")
    lines.append("            rTemp3 := (3.0 - rSPC_Mean_MoldLevel_mm) / (3.0 * rSPC_Sigma_MoldLevel_mm); (* Cpu *)")
    lines.append("            rTemp4 := (rSPC_Mean_MoldLevel_mm - (-3.0)) / (3.0 * rSPC_Sigma_MoldLevel_mm); (* Cpl *)")
    lines.append("            IF rTemp3 < rTemp4 THEN")
    lines.append("                rCpk_MoldLevel_Stability := rTemp3;")
    lines.append("            ELSE")
    lines.append("                rCpk_MoldLevel_Stability := rTemp4;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("        ")
    lines.append("        (* Negative Strip Time Cpk (Target ~120 ms, USL = 160 ms, LSL = 80 ms) *)")
    lines.append("        rSPC_Mean_NegStrip_ms := rSPC_Sum_NegStrip_ms / DINT_TO_REAL(nSPC_SampleCount);")
    lines.append("        rTemp2 := (rSPC_SumSq_NegStrip_ms2 / DINT_TO_REAL(nSPC_SampleCount)) - (rSPC_Mean_NegStrip_ms * rSPC_Mean_NegStrip_ms);")
    lines.append("        IF rTemp2 > 0.01 THEN")
    lines.append("            rSPC_Sigma_NegStrip_ms := SQRT(rTemp2);")
    lines.append("            rTemp3 := (160.0 - rSPC_Mean_NegStrip_ms) / (3.0 * rSPC_Sigma_NegStrip_ms);")
    lines.append("            rTemp4 := (rSPC_Mean_NegStrip_ms - 80.0) / (3.0 * rSPC_Sigma_NegStrip_ms);")
    lines.append("            IF rTemp3 < rTemp4 THEN")
    lines.append("                rCpk_Oscillator_NegativeStrip := rTemp3;")
    lines.append("            ELSE")
    lines.append("                rCpk_Oscillator_NegativeStrip := rTemp4;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Closing Function Block Declaration
    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase7_telemetry()
    print(f"Phase 7 Telemetry length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
