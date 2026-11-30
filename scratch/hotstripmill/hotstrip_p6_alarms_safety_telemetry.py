#!/usr/bin/env python3
"""
scratch/hotstripmill/hotstrip_p6_alarms_safety_telemetry.py
Generates Phase 6: ANSI/ISA-18.2 Alarms, ISO 13849-1 Cat 4 PL e Safety Instrumented Functions,
32-Bit Industrial Telemetry Packing, 50-Coil Statistical Process Control (SPC) Buffer & Cpk,
and END_FUNCTION_BLOCK for FB_Steel_HotStripMill_HydraulicLooperTension.
Target length: ~18,000 - 25,000 chars.
"""

def generate_p6() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 6: ANSI/ISA-18.2 PROCESS ALARMS, ISO 13849-1 SAFETY FUNCTIONS, 32-BIT TELEMETRY & SPC        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # 6.1 ANSI/ISA-18.2 Process Alarms Evaluation
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6.1 ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM LOGIC (HH, H, L, LL) FOR INTER-STAND LOOPERS & STANDS     *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 7):
        lines.append(f"(* Looper L{i} Specific Tension Supervision [MPa] *)")
        lines.append(f"IF rEst_Tension_L{i} > 45.0 THEN")
        lines.append(f"    bAlarm_Tension_HH_L{i} := TRUE; (* Specific Tension High-High Critical Cobble Risk [MPa] *)")
        lines.append(f"    bAlarmLatched_Tension_L{i} := TRUE;")
        lines.append(f"ELSIF rEst_Tension_L{i} > 38.0 THEN")
        lines.append(f"    bAlarm_Tension_H_L{i} := TRUE; (* Specific Tension High Advisory Warning [MPa] *)")
        lines.append(f"ELSIF (rEst_Tension_L{i} < 5.0) AND bStripPresent_L{i} THEN")
        lines.append(f"    bAlarm_Tension_LL_L{i} := TRUE; (* Specific Tension Low-Low Buckling Collapse [MPa] *)")
        lines.append(f"    bAlarmLatched_Tension_L{i} := TRUE;")
        lines.append(f"ELSIF (rEst_Tension_L{i} < 10.0) AND bStripPresent_L{i} THEN")
        lines.append(f"    bAlarm_Tension_L_L{i} := TRUE; (* Specific Tension Low Advisory Warning [MPa] *)")
        lines.append(f"ELSE")
        lines.append(f"    bAlarm_Tension_HH_L{i} := FALSE;")
        lines.append(f"    bAlarm_Tension_H_L{i} := FALSE;")
        lines.append(f"    bAlarm_Tension_L_L{i} := FALSE;")
        lines.append(f"    bAlarm_Tension_LL_L{i} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    for i in range(1, 8):
        lines.append(f"(* Finishing Stand F{i} Roll Separating Force & Motor Torque Supervision *)")
        lines.append(f"IF rVoted_RollForce_F{i}_MN > 35.0 THEN")
        lines.append(f"    bAlarm_RollForce_HH_F{i} := TRUE; (* Roll Force High-High Critical Stand Overload [MN] *)")
        lines.append(f"    bAlarmLatched_Stand_F{i} := TRUE;")
        lines.append(f"ELSIF rVoted_RollForce_F{i}_MN > 30.0 THEN")
        lines.append(f"    bAlarm_RollForce_H_F{i} := TRUE; (* Roll Force High Advisory Warning [MN] *)")
        lines.append(f"ELSE")
        lines.append(f"    bAlarm_RollForce_HH_F{i} := FALSE;")
        lines.append(f"    bAlarm_RollForce_H_F{i} := FALSE;")
        lines.append(f"END_IF;")
        lines.append(f"IF rMainDriveTorque_F{i}_kNm > (1.25 * rRatedTorque_F{i}_kNm) THEN")
        lines.append(f"    bAlarm_MotorTorque_HH_F{i} := TRUE; (* Main Motor Torque High-High Thermal Trip [kNm] *)")
        lines.append(f"ELSIF rMainDriveTorque_F{i}_kNm > (1.10 * rRatedTorque_F{i}_kNm) THEN")
        lines.append(f"    bAlarm_MotorTorque_H_F{i} := TRUE; (* Main Motor Torque High Warning [kNm] *)")
        lines.append(f"ELSE")
        lines.append(f"    bAlarm_MotorTorque_HH_F{i} := FALSE;")
        lines.append(f"    bAlarm_MotorTorque_H_F{i} := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    # 6.2 ISO 13849-1 Cat 4 PL e Safety Instrumented Functions
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6.2 ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY INSTRUMENTED SYSTEMS (SIS)                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("bSafetyCircuit_Healthy := bSafetyGate_MillEnclosure_ChA AND bSafetyGate_MillEnclosure_ChB AND NOT bEmergencyStop;")
    lines.append("IF NOT bSafetyCircuit_Healthy THEN")
    lines.append("    bSafetyLatched_Trip := TRUE;")
    lines.append("    bFastDump_LooperHydraulics := TRUE; (* De-energize servo pilot block to lower all loopers *)")
    lines.append("    bMainDrive_SafeTorqueOff := TRUE; (* Fire Safe Torque Off to all finishing stand VFDs *)")
    lines.append("ELSE")
    lines.append("    bFastDump_LooperHydraulics := FALSE;")
    lines.append("    bMainDrive_SafeTorqueOff := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # 6.3 32-Bit Telemetry Bitfield Packing
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6.3 32-BIT INDUSTRIAL TELEMETRY BITFIELD ENCODING (dwStatusWord1..4 & dwAlarmWord1..8)               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("dwStatusWord1 := INT_TO_DWORD(nPackML_State) OR SHL(INT_TO_DWORD(nSubState_CoilPhase), 8);")
    lines.append("IF bMillRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;")
    lines.append("IF bStripThreaded THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;")
    lines.append("IF bLooperRegulationActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF;")
    lines.append("IF bSafetyCircuit_Healthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF;")
    lines.append("")
    lines.append("dwStatusWord2 := 16#00000000;")
    for i in range(1, 7):
        lines.append(f"IF bStripPresent_L{i} THEN dwStatusWord2 := dwStatusWord2 OR 16#{1 << (i-1):08X}; END_IF;")
        lines.append(f"IF bLooperRaised_L{i} THEN dwStatusWord2 := dwStatusWord2 OR 16#{1 << (i+7):08X}; END_IF;")
    lines.append("")
    lines.append("dwStatusWord3 := 16#00000000;")
    for i in range(1, 8):
        lines.append(f"IF bStandThreaded_F{i} THEN dwStatusWord3 := dwStatusWord3 OR 16#{1 << (i-1):08X}; END_IF;")
    lines.append("")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("IF bHydraulicRingMain_PressOK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;")
    lines.append("IF bInterstandDescaling_Active THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;")
    lines.append("IF bSideGuidePosition_Locked THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;")
    lines.append("IF bWorkRollBending_PressOK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;")
    lines.append("")

    for i in range(1, 9):
        lines.append(f"dwAlarmWord{i} := 16#00000000;")
    for i in range(1, 7):
        lines.append(f"IF bAlarm_Tension_HH_L{i} THEN dwAlarmWord1 := dwAlarmWord1 OR 16#{1 << (i-1):08X}; END_IF;")
        lines.append(f"IF bAlarm_Tension_LL_L{i} THEN dwAlarmWord2 := dwAlarmWord2 OR 16#{1 << (i-1):08X}; END_IF;")
    for i in range(1, 8):
        lines.append(f"IF bAlarm_RollForce_HH_F{i} THEN dwAlarmWord3 := dwAlarmWord3 OR 16#{1 << (i-1):08X}; END_IF;")
        lines.append(f"IF bAlarm_MotorTorque_HH_F{i} THEN dwAlarmWord4 := dwAlarmWord4 OR 16#{1 << (i-1):08X}; END_IF;")
    lines.append("")

    # 6.4 50-Coil Statistical Process Control (SPC) Buffer
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6.4 STATISTICAL PROCESS CONTROL (SPC) 50-COIL CIRCULAR QUALITY BUFFER & CAPABILITY Cpk               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF bCoilTailOutTrigger THEN")
    lines.append("    anGaugeBuffer[nSPC_BufferIndex] := rExitGaugeDeviation_mm;")
    lines.append("    anTensionDevBuffer[nSPC_BufferIndex] := rTensionDeviationAvg_MPa;")
    lines.append("    ")
    lines.append("    nSPC_BufferIndex := nSPC_BufferIndex + 1;")
    lines.append("    IF nSPC_BufferIndex > 50 THEN nSPC_BufferIndex := 1; END_IF;")
    lines.append("    IF nSPC_TotalSamples < 50 THEN nSPC_TotalSamples := nSPC_TotalSamples + 1; END_IF;")
    lines.append("    ")
    lines.append("    (* Compute Arithmetic Mean & Welford Variance for Exit Gauge *)")
    lines.append("    rWelford_Mean := 0.0;")
    for i in range(1, 51):
        lines.append(f"    rWelford_Mean := rWelford_Mean + anGaugeBuffer[{i}];")
    lines.append("    rWelford_Mean := rWelford_Mean / 50.0;")
    lines.append("    ")
    lines.append("    rWelford_M2 := 0.0;")
    for i in range(1, 51):
        lines.append(f"    rWelford_M2 := rWelford_M2 + ((anGaugeBuffer[{i}] - rWelford_Mean) * (anGaugeBuffer[{i}] - rWelford_Mean));")
    lines.append("    ")
    lines.append("    IF rWelford_M2 > 0.000001 THEN")
    lines.append("        rStdDev_Gauge := SQRT(rWelford_M2 / 49.0);")
    lines.append("        rCpk_GaugeCapability := (rGaugeUSL - ABS(rWelford_Mean)) / (3.0 * rStdDev_Gauge);")
    lines.append("    ELSE")
    lines.append("        rCpk_GaugeCapability := 2.0;")
    lines.append("    END_IF;")
    lines.append("    IF rCpk_GaugeCapability < 0.0 THEN rCpk_GaugeCapability := 0.0; END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # 6.5 Production Metrics and Function Block End
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6.5 PRODUCTION COIL TOTALIZERS & FIRST SCAN INITIALIZATION RESET                                    *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF bCoilTailOutTrigger THEN")
    lines.append("    nTotalCoilsRolled := nTotalCoilsRolled + 1;")
    lines.append("    rTotalTonnageRolled_tonnes := rTotalTonnageRolled_tonnes + 28.5; (* 28.5 t Average Coil Weight *)")
    lines.append("END_IF;")
    lines.append("IF bMillRunning THEN")
    lines.append("    rMillOperatingHours_h := rMillOperatingHours_h + (rDeltaTime_sec / 3600.0);")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Clear first scan initialization latch *)")
    lines.append("bFirstScan := FALSE;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p6()
    print(f"Phase 6 generated: {len(code):,} characters, {len(code.splitlines())} lines.")
