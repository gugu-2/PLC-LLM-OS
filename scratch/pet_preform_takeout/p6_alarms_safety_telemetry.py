#!/usr/bin/env python3
"""
p6_alarms_safety_telemetry.py - Module 6 for FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout
Generates:
- Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management across all 64 Alarms:
  * HH, H, L, LL threshold checking with deadband hysteresis
  * Debounce On-Delay and Off-Delay filtering
  * Latching & manual reset acknowledgement
  * Shelving duration timers & unacknowledged priority escalation
  * First-Out root cause identification
- Phase 6: ISO 13849-1 Category 4 / PL e Functional Safety Instrumented System (SIS / SIF):
  * Dual-channel safety gate cross-monitoring with discrepancy timer
  * Hydraulic/servo safety dump valve feedback spool monitoring
  * Dynamic platen demold window anti-collision envelope interlock
  * Robot takeout entry permission strobe
- Phase 7: Rolling 50-Shot Statistical Process Control (SPC Cp / Cpk) Engine & 32-Bit Telemetry:
  * Ring buffer updates on completed production cycles
  * Arithmetic sample mean and variance computation
  * Newton-Raphson standard deviation & Cpk calculation for Cavity Pressure, Cushion, Cycle Time
  * 32-bit bit-packed industrial fieldbus telemetry status & alarm registers
- Final closing line: END_FUNCTION_BLOCK
"""

def generate_p6_alarms_safety_telemetry() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE     *)")
    lines.append("(*          64 DEDICATED PROCESS ALARM BLOCKS: HH TRIPS, HIGH WARNINGS, LOW WARNINGS, LL TRIPS        *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    lines.append("(* Reset Request Processing *)")
    lines.append("IF bReset_Faults THEN")
    lines.append("    FOR i := 1 TO 64 DO")
    lines.append("        IF Alm_Acked[i] AND (NOT Alm_Active[i]) THEN")
    lines.append("            Alm_Latched[i] := FALSE;")
    lines.append("            Alm_Escalated[i] := FALSE;")
    lines.append("            Alm_UnackTmr_s[i] := 0.0;")
    lines.append("        ELSE")
    lines.append("            Alm_Acked[i] := TRUE;")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("    IF iFirstOut_AlarmID > 0 THEN")
    lines.append("        IF NOT Alm_Active[iFirstOut_AlarmID] THEN")
    lines.append("            iFirstOut_AlarmID := 0;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Process mapping table for 64 alarms
    # 1..16: High-High (HH)
    # 17..32: High (H)
    # 33..48: Low (L)
    # 49..64: Low-Low (LL)
    alarms = [
        # (ID, Type, Signal, OnDelay, OffDelay, Desc)
        (1,  "HIGH", "rCavPress_Voted_bar",           0.020, 0.100, "HH Cavity Melt Overpressure Trip [bar]"),
        (2,  "HIGH", "rInjPress_Voted_bar",           0.020, 0.100, "HH Injection Line Hydraulic Overpressure Trip [bar]"),
        (3,  "HIGH", "rClamp_Tonnage_kN",             0.050, 0.200, "HH Clamping Tie-Bar Tonnage Overload Trip [kN]"),
        (4,  "HIGH", "rMelt_Temp_BarrelZone1_degC",   0.500, 1.000, "HH Extruder Barrel Zone 1 Overheat Trip [deg C]"),
        (5,  "HIGH", "rMelt_Temp_BarrelZone2_degC",   0.500, 1.000, "HH Extruder Barrel Zone 2 Overheat Trip [deg C]"),
        (6,  "HIGH", "rMelt_Temp_BarrelZone3_degC",   0.500, 1.000, "HH Extruder Barrel Zone 3 Overheat Trip [deg C]"),
        (7,  "HIGH", "rMelt_Temp_Nozzle_degC",        0.500, 1.000, "HH Machine Barrel Discharge Nozzle Tip Overheat [deg C]"),
        (8,  "HIGH", "rMelt_Temp_Manifold_degC",      0.500, 1.000, "HH 128-Cavity Central Manifold Overheat [deg C]"),
        (9,  "HIGH", "rRobotY_Voted_mm",              0.010, 0.050, "HH Take-Out Robot Vertical Axis Over-Travel [mm]"),
        (10, "LOW",  "rCoolWater_FlowRate_Lpm",       0.500, 1.000, "HH Mold Core Water Low Flow Rate Critical [L/min]"),
        (11, "HIGH", "rCoolWater_SupplyTemp_degC",    0.500, 1.000, "HH Chilled Water Supply Over-Temperature [deg C]"),
        (12, "HIGH", "rWaterPress_Voted_bar",         0.100, 0.500, "HH Chilled Water Header Supply Overpressure [bar]"),
        (13, "HIGH", "rScrew_Position_mm",            0.050, 0.200, "HH End-of-Hold Injection Screw Cushion High [mm]"),
        (14, "HIGH", "aVec_X[6]",                     0.500, 1.000, "HH Preform Demold Skin Surface Hot Hazard [deg C]"),
        (15, "BOOL", "NOT bSafety_EStop_Ok",          0.002, 0.000, "HH ISO 13849-1 Emergency Stop Trip Asserted"),
        (16, "BOOL", "NOT bSafety_Gate_Closed_ChA",   0.002, 0.000, "HH Safety Gate Opened During Tonnage Lockup Trip"),

        (17, "HIGH", "rCavPress_Voted_bar",           0.050, 0.200, "H Cavity Melt Pressure High Warning [bar]"),
        (18, "HIGH", "rInjPress_Voted_bar",           0.050, 0.200, "H Injection Line Pressure High Warning [bar]"),
        (19, "HIGH", "rClamp_Tonnage_kN",             0.100, 0.500, "H Clamping Tonnage High Warning [kN]"),
        (20, "HIGH", "rMelt_Temp_BarrelZone1_degC",   1.000, 2.000, "H Barrel Zone 1 Temperature High Warning [deg C]"),
        (21, "HIGH", "rMelt_Temp_BarrelZone2_degC",   1.000, 2.000, "H Barrel Zone 2 Temperature High Warning [deg C]"),
        (22, "HIGH", "rMelt_Temp_BarrelZone3_degC",   1.000, 2.000, "H Barrel Zone 3 Temperature High Warning [deg C]"),
        (23, "HIGH", "rMelt_Temp_Nozzle_degC",        1.000, 2.000, "H Machine Nozzle Tip Temperature High Warning [deg C]"),
        (24, "HIGH", "rMelt_Temp_Manifold_degC",      1.000, 2.000, "H Central Manifold Temperature High Warning [deg C]"),
        (25, "HIGH", "rRobotY_Voted_mm",              0.020, 0.100, "H Take-Out Robot Y Entry Approach Warning [mm]"),
        (26, "HIGH", "rCoolWater_SupplyTemp_degC",    1.000, 2.000, "H Chilled Water Supply Temperature High Warning [deg C]"),
        (27, "HIGH", "rWaterPress_Voted_bar",         0.200, 0.500, "H Chilled Water Header Pressure High Warning [bar]"),
        (28, "HIGH", "rScrew_Position_mm",            0.100, 0.300, "H Injection Screw Cushion High Warning [mm]"),
        (29, "HIGH", "rCycleTimer_s",                 0.500, 1.000, "H Mold Total Cycle Time Prolonged Warning [s]"),
        (30, "HIGH", "rBackPressure_bar",             0.100, 0.300, "H Plasticizing Backpressure High Warning [bar]"),
        (31, "HIGH", "rScrew_RPM",                    0.100, 0.300, "H Screw Plasticizing Recovery RPM High Warning [rpm]"),
        (32, "HIGH", "rEstimated_PreformWeight_g",    0.200, 0.500, "H Dynamic Estimated Preform Weight High Warning [g]"),

        (33, "LOW",  "rCavPress_Voted_bar",           0.050, 0.200, "L Cavity Melt Pressure Low Warning [bar]"),
        (34, "LOW",  "rInjPress_Voted_bar",           0.050, 0.200, "L Injection Line Pressure Low Warning [bar]"),
        (35, "LOW",  "rClamp_Tonnage_kN",             0.100, 0.500, "L Clamping Tonnage Low Warning [kN]"),
        (36, "LOW",  "rMelt_Temp_BarrelZone1_degC",   1.000, 2.000, "L Barrel Zone 1 Temperature Low Warning [deg C]"),
        (37, "LOW",  "rMelt_Temp_BarrelZone2_degC",   1.000, 2.000, "L Barrel Zone 2 Temperature Low Warning [deg C]"),
        (38, "LOW",  "rMelt_Temp_BarrelZone3_degC",   1.000, 2.000, "L Barrel Zone 3 Temperature Low Warning [deg C]"),
        (39, "LOW",  "rMelt_Temp_Nozzle_degC",        1.000, 2.000, "L Machine Nozzle Tip Temperature Low Warning [deg C]"),
        (40, "LOW",  "rMelt_Temp_Manifold_degC",      1.000, 2.000, "L Central Manifold Temperature Low Warning [deg C]"),
        (41, "LOW",  "rCoolWater_SupplyTemp_degC",    1.000, 2.000, "L Chilled Water Supply Temperature Low Warning [deg C]"),
        (42, "LOW",  "rWaterPress_Voted_bar",         0.200, 0.500, "L Chilled Water Header Pressure Low Warning [bar]"),
        (43, "LOW",  "rScrew_Position_mm",            0.100, 0.300, "L Injection Screw Cushion Low Warning [mm]"),
        (44, "LOW",  "rCycleTimer_s",                 0.500, 1.000, "L Mold Total Cycle Time Abnormally Fast Warning [s]"),
        (45, "LOW",  "rBackPressure_bar",             0.100, 0.300, "L Plasticizing Backpressure Low Warning [bar]"),
        (46, "LOW",  "rScrew_RPM",                    0.100, 0.300, "L Screw Recovery Rotational RPM Low Warning [rpm]"),
        (47, "LOW",  "rRobot_Vacuum_Level_bar",       0.100, 0.200, "L Take-Out Plate Vacuum Holding Level Warning [bar]"),
        (48, "LOW",  "rEstimated_PreformWeight_g",    0.200, 0.500, "L Dynamic Estimated Preform Weight Low Warning [g]"),

        (49, "LOW",  "rCavPress_Voted_bar",           0.020, 0.100, "LL Cavity Melt Under-Pressure Short Shot Trip [bar]"),
        (50, "LOW",  "rInjPress_Voted_bar",           0.020, 0.100, "LL Injection Hydraulic Line Under-Pressure Trip [bar]"),
        (51, "LOW",  "rClamp_Tonnage_kN",             0.050, 0.200, "LL Clamping Tonnage Loss of Lockup Trip [kN]"),
        (52, "LOW",  "rMelt_Temp_BarrelZone1_degC",   0.500, 1.000, "LL Extruder Barrel Zone 1 Under-Temp Cold Screw Lock [deg C]"),
        (53, "LOW",  "rMelt_Temp_BarrelZone2_degC",   0.500, 1.000, "LL Extruder Barrel Zone 2 Under-Temp Cold Screw Lock [deg C]"),
        (54, "LOW",  "rMelt_Temp_BarrelZone3_degC",   0.500, 1.000, "LL Extruder Barrel Zone 3 Under-Temp Cold Screw Lock [deg C]"),
        (55, "LOW",  "rMelt_Temp_Nozzle_degC",        0.500, 1.000, "LL Machine Nozzle Tip Gate Freeze Hazard Trip [deg C]"),
        (56, "LOW",  "rMelt_Temp_Manifold_degC",      0.500, 1.000, "LL Central Manifold Thermal Deficit Trip [deg C]"),
        (57, "LOW",  "rCoolWater_FlowRate_Lpm",       0.200, 0.500, "LL Mold Chilled Water Complete Loss of Flow [L/min]"),
        (58, "LOW",  "rCoolWater_SupplyTemp_degC",    0.500, 1.000, "LL Chilled Water Supply Freezing Hazard [deg C]"),
        (59, "LOW",  "rWaterPress_Voted_bar",         0.100, 0.500, "LL Chilled Water Header Complete Depressurization [bar]"),
        (60, "LOW",  "rScrew_Position_mm",            0.020, 0.100, "LL Injection Screw Cushion Zero Bottom-Out Hazard [mm]"),
        (61, "LOW",  "rRobot_Vacuum_Level_bar",       0.050, 0.100, "LL Take-Out Robot Vacuum Drop Part Loss In Mold [bar]"),
        (62, "LOW",  "rCoolJet_AirPress_bar",         0.100, 0.300, "LL Post-Mold Cool-Jet Internal Blowpin Depressurization [bar]"),
        (63, "BOOL", "bSafety_Robot_Interference_Fault", 0.010, 0.000, "LL Moving Platen Safety Window Demold Discordance Trip"),
        (64, "BOOL", "bSafety_DumpValve_Fault",       0.010, 0.000, "LL Hydraulic / Servo Dump Valve Safe Position Disagree Trip"),
    ]

    for item in alarms:
        aid, atype, sig, on_d, off_d, desc = item
        lines.append(f"(* --- Alarm {aid:02d}: {desc} --- *)")
        if atype == "HIGH":
            lines.append(f"IF ({sig} >= Alm_TripPoint[{aid}]) THEN")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := Alm_OnDelayTmr_s[{aid}] + dt_s;")
            lines.append(f"    Alm_OffDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"    IF (Alm_OnDelayTmr_s[{aid}] >= {on_d:.3f}) AND (NOT Alm_Shelved[{aid}]) THEN")
            lines.append(f"        Alm_Active[{aid}] := TRUE;")
            lines.append(f"        Alm_Latched[{aid}] := TRUE;")
            lines.append(f"        Alm_Acked[{aid}] := FALSE;")
            lines.append(f"        IF iFirstOut_AlarmID = 0 THEN")
            lines.append(f"            iFirstOut_AlarmID := {aid};")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({sig} <= (Alm_TripPoint[{aid}] - Alm_Hysteresis[{aid}])) THEN")
            lines.append(f"    Alm_OffDelayTmr_s[{aid}] := Alm_OffDelayTmr_s[{aid}] + dt_s;")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"    IF Alm_OffDelayTmr_s[{aid}] >= {off_d:.3f} THEN")
            lines.append(f"        Alm_Active[{aid}] := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"    Alm_OffDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"END_IF;")
        elif atype == "LOW":
            lines.append(f"IF ({sig} <= Alm_TripPoint[{aid}]) THEN")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := Alm_OnDelayTmr_s[{aid}] + dt_s;")
            lines.append(f"    Alm_OffDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"    IF (Alm_OnDelayTmr_s[{aid}] >= {on_d:.3f}) AND (NOT Alm_Shelved[{aid}]) THEN")
            lines.append(f"        Alm_Active[{aid}] := TRUE;")
            lines.append(f"        Alm_Latched[{aid}] := TRUE;")
            lines.append(f"        Alm_Acked[{aid}] := FALSE;")
            lines.append(f"        IF iFirstOut_AlarmID = 0 THEN")
            lines.append(f"            iFirstOut_AlarmID := {aid};")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSIF ({sig} >= (Alm_TripPoint[{aid}] + Alm_Hysteresis[{aid}])) THEN")
            lines.append(f"    Alm_OffDelayTmr_s[{aid}] := Alm_OffDelayTmr_s[{aid}] + dt_s;")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"    IF Alm_OffDelayTmr_s[{aid}] >= {off_d:.3f} THEN")
            lines.append(f"        Alm_Active[{aid}] := FALSE;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"    Alm_OffDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"END_IF;")
        else: # BOOL
            lines.append(f"IF ({sig}) THEN")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := Alm_OnDelayTmr_s[{aid}] + dt_s;")
            lines.append(f"    IF Alm_OnDelayTmr_s[{aid}] >= {on_d:.3f} THEN")
            lines.append(f"        Alm_Active[{aid}] := TRUE;")
            lines.append(f"        Alm_Latched[{aid}] := TRUE;")
            lines.append(f"        Alm_Acked[{aid}] := FALSE;")
            lines.append(f"        IF iFirstOut_AlarmID = 0 THEN")
            lines.append(f"            iFirstOut_AlarmID := {aid};")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    Alm_Active[{aid}] := FALSE;")
            lines.append(f"    Alm_OnDelayTmr_s[{aid}] := 0.0;")
            lines.append(f"END_IF;")

        lines.append(f"(* Shelving & Escalation Timers for Alarm {aid:02d} *)")
        lines.append(f"IF Alm_Shelved[{aid}] THEN")
        lines.append(f"    Alm_ShelveTmr_s[{aid}] := MAX(0.0, Alm_ShelveTmr_s[{aid}] - dt_s);")
        lines.append(f"    IF Alm_ShelveTmr_s[{aid}] <= 0.0 THEN")
        lines.append(f"        Alm_Shelved[{aid}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"IF Alm_Active[{aid}] AND (NOT Alm_Acked[{aid}]) THEN")
        lines.append(f"    Alm_UnackTmr_s[{aid}] := Alm_UnackTmr_s[{aid}] + dt_s;")
        lines.append(f"    IF Alm_UnackTmr_s[{aid}] >= 30.0 THEN")
        lines.append(f"        Alm_Escalated[{aid}] := TRUE; (* Escalate to Audible Horn & Factory SCADA *)")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    Alm_UnackTmr_s[{aid}] := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Global Alarm Status Aggregation *)")
    lines.append("bAlarm_AnyActive := FALSE;")
    for i in range(1, 65):
        lines.append(f"IF Alm_Active[{i}] OR Alm_Latched[{i}] THEN bAlarm_AnyActive := TRUE; END_IF;")
    lines.append("")

    # Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Cat 4 PL e Interlocks
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("(* SIF 1: Dual-Channel Safety Gate Cross-Monitoring with Deterministic Discrepancy Timer *)")
    lines.append("IF bSafety_Gate_Closed_ChA <> bSafety_Gate_Closed_ChB THEN")
    lines.append("    rSafety_Gate_DiscTmr_s := rSafety_Gate_DiscTmr_s + dt_s;")
    lines.append("    IF rSafety_Gate_DiscTmr_s >= 0.200 THEN")
    lines.append("        bSafety_Gate_Discrepancy_Trip := TRUE;")
    lines.append("        Alm_Active[16] := TRUE;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rSafety_Gate_DiscTmr_s := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* SIF 2: Hydraulic / Servo Safety Dump Valve Position Feedback Monitoring *)")
    lines.append("IF bSafety_SafeTorqueOff_Active AND bSafety_DumpValve_Mon THEN")
    lines.append("    bSafety_DumpValve_Fault := TRUE;")
    lines.append("    Alm_Active[64] := TRUE;")
    lines.append("ELSIF (NOT bSafety_SafeTorqueOff_Active) AND (NOT bSafety_DumpValve_Mon) THEN")
    lines.append("    bSafety_DumpValve_Fault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* SIF 3: Robot Take-Out Mold Entry Interference Envelope Interlock *)")
    lines.append("IF (rRobotY_Voted_mm > 10.0) AND (NOT bSafety_Platen_In_Demold_Window) THEN")
    lines.append("    bSafety_Robot_Interference_Fault := TRUE;")
    lines.append("    Alm_Active[63] := TRUE;")
    lines.append("    bSafety_SafeTorqueOff_Active := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* SIF 4: Moving Platen Clamp Closing Robot Clearance Verification *)")
    lines.append("IF (rClamp_ServoVelocityCmd_mps > 0.0) AND (rRobotY_Voted_mm > 5.0) THEN")
    lines.append("    rClamp_ServoVelocityCmd_mps := 0.0;")
    lines.append("    bSafety_Robot_Interference_Fault := TRUE;")
    lines.append("    Alm_Active[63] := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Master Safety Interlock Synthesis *)")
    lines.append("bSafety_Interlock_Ok := (NOT bSafety_Gate_Discrepancy_Trip) AND")
    lines.append("                        bSafety_EStop_Ok AND")
    lines.append("                        (NOT bSafety_DumpValve_Fault) AND")
    lines.append("                        (NOT bSafety_Robot_Interference_Fault) AND")
    lines.append("                        bSafety_Gate_Closed_ChA AND")
    lines.append("                        bSafety_Gate_Closed_ChB;")
    lines.append("")
    lines.append("bAlarm_CriticalEStop := (NOT bSafety_Interlock_Ok) OR")
    lines.append("                        Alm_Active[1] OR Alm_Active[2] OR Alm_Active[3] OR")
    lines.append("                        Alm_Active[9] OR Alm_Active[10] OR Alm_Active[15] OR")
    lines.append("                        Alm_Active[16] OR Alm_Active[49] OR Alm_Active[51] OR")
    lines.append("                        Alm_Active[63] OR Alm_Active[64];")
    lines.append("")

    # Phase 7: Rolling 50-shot SPC capability engine & 32-bit fieldbus telemetry registers
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 7: ROLLING 50-SHOT STATISTICAL PROCESS CONTROL (SPC Cp / Cpk) BUFFERS & TELEMETRY REGISTERS   *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("(* Step 7.1: Update 50-Shot Rolling Circular History Buffers on Shot Completion *)")
    lines.append("IF (iInjectionSubState = 7) AND (rRobotY_Voted_mm <= 50.0) AND (rCycleTimer_s >= 5.0) THEN")
    lines.append("    SPC_Buf_PeakCavPress[iSPC_Head] := rMeasured_PeakCavPress_bar;")
    lines.append("    SPC_Buf_Cushion[iSPC_Head]      := rMeasured_Cushion_mm;")
    lines.append("    SPC_Buf_CycleTime[iSPC_Head]    := rMeasured_CycleTime_s;")
    lines.append("    SPC_Buf_PreformTemp[iSPC_Head]  := aVec_X[6];")
    lines.append("    SPC_Buf_PartWeight[iSPC_Head]   := rEstimated_PreformWeight_g;")
    lines.append("    iSPC_Head := (iSPC_Head MOD 50) + 1;")
    lines.append("    IF iShotCounter >= 50 THEN bSPC_Buffer_Full := TRUE; END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Step 7.2: Rolling Statistical Sample Mean Computation across 50 Shots *)")
    lines.append("rTempVar := 0.0;")
    lines.append("FOR i := 1 TO 50 DO rTempVar := rTempVar + SPC_Buf_PeakCavPress[i]; END_FOR;")
    lines.append("rSPC_Mean_PeakCavPress := rTempVar / 50.0;")
    lines.append("")
    lines.append("rTempVar := 0.0;")
    lines.append("FOR i := 1 TO 50 DO rTempVar := rTempVar + SPC_Buf_Cushion[i]; END_FOR;")
    lines.append("rSPC_Mean_Cushion := rTempVar / 50.0;")
    lines.append("")
    lines.append("rTempVar := 0.0;")
    lines.append("FOR i := 1 TO 50 DO rTempVar := rTempVar + SPC_Buf_CycleTime[i]; END_FOR;")
    lines.append("rSPC_Mean_CycleTime := rTempVar / 50.0;")
    lines.append("")

    lines.append("(* Step 7.3: Sample Variance and Standard Deviation (Newton-Raphson SQRT) *)")
    lines.append("rSumDiffSq := 0.0;")
    lines.append("FOR i := 1 TO 50 DO")
    lines.append("    rTempVar := SPC_Buf_PeakCavPress[i] - rSPC_Mean_PeakCavPress;")
    lines.append("    rSumDiffSq := rSumDiffSq + (rTempVar * rTempVar);")
    lines.append("END_FOR;")
    lines.append("rSPC_StdDev_PeakCavPress := SQRT((rSumDiffSq / 49.0) + 0.0001);")
    lines.append("")

    lines.append("rSumDiffSq := 0.0;")
    lines.append("FOR i := 1 TO 50 DO")
    lines.append("    rTempVar := SPC_Buf_Cushion[i] - rSPC_Mean_Cushion;")
    lines.append("    rSumDiffSq := rSumDiffSq + (rTempVar * rTempVar);")
    lines.append("END_FOR;")
    lines.append("rSPC_StdDev_Cushion := SQRT((rSumDiffSq / 49.0) + 0.00001);")
    lines.append("")

    lines.append("rSumDiffSq := 0.0;")
    lines.append("FOR i := 1 TO 50 DO")
    lines.append("    rTempVar := SPC_Buf_CycleTime[i] - rSPC_Mean_CycleTime;")
    lines.append("    rSumDiffSq := rSumDiffSq + (rTempVar * rTempVar);")
    lines.append("END_FOR;")
    lines.append("rSPC_StdDev_CycleTime := SQRT((rSumDiffSq / 49.0) + 0.000001);")
    lines.append("")

    lines.append("(* Step 7.4: Quality Capability Metric Cpk Evaluation (USL / LSL) *)")
    lines.append("(* Peak Cavity Pressure: USL=720.0 bar, LSL=520.0 bar *)")
    lines.append("IF rSPC_StdDev_PeakCavPress > 0.05 THEN")
    lines.append("    rTempVar := (720.0 - rSPC_Mean_PeakCavPress) / (3.0 * rSPC_StdDev_PeakCavPress);")
    lines.append("    rSPC_Cpk_PeakCavPress := MIN(rTempVar, (rSPC_Mean_PeakCavPress - 520.0) / (3.0 * rSPC_StdDev_PeakCavPress));")
    lines.append("ELSE")
    lines.append("    rSPC_Cpk_PeakCavPress := 2.00;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Injection Cushion: USL=18.0 mm, LSL=8.0 mm *)")
    lines.append("IF rSPC_StdDev_Cushion > 0.005 THEN")
    lines.append("    rTempVar := (18.0 - rSPC_Mean_Cushion) / (3.0 * rSPC_StdDev_Cushion);")
    lines.append("    rSPC_Cpk_Cushion := MIN(rTempVar, (rSPC_Mean_Cushion - 8.0) / (3.0 * rSPC_StdDev_Cushion));")
    lines.append("ELSE")
    lines.append("    rSPC_Cpk_Cushion := 2.00;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Mold Cycle Duration: USL=7.50 s, LSL=6.20 s *)")
    lines.append("IF rSPC_StdDev_CycleTime > 0.001 THEN")
    lines.append("    rTempVar := (7.50 - rSPC_Mean_CycleTime) / (3.0 * rSPC_StdDev_CycleTime);")
    lines.append("    rSPC_Cpk_CycleTime := MIN(rTempVar, (rSPC_Mean_CycleTime - 6.20) / (3.0 * rSPC_StdDev_CycleTime));")
    lines.append("ELSE")
    lines.append("    rSPC_Cpk_CycleTime := 2.00;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Step 7.5: 32-Bit Bit-Packed Industrial Telemetry & Status Registers *)")
    lines.append("udiTelemetry_StatusWord := 16#00000000;")
    lines.append("IF bPackML_InExecute THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000001; END_IF;")
    lines.append("IF bClamp_Lockup_Complete THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000002; END_IF;")
    lines.append("IF bSafety_Platen_In_Demold_Window THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000004; END_IF;")
    lines.append("IF rRobotY_Voted_mm > 50.0 THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000008; END_IF;")
    lines.append("IF rRobotY_Voted_mm <= 10.0 THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000010; END_IF;")
    lines.append("IF bRobot_Vacuum_Valve_On THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000020; END_IF;")
    lines.append("IF bCoolJet_Blow_Valve_On THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000040; END_IF;")
    lines.append("IF bVP_Transfer_Triggered THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000080; END_IF;")
    lines.append("IF bSafety_Interlock_Ok THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000100; END_IF;")
    lines.append("IF bSafety_SafeTorqueOff_Active THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000200; END_IF;")
    lines.append("IF bAlarm_AnyActive THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000400; END_IF;")
    lines.append("IF bAlarm_CriticalEStop THEN udiTelemetry_StatusWord := udiTelemetry_StatusWord OR 16#00000800; END_IF;")
    lines.append("(* PackML State Bits 12..15 *)")
    lines.append("udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(INT_TO_DWORD(iPackML_State_Current AND 16#0F), 12);")
    lines.append("(* Injection Sub-State Bits 16..19 *)")
    lines.append("udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(INT_TO_DWORD(iInjectionSubState AND 16#0F), 16);")
    lines.append("(* Cooling Carousel Index Bits 20..23 *)")
    lines.append("udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(INT_TO_DWORD(iTakeoutStageIndex AND 16#0F), 20);")
    lines.append("(* Cumulative Shots Completed Bits 24..31 *)")
    lines.append("udiTelemetry_StatusWord := udiTelemetry_StatusWord OR SHL(DINT_TO_DWORD(iShotCounter AND 16#FF), 24);")
    lines.append("")

    lines.append("(* Step 7.6: Bit-Packing Primary & Secondary Alarm Registers *)")
    lines.append("udiTelemetry_AlarmWord1 := 16#00000000;")
    for i in range(1, 33):
        lines.append(f"IF Alm_Active[{i}] THEN udiTelemetry_AlarmWord1 := udiTelemetry_AlarmWord1 OR 16#{1 << (i - 1):08X}; END_IF;")
    lines.append("")
    lines.append("udiTelemetry_AlarmWord2 := 16#00000000;")
    for i in range(33, 65):
        lines.append(f"IF Alm_Active[{i}] THEN udiTelemetry_AlarmWord2 := udiTelemetry_AlarmWord2 OR 16#{1 << (i - 33):08X}; END_IF;")
    lines.append("")

    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p6_alarms_safety_telemetry()
    print(f"p6_alarms_safety_telemetry: {len(content)} characters, {len(content.splitlines())} lines.")
