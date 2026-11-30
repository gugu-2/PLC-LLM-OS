# phase6_alarms.py

def get_phase6():
    return """(* === PHASE 6: ISA-18.2 MULTI-TIER ALARMS & 32-BIT BIT-PACKED STATUS WORDS === *)

(* ---------------------------------------------------------------------------------------------- *)
(* 1. CAVITY PRESSURE MULTI-TIER TRIP & WARNING MONITORING                                        *)
(* ---------------------------------------------------------------------------------------------- *)
(* High-High Trip: Mold Flash & Core Pin Deflection Hazard *)
IF rVotedCavityPress_bar >= rAlarmCavPress_HH_bar THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Cavity Press HH Trip *)
    bError := TRUE;
ELSIF rVotedCavityPress_bar < (rAlarmCavPress_HH_bar - rDeadband_CavPress_bar) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000001;
END_IF;

(* High Warning: Mold Cavity Over-Packing *)
IF rVotedCavityPress_bar >= rAlarmCavPress_H_bar THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Cavity Press H Warning *)
ELSIF rVotedCavityPress_bar < (rAlarmCavPress_H_bar - rDeadband_CavPress_bar) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000002;
END_IF;

(* Low Warning: Underfill / Flow Stagnation Risk during Injection *)
IF (nFSM_State = 3) AND (rFSM_StateTimer_s > 1.20) THEN
    IF rVotedCavityPress_bar <= rAlarmCavPress_L_bar THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Cavity Press L Warning *)
    ELSIF rVotedCavityPress_bar > (rAlarmCavPress_L_bar + rDeadband_CavPress_bar) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000004;
    END_IF;

    (* Low-Low Trip: Severe Short-Shot *)
    IF rVotedCavityPress_bar <= rAlarmCavPress_LL_bar THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Bit 3: Cavity Press LL Trip *)
        bError := TRUE;
    ELSIF rVotedCavityPress_bar > (rAlarmCavPress_LL_bar + rDeadband_CavPress_bar) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000008;
    END_IF;
ELSE
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000004;
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000008;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 2. INJECTION CUSHION POSITION MULTI-TIER MONITORING                                            *)
(* ---------------------------------------------------------------------------------------------- *)
IF (nFSM_State = 6) OR (nFSM_State = 7) THEN
    (* High-High Trip: Excess Melt Reservoir / Obstruction *)
    IF rActualCushion_mm >= rAlarmCushion_HH_mm THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* Bit 4: Cushion HH Trip *)
        bError := TRUE;
    ELSIF rActualCushion_mm < (rAlarmCushion_HH_mm - rDeadband_Cushion_mm) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000010;
    END_IF;

    (* High Warning: Cushion Above Tolerance *)
    IF rActualCushion_mm >= rAlarmCushion_H_mm THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* Bit 5: Cushion H Warning *)
    ELSIF rActualCushion_mm < (rAlarmCushion_H_mm - rDeadband_Cushion_mm) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000020;
    END_IF;

    (* Low Warning: Cushion Below Tolerance *)
    IF rActualCushion_mm <= rAlarmCushion_L_mm THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* Bit 6: Cushion L Warning *)
    ELSIF rActualCushion_mm > (rAlarmCushion_L_mm + rDeadband_Cushion_mm) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000040;
    END_IF;

    (* Low-Low Trip: Screw Bottoming Out / Check-Ring Leakage *)
    IF rActualCushion_mm <= rAlarmCushion_LL_mm THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; (* Bit 7: Cushion LL Trip *)
        bError := TRUE;
    ELSIF rActualCushion_mm > (rAlarmCushion_LL_mm + rDeadband_Cushion_mm) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000080;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 3. HOT RUNNER ZONE TEMPERATURE MULTI-TIER MONITORING                                           *)
(* ---------------------------------------------------------------------------------------------- *)
rTempCalc1 := 0.0; (* Peak positive deviation *)
rTempCalc2 := 0.0; (* Peak negative deviation *)
FOR i_idx := 1 TO 96 DO
    IF arrZoneTempError_degC[i_idx] > rTempCalc1 THEN
        rTempCalc1 := arrZoneTempError_degC[i_idx];
    END_IF;
    IF arrZoneTempError_degC[i_idx] < rTempCalc2 THEN
        rTempCalc2 := arrZoneTempError_degC[i_idx];
    END_IF;
END_FOR;

(* High-High Trip: Acetaldehyde Surge / Thermal Degradation *)
IF rTempCalc1 >= rAlarmHR_TempDev_HH_degC THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* Bit 8: Hot Runner Temp HH Trip *)
    bError := TRUE;
ELSIF rTempCalc1 < (rAlarmHR_TempDev_HH_degC - rDeadband_HR_Temp_degC) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000100;
END_IF;

(* High Warning: Hot Runner Temperature High *)
IF rTempCalc1 >= rAlarmHR_TempDev_H_degC THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; (* Bit 9: Hot Runner Temp H Warning *)
ELSIF rTempCalc1 < (rAlarmHR_TempDev_H_degC - rDeadband_HR_Temp_degC) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000200;
END_IF;

(* Low Warning: Hot Runner Temperature Low *)
IF rTempCalc2 <= rAlarmHR_TempDev_L_degC THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; (* Bit 10: Hot Runner Temp L Warning *)
ELSIF rTempCalc2 > (rAlarmHR_TempDev_L_degC + rDeadband_HR_Temp_degC) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000400;
END_IF;

(* Low-Low Trip: Gate Freeze-Off / Cold Slug Ingestion *)
IF rTempCalc2 <= rAlarmHR_TempDev_LL_degC THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; (* Bit 11: Hot Runner Temp LL Trip *)
    bError := TRUE;
ELSIF rTempCalc2 > (rAlarmHR_TempDev_LL_degC + rDeadband_HR_Temp_degC) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00000800;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 4. TOTAL CYCLE TIME DRIFT MULTI-TIER MONITORING                                                *)
(* ---------------------------------------------------------------------------------------------- *)
IF rActualCycleTime_s > 0.1 THEN
    IF rActualCycleTime_s >= rAlarmCycleTime_HH_s THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; (* Bit 12: Cycle Time HH Trip *)
        bError := TRUE;
    ELSIF rActualCycleTime_s < (rAlarmCycleTime_HH_s - rDeadband_CycleTime_s) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00001000;
    END_IF;

    IF rActualCycleTime_s >= rAlarmCycleTime_H_s THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; (* Bit 13: Cycle Time H Warning *)
    ELSIF rActualCycleTime_s < (rAlarmCycleTime_H_s - rDeadband_CycleTime_s) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00002000;
    END_IF;

    IF rActualCycleTime_s <= rAlarmCycleTime_L_s THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; (* Bit 14: Cycle Time L Warning *)
    ELSIF rActualCycleTime_s > (rAlarmCycleTime_L_s + rDeadband_CycleTime_s) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00004000;
    END_IF;

    IF rActualCycleTime_s <= rAlarmCycleTime_LL_s THEN
        dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; (* Bit 15: Cycle Time LL Trip *)
        bError := TRUE;
    ELSIF rActualCycleTime_s > (rAlarmCycleTime_LL_s + rDeadband_CycleTime_s) THEN
        dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00008000;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 5. MOLD COOLING WATER CIRCUIT FLOW MULTI-TIER MONITORING                                       *)
(* ---------------------------------------------------------------------------------------------- *)
IF rActualMoldWaterFlow_Lmin >= rAlarmWaterFlow_HH_Lmin THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; (* Bit 16: Water Flow HH Trip *)
    bError := TRUE;
ELSIF rActualMoldWaterFlow_Lmin < (rAlarmWaterFlow_HH_Lmin - rDeadband_WaterFlow_Lmin) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00010000;
END_IF;

IF rActualMoldWaterFlow_Lmin >= rAlarmWaterFlow_H_Lmin THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; (* Bit 17: Water Flow H Warning *)
ELSIF rActualMoldWaterFlow_Lmin < (rAlarmWaterFlow_H_Lmin - rDeadband_WaterFlow_Lmin) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00020000;
END_IF;

IF rActualMoldWaterFlow_Lmin <= rAlarmWaterFlow_L_Lmin THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00040000; (* Bit 18: Water Flow L Warning *)
ELSIF rActualMoldWaterFlow_Lmin > (rAlarmWaterFlow_L_Lmin + rDeadband_WaterFlow_Lmin) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00040000;
END_IF;

IF rActualMoldWaterFlow_Lmin <= rAlarmWaterFlow_LL_Lmin THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00080000; (* Bit 19: Water Flow LL Trip *)
    bError := TRUE;
ELSIF rActualMoldWaterFlow_Lmin > (rAlarmWaterFlow_LL_Lmin + rDeadband_WaterFlow_Lmin) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT 16#00080000;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 6. 32-BIT BIT-PACKED STATUS WORD ASSEMBLY                                                      *)
(* ---------------------------------------------------------------------------------------------- *)
dwStatusWord := 16#00000000;

IF bExecute THEN
    dwStatusWord := dwStatusWord OR 16#00000001; (* Bit 0: System Execute Enable *)
END_IF;
IF bBusy THEN
    dwStatusWord := dwStatusWord OR 16#00000002; (* Bit 1: Injection Cycle Active *)
END_IF;
IF nFSM_State = 2 THEN
    dwStatusWord := dwStatusWord OR 16#00000004; (* Bit 2: High Tonnage Lockup Verified *)
END_IF;
IF nFSM_State = 3 THEN
    dwStatusWord := dwStatusWord OR 16#00000008; (* Bit 3: Injection Velocity Phase Active *)
END_IF;
IF bVP_SwitchoverLatched THEN
    dwStatusWord := dwStatusWord OR 16#00000010; (* Bit 4: V/P Transfer Switchover Latched *)
END_IF;
IF nFSM_State = 5 THEN
    dwStatusWord := dwStatusWord OR 16#00000020; (* Bit 5: Pack & Hold Phase Active *)
END_IF;
IF nFSM_State = 6 THEN
    dwStatusWord := dwStatusWord OR 16#00000040; (* Bit 6: Plasticizing Recovery Active *)
END_IF;
IF nFSM_State = 7 THEN
    dwStatusWord := dwStatusWord OR 16#00000080; (* Bit 7: Mold Platen Open Complete *)
END_IF;
IF (nFSM_State = 8) OR (nFSM_State = 9) THEN
    dwStatusWord := dwStatusWord OR 16#00000100; (* Bit 8: Robot EOAT Inside Platen Daylight *)
END_IF;
IF bRobotClearOfMold THEN
    dwStatusWord := dwStatusWord OR 16#00000200; (* Bit 9: Robot Safely Clear of Mold Envelope *)
END_IF;
IF bRobotVacuumValveCmd THEN
    dwStatusWord := dwStatusWord OR 16#00000400; (* Bit 10: Calibration Tube Vacuum Engaged *)
END_IF;
IF bDone THEN
    dwStatusWord := dwStatusWord OR 16#00000800; (* Bit 11: Injection Cycle Done Pulse *)
END_IF;
IF bHotRunnerSoftStartActive THEN
    dwStatusWord := dwStatusWord OR 16#00001000; (* Bit 12: Hot Runner Soft Start Active *)
END_IF;
IF bHotRunnerSoftStartDone THEN
    dwStatusWord := dwStatusWord OR 16#00002000; (* Bit 13: Hot Runner Soft Start Done *)
END_IF;
IF rActualMoldWaterFlow_Lmin >= rMoldWaterFlowMinSP_Lmin THEN
    dwStatusWord := dwStatusWord OR 16#00004000; (* Bit 14: Mold Cooling Water Flow OK *)
END_IF;
IF rActualMoldWaterTemp_degC <= (rMoldWaterTempSP_degC + 2.5) THEN
    dwStatusWord := dwStatusWord OR 16#00008000; (* Bit 15: Mold Chilled Water Temp OK *)
END_IF;
IF nDegradationMode_CavPress = 2 THEN
    dwStatusWord := dwStatusWord OR 16#00010000; (* Bit 16: TMR Cavity Press Duplex Mode *)
END_IF;
IF nDegradationMode_CavPress = 1 THEN
    dwStatusWord := dwStatusWord OR 16#00020000; (* Bit 17: TMR Cavity Press Simplex Mode *)
END_IF;
IF nDegradationMode_HydrPress = 2 THEN
    dwStatusWord := dwStatusWord OR 16#00040000; (* Bit 18: TMR Hydr Press Duplex Mode *)
END_IF;
IF nDegradationMode_HydrPress = 1 THEN
    dwStatusWord := dwStatusWord OR 16#00080000; (* Bit 19: TMR Hydr Press Simplex Mode *)
END_IF;
IF nDegradationMode_ClampStrain = 2 THEN
    dwStatusWord := dwStatusWord OR 16#00100000; (* Bit 20: TMR Clamp Strain Duplex Mode *)
END_IF;
IF nDegradationMode_ClampStrain = 1 THEN
    dwStatusWord := dwStatusWord OR 16#00200000; (* Bit 21: TMR Clamp Strain Simplex Mode *)
END_IF;
IF bMeltLeakDetected OR bMeltLeakOptoSensor THEN
    dwStatusWord := dwStatusWord OR 16#00400000; (* Bit 22: Melt Leak Warning Active *)
END_IF;
IF rEstimatedPreformSkinTemp_degC <= rPreformSkinTempMax_degC THEN
    dwStatusWord := dwStatusWord OR 16#00800000; (* Bit 23: Preform Temperature Verified *)
END_IF;
IF nFSM_State = 3 THEN
    dwStatusWord := dwStatusWord OR 16#01000000; (* Bit 24: MPC PGD Optimization Active *)
END_IF;
IF (u_HorizonPred[1, 1] = u_MaxSat[1]) OR (u_HorizonPred[1, 1] = u_MinSat[1]) THEN
    dwStatusWord := dwStatusWord OR 16#02000000; (* Bit 25: Actuator Slew/Sat Clamping Active *)
END_IF;
IF bEmergencyStop AND bSafetyGateClosed THEN
    dwStatusWord := dwStatusWord OR 16#04000000; (* Bit 26: Safety Circuit Healthy *)
END_IF;
IF nFSM_State = 13 THEN
    dwStatusWord := dwStatusWord OR 16#08000000; (* Bit 27: Melt Leak Abort State Active *)
END_IF;
IF nFSM_State = 14 THEN
    dwStatusWord := dwStatusWord OR 16#10000000; (* Bit 28: Safe Standby State Active *)
END_IF;
IF (rActualCushion_mm >= 3.5) AND (rActualCushion_mm <= 8.5) THEN
    dwStatusWord := dwStatusWord OR 16#20000000; (* Bit 29: Shot Cushion Quality Verified *)
END_IF;
IF (rActualVP_CavityPress_bar >= 360.0) AND (rActualVP_CavityPress_bar <= 410.0) THEN
    dwStatusWord := dwStatusWord OR 16#40000000; (* Bit 30: V/P Switchover Pressure Verified *)
END_IF;
IF NOT bError THEN
    dwStatusWord := dwStatusWord OR 16#80000000; (* Bit 31: System Overall Healthy *)
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* 7. 32-BIT BIT-PACKED SECONDARY ALARM WORD ASSEMBLY                                             *)
(* ---------------------------------------------------------------------------------------------- *)
dwAlarmWord2 := 16#00000000;
FOR i_idx := 1 TO 32 DO
    IF arrZoneAlarmBits[i_idx] THEN
        dwAlarmWord2 := dwAlarmWord2 OR SHL(16#00000001, (i_idx - 1));
    END_IF;
END_FOR;

(* Master Fault Signal Synthesis *)
IF (dwAlarmWord1 <> 16#00000000) OR (dwAlarmWord2 <> 16#00000000) THEN
    bError := TRUE;
END_IF;

END_FUNCTION_BLOCK
"""
