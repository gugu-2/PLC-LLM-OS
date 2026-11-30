#!/usr/bin/env python3
"""
scratch/transmission/trans_p8_telemetry.py
Generates Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Status Registers.

Features:
- Bit-packed Status Registers: dwStatusWord1 through dwStatusWord4 (32 bits each)
- Bit-packed Alarm Registers: dwAlarmWord1 through dwAlarmWord8 (32 bits each)
- Real-Time Online Welford Statistical Process Control (SPC) Cpk Calculations:
  1. Synchronizer Shift Engagement Force Cpk (USL = 1.20 kN, LSL = 0.20 kN)
  2. Gear Mesh Acoustic Whine 3H Harmonic Energy Cpk (USL = 3.80 g RMS)
  3. Dynamic Park Lock Static Holding Torque Cpk (LSL = 1450.0 Nm)
"""

def generate_phase7_telemetry():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS        *)")
    lines.append("(* SCADA / MES TELEMETRY REGISTERS (dwStatusWord1..4, dwAlarmWord1..8) & ONLINE WELFORD CPK*)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # --- 7.1: STATUS WORD 1 (Stand Operational Lifecycle & Interlocks) ---
    lines.append("(* --- SECTION 7.1: STATUS REGISTER 1 (CELL LIFECYCLE & PACKML STATE) --- *)")
    lines.append("dwStatusWord1 := 16#00000000;")
    status1_bits = [
        ("bSystemRunning", 0, "System currently in automatic test execution"),
        ("bSystemReady", 1, "Stand ready to receive new transmission"),
        ("bCycleComplete_PASS", 2, "Test completed with 100% PASS criteria"),
        ("bCycleComplete_FAIL", 3, "Test completed with quality/functional FAIL"),
        ("bSafetyInterlockTripped", 4, "Safety SIF emergency interlock tripped"),
        ("bBlastShroud_Closed_ChA", 5, "Blast shroud closed sensor Ch A"),
        ("bBlastShroud_Closed_ChB", 6, "Blast shroud closed sensor Ch B"),
        ("bBlastShroud_ShotPin_Locked_ChA", 7, "Containment shot-pin locked sensor Ch A"),
        ("bBlastShroud_ShotPin_Locked_ChB", 8, "Containment shot-pin locked sensor Ch B"),
        ("bTooling_PalletClamp_Locked", 9, "Pallet hydraulic fixture clamp locked"),
        ("bTooling_InputSpline_Docked", 10, "Input high-speed spline docked"),
        ("bTooling_LeftAxleSpline_Docked", 11, "Dyno 1 Left axle spline docked"),
        ("bTooling_RightAxleSpline_Docked", 12, "Dyno 2 Right axle spline docked"),
        ("bParkPawl_Engaged_Prox", 13, "Park lock pawl engaged inductive prox"),
        ("bParkPawl_Disengaged_Prox", 14, "Park lock pawl disengaged inductive prox"),
        ("bParkLock_RatchetActive", 15, "Dynamic ratchet sound test underway"),
        ("bParkLock_HoldingActive", 16, "Static 1500 Nm holding test underway"),
        ("bSIF_EmergencyDump_Latched", 17, "Dynamic braking emergency dump latched"),
        ("bProductionRunRequest", 18, "SCADA automatic run command active"),
        ("bManualJogRequest", 19, "Maintenance jog mode active"),
        ("bCalibrationModeRequest", 20, "Sensor recalibration mode active")
    ]
    for tag, bit, desc in status1_bits:
        lines.append(f"IF {tag} THEN dwStatusWord1 := dwStatusWord1 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    
    # PackML state encoded into bits 24..28
    lines.append("dwStatusWord1 := dwStatusWord1 OR SHL(DINT_TO_DWORD(ePackML_CurrentState AND 16#1F), 24); (* Bits 24..28: PackML State ID *)")
    lines.append("")

    # --- 7.2: STATUS WORD 2 (Actuator Commands & Solenoids) ---
    lines.append("(* --- SECTION 7.2: STATUS REGISTER 2 (ACTUATORS, MOTORS & SOLENOIDS) --- *)")
    lines.append("dwStatusWord2 := 16#00000000;")
    status2_bits = [
        ("bCmd_InputDyno_Enable", 0, "Input motoring/absorbing dyno inverter enabled"),
        ("bCmd_LeftAxleDyno_Enable", 1, "Left axle load dyno inverter enabled"),
        ("bCmd_RightAxleDyno_Enable", 2, "Right axle load dyno inverter enabled"),
        ("bCmd_RegenBrake_ChopperDump", 3, "Regen braking chopper dynamic dump contactor"),
        ("bCmd_Clutch1_Engage_Solenoid", 4, "Clutch C1 electro-proportional solenoid"),
        ("bCmd_Clutch2_Engage_Solenoid", 5, "Clutch C2 electro-proportional solenoid"),
        ("bCmd_ShiftFork1_DirForward", 6, "Fork 1 Forward solenoid (Gear 1)"),
        ("bCmd_ShiftFork1_DirReverse", 7, "Fork 1 Reverse solenoid (Gear 3)"),
        ("bCmd_ShiftFork2_DirForward", 8, "Fork 2 Forward solenoid (Gear 2)"),
        ("bCmd_ShiftFork2_DirReverse", 9, "Fork 2 Reverse solenoid (Gear 4)"),
        ("bCmd_ShiftFork3_DirForward", 10, "Fork 3 Forward solenoid (Gear 5)"),
        ("bCmd_ShiftFork3_DirReverse", 11, "Fork 3 Reverse solenoid (Gear 7)"),
        ("bCmd_ShiftFork4_DirForward", 12, "Fork 4 Forward solenoid (Gear 6)"),
        ("bCmd_ShiftFork4_DirReverse", 13, "Fork 4 Reverse solenoid (Gear R)"),
        ("bCmd_ParkLock_Actuate_Solenoid", 14, "Park lock pawl actuator solenoid"),
        ("bCmd_OilHeater_Contactor", 15, "Oil conditioning electric heater contactor"),
        ("bCmd_OilScavengePump_Motor", 16, "Oil sump scavenging pump motor contactor"),
        ("bCmd_BlastShroud_ShotPin_Lock", 17, "Blast shroud pneumatic locking shot-pin"),
        ("bCmd_Tooling_PalletClamp_Engage", 18, "Hydraulic pallet clamp cylinder"),
        ("bCmd_Tooling_Splines_Dock", 19, "Spline pneumatic docking drive cylinders"),
        ("bCmd_Tooling_HydraulicCoupler_Dock", 20, "Multi-coupler hydraulic docking cylinder")
    ]
    for tag, bit, desc in status2_bits:
        lines.append(f"IF {tag} THEN dwStatusWord2 := dwStatusWord2 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # --- 7.3: STATUS WORD 3 (2oo3 TMR Voting Health & Degradation) ---
    lines.append("(* --- SECTION 7.3: STATUS REGISTER 3 (2oo3 TMR TRANSDUCER HEALTH MODES) --- *)")
    lines.append("dwStatusWord3 := 16#00000000;")
    lines.append("dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_Speed AND 16#03), 0);       (* Bits 0..1: Speed Resolver Mode *) ")
    lines.append("dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_LeftTorque AND 16#03), 2);  (* Bits 2..3: Left Torque Flange Mode *) ")
    lines.append("dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_RightTorque AND 16#03), 4); (* Bits 4..5: Right Torque Flange Mode *) ")
    lines.append("dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_OilTemp AND 16#03), 6);     (* Bits 6..7: Oil Temp RTD Mode *) ")
    lines.append("dwStatusWord3 := dwStatusWord3 OR SHL(DINT_TO_DWORD(diDegradationMode_MainLine AND 16#03), 8);    (* Bits 8..9: Line Pressure Mode *) ")
    status3_faults = [
        ("bFault_Speed_ChA", 10, "Speed Resolver Ch A discrepancy fault"),
        ("bFault_Speed_ChB", 11, "Speed Resolver Ch B discrepancy fault"),
        ("bFault_Speed_ChC", 12, "Speed Resolver Ch C discrepancy fault"),
        ("bFault_LeftTorque_ChA", 13, "Left Torque Flange Ch A fault"),
        ("bFault_LeftTorque_ChB", 14, "Left Torque Flange Ch B fault"),
        ("bFault_LeftTorque_ChC", 15, "Left Torque Flange Ch C fault"),
        ("bFault_RightTorque_ChA", 16, "Right Torque Flange Ch A fault"),
        ("bFault_RightTorque_ChB", 17, "Right Torque Flange Ch B fault"),
        ("bFault_RightTorque_ChC", 18, "Right Torque Flange Ch C fault"),
        ("bFault_OilTemp_ChA", 19, "Oil Temp RTD Ch A fault"),
        ("bFault_OilTemp_ChB", 20, "Oil Temp RTD Ch B fault"),
        ("bFault_OilTemp_ChC", 21, "Oil Temp RTD Ch C fault"),
        ("bFault_MainLinePress_ChA", 22, "Main Line Pressure Ch A fault"),
        ("bFault_MainLinePress_ChB", 23, "Main Line Pressure Ch B fault"),
        ("bFault_MainLinePress_ChC", 24, "Main Line Pressure Ch C fault")
    ]
    for tag, bit, desc in status3_faults:
        lines.append(f"IF {tag} THEN dwStatusWord3 := dwStatusWord3 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # --- 7.4: STATUS WORD 4 (Gear Synchronizer Test Progress) ---
    lines.append("(* --- SECTION 7.4: STATUS REGISTER 4 (GEAR SYNCHRONIZER TEST PROGRESS) --- *)")
    lines.append("dwStatusWord4 := 16#00000000;")
    lines.append("dwStatusWord4 := dwStatusWord4 OR SHL(DINT_TO_DWORD(diActiveTestingGear AND 16#0F), 0); (* Bits 0..3: Active Testing Gear ID *) ")
    lines.append("dwStatusWord4 := dwStatusWord4 OR SHL(DINT_TO_DWORD(diShiftSequenceIndex AND 16#0F), 4);  (* Bits 4..7: Shift Sequence Step *) ")
    lines.append("")

    # --- 7.5: ALARM WORDS 1 THROUGH 8 ---
    lines.append("(* --- SECTION 7.5: ALARM REGISTERS 1 THROUGH 8 (ISA-18.2 TELEMETRY BITMASKS) --- *)")
    
    # Alarm Word 1: Safety SIF Trips
    lines.append("dwAlarmWord1 := 16#00000000;")
    alm1_bits = [
        ("bSafetyInterlockTripped", 0, "Master safety trip interlock latched"),
        ("bSIF_EmergencyDump_Latched", 1, "Regen braking emergency chopper latched"),
        ("NOT bSIF_DualChannelShroud_OK", 2, "Blast shroud dual-channel cross-fault"),
        ("NOT bSIF_DualChannelShotPin_OK", 3, "Blast shroud shot-pin dual-channel cross-fault"),
        ("NOT bSIF_DualChannelSTO_OK", 4, "Dyno drives Safe Torque Off (STO) missing permit"),
        ("NOT bEmergencyStopCircuit", 5, "Emergency Stop circuit loop tripped"),
        ("bTrip_HighSpeedShroudBreach", 6, "High-speed blast shroud breach trip")
    ]
    for tag, bit, desc in alm1_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord1 := dwAlarmWord1 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 2: Dyno Drive Trips & Tracking Discrepancies
    lines.append("dwAlarmWord2 := 16#00000000;")
    alm2_bits = [
        ("bTrip_TorqueDiscrepancy", 0, "Dyno load torque tracking discrepancy > 50 Nm"),
        ("rVoted_InputShaftSpeed_RPM > 15500.0", 1, "Input shaft dyno extreme overspeed HH"),
        ("rVoted_InputShaftSpeed_RPM > 15200.0", 2, "Input shaft dyno warning overspeed H"),
        ("ABS(rVoted_Dyno1_LeftTorque_Nm) > 2450.0", 3, "Left axle torque flange limit exceeded HH"),
        ("ABS(rVoted_Dyno2_RightTorque_Nm) > 2450.0", 4, "Right axle torque flange limit exceeded HH")
    ]
    for tag, bit, desc in alm2_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord2 := dwAlarmWord2 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 3: Hydraulic Pressure Faults
    lines.append("dwAlarmWord3 := 16#00000000;")
    alm3_bits = [
        ("bTrip_HH_LinePressure", 0, "Main line pressure overpressure HH > 34 bar"),
        ("bWarn_H_LinePressure", 1, "Main line pressure high warning H > 28 bar"),
        ("bWarn_L_LinePressure", 2, "Main line pressure low warning L < 12 bar"),
        ("bTrip_LL_LinePressure", 3, "Main line pressure loss trip LL < 8 bar")
    ]
    for tag, bit, desc in alm3_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord3 := dwAlarmWord3 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 4: Oil Conditioning Faults
    lines.append("dwAlarmWord4 := 16#00000000;")
    alm4_bits = [
        ("bTrip_HH_OilOverheat", 0, "Sump oil temperature overheat HH > 105 C"),
        ("bWarn_H_OilOverheat", 1, "Sump oil temperature high warning H > 95 C"),
        ("bWarn_L_OilUnderTemp", 2, "Sump oil temperature low warning L < 70 C"),
        ("bTrip_LL_OilUnderTemp", 3, "Sump oil temperature under-temp LL < 40 C"),
        ("rOilCond_FilterDiffPress_bar > 3.5", 4, "Duplex oil filter high differential pressure clog"),
        ("rOilCond_FlowRate_lpm < 10.0", 5, "Oil conditioning delivery flow low")
    ]
    for tag, bit, desc in alm4_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord4 := dwAlarmWord4 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 5: Synchronizer Shift Force Faults
    lines.append("dwAlarmWord5 := 16#00000000;")
    alm5_bits = [
        ("bTrip_HH_ShiftForce", 0, "Synchronizer shift force extreme peak HH > 1.50 kN"),
        ("bWarn_H_ShiftForce", 1, "Synchronizer shift force warning H > 1.20 kN"),
        ("rSync_ForceDiscrepancy_kN > 0.45", 2, "Synchronizer observer friction force discrepancy")
    ]
    for tag, bit, desc in alm5_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord5 := dwAlarmWord5 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 6: Acoustic Vibration & Harmonics Faults
    lines.append("dwAlarmWord6 := 16#00000000;")
    alm6_bits = [
        ("bTrip_HH_CasingVibration", 0, "Casing vibration total energy HH > 5.5 g RMS"),
        ("bWarn_H_CasingVibration", 1, "Casing vibration warning H > 4.5 g RMS"),
        ("rObs_GearMesh_Order3_Energy_gRMS > 4.0", 2, "Gear mesh 3H harmonic acoustic whine spike"),
        ("rObs_CasingVib_Kurtosis > 6.5", 3, "Casing vibration kurtosis statistical impact spike")
    ]
    for tag, bit, desc in alm6_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord6 := dwAlarmWord6 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 7: Park Lock Faults
    lines.append("dwAlarmWord7 := 16#00000000;")
    alm7_bits = [
        ("bTrip_ParkLockSlip", 0, "Park pawl slip deflection > 0.50 deg under holding torque"),
        ("rParkLock_PeakToothSlipTorque_Nm > 350.0", 1, "Park lock ratchet excessive slip resistance")
    ]
    for tag, bit, desc in alm7_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord7 := dwAlarmWord7 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # Alarm Word 8: Tooling & Spline Docking Faults
    lines.append("dwAlarmWord8 := 16#00000000;")
    alm8_bits = [
        ("(ePackML_CurrentState = 2) AND (tStateTimeoutTimer > T#8000ms)", 0, "Input spline alignment timeout"),
        ("(ePackML_CurrentState = 1) AND (tStateTimeoutTimer > T#6000ms)", 1, "Tooling pallet clamping timeout")
    ]
    for tag, bit, desc in alm8_bits:
        lines.append(f"IF {tag} THEN dwAlarmWord8 := dwAlarmWord8 OR 16#{1 << bit:08X}; END_IF; (* Bit {bit}: {desc} *)")
    lines.append("")

    # --- 7.6: ONLINE WELFORD STATISTICAL PROCESS CONTROL (SPC Cpk) ---
    lines.append("(* --- SECTION 7.6: REAL-TIME WELFORD STATISTICAL PROCESS CONTROL (SPC Cpk) --- *)")
    lines.append("(* Synchronizer Peak Shift Force SPC Accumulation *)")
    lines.append("IF (ePackML_CurrentState = 7) AND (tStateDwellTimer = T#1ms) THEN")
    lines.append("    diSPC_ShiftForce_SampleCount := diSPC_ShiftForce_SampleCount + 1;")
    lines.append("    rSPC_ShiftForce_M1 := rSPC_ShiftForce_M1 + ((rObs_ShiftFork_PeakForce_kN - rSPC_ShiftForce_M1) / DINT_TO_REAL(diSPC_ShiftForce_SampleCount));")
    lines.append("    IF (diSPC_ShiftForce_SampleCount > 1) THEN")
    lines.append("        rSPC_ShiftForce_M2 := rSPC_ShiftForce_M2 + ((rObs_ShiftFork_PeakForce_kN - rSPC_ShiftForce_M1) *")
    lines.append("                                                    (rObs_ShiftFork_PeakForce_kN - (rSPC_ShiftForce_M1 - ((rObs_ShiftFork_PeakForce_kN - rSPC_ShiftForce_M1) / DINT_TO_REAL(diSPC_ShiftForce_SampleCount)))));")
    lines.append("        rSPC_ShiftForce_Mean_kN := rSPC_ShiftForce_M1;")
    lines.append("        rSPC_ShiftForce_Sigma_kN := SQRT(rSPC_ShiftForce_M2 / DINT_TO_REAL(diSPC_ShiftForce_SampleCount - 1));")
    lines.append("        IF (rSPC_ShiftForce_Sigma_kN > 0.005) THEN")
    lines.append("            rSPC_ShiftForce_Cpk := MIN((1.20 - rSPC_ShiftForce_Mean_kN) / (3.0 * rSPC_ShiftForce_Sigma_kN),")
    lines.append("                                       (rSPC_ShiftForce_Mean_kN - 0.20) / (3.0 * rSPC_ShiftForce_Sigma_kN));")
    lines.append("        ELSE")
    lines.append("            rSPC_ShiftForce_Cpk := 2.0;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Gear Tooth Meshing 3H Acoustic Whine Energy SPC Accumulation *)")
    lines.append("IF (ePackML_CurrentState = 9) AND (tStateDwellTimer = T#1ms) THEN")
    lines.append("    diSPC_Acoustic_SampleCount := diSPC_Acoustic_SampleCount + 1;")
    lines.append("    rSPC_Acoustic_M1 := rSPC_Acoustic_M1 + ((rObs_GearMesh_Order3_Energy_gRMS - rSPC_Acoustic_M1) / DINT_TO_REAL(diSPC_Acoustic_SampleCount));")
    lines.append("    IF (diSPC_Acoustic_SampleCount > 1) THEN")
    lines.append("        rSPC_Acoustic_M2 := rSPC_Acoustic_M2 + ((rObs_GearMesh_Order3_Energy_gRMS - rSPC_Acoustic_M1) *")
    lines.append("                                                (rObs_GearMesh_Order3_Energy_gRMS - (rSPC_Acoustic_M1 - ((rObs_GearMesh_Order3_Energy_gRMS - rSPC_Acoustic_M1) / DINT_TO_REAL(diSPC_Acoustic_SampleCount)))));")
    lines.append("        rSPC_AcousticVib_Mean_g := rSPC_Acoustic_M1;")
    lines.append("        rSPC_AcousticVib_Sigma_g := SQRT(rSPC_Acoustic_M2 / DINT_TO_REAL(diSPC_Acoustic_SampleCount - 1));")
    lines.append("        IF (rSPC_AcousticVib_Sigma_g > 0.01) THEN")
    lines.append("            rSPC_AcousticVib_Cpk := (3.80 - rSPC_AcousticVib_Mean_g) / (3.0 * rSPC_AcousticVib_Sigma_g);")
    lines.append("        ELSE")
    lines.append("            rSPC_AcousticVib_Cpk := 2.0;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Park Lock Static Holding Torque SPC Accumulation *)")
    lines.append("IF (ePackML_CurrentState = 11) AND (tStateDwellTimer = T#3499ms) THEN")
    lines.append("    diSPC_ParkLock_SampleCount := diSPC_ParkLock_SampleCount + 1;")
    lines.append("    rSPC_ParkLock_M1 := rSPC_ParkLock_M1 + ((rObs_ParkLock_HoldingTorque_Nm - rSPC_ParkLock_M1) / DINT_TO_REAL(diSPC_ParkLock_SampleCount));")
    lines.append("    IF (diSPC_ParkLock_SampleCount > 1) THEN")
    lines.append("        rSPC_ParkLock_M2 := rSPC_ParkLock_M2 + ((rObs_ParkLock_HoldingTorque_Nm - rSPC_ParkLock_M1) *")
    lines.append("                                                (rObs_ParkLock_HoldingTorque_Nm - (rSPC_ParkLock_M1 - ((rObs_ParkLock_HoldingTorque_Nm - rSPC_ParkLock_M1) / DINT_TO_REAL(diSPC_ParkLock_SampleCount)))));")
    lines.append("        rSPC_ParkLockTorque_Mean_Nm := rSPC_ParkLock_M1;")
    lines.append("        rSPC_ParkLockTorque_Sigma_Nm := SQRT(rSPC_ParkLock_M2 / DINT_TO_REAL(diSPC_ParkLock_SampleCount - 1));")
    lines.append("        IF (rSPC_ParkLockTorque_Sigma_Nm > 5.0) THEN")
    lines.append("            rSPC_ParkLockTorque_Cpk := (rSPC_ParkLockTorque_Mean_Nm - 1450.0) / (3.0 * rSPC_ParkLockTorque_Sigma_Nm);")
    lines.append("        ELSE")
    lines.append("            rSPC_ParkLockTorque_Cpk := 2.0;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase7_telemetry()
    print(f"trans_p8_telemetry.py generated {len(content)} characters, {len(content.splitlines())} lines.")
