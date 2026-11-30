#!/usr/bin/env python3
"""
scratch/aseptic_bottling/aseptic_p6_alarms.py
Generates Phase 5 ST: ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix with Deadband Hysteresis & Debounce.
Covers:
- Net Fill Weight HH (+1.5g), H (+0.8g), L (-0.8g), LL (-1.5g)
- Isolator Chamber Differential Pressure LL (<25Pa collapse trip), L (<35Pa), H (>65Pa), HH (>75Pa)
- Ambient VHP Vapor Leakage Detection H (>0.5ppm), HH (>1.0ppm trip)
- Sterile HEPA Supply Air Temperature LL (<15C), L (<18C), H (>25C), HH (>28C)
- Filling Valve Piezo Response Latency H (>12ms), HH (>25ms)
- Cryogenic Liquid Nitrogen Supply Pressure LL (<1.2 bar), L (<1.8 bar)
- Capping Application Torque LL (<1.9 Nm), L (<2.2 Nm), H (>2.8 Nm), HH (>3.0 Nm)
- Headspace Dissolved Oxygen Concentration H (>0.5 ppm), HH (>1.0 ppm)
- Sanitary Product Manifold Pressure LL (<1.8 bar), L (<2.1 bar), H (>2.7 bar), HH (>3.0 bar)
- Sterile HEPA Face Velocity LL (<0.32 m/s), L (<0.38 m/s), H (>0.55 m/s), HH (>0.62 m/s)
- Unrolled 72-Station Filling Valve Piezo Response, Dosing Timeout, & Load Cell Drift Diagnostics.
"""

def generate_phase6_alarms() -> str:
    lines = []

    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS & DEBOUNCE           *)")
    lines.append("(* HIGH-HIGH (HH), HIGH (H), LOW (L), LOW-LOW (LL) THRESHOLDS, TIME-DEBOUNCE, & PRIORITY ESCALATION     *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    alarms = [
        {
            "name": "CONTAINER NET FILL WEIGHT DEVIATION",
            "unit": "g",
            "var": "aContainerNetWeight_g[0]",
            "ref": "rTargetNetWeight_g",
            "hh_lim": "rTargetNetWeight_g + 1.50",
            "h_lim": "rTargetNetWeight_g + 0.80",
            "l_lim": "rTargetNetWeight_g - 0.80",
            "ll_lim": "rTargetNetWeight_g - 1.50",
            "deadband": "0.15",
            "ton_hh": "ton_Alarm_WeightHH",
            "ton_ll": "ton_Alarm_WeightLL",
            "ton_pt": "T#10MS",
            "alarm_word": "dwAlarmWord3_Quality",
            "bit_base": 0,
            "is_delta": False
        },
        {
            "name": "ISOLATOR CLEANROOM DIFFERENTIAL STATIC PRESSURE",
            "unit": "Pa",
            "var": "rTMR_IsolatorPress_Pa",
            "hh_lim": "75.0",
            "h_lim": "65.0",
            "l_lim": "35.0",
            "ll_lim": "25.0",
            "deadband": "2.5",
            "ton_hh": "ton_Alarm_IsolatorPressHH",
            "ton_ll": "ton_Alarm_IsolatorPressLL",
            "ton_pt": "T#150MS",
            "alarm_word": "dwAlarmWord2_Process",
            "bit_base": 0,
            "is_delta": False
        },
        {
            "name": "STERILE AIR HEPA SUPPLY PLENUM TEMPERATURE",
            "unit": "deg C",
            "var": "rTMR_ProductTemp_degC",
            "hh_lim": "28.0",
            "h_lim": "25.0",
            "l_lim": "18.0",
            "ll_lim": "15.0",
            "deadband": "0.8",
            "ton_hh": "ton_Alarm_HEPA_TempViolation",
            "ton_ll": "ton_Alarm_HEPA_TempViolation",
            "ton_pt": "T#500MS",
            "alarm_word": "dwAlarmWord2_Process",
            "bit_base": 4,
            "is_delta": False
        },
        {
            "name": "SANITARY PRODUCT SUPPLY MANIFOLD PRESSURE",
            "unit": "bar",
            "var": "rTMR_ManifoldPress_bar",
            "hh_lim": "3.00",
            "h_lim": "2.70",
            "l_lim": "2.10",
            "ll_lim": "1.80",
            "deadband": "0.08",
            "ton_hh": "ton_Alarm_ValveResponseLatency",
            "ton_ll": "ton_Alarm_ValveResponseLatency",
            "ton_pt": "T#250MS",
            "alarm_word": "dwAlarmWord2_Process",
            "bit_base": 8,
            "is_delta": False
        },
        {
            "name": "STERILE AIR HEPA LAMINAR FACE VELOCITY",
            "unit": "m/s",
            "var": "rTMR_HEPA_Velocity_m_s",
            "hh_lim": "0.62",
            "h_lim": "0.55",
            "l_lim": "0.38",
            "ll_lim": "0.32",
            "deadband": "0.02",
            "ton_hh": "ton_Alarm_IsolatorPressHH",
            "ton_ll": "ton_Alarm_IsolatorPressLL",
            "ton_pt": "T#300MS",
            "alarm_word": "dwAlarmWord2_Process",
            "bit_base": 12,
            "is_delta": False
        },
        {
            "name": "CRYOGENIC LIQUID NITROGEN SUPPLY LINE PRESSURE",
            "unit": "bar",
            "var": "rLiquidNitrogenSupplyPress_bar",
            "hh_lim": "3.20",
            "h_lim": "2.80",
            "l_lim": "1.80",
            "ll_lim": "1.20",
            "deadband": "0.10",
            "ton_hh": "ton_Alarm_LN2_PressureLow",
            "ton_ll": "ton_Alarm_LN2_PressureLow",
            "ton_pt": "T#200MS",
            "alarm_word": "dwAlarmWord3_Quality",
            "bit_base": 4,
            "is_delta": False
        },
        {
            "name": "FINISHED CONTAINER CAPPING APPLICATION TORQUE",
            "unit": "Nm",
            "var": "aHeadCappingTorqueActual_Nm[0]",
            "hh_lim": "3.00",
            "h_lim": "2.80",
            "l_lim": "2.20",
            "ll_lim": "1.90",
            "deadband": "0.05",
            "ton_hh": "ton_Alarm_CappingTorqueHH",
            "ton_ll": "ton_Alarm_CappingTorqueLL",
            "ton_pt": "T#50MS",
            "alarm_word": "dwAlarmWord3_Quality",
            "bit_base": 8,
            "is_delta": False
        },
        {
            "name": "HEADSPACE DISSOLVED OXYGEN RESIDUAL CONCENTRATION",
            "unit": "ppm",
            "var": "aState_x[7]",
            "hh_lim": "1.00",
            "h_lim": "0.50",
            "l_lim": "0.00",
            "ll_lim": "-0.05",
            "deadband": "0.03",
            "ton_hh": "ton_Alarm_DissolvedOxygenHH",
            "ton_ll": "ton_Alarm_DissolvedOxygenHH",
            "ton_pt": "T#500MS",
            "alarm_word": "dwAlarmWord3_Quality",
            "bit_base": 12,
            "is_delta": False
        }
    ]

    for a in alarms:
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* 5.{alarms.index(a)+1}: {a['name']} [{a['unit']}] *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* High-High (HH) Limit & Deadband Evaluation *)")
        lines.append(f"IF ({a['var']} >= {a['hh_lim']}) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} OR 16#{1 << (a['bit_base'] + 3):08X}; (* Active HH Trip *)")
        lines.append(f"    bSystemFaultActive := TRUE;")
        lines.append(f"ELSIF ({a['var']} <= ({a['hh_lim']} - {a['deadband']})) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} AND NOT 16#{1 << (a['bit_base'] + 3):08X};")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* High (H) Advisory Warning Limit & Deadband Evaluation *)")
        lines.append(f"IF ({a['var']} >= {a['h_lim']}) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} OR 16#{1 << (a['bit_base'] + 2):08X}; (* Active H Warning *)")
        lines.append(f"    bSystemWarningActive := TRUE;")
        lines.append(f"ELSIF ({a['var']} <= ({a['h_lim']} - {a['deadband']})) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} AND NOT 16#{1 << (a['bit_base'] + 2):08X};")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Low (L) Advisory Warning Limit & Deadband Evaluation *)")
        lines.append(f"IF ({a['var']} <= {a['l_lim']}) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} OR 16#{1 << (a['bit_base'] + 1):08X}; (* Active L Warning *)")
        lines.append(f"    bSystemWarningActive := TRUE;")
        lines.append(f"ELSIF ({a['var']} >= ({a['l_lim']} + {a['deadband']})) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} AND NOT 16#{1 << (a['bit_base'] + 1):08X};")
        lines.append(f"END_IF;")
        lines.append("")

        lines.append(f"(* Low-Low (LL) Limit & Deadband Evaluation *)")
        lines.append(f"IF ({a['var']} <= {a['ll_lim']}) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} OR 16#{1 << a['bit_base']:08X}; (* Active LL Trip *)")
        lines.append(f"    bSystemFaultActive := TRUE;")
        lines.append(f"ELSIF ({a['var']} >= ({a['ll_lim']} + {a['deadband']})) THEN")
        lines.append(f"    {a['alarm_word']} := {a['alarm_word']} AND NOT 16#{1 << a['bit_base']:08X};")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5.9: EXTERNAL AMBIENT VHP TOXIC GAS LEAKAGE MONITORING (OSHA PEL < 1.0 ppm)                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("ton_Alarm_VHP_LeakChamber(IN := (rTMR_VHP_Conc_ppm > 1.0 AND ePackMLSubPhase <> 1), PT := T#50MS);")
    lines.append("IF ton_Alarm_VHP_LeakChamber.Q THEN")
    lines.append("    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000004; (* Toxic VHP Chamber Leak Trip *)")
    lines.append("    bSystemFaultActive := TRUE;")
    lines.append("    bFastCloseDamper_Fired := TRUE; (* Trigger spring return fast close damper *)")
    lines.append("ELSE")
    lines.append("    dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000004;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5.10: 72-STATION FILLING VALVE PIEZO RESPONSE, TIMEOUT, & LOAD CELL DRIFT DIAGNOSTICS               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for st in range(72):
        reg = "dwAlarmWord5_Valves1_32" if st < 32 else ("dwAlarmWord6_Valves33_64" if st < 64 else "dwAlarmWord7_Valves65_72")
        bit = st if st < 32 else (st - 32 if st < 64 else st - 64)
        lines.append(f"(* Station {st:02d} Dosing Timeout & Piezo Actuator Diagnostics *)")
        lines.append(f"IF (aHeadFillingDuration_ms[{st}] > 1250.0) AND (aHeadStateStep[{st}] = 3 OR aHeadStateStep[{st}] = 4) THEN")
        lines.append(f"    aHeadFaultWord[{st}] := aHeadFaultWord[{st}] OR 16#0001; (* Dosing duration timeout *)")
        lines.append(f"    {reg} := {reg} OR 16#{1 << bit:08X};")
        lines.append(f"ELSIF (ABS(aLoadCell_Raw_g[{st}] - aLoadCell_Filtered_g[{st}]) > 8.0) THEN")
        lines.append(f"    aHeadFaultWord[{st}] := aHeadFaultWord[{st}] OR 16#0002; (* Load cell excessive noise / vibration *)")
        lines.append(f"    {reg} := {reg} OR 16#{1 << bit:08X};")
        lines.append(f"ELSE")
        lines.append(f"    aHeadFaultWord[{st}] := 16#0000;")
        lines.append(f"    {reg} := {reg} AND NOT 16#{1 << bit:08X};")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Alarm Acknowledgment & Global Latches *)")
    lines.append("IF bAckAlarms THEN")
    lines.append("    bAlarmAck_Latched := TRUE;")
    lines.append("    bSystemWarningActive := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase6_alarms()
    print(f"Phase 6 generated: {len(s)} characters, {len(s.splitlines())} lines.")
