# scratch/hotmill_p8_telemetry.py
"""
Phase 8: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & SPC Engine
FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC
"""

def generate_p8_telemetry():
    code = []
    code.append("(* ==================================================================================================================== *)")
    code.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                    *)")
    code.append("(* - TELEMETRY STATUS WORDS dwStatusWord1 TO dwStatusWord4                                                             *)")
    code.append("(* - PROCESS ALARM WORDS dwAlarmWord1 TO dwAlarmWord8                                                                  *)")
    code.append("(* - 500-SAMPLE ROLLING STATISTICAL PROCESS CONTROL (SPC) THICKNESS Cpk INDEX CALCULATION                             *)")
    code.append("(* ==================================================================================================================== *)")
    code.append("")

    # Status Word 1: Mill States & Drives
    code.append("(* Pack Telemetry Status Word 1: Mill Core States *)")
    code.append("dwStatusWord1 := 16#00000000;")
    code.append("IF bMillActiveRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0 *)")
    code.append("IF bMillThreadingActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1 *)")
    code.append("IF bMillTailoutActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2 *)")
    code.append("IF bMillEmergencyTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3 *)")
    code.append("IF bMillZeroTareComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4 *)")
    for s in range(1, 8):
        bit_pos = hex(1 << (4 + s))[2:].upper().zfill(8)
        code.append(f"IF bStripInStand[{s}] THEN dwStatusWord1 := dwStatusWord1 OR 16#{bit_pos}; END_IF; (* Bit {4+s}: Stand F{s} Bite *)")
    code.append("")

    # Status Word 2: Loopers & H-AGC Lock
    code.append("(* Pack Telemetry Status Word 2: Loopers & H-AGC Lock *)")
    code.append("dwStatusWord2 := 16#00000000;")
    for lp in range(1, 7):
        bit_pos = hex(1 << (lp - 1))[2:].upper().zfill(8)
        code.append(f"IF bLooperRaised[{lp}] THEN dwStatusWord2 := dwStatusWord2 OR 16#{bit_pos}; END_IF; (* Bit {lp-1}: Looper {lp} Raised *)")
    for lp in range(1, 7):
        bit_pos = hex(1 << (6 + lp - 1))[2:].upper().zfill(8)
        code.append(f"IF bTensionControlActive[{lp}] THEN dwStatusWord2 := dwStatusWord2 OR 16#{bit_pos}; END_IF; (* Bit {6+lp-1}: Tension {lp} Active *)")
    for s in range(1, 8):
        bit_pos = hex(1 << (12 + s - 1))[2:].upper().zfill(8)
        code.append(f"IF bAgcLocked[{s}] THEN dwStatusWord2 := dwStatusWord2 OR 16#{bit_pos}; END_IF; (* Bit {12+s-1}: Stand F{s} AGC Locked *)")
    code.append("")

    # Status Word 3: Cooling Headers & CVC Shifting
    code.append("(* Pack Telemetry Status Word 3: Cooling & CVC Status *)")
    code.append("dwStatusWord3 := 16#00000000;")
    for c in range(1, 7):
        bit_pos = hex(1 << (c - 1))[2:].upper().zfill(8)
        code.append(f"IF rCoolingSprayTop_Cmd_pct{c} > 10.0 THEN dwStatusWord3 := dwStatusWord3 OR 16#{bit_pos}; END_IF; (* Bit {c-1}: Header {c} Active *)")
    code.append("")

    # Status Word 4: Safety Instrumented System (SIS) Cat 4 PL e
    code.append("(* Pack Telemetry Status Word 4: Safety Instrumented System *)")
    code.append("dwStatusWord4 := 16#00000000;")
    code.append("IF bSifDualChannelOk THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0 *)")
    code.append("IF NOT bSifLightCurtainViolation THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1 *)")
    code.append("IF bHydraulicAccumPressureOK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2 *)")
    code.append("IF bRollChangeCarriageLocked THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3 *)")
    code.append("IF bSifSafeTorqueOff_F1_F7 THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4 *)")
    code.append("IF bSifEmergencyRollDumpActivated THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Bit 5 *)")
    code.append("")

    # Alarm Word 1: Stand Rolling Force Overload HH & H
    code.append("(* Pack Alarm Word 1: Stand Rolling Force HH & H *)")
    code.append("dwAlarmWord1 := 16#00000000;")
    for s in range(1, 8):
        bit_hh = hex(1 << (s - 1))[2:].upper().zfill(8)
        bit_h  = hex(1 << (7 + s - 1))[2:].upper().zfill(8)
        code.append(f"IF bAlarm_F{s}_Force_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#{bit_hh}; END_IF;")
        code.append(f"IF bAlarm_F{s}_Force_H  THEN dwAlarmWord1 := dwAlarmWord1 OR 16#{bit_h}; END_IF;")
    code.append("")

    # Alarm Word 2: Strip Gauge & Profile Tolerance
    code.append("(* Pack Alarm Word 2: Strip Gauge Out-of-Tolerance *)")
    code.append("dwAlarmWord2 := 16#00000000;")
    code.append("IF bAlarm_ExitThick_HH THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;")
    code.append("IF bAlarm_ExitThick_H  THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;")
    code.append("IF bAlarm_ExitThick_L  THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;")
    code.append("IF bAlarm_ExitThick_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;")
    code.append("IF ABS(rStripCrownError_um) > 30.0 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;")
    code.append("IF ABS(rStripWedgeError_um) > 20.0 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;")
    code.append("")

    # Alarm Word 3: Interstand Tension Collapse & Surge
    code.append("(* Pack Alarm Word 3: Interstand Tension Faults *)")
    code.append("dwAlarmWord3 := 16#00000000;")
    for lp in range(1, 7):
        bit_ll = hex(1 << (lp - 1))[2:].upper().zfill(8)
        bit_hh = hex(1 << (6 + lp - 1))[2:].upper().zfill(8)
        code.append(f"IF bAlarm_Tension{lp}_LL THEN dwAlarmWord3 := dwAlarmWord3 OR 16#{bit_ll}; END_IF;")
        code.append(f"IF bAlarm_Tension{lp}_HH THEN dwAlarmWord3 := dwAlarmWord3 OR 16#{bit_hh}; END_IF;")
    code.append("")

    # Alarm Word 4: Looper Angular Limits
    code.append("(* Pack Alarm Word 4: Looper Over-Travel & Sag *)")
    code.append("dwAlarmWord4 := 16#00000000;")
    for lp in range(1, 7):
        bit_hh = hex(1 << (lp - 1))[2:].upper().zfill(8)
        bit_ll = hex(1 << (6 + lp - 1))[2:].upper().zfill(8)
        code.append(f"IF bAlarm_Looper{lp}_Angle_HH THEN dwAlarmWord4 := dwAlarmWord4 OR 16#{bit_hh}; END_IF;")
        code.append(f"IF bAlarm_Looper{lp}_Angle_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#{bit_ll}; END_IF;")
    code.append("")

    # Alarm Word 5: Drive Overloads
    code.append("(* Pack Alarm Word 5: Main Motor Drive Overload *)")
    code.append("dwAlarmWord5 := 16#00000000;")
    for s in range(1, 8):
        bit_pos = hex(1 << (s - 1))[2:].upper().zfill(8)
        code.append(f"IF rF{s}_MainDriveTorque_kNm > 140.0 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#{bit_pos}; END_IF;")
    code.append("")

    # Alarm Word 6: Pyrometer Thermal Faults
    code.append("(* Pack Alarm Word 6: Strip Thermal Finishing Limits *)")
    code.append("dwAlarmWord6 := 16#00000000;")
    code.append("IF rPyrometerExit_Voted_degC < 840.0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF; (* Cold bar *)")
    code.append("IF rPyrometerExit_Voted_degC > 950.0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF; (* Over-temp *)")
    code.append("")

    # Alarm Word 7: Cobble Abort Detected
    code.append("(* Pack Alarm Word 7: Cobble Abort Events *)")
    code.append("dwAlarmWord7 := 16#00000000;")
    code.append("IF bAlarm_CobbleFormationDetected THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;")
    code.append("IF bCobbleManualAbortCmd THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;")
    code.append("")

    # Alarm Word 8: 2oo3 TMR Sensor Discrepancy Latches
    code.append("(* Pack Alarm Word 8: 2oo3 TMR Discrepancy Channel Warnings *)")
    code.append("dwAlarmWord8 := 16#00000000;")
    for s in range(1, 8):
        bit_ds = hex(1 << (s - 1))[2:].upper().zfill(8)
        bit_os = hex(1 << (7 + s - 1))[2:].upper().zfill(8)
        code.append(f"IF bF{s}_Force_DS_Discrepancy THEN dwAlarmWord8 := dwAlarmWord8 OR 16#{bit_ds}; END_IF;")
        code.append(f"IF bF{s}_Force_OS_Discrepancy THEN dwAlarmWord8 := dwAlarmWord8 OR 16#{bit_os}; END_IF;")
    code.append("IF bXRayThick_Discrepancy THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00010000; END_IF;")
    code.append("IF bPyrometerExit_Discrepancy THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00020000; END_IF;")
    code.append("IF bSpeedLaser_Exit_Discrepancy THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00040000; END_IF;")
    code.append("")

    # Real-Time Statistical Process Control (SPC) 500-Sample Rolling Engine
    code.append("(* ================================================================================================================ *)")
    code.append("(* REAL-TIME STATISTICAL PROCESS CONTROL (SPC) 500-SAMPLE ROLLING BUFFER & Cpk CAPABILITY                           *)")
    code.append("(* Cpk = min((USL - Mean) / (3 * Sigma), (Mean - LSL) / (3 * Sigma))                                               *)")
    code.append("(* ================================================================================================================ *)")
    code.append("rSpcUpperSpecLimit_USL := rStripTargetExitThickMm + 0.035; (* +35 um USL *)")
    code.append("rSpcLowerSpecLimit_LSL := rStripTargetExitThickMm - 0.035; (* -35 um LSL *)")
    code.append("")
    code.append("IF bMillActiveRunning AND (rXRayThick_Voted_mm > 0.5) THEN")
    code.append("    (* Remove oldest sample from running sums if circular buffer is full *)")
    code.append("    IF nSpcSampleCount >= 500 THEN")
    code.append("        rSpcSum := rSpcSum - aSpcThickBuffer[nSpcBufferIndex];")
    code.append("        rSpcSumSq := rSpcSumSq - (aSpcThickBuffer[nSpcBufferIndex] * aSpcThickBuffer[nSpcBufferIndex]);")
    code.append("    ELSE")
    code.append("        nSpcSampleCount := nSpcSampleCount + 1;")
    code.append("    END_IF;")
    code.append("    (* Insert current thickness sample *)")
    code.append("    aSpcThickBuffer[nSpcBufferIndex] := rXRayThick_Voted_mm;")
    code.append("    rSpcSum := rSpcSum + rXRayThick_Voted_mm;")
    code.append("    rSpcSumSq := rSpcSumSq + (rXRayThick_Voted_mm * rXRayThick_Voted_mm);")
    code.append("    (* Increment circular pointer *)")
    code.append("    nSpcBufferIndex := nSpcBufferIndex + 1;")
    code.append("    IF nSpcBufferIndex > 500 THEN")
    code.append("        nSpcBufferIndex := 1;")
    code.append("    END_IF;")
    code.append("    (* Calculate Mean and Standard Deviation *)")
    code.append("    IF nSpcSampleCount >= 30 THEN")
    code.append("        rStatisticalMeanThick_mm := rSpcSum / INT_TO_REAL(nSpcSampleCount);")
    code.append("        rTempValA := (rSpcSumSq / INT_TO_REAL(nSpcSampleCount)) - (rStatisticalMeanThick_mm * rStatisticalMeanThick_mm);")
    code.append("        IF rTempValA > 0.000000001 THEN")
    code.append("            rStatisticalStdDevThick_um := SQRT(rTempValA) * 1000.0; (* Standard deviation in um *)")
    code.append("        ELSE")
    code.append("            rStatisticalStdDevThick_um := 1.0; (* Minimum clamp *)")
    code.append("        END_IF;")
    code.append("        (* Calculate Cpk *)")
    code.append("        rTempValB := (rSpcUpperSpecLimit_USL - rStatisticalMeanThick_mm) / (3.0 * (rStatisticalStdDevThick_um * 0.001));")
    code.append("        rTempValC := (rStatisticalMeanThick_mm - rSpcLowerSpecLimit_LSL) / (3.0 * (rStatisticalStdDevThick_um * 0.001));")
    code.append("        IF rTempValB < rTempValC THEN")
    code.append("            rStatisticalCpkGauge := rTempValB;")
    code.append("        ELSE")
    code.append("            rStatisticalCpkGauge := rTempValC;")
    code.append("        END_IF;")
    code.append("    END_IF;")
    code.append("END_IF;")
    code.append("")

    # Closing Function Block Declaration
    code.append("END_FUNCTION_BLOCK")
    
    return "\n".join(code)

if __name__ == "__main__":
    content = generate_p8_telemetry()
    print(f"Generated Phase 8 Telemetry: {len(content):,} characters, {len(content.splitlines())} lines.")
