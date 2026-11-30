(* =================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(*          FOUR SENSOR TRIADS: SPINDLE SPEED, CORIOLIS FLOW, SA1 SHAPING AIR, BOOTH DOWNDRAFT      *)
(* =================================================================================================== *)

bTmrDegradedModeActive := FALSE; (* Reset Degraded Mode Flag Each Scan *)

(* ==================== TRIAD 1: HIGH-SPEED TURBINE SPINDLE SPEED PICKUPS [rpm] ==================== *)
tmr_Speed_TriadRaw[1] := rTurbineSpeedSensor_ChA;
tmr_Speed_TriadRaw[2] := rTurbineSpeedSensor_ChB;
tmr_Speed_TriadRaw[3] := rTurbineSpeedSensor_ChC;

(* Range Plausibility Pre-Screening [10,000 to 75,000 rpm] *)
IF (tmr_Speed_TriadRaw[1] < 0.0) OR (tmr_Speed_TriadRaw[1] > 75000.0) THEN
    tmr_Speed_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Speed_TriadRaw[2] < 0.0) OR (tmr_Speed_TriadRaw[2] > 75000.0) THEN
    tmr_Speed_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Speed_TriadRaw[3] < 0.0) OR (tmr_Speed_TriadRaw[3] > 75000.0) THEN
    tmr_Speed_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Speed_TriadRaw[1] - tmr_Speed_TriadRaw[2]) > rTol_SpeedDiscrep_rpm THEN
    IF ABS(tmr_Speed_TriadRaw[1] - tmr_Speed_TriadRaw[3]) > rTol_SpeedDiscrep_rpm THEN
        tmr_Speed_DiscrepTimer_s[1] := tmr_Speed_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Speed_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Speed_TriadRaw[2] - tmr_Speed_TriadRaw[3]) > rTol_SpeedDiscrep_rpm THEN
        tmr_Speed_DiscrepTimer_s[2] := tmr_Speed_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Speed_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Speed_DiscrepTimer_s[1] := 0.0;
    tmr_Speed_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Speed_TriadRaw[3] - tmr_Speed_TriadRaw[1]) > rTol_SpeedDiscrep_rpm) AND 
   (ABS(tmr_Speed_TriadRaw[3] - tmr_Speed_TriadRaw[2]) > rTol_SpeedDiscrep_rpm) THEN
    tmr_Speed_DiscrepTimer_s[3] := tmr_Speed_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Speed_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Speed_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Speed_ChannelFault[1] := TRUE; (* Latch Channel 1 Discrepancy Failure *)
END_IF;
IF tmr_Speed_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Speed_ChannelFault[2] := TRUE; (* Latch Channel 2 Discrepancy Failure *)
END_IF;
IF tmr_Speed_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Speed_ChannelFault[3] := TRUE; (* Latch Channel 3 Discrepancy Failure *)
END_IF;

(* Healthy Channel Count *)
tmr_Speed_HealthyCount := 0;
IF NOT tmr_Speed_ChannelFault[1] THEN
    tmr_Speed_HealthyCount := tmr_Speed_HealthyCount + 1;
END_IF;
IF NOT tmr_Speed_ChannelFault[2] THEN
    tmr_Speed_HealthyCount := tmr_Speed_HealthyCount + 1;
END_IF;
IF NOT tmr_Speed_ChannelFault[3] THEN
    tmr_Speed_HealthyCount := tmr_Speed_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Speed_HealthyCount = 3 THEN
    (* Full 2oo3 Triple Modular Redundancy - Mid-Value Selection *)
    IF (tmr_Speed_TriadRaw[1] >= tmr_Speed_TriadRaw[2] AND tmr_Speed_TriadRaw[1] <= tmr_Speed_TriadRaw[3]) OR
       (tmr_Speed_TriadRaw[1] >= tmr_Speed_TriadRaw[3] AND tmr_Speed_TriadRaw[1] <= tmr_Speed_TriadRaw[2]) THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[1];
    ELSIF (tmr_Speed_TriadRaw[2] >= tmr_Speed_TriadRaw[1] AND tmr_Speed_TriadRaw[2] <= tmr_Speed_TriadRaw[3]) OR
          (tmr_Speed_TriadRaw[2] >= tmr_Speed_TriadRaw[3] AND tmr_Speed_TriadRaw[2] <= tmr_Speed_TriadRaw[1]) THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[2];
    ELSE
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[3];
    END_IF;
ELSIF tmr_Speed_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual Modular Redundancy - Arithmetic Mean *)
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Speed_ChannelFault[1] AND NOT tmr_Speed_ChannelFault[2] THEN
        rVoted_TurbineSpeed_rpm := (tmr_Speed_TriadRaw[1] + tmr_Speed_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Speed_ChannelFault[1] AND NOT tmr_Speed_ChannelFault[3] THEN
        rVoted_TurbineSpeed_rpm := (tmr_Speed_TriadRaw[1] + tmr_Speed_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_TurbineSpeed_rpm := (tmr_Speed_TriadRaw[2] + tmr_Speed_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Speed_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Channel Fallback *)
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Speed_ChannelFault[1] THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[1];
    ELSIF NOT tmr_Speed_ChannelFault[2] THEN
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[2];
    ELSE
        rVoted_TurbineSpeed_rpm := tmr_Speed_TriadRaw[3];
    END_IF;
ELSE
    (* Total Triad Failure - Hold Last Value and Assert Safety Condition *)
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* ==================== TRIAD 2: CORIOLIS PAINT MASS FLOW TRANSDUCERS [cc/min] ==================== *)
tmr_Flow_TriadRaw[1] := rPaintFlowRate_ChA;
tmr_Flow_TriadRaw[2] := rPaintFlowRate_ChB;
tmr_Flow_TriadRaw[3] := rPaintFlowRate_ChC;

(* Range Plausibility Pre-Screening [0.0 to 600.0 cc/min] *)
IF (tmr_Flow_TriadRaw[1] < -5.0) OR (tmr_Flow_TriadRaw[1] > 600.0) THEN
    tmr_Flow_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Flow_TriadRaw[2] < -5.0) OR (tmr_Flow_TriadRaw[2] > 600.0) THEN
    tmr_Flow_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Flow_TriadRaw[3] < -5.0) OR (tmr_Flow_TriadRaw[3] > 600.0) THEN
    tmr_Flow_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Flow_TriadRaw[1] - tmr_Flow_TriadRaw[2]) > rTol_FlowDiscrep_cc_min THEN
    IF ABS(tmr_Flow_TriadRaw[1] - tmr_Flow_TriadRaw[3]) > rTol_FlowDiscrep_cc_min THEN
        tmr_Flow_DiscrepTimer_s[1] := tmr_Flow_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Flow_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Flow_TriadRaw[2] - tmr_Flow_TriadRaw[3]) > rTol_FlowDiscrep_cc_min THEN
        tmr_Flow_DiscrepTimer_s[2] := tmr_Flow_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Flow_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Flow_DiscrepTimer_s[1] := 0.0;
    tmr_Flow_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Flow_TriadRaw[3] - tmr_Flow_TriadRaw[1]) > rTol_FlowDiscrep_cc_min) AND 
   (ABS(tmr_Flow_TriadRaw[3] - tmr_Flow_TriadRaw[2]) > rTol_FlowDiscrep_cc_min) THEN
    tmr_Flow_DiscrepTimer_s[3] := tmr_Flow_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Flow_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Flow_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Flow_ChannelFault[1] := TRUE;
END_IF;
IF tmr_Flow_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Flow_ChannelFault[2] := TRUE;
END_IF;
IF tmr_Flow_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Flow_ChannelFault[3] := TRUE;
END_IF;

(* Healthy Channel Count *)
tmr_Flow_HealthyCount := 0;
IF NOT tmr_Flow_ChannelFault[1] THEN
    tmr_Flow_HealthyCount := tmr_Flow_HealthyCount + 1;
END_IF;
IF NOT tmr_Flow_ChannelFault[2] THEN
    tmr_Flow_HealthyCount := tmr_Flow_HealthyCount + 1;
END_IF;
IF NOT tmr_Flow_ChannelFault[3] THEN
    tmr_Flow_HealthyCount := tmr_Flow_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Flow_HealthyCount = 3 THEN
    IF (tmr_Flow_TriadRaw[1] >= tmr_Flow_TriadRaw[2] AND tmr_Flow_TriadRaw[1] <= tmr_Flow_TriadRaw[3]) OR
       (tmr_Flow_TriadRaw[1] >= tmr_Flow_TriadRaw[3] AND tmr_Flow_TriadRaw[1] <= tmr_Flow_TriadRaw[2]) THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[1];
    ELSIF (tmr_Flow_TriadRaw[2] >= tmr_Flow_TriadRaw[1] AND tmr_Flow_TriadRaw[2] <= tmr_Flow_TriadRaw[3]) OR
          (tmr_Flow_TriadRaw[2] >= tmr_Flow_TriadRaw[3] AND tmr_Flow_TriadRaw[2] <= tmr_Flow_TriadRaw[1]) THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[2];
    ELSE
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[3];
    END_IF;
ELSIF tmr_Flow_HealthyCount = 2 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Flow_ChannelFault[1] AND NOT tmr_Flow_ChannelFault[2] THEN
        rVoted_PaintFlow_cc_min := (tmr_Flow_TriadRaw[1] + tmr_Flow_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Flow_ChannelFault[1] AND NOT tmr_Flow_ChannelFault[3] THEN
        rVoted_PaintFlow_cc_min := (tmr_Flow_TriadRaw[1] + tmr_Flow_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_PaintFlow_cc_min := (tmr_Flow_TriadRaw[2] + tmr_Flow_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Flow_HealthyCount = 1 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Flow_ChannelFault[1] THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[1];
    ELSIF NOT tmr_Flow_ChannelFault[2] THEN
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[2];
    ELSE
        rVoted_PaintFlow_cc_min := tmr_Flow_TriadRaw[3];
    END_IF;
ELSE
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* ==================== TRIAD 3: SA1 INNER SHROUD FOCUS AIR PRESSURE [bar] ==================== *)
tmr_Sa1_TriadRaw[1] := rInnerShapingAirPress_ChA;
tmr_Sa1_TriadRaw[2] := rInnerShapingAirPress_ChB;
tmr_Sa1_TriadRaw[3] := rInnerShapingAirPress_ChC;

(* Range Plausibility Pre-Screening [0.0 to 7.0 bar] *)
IF (tmr_Sa1_TriadRaw[1] < -0.1) OR (tmr_Sa1_TriadRaw[1] > 7.0) THEN
    tmr_Sa1_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Sa1_TriadRaw[2] < -0.1) OR (tmr_Sa1_TriadRaw[2] > 7.0) THEN
    tmr_Sa1_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Sa1_TriadRaw[3] < -0.1) OR (tmr_Sa1_TriadRaw[3] > 7.0) THEN
    tmr_Sa1_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Sa1_TriadRaw[1] - tmr_Sa1_TriadRaw[2]) > rTol_Sa1Discrep_bar THEN
    IF ABS(tmr_Sa1_TriadRaw[1] - tmr_Sa1_TriadRaw[3]) > rTol_Sa1Discrep_bar THEN
        tmr_Sa1_DiscrepTimer_s[1] := tmr_Sa1_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Sa1_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Sa1_TriadRaw[2] - tmr_Sa1_TriadRaw[3]) > rTol_Sa1Discrep_bar THEN
        tmr_Sa1_DiscrepTimer_s[2] := tmr_Sa1_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Sa1_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Sa1_DiscrepTimer_s[1] := 0.0;
    tmr_Sa1_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Sa1_TriadRaw[3] - tmr_Sa1_TriadRaw[1]) > rTol_Sa1Discrep_bar) AND 
   (ABS(tmr_Sa1_TriadRaw[3] - tmr_Sa1_TriadRaw[2]) > rTol_Sa1Discrep_bar) THEN
    tmr_Sa1_DiscrepTimer_s[3] := tmr_Sa1_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Sa1_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Sa1_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Sa1_ChannelFault[1] := TRUE;
END_IF;
IF tmr_Sa1_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Sa1_ChannelFault[2] := TRUE;
END_IF;
IF tmr_Sa1_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Sa1_ChannelFault[3] := TRUE;
END_IF;

(* Healthy Channel Count *)
tmr_Sa1_HealthyCount := 0;
IF NOT tmr_Sa1_ChannelFault[1] THEN
    tmr_Sa1_HealthyCount := tmr_Sa1_HealthyCount + 1;
END_IF;
IF NOT tmr_Sa1_ChannelFault[2] THEN
    tmr_Sa1_HealthyCount := tmr_Sa1_HealthyCount + 1;
END_IF;
IF NOT tmr_Sa1_ChannelFault[3] THEN
    tmr_Sa1_HealthyCount := tmr_Sa1_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Sa1_HealthyCount = 3 THEN
    IF (tmr_Sa1_TriadRaw[1] >= tmr_Sa1_TriadRaw[2] AND tmr_Sa1_TriadRaw[1] <= tmr_Sa1_TriadRaw[3]) OR
       (tmr_Sa1_TriadRaw[1] >= tmr_Sa1_TriadRaw[3] AND tmr_Sa1_TriadRaw[1] <= tmr_Sa1_TriadRaw[2]) THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[1];
    ELSIF (tmr_Sa1_TriadRaw[2] >= tmr_Sa1_TriadRaw[1] AND tmr_Sa1_TriadRaw[2] <= tmr_Sa1_TriadRaw[3]) OR
          (tmr_Sa1_TriadRaw[2] >= tmr_Sa1_TriadRaw[3] AND tmr_Sa1_TriadRaw[2] <= tmr_Sa1_TriadRaw[1]) THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[2];
    ELSE
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[3];
    END_IF;
ELSIF tmr_Sa1_HealthyCount = 2 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Sa1_ChannelFault[1] AND NOT tmr_Sa1_ChannelFault[2] THEN
        rVoted_InnerShapingAir_bar := (tmr_Sa1_TriadRaw[1] + tmr_Sa1_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Sa1_ChannelFault[1] AND NOT tmr_Sa1_ChannelFault[3] THEN
        rVoted_InnerShapingAir_bar := (tmr_Sa1_TriadRaw[1] + tmr_Sa1_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_InnerShapingAir_bar := (tmr_Sa1_TriadRaw[2] + tmr_Sa1_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Sa1_HealthyCount = 1 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Sa1_ChannelFault[1] THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[1];
    ELSIF NOT tmr_Sa1_ChannelFault[2] THEN
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[2];
    ELSE
        rVoted_InnerShapingAir_bar := tmr_Sa1_TriadRaw[3];
    END_IF;
ELSE
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;

(* ==================== TRIAD 4: BOOTH DOWNDRAFT VELOCITY ANEMOMETERS [m/s] ==================== *)
tmr_Draft_TriadRaw[1] := rBoothDowndraftVel_ChA;
tmr_Draft_TriadRaw[2] := rBoothDowndraftVel_ChB;
tmr_Draft_TriadRaw[3] := rBoothDowndraftVel_ChC;

(* Range Plausibility Pre-Screening [0.0 to 1.5 m/s] *)
IF (tmr_Draft_TriadRaw[1] < 0.0) OR (tmr_Draft_TriadRaw[1] > 1.5) THEN
    tmr_Draft_ChannelFault[1] := TRUE;
END_IF;
IF (tmr_Draft_TriadRaw[2] < 0.0) OR (tmr_Draft_TriadRaw[2] > 1.5) THEN
    tmr_Draft_ChannelFault[2] := TRUE;
END_IF;
IF (tmr_Draft_TriadRaw[3] < 0.0) OR (tmr_Draft_TriadRaw[3] > 1.5) THEN
    tmr_Draft_ChannelFault[3] := TRUE;
END_IF;

(* Pairwise Discrepancy Evaluation *)
IF ABS(tmr_Draft_TriadRaw[1] - tmr_Draft_TriadRaw[2]) > rTol_DraftDiscrep_m_s THEN
    IF ABS(tmr_Draft_TriadRaw[1] - tmr_Draft_TriadRaw[3]) > rTol_DraftDiscrep_m_s THEN
        tmr_Draft_DiscrepTimer_s[1] := tmr_Draft_DiscrepTimer_s[1] + dt_s;
    ELSE
        tmr_Draft_DiscrepTimer_s[1] := 0.0;
    END_IF;
    IF ABS(tmr_Draft_TriadRaw[2] - tmr_Draft_TriadRaw[3]) > rTol_DraftDiscrep_m_s THEN
        tmr_Draft_DiscrepTimer_s[2] := tmr_Draft_DiscrepTimer_s[2] + dt_s;
    ELSE
        tmr_Draft_DiscrepTimer_s[2] := 0.0;
    END_IF;
ELSE
    tmr_Draft_DiscrepTimer_s[1] := 0.0;
    tmr_Draft_DiscrepTimer_s[2] := 0.0;
END_IF;

IF (ABS(tmr_Draft_TriadRaw[3] - tmr_Draft_TriadRaw[1]) > rTol_DraftDiscrep_m_s) AND 
   (ABS(tmr_Draft_TriadRaw[3] - tmr_Draft_TriadRaw[2]) > rTol_DraftDiscrep_m_s) THEN
    tmr_Draft_DiscrepTimer_s[3] := tmr_Draft_DiscrepTimer_s[3] + dt_s;
ELSE
    tmr_Draft_DiscrepTimer_s[3] := 0.0;
END_IF;

IF tmr_Draft_DiscrepTimer_s[1] >= rDiscrepancyPersistLimit_s THEN
    tmr_Draft_ChannelFault[1] := TRUE;
END_IF;
IF tmr_Draft_DiscrepTimer_s[2] >= rDiscrepancyPersistLimit_s THEN
    tmr_Draft_ChannelFault[2] := TRUE;
END_IF;
IF tmr_Draft_DiscrepTimer_s[3] >= rDiscrepancyPersistLimit_s THEN
    tmr_Draft_ChannelFault[3] := TRUE;
END_IF;

(* Healthy Channel Count *)
tmr_Draft_HealthyCount := 0;
IF NOT tmr_Draft_ChannelFault[1] THEN
    tmr_Draft_HealthyCount := tmr_Draft_HealthyCount + 1;
END_IF;
IF NOT tmr_Draft_ChannelFault[2] THEN
    tmr_Draft_HealthyCount := tmr_Draft_HealthyCount + 1;
END_IF;
IF NOT tmr_Draft_ChannelFault[3] THEN
    tmr_Draft_HealthyCount := tmr_Draft_HealthyCount + 1;
END_IF;

(* 2oo3 Median Voting & Bumpless Degradation Logic *)
IF tmr_Draft_HealthyCount = 3 THEN
    IF (tmr_Draft_TriadRaw[1] >= tmr_Draft_TriadRaw[2] AND tmr_Draft_TriadRaw[1] <= tmr_Draft_TriadRaw[3]) OR
       (tmr_Draft_TriadRaw[1] >= tmr_Draft_TriadRaw[3] AND tmr_Draft_TriadRaw[1] <= tmr_Draft_TriadRaw[2]) THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[1];
    ELSIF (tmr_Draft_TriadRaw[2] >= tmr_Draft_TriadRaw[1] AND tmr_Draft_TriadRaw[2] <= tmr_Draft_TriadRaw[3]) OR
          (tmr_Draft_TriadRaw[2] >= tmr_Draft_TriadRaw[3] AND tmr_Draft_TriadRaw[2] <= tmr_Draft_TriadRaw[1]) THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[2];
    ELSE
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[3];
    END_IF;
ELSIF tmr_Draft_HealthyCount = 2 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Draft_ChannelFault[1] AND NOT tmr_Draft_ChannelFault[2] THEN
        rVoted_BoothDowndraft_m_s := (tmr_Draft_TriadRaw[1] + tmr_Draft_TriadRaw[2]) * 0.5;
    ELSIF NOT tmr_Draft_ChannelFault[1] AND NOT tmr_Draft_ChannelFault[3] THEN
        rVoted_BoothDowndraft_m_s := (tmr_Draft_TriadRaw[1] + tmr_Draft_TriadRaw[3]) * 0.5;
    ELSE
        rVoted_BoothDowndraft_m_s := (tmr_Draft_TriadRaw[2] + tmr_Draft_TriadRaw[3]) * 0.5;
    END_IF;
ELSIF tmr_Draft_HealthyCount = 1 THEN
    bTmrDegradedModeActive := TRUE;
    IF NOT tmr_Draft_ChannelFault[1] THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[1];
    ELSIF NOT tmr_Draft_ChannelFault[2] THEN
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[2];
    ELSE
        rVoted_BoothDowndraft_m_s := tmr_Draft_TriadRaw[3];
    END_IF;
ELSE
    bTmrDegradedModeActive := TRUE;
    bSafetyTripInterlockOpen := TRUE;
END_IF;
