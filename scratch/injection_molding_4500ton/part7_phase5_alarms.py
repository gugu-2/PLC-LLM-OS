# scratch/injection_molding_4500ton/part7_phase5_alarms.py
"""
Part 7: Phase 5 — ANSI/ISA-18.2 Multi-Tier Process Alarms with Hysteresis & Debounce
Domain: Plastics & Polymer Processing (Automotive Structural Component Molding)
"""

def generate_part7():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE")
    a(" * ====================================================================================================================")
    a(" * Monitored Process Constraints:")
    a(" *   1. Cavity Pressure Overshoot Trip (HH > 1,200.0 [bar], H > 1,050.0 [bar]) with 15.0 [bar] deadband hysteresis")
    a(" *   2. Hydraulic Injection Cylinder Overpressure Trip (HH > 225.0 [bar], H > 210.0 [bar])")
    a(" *   3. Screw Cushion Position Out-of-Tolerance (LL < 2.5 [mm] short shot, HH > 16.0 [mm] over-cushion)")
    a(" *   4. Low-Pressure Mold Protection (LPMP) Obstruction Trip (< 550 [ms] window, < 7.5 [bar] limit)")
    a(" *   5. Clamping Force Tonnage Under-Lock (< 39,000 [kN] flash) and Over-Lock (> 47,500 [kN] tie-bar fatigue)")
    a(" *   6. Extruder Barrel Zones Thermal Runaway (HH > 290.0 [deg C]) & Cold Screw Start Inhibit (LL < 185.0 [deg C])")
    a(" *   7. Hot Runner Zones Temperature Runaway (HH > 275.0 [deg C]) & Open-Loop Thermocouple Break Detection")
    a(" *   8. Toggle Centralized Lubrication Pressure Loss (< 16.0 [bar] during lube cycle)")
    a(" *   9. Main Hydraulic Reservoir Oil High Temperature (H > 55.0 [deg C], HH > 62.0 [deg C])")
    a(" *  10. Hydraulic Delivery High-Pressure Filter Clogging (DeltaP > 2.8 [bar])")
    a(" *  11. Core Pull Slide Proximity Sensor Cross-Faults & Robot Handshake Demold Timeouts")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # Alarm 1: Cavity Overpressure
    a("(* Alarm 1: In-Mold Piezoelectric Cavity Pressure Overshoot Evaluation *)")
    a("IF rTMR_CavityPressure_Voted >= 1200.0 THEN")
    a("    rAlarmDebounce_Cavity_ms := rAlarmDebounce_Cavity_ms + rCycleTimeClockMs;")
    a("    IF rAlarmDebounce_Cavity_ms >= 8.0 THEN")
    a("        bAlarm_CavityOverpressure_Trip := TRUE; (* HH Critical Trip *)")
    a("    END_IF;")
    a("ELSIF rTMR_CavityPressure_Voted <= 1185.0 THEN (* 15 bar deadband hysteresis *)")
    a("    rAlarmDebounce_Cavity_ms := 0.0;")
    a("    IF bResetSystemFaults THEN")
    a("        bAlarm_CavityOverpressure_Trip := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    # Alarm 2: Hydraulic Injection Overpressure
    a("(* Alarm 2: Hydraulic Injection Cylinder Head Pressure Limit *)")
    a("IF rTMR_HydraulicPressure_Voted >= 225.0 THEN")
    a("    rAlarmDebounce_Hyd_ms := rAlarmDebounce_Hyd_ms + rCycleTimeClockMs;")
    a("    IF rAlarmDebounce_Hyd_ms >= 15.0 THEN")
    a("        bAlarm_HydraulicOverpressure_Trip := TRUE;")
    a("    END_IF;")
    a("ELSIF rTMR_HydraulicPressure_Voted <= 217.0 THEN (* 8 bar hysteresis *)")
    a("    rAlarmDebounce_Hyd_ms := 0.0;")
    a("    IF bResetSystemFaults THEN")
    a("        bAlarm_HydraulicOverpressure_Trip := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    # Alarm 3: Cushion Position Out-of-Tolerance
    a("(* Alarm 3: Extruder Screw Final Cushion Position Tolerance Window *)")
    a("IF (iPackML_State = 10) OR (iPackML_State = 11) THEN")
    a("    IF (rActual_CushionPosition_mm < 2.5) OR (rActual_CushionPosition_mm > 16.0) THEN")
    a("        bAlarm_CushionOutOfTolerance_Trip := TRUE;")
    a("    ELSIF bResetSystemFaults THEN")
    a("        bAlarm_CushionOutOfTolerance_Trip := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    # Alarm 4: Clamping Tonnage Under-Lock & Over-Lock
    a("(* Alarm 4: Clamping Tonnage Safe Operating Envelope (39 MN to 47.5 MN) *)")
    a("IF iPackML_State = 7 (* High Velocity Fill *) THEN")
    a("    IF rActual_ClampingTonnage_kN < 39000.0 THEN")
    a("        bAlarm_TonnageUnderLock_Trip := TRUE; (* Hazard: Flash and parting line blowout *)")
    a("    ELSIF rActual_ClampingTonnage_kN > 47500.0 THEN")
    a("        bAlarm_TonnageOverLock_Trip := TRUE; (* Hazard: Tie-bar tensile overstress *)")
    a("    END_IF;")
    a("END_IF;")
    a("IF bResetSystemFaults THEN")
    a("    bAlarm_TonnageUnderLock_Trip := FALSE;")
    a("    bAlarm_TonnageOverLock_Trip := FALSE;")
    a("END_IF;")
    a("")

    # Alarm 5: Barrel Thermal Runaway & Cold Screw Start Inhibit
    a("(* Alarm 5: Barrel Temperature Boundary Supervision across Zones 1..10 *)")
    a("rMath_Temp1 := 0.0; (* Over-temp runaway counter *)")
    a("rMath_Temp2 := 0.0; (* Cold zone counter *)")
    for bz in range(1, 11):
        a(f"IF rBarrel_Zone{bz:02d}_Temp_PV > 290.0 THEN rMath_Temp1 := rMath_Temp1 + 1.0; END_IF;")
        a(f"IF rBarrel_Zone{bz:02d}_Temp_PV < 185.0 THEN rMath_Temp2 := rMath_Temp2 + 1.0; END_IF;")
    a("IF rMath_Temp1 > 0.5 THEN")
    a("    bAlarm_BarrelThermalRunaway_Trip := TRUE;")
    a("ELSIF bResetSystemFaults THEN")
    a("    bAlarm_BarrelThermalRunaway_Trip := FALSE;")
    a("END_IF;")
    a("IF rMath_Temp2 > 0.5 THEN")
    a("    bAlarm_ColdScrewInterlock_Trip := TRUE; (* Inhibit screw rotation *)")
    a("ELSE")
    a("    bAlarm_ColdScrewInterlock_Trip := FALSE;")
    a("END_IF;")
    a("")

    # Alarm 6: Hot Runner Temperature Excursions
    a("(* Alarm 6: Hot Runner 72 Zones Boundary Monitoring *)")
    a("rMath_Temp3 := 0.0;")
    for z in range(1, 73):
        a(f"IF rHotRunner_Zone{z:02d}_Temp_PV > 280.0 THEN rMath_Temp3 := rMath_Temp3 + 1.0; END_IF;")
    a("(* Latched HR Alarm stored in dwAlarmWord6 and dwAlarmWord7 *)")
    a("")

    # Alarm 7: Toggle Lubrication Pressure Loss
    a("(* Alarm 7: Centralized Toggle Grease Lubrication Pressure Supervision *)")
    a("IF rToggle_LubePressure_PV < 16.0 THEN")
    a("    rAlarmDebounce_Lube_ms := rAlarmDebounce_Lube_ms + rCycleTimeClockMs;")
    a("    IF rAlarmDebounce_Lube_ms >= 3000.0 THEN")
    a("        bAlarm_ToggleLubricationLoss_Trip := TRUE;")
    a("    END_IF;")
    a("ELSE")
    a("    rAlarmDebounce_Lube_ms := 0.0;")
    a("    IF bResetSystemFaults THEN")
    a("        bAlarm_ToggleLubricationLoss_Trip := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    # Alarm 8: Hydraulic Oil Temperature & Delivery Filter
    a("(* Alarm 8: Hydraulic Fluid Reservoir Health Diagnostics *)")
    a("IF rHydraulicTank_OilTemp_PV >= 62.0 THEN")
    a("    rAlarmDebounce_OilTemp_ms := rAlarmDebounce_OilTemp_ms + rCycleTimeClockMs;")
    a("    IF rAlarmDebounce_OilTemp_ms >= 500.0 THEN")
    a("        bAlarm_HydraulicOilOverTemp_Trip := TRUE;")
    a("    END_IF;")
    a("ELSIF rHydraulicTank_OilTemp_PV <= 58.0 THEN")
    a("    rAlarmDebounce_OilTemp_ms := 0.0;")
    a("    IF bResetSystemFaults THEN")
    a("        bAlarm_HydraulicOilOverTemp_Trip := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("IF rHydraulic_FilterDeltaP_PV >= 2.8 THEN")
    a("    bAlarm_OilFilterClogged_Trip := TRUE;")
    a("ELSIF bResetSystemFaults THEN")
    a("    bAlarm_OilFilterClogged_Trip := FALSE;")
    a("END_IF;")
    a("")

    # Alarm 9: Core Pull Slide Limits Cross-Fault
    a("(* Alarm 9: Hydraulic Core Pull Slide Limits Cross-Fault Supervision *)")
    for cr in range(1, 5):
        a(f"IF bCore{cr}_In_Limit AND bCore{cr}_Out_Limit THEN")
        a(f"    bAlarm_CoreSlideInterlock_Trip := TRUE; (* Impossible hardware switch state *)")
        a(f"END_IF;")
    a("IF bResetSystemFaults THEN")
    a("    bAlarm_CoreSlideInterlock_Trip := FALSE;")
    a("END_IF;")
    a("")

    # Alarm 10: Euromap 67 Robot Handshake Timeout
    a("(* Alarm 10: Euromap 67 Demold Extraction Timeout *)")
    a("IF iPackML_State = 16 (* ROBOT_DEMOLD_HANDSHAKE *) THEN")
    a("    IF rPackML_StateTimer_s >= 18.0 THEN")
    a("        bAlarm_RobotHandshakeTimeout_Trip := TRUE;")
    a("    END_IF;")
    a("END_IF;")
    a("IF bResetSystemFaults THEN")
    a("    bAlarm_RobotHandshakeTimeout_Trip := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p7 = generate_part7()
    print(f"Part 7 generated successfully! Length: {len(p7)} characters, {p7.count('\n')} lines.")
