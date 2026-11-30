#!/usr/bin/env python3
"""
gen_part5_alarms.py
Generates Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix (32 Channels)
with Deadband Hysteresis, Debounce Filters, Shelving Timers, and Priority Escalation.
"""

def generate_part5() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE       === *)")
    a("(* ================================================================================================== *)")
    a("")

    alarms = [
        (1, "Injection Hydraulic Pressure Overpressure HH Trip", "rVoted_Triad1 > 2200.0", "rVoted_Triad1 < (2200.0 - rAlarmHysteresis_bar)", 0.010, 4),
        (2, "Injection Hydraulic Pressure High H Warning", "rVoted_Triad1 > 2000.0", "rVoted_Triad1 < (2000.0 - rAlarmHysteresis_bar)", 0.025, 2),
        (3, "Master Cavity Overpressure HH Flash Hazard Trip", "rVoted_Triad3 > 650.0", "rVoted_Triad3 < (650.0 - rAlarmHysteresis_bar)", 0.005, 4),
        (4, "Master Cavity Underpressure LL Short Shot Warning", "(iInjectionSubState = 6) AND (rActualVPSwitchCavPress_bar < 350.0)", "(rActualVPSwitchCavPress_bar >= 350.0)", 0.020, 2),
        (5, "V/P Switchover Velocity Fill Time Exceeded Fault", "(iInjectionSubState = 4) AND (rSubStateTimer_s > rSpMaxFillTime_s)", "iInjectionSubState <> 4", 0.010, 3),
        (6, "Holding Cushion Position Below Lower Limit LL Fault", "(iInjectionSubState >= 7) AND (rActualFinalCushion_mm < 3.0)", "(rActualFinalCushion_mm >= 3.0)", 0.020, 3),
        (7, "Holding Cushion Position Above Upper Limit HH Fault", "(iInjectionSubState >= 7) AND (rActualFinalCushion_mm > 18.0)", "(rActualFinalCushion_mm <= 18.0)", 0.020, 2),
        (8, "Tie-Bar Tensile Load Imbalance High H Warning", "rTieBar_MaxDeviation_kN > 300.0", "rTieBar_MaxDeviation_kN < (300.0 - rAlarmHysteresis_kN)", 0.050, 2),
        (9, "Tie-Bar Load Imbalance HH Platen Tilt Trip", "rTieBar_MaxDeviation_kN > 450.0", "rTieBar_MaxDeviation_kN < (450.0 - rAlarmHysteresis_kN)", 0.020, 4),
        (10, "Clamp Tonnage Under-Lock LL Flash Risk Trip", "(iInjectionSubState >= 4) AND (iInjectionSubState <= 6) AND (rVoted_Triad4 < 4500.0)", "rVoted_Triad4 >= 4650.0", 0.015, 4),
        (11, "Mold Protect Low Pressure Obstruction Obstacle Fault", "bMoldProtectZoneActive AND ((rTieBar_AvgTonnage_kN > rSpMoldProtectForce_kN) OR (rMoldProtectTimer_s > rSpMoldProtectTimeout_s))", "NOT bMoldProtectZoneActive", 0.010, 4),
        (12, "Hot Runner Zone 1..32 Over-Temperature HH Trip", "rHR_ActiveTemp_01_degC > 275.0", "rHR_ActiveTemp_01_degC < (275.0 - rAlarmHysteresis_degC)", 0.100, 3),
        (13, "Hot Runner Zone 1..32 Under-Temperature LL Warning", "rHR_ActiveTemp_01_degC < 210.0", "rHR_ActiveTemp_01_degC > (210.0 + rAlarmHysteresis_degC)", 0.500, 2),
        (14, "Hot Runner Thermocouple Hardware Break Wire-Cut Fault", "bHR_TC_Break_01 OR bHR_TC_Break_02 OR bHR_TC_Break_03 OR bHR_TC_Break_04", "NOT (bHR_TC_Break_01 OR bHR_TC_Break_02 OR bHR_TC_Break_03 OR bHR_TC_Break_04)", 0.050, 3),
        (15, "Hot Runner Heater Open Circuit / SSR Short Fault", "(rCmdHR_PWM_Duty_01_pct > 25.0) AND (rHR_Current_01_A < 0.4)", "rHR_Current_01_A >= 0.5", 0.200, 3),
        (16, "Barrel Zone 1..5 Over-Temperature HH Trip", "rBarrel_ActiveTemp_Z1_degC > 270.0", "rBarrel_ActiveTemp_Z1_degC < (270.0 - rAlarmHysteresis_degC)", 0.100, 4),
        (17, "Barrel Zone 1..5 Under-Temperature LL Inhibit", "rBarrel_ActiveTemp_Z1_degC < 195.0", "rBarrel_ActiveTemp_Z1_degC > (195.0 + rAlarmHysteresis_degC)", 0.500, 2),
        (18, "Screw Recovery Backpressure High H Deviation", "(iInjectionSubState = 9) AND (ABS(rPlasticizeBackpress_bar - rSpBackpressure_bar) > 35.0)", "ABS(rPlasticizeBackpress_bar - rSpBackpressure_bar) < 20.0", 0.150, 2),
        (19, "Screw Recovery Metering Duration Exceeded Timeout", "(iInjectionSubState = 9) AND (rSubStateTimer_s > 6.0)", "iInjectionSubState <> 9", 0.050, 3),
        (20, "Screw Recovery Motor Drive Torque Warning H", "(iInjectionSubState = 9) AND (rScrewRecoveryTorque_Nm > 480.0)", "rScrewRecoveryTorque_Nm < 420.0", 0.100, 2),
        (21, "Screw Recovery Motor Drive Over-Torque HH Trip", "(iInjectionSubState = 9) AND (rScrewRecoveryTorque_Nm > 620.0)", "rScrewRecoveryTorque_Nm < 500.0", 0.030, 4),
        (22, "Ejector Plate Forward Stroke Timeout / Force High", "(iInjectionSubState = 13) AND (rEjectorForce_kN > 48.0)", "rEjectorForce_kN < 30.0", 0.050, 3),
        (23, "Part Drop Free-Fall Optical Sensor Detection Failure", "(iInjectionSubState = 14) AND NOT (bPartDropPhotocellDetect OR bPartDropLaserGridDetect OR bRobotTakeoutPermissive)", "bPartDropPhotocellDetect OR bPartDropLaserGridDetect", 0.100, 3),
        (24, "Robot Take-Out Handshake Desynchronization Timeout", "(iInjectionSubState = 14) AND (rSubStateTimer_s > 3.5) AND NOT bRobotArmClear", "bRobotArmClear", 0.050, 3),
        (25, "Hydraulic Oil Temperature High H Warning", "rHydOilTemp_degC > 55.0", "rHydOilTemp_degC < (55.0 - rAlarmHysteresis_degC)", 0.500, 2),
        (26, "Hydraulic Oil Temperature HH Overheat Trip", "rHydOilTemp_degC > 65.0", "rHydOilTemp_degC < (65.0 - rAlarmHysteresis_degC)", 0.100, 4),
        (27, "Hydraulic Pressure Filter Clogged Differential Warning", "bHydFilterClogged", "NOT bHydFilterClogged", 1.000, 1),
        (28, "Hydraulic Reservoir Oil Level Low LL Trip", "rHydOilLevel_pct < 20.0", "rHydOilLevel_pct > 25.0", 0.200, 4),
        (29, "Pneumatic Valve Gate Air Pressure Low LL Trip", "rPneumaticSupplyPress_bar < 5.5", "rPneumaticSupplyPress_bar > 6.2", 0.100, 4),
        (30, "2oo3 TMR Triad Sensor Discrepancy Persistence Warning", "(rDiscrepTimer_Triad1_AB_s > 0.020) OR (rDiscrepTimer_Triad2_AB_s > 0.020) OR (rDiscrepTimer_Triad3_AB_s > 0.020)", "(rDiscrepTimer_Triad1_AB_s <= 0.005) AND (rDiscrepTimer_Triad2_AB_s <= 0.005) AND (rDiscrepTimer_Triad3_AB_s <= 0.005)", 0.025, 2),
        (31, "2oo3 TMR Triad Total Hardware Failure Trip", "bTriad1_Fault_AllChannels OR bTriad2_Fault_AllChannels OR bTriad3_Fault_AllChannels OR bTriad4_Fault_AllChannels", "NOT (bTriad1_Fault_AllChannels OR bTriad2_Fault_AllChannels OR bTriad3_Fault_AllChannels OR bTriad4_Fault_AllChannels)", 0.005, 4),
        (32, "ISO 13849 Category 4 Safety Interlock Guard Violation Trip", "NOT bSafetyCircuitHealthy", "bSafetyCircuitHealthy", 0.001, 4),
    ]

    for alm_id, alm_desc, set_cond, clr_cond, deb_time, priority in alarms:
        a(f"(* --- Alarm {alm_id:02d}: {alm_desc} (Priority {priority}) --- *)")
        a(f"iAlarmPriority_{alm_id:02d} := {priority};")
        a(f"IF {set_cond} THEN")
        a(f"    rAlarmDebounceTimer_{alm_id:02d}_s := rAlarmDebounceTimer_{alm_id:02d}_s + rCycleTime_s;")
        a(f"    IF (rAlarmDebounceTimer_{alm_id:02d}_s >= {deb_time:.3f}) AND NOT bAlarmShelved_{alm_id:02d} THEN")
        a(f"        bAlarmActive_{alm_id:02d} := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rAlarmDebounceTimer_{alm_id:02d}_s := MAX(0.0, rAlarmDebounceTimer_{alm_id:02d}_s - (rCycleTime_s * 2.0));")
        a(f"    IF {clr_cond} AND bAlarmAck_{alm_id:02d} THEN")
        a(f"        bAlarmActive_{alm_id:02d} := FALSE;")
        a(f"        bAlarmAck_{alm_id:02d} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Global Acknowledge Handling *)")
        a(f"IF bAlarmAckGlobal AND bAlarmActive_{alm_id:02d} THEN")
        a(f"    bAlarmAck_{alm_id:02d} := TRUE;")
        a(f"END_IF;")
        a("")
        a(f"(* Maintenance Shelving Logic *)")
        a(f"IF bAlarmShelveCmd AND bAlarmActive_{alm_id:02d} AND NOT bAlarmShelved_{alm_id:02d} THEN")
        a(f"    bAlarmShelved_{alm_id:02d} := TRUE;")
        a(f"    rAlarmShelveTimer_{alm_id:02d}_s := 300.0; (* 5-minute shelving window *)")
        a(f"END_IF;")
        a(f"IF bAlarmShelved_{alm_id:02d} THEN")
        a(f"    rAlarmShelveTimer_{alm_id:02d}_s := rAlarmShelveTimer_{alm_id:02d}_s - rCycleTime_s;")
        a(f"    IF rAlarmShelveTimer_{alm_id:02d}_s <= 0.0 THEN")
        a(f"        bAlarmShelved_{alm_id:02d} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    a("(* Priority Escalation: Emergency Priority 4 Alarms Force Immediate PackML Abort *)")
    emergency_alarms = [f"bAlarmActive_{alm_id:02d}" for alm_id, _, _, _, _, p in alarms if p == 4]
    a("IF " + " OR ".join(emergency_alarms) + " THEN")
    a("    bCellFaulted := TRUE;")
    a("    IF (iPackML_State <> 9) AND (iPackML_State <> 8) THEN")
    a("        iPackML_State := 8; (* Abort *)")
    a("    END_IF;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part5()
    print(f"Part 5 generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
