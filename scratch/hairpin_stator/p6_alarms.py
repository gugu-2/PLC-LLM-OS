"""
p6_alarms.py — Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management
24 process channels explicitly unrolled with HH, H, L, LL limits, deadband
hysteresis, ON/OFF debounce timers, state-based suppression, latching, and
first-out root-cause identification.
"""

def generate_p6_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS,   *)")
    lines.append("(*          DEBOUNCE TIMERS, STATE SUPPRESSION & FIRST-OUT ROOT CAUSE CAPTURE   *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* --- 5.1 Map Physical & Voted Process Variables to 24 Alarm Channels --- *)")
    pv_map = [
        (1,  "rWireTensionMeas_N",         "Copper wire straightening tension [N]"),
        (2,  "rVotedMandrelPos_deg",       "3D crowning mandrel angle [deg]"),
        (3,  "rCrownHeightMeas_mm",        "Hairpin crown height [mm]"),
        (4,  "rVotedLaserPower_W",         "CO2 ablation laser optical power [W]"),
        (5,  "rFiberLaserPowerMeas_W",     "Pulsed fiber laser optical power [W]"),
        (6,  "rAblationCycleTimeMeas_ms",  "Dual-head ablation cycle time per pin [ms]"),
        (7,  "aStateX[3]",                 "Estimated copper-enamel ablation temp [deg C]"),
        (8,  "rFumeDiffPress_Pa",          "HEPA fume extraction differential pressure [Pa]"),
        (9,  "rVotedAssistPress_bar",      "Cross-jet N2/CDA assist gas pressure [bar]"),
        (10, "rVotedLaserTemp_degC",       "Laser optical head cooling temp [deg C]"),
        (11, "rCoolantFlow_lmin",          "Chiller coolant flow rate [l/min]"),
        (12, "rStripLengthMeas_mm",        "Triangulation stripped copper length [mm]"),
        (13, "rCuResidueIndex_pct",        "UV fluorescence copper residue index [%]"),
        (14, "rPinGapMeas_um",             "Weld seam tangential pin gap [um]"),
        (15, "rVotedPinTipZ_um",           "Pin-tip Z coplanarity error [um]"),
        (16, "rVotedPressForce_kN",        "Stage-1 approach insertion force [kN]"),
        (17, "rVotedPressForce_kN",        "Stage-2 high-force 80 kN insertion peak [kN]"),
        (18, "rSlotLinerStiffness_kNmm",   "Slot-liner insertion contact stiffness [kN/mm]"),
        (19, "rPressRamPosMeas_mm",        "80 kN insertion press ram position [mm]"),
        (20, "rBasketIndexErr_um",         "48-slot rotary basket angular runout [um]"),
        (21, "rEnclosureHumidity_pct",     "Laser optics dry-air relative humidity [%]"),
        (22, "rGalvoMirrorTemp_degC",      "2D galvo scan actuator block temp [deg C]"),
        (23, "rServoDCBus_V",              "Common servo regenerative DC bus [V]"),
        (24, "rActualCycleTime_s",         "Total stator cycle tact time [s]"),
    ]
    for ch, var, desc in pv_map:
        lines.append(f"aAlm_PV[{ch}] := {var}; (* {desc} *)")
    lines.append("")
    lines.append("(* --- 5.2 Dynamic State-Based ISA-18.2 Alarm Shelving / Suppression Masks --- *)")
    lines.append("aAlm_Suppressed[1]  := (iPackMLState <> 6) OR (iExecSubStep < 20) OR (iExecSubStep > 40);")
    lines.append("aAlm_Suppressed[2]  := (iPackMLState <> 6) OR (iExecSubStep < 20) OR (iExecSubStep > 40);")
    lines.append("aAlm_Suppressed[3]  := (iPackMLState <> 6) OR (iExecSubStep <> 40);")
    lines.append("aAlm_Suppressed[4]  := (NOT xCmdCO2FireEnable);")
    lines.append("aAlm_Suppressed[5]  := (NOT xCmdFiberFireEnable);")
    lines.append("aAlm_Suppressed[6]  := (iPackMLState <> 6) OR (iExecSubStep <> 80);")
    lines.append("aAlm_Suppressed[7]  := (iPackMLState <> 6) OR (iExecSubStep < 60) OR (iExecSubStep > 80);")
    lines.append("aAlm_Suppressed[8]  := (NOT xCmdFumeExtractorRun);")
    lines.append("aAlm_Suppressed[9]  := (iPackMLState = 2) OR (iPackMLState = 9);")
    lines.append("aAlm_Suppressed[10] := FALSE;")
    lines.append("aAlm_Suppressed[11] := (iPackMLState = 2);")
    lines.append("aAlm_Suppressed[12] := (iPackMLState <> 6) OR (iExecSubStep <> 90);")
    lines.append("aAlm_Suppressed[13] := (iPackMLState <> 6) OR (iExecSubStep < 80) OR (iExecSubStep > 90);")
    lines.append("aAlm_Suppressed[14] := (iPackMLState <> 6) OR (iExecSubStep <> 110);")
    lines.append("aAlm_Suppressed[15] := (iPackMLState <> 6) OR (iExecSubStep <> 150);")
    lines.append("aAlm_Suppressed[16] := (iPackMLState <> 6) OR (iExecSubStep <> 120);")
    lines.append("aAlm_Suppressed[17] := (iPackMLState <> 6) OR (iExecSubStep <> 130);")
    lines.append("aAlm_Suppressed[18] := (iPackMLState <> 6) OR ((iExecSubStep <> 120) AND (iExecSubStep <> 130));")
    lines.append("aAlm_Suppressed[19] := (iPackMLState = 2);")
    lines.append("aAlm_Suppressed[20] := (iPackMLState <> 6) OR (iExecSubStep <> 100);")
    lines.append("aAlm_Suppressed[21] := FALSE;")
    lines.append("aAlm_Suppressed[22] := FALSE;")
    lines.append("aAlm_Suppressed[23] := (NOT xSafeOut_MainPowerEnable);")
    lines.append("aAlm_Suppressed[24] := (iPackMLState <> 6) OR (iExecSubStep <> 170);")
    lines.append("")
    lines.append("(* --- 5.3 Operator Acknowledge & First-Out Reset --- *)")
    lines.append("IF xCmdAlarmAckAll THEN")
    lines.append("    FOR iLoopI := 1 TO 24 DO")
    lines.append("        IF (NOT aAlm_ActiveHH[iLoopI]) AND (NOT aAlm_ActiveLL[iLoopI]) AND")
    lines.append("           (NOT aAlm_ActiveH[iLoopI]) AND (NOT aAlm_ActiveL[iLoopI]) THEN")
    lines.append("            aAlm_Latched[iLoopI] := FALSE;")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("    IF (iActiveCriticalAlarms = 0) AND (iActiveHighAlarms = 0) THEN")
    lines.append("        iFirstOutAlarmID := 0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("iActiveCriticalAlarms := 0;")
    lines.append("iActiveHighAlarms := 0;")
    lines.append("")

    lines.append("(* --- 5.4 Explicit 24-Channel Multi-Tier HH/H/L/LL Hysteresis & Debounce Logic --- *)")
    for ch, var, desc in pv_map:
        lines.append(f"(* ISA-18.2 Channel {ch:02d}: {desc} *)")
        lines.append(f"IF NOT aAlm_Suppressed[{ch}] THEN")
        lines.append(f"    (* Priority 1 High-High (HH) Pickup & Hysteresis Dropout *)")
        lines.append(f"    IF aAlm_PV[{ch}] >= aAlm_HH_Lim[{ch}] THEN")
        lines.append(f"        aAlm_TimerHH_s[{ch}] := aAlm_TimerHH_s[{ch}] + rTs;")
        lines.append(f"        IF aAlm_TimerHH_s[{ch}] >= aAlm_DebounceOn_s[{ch}] THEN")
        lines.append(f"            aAlm_TimerHH_s[{ch}] := aAlm_DebounceOn_s[{ch}];")
        lines.append(f"            aAlm_ActiveHH[{ch}] := TRUE;")
        lines.append(f"            aAlm_Latched[{ch}] := TRUE;")
        lines.append(f"            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := {ch}; END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF aAlm_PV[{ch}] < (aAlm_HH_Lim[{ch}] - aAlm_Hyst[{ch}]) THEN")
        lines.append(f"        aAlm_TimerHH_s[{ch}] := 0.0;")
        lines.append(f"        aAlm_ActiveHH[{ch}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* Priority 2 High (H) Pickup & Hysteresis Dropout *)")
        lines.append(f"    IF aAlm_PV[{ch}] >= aAlm_H_Lim[{ch}] THEN")
        lines.append(f"        aAlm_TimerH_s[{ch}] := aAlm_TimerH_s[{ch}] + rTs;")
        lines.append(f"        IF aAlm_TimerH_s[{ch}] >= aAlm_DebounceOn_s[{ch}] THEN")
        lines.append(f"            aAlm_TimerH_s[{ch}] := aAlm_DebounceOn_s[{ch}];")
        lines.append(f"            aAlm_ActiveH[{ch}] := TRUE;")
        lines.append(f"            aAlm_Latched[{ch}] := TRUE;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF aAlm_PV[{ch}] < (aAlm_H_Lim[{ch}] - aAlm_Hyst[{ch}]) THEN")
        lines.append(f"        aAlm_TimerH_s[{ch}] := 0.0;")
        lines.append(f"        aAlm_ActiveH[{ch}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* Priority 2 Low (L) Pickup & Hysteresis Dropout *)")
        lines.append(f"    IF aAlm_PV[{ch}] <= aAlm_L_Lim[{ch}] THEN")
        lines.append(f"        aAlm_TimerL_s[{ch}] := aAlm_TimerL_s[{ch}] + rTs;")
        lines.append(f"        IF aAlm_TimerL_s[{ch}] >= aAlm_DebounceOn_s[{ch}] THEN")
        lines.append(f"            aAlm_TimerL_s[{ch}] := aAlm_DebounceOn_s[{ch}];")
        lines.append(f"            aAlm_ActiveL[{ch}] := TRUE;")
        lines.append(f"            aAlm_Latched[{ch}] := TRUE;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF aAlm_PV[{ch}] > (aAlm_L_Lim[{ch}] + aAlm_Hyst[{ch}]) THEN")
        lines.append(f"        aAlm_TimerL_s[{ch}] := 0.0;")
        lines.append(f"        aAlm_ActiveL[{ch}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append("")
        lines.append(f"    (* Priority 1 Low-Low (LL) Pickup & Hysteresis Dropout *)")
        lines.append(f"    IF aAlm_PV[{ch}] <= aAlm_LL_Lim[{ch}] THEN")
        lines.append(f"        aAlm_TimerLL_s[{ch}] := aAlm_TimerLL_s[{ch}] + rTs;")
        lines.append(f"        IF aAlm_TimerLL_s[{ch}] >= aAlm_DebounceOn_s[{ch}] THEN")
        lines.append(f"            aAlm_TimerLL_s[{ch}] := aAlm_DebounceOn_s[{ch}];")
        lines.append(f"            aAlm_ActiveLL[{ch}] := TRUE;")
        lines.append(f"            aAlm_Latched[{ch}] := TRUE;")
        lines.append(f"            IF iFirstOutAlarmID = 0 THEN iFirstOutAlarmID := {ch}; END_IF;")
        lines.append(f"        END_IF;")
        lines.append(f"    ELSIF aAlm_PV[{ch}] > (aAlm_LL_Lim[{ch}] + aAlm_Hyst[{ch}]) THEN")
        lines.append(f"        aAlm_TimerLL_s[{ch}] := 0.0;")
        lines.append(f"        aAlm_ActiveLL[{ch}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    aAlm_TimerHH_s[{ch}] := 0.0; aAlm_TimerH_s[{ch}] := 0.0;")
        lines.append(f"    aAlm_TimerL_s[{ch}] := 0.0;  aAlm_TimerLL_s[{ch}] := 0.0;")
        lines.append(f"    aAlm_ActiveHH[{ch}] := FALSE; aAlm_ActiveH[{ch}] := FALSE;")
        lines.append(f"    aAlm_ActiveL[{ch}] := FALSE;  aAlm_ActiveLL[{ch}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF aAlm_ActiveHH[{ch}] OR aAlm_ActiveLL[{ch}] THEN")
        lines.append(f"    iActiveCriticalAlarms := iActiveCriticalAlarms + 1;")
        lines.append(f"ELSIF aAlm_ActiveH[{ch}] OR aAlm_ActiveL[{ch}] THEN")
        lines.append(f"    iActiveHighAlarms := iActiveHighAlarms + 1;")
        lines.append(f"END_IF;")
        lines.append("")
    return "\n".join(lines)
