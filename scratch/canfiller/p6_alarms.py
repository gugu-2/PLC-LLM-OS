#!/usr/bin/env python3
"""
scratch/canfiller/p6_alarms.py
Generates Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix.
Evaluates 14 critical process parameters across 4 tiers (High-High, High, Low, Low-Low)
with deadband hysteresis, debounce qualification timers, priority escalation,
and automated mitigation actions.
"""

def generate_alarm_block(
    param_name: str,
    unit: str,
    var_name: str,
    hh_sp: str, h_sp: str, l_sp: str, ll_sp: str, db_sp: str,
    timer_hh: str, timer_h: str, timer_l: str, timer_ll: str,
    latch_hh: str, latch_h: str, latch_l: str, latch_ll: str,
    debounce_time_s: float,
    crit_bit: int, warn_bit: int,
    action_hh: str, action_ll: str
) -> str:
    lines = []
    lines.append(f"(* ========================================================================= *)")
    lines.append(f"(* ISA-18.2 ALARM TRIP EVALUATION: {param_name.upper()} [{unit}] *)")
    lines.append(f"(* ========================================================================= *)")
    
    # High-High
    lines.append(f"(* 1. High-High (HH) Critical Trip Condition *)")
    lines.append(f"IF {var_name} >= {hh_sp} THEN")
    lines.append(f"    {timer_hh} := {timer_hh} + rDeltaT_sec;")
    lines.append(f"    IF {timer_hh} >= {debounce_time_s:.3f} THEN")
    lines.append(f"        {latch_hh} := TRUE;")
    lines.append(f"        dwAlarmWord1 := dwAlarmWord1 OR 16#{1 << (crit_bit % 32):08X};")
    lines.append(f"        bError := TRUE;")
    lines.append(f"        nErrorID := 16#{100 + crit_bit:04X};")
    lines.append(f"        (* Automated Mitigation Action for HH {param_name} *)")
    lines.append(f"        {action_hh}")
    lines.append(f"    END_IF;")
    lines.append(f"ELSIF {var_name} < ({hh_sp} - {db_sp}) THEN")
    lines.append(f"    {timer_hh} := MAX(0.0, {timer_hh} - (rDeltaT_sec * 2.0));")
    lines.append(f"    IF NOT bReset THEN")
    lines.append(f"        (* Latch remains active until explicit operator reset *)")
    lines.append(f"    ELSE")
    lines.append(f"        {latch_hh} := FALSE;")
    lines.append(f"        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#{1 << (crit_bit % 32):08X};")
    lines.append(f"    END_IF;")
    lines.append(f"END_IF;")
    lines.append("")

    # High
    lines.append(f"(* 2. High (H) Advisory Warning Condition *)")
    lines.append(f"IF ({var_name} >= {h_sp}) AND ({var_name} < {hh_sp}) THEN")
    lines.append(f"    {timer_h} := {timer_h} + rDeltaT_sec;")
    lines.append(f"    IF {timer_h} >= {debounce_time_s:.3f} THEN")
    lines.append(f"        {latch_h} := TRUE;")
    lines.append(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#{1 << (warn_bit % 32):08X};")
    lines.append(f"    END_IF;")
    lines.append(f"ELSIF {var_name} < ({h_sp} - {db_sp}) THEN")
    lines.append(f"    {timer_h} := MAX(0.0, {timer_h} - (rDeltaT_sec * 2.0));")
    lines.append(f"    {latch_h} := FALSE;")
    lines.append(f"    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#{1 << (warn_bit % 32):08X};")
    lines.append(f"END_IF;")
    lines.append("")

    # Low
    lines.append(f"(* 3. Low (L) Advisory Warning Condition *)")
    lines.append(f"IF ({var_name} <= {l_sp}) AND ({var_name} > {ll_sp}) THEN")
    lines.append(f"    {timer_l} := {timer_l} + rDeltaT_sec;")
    lines.append(f"    IF {timer_l} >= {debounce_time_s:.3f} THEN")
    lines.append(f"        {latch_l} := TRUE;")
    lines.append(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#{1 << ((warn_bit + 16) % 32):08X};")
    lines.append(f"    END_IF;")
    lines.append(f"ELSIF {var_name} > ({l_sp} + {db_sp}) THEN")
    lines.append(f"    {timer_l} := MAX(0.0, {timer_l} - (rDeltaT_sec * 2.0));")
    lines.append(f"    {latch_l} := FALSE;")
    lines.append(f"    dwAlarmWord2 := dwAlarmWord2 AND NOT 16#{1 << ((warn_bit + 16) % 32):08X};")
    lines.append(f"END_IF;")
    lines.append("")

    # Low-Low
    lines.append(f"(* 4. Low-Low (LL) Critical Trip Condition *)")
    lines.append(f"IF {var_name} <= {ll_sp} THEN")
    lines.append(f"    {timer_ll} := {timer_ll} + rDeltaT_sec;")
    lines.append(f"    IF {timer_ll} >= {debounce_time_s:.3f} THEN")
    lines.append(f"        {latch_ll} := TRUE;")
    lines.append(f"        dwAlarmWord1 := dwAlarmWord1 OR 16#{1 << ((crit_bit + 16) % 32):08X};")
    lines.append(f"        bError := TRUE;")
    lines.append(f"        nErrorID := 16#{200 + crit_bit:04X};")
    lines.append(f"        (* Automated Mitigation Action for LL {param_name} *)")
    lines.append(f"        {action_ll}")
    lines.append(f"    END_IF;")
    lines.append(f"ELSIF {var_name} > ({ll_sp} + {db_sp}) THEN")
    lines.append(f"    {timer_ll} := MAX(0.0, {timer_ll} - (rDeltaT_sec * 2.0));")
    lines.append(f"    IF NOT bReset THEN")
    lines.append(f"        (* Latch remains active until explicit operator reset *)")
    lines.append(f"    ELSE")
    lines.append(f"        {latch_ll} := FALSE;")
    lines.append(f"        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#{1 << ((crit_bit + 16) % 32):08X};")
    lines.append(f"    END_IF;")
    lines.append(f"END_IF;")
    lines.append("")
    return "\n".join(lines)

def generate_phase6_alarms() -> str:
    parts = []
    parts.append("(* ========================================================================= *)")
    parts.append("(* PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX & DEADBAND CONTROL *)")
    parts.append("(* Alarm Word 1: Critical High-High (bits 0..15) & Low-Low (bits 16..31)     *)")
    parts.append("(* Alarm Word 2: Warning High (bits 0..15) & Low (bits 16..31)              *)")
    parts.append("(* ========================================================================= *)")
    parts.append("")

    # 1. Bowl Pressure
    parts.append(generate_alarm_block(
        param_name="Isobaric Bowl Pressure", unit="bar", var_name="rBowlPress_Voted",
        hh_sp="rAlarm_HH_BowlPress", h_sp="rAlarm_H_BowlPress", l_sp="rAlarm_L_BowlPress", ll_sp="rAlarm_LL_BowlPress", db_sp="rAlarm_DB_BowlPress",
        timer_hh="rTimer_Alarm_HH_BowlPress", timer_h="rTimer_Alarm_H_BowlPress", timer_l="rTimer_Alarm_L_BowlPress", timer_ll="rTimer_Alarm_LL_BowlPress",
        latch_hh="bAlarm_Latched_HH_BowlPress", latch_h="bAlarm_Latched_H_BowlPress", latch_l="bAlarm_Latched_L_BowlPress", latch_ll="bAlarm_Latched_LL_BowlPress",
        debounce_time_s=0.150, crit_bit=0, warn_bit=0,
        action_hh="rCmd_SniftExhaustValve_Pct := 100.0; (* Open emergency snift relief *)",
        action_ll="rCmd_BowlPressReg_Pct := 100.0; (* Force CO2 makeup valve full open *)"
    ))

    # 2. Bowl Liquid Level
    parts.append(generate_alarm_block(
        param_name="Product Bowl Liquid Level", unit="mm", var_name="rBowlLevel_Voted",
        hh_sp="rAlarm_HH_BowlLevel", h_sp="rAlarm_H_BowlLevel", l_sp="rAlarm_L_BowlLevel", ll_sp="rAlarm_LL_BowlLevel", db_sp="rAlarm_DB_BowlLevel",
        timer_hh="rTimer_Alarm_HH_BowlLevel", timer_h="rTimer_Alarm_H_BowlLevel", timer_l="rTimer_Alarm_L_BowlLevel", timer_ll="rTimer_Alarm_LL_BowlLevel",
        latch_hh="bAlarm_Latched_HH_BowlLevel", latch_h="bAlarm_Latched_H_BowlLevel", latch_l="bAlarm_Latched_L_BowlLevel", latch_ll="bAlarm_Latched_LL_BowlLevel",
        debounce_time_s=0.250, crit_bit=1, warn_bit=1,
        action_hh="rCmd_BowlInfeedValve_Pct := 0.0; (* Close product supply infeed valve *)",
        action_ll="rCmd_CarouselSpeed_rpm := MIN(rCmd_CarouselSpeed_rpm, 4.0); (* Slow carousel to prevent gas gulp *)"
    ))

    # 3. Beverage Product Temperature
    parts.append(generate_alarm_block(
        param_name="Beverage Feed Temperature", unit="deg C", var_name="rFeedTemp_Voted",
        hh_sp="rAlarm_HH_FeedTemp", h_sp="rAlarm_H_FeedTemp", l_sp="rAlarm_L_FeedTemp", ll_sp="rAlarm_LL_FeedTemp", db_sp="rAlarm_DB_FeedTemp",
        timer_hh="rTimer_Alarm_HH_FeedTemp", timer_h="rTimer_Alarm_H_FeedTemp", timer_l="rTimer_Alarm_L_FeedTemp", timer_ll="rTimer_Alarm_LL_FeedTemp",
        latch_hh="bAlarm_Latched_HH_FeedTemp", latch_h="bAlarm_Latched_H_FeedTemp", latch_l="bAlarm_Latched_L_FeedTemp", latch_ll="bAlarm_Latched_LL_FeedTemp",
        debounce_time_s=0.500, crit_bit=2, warn_bit=2,
        action_hh="bHold := TRUE; (* Warm product causes violent fobbing/gushing: pause line *)",
        action_ll="(* Product freezing hazard warning: check glycol chiller *)"
    ))

    # 4. Dissolved Oxygen Concentration
    parts.append(generate_alarm_block(
        param_name="Dissolved Oxygen (DO)", unit="ppb", var_name="rDissolvedO2_Voted",
        hh_sp="rAlarm_HH_DissolvedO2", h_sp="rAlarm_H_DissolvedO2", l_sp="1.0", ll_sp="0.0", db_sp="rAlarm_DB_DissolvedO2",
        timer_hh="rTimer_Alarm_HH_DO", timer_h="rTimer_Alarm_H_DO", timer_l="rTempCalc1", timer_ll="rTempCalc2",
        latch_hh="bAlarm_Latched_HH_DO", latch_h="bAlarm_Latched_H_DO", latch_l="rTempCalc3", latch_ll="rTempCalc4",
        debounce_time_s=0.300, crit_bit=3, warn_bit=3,
        action_hh="bCmd_BurstCanRejectGate := TRUE; (* Divert high DO cans to reject track *)",
        action_ll="(* Nominal zero DO target *)"
    ))

    # 5. High-Pressure Sterile Water Fobber
    parts.append(generate_alarm_block(
        param_name="High-Pressure Fobber Water", unit="bar", var_name="rFobberWaterPress_bar",
        hh_sp="rAlarm_HH_FobberPress", h_sp="rAlarm_H_FobberPress", l_sp="rAlarm_L_FobberPress", ll_sp="rAlarm_LL_FobberPress", db_sp="rAlarm_DB_FobberPress",
        timer_hh="rTimer_Alarm_HH_Fobber", timer_h="rTempCalc1", timer_l="rTempCalc2", timer_ll="rTimer_Alarm_LL_Fobber",
        latch_hh="bAlarm_Latched_HH_Fobber", latch_h="rTempCalc3", latch_l="rTempCalc4", latch_ll="bAlarm_Latched_LL_Fobber",
        debounce_time_s=0.100, crit_bit=4, warn_bit=4,
        action_hh="rCmd_FobberPressurePump_bar := 25.0; (* Over-pressure clamp *)",
        action_ll="bHold := TRUE; (* Under-fobbing will entrap oxygen under lid: pause line *)"
    ))

    # 6. Rotary Vacuum Header
    parts.append(generate_alarm_block(
        param_name="Rotary Pre-Evacuation Vacuum", unit="bar", var_name="rVacuumHeaderPress_bar",
        hh_sp="rAlarm_HH_VacuumHeader", h_sp="rAlarm_H_VacuumHeader", l_sp="rAlarm_L_VacuumHeader", ll_sp="rAlarm_LL_VacuumHeader", db_sp="rAlarm_DB_VacuumHeader",
        timer_hh="rTimer_Alarm_HH_Vacuum", timer_h="rTempCalc1", timer_l="rTempCalc2", timer_ll="rTempCalc3",
        latch_hh="bAlarm_Latched_HH_Vacuum", latch_h="rTempCalc4", latch_l="rTempCalc1", latch_ll="rTempCalc2",
        debounce_time_s=0.200, crit_bit=5, warn_bit=5,
        action_hh="rCmd_VacuumRegValve_Pct := 100.0; (* Loss of vacuum: open suction valve fully *)",
        action_ll="(* Deep vacuum within normal limit *)"
    ))

    # 7. CO2 Supply Manifold Pressure
    parts.append(generate_alarm_block(
        param_name="CO2 Supply Manifold Pressure", unit="bar", var_name="rCO2SupplyPress_Voted",
        hh_sp="rAlarm_HH_CO2Supply", h_sp="rAlarm_H_CO2Supply", l_sp="rAlarm_L_CO2Supply", ll_sp="rAlarm_LL_CO2Supply", db_sp="rAlarm_DB_CO2Supply",
        timer_hh="rTimer_Alarm_HH_CO2", timer_h="rTempCalc1", timer_l="rTempCalc2", timer_ll="rTimer_Alarm_LL_CO2",
        latch_hh="bAlarm_Latched_HH_CO2", latch_h="rTempCalc3", latch_l="rTempCalc4", latch_ll="bAlarm_Latched_LL_CO2",
        debounce_time_s=0.200, crit_bit=6, warn_bit=6,
        action_hh="(* High CO2 supply regulator fault *)",
        action_ll="bHold := TRUE; (* Loss of CO2 supply header: halt filling carousel *)"
    ))

    # 8. Snift Return Header Pressure
    parts.append(generate_alarm_block(
        param_name="Snift Return Header Pressure", unit="bar", var_name="rSniftHeaderPress_bar",
        hh_sp="rAlarm_HH_SniftHeader", h_sp="rAlarm_H_SniftHeader", l_sp="0.05", ll_sp="-0.05", db_sp="rAlarm_DB_SniftHeader",
        timer_hh="rTimer_Alarm_HH_Snift", timer_h="rTempCalc1", timer_l="rTempCalc2", timer_ll="rTempCalc3",
        latch_hh="bAlarm_Latched_HH_Snift", latch_h="rTempCalc4", latch_l="rTempCalc1", latch_ll="rTempCalc2",
        debounce_time_s=0.150, crit_bit=7, warn_bit=7,
        action_hh="rCmd_SniftExhaustValve_Pct := 100.0; (* Vent snift manifold to clear restriction *)",
        action_ll="(* Normal atmospheric return *)"
    ))

    # 9. Under-Cover Gassing (UCG) CO2 Flow
    parts.append(generate_alarm_block(
        param_name="Under-Cover Gassing CO2 Flow", unit="m3/h", var_name="rUCG_CO2Flow_m3h",
        hh_sp="rAlarm_HH_UCG_Flow", h_sp="35.0", l_sp="rAlarm_L_UCG_Flow", ll_sp="rAlarm_LL_UCG_Flow", db_sp="rAlarm_DB_UCG_Flow",
        timer_hh="rTempCalc1", timer_h="rTempCalc2", timer_l="rTempCalc3", timer_ll="rTimer_Alarm_LL_UCG",
        latch_hh="rTempCalc4", latch_h="rTempCalc1", latch_l="rTempCalc2", latch_ll="bAlarm_Latched_LL_UCG",
        debounce_time_s=0.250, crit_bit=8, warn_bit=8,
        action_hh="(* UCG flow excessive *)",
        action_ll="bHold := TRUE; (* UCG gas shroud failure: air ingress risk at seamer *)"
    ))

    # 10. Carousel Servo Torque Load
    parts.append(generate_alarm_block(
        param_name="Carousel Drive Torque Load", unit="%", var_name="rCarouselTorque_Pct",
        hh_sp="rAlarm_HH_TorqueLoad", h_sp="rAlarm_H_TorqueLoad", l_sp="5.0", ll_sp="0.0", db_sp="rAlarm_DB_TorqueLoad",
        timer_hh="rTimer_Alarm_HH_Torque", timer_h="rTempCalc1", timer_l="rTempCalc2", timer_ll="rTempCalc3",
        latch_hh="bAlarm_Latched_HH_Torque", latch_h="rTempCalc4", latch_l="rTempCalc1", latch_ll="rTempCalc2",
        debounce_time_s=0.080, crit_bit=9, warn_bit=9,
        action_hh="bAbort := TRUE; (* Mechanical collision/can jam: instantaneous safe abort *)",
        action_ll="(* Drive idle or disengaged *)"
    ))

    # 11. Product Supply Main Booster Pump Pressure
    parts.append(generate_alarm_block(
        param_name="Beverage Supply Booster Pressure", unit="bar", var_name="rProductSupplyPress_bar",
        hh_sp="6.00", h_sp="5.20", l_sp="3.80", ll_sp="3.00", db_sp="0.15",
        timer_hh="rTempCalc1", timer_h="rTempCalc2", timer_l="rTempCalc3", timer_ll="rTempCalc4",
        latch_hh="rTempCalc1", latch_h="rTempCalc2", latch_l="rTempCalc3", latch_ll="rTempCalc4",
        debounce_time_s=0.200, crit_bit=10, warn_bit=10,
        action_hh="rCmd_BowlInfeedValve_Pct := 10.0; (* Throttle infeed to protect valve seals *)",
        action_ll="bHold := TRUE; (* Loss of supply pump prime: pause filling carousel *)"
    ))

    # 12. Vacuum Pump Cooling / Seal Water Temperature
    parts.append(generate_alarm_block(
        param_name="Vacuum Pump Cooling Water Temp", unit="deg C", var_name="rVacuumPumpSealWaterTemp_degC",
        hh_sp="32.0", h_sp="26.0", l_sp="8.0", ll_sp="4.0", db_sp="1.0",
        timer_hh="rTempCalc1", timer_h="rTempCalc2", timer_l="rTempCalc3", timer_ll="rTempCalc4",
        latch_hh="rTempCalc1", latch_h="rTempCalc2", latch_l="rTempCalc3", latch_ll="rTempCalc4",
        debounce_time_s=0.500, crit_bit=11, warn_bit=11,
        action_hh="bHold := TRUE; (* Vacuum cavitation danger *)",
        action_ll="(* Normal cold cooling water supply *)"
    ))

    # 13. Seamer Under-Cover Gassing Residual Oxygen
    parts.append(generate_alarm_block(
        param_name="UCG Transfer Tunnel Residual O2", unit="ppm", var_name="rUCG_TunnelOxygen_ppm",
        hh_sp="120.0", h_sp="60.0", l_sp="10.0", ll_sp="0.0", db_sp="5.0",
        timer_hh="rTempCalc1", timer_h="rTempCalc2", timer_l="rTempCalc3", timer_ll="rTempCalc4",
        latch_hh="rTempCalc1", latch_h="rTempCalc2", latch_l="rTempCalc3", latch_ll="rTempCalc4",
        debounce_time_s=0.250, crit_bit=12, warn_bit=12,
        action_hh="bCmd_BurstCanRejectGate := TRUE; (* Reject cans exposed to high O2 before lid *)",
        action_ll="(* Sterile inert atmosphere maintained *)"
    ))

    # 14. Real-Time Can Infeed Arrival Rate
    parts.append(generate_alarm_block(
        param_name="Container Infeed Arrival Rate", unit="cans/h", var_name="rInfeedCanRate_cph",
        hh_sp="102000.0", h_sp="95000.0", l_sp="75000.0", ll_sp="45000.0", db_sp="2000.0",
        timer_hh="rTempCalc1", timer_h="rTempCalc2", timer_l="rTempCalc3", timer_ll="rTempCalc4",
        latch_hh="rTempCalc1", latch_h="rTempCalc2", latch_l="rTempCalc3", latch_ll="rTempCalc4",
        debounce_time_s=0.500, crit_bit=13, warn_bit=13,
        action_hh="(* Infeed rate surge: modulate upstream conveyer speed *)",
        action_ll="bInfeedStarvation := TRUE; (* Line starvation warning *)"
    ))

    return "\n".join(parts)

if __name__ == "__main__":
    code = generate_phase6_alarms()
    print(f"Phase 6 Code Generated: {len(code):,} chars, {len(code.splitlines())} lines")
