# phase5_fsm.py

def get_phase5():
    return """(* === PHASE 5: 14-STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE (PackML) === *)

(* Accumulate state execution dwell timer *)
rFSM_StateTimer_s := rFSM_StateTimer_s + rDeltaT_Scan_s;
rFSM_TotalCycleTimer_s := rFSM_TotalCycleTimer_s + rDeltaT_Scan_s;

(* Global Melt Leak Abort Check *)
IF (bMeltLeakOptoSensor OR bMeltLeakDetected) AND (nFSM_State <> 13) AND (nFSM_State <> 14) THEN
    nFSM_State := 13; (* Jump immediately to Melt Leak Abort State *)
    rFSM_StateTimer_s := 0.0;
END_IF;

(* Emergency Stop or Safety Gate Interlock Trip *)
IF (NOT bEmergencyStop) OR (NOT bSafetyGateClosed) THEN
    IF (nFSM_State <> 14) THEN
        nFSM_State := 14; (* Safe Standby Park *)
        rFSM_StateTimer_s := 0.0;
        bError := TRUE;
        IF NOT bSafetyGateClosed THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#80000000; (* Bit 31: Safety Gate Opened *)
        END_IF;
    END_IF;
END_IF;

(* Unrolled 14-Stage PackML Finite State Machine *)
CASE nFSM_State OF

    1: (* STAGE 1: MOLD SAFETY CLAMP CLOSE *)
        bBusy := TRUE;
        bDone := FALSE;
        nFSM_StateOut := 1;
        bVP_SwitchoverLatched := FALSE;
        bRobotBlowOffValveCmd := FALSE;

        (* Command proportional clamp valve for controlled low-tonnage mold protection stroke *)
        rClampValveCmd_pct := 38.5;
        rServoValveFlowCmd_pct := 0.0;
        rServoValvePressCmd_bar := 0.0;
        rExtruderMotorSpeedCmd_rpm := 0.0;

        (* Verify robot EOAT is fully clear of platen daylight before closing *)
        IF NOT bRobotClearOfMold THEN
            bError := TRUE;
            dwAlarmWord1 := dwAlarmWord1 OR 16#04000000; (* Bit 26: Robot Interlock Violation *)
            rClampValveCmd_pct := 0.0;
        ELSE
            (* Mold Safety Protection: Detect obstruction between 250 mm and 5 mm *)
            IF (rActualMoldPos_mm <= 250.0) AND (rActualMoldPos_mm > 5.0) THEN
                (* Check for abnormal toggle tonnage spike (obstruction force limit: 120 kN) *)
                IF rVotedClampTonnage_kN > 120.0 THEN
                    bError := TRUE;
                    dwAlarmWord1 := dwAlarmWord1 OR 16#02000000; (* Bit 25: Mold Safety Obstruction Trip *)
                    rClampValveCmd_pct := -50.0; (* Reopen clamp immediately to prevent mold crush *)
                END_IF;
            END_IF;

            (* Stage Transition: Moving platen reached soft touch limit (<= 4.5 mm) *)
            IF (rActualMoldPos_mm <= 4.5) AND (NOT bError) THEN
                rStageDuration_ClampClose_s := rFSM_StateTimer_s;
                rFSM_StateTimer_s := 0.0;
                nFSM_State := 2; (* Advance to High-Tonnage Lockup *)
            ELSIF rFSM_StateTimer_s >= 3.20 THEN
                (* Clamp Close Timeout Fault *)
                bError := TRUE;
                rClampValveCmd_pct := 0.0;
            END_IF;
        END_IF;

    2: (* STAGE 2: HIGH-TONNAGE LOCKUP (5,000 kN) *)
        nFSM_StateOut := 2;
        rClampValveCmd_pct := 92.0; (* Engage main toggle cylinder lockup *)
        rServoValveFlowCmd_pct := 0.0;
        rServoValvePressCmd_bar := 0.0;

        (* Stage Transition: 2oo3 Voted Clamp Force verifies full lockup tonnage *)
        IF (rVotedClampTonnage_kN >= (rMoldClampTonnageSP_kN - 120.0)) AND (rFSM_StateTimer_s >= 0.28) THEN
            rStageDuration_Lockup_s := rFSM_StateTimer_s;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 3; (* Advance to First-Stage Velocity Injection *)
        ELSIF rFSM_StateTimer_s >= 1.20 THEN
            (* Lockup Failure Timeout Fault *)
            bError := TRUE;
            rClampValveCmd_pct := 0.0;
        END_IF;

    3: (* STAGE 3: INJECTION FIRST-STAGE VELOCITY PROFILING *)
        nFSM_StateOut := 3;
        rClampValveCmd_pct := 92.0; (* Maintain high-tonnage lockup *)

        (* Proportional servo valve flow command driven by MPC optimization *)
        rServoValveFlowCmd_pct := u_HorizonPred[1, 1];
        rServoValvePressCmd_bar := 280.0; (* System pressure rail limit *)

        (* High-Speed V/P Transfer Switchover Condition Evaluation *)
        (* Primary condition: 2oo3 Voted Cavity Melt Pressure reaches setpoint *)
        (* Secondary backup condition: Screw linear position reaches safety transfer limit *)
        IF (rVotedCavityPress_bar >= rVP_SwitchoverPressSP_bar) OR
           (rActualScrewPos_mm <= rVP_SwitchoverPosSP_mm) THEN

            (* Latch V/P transfer event metrology *)
            bVP_SwitchoverLatched := TRUE;
            rActualVP_CavityPress_bar := rVotedCavityPress_bar;
            rActualVP_ScrewPos_mm := rActualScrewPos_mm;
            rActualVP_FillTime_s := rFSM_StateTimer_s;
            rStageDuration_Injection_s := rFSM_StateTimer_s;

            rFSM_StateTimer_s := 0.0;
            nFSM_State := 4; (* Advance to Bumpless V/P Transfer Switch *)
        ELSIF rFSM_StateTimer_s >= 3.50 THEN
            (* Injection Maximum Fill Time Limit Fault *)
            bError := TRUE;
            rServoValveFlowCmd_pct := 0.0;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 5;
        END_IF;

    4: (* STAGE 4: CAVITY PRESSURE SWITCHOVER (V/P TRANSFER SWITCH) *)
        nFSM_StateOut := 4;
        rClampValveCmd_pct := 92.0;

        (* Ultra-fast (2.0 ms) bumpless servo valve spool transfer from flow to pressure control *)
        rServoValveFlowCmd_pct := 15.0; (* Restrict forward volumetric flow *)
        rServoValvePressCmd_bar := rPackHoldPressSP_bar;

        (* Instantaneous transfer to Pack/Hold stage on next scan *)
        rFSM_StateTimer_s := 0.0;
        nFSM_State := 5; (* Advance to Dynamic Pack & Hold *)

    5: (* STAGE 5: SECOND-STAGE DYNAMIC PACK AND HOLD *)
        nFSM_StateOut := 5;
        rClampValveCmd_pct := 92.0;

        (* Controlled hydraulic packing pressure decay profile *)
        (* Compensates for PET volumetric shrinkage (~10.5%) as gates freeze off *)
        rTempCalc1 := 0.70 + (0.30 * EXP(-rFSM_StateTimer_s / 0.65));
        rServoValvePressCmd_bar := rPackHoldPressSP_bar * rTempCalc1;
        rServoValveFlowCmd_pct := 8.5; (* Minimal flow ceiling during packing *)

        (* Stage Transition: Pack and hold dwell timer elapsed *)
        IF rFSM_StateTimer_s >= rPackHoldTimeSP_s THEN
            (* Capture final cushion position for quality tracking *)
            rActualCushion_mm := rActualScrewPos_mm;
            rStageDuration_PackHold_s := rFSM_StateTimer_s;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 6; (* Advance to Screw Recovery & Decompression *)
        END_IF;

    6: (* STAGE 6: PLASTICIZING SCREW RECOVERY & DECOMPRESSION *)
        nFSM_StateOut := 6;
        rClampValveCmd_pct := 92.0; (* Clamp remains locked while preforms cool *)
        rServoValveFlowCmd_pct := 0.0;
        rServoValvePressCmd_bar := 0.0;

        (* Check if screw is still accumulating shot size *)
        IF rActualScrewPos_mm < 142.0 THEN
            (* Extruder motor rotates screw to melt and homogenize PET pellets *)
            rExtruderMotorSpeedCmd_rpm := rScrewRecoverySpeedSP_rpm;
            (* Proportional backpressure valve maintains melt density and eliminates air *)
            rExtruderBackpressCmd_bar := rBackpressureSP_bar;
        ELSE
            (* Extruder screw reached shot size: Stop motor *)
            rExtruderMotorSpeedCmd_rpm := 0.0;
            rExtruderBackpressCmd_bar := 0.0;

            (* Execute Suck-Back Decompression Stroke (4.0 mm) *)
            rServoValveFlowCmd_pct := -22.0; (* Hydraulic screw retraction *)

            IF rActualScrewPos_mm >= (142.0 + rDecompressionDistSP_mm) THEN
                rServoValveFlowCmd_pct := 0.0;
                rStageDuration_PlastRecovery_s := rFSM_StateTimer_s;
                rFSM_StateTimer_s := 0.0;
                nFSM_State := 7; (* Advance to Mold Breakaway & Open *)
            END_IF;
        END_IF;

        IF rFSM_StateTimer_s >= 4.80 THEN
            (* Extruder Recovery Timeout Fault *)
            bError := TRUE;
            rExtruderMotorSpeedCmd_rpm := 0.0;
        END_IF;

    7: (* STAGE 7: MOLD BREAKAWAY OPEN *)
        nFSM_StateOut := 7;
        rExtruderMotorSpeedCmd_rpm := 0.0;
        rServoValveFlowCmd_pct := 0.0;

        (* Multi-Stage Mold Opening Velocity Profile *)
        IF rActualMoldPos_mm < 60.0 THEN
            (* High-force breakaway peel stroke *)
            rClampValveCmd_pct := -65.0;
        ELSIF rActualMoldPos_mm < 580.0 THEN
            (* High-speed intermediate opening travel *)
            rClampValveCmd_pct := -95.0;
        ELSE
            (* Soft deceleration into full daylight stop *)
            rClampValveCmd_pct := -25.0;
        END_IF;

        (* Stage Transition: Moving platen reached full open position (>= 675.0 mm) *)
        IF rActualMoldPos_mm >= 675.0 THEN
            rClampValveCmd_pct := 0.0;
            rStageDuration_MoldOpen_s := rFSM_StateTimer_s;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 8; (* Advance to Robot Cooling Plate Entry *)
        ELSIF rFSM_StateTimer_s >= 2.50 THEN
            (* Mold Open Timeout Fault *)
            bError := TRUE;
            rClampValveCmd_pct := 0.0;
        END_IF;

    8: (* STAGE 8: ROBOT 3-STAGE COOLING PLATE ENTRY *)
        nFSM_StateOut := 8;
        rClampValveCmd_pct := 0.0;

        (* Command Robot Take-Out EOAT servo axis into mold platen daylight *)
        rRobotServoPosCmd_mm := 850.0;

        (* Stage Transition: Robot EOAT aligned with mold core pins *)
        IF rActualRobotArmPos_mm >= 845.0 THEN
            rStageDuration_RobotEntry_s := rFSM_StateTimer_s;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 9; (* Advance to Vacuum Preform Transfer *)
        ELSIF rFSM_StateTimer_s >= 1.50 THEN
            (* Robot Entry Timeout Fault *)
            bError := TRUE;
            rRobotServoPosCmd_mm := 0.0;
        END_IF;

    9: (* STAGE 9: VACUUM PREFORM TRANSFER (MOLD CORES TO EOAT) *)
        nFSM_StateOut := 9;
        rRobotServoPosCmd_mm := 850.0;

        (* Energize pneumatic vacuum suction in calibration tubes *)
        bRobotVacuumValveCmd := TRUE;

        (* Actuate pneumatic neck split stripper plate forward to strip preforms off cores *)
        bNeckSplitStripValveCmd := TRUE;

        (* Vacuum pressure verification in cooling tubes *)
        IF (rRobotVacuumSensor_bar <= -0.58) AND (rFSM_StateTimer_s >= 0.38) THEN
            bRobotVacuumSufficient := TRUE;
            rStageDuration_PreformTransfer_s := rFSM_StateTimer_s;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 10; (* Advance to Robot Retract to Clear *)
        ELSIF rFSM_StateTimer_s >= 1.20 THEN
            (* Preform Transfer Vacuum Failure Fault *)
            bError := TRUE;
            dwAlarmWord1 := dwAlarmWord1 OR 16#08000000; (* Bit 27: Vacuum Loss During Transfer *)
            nFSM_State := 10;
        END_IF;

    10: (* STAGE 10: ROBOT RETRACT TO CLEAR INTERLOCK *)
        nFSM_StateOut := 10;
        bRobotVacuumValveCmd := TRUE; (* Maintain vacuum hold on preforms *)
        bNeckSplitStripValveCmd := FALSE; (* Retract neck split stripper plate *)

        (* Command Robot EOAT to retract out of mold platen envelope *)
        rRobotServoPosCmd_mm := 0.0;

        (* Stage Transition: Hardware optical interlock confirms robot is safely outside mold *)
        IF (rActualRobotArmPos_mm <= 5.0) AND bRobotClearOfMold THEN
            rStageDuration_RobotRetract_s := rFSM_StateTimer_s;
            rFSM_StateTimer_s := 0.0;
            nFSM_State := 11; (* Advance to Core Pin Water Chilling & Cycle Overlap *)
        ELSIF rFSM_StateTimer_s >= 1.60 THEN
            (* Robot Retraction Timeout Fault *)
            bError := TRUE;
            dwAlarmWord1 := dwAlarmWord1 OR 16#04000000; (* Bit 26: Robot Interlock Violation *)
        END_IF;

    11: (* STAGE 11: CORE PIN WATER CHILLING & ROTATION OF COOLING STAGES *)
        nFSM_StateOut := 11;
        bRobotVacuumValveCmd := TRUE;

        (* Verify core pin turbulent water cooling circuit *)
        IF rActualMoldWaterFlow_Lmin < rMoldWaterFlowMinSP_Lmin THEN
            bError := TRUE;
            dwAlarmWord1 := dwAlarmWord1 OR 16#10000000; (* Bit 28: Core Pin Chilling Failure *)
        END_IF;

        (* Cycle Overlap: Advance cooling plate stage index (1 -> 2 -> 3 -> 1) *)
        IF nRobotCoolingPlateStage = 1 THEN
            nRobotCoolingPlateStage := 2;
        ELSIF nRobotCoolingPlateStage = 2 THEN
            nRobotCoolingPlateStage := 3;
        ELSE
            nRobotCoolingPlateStage := 1;
        END_IF;

        rFSM_StateTimer_s := 0.0;
        nFSM_State := 12; (* Advance to External Ejection of Finished Preforms *)

    12: (* STAGE 12: EXTERNAL PREFORM EJECTION (STAGE 3 FINISHED PREFORMS) *)
        nFSM_StateOut := 12;

        (* Preforms in Stage 3 calibration sleeves have completed 3 full cycles of intensive chilling *)
        (* Skin temperature is verified below glass transition Tg (< 68.0 deg C) *)
        IF rEstimatedPreformSkinTemp_degC <= rPreformSkinTempMax_degC THEN
            (* Release vacuum on Stage 3 calibration sleeves *)
            bRobotVacuumValveCmd := FALSE;
            (* Fire high-velocity pneumatic blow-off pulse to discharge preforms onto exit conveyor *)
            bRobotBlowOffValveCmd := TRUE;
        ELSE
            (* Hold preforms for additional chilling pulse *)
            bRobotBlowOffValveCmd := FALSE;
        END_IF;

        IF rFSM_StateTimer_s >= 0.35 THEN
            bRobotBlowOffValveCmd := FALSE;
            (* Capture finished total cycle time *)
            rActualCycleTime_s := rFSM_TotalCycleTimer_s;
            rFSM_TotalCycleTimer_s := 0.0;
            rFSM_StateTimer_s := 0.0;
            bDone := TRUE;

            (* Continuous Cycle Loop: Return to Stage 1 (Safety Clamp Close) *)
            IF bExecute AND (NOT bError) THEN
                nFSM_State := 1;
            ELSE
                nFSM_State := 14; (* Park in Standby *)
            END_IF;
        END_IF;

    13: (* STAGE 13: EMERGENCY MELT LEAK DETECTION ABORT *)
        nFSM_StateOut := 13;
        bBusy := FALSE;
        bDone := FALSE;
        bError := TRUE;

        (* Immediate plant protective shutdown *)
        rServoValveFlowCmd_pct := 0.0;
        rServoValvePressCmd_bar := 0.0;
        rClampValveCmd_pct := 0.0;
        rExtruderMotorSpeedCmd_rpm := 0.0;
        rExtruderBackpressCmd_bar := 0.0;
        bRobotVacuumValveCmd := FALSE;
        bRobotBlowOffValveCmd := FALSE;

        (* Switch hot runner heaters to Standby Soak (220 deg C) to prevent PET degradation *)
        FOR i_idx := 1 TO 96 DO
            arrZoneTempSP_degC[i_idx] := 220.0;
        END_FOR;
        rSprueHeaterTemp_degC := 220.0;

        (* Latch Melt Leak Alarm *)
        IF bMeltLeakOptoSensor THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00800000; (* Bit 23: Melt Leak Optical Detected *)
        END_IF;
        IF bMeltLeakDetected THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#01000000; (* Bit 24: Melt Leak Heater Anomaly *)
        END_IF;

    14: (* STAGE 14: THERMAL STANDBY / PURGE / MAINTENANCE SAFE PARK *)
        nFSM_StateOut := 14;
        bBusy := FALSE;
        rServoValveFlowCmd_pct := 0.0;
        rServoValvePressCmd_bar := 0.0;
        rClampValveCmd_pct := 0.0;
        rExtruderMotorSpeedCmd_rpm := 0.0;
        rExtruderBackpressCmd_bar := 0.0;
        bRobotVacuumValveCmd := FALSE;
        bRobotBlowOffValveCmd := FALSE;
        bNeckSplitStripValveCmd := FALSE;

        (* If bExecute is re-asserted and faults cleared, initialize cycle *)
        IF bExecute AND (NOT bError) AND bEmergencyStop AND bSafetyGateClosed THEN
            rFSM_StateTimer_s := 0.0;
            rFSM_TotalCycleTimer_s := 0.0;
            nFSM_State := 1;
        END_IF;

END_CASE;
"""
