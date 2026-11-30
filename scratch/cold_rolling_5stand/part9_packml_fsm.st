(* ============================================================================================== *)
(* PHASE 8: 17-STAGE DETERMINISTIC PACKML V3.0 / ANSI/ISA-TR88.00.02 FINITE STATE MACHINE        *)
(* Manages mill macro lifecycle, automated threading, weld seam slow-down passage, roll swap,    *)
(* controlled stop profiles, and high-speed emergency abort de-energization.                     *)
(* ============================================================================================== *)

(* --- Update PackML State Dwell Timer --- *)
IF di_PackML_CurrentState = di_PackML_PreviousState THEN
    r_PackML_StateDwellTimer := r_PackML_StateDwellTimer + i_rCycleTimeDelta_Sec;
ELSE
    r_PackML_StateDwellTimer := 0.0;
    di_PackML_InternalSubstep := 0;
    di_PackML_PreviousState := di_PackML_CurrentState;
END_IF;

(* --- Global High-Priority Abort Trigger Evaluation --- *)
IF (b_FastAbortTrigger OR (NOT o_bSafetySystemHealthy) OR i_bCmdAbort) AND
   (di_PackML_CurrentState <> 8) AND (di_PackML_CurrentState <> 9) THEN
    di_PackML_CurrentState := 8; (* Force ABORTING (8) *)
END_IF;

CASE di_PackML_CurrentState OF
    0: (* UNDEFINED: Initial unconfigured power-up state *)
        di_PackML_CurrentState := 9; (* Default to ABORTED on cold start *)

    1: (* CLEARING: Purging faults, resetting hydraulic interlocks *)
        IF r_PackML_StateDwellTimer >= 1.5 THEN
            IF o_bSafetySystemHealthy AND (NOT b_FastAbortTrigger) THEN
                di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            END_IF;
        END_IF;

    2: (* STOPPED: Mill stationary, gaps open, drives disabled *)
        IF i_bCmdReset AND o_bSafetySystemHealthy THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
        END_IF;

    3: (* STARTING: Engaging emulsion headers, pre-setting roll gaps, accelerating to crawl *)
        IF di_PackML_InternalSubstep = 0 THEN
            (* Step 0: Confirm emulsion header pressure *)
            IF i_rEmulsionHeaderPressure >= 6.0 THEN
                di_PackML_InternalSubstep := 1;
            END_IF;
        ELSIF di_PackML_InternalSubstep = 1 THEN
            (* Step 1: Set initial threading gaps and roll bending *)
            o_rStand1_HAGC_ServoCmd_DS := 1850.0;
            o_rStand1_HAGC_ServoCmd_OS := 1850.0;
            o_rStand5_HAGC_ServoCmd_DS := 850.0;
            o_rStand5_HAGC_ServoCmd_OS := 850.0;
            IF r_PackML_StateDwellTimer >= 2.0 THEN
                di_PackML_CurrentState := 6; (* Transition to EXECUTE *)
            END_IF;
        END_IF;

    4: (* IDLE: Systems energized and waiting for operator start command *)
        IF i_bCmdStart AND i_bMillRunCommand AND o_bSafetySystemHealthy THEN
            di_PackML_CurrentState := 3; (* Transition to STARTING *)
        END_IF;

    5: (* SUSPENDED: Upstream uncoiler or downstream recoiler interlock pause *)
        IF i_bMillRunCommand THEN
            di_PackML_CurrentState := 14; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* EXECUTE: Continuous high-speed cold rolling with active AGC, AFC, and tension levelling *)
        IF i_bCmdStop THEN
            di_PackML_CurrentState := 7; (* Transition to STOPPING *)
        ELSIF i_bCmdHold OR b_PackML_WeldSeamPassingActive THEN
            di_PackML_CurrentState := 10; (* Transition to HOLDING *)
        ELSIF i_bNewCoilLoadedTrigger THEN
            di_PackML_CurrentState := 16; (* Transition to COMPLETING *)
        END_IF;

    7: (* STOPPING: Controlled linear deceleration to zero speed *)
        IF i_rStand5_DriveSpeed_RPM <= 2.0 OR r_PackML_StateDwellTimer >= 10.0 THEN
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
        END_IF;

    8: (* ABORTING: De-energize high-speed dump valves (<15 ms), apply mechanical emergency brakes *)
        o_bFastEmergencyGapDumpActive := TRUE;
        o_bSafeTorqueOff_Stand1to5_Active := TRUE;
        IF r_PackML_StateDwellTimer >= 1.0 THEN
            di_PackML_CurrentState := 9; (* Transition to ABORTED *)
        END_IF;

    9: (* ABORTED: Mill completely locked out and safe *)
        o_bFastEmergencyGapDumpActive := TRUE;
        o_bSafeTorqueOff_Stand1to5_Active := TRUE;
        IF i_bCmdReset AND o_bSafetySystemHealthy AND (NOT b_FastAbortTrigger) THEN
            di_PackML_CurrentState := 1; (* Transition to CLEARING *)
        END_IF;

    10: (* HOLDING: Decelerating mill to weld seam crawl velocity (120 m/min) *)
        IF (i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425) <= (r_WeldSeamSlowdownSpeed + 10.0) THEN
            di_PackML_CurrentState := 11; (* Transition to HELD *)
        END_IF;

    11: (* HELD: Tracking weld seam through 5 stands with relaxed AGC gap tolerances *)
        r_PackML_WeldSeamPosTracker := r_PackML_WeldSeamPosTracker + 
            ((i_rStand5_DriveSpeed_RPM * 3.14159 * 0.425 / 60.0) * i_rCycleTimeDelta_Sec);
        IF r_PackML_WeldSeamPosTracker >= r_MillTotalLength_EntryToExit OR i_bCmdUnhold THEN
            r_PackML_WeldSeamPosTracker := 0.0;
            b_PackML_WeldSeamPassingActive := FALSE;
            di_PackML_CurrentState := 12; (* Transition to UNHOLDING *)
        END_IF;

    12: (* UNHOLDING: Re-accelerating mill line speed from crawl back to master run setpoint *)
        IF r_PackML_StateDwellTimer >= 3.0 THEN
            di_PackML_CurrentState := 6; (* Transition back to EXECUTE *)
        END_IF;

    13: (* SUSPENDING: Controlled ramping down to pause state *)
        IF r_PackML_StateDwellTimer >= 2.0 THEN
            di_PackML_CurrentState := 5; (* Transition to SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING: Resuming production from suspended condition *)
        IF r_PackML_StateDwellTimer >= 2.0 THEN
            di_PackML_CurrentState := 6; (* Transition to EXECUTE *)
        END_IF;

    15: (* RESETTING: Performing kiss-roll gap zeroing, tare calibrations, AGC servo self-tests *)
        IF r_PackML_StateDwellTimer >= 2.5 THEN
            di_PackML_CurrentState := 4; (* Transition to IDLE *)
        END_IF;

    16: (* COMPLETING: Tail-out sequence at coil end, strip tail clearing Stand 5 *)
        IF r_PackML_StateDwellTimer >= 4.0 THEN
            di_PackML_CurrentState := 17; (* Transition to COMPLETE *)
        END_IF;

    17: (* COMPLETE: Finished strip coil wound on tension reel, ready for new coil receipt *)
        IF i_bCmdReset OR i_bNewCoilLoadedTrigger THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
        END_IF;

    ELSE
        di_PackML_CurrentState := 9; (* Fallback to ABORTED *)
END_CASE;

o_diPackMLStateCurrent := di_PackML_CurrentState;

