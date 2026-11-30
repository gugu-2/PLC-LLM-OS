(* =================================================================================================== *)
(* PHASE 7: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)             *)
(* State Transitions, Dwell Timers, Interlocks, Automated Head Threading & Tailout Sequencer           *)
(* =================================================================================================== *)

(* Global SIF Trip Check overrides FSM into ABORTING *)
IF bSIF_EmergencyGapTripActive AND (nPackML_CurrentState <> 14) AND (nPackML_CurrentState <> 15) THEN
    nPackML_CurrentState := 14; (* Transition to ABORTING *)
    fPackML_StateDwellTimer := 0.0;
END_IF;

(* Detect State Entry and Exit Edges *)
bPackML_StateEntryEdge := (nPackML_CurrentState <> nPackML_PreviousState);
IF bPackML_StateEntryEdge THEN
    fPackML_StateDwellTimer := 0.0;
ELSE
    fPackML_StateDwellTimer := fPackML_StateDwellTimer + fCycleTime_dt;
END_IF;

(* Reset PackML High-Level Status Flags *)
bPackML_InExecute   := FALSE;
bPackML_InHolding   := FALSE;
bPackML_InSuspended := FALSE;
bPackML_InAborted   := FALSE;
bCoilCompletionDetected := FALSE;

(* PackML Primary State Machine Evaluation *)
CASE nPackML_CurrentState OF
    1: (* State 1: STOPPED *)
        sPackML_CurrentStateName := 'STOPPED';
        IF bCmdPackML_Reset AND bSIF_SafetySystemHealthy THEN
            nPackML_CurrentState := 17; (* Go to RESETTING *)
        END_IF;

    17: (* State 17: RESETTING *)
        sPackML_CurrentStateName := 'RESETTING';
        IF fPackML_StateDwellTimer >= 2.0 THEN
            nPackML_CurrentState := 3; (* Go to IDLE *)
        END_IF;

    3: (* State 3: IDLE *)
        sPackML_CurrentStateName := 'IDLE';
        IF bCmdPackML_Start AND bSIF_SafetySystemHealthy THEN
            nPackML_CurrentState := 2; (* Go to STARTING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    2: (* State 2: STARTING *)
        sPackML_CurrentStateName := 'STARTING';
        IF fPackML_StateDwellTimer >= 3.0 THEN
            nPackML_CurrentState := 10; (* Go to EXECUTE *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    10: (* State 10: EXECUTE — Active Hot Strip Continuous Rolling *)
        sPackML_CurrentStateName := 'EXECUTE';
        bPackML_InExecute := TRUE;

        (* Stand-by-Stand Hot Metal Bite Occupancy Tracking *)
        arrStandBiteOccupied[1] := (fF1_TotalRollForce_kN > 4500.0) OR bF1_StripPresenceHMD;
        arrStandBiteOccupied[2] := (fF2_TotalRollForce_kN > 4500.0) OR bF2_StripPresenceHMD;
        arrStandBiteOccupied[3] := (fF3_TotalRollForce_kN > 4500.0) OR bF3_StripPresenceHMD;
        arrStandBiteOccupied[4] := (fF4_TotalRollForce_kN > 4500.0) OR bF4_StripPresenceHMD;
        arrStandBiteOccupied[5] := (fF5_TotalRollForce_kN > 4500.0) OR bF5_StripPresenceHMD;
        arrStandBiteOccupied[6] := (fF6_TotalRollForce_kN > 4500.0) OR bF6_StripPresenceHMD;
        arrStandBiteOccupied[7] := (fF7_TotalRollForce_kN > 4500.0) OR bF7_StripPresenceHMD;

        (* Count Active Stands Currently Rolling Steel *)
        nActiveStandsInBiteCount := 0;
        IF arrStandBiteOccupied[1] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[2] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[3] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[4] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[5] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[6] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;
        IF arrStandBiteOccupied[7] THEN nActiveStandsInBiteCount := nActiveStandsInBiteCount + 1; END_IF;

        (* Head Threading & Tailout Transitions *)
        IF bCmdAutoThreadEnable AND (nActiveStandsInBiteCount > 0) AND (nActiveStandsInBiteCount < 7) THEN
            bStripThreadingActive := TRUE;
        ELSE
            bStripThreadingActive := FALSE;
        END_IF;

        IF bCmdAutoTailoutEnable AND (nActiveStandsInBiteCount > 0) AND (nActiveStandsInBiteCount < 7) AND (NOT bEntryBarPresenceDetected) THEN
            bStripTailoutActive := TRUE;
        ELSE
            bStripTailoutActive := FALSE;
        END_IF;

        (* Operator State Change Commands *)
        IF bCmdPackML_Hold THEN
            nPackML_CurrentState := 7; (* Go to HOLDING *)
        ELSIF bCmdPackML_Suspend THEN
            nPackML_CurrentState := 5; (* Go to SUSPENDING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        ELSIF (nActiveStandsInBiteCount = 0) AND (NOT bEntryBarPresenceDetected) AND (fPackML_StateDwellTimer > 15.0) THEN
            nPackML_CurrentState := 11; (* Coil Complete -> Go to COMPLETING *)
        END_IF;

    7: (* State 7: HOLDING *)
        sPackML_CurrentStateName := 'HOLDING';
        bPackML_InHolding := TRUE;
        IF fPackML_StateDwellTimer >= 1.5 THEN
            nPackML_CurrentState := 8; (* Go to HELD *)
        END_IF;

    8: (* State 8: HELD *)
        sPackML_CurrentStateName := 'HELD';
        bPackML_InHolding := TRUE;
        IF bCmdPackML_Unhold THEN
            nPackML_CurrentState := 9; (* Go to UNHOLDING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    9: (* State 9: UNHOLDING *)
        sPackML_CurrentStateName := 'UNHOLDING';
        bPackML_InHolding := TRUE;
        IF fPackML_StateDwellTimer >= 1.5 THEN
            nPackML_CurrentState := 10; (* Return to EXECUTE *)
        END_IF;

    5: (* State 5: SUSPENDING *)
        sPackML_CurrentStateName := 'SUSPENDING';
        bPackML_InSuspended := TRUE;
        IF fPackML_StateDwellTimer >= 1.0 THEN
            nPackML_CurrentState := 4; (* Go to SUSPENDED *)
        END_IF;

    4: (* State 4: SUSPENDED *)
        sPackML_CurrentStateName := 'SUSPENDED';
        bPackML_InSuspended := TRUE;
        IF bCmdPackML_Unsuspend THEN
            nPackML_CurrentState := 6; (* Go to UNSUSPENDING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    6: (* State 6: UNSUSPENDING *)
        sPackML_CurrentStateName := 'UNSUSPENDING';
        bPackML_InSuspended := TRUE;
        IF fPackML_StateDwellTimer >= 1.0 THEN
            nPackML_CurrentState := 10; (* Return to EXECUTE *)
        END_IF;

    11: (* State 11: COMPLETING *)
        sPackML_CurrentStateName := 'COMPLETING';
        bCoilCompletionDetected := TRUE;
        IF fPackML_StateDwellTimer >= 2.0 THEN
            nPackML_CurrentState := 12; (* Go to COMPLETE *)
        END_IF;

    12: (* State 12: COMPLETE *)
        sPackML_CurrentStateName := 'COMPLETE';
        IF bCmdPackML_Reset THEN
            nPackML_CurrentState := 17; (* Go to RESETTING *)
        ELSIF bCmdPackML_Stop THEN
            nPackML_CurrentState := 13; (* Go to STOPPING *)
        END_IF;

    13: (* State 13: STOPPING *)
        sPackML_CurrentStateName := 'STOPPING';
        IF fPackML_StateDwellTimer >= 3.0 THEN
            nPackML_CurrentState := 1; (* Go to STOPPED *)
        END_IF;

    14: (* State 14: ABORTING *)
        sPackML_CurrentStateName := 'ABORTING';
        bPackML_InAborted := TRUE;
        IF fPackML_StateDwellTimer >= 1.0 THEN
            nPackML_CurrentState := 15; (* Go to ABORTED *)
        END_IF;

    15: (* State 15: ABORTED *)
        sPackML_CurrentStateName := 'ABORTED';
        bPackML_InAborted := TRUE;
        IF bCmdPackML_Clear AND (NOT bSIF_EmergencyGapTripActive) THEN
            nPackML_CurrentState := 16; (* Go to CLEARING *)
        END_IF;

    16: (* State 16: CLEARING *)
        sPackML_CurrentStateName := 'CLEARING';
        IF fPackML_StateDwellTimer >= 2.0 THEN
            nPackML_CurrentState := 1; (* Return to STOPPED *)
        END_IF;

    ELSE
        nPackML_CurrentState := 1; (* Safe Fallback to STOPPED *)
END_CASE;

nPackML_PreviousState := nPackML_CurrentState;
