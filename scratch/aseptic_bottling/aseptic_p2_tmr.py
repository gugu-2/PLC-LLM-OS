#!/usr/bin/env python3
"""
scratch/aseptic_bottling/aseptic_p2_tmr.py
Generates Phase 1 ST: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Covers 6 sensor triads:
1. Sterile Liquid Manifold Pressure Transmitters (bar)
2. Cleanroom Isolator Differential Static Pressure Transducers (Pa)
3. Sterile Air HEPA Plenum Face Velocity Anemometers (m/s)
4. Beverage Product Feed Temperature RTDs (deg C)
5. VHP Vapor Concentration Gas Analyzers (ppm)
6. Rotary Monoblock Master Absolute Encoders / Resolvers (deg)
"""

def generate_phase2_tmr() -> str:
    lines = []

    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION        *)")
    lines.append("(* VOTING ARCHITECTURE: 3-CHANNEL MEDIAN SELECTION, 1oo2 FAILOVER AVERAGE, 1oo1 SENSOR SURVIVAL, TRIP *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "id": 1,
            "name": "STERILE PRODUCT SUPPLY MANIFOLD SANITARY PRESSURE TRANSMITTERS",
            "unit": "bar",
            "chA": "rManifoldPress_ChA_bar",
            "chB": "rManifoldPress_ChB_bar",
            "chC": "rManifoldPress_ChC_bar",
            "hlthA": "bManifoldPress_ChA_Health",
            "hlthB": "bManifoldPress_ChB_Health",
            "hlthC": "bManifoldPress_ChC_Health",
            "voted": "rTMR_ManifoldPress_bar",
            "diffAB": "rManifoldPress_DiffAB_bar",
            "diffBC": "rManifoldPress_DiffBC_bar",
            "diffAC": "rManifoldPress_DiffAC_bar",
            "thresh": "rManifoldPress_Threshold_bar",
            "discAB": "bManifoldPress_Discrepancy_AB",
            "discBC": "bManifoldPress_Discrepancy_BC",
            "discAC": "bManifoldPress_Discrepancy_AC",
            "ton": "ton_ManifoldPress_Discrepancy",
            "degraded": "bManifoldPress_Degraded_1oo2",
            "trip": "bManifoldPress_Fault_Trip",
            "alarm_bit_base": 0,
            "fallback": "2.40",
            "desc": "Liquid buffer manifold sanitary piezo diaphragm"
        },
        {
            "id": 2,
            "name": "ISOLATOR CLEANROOM DIFFERENTIAL STATIC OVERPRESSURE TRANSDUCERS",
            "unit": "Pa",
            "chA": "rIsolatorPress_ChA_Pa",
            "chB": "rIsolatorPress_ChB_Pa",
            "chC": "rIsolatorPress_ChC_Pa",
            "hlthA": "bIsolatorPress_ChA_Health",
            "hlthB": "bIsolatorPress_ChB_Health",
            "hlthC": "bIsolatorPress_ChC_Health",
            "voted": "rTMR_IsolatorPress_Pa",
            "diffAB": "rIsolatorPress_DiffAB_Pa",
            "diffBC": "rIsolatorPress_DiffBC_Pa",
            "diffAC": "rIsolatorPress_DiffAC_Pa",
            "thresh": "rIsolatorPress_Threshold_Pa",
            "discAB": "bIsolatorPress_Discrepancy_AB",
            "discBC": "bIsolatorPress_Discrepancy_BC",
            "discAC": "bIsolatorPress_Discrepancy_AC",
            "ton": "ton_IsolatorPress_Discrepancy",
            "degraded": "bIsolatorPress_Degraded_1oo2",
            "trip": "bIsolatorPress_Fault_Trip",
            "alarm_bit_base": 5,
            "fallback": "45.0",
            "desc": "Isolator chamber positive differential overpressure"
        },
        {
            "id": 3,
            "name": "STERILE AIR HEPA PLENUM LAMINAR FLOW VELOCITY TRANSMITTERS",
            "unit": "m_s",
            "unit_label": "m/s",
            "chA": "rHEPA_Velocity_ChA_m_s",
            "chB": "rHEPA_Velocity_ChB_m_s",
            "chC": "rHEPA_Velocity_ChC_m_s",
            "hlthA": "bHEPA_Velocity_ChA_Health",
            "hlthB": "bHEPA_Velocity_ChB_Health",
            "hlthC": "bHEPA_Velocity_ChC_Health",
            "voted": "rTMR_HEPA_Velocity_m_s",
            "diffAB": "rHEPA_Velocity_DiffAB_m_s",
            "diffBC": "rHEPA_Velocity_DiffBC_m_s",
            "diffAC": "rHEPA_Velocity_DiffAC_m_s",
            "thresh": "rHEPA_Velocity_Threshold_m_s",
            "discAB": "bHEPA_Velocity_Discrepancy_AB",
            "discBC": "bHEPA_Velocity_Discrepancy_BC",
            "discAC": "bHEPA_Velocity_Discrepancy_AC",
            "ton": "ton_HEPA_Velocity_Discrepancy",
            "degraded": "bHEPA_Velocity_Degraded_1oo2",
            "trip": "bHEPA_Velocity_Fault_Trip",
            "alarm_bit_base": 10,
            "fallback": "0.45",
            "desc": "Sterile air HEPA laminar face velocity anemometer"
        },
        {
            "id": 4,
            "name": "STERILE BEVERAGE PRODUCT FEED TEMPERATURE RTD SENSORS",
            "unit": "degC",
            "unit_label": "deg C",
            "chA": "rProductTemp_ChA_degC",
            "chB": "rProductTemp_ChB_degC",
            "chC": "rProductTemp_ChC_degC",
            "hlthA": "bProductTemp_ChA_Health",
            "hlthB": "bProductTemp_ChB_Health",
            "hlthC": "bProductTemp_ChC_Health",
            "voted": "rTMR_ProductTemp_degC",
            "diffAB": "rProductTemp_DiffAB_degC",
            "diffBC": "rProductTemp_DiffBC_degC",
            "diffAC": "rProductTemp_DiffAC_degC",
            "thresh": "rProductTemp_Threshold_degC",
            "discAB": "bProductTemp_Discrepancy_AB",
            "discBC": "bProductTemp_Discrepancy_BC",
            "discAC": "bProductTemp_Discrepancy_AC",
            "ton": "ton_ProductTemp_Discrepancy",
            "degraded": "bProductTemp_Degraded_1oo2",
            "trip": "bProductTemp_Fault_Trip",
            "alarm_bit_base": 15,
            "fallback": "4.0",
            "desc": "Aseptic beverage pipeline Pt100 RTD resistance thermometer"
        },
        {
            "id": 5,
            "name": "VAPORIZED HYDROGEN PEROXIDE (VHP) CONCENTRATION GAS ANALYZERS",
            "unit": "ppm",
            "chA": "rVHP_Conc_ChA_ppm",
            "chB": "rVHP_Conc_ChB_ppm",
            "chC": "rVHP_Conc_ChC_ppm",
            "hlthA": "bVHP_Conc_ChA_Health",
            "hlthB": "bVHP_Conc_ChB_Health",
            "hlthC": "bVHP_Conc_ChC_Health",
            "voted": "rTMR_VHP_Conc_ppm",
            "diffAB": "rVHP_Conc_DiffAB_ppm",
            "diffBC": "rVHP_Conc_DiffBC_ppm",
            "diffAC": "rVHP_Conc_DiffAC_ppm",
            "thresh": "rVHP_Conc_Threshold_ppm",
            "discAB": "bVHP_Conc_Discrepancy_AB",
            "discBC": "bVHP_Conc_Discrepancy_BC",
            "discAC": "bVHP_Conc_Discrepancy_AC",
            "ton": "ton_VHP_Conc_Discrepancy",
            "degraded": "bVHP_Conc_Degraded_1oo2",
            "trip": "bVHP_Conc_Fault_Trip",
            "alarm_bit_base": 20,
            "fallback": "0.0",
            "desc": "Near-infrared spectroscopic VHP vapor gas analyzer"
        },
        {
            "id": 6,
            "name": "ROTARY MONOBLOCK CAROUSEL MASTER ABSOLUTE RESOLVERS",
            "unit": "deg",
            "chA": "rCarouselAngle_ChA_deg",
            "chB": "rCarouselAngle_ChB_deg",
            "chC": "rCarouselAngle_ChC_deg",
            "hlthA": "bResolver_ChA_Health",
            "hlthB": "bResolver_ChB_Health",
            "hlthC": "bResolver_ChC_Health",
            "voted": "rTMR_CarouselAngle_deg",
            "diffAB": "rCarouselAngle_DiffAB_deg",
            "diffBC": "rCarouselAngle_DiffBC_deg",
            "diffAC": "rCarouselAngle_DiffAC_deg",
            "thresh": "rCarouselAngle_Threshold_deg",
            "discAB": "bResolver_Discrepancy_AB",
            "discBC": "bResolver_Discrepancy_BC",
            "discAC": "bResolver_Discrepancy_AC",
            "ton": "ton_Resolver_Discrepancy",
            "degraded": "bResolver_Degraded_1oo2",
            "trip": "bResolver_Fault_Trip",
            "alarm_bit_base": 25,
            "fallback": "0.0",
            "desc": "High-precision rotary carousel optical multi-turn resolver"
        }
    ]

    for t in triads:
        u_str = t.get("unit_label", t["unit"])
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* 1.{t['id']}: 2oo3 VOTING FOR {t['name']} [{u_str}] *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Pairwise Absolute Discrepancy Calculations *)")
        lines.append(f"{t['diffAB']} := ABS({t['chA']} - {t['chB']});")
        lines.append(f"{t['diffBC']} := ABS({t['chB']} - {t['chC']});")
        lines.append(f"{t['diffAC']} := ABS({t['chA']} - {t['chC']});")
        lines.append("")

        lines.append(f"(* Threshold Comparison for Discrepancy Identification *)")
        lines.append(f"{t['discAB']} := ({t['diffAB']} > {t['thresh']}) AND {t['hlthA']} AND {t['hlthB']};")
        lines.append(f"{t['discBC']} := ({t['diffBC']} > {t['thresh']}) AND {t['hlthB']} AND {t['hlthC']};")
        lines.append(f"{t['discAC']} := ({t['diffAC']} > {t['thresh']}) AND {t['hlthA']} AND {t['hlthC']};")
        lines.append("")

        lines.append(f"(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)")
        lines.append(f"{t['ton']}(IN := ({t['discAB']} OR {t['discBC']} OR {t['discAC']}), PT := T#200MS);")
        lines.append("")

        lines.append(f"(* Multi-Tier Voting & Bumpless Failover Selection *)")
        lines.append(f"IF {t['hlthA']} AND {t['hlthB']} AND {t['hlthC']} THEN")
        lines.append(f"    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)")
        lines.append(f"    IF ({t['chA']} >= {t['chB']} AND {t['chA']} <= {t['chC']}) OR ({t['chA']} >= {t['chC']} AND {t['chA']} <= {t['chB']}) THEN")
        lines.append(f"        {t['voted']} := {t['chA']};")
        lines.append(f"    ELSIF ({t['chB']} >= {t['chA']} AND {t['chB']} <= {t['chC']}) OR ({t['chB']} >= {t['chC']} AND {t['chB']} <= {t['chA']}) THEN")
        lines.append(f"        {t['voted']} := {t['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['voted']} := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['degraded']} := FALSE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSIF {t['hlthA']} AND {t['hlthB']} AND NOT {t['hlthC']} THEN")
        lines.append(f"    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chB']}) * 0.5;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSIF {t['hlthA']} AND NOT {t['hlthB']} AND {t['hlthC']} THEN")
        lines.append(f"    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chC']}) * 0.5;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSIF NOT {t['hlthA']} AND {t['hlthB']} AND {t['hlthC']} THEN")
        lines.append(f"    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)")
        lines.append(f"    {t['voted']} := ({t['chB']} + {t['chC']}) * 0.5;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSIF {t['hlthA']} AND NOT {t['hlthB']} AND NOT {t['hlthC']} THEN")
        lines.append(f"    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)")
        lines.append(f"    {t['voted']} := {t['chA']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSIF NOT {t['hlthA']} AND {t['hlthB']} AND NOT {t['hlthC']} THEN")
        lines.append(f"    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)")
        lines.append(f"    {t['voted']} := {t['chB']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSIF NOT {t['hlthA']} AND NOT {t['hlthB']} AND {t['hlthC']} THEN")
        lines.append(f"    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)")
        lines.append(f"    {t['voted']} := {t['chC']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := FALSE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)")
        lines.append(f"    {t['voted']} := {t['fallback']};")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"    {t['trip']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Diagnostics and Alarm Word 1 Bit Packing for {t['name']} *)")
        lines.append(f"IF NOT {t['hlthA']} THEN")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#{1 << t['alarm_bit_base']:08X}; (* Ch A Fault *)")
        lines.append(f"ELSE")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#{1 << t['alarm_bit_base']:08X};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF NOT {t['hlthB']} THEN")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#{1 << (t['alarm_bit_base'] + 1):08X}; (* Ch B Fault *)")
        lines.append(f"ELSE")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#{1 << (t['alarm_bit_base'] + 1):08X};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF NOT {t['hlthC']} THEN")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#{1 << (t['alarm_bit_base'] + 2):08X}; (* Ch C Fault *)")
        lines.append(f"ELSE")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#{1 << (t['alarm_bit_base'] + 2):08X};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF {t['ton']}.Q THEN")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#{1 << (t['alarm_bit_base'] + 3):08X}; (* Discrepancy Active *)")
        lines.append(f"ELSE")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#{1 << (t['alarm_bit_base'] + 3):08X};")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF {t['trip']} THEN")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#{1 << (t['alarm_bit_base'] + 4):08X}; (* Triad Total Trip *)")
        lines.append(f"ELSE")
        lines.append(f"    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#{1 << (t['alarm_bit_base'] + 4):08X};")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase2_tmr()
    print(f"Phase 2 generated: {len(s)} characters, {len(s.splitlines())} lines.")
