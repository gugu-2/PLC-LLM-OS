(* ============================================================================================== *)
(* PHASE 6: 17-STAGE DETERMINISTIC PRODUCTION PackML FINITE STATE MACHINE (ISA-TR88.00.02)      *)
(* Deterministic state execution, dwell timers, transfer feeder interlocking, and stroke timing. *)
(* ============================================================================================== *)

(* Update active state dwell timer *)
r_PackML_StateDwellTimer := r_PackML_StateDwellTimer + r_TaskScanTime_DeltaT;

CASE di_PackML_CurrentState OF

    0: (* UNDEFINED / POWER-UP *)
        s_PackML_StateString := 'UNDEFINED';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE;
        r_SlideServoValveCommand_LF := 0.0;
        r_SlideServoValveCommand_RF := 0.0;
        r_SlideServoValveCommand_LR := 0.0;
        r_SlideServoValveCommand_RR := 0.0;
        IF b_ColdStartInitialized AND b_DualChannelEStopHealthy THEN
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    1: (* CLEARING *)
        s_PackML_StateString := 'CLEARING';
        b_PressInProductionCycle := FALSE;
        (* Purge transfer stations & verify die daylight aperture clear *)
        IF (r_PackML_StateDwellTimer > 2.50) THEN
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    2: (* STOPPED *)
        s_PackML_StateString := 'STOPPED';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE; (* Catchers engaged *)
        r_SlideServoValveCommand_LF := 0.0;
        r_SlideServoValveCommand_RF := 0.0;
        r_SlideServoValveCommand_LR := 0.0;
        r_SlideServoValveCommand_RR := 0.0;
        IF b_PackML_ResetCommand AND b_DualChannelEStopHealthy AND (NOT b_EmergencyAbortActive) THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    3: (* STARTING *)
        s_PackML_StateString := 'STARTING';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := TRUE; (* Hydraulic pilot release *)
        (* Pressurize HPU and confirm main header pressure > 180 bar *)
        IF (r_HydraulicMainLinePressure > 180.0) AND (r_PackML_StateDwellTimer > 1.50) THEN
            di_PackML_CurrentState := 4; (* Transition to IDLE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    4: (* IDLE *)
        s_PackML_StateString := 'IDLE';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := TRUE;
        b_PressAtTopDeadCenter := (r_SlideLinearEncoderPos_TMR_ChA >= (r_RecipeTopDeadCenter_TDC - 5.0));
        IF b_CycleStartCommand AND b_PressAtTopDeadCenter AND b_TransferFeederInSynchrony AND (NOT b_EmergencyAbortActive) THEN
            di_PackML_CurrentState := 6; (* Transition to EXECUTE *)
            r_PackML_StateDwellTimer := 0.0;
            r_CycleTimerCurrentStroke := 0.0;
        END_IF;

    5: (* SUSPENDED *)
        s_PackML_StateString := 'SUSPENDED';
        b_PressInProductionCycle := FALSE;
        (* Press ram paused at TDC awaiting downstream line unblock *)
        IF b_SystemEnable AND (NOT b_FilterDifferentialPressureHigh) THEN
            di_PackML_CurrentState := 14; (* Transition to UNSUSPENDING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    6: (* EXECUTE — CONTINUOUS HIGH-SPEED TRANSFER STAMPING *)
        s_PackML_StateString := 'EXECUTE';
        b_PressInProductionCycle := TRUE;
        r_CycleTimerCurrentStroke := r_CycleTimerCurrentStroke + r_TaskScanTime_DeltaT;

        (* Stroke position milestones *)
        b_PressAtTopDeadCenter := (r_SlideLinearEncoderPos_TMR_ChA >= (r_RecipeTopDeadCenter_TDC - 5.0));
        b_PressAtBottomDeadCenter := (r_SlideLinearEncoderPos_TMR_ChA <= (r_RecipeBottomDeadCenter_BDC + 2.5));

        (* Primary hydraulic slide command generation vs crank angle *)
        IF (r_PressCrankVirtualAngle >= 0.0) AND (r_PressCrankVirtualAngle < 180.0) THEN
            (* Downstroke forming advance *)
            r_TempScalar_A := SIN(r_PressCrankVirtualAngle * 0.01745329) * 85.0;
            r_SlideServoValveCommand_LF := r_TempScalar_A + r_TiltComp_Trim_LF;
            r_SlideServoValveCommand_RF := r_TempScalar_A + r_TiltComp_Trim_RF;
            r_SlideServoValveCommand_LR := r_TempScalar_A + r_TiltComp_Trim_LR;
            r_SlideServoValveCommand_RR := r_TempScalar_A + r_TiltComp_Trim_RR;
        ELSE
            (* Upstroke return stroke *)
            r_TempScalar_A := -SIN(r_PressCrankVirtualAngle * 0.01745329) * 90.0;
            r_SlideServoValveCommand_LF := -r_TempScalar_A;
            r_SlideServoValveCommand_RF := -r_TempScalar_A;
            r_SlideServoValveCommand_LR := -r_TempScalar_A;
            r_SlideServoValveCommand_RR := -r_TempScalar_A;
        END_IF;

        (* Transfer Feeder Velocity Demands *)
        r_TransferFeederCommand_X_Speed := (r_TransferTargetPosition_X - r_TransferFeederActual_X_Pitch) * 8.50;
        r_TransferFeederCommand_Y_Speed := (r_TransferTargetPosition_Y - r_TransferFeederActual_Y_Clamp) * 10.0;
        r_TransferFeederCommand_Z_Speed := (r_TransferTargetPosition_Z - r_TransferFeederActual_Z_Lift) * 10.0;

        (* Stroke cycle completion detection at TDC crossing *)
        IF (r_PressCrankVirtualAngle >= 358.0) AND (r_CycleTimerCurrentStroke > 0.85) THEN
            di_ContinuousStrokeCounter := di_ContinuousStrokeCounter + 1;
            r_CycleTimerLastCompletedStroke := r_CycleTimerCurrentStroke;
            r_CycleTimerCurrentStroke := 0.0;
            r_ActualCycleTimeSeconds := r_CycleTimerLastCompletedStroke;
        END_IF;

        (* Stop conditions *)
        IF b_CycleStopCommand THEN
            di_PackML_CurrentState := 7; (* Transition to STOPPING *)
            r_PackML_StateDwellTimer := 0.0;
        ELSIF b_EmergencyAbortActive THEN
            di_PackML_CurrentState := 8; (* Transition to ABORTING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    7: (* STOPPING *)
        s_PackML_StateString := 'STOPPING';
        b_PressInProductionCycle := FALSE;
        (* Return slide smoothly to TDC parking position *)
        IF (r_SlideLinearEncoderPos_TMR_ChA >= (r_RecipeTopDeadCenter_TDC - 3.0)) THEN
            r_SlideServoValveCommand_LF := 0.0;
            r_SlideServoValveCommand_RF := 0.0;
            r_SlideServoValveCommand_LR := 0.0;
            r_SlideServoValveCommand_RR := 0.0;
            di_PackML_CurrentState := 2; (* Transition to STOPPED *)
            r_PackML_StateDwellTimer := 0.0;
        ELSE
            r_SlideServoValveCommand_LF := -35.0;
            r_SlideServoValveCommand_RF := -35.0;
            r_SlideServoValveCommand_LR := -35.0;
            r_SlideServoValveCommand_RR := -35.0;
        END_IF;

    8: (* ABORTING *)
        s_PackML_StateString := 'ABORTING';
        b_PressInProductionCycle := FALSE;
        b_FastDecompressionReliefOpen := TRUE; (* Dump pressure immediately *)
        b_SafetyHydraulicDumpActive := TRUE;
        b_SafetyRamLockReleaseCommand := FALSE; (* Drop catchers *)
        r_SlideServoValveCommand_LF := 0.0;
        r_SlideServoValveCommand_RF := 0.0;
        r_SlideServoValveCommand_LR := 0.0;
        r_SlideServoValveCommand_RR := 0.0;
        IF (r_PackML_StateDwellTimer > 0.80) THEN
            di_PackML_CurrentState := 9; (* Transition to ABORTED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    9: (* ABORTED *)
        s_PackML_StateString := 'ABORTED';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE;
        b_SafetyHydraulicDumpActive := TRUE;
        IF b_ResetAlarmsCommand AND b_DualChannelEStopHealthy THEN
            b_EmergencyAbortActive := FALSE;
            b_FastReliefLatched := FALSE;
            b_TransferEmergencyAbortLatched := FALSE;
            di_PackML_CurrentState := 1; (* Transition to CLEARING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    10: (* HOLDING *)
        s_PackML_StateString := 'HOLDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.0) THEN
            di_PackML_CurrentState := 11; (* Transition to HELD *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    11: (* HELD *)
        s_PackML_StateString := 'HELD';
        b_PressInProductionCycle := FALSE;
        IF b_SystemEnable THEN
            di_PackML_CurrentState := 12; (* Transition to UNHOLDING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    12: (* UNHOLDING *)
        s_PackML_StateString := 'UNHOLDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.0) THEN
            di_PackML_CurrentState := 6; (* Resume EXECUTE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    13: (* SUSPENDING *)
        s_PackML_StateString := 'SUSPENDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.0) THEN
            di_PackML_CurrentState := 5; (* Transition to SUSPENDED *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    14: (* UNSUSPENDING *)
        s_PackML_StateString := 'UNSUSPENDING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 1.20) THEN
            di_PackML_CurrentState := 6; (* Resume EXECUTE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    15: (* RESETTING *)
        s_PackML_StateString := 'RESETTING';
        b_PressInProductionCycle := FALSE;
        b_SafetyRamLockReleaseCommand := FALSE;
        IF (r_PackML_StateDwellTimer > 1.80) THEN
            di_PackML_CurrentState := 4; (* Transition to IDLE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    16: (* COMPLETING *)
        s_PackML_StateString := 'COMPLETING';
        b_PressInProductionCycle := FALSE;
        IF (r_PackML_StateDwellTimer > 2.0) THEN
            di_PackML_CurrentState := 17; (* Transition to COMPLETE *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    17: (* COMPLETE *)
        s_PackML_StateString := 'COMPLETE';
        b_PressInProductionCycle := FALSE;
        IF b_PackML_ResetCommand THEN
            di_PackML_CurrentState := 15; (* Transition to RESETTING *)
            r_PackML_StateDwellTimer := 0.0;
        END_IF;

    ELSE
        di_PackML_CurrentState := 2; (* Default fallback to STOPPED *)
END_CASE;

