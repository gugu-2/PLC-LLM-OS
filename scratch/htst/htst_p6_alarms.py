"""
htst_p6_alarms.py - ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix
Commercial Domain: Food & Beverage Processing (Sanitary Thermal Processing & Dairy Automation)
Asset: Continuous High-Capacity HTST Plate Heat Exchanger Pasteurizer (35,000 l/h Grade A Milk)
Target Size: ~25,000 to 35,000 characters
"""

def generate_p6_alarms() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE      *)")
    lines.append("(* 16 CHANNELS x 4 TIERS (HH, H, L, LL) = 64 ALARM EVALUATIONS WITH PERSISTENCE TIMERS      *)")
    lines.append("(* STATUTORY PMO TRIPS: SUB-TEMP (< 71.7 C), LOSS OF DELTA-P (< 0.35 bar), FLOW OVERSPEED   *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # Define the 16 alarm channels
    channels = [
        (1, "rVotedHoldingTemperature", 76.5, 75.0, 72.0, 71.7, 0.20, "Holding Tube Product Temperature [deg C]"),
        (2, "rVotedRegenDifferentialPressure", 1.80, 1.40, 0.50, 0.35, 0.05, "Regenerator Differential Pressure (Past - Raw) [bar]"),
        (3, "rVotedHoldingFlowRate", 36500.0, 36000.0, 20000.0, 15000.0, 250.0, "Holding Tube Volumetric Flow Rate [l/h]"),
        (4, "rCalculatedHoldingResidenceTime", 35.0, 30.0, 15.5, 15.0, 0.20, "Certified Holding Residence Dwell Time [s]"),
        (5, "rRawBalanceTankLevel", 1.85, 1.60, 0.60, 0.30, 0.05, "Raw Product Constant Head Balance Tank Level [m]"),
        (6, "rVotedHotWaterTemperature", 105.0, 98.0, 74.0, 70.0, 0.50, "Hot Water Loop Circulating Supply Temperature [deg C]"),
        (7, "rVotedRawInletPressure", 4.50, 3.50, 1.20, 0.50, 0.10, "Regenerator Section 1 Raw Milk Inlet Pressure [bar]"),
        (8, "rVotedPastOutletPressure", 5.50, 4.50, 1.80, 1.00, 0.10, "Regenerator Section 2 Pasteurized Outlet Pressure [bar]"),
        (9, "rCmdSteamControlValvePct", 98.0, 90.0, 5.0, 1.0, 2.0, "Modulating Steam Control Valve Command Output [%]"),
        (10, "rCmdBoosterPumpSpeedRef", 98.0, 92.0, 10.0, 2.0, 2.0, "Regenerator Booster Pump Speed Command Output [%]"),
        (11, "rRawFinalCoolingTemp", 7.0, 5.5, 2.0, 0.5, 0.25, "Finished Pasteurized Milk Chilled Outlet Temp [deg C]"),
        (12, "rRawHomogenizerInletPress", 240.0, 210.0, 140.0, 100.0, 5.0, "High-Pressure Sanitary Homogenizer Operating Pressure [bar]"),
        (13, "rRawCipReturnTemperature", 90.0, 85.0, 55.0, 40.0, 1.0, "CIP Sanitization Return Line Temperature [deg C]"),
        (14, "rRawCipConductivity", 65.0, 55.0, 25.0, 10.0, 1.0, "CIP Return Solution Toroidal Conductivity [mS/cm]"),
        (15, "rRegeneratorHeatRecoveryPct", 98.0, 96.0, 88.0, 80.0, 0.5, "Plate Pack Thermal Regeneration Heat Recovery [%]"),
        (16, "rThermalResistanceFoulingRf", 0.0010, 0.0007, 0.0001, 0.0000, 0.00005, "Milk Protein Fouling Deposit Thermal Resistance [m2*K/W]")
    ]
    
    lines.append("(* Reset Summary Alarm Flags *)")
    lines.append("bProcessAlarmWarningActive := FALSE;")
    lines.append("bProcessAlarmCriticalActive := FALSE;")
    lines.append("")
    
    for idx, var_name, hh_lim, h_lim, l_lim, ll_lim, db, desc in channels:
        ch_str = f"{idx:02d}"
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ALARM CHANNEL {ch_str}: {desc} *)")
        lines.append(f"(* Limits: HH={hh_lim}, H={h_lim}, L={l_lim}, LL={ll_lim}, Deadband={db} *)")
        lines.append(f"(* ----------------------------------------------------------------------------------------- *)")
        
        # High-High (HH) Evaluation
        lines.append(f"IF {var_name} >= {hh_lim} THEN")
        lines.append(f"    tAlarm_{ch_str}_HH_Timer := tAlarm_{ch_str}_HH_Timer + tCycleScanTime;")
        lines.append(f"    IF tAlarm_{ch_str}_HH_Timer >= T#200MS THEN")
        lines.append(f"        bAlarm_{ch_str}_HH_Active := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {var_name} <= ({hh_lim} - {db}) THEN")
        lines.append(f"    bAlarm_{ch_str}_HH_Active := FALSE;")
        lines.append(f"    tAlarm_{ch_str}_HH_Timer := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # High (H) Evaluation
        lines.append(f"IF ({var_name} >= {h_lim}) AND ({var_name} < {hh_lim}) THEN")
        lines.append(f"    tAlarm_{ch_str}_H_Timer := tAlarm_{ch_str}_H_Timer + tCycleScanTime;")
        lines.append(f"    IF tAlarm_{ch_str}_H_Timer >= T#500MS THEN")
        lines.append(f"        bAlarm_{ch_str}_H_Active := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({var_name} <= ({h_lim} - {db})) OR ({var_name} >= {hh_lim}) THEN")
        lines.append(f"    bAlarm_{ch_str}_H_Active := FALSE;")
        lines.append(f"    tAlarm_{ch_str}_H_Timer := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Low (L) Evaluation
        lines.append(f"IF ({var_name} <= {l_lim}) AND ({var_name} > {ll_lim}) THEN")
        lines.append(f"    tAlarm_{ch_str}_L_Timer := tAlarm_{ch_str}_L_Timer + tCycleScanTime;")
        lines.append(f"    IF tAlarm_{ch_str}_L_Timer >= T#500MS THEN")
        lines.append(f"        bAlarm_{ch_str}_L_Active := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF ({var_name} >= ({l_lim} + {db})) OR ({var_name} <= {ll_lim}) THEN")
        lines.append(f"    bAlarm_{ch_str}_L_Active := FALSE;")
        lines.append(f"    tAlarm_{ch_str}_L_Timer := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Low-Low (LL) Evaluation
        lines.append(f"IF {var_name} <= {ll_lim} THEN")
        lines.append(f"    tAlarm_{ch_str}_LL_Timer := tAlarm_{ch_str}_LL_Timer + tCycleScanTime;")
        lines.append(f"    IF tAlarm_{ch_str}_LL_Timer >= T#200MS THEN")
        lines.append(f"        bAlarm_{ch_str}_LL_Active := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {var_name} >= ({ll_lim} + {db}) THEN")
        lines.append(f"    bAlarm_{ch_str}_LL_Active := FALSE;")
        lines.append(f"    tAlarm_{ch_str}_LL_Timer := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        
        # Acknowledgment & Summary Escalation
        lines.append(f"IF bCmdResetAlarms THEN")
        lines.append(f"    bAlarm_{ch_str}_HH_Ack := TRUE;")
        lines.append(f"    bAlarm_{ch_str}_H_Ack := TRUE;")
        lines.append(f"    bAlarm_{ch_str}_L_Ack := TRUE;")
        lines.append(f"    bAlarm_{ch_str}_LL_Ack := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF bAlarm_{ch_str}_H_Active OR bAlarm_{ch_str}_L_Active THEN")
        lines.append(f"    bProcessAlarmWarningActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF bAlarm_{ch_str}_HH_Active OR bAlarm_{ch_str}_LL_Active THEN")
        lines.append(f"    bProcessAlarmCriticalActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")
    
    # Specific Statutory Legal Alarms Interlocking
    lines.append("(* Statutory Regulatory Legal Trips: Automatic PackML Escalation *)")
    lines.append("IF bAlarm_01_LL_Active (* Sub-temperature holding tube < 71.7 C *) OR")
    lines.append("   bAlarm_02_LL_Active (* Differential pressure breach < 0.35 bar *) OR")
    lines.append("   bAlarm_03_HH_Active (* Magmeter flow overspeed > 36,500 l/h *) OR")
    lines.append("   bAlarm_04_LL_Active (* Residence dwell time violation < 15.0 s *) THEN")
    lines.append("    bLegalPasteurizationValid := FALSE;")
    lines.append("    bSanitarySystemInDivertMode := TRUE;")
    lines.append("    bActuateFdvForwardSolenoid := FALSE;")
    lines.append("    bActuateFdvDivertSolenoid := TRUE;")
    lines.append("    bCmdBoosterPumpContactor := FALSE;")
    lines.append("    rCmdBoosterPumpSpeedRef := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    
    # Alarm Bitfield Packing into dwAlarmWord1 and dwAlarmWord2
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("(* BIT-PACKING 64 PROCESS ALARM STATES INTO dwAlarmWord1 AND dwAlarmWord2                     *)")
    lines.append("(* ----------------------------------------------------------------------------------------- *)")
    lines.append("dwAlarmWord1 := 16#00000000;")
    for i in range(1, 9):
        ch_s = f"{i:02d}"
        bit_base = (i - 1) * 4
        lines.append(f"IF bAlarm_{ch_s}_HH_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, {bit_base}); END_IF;")
        lines.append(f"IF bAlarm_{ch_s}_H_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, {bit_base + 1}); END_IF;")
        lines.append(f"IF bAlarm_{ch_s}_L_Active  THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, {bit_base + 2}); END_IF;")
        lines.append(f"IF bAlarm_{ch_s}_LL_Active THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, {bit_base + 3}); END_IF;")
    lines.append("")
    
    lines.append("dwAlarmWord2 := 16#00000000;")
    for i in range(9, 17):
        ch_s = f"{i:02d}"
        bit_base = (i - 9) * 4
        lines.append(f"IF bAlarm_{ch_s}_HH_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, {bit_base}); END_IF;")
        lines.append(f"IF bAlarm_{ch_s}_H_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, {bit_base + 1}); END_IF;")
        lines.append(f"IF bAlarm_{ch_s}_L_Active  THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, {bit_base + 2}); END_IF;")
        lines.append(f"IF bAlarm_{ch_s}_LL_Active THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, {bit_base + 3}); END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p6_alarms()
    print(f"Generated P6 Alarms: {len(content)} characters, {len(content.splitlines())} lines.")
