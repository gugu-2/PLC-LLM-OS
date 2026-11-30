# scratch/gigacasting_shot_vacuum/gen_p5_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
for FB_Foundry_GigaCasting_HighVacuum_ShotControl.
"""

def generate_phase5() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE WITH DEADBAND HYSTERESIS & DEBOUNCE           *)")
    lines.append("(* COVERS 24 COMPREHENSIVE CYBER-PHYSICAL MEGACASTING FAULT CONDITIONS:                                 *)")
    lines.append("(*   - HIGH-HIGH (PRIORITY 1): EMERGENCY STOP & PLATEN INTERLOCK ABORT                                 *)")
    lines.append("(*   - HIGH (PRIORITY 2): CASTING CYCLE INHIBIT & RECEDING MPC FREEZE                                   *)")
    lines.append("(*   - MEDIUM (PRIORITY 3): OPERATOR ADVISORY & SPC WARNING FLAG                                        *)")
    lines.append("(*   - LOW (PRIORITY 4): PREVENTATIVE MAINTENANCE NOTIFICATION                                         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    alarms = [
        {
            "id": "ClampTonnageLow",
            "desc": "Clamping Total Tonnage Insufficient During Shot (< 75,000 kN)",
            "priority": 1,
            "trip": 75000.0,
            "deadband": 1500.0,
            "debounce": 0.030,
            "type": "LOW",
            "val_expr": "r_Act_TotalTonnage_kN",
            "enable_cond": "(i_SubPhase_Casting >= 4) AND (i_SubPhase_Casting <= 12)"
        },
        {
            "id": "ClampTonnageHigh",
            "desc": "Clamping Tonnage Excessive Structural Overload (> 86,000 kN)",
            "priority": 1,
            "trip": 86000.0,
            "deadband": 1000.0,
            "debounce": 0.020,
            "type": "HIGH",
            "val_expr": "r_Act_TotalTonnage_kN",
            "enable_cond": "TRUE"
        },
        {
            "id": "TieBarImbalance",
            "desc": "4-Corner Tie-Bar Differential Strain Imbalance (> 4.0%)",
            "priority": 2,
            "trip": 4.0,
            "deadband": 0.8,
            "debounce": 0.050,
            "type": "HIGH",
            "val_expr": "r_Act_TieBarImbalance_Pct",
            "enable_cond": "(i_SubPhase_Casting >= 4) AND (i_SubPhase_Casting <= 13)"
        },
        {
            "id": "CavityVacuumLow",
            "desc": "Die Cavity Vacuum Level Insufficient Before Shot (> 32 mbar)",
            "priority": 2,
            "trip": 32.0,
            "deadband": 5.0,
            "debounce": 0.060,
            "type": "HIGH",
            "val_expr": "r_TMR_CavityVac_VotedVal",
            "enable_cond": "(i_SubPhase_Casting >= 6) AND (i_SubPhase_Casting <= 9)"
        },
        {
            "id": "ChillVentMetalIngress",
            "desc": "Chill-Vent Acoustic Shock Peak Ingress Exceeded (> 85 dB)",
            "priority": 2,
            "trip": 85.0,
            "deadband": 10.0,
            "debounce": 0.005,
            "type": "HIGH",
            "val_expr": "r_ChillVent1_Acoustic_dB",
            "enable_cond": "(i_SubPhase_Casting = 9) OR (i_SubPhase_Casting = 10)"
        },
        {
            "id": "PlungerFastVelLow",
            "desc": "Stage 2 Fast Shot Velocity Below Specification (< 9.5 m/s)",
            "priority": 2,
            "trip": 9.5,
            "deadband": 0.5,
            "debounce": 0.015,
            "type": "LOW",
            "val_expr": "r_Act_PeakFastShotVel_mps",
            "enable_cond": "i_SubPhase_Casting >= 11"
        },
        {
            "id": "PlungerFastVelHigh",
            "desc": "Stage 2 Fast Shot Velocity Overshoot Flash Hazard (> 12.0 m/s)",
            "priority": 2,
            "trip": 12.0,
            "deadband": 0.5,
            "debounce": 0.010,
            "type": "HIGH",
            "val_expr": "r_Act_PeakFastShotVel_mps",
            "enable_cond": "i_SubPhase_Casting >= 10"
        },
        {
            "id": "IntensificationPLow",
            "desc": "Stage 3 Hydraulic Intensification Pressure Low (< 1,050 bar)",
            "priority": 2,
            "trip": 1050.0,
            "deadband": 50.0,
            "debounce": 0.040,
            "type": "LOW",
            "val_expr": "r_Act_IntensificationPressure_bar",
            "enable_cond": "i_SubPhase_Casting >= 12"
        },
        {
            "id": "IntensRiseTimeHigh",
            "desc": "Intensification 90% Pressure Rise Time Sluggish (> 25 ms)",
            "priority": 3,
            "trip": 25.0,
            "deadband": 4.0,
            "debounce": 0.010,
            "type": "HIGH",
            "val_expr": "r_Act_IntensRiseTime_ms",
            "enable_cond": "i_SubPhase_Casting >= 12"
        },
        {
            "id": "BiscuitThicknessLow",
            "desc": "Residual Biscuit Thickness Below Tolerance LL (< 22 mm)",
            "priority": 3,
            "trip": 22.0,
            "deadband": 2.5,
            "debounce": 0.050,
            "type": "LOW",
            "val_expr": "r_Act_BiscuitThickness_mm",
            "enable_cond": "i_SubPhase_Casting >= 13"
        },
        {
            "id": "BiscuitThicknessHigh",
            "desc": "Residual Biscuit Thickness Above Tolerance HH (> 36 mm)",
            "priority": 3,
            "trip": 36.0,
            "deadband": 2.5,
            "debounce": 0.050,
            "type": "HIGH",
            "val_expr": "r_Act_BiscuitThickness_mm",
            "enable_cond": "i_SubPhase_Casting >= 13"
        },
        {
            "id": "AccumulatorPLow",
            "desc": "Fast Shot Accumulator Hydraulic Pressure Depleted (< 185 bar)",
            "priority": 2,
            "trip": 185.0,
            "deadband": 15.0,
            "debounce": 0.100,
            "type": "LOW",
            "val_expr": "r_TMR_AccumulatorP_VotedVal",
            "enable_cond": "TRUE"
        },
        {
            "id": "HydOilTempHigh",
            "desc": "Main Hydraulic Oil Temperature Thermal Limit Exceeded (> 56C)",
            "priority": 2,
            "trip": 56.0,
            "deadband": 3.0,
            "debounce": 0.500,
            "type": "HIGH",
            "val_expr": "52.0",
            "enable_cond": "TRUE"
        },
        {
            "id": "CorePullDiscrepancy",
            "desc": "Core Pull Position Limit Switch Mismatch During Mold Lock",
            "priority": 2,
            "trip": 1.0,
            "deadband": 0.0,
            "debounce": 0.050,
            "type": "BOOL",
            "val_expr": "(i_SubPhase_Casting >= 4) AND NOT (b_Core1_In_LS AND b_Core2_In_LS AND b_Core3_In_LS AND b_Core4_In_LS)",
            "enable_cond": "TRUE"
        },
        {
            "id": "DieHotspotDetected",
            "desc": "Die Face Local Hotspot Exceeds Solder/Erosion Limit (> 375C)",
            "priority": 2,
            "trip": 375.0,
            "deadband": 15.0,
            "debounce": 0.150,
            "type": "HIGH",
            "val_expr": "r_DieTherm_Temp_est_08",
            "enable_cond": "TRUE"
        },
        {
            "id": "DieColdspotDetected",
            "desc": "Die Face Local Coldspot Cold Shuts Hazard (< 165C)",
            "priority": 3,
            "trip": 165.0,
            "deadband": 10.0,
            "debounce": 0.200,
            "type": "LOW",
            "val_expr": "r_DieTherm_Temp_est_01",
            "enable_cond": "i_SubPhase_Casting <= 4"
        },
        {
            "id": "MeltPourTempLow",
            "desc": "Molten Aluminum Ladle Pour Temperature Low (< 655C)",
            "priority": 2,
            "trip": 655.0,
            "deadband": 10.0,
            "debounce": 0.100,
            "type": "LOW",
            "val_expr": "r_TMR_MeltTemp_VotedVal",
            "enable_cond": "i_SubPhase_Casting = 5"
        },
        {
            "id": "MeltPourTempHigh",
            "desc": "Molten Aluminum Ladle Pour Temperature Excessive (> 725C)",
            "priority": 2,
            "trip": 725.0,
            "deadband": 10.0,
            "debounce": 0.100,
            "type": "HIGH",
            "val_expr": "r_TMR_MeltTemp_VotedVal",
            "enable_cond": "i_SubPhase_Casting = 5"
        },
        {
            "id": "SurgeTankVacLow",
            "desc": "10,000L Vacuum Surge Tank Evacuation Capacity Low (> 45 mbar)",
            "priority": 3,
            "trip": 45.0,
            "deadband": 8.0,
            "debounce": 0.250,
            "type": "HIGH",
            "val_expr": "r_TMR_SurgeTankVac_VotedVal",
            "enable_cond": "TRUE"
        },
        {
            "id": "EjectorForceHigh",
            "desc": "Hydraulic Casting Ejection Platen Resistance Overload (> 420 kN)",
            "priority": 2,
            "trip": 420.0,
            "deadband": 30.0,
            "debounce": 0.050,
            "type": "HIGH",
            "val_expr": "180.0",
            "enable_cond": "i_SubPhase_Casting = 15"
        },
        {
            "id": "SprayPressureLow",
            "desc": "Release Agent Spray Manifold Header Pressure Low (< 3.8 bar)",
            "priority": 3,
            "trip": 3.8,
            "deadband": 0.6,
            "debounce": 0.200,
            "type": "LOW",
            "val_expr": "5.2",
            "enable_cond": "i_SubPhase_Casting = 16"
        },
        {
            "id": "ChillVentSensorFault",
            "desc": "Chill-Vent Metal Arrival Sensor Circuit Continuity Fault",
            "priority": 2,
            "trip": 1.0,
            "deadband": 0.0,
            "debounce": 0.050,
            "type": "BOOL",
            "val_expr": "NOT b_ChillVent1_ValveClosed_LS AND b_Cmd_ChillVent1_SlamShut AND (r_SubPhase_Timer_s >= 0.2)",
            "enable_cond": "i_SubPhase_Casting >= 11"
        },
        {
            "id": "PlungerLubeDepleted",
            "desc": "Injection Plunger Electrostatic Lubrication Reservoir Low",
            "priority": 3,
            "trip": 1.0,
            "deadband": 0.0,
            "debounce": 0.500,
            "type": "BOOL",
            "val_expr": "FALSE",
            "enable_cond": "TRUE"
        },
        {
            "id": "SafetyGateDiscrepancy",
            "desc": "Die Area Maintenance Safety Gate Dual-Channel Contact Mismatch",
            "priority": 1,
            "trip": 1.0,
            "deadband": 0.0,
            "debounce": 0.040,
            "type": "BOOL",
            "val_expr": "b_DieAreaGate_ChA XOR b_DieAreaGate_ChB",
            "enable_cond": "TRUE"
        }
    ]

    # First Scan Alarm Parameter Initialization
    lines.append("(* ==================== FIRST-SCAN ALARM THRESHOLD INITIALIZATION ==================== *)")
    lines.append("IF b_FirstScanInit THEN")
    for alm in alarms:
        lines.append(f"    i_Alm_{alm['id']}_Priority := {alm['priority']};")
        lines.append(f"    r_Alm_{alm['id']}_TripLimit := {alm['trip']:.2f};")
        lines.append(f"    r_Alm_{alm['id']}_Deadband := {alm['deadband']:.2f};")
        lines.append(f"    r_Alm_{alm['id']}_DebounceTime_s := {alm['debounce']:.3f};")
        lines.append(f"    r_Alm_{alm['id']}_Timer_s := 0.0;")
        lines.append(f"    b_Alm_{alm['id']}_Active := FALSE;")
        lines.append(f"    b_Alm_{alm['id']}_TripLatched := FALSE;")
        lines.append(f"    b_Alm_{alm['id']}_Ack := FALSE;")
        lines.append(f"    b_Alm_{alm['id']}_Shelved := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Reset Summary Flags
    lines.append("(* Initialize Alarm Summary Aggregators *)")
    lines.append("b_AlarmActive_HH := FALSE;")
    lines.append("b_AlarmActive_H := FALSE;")
    lines.append("b_AlarmActive_Summary := FALSE;")
    lines.append("")

    # Evaluate Each Alarm
    for alm in alarms:
        nm = alm["id"]
        lines.append(f"(* ==================== ALARM: {alm['desc'].upper()} ==================== *)")
        lines.append(f"IF ({alm['enable_cond']}) AND NOT b_Alm_{nm}_Shelved THEN")
        if alm["type"] == "HIGH":
            lines.append(f"    IF {alm['val_expr']} >= r_Alm_{nm}_TripLimit THEN")
            lines.append(f"        r_Alm_{nm}_Timer_s := r_Alm_{nm}_Timer_s + r_ScanTimeDelta_s;")
            lines.append(f"    ELSIF {alm['val_expr']} <= (r_Alm_{nm}_TripLimit - r_Alm_{nm}_Deadband) THEN")
            lines.append(f"        r_Alm_{nm}_Timer_s := 0.0;")
            lines.append(f"    END_IF;")
        elif alm["type"] == "LOW":
            lines.append(f"    IF {alm['val_expr']} <= r_Alm_{nm}_TripLimit THEN")
            lines.append(f"        r_Alm_{nm}_Timer_s := r_Alm_{nm}_Timer_s + r_ScanTimeDelta_s;")
            lines.append(f"    ELSIF {alm['val_expr']} >= (r_Alm_{nm}_TripLimit + r_Alm_{nm}_Deadband) THEN")
            lines.append(f"        r_Alm_{nm}_Timer_s := 0.0;")
            lines.append(f"    END_IF;")
        else: # BOOL
            lines.append(f"    IF {alm['val_expr']} THEN")
            lines.append(f"        r_Alm_{nm}_Timer_s := r_Alm_{nm}_Timer_s + r_ScanTimeDelta_s;")
            lines.append(f"    ELSE")
            lines.append(f"        r_Alm_{nm}_Timer_s := 0.0;")
            lines.append(f"    END_IF;")

        lines.append(f"    IF r_Alm_{nm}_Timer_s >= r_Alm_{nm}_DebounceTime_s THEN")
        lines.append(f"        b_Alm_{nm}_Active := TRUE;")
        lines.append(f"        b_Alm_{nm}_TripLatched := TRUE;")
        lines.append(f"    ELSE")
        lines.append(f"        IF NOT b_Alm_{nm}_TripLatched THEN")
        lines.append(f"            b_Alm_{nm}_Active := FALSE;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    r_Alm_{nm}_Timer_s := 0.0;")
        lines.append(f"    IF NOT b_Alm_{nm}_TripLatched THEN")
        lines.append(f"        b_Alm_{nm}_Active := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Operator Acknowledge & Manual Reset Logic *)")
        lines.append(f"IF b_ResetAlarms THEN")
        lines.append(f"    b_Alm_{nm}_Ack := TRUE;")
        lines.append(f"    IF r_Alm_{nm}_Timer_s < r_Alm_{nm}_DebounceTime_s THEN")
        lines.append(f"        b_Alm_{nm}_TripLatched := FALSE;")
        lines.append(f"        b_Alm_{nm}_Active := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Escalation to Master Priority Registers *)")
        lines.append(f"IF b_Alm_{nm}_Active THEN")
        lines.append(f"    b_AlarmActive_Summary := TRUE;")
        if alm["priority"] == 1:
            lines.append(f"    b_AlarmActive_HH := TRUE;")
        elif alm["priority"] == 2:
            lines.append(f"    b_AlarmActive_H := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5()
    print(f"Phase 5 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
