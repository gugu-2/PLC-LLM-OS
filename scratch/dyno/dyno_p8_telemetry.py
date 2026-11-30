#!/usr/bin/env python3
"""
scratch/dyno/dyno_p8_telemetry.py
Generates Phase 7: 32-Bit Telemetry Registers, Industrial Diagnostics & Real-Time SPC / Cpk Calculations for:
FB_Automotive_Powertrain_ColdTest_DynoAcousticFFT
Includes:
- dwStatusWord1..4 bit-packing
- dwAlarmWord1..8 bit-packing
- Real-Time Online Statistical Process Control (SPC) for 8 Production Quality Metrics:
  1. Breakaway Torque [Nm]
  2. Cylinder 1 Compression [bar]
  3. Cylinder 2 Compression [bar]
  4. Cylinder 3 Compression [bar]
  5. Cylinder 4 Compression [bar]
  6. Oil Gallery Peak Pressure [bar]
  7. Acoustic Rod Knock RMS [g]
  8. VVT Cam Phase Tracking Error [deg]
- Online Mean, Variance, Standard Deviation, Cp and Cpk Capability Calculations
"""

def generate_phase7_telemetry():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC       *)")
    lines.append("(* ANSI/ISA-18.2 ALARM WORDS, STATUS REGISTERS & ONLINE STATISTICAL QUALITY CONTROL        *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # Section 7.1: Status Word 1
    lines.append("(* --- SECTION 7.1: TELEMETRY STATUS WORD 1 (SYSTEM SUPERVISION & ACTUATOR FLAGS) --- *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    lines.append("IF bMasterEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    lines.append("IF NOT bEmergencyStopCircuit THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    lines.append("IF bResetSystem THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    lines.append("IF bProductionRunRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    lines.append("IF bEngineNest_Clamped_ChA AND bEngineNest_Clamped_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    lines.append("IF bSplineDrive_Engaged_ChA AND bSplineDrive_Engaged_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    lines.append("IF bAcousticEnclosure_Closed_ChA AND bAcousticEnclosure_Closed_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    lines.append("IF bFlywheelBlastGuard_Locked_ChA AND bFlywheelBlastGuard_Locked_ChB THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    lines.append("dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(diPackML_CurrentState AND 16#0F), 8);")
    lines.append("IF bDyno_InverterEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;")
    lines.append("IF bDyno_STO_Command THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;")
    lines.append("IF bEmergencyBrake_DiscClamp THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;")
    lines.append("IF bPreLube_AuxPump_Run THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;")
    lines.append("IF bCriticalSafetyTrip THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;")
    lines.append("IF bPart_OverallVerdict_Pass THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;")
    lines.append("IF bPart_OverallVerdict_Fail THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF;")
    lines.append("IF bPart_TestComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF;")
    lines.append("IF bDotPeenMarker_Trigger THEN dwStatusWord1 := dwStatusWord1 OR 16#00100000; END_IF;")
    lines.append("IF bOutfeedConveyor_ReleaseRequest THEN dwStatusWord1 := dwStatusWord1 OR 16#00200000; END_IF;")
    lines.append("")

    # Section 7.2: Status Word 2
    lines.append("(* --- SECTION 7.2: TELEMETRY STATUS WORD 2 (2oo3 TMR SENSOR HEALTH & DEGRADATION) --- *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    lines.append("IF bTorque_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;")
    lines.append("IF bTorque_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;")
    lines.append("IF bTorque_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iTorque_DegradationMode AND 16#03), 3);")
    lines.append("IF bAngle_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;")
    lines.append("IF bAngle_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;")
    lines.append("IF bAngle_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iAngle_DegradationMode AND 16#03), 8);")
    lines.append("IF bOil_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;")
    lines.append("IF bOil_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;")
    lines.append("IF bOil_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iOil_DegradationMode AND 16#03), 13);")
    lines.append("IF bSpeed_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF;")
    lines.append("IF bSpeed_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF;")
    lines.append("IF bSpeed_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iSpeed_DegradationMode AND 16#03), 18);")
    lines.append("IF bMAP_ChA_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00100000; END_IF;")
    lines.append("IF bMAP_ChB_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00200000; END_IF;")
    lines.append("IF bMAP_ChC_Fault THEN dwStatusWord2 := dwStatusWord2 OR 16#00400000; END_IF;")
    lines.append("dwStatusWord2 := dwStatusWord2 OR SHL(INT_TO_DWORD(iMAP_DegradationMode AND 16#03), 23);")
    lines.append("")

    # Section 7.3: Status Word 3
    lines.append("(* --- SECTION 7.3: TELEMETRY STATUS WORD 3 (INVERTER & CELL THERMAL STATUS) --- *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    lines.append("IF (rDynoInverter_DC_BusVoltage >= 550.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;")
    lines.append("IF (rDynoInverter_IGBT_Temp <= 95.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;")
    lines.append("IF (rDynoMotor_Stator_Temp <= 140.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;")
    lines.append("IF (rDynoBearing_Vib_RMS <= 4.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;")
    lines.append("IF (rOilSupply_Temperature >= 75.0) AND (rOilSupply_Temperature <= 95.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;")
    lines.append("IF (rOilFilter_DeltaP <= 2.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;")
    lines.append("IF (rCoolant_Supply_Pressure >= 1.2) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;")
    lines.append("")

    # Section 7.4: Status Word 4
    lines.append("(* --- SECTION 7.4: TELEMETRY STATUS WORD 4 (16-STAGE PACKML STEP COMPLETIONS) --- *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("IF bStep_Docking_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;")
    lines.append("IF bStep_SplineEngage_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;")
    lines.append("IF bStep_PreLube_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;")
    lines.append("IF bStep_Breakaway_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;")
    lines.append("IF bStep_Motoring1200_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;")
    lines.append("IF bStep_Compression_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;")
    lines.append("IF bStep_VVTStep_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;")
    lines.append("IF bStep_AcousticKnock_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;")
    lines.append("IF bStep_PowerSweep3000_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000100; END_IF;")
    lines.append("IF bStep_CoastDown_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000200; END_IF;")
    lines.append("IF bStep_ScavengeDrain_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000400; END_IF;")
    lines.append("IF bStep_DriveDecouple_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00000800; END_IF;")
    lines.append("IF bStep_Outfeed_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00001000; END_IF;")
    lines.append("IF bStep_RejectTag_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00002000; END_IF;")
    lines.append("IF bStep_AbortTrip_Done THEN dwStatusWord4 := dwStatusWord4 OR 16#00004000; END_IF;")
    lines.append("")

    # Section 7.5: Alarm Words 1 to 8
    lines.append("(* --- SECTION 7.5: ISA-18.2 TELEMETRY ALARM WORDS (dwAlarmWord1..8) --- *)")
    lines.append("dwAlarmWord1 := 16#00000000; (* Alarms 1..12 Currently Active *)")
    lines.append("dwAlarmWord2 := 16#00000000; (* Alarms 1..12 Latched Unacknowledged *)")
    lines.append("dwAlarmWord3 := 16#00000000; (* Alarms 1..12 Acknowledged *)")
    lines.append("dwAlarmWord4 := 16#00000000; (* Alarms 1..12 Priority >= 3 High *)")
    lines.append("dwAlarmWord5 := 16#00000000; (* Alarms 1..12 Priority = 4 Critical *)")
    for a in range(1, 13):
        mask = f"16#{1 << (a-1):08X}"
        lines.append(f"IF aAlarm_Active[{a}] THEN dwAlarmWord1 := dwAlarmWord1 OR {mask}; END_IF;")
        lines.append(f"IF aAlarm_Latched[{a}] THEN dwAlarmWord2 := dwAlarmWord2 OR {mask}; END_IF;")
        lines.append(f"IF aAlarm_Acked[{a}] THEN dwAlarmWord3 := dwAlarmWord3 OR {mask}; END_IF;")
        lines.append(f"IF aAlarm_Priority[{a}] >= 3 THEN dwAlarmWord4 := dwAlarmWord4 OR {mask}; END_IF;")
        lines.append(f"IF aAlarm_Priority[{a}] = 4 THEN dwAlarmWord5 := dwAlarmWord5 OR {mask}; END_IF;")
    lines.append("")

    lines.append("dwAlarmWord6 := 16#00000000; (* Accelerometer & Sensor Loop IEPE Faults *)")
    lines.append("IF NOT bVibSensorHealth_MainBearing THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;")
    lines.append("IF NOT bVibSensorHealth_IntakeHead THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;")
    lines.append("IF NOT bVibSensorHealth_ExhaustHead THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;")
    lines.append("IF NOT bVibSensorHealth_TimingCover THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;")
    lines.append("IF NOT bCamSensorHealth_Intake THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; END_IF;")
    lines.append("IF NOT bCamSensorHealth_Exhaust THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000020; END_IF;")
    lines.append("")

    lines.append("dwAlarmWord7 := 16#00000000; (* Safety Interlock & Door Guard Trips *)")
    lines.append("IF NOT bSafety_Enclosure_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;")
    lines.append("IF NOT bSafety_Flywheel_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;")
    lines.append("IF NOT bSafety_NestClamp_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;")
    lines.append("IF NOT bSafety_SplineDrive_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; END_IF;")
    lines.append("IF NOT bSafety_EmergencyBrake_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; END_IF;")
    lines.append("IF NOT bSafety_STO_DualOK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000020; END_IF;")
    lines.append("")

    lines.append("dwAlarmWord8 := 16#00000000; (* Statistical Process Capability Cpk Warnings (< 1.33) *)")
    lines.append("IF rSPC_Cpk_Breakaway < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;")
    lines.append("IF rSPC_Cpk_Comp1 < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;")
    lines.append("IF rSPC_Cpk_OilPress < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;")
    lines.append("IF rSPC_Cpk_KnockRMS < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;")
    lines.append("IF rSPC_Cpk_VVTError < 1.33 THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;")
    lines.append("")

    # Section 7.6: Real-Time SPC / Cpk Calculations
    lines.append("(* --- SECTION 7.6: REAL-TIME STATISTICAL PROCESS CONTROL (SPC) & CPK CALCULATION --- *)")
    lines.append("(* Triggered on successful completion of engine test cycle *)")
    lines.append("IF bPart_TestComplete AND (iPackML_PrevState = 13) AND (tStateDwellTimer = T#1MS) THEN")
    lines.append("    (* 1. Push latest measurements into 50-sample circular FIFO buffers *)")
    lines.append("    aSPC_BreakawayTorque[iSPC_BufferPointer] := rMeasured_BreakawayTorque_Nm;")
    lines.append("    aSPC_Compression_Cyl1[iSPC_BufferPointer] := rMeasured_Compression_Cyl1_bar;")
    lines.append("    aSPC_Compression_Cyl2[iSPC_BufferPointer] := rMeasured_Compression_Cyl2_bar;")
    lines.append("    aSPC_Compression_Cyl3[iSPC_BufferPointer] := rMeasured_Compression_Cyl3_bar;")
    lines.append("    aSPC_Compression_Cyl4[iSPC_BufferPointer] := rMeasured_Compression_Cyl4_bar;")
    lines.append("    aSPC_OilGalleryPress[iSPC_BufferPointer]  := rMeasured_OilGalleryPress_Peak;")
    lines.append("    aSPC_Knock_RodBearing[iSPC_BufferPointer] := rMeasured_Knock_RodBearing_g;")
    lines.append("    aSPC_VVT_PhaseError[iSPC_BufferPointer]   := rMeasured_VVT_PhaseError_deg;")
    lines.append("    iSPC_BufferPointer := iSPC_BufferPointer + 1;")
    lines.append("    IF iSPC_BufferPointer > 50 THEN")
    lines.append("        iSPC_BufferPointer := 1;")
    lines.append("    END_IF;")
    lines.append("")

    # Define the 5 critical SPC metrics to compute
    spc_metrics = [
        ("Breakaway", "aSPC_BreakawayTorque", "rSPC_Mean_Breakaway", "rSPC_StdDev_Breakaway", "rSPC_Cpk_Breakaway", 10.0, 45.0),
        ("Comp1",     "aSPC_Compression_Cyl1", "rSPC_Mean_Comp1",     "rSPC_StdDev_Comp1",     "rSPC_Cpk_Comp1",     9.0,  13.5),
        ("OilPress",  "aSPC_OilGalleryPress",  "rSPC_Mean_OilPress",  "rSPC_StdDev_OilPress",  "rSPC_Cpk_OilPress",  3.0,  6.5),
        ("KnockRMS",  "aSPC_Knock_RodBearing", "rSPC_Mean_KnockRMS",  "rSPC_StdDev_KnockRMS",  "rSPC_Cpk_KnockRMS",  0.0,  2.8),
        ("VVTError",  "aSPC_VVT_PhaseError",   "rSPC_Mean_VVTError",  "rSPC_StdDev_VVTError",  "rSPC_Cpk_VVTError",  0.0,  2.5)
    ]

    for tag, buf, mean_v, std_v, cpk_v, lsl, usl in spc_metrics:
        lines.append(f"    (* Metric: {tag} — LSL = {lsl:.2f}, USL = {usl:.2f} *)")
        lines.append(f"    rSPC_RunningSum := 0.0;")
        for k in range(1, 51):
            lines.append(f"    rSPC_RunningSum := rSPC_RunningSum + {buf}[{k}];")
        lines.append(f"    {mean_v} := rSPC_RunningSum / 50.0;")
        lines.append(f"    rSPC_RunningSumSq := 0.0;")
        for k in range(1, 51):
            lines.append(f"    rSPC_Diff := {buf}[{k}] - {mean_v};")
            lines.append(f"    rSPC_RunningSumSq := rSPC_RunningSumSq + (rSPC_Diff * rSPC_Diff);")
        lines.append(f"    rSPC_Variance := rSPC_RunningSumSq / 49.0;")
        lines.append(f"    IF rSPC_Variance > 0.000001 THEN")
        lines.append(f"        {std_v} := SQRT(rSPC_Variance);")
        lines.append(f"    ELSE")
        lines.append(f"        {std_v} := 0.001;")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Cpk Index Calculation: min(USL - Mean, Mean - LSL) / (3 * Sigma) *)")
        if lsl == 0.0:
            lines.append(f"    {cpk_v} := ({usl:.2f} - {mean_v}) / (3.0 * {std_v});")
        else:
            lines.append(f"    IF (({usl:.2f} - {mean_v}) < ({mean_v} - {lsl:.2f})) THEN")
            lines.append(f"        {cpk_v} := ({usl:.2f} - {mean_v}) / (3.0 * {std_v});")
            lines.append(f"    ELSE")
            lines.append(f"        {cpk_v} := ({mean_v} - {lsl:.2f}) / (3.0 * {std_v});")
            lines.append(f"    END_IF;")
        lines.append("")

    lines.append("END_IF;")
    lines.append("")

    # Closing line of FUNCTION_BLOCK
    lines.append("END_FUNCTION_BLOCK")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase7_telemetry()
    print(f"Phase 7 Telemetry generated: {len(content):,} chars, {len(content.splitlines()):,} lines")
