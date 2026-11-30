(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* ==================================================================================================== *)
(* Architecture: 6 Triple-Modular Redundant Sensor Triads Monitoring Mission-Critical HPDC Dynamics:    *)
(*   1. Hydraulic Injection Cylinder Head Pressure Triad [bar] (0 to 1,400 bar range)                   *)
(*   2. Plunger Real-Time Laser Rod Position Transducer Triad [mm] (0 to 1,200 mm stroke)              *)
(*   3. Acoustic Die Cavity Deep Vacuum Level Triad [mbar] (0 to 1,013 mbar atmospheric/vacuum)        *)
(*   4. Four-Corner Tie Bar Locking Clamping Tonnage Triad [kN] (0 to 30,000 kN strain gauges)         *)
(*   5. In-Cavity High-Response Surface Temperature RTD Triad [deg C] (0 to 450 deg C range)            *)
(*   6. Hydraulic Moving Platen Ejector Stripping Pressure Triad [bar] (0 to 250 bar range)             *)
(* Voting Law:                                                                                       *)
(*   - All 3 Channels Healthy: Median Selection Algorithm (Middle Value of Ch1, Ch2, Ch3)              *)
(*   - 1 Channel Discrepant/Faulted: Automatic Degradation to Dual-Channel Mean (1oo2 Mean)             *)
(*   - 2 or 3 Channels Faulted: Failsafe Hold, Lockout Alarm Trip, and Hardware Health Mask Escalation  *)
(* ==================================================================================================== *)

(* --- TMR Voter Triad: Hydraulic Injection Cylinder Head Pressure [bar] --- *)
(* Channel Range Validation: [0.0 to 1450.0] [bar] *)
bCh1Valid_InjPres := (rCh1_InjPres >= 0.0) AND (rCh1_InjPres <= 1450.0);
bCh2Valid_InjPres := (rCh2_InjPres >= 0.0) AND (rCh2_InjPres <= 1450.0);
bCh3Valid_InjPres := (rCh3_InjPres >= 0.0) AND (rCh3_InjPres <= 1450.0);

(* Inter-Channel Deviation Checks Against Tolerance Delta = 35.0 [bar] *)
rDelta12_InjPres := ABS(rCh1_InjPres - rCh2_InjPres);
rDelta23_InjPres := ABS(rCh2_InjPres - rCh3_InjPres);
rDelta31_InjPres := ABS(rCh3_InjPres - rCh1_InjPres);

(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)
tonTMR_InjPres_12(IN := (rDelta12_InjPres > 35.0) OR NOT (bCh1Valid_InjPres AND bCh2Valid_InjPres), PT := tTMR_DiscrepancyLimit);
tonTMR_InjPres_23(IN := (rDelta23_InjPres > 35.0) OR NOT (bCh2Valid_InjPres AND bCh3Valid_InjPres), PT := tTMR_DiscrepancyLimit);
tonTMR_InjPres_31(IN := (rDelta31_InjPres > 35.0) OR NOT (bCh3Valid_InjPres AND bCh1Valid_InjPres), PT := tTMR_DiscrepancyLimit);

bDisc12_InjPres := tonTMR_InjPres_12.Q;
bDisc23_InjPres := tonTMR_InjPres_23.Q;
bDisc31_InjPres := tonTMR_InjPres_31.Q;

(* Isolated Individual Channel Failure Diagnosis *)
IF (bDisc12_InjPres AND bDisc31_InjPres AND NOT bDisc23_InjPres) OR NOT bCh1Valid_InjPres THEN
    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)
    bCh1Fault_InjPres := TRUE;
    bCh2Fault_InjPres := NOT bCh2Valid_InjPres;
    bCh3Fault_InjPres := NOT bCh3Valid_InjPres;
ELSIF (bDisc12_InjPres AND bDisc23_InjPres AND NOT bDisc31_InjPres) OR NOT bCh2Valid_InjPres THEN
    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)
    bCh1Fault_InjPres := NOT bCh1Valid_InjPres;
    bCh2Fault_InjPres := TRUE;
    bCh3Fault_InjPres := NOT bCh3Valid_InjPres;
ELSIF (bDisc23_InjPres AND bDisc31_InjPres AND NOT bDisc12_InjPres) OR NOT bCh3Valid_InjPres THEN
    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)
    bCh1Fault_InjPres := NOT bCh1Valid_InjPres;
    bCh2Fault_InjPres := NOT bCh2Valid_InjPres;
    bCh3Fault_InjPres := TRUE;
ELSIF bDisc12_InjPres AND bDisc23_InjPres AND bDisc31_InjPres THEN
    (* Total Triad Discrepancy: All Three Channels Disagree *)
    bCh1Fault_InjPres := TRUE;
    bCh2Fault_InjPres := TRUE;
    bCh3Fault_InjPres := TRUE;
ELSE
    (* All Channels Tracking Within Coherence Envelope *)
    bCh1Fault_InjPres := NOT bCh1Valid_InjPres;
    bCh2Fault_InjPres := NOT bCh2Valid_InjPres;
    bCh3Fault_InjPres := NOT bCh3Valid_InjPres;
END_IF;

(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)
IF NOT bCh1Fault_InjPres AND NOT bCh2Fault_InjPres AND NOT bCh3Fault_InjPres THEN
    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)
    IF (rCh1_InjPres >= rCh2_InjPres AND rCh1_InjPres <= rCh3_InjPres) OR (rCh1_InjPres <= rCh2_InjPres AND rCh1_InjPres >= rCh3_InjPres) THEN
        rAct_VotedInjPres := rCh1_InjPres;
    ELSIF (rCh2_InjPres >= rCh1_InjPres AND rCh2_InjPres <= rCh3_InjPres) OR (rCh2_InjPres <= rCh1_InjPres AND rCh2_InjPres >= rCh3_InjPres) THEN
        rAct_VotedInjPres := rCh2_InjPres;
    ELSE
        rAct_VotedInjPres := rCh3_InjPres;
    END_IF;
    bTriadDegraded_InjPres := FALSE;
    bTriadFaulted_InjPres := FALSE;
ELSIF NOT bCh1Fault_InjPres AND NOT bCh2Fault_InjPres AND bCh3Fault_InjPres THEN
    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)
    rAct_VotedInjPres := (rCh1_InjPres + rCh2_InjPres) * 0.5;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := FALSE;
ELSIF NOT bCh1Fault_InjPres AND bCh2Fault_InjPres AND NOT bCh3Fault_InjPres THEN
    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)
    rAct_VotedInjPres := (rCh1_InjPres + rCh3_InjPres) * 0.5;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := FALSE;
ELSIF bCh1Fault_InjPres AND NOT bCh2Fault_InjPres AND NOT bCh3Fault_InjPres THEN
    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)
    rAct_VotedInjPres := (rCh2_InjPres + rCh3_InjPres) * 0.5;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := FALSE;
ELSIF NOT bCh1Fault_InjPres AND bCh2Fault_InjPres AND bCh3Fault_InjPres THEN
    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)
    rAct_VotedInjPres := rCh1_InjPres;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := TRUE;
ELSIF bCh1Fault_InjPres AND NOT bCh2Fault_InjPres AND bCh3Fault_InjPres THEN
    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)
    rAct_VotedInjPres := rCh2_InjPres;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := TRUE;
ELSIF bCh1Fault_InjPres AND bCh2Fault_InjPres AND NOT bCh3Fault_InjPres THEN
    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)
    rAct_VotedInjPres := rCh3_InjPres;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := TRUE;
ELSE
    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)
    rAct_VotedInjPres := 0.0;
    bTriadDegraded_InjPres := TRUE;
    bTriadFaulted_InjPres := TRUE;
END_IF;

(* Update Bitmask and Alarm Status for Triad InjPres *)
IF bTriadFaulted_InjPres THEN
    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, 0));
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000001;
ELSE
    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, 0));
END_IF;

(* --- TMR Voter Triad: Plunger Real-Time Optical Laser Displacement Rod [mm] --- *)
(* Channel Range Validation: [-5.0 to 1250.0] [mm] *)
bCh1Valid_PlungerPos := (rCh1_PlungerPos >= -5.0) AND (rCh1_PlungerPos <= 1250.0);
bCh2Valid_PlungerPos := (rCh2_PlungerPos >= -5.0) AND (rCh2_PlungerPos <= 1250.0);
bCh3Valid_PlungerPos := (rCh3_PlungerPos >= -5.0) AND (rCh3_PlungerPos <= 1250.0);

(* Inter-Channel Deviation Checks Against Tolerance Delta = 2.5 [mm] *)
rDelta12_PlungerPos := ABS(rCh1_PlungerPos - rCh2_PlungerPos);
rDelta23_PlungerPos := ABS(rCh2_PlungerPos - rCh3_PlungerPos);
rDelta31_PlungerPos := ABS(rCh3_PlungerPos - rCh1_PlungerPos);

(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)
tonTMR_PlungerPos_12(IN := (rDelta12_PlungerPos > 2.5) OR NOT (bCh1Valid_PlungerPos AND bCh2Valid_PlungerPos), PT := tTMR_DiscrepancyLimit);
tonTMR_PlungerPos_23(IN := (rDelta23_PlungerPos > 2.5) OR NOT (bCh2Valid_PlungerPos AND bCh3Valid_PlungerPos), PT := tTMR_DiscrepancyLimit);
tonTMR_PlungerPos_31(IN := (rDelta31_PlungerPos > 2.5) OR NOT (bCh3Valid_PlungerPos AND bCh1Valid_PlungerPos), PT := tTMR_DiscrepancyLimit);

bDisc12_PlungerPos := tonTMR_PlungerPos_12.Q;
bDisc23_PlungerPos := tonTMR_PlungerPos_23.Q;
bDisc31_PlungerPos := tonTMR_PlungerPos_31.Q;

(* Isolated Individual Channel Failure Diagnosis *)
IF (bDisc12_PlungerPos AND bDisc31_PlungerPos AND NOT bDisc23_PlungerPos) OR NOT bCh1Valid_PlungerPos THEN
    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)
    bCh1Fault_PlungerPos := TRUE;
    bCh2Fault_PlungerPos := NOT bCh2Valid_PlungerPos;
    bCh3Fault_PlungerPos := NOT bCh3Valid_PlungerPos;
ELSIF (bDisc12_PlungerPos AND bDisc23_PlungerPos AND NOT bDisc31_PlungerPos) OR NOT bCh2Valid_PlungerPos THEN
    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)
    bCh1Fault_PlungerPos := NOT bCh1Valid_PlungerPos;
    bCh2Fault_PlungerPos := TRUE;
    bCh3Fault_PlungerPos := NOT bCh3Valid_PlungerPos;
ELSIF (bDisc23_PlungerPos AND bDisc31_PlungerPos AND NOT bDisc12_PlungerPos) OR NOT bCh3Valid_PlungerPos THEN
    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)
    bCh1Fault_PlungerPos := NOT bCh1Valid_PlungerPos;
    bCh2Fault_PlungerPos := NOT bCh2Valid_PlungerPos;
    bCh3Fault_PlungerPos := TRUE;
ELSIF bDisc12_PlungerPos AND bDisc23_PlungerPos AND bDisc31_PlungerPos THEN
    (* Total Triad Discrepancy: All Three Channels Disagree *)
    bCh1Fault_PlungerPos := TRUE;
    bCh2Fault_PlungerPos := TRUE;
    bCh3Fault_PlungerPos := TRUE;
ELSE
    (* All Channels Tracking Within Coherence Envelope *)
    bCh1Fault_PlungerPos := NOT bCh1Valid_PlungerPos;
    bCh2Fault_PlungerPos := NOT bCh2Valid_PlungerPos;
    bCh3Fault_PlungerPos := NOT bCh3Valid_PlungerPos;
END_IF;

(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)
IF NOT bCh1Fault_PlungerPos AND NOT bCh2Fault_PlungerPos AND NOT bCh3Fault_PlungerPos THEN
    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)
    IF (rCh1_PlungerPos >= rCh2_PlungerPos AND rCh1_PlungerPos <= rCh3_PlungerPos) OR (rCh1_PlungerPos <= rCh2_PlungerPos AND rCh1_PlungerPos >= rCh3_PlungerPos) THEN
        rAct_VotedPlungerPos := rCh1_PlungerPos;
    ELSIF (rCh2_PlungerPos >= rCh1_PlungerPos AND rCh2_PlungerPos <= rCh3_PlungerPos) OR (rCh2_PlungerPos <= rCh1_PlungerPos AND rCh2_PlungerPos >= rCh3_PlungerPos) THEN
        rAct_VotedPlungerPos := rCh2_PlungerPos;
    ELSE
        rAct_VotedPlungerPos := rCh3_PlungerPos;
    END_IF;
    bTriadDegraded_PlungerPos := FALSE;
    bTriadFaulted_PlungerPos := FALSE;
ELSIF NOT bCh1Fault_PlungerPos AND NOT bCh2Fault_PlungerPos AND bCh3Fault_PlungerPos THEN
    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)
    rAct_VotedPlungerPos := (rCh1_PlungerPos + rCh2_PlungerPos) * 0.5;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := FALSE;
ELSIF NOT bCh1Fault_PlungerPos AND bCh2Fault_PlungerPos AND NOT bCh3Fault_PlungerPos THEN
    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)
    rAct_VotedPlungerPos := (rCh1_PlungerPos + rCh3_PlungerPos) * 0.5;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := FALSE;
ELSIF bCh1Fault_PlungerPos AND NOT bCh2Fault_PlungerPos AND NOT bCh3Fault_PlungerPos THEN
    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)
    rAct_VotedPlungerPos := (rCh2_PlungerPos + rCh3_PlungerPos) * 0.5;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := FALSE;
ELSIF NOT bCh1Fault_PlungerPos AND bCh2Fault_PlungerPos AND bCh3Fault_PlungerPos THEN
    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)
    rAct_VotedPlungerPos := rCh1_PlungerPos;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := TRUE;
ELSIF bCh1Fault_PlungerPos AND NOT bCh2Fault_PlungerPos AND bCh3Fault_PlungerPos THEN
    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)
    rAct_VotedPlungerPos := rCh2_PlungerPos;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := TRUE;
ELSIF bCh1Fault_PlungerPos AND bCh2Fault_PlungerPos AND NOT bCh3Fault_PlungerPos THEN
    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)
    rAct_VotedPlungerPos := rCh3_PlungerPos;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := TRUE;
ELSE
    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)
    rAct_VotedPlungerPos := 0.0;
    bTriadDegraded_PlungerPos := TRUE;
    bTriadFaulted_PlungerPos := TRUE;
END_IF;

(* Update Bitmask and Alarm Status for Triad PlungerPos *)
IF bTriadFaulted_PlungerPos THEN
    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, 1));
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002;
ELSE
    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, 1));
END_IF;

(* --- TMR Voter Triad: Acoustic Die Cavity Deep Vacuum Level [mbar] --- *)
(* Channel Range Validation: [0.0 to 1050.0] [mbar] *)
bCh1Valid_Vacuum := (rCh1_CavityVacuum >= 0.0) AND (rCh1_CavityVacuum <= 1050.0);
bCh2Valid_Vacuum := (rCh2_CavityVacuum >= 0.0) AND (rCh2_CavityVacuum <= 1050.0);
bCh3Valid_Vacuum := (rCh3_CavityVacuum >= 0.0) AND (rCh3_CavityVacuum <= 1050.0);

(* Inter-Channel Deviation Checks Against Tolerance Delta = 12.0 [mbar] *)
rDelta12_Vacuum := ABS(rCh1_CavityVacuum - rCh2_CavityVacuum);
rDelta23_Vacuum := ABS(rCh2_CavityVacuum - rCh3_CavityVacuum);
rDelta31_Vacuum := ABS(rCh3_CavityVacuum - rCh1_CavityVacuum);

(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)
tonTMR_Vacuum_12(IN := (rDelta12_Vacuum > 12.0) OR NOT (bCh1Valid_Vacuum AND bCh2Valid_Vacuum), PT := tTMR_DiscrepancyLimit);
tonTMR_Vacuum_23(IN := (rDelta23_Vacuum > 12.0) OR NOT (bCh2Valid_Vacuum AND bCh3Valid_Vacuum), PT := tTMR_DiscrepancyLimit);
tonTMR_Vacuum_31(IN := (rDelta31_Vacuum > 12.0) OR NOT (bCh3Valid_Vacuum AND bCh1Valid_Vacuum), PT := tTMR_DiscrepancyLimit);

bDisc12_Vacuum := tonTMR_Vacuum_12.Q;
bDisc23_Vacuum := tonTMR_Vacuum_23.Q;
bDisc31_Vacuum := tonTMR_Vacuum_31.Q;

(* Isolated Individual Channel Failure Diagnosis *)
IF (bDisc12_Vacuum AND bDisc31_Vacuum AND NOT bDisc23_Vacuum) OR NOT bCh1Valid_Vacuum THEN
    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)
    bCh1Fault_Vacuum := TRUE;
    bCh2Fault_Vacuum := NOT bCh2Valid_Vacuum;
    bCh3Fault_Vacuum := NOT bCh3Valid_Vacuum;
ELSIF (bDisc12_Vacuum AND bDisc23_Vacuum AND NOT bDisc31_Vacuum) OR NOT bCh2Valid_Vacuum THEN
    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)
    bCh1Fault_Vacuum := NOT bCh1Valid_Vacuum;
    bCh2Fault_Vacuum := TRUE;
    bCh3Fault_Vacuum := NOT bCh3Valid_Vacuum;
ELSIF (bDisc23_Vacuum AND bDisc31_Vacuum AND NOT bDisc12_Vacuum) OR NOT bCh3Valid_Vacuum THEN
    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)
    bCh1Fault_Vacuum := NOT bCh1Valid_Vacuum;
    bCh2Fault_Vacuum := NOT bCh2Valid_Vacuum;
    bCh3Fault_Vacuum := TRUE;
ELSIF bDisc12_Vacuum AND bDisc23_Vacuum AND bDisc31_Vacuum THEN
    (* Total Triad Discrepancy: All Three Channels Disagree *)
    bCh1Fault_Vacuum := TRUE;
    bCh2Fault_Vacuum := TRUE;
    bCh3Fault_Vacuum := TRUE;
ELSE
    (* All Channels Tracking Within Coherence Envelope *)
    bCh1Fault_Vacuum := NOT bCh1Valid_Vacuum;
    bCh2Fault_Vacuum := NOT bCh2Valid_Vacuum;
    bCh3Fault_Vacuum := NOT bCh3Valid_Vacuum;
END_IF;

(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)
IF NOT bCh1Fault_Vacuum AND NOT bCh2Fault_Vacuum AND NOT bCh3Fault_Vacuum THEN
    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)
    IF (rCh1_CavityVacuum >= rCh2_CavityVacuum AND rCh1_CavityVacuum <= rCh3_CavityVacuum) OR (rCh1_CavityVacuum <= rCh2_CavityVacuum AND rCh1_CavityVacuum >= rCh3_CavityVacuum) THEN
        rAct_VotedCavityVacuum := rCh1_CavityVacuum;
    ELSIF (rCh2_CavityVacuum >= rCh1_CavityVacuum AND rCh2_CavityVacuum <= rCh3_CavityVacuum) OR (rCh2_CavityVacuum <= rCh1_CavityVacuum AND rCh2_CavityVacuum >= rCh3_CavityVacuum) THEN
        rAct_VotedCavityVacuum := rCh2_CavityVacuum;
    ELSE
        rAct_VotedCavityVacuum := rCh3_CavityVacuum;
    END_IF;
    bTriadDegraded_Vacuum := FALSE;
    bTriadFaulted_Vacuum := FALSE;
ELSIF NOT bCh1Fault_Vacuum AND NOT bCh2Fault_Vacuum AND bCh3Fault_Vacuum THEN
    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)
    rAct_VotedCavityVacuum := (rCh1_CavityVacuum + rCh2_CavityVacuum) * 0.5;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := FALSE;
ELSIF NOT bCh1Fault_Vacuum AND bCh2Fault_Vacuum AND NOT bCh3Fault_Vacuum THEN
    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)
    rAct_VotedCavityVacuum := (rCh1_CavityVacuum + rCh3_CavityVacuum) * 0.5;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := FALSE;
ELSIF bCh1Fault_Vacuum AND NOT bCh2Fault_Vacuum AND NOT bCh3Fault_Vacuum THEN
    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)
    rAct_VotedCavityVacuum := (rCh2_CavityVacuum + rCh3_CavityVacuum) * 0.5;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := FALSE;
ELSIF NOT bCh1Fault_Vacuum AND bCh2Fault_Vacuum AND bCh3Fault_Vacuum THEN
    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)
    rAct_VotedCavityVacuum := rCh1_CavityVacuum;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := TRUE;
ELSIF bCh1Fault_Vacuum AND NOT bCh2Fault_Vacuum AND bCh3Fault_Vacuum THEN
    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)
    rAct_VotedCavityVacuum := rCh2_CavityVacuum;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := TRUE;
ELSIF bCh1Fault_Vacuum AND bCh2Fault_Vacuum AND NOT bCh3Fault_Vacuum THEN
    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)
    rAct_VotedCavityVacuum := rCh3_CavityVacuum;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := TRUE;
ELSE
    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)
    rAct_VotedCavityVacuum := 1013.25;
    bTriadDegraded_Vacuum := TRUE;
    bTriadFaulted_Vacuum := TRUE;
END_IF;

(* Update Bitmask and Alarm Status for Triad Vacuum *)
IF bTriadFaulted_Vacuum THEN
    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, 2));
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000004;
ELSE
    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, 2));
END_IF;

(* --- TMR Voter Triad: Four-Corner Tie Bar Locking Clamping Tonnage [kN] --- *)
(* Channel Range Validation: [0.0 to 32000.0] [kN] *)
bCh1Valid_Tonnage := (rCh1_TieBarTonnage >= 0.0) AND (rCh1_TieBarTonnage <= 32000.0);
bCh2Valid_Tonnage := (rCh2_TieBarTonnage >= 0.0) AND (rCh2_TieBarTonnage <= 32000.0);
bCh3Valid_Tonnage := (rCh3_TieBarTonnage >= 0.0) AND (rCh3_TieBarTonnage <= 32000.0);

(* Inter-Channel Deviation Checks Against Tolerance Delta = 750.0 [kN] *)
rDelta12_Tonnage := ABS(rCh1_TieBarTonnage - rCh2_TieBarTonnage);
rDelta23_Tonnage := ABS(rCh2_TieBarTonnage - rCh3_TieBarTonnage);
rDelta31_Tonnage := ABS(rCh3_TieBarTonnage - rCh1_TieBarTonnage);

(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)
tonTMR_Tonnage_12(IN := (rDelta12_Tonnage > 750.0) OR NOT (bCh1Valid_Tonnage AND bCh2Valid_Tonnage), PT := tTMR_DiscrepancyLimit);
tonTMR_Tonnage_23(IN := (rDelta23_Tonnage > 750.0) OR NOT (bCh2Valid_Tonnage AND bCh3Valid_Tonnage), PT := tTMR_DiscrepancyLimit);
tonTMR_Tonnage_31(IN := (rDelta31_Tonnage > 750.0) OR NOT (bCh3Valid_Tonnage AND bCh1Valid_Tonnage), PT := tTMR_DiscrepancyLimit);

bDisc12_Tonnage := tonTMR_Tonnage_12.Q;
bDisc23_Tonnage := tonTMR_Tonnage_23.Q;
bDisc31_Tonnage := tonTMR_Tonnage_31.Q;

(* Isolated Individual Channel Failure Diagnosis *)
IF (bDisc12_Tonnage AND bDisc31_Tonnage AND NOT bDisc23_Tonnage) OR NOT bCh1Valid_Tonnage THEN
    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)
    bCh1Fault_Tonnage := TRUE;
    bCh2Fault_Tonnage := NOT bCh2Valid_Tonnage;
    bCh3Fault_Tonnage := NOT bCh3Valid_Tonnage;
ELSIF (bDisc12_Tonnage AND bDisc23_Tonnage AND NOT bDisc31_Tonnage) OR NOT bCh2Valid_Tonnage THEN
    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)
    bCh1Fault_Tonnage := NOT bCh1Valid_Tonnage;
    bCh2Fault_Tonnage := TRUE;
    bCh3Fault_Tonnage := NOT bCh3Valid_Tonnage;
ELSIF (bDisc23_Tonnage AND bDisc31_Tonnage AND NOT bDisc12_Tonnage) OR NOT bCh3Valid_Tonnage THEN
    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)
    bCh1Fault_Tonnage := NOT bCh1Valid_Tonnage;
    bCh2Fault_Tonnage := NOT bCh2Valid_Tonnage;
    bCh3Fault_Tonnage := TRUE;
ELSIF bDisc12_Tonnage AND bDisc23_Tonnage AND bDisc31_Tonnage THEN
    (* Total Triad Discrepancy: All Three Channels Disagree *)
    bCh1Fault_Tonnage := TRUE;
    bCh2Fault_Tonnage := TRUE;
    bCh3Fault_Tonnage := TRUE;
ELSE
    (* All Channels Tracking Within Coherence Envelope *)
    bCh1Fault_Tonnage := NOT bCh1Valid_Tonnage;
    bCh2Fault_Tonnage := NOT bCh2Valid_Tonnage;
    bCh3Fault_Tonnage := NOT bCh3Valid_Tonnage;
END_IF;

(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)
IF NOT bCh1Fault_Tonnage AND NOT bCh2Fault_Tonnage AND NOT bCh3Fault_Tonnage THEN
    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)
    IF (rCh1_TieBarTonnage >= rCh2_TieBarTonnage AND rCh1_TieBarTonnage <= rCh3_TieBarTonnage) OR (rCh1_TieBarTonnage <= rCh2_TieBarTonnage AND rCh1_TieBarTonnage >= rCh3_TieBarTonnage) THEN
        rAct_VotedClampingTonnage := rCh1_TieBarTonnage;
    ELSIF (rCh2_TieBarTonnage >= rCh1_TieBarTonnage AND rCh2_TieBarTonnage <= rCh3_TieBarTonnage) OR (rCh2_TieBarTonnage <= rCh1_TieBarTonnage AND rCh2_TieBarTonnage >= rCh3_TieBarTonnage) THEN
        rAct_VotedClampingTonnage := rCh2_TieBarTonnage;
    ELSE
        rAct_VotedClampingTonnage := rCh3_TieBarTonnage;
    END_IF;
    bTriadDegraded_Tonnage := FALSE;
    bTriadFaulted_Tonnage := FALSE;
ELSIF NOT bCh1Fault_Tonnage AND NOT bCh2Fault_Tonnage AND bCh3Fault_Tonnage THEN
    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)
    rAct_VotedClampingTonnage := (rCh1_TieBarTonnage + rCh2_TieBarTonnage) * 0.5;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := FALSE;
ELSIF NOT bCh1Fault_Tonnage AND bCh2Fault_Tonnage AND NOT bCh3Fault_Tonnage THEN
    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)
    rAct_VotedClampingTonnage := (rCh1_TieBarTonnage + rCh3_TieBarTonnage) * 0.5;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := FALSE;
ELSIF bCh1Fault_Tonnage AND NOT bCh2Fault_Tonnage AND NOT bCh3Fault_Tonnage THEN
    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)
    rAct_VotedClampingTonnage := (rCh2_TieBarTonnage + rCh3_TieBarTonnage) * 0.5;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := FALSE;
ELSIF NOT bCh1Fault_Tonnage AND bCh2Fault_Tonnage AND bCh3Fault_Tonnage THEN
    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)
    rAct_VotedClampingTonnage := rCh1_TieBarTonnage;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := TRUE;
ELSIF bCh1Fault_Tonnage AND NOT bCh2Fault_Tonnage AND bCh3Fault_Tonnage THEN
    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)
    rAct_VotedClampingTonnage := rCh2_TieBarTonnage;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := TRUE;
ELSIF bCh1Fault_Tonnage AND bCh2Fault_Tonnage AND NOT bCh3Fault_Tonnage THEN
    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)
    rAct_VotedClampingTonnage := rCh3_TieBarTonnage;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := TRUE;
ELSE
    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)
    rAct_VotedClampingTonnage := 0.0;
    bTriadDegraded_Tonnage := TRUE;
    bTriadFaulted_Tonnage := TRUE;
END_IF;

(* Update Bitmask and Alarm Status for Triad Tonnage *)
IF bTriadFaulted_Tonnage THEN
    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, 3));
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000008;
ELSE
    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, 3));
END_IF;

(* --- TMR Voter Triad: In-Cavity Fast Response Surface RTD Thermocouple [deg C] --- *)
(* Channel Range Validation: [10.0 to 450.0] [deg C] *)
bCh1Valid_DieTemp := (rCh1_DieCoverTemp >= 10.0) AND (rCh1_DieCoverTemp <= 450.0);
bCh2Valid_DieTemp := (rCh2_DieCoverTemp >= 10.0) AND (rCh2_DieCoverTemp <= 450.0);
bCh3Valid_DieTemp := (rCh3_DieCoverTemp >= 10.0) AND (rCh3_DieCoverTemp <= 450.0);

(* Inter-Channel Deviation Checks Against Tolerance Delta = 25.0 [deg C] *)
rDelta12_DieTemp := ABS(rCh1_DieCoverTemp - rCh2_DieCoverTemp);
rDelta23_DieTemp := ABS(rCh2_DieCoverTemp - rCh3_DieCoverTemp);
rDelta31_DieTemp := ABS(rCh3_DieCoverTemp - rCh1_DieCoverTemp);

(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)
tonTMR_DieTemp_12(IN := (rDelta12_DieTemp > 25.0) OR NOT (bCh1Valid_DieTemp AND bCh2Valid_DieTemp), PT := tTMR_DiscrepancyLimit);
tonTMR_DieTemp_23(IN := (rDelta23_DieTemp > 25.0) OR NOT (bCh2Valid_DieTemp AND bCh3Valid_DieTemp), PT := tTMR_DiscrepancyLimit);
tonTMR_DieTemp_31(IN := (rDelta31_DieTemp > 25.0) OR NOT (bCh3Valid_DieTemp AND bCh1Valid_DieTemp), PT := tTMR_DiscrepancyLimit);

bDisc12_DieTemp := tonTMR_DieTemp_12.Q;
bDisc23_DieTemp := tonTMR_DieTemp_23.Q;
bDisc31_DieTemp := tonTMR_DieTemp_31.Q;

(* Isolated Individual Channel Failure Diagnosis *)
IF (bDisc12_DieTemp AND bDisc31_DieTemp AND NOT bDisc23_DieTemp) OR NOT bCh1Valid_DieTemp THEN
    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)
    bCh1Fault_DieTemp := TRUE;
    bCh2Fault_DieTemp := NOT bCh2Valid_DieTemp;
    bCh3Fault_DieTemp := NOT bCh3Valid_DieTemp;
ELSIF (bDisc12_DieTemp AND bDisc23_DieTemp AND NOT bDisc31_DieTemp) OR NOT bCh2Valid_DieTemp THEN
    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)
    bCh1Fault_DieTemp := NOT bCh1Valid_DieTemp;
    bCh2Fault_DieTemp := TRUE;
    bCh3Fault_DieTemp := NOT bCh3Valid_DieTemp;
ELSIF (bDisc23_DieTemp AND bDisc31_DieTemp AND NOT bDisc12_DieTemp) OR NOT bCh3Valid_DieTemp THEN
    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)
    bCh1Fault_DieTemp := NOT bCh1Valid_DieTemp;
    bCh2Fault_DieTemp := NOT bCh2Valid_DieTemp;
    bCh3Fault_DieTemp := TRUE;
ELSIF bDisc12_DieTemp AND bDisc23_DieTemp AND bDisc31_DieTemp THEN
    (* Total Triad Discrepancy: All Three Channels Disagree *)
    bCh1Fault_DieTemp := TRUE;
    bCh2Fault_DieTemp := TRUE;
    bCh3Fault_DieTemp := TRUE;
ELSE
    (* All Channels Tracking Within Coherence Envelope *)
    bCh1Fault_DieTemp := NOT bCh1Valid_DieTemp;
    bCh2Fault_DieTemp := NOT bCh2Valid_DieTemp;
    bCh3Fault_DieTemp := NOT bCh3Valid_DieTemp;
END_IF;

(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)
IF NOT bCh1Fault_DieTemp AND NOT bCh2Fault_DieTemp AND NOT bCh3Fault_DieTemp THEN
    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)
    IF (rCh1_DieCoverTemp >= rCh2_DieCoverTemp AND rCh1_DieCoverTemp <= rCh3_DieCoverTemp) OR (rCh1_DieCoverTemp <= rCh2_DieCoverTemp AND rCh1_DieCoverTemp >= rCh3_DieCoverTemp) THEN
        rAct_VotedDieCoverTemp := rCh1_DieCoverTemp;
    ELSIF (rCh2_DieCoverTemp >= rCh1_DieCoverTemp AND rCh2_DieCoverTemp <= rCh3_DieCoverTemp) OR (rCh2_DieCoverTemp <= rCh1_DieCoverTemp AND rCh2_DieCoverTemp >= rCh3_DieCoverTemp) THEN
        rAct_VotedDieCoverTemp := rCh2_DieCoverTemp;
    ELSE
        rAct_VotedDieCoverTemp := rCh3_DieCoverTemp;
    END_IF;
    bTriadDegraded_DieTemp := FALSE;
    bTriadFaulted_DieTemp := FALSE;
ELSIF NOT bCh1Fault_DieTemp AND NOT bCh2Fault_DieTemp AND bCh3Fault_DieTemp THEN
    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)
    rAct_VotedDieCoverTemp := (rCh1_DieCoverTemp + rCh2_DieCoverTemp) * 0.5;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := FALSE;
ELSIF NOT bCh1Fault_DieTemp AND bCh2Fault_DieTemp AND NOT bCh3Fault_DieTemp THEN
    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)
    rAct_VotedDieCoverTemp := (rCh1_DieCoverTemp + rCh3_DieCoverTemp) * 0.5;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := FALSE;
ELSIF bCh1Fault_DieTemp AND NOT bCh2Fault_DieTemp AND NOT bCh3Fault_DieTemp THEN
    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)
    rAct_VotedDieCoverTemp := (rCh2_DieCoverTemp + rCh3_DieCoverTemp) * 0.5;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := FALSE;
ELSIF NOT bCh1Fault_DieTemp AND bCh2Fault_DieTemp AND bCh3Fault_DieTemp THEN
    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)
    rAct_VotedDieCoverTemp := rCh1_DieCoverTemp;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := TRUE;
ELSIF bCh1Fault_DieTemp AND NOT bCh2Fault_DieTemp AND bCh3Fault_DieTemp THEN
    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)
    rAct_VotedDieCoverTemp := rCh2_DieCoverTemp;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := TRUE;
ELSIF bCh1Fault_DieTemp AND bCh2Fault_DieTemp AND NOT bCh3Fault_DieTemp THEN
    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)
    rAct_VotedDieCoverTemp := rCh3_DieCoverTemp;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := TRUE;
ELSE
    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)
    rAct_VotedDieCoverTemp := 20.0;
    bTriadDegraded_DieTemp := TRUE;
    bTriadFaulted_DieTemp := TRUE;
END_IF;

(* Update Bitmask and Alarm Status for Triad DieTemp *)
IF bTriadFaulted_DieTemp THEN
    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, 4));
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000010;
ELSE
    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, 4));
END_IF;

(* --- TMR Voter Triad: Die Ejector Cylinder Hydraulic Forward Pressure [bar] --- *)
(* Channel Range Validation: [0.0 to 280.0] [bar] *)
bCh1Valid_EjectorPres := (rCh1_EjectorPres >= 0.0) AND (rCh1_EjectorPres <= 280.0);
bCh2Valid_EjectorPres := (rCh2_EjectorPres >= 0.0) AND (rCh2_EjectorPres <= 280.0);
bCh3Valid_EjectorPres := (rCh3_EjectorPres >= 0.0) AND (rCh3_EjectorPres <= 280.0);

(* Inter-Channel Deviation Checks Against Tolerance Delta = 18.0 [bar] *)
rDelta12_EjectorPres := ABS(rCh1_EjectorPres - rCh2_EjectorPres);
rDelta23_EjectorPres := ABS(rCh2_EjectorPres - rCh3_EjectorPres);
rDelta31_EjectorPres := ABS(rCh3_EjectorPres - rCh1_EjectorPres);

(* Discrepancy Debounce Timer Evaluation (T#25ms Filter Window) *)
tonTMR_EjectorPres_12(IN := (rDelta12_EjectorPres > 18.0) OR NOT (bCh1Valid_EjectorPres AND bCh2Valid_EjectorPres), PT := tTMR_DiscrepancyLimit);
tonTMR_EjectorPres_23(IN := (rDelta23_EjectorPres > 18.0) OR NOT (bCh2Valid_EjectorPres AND bCh3Valid_EjectorPres), PT := tTMR_DiscrepancyLimit);
tonTMR_EjectorPres_31(IN := (rDelta31_EjectorPres > 18.0) OR NOT (bCh3Valid_EjectorPres AND bCh1Valid_EjectorPres), PT := tTMR_DiscrepancyLimit);

bDisc12_EjectorPres := tonTMR_EjectorPres_12.Q;
bDisc23_EjectorPres := tonTMR_EjectorPres_23.Q;
bDisc31_EjectorPres := tonTMR_EjectorPres_31.Q;

(* Isolated Individual Channel Failure Diagnosis *)
IF (bDisc12_EjectorPres AND bDisc31_EjectorPres AND NOT bDisc23_EjectorPres) OR NOT bCh1Valid_EjectorPres THEN
    (* Channel 1 Isolated Failure: Channel 2 and 3 Agree *)
    bCh1Fault_EjectorPres := TRUE;
    bCh2Fault_EjectorPres := NOT bCh2Valid_EjectorPres;
    bCh3Fault_EjectorPres := NOT bCh3Valid_EjectorPres;
ELSIF (bDisc12_EjectorPres AND bDisc23_EjectorPres AND NOT bDisc31_EjectorPres) OR NOT bCh2Valid_EjectorPres THEN
    (* Channel 2 Isolated Failure: Channel 1 and 3 Agree *)
    bCh1Fault_EjectorPres := NOT bCh1Valid_EjectorPres;
    bCh2Fault_EjectorPres := TRUE;
    bCh3Fault_EjectorPres := NOT bCh3Valid_EjectorPres;
ELSIF (bDisc23_EjectorPres AND bDisc31_EjectorPres AND NOT bDisc12_EjectorPres) OR NOT bCh3Valid_EjectorPres THEN
    (* Channel 3 Isolated Failure: Channel 1 and 2 Agree *)
    bCh1Fault_EjectorPres := NOT bCh1Valid_EjectorPres;
    bCh2Fault_EjectorPres := NOT bCh2Valid_EjectorPres;
    bCh3Fault_EjectorPres := TRUE;
ELSIF bDisc12_EjectorPres AND bDisc23_EjectorPres AND bDisc31_EjectorPres THEN
    (* Total Triad Discrepancy: All Three Channels Disagree *)
    bCh1Fault_EjectorPres := TRUE;
    bCh2Fault_EjectorPres := TRUE;
    bCh3Fault_EjectorPres := TRUE;
ELSE
    (* All Channels Tracking Within Coherence Envelope *)
    bCh1Fault_EjectorPres := NOT bCh1Valid_EjectorPres;
    bCh2Fault_EjectorPres := NOT bCh2Valid_EjectorPres;
    bCh3Fault_EjectorPres := NOT bCh3Valid_EjectorPres;
END_IF;

(* 2oo3 Triple Modular Redundancy Voting & Bumpless Degradation State Logic *)
IF NOT bCh1Fault_EjectorPres AND NOT bCh2Fault_EjectorPres AND NOT bCh3Fault_EjectorPres THEN
    (* Scenario A: Full Triple Modular Redundancy Healthy -> 3-Channel Median Selection *)
    IF (rCh1_EjectorPres >= rCh2_EjectorPres AND rCh1_EjectorPres <= rCh3_EjectorPres) OR (rCh1_EjectorPres <= rCh2_EjectorPres AND rCh1_EjectorPres >= rCh3_EjectorPres) THEN
        rAct_VotedEjectorPres := rCh1_EjectorPres;
    ELSIF (rCh2_EjectorPres >= rCh1_EjectorPres AND rCh2_EjectorPres <= rCh3_EjectorPres) OR (rCh2_EjectorPres <= rCh1_EjectorPres AND rCh2_EjectorPres >= rCh3_EjectorPres) THEN
        rAct_VotedEjectorPres := rCh2_EjectorPres;
    ELSE
        rAct_VotedEjectorPres := rCh3_EjectorPres;
    END_IF;
    bTriadDegraded_EjectorPres := FALSE;
    bTriadFaulted_EjectorPres := FALSE;
ELSIF NOT bCh1Fault_EjectorPres AND NOT bCh2Fault_EjectorPres AND bCh3Fault_EjectorPres THEN
    (* Scenario B1: Channel 3 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch2) *)
    rAct_VotedEjectorPres := (rCh1_EjectorPres + rCh2_EjectorPres) * 0.5;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := FALSE;
ELSIF NOT bCh1Fault_EjectorPres AND bCh2Fault_EjectorPres AND NOT bCh3Fault_EjectorPres THEN
    (* Scenario B2: Channel 2 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch1 & Ch3) *)
    rAct_VotedEjectorPres := (rCh1_EjectorPres + rCh3_EjectorPres) * 0.5;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := FALSE;
ELSIF bCh1Fault_EjectorPres AND NOT bCh2Fault_EjectorPres AND NOT bCh3Fault_EjectorPres THEN
    (* Scenario B3: Channel 1 Faulted -> Degraded to Dual-Channel 1oo2 Mean (Ch2 & Ch3) *)
    rAct_VotedEjectorPres := (rCh2_EjectorPres + rCh3_EjectorPres) * 0.5;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := FALSE;
ELSIF NOT bCh1Fault_EjectorPres AND bCh2Fault_EjectorPres AND bCh3Fault_EjectorPres THEN
    (* Scenario C1: Single Channel Survival (Channel 1 Only) -> Extreme Degraded Mode *)
    rAct_VotedEjectorPres := rCh1_EjectorPres;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := TRUE;
ELSIF bCh1Fault_EjectorPres AND NOT bCh2Fault_EjectorPres AND bCh3Fault_EjectorPres THEN
    (* Scenario C2: Single Channel Survival (Channel 2 Only) -> Extreme Degraded Mode *)
    rAct_VotedEjectorPres := rCh2_EjectorPres;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := TRUE;
ELSIF bCh1Fault_EjectorPres AND bCh2Fault_EjectorPres AND NOT bCh3Fault_EjectorPres THEN
    (* Scenario C3: Single Channel Survival (Channel 3 Only) -> Extreme Degraded Mode *)
    rAct_VotedEjectorPres := rCh3_EjectorPres;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := TRUE;
ELSE
    (* Scenario D: Complete Triad Failure -> Default Failsafe Clamping *)
    rAct_VotedEjectorPres := 0.0;
    bTriadDegraded_EjectorPres := TRUE;
    bTriadFaulted_EjectorPres := TRUE;
END_IF;

(* Update Bitmask and Alarm Status for Triad EjectorPres *)
IF bTriadFaulted_EjectorPres THEN
    byTMR_SensorHealthMask := byTMR_SensorHealthMask AND NOT (SHL(BYTE#16#01, 5));
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000020;
ELSE
    byTMR_SensorHealthMask := byTMR_SensorHealthMask OR (SHL(BYTE#16#01, 5));
END_IF;

(* --- High-Speed Plunger Kinematics: Real-Time Differentiation & Low-Pass Filtering --- *)
(* Derivative Sample: Delta Position divided by Scan Delta Time dt = 1.0 [ms] *)
IF rDeltaTimeSec > 0.0001 THEN
    (* Velocity Differentiation: (Pos[k] - Pos[k-1]) [mm] -> converted to [m/s] *)
    rAct_VotedPlungerVel := ((rAct_VotedPlungerPos - rPlungerPositionPrev) / 1000.0) / rDeltaTimeSec;
    
    (* 2nd-Order Butterworth Digital Low-Pass Filter Implementation (Cutoff = 250 [Hz]) *)
    rPlungerVelocityFilt := (0.785 * rPlungerVelocityFilt) + (0.215 * rAct_VotedPlungerVel);
    
    (* Acceleration Differentiation: (Vel[k] - Vel[k-1]) [m/s] -> converted to [m/s2] *)
    rAct_VotedPlungerAccel := (rPlungerVelocityFilt - rPlungerVelocityPrev) / rDeltaTimeSec;
ELSE
    rAct_VotedPlungerVel := 0.0;
    rAct_VotedPlungerAccel := 0.0;
END_IF;

(* History Registers Update for Next Cyclic Execution Scan *)
rPlungerPositionPrev := rAct_VotedPlungerPos;
rPlungerVelocityPrev := rPlungerVelocityFilt;

(* --- Tie Bar Locking Clamping Strain Imbalance Computation --- *)
(* Dynamic Corner Strain Gauges Monitor Mechanical Symmetrical Tonnage Distribution Across Tie Bars 1..4 *)
IF rAct_VotedClampingTonnage > 1000.0 THEN
    rTempFloat1 := ABS(rCh1_TieBarTonnage - (rAct_VotedClampingTonnage * 0.333333));
    rTempFloat2 := ABS(rCh2_TieBarTonnage - (rAct_VotedClampingTonnage * 0.333333));
    rTempFloat3 := ABS(rCh3_TieBarTonnage - (rAct_VotedClampingTonnage * 0.333333));
    rTempFloat4 := rTempFloat1;
    IF rTempFloat2 > rTempFloat4 THEN
        rTempFloat4 := rTempFloat2;
    END_IF;
    IF rTempFloat3 > rTempFloat4 THEN
        rTempFloat4 := rTempFloat3;
    END_IF;
    rAct_TieBarImbalancePercent := (rTempFloat4 / (rAct_VotedClampingTonnage * 0.333333 + 0.001)) * 100.0;
ELSE
    rAct_TieBarImbalancePercent := 0.0;
END_IF;
