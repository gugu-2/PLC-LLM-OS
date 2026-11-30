# -*- coding: utf-8 -*-
"""
gen_phase6_alarms.py - Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Suite.
24 Prioritized Industrial Process Alarms with Deadband Hysteresis, Debounce Delay Timers,
Latching Logic, Priority Escalation, and Bit-Packed Telemetry Registers.
"""

def generate_phase6_alarms():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   ANSI/ISA-18.2 Alarm Management Architecture for Dual-Wave SMT Soldering Machine:")
    lines.append("   Priority Tiers:")
    lines.append("     - Tier 1: CRITICAL / EMERGENCY SHUTDOWN (Immediate machine abort, heater drop, N2 slam-shut)")
    lines.append("     - Tier 2: HIGH PRIORITY (Controlled stop, product protection, convey clear)")
    lines.append("     - Tier 3: MEDIUM PRIORITY (Process warning, operator intervention required)")
    lines.append("     - Tier 4: LOW PRIORITY (Maintenance notice, consumable replenishment)")
    lines.append("   Features: Symmetric/asymmetric deadbands, debounce time qualification, persistent latching, manual reset.")
    lines.append("*)")
    lines.append("")

    alarms = [
        {
            "id": 1,
            "name": "Solder Pot Bulk High-High Temperature Thermal Runaway",
            "condition": "rVotedSolderPotTemperature >= rAlarm01_TripSetpoint",
            "clear_cond": "rVotedSolderPotTemperature < (rAlarm01_TripSetpoint - rAlarm01_DeadbandHysteresis)",
            "setpoint": "285.0",
            "deadband": "5.0",
            "debounce": "T#200MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 2,
            "name": "Solder Pot High Temperature Process Warning",
            "condition": "rVotedSolderPotTemperature >= rAlarm02_TripSetpoint",
            "clear_cond": "rVotedSolderPotTemperature < (rAlarm02_TripSetpoint - rAlarm02_DeadbandHysteresis)",
            "setpoint": "270.0",
            "deadband": "3.0",
            "debounce": "T#500MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 3,
            "name": "Solder Pot Low Temperature Process Warning",
            "condition": "rVotedSolderPotTemperature <= rAlarm03_TripSetpoint",
            "clear_cond": "rVotedSolderPotTemperature > (rAlarm03_TripSetpoint + rAlarm03_DeadbandHysteresis)",
            "setpoint": "245.0",
            "deadband": "3.0",
            "debounce": "T#1000MS",
            "tier": "MEDIUM",
            "fault": False
        },
        {
            "id": 4,
            "name": "Solder Pot Low-Low Solidification Risk",
            "condition": "rVotedSolderPotTemperature <= rAlarm04_TripSetpoint",
            "clear_cond": "rVotedSolderPotTemperature > (rAlarm04_TripSetpoint + rAlarm04_DeadbandHysteresis)",
            "setpoint": "230.0",
            "deadband": "5.0",
            "debounce": "T#500MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 5,
            "name": "Turbulent Chip Wave Crest Height Deviation High/Low",
            "condition": "ABS(rChipWaveHeightMeasured - rActiveRecipeChipWaveHeightTarget) >= rAlarm05_TripSetpoint",
            "clear_cond": "ABS(rChipWaveHeightMeasured - rActiveRecipeChipWaveHeightTarget) < (rAlarm05_TripSetpoint - rAlarm05_DeadbandHysteresis)",
            "setpoint": "1.20",
            "deadband": "0.30",
            "debounce": "T#800MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 6,
            "name": "Laminar Finishing Wave Crest Height Deviation High/Low",
            "condition": "ABS(rLaminarWaveHeightMeasured - rActiveRecipeLaminarWaveHeightTarget) >= rAlarm06_TripSetpoint",
            "clear_cond": "ABS(rLaminarWaveHeightMeasured - rActiveRecipeLaminarWaveHeightTarget) < (rAlarm06_TripSetpoint - rAlarm06_DeadbandHysteresis)",
            "setpoint": "1.00",
            "deadband": "0.25",
            "debounce": "T#800MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 7,
            "name": "Solder Pot Molten Liquid Level Low-Low",
            "condition": "rSolderPotMoltenLevelDisplacement <= rAlarm07_TripSetpoint",
            "clear_cond": "rSolderPotMoltenLevelDisplacement > (rAlarm07_TripSetpoint + rAlarm07_DeadbandHysteresis)",
            "setpoint": "-5.0",
            "deadband": "1.5",
            "debounce": "T#1500MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 8,
            "name": "Automatic Solder Bar Feeder Jam or Empty Magazine",
            "condition": "(NOT bSolderBarInFeedMagazinePresent) OR (bSolderBarFeederAdvanceActive AND (rSolderBarFeederPositionActual <= rAlarm08_TripSetpoint))",
            "clear_cond": "bSolderBarInFeedMagazinePresent AND (NOT bSolderBarFeederAdvanceActive)",
            "setpoint": "0.10",
            "deadband": "0.0",
            "debounce": "T#2000MS",
            "tier": "MEDIUM",
            "fault": False
        },
        {
            "id": 9,
            "name": "Wave Chamber Residual Oxygen High-High Boundary Breach",
            "condition": "rVotedChamberResidualO2 >= rAlarm09_TripSetpoint",
            "clear_cond": "rVotedChamberResidualO2 < (rAlarm09_TripSetpoint - rAlarm09_DeadbandHysteresis)",
            "setpoint": "100.0",
            "deadband": "15.0",
            "debounce": "T#1000MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 10,
            "name": "Wave Chamber Residual Oxygen High Purity Warning",
            "condition": "rVotedChamberResidualO2 >= rAlarm10_TripSetpoint",
            "clear_cond": "rVotedChamberResidualO2 < (rAlarm10_TripSetpoint - rAlarm10_DeadbandHysteresis)",
            "setpoint": "50.0",
            "deadband": "8.0",
            "debounce": "T#1500MS",
            "tier": "MEDIUM",
            "fault": False
        },
        {
            "id": 11,
            "name": "Nitrogen Main Supply Header Pressure Critical Low",
            "condition": "rVotedN2SupplyPressure <= rAlarm11_TripSetpoint",
            "clear_cond": "rVotedN2SupplyPressure > (rAlarm11_TripSetpoint + rAlarm11_DeadbandHysteresis)",
            "setpoint": "3.50",
            "deadband": "0.50",
            "debounce": "T#500MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 12,
            "name": "Tunnel Interior Static Differential Pressure Negative / Low Air Ingress",
            "condition": "rTunnelStaticDifferentialPressure <= rAlarm12_TripSetpoint",
            "clear_cond": "rTunnelStaticDifferentialPressure > (rAlarm12_TripSetpoint + rAlarm12_DeadbandHysteresis)",
            "setpoint": "4.0",
            "deadband": "2.0",
            "debounce": "T#1200MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 13,
            "name": "Ultrasonic Fluxer Piezoceramic Resonance Frequency Fault",
            "condition": "ABS(rUltrasonicTransducerFreqAct - 60.0) >= rAlarm13_TripSetpoint",
            "clear_cond": "ABS(rUltrasonicTransducerFreqAct - 60.0) < (rAlarm13_TripSetpoint - rAlarm13_DeadbandHysteresis)",
            "setpoint": "2.50",
            "deadband": "0.50",
            "debounce": "T#600MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 14,
            "name": "Flux Liquid Delivery Volumetric Flow Rate Deviation",
            "condition": "bFluxSprayDischargeActive AND (ABS(rFluxFlowRateMeasured - rActiveRecipeFluxFlowTarget) >= rAlarm14_TripSetpoint)",
            "clear_cond": "ABS(rFluxFlowRateMeasured - rActiveRecipeFluxFlowTarget) < (rAlarm14_TripSetpoint - rAlarm14_DeadbandHysteresis)",
            "setpoint": "3.50",
            "deadband": "0.80",
            "debounce": "T#800MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 15,
            "name": "Flux Tank Specific Gravity High Alcohol Solvent Evaporation",
            "condition": "rFluxSpecificGravity >= rAlarm15_TripSetpoint",
            "clear_cond": "rFluxSpecificGravity < (rAlarm15_TripSetpoint - rAlarm15_DeadbandHysteresis)",
            "setpoint": "0.840",
            "deadband": "0.010",
            "debounce": "T#3000MS",
            "tier": "MEDIUM",
            "fault": False
        },
        {
            "id": 16,
            "name": "Preheat Tunnel Zone 1-4 High-High Thermal Overheat",
            "condition": "(rPreheatZone1_BottomTempAct >= rAlarm16_TripSetpoint) OR (rPreheatZone2_BottomTempAct >= rAlarm16_TripSetpoint) OR (rPreheatZone3_BottomTempAct >= rAlarm16_TripSetpoint) OR (rPreheatZone4_BottomTempAct >= rAlarm16_TripSetpoint)",
            "clear_cond": "(rPreheatZone1_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) AND (rPreheatZone2_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) AND (rPreheatZone3_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) AND (rPreheatZone4_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis))",
            "setpoint": "235.0",
            "deadband": "10.0",
            "debounce": "T#500MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 17,
            "name": "PCB Top-Side Preheat Exit Temperature Low Insufficient Flux Activation",
            "condition": "bPCB_PresentWaveEntry AND (rVotedExitPyrometerTemperature <= rAlarm17_TripSetpoint)",
            "clear_cond": "rVotedExitPyrometerTemperature > (rAlarm17_TripSetpoint + rAlarm17_DeadbandHysteresis)",
            "setpoint": "95.0",
            "deadband": "5.0",
            "debounce": "T#300MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 18,
            "name": "PCB Top-Side Preheat Thermal Ramp Slew Rate High Component Shock",
            "condition": "bPCB_InProcessActive AND ((rPreheatZone4_PyrometerPCB_Top - rPreheatZone1_PyrometerPCB_Top) >= rAlarm18_TripSetpoint)",
            "clear_cond": "(rPreheatZone4_PyrometerPCB_Top - rPreheatZone1_PyrometerPCB_Top) < (rAlarm18_TripSetpoint - rAlarm18_DeadbandHysteresis)",
            "setpoint": "90.0",
            "deadband": "8.0",
            "debounce": "T#500MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 19,
            "name": "Titanium Finger Conveyor PCB Jam Trapping Risk in Molten Wave",
            "condition": "bPCB_PresentWaveEntry AND bPCB_PresentWaveExit AND (tPackML_StateDwellTimer >= rAlarm19_TripSetpoint)",
            "clear_cond": "(NOT bPCB_PresentWaveEntry) OR (NOT bPCB_PresentWaveExit)",
            "setpoint": "12.0",
            "deadband": "0.0",
            "debounce": "T#200MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 20,
            "name": "Conveyor Titanium Finger Chain Velocity Tracking Deviation",
            "condition": "bSystemActive AND (ABS(rConveyorFingerVelocityActual - rConveyorDriveVelocityTarget) >= rAlarm20_TripSetpoint)",
            "clear_cond": "ABS(rConveyorFingerVelocityActual - rConveyorDriveVelocityTarget) < (rAlarm20_TripSetpoint - rAlarm20_DeadbandHysteresis)",
            "setpoint": "3.00",
            "deadband": "0.80",
            "debounce": "T#800MS",
            "tier": "HIGH",
            "fault": False
        },
        {
            "id": 21,
            "name": "Titanium Finger Cleaner Wash Solvent Level Low",
            "condition": "rFingerCleanerSolventLevel <= rAlarm21_TripSetpoint",
            "clear_cond": "rFingerCleanerSolventLevel > (rAlarm21_TripSetpoint + rAlarm21_DeadbandHysteresis)",
            "setpoint": "15.0",
            "deadband": "5.0",
            "debounce": "T#3000MS",
            "tier": "LOW",
            "fault": False
        },
        {
            "id": 22,
            "name": "Machine Primary Extraction Exhaust Ventilation Low Airflow",
            "condition": "rTunnelExtractionExhaustVelocity <= rAlarm22_TripSetpoint",
            "clear_cond": "rTunnelExtractionExhaustVelocity > (rAlarm22_TripSetpoint + rAlarm22_DeadbandHysteresis)",
            "setpoint": "10.0",
            "deadband": "2.0",
            "debounce": "T#400MS",
            "tier": "CRITICAL",
            "fault": True
        },
        {
            "id": 23,
            "name": "Dross Skimmer Motor Over-Torque / Mechanical Obstruction",
            "condition": "bDrossSkimmerSweepActive AND (rDrossSkimmerMotorCurrent >= rAlarm23_TripSetpoint)",
            "clear_cond": "rDrossSkimmerMotorCurrent < (rAlarm23_TripSetpoint - rAlarm23_DeadbandHysteresis)",
            "setpoint": "4.20",
            "deadband": "0.60",
            "debounce": "T#500MS",
            "tier": "MEDIUM",
            "fault": False
        },
        {
            "id": 24,
            "name": "Post-Solder Exit Cooling Tunnel Fan Failure / High Temperature",
            "condition": "rPCB_PresentOutfeedGate AND (rVotedExitPyrometerTemperature >= rAlarm24_TripSetpoint)",
            "clear_cond": "rVotedExitPyrometerTemperature < (rAlarm24_TripSetpoint - rAlarm24_DeadbandHysteresis)",
            "setpoint": "85.0",
            "deadband": "5.0",
            "debounce": "T#1000MS",
            "tier": "MEDIUM",
            "fault": False
        }
    ]

    for alm in alarms:
        aid = alm["id"]
        lines.append(f"(* ==================================================================================================== *)")
        lines.append(f"(* ALARM {aid:02d}: {alm['name']} [Tier: {alm['tier']}] *)")
        lines.append(f"(* ==================================================================================================== *)")
        lines.append(f"rAlarm{aid:02d}_TripSetpoint := {alm['setpoint']};")
        lines.append(f"rAlarm{aid:02d}_DeadbandHysteresis := {alm['deadband']};")
        lines.append("")
        lines.append(f"(* Hysteresis evaluation *)")
        lines.append(f"IF NOT bAlarm{aid:02d}_Trip THEN")
        lines.append(f"    IF {alm['condition']} THEN")
        lines.append(f"        bAlarm{aid:02d}_Trip := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    IF {alm['clear_cond']} THEN")
        lines.append(f"        bAlarm{aid:02d}_Trip := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Debounce confirmation timer *)")
        lines.append(f"IF bAlarm{aid:02d}_Trip THEN")
        lines.append(f"    tAlarm{aid:02d}_DebounceTimer := tAlarm{aid:02d}_DebounceTimer + tCycleScanDeltaT;")
        lines.append(f"    IF tAlarm{aid:02d}_DebounceTimer >= {alm['debounce']} THEN")
        lines.append(f"        bAlarm{aid:02d}_Latched := TRUE;")
        if alm["fault"]:
            lines.append(f"        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)")
        else:
            lines.append(f"        bSystemWarning := TRUE; (* Warning tier annunciation *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tAlarm{aid:02d}_DebounceTimer := T#0MS;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Operator reset logic *)")
        lines.append(f"IF bResetFaultCmd AND NOT bAlarm{aid:02d}_Trip THEN")
        lines.append(f"    bAlarm{aid:02d}_Latched := FALSE;")
        lines.append(f"    bAlarm{aid:02d}_Ack := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Step 6.2: Pack ISA-18.2 Active Alarms into 32-bit Telemetry Words *)")
    lines.append("dwAlarmWord01 := 16#00000000;")
    for i in range(1, 17):
        bit = i - 1
        lines.append(f"IF bAlarm{i:02d}_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#{1 << bit:08X}; END_IF;")
    lines.append("")

    lines.append("dwAlarmWord02 := 16#00000000;")
    for i in range(17, 25):
        bit = i - 17
        lines.append(f"IF bAlarm{i:02d}_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#{1 << bit:08X}; END_IF;")
    lines.append("")

    return "\n".join(lines)
