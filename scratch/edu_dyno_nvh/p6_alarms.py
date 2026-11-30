#!/usr/bin/env python3
"""Part 6: ANSI/ISA-18.2 Multi-Tier Process & Acoustic NVH Alarms (36 Channels).
FB_Automotive_EV_EDU_Dyno_NVH_AcousticTesting
"""

def generate_p6_alarms() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS & NVH ALARMS (36 CHANNELS)         *)")
    lines.append("(*   Deadband Hysteresis, On/Off Debounce Timers [ms], Latching & Escalation  *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")

    alarms = [
        # (id, tag, desc, pv, dir, trip, hyst, on_ms, off_ms, gate_expr)
        (1,  "ALM_OIL_PRESS_HH",   "Lubrication Gallery Over-Pressure Critical [bar]", "rVotedOilPress_bar", "HIGH", "8.50", "0.35", "80.0", "200.0", "TRUE"),
        (2,  "ALM_OIL_PRESS_H",    "Lubrication Gallery Pressure High Warning [bar]", "rVotedOilPress_bar", "HIGH", "6.80", "0.25", "150.0", "250.0", "TRUE"),
        (3,  "ALM_OIL_PRESS_L",    "Lubrication Gallery Pressure Low Warning [bar]", "rVotedOilPress_bar", "LOW", "1.80", "0.20", "200.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 30)"),
        (4,  "ALM_OIL_PRESS_LL",   "Lubrication Gallery Pressure Critical Loss [bar]", "rVotedOilPress_bar", "LOW", "1.20", "0.15", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 30)"),
        (5,  "ALM_ATF_TEMP_HH",    "Conditioned ATF Sump Fluid Over-Temperature [deg C]", "vecX[5]", "HIGH", "85.0", "3.0", "200.0", "500.0", "TRUE"),
        (6,  "ALM_ATF_TEMP_H",     "Conditioned ATF Sump Fluid High Warning [deg C]", "vecX[5]", "HIGH", "75.0", "2.0", "300.0", "600.0", "TRUE"),
        (7,  "ALM_ATF_TEMP_L",     "Conditioned ATF Sump Fluid Low Viscosity Temp [deg C]", "vecX[5]", "LOW", "45.0", "2.0", "500.0", "1000.0", "iPackMLState = 5"),
        (8,  "ALM_DYNO_SPD_HH",    "High-Speed Input Dyno Over-Speed Critical Trip [rpm]", "rDynoInputSpeedFeedback_RPM", "HIGH", "21500.0", "200.0", "20.0", "100.0", "TRUE"),
        (9,  "ALM_DYNO_SPD_H",     "High-Speed Input Dyno Over-Speed Warning [rpm]", "rDynoInputSpeedFeedback_RPM", "HIGH", "20500.0", "150.0", "50.0", "150.0", "TRUE"),
        (10, "ALM_DYNO_TRQ_HH",    "Dyno Shaft Reaction Torque Overload Seizure [Nm]", "rVotedTorque_Nm", "HIGH", "380.0", "15.0", "30.0", "150.0", "TRUE"),
        (11, "ALM_AXLE_TRQ_HH",    "Axle Absorbing Dyno Reaction Torque Overload [Nm]", "rDynoLHAxleTorqueFeedback_Nm", "HIGH", "2400.0", "80.0", "40.0", "150.0", "TRUE"),
        (12, "ALM_STATOR_TEMP_HH", "Dyno/UUT Stator Core Over-Temperature Trip [deg C]", "rVotedStatorTemp_degC", "HIGH", "145.0", "5.0", "300.0", "800.0", "TRUE"),
        (13, "ALM_STATOR_TEMP_H",  "Stator Core High Temperature Warning [deg C]", "rVotedStatorTemp_degC", "HIGH", "125.0", "4.0", "500.0", "1000.0", "TRUE"),
        (14, "ALM_BRG_TEMP_HH",    "Ceramic Bearing Outer Ring Over-Temperature [deg C]", "rDynoInputBearingTempDE_degC", "HIGH", "95.0", "3.0", "200.0", "500.0", "TRUE"),
        (15, "ALM_DCBUS_VOLT_HH",  "Traction Inverter DC Bus Over-Voltage Surge [V]", "rUUT_DCBusVoltage_V", "HIGH", "920.0", "20.0", "20.0", "100.0", "TRUE"),
        (16, "ALM_DCBUS_VOLT_LL",  "Traction Inverter DC Bus Under-Voltage Drop [V]", "rUUT_DCBusVoltage_V", "LOW", "650.0", "20.0", "40.0", "100.0", "bCmdDynoInputDriveEnable"),
        (17, "ALM_LEAK_DECAY_HH",  "Dry Air Leak Decay Rate Critical Limit [mbar/s]", "rCalculatedLeakRate_mbar_s", "HIGH", "0.035", "0.005", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep = 10)"),
        (18, "ALM_DRAG_TORQ_H",    "Coast-Down Parasitic Mechanical Drag Friction High [Nm]", "rCalculatedDragTorque_Nm", "HIGH", "7.50", "0.40", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 70)"),
        (19, "ALM_ORD01_UNBAL_H",  "Order 1.00x Shaft Mechanical Unbalance High [m/s2]", "arrOrderAmp_Inst[1]", "HIGH", "1.80", "0.15", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (20, "ALM_ORD02_ECC_H",    "Order 2.00x Rotor Eccentricity / Alignment High [m/s2]", "arrOrderAmp_Inst[2]", "HIGH", "1.40", "0.12", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (21, "ALM_ORD04_POLE_H",   "Order 4.00x Motor Electrical Fundamental High [m/s2]", "arrOrderAmp_Inst[3]", "HIGH", "3.50", "0.25", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (22, "ALM_ORD08_SLOT_H",   "Order 8.00x Motor Stator Slotting Harmonic High [m/s2]", "arrOrderAmp_Inst[4]", "HIGH", "2.80", "0.20", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (23, "ALM_ORD33_GMF1_HH",  "Order 33.60x Planetary Gear Mesh Freq GMF1 Critical [m/s2]", "arrOrderAmp_Inst[8]", "HIGH", "5.80", "0.35", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (24, "ALM_ORD67_GMF1_2X",  "Order 67.20x 2x GMF1 Planetary 2nd Harmonic High [m/s2]", "arrOrderAmp_Inst[9]", "HIGH", "4.20", "0.30", "150.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (25, "ALM_ORD78_GMF2_HH",  "Order 78.40x Ring Gear Mesh Frequency GMF2 Critical [m/s2]", "arrOrderAmp_Inst[11]", "HIGH", "5.20", "0.35", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (26, "ALM_ORD47_GHOST1",   "Order 47.23x Planetary Ghost Order #1 Hobbing Defect [m/s2]", "arrOrderAmp_Inst[12]", "HIGH", "2.10", "0.15", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (27, "ALM_ORD61_GHOST2",   "Order 61.87x Planetary Ghost Order #2 Honing Defect [m/s2]", "arrOrderAmp_Inst[13]", "HIGH", "1.90", "0.15", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (28, "ALM_ORD08_BPFI_HH",  "Order 8.42x DE Bearing Inner Raceway Defect [m/s2]", "arrOrderAmp_Inst[14]", "HIGH", "1.60", "0.12", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (29, "ALM_ORD05_BPFO_HH",  "Order 5.58x DE Bearing Outer Raceway Defect [m/s2]", "arrOrderAmp_Inst[15]", "HIGH", "1.50", "0.12", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (30, "ALM_ORD18_PWM_HH",   "Inverter Carrier PWM Switching Harmonic Noise SPL [dB]", "arrOrderAmp_Inst[18]", "HIGH", "86.5", "1.5", "100.0", "250.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 50)"),
        (31, "ALM_LDV1_DEFLECT_H", "LDV1 Gearbox Casing Dynamic Micro-Deflection High [um]", "rLDV1_PeakCasingDeflection_um", "HIGH", "12.0", "0.8", "100.0", "200.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (32, "ALM_ACOUSTIC_SPL_H", "Acoustic Enclosure Broadband Sound Pressure SPL [dB]", "rOverallAcousticSPL_dB", "HIGH", "88.0", "1.5", "150.0", "300.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 40)"),
        (33, "ALM_TMR_DEGRADE",    "2oo3 TMR Sensor Degradation Mode Active", "INT_TO_REAL(arrTmrMode[1])", "LOW", "2.5", "0.1", "100.0", "100.0", "TRUE"),
        (34, "ALM_OBS_RESID_HH",   "State-Space Observer Innovation Residual Norm High", "rObserverResidualNorm", "HIGH", "15.0", "1.0", "200.0", "300.0", "iPackMLState = 5"),
        (35, "ALM_PNEU_SUPPLY_L",  "Pneumatic Tooling Header Pressure Low [bar]", "rPneumaticHeaderPressure_bar", "LOW", "5.20", "0.25", "150.0", "300.0", "TRUE"),
        (36, "ALM_ATF_LEVEL_L",    "Gearbox ATF Sump Fluid Level Low [mm]", "rATF_SumpLevel_mm", "LOW", "18.0", "2.0", "200.0", "400.0", "(iPackMLState = 5) AND (iExecuteSubStep >= 30)")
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
        else: # LOW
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
        lines.append(f"    arrAlmOffTimer_ms[{aid}] := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Operator Global Alarm Acknowledgment & Shelving *)")
    lines.append("IF bCmdAcknowledgeAlarms THEN")
    lines.append("    FOR idxA := 1 TO 36 DO")
    lines.append("        arrAlmAcked[idxA] := TRUE;")
    lines.append("    END_FOR;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF bCmdShelveAlarms THEN")
    lines.append("    (* Shelve non-critical warning channels: 2, 6, 7, 9, 13, 19..22 *)")
    lines.append("    arrAlmShelved[2] := TRUE;")
    lines.append("    arrAlmShelved[6] := TRUE;")
    lines.append("    arrAlmShelved[7] := TRUE;")
    lines.append("    arrAlmShelved[9] := TRUE;")
    lines.append("    arrAlmShelved[13] := TRUE;")
    lines.append("    arrAlmShelved[19] := TRUE;")
    lines.append("    arrAlmShelved[20] := TRUE;")
    lines.append("    arrAlmShelved[21] := TRUE;")
    lines.append("    arrAlmShelved[22] := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Collate Active Alarm Count & Trip Synthesis *)")
    lines.append("iActiveAlarmCount := 0;")
    lines.append("bGlobalAlarmActive := FALSE;")
    lines.append("bGlobalAlarmTrip := FALSE;")
    lines.append("FOR idxA := 1 TO 36 DO")
    lines.append("    IF arrAlmActive[idxA] THEN")
    lines.append("        iActiveAlarmCount := iActiveAlarmCount + 1;")
    lines.append("        bGlobalAlarmActive := TRUE;")
    lines.append("    END_IF;")
    lines.append("END_FOR;")
    lines.append("")
    lines.append("(* Critical Trip Alarms trigger machine ABORTING *)")
    lines.append("IF arrAlmActive[1] OR arrAlmActive[4] OR arrAlmActive[5] OR arrAlmActive[8] OR")
    lines.append("   arrAlmActive[10] OR arrAlmActive[11] OR arrAlmActive[12] OR arrAlmActive[14] OR")
    lines.append("   arrAlmActive[15] OR arrAlmActive[17] OR arrAlmActive[23] OR arrAlmActive[25] OR")
    lines.append("   arrAlmActive[28] OR arrAlmActive[29] OR arrAlmActive[30] THEN")
    lines.append("    bGlobalAlarmTrip := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_p6_alarms()
    print(f"Generated p6_alarms: {len(content):,} characters")
