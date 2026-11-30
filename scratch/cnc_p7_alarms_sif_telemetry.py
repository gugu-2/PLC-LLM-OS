# scratch/cnc_p7_alarms_sif_telemetry.py
# Phase 5 (ISA-18.2 Alarms), Phase 6 (Safety SIF PL e), Phase 7 (Telemetry) & END_FUNCTION_BLOCK

def get_alarms_sif_telemetry_block():
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================== *)")
    add("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE TIMERS         *)")
    add("(* Categorization: Urgent (HH/LL Trip), High (H Warning), Low (L Advisory)                               *)")
    add("(* 12 Monitored Process Variables with First-Principles Trip Bounds & Debounce Latches                  *)")
    add("(* ==================================================================================================== *)")
    add("")

    # Map of monitored process variables: (tag, signal_expr, has_hh, has_h, has_l, has_ll)
    alarms = [
        ("VibRMS_Front", "rVibRMS_Spindle_Front", True, True, False, False),
        ("VibRMS_Rear",  "rVibRMS_Spindle_Rear",  True, True, False, False),
        ("Temp_FrontBrg", "rTMR_Temp_FrontBrg_Filt", True, True, False, False),
        ("Temp_RearBrg",  "rTMR_Temp_RearBrg_Filt",  True, True, False, False),
        ("Temp_Stator",   "rTMR_Temp_Stator_Filt",   True, True, False, False),
        ("ThermalDrift_Z", "ABS(rComp_Offset_Z)", True, True, False, False),
        ("GantrySkew_X1X2", "ABS(rTMR_X1_Enc_Filt - rTMR_X2_Enc_Filt)", True, True, False, False),
        ("HydroPress_Supply", "rTMR_Press_RailX_Filt", True, True, True, True),
        ("HydroTemp_Supply", "rHydroSupply_Temp", True, True, True, True),
        ("FilterDiffPress", "rHydroFilter_DiffPress", True, True, False, False),
        ("LaserAtten", "rTMR_Laser_Intens_Filt", False, False, True, True),
        ("AirPurgePress", "rAirPurge_Pressure", False, False, True, True)
    ]

    for tag, sig, has_hh, has_h, has_l, has_ll in alarms:
        add(f"(* --- Alarm Logic for {tag} --- *)")
        # HH Trip
        if has_hh:
            add(f"IF ({sig} >= rAlarm_{tag}_HH_Lim) THEN")
            add(f"    tAlarm_{tag}_HH_Timer := tAlarm_{tag}_HH_Timer + T#1MS;")
            add(f"    IF (tAlarm_{tag}_HH_Timer >= T#150MS) THEN")
            add(f"        bAlarm_{tag}_HH_Active := TRUE;")
            add("    END_IF;")
            add(f"ELSIF ({sig} < (rAlarm_{tag}_HH_Lim - rAlarm_{tag}_Hyst)) THEN")
            add(f"    tAlarm_{tag}_HH_Timer := T#0MS;")
            add("    IF (bReset_Fault_Cmd) THEN")
            add(f"        bAlarm_{tag}_HH_Active := FALSE;")
            add("    END_IF;")
            add("END_IF;")
            add("")

        # H Warning
        if has_h:
            add(f"IF ({sig} >= rAlarm_{tag}_H_Lim) THEN")
            add(f"    tAlarm_{tag}_H_Timer := tAlarm_{tag}_H_Timer + T#1MS;")
            add(f"    IF (tAlarm_{tag}_H_Timer >= T#250MS) THEN")
            add(f"        bAlarm_{tag}_H_Active := TRUE;")
            add("    END_IF;")
            add(f"ELSIF ({sig} < (rAlarm_{tag}_H_Lim - rAlarm_{tag}_Hyst)) THEN")
            add(f"    tAlarm_{tag}_H_Timer := T#0MS;")
            add(f"    bAlarm_{tag}_H_Active := FALSE;")
            add("END_IF;")
            add("")

        # L Advisory
        if has_l:
            add(f"IF ({sig} <= rAlarm_{tag}_L_Lim) THEN")
            add(f"    tAlarm_{tag}_L_Timer := tAlarm_{tag}_L_Timer + T#1MS;")
            add(f"    IF (tAlarm_{tag}_L_Timer >= T#250MS) THEN")
            add(f"        bAlarm_{tag}_L_Active := TRUE;")
            add("    END_IF;")
            add(f"ELSIF ({sig} > (rAlarm_{tag}_L_Lim + rAlarm_{tag}_Hyst)) THEN")
            add(f"    tAlarm_{tag}_L_Timer := T#0MS;")
            add(f"    bAlarm_{tag}_L_Active := FALSE;")
            add("END_IF;")
            add("")

        # LL Trip
        if has_ll:
            add(f"IF ({sig} <= rAlarm_{tag}_LL_Lim) THEN")
            add(f"    tAlarm_{tag}_LL_Timer := tAlarm_{tag}_LL_Timer + T#1MS;")
            add(f"    IF (tAlarm_{tag}_LL_Timer >= T#100MS) THEN")
            add(f"        bAlarm_{tag}_LL_Active := TRUE;")
            add("    END_IF;")
            add(f"ELSIF ({sig} > (rAlarm_{tag}_LL_Lim + rAlarm_{tag}_Hyst)) THEN")
            add(f"    tAlarm_{tag}_LL_Timer := T#0MS;")
            add("    IF (bReset_Fault_Cmd) THEN")
            add(f"        bAlarm_{tag}_LL_Active := FALSE;")
            add("    END_IF;")
            add("END_IF;")
            add("")

    # Phase 6: Safety SIF / SIS PL e
    add("(* ==================================================================================================== *)")
    add("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)")
    add("(* Cross-Monitored Dual-Channel Redundancy, 50 ms Discrepancy Fault Detection, STO & SLS Loops          *)")
    add("(* ==================================================================================================== *)")
    add("")

    # Dual-Channel Perimeter Guard Door
    add("(* Dual-Channel Enclosure Guard Interlock Cross-Check *)")
    add("IF (bSafetyDoor_Closed_ChA <> bSafetyDoor_Closed_ChB) THEN")
    add("    tSafetyDoor_DiscrepTimer := tSafetyDoor_DiscrepTimer + T#1MS;")
    add("    IF (tSafetyDoor_DiscrepTimer > T#50MS) THEN")
    add("        bSafetyDualCh_Door_Fault := TRUE;")
    add("    END_IF;")
    add("ELSE")
    add("    tSafetyDoor_DiscrepTimer := T#0MS;")
    add("    IF (bReset_Fault_Cmd) THEN")
    add("        bSafetyDualCh_Door_Fault := FALSE;")
    add("    END_IF;")
    add("END_IF;")
    add("")

    # Dual-Channel Emergency Stop
    add("(* Dual-Channel Hardwired Emergency Stop Cross-Check *)")
    add("IF (bEmergencyStop_Ok_ChA <> bEmergencyStop_Ok_ChB) THEN")
    add("    tSafetyEStop_DiscrepTimer := tSafetyEStop_DiscrepTimer + T#1MS;")
    add("    IF (tSafetyEStop_DiscrepTimer > T#50MS) THEN")
    add("        bSafetyDualCh_EStop_Fault := TRUE;")
    add("    END_IF;")
    add("ELSE")
    add("    tSafetyEStop_DiscrepTimer := T#0MS;")
    add("    IF (bReset_Fault_Cmd) THEN")
    add("        bSafetyDualCh_EStop_Fault := FALSE;")
    add("    END_IF;")
    add("END_IF;")
    add("")

    # Safe Limited Speed (SLS) Monitoring during Setup
    add("(* Safe Limited Speed (SLS) Supervision in Manual Setup Mode (Limit <= 2.0 m/min) *)")
    add("IF (bMode_Manual_Setup) THEN")
    add("    rMathTemp1 := SQRT((rSet_Vel_X * rSet_Vel_X) + (rSet_Vel_Y * rSet_Vel_Y) + (rSet_Vel_Z * rSet_Vel_Z));")
    add("    IF (rMathTemp1 > rSLS_VelocityLimit_m_min) THEN")
    add("        bSLS_ViolationDetected := TRUE;")
    add("    END_IF;")
    add("    bSLS_Active_Out := TRUE;")
    add("ELSE")
    add("    bSLS_ViolationDetected := FALSE;")
    add("    bSLS_Active_Out := FALSE;")
    add("END_IF;")
    add("")

    # Safe Torque Off (STO) Master Logic
    add("(* Safe Torque Off (STO) Redundant Relay Coils *)")
    add("IF (NOT bEmergencyStop_Ok_ChA) OR (NOT bEmergencyStop_Ok_ChB) OR ")
    add("   (bSafetyDualCh_Door_Fault) OR (bSafetyDualCh_EStop_Fault) OR ")
    add("   (bSLS_ViolationDetected) OR (bHydrostaticEmergencyDrop) OR ")
    add("   (NOT bHydraulicDecelBuffer_Ok) OR ")
    add("   (bMode_Auto_Production AND ((NOT bSafetyDoor_Closed_ChA) OR (NOT bSafetyDoor_Closed_ChB))) THEN")
    add("    bSafeTorqueOff_Relay1 := TRUE; (* De-energize pulse enable coils to servo inverters *)")
    add("    bSafeTorqueOff_Relay2 := TRUE;")
    add("    bSTO_Active_Out := TRUE;")
    add("    bSpindleRun_Cmd := FALSE;")
    add("    rSet_SpindleSpeed_RPM := 0.0;")
    add("    rSet_Vel_X := 0.0;")
    add("    rSet_Vel_Y := 0.0;")
    add("    rSet_Vel_Z := 0.0;")
    add("ELSE")
    add("    bSafeTorqueOff_Relay1 := FALSE;")
    add("    bSafeTorqueOff_Relay2 := FALSE;")
    add("    bSTO_Active_Out := FALSE;")
    add("END_IF;")
    add("")

    # Guard Locking Interlock: Cannot unlock door if spindle is rotating
    add("(* Guard Locking Interlock: Spindle must be below 5 rpm before electromagnetic latch release *)")
    add("IF (rSpindleSpeed_Act < 5.0) AND (NOT bSpindleRun_Cmd) AND (rSet_Vel_X = 0.0) AND (rSet_Vel_Y = 0.0) AND (rSet_Vel_Z = 0.0) THEN")
    add("    bSafetyGate_Locked := FALSE; (* Safe to unlock enclosure doors *)")
    add("ELSE")
    add("    bSafetyGate_Locked := TRUE;  (* Guard locked: hazardous spindle kinetic energy present *)")
    add("END_IF;")
    add("")

    # Phase 7: Industrial Telemetry
    add("(* ==================================================================================================== *)")
    add("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)")
    add("(* Packed IEC 61131-3 DWORD Registers: dwStatusWord1..4 and dwAlarmWord1..8                             *)")
    add("(* ==================================================================================================== *)")
    add("")

    # Status Word 1: Drive & Hardware Readiness
    add("(* dwStatusWord1: Machine & Drive Operational Readiness *)")
    add("dwStatusWord1 := 16#00000000;")
    add("IF (bEmergencyStop_Ok_ChA AND bEmergencyStop_Ok_ChB) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    add("IF (bSafetyDoor_Closed_ChA AND bSafetyDoor_Closed_ChB) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    add("IF (bSpindleRun_Cmd) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    add("IF (rSpindleSpeed_Act >= (rCmd_SpindleSpeed_RPM * 0.98)) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    add("IF (rHydrostaticFilmThickness_Est_um >= 30.0) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    add("IF (bLaserSetter_Measurement_Valid) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    add("IF (bChatterSuppression_Active) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    add("IF (ABS(rTMR_X1_Enc_Filt - rTMR_X2_Enc_Filt) < 5.0) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    add("IF (bMode_Auto_Production) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;")
    add("IF (bMode_Manual_Setup) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;")
    add("IF (NOT bSTO_Active_Out) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;")
    add("IF (bSafetyGate_Locked) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;")
    add("")

    # Status Word 2: PackML State Representation
    add("(* dwStatusWord2: PackML Active Production State *)")
    add("dwStatusWord2 := INT_TO_DWORD(nPackML_State) OR SHL(DINT_TO_DWORD(nPartCycleCounter), 16);")
    add("")

    # Status Word 3: Axis Positioning & MPC Convergence
    add("(* dwStatusWord3: Axis Dynamics & Thermal Compensation Quality *)")
    add("dwStatusWord3 := 16#00000000;")
    add("IF (ABS(r_x1_hat) < 2.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;")
    add("IF (ABS(r_x2_hat) < 2.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;")
    add("IF (ABS(r_x3_hat) < 2.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;")
    add("IF (ABS(r_x4_hat) < 2.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;")
    add("IF (rMPC_TotalCost_J < 100.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;")
    add("IF (rComp_Offset_Z < 15.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;")
    add("")

    # Status Word 4: Safety & Fault Diagnostics
    add("(* dwStatusWord4: Safety PL e Diagnostic Flags *)")
    add("dwStatusWord4 := 16#00000000;")
    add("IF (bSafeTorqueOff_Relay1) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;")
    add("IF (bSafeTorqueOff_Relay2) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;")
    add("IF (bSafetyDualCh_Door_Fault) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;")
    add("IF (bSafetyDualCh_EStop_Fault) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;")
    add("IF (bSLS_ViolationDetected) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;")
    add("IF (bHydrostaticEmergencyDrop) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;")
    add("IF (bTool_Breakage_Detected) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;")
    add("")

    # Alarm Word 1: Urgent Priority HH Process Trips
    add("(* dwAlarmWord1: ANSI/ISA-18.2 Urgent Priority HH Process Trips *)")
    add("dwAlarmWord1 := 16#00000000;")
    add("IF (bAlarm_VibRMS_Front_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;")
    add("IF (bAlarm_VibRMS_Rear_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;")
    add("IF (bAlarm_Temp_FrontBrg_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;")
    add("IF (bAlarm_Temp_RearBrg_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;")
    add("IF (bAlarm_Temp_Stator_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;")
    add("IF (bAlarm_ThermalDrift_Z_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;")
    add("IF (bAlarm_GantrySkew_X1X2_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;")
    add("IF (bAlarm_HydroPress_Supply_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;")
    add("IF (bAlarm_HydroTemp_Supply_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;")
    add("IF (bAlarm_FilterDiffPress_HH_Active) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;")
    add("")

    # Alarm Word 2: High Priority H Warnings
    add("(* dwAlarmWord2: ANSI/ISA-18.2 High Priority H Warnings *)")
    add("dwAlarmWord2 := 16#00000000;")
    add("IF (bAlarm_VibRMS_Front_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;")
    add("IF (bAlarm_VibRMS_Rear_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;")
    add("IF (bAlarm_Temp_FrontBrg_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;")
    add("IF (bAlarm_Temp_RearBrg_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;")
    add("IF (bAlarm_Temp_Stator_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;")
    add("IF (bAlarm_ThermalDrift_Z_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;")
    add("IF (bAlarm_GantrySkew_X1X2_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;")
    add("IF (bAlarm_HydroPress_Supply_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;")
    add("IF (bAlarm_HydroTemp_Supply_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;")
    add("IF (bAlarm_FilterDiffPress_H_Active) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;")
    add("")

    # Alarm Word 3: Low Priority L Advisories
    add("(* dwAlarmWord3: ANSI/ISA-18.2 Low Priority L Advisories *)")
    add("dwAlarmWord3 := 16#00000000;")
    add("IF (bAlarm_HydroPress_Supply_L_Active) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;")
    add("IF (bAlarm_HydroTemp_Supply_L_Active) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;")
    add("IF (bAlarm_LaserAtten_L_Active) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;")
    add("IF (bAlarm_AirPurgePress_L_Active) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF;")
    add("")

    # Alarm Word 4: Urgent Priority LL Process Trips
    add("(* dwAlarmWord4: ANSI/ISA-18.2 Urgent Priority LL Process Trips *)")
    add("dwAlarmWord4 := 16#00000000;")
    add("IF (bAlarm_HydroPress_Supply_LL_Active) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;")
    add("IF (bAlarm_HydroTemp_Supply_LL_Active) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;")
    add("IF (bAlarm_LaserAtten_LL_Active) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;")
    add("IF (bAlarm_AirPurgePress_LL_Active) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF;")
    add("")

    # Alarm Word 5: TMR Sensor Degradation & Discrepancies
    add("(* dwAlarmWord5: Sensor Triad 2oo3 TMR Degradation & Discrepancy Status *)")
    add("dwAlarmWord5 := 16#00000000;")
    triads_short = ["X1_Enc", "X2_Enc", "Y_Enc", "Z_Enc", "Temp_FrontBrg", "Temp_RearBrg", "Temp_Stator", "Press_RailX", "Press_RailY", "Press_RailZ", "Laser_Intens", "Laser_Trip"]
    for idx, t in enumerate(triads_short):
        mask = 1 << idx
        add(f"IF (nTMR_{t}_Mode < 3) THEN dwAlarmWord5 := dwAlarmWord5 OR 16#{mask:08X}; END_IF;")
    add("")

    # Alarm Words 6, 7, 8: Subsystem Alarms
    add("(* dwAlarmWord6: Hydrostatic & Tool System Diagnostics *)")
    add("dwAlarmWord6 := 16#00000000;")
    add("IF (rHydrostaticFilmThickness_Est_um < 25.0) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;")
    add("IF (rTool_RadialRunout_um > 15.0) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;")
    add("IF (rTool_WearAxial_um > 50.0) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;")
    add("")

    add("(* dwAlarmWord7: Spindle Vibration & Dynamic Thermal Excursion *)")
    add("dwAlarmWord7 := 16#00000000;")
    add("IF (rChatterSeverityIndex > 50.0) THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;")
    add("IF (rComp_Tilt_A > 20.0) THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;")
    add("IF (rComp_Tilt_C > 20.0) THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;")
    add("")

    add("(* dwAlarmWord8: Safety Instrumented SIF PL e Hardware Interlocks *)")
    add("dwAlarmWord8 := 16#00000000;")
    add("IF (bSafetyDualCh_Door_Fault) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;")
    add("IF (bSafetyDualCh_EStop_Fault) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;")
    add("IF (bSLS_ViolationDetected) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;")
    add("IF (bHydrostaticEmergencyDrop) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;")
    add("IF (bSTO_Active_Out) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;")
    add("")

    # Master Supervisory Global Alarm Trip
    add("(* Master Supervisory Critical Emergency Alarm Trip *)")
    add("IF (dwAlarmWord1 <> 16#00000000) OR ")
    add("   (dwAlarmWord4 <> 16#00000000) OR ")
    add("   (bSTO_Active_Out) OR ")
    add("   (bTool_Breakage_Detected) OR ")
    add("   (bHydrostaticEmergencyDrop) THEN")
    add("    bGlobal_Alarm_Trip := TRUE;")
    add("ELSE")
    add("    bGlobal_Alarm_Trip := FALSE;")
    add("END_IF;")
    add("")

    # Diagnostic Cycle Counter Increment
    add("nScanCounter := nScanCounter + 1;")
    add("")
    add("END_FUNCTION_BLOCK")

    return "\n".join(lines)
