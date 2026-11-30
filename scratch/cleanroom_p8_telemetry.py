# scratch/cleanroom_p8_telemetry.py
"""
Phase 8: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & SPC Metrics
System: Semiconductor Class 1 / ISO 3 Cleanroom Precision Environmental Control System
Includes:
  - dwStatusWord1..4 bit packing
  - dwAlarmWord1..8 bit packing
  - Online Welford Algorithm running mean & standard deviation for Litho Bay Temperature, Pressure, and Humidity
  - Real-time Cpk capability index evaluations
  - END_FUNCTION_BLOCK termination
"""

def generate_telemetry():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                                      *)")
    a("(* ==================================================================================================================== *)")
    a("(* Bit-packed Modbus/TCP, Profinet, and SECS/GEM industrial telemetry words for host supervisory integration:           *)")
    a("(*   - dwStatusWord1: Main operational modes, FSM state, and litho scanner permissives                                  *)")
    a("(*   - dwStatusWord2: 2oo3 TMR sensor health and hardware diagnostic integrity flags                                    *)")
    a("(*   - dwStatusWord3: Actuator commands, fan run feedbacks, and thermal coil status                                     *)")
    a("(*   - dwStatusWord4: AMC chemical filtration, scrubber bypass, and regeneration states                                 *)")
    a("(*   - dwAlarmWord1..8: ANSI/ISA-18.2 Process Trips (HH/LL), Warnings (H/L), TMR trips, and PL e Safety                *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Status Word 1: Main Operation & PackML State
    a("(* Bit-Packing dwStatusWord1: System Modes & Cleanroom Health *)")
    a("dwStatusWord1 := 16#00000000;")
    a("IF bCleanroomReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF; (* Bit 0: Cleanroom Ready *)")
    a("IF bLithoStepperPermissive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF; (* Bit 1: Scanner Permissive *)")
    a("IF bEnvironmentalControlActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF; (* Bit 2: Control Active *)")
    a("IF bMaintenanceActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF; (* Bit 3: Maintenance Setback *)")
    a("IF bSafetyShutdownTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF; (* Bit 4: Safety Trip Asserted *)")
    a("IF bMasterAlarmActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF; (* Bit 5: Active Alarms *)")
    a("IF bFSM_TempLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF; (* Bit 6: Temperature Locked *)")
    a("IF bFSM_HumLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF; (* Bit 7: Humidity Locked *)")
    a("IF bFSM_PressureCascadeLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Overpressure Locked *)")
    a("IF bFSM_VelocityUniformLocked THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Velocity Uniform *)")
    a("IF bFSM_PurgeComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Purge Complete *)")
    a("(* PackML State Index packed into Bits 16..23 *)")
    a("dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(nPackML_State), 16);")
    a("")

    # Status Word 2: TMR Sensor Health
    a("(* Bit-Packing dwStatusWord2: TMR Metrology Health *)")
    a("dwStatusWord2 := 16#00000000;")
    for i in range(1, 6):
        a(f"IF NOT bTMR{i}_Fault_ChA THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, {(i-1)*6 + 0}); END_IF;")
        a(f"IF NOT bTMR{i}_Fault_ChB THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, {(i-1)*6 + 1}); END_IF;")
        a(f"IF NOT bTMR{i}_Fault_ChC THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, {(i-1)*6 + 2}); END_IF;")
        a(f"IF (nTMR{i}_HealthyCount = 3) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, {(i-1)*6 + 3}); END_IF;")
        a(f"IF (nTMR{i}_HealthyCount = 2) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, {(i-1)*6 + 4}); END_IF;")
        a(f"IF (nTMR{i}_HealthyCount = 1) THEN dwStatusWord2 := dwStatusWord2 OR SHL(16#00000001, {(i-1)*6 + 5}); END_IF;")
    a("")

    # Status Word 3: Actuator Health & 8 FFU Groups
    a("(* Bit-Packing dwStatusWord3: Actuators & FFU Running Feedbacks *)")
    a("dwStatusWord3 := 16#00000000;")
    for i in range(1, 9):
        a(f"IF bFFU_Group{i}_RunFeedback THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, {i-1}); END_IF;")
        a(f"IF bFFU_Group{i}_FaultTrip THEN dwStatusWord3 := dwStatusWord3 OR SHL(16#00000001, {i+7}); END_IF;")
    a("IF (rCmd_ChilledWater_PrimaryValve_Pct > 5.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00010000; END_IF;")
    a("IF (rCmd_ElectricReheat_Thyristor_Pct > 5.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00020000; END_IF;")
    a("IF (rCmd_Ultrasonic_Humidifier_Pct > 5.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00040000; END_IF;")
    a("IF (rCmd_MAU_FreshAirDamper_Pct > 20.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00080000; END_IF;")
    a("")

    # Status Word 4: AMC Scrubber & Regeneration
    a("(* Bit-Packing dwStatusWord4: AMC Scrubber Status *)")
    a("dwStatusWord4 := 16#00000000;")
    a("IF (rCmd_AMC_ScrubberBypassDamper_Pct > 10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;")
    a("IF (rCmd_AMC_RegenHeater_Pct > 10.0) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;")
    a("IF bAMC_Breakthrough_Alarm THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;")
    a("IF bScrubberRegenPermissive THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;")
    a("")

    # Alarm Words 1 to 4: ISA-18.2 Tiers
    a("(* Bit-Packing dwAlarmWord1: High-High (HH) Critical Trips *)")
    a("dwAlarmWord1 := 16#00000000;")
    for i in range(1, 13):
        a(f"IF bAlarm_Latched_HH[{i}] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(16#00000001, {i-1}); END_IF;")
    a("")

    a("(* Bit-Packing dwAlarmWord2: High (H) Process Warnings *)")
    a("dwAlarmWord2 := 16#00000000;")
    for i in range(1, 13):
        a(f"IF bAlarm_Latched_H[{i}] THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, {i-1}); END_IF;")
    a("")

    a("(* Bit-Packing dwAlarmWord3: Low (L) Process Warnings *)")
    a("dwAlarmWord3 := 16#00000000;")
    for i in range(1, 13):
        a(f"IF bAlarm_Latched_L[{i}] THEN dwAlarmWord3 := dwAlarmWord3 OR SHL(16#00000001, {i-1}); END_IF;")
    a("")

    a("(* Bit-Packing dwAlarmWord4: Low-Low (LL) Critical Trips *)")
    a("dwAlarmWord4 := 16#00000000;")
    for i in range(1, 13):
        a(f"IF bAlarm_Latched_LL[{i}] THEN dwAlarmWord4 := dwAlarmWord4 OR SHL(16#00000001, {i-1}); END_IF;")
    a("")

    # Alarm Word 5: TMR Discrepancies
    a("(* Bit-Packing dwAlarmWord5: TMR Discrepancy Faults *)")
    a("dwAlarmWord5 := 16#00000000;")
    for i in range(1, 6):
        a(f"IF bTMR{i}_Fault_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, {(i-1)*3 + 0}); END_IF;")
        a(f"IF bTMR{i}_Fault_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, {(i-1)*3 + 1}); END_IF;")
        a(f"IF bTMR{i}_Fault_ChC THEN dwAlarmWord5 := dwAlarmWord5 OR SHL(16#00000001, {(i-1)*3 + 2}); END_IF;")
    a("")

    # Alarm Word 6: ULPA Filter Bank Clogging
    a("(* Bit-Packing dwAlarmWord6: ULPA Filter Differential Pressure Trips *)")
    a("dwAlarmWord6 := 16#00000000;")
    for i in range(1, 9):
        a(f"IF (rDiffPress_ULPA_Bank{i}_Pa >= 250.0) THEN dwAlarmWord6 := dwAlarmWord6 OR SHL(16#00000001, {i-1}); END_IF;")
    a("")

    # Alarm Word 7: FFU Motor Trips
    a("(* Bit-Packing dwAlarmWord7: FFU Group Thermal / Drive Fault Trips *)")
    a("dwAlarmWord7 := 16#00000000;")
    for i in range(1, 9):
        a(f"IF bFFU_Group{i}_FaultTrip THEN dwAlarmWord7 := dwAlarmWord7 OR SHL(16#00000001, {i-1}); END_IF;")
    a("")

    # Alarm Word 8: Safety PL e Trips
    a("(* Bit-Packing dwAlarmWord8: ISO 13849-1 Cat 4 / PL e Safety Circuit Status *)")
    a("dwAlarmWord8 := 16#00000000;")
    a("IF NOT bEmergencyStop_ChA OR NOT bEmergencyStop_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;")
    a("IF bFireAlarm_VESDA_ChA OR bFireAlarm_VESDA_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;")
    a("IF bToxicGas_AsH3_ChA OR bToxicGas_AsH3_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;")
    a("IF bToxicGas_PH3_ChA OR bToxicGas_PH3_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;")
    a("IF bToxicGas_HF_ChA OR bToxicGas_HF_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;")
    a("IF bToxicGas_SiH4_ChA OR bToxicGas_SiH4_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; END_IF;")
    a("IF bDuctRuptureRelief_ChA OR bDuctRuptureRelief_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000040; END_IF;")
    a("IF bAirlockSealBreach_ChA OR bAirlockSealBreach_ChB THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000080; END_IF;")
    a("IF bSafety_ChA_Fault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000100; END_IF;")
    a("IF bSafety_ChB_Fault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000200; END_IF;")
    a("IF bSafety_Tripped_Latched THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000400; END_IF;")
    a("")

    # SPC Welford Algorithm
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* ONLINE WELFORD ALGORITHM FOR REAL-TIME STATISTICAL PROCESS CONTROL (SPC Cpk METRICS)                *)")
    a("(* Real-time estimation of mean, variance, and process capability Cpk without storage buffers:          *)")
    a("(*   delta = x - mean_old                                                                               *)")
    a("(*   mean_new = mean_old + delta / N                                                                    *)")
    a("(*   M2 = M2 + delta * (x - mean_new)                                                                  *)")
    a("(*   variance = M2 / (N - 1), std_dev = SQRT(variance)                                                  *)")
    a("(*   Cpk = MIN( (USL - mean)/(3*std_dev), (mean - LSL)/(3*std_dev) )                                    *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("IF (nPackML_State = 11) THEN (* Accumulate SPC samples only during production run *)")
    a("    nSPC_SampleCount := nSPC_SampleCount + 1;")
    a("    IF (nSPC_SampleCount = 1) THEN")
    a("        rSPC_Temp_Mean_degC := rVoted_BayTemperature_degC;")
    a("        rSPC_Temp_M2 := 0.0;")
    a("        rSPC_Temp_StdDev_degC := 0.001;")
    a("        rSPC_Temp_Cpk := 2.00;")
    a("")
    a("        rSPC_Press_Mean_Pa := rVoted_RoomOverpressure_Pa;")
    a("        rSPC_Press_M2 := 0.0;")
    a("        rSPC_Press_StdDev_Pa := 0.010;")
    a("        rSPC_Press_Cpk := 2.00;")
    a("")
    a("        rSPC_Humidity_Mean_PctRH := rVoted_RelativeHumidity_PctRH;")
    a("        rSPC_Humidity_M2 := 0.0;")
    a("        rSPC_Humidity_StdDev_PctRH := 0.010;")
    a("        rSPC_Humidity_Cpk := 2.00;")
    a("    ELSE")
    a("        (* Temperature Welford Update *)")
    a("        rScratchDiff := rVoted_BayTemperature_degC - rSPC_Temp_Mean_degC;")
    a("        rSPC_Temp_Mean_degC := rSPC_Temp_Mean_degC + (rScratchDiff / DINT_TO_REAL(nSPC_SampleCount));")
    a("        rSPC_Temp_M2 := rSPC_Temp_M2 + (rScratchDiff * (rVoted_BayTemperature_degC - rSPC_Temp_Mean_degC));")
    a("        IF (nSPC_SampleCount > 2) THEN")
    a("            rSPC_Temp_StdDev_degC := SQRT(MAX(0.000001, rSPC_Temp_M2 / DINT_TO_REAL(nSPC_SampleCount - 1)));")
    a("            (* Litho Bay Temp Limits: 21.00 +/- 0.050 deg C -> USL=21.050, LSL=20.950 *)")
    a("            rAccumulator_A := (21.050 - rSPC_Temp_Mean_degC) / (3.0 * rSPC_Temp_StdDev_degC); (* Cpu *)")
    a("            rAccumulator_B := (rSPC_Temp_Mean_degC - 20.950) / (3.0 * rSPC_Temp_StdDev_degC); (* Cpl *)")
    a("            rSPC_Temp_Cpk := MIN(rAccumulator_A, rAccumulator_B);")
    a("        END_IF;")
    a("")
    a("        (* Room Overpressure Welford Update *)")
    a("        rScratchDiff := rVoted_RoomOverpressure_Pa - rSPC_Press_Mean_Pa;")
    a("        rSPC_Press_Mean_Pa := rSPC_Press_Mean_Pa + (rScratchDiff / DINT_TO_REAL(nSPC_SampleCount));")
    a("        rSPC_Press_M2 := rSPC_Press_M2 + (rScratchDiff * (rVoted_RoomOverpressure_Pa - rSPC_Press_Mean_Pa));")
    a("        IF (nSPC_SampleCount > 2) THEN")
    a("            rSPC_Press_StdDev_Pa := SQRT(MAX(0.00001, rSPC_Press_M2 / DINT_TO_REAL(nSPC_SampleCount - 1)));")
    a("            (* Room Pressure Limits: 45.0 +/- 5.0 Pa -> USL=50.0, LSL=40.0 *)")
    a("            rAccumulator_A := (50.0 - rSPC_Press_Mean_Pa) / (3.0 * rSPC_Press_StdDev_Pa);")
    a("            rAccumulator_B := (rSPC_Press_Mean_Pa - 40.0) / (3.0 * rSPC_Press_StdDev_Pa);")
    a("            rSPC_Press_Cpk := MIN(rAccumulator_A, rAccumulator_B);")
    a("        END_IF;")
    a("")
    a("        (* Relative Humidity Welford Update *)")
    a("        rScratchDiff := rVoted_RelativeHumidity_PctRH - rSPC_Humidity_Mean_PctRH;")
    a("        rSPC_Humidity_Mean_PctRH := rSPC_Humidity_Mean_PctRH + (rScratchDiff / DINT_TO_REAL(nSPC_SampleCount));")
    a("        rSPC_Humidity_M2 := rSPC_Humidity_M2 + (rScratchDiff * (rVoted_RelativeHumidity_PctRH - rSPC_Humidity_Mean_PctRH));")
    a("        IF (nSPC_SampleCount > 2) THEN")
    a("            rSPC_Humidity_StdDev_PctRH := SQRT(MAX(0.00001, rSPC_Humidity_M2 / DINT_TO_REAL(nSPC_SampleCount - 1)));")
    a("            (* Relative Humidity Limits: 45.0 +/- 0.50% RH -> USL=45.50, LSL=44.50 *)")
    a("            rAccumulator_A := (45.50 - rSPC_Humidity_Mean_PctRH) / (3.0 * rSPC_Humidity_StdDev_PctRH);")
    a("            rAccumulator_B := (rSPC_Humidity_Mean_PctRH - 44.50) / (3.0 * rSPC_Humidity_StdDev_PctRH);")
    a("            rSPC_Humidity_Cpk := MIN(rAccumulator_A, rAccumulator_B);")
    a("        END_IF;")
    a("    END_IF;")
    a("ELSE")
    a("    (* Reset or hold sample counter during non-production states *)")
    a("    IF (nPackML_State = 0) THEN")
    a("        nSPC_SampleCount := 0;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    a("END_FUNCTION_BLOCK")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_telemetry()
    print(f"Generated cleanroom_p8_telemetry.py with {len(content)} characters and {len(content.splitlines())} lines.")
