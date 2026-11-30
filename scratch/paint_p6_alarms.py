# scratch/paint_p6_alarms.py
# Phase 5: ANSI/ISA-18.2 Multi-Tiered Process Alarms with Deadband Hysteresis & Debounce Timers
# IEC 61131-3 Compliant Structured Text Generator

def generate_p6_alarms():
    lines = []
    lines.append("(*")
    lines.append("====================================================================================================")
    lines.append("  PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & MONITORING")
    lines.append("  20 MONITORED CYBER-PHYSICAL PROCESS VARIABLES WITH TRIP HIGH-HIGH (HH), WARNING HIGH (H),")
    lines.append("  WARNING LOW (L), TRIP LOW-LOW (LL), ENGINEERING DEADBAND HYSTERESIS, PERSISTENCE DEBOUNCE,")
    lines.append("  OPERATOR ACKNOWLEDGEMENT, AND TRIP PRIORITY ESCALATION")
    lines.append("====================================================================================================")
    lines.append("*)")
    lines.append("")
    lines.append("bMajorAlarmActive := FALSE;")
    lines.append("")

    tags = [
        (1, "Air Turbine Speed", "rVotedTurbineSpeed_rpm", 0.050, 0.150, 0.150, 0.050),
        (2, "Turbine Spindle Vibration", "rTurbineVibration_RMS_mps2", 0.050, 0.100, 0.100, 0.050),
        (3, "Turbine Bearing Temperature", "rTurbineBearingTemp_degC", 0.100, 0.250, 0.250, 0.100),
        (4, "HV Cascade Return Current", "rVotedHV_Current_uA", 0.010, 0.050, 0.100, 0.050),
        (5, "HV Cascade Voltage Magnitude", "rHV_CascadeVoltageCmd_kV", 0.050, 0.150, 0.150, 0.050),
        (6, "Paint Dosing Flow Rate", "rVotedPaintFlow_mlpm", 0.050, 0.150, 0.150, 0.050),
        (7, "Paint Fluid Inlet Pressure", "rPaintInletPressure_bar", 0.100, 0.200, 0.200, 0.100),
        (8, "2K Hardener Mixing Ratio", "rHardenerRatio_Set_pct", 0.100, 0.250, 0.250, 0.100),
        (9, "Paint Fluid Temperature", "rPaintFluidTemp_degC", 0.200, 0.500, 0.500, 0.200),
        (10, "Inner Shaping Air SA1 Pressure", "rVotedShapingAir_SA1_bar", 0.050, 0.150, 0.150, 0.050),
        (11, "Outer Shaping Air SA2 Pressure", "rVotedShapingAir_SA2_bar", 0.050, 0.150, 0.150, 0.050),
        (12, "Booth Laminar Downdraft Airflow", "rVotedBoothVelocity_mps", 0.100, 0.300, 0.300, 0.100),
        (13, "ATEX Zone 1 Enclosure Pressure", "rPurgeEnclosureDiffPress_mbar", 0.020, 0.100, 0.100, 0.020),
        (14, "ATEX Enclosure Purge Flow", "rPurgeExhaustFlow_Nlpm", 0.050, 0.150, 0.150, 0.050),
        (15, "Compressed Air Header Supply", "rAirSupplyHeaderPressure_bar", 0.050, 0.150, 0.150, 0.050),
        (16, "Booth Ambient Temperature", "rBoothAmbientTemp_degC", 0.200, 0.500, 0.500, 0.200),
        (17, "Booth Ambient Relative Humidity", "rBoothRelativeHumidity_pct", 0.200, 0.500, 0.500, 0.200),
        (18, "Car Body Grounding Resistance", "rCarBodyGroundResistance_kOhm", 0.050, 0.100, 0.100, 0.050),
        (19, "Static Mixer Differential Pressure", "rPaintStaticMixer_DiffP_bar", 0.050, 0.150, 0.150, 0.050),
        (20, "Solvent Purge Waste Flow Rate", "rTotalSolventUsed_ml", 0.100, 0.250, 0.250, 0.100),
    ]

    for tid, desc, tag_var, t_hh, t_h, t_l, t_ll in tags:
        lines.append(f"(* ------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* TAG {tid:02d}: {desc.upper()} ({tag_var}) *)")
        lines.append(f"(* ------------------------------------------------------------------------------------------------- *)")
        lines.append(f"rTempTerm := {tag_var};")
        lines.append("")
        # Trip High-High (HH)
        lines.append(f"(* High-High Trip Limit Evaluation *)")
        lines.append(f"IF rTempTerm >= rAlarmLimit_HH_{tid:02d} THEN")
        lines.append(f"    tAlarmTimer_HH_{tid:02d}_s := tAlarmTimer_HH_{tid:02d}_s + rPLC_ScanTime_s;")
        lines.append(f"    IF tAlarmTimer_HH_{tid:02d}_s >= {t_hh} THEN")
        lines.append(f"        bAlarm_HH_{tid:02d} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF rTempTerm < (rAlarmLimit_HH_{tid:02d} - rAlarmHysteresis_{tid:02d}) THEN")
        lines.append(f"    tAlarmTimer_HH_{tid:02d}_s := 0.0;")
        lines.append(f"    bAlarm_HH_{tid:02d} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        # Warning High (H)
        lines.append(f"(* Warning High Limit Evaluation *)")
        lines.append(f"IF rTempTerm >= rAlarmLimit_H_{tid:02d} THEN")
        lines.append(f"    tAlarmTimer_H_{tid:02d}_s := tAlarmTimer_H_{tid:02d}_s + rPLC_ScanTime_s;")
        lines.append(f"    IF tAlarmTimer_H_{tid:02d}_s >= {t_h} THEN")
        lines.append(f"        bAlarm_H_{tid:02d} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF rTempTerm < (rAlarmLimit_H_{tid:02d} - rAlarmHysteresis_{tid:02d}) THEN")
        lines.append(f"    tAlarmTimer_H_{tid:02d}_s := 0.0;")
        lines.append(f"    bAlarm_H_{tid:02d} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        # Warning Low (L)
        lines.append(f"(* Warning Low Limit Evaluation *)")
        lines.append(f"IF rTempTerm <= rAlarmLimit_L_{tid:02d} THEN")
        lines.append(f"    tAlarmTimer_L_{tid:02d}_s := tAlarmTimer_L_{tid:02d}_s + rPLC_ScanTime_s;")
        lines.append(f"    IF tAlarmTimer_L_{tid:02d}_s >= {t_l} THEN")
        lines.append(f"        bAlarm_L_{tid:02d} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF rTempTerm > (rAlarmLimit_L_{tid:02d} + rAlarmHysteresis_{tid:02d}) THEN")
        lines.append(f"    tAlarmTimer_L_{tid:02d}_s := 0.0;")
        lines.append(f"    bAlarm_L_{tid:02d} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        # Trip Low-Low (LL)
        lines.append(f"(* Low-Low Trip Limit Evaluation *)")
        lines.append(f"IF rTempTerm <= rAlarmLimit_LL_{tid:02d} THEN")
        lines.append(f"    tAlarmTimer_LL_{tid:02d}_s := tAlarmTimer_LL_{tid:02d}_s + rPLC_ScanTime_s;")
        lines.append(f"    IF tAlarmTimer_LL_{tid:02d}_s >= {t_ll} THEN")
        lines.append(f"        bAlarm_LL_{tid:02d} := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF rTempTerm > (rAlarmLimit_LL_{tid:02d} + rAlarmHysteresis_{tid:02d}) THEN")
        lines.append(f"    tAlarmTimer_LL_{tid:02d}_s := 0.0;")
        lines.append(f"    bAlarm_LL_{tid:02d} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        # Acknowledgment & Priority Escalation
        lines.append(f"IF bAlarmAckCmd THEN")
        lines.append(f"    bAlarmAck_{tid:02d} := TRUE;")
        lines.append(f"ELSIF (NOT bAlarm_HH_{tid:02d}) AND (NOT bAlarm_H_{tid:02d}) AND (NOT bAlarm_L_{tid:02d}) AND (NOT bAlarm_LL_{tid:02d}) THEN")
        lines.append(f"    bAlarmAck_{tid:02d} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF bAlarm_HH_{tid:02d} OR bAlarm_LL_{tid:02d} THEN")
        lines.append(f"    bMajorAlarmActive := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_p6_alarms()
    print(f"Generated P6 Alarms: {len(text)} characters, {len(text.splitlines())} lines")
