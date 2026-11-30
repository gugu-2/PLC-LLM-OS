(* =================================================================================================== *)
(* PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* 4 Mission-Critical Sensor Triads: Thickness, Roll Force, Looper Tension, Finishing Temperature      *)
(* =================================================================================================== *)

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 1: F7 EXIT GAMMA-RAY STRIP THICKNESS GAUGE [mm] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_ExitThickness_ChA - fTMR_ExitThickness_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_ExitThickness_ChB - fTMR_ExitThickness_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_ExitThickness_ChC - fTMR_ExitThickness_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR1_Thickness_DiscrepancyLimit) AND bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChB THEN
    TMR1_Thickness_DiscrepTimer_AB := TMR1_Thickness_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR1_Thickness_DiscrepTimer_AB >= 0.050 THEN
        bTMR1_Thickness_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR1_Thickness_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR1_Thickness_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR1_Thickness_DiscrepancyLimit) AND bTMR_ExitThickHealthy_ChB AND bTMR_ExitThickHealthy_ChC THEN
    TMR1_Thickness_DiscrepTimer_BC := TMR1_Thickness_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR1_Thickness_DiscrepTimer_BC >= 0.050 THEN
        bTMR1_Thickness_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR1_Thickness_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR1_Thickness_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR1_Thickness_DiscrepancyLimit) AND bTMR_ExitThickHealthy_ChC AND bTMR_ExitThickHealthy_ChA THEN
    TMR1_Thickness_DiscrepTimer_CA := TMR1_Thickness_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR1_Thickness_DiscrepTimer_CA >= 0.050 THEN
        bTMR1_Thickness_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR1_Thickness_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR1_Thickness_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChB AND bTMR_ExitThickHealthy_ChC AND (NOT bTMR1_Thickness_DiscrepAlarm_AB) AND (NOT bTMR1_Thickness_DiscrepAlarm_BC) AND (NOT bTMR1_Thickness_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR1_Thickness_OperatingDegradeMode := 3;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    IF (fTMR_ExitThickness_ChA >= fTMR_ExitThickness_ChB AND fTMR_ExitThickness_ChA <= fTMR_ExitThickness_ChC) OR (fTMR_ExitThickness_ChA >= fTMR_ExitThickness_ChC AND fTMR_ExitThickness_ChA <= fTMR_ExitThickness_ChB) THEN
        TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChA;
    ELSIF (fTMR_ExitThickness_ChB >= fTMR_ExitThickness_ChA AND fTMR_ExitThickness_ChB <= fTMR_ExitThickness_ChC) OR (fTMR_ExitThickness_ChB >= fTMR_ExitThickness_ChC AND fTMR_ExitThickness_ChB <= fTMR_ExitThickness_ChA) THEN
        TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChB;
    ELSE
        TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChC;
    END_IF;
ELSIF bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChB AND ((NOT bTMR_ExitThickHealthy_ChC) OR bTMR1_Thickness_DiscrepAlarm_BC OR bTMR1_Thickness_DiscrepAlarm_CA) AND (NOT bTMR1_Thickness_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR1_Thickness_OperatingDegradeMode := 2;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := (fTMR_ExitThickness_ChA + fTMR_ExitThickness_ChB) * 0.5;
ELSIF bTMR_ExitThickHealthy_ChB AND bTMR_ExitThickHealthy_ChC AND ((NOT bTMR_ExitThickHealthy_ChA) OR bTMR1_Thickness_DiscrepAlarm_AB OR bTMR1_Thickness_DiscrepAlarm_CA) AND (NOT bTMR1_Thickness_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR1_Thickness_OperatingDegradeMode := 2;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := (fTMR_ExitThickness_ChB + fTMR_ExitThickness_ChC) * 0.5;
ELSIF bTMR_ExitThickHealthy_ChA AND bTMR_ExitThickHealthy_ChC AND ((NOT bTMR_ExitThickHealthy_ChB) OR bTMR1_Thickness_DiscrepAlarm_AB OR bTMR1_Thickness_DiscrepAlarm_BC) AND (NOT bTMR1_Thickness_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR1_Thickness_OperatingDegradeMode := 2;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := (fTMR_ExitThickness_ChA + fTMR_ExitThickness_ChC) * 0.5;
ELSIF bTMR_ExitThickHealthy_ChA AND (NOT bTMR_ExitThickHealthy_ChB) AND (NOT bTMR_ExitThickHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR1_Thickness_OperatingDegradeMode := 1;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChA;
ELSIF bTMR_ExitThickHealthy_ChB AND (NOT bTMR_ExitThickHealthy_ChA) AND (NOT bTMR_ExitThickHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR1_Thickness_OperatingDegradeMode := 1;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChB;
ELSIF bTMR_ExitThickHealthy_ChC AND (NOT bTMR_ExitThickHealthy_ChA) AND (NOT bTMR_ExitThickHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR1_Thickness_OperatingDegradeMode := 1;
    bTMR1_Thickness_TriadFaultAlarm := FALSE;
    TMR1_Thickness_VotedValue := fTMR_ExitThickness_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR1_Thickness_OperatingDegradeMode := 0;
    bTMR1_Thickness_TriadFaultAlarm := TRUE;
    TMR1_Thickness_VotedValue := fRefExitThickness;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR1_Thickness_VotedValue - fExitStripThicknessVoted;
IF fTempRealCalc4 > 0.010 THEN
    fExitStripThicknessVoted := fExitStripThicknessVoted + 0.010;
ELSIF fTempRealCalc4 < -(0.010) THEN
    fExitStripThicknessVoted := fExitStripThicknessVoted - 0.010;
ELSE
    fExitStripThicknessVoted := TMR1_Thickness_VotedValue;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 2: STAND F4 HEAVY ROLL FORCE LOAD CELL TRIAD [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_F4_RollForce_ChA - fTMR_F4_RollForce_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_F4_RollForce_ChB - fTMR_F4_RollForce_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_F4_RollForce_ChC - fTMR_F4_RollForce_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR2_F4Force_DiscrepancyLimit) AND bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChB THEN
    TMR2_F4Force_DiscrepTimer_AB := TMR2_F4Force_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR2_F4Force_DiscrepTimer_AB >= 0.050 THEN
        bTMR2_F4Force_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR2_F4Force_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR2_F4Force_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR2_F4Force_DiscrepancyLimit) AND bTMR_F4_ForceHealthy_ChB AND bTMR_F4_ForceHealthy_ChC THEN
    TMR2_F4Force_DiscrepTimer_BC := TMR2_F4Force_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR2_F4Force_DiscrepTimer_BC >= 0.050 THEN
        bTMR2_F4Force_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR2_F4Force_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR2_F4Force_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR2_F4Force_DiscrepancyLimit) AND bTMR_F4_ForceHealthy_ChC AND bTMR_F4_ForceHealthy_ChA THEN
    TMR2_F4Force_DiscrepTimer_CA := TMR2_F4Force_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR2_F4Force_DiscrepTimer_CA >= 0.050 THEN
        bTMR2_F4Force_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR2_F4Force_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR2_F4Force_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChB AND bTMR_F4_ForceHealthy_ChC AND (NOT bTMR2_F4Force_DiscrepAlarm_AB) AND (NOT bTMR2_F4Force_DiscrepAlarm_BC) AND (NOT bTMR2_F4Force_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR2_F4Force_OperatingDegradeMode := 3;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    IF (fTMR_F4_RollForce_ChA >= fTMR_F4_RollForce_ChB AND fTMR_F4_RollForce_ChA <= fTMR_F4_RollForce_ChC) OR (fTMR_F4_RollForce_ChA >= fTMR_F4_RollForce_ChC AND fTMR_F4_RollForce_ChA <= fTMR_F4_RollForce_ChB) THEN
        TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChA;
    ELSIF (fTMR_F4_RollForce_ChB >= fTMR_F4_RollForce_ChA AND fTMR_F4_RollForce_ChB <= fTMR_F4_RollForce_ChC) OR (fTMR_F4_RollForce_ChB >= fTMR_F4_RollForce_ChC AND fTMR_F4_RollForce_ChB <= fTMR_F4_RollForce_ChA) THEN
        TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChB;
    ELSE
        TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChC;
    END_IF;
ELSIF bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChB AND ((NOT bTMR_F4_ForceHealthy_ChC) OR bTMR2_F4Force_DiscrepAlarm_BC OR bTMR2_F4Force_DiscrepAlarm_CA) AND (NOT bTMR2_F4Force_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR2_F4Force_OperatingDegradeMode := 2;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := (fTMR_F4_RollForce_ChA + fTMR_F4_RollForce_ChB) * 0.5;
ELSIF bTMR_F4_ForceHealthy_ChB AND bTMR_F4_ForceHealthy_ChC AND ((NOT bTMR_F4_ForceHealthy_ChA) OR bTMR2_F4Force_DiscrepAlarm_AB OR bTMR2_F4Force_DiscrepAlarm_CA) AND (NOT bTMR2_F4Force_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR2_F4Force_OperatingDegradeMode := 2;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := (fTMR_F4_RollForce_ChB + fTMR_F4_RollForce_ChC) * 0.5;
ELSIF bTMR_F4_ForceHealthy_ChA AND bTMR_F4_ForceHealthy_ChC AND ((NOT bTMR_F4_ForceHealthy_ChB) OR bTMR2_F4Force_DiscrepAlarm_AB OR bTMR2_F4Force_DiscrepAlarm_BC) AND (NOT bTMR2_F4Force_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR2_F4Force_OperatingDegradeMode := 2;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := (fTMR_F4_RollForce_ChA + fTMR_F4_RollForce_ChC) * 0.5;
ELSIF bTMR_F4_ForceHealthy_ChA AND (NOT bTMR_F4_ForceHealthy_ChB) AND (NOT bTMR_F4_ForceHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR2_F4Force_OperatingDegradeMode := 1;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChA;
ELSIF bTMR_F4_ForceHealthy_ChB AND (NOT bTMR_F4_ForceHealthy_ChA) AND (NOT bTMR_F4_ForceHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR2_F4Force_OperatingDegradeMode := 1;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChB;
ELSIF bTMR_F4_ForceHealthy_ChC AND (NOT bTMR_F4_ForceHealthy_ChA) AND (NOT bTMR_F4_ForceHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR2_F4Force_OperatingDegradeMode := 1;
    bTMR2_F4Force_TriadFaultAlarm := FALSE;
    TMR2_F4Force_VotedValue := fTMR_F4_RollForce_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR2_F4Force_OperatingDegradeMode := 0;
    bTMR2_F4Force_TriadFaultAlarm := TRUE;
    TMR2_F4Force_VotedValue := 28500.0;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR2_F4Force_VotedValue - fF4_TotalRollForce_kN;
IF fTempRealCalc4 > 500.0 THEN
    fF4_TotalRollForce_kN := fF4_TotalRollForce_kN + 500.0;
ELSIF fTempRealCalc4 < -(500.0) THEN
    fF4_TotalRollForce_kN := fF4_TotalRollForce_kN - 500.0;
ELSE
    fF4_TotalRollForce_kN := TMR2_F4Force_VotedValue;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 3: LOOPER L3 CRITICAL INTER-STAND STRIP TENSION TRIAD [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_L3_Tension_ChA - fTMR_L3_Tension_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_L3_Tension_ChB - fTMR_L3_Tension_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_L3_Tension_ChC - fTMR_L3_Tension_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR3_L3Tension_DiscrepancyLimit) AND bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChB THEN
    TMR3_L3Tension_DiscrepTimer_AB := TMR3_L3Tension_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR3_L3Tension_DiscrepTimer_AB >= 0.050 THEN
        bTMR3_L3Tension_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR3_L3Tension_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR3_L3Tension_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR3_L3Tension_DiscrepancyLimit) AND bTMR_L3_TensionHealthy_ChB AND bTMR_L3_TensionHealthy_ChC THEN
    TMR3_L3Tension_DiscrepTimer_BC := TMR3_L3Tension_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR3_L3Tension_DiscrepTimer_BC >= 0.050 THEN
        bTMR3_L3Tension_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR3_L3Tension_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR3_L3Tension_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR3_L3Tension_DiscrepancyLimit) AND bTMR_L3_TensionHealthy_ChC AND bTMR_L3_TensionHealthy_ChA THEN
    TMR3_L3Tension_DiscrepTimer_CA := TMR3_L3Tension_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR3_L3Tension_DiscrepTimer_CA >= 0.050 THEN
        bTMR3_L3Tension_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR3_L3Tension_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR3_L3Tension_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChB AND bTMR_L3_TensionHealthy_ChC AND (NOT bTMR3_L3Tension_DiscrepAlarm_AB) AND (NOT bTMR3_L3Tension_DiscrepAlarm_BC) AND (NOT bTMR3_L3Tension_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR3_L3Tension_OperatingDegradeMode := 3;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    IF (fTMR_L3_Tension_ChA >= fTMR_L3_Tension_ChB AND fTMR_L3_Tension_ChA <= fTMR_L3_Tension_ChC) OR (fTMR_L3_Tension_ChA >= fTMR_L3_Tension_ChC AND fTMR_L3_Tension_ChA <= fTMR_L3_Tension_ChB) THEN
        TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChA;
    ELSIF (fTMR_L3_Tension_ChB >= fTMR_L3_Tension_ChA AND fTMR_L3_Tension_ChB <= fTMR_L3_Tension_ChC) OR (fTMR_L3_Tension_ChB >= fTMR_L3_Tension_ChC AND fTMR_L3_Tension_ChB <= fTMR_L3_Tension_ChA) THEN
        TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChB;
    ELSE
        TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChC;
    END_IF;
ELSIF bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChB AND ((NOT bTMR_L3_TensionHealthy_ChC) OR bTMR3_L3Tension_DiscrepAlarm_BC OR bTMR3_L3Tension_DiscrepAlarm_CA) AND (NOT bTMR3_L3Tension_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR3_L3Tension_OperatingDegradeMode := 2;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := (fTMR_L3_Tension_ChA + fTMR_L3_Tension_ChB) * 0.5;
ELSIF bTMR_L3_TensionHealthy_ChB AND bTMR_L3_TensionHealthy_ChC AND ((NOT bTMR_L3_TensionHealthy_ChA) OR bTMR3_L3Tension_DiscrepAlarm_AB OR bTMR3_L3Tension_DiscrepAlarm_CA) AND (NOT bTMR3_L3Tension_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR3_L3Tension_OperatingDegradeMode := 2;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := (fTMR_L3_Tension_ChB + fTMR_L3_Tension_ChC) * 0.5;
ELSIF bTMR_L3_TensionHealthy_ChA AND bTMR_L3_TensionHealthy_ChC AND ((NOT bTMR_L3_TensionHealthy_ChB) OR bTMR3_L3Tension_DiscrepAlarm_AB OR bTMR3_L3Tension_DiscrepAlarm_BC) AND (NOT bTMR3_L3Tension_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR3_L3Tension_OperatingDegradeMode := 2;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := (fTMR_L3_Tension_ChA + fTMR_L3_Tension_ChC) * 0.5;
ELSIF bTMR_L3_TensionHealthy_ChA AND (NOT bTMR_L3_TensionHealthy_ChB) AND (NOT bTMR_L3_TensionHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR3_L3Tension_OperatingDegradeMode := 1;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChA;
ELSIF bTMR_L3_TensionHealthy_ChB AND (NOT bTMR_L3_TensionHealthy_ChA) AND (NOT bTMR_L3_TensionHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR3_L3Tension_OperatingDegradeMode := 1;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChB;
ELSIF bTMR_L3_TensionHealthy_ChC AND (NOT bTMR_L3_TensionHealthy_ChA) AND (NOT bTMR_L3_TensionHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR3_L3Tension_OperatingDegradeMode := 1;
    bTMR3_L3Tension_TriadFaultAlarm := FALSE;
    TMR3_L3Tension_VotedValue := fTMR_L3_Tension_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR3_L3Tension_OperatingDegradeMode := 0;
    bTMR3_L3Tension_TriadFaultAlarm := TRUE;
    TMR3_L3Tension_VotedValue := 65.0;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR3_L3Tension_VotedValue - fL3_StripTensionLoadCell;
IF fTempRealCalc4 > 5.0 THEN
    fL3_StripTensionLoadCell := fL3_StripTensionLoadCell + 5.0;
ELSIF fTempRealCalc4 < -(5.0) THEN
    fL3_StripTensionLoadCell := fL3_StripTensionLoadCell - 5.0;
ELSE
    fL3_StripTensionLoadCell := TMR3_L3Tension_VotedValue;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* TRIAD 4: F7 FINISHING DELIVERY TEMPERATURE (FDT) PYROMETER TRIAD [deg C] *)
(* --------------------------------------------------------------------------------------------------- *)
(* Pairwise Channel Difference Absolute Computations *)
fTempRealCalc1 := ABS(fTMR_ExitTempFDT_ChA - fTMR_ExitTempFDT_ChB); (* Delta AB *)
fTempRealCalc2 := ABS(fTMR_ExitTempFDT_ChB - fTMR_ExitTempFDT_ChC); (* Delta BC *)
fTempRealCalc3 := ABS(fTMR_ExitTempFDT_ChC - fTMR_ExitTempFDT_ChA); (* Delta CA *)

(* Channel A vs Channel B Discrepancy Filter *)
IF (fTempRealCalc1 > TMR4_ExitPyrometer_DiscrepancyLimit) AND bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChB THEN
    TMR4_ExitPyrometer_DiscrepTimer_AB := TMR4_ExitPyrometer_DiscrepTimer_AB + fCycleTime_dt;
    IF TMR4_ExitPyrometer_DiscrepTimer_AB >= 0.050 THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_AB := TRUE;
    END_IF;
ELSE
    TMR4_ExitPyrometer_DiscrepTimer_AB := 0.0;
    IF bReset THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_AB := FALSE;
    END_IF;
END_IF;

(* Channel B vs Channel C Discrepancy Filter *)
IF (fTempRealCalc2 > TMR4_ExitPyrometer_DiscrepancyLimit) AND bTMR_ExitTempHealthy_ChB AND bTMR_ExitTempHealthy_ChC THEN
    TMR4_ExitPyrometer_DiscrepTimer_BC := TMR4_ExitPyrometer_DiscrepTimer_BC + fCycleTime_dt;
    IF TMR4_ExitPyrometer_DiscrepTimer_BC >= 0.050 THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_BC := TRUE;
    END_IF;
ELSE
    TMR4_ExitPyrometer_DiscrepTimer_BC := 0.0;
    IF bReset THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_BC := FALSE;
    END_IF;
END_IF;

(* Channel C vs Channel A Discrepancy Filter *)
IF (fTempRealCalc3 > TMR4_ExitPyrometer_DiscrepancyLimit) AND bTMR_ExitTempHealthy_ChC AND bTMR_ExitTempHealthy_ChA THEN
    TMR4_ExitPyrometer_DiscrepTimer_CA := TMR4_ExitPyrometer_DiscrepTimer_CA + fCycleTime_dt;
    IF TMR4_ExitPyrometer_DiscrepTimer_CA >= 0.050 THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_CA := TRUE;
    END_IF;
ELSE
    TMR4_ExitPyrometer_DiscrepTimer_CA := 0.0;
    IF bReset THEN
        bTMR4_ExitPyrometer_DiscrepAlarm_CA := FALSE;
    END_IF;
END_IF;

(* Redundant 2oo3 Voting & Fault-Tolerant Median Selection *)
IF bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChB AND bTMR_ExitTempHealthy_ChC AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_AB) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_BC) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_CA) THEN
    (* All 3 Channels Healthy & Agreeing — Median Computation *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 3;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    IF (fTMR_ExitTempFDT_ChA >= fTMR_ExitTempFDT_ChB AND fTMR_ExitTempFDT_ChA <= fTMR_ExitTempFDT_ChC) OR (fTMR_ExitTempFDT_ChA >= fTMR_ExitTempFDT_ChC AND fTMR_ExitTempFDT_ChA <= fTMR_ExitTempFDT_ChB) THEN
        TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChA;
    ELSIF (fTMR_ExitTempFDT_ChB >= fTMR_ExitTempFDT_ChA AND fTMR_ExitTempFDT_ChB <= fTMR_ExitTempFDT_ChC) OR (fTMR_ExitTempFDT_ChB >= fTMR_ExitTempFDT_ChC AND fTMR_ExitTempFDT_ChB <= fTMR_ExitTempFDT_ChA) THEN
        TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChB;
    ELSE
        TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChC;
    END_IF;
ELSIF bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChB AND ((NOT bTMR_ExitTempHealthy_ChC) OR bTMR4_ExitPyrometer_DiscrepAlarm_BC OR bTMR4_ExitPyrometer_DiscrepAlarm_CA) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_AB) THEN
    (* Degraded Mode 2: Channel C Faulty, Average A and B *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 2;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := (fTMR_ExitTempFDT_ChA + fTMR_ExitTempFDT_ChB) * 0.5;
ELSIF bTMR_ExitTempHealthy_ChB AND bTMR_ExitTempHealthy_ChC AND ((NOT bTMR_ExitTempHealthy_ChA) OR bTMR4_ExitPyrometer_DiscrepAlarm_AB OR bTMR4_ExitPyrometer_DiscrepAlarm_CA) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_BC) THEN
    (* Degraded Mode 2: Channel A Faulty, Average B and C *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 2;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := (fTMR_ExitTempFDT_ChB + fTMR_ExitTempFDT_ChC) * 0.5;
ELSIF bTMR_ExitTempHealthy_ChA AND bTMR_ExitTempHealthy_ChC AND ((NOT bTMR_ExitTempHealthy_ChB) OR bTMR4_ExitPyrometer_DiscrepAlarm_AB OR bTMR4_ExitPyrometer_DiscrepAlarm_BC) AND (NOT bTMR4_ExitPyrometer_DiscrepAlarm_CA) THEN
    (* Degraded Mode 2: Channel B Faulty, Average A and C *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 2;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := (fTMR_ExitTempFDT_ChA + fTMR_ExitTempFDT_ChC) * 0.5;
ELSIF bTMR_ExitTempHealthy_ChA AND (NOT bTMR_ExitTempHealthy_ChB) AND (NOT bTMR_ExitTempHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel A Healthy *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 1;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChA;
ELSIF bTMR_ExitTempHealthy_ChB AND (NOT bTMR_ExitTempHealthy_ChA) AND (NOT bTMR_ExitTempHealthy_ChC) THEN
    (* Degraded Mode 1: Sole Channel B Healthy *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 1;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChB;
ELSIF bTMR_ExitTempHealthy_ChC AND (NOT bTMR_ExitTempHealthy_ChA) AND (NOT bTMR_ExitTempHealthy_ChB) THEN
    (* Degraded Mode 1: Sole Channel C Healthy *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 1;
    bTMR4_ExitPyrometer_TriadFaultAlarm := FALSE;
    TMR4_ExitPyrometer_VotedValue := fTMR_ExitTempFDT_ChC;
ELSE
    (* Degraded Mode 0: All Channels Faulty or Divergent — Fail-Safe Assignment *)
    nTMR4_ExitPyrometer_OperatingDegradeMode := 0;
    bTMR4_ExitPyrometer_TriadFaultAlarm := TRUE;
    TMR4_ExitPyrometer_VotedValue := fRefFinishingTemp_FDT;
END_IF;

(* Slew Rate Limiting & Assignment to Functional Output *)
fTempRealCalc4 := TMR4_ExitPyrometer_VotedValue - fExitFinishingTempVoted_degC;
IF fTempRealCalc4 > 15.0 THEN
    fExitFinishingTempVoted_degC := fExitFinishingTempVoted_degC + 15.0;
ELSIF fTempRealCalc4 < -(15.0) THEN
    fExitFinishingTempVoted_degC := fExitFinishingTempVoted_degC - 15.0;
ELSE
    fExitFinishingTempVoted_degC := TMR4_ExitPyrometer_VotedValue;
END_IF;
