#!/usr/bin/env python3
"""
scratch/spotweld/spotweld_p6_alarms.py
Generates Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis
- Weld Current Deficit (LL, L, H, HH) across Robots 1..4
- Dynamic Resistance High (Contamination) and Low (Secondary Shunt)
- Servo Gun Dynamic Piezo Force Tracking Error Tolerance
- Electrode Cooling Water Temperature and Flow Rate Monitoring
- Cumulative Expulsion Frequency & Electrode Cap Wear Geometry Limits
- Priority Escalation & Bit-Packing into Alarm Words
"""

def generate_alarms_robot(robot_num: int) -> str:
    lines = []
    lines.append(f"    (* -------------------------------------------------------------------------------------------- *)")
    lines.append(f"    (* ROBOT {robot_num}: ANSI/ISA-18.2 PROCESS ALARMS WITH DEADBAND HYSTERESIS & TIMED DEBOUNCE      *)")
    lines.append(f"    (* -------------------------------------------------------------------------------------------- *)")
    
    # 1. Weld Current Alarms
    lines.append(f"    (* 1. Weld Current Tolerance Verification during Active Firing *)")
    lines.append(f"    IF bMFDC_InverterFireGate_R{robot_num} AND (tMasterWeldPulseTimeAccumMs > 40) THEN")
    lines.append(f"        (* Low-Low Current Deficit Trip (LL < 9.00 kA) *)")
    lines.append(f"        IF rVotedCurrent_R{robot_num}_kA < (rAlarmTrip_CurrentDeficit_LL_kA - rAlarmDeadband_Current_kA) THEN")
    lines.append(f"            tAlarmDebounceTimer_CurrentLL := tAlarmDebounceTimer_CurrentLL + 1;")
    lines.append(f"            IF tAlarmDebounceTimer_CurrentLL >= 12 THEN")
    lines.append(f"                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000100; (* Robot {robot_num} Current LL *)")
    lines.append(f"                bStationFaultTripped := TRUE;")
    lines.append(f"            END_IF;")
    lines.append(f"        ELSIF rVotedCurrent_R{robot_num}_kA >= (rAlarmTrip_CurrentDeficit_LL_kA + rAlarmDeadband_Current_kA) THEN")
    lines.append(f"            tAlarmDebounceTimer_CurrentLL := 0;")
    lines.append(f"        END_IF;")
    lines.append("")
    lines.append(f"        (* High-High Current Excess Trip (HH > 14.50 kA) *)")
    lines.append(f"        IF rVotedCurrent_R{robot_num}_kA > (rAlarmTrip_CurrentExcess_HH_kA + rAlarmDeadband_Current_kA) THEN")
    lines.append(f"            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000200; (* Robot {robot_num} Current HH *)")
    lines.append(f"            bStationFaultTripped := TRUE;")
    lines.append(f"        END_IF;")
    lines.append("")
    lines.append(f"        (* Low Current Warning (L < 10.00 kA) *)")
    lines.append(f"        IF rVotedCurrent_R{robot_num}_kA < rAlarmTrip_CurrentDeficit_L_kA THEN")
    lines.append(f"            dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000100;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")

    # 2. Dynamic Resistance Alarms
    lines.append(f"    (* 2. Dynamic Resistance Limits (Contamination vs Secondary Shunt) *)")
    lines.append(f"    IF bMFDC_InverterFireGate_R{robot_num} AND (tMasterWeldPulseTimeAccumMs > 30) THEN")
    lines.append(f"        (* High Resistance Contamination Trip (> 180.0 uOhm) *)")
    lines.append(f"        IF vecX_StateEst_R{robot_num}[7] > (rAlarmTrip_DynamicRes_High_uOhm + rAlarmDeadband_DynamicRes_uOhm) THEN")
    lines.append(f"            tAlarmDebounceTimer_ResHigh := tAlarmDebounceTimer_ResHigh + 1;")
    lines.append(f"            IF tAlarmDebounceTimer_ResHigh >= 15 THEN")
    lines.append(f"                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000400; (* High res trip *)")
    lines.append(f"                bStationFaultTripped := TRUE;")
    lines.append(f"            END_IF;")
    lines.append(f"        ELSIF vecX_StateEst_R{robot_num}[7] <= (rAlarmTrip_DynamicRes_High_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN")
    lines.append(f"            tAlarmDebounceTimer_ResHigh := 0;")
    lines.append(f"        END_IF;")
    lines.append("")
    lines.append(f"        (* Low Resistance Shunt Trip (< 35.0 uOhm) *)")
    lines.append(f"        IF vecX_StateEst_R{robot_num}[7] < (rAlarmTrip_DynamicRes_Low_uOhm - rAlarmDeadband_DynamicRes_uOhm) THEN")
    lines.append(f"            dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00000800; (* Shunt current trip *)")
    lines.append(f"            bStationFaultTripped := TRUE;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")

    # 3. Servo Gun Clamping Force Tracking Error
    lines.append(f"    (* 3. Servo Gun Piezo Clamping Force Closed-Loop Error *)")
    lines.append(f"    IF (nStationActiveState >= 6) AND (nStationActiveState <= 11) THEN")
    lines.append(f"        rTempDiffVal := ABS(rVotedGunForce_R{robot_num}_kN - rServoGunForceDemand_R{robot_num}_kN);")
    lines.append(f"        IF rTempDiffVal > (rAlarmTrip_ForceError_kN + rAlarmDeadband_Force_kN) THEN")
    lines.append(f"            tAlarmDebounceTimer_ForceError := tAlarmDebounceTimer_ForceError + 1;")
    lines.append(f"            IF tAlarmDebounceTimer_ForceError >= 25 THEN")
    lines.append(f"                dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00001000; (* Gun force tracking fail *)")
    lines.append(f"                bStationFaultTripped := TRUE;")
    lines.append(f"            END_IF;")
    lines.append(f"        ELSIF rTempDiffVal <= (rAlarmTrip_ForceError_kN - rAlarmDeadband_Force_kN) THEN")
    lines.append(f"            tAlarmDebounceTimer_ForceError := 0;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")

    # 4. Cooling Water Flow & Temperature
    lines.append(f"    (* 4. Electrode Tip Cooling Circuit Protection *)")
    lines.append(f"    IF rVotedWaterFlow_R{robot_num}_lpm < rAlarmTrip_WaterFlow_LowLow_lpm THEN")
    lines.append(f"        tAlarmDebounceTimer_WaterFlowLL := tAlarmDebounceTimer_WaterFlowLL + 1;")
    lines.append(f"        IF tAlarmDebounceTimer_WaterFlowLL >= 30 THEN")
    lines.append(f"            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000100; (* Low cooling flow trip *)")
    lines.append(f"            bStationFaultTripped := TRUE;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSE")
    lines.append(f"        tAlarmDebounceTimer_WaterFlowLL := 0;")
    lines.append(f"    END_IF;")
    lines.append("")
    return "\n".join(lines)

def generate_phase5_alarms() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)")
    lines.append("(* Trip points: Current LL/L/H/HH, Dynamic Resistance, Gun Force Error, Water Cooling Flow/Temp         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    
    # Robots 1..4 process alarms
    for r_num in range(1, 5):
        lines.append(generate_alarms_robot(r_num))

    # Global Facility Alarms
    lines.append("    (* --- Global Station Facility & Quality Alarms --- *)")
    lines.append("    IF rCoolingWaterReturnTempDegC > rAlarmTrip_WaterTemp_HighHigh_C THEN")
    lines.append("        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000200; (* Water overtemp critical *)")
    lines.append("        bStationFaultTripped := TRUE;")
    lines.append("    ELSIF rCoolingWaterReturnTempDegC > rAlarmTrip_WaterTemp_High_DegC THEN")
    lines.append("        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000200; (* Water temp warning *)")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Tooling Main Air Supply Pressure Trip *)")
    lines.append("    IF rToolingMainAirHeaderPressureBar < 5.00 THEN")
    lines.append("        dwAlarmWord1_ProcessTrips := dwAlarmWord1_ProcessTrips OR 16#00002000; (* Low pneumatic pressure *)")
    lines.append("        bStationFaultTripped := TRUE;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Assembly Cumulative Expulsion Frequency Threshold Check *)")
    lines.append("    IF nExpulsionCountStationTotal >= 5 THEN")
    lines.append("        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000400; (* Excessive expulsion count *)")
    lines.append("    END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase5_alarms()
    print(f"Generated Phase 5 Alarms Block: {len(content):,} characters")
