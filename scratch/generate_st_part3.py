# Part 3: Phase 1 (2oo3 TMR Voting)
PART_3_PHASE1 = """(*
========================================================================================================================
PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS
========================================================================================================================
*)
(* --- SUB-PHASE 1A: COAXIAL MELT POOL PYROMETRY & THERMAL VISION 2oo3 TMR VOTING ENGINE --- *)
(* Calculate instantaneous pairwise absolute discrepancies across the 3 independent optical sensing channels *)
IF (rPyroMeltPoolTemp_CH1_DegC >= rPyroMeltPoolTemp_CH2_DegC) THEN
    rDiscrepancyPyro_12_DegC := rPyroMeltPoolTemp_CH1_DegC - rPyroMeltPoolTemp_CH2_DegC;
ELSE
    rDiscrepancyPyro_12_DegC := rPyroMeltPoolTemp_CH2_DegC - rPyroMeltPoolTemp_CH1_DegC;
END_IF;

IF (rPyroMeltPoolTemp_CH2_DegC >= rThermalCamMeltTemp_CH3_DegC) THEN
    rDiscrepancyPyro_23_DegC := rPyroMeltPoolTemp_CH2_DegC - rThermalCamMeltTemp_CH3_DegC;
ELSE
    rDiscrepancyPyro_23_DegC := rThermalCamMeltTemp_CH3_DegC - rPyroMeltPoolTemp_CH2_DegC;
END_IF;

IF (rThermalCamMeltTemp_CH3_DegC >= rPyroMeltPoolTemp_CH1_DegC) THEN
    rDiscrepancyPyro_31_DegC := rThermalCamMeltTemp_CH3_DegC - rPyroMeltPoolTemp_CH1_DegC;
ELSE
    rDiscrepancyPyro_31_DegC := rPyroMeltPoolTemp_CH1_DegC - rThermalCamMeltTemp_CH3_DegC;
END_IF;

(* Discrepancy Accumulation Timer 1-2 with 2:1 Asymmetric Recovery Leaky Integrator *)
IF (rDiscrepancyPyro_12_DegC > rPyroDiscrepancyLimit_DegC) THEN
    rTimerPyro_12_ms := rTimerPyro_12_ms + rDeltaTime_ms;
    IF (rTimerPyro_12_ms > 1000.0) THEN
        rTimerPyro_12_ms := 1000.0;
    END_IF;
ELSE
    IF (rTimerPyro_12_ms > (2.0 * rDeltaTime_ms)) THEN
        rTimerPyro_12_ms := rTimerPyro_12_ms - (2.0 * rDeltaTime_ms);
    ELSE
        rTimerPyro_12_ms := 0.0;
    END_IF;
END_IF;

(* Discrepancy Accumulation Timer 2-3 with 2:1 Asymmetric Recovery Leaky Integrator *)
IF (rDiscrepancyPyro_23_DegC > rPyroDiscrepancyLimit_DegC) THEN
    rTimerPyro_23_ms := rTimerPyro_23_ms + rDeltaTime_ms;
    IF (rTimerPyro_23_ms > 1000.0) THEN
        rTimerPyro_23_ms := 1000.0;
    END_IF;
ELSE
    IF (rTimerPyro_23_ms > (2.0 * rDeltaTime_ms)) THEN
        rTimerPyro_23_ms := rTimerPyro_23_ms - (2.0 * rDeltaTime_ms);
    ELSE
        rTimerPyro_23_ms := 0.0;
    END_IF;
END_IF;

(* Discrepancy Accumulation Timer 3-1 with 2:1 Asymmetric Recovery Leaky Integrator *)
IF (rDiscrepancyPyro_31_DegC > rPyroDiscrepancyLimit_DegC) THEN
    rTimerPyro_31_ms := rTimerPyro_31_ms + rDeltaTime_ms;
    IF (rTimerPyro_31_ms > 1000.0) THEN
        rTimerPyro_31_ms := 1000.0;
    END_IF;
ELSE
    IF (rTimerPyro_31_ms > (2.0 * rDeltaTime_ms)) THEN
        rTimerPyro_31_ms := rTimerPyro_31_ms - (2.0 * rDeltaTime_ms);
    ELSE
        rTimerPyro_31_ms := 0.0;
    END_IF;
END_IF;

(* Hardware Discrepancy Fault Tripping & Isolated Channel Fault Identification *)
IF (rTimerPyro_12_ms >= rPyroDiscrepancyTripTime_ms) AND (rTimerPyro_31_ms >= rPyroDiscrepancyTripTime_ms) THEN
    bPyroCh1_Fault := TRUE;
END_IF;

IF (rTimerPyro_12_ms >= rPyroDiscrepancyTripTime_ms) AND (rTimerPyro_23_ms >= rPyroDiscrepancyTripTime_ms) THEN
    bPyroCh2_Fault := TRUE;
END_IF;

IF (rTimerPyro_23_ms >= rPyroDiscrepancyTripTime_ms) AND (rTimerPyro_31_ms >= rPyroDiscrepancyTripTime_ms) THEN
    bPyroCh3_Fault := TRUE;
END_IF;

(* Out-of-Range Physical Plausibility Sanity Checks (Optical Sensor Saturation or Open-Circuit Detection) *)
IF (rPyroMeltPoolTemp_CH1_DegC < -20.0) OR (rPyroMeltPoolTemp_CH1_DegC > 3000.0) THEN
    bPyroCh1_Fault := TRUE;
END_IF;
IF (rPyroMeltPoolTemp_CH2_DegC < -20.0) OR (rPyroMeltPoolTemp_CH2_DegC > 3000.0) THEN
    bPyroCh2_Fault := TRUE;
END_IF;
IF (rThermalCamMeltTemp_CH3_DegC < -20.0) OR (rThermalCamMeltTemp_CH3_DegC > 3000.0) THEN
    bPyroCh3_Fault := TRUE;
END_IF;

(* Count Active Healthy Pyrometry Sockets *)
nPyroHealthyCount := 3;
IF (bPyroCh1_Fault) THEN nPyroHealthyCount := nPyroHealthyCount - 1; END_IF;
IF (bPyroCh2_Fault) THEN nPyroHealthyCount := nPyroHealthyCount - 1; END_IF;
IF (bPyroCh3_Fault) THEN nPyroHealthyCount := nPyroHealthyCount - 1; END_IF;

(* Dynamic Bumpless Voting Synthesis across Available Pyrometry Channels *)
IF (nPyroHealthyCount = 3) THEN
    (* All 3 Channels Healthy: High-Precision Dynamic Median Selection *)
    IF ((rPyroMeltPoolTemp_CH1_DegC >= rPyroMeltPoolTemp_CH2_DegC) AND (rPyroMeltPoolTemp_CH1_DegC <= rThermalCamMeltTemp_CH3_DegC)) OR
       ((rPyroMeltPoolTemp_CH1_DegC <= rPyroMeltPoolTemp_CH2_DegC) AND (rPyroMeltPoolTemp_CH1_DegC >= rThermalCamMeltTemp_CH3_DegC)) THEN
        rVotedPyroTemp_DegC := rPyroMeltPoolTemp_CH1_DegC;
    ELSIF ((rPyroMeltPoolTemp_CH2_DegC >= rPyroMeltPoolTemp_CH1_DegC) AND (rPyroMeltPoolTemp_CH2_DegC <= rThermalCamMeltTemp_CH3_DegC)) OR
          ((rPyroMeltPoolTemp_CH2_DegC <= rPyroMeltPoolTemp_CH1_DegC) AND (rPyroMeltPoolTemp_CH2_DegC >= rThermalCamMeltTemp_CH3_DegC)) THEN
        rVotedPyroTemp_DegC := rPyroMeltPoolTemp_CH2_DegC;
    ELSE
        rVotedPyroTemp_DegC := rThermalCamMeltTemp_CH3_DegC;
    END_IF;
    bTMRMeltPoolDegraded := FALSE;
ELSIF (nPyroHealthyCount = 2) THEN
    (* 2 Channels Healthy: Degraded Mode Arithmetic Mean of Healthy Pair *)
    IF (NOT bPyroCh1_Fault) AND (NOT bPyroCh2_Fault) THEN
        rVotedPyroTemp_DegC := 0.5 * (rPyroMeltPoolTemp_CH1_DegC + rPyroMeltPoolTemp_CH2_DegC);
    ELSIF (NOT bPyroCh2_Fault) AND (NOT bPyroCh3_Fault) THEN
        rVotedPyroTemp_DegC := 0.5 * (rPyroMeltPoolTemp_CH2_DegC + rThermalCamMeltTemp_CH3_DegC);
    ELSE
        rVotedPyroTemp_DegC := 0.5 * (rPyroMeltPoolTemp_CH1_DegC + rThermalCamMeltTemp_CH3_DegC);
    END_IF;
    bTMRMeltPoolDegraded := TRUE;
ELSIF (nPyroHealthyCount = 1) THEN
    (* 1 Channel Healthy: Fallback Single-Channel Mode with Critical Degradation Advisory *)
    IF (NOT bPyroCh1_Fault) THEN
        rVotedPyroTemp_DegC := rPyroMeltPoolTemp_CH1_DegC;
    ELSIF (NOT bPyroCh2_Fault) THEN
        rVotedPyroTemp_DegC := rPyroMeltPoolTemp_CH2_DegC;
    ELSE
        rVotedPyroTemp_DegC := rThermalCamMeltTemp_CH3_DegC;
    END_IF;
    bTMRMeltPoolDegraded := TRUE;
ELSE
    (* Total Pyrometry Redundancy Exhaustion (0 Channels): Latch Critical Alarm and Fallback to Safe Hold *)
    bAlarm_PyroTMR_Critical := TRUE;
    bTMRMeltPoolDegraded := TRUE;
    (* Hold previous valid temperature estimation to prevent numerical division singularities *)
END_IF;
rVotedMeltPoolTemp_DegC := rVotedPyroTemp_DegC;

(* --- SUB-PHASE 1B: 3D VISION PROFILOMETRY HAIRPIN PIN-TO-PIN GAP 2oo3 TMR VOTING ENGINE --- *)
(* Calculate instantaneous pairwise absolute discrepancies across the 3 independent gap metrology sensors *)
IF (rVisionPinGap_CH1_um >= rVisionPinGap_CH2_um) THEN
    rDiscrepancyGap_12_um := rVisionPinGap_CH1_um - rVisionPinGap_CH2_um;
ELSE
    rDiscrepancyGap_12_um := rVisionPinGap_CH2_um - rVisionPinGap_CH1_um;
END_IF;

IF (rVisionPinGap_CH2_um >= rVisionPinGap_CH3_um) THEN
    rDiscrepancyGap_23_um := rVisionPinGap_CH2_um - rVisionPinGap_CH3_um;
ELSE
    rDiscrepancyGap_23_um := rVisionPinGap_CH3_um - rVisionPinGap_CH2_um;
END_IF;

IF (rVisionPinGap_CH3_um >= rVisionPinGap_CH1_um) THEN
    rDiscrepancyGap_31_um := rVisionPinGap_CH3_um - rVisionPinGap_CH1_um;
ELSE
    rDiscrepancyGap_31_um := rVisionPinGap_CH1_um - rVisionPinGap_CH3_um;
END_IF;

(* Discrepancy Accumulation Timer Gap 1-2 *)
IF (rDiscrepancyGap_12_um > rGapDiscrepancyLimit_um) THEN
    rTimerGap_12_ms := rTimerGap_12_ms + rDeltaTime_ms;
    IF (rTimerGap_12_ms > 1000.0) THEN
        rTimerGap_12_ms := 1000.0;
    END_IF;
ELSE
    IF (rTimerGap_12_ms > (2.0 * rDeltaTime_ms)) THEN
        rTimerGap_12_ms := rTimerGap_12_ms - (2.0 * rDeltaTime_ms);
    ELSE
        rTimerGap_12_ms := 0.0;
    END_IF;
END_IF;

(* Discrepancy Accumulation Timer Gap 2-3 *)
IF (rDiscrepancyGap_23_um > rGapDiscrepancyLimit_um) THEN
    rTimerGap_23_ms := rTimerGap_23_ms + rDeltaTime_ms;
    IF (rTimerGap_23_ms > 1000.0) THEN
        rTimerGap_23_ms := 1000.0;
    END_IF;
ELSE
    IF (rTimerGap_23_ms > (2.0 * rDeltaTime_ms)) THEN
        rTimerGap_23_ms := rTimerGap_23_ms - (2.0 * rDeltaTime_ms);
    ELSE
        rTimerGap_23_ms := 0.0;
    END_IF;
END_IF;

(* Discrepancy Accumulation Timer Gap 3-1 *)
IF (rDiscrepancyGap_31_um > rGapDiscrepancyLimit_um) THEN
    rTimerGap_31_ms := rTimerGap_31_ms + rDeltaTime_ms;
    IF (rTimerGap_31_ms > 1000.0) THEN
        rTimerGap_31_ms := 1000.0;
    END_IF;
ELSE
    IF (rTimerGap_31_ms > (2.0 * rDeltaTime_ms)) THEN
        rTimerGap_31_ms := rTimerGap_31_ms - (2.0 * rDeltaTime_ms);
    ELSE
        rTimerGap_31_ms := 0.0;
    END_IF;
END_IF;

(* Gap Discrepancy Fault Tripping & Isolated Sensor Identification *)
IF (rTimerGap_12_ms >= rGapDiscrepancyTripTime_ms) AND (rTimerGap_31_ms >= rGapDiscrepancyTripTime_ms) THEN
    bGapCh1_Fault := TRUE;
END_IF;

IF (rTimerGap_12_ms >= rGapDiscrepancyTripTime_ms) AND (rTimerGap_23_ms >= rGapDiscrepancyTripTime_ms) THEN
    bGapCh2_Fault := TRUE;
END_IF;

IF (rTimerGap_23_ms >= rGapDiscrepancyTripTime_ms) AND (rTimerGap_31_ms >= rGapDiscrepancyTripTime_ms) THEN
    bGapCh3_Fault := TRUE;
END_IF;

(* Out-of-Range Physical Plausibility Sanity Checks for Gap Sensors *)
IF (rVisionPinGap_CH1_um < 0.0) OR (rVisionPinGap_CH1_um > 2000.0) THEN
    bGapCh1_Fault := TRUE;
END_IF;
IF (rVisionPinGap_CH2_um < 0.0) OR (rVisionPinGap_CH2_um > 2000.0) THEN
    bGapCh2_Fault := TRUE;
END_IF;
IF (rVisionPinGap_CH3_um < 0.0) OR (rVisionPinGap_CH3_um > 2000.0) THEN
    bGapCh3_Fault := TRUE;
END_IF;

(* Count Active Healthy Gap Metrology Sockets *)
nGapHealthyCount := 3;
IF (bGapCh1_Fault) THEN nGapHealthyCount := nGapHealthyCount - 1; END_IF;
IF (bGapCh2_Fault) THEN nGapHealthyCount := nGapHealthyCount - 1; END_IF;
IF (bGapCh3_Fault) THEN nGapHealthyCount := nGapHealthyCount - 1; END_IF;

(* Dynamic Bumpless Voting Synthesis across Available Gap Sensors *)
IF (nGapHealthyCount = 3) THEN
    (* All 3 Sensors Healthy: Precision Dynamic Median Selection *)
    IF ((rVisionPinGap_CH1_um >= rVisionPinGap_CH2_um) AND (rVisionPinGap_CH1_um <= rVisionPinGap_CH3_um)) OR
       ((rVisionPinGap_CH1_um <= rVisionPinGap_CH2_um) AND (rVisionPinGap_CH1_um >= rVisionPinGap_CH3_um)) THEN
        rVotedGap_um := rVisionPinGap_CH1_um;
    ELSIF ((rVisionPinGap_CH2_um >= rVisionPinGap_CH1_um) AND (rVisionPinGap_CH2_um <= rVisionPinGap_CH3_um)) OR
          ((rVisionPinGap_CH2_um <= rVisionPinGap_CH1_um) AND (rVisionPinGap_CH2_um >= rVisionPinGap_CH3_um)) THEN
        rVotedGap_um := rVisionPinGap_CH2_um;
    ELSE
        rVotedGap_um := rVisionPinGap_CH3_um;
    END_IF;
    bTMRVisionGapDegraded := FALSE;
ELSIF (nGapHealthyCount = 2) THEN
    (* 2 Sensors Healthy: Degraded Mode Arithmetic Mean of Healthy Pair *)
    IF (NOT bGapCh1_Fault) AND (NOT bGapCh2_Fault) THEN
        rVotedGap_um := 0.5 * (rVisionPinGap_CH1_um + rVisionPinGap_CH2_um);
    ELSIF (NOT bGapCh2_Fault) AND (NOT bGapCh3_Fault) THEN
        rVotedGap_um := 0.5 * (rVisionPinGap_CH2_um + rVisionPinGap_CH3_um);
    ELSE
        rVotedGap_um := 0.5 * (rVisionPinGap_CH1_um + rVisionPinGap_CH3_um);
    END_IF;
    bTMRVisionGapDegraded := TRUE;
ELSIF (nGapHealthyCount = 1) THEN
    (* 1 Sensor Healthy: Fallback Single-Sensor Mode *)
    IF (NOT bGapCh1_Fault) THEN
        rVotedGap_um := rVisionPinGap_CH1_um;
    ELSIF (NOT bGapCh2_Fault) THEN
        rVotedGap_um := rVisionPinGap_CH2_um;
    ELSE
        rVotedGap_um := rVisionPinGap_CH3_um;
    END_IF;
    bTMRVisionGapDegraded := TRUE;
ELSE
    (* Total Gap Redundancy Exhaustion (0 Sensors): Latch Critical Alarm *)
    bAlarm_VisionTMR_Critical := TRUE;
    bTMRVisionGapDegraded := TRUE;
END_IF;
rVotedHairpinGap_um := rVotedGap_um;
"""

print("Part 3 defined, length:", len(PART_3_PHASE1))
