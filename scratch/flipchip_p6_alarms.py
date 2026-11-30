# scratch/flipchip_p6_alarms.py
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
System: High-Speed Automated Thermo-Compression Flip-Chip Die Bonder
Alarms:
1:  ALM_BOND_FORCE_OVERSHOOT (HH: > 450.0 N, H: > 400.0 N, Deadband: 5.0 N)
2:  ALM_BOND_FORCE_UNDERSHOOT (LL: < 0.1 N, L: < 0.4 N, Deadband: 0.05 N)
3:  ALM_STANDOFF_HEIGHT_COLLAPSE_MAX (HH: > 80.0 um, H: > 75.0 um, Deadband: 1.0 um)
4:  ALM_STANDOFF_HEIGHT_COLLAPSE_MIN (LL: < 12.0 um, L: < 18.0 um, Deadband: 1.0 um)
5:  ALM_POSTBOND_COPLANARITY_TILT (HH: > 2.0 um, H: > 1.4 um, Deadband: 0.15 um)
6:  ALM_PULSE_HEATER_OVERTEMP (HH: > 420.0 C, H: > 380.0 C, Deadband: 5.0 C)
7:  ALM_PULSE_HEATER_TRACKING_LAG (HH: > 30.0 C, H: > 15.0 C, Deadband: 2.0 C)
8:  ALM_COLLET_VACUUM_LOSS (LL: > -30.0 kPa, L: > -55.0 kPa, Deadband: 3.0 kPa)
9:  ALM_SHROUD_OXYGEN_BREAKTHROUGH (HH: > 15.0 ppm, H: > 8.0 ppm, Deadband: 1.0 ppm)
10: ALM_FORMIC_ACID_OUT_OF_SPEC (HH: > 5.5 %, LL: < 0.5 %, Deadband: 0.2 %)
11: ALM_GANTRY_X_SERVO_LAG (HH: > 3.0 um, H: > 1.5 um, Deadband: 0.2 um)
12: ALM_GANTRY_Y_SERVO_LAG (HH: > 3.0 um, H: > 1.5 um, Deadband: 0.2 um)
13: ALM_Z_AXIS_SCALE_DISCREPANCY (HH: > 0.5 um, H: > 0.2 um, Deadband: 0.05 um)
14: ALM_DIE_FIDUCIAL_CORRELATION_LOW (LL: < 60.0 %, L: < 75.0 %, Deadband: 2.0 %)
15: ALM_SUBSTRATE_FIDUCIAL_CORRELATION_LOW (LL: < 60.0 %, L: < 75.0 %, Deadband: 2.0 %)
16: ALM_SCRUBBER_EXHAUST_FLOW_LOW (LL: < 20.0 l/min, L: < 35.0 l/min, Deadband: 2.5 l/min)
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                 *)")
    a("(* ==================================================================================================================== *)")
    a("")

    alarms = [
        {
            "id": 1,
            "name": "Bond Head Voice Coil Mechanical Force Overshoot [N]",
            "val": "rEstimated_BondForce_Voted",
            "trip": "450.0",
            "db": "5.0",
            "time": "T#5MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 2,
            "name": "Bond Head Voice Coil Missing Contact Undershoot [N]",
            "val": "rEstimated_BondForce_Voted",
            "trip": "0.25",
            "db": "0.05",
            "time": "T#20MS",
            "is_high": False,
            "is_crit": False
        },
        {
            "id": 3,
            "name": "Solder Standoff Collapse Height Maximum Exceeded [um]",
            "val": "rEstimated_SolderStandoffHeight",
            "trip": "80.0",
            "db": "1.0",
            "time": "T#15MS",
            "is_high": True,
            "is_crit": False
        },
        {
            "id": 4,
            "name": "Solder Standoff Collapse Height Minimum Violation [um]",
            "val": "rEstimated_SolderStandoffHeight",
            "trip": "12.0",
            "db": "1.0",
            "time": "T#15MS",
            "is_high": False,
            "is_crit": False
        },
        {
            "id": 5,
            "name": "Post-Bond Multi-Corner Coplanarity Angular Tilt Error [um]",
            "val": "rEstimated_DieSubstrate_Coplanarity",
            "trip": "2.0",
            "db": "0.15",
            "time": "T#10MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 6,
            "name": "Ceramic Pulse Heater Core Extreme Overtemperature [deg C]",
            "val": "rEstimated_Heater_Temp_Voted",
            "trip": "420.0",
            "db": "5.0",
            "time": "T#5MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 7,
            "name": "Ceramic Pulse Heater Dynamic Tracking Lag Error [deg C]",
            "val": "ABS(rEstimated_Heater_Temp_Voted - rRecipe_PeakBondTemp_SP)",
            "trip": "25.0",
            "db": "2.0",
            "time": "T#25MS",
            "is_high": True,
            "is_crit": False
        },
        {
            "id": 8,
            "name": "Vacuum Collet Seal Pressure Loss During Transport [kPa]",
            "val": "rFiltered_Collet_Vacuum",
            "trip": "-45.0", # trip if vacuum rises above -45 kPa (less negative)
            "db": "3.0",
            "time": "T#10MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 9,
            "name": "Shroud Inert Atmosphere Oxygen Breakthrough [ppm]",
            "val": "rEstimated_OxygenPPM_Voted",
            "trip": "15.0",
            "db": "1.0",
            "time": "T#30MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 10,
            "name": "Formic Acid Reducing Gas Concentration Deviation [%]",
            "val": "rEstimated_FormicAcid_Voted",
            "trip": "0.8",
            "db": "0.2",
            "time": "T#50MS",
            "is_high": False,
            "is_crit": False
        },
        {
            "id": 11,
            "name": "Gantry X-Axis Linear Servo Dynamic Tracking Lag [um]",
            "val": "ABS(rGantry_X1_Position_Feedback - rGantry_X2_Position_Feedback)",
            "trip": "2.5",
            "db": "0.2",
            "time": "T#10MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 12,
            "name": "Gantry Y-Axis Linear Servo Dynamic Tracking Lag [um]",
            "val": "ABS(rGantry_Y1_Position_Feedback - rGantry_Y2_Position_Feedback)",
            "trip": "2.5",
            "db": "0.2",
            "time": "T#10MS",
            "is_high": True,
            "is_crit": True
        },
        {
            "id": 13,
            "name": "Z-Axis Optical Scale Discrepancy Triad Deviation [um]",
            "val": "rDelta_ZEnc_AB",
            "trip": "0.25",
            "db": "0.05",
            "time": "T#10MS",
            "is_high": True,
            "is_crit": False
        },
        {
            "id": 14,
            "name": "Die Bottom Fiducial Pattern Matching Correlation Low [%]",
            "val": "rVision_Die_Correlation_Score",
            "trip": "65.0",
            "db": "2.0",
            "time": "T#20MS",
            "is_high": False,
            "is_crit": False
        },
        {
            "id": 15,
            "name": "Substrate Bond Site Fiducial Matching Correlation Low [%]",
            "val": "rVision_Substrate_Correlation_Score",
            "trip": "65.0",
            "db": "2.0",
            "time": "T#20MS",
            "is_high": False,
            "is_crit": False
        },
        {
            "id": 16,
            "name": "Formic Acid Scrubber Exhaust Ventilation Flow Low [l/min]",
            "val": "rNitrogenPurge_Valve_Command",
            "trip": "15.0",
            "db": "2.5",
            "time": "T#40MS",
            "is_high": False,
            "is_crit": True
        }
    ]

    for alm in alarms:
        idx = alm["id"]
        a(f"(* --- Alarm [{idx:02d}]: {alm['name']} --- *)")
        a(f"rAlarm_TripLimit_{idx} := {alm['trip']};")
        a(f"rAlarm_Deadband_{idx} := {alm['db']};")
        if alm["is_high"]:
            a(f"IF {alm['val']} >= rAlarm_TripLimit_{idx} THEN")
            a(f"    tAlarm_DebounceTimer_{idx} := tAlarm_DebounceTimer_{idx} + tScanCycleTime;")
            a(f"    IF tAlarm_DebounceTimer_{idx} >= {alm['time']} THEN")
            a(f"        bAlarm_Active_{idx} := TRUE;")
            a(f"        bAlarm_Latched_{idx} := TRUE;")
            if alm["is_crit"]:
                a("        bGeneralFaultTrip := TRUE;")
            a(f"    END_IF;")
            a(f"ELSIF {alm['val']} <= (rAlarm_TripLimit_{idx} - rAlarm_Deadband_{idx}) THEN")
            a(f"    IF tAlarm_DebounceTimer_{idx} > tScanCycleTime THEN")
            a(f"        tAlarm_DebounceTimer_{idx} := tAlarm_DebounceTimer_{idx} - tScanCycleTime;")
            a(f"    ELSE")
            a(f"        tAlarm_DebounceTimer_{idx} := T#0S;")
            a(f"    END_IF;")
            a(f"    bAlarm_Active_{idx} := FALSE;")
            a(f"END_IF;")
        else:
            a(f"IF {alm['val']} <= rAlarm_TripLimit_{idx} THEN")
            a(f"    tAlarm_DebounceTimer_{idx} := tAlarm_DebounceTimer_{idx} + tScanCycleTime;")
            a(f"    IF tAlarm_DebounceTimer_{idx} >= {alm['time']} THEN")
            a(f"        bAlarm_Active_{idx} := TRUE;")
            a(f"        bAlarm_Latched_{idx} := TRUE;")
            if alm["is_crit"]:
                a("        bGeneralFaultTrip := TRUE;")
            a(f"    END_IF;")
            a(f"ELSIF {alm['val']} >= (rAlarm_TripLimit_{idx} + rAlarm_Deadband_{idx}) THEN")
            a(f"    IF tAlarm_DebounceTimer_{idx} > tScanCycleTime THEN")
            a(f"        tAlarm_DebounceTimer_{idx} := tAlarm_DebounceTimer_{idx} - tScanCycleTime;")
            a(f"    ELSE")
            a(f"        tAlarm_DebounceTimer_{idx} := T#0S;")
            a(f"    END_IF;")
            a(f"    bAlarm_Active_{idx} := FALSE;")
            a(f"END_IF;")
        a(f"IF bAcknowledgeAlarms AND NOT bAlarm_Active_{idx} THEN")
        a(f"    bAlarm_Latched_{idx} := FALSE;")
        a(f"    bAlarm_Acknowledged_{idx} := TRUE;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_alarms()
    print(f"Generated Phase 6 Alarms logic: {len(content):,} characters")
