(* ============================================================================================== *)
(* PHASE 9: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT & FIRST-OUT TRIP ENGINE            *)
(* Continuous monitoring of 16 critical process variables against HH, H, L, LL trip points with   *)
(* deadband hysteresis, qualification debounce timers, shelving/suppression, and first-out root  *)
(* cause latching.                                                                               *)
(* ============================================================================================== *)

(* --- 9.1 Ingestion of Continuous Process Channels into Alarm Monitoring Array --- *)
r_Alarm_ProcessValues[1] := o_rExitThickness_Deviation;
r_Alarm_ProcessValues[2] := o_rExitThickness_Deviation;
r_Alarm_ProcessValues[3] := o_rStand1_RollForce_Voted;
r_Alarm_ProcessValues[4] := 0.5 * (i_rStand5_RollForce_DS + i_rStand5_RollForce_OS);
r_Alarm_ProcessValues[5] := i_rInterStandTension_S1S2_Meas;
r_Alarm_ProcessValues[6] := i_rInterStandTension_S2S3_Meas;
r_Alarm_ProcessValues[7] := i_rInterStandTension_S3S4_Meas;
r_Alarm_ProcessValues[8] := o_rTension_S4S5_Voted;
r_Alarm_ProcessValues[9] := o_rFlatness_Residual_RMS;
r_Alarm_ProcessValues[10] := o_rFlatness_Poly_Lambda4_Quartic;
r_Alarm_ProcessValues[11] := o_rHydraulicPressure_Voted;
r_Alarm_ProcessValues[12] := i_rEmulsionHeaderPressure;
r_Alarm_ProcessValues[13] := i_rStand5_ExitStripTemperature;
r_Alarm_ProcessValues[14] := 0.5 * (i_rStand5_WorkRollTemp_DS + i_rStand5_WorkRollTemp_OS);
r_Alarm_ProcessValues[15] := i_rStand5_MotorCurrent_Pct;
r_Alarm_ProcessValues[16] := i_rStand1_MotorCurrent_Pct;

(* --- 9.2 Dynamic Alarm Shelving & State Suppression --- *)
IF i_bModeThreading OR (di_PackML_CurrentState = 3) OR (di_PackML_CurrentState = 2) THEN
    (* Suppress tension and flatness alarms during crawl and threading *)
    b_Alarm_Suppressed[5] := TRUE;
    b_Alarm_Suppressed[6] := TRUE;
    b_Alarm_Suppressed[7] := TRUE;
    b_Alarm_Suppressed[8] := TRUE;
    b_Alarm_Suppressed[9] := TRUE;
    b_Alarm_Suppressed[10] := TRUE;
ELSE
    b_Alarm_Suppressed[5] := FALSE;
    b_Alarm_Suppressed[6] := FALSE;
    b_Alarm_Suppressed[7] := FALSE;
    b_Alarm_Suppressed[8] := FALSE;
    b_Alarm_Suppressed[9] := FALSE;
    b_Alarm_Suppressed[10] := FALSE;
END_IF;

(* --- 9.3 Four-Tier (HH, H, L, LL) Alarm Qualification & Hysteresis Evaluation --- *)
FOR di_LoopIndex_i := 1 TO 16 DO
    IF NOT b_Alarm_Suppressed[di_LoopIndex_i] THEN
        (* High-High Trip Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] >= r_Alarm_TripPoint_HH[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_HH[di_LoopIndex_i] := r_Alarm_DebounceTimer_HH[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_HH[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_HH[di_LoopIndex_i] := TRUE;
                IF di_Alarm_FirstOutIndex = 0 THEN
                    di_Alarm_FirstOutIndex := di_LoopIndex_i; (* Latch First-Out Cause *)
                END_IF;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] < (r_Alarm_TripPoint_HH[di_LoopIndex_i] - r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_HH[di_LoopIndex_i] := 0.0;
            b_Alarm_State_HH[di_LoopIndex_i] := FALSE;
        END_IF;

        (* High Warning Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] >= r_Alarm_TripPoint_H[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_H[di_LoopIndex_i] := r_Alarm_DebounceTimer_H[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_H[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_H[di_LoopIndex_i] := TRUE;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] < (r_Alarm_TripPoint_H[di_LoopIndex_i] - r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_H[di_LoopIndex_i] := 0.0;
            b_Alarm_State_H[di_LoopIndex_i] := FALSE;
        END_IF;

        (* Low Warning Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] <= r_Alarm_TripPoint_L[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_L[di_LoopIndex_i] := r_Alarm_DebounceTimer_L[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_L[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_L[di_LoopIndex_i] := TRUE;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] > (r_Alarm_TripPoint_L[di_LoopIndex_i] + r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_L[di_LoopIndex_i] := 0.0;
            b_Alarm_State_L[di_LoopIndex_i] := FALSE;
        END_IF;

        (* Low-Low Trip Evaluation *)
        IF r_Alarm_ProcessValues[di_LoopIndex_i] <= r_Alarm_TripPoint_LL[di_LoopIndex_i] THEN
            r_Alarm_DebounceTimer_LL[di_LoopIndex_i] := r_Alarm_DebounceTimer_LL[di_LoopIndex_i] + i_rCycleTimeDelta_Sec;
            IF r_Alarm_DebounceTimer_LL[di_LoopIndex_i] >= r_Alarm_DebounceTimeOn[di_LoopIndex_i] THEN
                b_Alarm_State_LL[di_LoopIndex_i] := TRUE;
                IF di_Alarm_FirstOutIndex = 0 THEN
                    di_Alarm_FirstOutIndex := di_LoopIndex_i;
                END_IF;
            END_IF;
        ELSIF r_Alarm_ProcessValues[di_LoopIndex_i] > (r_Alarm_TripPoint_LL[di_LoopIndex_i] + r_Alarm_DeadbandHysteresis[di_LoopIndex_i]) THEN
            r_Alarm_DebounceTimer_LL[di_LoopIndex_i] := 0.0;
            b_Alarm_State_LL[di_LoopIndex_i] := FALSE;
        END_IF;
    END_IF;
END_FOR;

IF i_bCmdReset THEN
    di_Alarm_FirstOutIndex := 0;
END_IF;

(* --- 9.4 Telemetric Bit-Packing of Alarm States into 32-Bit Industrial Registers --- *)
o_dwAlarmWord_HH := 16#00000000;
o_dwAlarmWord_H  := 16#00000000;
o_dwAlarmWord_L  := 16#00000000;
o_dwAlarmWord_LL := 16#00000000;

IF b_Alarm_State_HH[1] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000001; END_IF;
IF b_Alarm_State_H[1]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000001; END_IF;
IF b_Alarm_State_L[1]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000001; END_IF;
IF b_Alarm_State_LL[1] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000001; END_IF;
IF b_Alarm_State_HH[2] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000002; END_IF;
IF b_Alarm_State_H[2]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000002; END_IF;
IF b_Alarm_State_L[2]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000002; END_IF;
IF b_Alarm_State_LL[2] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000002; END_IF;
IF b_Alarm_State_HH[3] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000004; END_IF;
IF b_Alarm_State_H[3]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000004; END_IF;
IF b_Alarm_State_L[3]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000004; END_IF;
IF b_Alarm_State_LL[3] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000004; END_IF;
IF b_Alarm_State_HH[4] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000008; END_IF;
IF b_Alarm_State_H[4]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000008; END_IF;
IF b_Alarm_State_L[4]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000008; END_IF;
IF b_Alarm_State_LL[4] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000008; END_IF;
IF b_Alarm_State_HH[5] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000010; END_IF;
IF b_Alarm_State_H[5]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000010; END_IF;
IF b_Alarm_State_L[5]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000010; END_IF;
IF b_Alarm_State_LL[5] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000010; END_IF;
IF b_Alarm_State_HH[6] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000020; END_IF;
IF b_Alarm_State_H[6]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000020; END_IF;
IF b_Alarm_State_L[6]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000020; END_IF;
IF b_Alarm_State_LL[6] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000020; END_IF;
IF b_Alarm_State_HH[7] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000040; END_IF;
IF b_Alarm_State_H[7]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000040; END_IF;
IF b_Alarm_State_L[7]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000040; END_IF;
IF b_Alarm_State_LL[7] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000040; END_IF;
IF b_Alarm_State_HH[8] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000080; END_IF;
IF b_Alarm_State_H[8]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000080; END_IF;
IF b_Alarm_State_L[8]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000080; END_IF;
IF b_Alarm_State_LL[8] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000080; END_IF;
IF b_Alarm_State_HH[9] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000100; END_IF;
IF b_Alarm_State_H[9]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000100; END_IF;
IF b_Alarm_State_L[9]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000100; END_IF;
IF b_Alarm_State_LL[9] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000100; END_IF;
IF b_Alarm_State_HH[10] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000200; END_IF;
IF b_Alarm_State_H[10]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000200; END_IF;
IF b_Alarm_State_L[10]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000200; END_IF;
IF b_Alarm_State_LL[10] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000200; END_IF;
IF b_Alarm_State_HH[11] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000400; END_IF;
IF b_Alarm_State_H[11]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000400; END_IF;
IF b_Alarm_State_L[11]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000400; END_IF;
IF b_Alarm_State_LL[11] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000400; END_IF;
IF b_Alarm_State_HH[12] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00000800; END_IF;
IF b_Alarm_State_H[12]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00000800; END_IF;
IF b_Alarm_State_L[12]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00000800; END_IF;
IF b_Alarm_State_LL[12] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00000800; END_IF;
IF b_Alarm_State_HH[13] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00001000; END_IF;
IF b_Alarm_State_H[13]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00001000; END_IF;
IF b_Alarm_State_L[13]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00001000; END_IF;
IF b_Alarm_State_LL[13] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00001000; END_IF;
IF b_Alarm_State_HH[14] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00002000; END_IF;
IF b_Alarm_State_H[14]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00002000; END_IF;
IF b_Alarm_State_L[14]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00002000; END_IF;
IF b_Alarm_State_LL[14] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00002000; END_IF;
IF b_Alarm_State_HH[15] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00004000; END_IF;
IF b_Alarm_State_H[15]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00004000; END_IF;
IF b_Alarm_State_L[15]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00004000; END_IF;
IF b_Alarm_State_LL[15] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00004000; END_IF;
IF b_Alarm_State_HH[16] THEN o_dwAlarmWord_HH := o_dwAlarmWord_HH OR 16#00008000; END_IF;
IF b_Alarm_State_H[16]  THEN o_dwAlarmWord_H  := o_dwAlarmWord_H  OR 16#00008000; END_IF;
IF b_Alarm_State_L[16]  THEN o_dwAlarmWord_L  := o_dwAlarmWord_L  OR 16#00008000; END_IF;
IF b_Alarm_State_LL[16] THEN o_dwAlarmWord_LL := o_dwAlarmWord_LL OR 16#00008000; END_IF;

