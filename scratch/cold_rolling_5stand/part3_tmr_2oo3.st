(* ============================================================================================== *)
(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION   *)
(* Evaluates 4 Triple Modular Redundant (TMR) sensor triads across critical process variables.    *)
(* Incorporates pairwise delta deviation checking, 50 ms discrepancy qualification timers,       *)
(* automated faulty channel isolation, bumpless degradation (3ch -> 2ch -> 1ch -> trip), and      *)
(* detailed bitfield diagnostic telemetric logging.                                               *)
(* ============================================================================================== *)

(* ---------------------------------------------------------------------------------------------- *)
(* 2.1 TMR SENSOR TRIAD 1: STAND 5 EXIT THICKNESS X-RAY GAUGES [um] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad1_Sensors[1] := i_rExitThickness_XRay_Triad_A;
r_TMR_Triad1_Sensors[2] := i_rExitThickness_XRay_Triad_B;
r_TMR_Triad1_Sensors[3] := i_rExitThickness_XRay_Triad_C;

b_TMR_Triad1_Valids[1] := i_bExitThickness_XRay_Valid_A AND (r_TMR_Triad1_Sensors[1] >= 100.0) AND (r_TMR_Triad1_Sensors[1] <= 5000.0);
b_TMR_Triad1_Valids[2] := i_bExitThickness_XRay_Valid_B AND (r_TMR_Triad1_Sensors[2] >= 100.0) AND (r_TMR_Triad1_Sensors[2] <= 5000.0);
b_TMR_Triad1_Valids[3] := i_bExitThickness_XRay_Valid_C AND (r_TMR_Triad1_Sensors[3] >= 100.0) AND (r_TMR_Triad1_Sensors[3] <= 5000.0);

IF i_bCmdReset THEN
    b_TMR_Triad1_ChannelFault_A := FALSE;
    b_TMR_Triad1_ChannelFault_B := FALSE;
    b_TMR_Triad1_ChannelFault_C := FALSE;
    r_TMR_Triad1_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad1_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad1_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad1_Sensors[1] >= r_TMR_Triad1_Sensors[2] THEN
    r_TMR_Triad1_DiscrepancyDelta_AB := r_TMR_Triad1_Sensors[1] - r_TMR_Triad1_Sensors[2];
ELSE
    r_TMR_Triad1_DiscrepancyDelta_AB := r_TMR_Triad1_Sensors[2] - r_TMR_Triad1_Sensors[1];
END_IF;

IF r_TMR_Triad1_Sensors[2] >= r_TMR_Triad1_Sensors[3] THEN
    r_TMR_Triad1_DiscrepancyDelta_BC := r_TMR_Triad1_Sensors[2] - r_TMR_Triad1_Sensors[3];
ELSE
    r_TMR_Triad1_DiscrepancyDelta_BC := r_TMR_Triad1_Sensors[3] - r_TMR_Triad1_Sensors[2];
END_IF;

IF r_TMR_Triad1_Sensors[3] >= r_TMR_Triad1_Sensors[1] THEN
    r_TMR_Triad1_DiscrepancyDelta_CA := r_TMR_Triad1_Sensors[3] - r_TMR_Triad1_Sensors[1];
ELSE
    r_TMR_Triad1_DiscrepancyDelta_CA := r_TMR_Triad1_Sensors[1] - r_TMR_Triad1_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad1_DiscrepancyDelta_AB > r_TMR_Triad1_DiscrepancyLimits) AND b_TMR_Triad1_Valids[1] AND b_TMR_Triad1_Valids[2] THEN
    r_TMR_Triad1_DiscrepancyTimer_AB := r_TMR_Triad1_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad1_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad1_DiscrepancyDelta_BC > r_TMR_Triad1_DiscrepancyLimits) AND b_TMR_Triad1_Valids[2] AND b_TMR_Triad1_Valids[3] THEN
    r_TMR_Triad1_DiscrepancyTimer_BC := r_TMR_Triad1_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad1_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad1_DiscrepancyDelta_CA > r_TMR_Triad1_DiscrepancyLimits) AND b_TMR_Triad1_Valids[3] AND b_TMR_Triad1_Valids[1] THEN
    r_TMR_Triad1_DiscrepancyTimer_CA := r_TMR_Triad1_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad1_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad1_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad1_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad1_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad1_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad1_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad1_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad1_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad1_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad1_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad1_Valids[1] AND (NOT b_TMR_Triad1_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad1_Valids[3] AND (NOT b_TMR_Triad1_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad1_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad1_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad1_Sensors[1] >= r_TMR_Triad1_Sensors[2] AND r_TMR_Triad1_Sensors[1] <= r_TMR_Triad1_Sensors[3]) OR
           (r_TMR_Triad1_Sensors[1] >= r_TMR_Triad1_Sensors[3] AND r_TMR_Triad1_Sensors[1] <= r_TMR_Triad1_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[1];
        ELSIF (r_TMR_Triad1_Sensors[2] >= r_TMR_Triad1_Sensors[1] AND r_TMR_Triad1_Sensors[2] <= r_TMR_Triad1_Sensors[3]) OR
              (r_TMR_Triad1_Sensors[2] >= r_TMR_Triad1_Sensors[3] AND r_TMR_Triad1_Sensors[2] <= r_TMR_Triad1_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad1_Valids[1] AND (NOT b_TMR_Triad1_ChannelFault_A) AND
           b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad1_Sensors[1] + r_TMR_Triad1_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) AND
              b_TMR_Triad1_Valids[3] AND (NOT b_TMR_Triad1_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad1_Sensors[2] + r_TMR_Triad1_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad1_Sensors[1] + r_TMR_Triad1_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad1_Valids[1] AND (NOT b_TMR_Triad1_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[1];
        ELSIF b_TMR_Triad1_Valids[2] AND (NOT b_TMR_Triad1_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad1_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad1_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 25.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad1_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad1_VotedOutput := r_TMR_Triad1_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad1_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad1_VotedOutput := r_TMR_Triad1_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad1_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rExitThickness_Voted := r_TMR_Triad1_VotedOutput;

(* ---------------------------------------------------------------------------------------------- *)
(* 2.2 TMR SENSOR TRIAD 2: STAND 1 ROLL SEPARATING FORCE LOAD CELLS [kN] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad2_Sensors[1] := i_rStand1_RollForce_Triad_A;
r_TMR_Triad2_Sensors[2] := i_rStand1_RollForce_Triad_B;
r_TMR_Triad2_Sensors[3] := i_rStand1_RollForce_Triad_C;

b_TMR_Triad2_Valids[1] := i_bStand1_RollForce_Valid_A AND (r_TMR_Triad2_Sensors[1] >= 500.0) AND (r_TMR_Triad2_Sensors[1] <= 35000.0);
b_TMR_Triad2_Valids[2] := i_bStand1_RollForce_Valid_B AND (r_TMR_Triad2_Sensors[2] >= 500.0) AND (r_TMR_Triad2_Sensors[2] <= 35000.0);
b_TMR_Triad2_Valids[3] := i_bStand1_RollForce_Valid_C AND (r_TMR_Triad2_Sensors[3] >= 500.0) AND (r_TMR_Triad2_Sensors[3] <= 35000.0);

IF i_bCmdReset THEN
    b_TMR_Triad2_ChannelFault_A := FALSE;
    b_TMR_Triad2_ChannelFault_B := FALSE;
    b_TMR_Triad2_ChannelFault_C := FALSE;
    r_TMR_Triad2_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad2_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad2_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad2_Sensors[1] >= r_TMR_Triad2_Sensors[2] THEN
    r_TMR_Triad2_DiscrepancyDelta_AB := r_TMR_Triad2_Sensors[1] - r_TMR_Triad2_Sensors[2];
ELSE
    r_TMR_Triad2_DiscrepancyDelta_AB := r_TMR_Triad2_Sensors[2] - r_TMR_Triad2_Sensors[1];
END_IF;

IF r_TMR_Triad2_Sensors[2] >= r_TMR_Triad2_Sensors[3] THEN
    r_TMR_Triad2_DiscrepancyDelta_BC := r_TMR_Triad2_Sensors[2] - r_TMR_Triad2_Sensors[3];
ELSE
    r_TMR_Triad2_DiscrepancyDelta_BC := r_TMR_Triad2_Sensors[3] - r_TMR_Triad2_Sensors[2];
END_IF;

IF r_TMR_Triad2_Sensors[3] >= r_TMR_Triad2_Sensors[1] THEN
    r_TMR_Triad2_DiscrepancyDelta_CA := r_TMR_Triad2_Sensors[3] - r_TMR_Triad2_Sensors[1];
ELSE
    r_TMR_Triad2_DiscrepancyDelta_CA := r_TMR_Triad2_Sensors[1] - r_TMR_Triad2_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad2_DiscrepancyDelta_AB > r_TMR_Triad2_DiscrepancyLimits) AND b_TMR_Triad2_Valids[1] AND b_TMR_Triad2_Valids[2] THEN
    r_TMR_Triad2_DiscrepancyTimer_AB := r_TMR_Triad2_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad2_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad2_DiscrepancyDelta_BC > r_TMR_Triad2_DiscrepancyLimits) AND b_TMR_Triad2_Valids[2] AND b_TMR_Triad2_Valids[3] THEN
    r_TMR_Triad2_DiscrepancyTimer_BC := r_TMR_Triad2_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad2_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad2_DiscrepancyDelta_CA > r_TMR_Triad2_DiscrepancyLimits) AND b_TMR_Triad2_Valids[3] AND b_TMR_Triad2_Valids[1] THEN
    r_TMR_Triad2_DiscrepancyTimer_CA := r_TMR_Triad2_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad2_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad2_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad2_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad2_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad2_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad2_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad2_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad2_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad2_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad2_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad2_Valids[1] AND (NOT b_TMR_Triad2_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad2_Valids[3] AND (NOT b_TMR_Triad2_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad2_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad2_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad2_Sensors[1] >= r_TMR_Triad2_Sensors[2] AND r_TMR_Triad2_Sensors[1] <= r_TMR_Triad2_Sensors[3]) OR
           (r_TMR_Triad2_Sensors[1] >= r_TMR_Triad2_Sensors[3] AND r_TMR_Triad2_Sensors[1] <= r_TMR_Triad2_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[1];
        ELSIF (r_TMR_Triad2_Sensors[2] >= r_TMR_Triad2_Sensors[1] AND r_TMR_Triad2_Sensors[2] <= r_TMR_Triad2_Sensors[3]) OR
              (r_TMR_Triad2_Sensors[2] >= r_TMR_Triad2_Sensors[3] AND r_TMR_Triad2_Sensors[2] <= r_TMR_Triad2_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad2_Valids[1] AND (NOT b_TMR_Triad2_ChannelFault_A) AND
           b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad2_Sensors[1] + r_TMR_Triad2_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) AND
              b_TMR_Triad2_Valids[3] AND (NOT b_TMR_Triad2_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad2_Sensors[2] + r_TMR_Triad2_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad2_Sensors[1] + r_TMR_Triad2_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad2_Valids[1] AND (NOT b_TMR_Triad2_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[1];
        ELSIF b_TMR_Triad2_Valids[2] AND (NOT b_TMR_Triad2_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad2_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad2_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 500.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad2_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad2_VotedOutput := r_TMR_Triad2_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad2_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad2_VotedOutput := r_TMR_Triad2_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad2_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rStand1_RollForce_Voted := r_TMR_Triad2_VotedOutput;

(* ---------------------------------------------------------------------------------------------- *)
(* 2.3 TMR SENSOR TRIAD 3: STAND 4-5 INTER-STAND STRIP TENSION LOAD CELLS [kN] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad3_Sensors[1] := i_rTension_S4S5_Triad_A;
r_TMR_Triad3_Sensors[2] := i_rTension_S4S5_Triad_B;
r_TMR_Triad3_Sensors[3] := i_rTension_S4S5_Triad_C;

b_TMR_Triad3_Valids[1] := i_bTension_S4S5_Valid_A AND (r_TMR_Triad3_Sensors[1] >= 10.0) AND (r_TMR_Triad3_Sensors[1] <= 450.0);
b_TMR_Triad3_Valids[2] := i_bTension_S4S5_Valid_B AND (r_TMR_Triad3_Sensors[2] >= 10.0) AND (r_TMR_Triad3_Sensors[2] <= 450.0);
b_TMR_Triad3_Valids[3] := i_bTension_S4S5_Valid_C AND (r_TMR_Triad3_Sensors[3] >= 10.0) AND (r_TMR_Triad3_Sensors[3] <= 450.0);

IF i_bCmdReset THEN
    b_TMR_Triad3_ChannelFault_A := FALSE;
    b_TMR_Triad3_ChannelFault_B := FALSE;
    b_TMR_Triad3_ChannelFault_C := FALSE;
    r_TMR_Triad3_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad3_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad3_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad3_Sensors[1] >= r_TMR_Triad3_Sensors[2] THEN
    r_TMR_Triad3_DiscrepancyDelta_AB := r_TMR_Triad3_Sensors[1] - r_TMR_Triad3_Sensors[2];
ELSE
    r_TMR_Triad3_DiscrepancyDelta_AB := r_TMR_Triad3_Sensors[2] - r_TMR_Triad3_Sensors[1];
END_IF;

IF r_TMR_Triad3_Sensors[2] >= r_TMR_Triad3_Sensors[3] THEN
    r_TMR_Triad3_DiscrepancyDelta_BC := r_TMR_Triad3_Sensors[2] - r_TMR_Triad3_Sensors[3];
ELSE
    r_TMR_Triad3_DiscrepancyDelta_BC := r_TMR_Triad3_Sensors[3] - r_TMR_Triad3_Sensors[2];
END_IF;

IF r_TMR_Triad3_Sensors[3] >= r_TMR_Triad3_Sensors[1] THEN
    r_TMR_Triad3_DiscrepancyDelta_CA := r_TMR_Triad3_Sensors[3] - r_TMR_Triad3_Sensors[1];
ELSE
    r_TMR_Triad3_DiscrepancyDelta_CA := r_TMR_Triad3_Sensors[1] - r_TMR_Triad3_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad3_DiscrepancyDelta_AB > r_TMR_Triad3_DiscrepancyLimits) AND b_TMR_Triad3_Valids[1] AND b_TMR_Triad3_Valids[2] THEN
    r_TMR_Triad3_DiscrepancyTimer_AB := r_TMR_Triad3_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad3_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad3_DiscrepancyDelta_BC > r_TMR_Triad3_DiscrepancyLimits) AND b_TMR_Triad3_Valids[2] AND b_TMR_Triad3_Valids[3] THEN
    r_TMR_Triad3_DiscrepancyTimer_BC := r_TMR_Triad3_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad3_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad3_DiscrepancyDelta_CA > r_TMR_Triad3_DiscrepancyLimits) AND b_TMR_Triad3_Valids[3] AND b_TMR_Triad3_Valids[1] THEN
    r_TMR_Triad3_DiscrepancyTimer_CA := r_TMR_Triad3_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad3_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad3_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad3_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad3_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad3_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad3_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad3_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad3_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad3_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad3_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad3_Valids[1] AND (NOT b_TMR_Triad3_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad3_Valids[3] AND (NOT b_TMR_Triad3_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad3_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad3_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad3_Sensors[1] >= r_TMR_Triad3_Sensors[2] AND r_TMR_Triad3_Sensors[1] <= r_TMR_Triad3_Sensors[3]) OR
           (r_TMR_Triad3_Sensors[1] >= r_TMR_Triad3_Sensors[3] AND r_TMR_Triad3_Sensors[1] <= r_TMR_Triad3_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[1];
        ELSIF (r_TMR_Triad3_Sensors[2] >= r_TMR_Triad3_Sensors[1] AND r_TMR_Triad3_Sensors[2] <= r_TMR_Triad3_Sensors[3]) OR
              (r_TMR_Triad3_Sensors[2] >= r_TMR_Triad3_Sensors[3] AND r_TMR_Triad3_Sensors[2] <= r_TMR_Triad3_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad3_Valids[1] AND (NOT b_TMR_Triad3_ChannelFault_A) AND
           b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad3_Sensors[1] + r_TMR_Triad3_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) AND
              b_TMR_Triad3_Valids[3] AND (NOT b_TMR_Triad3_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad3_Sensors[2] + r_TMR_Triad3_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad3_Sensors[1] + r_TMR_Triad3_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad3_Valids[1] AND (NOT b_TMR_Triad3_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[1];
        ELSIF b_TMR_Triad3_Valids[2] AND (NOT b_TMR_Triad3_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad3_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad3_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 15.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad3_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad3_VotedOutput := r_TMR_Triad3_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad3_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad3_VotedOutput := r_TMR_Triad3_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad3_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rTension_S4S5_Voted := r_TMR_Triad3_VotedOutput;

(* ---------------------------------------------------------------------------------------------- *)
(* 2.4 TMR SENSOR TRIAD 4: HYDRAULIC HAGC HIGH-PRESSURE SUPPLY TRANSDUCERS [bar] *)
(* ---------------------------------------------------------------------------------------------- *)
r_TMR_Triad4_Sensors[1] := i_rHydraulicPressure_Triad_A;
r_TMR_Triad4_Sensors[2] := i_rHydraulicPressure_Triad_B;
r_TMR_Triad4_Sensors[3] := i_rHydraulicPressure_Triad_C;

b_TMR_Triad4_Valids[1] := i_bHydraulicPressure_Valid_A AND (r_TMR_Triad4_Sensors[1] >= 50.0) AND (r_TMR_Triad4_Sensors[1] <= 350.0);
b_TMR_Triad4_Valids[2] := i_bHydraulicPressure_Valid_B AND (r_TMR_Triad4_Sensors[2] >= 50.0) AND (r_TMR_Triad4_Sensors[2] <= 350.0);
b_TMR_Triad4_Valids[3] := i_bHydraulicPressure_Valid_C AND (r_TMR_Triad4_Sensors[3] >= 50.0) AND (r_TMR_Triad4_Sensors[3] <= 350.0);

IF i_bCmdReset THEN
    b_TMR_Triad4_ChannelFault_A := FALSE;
    b_TMR_Triad4_ChannelFault_B := FALSE;
    b_TMR_Triad4_ChannelFault_C := FALSE;
    r_TMR_Triad4_DiscrepancyTimer_AB := 0.0;
    r_TMR_Triad4_DiscrepancyTimer_BC := 0.0;
    r_TMR_Triad4_DiscrepancyTimer_CA := 0.0;
END_IF;

IF r_TMR_Triad4_Sensors[1] >= r_TMR_Triad4_Sensors[2] THEN
    r_TMR_Triad4_DiscrepancyDelta_AB := r_TMR_Triad4_Sensors[1] - r_TMR_Triad4_Sensors[2];
ELSE
    r_TMR_Triad4_DiscrepancyDelta_AB := r_TMR_Triad4_Sensors[2] - r_TMR_Triad4_Sensors[1];
END_IF;

IF r_TMR_Triad4_Sensors[2] >= r_TMR_Triad4_Sensors[3] THEN
    r_TMR_Triad4_DiscrepancyDelta_BC := r_TMR_Triad4_Sensors[2] - r_TMR_Triad4_Sensors[3];
ELSE
    r_TMR_Triad4_DiscrepancyDelta_BC := r_TMR_Triad4_Sensors[3] - r_TMR_Triad4_Sensors[2];
END_IF;

IF r_TMR_Triad4_Sensors[3] >= r_TMR_Triad4_Sensors[1] THEN
    r_TMR_Triad4_DiscrepancyDelta_CA := r_TMR_Triad4_Sensors[3] - r_TMR_Triad4_Sensors[1];
ELSE
    r_TMR_Triad4_DiscrepancyDelta_CA := r_TMR_Triad4_Sensors[1] - r_TMR_Triad4_Sensors[3];
END_IF;

(* --- Pairwise Persistent Discrepancy Timers --- *)
IF (r_TMR_Triad4_DiscrepancyDelta_AB > r_TMR_Triad4_DiscrepancyLimits) AND b_TMR_Triad4_Valids[1] AND b_TMR_Triad4_Valids[2] THEN
    r_TMR_Triad4_DiscrepancyTimer_AB := r_TMR_Triad4_DiscrepancyTimer_AB + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad4_DiscrepancyTimer_AB := 0.0;
END_IF;

IF (r_TMR_Triad4_DiscrepancyDelta_BC > r_TMR_Triad4_DiscrepancyLimits) AND b_TMR_Triad4_Valids[2] AND b_TMR_Triad4_Valids[3] THEN
    r_TMR_Triad4_DiscrepancyTimer_BC := r_TMR_Triad4_DiscrepancyTimer_BC + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad4_DiscrepancyTimer_BC := 0.0;
END_IF;

IF (r_TMR_Triad4_DiscrepancyDelta_CA > r_TMR_Triad4_DiscrepancyLimits) AND b_TMR_Triad4_Valids[3] AND b_TMR_Triad4_Valids[1] THEN
    r_TMR_Triad4_DiscrepancyTimer_CA := r_TMR_Triad4_DiscrepancyTimer_CA + i_rCycleTimeDelta_Sec;
ELSE
    r_TMR_Triad4_DiscrepancyTimer_CA := 0.0;
END_IF;

(* --- Discrepancy Channel Isolation Logic --- *)
IF (r_TMR_Triad4_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad4_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad4_ChannelFault_A := TRUE; (* Channel A deviated from both B and C *)
END_IF;

IF (r_TMR_Triad4_DiscrepancyTimer_AB >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad4_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad4_ChannelFault_B := TRUE; (* Channel B deviated from both A and C *)
END_IF;

IF (r_TMR_Triad4_DiscrepancyTimer_BC >= r_TMR_DiscrepancyTripTimeLimit) AND (r_TMR_Triad4_DiscrepancyTimer_CA >= r_TMR_DiscrepancyTripTimeLimit) THEN
    b_TMR_Triad4_ChannelFault_C := TRUE; (* Channel C deviated from both B and A *)
END_IF;

(* --- Determine Active Voting Mode --- *)
di_LoopIndex_i := 0;
IF b_TMR_Triad4_Valids[1] AND (NOT b_TMR_Triad4_ChannelFault_A) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
IF b_TMR_Triad4_Valids[3] AND (NOT b_TMR_Triad4_ChannelFault_C) THEN
    di_LoopIndex_i := di_LoopIndex_i + 1;
END_IF;
di_TMR_Triad4_VotingMode := di_LoopIndex_i;

(* --- Multi-Tier Voting Synthesis Execution --- *)
CASE di_TMR_Triad4_VotingMode OF
    3: (* 2oo3 Median Voting (All 3 Channels Healthy) *)
        IF (r_TMR_Triad4_Sensors[1] >= r_TMR_Triad4_Sensors[2] AND r_TMR_Triad4_Sensors[1] <= r_TMR_Triad4_Sensors[3]) OR
           (r_TMR_Triad4_Sensors[1] >= r_TMR_Triad4_Sensors[3] AND r_TMR_Triad4_Sensors[1] <= r_TMR_Triad4_Sensors[2]) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[1];
        ELSIF (r_TMR_Triad4_Sensors[2] >= r_TMR_Triad4_Sensors[1] AND r_TMR_Triad4_Sensors[2] <= r_TMR_Triad4_Sensors[3]) OR
              (r_TMR_Triad4_Sensors[2] >= r_TMR_Triad4_Sensors[3] AND r_TMR_Triad4_Sensors[2] <= r_TMR_Triad4_Sensors[1]) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[3];
        END_IF;

    2: (* 1oo2 Degraded Average Voting (Two Channels Healthy) *)
        IF b_TMR_Triad4_Valids[1] AND (NOT b_TMR_Triad4_ChannelFault_A) AND
           b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) THEN
            r_UtilityTempReal1 := (r_TMR_Triad4_Sensors[1] + r_TMR_Triad4_Sensors[2]) * 0.5;
        ELSIF b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) AND
              b_TMR_Triad4_Valids[3] AND (NOT b_TMR_Triad4_ChannelFault_C) THEN
            r_UtilityTempReal1 := (r_TMR_Triad4_Sensors[2] + r_TMR_Triad4_Sensors[3]) * 0.5;
        ELSE
            r_UtilityTempReal1 := (r_TMR_Triad4_Sensors[1] + r_TMR_Triad4_Sensors[3]) * 0.5;
        END_IF;

    1: (* 1oo1 Highly Degraded Fallback Mode (Single Channel Remaining) *)
        IF b_TMR_Triad4_Valids[1] AND (NOT b_TMR_Triad4_ChannelFault_A) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[1];
        ELSIF b_TMR_Triad4_Valids[2] AND (NOT b_TMR_Triad4_ChannelFault_B) THEN
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[2];
        ELSE
            r_UtilityTempReal1 := r_TMR_Triad4_Sensors[3];
        END_IF;

    ELSE (* 0: Tripped Mode - All Channels Failed or Discrepant *)
        r_UtilityTempReal1 := r_TMR_Triad4_VotedOutput; (* Hold last valid reading *)
        IF idx = 1 OR idx = 4 THEN
            b_FastAbortTrigger := TRUE; (* Critical loss of AGC sensor initiates trip *)
        END_IF;
END_CASE;

(* --- Bumpless Dynamic Transition Slew Filter --- *)
r_UtilityTempReal2 := 20.0 * i_rCycleTimeDelta_Sec;
IF (r_UtilityTempReal1 - r_TMR_Triad4_VotedOutput) > r_UtilityTempReal2 THEN
    r_TMR_Triad4_VotedOutput := r_TMR_Triad4_VotedOutput + r_UtilityTempReal2;
ELSIF (r_TMR_Triad4_VotedOutput - r_UtilityTempReal1) > r_UtilityTempReal2 THEN
    r_TMR_Triad4_VotedOutput := r_TMR_Triad4_VotedOutput - r_UtilityTempReal2;
ELSE
    r_TMR_Triad4_VotedOutput := r_UtilityTempReal1;
END_IF;

o_rHydraulicPressure_Voted := r_TMR_Triad4_VotedOutput;

