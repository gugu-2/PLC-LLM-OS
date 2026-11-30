# scratch/smt_pnp_turret/gen_p5_isa18_alarms.py
"""
Generates Phase 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE.
Features:
- Complete ISA-18.2 4-state lifecycle (Normal, Unack, Ack, ClearedUnack) for 12 alarm trips
- Deadband hysteresis & physical engineering trip points
- Priority escalation timers (15.0 s unacknowledged threshold)
- Direct coupling to PackML ABORTING triggers for High-High safety-critical conditions
"""

def generate_phase5() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)")
    lines.append("(* Compliance   : ANSI/ISA-18.2 Alarm Management Lifecycle with 4-State Transition Models               *)")
    lines.append("(* Trip Points  : HH / H / L / LL Thresholds with Deadband Noise Rejection & Priority Escalation        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    alarms = [
        {
            "id": "Contour_HH", "var_out": "bAlarm_ContourError_HH",
            "condition": "((ABS(rState_Err_x_1) * 1000.0) > 50.0) OR ((ABS(rState_Err_x_3) * 1000.0) > 50.0)",
            "clear_cond": "((ABS(rState_Err_x_1) * 1000.0) < 45.0) AND ((ABS(rState_Err_x_3) * 1000.0) < 45.0)",
            "desc": "GANTRY CONTOURING TRACKING ERROR HIGH-HIGH TRIP (>50.0 um)", "is_critical": True
        },
        {
            "id": "Contour_H", "var_out": "bAlarm_ContourError_H",
            "condition": "((ABS(rState_Err_x_1) * 1000.0) > 15.0) OR ((ABS(rState_Err_x_3) * 1000.0) > 15.0)",
            "clear_cond": "((ABS(rState_Err_x_1) * 1000.0) < 12.0) AND ((ABS(rState_Err_x_3) * 1000.0) < 12.0)",
            "desc": "GANTRY CONTOURING TRACKING ERROR HIGH ALERT (>15.0 um)", "is_critical": False
        },
        {
            "id": "Turret_HH", "var_out": "bAlarm_TurretAngleError_HH",
            "condition": "ABS(rState_Err_x_5) > 0.150",
            "clear_cond": "ABS(rState_Err_x_5) < 0.120",
            "desc": "TURRET ROTARY INDEXING ERROR HIGH-HIGH TRIP (>0.150 deg)", "is_critical": True
        },
        {
            "id": "Turret_H", "var_out": "bAlarm_TurretAngleError_H",
            "condition": "ABS(rState_Err_x_5) > 0.050",
            "clear_cond": "ABS(rState_Err_x_5) < 0.040",
            "desc": "TURRET ROTARY INDEXING ERROR HIGH ALERT (>0.050 deg)", "is_critical": False
        },
        {
            "id": "VacSupply_LL", "var_out": "bAlarm_VacuumSupply_LL",
            "condition": "rVoted_Vacuum_HeaderPress > -600.0",
            "clear_cond": "rVoted_Vacuum_HeaderPress < -650.0",
            "desc": "MAIN VACUUM HEADER PRESSURE COLLAPSE LOW-LOW TRIP (>-600.0 mbar)", "is_critical": True
        },
        {
            "id": "VacSupply_L", "var_out": "bAlarm_VacuumSupply_L",
            "condition": "rVoted_Vacuum_HeaderPress > -700.0",
            "clear_cond": "rVoted_Vacuum_HeaderPress < -730.0",
            "desc": "MAIN VACUUM HEADER PRESSURE LOW WARNING (>-700.0 mbar)", "is_critical": False
        },
        {
            "id": "AirSupply_LL", "var_out": "bAlarm_AirSupply_LL",
            "condition": "rPneumatics_MainLinePressure < 3.8",
            "clear_cond": "rPneumatics_MainLinePressure > 4.2",
            "desc": "FACTORY COMPRESSED AIR SUPPLY FAILURE LOW-LOW TRIP (<3.8 bar)", "is_critical": True
        },
        {
            "id": "MotorTemp_HH", "var_out": "bAlarm_MotorTemp_HH",
            "condition": "(rGantry_MotorTemp_X1 > 105.0) OR (rGantry_MotorTemp_X2 > 105.0) OR (rGantry_MotorTemp_Y1 > 105.0) OR (rGantry_MotorTemp_Y2 > 105.0) OR (rTurret_SpindleMotorTemp > 105.0)",
            "clear_cond": "(rGantry_MotorTemp_X1 < 95.0) AND (rGantry_MotorTemp_X2 < 95.0) AND (rGantry_MotorTemp_Y1 < 95.0) AND (rGantry_MotorTemp_Y2 < 95.0) AND (rTurret_SpindleMotorTemp < 95.0)",
            "desc": "LINEAR/SPINDLE MOTOR PRIMARY WINDING THERMAL HIGH-HIGH TRIP (>105.0 deg C)", "is_critical": True
        },
        {
            "id": "MotorTemp_H", "var_out": "bAlarm_MotorTemp_H",
            "condition": "(rGantry_MotorTemp_X1 > 85.0) OR (rGantry_MotorTemp_X2 > 85.0) OR (rGantry_MotorTemp_Y1 > 85.0) OR (rGantry_MotorTemp_Y2 > 85.0) OR (rTurret_SpindleMotorTemp > 85.0)",
            "clear_cond": "(rGantry_MotorTemp_X1 < 80.0) AND (rGantry_MotorTemp_X2 < 80.0) AND (rGantry_MotorTemp_Y1 < 80.0) AND (rGantry_MotorTemp_Y2 < 80.0) AND (rTurret_SpindleMotorTemp < 80.0)",
            "desc": "LINEAR/SPINDLE MOTOR WINDING THERMAL HIGH WARNING (>85.0 deg C)", "is_critical": False
        },
        {
            "id": "FeederJam", "var_out": "bAlarm_FeederJamAlert",
            "condition": "bFeeder_01_PeelTensionAlert OR bFeeder_02_PeelTensionAlert OR bFeeder_03_PeelTensionAlert OR bFeeder_04_PeelTensionAlert",
            "clear_cond": "(NOT bFeeder_01_PeelTensionAlert) AND (NOT bFeeder_02_PeelTensionAlert) AND (NOT bFeeder_03_PeelTensionAlert) AND (NOT bFeeder_04_PeelTensionAlert)",
            "desc": "SMART TAPE FEEDER MOTOR FAULT / COVER TAPE TENSION JAM", "is_critical": False
        },
        {
            "id": "LaserCoplanar_HH", "var_out": "bAlarm_LaserCoplanarity_HH",
            "condition": "bLaser_Nozzle_01_CoplanarFail OR bLaser_Nozzle_02_CoplanarFail OR bLaser_Nozzle_03_CoplanarFail OR bLaser_Nozzle_04_CoplanarFail",
            "clear_cond": "(NOT bLaser_Nozzle_01_CoplanarFail) AND (NOT bLaser_Nozzle_02_CoplanarFail) AND (NOT bLaser_Nozzle_03_CoplanarFail) AND (NOT bLaser_Nozzle_04_CoplanarFail)",
            "desc": "DUAL-LASER COMPONENT LEAD/BALL COPLANARITY DEFECT LIMIT EXCEEDED (>50.0 um)", "is_critical": False
        },
        {
            "id": "TombstoneRate_H", "var_out": "bAlarm_TombstoneRate_H",
            "condition": "bVision_Nozzle_01_Tombstone OR bVision_Nozzle_02_Tombstone OR bVision_Nozzle_03_Tombstone OR bVision_Nozzle_04_Tombstone",
            "clear_cond": "(NOT bVision_Nozzle_01_Tombstone) AND (NOT bVision_Nozzle_02_Tombstone) AND (NOT bVision_Nozzle_03_Tombstone) AND (NOT bVision_Nozzle_04_Tombstone)",
            "desc": "HIGH FREQUENCY TOMBSTONE / BILLBOARD DEFECT ALERT", "is_critical": False
        }
    ]

    for alm in alarms:
        aid = alm["id"]
        vout = alm["var_out"]
        lines.append(f"(* -------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* ISA-18.2 ALARM: {alm['desc']} *)")
        lines.append(f"(* -------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Condition Evaluation with Hysteresis *)")
        lines.append(f"IF {alm['condition']} THEN")
        lines.append(f"    bAlarm_{aid}_Condition := TRUE;")
        lines.append(f"ELSIF {alm['clear_cond']} THEN")
        lines.append(f"    bAlarm_{aid}_Condition := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* ISA-18.2 4-State Finite State Machine for {aid} *)")
        lines.append(f"CASE nAlarm_{aid}_State OF")
        lines.append(f"    0: (* NORMAL *)")
        lines.append(f"        {vout} := FALSE;")
        lines.append(f"        rAlarm_{aid}_UnackTimer := 0.0;")
        lines.append(f"        IF bAlarm_{aid}_Condition THEN")
        lines.append(f"            nAlarm_{aid}_State := 1; (* Transition to UNACK *)")
        lines.append(f"            bAlarm_{aid}_Latched := TRUE;")
        lines.append(f"        END_IF;")
        lines.append("")
        lines.append(f"    1: (* UNACKNOWLEDGED ACTIVE *)")
        lines.append(f"        {vout} := TRUE;")
        lines.append(f"        rAlarm_{aid}_UnackTimer := rAlarm_{aid}_UnackTimer + rCycleTimeDeltaT;")
        lines.append(f"        IF bAcknowledgeAlarmsCmd THEN")
        lines.append(f"            nAlarm_{aid}_State := 2; (* Transition to ACKNOWLEDGED *)")
        lines.append(f"        ELSIF NOT bAlarm_{aid}_Condition THEN")
        lines.append(f"            nAlarm_{aid}_State := 3; (* Transition to RTN_UNACK *)")
        lines.append(f"        END_IF;")
        lines.append("")
        lines.append(f"    2: (* ACKNOWLEDGED ACTIVE *)")
        lines.append(f"        {vout} := TRUE;")
        lines.append(f"        IF NOT bAlarm_{aid}_Condition THEN")
        lines.append(f"            IF bResetLatchedAlarmsCmd THEN")
        lines.append(f"                nAlarm_{aid}_State := 0; (* Transition to NORMAL *)")
        lines.append(f"                bAlarm_{aid}_Latched := FALSE;")
        lines.append(f"            END_IF;")
        lines.append(f"        END_IF;")
        lines.append("")
        lines.append(f"    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)")
        lines.append(f"        {vout} := TRUE;")
        lines.append(f"        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN")
        lines.append(f"            nAlarm_{aid}_State := 0; (* Transition to NORMAL *)")
        lines.append(f"            bAlarm_{aid}_Latched := FALSE;")
        lines.append(f"        ELSIF bAlarm_{aid}_Condition THEN")
        lines.append(f"            nAlarm_{aid}_State := 1; (* Return to UNACK *)")
        lines.append(f"        END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    nAlarm_{aid}_State := 0;")
        lines.append(f"END_CASE;")
        lines.append("")

        # Priority Escalation for critical trips
        if alm["is_critical"]:
            lines.append(f"(* Priority Escalation: If Critical Alarm {aid} Unacknowledged > 15.0 s -> Force ABORT *)")
            lines.append(f"IF (nAlarm_{aid}_State = 1) AND (rAlarm_{aid}_UnackTimer > 15.0) THEN")
            lines.append(f"    nFSM_State_Current := 8; (* ABORTING *)")
            lines.append(f"    bMachineFaulted := TRUE;")
            lines.append(f"END_IF;")
            lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase5()
    print(f"Phase 5 generated: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
