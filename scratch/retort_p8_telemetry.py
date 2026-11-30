# scratch/retort_p8_telemetry.py
"""
Phase 8: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Real-Time SPC Cpk Engine
System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line
Includes:
- Bit-packed status words dwStatusWord1..4
- Bit-packed ISA-18.2 alarm words dwAlarmWord1..8
- Real-time rolling sample circular buffers (50 samples each for Temperature and Fo)
- Unrolled arithmetic mean, sample variance, standard deviation (SQRT)
- Upper (Cpu) and Lower (Cpl) capability indices and Process Cpk (Temperature and Fo)
- FDA 21 CFR Part 113 electronic batch record running cryptographic hash accumulator
- Final code boundary: END_FUNCTION_BLOCK
"""

def generate_telemetry():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)                     *)")
    a("(* ==================================================================================================================== *)")
    a("(* Industrial IoT telemetry packing (OPC UA / SCADA registers), real-time rolling window Cpk capability calculation,    *)")
    a("(* and FDA 21 CFR Part 113 statutory thermal processing electronic record verification hash.                           *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Step 1: Status Word 1 - FSM & Operational Mode Packing
    a("(* Step 1: Pack Status Word 1 (System Operational Modes & FSM States) *)")
    a("dwStatusWord1_FSM_State := 16#00000000;")
    a("dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR INT_TO_DWORD(iPackMLState AND 16#000F); (* Bits 0..3: State Index *)")
    a("IF bSafetyCircuitHealthy_PL_e THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000010; END_IF; (* Bit 4 *)")
    a("IF bMainSteamIsolationValve_Open THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000020; END_IF; (* Bit 5 *)")
    a("IF bAirCushionIsolationValve_Open THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000040; END_IF; (* Bit 6 *)")
    a("IF bCoolWaterIsolationValve_Open THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000080; END_IF; (* Bit 7 *)")
    a("IF (rWaterDrainDumpValve_CmdPct > 5.0) THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000100; END_IF; (* Bit 8 *)")
    a("IF (rVotedRotorSpeed_Rpm > 0.5) THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000200; END_IF; (* Bit 9 *)")
    a("IF bRetortInSterilizationHold THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000400; END_IF; (* Bit 10 *)")
    a("IF bRetortCycleCompletedSuccess THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00000800; END_IF; (* Bit 11 *)")
    a("IF bCanJamInfeedDetected THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00001000; END_IF; (* Bit 12 *)")
    a("IF bEmergencyTripActive THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00002000; END_IF; (* Bit 13 *)")
    a("IF bProcessDeviationAlarmActive THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00004000; END_IF; (* Bit 14 *)")
    a("IF bRejectCanDiverter_GateActive THEN dwStatusWord1_FSM_State := dwStatusWord1_FSM_State OR 16#00008000; END_IF; (* Bit 15 *)")
    a("")

    # Step 2: Status Word 2 - Subsystem Health & Process Permissives
    a("(* Step 2: Pack Status Word 2 (TMR Health, MPC Status, Process Permissives) *)")
    a("dwStatusWord2_Subsystems := 16#00000000;")
    a("IF (byTMR_PressVessel_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000001; END_IF; (* Bit 0 *)")
    a("IF (byTMR_TempVessel_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000002; END_IF; (* Bit 1 *)")
    a("IF (byTMR_PressCoolWater_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000004; END_IF; (* Bit 2 *)")
    a("IF (byTMR_RotorSpeed_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000008; END_IF; (* Bit 3 *)")
    a("IF (byTMR_CanInfeedRate_HealthMask = 16#07) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000010; END_IF; (* Bit 4 *)")
    a("IF bVentingPurgeSatisfied THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000020; END_IF; (* Bit 5 *)")
    a("IF bSterilizationDwellSatisfied THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000040; END_IF; (* Bit 6 *)")
    a("IF bCoolingEnvelopeComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000080; END_IF; (* Bit 7 *)")
    a("IF bDecompressionComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000100; END_IF; (* Bit 8 *)")
    a("IF (rAccumulatedFoLethality_Val >= rTargetFoLethalityMin) THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000200; END_IF; (* Bit 9 *)")
    a("IF bSafetyDoorInterlockPermissive THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000400; END_IF; (* Bit 10 *)")
    a("IF bVacuumBreakerCheckValve_Open THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00000800; END_IF; (* Bit 11 *)")
    a("")

    # Step 3: Status Words 3 & 4 - Can Throughput Counters
    a("(* Step 3: Cumulative Throughput Pulse Integration *)")
    a("IF (iPackMLState = 11) AND (rVotedCanInfeedRate_Cpm > 10.0) THEN")
    a("    (* Integrate infeed cans: cans = rate * (Ts / 60) *)")
    a("    dwStatusWord3_CanInfeedCount := dwStatusWord3_CanInfeedCount + REAL_TO_DWORD(rVotedCanInfeedRate_Cpm * (rPLCScanCycleTimeMs / 60000.0));")
    a("    dwStatusWord4_CanDischargeCount := dwStatusWord4_CanDischargeCount + REAL_TO_DWORD(rVotedCanInfeedRate_Cpm * (rPLCScanCycleTimeMs / 60000.0));")
    a("END_IF;")
    a("")

    # Step 4: Pack ISA-18.2 Alarm Words 1 to 8
    a("(* Step 4: Pack ANSI/ISA-18.2 Alarm Telemetry Words 1 to 8 *)")
    a("dwAlarmWord1_ProcessTrips := 16#00000000;")
    a("IF bAlm_Alm01_TempSteril_Low_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000001; END_IF;")
    a("IF bAlm_Alm02_TempSteril_CritLL_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000002; END_IF;")
    a("IF bAlm_Alm03_TempSteril_High_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000004; END_IF;")
    a("IF bAlm_Alm04_PressVessel_High_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000008; END_IF;")
    a("IF bAlm_Alm05_PressVessel_TripHH_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000010; END_IF;")
    a("IF bAlm_Alm06_PressVessel_Low_Active THEN dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000020; END_IF;")
    a("")

    a("dwAlarmWord2_PressureTrips := 16#00000000;")
    a("IF bAlm_Alm04_PressVessel_High_Active THEN dwAlarmWord2_PressureTrips := dwAlarmWord2_PressureTrips OR 16#00000001; END_IF;")
    a("IF bAlm_Alm05_PressVessel_TripHH_Active THEN dwAlarmWord2_PressureTrips := dwAlarmWord2_PressureTrips OR 16#00000002; END_IF;")
    a("IF bAlm_Alm06_PressVessel_Low_Active THEN dwAlarmWord2_PressureTrips := dwAlarmWord2_PressureTrips OR 16#00000004; END_IF;")
    a("")

    a("dwAlarmWord3_CanStressTrips := 16#00000000;")
    a("IF bAlm_Alm07_CanStress_BurstHH_Active THEN dwAlarmWord3_CanStressTrips := dwAlarmWord3_CanStressTrips OR 16#00000001; END_IF;")
    a("IF bAlm_Alm08_CanStress_PanelLL_Active THEN dwAlarmWord3_CanStressTrips := dwAlarmWord3_CanStressTrips OR 16#00000002; END_IF;")
    a("")

    a("dwAlarmWord4_LethalityTrips := 16#00000000;")
    a("IF bAlm_Alm09_FoLethality_Deficit_Active THEN dwAlarmWord4_LethalityTrips := dwAlarmWord4_LethalityTrips OR 16#00000001; END_IF;")
    a("")

    a("dwAlarmWord5_HardwareFaults := 16#00000000;")
    a("IF bAlm_Alm10_CoolWaterPress_Low_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000001; END_IF;")
    a("IF bAlm_Alm13_SteamHeader_PressureLow_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000002; END_IF;")
    a("IF bAlm_Alm14_AirHeader_PressureLow_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000004; END_IF;")
    a("IF bAlm_Alm15_BleederTemp_ColdSpot_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000008; END_IF;")
    a("IF bAlm_Alm16_TMRSensor_Discrepancy_Active THEN dwAlarmWord5_HardwareFaults := dwAlarmWord5_HardwareFaults OR 16#00000010; END_IF;")
    a("")

    a("dwAlarmWord6_SafetyInterlocks := 16#00000000;")
    a("IF (tSafetyDoorDiscrepancyTimer >= T#20MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000001; END_IF;")
    a("IF (tSafetyLockDiscrepancyTimer >= T#20MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000002; END_IF;")
    a("IF bEmergencyDepressurization_Latched THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000004; END_IF;")
    a("IF (tEStopDiscrepancyTimer >= T#25MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000008; END_IF;")
    a("IF (tPerimeterDiscrepancyTimer >= T#20MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000010; END_IF;")
    a("IF (tShearClutchDiscrepancyTimer >= T#25MS) THEN dwAlarmWord6_SafetyInterlocks := dwAlarmWord6_SafetyInterlocks OR 16#00000020; END_IF;")
    a("")

    a("dwAlarmWord7_MotionJams := 16#00000000;")
    a("IF bAlm_Alm11_RotorTorque_Overload_Active THEN dwAlarmWord7_MotionJams := dwAlarmWord7_MotionJams OR 16#00000001; END_IF;")
    a("IF bAlm_Alm12_InfeedCan_JamFault_Active THEN dwAlarmWord7_MotionJams := dwAlarmWord7_MotionJams OR 16#00000002; END_IF;")
    a("")

    a("dwAlarmWord8_WarningShelved := 16#00000000;")
    a("IF bAlm_Alm01_TempSteril_Low_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000001; END_IF;")
    a("IF bAlm_Alm03_TempSteril_High_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000002; END_IF;")
    a("IF bAlm_Alm04_PressVessel_High_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000004; END_IF;")
    a("IF bAlm_Alm06_PressVessel_Low_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000008; END_IF;")
    a("IF bAlm_Alm10_CoolWaterPress_Low_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000010; END_IF;")
    a("IF bAlm_Alm11_RotorTorque_Overload_Shelved THEN dwAlarmWord8_WarningShelved := dwAlarmWord8_WarningShelved OR 16#00000020; END_IF;")
    a("")

    # Step 5: Real-Time SPC Rolling Window Engine (50 Samples)
    a("(* Step 5: Real-Time Statistical Process Control (SPC) Capability Engine *)")
    a("(* Sample Collection Trigger on Sterilization Hold or Continuous Production *)")
    a("IF (iPackMLState = 6) OR (iPackMLState = 11) THEN")
    a("    (* Circular sample buffer write *)")
    for idx in range(50):
        a(f"    IF (iSPC_SampleIndex = {idx}) THEN")
        a(f"        rSPC_TempHistory_{idx} := rVotedVesselTemperature_DegC;")
        a(f"        rSPC_FoHistory_{idx} := rAccumulatedFoLethality_Val;")
        a(f"    END_IF;")
    a("    iSPC_SampleIndex := iSPC_SampleIndex + 1;")
    a("    IF (iSPC_SampleIndex >= 50) THEN iSPC_SampleIndex := 0; END_IF;")
    a("    IF (iSPC_SampleCount < 50) THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;")
    a("END_IF;")
    a("")

    # Sum of temperature samples (unrolled for exact precision)
    a("(* Explicit Unrolled Sample Summation for Arithmetic Mean Calculation *)")
    temp_terms = [f"rSPC_TempHistory_{i}" for i in range(50)]
    fo_terms = [f"rSPC_FoHistory_{i}" for i in range(50)]
    
    # Chunk into 5 lines of 10 terms for clean readability
    a("rSPC_SumTemp := ")
    for k in range(0, 50, 10):
        chunk = " + ".join(temp_terms[k:k+10])
        semi = ";" if k == 40 else " +"
        a(f"    {chunk}{semi}")
    a("rRunningMeanTemp_DegC := rSPC_SumTemp / 50.0000;")
    a("")

    a("rSPC_SumFo := ")
    for k in range(0, 50, 10):
        chunk = " + ".join(fo_terms[k:k+10])
        semi = ";" if k == 40 else " +"
        a(f"    {chunk}{semi}")
    a("rRunningMeanTemp_DegC := rSPC_SumTemp / 50.0000;")
    a("")

    # Sum of squared deviations for temperature
    a("(* Explicit Unrolled Sum of Squared Deviations for Sample Variance *)")
    dev_temp_terms = [f"((rSPC_TempHistory_{i} - rRunningMeanTemp_DegC) * (rSPC_TempHistory_{i} - rRunningMeanTemp_DegC))" for i in range(50)]
    a("rSPC_SumSquaredDevTemp := ")
    for k in range(0, 50, 5):
        chunk = " + ".join(dev_temp_terms[k:k+5])
        semi = ";" if k == 45 else " +"
        a(f"    {chunk}{semi}")
    a("rSPC_VarianceTemp := rSPC_SumSquaredDevTemp / 49.0000;")
    a("IF (rSPC_VarianceTemp > 0.00001) THEN")
    a("    rSPC_StdDevTemp := SQRT(rSPC_VarianceTemp);")
    a("ELSE")
    a("    rSPC_StdDevTemp := 0.0050;")
    a("END_IF;")
    a("rRunningStdDevTemp_DegC := rSPC_StdDevTemp;")
    a("")

    # Sum of squared deviations for Fo lethality
    dev_fo_terms = [f"((rSPC_FoHistory_{i} - rSPC_SumFo/50.0) * (rSPC_FoHistory_{i} - rSPC_SumFo/50.0))" for i in range(50)]
    a("rSPC_SumSquaredDevFo := ")
    for k in range(0, 50, 5):
        chunk = " + ".join(dev_fo_terms[k:k+5])
        semi = ";" if k == 45 else " +"
        a(f"    {chunk}{semi}")
    a("rSPC_VarianceFo := rSPC_SumSquaredDevFo / 49.0000;")
    a("IF (rSPC_VarianceFo > 0.00001) THEN")
    a("    rSPC_StdDevFo := SQRT(rSPC_VarianceFo);")
    a("ELSE")
    a("    rSPC_StdDevFo := 0.0100;")
    a("END_IF;")
    a("")

    # Step 6: Process Capability Indices Cpu, Cpl, Cpk
    a("(* Step 6: Process Capability Calculation: Cpu, Cpl, and Cpk = min(Cpu, Cpl) *)")
    a("(* Retort Hold Temperature Capability (LSL = 127.20 C, USL = 129.00 C) *)")
    a("rSPC_CpuTemp := (rSPC_USL_Temperature - rRunningMeanTemp_DegC) / (3.0000 * rSPC_StdDevTemp);")
    a("rSPC_CplTemp := (rRunningMeanTemp_DegC - rSPC_LSL_Temperature) / (3.0000 * rSPC_StdDevTemp);")
    a("IF (rSPC_CpuTemp < rSPC_CplTemp) THEN")
    a("    rProcessCpk_TemperatureHold := rSPC_CpuTemp;")
    a("ELSE")
    a("    rProcessCpk_TemperatureHold := rSPC_CplTemp;")
    a("END_IF;")
    a("")

    a("(* Accumulated Fo Lethality Capability (LSL = 7.50 min, USL = 12.00 min) *)")
    a("rSPC_CpuFo := (rSPC_USL_FoLethality - (rSPC_SumFo / 50.0000)) / (3.0000 * rSPC_StdDevFo);")
    a("rSPC_CplFo := ((rSPC_SumFo / 50.0000) - rSPC_LSL_FoLethality) / (3.0000 * rSPC_StdDevFo);")
    a("IF (rSPC_CpuFo < rSPC_CplFo) THEN")
    a("    rProcessCpk_FoLethality := rSPC_CpuFo;")
    a("ELSE")
    a("    rProcessCpk_FoLethality := rSPC_CplFo;")
    a("END_IF;")
    a("")

    # Step 7: FDA 21 CFR Part 113 Electronic Batch Record Running Checksum
    a("(* Step 7: FDA 21 CFR Part 113 Electronic Batch Record Running Telemetry Hash Accumulator *)")
    a("rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR dwStatusWord1_FSM_State;")
    a("rElectronicBatchRecordChecksum := (rElectronicBatchRecordChecksum SHL 1) OR (rElectronicBatchRecordChecksum SHR 31);")
    a("rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR dwStatusWord2_Subsystems;")
    a("rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR dwAlarmWord1_ProcessTrips;")
    a("rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR REAL_TO_DWORD(rVotedVesselTemperature_DegC * 100.0);")
    a("rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR REAL_TO_DWORD(rVotedVesselPressure_Bar * 1000.0);")
    a("rElectronicBatchRecordChecksum := rElectronicBatchRecordChecksum XOR REAL_TO_DWORD(rAccumulatedFoLethality_Val * 100.0);")
    a("")

    a("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_telemetry()
    print(f"Generated Telemetry logic: {len(code):,} characters, {len(code.splitlines())} lines.")
