"""p6_alarms.py — Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis,
Debounce Timers & Priority Escalation
"""

def generate_p6_alarms() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)")
    a("(*          12 Process Channels x 4 Tiers (HH, H, L, LL) with Hysteresis & Debounce Timers               *)")
    a("(*          Priority Escalation: Diagnostic Warning -> Process Hold -> Emergency Trip                   *)")
    a("(* ==================================================================================================== *)")
    a("")

    alarms = [
        {
            "desc": "Part A Delivery Pressure",
            "tag": "PA",
            "val": "rVoted_Press_PartA_bar",
            "unit": "bar",
            "hh_lim": "rAlarm_PA_HH_Limit_bar",
            "h_lim": "rAlarm_PA_H_Limit_bar",
            "l_lim": "rAlarm_PA_L_Limit_bar",
            "ll_lim": "rAlarm_PA_LL_Limit_bar",
            "db": "rAlarm_PA_Deadband_bar",
            "deb": "rAlarm_PA_Debounce_ms",
            "hh_trip": "bAlarm_PA_HH_Tripped",
            "h_trip": "bAlarm_PA_H_Tripped",
            "l_trip": "bAlarm_PA_L_Tripped",
            "ll_trip": "bAlarm_PA_LL_Tripped",
            "t_hh": "rTimer_PA_HH_ms",
            "t_h": "rTimer_PA_H_ms",
            "t_l": "rTimer_PA_L_ms",
            "t_ll": "rTimer_PA_LL_ms",
        },
        {
            "desc": "Part B Delivery Pressure",
            "tag": "PB",
            "val": "rVoted_Press_PartB_bar",
            "unit": "bar",
            "hh_lim": "rAlarm_PB_HH_Limit_bar",
            "h_lim": "rAlarm_PB_H_Limit_bar",
            "l_lim": "rAlarm_PB_L_Limit_bar",
            "ll_lim": "rAlarm_PB_LL_Limit_bar",
            "db": "rAlarm_PB_Deadband_bar",
            "deb": "rAlarm_PB_Debounce_ms",
            "hh_trip": "bAlarm_PB_HH_Tripped",
            "h_trip": "bAlarm_PB_H_Tripped",
            "l_trip": "bAlarm_PB_L_Tripped",
            "ll_trip": "bAlarm_PB_LL_Tripped",
            "t_hh": "rTimer_PB_HH_ms",
            "t_h": "rTimer_PB_H_ms",
            "t_l": "rTimer_PB_L_ms",
            "t_ll": "rTimer_PB_LL_ms",
        },
        {
            "desc": "Mix Head Discharge Pressure",
            "tag": "MixP",
            "val": "rVoted_Press_MixHead_bar",
            "unit": "bar",
            "hh_lim": "rAlarm_MixP_HH_Limit_bar",
            "h_lim": "rAlarm_MixP_H_Limit_bar",
            "l_lim": "rAlarm_MixP_L_Limit_bar",
            "ll_lim": "rAlarm_MixP_LL_Limit_bar",
            "db": "rAlarm_MixP_Deadband_bar",
            "deb": "rAlarm_MixP_Debounce_ms",
            "hh_trip": "bAlarm_MixP_HH_Tripped",
            "h_trip": "bAlarm_MixP_H_Tripped",
            "l_trip": "bAlarm_MixP_L_Tripped",
            "ll_trip": "bAlarm_MixP_LL_Tripped",
            "t_hh": "rTimer_MixP_HH_ms",
            "t_h": "rTimer_MixP_H_ms",
            "t_l": "rTimer_MixP_L_ms",
            "t_ll": "rTimer_MixP_LL_ms",
        },
        {
            "desc": "Degas Chamber Vacuum Pressure",
            "tag": "Vac",
            "val": "rVoted_Vac_Degas_mbar",
            "unit": "mbar",
            "hh_lim": "rAlarm_Vac_HH_Limit_mbar",
            "h_lim": "rAlarm_Vac_H_Limit_mbar",
            "l_lim": "rAlarm_Vac_L_Limit_mbar",
            "ll_lim": "rAlarm_Vac_LL_Limit_mbar",
            "db": "rAlarm_Vac_Deadband_mbar",
            "deb": "rAlarm_Vac_Debounce_ms",
            "hh_trip": "bAlarm_Vac_HH_Tripped",
            "h_trip": "bAlarm_Vac_H_Tripped",
            "l_trip": "bAlarm_Vac_L_Tripped",
            "ll_trip": "bAlarm_Vac_LL_Tripped",
            "t_hh": "rTimer_Vac_HH_ms",
            "t_h": "rTimer_Vac_H_ms",
            "t_l": "rTimer_Vac_L_ms",
            "t_ll": "rTimer_Vac_LL_ms",
        },
        {
            "desc": "Part A Material Temperature",
            "tag": "TempA",
            "val": "rIn_Temp_PartA_degC",
            "unit": "deg C",
            "hh_lim": "rAlarm_TempA_HH_Limit_C",
            "h_lim": "rAlarm_TempA_H_Limit_C",
            "l_lim": "rAlarm_TempA_L_Limit_C",
            "ll_lim": "rAlarm_TempA_LL_Limit_C",
            "db": "rAlarm_TempA_Deadband_C",
            "deb": "rAlarm_TempA_Debounce_ms",
            "hh_trip": "bAlarm_TempA_HH_Tripped",
            "h_trip": "bAlarm_TempA_H_Tripped",
            "l_trip": "bAlarm_TempA_L_Tripped",
            "ll_trip": "bAlarm_TempA_LL_Tripped",
            "t_hh": "rTimer_TempA_HH_ms",
            "t_h": "rTimer_TempA_H_ms",
            "t_l": "rTimer_TempA_L_ms",
            "t_ll": "rTimer_TempA_LL_ms",
        },
        {
            "desc": "Part B Material Temperature",
            "tag": "TempB",
            "val": "rIn_Temp_PartB_degC",
            "unit": "deg C",
            "hh_lim": "rAlarm_TempB_HH_Limit_C",
            "h_lim": "rAlarm_TempB_H_Limit_C",
            "l_lim": "rAlarm_TempB_L_Limit_C",
            "ll_lim": "rAlarm_TempB_LL_Limit_C",
            "db": "rAlarm_TempB_Deadband_C",
            "deb": "rAlarm_TempB_Debounce_ms",
            "hh_trip": "bAlarm_TempB_HH_Tripped",
            "h_trip": "bAlarm_TempB_H_Tripped",
            "l_trip": "bAlarm_TempB_L_Tripped",
            "ll_trip": "bAlarm_TempB_LL_Tripped",
            "t_hh": "rTimer_TempB_HH_ms",
            "t_h": "rTimer_TempB_H_ms",
            "t_l": "rTimer_TempB_L_ms",
            "t_ll": "rTimer_TempB_LL_ms",
        },
        {
            "desc": "Mix Head Nozzle Temperature",
            "tag": "TempNoz",
            "val": "rIn_Temp_MixNozzle_degC",
            "unit": "deg C",
            "hh_lim": "rAlarm_TempNoz_HH_Limit_C",
            "h_lim": "rAlarm_TempNoz_H_Limit_C",
            "l_lim": "rAlarm_TempNoz_L_Limit_C",
            "ll_lim": "rAlarm_TempNoz_LL_Limit_C",
            "db": "rAlarm_TempNoz_Deadband_C",
            "deb": "rAlarm_TempNoz_Debounce_ms",
            "hh_trip": "bAlarm_TempNoz_HH_Tripped",
            "h_trip": "bAlarm_TempNoz_H_Tripped",
            "l_trip": "bAlarm_TempNoz_L_Tripped",
            "ll_trip": "bAlarm_TempNoz_LL_Tripped",
            "t_hh": "rTimer_TempNoz_HH_ms",
            "t_h": "rTimer_TempNoz_H_ms",
            "t_l": "rTimer_TempNoz_L_ms",
            "t_ll": "rTimer_TempNoz_LL_ms",
        },
        {
            "desc": "Bead Width Tracking Error",
            "tag": "WidthErr",
            "val": "rOut_BeadWidthError_mm",
            "unit": "mm",
            "hh_lim": "rAlarm_WidthErr_HH_Limit_mm",
            "h_lim": "rAlarm_WidthErr_H_Limit_mm",
            "l_lim": "rAlarm_WidthErr_L_Limit_mm",
            "ll_lim": "rAlarm_WidthErr_LL_Limit_mm",
            "db": "rAlarm_WidthErr_Deadband_mm",
            "deb": "rAlarm_WidthErr_Debounce_ms",
            "hh_trip": "bAlarm_WidthErr_HH_Tripped",
            "h_trip": "bAlarm_WidthErr_H_Tripped",
            "l_trip": "bAlarm_WidthErr_L_Tripped",
            "ll_trip": "bAlarm_WidthErr_LL_Tripped",
            "t_hh": "rTimer_WidthErr_HH_ms",
            "t_h": "rTimer_WidthErr_H_ms",
            "t_l": "rTimer_WidthErr_L_ms",
            "t_ll": "rTimer_WidthErr_LL_ms",
        },
        {
            "desc": "Bead Height Tracking Error",
            "tag": "HeightErr",
            "val": "rOut_BeadHeightError_mm",
            "unit": "mm",
            "hh_lim": "rAlarm_HeightErr_HH_Limit_mm",
            "h_lim": "rAlarm_HeightErr_H_Limit_mm",
            "l_lim": "rAlarm_HeightErr_L_Limit_mm",
            "ll_lim": "rAlarm_HeightErr_LL_Limit_mm",
            "db": "rAlarm_HeightErr_Deadband_mm",
            "deb": "rAlarm_HeightErr_Debounce_ms",
            "hh_trip": "bAlarm_HeightErr_HH_Tripped",
            "h_trip": "bAlarm_HeightErr_H_Tripped",
            "l_trip": "bAlarm_HeightErr_L_Tripped",
            "ll_trip": "bAlarm_HeightErr_LL_Tripped",
            "t_hh": "rTimer_HeightErr_HH_ms",
            "t_h": "rTimer_HeightErr_H_ms",
            "t_l": "rTimer_HeightErr_L_ms",
            "t_ll": "rTimer_HeightErr_LL_ms",
        },
        {
            "desc": "Dynamic Volumetric Mix Ratio Error",
            "tag": "RatioErr",
            "val": "(rOut_ActualMixRatio_A_to_B - rIn_TargetMixRatio_A_to_B)",
            "unit": "ratio",
            "hh_lim": "rAlarm_RatioErr_HH_Limit",
            "h_lim": "rAlarm_RatioErr_H_Limit",
            "l_lim": "rAlarm_RatioErr_L_Limit",
            "ll_lim": "rAlarm_RatioErr_LL_Limit",
            "db": "rAlarm_RatioErr_Deadband",
            "deb": "rAlarm_RatioErr_Debounce_ms",
            "hh_trip": "bAlarm_RatioErr_HH_Tripped",
            "h_trip": "bAlarm_RatioErr_H_Tripped",
            "l_trip": "bAlarm_RatioErr_L_Tripped",
            "ll_trip": "bAlarm_RatioErr_LL_Tripped",
            "t_hh": "rTimer_RatioErr_HH_ms",
            "t_h": "rTimer_RatioErr_H_ms",
            "t_l": "rTimer_RatioErr_L_ms",
            "t_ll": "rTimer_RatioErr_LL_ms",
        },
        {
            "desc": "Total Volumetric Flow Rate",
            "tag": "Flow",
            "val": "rOut_VolumetricFlowRate_mLs",
            "unit": "mL/s",
            "hh_lim": "rAlarm_Flow_HH_Limit_mLs",
            "h_lim": "rAlarm_Flow_H_Limit_mLs",
            "l_lim": "rAlarm_Flow_L_Limit_mLs",
            "ll_lim": "rAlarm_Flow_LL_Limit_mLs",
            "db": "rAlarm_Flow_Deadband_mLs",
            "deb": "rAlarm_Flow_Debounce_ms",
            "hh_trip": "bAlarm_Flow_HH_Tripped",
            "h_trip": "bAlarm_Flow_H_Tripped",
            "l_trip": "bAlarm_Flow_L_Tripped",
            "ll_trip": "bAlarm_Flow_LL_Tripped",
            "t_hh": "rTimer_Flow_HH_ms",
            "t_h": "rTimer_Flow_H_ms",
            "t_l": "rTimer_Flow_L_ms",
            "t_ll": "rTimer_Flow_LL_ms",
        },
        {
            "desc": "Apparent Thixotropic Viscosity",
            "tag": "Visc",
            "val": "rOut_EstimatedViscosity_Pa_s",
            "unit": "Pa.s",
            "hh_lim": "rAlarm_Visc_HH_Limit_Pas",
            "h_lim": "rAlarm_Visc_H_Limit_Pas",
            "l_lim": "rAlarm_Visc_L_Limit_Pas",
            "ll_lim": "rAlarm_Visc_LL_Limit_Pas",
            "db": "rAlarm_Visc_Deadband_Pas",
            "deb": "rAlarm_Visc_Debounce_ms",
            "hh_trip": "bAlarm_Visc_HH_Tripped",
            "h_trip": "bAlarm_Visc_H_Tripped",
            "l_trip": "bAlarm_Visc_L_Tripped",
            "ll_trip": "bAlarm_Visc_LL_Tripped",
            "t_hh": "rTimer_Visc_HH_ms",
            "t_h": "rTimer_Visc_H_ms",
            "t_l": "rTimer_Visc_L_ms",
            "t_ll": "rTimer_Visc_LL_ms",
        }
    ]

    for alm in alarms:
        a(f"(* -------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM CHANNEL: {alm['desc'].upper()} [{alm['unit']}] *)")
        a(f"(* -------------------------------------------------------------------------------------------------- *)")
        # High-High (HH)
        a(f"(* High-High (HH) Trip Evaluation *)")
        a(f"IF ({alm['val']} >= {alm['hh_lim']}) THEN")
        a(f"    {alm['t_hh']} := {alm['t_hh']} + (rTs * 1000.0);")
        a(f"    IF {alm['t_hh']} >= {alm['deb']} THEN")
        a(f"        {alm['hh_trip']} := TRUE; (* Latched Emergency Trip *)")
        a(f"    END_IF;")
        a(f"ELSIF {alm['val']} <= ({alm['hh_lim']} - {alm['db']}) THEN")
        a(f"    {alm['t_hh']} := MAX(0.0, {alm['t_hh']} - (rTs * 1000.0 * 2.0));")
        a(f"    IF bCmd_ResetAlarms THEN")
        a(f"        {alm['hh_trip']} := FALSE; (* Unlatch upon operator reset *)")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        # High (H)
        a(f"(* High (H) Warning Evaluation *)")
        a(f"IF ({alm['val']} >= {alm['h_lim']}) THEN")
        a(f"    {alm['t_h']} := {alm['t_h']} + (rTs * 1000.0);")
        a(f"    IF {alm['t_h']} >= {alm['deb']} THEN")
        a(f"        {alm['h_trip']} := TRUE; (* High Warning Active *)")
        a(f"    END_IF;")
        a(f"ELSIF {alm['val']} <= ({alm['h_lim']} - {alm['db']}) THEN")
        a(f"    {alm['t_h']} := 0.0;")
        a(f"    {alm['h_trip']} := FALSE; (* Auto-clear Warning *)")
        a(f"END_IF;")
        a("")
        # Low (L)
        a(f"(* Low (L) Warning Evaluation *)")
        a(f"IF ({alm['val']} <= {alm['l_lim']}) THEN")
        a(f"    {alm['t_l']} := {alm['t_l']} + (rTs * 1000.0);")
        a(f"    IF {alm['t_l']} >= {alm['deb']} THEN")
        a(f"        {alm['l_trip']} := TRUE; (* Low Warning Active *)")
        a(f"    END_IF;")
        a(f"ELSIF {alm['val']} >= ({alm['l_lim']} + {alm['db']}) THEN")
        a(f"    {alm['t_l']} := 0.0;")
        a(f"    {alm['l_trip']} := FALSE; (* Auto-clear Warning *)")
        a(f"END_IF;")
        a("")
        # Low-Low (LL)
        a(f"(* Low-Low (LL) Trip Evaluation *)")
        a(f"IF ({alm['val']} <= {alm['ll_lim']}) THEN")
        a(f"    {alm['t_ll']} := {alm['t_ll']} + (rTs * 1000.0);")
        a(f"    IF {alm['t_ll']} >= {alm['deb']} THEN")
        a(f"        {alm['ll_trip']} := TRUE; (* Latched Emergency Trip *)")
        a(f"    END_IF;")
        a(f"ELSIF {alm['val']} >= ({alm['ll_lim']} + {alm['db']}) THEN")
        a(f"    {alm['t_ll']} := MAX(0.0, {alm['t_ll']} - (rTs * 1000.0 * 2.0));")
        a(f"    IF bCmd_ResetAlarms THEN")
        a(f"        {alm['ll_trip']} := FALSE; (* Unlatch upon operator reset *)")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    a("(* -------------------------------------------------------------------------------------------------- *)")
    a("(* MASTER ISA-18.2 ALARM SYNTHESIS & PRIORITY ESCALATION                                              *)")
    a("(* -------------------------------------------------------------------------------------------------- *)")
    # Trip fault boolean synthesis
    hh_trips = " OR ".join([f"{alm['hh_trip']}" for alm in alarms])
    ll_trips = " OR ".join([f"{alm['ll_trip']}" for alm in alarms])
    h_trips = " OR ".join([f"{alm['h_trip']}" for alm in alarms])
    l_trips = " OR ".join([f"{alm['l_trip']}" for alm in alarms])

    a(f"bOut_FaultActive := {hh_trips} OR")
    a(f"                    {ll_trips} OR")
    a(f"                    bFailed_Press_PartA OR bFailed_Press_PartB OR bFailed_Press_MixHead OR bFailed_Vac_Degas OR")
    a(f"                    bLatchedSafetyFault OR bOverpressureBurstDiscTripped;")
    a("")
    a(f"bOut_WarningActive := {h_trips} OR")
    a(f"                      {l_trips} OR")
    a(f"                      bDegraded_Press_PartA OR bDegraded_Press_PartB OR bDegraded_Press_MixHead OR bDegraded_Vac_Degas OR")
    a(f"                      (rIn_DrumLevelA_Pct <= 15.0) OR (rIn_DrumLevelB_Pct <= 15.0);")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p6_alarms()
    print(f"p6_alarms: {len(content):,} chars, {len(content.splitlines()):,} lines")
