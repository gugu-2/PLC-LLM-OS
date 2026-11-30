#!/usr/bin/env python3
"""Part 6: ANSI/ISA-18.2 32-Channel Multi-Tier Process & Acoustic NVH Alarms."""

def generate_p6_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS & NVH ALARMS (32 CHANNELS)         *)")
    lines.append("(*   Deadband Hysteresis, On/Off Debounce Timers [ms], Latching & Escalation  *)")
    lines.append("(* ============================================================================ *)")

    alarms = [
        # (id, tag, desc, pv, dir, trip, hyst, on_ms, off_ms, gate_expr)
        (1,  "ALM_OIL_PRESS_HH", "Lube Oil Gallery Over-Pressure Critical [bar]", "rOilPressVoted_bar", "HIGH", "7.80", "0.30", "100.0", "250.0", "TRUE"),
        (2,  "ALM_OIL_PRESS_H",  "Lube Oil Gallery Pressure High Warning [bar]", "rOilPressVoted_bar", "HIGH", "6.50", "0.25", "200.0", "300.0", "TRUE"),
        (3,  "ALM_OIL_PRESS_L",  "Lube Oil Gallery Pressure Low Warning [bar]", "rOilPressVoted_bar", "LOW", "2.20", "0.20", "300.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 20)"),
        (4,  "ALM_OIL_PRESS_LL", "Lube Oil Gallery Pressure Critical Loss [bar]", "rOilPressVoted_bar", "LOW", "1.40", "0.15", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 20)"),
        (5,  "ALM_CYL_COMP_H",   "In-Cylinder Peak Compression High Hydro-Lock [bar]", "rCylPeakPressVoted_bar", "HIGH", "28.50", "1.00", "50.0", "200.0", "iPackMLState = 5"),
        (6,  "ALM_CYL_COMP_L",   "In-Cylinder Peak Compression Low Ring/Valve Leak [bar]", "rCylPeakPressVoted_bar", "LOW", "16.50", "0.60", "400.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (7,  "ALM_CYL_COMP_LL",  "In-Cylinder Peak Compression Critical Blow-By [bar]", "rCylPeakPressVoted_bar", "LOW", "12.00", "0.50", "200.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (8,  "ALM_CYL_IMBAL_H",  "Multi-Cylinder Compression Spread Imbalance [bar]", "rCylImbalanceDelta_bar", "HIGH", "2.20", "0.20", "300.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (9,  "ALM_COOL_PRESS_H", "Coolant Circuit Over-Pressure [bar]", "rCoolantPressVoted_bar", "HIGH", "3.80", "0.15", "150.0", "250.0", "TRUE"),
        (10, "ALM_COOL_PRESS_L", "Coolant Circuit Pressure Drop / Dock Leak [bar]", "rCoolantPressVoted_bar", "LOW", "0.80", "0.10", "300.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 20)"),
        (11, "ALM_DYNO_SPD_HH",  "Dynamometer Over-Speed Critical Trip [rpm]", "rDynoSpeedFeedback_RPM", "HIGH", "3650.0", "80.0", "40.0", "200.0", "TRUE"),
        (12, "ALM_DYNO_SPD_H",   "Dynamometer Over-Speed High Warning [rpm]", "rDynoSpeedFeedback_RPM", "HIGH", "3450.0", "60.0", "120.0", "200.0", "TRUE"),
        (13, "ALM_DYNO_TRQ_HH",  "Shaft Torque Overload Seizure Protection [Nm]", "rTorqueVoted_Nm", "HIGH", "320.0", "15.0", "30.0", "200.0", "TRUE"),
        (14, "ALM_DYNO_TRQ_H",   "Engine Motoring Friction Torque High [Nm]", "rTorqueVoted_Nm", "HIGH", "110.0", "8.0", "250.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (15, "ALM_STATOR_T_HH",  "Dyno Synchronous Stator Winding Over-Temp [deg C]", "rDynoStatorTemp_degC", "HIGH", "135.0", "5.0", "500.0", "1000.0", "TRUE"),
        (16, "ALM_STATOR_T_H",   "Dyno Synchronous Stator Winding High Temp [deg C]", "rDynoStatorTemp_degC", "HIGH", "115.0", "4.0", "500.0", "1000.0", "TRUE"),
        (17, "ALM_OIL_TEMP_H",   "Conditioned Lube Oil Sump High Temp [deg C]", "rOilSumpTemp_degC", "HIGH", "65.0", "2.0", "500.0", "1000.0", "TRUE"),
        (18, "ALM_OIL_TEMP_L",   "Conditioned Lube Oil Sump Low Viscosity Temp [deg C]", "rOilSumpTemp_degC", "LOW", "25.0", "1.5", "500.0", "1000.0", "iPackMLState = 5"),
        (19, "ALM_PNEU_SUP_L",   "Pneumatic Fluid Docking Header Pressure Low [bar]", "rPneumaticDockSupply_bar", "LOW", "5.20", "0.25", "200.0", "400.0", "TRUE"),
        (20, "ALM_FUEL_DECAY_H", "Fuel Rail Pressure Leak Decay Rate High [bar/s]", "rFuelRailDecayRate_bar_s", "HIGH", "0.08", "0.01", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep = 30)"),
        (21, "ALM_ORD05_CAM_H",  "Order 0.5x Camshaft Sub-Harmonic High [m/s2]", "rOrder05_CamHalf_m_s2", "HIGH", "1.20", "0.10", "250.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (22, "ALM_ORD10_UNB_H",  "Order 1.0x Crankshaft Unbalance High [m/s2]", "rOrder10_CrankUnbal_m_s2", "HIGH", "2.50", "0.20", "250.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (23, "ALM_ORD20_FIR_H",  "Order 2.0x Primary Firing Vibration High [m/s2]", "rOrder20_Firing_m_s2", "HIGH", "4.80", "0.30", "200.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (24, "ALM_ORD25_BRG_HH", "Order 2.5x Rod/Main Bearing Clearance Knock [m/s2]", "rOrder25_RodBearing_m_s2", "HIGH", "2.20", "0.15", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (25, "ALM_ORD80_VLV_HH", "Order 8.0x Valve Lash Seating Impulse Fault [m/s2]", "rOrder80_ValveLash_m_s2", "HIGH", "5.50", "0.35", "200.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (26, "ALM_ORD100_CHN_HH","Order 10.0x Timing Chain Sprocket Noise Fault [m/s2]", "rOrder100_TimingChain_m_s2", "HIGH", "6.00", "0.40", "200.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (27, "ALM_ORD160_PST_H", "Order 16.0x Piston Skirt Slap High [m/s2]", "rOrder160_PistonSlap_m_s2", "HIGH", "4.20", "0.25", "200.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 60)"),
        (28, "ALM_ACOUSTIC_HH",  "Near-Field Acoustic Array SPL Critical [dB]", "rOverallAcousticRMS_dB", "HIGH", "92.0", "1.5", "200.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (29, "ALM_TMR_DEGRADE",  "2oo3 TMR Sensor Triad Degraded Mode Active", "INT_TO_REAL(arrTmrMode[1])", "LOW", "3.0", "0.1", "200.0", "200.0", "TRUE"),
        (30, "ALM_OBS_RESID_H",  "State-Space Observer Innovation Residual High", "rObserverResidualNorm", "HIGH", "12.0", "1.0", "300.0", "300.0", "iPackMLState = 5"),
        (31, "ALM_DCBUS_VOLT_L", "Dyno Inverter DC Bus Undervoltage [V]", "rDynoDCBusVoltage_V", "LOW", "560.0", "15.0", "100.0", "250.0", "bCmdDynoDriveEnable"),
        (32, "ALM_COOL_TEMP_H",  "Coolant Conditioning Bulk Inlet Over-Temp [deg C]", "rCoolantInletTemp_degC", "HIGH", "58.0", "2.0", "500.0", "1000.0", "TRUE"),
    ]

    for aid, tag, desc, pv, direction, trip, hyst, on_ms, off_ms, gate in alarms:
        lines.append(f"(* ISA-18.2 Channel #{aid:02d}: {tag} - {desc} *)")
        lines.append(f"IF NOT arrAlmShelved[{aid}] AND ({gate}) THEN")
        if direction == "HIGH":
            lines.append(f"    IF {pv} >= {trip} THEN")
            lines.append(f"        arrAlmOnTimer_ms[{aid}] := arrAlmOnTimer_ms[{aid}] + rCycleTime_ms;")
            lines.append(f"        arrAlmOffTimer_ms[{aid}] := 0.0;")
            lines.append(f"        IF arrAlmOnTimer_ms[{aid}] >= {on_ms} THEN")
            lines.append(f"            arrAlmActive[{aid}] := TRUE;")
            lines.append(f"            arrAlmLatched[{aid}] := TRUE;")
            lines.append(f"            arrAlmAcked[{aid}] := FALSE;")
            lines.append(f"        END_IF;")
            lines.append(f"    ELSIF {pv} <= ({trip} - {hyst}) THEN")
            lines.append(f"        arrAlmOnTimer_ms[{aid}] := 0.0;")
            lines.append(f"        arrAlmOffTimer_ms[{aid}] := arrAlmOffTimer_ms[{aid}] + rCycleTime_ms;")
            lines.append(f"        IF arrAlmOffTimer_ms[{aid}] >= {off_ms} THEN")
            lines.append(f"            arrAlmActive[{aid}] := FALSE;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
        else:
            lines.append(f"    IF {pv} <= {trip} THEN")
            lines.append(f"        arrAlmOnTimer_ms[{aid}] := arrAlmOnTimer_ms[{aid}] + rCycleTime_ms;")
            lines.append(f"        arrAlmOffTimer_ms[{aid}] := 0.0;")
            lines.append(f"        IF arrAlmOnTimer_ms[{aid}] >= {on_ms} THEN")
            lines.append(f"            arrAlmActive[{aid}] := TRUE;")
            lines.append(f"            arrAlmLatched[{aid}] := TRUE;")
            lines.append(f"            arrAlmAcked[{aid}] := FALSE;")
            lines.append(f"        END_IF;")
            lines.append(f"    ELSIF {pv} >= ({trip} + {hyst}) THEN")
            lines.append(f"        arrAlmOnTimer_ms[{aid}] := 0.0;")
            lines.append(f"        arrAlmOffTimer_ms[{aid}] := arrAlmOffTimer_ms[{aid}] + rCycleTime_ms;")
            lines.append(f"        IF arrAlmOffTimer_ms[{aid}] >= {off_ms} THEN")
            lines.append(f"            arrAlmActive[{aid}] := FALSE;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    arrAlmOnTimer_ms[{aid}] := 0.0;")
        lines.append(f"    arrAlmActive[{aid}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* ISA-18.2 Operator Acknowledge & Priority Escalation Sweep *)")
    lines.append("IF bCmdAlarmAck THEN")
    lines.append("    FOR idxA := 1 TO 32 DO")
    lines.append("        arrAlmAcked[idxA] := TRUE;")
    lines.append("        IF NOT arrAlmActive[idxA] THEN")
    lines.append("            arrAlmLatched[idxA] := FALSE;")
    lines.append("        END_IF;")
    lines.append("    END_FOR;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Escalate persistent unacknowledged Priority 2 alarms after 3000 [ms] *)")
    lines.append("FOR idxA := 1 TO 32 DO")
    lines.append("    IF arrAlmActive[idxA] AND NOT arrAlmAcked[idxA] AND (arrAlmOnTimer_ms[idxA] > 3000.0) AND (arrAlmPriority[idxA] > 1) THEN")
    lines.append("        arrAlmPriority[idxA] := 1;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p6_alarms()
    print(f"p6_alarms chars: {len(s):,}")
