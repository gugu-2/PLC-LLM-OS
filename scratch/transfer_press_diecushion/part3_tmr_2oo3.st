(* ============================================================================================== *)
(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* Transducer Triads:                                                                            *)
(*  Triad 1: Main Press Gross Tie-Rod Stamping Tonnage [kN]                                       *)
(*  Triad 2: Common Cushion Hydraulic Accumulator Header Pressure [bar]                           *)
(*  Triad 3: Optical Linear Scale Ram Vertical Absolute Position [mm]                            *)
(*  Triad 4: Master Electronic Cam Crankshaft Resolver Angle [deg]                                *)
(* ============================================================================================== *)

(* ============================================================================================== *)
(* TRIAD 1: GROSS STAMPING TONNAGE [kN] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 1.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_PressTotalTonnage_TMR_ChA < 0.0) THEN
    r_TMR_Triad1_ChA_Value := 0.0;
ELSIF (r_PressTotalTonnage_TMR_ChA > 32000.0) THEN
    r_TMR_Triad1_ChA_Value := 32000.0;
ELSE
    r_TMR_Triad1_ChA_Value := r_PressTotalTonnage_TMR_ChA;
END_IF;

IF (r_PressTotalTonnage_TMR_ChB < 0.0) THEN
    r_TMR_Triad1_ChB_Value := 0.0;
ELSIF (r_PressTotalTonnage_TMR_ChB > 32000.0) THEN
    r_TMR_Triad1_ChB_Value := 32000.0;
ELSE
    r_TMR_Triad1_ChB_Value := r_PressTotalTonnage_TMR_ChB;
END_IF;

IF (r_PressTotalTonnage_TMR_ChC < 0.0) THEN
    r_TMR_Triad1_ChC_Value := 0.0;
ELSIF (r_PressTotalTonnage_TMR_ChC > 32000.0) THEN
    r_TMR_Triad1_ChC_Value := 32000.0;
ELSE
    r_TMR_Triad1_ChC_Value := r_PressTotalTonnage_TMR_ChC;
END_IF;

(* --- 1.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad1_ChA_Value - r_TMR_Triad1_ChB_Value) > r_TMR_Triad1_DiscrepancyThreshold THEN
    b_TMR_Triad1_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad1_Timer_AB := r_TMR_Triad1_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad1_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad1_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad1_ChB_Value - r_TMR_Triad1_ChC_Value) > r_TMR_Triad1_DiscrepancyThreshold THEN
    b_TMR_Triad1_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad1_Timer_BC := r_TMR_Triad1_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad1_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad1_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad1_ChC_Value - r_TMR_Triad1_ChA_Value) > r_TMR_Triad1_DiscrepancyThreshold THEN
    b_TMR_Triad1_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad1_Timer_CA := r_TMR_Triad1_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad1_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad1_Timer_CA := 0.0;
END_IF;

(* --- 1.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad1_Timer_AB > r_TMR_Triad1_DiscrepancyMaxDuration) AND (r_TMR_Triad1_Timer_CA > r_TMR_Triad1_DiscrepancyMaxDuration) THEN
    b_TMR_Triad1_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad1_Timer_AB > r_TMR_Triad1_DiscrepancyMaxDuration) AND (r_TMR_Triad1_Timer_BC > r_TMR_Triad1_DiscrepancyMaxDuration) THEN
    b_TMR_Triad1_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad1_Timer_BC > r_TMR_Triad1_DiscrepancyMaxDuration) AND (r_TMR_Triad1_Timer_CA > r_TMR_Triad1_DiscrepancyMaxDuration) THEN
    b_TMR_Triad1_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad1_ChannelFailed_ChA := FALSE;
    b_TMR_Triad1_ChannelFailed_ChB := FALSE;
    b_TMR_Triad1_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 1.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad1_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad1_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad1_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad1_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad1_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad1_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 1.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad1_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad1_ChA_Value >= r_TMR_Triad1_ChB_Value) AND (r_TMR_Triad1_ChA_Value <= r_TMR_Triad1_ChC_Value)) OR
       ((r_TMR_Triad1_ChA_Value <= r_TMR_Triad1_ChB_Value) AND (r_TMR_Triad1_ChA_Value >= r_TMR_Triad1_ChC_Value)) THEN
        r_TMR_Triad1_VotedValue := r_TMR_Triad1_ChA_Value;
    ELSIF ((r_TMR_Triad1_ChB_Value >= r_TMR_Triad1_ChA_Value) AND (r_TMR_Triad1_ChB_Value <= r_TMR_Triad1_ChC_Value)) OR
          ((r_TMR_Triad1_ChB_Value <= r_TMR_Triad1_ChA_Value) AND (r_TMR_Triad1_ChB_Value >= r_TMR_Triad1_ChC_Value)) THEN
        r_TMR_Triad1_VotedValue := r_TMR_Triad1_ChB_Value;
    ELSE
        r_TMR_Triad1_VotedValue := r_TMR_Triad1_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad1_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad1_ChannelFailed_ChA THEN
        r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChB_Value + r_TMR_Triad1_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad1_ChannelFailed_ChB THEN
        r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChA_Value + r_TMR_Triad1_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChA_Value + r_TMR_Triad1_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad1_VotedValue := (r_TMR_Triad1_ChA_Value + r_TMR_Triad1_ChB_Value + r_TMR_Triad1_ChC_Value) / 3.0;
END_IF;

(* ============================================================================================== *)
(* TRIAD 2: CUSHION ACCUMULATOR PRESSURE [bar] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 2.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_CushionManifoldPressure_TMR_ChA < 0.0) THEN
    r_TMR_Triad2_ChA_Value := 0.0;
ELSIF (r_CushionManifoldPressure_TMR_ChA > 400.0) THEN
    r_TMR_Triad2_ChA_Value := 400.0;
ELSE
    r_TMR_Triad2_ChA_Value := r_CushionManifoldPressure_TMR_ChA;
END_IF;

IF (r_CushionManifoldPressure_TMR_ChB < 0.0) THEN
    r_TMR_Triad2_ChB_Value := 0.0;
ELSIF (r_CushionManifoldPressure_TMR_ChB > 400.0) THEN
    r_TMR_Triad2_ChB_Value := 400.0;
ELSE
    r_TMR_Triad2_ChB_Value := r_CushionManifoldPressure_TMR_ChB;
END_IF;

IF (r_CushionManifoldPressure_TMR_ChC < 0.0) THEN
    r_TMR_Triad2_ChC_Value := 0.0;
ELSIF (r_CushionManifoldPressure_TMR_ChC > 400.0) THEN
    r_TMR_Triad2_ChC_Value := 400.0;
ELSE
    r_TMR_Triad2_ChC_Value := r_CushionManifoldPressure_TMR_ChC;
END_IF;

(* --- 2.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad2_ChA_Value - r_TMR_Triad2_ChB_Value) > r_TMR_Triad2_DiscrepancyThreshold THEN
    b_TMR_Triad2_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad2_Timer_AB := r_TMR_Triad2_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad2_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad2_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad2_ChB_Value - r_TMR_Triad2_ChC_Value) > r_TMR_Triad2_DiscrepancyThreshold THEN
    b_TMR_Triad2_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad2_Timer_BC := r_TMR_Triad2_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad2_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad2_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad2_ChC_Value - r_TMR_Triad2_ChA_Value) > r_TMR_Triad2_DiscrepancyThreshold THEN
    b_TMR_Triad2_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad2_Timer_CA := r_TMR_Triad2_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad2_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad2_Timer_CA := 0.0;
END_IF;

(* --- 2.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad2_Timer_AB > r_TMR_Triad2_DiscrepancyMaxDuration) AND (r_TMR_Triad2_Timer_CA > r_TMR_Triad2_DiscrepancyMaxDuration) THEN
    b_TMR_Triad2_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad2_Timer_AB > r_TMR_Triad2_DiscrepancyMaxDuration) AND (r_TMR_Triad2_Timer_BC > r_TMR_Triad2_DiscrepancyMaxDuration) THEN
    b_TMR_Triad2_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad2_Timer_BC > r_TMR_Triad2_DiscrepancyMaxDuration) AND (r_TMR_Triad2_Timer_CA > r_TMR_Triad2_DiscrepancyMaxDuration) THEN
    b_TMR_Triad2_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad2_ChannelFailed_ChA := FALSE;
    b_TMR_Triad2_ChannelFailed_ChB := FALSE;
    b_TMR_Triad2_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 2.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad2_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad2_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad2_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad2_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad2_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad2_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 2.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad2_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad2_ChA_Value >= r_TMR_Triad2_ChB_Value) AND (r_TMR_Triad2_ChA_Value <= r_TMR_Triad2_ChC_Value)) OR
       ((r_TMR_Triad2_ChA_Value <= r_TMR_Triad2_ChB_Value) AND (r_TMR_Triad2_ChA_Value >= r_TMR_Triad2_ChC_Value)) THEN
        r_TMR_Triad2_VotedValue := r_TMR_Triad2_ChA_Value;
    ELSIF ((r_TMR_Triad2_ChB_Value >= r_TMR_Triad2_ChA_Value) AND (r_TMR_Triad2_ChB_Value <= r_TMR_Triad2_ChC_Value)) OR
          ((r_TMR_Triad2_ChB_Value <= r_TMR_Triad2_ChA_Value) AND (r_TMR_Triad2_ChB_Value >= r_TMR_Triad2_ChC_Value)) THEN
        r_TMR_Triad2_VotedValue := r_TMR_Triad2_ChB_Value;
    ELSE
        r_TMR_Triad2_VotedValue := r_TMR_Triad2_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad2_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad2_ChannelFailed_ChA THEN
        r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChB_Value + r_TMR_Triad2_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad2_ChannelFailed_ChB THEN
        r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChA_Value + r_TMR_Triad2_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChA_Value + r_TMR_Triad2_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad2_VotedValue := (r_TMR_Triad2_ChA_Value + r_TMR_Triad2_ChB_Value + r_TMR_Triad2_ChC_Value) / 3.0;
END_IF;

(* ============================================================================================== *)
(* TRIAD 3: SLIDE OPTICAL LINEAR POSITION [mm] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 3.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_SlideLinearEncoderPos_TMR_ChA < 0.0) THEN
    r_TMR_Triad3_ChA_Value := 0.0;
ELSIF (r_SlideLinearEncoderPos_TMR_ChA > 1200.0) THEN
    r_TMR_Triad3_ChA_Value := 1200.0;
ELSE
    r_TMR_Triad3_ChA_Value := r_SlideLinearEncoderPos_TMR_ChA;
END_IF;

IF (r_SlideLinearEncoderPos_TMR_ChB < 0.0) THEN
    r_TMR_Triad3_ChB_Value := 0.0;
ELSIF (r_SlideLinearEncoderPos_TMR_ChB > 1200.0) THEN
    r_TMR_Triad3_ChB_Value := 1200.0;
ELSE
    r_TMR_Triad3_ChB_Value := r_SlideLinearEncoderPos_TMR_ChB;
END_IF;

IF (r_SlideLinearEncoderPos_TMR_ChC < 0.0) THEN
    r_TMR_Triad3_ChC_Value := 0.0;
ELSIF (r_SlideLinearEncoderPos_TMR_ChC > 1200.0) THEN
    r_TMR_Triad3_ChC_Value := 1200.0;
ELSE
    r_TMR_Triad3_ChC_Value := r_SlideLinearEncoderPos_TMR_ChC;
END_IF;

(* --- 3.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad3_ChA_Value - r_TMR_Triad3_ChB_Value) > r_TMR_Triad3_DiscrepancyThreshold THEN
    b_TMR_Triad3_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad3_Timer_AB := r_TMR_Triad3_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad3_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad3_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad3_ChB_Value - r_TMR_Triad3_ChC_Value) > r_TMR_Triad3_DiscrepancyThreshold THEN
    b_TMR_Triad3_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad3_Timer_BC := r_TMR_Triad3_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad3_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad3_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad3_ChC_Value - r_TMR_Triad3_ChA_Value) > r_TMR_Triad3_DiscrepancyThreshold THEN
    b_TMR_Triad3_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad3_Timer_CA := r_TMR_Triad3_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad3_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad3_Timer_CA := 0.0;
END_IF;

(* --- 3.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad3_Timer_AB > r_TMR_Triad3_DiscrepancyMaxDuration) AND (r_TMR_Triad3_Timer_CA > r_TMR_Triad3_DiscrepancyMaxDuration) THEN
    b_TMR_Triad3_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad3_Timer_AB > r_TMR_Triad3_DiscrepancyMaxDuration) AND (r_TMR_Triad3_Timer_BC > r_TMR_Triad3_DiscrepancyMaxDuration) THEN
    b_TMR_Triad3_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad3_Timer_BC > r_TMR_Triad3_DiscrepancyMaxDuration) AND (r_TMR_Triad3_Timer_CA > r_TMR_Triad3_DiscrepancyMaxDuration) THEN
    b_TMR_Triad3_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad3_ChannelFailed_ChA := FALSE;
    b_TMR_Triad3_ChannelFailed_ChB := FALSE;
    b_TMR_Triad3_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 3.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad3_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad3_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad3_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad3_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad3_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad3_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 3.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad3_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad3_ChA_Value >= r_TMR_Triad3_ChB_Value) AND (r_TMR_Triad3_ChA_Value <= r_TMR_Triad3_ChC_Value)) OR
       ((r_TMR_Triad3_ChA_Value <= r_TMR_Triad3_ChB_Value) AND (r_TMR_Triad3_ChA_Value >= r_TMR_Triad3_ChC_Value)) THEN
        r_TMR_Triad3_VotedValue := r_TMR_Triad3_ChA_Value;
    ELSIF ((r_TMR_Triad3_ChB_Value >= r_TMR_Triad3_ChA_Value) AND (r_TMR_Triad3_ChB_Value <= r_TMR_Triad3_ChC_Value)) OR
          ((r_TMR_Triad3_ChB_Value <= r_TMR_Triad3_ChA_Value) AND (r_TMR_Triad3_ChB_Value >= r_TMR_Triad3_ChC_Value)) THEN
        r_TMR_Triad3_VotedValue := r_TMR_Triad3_ChB_Value;
    ELSE
        r_TMR_Triad3_VotedValue := r_TMR_Triad3_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad3_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad3_ChannelFailed_ChA THEN
        r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChB_Value + r_TMR_Triad3_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad3_ChannelFailed_ChB THEN
        r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChA_Value + r_TMR_Triad3_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChA_Value + r_TMR_Triad3_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad3_VotedValue := (r_TMR_Triad3_ChA_Value + r_TMR_Triad3_ChB_Value + r_TMR_Triad3_ChC_Value) / 3.0;
END_IF;

(* ============================================================================================== *)
(* TRIAD 4: MASTER CRANK RESOLVER ANGLE [deg] — 2oo3 MEDIAN VOTER & DISCREPANCY MONITOR         *)
(* ============================================================================================== *)
(* --- 4.1 Range Verification & Channel Signal Conditioning --- *)
IF (r_TransferFeederSyncAngle_TMR_ChA < 0.0) THEN
    r_TMR_Triad4_ChA_Value := 0.0;
ELSIF (r_TransferFeederSyncAngle_TMR_ChA > 360.0) THEN
    r_TMR_Triad4_ChA_Value := 360.0;
ELSE
    r_TMR_Triad4_ChA_Value := r_TransferFeederSyncAngle_TMR_ChA;
END_IF;

IF (r_TransferFeederSyncAngle_TMR_ChB < 0.0) THEN
    r_TMR_Triad4_ChB_Value := 0.0;
ELSIF (r_TransferFeederSyncAngle_TMR_ChB > 360.0) THEN
    r_TMR_Triad4_ChB_Value := 360.0;
ELSE
    r_TMR_Triad4_ChB_Value := r_TransferFeederSyncAngle_TMR_ChB;
END_IF;

IF (r_TransferFeederSyncAngle_TMR_ChC < 0.0) THEN
    r_TMR_Triad4_ChC_Value := 0.0;
ELSIF (r_TransferFeederSyncAngle_TMR_ChC > 360.0) THEN
    r_TMR_Triad4_ChC_Value := 360.0;
ELSE
    r_TMR_Triad4_ChC_Value := r_TransferFeederSyncAngle_TMR_ChC;
END_IF;

(* --- 4.2 Pairwise Discrepancy Differential Evaluation --- *)
(* Differential ChA vs ChB *)
IF ABS(r_TMR_Triad4_ChA_Value - r_TMR_Triad4_ChB_Value) > r_TMR_Triad4_DiscrepancyThreshold THEN
    b_TMR_Triad4_DiscrepancyActive_AB := TRUE;
    r_TMR_Triad4_Timer_AB := r_TMR_Triad4_Timer_AB + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad4_DiscrepancyActive_AB := FALSE;
    r_TMR_Triad4_Timer_AB := 0.0;
END_IF;

(* Differential ChB vs ChC *)
IF ABS(r_TMR_Triad4_ChB_Value - r_TMR_Triad4_ChC_Value) > r_TMR_Triad4_DiscrepancyThreshold THEN
    b_TMR_Triad4_DiscrepancyActive_BC := TRUE;
    r_TMR_Triad4_Timer_BC := r_TMR_Triad4_Timer_BC + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad4_DiscrepancyActive_BC := FALSE;
    r_TMR_Triad4_Timer_BC := 0.0;
END_IF;

(* Differential ChC vs ChA *)
IF ABS(r_TMR_Triad4_ChC_Value - r_TMR_Triad4_ChA_Value) > r_TMR_Triad4_DiscrepancyThreshold THEN
    b_TMR_Triad4_DiscrepancyActive_CA := TRUE;
    r_TMR_Triad4_Timer_CA := r_TMR_Triad4_Timer_CA + r_TaskScanTime_DeltaT;
ELSE
    b_TMR_Triad4_DiscrepancyActive_CA := FALSE;
    r_TMR_Triad4_Timer_CA := 0.0;
END_IF;

(* --- 4.3 Channel Hardware Fault Latching --- *)
IF (r_TMR_Triad4_Timer_AB > r_TMR_Triad4_DiscrepancyMaxDuration) AND (r_TMR_Triad4_Timer_CA > r_TMR_Triad4_DiscrepancyMaxDuration) THEN
    b_TMR_Triad4_ChannelFailed_ChA := TRUE; (* Channel A isolated as faulty *)
END_IF;

IF (r_TMR_Triad4_Timer_AB > r_TMR_Triad4_DiscrepancyMaxDuration) AND (r_TMR_Triad4_Timer_BC > r_TMR_Triad4_DiscrepancyMaxDuration) THEN
    b_TMR_Triad4_ChannelFailed_ChB := TRUE; (* Channel B isolated as faulty *)
END_IF;

IF (r_TMR_Triad4_Timer_BC > r_TMR_Triad4_DiscrepancyMaxDuration) AND (r_TMR_Triad4_Timer_CA > r_TMR_Triad4_DiscrepancyMaxDuration) THEN
    b_TMR_Triad4_ChannelFailed_ChC := TRUE; (* Channel C isolated as faulty *)
END_IF;

IF b_ResetAlarmsCommand THEN
    b_TMR_Triad4_ChannelFailed_ChA := FALSE;
    b_TMR_Triad4_ChannelFailed_ChB := FALSE;
    b_TMR_Triad4_ChannelFailed_ChC := FALSE;
END_IF;

(* --- 4.4 Degraded Voting Mode Determination --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad4_ChannelFailed_ChA THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad4_ChannelFailed_ChB THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;
IF b_TMR_Triad4_ChannelFailed_ChC THEN di_LoopIndex_i := di_LoopIndex_i + 1; END_IF;

IF (di_LoopIndex_i = 0) THEN
    di_TMR_Triad4_DegradedMode := 0; (* Nominal 2oo3 Median Voter *)
ELSIF (di_LoopIndex_i = 1) THEN
    di_TMR_Triad4_DegradedMode := 1; (* Degraded 1oo2 Dual Voter *)
ELSE
    di_TMR_Triad4_DegradedMode := 2; (* Multi-Channel Failure -> Trip *)
END_IF;

(* --- 4.5 Median / Averaging Voter Execution --- *)
IF (di_TMR_Triad4_DegradedMode = 0) THEN
    (* Nominal 2oo3 Median Selection *)
    IF ((r_TMR_Triad4_ChA_Value >= r_TMR_Triad4_ChB_Value) AND (r_TMR_Triad4_ChA_Value <= r_TMR_Triad4_ChC_Value)) OR
       ((r_TMR_Triad4_ChA_Value <= r_TMR_Triad4_ChB_Value) AND (r_TMR_Triad4_ChA_Value >= r_TMR_Triad4_ChC_Value)) THEN
        r_TMR_Triad4_VotedValue := r_TMR_Triad4_ChA_Value;
    ELSIF ((r_TMR_Triad4_ChB_Value >= r_TMR_Triad4_ChA_Value) AND (r_TMR_Triad4_ChB_Value <= r_TMR_Triad4_ChC_Value)) OR
          ((r_TMR_Triad4_ChB_Value <= r_TMR_Triad4_ChA_Value) AND (r_TMR_Triad4_ChB_Value >= r_TMR_Triad4_ChC_Value)) THEN
        r_TMR_Triad4_VotedValue := r_TMR_Triad4_ChB_Value;
    ELSE
        r_TMR_Triad4_VotedValue := r_TMR_Triad4_ChC_Value;
    END_IF;
ELSIF (di_TMR_Triad4_DegradedMode = 1) THEN
    (* 1oo2 Degraded Average of Two Healthy Channels *)
    IF b_TMR_Triad4_ChannelFailed_ChA THEN
        r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChB_Value + r_TMR_Triad4_ChC_Value) * 0.50;
    ELSIF b_TMR_Triad4_ChannelFailed_ChB THEN
        r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChA_Value + r_TMR_Triad4_ChC_Value) * 0.50;
    ELSE
        r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChA_Value + r_TMR_Triad4_ChB_Value) * 0.50;
    END_IF;
ELSE
    (* Multi-channel fault: trigger failsafe clamp and alarm *)
    b_EmergencyAbortActive := TRUE;
    r_TMR_Triad4_VotedValue := (r_TMR_Triad4_ChA_Value + r_TMR_Triad4_ChB_Value + r_TMR_Triad4_ChC_Value) / 3.0;
END_IF;

(* --- 2.6 Map Consolidated 2oo3 Transducer Readings to Primary System Registers --- *)
r_EstimatedPressTotalTonnage := r_TMR_Triad1_VotedValue;
r_SlideCornerPosition_LF := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_LF) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_LF);
r_SlideCornerPosition_RF := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_RF) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_RF);
r_SlideCornerPosition_LR := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_LR) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_LR);
r_SlideCornerPosition_RR := r_TMR_Triad3_VotedValue + (r_SlideTiltAngle_Roll_X * r_CornerCoord_X_RR) + (r_SlideTiltAngle_Pitch_Y * r_CornerCoord_Y_RR);

