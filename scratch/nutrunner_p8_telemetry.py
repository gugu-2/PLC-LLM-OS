# scratch/nutrunner_p8_telemetry.py
"""
Part 8: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Real-Time SPC Quality Metrics
1. 32-Bit Bit-Packed Status Words 1..4
2. 32-Bit Bit-Packed Alarm Words 1..8
3. Rolling Statistical Process Control (SPC) Cpk Calculations (Torque, Angle, Preload)
4. END_FUNCTION_BLOCK Closing
"""

def generate_telemetry() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME SPC METRICS                                 *)")
    lines.append("(* Telemetry Registers (dwStatusWord1..4, dwAlarmWord1..8), VDI/VDE 2862 Traceability & Capability Indices (Cpk)         *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Status Word 1
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 1. BIT-PACKED INDUSTRIAL STATUS WORD 1 (Lifecycle, Mode & PackML Numeric State)                              *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("IF bStationReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    lines.append("IF bStationBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    lines.append("IF bStationDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    lines.append("IF bStationFaulted THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    lines.append("IF bCyclePass_VDI2862CatA THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    lines.append("IF bCycleReject_Lockout THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    lines.append("IF bMultiSpindleInSync THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    lines.append("IF bAllSocketsHomed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    lines.append("IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;")
    lines.append("IF bSubframeClamped_Sensor THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;")
    lines.append("IF bShotPinsEngaged_Sensor THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;")
    lines.append("IF bCmd_PneumaticReactionClamp THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;")
    lines.append("IF bAllSpindlesSnugReached THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;")
    lines.append("IF bAllSpindlesYieldReached THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;")
    lines.append("IF bElasticRelaxationDwellDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;")
    lines.append("IF bSafetyInterlockTripped_PLe THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;")
    lines.append("(* PackML State Encoded in Upper 16 Bits *)")
    lines.append("dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nPackML_State), 16);")
    lines.append("")

    # Status Word 2: Spindles Snug Latched
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 2. BIT-PACKED STATUS WORD 2: SPINDLES 01-16 SNUG THRESHOLD REACHED BITMASK                                  *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_val = 1 << (i - 1)
        lines.append(f"IF bSpindle{sp}_SnugLatched THEN dwStatusWord2 := dwStatusWord2 OR 16#{bit_val:08X}; END_IF;")
    lines.append("")

    # Status Word 3: Spindles Tightening PASS
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 3. BIT-PACKED STATUS WORD 3: SPINDLES 01-16 TIGHTENING QUALIFIED PASS BITMASK                               *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_val = 1 << (i - 1)
        lines.append(f"IF bSpindle{sp}_TighteningPass THEN dwStatusWord3 := dwStatusWord3 OR 16#{bit_val:08X}; END_IF;")
    lines.append("")

    # Status Word 4: Spindles Tightening NOK
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 4. BIT-PACKED STATUS WORD 4: SPINDLES 01-16 TIGHTENING REJECT NOK BITMASK                                    *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_val = 1 << (i - 1)
        lines.append(f"IF bSpindle{sp}_TighteningReject THEN dwStatusWord4 := dwStatusWord4 OR 16#{bit_val:08X}; END_IF;")
    lines.append("")

    # Alarm Word 1: Spindles HH & H Torque
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 5. BIT-PACKED ALARM WORD 1: SPINDLES 01-16 HH TORQUE (Bits 0..15) & H TORQUE (Bits 16..31)                   *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord1 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_hh = 1 << (i - 1)
        bit_h = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_HH_Torque THEN dwAlarmWord1 := dwAlarmWord1 OR 16#{bit_hh:08X}; END_IF;")
        lines.append(f"IF bAlarm_Spindle{sp}_H_Torque THEN dwAlarmWord1 := dwAlarmWord1 OR 16#{bit_h:08X}; END_IF;")
    lines.append("")

    # Alarm Word 2: Spindles L & LL Torque
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 6. BIT-PACKED ALARM WORD 2: SPINDLES 01-16 L TORQUE (Bits 0..15) & LL TORQUE (Bits 16..31)                   *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord2 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_l = 1 << (i - 1)
        bit_ll = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_L_Torque THEN dwAlarmWord2 := dwAlarmWord2 OR 16#{bit_l:08X}; END_IF;")
        lines.append(f"IF bAlarm_Spindle{sp}_LL_Torque THEN dwAlarmWord2 := dwAlarmWord2 OR 16#{bit_ll:08X}; END_IF;")
    lines.append("")

    # Alarm Word 3: Spindles HH & LL Angle
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 7. BIT-PACKED ALARM WORD 3: SPINDLES 01-16 HH ANGLE (Bits 0..15) & LL ANGLE (Bits 16..31)                     *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord3 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_hh = 1 << (i - 1)
        bit_ll = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_HH_Angle THEN dwAlarmWord3 := dwAlarmWord3 OR 16#{bit_hh:08X}; END_IF;")
        lines.append(f"IF bAlarm_Spindle{sp}_LL_Angle THEN dwAlarmWord3 := dwAlarmWord3 OR 16#{bit_ll:08X}; END_IF;")
    lines.append("")

    # Alarm Word 4: Spindles HH & LL Preload
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 8. BIT-PACKED ALARM WORD 4: SPINDLES 01-16 HH PRELOAD (Bits 0..15) & LL PRELOAD (Bits 16..31)               *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord4 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_hh = 1 << (i - 1)
        bit_ll = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_HH_Preload THEN dwAlarmWord4 := dwAlarmWord4 OR 16#{bit_hh:08X}; END_IF;")
        lines.append(f"IF bAlarm_Spindle{sp}_LL_Preload THEN dwAlarmWord4 := dwAlarmWord4 OR 16#{bit_ll:08X}; END_IF;")
    lines.append("")

    # Alarm Word 5: Cross-Thread & Stripped Thread
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 9. BIT-PACKED ALARM WORD 5: SPINDLES 01-16 CROSS-THREAD (Bits 0..15) & STRIPPED THREAD (Bits 16..31)         *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord5 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_ct = 1 << (i - 1)
        bit_st = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_CrossThread THEN dwAlarmWord5 := dwAlarmWord5 OR 16#{bit_ct:08X}; END_IF;")
        lines.append(f"IF bAlarm_Spindle{sp}_StrippedThread THEN dwAlarmWord5 := dwAlarmWord5 OR 16#{bit_st:08X}; END_IF;")
    lines.append("")

    # Alarm Word 6: Yield Failure & Friction Window
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 10. BIT-PACKED ALARM WORD 6: SPINDLES 01-16 YIELD FAILURE (Bits 0..15) & FRICTION WINDOW (Bits 16..31)      *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord6 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_yf = 1 << (i - 1)
        bit_fw = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_YieldFailure THEN dwAlarmWord6 := dwAlarmWord6 OR 16#{bit_yf:08X}; END_IF;")
        lines.append(f"IF bAlarm_Spindle{sp}_FrictionOutOfSpec THEN dwAlarmWord6 := dwAlarmWord6 OR 16#{bit_fw:08X}; END_IF;")
    lines.append("")

    # Alarm Word 7: Driver Overtemp & Hardware Fault Contacts
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 11. BIT-PACKED ALARM WORD 7: SPINDLES 01-16 OVERTEMP (Bits 0..15) & DRIVER FAULT CONTACT (Bits 16..31)       *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord7 := 16#00000000;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        bit_ot = 1 << (i - 1)
        bit_df = 1 << (i + 15)
        lines.append(f"IF bAlarm_Spindle{sp}_DriverOvertemp THEN dwAlarmWord7 := dwAlarmWord7 OR 16#{bit_ot:08X}; END_IF;")
        lines.append(f"IF bSpindle{sp}_DriverFault_In THEN dwAlarmWord7 := dwAlarmWord7 OR 16#{bit_df:08X}; END_IF;")
    lines.append("")

    # Alarm Word 8: System, TMR & Safety Interlocks
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 12. BIT-PACKED ALARM WORD 8: SYSTEM, TMR DEGRADATION & SAFETY INTERLOCK ALARMS                               *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("dwAlarmWord8 := 16#00000000;")
    lines.append("IF bSafetyInterlockTripped_PLe THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;")
    lines.append("IF bAlarm_CycleTimeoutExceeded THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;")
    lines.append("IF bAlarm_ReactionBarExcessDeflect THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;")
    lines.append("IF bAlarm_GantryPositionMisaligned THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;")
    lines.append("IF bAlarm_HydraulicPressureLow THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;")
    lines.append("IF bAlarm_PneumaticPressureLow THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; END_IF;")
    lines.append("IF bTMR_Torque_DegradedDuplex THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000040; END_IF;")
    lines.append("IF bTMR_Torque_DegradedSimplex THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; END_IF;")
    lines.append("IF bTMR_Torque_CatastrophicTrip THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; END_IF;")
    lines.append("IF bTMR_Angle_DegradedDuplex THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000200; END_IF;")
    lines.append("IF bTMR_Angle_DegradedSimplex THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000400; END_IF;")
    lines.append("IF bTMR_Angle_CatastrophicTrip THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000800; END_IF;")
    lines.append("IF bTMR_Preload_DegradedDuplex THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00001000; END_IF;")
    lines.append("IF bTMR_Preload_DegradedSimplex THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00002000; END_IF;")
    lines.append("IF bTMR_Preload_CatastrophicTrip THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00004000; END_IF;")
    lines.append("IF bTMR_Strain_CatastrophicTrip THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00008000; END_IF;")
    lines.append("IF bTMR_Gantry_CatastrophicTrip THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00010000; END_IF;")
    lines.append("")

    # Real-time SPC Cpk Metrics
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("(* 13. REAL-TIME STATISTICAL PROCESS CONTROL (SPC) CAPABILITY INDICES (Cp, Cpk)                                 *)")
    lines.append("(* ------------------------------------------------------------------------------------------------------------ *)")
    lines.append("IF (nPackML_State = 16) AND (tStateDwellTimer = T#0s) AND bCyclePass_VDI2862CatA THEN")
    lines.append("    udiSPCSampleCount := udiSPCSampleCount + 1;")
    lines.append("    (* Torque Statistics Update *)")
    lines.append("    rSPC_Torque_Sum := rSPC_Torque_Sum + rSpindle01_FinalTorque_Nm;")
    lines.append("    rSPC_Torque_SumSq := rSPC_Torque_SumSq + (rSpindle01_FinalTorque_Nm * rSpindle01_FinalTorque_Nm);")
    lines.append("    rSPC_Torque_Mean := rSPC_Torque_Sum / UDINT_TO_REAL(udiSPCSampleCount);")
    lines.append("    rSPC_Torque_Variance := (rSPC_Torque_SumSq / UDINT_TO_REAL(udiSPCSampleCount)) - (rSPC_Torque_Mean * rSPC_Torque_Mean);")
    lines.append("    IF rSPC_Torque_Variance > 0.0001 THEN")
    lines.append("        rSPC_Torque_StdDev := SQRT(rSPC_Torque_Variance);")
    lines.append("    ELSE")
    lines.append("        rSPC_Torque_StdDev := 0.050;")
    lines.append("    END_IF;")
    lines.append("    rCpk_Torque_Upper := (rRecipe_FinalTorque_TolPos_Nm - rSPC_Torque_Mean) / (3.0 * rSPC_Torque_StdDev);")
    lines.append("    rCpk_Torque_Lower := (rSPC_Torque_Mean - rRecipe_FinalTorque_TolNeg_Nm) / (3.0 * rSPC_Torque_StdDev);")
    lines.append("    rCpk_Torque := MIN(rCpk_Torque_Upper, rCpk_Torque_Lower);")
    lines.append("")
    lines.append("    (* Fastening Angle Statistics Update *)")
    lines.append("    rSPC_Angle_Sum := rSPC_Angle_Sum + rSpindle01_FinalAngle_deg;")
    lines.append("    rSPC_Angle_SumSq := rSPC_Angle_SumSq + (rSpindle01_FinalAngle_deg * rSpindle01_FinalAngle_deg);")
    lines.append("    rSPC_Angle_Mean := rSPC_Angle_Sum / UDINT_TO_REAL(udiSPCSampleCount);")
    lines.append("    rSPC_Angle_Variance := (rSPC_Angle_SumSq / UDINT_TO_REAL(udiSPCSampleCount)) - (rSPC_Angle_Mean * rSPC_Angle_Mean);")
    lines.append("    IF rSPC_Angle_Variance > 0.0001 THEN")
    lines.append("        rSPC_Angle_StdDev := SQRT(rSPC_Angle_Variance);")
    lines.append("    ELSE")
    lines.append("        rSPC_Angle_StdDev := 0.050;")
    lines.append("    END_IF;")
    lines.append("    rCpk_Angle_Upper := (rRecipe_FinalAngle_TolPos_deg - rSPC_Angle_Mean) / (3.0 * rSPC_Angle_StdDev);")
    lines.append("    rCpk_Angle_Lower := (rSPC_Angle_Mean - rRecipe_FinalAngle_TolNeg_deg) / (3.0 * rSPC_Angle_StdDev);")
    lines.append("    rCpk_Angle := MIN(rCpk_Angle_Upper, rCpk_Angle_Lower);")
    lines.append("")
    lines.append("    (* Joint Preload Tension Statistics Update *)")
    lines.append("    rSPC_Preload_Sum := rSPC_Preload_Sum + rSpindle01_FinalPreload_kN;")
    lines.append("    rSPC_Preload_SumSq := rSPC_Preload_SumSq + (rSpindle01_FinalPreload_kN * rSpindle01_FinalPreload_kN);")
    lines.append("    rSPC_Preload_Mean := rSPC_Preload_Sum / UDINT_TO_REAL(udiSPCSampleCount);")
    lines.append("    rSPC_Preload_Variance := (rSPC_Preload_SumSq / UDINT_TO_REAL(udiSPCSampleCount)) - (rSPC_Preload_Mean * rSPC_Preload_Mean);")
    lines.append("    IF rSPC_Preload_Variance > 0.0001 THEN")
    lines.append("        rSPC_Preload_StdDev := SQRT(rSPC_Preload_Variance);")
    lines.append("    ELSE")
    lines.append("        rSPC_Preload_StdDev := 0.050;")
    lines.append("    END_IF;")
    lines.append("    rCpk_Preload_Upper := (rRecipe_Preload_TolPos_kN - rSPC_Preload_Mean) / (3.0 * rSPC_Preload_StdDev);")
    lines.append("    rCpk_Preload_Lower := (rSPC_Preload_Mean - rRecipe_Preload_TolNeg_kN) / (3.0 * rSPC_Preload_StdDev);")
    lines.append("    rCpk_Preload := MIN(rCpk_Preload_Upper, rCpk_Preload_Lower);")
    lines.append("END_IF;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")

    return "\n".join(lines)

if __name__ == "__main__":
    tel = generate_telemetry()
    print(f"Generated Telemetry section: {len(tel):,} characters, {len(tel.splitlines()):,} lines")
