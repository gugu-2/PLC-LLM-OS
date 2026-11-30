"""
gen_p5_alarms.py - ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix (64 Dedicated Alarms).
For FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.
"""

def generate_p5():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE     *)")
    lines.append("(*          64 DEDICATED PROCESS ALARMS: HIGH-HIGH TRIPS, HIGH WARNINGS, LOW WARNINGS, LOW-LOW TRIPS   *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    lines.append("(* Operator Fault Reset & Alarm Acknowledge Handler *)")
    lines.append("IF bResetFaultCmd THEN")
    lines.append("    FOR iLoop := 1 TO 64 DO")
    lines.append("        IF Alm_Acked[iLoop] AND (NOT Alm_Active[iLoop]) THEN")
    lines.append("            Alm_Latched[iLoop] := FALSE;")
    lines.append("            Alm_Escalated[iLoop] := FALSE;")
    lines.append("            Alm_UnackTmr_s[iLoop] := 0.0;")
    lines.append("        ELSE")
    lines.append("            Alm_Acked[iLoop] := TRUE; (* Acknowledge Active Alarm *)")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("    IF iFirstOut_AlarmID > 0 THEN")
    lines.append("        IF NOT Alm_Active[iFirstOut_AlarmID] THEN")
    lines.append("            iFirstOut_AlarmID := 0;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Map each of the 64 alarms to its signal variable and type (is_high: True for HH/H, False for L/LL)
    # 16 variables x 4 alarms:
    # (var_name, unit, [(alarm_name, is_high), ...])
    var_map = [
        ("rVoted_TurbineSpeed_rpm", "rpm", [
            ("Spindle Overspeed Trip HH", True),
            ("Spindle High Warning H", True),
            ("Spindle Low Warning L", False),
            ("Spindle Stall Underspeed Trip LL", False)
        ]),
        ("rBearingAirSupplyPress_bar", "bar", [
            ("Bearing Air Overpressure Trip HH", True),
            ("Bearing Air High Warning H", True),
            ("Bearing Air Low Warning L", False),
            ("Bearing Air Depressurization Trip LL", False)
        ]),
        ("rVoted_PaintFlow_cc_min", "cc/min", [
            ("Paint Flow Overdosing Trip HH", True),
            ("Paint Flow High Warning H", True),
            ("Paint Flow Low Warning L", False),
            ("Paint Flow Underdosing Blockage Trip LL", False)
        ]),
        ("rFluidDeliveryPress_bar", "bar", [
            ("Fluid Tip Overpressure Trip HH", True),
            ("Fluid Tip Pressure High Warning H", True),
            ("Fluid Tip Pressure Low Warning L", False),
            ("Fluid Tip Cavitation Loss Trip LL", False)
        ]),
        ("rVoted_InnerShapingAir_bar", "bar", [
            ("SA1 Inner Shroud Overpressure Trip HH", True),
            ("SA1 Inner Shroud High Warning H", True),
            ("SA1 Inner Shroud Low Warning L", False),
            ("SA1 Inner Shroud Air Loss Trip LL", False)
        ]),
        ("rOuterShapingAirPress_bar", "bar", [
            ("SA2 Outer Shroud Overpressure Trip HH", True),
            ("SA2 Outer Shroud High Warning H", True),
            ("SA2 Outer Shroud Low Warning L", False),
            ("SA2 Outer Shroud Vortex Loss Trip LL", False)
        ]),
        ("rHighVoltageFeedback_kV", "-kV", [
            ("Cascade High Voltage Overvoltage Trip HH", True),
            ("Cascade High Voltage High Warning H", True),
            ("Cascade High Voltage Low Warning L", False),
            ("Cascade High Voltage Undervoltage Trip LL", False)
        ]),
        ("rElectrostaticCurrent_uA", "uA", [
            ("Electrostatic Leakage Overcurrent Trip HH", True),
            ("Electrostatic Current High Warning H", True),
            ("Electrostatic Current Low Warning L", False),
            ("Electrostatic Open-Circuit Loss Trip LL", False)
        ]),
        ("rSkidGroundResistance_Ohm", "Ohm", [
            ("Skid Earth Ground Open Fault Trip HH", True),
            ("Skid Earth Ground Resistance High Warning H", True),
            ("Skid Earth Ground Resistance Low Diagnostic L", False),
            ("Skid Earth Ground Shorted Sensor Fault LL", False)
        ]),
        ("rVoted_BoothDowndraft_m_s", "m/s", [
            ("Plenum Downdraft High Velocity Warning HH", True),
            ("Plenum Downdraft Velocity High H", True),
            ("Plenum Downdraft Velocity Low Warning L", False),
            ("Plenum Downdraft Airflow Stoppage Trip LL", False)
        ]),
        ("rBoothDryBulbTemp_degC", "deg C", [
            ("Booth Enclosure Thermal Runaway Trip HH", True),
            ("Booth Temperature High Warning H", True),
            ("Booth Temperature Low Warning L", False),
            ("Booth Chilling Freeze Protection Trip LL", False)
        ]),
        ("rBoothRelativeHumidity_Pct", "%RH", [
            ("Booth High Humidity Paint Sagging Warning HH", True),
            ("Booth Relative Humidity High Warning H", True),
            ("Booth Relative Humidity Low Warning L", False),
            ("Booth Low Humidity Solvent Flash Trip LL", False)
        ]),
        ("rSolventPurgeSupplyPress_bar", "bar", [
            ("Solvent Purge Line Overpressure Trip HH", True),
            ("Solvent Purge Pressure High Warning H", True),
            ("Solvent Purge Pressure Low Warning L", False),
            ("Solvent Purge Flow Loss Trip LL", False)
        ]),
        ("rSpindleVibrationRms_mm_s", "mm/s", [
            ("Spindle Unbalance Destruction Trip HH", True),
            ("Spindle Vibration High Severity Warning H", True),
            ("Spindle Low Baseline Vibration Diagnostic L", False),
            ("Spindle Sensor Detachment Fault LL", False)
        ]),
        ("rTargetPanelDistance_mm", "mm", [
            ("Panel Collision Imminent Emergency Trip HH", True),
            ("Panel Distance Greater than Optimal H", True),
            ("Panel Proximity Warning Zone L", False),
            ("Panel Crash Avoidance E-Stop Trip LL", False)
        ]),
        ("rLelVaporConcentration_PctLEL", "%LEL", [
            ("Solvent Vapor Explosive Mixture Trip HH", True),
            ("Solvent Vapor High Warning H", True),
            ("Solvent Vapor Drift Above Baseline L", False),
            ("LEL Gas Sniffer Sensor Zero Fail LL", False)
        ])
    ]

    alarm_counter = 1
    for var_name, unit, alarms in var_map:
        for name, is_high in alarms:
            idx = alarm_counter
            alarm_counter += 1
            
            lines.append(f"(* --- Alarm {idx:02d}: {name} [{unit}] --- *)")
            if is_high:
                # High / HH condition: input >= TripPoint
                lines.append(f"IF ({var_name} >= Alm_TripPoint[{idx}]) THEN")
                lines.append(f"    Alm_OnDelayTmr_s[{idx}] := Alm_OnDelayTmr_s[{idx}] + dt_s;")
                lines.append(f"    Alm_OffDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"    IF (Alm_OnDelayTmr_s[{idx}] >= Alm_OnDelayPreset_s[{idx}]) AND (NOT Alm_Shelved[{idx}]) THEN")
                lines.append(f"        Alm_Active[{idx}] := TRUE;")
                lines.append(f"        Alm_Latched[{idx}] := TRUE;")
                lines.append(f"        Alm_Acked[{idx}] := FALSE;")
                lines.append(f"        IF iFirstOut_AlarmID = 0 THEN")
                lines.append(f"            iFirstOut_AlarmID := {idx}; (* Latch Root Cause First-Out *)")
                lines.append(f"        END_IF;")
                lines.append(f"    END_IF;")
                lines.append(f"ELSIF ({var_name} <= (Alm_TripPoint[{idx}] - Alm_Hysteresis[{idx}])) THEN")
                lines.append(f"    Alm_OffDelayTmr_s[{idx}] := Alm_OffDelayTmr_s[{idx}] + dt_s;")
                lines.append(f"    Alm_OnDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"    IF (Alm_OffDelayTmr_s[{idx}] >= Alm_OffDelayPreset_s[{idx}]) THEN")
                lines.append(f"        Alm_Active[{idx}] := FALSE;")
                lines.append(f"    END_IF;")
                lines.append(f"ELSE")
                lines.append(f"    Alm_OnDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"    Alm_OffDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"END_IF;")
            else:
                # Low / LL condition: input <= TripPoint
                lines.append(f"IF ({var_name} <= Alm_TripPoint[{idx}]) THEN")
                lines.append(f"    Alm_OnDelayTmr_s[{idx}] := Alm_OnDelayTmr_s[{idx}] + dt_s;")
                lines.append(f"    Alm_OffDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"    IF (Alm_OnDelayTmr_s[{idx}] >= Alm_OnDelayPreset_s[{idx}]) AND (NOT Alm_Shelved[{idx}]) THEN")
                lines.append(f"        Alm_Active[{idx}] := TRUE;")
                lines.append(f"        Alm_Latched[{idx}] := TRUE;")
                lines.append(f"        Alm_Acked[{idx}] := FALSE;")
                lines.append(f"        IF iFirstOut_AlarmID = 0 THEN")
                lines.append(f"            iFirstOut_AlarmID := {idx};")
                lines.append(f"        END_IF;")
                lines.append(f"    END_IF;")
                lines.append(f"ELSIF ({var_name} >= (Alm_TripPoint[{idx}] + Alm_Hysteresis[{idx}])) THEN")
                lines.append(f"    Alm_OffDelayTmr_s[{idx}] := Alm_OffDelayTmr_s[{idx}] + dt_s;")
                lines.append(f"    Alm_OnDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"    IF (Alm_OffDelayTmr_s[{idx}] >= Alm_OffDelayPreset_s[{idx}]) THEN")
                lines.append(f"        Alm_Active[{idx}] := FALSE;")
                lines.append(f"    END_IF;")
                lines.append(f"ELSE")
                lines.append(f"    Alm_OnDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"    Alm_OffDelayTmr_s[{idx}] := 0.0;")
                lines.append(f"END_IF;")

            # Escalation and safety interlock trip
            lines.append(f"IF Alm_Latched[{idx}] AND (NOT Alm_Acked[{idx}]) THEN")
            lines.append(f"    Alm_UnackTmr_s[{idx}] := Alm_UnackTmr_s[{idx}] + dt_s;")
            lines.append(f"    IF Alm_UnackTmr_s[{idx}] >= 30.0 THEN")
            lines.append(f"        Alm_Escalated[{idx}] := TRUE; (* Escalate Alarm Priority *)")
            lines.append(f"    END_IF;")
            lines.append(f"ELSE")
            lines.append(f"    Alm_UnackTmr_s[{idx}] := 0.0;")
            lines.append(f"END_IF;")
            lines.append(f"IF Alm_Active[{idx}] AND (Alm_Priority[{idx}] >= 4) THEN")
            lines.append(f"    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)")
            lines.append(f"END_IF;")
            lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p5()
    print(f"Generated Phase 5: {len(content)} characters, {len(content.splitlines())} lines")
    with open("scratch/bell_atomizer_paint/phase5.st", "w", encoding="utf-8") as f:
        f.write(content)
