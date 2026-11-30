"""
scratch/semicon_cmp/cmp_p6_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce.
Includes 14 critical industrial process alarms:
  - High-High / High Pad Surface Temperatures [deg C]
  - High-High / High Membrane Chamber Pressures [kPa]
  - Low-Low / Low Slurry Delivery Flow Rates [mL/min]
  - High-High / High Platen Motor Torques [Nm]
  - Wafer Slippage / Shear Force Loss Detection
  - Eddy Current Coil Saturation / Liftoff Warning
  - Optical Quartz Window Slurry Fouling
  - Diamond Pad Groove Wear Limit Exhaustion
  - Within-Wafer Non-Uniformity (WIWNU) Quality Deviation
  - Maximum Polish Watchdog Time Limit Exceeded
"""

def generate_phase6_alarms() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE")
    lines.append("  STANDARDS: ANSI/ISA-18.2-2016 (MANAGEMENT OF ALARM SYSTEMS FOR THE PROCESS INDUSTRIES)")
    lines.append("  FEATURES: INDEPENDENT DEBOUNCE TIMERS, TRIP LATCHING, DEADBAND HYSTERESIS RESET,")
    lines.append("            PRIORITY CLASSIFICATION (1=LOW, 2=MED, 3=HIGH, 4=CRITICAL), AND 32-BIT REGISTRATION")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("")
    
    alarms = [
        {
            "tag": "PadTemp_HH",
            "name": "Pad Surface Temperature High-High Trip",
            "cond": "rVotedPadTemp_degC >= rAlarm_PadTemp_HH_Limit",
            "clear": "rVotedPadTemp_degC < (rAlarm_PadTemp_HH_Limit - rAlarm_PadTemp_Deadband)",
            "time": "T#150MS",
            "prio": 4,
            "bit": 0,
            "trip": True
        },
        {
            "tag": "PadTemp_H",
            "name": "Pad Surface Temperature High Warning",
            "cond": "rVotedPadTemp_degC >= rAlarm_PadTemp_H_Limit",
            "clear": "rVotedPadTemp_degC < (rAlarm_PadTemp_H_Limit - rAlarm_PadTemp_Deadband)",
            "time": "T#300MS",
            "prio": 2,
            "bit": 1,
            "trip": False
        },
        {
            "tag": "CarrierPres_HH",
            "name": "Carrier Membrane Pressure High-High Trip",
            "cond": "(rVotedZone1Pres_kPa >= rAlarm_CarrierPres_HH_Limit) OR (rZone2PressureFeedback_kPa >= rAlarm_CarrierPres_HH_Limit) OR (rZone5PressureFeedback_kPa >= rAlarm_CarrierPres_HH_Limit)",
            "clear": "(rVotedZone1Pres_kPa < (rAlarm_CarrierPres_HH_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone2PressureFeedback_kPa < (rAlarm_CarrierPres_HH_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone5PressureFeedback_kPa < (rAlarm_CarrierPres_HH_Limit - rAlarm_CarrierPres_Deadband))",
            "time": "T#100MS",
            "prio": 4,
            "bit": 2,
            "trip": True
        },
        {
            "tag": "CarrierPres_H",
            "name": "Carrier Membrane Pressure High Warning",
            "cond": "(rVotedZone1Pres_kPa >= rAlarm_CarrierPres_H_Limit) OR (rZone2PressureFeedback_kPa >= rAlarm_CarrierPres_H_Limit) OR (rZone5PressureFeedback_kPa >= rAlarm_CarrierPres_H_Limit)",
            "clear": "(rVotedZone1Pres_kPa < (rAlarm_CarrierPres_H_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone2PressureFeedback_kPa < (rAlarm_CarrierPres_H_Limit - rAlarm_CarrierPres_Deadband)) AND (rZone5PressureFeedback_kPa < (rAlarm_CarrierPres_H_Limit - rAlarm_CarrierPres_Deadband))",
            "time": "T#250MS",
            "prio": 2,
            "bit": 3,
            "trip": False
        },
        {
            "tag": "SlurryFlow_LL",
            "name": "Chemical Slurry Delivery Low-Low Flow Trip",
            "cond": "(rVotedSlurryFlow_mL_min <= rAlarm_SlurryFlow_LL_Limit) AND (iPackML_CurrentState = 5)",
            "clear": "rVotedSlurryFlow_mL_min > (rAlarm_SlurryFlow_LL_Limit + rAlarm_SlurryFlow_Deadband)",
            "time": "T#200MS",
            "prio": 4,
            "bit": 4,
            "trip": True
        },
        {
            "tag": "SlurryFlow_L",
            "name": "Chemical Slurry Delivery Low Flow Warning",
            "cond": "(rVotedSlurryFlow_mL_min <= rAlarm_SlurryFlow_L_Limit) AND (iPackML_CurrentState = 5)",
            "clear": "rVotedSlurryFlow_mL_min > (rAlarm_SlurryFlow_L_Limit + rAlarm_SlurryFlow_Deadband)",
            "time": "T#500MS",
            "prio": 2,
            "bit": 5,
            "trip": False
        },
        {
            "tag": "PlatenTorque_HH",
            "name": "Platen Direct-Drive Motor High-High Torque Trip",
            "cond": "rVotedPlatenTorque_Nm >= rAlarm_PlatenTorque_HH_Limit",
            "clear": "rVotedPlatenTorque_Nm < (rAlarm_PlatenTorque_HH_Limit - rAlarm_PlatenTorque_Deadband)",
            "time": "T#100MS",
            "prio": 4,
            "bit": 6,
            "trip": True
        },
        {
            "tag": "PlatenTorque_H",
            "name": "Platen Direct-Drive Motor High Torque Warning",
            "cond": "rVotedPlatenTorque_Nm >= rAlarm_PlatenTorque_H_Limit",
            "clear": "rVotedPlatenTorque_Nm < (rAlarm_PlatenTorque_H_Limit - rAlarm_PlatenTorque_Deadband)",
            "time": "T#300MS",
            "prio": 2,
            "bit": 7,
            "trip": False
        },
        {
            "tag": "WaferSlipCritical",
            "name": "Wafer Slippage / Pocket Friction Loss Detected",
            "cond": "bCarrierWaferSlipDetected AND (iPackML_CurrentState = 5)",
            "clear": "NOT bCarrierWaferSlipDetected",
            "time": "T#50MS",
            "prio": 4,
            "bit": 8,
            "trip": True
        },
        {
            "tag": "EddySignalSaturation",
            "name": "In-Situ Eddy Current Resonant Saturation / Liftoff Out-of-Range",
            "cond": "(rEddyCurrentLiftoff_ChA > 3500.0) OR (rTMR_EddySensor_ChA_Faulted AND rTMR_EddySensor_ChB_Faulted)",
            "clear": "(rEddyCurrentLiftoff_ChA <= 3000.0) AND NOT (rTMR_EddySensor_ChA_Faulted AND rTMR_EddySensor_ChB_Faulted)",
            "time": "T#300MS",
            "prio": 3,
            "bit": 9,
            "trip": False
        },
        {
            "tag": "SpectroWindowFouling",
            "name": "Optical Spectrometer Quartz Window Slurry Fouling Warning",
            "cond": "rOpticalWindowTransmissionPct < 25.0",
            "clear": "rOpticalWindowTransmissionPct >= 35.0",
            "time": "T#500MS",
            "prio": 3,
            "bit": 10,
            "trip": False
        },
        {
            "tag": "ConditionerWearCritical",
            "name": "Diamond Pad Conditioner Groove Depth Exhaustion Limit",
            "cond": "rPadGrooveDepthMean_um <= 50.0",
            "clear": "rPadGrooveDepthMean_um > 75.0",
            "time": "T#1000MS",
            "prio": 3,
            "bit": 11,
            "trip": False
        },
        {
            "tag": "WIWNU_QualityExceeded",
            "name": "Within-Wafer Non-Uniformity (WIWNU) Specification Violation",
            "cond": "(rWIWNU_Percent >= rAlarm_WIWNU_Limit) AND (rPolishingDurationActual_s > 10.0)",
            "clear": "rWIWNU_Percent < (rAlarm_WIWNU_Limit - 0.5)",
            "time": "T#500MS",
            "prio": 2,
            "bit": 12,
            "trip": False
        },
        {
            "tag": "ProcessTimeoutWatchdog",
            "name": "Absolute Polishing Recipe Watchdog Duration Exceeded",
            "cond": "(rPolishingDurationActual_s >= rRecipeMaxPolishDuration_s) AND (iPackML_CurrentState = 5)",
            "clear": "iPackML_CurrentState <> 5",
            "time": "T#100MS",
            "prio": 4,
            "bit": 13,
            "trip": True
        }
    ]
    
    # Initialize Priority registers
    for a in alarms:
        tag = a["tag"]
        prio = a["prio"]
        lines.append(f"iAlarm_{tag}_Priority := {prio};")
    lines.append("")
    
    # Alarm Evaluation Loop
    lines.append("(* Step 5.1: Debounced Alarm Evaluation & Trip Latching *)")
    for a in alarms:
        tag = a["tag"]
        name = a["name"]
        cond = a["cond"]
        clear = a["clear"]
        time_preset = a["time"]
        trip = a["trip"]
        
        lines.append(f"(* Alarm: {name} *)")
        lines.append(f"IF {cond} THEN")
        lines.append(f"    tAlarm_{tag}_DebounceTimer := tAlarm_{tag}_DebounceTimer + T#10MS;")
        lines.append(f"    IF tAlarm_{tag}_DebounceTimer >= {time_preset} THEN")
        lines.append(f"        bAlarm_{tag}_Active  := TRUE;")
        lines.append(f"        bAlarm_{tag}_Latched := TRUE;")
        if trip:
            lines.append(f"        bGeneralFault := TRUE;")
        else:
            lines.append(f"        bGeneralWarning := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF {clear} THEN")
        lines.append(f"        tAlarm_{tag}_DebounceTimer := T#0MS;")
        lines.append(f"        bAlarm_{tag}_Active := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF bMasterReset AND NOT bAlarm_{tag}_Active THEN")
        lines.append(f"    bAlarm_{tag}_Latched := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    # 32-bit Bit-Packed Active Alarm Register
    lines.append("(* Step 5.2: Pack Active Alarms into 32-Bit Industrial Alarm Register dwAlarmActiveRegister *)")
    lines.append("dwAlarmActiveRegister := 16#00000000;")
    for a in alarms:
        tag = a["tag"]
        bit = a["bit"]
        lines.append(f"IF bAlarm_{tag}_Active OR bAlarm_{tag}_Latched THEN")
        lines.append(f"    dwAlarmActiveRegister := dwAlarmActiveRegister OR 16#{1 << bit:08X};")
        lines.append(f"END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase6_alarms()
    print(f"Generated Phase 6 Alarms: {len(content):,} characters, {len(content.splitlines()):,} lines")
