# scratch/prismatic_electrolyte_fill/part2_tmr_sensor_voting.py
# -*- coding: utf-8 -*-
"""
Part 2: Phase 1 - Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
Target: FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
"""

def get_part2():
    code = """
(*
========================================================================================================================
PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
========================================================================================================================
Rigorous fault-tolerant arbitration across 4 critical cyber-physical instrumentation triads:
  1. Triad 1: Chamber Absolute Vacuum Pressure Sensors (Pirani / Capacitance Diaphragm Manometers)
  2. Triad 2: Coriolis Mass Flow Rate Transmitters (High-Speed Oscillating U-Tube Pickups)
  3. Triad 3: In-Situ Ultrasonic Wetting Acoustic Transducers (Broadband Compression Wave Receivers)
  4. Triad 4: Analytical Tare / Gross Electronic Scales (Hermetic Stainless Shear-Beam Load Cells)

Architectural Voting Logic:
  - Full pairwise absolute discrepancy evaluation (|Ch1 - Ch2|, |Ch2 - Ch3|, |Ch3 - Ch1|)
  - Continuous persistence discrepancy integration with deterministic scan step (Delta_t = r_ScanDeltaSec * 1000.0 [ms])
  - Out-of-bounds physical range gating with transducer open/short circuit diagnostics
  - Triplex Mode: True median selection (S_median = S1 + S2 + S3 - MIN(S1, S2, S3) - MAX(S1, S2, S3))
  - Duplex Mode: Bumpless transition to arithmetic mean of healthy pair upon isolated channel divergence
  - Simplex Mode: Failsafe fallback to solitary surviving sensor with operator advisory alarm
  - Fail-Safe Lockout: Total sensor triad failure latching emergency stop and nitrogen chamber flood
========================================================================================================================
*)

(* ==================================================================================================================== *)
(* 1.1 TRIAD 1: 2oo3 TMR ARBITRATION - VACUUM CHAMBER ABSOLUTE PRESSURE TRANSMITTERS                                  *)
(* ==================================================================================================================== *)
(* Sensor Range Verification: Pirani / Capacitance Manometer Operational Span [0.0001 mbar to 1200.0 mbar] *)
IF r_VacPressure_Pirani_ChA < 0.0001 OR r_VacPressure_Pirani_ChA > 1200.0 THEN
    bVac01_Healthy := FALSE;
END_IF;

IF r_VacPressure_Pirani_ChB < 0.0001 OR r_VacPressure_Pirani_ChB > 1200.0 THEN
    bVac02_Healthy := FALSE;
END_IF;

IF r_VacPressure_Pirani_ChC < 0.0001 OR r_VacPressure_Pirani_ChC > 1200.0 THEN
    bVac03_Healthy := FALSE;
END_IF;

(* Pairwise Absolute Discrepancy Calculations *)
rDiff_Vac_12 := ABS(r_VacPressure_Pirani_ChA - r_VacPressure_Pirani_ChB);
rDiff_Vac_23 := ABS(r_VacPressure_Pirani_ChB - r_VacPressure_Pirani_ChC);
rDiff_Vac_31 := ABS(r_VacPressure_Pirani_ChC - r_VacPressure_Pirani_ChA);

(* Discrepancy Persistence Integration: Pair 1-2 *)
IF rDiff_Vac_12 > rTMR_DiscrepancyLimit_Vac THEN
    rTimer_Vac_Discrep_12_ms := rTimer_Vac_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Vac_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        (* Identify rogue channel via cross-comparison against Channel C *)
        IF rDiff_Vac_31 < rTMR_DiscrepancyLimit_Vac THEN
            bVac02_Healthy := FALSE; (* Ch2 differs from both Ch1 and Ch3 *)
        ELSIF rDiff_Vac_23 < rTMR_DiscrepancyLimit_Vac THEN
            bVac01_Healthy := FALSE; (* Ch1 differs from both Ch2 and Ch3 *)
        ELSE
            bVac01_Healthy := FALSE;
            bVac02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Vac_Discrep_12_ms > 0.0 THEN
        rTimer_Vac_Discrep_12_ms := rTimer_Vac_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Vac_Discrep_12_ms < 0.0 THEN
            rTimer_Vac_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Discrepancy Persistence Integration: Pair 2-3 *)
IF rDiff_Vac_23 > rTMR_DiscrepancyLimit_Vac THEN
    rTimer_Vac_Discrep_23_ms := rTimer_Vac_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Vac_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Vac_12 < rTMR_DiscrepancyLimit_Vac THEN
            bVac03_Healthy := FALSE; (* Ch3 differs from both Ch1 and Ch2 *)
        ELSIF rDiff_Vac_31 < rTMR_DiscrepancyLimit_Vac THEN
            bVac02_Healthy := FALSE; (* Ch2 differs from both Ch1 and Ch3 *)
        ELSE
            bVac02_Healthy := FALSE;
            bVac03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Vac_Discrep_23_ms > 0.0 THEN
        rTimer_Vac_Discrep_23_ms := rTimer_Vac_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Vac_Discrep_23_ms < 0.0 THEN
            rTimer_Vac_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Discrepancy Persistence Integration: Pair 3-1 *)
IF rDiff_Vac_31 > rTMR_DiscrepancyLimit_Vac THEN
    rTimer_Vac_Discrep_31_ms := rTimer_Vac_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Vac_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Vac_23 < rTMR_DiscrepancyLimit_Vac THEN
            bVac01_Healthy := FALSE; (* Ch1 differs from both Ch2 and Ch3 *)
        ELSIF rDiff_Vac_12 < rTMR_DiscrepancyLimit_Vac THEN
            bVac03_Healthy := FALSE; (* Ch3 differs from both Ch1 and Ch2 *)
        ELSE
            bVac03_Healthy := FALSE;
            bVac01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Vac_Discrep_31_ms > 0.0 THEN
        rTimer_Vac_Discrep_31_ms := rTimer_Vac_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Vac_Discrep_31_ms < 0.0 THEN
            rTimer_Vac_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Dynamic Mode Arbitration & Median Selection: Vacuum Suite *)
IF bVac01_Healthy AND bVac02_Healthy AND bVac03_Healthy THEN
    (* Triplex Mode: True Median Value Execution *)
    bVac_DegradedDuplex := FALSE;
    bVac_CriticalTrip := FALSE;
    IF (r_VacPressure_Pirani_ChA >= r_VacPressure_Pirani_ChB AND r_VacPressure_Pirani_ChA <= r_VacPressure_Pirani_ChC) OR
       (r_VacPressure_Pirani_ChA <= r_VacPressure_Pirani_ChB AND r_VacPressure_Pirani_ChA >= r_VacPressure_Pirani_ChC) THEN
        rVotedVacPressure_mbar := r_VacPressure_Pirani_ChA;
    ELSIF (r_VacPressure_Pirani_ChB >= r_VacPressure_Pirani_ChA AND r_VacPressure_Pirani_ChB <= r_VacPressure_Pirani_ChC) OR
          (r_VacPressure_Pirani_ChB <= r_VacPressure_Pirani_ChA AND r_VacPressure_Pirani_ChB >= r_VacPressure_Pirani_ChC) THEN
        rVotedVacPressure_mbar := r_VacPressure_Pirani_ChB;
    ELSE
        rVotedVacPressure_mbar := r_VacPressure_Pirani_ChC;
    END_IF;
ELSIF bVac01_Healthy AND bVac02_Healthy THEN
    (* Duplex Mode: Channels 1 and 2 Healthy *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := 0.50 * (r_VacPressure_Pirani_ChA + r_VacPressure_Pirani_ChB);
ELSIF bVac02_Healthy AND bVac03_Healthy THEN
    (* Duplex Mode: Channels 2 and 3 Healthy *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := 0.50 * (r_VacPressure_Pirani_ChB + r_VacPressure_Pirani_ChC);
ELSIF bVac03_Healthy AND bVac01_Healthy THEN
    (* Duplex Mode: Channels 3 and 1 Healthy *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := 0.50 * (r_VacPressure_Pirani_ChC + r_VacPressure_Pirani_ChA);
ELSIF bVac01_Healthy THEN
    (* Simplex Mode: Solitary Channel 1 *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := r_VacPressure_Pirani_ChA;
ELSIF bVac02_Healthy THEN
    (* Simplex Mode: Solitary Channel 2 *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := r_VacPressure_Pirani_ChB;
ELSIF bVac03_Healthy THEN
    (* Simplex Mode: Solitary Channel 3 *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := r_VacPressure_Pirani_ChC;
ELSE
    (* Total Suite Failure: Lockout and Hold Last Valid *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := TRUE;
END_IF;

r_VotedChamberPressure_mbar := rVotedVacPressure_mbar;

(* ==================================================================================================================== *)
(* 1.2 TRIAD 2: 2oo3 TMR ARBITRATION - CORIOLIS MASS FLOW RATE TRANSMITTERS                                            *)
(* ==================================================================================================================== *)
(* Range Verification: Coriolis Operational Span [-1.0 g/s to 150.0 g/s] *)
IF r_CoriolisMassFlow_ChA < -1.0 OR r_CoriolisMassFlow_ChA > 150.0 THEN
    bCor01_Healthy := FALSE;
END_IF;

IF r_CoriolisMassFlow_ChB < -1.0 OR r_CoriolisMassFlow_ChB > 150.0 THEN
    bCor02_Healthy := FALSE;
END_IF;

IF r_CoriolisMassFlow_ChC < -1.0 OR r_CoriolisMassFlow_ChC > 150.0 THEN
    bCor03_Healthy := FALSE;
END_IF;

(* Pairwise Flow Discrepancy Calculations *)
rDiff_Coriolis_12 := ABS(r_CoriolisMassFlow_ChA - r_CoriolisMassFlow_ChB);
rDiff_Coriolis_23 := ABS(r_CoriolisMassFlow_ChB - r_CoriolisMassFlow_ChC);
rDiff_Coriolis_31 := ABS(r_CoriolisMassFlow_ChC - r_CoriolisMassFlow_ChA);

(* Persistence Integration: Pair 1-2 *)
IF rDiff_Coriolis_12 > rTMR_DiscrepancyLimit_Cor THEN
    rTimer_Cor_Discrep_12_ms := rTimer_Cor_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Cor_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Coriolis_31 < rTMR_DiscrepancyLimit_Cor THEN
            bCor02_Healthy := FALSE;
        ELSIF rDiff_Coriolis_23 < rTMR_DiscrepancyLimit_Cor THEN
            bCor01_Healthy := FALSE;
        ELSE
            bCor01_Healthy := FALSE;
            bCor02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Cor_Discrep_12_ms > 0.0 THEN
        rTimer_Cor_Discrep_12_ms := rTimer_Cor_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Cor_Discrep_12_ms < 0.0 THEN
            rTimer_Cor_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 2-3 *)
IF rDiff_Coriolis_23 > rTMR_DiscrepancyLimit_Cor THEN
    rTimer_Cor_Discrep_23_ms := rTimer_Cor_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Cor_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Coriolis_12 < rTMR_DiscrepancyLimit_Cor THEN
            bCor03_Healthy := FALSE;
        ELSIF rDiff_Coriolis_31 < rTMR_DiscrepancyLimit_Cor THEN
            bCor02_Healthy := FALSE;
        ELSE
            bCor02_Healthy := FALSE;
            bCor03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Cor_Discrep_23_ms > 0.0 THEN
        rTimer_Cor_Discrep_23_ms := rTimer_Cor_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Cor_Discrep_23_ms < 0.0 THEN
            rTimer_Cor_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 3-1 *)
IF rDiff_Coriolis_31 > rTMR_DiscrepancyLimit_Cor THEN
    rTimer_Cor_Discrep_31_ms := rTimer_Cor_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Cor_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Coriolis_23 < rTMR_DiscrepancyLimit_Cor THEN
            bCor01_Healthy := FALSE;
        ELSIF rDiff_Coriolis_12 < rTMR_DiscrepancyLimit_Cor THEN
            bCor03_Healthy := FALSE;
        ELSE
            bCor03_Healthy := FALSE;
            bCor01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Cor_Discrep_31_ms > 0.0 THEN
        rTimer_Cor_Discrep_31_ms := rTimer_Cor_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Cor_Discrep_31_ms < 0.0 THEN
            rTimer_Cor_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Coriolis Suite Arbitration *)
IF bCor01_Healthy AND bCor02_Healthy AND bCor03_Healthy THEN
    bCor_DegradedDuplex := FALSE;
    bCor_CriticalTrip := FALSE;
    IF (r_CoriolisMassFlow_ChA >= r_CoriolisMassFlow_ChB AND r_CoriolisMassFlow_ChA <= r_CoriolisMassFlow_ChC) OR
       (r_CoriolisMassFlow_ChA <= r_CoriolisMassFlow_ChB AND r_CoriolisMassFlow_ChA >= r_CoriolisMassFlow_ChC) THEN
        rVotedFlowRate_gs := r_CoriolisMassFlow_ChA;
    ELSIF (r_CoriolisMassFlow_ChB >= r_CoriolisMassFlow_ChA AND r_CoriolisMassFlow_ChB <= r_CoriolisMassFlow_ChC) OR
          (r_CoriolisMassFlow_ChB <= r_CoriolisMassFlow_ChA AND r_CoriolisMassFlow_ChB >= r_CoriolisMassFlow_ChC) THEN
        rVotedFlowRate_gs := r_CoriolisMassFlow_ChB;
    ELSE
        rVotedFlowRate_gs := r_CoriolisMassFlow_ChC;
    END_IF;
ELSIF bCor01_Healthy AND bCor02_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := 0.50 * (r_CoriolisMassFlow_ChA + r_CoriolisMassFlow_ChB);
ELSIF bCor02_Healthy AND bCor03_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := 0.50 * (r_CoriolisMassFlow_ChB + r_CoriolisMassFlow_ChC);
ELSIF bCor03_Healthy AND bCor01_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := 0.50 * (r_CoriolisMassFlow_ChC + r_CoriolisMassFlow_ChA);
ELSIF bCor01_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := r_CoriolisMassFlow_ChA;
ELSIF bCor02_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := r_CoriolisMassFlow_ChB;
ELSIF bCor03_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := r_CoriolisMassFlow_ChC;
ELSE
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := TRUE;
END_IF;

r_VotedCoriolisFlowRate_gs := rVotedFlowRate_gs;

(* ==================================================================================================================== *)
(* 1.3 TRIAD 3: 2oo3 TMR ARBITRATION - IN-SITU ULTRASONIC WETTING TRANSDUCERS                                           *)
(* ==================================================================================================================== *)
(* Range Verification: Transducer Receiver Signal Span [0.001 V to 5.000 V] *)
IF r_UltraAcousticVoltage_ChA < 0.001 OR r_UltraAcousticVoltage_ChA > 5.000 THEN
    bUS01_Healthy := FALSE;
END_IF;

IF r_UltraAcousticVoltage_ChB < 0.001 OR r_UltraAcousticVoltage_ChB > 5.000 THEN
    bUS02_Healthy := FALSE;
END_IF;

IF r_UltraAcousticVoltage_ChC < 0.001 OR r_UltraAcousticVoltage_ChC > 5.000 THEN
    bUS03_Healthy := FALSE;
END_IF;

(* Ultrasonic Pairwise Voltage Discrepancy Calculations *)
rDiff_Ultra_12 := ABS(r_UltraAcousticVoltage_ChA - r_UltraAcousticVoltage_ChB);
rDiff_Ultra_23 := ABS(r_UltraAcousticVoltage_ChB - r_UltraAcousticVoltage_ChC);
rDiff_Ultra_31 := ABS(r_UltraAcousticVoltage_ChC - r_UltraAcousticVoltage_ChA);

(* Persistence Integration: Pair 1-2 *)
IF rDiff_Ultra_12 > rTMR_DiscrepancyLimit_US THEN
    rTimer_US_Discrep_12_ms := rTimer_US_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_US_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Ultra_31 < rTMR_DiscrepancyLimit_US THEN
            bUS02_Healthy := FALSE;
        ELSIF rDiff_Ultra_23 < rTMR_DiscrepancyLimit_US THEN
            bUS01_Healthy := FALSE;
        ELSE
            bUS01_Healthy := FALSE;
            bUS02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_US_Discrep_12_ms > 0.0 THEN
        rTimer_US_Discrep_12_ms := rTimer_US_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_US_Discrep_12_ms < 0.0 THEN
            rTimer_US_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 2-3 *)
IF rDiff_Ultra_23 > rTMR_DiscrepancyLimit_US THEN
    rTimer_US_Discrep_23_ms := rTimer_US_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_US_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Ultra_12 < rTMR_DiscrepancyLimit_US THEN
            bUS03_Healthy := FALSE;
        ELSIF rDiff_Ultra_31 < rTMR_DiscrepancyLimit_US THEN
            bUS02_Healthy := FALSE;
        ELSE
            bUS02_Healthy := FALSE;
            bUS03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_US_Discrep_23_ms > 0.0 THEN
        rTimer_US_Discrep_23_ms := rTimer_US_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_US_Discrep_23_ms < 0.0 THEN
            rTimer_US_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 3-1 *)
IF rDiff_Ultra_31 > rTMR_DiscrepancyLimit_US THEN
    rTimer_US_Discrep_31_ms := rTimer_US_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_US_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Ultra_23 < rTMR_DiscrepancyLimit_US THEN
            bUS01_Healthy := FALSE;
        ELSIF rDiff_Ultra_12 < rTMR_DiscrepancyLimit_US THEN
            bUS03_Healthy := FALSE;
        ELSE
            bUS03_Healthy := FALSE;
            bUS01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_US_Discrep_31_ms > 0.0 THEN
        rTimer_US_Discrep_31_ms := rTimer_US_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_US_Discrep_31_ms < 0.0 THEN
            rTimer_US_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Ultrasonic Suite Arbitration *)
IF bUS01_Healthy AND bUS02_Healthy AND bUS03_Healthy THEN
    bUS_DegradedDuplex := FALSE;
    bUS_CriticalTrip := FALSE;
    IF (r_UltraAcousticVoltage_ChA >= r_UltraAcousticVoltage_ChB AND r_UltraAcousticVoltage_ChA <= r_UltraAcousticVoltage_ChC) OR
       (r_UltraAcousticVoltage_ChA <= r_UltraAcousticVoltage_ChB AND r_UltraAcousticVoltage_ChA >= r_UltraAcousticVoltage_ChC) THEN
        rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChA;
    ELSIF (r_UltraAcousticVoltage_ChB >= r_UltraAcousticVoltage_ChA AND r_UltraAcousticVoltage_ChB <= r_UltraAcousticVoltage_ChC) OR
          (r_UltraAcousticVoltage_ChB <= r_UltraAcousticVoltage_ChA AND r_UltraAcousticVoltage_ChB >= r_UltraAcousticVoltage_ChC) THEN
        rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChB;
    ELSE
        rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChC;
    END_IF;
ELSIF bUS01_Healthy AND bUS02_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := 0.50 * (r_UltraAcousticVoltage_ChA + r_UltraAcousticVoltage_ChB);
ELSIF bUS02_Healthy AND bUS03_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := 0.50 * (r_UltraAcousticVoltage_ChB + r_UltraAcousticVoltage_ChC);
ELSIF bUS03_Healthy AND bUS01_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := 0.50 * (r_UltraAcousticVoltage_ChC + r_UltraAcousticVoltage_ChA);
ELSIF bUS01_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChA;
ELSIF bUS02_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChB;
ELSIF bUS03_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChC;
ELSE
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := TRUE;
END_IF;

(* Convert Voted Acoustic Voltage to Physical Wetting Saturation Percentage [%] *)
IF rAcousticSaturatedPeak_V > rAcousticDryBaseline_V THEN
    rCalculatedWettingPct := ((rVotedAcousticVolts_V - rAcousticDryBaseline_V) / (rAcousticSaturatedPeak_V - rAcousticDryBaseline_V)) * 100.0;
    IF rCalculatedWettingPct < 0.0 THEN
        rCalculatedWettingPct := 0.0;
    ELSIF rCalculatedWettingPct > 100.0 THEN
        rCalculatedWettingPct := 100.0;
    END_IF;
ELSE
    rCalculatedWettingPct := 0.0;
END_IF;

r_VotedAcousticWetting_Pct := rCalculatedWettingPct;

(* ==================================================================================================================== *)
(* 1.4 TRIAD 4: 2oo3 TMR ARBITRATION - ANALYTICAL TARE / GROSS ELECTRONIC SCALES                                       *)
(* ==================================================================================================================== *)
(* Range Verification: Scale Measurement Span [500.0 g to 5000.0 g] *)
IF r_ScaleWeight_ChA < 500.0 OR r_ScaleWeight_ChA > 5000.0 THEN
    bScale01_Healthy := FALSE;
END_IF;

IF r_ScaleWeight_ChB < 500.0 OR r_ScaleWeight_ChB > 5000.0 THEN
    bScale02_Healthy := FALSE;
END_IF;

IF r_ScaleWeight_ChC < 500.0 OR r_ScaleWeight_ChC > 5000.0 THEN
    bScale03_Healthy := FALSE;
END_IF;

(* Scale Pairwise Weight Discrepancy Calculations *)
rDiff_Scale_12 := ABS(r_ScaleWeight_ChA - r_ScaleWeight_ChB);
rDiff_Scale_23 := ABS(r_ScaleWeight_ChB - r_ScaleWeight_ChC);
rDiff_Scale_31 := ABS(r_ScaleWeight_ChC - r_ScaleWeight_ChA);

(* Persistence Integration: Pair 1-2 *)
IF rDiff_Scale_12 > rTMR_DiscrepancyLimit_Scale THEN
    rTimer_Scale_Discrep_12_ms := rTimer_Scale_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Scale_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Scale_31 < rTMR_DiscrepancyLimit_Scale THEN
            bScale02_Healthy := FALSE;
        ELSIF rDiff_Scale_23 < rTMR_DiscrepancyLimit_Scale THEN
            bScale01_Healthy := FALSE;
        ELSE
            bScale01_Healthy := FALSE;
            bScale02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Scale_Discrep_12_ms > 0.0 THEN
        rTimer_Scale_Discrep_12_ms := rTimer_Scale_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Scale_Discrep_12_ms < 0.0 THEN
            rTimer_Scale_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 2-3 *)
IF rDiff_Scale_23 > rTMR_DiscrepancyLimit_Scale THEN
    rTimer_Scale_Discrep_23_ms := rTimer_Scale_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Scale_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Scale_12 < rTMR_DiscrepancyLimit_Scale THEN
            bScale03_Healthy := FALSE;
        ELSIF rDiff_Scale_31 < rTMR_DiscrepancyLimit_Scale THEN
            bScale02_Healthy := FALSE;
        ELSE
            bScale02_Healthy := FALSE;
            bScale03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Scale_Discrep_23_ms > 0.0 THEN
        rTimer_Scale_Discrep_23_ms := rTimer_Scale_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Scale_Discrep_23_ms < 0.0 THEN
            rTimer_Scale_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 3-1 *)
IF rDiff_Scale_31 > rTMR_DiscrepancyLimit_Scale THEN
    rTimer_Scale_Discrep_31_ms := rTimer_Scale_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Scale_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Scale_23 < rTMR_DiscrepancyLimit_Scale THEN
            bScale01_Healthy := FALSE;
        ELSIF rDiff_Scale_12 < rTMR_DiscrepancyLimit_Scale THEN
            bScale03_Healthy := FALSE;
        ELSE
            bScale03_Healthy := FALSE;
            bScale01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Scale_Discrep_31_ms > 0.0 THEN
        rTimer_Scale_Discrep_31_ms := rTimer_Scale_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Scale_Discrep_31_ms < 0.0 THEN
            rTimer_Scale_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Electronic Scale Suite Arbitration *)
IF bScale01_Healthy AND bScale02_Healthy AND bScale03_Healthy THEN
    bScale_DegradedDuplex := FALSE;
    bScale_CriticalTrip := FALSE;
    IF (r_ScaleWeight_ChA >= r_ScaleWeight_ChB AND r_ScaleWeight_ChA <= r_ScaleWeight_ChC) OR
       (r_ScaleWeight_ChA <= r_ScaleWeight_ChB AND r_ScaleWeight_ChA >= r_ScaleWeight_ChC) THEN
        rVotedScaleWeight_g := r_ScaleWeight_ChA;
    ELSIF (r_ScaleWeight_ChB >= r_ScaleWeight_ChA AND r_ScaleWeight_ChB <= r_ScaleWeight_ChC) OR
          (r_ScaleWeight_ChB <= r_ScaleWeight_ChA AND r_ScaleWeight_ChB >= r_ScaleWeight_ChC) THEN
        rVotedScaleWeight_g := r_ScaleWeight_ChB;
    ELSE
        rVotedScaleWeight_g := r_ScaleWeight_ChC;
    END_IF;
ELSIF bScale01_Healthy AND bScale02_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := 0.50 * (r_ScaleWeight_ChA + r_ScaleWeight_ChB);
ELSIF bScale02_Healthy AND bScale03_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := 0.50 * (r_ScaleWeight_ChB + r_ScaleWeight_ChC);
ELSIF bScale03_Healthy AND bScale01_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := 0.50 * (r_ScaleWeight_ChC + r_ScaleWeight_ChA);
ELSIF bScale01_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := r_ScaleWeight_ChA;
ELSIF bScale02_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := r_ScaleWeight_ChB;
ELSIF bScale03_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := r_ScaleWeight_ChC;
ELSE
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := TRUE;
END_IF;

(* Compute Net Injected Electrolyte Mass from Scale Telemetry *)
IF rVotedScaleWeight_g > rCellDryTareWeight_g THEN
    r_VotedCellNetWeight_g := rVotedScaleWeight_g - rCellDryTareWeight_g;
ELSE
    r_VotedCellNetWeight_g := 0.0;
END_IF;
"""
    return code

if __name__ == '__main__':
    p2 = get_part2()
    print(f"Part 2 character length: {len(p2)}")
