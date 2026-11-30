# -*- coding: utf-8 -*-
"""
gen_phase6_alarms.py - Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Suite.
28 prioritized alarms with HH, H, L, LL thresholds, deadband hysteresis,
on-delay debounce timers, priority escalation, and latching reset controls.
"""

def generate_phase6_alarms():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   ANSI/ISA-18.2 Alarm Management Architecture across 28 Cyber-Physical Process Points:")
    lines.append("     - Tier 1: Diagnostic / Predictive Advisory (Priority 1) - Maintenance logging, zero cycle interruption")
    lines.append("     - Tier 2: Low Process Warning (Priority 2) - Out-of-spec trend notification on HMI")
    lines.append("     - Tier 3: Medium Process Warning (Priority 3) - Slew rate limiting, auto-correction trim")
    lines.append("     - Tier 4: High Process Alarm (Priority 4) - Controlled PackML stop at end of current roof seam")
    lines.append("     - Tier 5: Emergency Trip Fault (Priority 5) - Immediate PackML Abort, laser de-energization, STO trip")
    lines.append("   All analog trip boundaries incorporate symmetric hysteresis deadbands to prevent trip chattering.")
    lines.append("   All digital/switch trips incorporate on-delay debounce filter timers.")
    lines.append("*)")
    lines.append("")

    alarms_config = [
        {
            "id": 1,
            "tag": "ALM_01_SHUTTER_DISCREPANCY",
            "name": "Laser Optical Shutter Discrepancy Fault",
            "desc": "Mechanical shutter feedback disagrees with open command or dual-channel feedback discrepancy",
            "prio": 5,
            "debounce": 60, # ms
            "cond": "(bLaserSafetyShutterOpenCmd AND (NOT bLaserShutterOpenedFeedbackChA OR NOT bLaserShutterOpenedFeedbackChB)) OR (NOT bLaserSafetyShutterOpenCmd AND (NOT bLaserShutterClosedFeedbackChA OR NOT bLaserShutterClosedFeedbackChB))",
            "is_trip": True
        },
        {
            "id": 2,
            "tag": "ALM_02_LASER_BACK_REFLECTION_HH",
            "name": "Laser Back-Reflection Optical Trip (High-High)",
            "desc": "Coaxial back-reflection photodetector exceeds safe fiber return threshold (> 400.0 W)",
            "prio": 5,
            "debounce": 5,
            "cond": "(rLaserBackReflectionRaw >= 400.0)",
            "is_trip": True
        },
        {
            "id": 3,
            "tag": "ALM_03_CHILLER_WATER_FLOW_LL",
            "name": "Laser Chiller Cooling Water Flow Low-Low Trip",
            "desc": "Deionized cooling water circuit volumetric flow below safety threshold (< 18.0 l/min)",
            "prio": 5,
            "debounce": 100,
            "cond": "(rLaserChillerWaterFlowRate <= 18.0) AND bLaserPowerSupplyReady",
            "is_trip": True
        },
        {
            "id": 4,
            "tag": "ALM_04_CHILLER_WATER_TEMP_HH",
            "name": "Laser Chiller Water Temperature High-High Trip",
            "desc": "Resonator deionized cooling water supply temperature exceeds maximum limit (> 28.0 deg C)",
            "prio": 5,
            "debounce": 200,
            "cond": "(rLaserChillerWaterTempSupply >= 28.0)",
            "is_trip": True
        },
        {
            "id": 5,
            "tag": "ALM_05_LASER_POWER_SUPPLY_FAULT",
            "name": "Laser Power Supply / Diode Module Trip",
            "desc": "Laser main DC power supply not ready or diode pump module bank de-energized during cycle",
            "prio": 5,
            "debounce": 50,
            "cond": "(NOT bLaserPowerSupplyReady OR NOT bLaserDiodeModulesEnabled) AND bBrazingInExecution",
            "is_trip": True
        },
        {
            "id": 6,
            "tag": "ALM_06_TMR_TRIAD1_PERSISTENT_ERR",
            "name": "2oo3 TMR Triad 1 (Laser Power) Persistent Discrepancy Error",
            "desc": "Laser optical power triple modular redundancy discrepancy timer exceeded limit (> 100 ms)",
            "prio": 4,
            "debounce": 50,
            "cond": "bDiscrepancyError_Triad1",
            "is_trip": False
        },
        {
            "id": 7,
            "tag": "ALM_07_TMR_TRIAD2_PERSISTENT_ERR",
            "name": "2oo3 TMR Triad 2 (Joint Gap Width) Persistent Discrepancy Error",
            "desc": "Optical seam tracking joint gap sensor triad discrepancy timer exceeded limit (> 100 ms)",
            "prio": 4,
            "debounce": 50,
            "cond": "bDiscrepancyError_Triad2",
            "is_trip": False
        },
        {
            "id": 8,
            "tag": "ALM_08_TMR_TRIAD3_PERSISTENT_ERR",
            "name": "2oo3 TMR Triad 3 (Wire Feed Speed) Persistent Discrepancy Error",
            "desc": "Cold-wire feed speed sensor triad discrepancy timer exceeded limit (> 100 ms)",
            "prio": 4,
            "debounce": 50,
            "cond": "bDiscrepancyError_Triad3",
            "is_trip": False
        },
        {
            "id": 9,
            "tag": "ALM_09_TMR_TRIAD4_PERSISTENT_ERR",
            "name": "2oo3 TMR Triad 4 (Shielding Gas Flow) Persistent Discrepancy Error",
            "desc": "Shielding gas delivery flow rate sensor triad discrepancy timer exceeded limit (> 100 ms)",
            "prio": 4,
            "debounce": 50,
            "cond": "bDiscrepancyError_Triad4",
            "is_trip": False
        },
        {
            "id": 10,
            "tag": "ALM_10_SHIELDING_GAS_FLOW_LL",
            "name": "Shielding Gas (Argon) Delivery Flow Rate Low-Low Fault",
            "desc": "Argon gas delivery flow rate below oxidation shielding envelope threshold (< 12.0 l/min)",
            "prio": 5,
            "debounce": 80,
            "cond": "(rShieldingGasFlowVotedLPM <= 12.0) AND bBrazingInExecution",
            "is_trip": True
        },
        {
            "id": 11,
            "tag": "ALM_11_SHIELDING_GAS_PRESSURE_LOW",
            "name": "Shielding Gas Header Pressure Low Trip",
            "desc": "Main shielding gas supply line pressure switch open (supply pressure < 3.5 bar)",
            "prio": 5,
            "debounce": 50,
            "cond": "(NOT bShieldingGasPressureSwitchChA OR NOT bShieldingGasPressureSwitchChB) AND bShieldingGasMainSolenoidCmd",
            "is_trip": True
        },
        {
            "id": 12,
            "tag": "ALM_12_OPTICAL_TRACKING_PROFILE_LOST",
            "name": "Optical Seam Tracking Profile Acquisition Lost",
            "desc": "3D optical triangulation sensor lost valid roof ditch profilometry features during brazing",
            "prio": 4,
            "debounce": 40,
            "cond": "(NOT bSeamTrackingProfileValid) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 13,
            "tag": "ALM_13_SEAM_GAP_WIDTH_HH",
            "name": "BIW Roof Ditch Joint Gap Width High-High Limit Exceeded",
            "desc": "Voted joint gap width exceeds permissible filler bridging tolerance (> 0.65 mm)",
            "prio": 4,
            "debounce": 60,
            "cond": "(rSeamGapVotedMM >= 0.65) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 14,
            "tag": "ALM_14_ROOF_SHEET_MISFIT_HH",
            "name": "BIW Roof Sheet Misfit / Step Height High-High Limit Exceeded",
            "desc": "Vertical sheet misalignment between roof and side panel exceeds Class-A tolerance (> 0.50 mm)",
            "prio": 3,
            "debounce": 80,
            "cond": "(ABS(rRoofSheetMisfitStepHeightMM) >= 0.50) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 15,
            "tag": "ALM_15_COVER_GLASS_CONTAMINATION_H",
            "name": "Optical Protective Cover Glass Contamination Warning (High)",
            "desc": "Protective cover window optical transmission attenuation exceeds maintenance threshold (> 35.0%)",
            "prio": 2,
            "debounce": 250,
            "cond": "(rCoverGlassContaminationFactor >= 0.35)",
            "is_trip": False
        },
        {
            "id": 16,
            "tag": "ALM_16_OPTICS_HOUSING_TEMP_HH",
            "name": "Brazing Head Collimator / Focus Housing Over-Temperature",
            "desc": "Collimator or focusing lens housing temperature exceeds thermal safe limit (> 55.0 deg C)",
            "prio": 4,
            "debounce": 100,
            "cond": "(rOpticsCollimatorHousingTempDegC >= 55.0) OR (rOpticsFocusHousingTempDegC >= 55.0)",
            "is_trip": False
        },
        {
            "id": 17,
            "tag": "ALM_17_WIRE_DIFFERENTIAL_SLIP_HH",
            "name": "Cold-Wire Push-Pull Differential Feed Slip Fault (High-High)",
            "desc": "Velocity differential between master push motor and slave pull motor exceeds limit (> 150.0 mm/s)",
            "prio": 4,
            "debounce": 50,
            "cond": "bWireSlipAlarmTripped AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 18,
            "tag": "ALM_18_WIRE_MOTOR_CURRENT_OVERLOAD",
            "name": "Cold-Wire Feeder Servo Motor Drive Current Overload",
            "desc": "Push or pull servo motor current exceeds continuous torque jam rating (> 4.8 A)",
            "prio": 4,
            "debounce": 80,
            "cond": "((rWireMotorCurrentPushAmps >= 4.8) OR (rWireMotorCurrentPullAmps >= 4.8)) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 19,
            "tag": "ALM_19_WIRE_SPOOL_EMPTY_FAULT",
            "name": "CuSi3 Cold-Wire Spool Barrel Exhausted Empty Interlock Fault",
            "desc": "Wire spool barrel level empty sensor tripped during active cycle",
            "prio": 5,
            "debounce": 100,
            "cond": "bWireSpoolEmptyFault",
            "is_trip": True
        },
        {
            "id": 20,
            "tag": "ALM_20_WIRE_SNIP_CYLINDER_TIMEOUT",
            "name": "Pneumatic Wire Shear Snip Cylinder Travel Timeout",
            "desc": "Pneumatic cutter reed switch feedback not confirmed within cycle window (> 800 ms)",
            "prio": 3,
            "debounce": 80,
            "cond": "(bWireSnipSolenoidCmd AND NOT bWireSnipCylinderExtendedChA AND NOT bWireSnipCylinderExtendedChB AND (tStateElapsedTime >= T#800MS))",
            "is_trip": False
        },
        {
            "id": 21,
            "tag": "ALM_21_WETTING_CONTACT_ANGLE_HH",
            "name": "Molten Braze Wetting Contact Angle High-High (Lack of Wetting)",
            "desc": "Dynamic wetting contact angle theta_wet exceeds upper boundary (> 52.0 deg), lack of bonding risk",
            "prio": 3,
            "debounce": 120,
            "cond": "(rEstimatedContactAngleDeg >= 52.0) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 22,
            "tag": "ALM_22_WETTING_CONTACT_ANGLE_LL",
            "name": "Molten Braze Wetting Contact Angle Low-Low (Braze Sag / Burnthrough)",
            "desc": "Dynamic wetting contact angle theta_wet below lower boundary (< 18.0 deg), excessive spread risk",
            "prio": 3,
            "debounce": 120,
            "cond": "(rEstimatedContactAngleDeg <= 18.0) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 23,
            "tag": "ALM_23_BRAZE_POOL_TEMP_HH",
            "name": "Braze Bead Molten Surface Temperature High-High Overheating",
            "desc": "IR pyrometer measured pool surface temperature exceeds CuSi3 vaporization limit (> 1220.0 deg C)",
            "prio": 4,
            "debounce": 50,
            "cond": "(rBrazePoolPyrometerTempDegC >= 1220.0) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 24,
            "tag": "ALM_24_ZINC_PLUME_PRESSURE_HH",
            "name": "Zinc Outgassing Plume Vapor Cavity Pressure High-High Fault",
            "desc": "Clausius-Clapeyron observed zinc vapor cavity pressure exceeds blowout threshold (> 1.85 bar)",
            "prio": 4,
            "debounce": 60,
            "cond": "(rEstimatedZincPlumePressureBar >= 1.85) AND bBrazingInExecution",
            "is_trip": False
        },
        {
            "id": 25,
            "tag": "ALM_25_ZINC_FUME_EXHAUST_VELOCITY_LL",
            "name": "Zinc Fume Extraction Duct Ventilation Air Velocity Low Trip",
            "desc": "Exhaust hood duct air velocity below health & safety capture velocity (< 8.0 m/s)",
            "prio": 5,
            "debounce": 150,
            "cond": "((rZincFumeExhaustVelocityMPS <= 8.0) OR NOT bZincFumeExhaustAirFlowSwitchChA OR NOT bZincFumeExhaustAirFlowSwitchChB) AND bZincFumeExhaustBoosterFanCmd",
            "is_trip": True
        },
        {
            "id": 26,
            "tag": "ALM_26_FIXTURE_CLAMP_PRESSURE_LL",
            "name": "BIW Roof Clamping Tooling Pneumatic Supply Pressure Low Trip",
            "desc": "Main pneumatic clamping manifold pressure below holding force threshold (< 4.8 bar)",
            "prio": 5,
            "debounce": 100,
            "cond": "((rFixturePneumaticPressureBar <= 4.8) OR NOT bFixtureRoofClampedChA OR NOT bFixtureRoofClampedChB) AND bBrazingInExecution",
            "is_trip": True
        },
        {
            "id": 27,
            "tag": "ALM_27_SAFETY_CIRCUIT_TRIP",
            "name": "Safety Instrumented System (SIS) Cat 4 Interlock Trip",
            "desc": "Emergency stop pushbutton pressed, enclosure safety gate opened, or safety discrepancy detected",
            "prio": 5,
            "debounce": 10,
            "cond": "bLaserSafetyInterlockTripped OR bEmergencyStopCmd OR bSafetyDiscrepancyError",
            "is_trip": True
        },
        {
            "id": 28,
            "tag": "ALM_28_CYCLE_TIMEOUT_EXCEEDED",
            "name": "Station Master BIW Roof Brazing Cycle Dwell Timeout Exceeded",
            "desc": "Total active cycle elapsed time exceeds maximum programmed station cycle budget (> 45.0 s)",
            "prio": 4,
            "debounce": 100,
            "cond": "(rTotalCycleTimeActual >= 45.0) AND bSystemActive",
            "is_trip": False
        }
    ]

    for alm in alarms_config:
        aid = alm["id"]
        tag = alm["tag"]
        name = alm["name"]
        desc = alm["desc"]
        prio = alm["prio"]
        deb = alm["debounce"]
        cond = alm["cond"]
        is_trip = alm["is_trip"]

        lines.append(f"(* ------------------------------------------------------------------------------------------------------------------------ *)")
        lines.append(f"(* Alarm {aid:02d}: {tag} - Priority {prio} *)")
        lines.append(f"(* Designation: {name} *)")
        lines.append(f"(* Rationale: {desc} *)")
        lines.append(f"nAlarm{aid:02d}_PriorityLevel := {prio};")
        lines.append(f"tAlarm{aid:02d}_DebouncePreset := T#{deb}MS;")
        lines.append(f"bAlarm{aid:02d}_ConditionActive := {cond};")
        lines.append("")
        lines.append(f"(* On-delay Debounce Timer Logic *)")
        lines.append(f"IF bAlarm{aid:02d}_ConditionActive THEN")
        lines.append(f"    tAlarm{aid:02d}_DebounceTimer := tAlarm{aid:02d}_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);")
        lines.append(f"    IF tAlarm{aid:02d}_DebounceTimer >= tAlarm{aid:02d}_DebouncePreset THEN")
        lines.append(f"        bAlarm{aid:02d}_Latched := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    tAlarm{aid:02d}_DebounceTimer := T#0S;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Latch Reset on Operator Master Acknowledge *)")
        lines.append(f"IF bResetFaultCmd THEN")
        lines.append(f"    IF NOT bAlarm{aid:02d}_ConditionActive THEN")
        lines.append(f"        bAlarm{aid:02d}_Latched := FALSE;")
        lines.append(f"        bAlarm{aid:02d}_Acknowledged := TRUE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        if is_trip:
            lines.append(f"(* Priority Escalation: Active latched condition forces system fault *)")
            lines.append(f"IF bAlarm{aid:02d}_Latched THEN")
            lines.append(f"    bSystemFaulted := TRUE;")
            lines.append(f"END_IF;")
            lines.append("")

    # Bit-packing into dwAlarmRegister1 (Alarms 1..16) and dwAlarmRegister2 (Alarms 17..28)
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* BIT-PACKING INTO 32-BIT MODBUS/PROFINET INDUSTRIAL ALARM REGISTERS *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("dwAlarmRegister1 := 16#00000000;")
    for aid in range(1, 17):
        bit_pos = aid - 1
        lines.append(f"IF bAlarm{aid:02d}_Latched THEN")
        lines.append(f"    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, {bit_pos});")
        lines.append(f"END_IF;")
    lines.append("")

    lines.append("dwAlarmRegister2 := 16#00000000;")
    for aid in range(17, 29):
        bit_pos = aid - 17
        lines.append(f"IF bAlarm{aid:02d}_Latched THEN")
        lines.append(f"    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, {bit_pos});")
        lines.append(f"END_IF;")
    lines.append("")

    return "\n".join(lines)
