# scratch/align_p6_alarms.py
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce
System: Automated Automotive 4-Wheel Dynamic Laser Alignment & ADAS Active Calibration Rig
Channels:
1. FL_Toe: Front Left Individual Toe Angle [deg]
2. FR_Toe: Front Right Individual Toe Angle [deg]
3. RL_Toe: Rear Left Individual Toe Angle [deg]
4. RR_Toe: Rear Right Individual Toe Angle [deg]
5. FL_Camber: Front Left Camber Angle [deg]
6. FR_Camber: Front Right Camber Angle [deg]
7. RL_Camber: Rear Left Camber Angle [deg]
8. RR_Camber: Rear Right Camber Angle [deg]
9. ThrustAngle: Vehicle Rear Axle Thrust Angle [deg]
10. ChassisTwist: Suspension Cross-Level Ride Height Delta [mm]
11. RadarBoresight: 77 GHz Radar Azimuth Misalignment [deg]
12. CameraPitch: ADAS Camera Extrinsic Pitch Angle [deg]
13. PneumaticSupply: Turntable Levitation Air Supply Pressure [bar]
14. SteeringTorque: Steering Wheel Robot Reaction Torque [Nm]
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                                 *)")
    a("(* ==================================================================================================================== *)")
    a("(* Multi-tiered process supervision conforming to ANSI/ISA-18.2 Alarm Management for the Process Industries.            *)")
    a("(* Implements 4-tier trip detection (Critical HH, Warning H, Warning L, Critical LL), time-based debouncing            *)")
    a("(* to suppress sensor noise transients, deadband hysteresis clearing, and safety fault escalation.                     *)")
    a("(* ==================================================================================================================== *)")
    a("")

    channels = [
        {
            "tag": "FL_Toe", "name": "Front Left Wheel Toe Angle", "pv": "rFrontLeftToe_PV", "unit": "deg",
            "hh": "0.150", "h": "0.080", "l": "-0.080", "ll": "-0.150", "db": "0.010", "pt": "T#80MS"
        },
        {
            "tag": "FR_Toe", "name": "Front Right Wheel Toe Angle", "pv": "rFrontRightToe_PV", "unit": "deg",
            "hh": "0.150", "h": "0.080", "l": "-0.080", "ll": "-0.150", "db": "0.010", "pt": "T#80MS"
        },
        {
            "tag": "RL_Toe", "name": "Rear Left Wheel Toe Angle", "pv": "rRearLeftToe_PV", "unit": "deg",
            "hh": "0.220", "h": "0.120", "l": "0.020", "ll": "-0.050", "db": "0.010", "pt": "T#80MS"
        },
        {
            "tag": "RR_Toe", "name": "Rear Right Wheel Toe Angle", "pv": "rRearRightToe_PV", "unit": "deg",
            "hh": "0.220", "h": "0.120", "l": "0.020", "ll": "-0.050", "db": "0.010", "pt": "T#80MS"
        },
        {
            "tag": "FL_Camber", "name": "Front Left Wheel Camber Angle", "pv": "rFrontLeftCamber_PV", "unit": "deg",
            "hh": "0.100", "h": "-0.200", "l": "-0.800", "ll": "-1.100", "db": "0.020", "pt": "T#100MS"
        },
        {
            "tag": "FR_Camber", "name": "Front Right Wheel Camber Angle", "pv": "rFrontRightCamber_PV", "unit": "deg",
            "hh": "0.100", "h": "-0.200", "l": "-0.800", "ll": "-1.100", "db": "0.020", "pt": "T#100MS"
        },
        {
            "tag": "RL_Camber", "name": "Rear Left Wheel Camber Angle", "pv": "rRearLeftCamber_PV", "unit": "deg",
            "hh": "-0.600", "h": "-0.900", "l": "-1.500", "ll": "-1.800", "db": "0.020", "pt": "T#100MS"
        },
        {
            "tag": "RR_Camber", "name": "Rear Right Wheel Camber Angle", "pv": "rRearRightCamber_PV", "unit": "deg",
            "hh": "-0.600", "h": "-0.900", "l": "-1.500", "ll": "-1.800", "db": "0.020", "pt": "T#100MS"
        },
        {
            "tag": "ThrustAngle", "name": "Vehicle Rear Axle Thrust Angle", "pv": "rVehicleThrustAngle_PV", "unit": "deg",
            "hh": "0.060", "h": "0.035", "l": "-0.035", "ll": "-0.060", "db": "0.005", "pt": "T#80MS"
        },
        {
            "tag": "ChassisTwist", "name": "Suspension Cross-Level Height Delta", "pv": "rSuspensionCrossLevelDelta_mm", "unit": "mm",
            "hh": "18.0", "h": "12.0", "l": "-12.0", "ll": "-18.0", "db": "1.0", "pt": "T#120MS"
        },
        {
            "tag": "RadarBoresight", "name": "77 GHz Forward Radar Azimuth Misalignment", "pv": "rRadarBoresightYawOffset_Cmd", "unit": "deg",
            "hh": "0.150", "h": "0.080", "l": "-0.080", "ll": "-0.150", "db": "0.010", "pt": "T#100MS"
        },
        {
            "tag": "CameraPitch", "name": "ADAS Camera Extrinsic Pitch Misalignment", "pv": "rCameraExtrinsicPitch_Cmd", "unit": "deg",
            "hh": "0.300", "h": "0.150", "l": "-0.150", "ll": "-0.300", "db": "0.020", "pt": "T#100MS"
        },
        {
            "tag": "PneumaticSupply", "name": "Turntable Pneumatic Supply Pressure", "pv": "rTurntablePneumaticAirSupply_bar", "unit": "bar",
            "hh": "9.5", "h": "8.5", "l": "5.5", "ll": "4.8", "db": "0.2", "pt": "T#150MS"
        },
        {
            "tag": "SteeringTorque", "name": "Steering Robot Holding Reaction Torque", "pv": "rSteeringRobotTorque_Cmd", "unit": "Nm",
            "hh": "28.0", "h": "22.0", "l": "-22.0", "ll": "-28.0", "db": "1.0", "pt": "T#60MS"
        }
    ]

    for ch in channels:
        tag = ch["tag"]
        name = ch["name"]
        pv = ch["pv"]
        unit = ch["unit"]
        hh = ch["hh"]
        h = ch["h"]
        l = ch["l"]
        ll = ch["ll"]
        db = ch["db"]
        pt = ch["pt"]

        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* ALARM CHANNEL: {tag} - {name.upper()} [{unit}] *)")
        a(f"(* Limits: HH={hh}, H={h}, L={l}, LL={ll}, Deadband={db} [{unit}] *)")
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"rAlarm_{tag}_HH_Trip := {hh};")
        a(f"rAlarm_{tag}_H_Trip := {h};")
        a(f"rAlarm_{tag}_L_Trip := {l};")
        a(f"rAlarm_{tag}_LL_Trip := {ll};")
        a(f"rAlarm_{tag}_Deadband := {db};")
        a("")
        a(f"(* Debounce Qualification Timers *)")
        a(f"tonAlarm_{tag}_HH_Debounce(IN := ({pv} >= rAlarm_{tag}_HH_Trip), PT := {pt});")
        a(f"tonAlarm_{tag}_H_Debounce(IN := ({pv} >= rAlarm_{tag}_H_Trip) AND ({pv} < rAlarm_{tag}_HH_Trip), PT := {pt});")
        a(f"tonAlarm_{tag}_L_Debounce(IN := ({pv} <= rAlarm_{tag}_L_Trip) AND ({pv} > rAlarm_{tag}_LL_Trip), PT := {pt});")
        a(f"tonAlarm_{tag}_LL_Debounce(IN := ({pv} <= rAlarm_{tag}_LL_Trip), PT := {pt});")
        a("")
        a(f"(* High-High Trip & Hysteresis Clearing Logic *)")
        a(f"IF tonAlarm_{tag}_HH_Debounce.Q THEN")
        a(f"    bAlarm_{tag}_HH_Active := TRUE;")
        a(f"ELSIF bAlarm_{tag}_HH_Active AND ({pv} < (rAlarm_{tag}_HH_Trip - rAlarm_{tag}_Deadband)) THEN")
        a(f"    bAlarm_{tag}_HH_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* High Warning Trip & Hysteresis Clearing Logic *)")
        a(f"IF tonAlarm_{tag}_H_Debounce.Q THEN")
        a(f"    bAlarm_{tag}_H_Active := TRUE;")
        a(f"ELSIF bAlarm_{tag}_H_Active AND (({pv} < (rAlarm_{tag}_H_Trip - rAlarm_{tag}_Deadband)) OR ({pv} >= rAlarm_{tag}_HH_Trip)) THEN")
        a(f"    bAlarm_{tag}_H_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Low Warning Trip & Hysteresis Clearing Logic *)")
        a(f"IF tonAlarm_{tag}_L_Debounce.Q THEN")
        a(f"    bAlarm_{tag}_L_Active := TRUE;")
        a(f"ELSIF bAlarm_{tag}_L_Active AND (({pv} > (rAlarm_{tag}_L_Trip + rAlarm_{tag}_Deadband)) OR ({pv} <= rAlarm_{tag}_LL_Trip)) THEN")
        a(f"    bAlarm_{tag}_L_Active := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* Low-Low Trip & Hysteresis Clearing Logic *)")
        a(f"IF tonAlarm_{tag}_LL_Debounce.Q THEN")
        a(f"    bAlarm_{tag}_LL_Active := TRUE;")
        a(f"ELSIF bAlarm_{tag}_LL_Active AND ({pv} > (rAlarm_{tag}_LL_Trip + rAlarm_{tag}_Deadband)) THEN")
        a(f"    bAlarm_{tag}_LL_Active := FALSE;")
        a(f"END_IF;")
        a("")

    a("(* Aggregate Critical Alarm Trip Escalation to Machine Safety Halt *)")
    critical_trips = " OR ".join([f"bAlarm_{ch['tag']}_HH_Active OR bAlarm_{ch['tag']}_LL_Active" for ch in channels])
    a(f"IF ({critical_trips}) THEN")
    a("    bFaultTripped := TRUE;")
    a("END_IF;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_alarms()
    print(f"Generated Alarms logic: {len(content):,} characters")
