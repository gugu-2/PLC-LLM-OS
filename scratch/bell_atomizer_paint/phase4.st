(* =================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (TR88.00.02)                 *)
(*          INCORPORATING RAPID 24-COLOR CCV MANIFOLD FLUSH & SOLVENT-CHOP SUB-SEQUENCE              *)
(* =================================================================================================== *)

(* Detect State Transition Edges & Reset Dwell Timers *)
IF ePackMLCurrentState <> ePackMLPreviousState THEN
    bStateEntryFlag := TRUE;
    rStateDwellTimer_s := 0.0;
    ePackMLPreviousState := ePackMLCurrentState;
ELSE
    bStateEntryFlag := FALSE;
    rStateDwellTimer_s := rStateDwellTimer_s + dt_s;
END_IF;

CASE ePackMLCurrentState OF
    1: (* State 1: STOPPED *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 0.0;
        rCmd_TurbineBrakingAirValve_bar := 2.5; (* Counter-Flow Braking Air to Rest *)
        rCmd_InnerShapingAirValve_bar := 0.2;
        rCmd_OuterShapingAirValve_bar := 0.2;
        bCmd_SolventFlushValve := FALSE;
        bCmd_ChopAirPulseValve := FALSE;
        bCmd_DumpDrainValve := FALSE;
        bCmd_PaintPrechargeBleedValve := FALSE;
        bCmd_BellOuterCupRinseValve := FALSE;
        FOR iLoop := 1 TO 24 DO
            bCmd_ColorTriggerValves[iLoop] := FALSE;
        END_FOR;
        IF bResetFaultCmd AND bSupervisoryEnable AND (NOT bSafetyTripInterlockOpen) THEN
            ePackMLCurrentState := 7; (* Transition to Resetting *)
        END_IF;

    2: (* State 2: STARTING *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_TurbineBrakingAirValve_bar := 0.0;
        rCmd_TurbineDriveAirValve_bar := 1.5; (* Spindle Gentle Spin-up *)
        rCmd_InnerShapingAirValve_bar := 0.8;
        rCmd_OuterShapingAirValve_bar := 0.8;
        IF (rStateDwellTimer_s >= 3.0) AND (rVoted_TurbineSpeed_rpm >= 15000.0) THEN
            ePackMLCurrentState := 3; (* Transition to Idle *)
        ELSIF bSafetyTripInterlockOpen THEN
            ePackMLCurrentState := 14; (* Transition to Aborting *)
        END_IF;

    3: (* State 3: IDLE *)
        bSystemReadyToPaint := TRUE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 2.2; (* Standby Speed ~25,000 rpm *)
        rCmd_InnerShapingAirValve_bar := 1.0;
        rCmd_OuterShapingAirValve_bar := 1.0;
        IF bAutoModePermissive AND bSupervisoryEnable AND (NOT bTriggerColorChangeCycle) THEN
            ePackMLCurrentState := 4; (* Transition to Execute *)
        ELSIF bTriggerColorChangeCycle THEN
            ePackMLCurrentState := 11; (* Transition to Suspending for Color Change *)
        ELSIF NOT bSupervisoryEnable THEN
            ePackMLCurrentState := 17; (* Transition to Stopping *)
        END_IF;

    4: (* State 4: EXECUTE (Active High-Voltage Coating Application) *)
        bSystemReadyToPaint := TRUE;
        bElectrostaticActive := TRUE;
        (* Ensure Color Valve Engaged *)
        IF (nTargetColorSelection >= 1) AND (nTargetColorSelection <= 24) THEN
            nActiveColorChannel := nTargetColorSelection;
            FOR iLoop := 1 TO 24 DO
                bCmd_ColorTriggerValves[iLoop] := (iLoop = nActiveColorChannel);
            END_FOR;
        END_IF;
        (* Interlock Monitoring *)
        IF bTriggerColorChangeCycle THEN
            ePackMLCurrentState := 11; (* Suspend for Color Change *)
        ELSIF bSafetyTripInterlockOpen OR bSif_ThyristorCrowbarFired THEN
            ePackMLCurrentState := 14; (* Abort on Safety Interlock or Arc Quench *)
        ELSIF NOT bAutoModePermissive THEN
            ePackMLCurrentState := 8; (* Hold *)
        END_IF;

    5: (* State 5: COMPLETING *)
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        IF rStateDwellTimer_s >= 1.5 THEN
            ePackMLCurrentState := 6; (* Transition to Complete *)
        END_IF;

    6: (* State 6: COMPLETE *)
        bSystemReadyToPaint := FALSE;
        IF bResetFaultCmd THEN
            ePackMLCurrentState := 7; (* Transition to Resetting *)
        END_IF;

    7: (* State 7: RESETTING *)
        bSafetyTripInterlockOpen := FALSE;
        bSif_ThyristorCrowbarFired := FALSE;
        iFirstOut_AlarmID := 0;
        FOR iLoop := 1 TO 64 DO
            Alm_Latched[iLoop] := FALSE;
            Alm_Escalated[iLoop] := FALSE;
            Alm_UnackTmr_s[iLoop] := 0.0;
        END_FOR;
        IF rStateDwellTimer_s >= 2.0 THEN
            ePackMLCurrentState := 2; (* Transition to Starting *)
        END_IF;

    8: (* State 8: HOLDING *)
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        IF rStateDwellTimer_s >= 0.5 THEN
            ePackMLCurrentState := 9; (* Transition to Held *)
        END_IF;

    9: (* State 9: HELD *)
        bSystemReadyToPaint := FALSE;
        rCmd_TurbineDriveAirValve_bar := 1.8; (* Idle Spindle *)
        IF bAutoModePermissive AND (NOT bSafetyTripInterlockOpen) THEN
            ePackMLCurrentState := 10; (* Transition to Unholding *)
        END_IF;

    10: (* State 10: UNHOLDING *)
        rCmd_TurbineDriveAirValve_bar := 3.5;
        IF (rStateDwellTimer_s >= 1.0) AND (rVoted_TurbineSpeed_rpm >= 45000.0) THEN
            ePackMLCurrentState := 4; (* Resume Execute *)
        END_IF;

    11: (* State 11: SUSPENDING (Prepare Fast Color Change Flush) *)
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        bColorChangeCycleActive := TRUE;
        eColorChangeStep := 1; (* Start Color Change Sub-Sequence *)
        rColorStepTimer_s := 0.0;
        ePackMLCurrentState := 12; (* Transition to Suspended *)

    12: (* State 12: SUSPENDED (Rapid Color Change Cycle in Progress) *)
        rColorStepTimer_s := rColorStepTimer_s + dt_s;
        CASE eColorChangeStep OF
            1: (* Step 1: Push-Out & Dump Residual Paint (0.8s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := FALSE;
                bCmd_ChopAirPulseValve := TRUE; (* Air Chop Push *)
                FOR iLoop := 1 TO 24 DO bCmd_ColorTriggerValves[iLoop] := FALSE; END_FOR;
                IF rColorStepTimer_s >= 0.8 THEN
                    eColorChangeStep := 2;
                    rColorStepTimer_s := 0.0;
                END_IF;

            2: (* Step 2: High-Pressure Solvent Flush 1 (2.2s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := TRUE;
                bCmd_ChopAirPulseValve := FALSE;
                bCmd_BellOuterCupRinseValve := TRUE;
                rCmd_TurbineDriveAirValve_bar := 2.5; (* Spin at 30,000 rpm for Centrifugal Cleaning *)
                IF rColorStepTimer_s >= 2.2 THEN
                    eColorChangeStep := 3;
                    rColorStepTimer_s := 0.0;
                END_IF;

            3: (* Step 3: Compressed Air Pulse Chop 1 (1.2s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := FALSE;
                bCmd_ChopAirPulseValve := TRUE;
                bCmd_BellOuterCupRinseValve := FALSE;
                IF rColorStepTimer_s >= 1.2 THEN
                    eColorChangeStep := 4;
                    rColorStepTimer_s := 0.0;
                END_IF;

            4: (* Step 4: High-Pressure Solvent Flush 2 (1.8s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := TRUE;
                bCmd_ChopAirPulseValve := FALSE;
                bCmd_BellOuterCupRinseValve := TRUE;
                IF rColorStepTimer_s >= 1.8 THEN
                    eColorChangeStep := 5;
                    rColorStepTimer_s := 0.0;
                END_IF;

            5: (* Step 5: Compressed Air Pulse Chop Drying 2 (1.5s) *)
                bCmd_DumpDrainValve := TRUE;
                bCmd_SolventFlushValve := FALSE;
                bCmd_ChopAirPulseValve := TRUE;
                bCmd_BellOuterCupRinseValve := FALSE;
                IF rColorStepTimer_s >= 1.5 THEN
                    eColorChangeStep := 6;
                    rColorStepTimer_s := 0.0;
                END_IF;

            6: (* Step 6: New Color Paint Precharge & Bleed (1.0s) *)
                bCmd_DumpDrainValve := FALSE;
                bCmd_ChopAirPulseValve := FALSE;
                bCmd_PaintPrechargeBleedValve := TRUE;
                IF (nTargetColorSelection >= 1) AND (nTargetColorSelection <= 24) THEN
                    nActiveColorChannel := nTargetColorSelection;
                    FOR iLoop := 1 TO 24 DO bCmd_ColorTriggerValves[iLoop] := (iLoop = nActiveColorChannel); END_FOR;
                END_IF;
                rCmd_DosingServoPumpSpeed_rpm := 35.0; (* Precharge Speed *)
                IF rColorStepTimer_s >= 1.0 THEN
                    bCmd_PaintPrechargeBleedValve := FALSE;
                    rCmd_DosingServoPumpSpeed_rpm := 0.0;
                    eColorChangeStep := 0; (* Color Change Finished *)
                    bColorChangeCycleActive := FALSE;
                    ePackMLCurrentState := 13; (* Transition to Unsuspending *)
                END_IF;
        END_CASE;

    13: (* State 13: UNSUSPENDING *)
        rCmd_TurbineDriveAirValve_bar := 3.8; (* Accelerate Spindle to Process Speed *)
        rCmd_InnerShapingAirValve_bar := 2.5;
        rCmd_OuterShapingAirValve_bar := 1.8;
        IF (rStateDwellTimer_s >= 1.2) AND (rVoted_TurbineSpeed_rpm >= 50000.0) THEN
            ePackMLCurrentState := 4; (* Return to Active Coating Execute *)
        END_IF;

    14: (* State 14: ABORTING *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 0.0;
        rCmd_TurbineBrakingAirValve_bar := 4.5; (* Full Braking Air Counter-Thrust *)
        bCmd_SolventFlushValve := FALSE;
        bCmd_ChopAirPulseValve := FALSE;
        bCmd_DumpDrainValve := FALSE;
        FOR iLoop := 1 TO 24 DO bCmd_ColorTriggerValves[iLoop] := FALSE; END_FOR;
        IF (rStateDwellTimer_s >= 1.0) OR (rVoted_TurbineSpeed_rpm <= 1000.0) THEN
            ePackMLCurrentState := 15; (* Transition to Aborted *)
        END_IF;

    15: (* State 15: ABORTED *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_TurbineBrakingAirValve_bar := 0.5; (* Holding Brake Air *)
        IF bResetFaultCmd AND (NOT bSafetyTripInterlockOpen) THEN
            ePackMLCurrentState := 16; (* Transition to Clearing *)
        END_IF;

    16: (* State 16: CLEARING *)
        rCmd_TurbineBrakingAirValve_bar := 0.0;
        IF rStateDwellTimer_s >= 1.5 THEN
            ePackMLCurrentState := 1; (* Transition to Stopped *)
        END_IF;

    17: (* State 17: STOPPING *)
        bSystemReadyToPaint := FALSE;
        bElectrostaticActive := FALSE;
        rCmd_HighVoltageReference_kV := 0.0;
        rCmd_DosingServoPumpSpeed_rpm := 0.0;
        rCmd_TurbineDriveAirValve_bar := 0.0;
        rCmd_TurbineBrakingAirValve_bar := 3.0;
        IF (rStateDwellTimer_s >= 2.0) OR (rVoted_TurbineSpeed_rpm <= 2000.0) THEN
            ePackMLCurrentState := 1; (* Transition to Stopped *)
        END_IF;

END_CASE;

nActivePackMLState := ePackMLCurrentState;
