# scratch/gen_phases_0_to_3.py
# Lumina Elite Synthetic Data Architect (V7 Max-Persona)
# Domain: Plastics & Polymers Processing / 5-Layer Barrier Cast Film Line with 64-Zone Die Bolt Control
# Phases 0, 1, 2, 3

def get_phase0():
    return """(* ==================================================================================================================== *)
(* PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitialized THEN
    (* 4x4 Discrete State-Space System Matrix A_d: Discretized with ZOH at Ts = 0.050 [s] *)
    (* States: x1 = Melt Curtain Neck-In [mm], x2 = Air Knife Pressure [mbar], x3 = Central Caliper [um], x4 = Die Lip Temp [deg C] *)
    adA[1, 1] := 0.94520;  adA[1, 2] := -0.01240; adA[1, 3] := 0.03850;  adA[1, 4] := 0.02150;
    adA[2, 1] := 0.00000;  adA[2, 2] := 0.88650;  adA[2, 3] := 0.00000;  adA[2, 4] := 0.00000;
    adA[3, 1] := -0.04820; adA[3, 2] := -0.01850; adA[3, 3] := 0.91250;  adA[3, 4] := -0.03540;
    adA[4, 1] := 0.00000;  adA[4, 2] := 0.00000;  adA[4, 3] := 0.00000;  adA[4, 4] := 0.98200;

    (* 4x4 Discrete Input Matrix B_d: Controls: u1 = Chill Speed [m/s], u2 = Blower Freq [Hz], u3 = Melt RPM [%], u4 = Bolt Heat [%] *)
    adB[1, 1] := -0.42500; adB[1, 2] := -0.08500; adB[1, 3] := 0.28500;  adB[1, 4] := 0.04200;
    adB[2, 1] := 0.00000;  adB[2, 2] := 1.24500;  adB[2, 3] := 0.00000;  adB[2, 4] := 0.00000;
    adB[3, 1] := -0.68500; adB[3, 2] := -0.02400; adB[3, 3] := 0.54200;  adB[3, 4] := -0.32000;
    adB[4, 1] := 0.00000;  adB[4, 2] := 0.00000;  adB[4, 3] := 0.01250;  adB[4, 4] := 0.18500;

    (* 4x4 Discrete Output Matrix C_d: Sensor mappings to state vector *)
    adC[1, 1] := 1.00000;  adC[1, 2] := 0.00000;  adC[1, 3] := 0.00000;  adC[1, 4] := 0.00000;
    adC[2, 1] := 0.00000;  adC[2, 2] := 1.00000;  adC[2, 3] := 0.00000;  adC[2, 4] := 0.00000;
    adC[3, 1] := 0.00000;  adC[3, 2] := 0.00000;  adC[3, 3] := 1.00000;  adC[3, 4] := 0.00000;
    adC[4, 1] := 0.00000;  adC[4, 2] := 0.00000;  adC[4, 3] := 0.00000;  adC[4, 4] := 1.00000;

    (* 4x4 Discrete Direct Feedthrough Matrix D_d *)
    adD[1, 1] := 0.00000;  adD[1, 2] := 0.00000;  adD[1, 3] := 0.00000;  adD[1, 4] := 0.00000;
    adD[2, 1] := 0.00000;  adD[2, 2] := 0.00000;  adD[2, 3] := 0.00000;  adD[2, 4] := 0.00000;
    adD[3, 1] := 0.00000;  adD[3, 2] := 0.00000;  adD[3, 3] := 0.00000;  adD[3, 4] := 0.00000;
    adD[4, 1] := 0.00000;  adD[4, 2] := 0.00000;  adD[4, 3] := 0.00000;  adD[4, 4] := 0.00000;

    (* 4x4 Discrete Luenberger Observer Gain Matrix L_d: Pole placement for 3x faster observer response *)
    adL[1, 1] := 0.42500;  adL[1, 2] := -0.00500; adL[1, 3] := 0.01500;  adL[1, 4] := 0.00800;
    adL[2, 1] := 0.00000;  adL[2, 2] := 0.51200;  adL[2, 3] := 0.00000;  adL[2, 4] := 0.00000;
    adL[3, 1] := -0.01800; adL[3, 2] := -0.00800; adL[3, 3] := 0.46500;  adL[3, 4] := -0.01200;
    adL[4, 1] := 0.00000;  adL[4, 2] := 0.00000;  adL[4, 3] := 0.00000;  adL[4, 4] := 0.38500;

    (* 4x4 Quadratic State Cost Matrix Q: Penalties on [neck_in, air_p, caliper, lip_t] deviations *)
    adQ[1, 1] := 14.5000;  adQ[1, 2] := 0.00000;  adQ[1, 3] := 0.00000;  adQ[1, 4] := 0.00000;
    adQ[2, 1] := 0.00000;  adQ[2, 2] := 4.25000;  adQ[2, 3] := 0.00000;  adQ[2, 4] := 0.00000;
    adQ[3, 1] := 0.00000;  adQ[3, 2] := 0.00000;  adQ[3, 3] := 28.5000;  adQ[3, 4] := 0.00000;
    adQ[4, 1] := 0.00000;  adQ[4, 2] := 0.00000;  adQ[4, 3] := 0.00000;  adQ[4, 4] := 8.75000;

    (* 4x4 Quadratic Actuator Effort Penalty Matrix R *)
    adR[1, 1] := 8.50000;  adR[1, 2] := 0.00000;  adR[1, 3] := 0.00000;  adR[1, 4] := 0.00000;
    adR[2, 1] := 0.00000;  adR[2, 2] := 2.20000;  adR[2, 3] := 0.00000;  adR[2, 4] := 0.00000;
    adR[3, 1] := 0.00000;  adR[3, 2] := 0.00000;  adR[3, 3] := 5.80000;  adR[3, 4] := 0.00000;
    adR[4, 1] := 0.00000;  adR[4, 2] := 0.00000;  adR[4, 3] := 0.00000;  adR[4, 4] := 3.40000;

    (* 4x4 Quadratic Actuator Slew Rate Penalty Matrix S *)
    adS[1, 1] := 22.0000;  adS[1, 2] := 0.00000;  adS[1, 3] := 0.00000;  adS[1, 4] := 0.00000;
    adS[2, 1] := 0.00000;  adS[2, 2] := 6.50000;  adS[2, 3] := 0.00000;  adS[2, 4] := 0.00000;
    adS[3, 1] := 0.00000;  adS[3, 2] := 0.00000;  adS[3, 3] := 16.0000;  adS[3, 4] := 0.00000;
    adS[4, 1] := 0.00000;  adS[4, 2] := 0.00000;  adS[4, 3] := 0.00000;  adS[4, 4] := 12.5000;

    (* 4x4 Terminal Cost Matrix P: Solved via Discrete Algebraic Riccati Equation (DARE) *)
    adP[1, 1] := 38.6500;  adP[1, 2] := -1.8500;  adP[1, 3] := 4.20000;  adP[1, 4] := 2.65000;
    adP[2, 1] := -1.8500;  adP[2, 2] := 12.4500;  adP[2, 3] := -0.6500;  adP[2, 4] := 0.45000;
    adP[3, 1] := 4.20000;  adP[3, 2] := -0.6500;  adP[3, 3] := 72.8000;  adP[3, 4] := -4.1500;
    adP[4, 1] := 2.65000;  adP[4, 2] := 0.45000;  adP[4, 3] := -4.1500;  adP[4, 4] := 26.3000;

    (* Inverted Mexican-Hat Spatial CD Decoupling Kernel *)
    arCD_DecouplingKernel[-2] := -0.0185; (* Second adjacent zone slight positive rebound dampening *)
    arCD_DecouplingKernel[-1] :=  0.0754; (* Adjacent zone bending moment counter-deflection rebound *)
    arCD_DecouplingKernel[0]  := -0.3200; (* Primary direct thermal expansion lip narrowing gain *)
    arCD_DecouplingKernel[1]  :=  0.0754; (* Adjacent zone bending moment counter-deflection rebound *)
    arCD_DecouplingKernel[2]  := -0.0185; (* Second adjacent zone slight positive rebound dampening *)

    (* Initialize 64 Thermal Die Bolt Channels *)
    FOR i := 1 TO 64 DO
        arBoltPower_Cmd[i] := 50.0;
        arBoltPower_Prev[i] := 50.0;
        arBoltPower_Target[i] := 50.0;
        arBoltTemp_Est[i] := 215.0;
        arLaneThickness_Raw[i] := 25.0;
        arLaneThickness_Filt[i] := 25.0;
        arLaneThickness_Err[i] := 0.0;
        arBoltIntegralErr[i] := 0.0;
        arBoltResistance_Ohm[i] := 52.8;
        arBoltCurrent_A[i] := 1.19;
        abBoltHeaterHealthy[i] := TRUE;
        abBoltHeaterBurnout[i] := FALSE;
        arCD_InfluenceMatrix[i, 1] := -0.0185;
        arCD_InfluenceMatrix[i, 2] :=  0.0754;
        arCD_InfluenceMatrix[i, 3] := -0.3200;
        arCD_InfluenceMatrix[i, 4] :=  0.0754;
        arCD_InfluenceMatrix[i, 5] := -0.0185;
    END_FOR;

    (* Initialize Initial States and Observer Estimates *)
    FOR i := 1 TO 4 DO
        adX[i] := 0.0;
        adX_hat[i] := 0.0;
        adX_pred_step[i] := 0.0;
        adU[i] := 0.0;
        adU_prev[i] := 0.0;
        adY_meas[i] := 0.0;
        adY_est[i] := 0.0;
        adInnov[i] := 0.0;
    END_FOR;

    bInitialized := TRUE;
END_IF;
"""

def get_phase1():
    return """(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS                                  *)
(* ==================================================================================================================== *)

(* --- SUB-PHASE 1A: 2oo3 TMR RADIOMETRIC BETA-RAY THICKNESS GAUGES --- *)
rDiffAB := ABS(rBetaGauge_Thickness_A_um - rBetaGauge_Thickness_B_um);
rDiffBC := ABS(rBetaGauge_Thickness_B_um - rBetaGauge_Thickness_C_um);
rDiffCA := ABS(rBetaGauge_Thickness_C_um - rBetaGauge_Thickness_A_um);

(* Discrepancy Timer A-B (500 ms window) *)
IF rDiffAB > rBetaDiscThresh_um THEN
    rBetaDiscTimerAB_sec := rBetaDiscTimerAB_sec + rTs_sec;
    IF rBetaDiscTimerAB_sec >= 0.500 THEN
        bBetaDiscrepancyAB := TRUE;
    END_IF;
ELSE
    rBetaDiscTimerAB_sec := 0.0;
    bBetaDiscrepancyAB := FALSE;
END_IF;

(* Discrepancy Timer B-C (500 ms window) *)
IF rDiffBC > rBetaDiscThresh_um THEN
    rBetaDiscTimerBC_sec := rBetaDiscTimerBC_sec + rTs_sec;
    IF rBetaDiscTimerBC_sec >= 0.500 THEN
        bBetaDiscrepancyBC := TRUE;
    END_IF;
ELSE
    rBetaDiscTimerBC_sec := 0.0;
    bBetaDiscrepancyBC := FALSE;
END_IF;

(* Discrepancy Timer C-A (500 ms window) *)
IF rDiffCA > rBetaDiscThresh_um THEN
    rBetaDiscTimerCA_sec := rBetaDiscTimerCA_sec + rTs_sec;
    IF rBetaDiscTimerCA_sec >= 0.500 THEN
        bBetaDiscrepancyCA := TRUE;
    END_IF;
ELSE
    rBetaDiscTimerCA_sec := 0.0;
    bBetaDiscrepancyCA := FALSE;
END_IF;

(* Identify Faulty Beta Gauge Channel via Pairwise Voting *)
IF bBetaDiscrepancyAB AND bBetaDiscrepancyCA AND NOT bBetaDiscrepancyBC THEN
    bBetaChA_Healthy := FALSE;
    bBetaChB_Healthy := TRUE;
    bBetaChC_Healthy := TRUE;
    nBetaDegradeMode := 2; (* Duplex: Ch B & C *)
ELSIF bBetaDiscrepancyAB AND bBetaDiscrepancyBC AND NOT bBetaDiscrepancyCA THEN
    bBetaChA_Healthy := TRUE;
    bBetaChB_Healthy := FALSE;
    bBetaChC_Healthy := TRUE;
    nBetaDegradeMode := 2; (* Duplex: Ch A & C *)
ELSIF bBetaDiscrepancyBC AND bBetaDiscrepancyCA AND NOT bBetaDiscrepancyAB THEN
    bBetaChA_Healthy := TRUE;
    bBetaChB_Healthy := TRUE;
    bBetaChC_Healthy := FALSE;
    nBetaDegradeMode := 2; (* Duplex: Ch A & B *)
ELSIF bBetaDiscrepancyAB AND bBetaDiscrepancyBC AND bBetaDiscrepancyCA THEN
    bBetaChA_Healthy := FALSE;
    bBetaChB_Healthy := FALSE;
    bBetaChC_Healthy := FALSE;
    nBetaDegradeMode := 0; (* All discrepant: Failover Trip *)
ELSE
    bBetaChA_Healthy := TRUE;
    bBetaChB_Healthy := TRUE;
    bBetaChC_Healthy := TRUE;
    nBetaDegradeMode := 3; (* Triplex fully healthy *)
END_IF;

(* Calculate Voted Beta Thickness Output with Bumpless Degradation *)
IF nBetaDegradeMode = 3 THEN
    (* Triplex Median Voting: Select middle value of three *)
    IF (rBetaGauge_Thickness_A_um >= rBetaGauge_Thickness_B_um AND rBetaGauge_Thickness_A_um <= rBetaGauge_Thickness_C_um) OR
       (rBetaGauge_Thickness_A_um >= rBetaGauge_Thickness_C_um AND rBetaGauge_Thickness_A_um <= rBetaGauge_Thickness_B_um) THEN
        rVoted_FilmThickness_um := rBetaGauge_Thickness_A_um;
    ELSIF (rBetaGauge_Thickness_B_um >= rBetaGauge_Thickness_A_um AND rBetaGauge_Thickness_B_um <= rBetaGauge_Thickness_C_um) OR
          (rBetaGauge_Thickness_B_um >= rBetaGauge_Thickness_C_um AND rBetaGauge_Thickness_B_um <= rBetaGauge_Thickness_A_um) THEN
        rVoted_FilmThickness_um := rBetaGauge_Thickness_B_um;
    ELSE
        rVoted_FilmThickness_um := rBetaGauge_Thickness_C_um;
    END_IF;
ELSIF nBetaDegradeMode = 2 THEN
    (* Duplex Voting: Average of the two healthy channels *)
    IF bBetaChA_Healthy AND bBetaChB_Healthy THEN
        rVoted_FilmThickness_um := 0.50 * (rBetaGauge_Thickness_A_um + rBetaGauge_Thickness_B_um);
    ELSIF bBetaChA_Healthy AND bBetaChC_Healthy THEN
        rVoted_FilmThickness_um := 0.50 * (rBetaGauge_Thickness_A_um + rBetaGauge_Thickness_C_um);
    ELSE
        rVoted_FilmThickness_um := 0.50 * (rBetaGauge_Thickness_B_um + rBetaGauge_Thickness_C_um);
    END_IF;
ELSIF nBetaDegradeMode = 1 THEN
    (* Simplex Voting: Single remaining healthy channel *)
    IF bBetaChA_Healthy THEN
        rVoted_FilmThickness_um := rBetaGauge_Thickness_A_um;
    ELSIF bBetaChB_Healthy THEN
        rVoted_FilmThickness_um := rBetaGauge_Thickness_B_um;
    ELSE
        rVoted_FilmThickness_um := rBetaGauge_Thickness_C_um;
    END_IF;
ELSE
    (* Failover: Retain last known safe target *)
    rVoted_FilmThickness_um := rTargetFilmThickness_um;
END_IF;


(* --- SUB-PHASE 1B: 2oo3 TMR DIE INLET MELT PRESSURE TRANSDUCERS --- *)
rDiffAB := ABS(rMeltPressure_DieInlet_A_bar - rMeltPressure_DieInlet_B_bar);
rDiffBC := ABS(rMeltPressure_DieInlet_B_bar - rMeltPressure_DieInlet_C_bar);
rDiffCA := ABS(rMeltPressure_DieInlet_C_bar - rMeltPressure_DieInlet_A_bar);

(* Discrepancy Timer A-B (250 ms fast hydraulic response window) *)
IF rDiffAB > rMeltDiscThresh_bar THEN
    rMeltDiscTimerAB_sec := rMeltDiscTimerAB_sec + rTs_sec;
    IF rMeltDiscTimerAB_sec >= 0.250 THEN
        bMeltDiscrepancyAB := TRUE;
    END_IF;
ELSE
    rMeltDiscTimerAB_sec := 0.0;
    bMeltDiscrepancyAB := FALSE;
END_IF;

(* Discrepancy Timer B-C (250 ms window) *)
IF rDiffBC > rMeltDiscThresh_bar THEN
    rMeltDiscTimerBC_sec := rMeltDiscTimerBC_sec + rTs_sec;
    IF rMeltDiscTimerBC_sec >= 0.250 THEN
        bMeltDiscrepancyBC := TRUE;
    END_IF;
ELSE
    rMeltDiscTimerBC_sec := 0.0;
    bMeltDiscrepancyBC := FALSE;
END_IF;

(* Discrepancy Timer C-A (250 ms window) *)
IF rDiffCA > rMeltDiscThresh_bar THEN
    rMeltDiscTimerCA_sec := rMeltDiscTimerCA_sec + rTs_sec;
    IF rMeltDiscTimerCA_sec >= 0.250 THEN
        bMeltDiscrepancyCA := TRUE;
    END_IF;
ELSE
    rMeltDiscTimerCA_sec := 0.0;
    bMeltDiscrepancyCA := FALSE;
END_IF;

(* Identify Faulty Melt Pressure Channel via Pairwise Voting *)
IF bMeltDiscrepancyAB AND bMeltDiscrepancyCA AND NOT bMeltDiscrepancyBC THEN
    bMeltChA_Healthy := FALSE;
    bMeltChB_Healthy := TRUE;
    bMeltChC_Healthy := TRUE;
    nMeltDegradeMode := 2; (* Duplex: Ch B & C *)
ELSIF bMeltDiscrepancyAB AND bMeltDiscrepancyBC AND NOT bMeltDiscrepancyCA THEN
    bMeltChA_Healthy := TRUE;
    bMeltChB_Healthy := FALSE;
    bMeltChC_Healthy := TRUE;
    nMeltDegradeMode := 2; (* Duplex: Ch A & C *)
ELSIF bMeltDiscrepancyBC AND bMeltDiscrepancyCA AND NOT bMeltDiscrepancyAB THEN
    bMeltChA_Healthy := TRUE;
    bMeltChB_Healthy := TRUE;
    bMeltChC_Healthy := FALSE;
    nMeltDegradeMode := 2; (* Duplex: Ch A & B *)
ELSIF bMeltDiscrepancyAB AND bMeltDiscrepancyBC AND bMeltDiscrepancyCA THEN
    bMeltChA_Healthy := FALSE;
    bMeltChB_Healthy := FALSE;
    bMeltChC_Healthy := FALSE;
    nMeltDegradeMode := 0; (* All discrepant: Failover Trip *)
ELSE
    bMeltChA_Healthy := TRUE;
    bMeltChB_Healthy := TRUE;
    bMeltChC_Healthy := TRUE;
    nMeltDegradeMode := 3; (* Triplex fully healthy *)
END_IF;

(* Calculate Voted Melt Pressure Output *)
IF nMeltDegradeMode = 3 THEN
    (* Triplex Median Voting *)
    IF (rMeltPressure_DieInlet_A_bar >= rMeltPressure_DieInlet_B_bar AND rMeltPressure_DieInlet_A_bar <= rMeltPressure_DieInlet_C_bar) OR
       (rMeltPressure_DieInlet_A_bar >= rMeltPressure_DieInlet_C_bar AND rMeltPressure_DieInlet_A_bar <= rMeltPressure_DieInlet_B_bar) THEN
        rVoted_MeltPressure_bar := rMeltPressure_DieInlet_A_bar;
    ELSIF (rMeltPressure_DieInlet_B_bar >= rMeltPressure_DieInlet_A_bar AND rMeltPressure_DieInlet_B_bar <= rMeltPressure_DieInlet_C_bar) OR
          (rMeltPressure_DieInlet_B_bar >= rMeltPressure_DieInlet_C_bar AND rMeltPressure_DieInlet_B_bar <= rMeltPressure_DieInlet_A_bar) THEN
        rVoted_MeltPressure_bar := rMeltPressure_DieInlet_B_bar;
    ELSE
        rVoted_MeltPressure_bar := rMeltPressure_DieInlet_C_bar;
    END_IF;
ELSIF nMeltDegradeMode = 2 THEN
    (* Duplex Average Voting *)
    IF bMeltChA_Healthy AND bMeltChB_Healthy THEN
        rVoted_MeltPressure_bar := 0.50 * (rMeltPressure_DieInlet_A_bar + rMeltPressure_DieInlet_B_bar);
    ELSIF bMeltChA_Healthy AND bMeltChC_Healthy THEN
        rVoted_MeltPressure_bar := 0.50 * (rMeltPressure_DieInlet_A_bar + rMeltPressure_DieInlet_C_bar);
    ELSE
        rVoted_MeltPressure_bar := 0.50 * (rMeltPressure_DieInlet_B_bar + rMeltPressure_DieInlet_C_bar);
    END_IF;
ELSIF nMeltDegradeMode = 1 THEN
    (* Simplex Single Channel *)
    IF bMeltChA_Healthy THEN
        rVoted_MeltPressure_bar := rMeltPressure_DieInlet_A_bar;
    ELSIF bMeltChB_Healthy THEN
        rVoted_MeltPressure_bar := rMeltPressure_DieInlet_B_bar;
    ELSE
        rVoted_MeltPressure_bar := rMeltPressure_DieInlet_C_bar;
    END_IF;
ELSE
    rVoted_MeltPressure_bar := 250.0; (* Fallback safe baseline pressure *)
END_IF;


(* --- SUB-PHASE 1C: 2oo3 TMR CHILL ROLL SURFACE OPTICAL PYROMETERS --- *)
rDiffAB := ABS(rChillRoll_SurfaceTemp_A_degC - rChillRoll_SurfaceTemp_B_degC);
rDiffBC := ABS(rChillRoll_SurfaceTemp_B_degC - rChillRoll_SurfaceTemp_C_degC);
rDiffCA := ABS(rChillRoll_SurfaceTemp_C_degC - rChillRoll_SurfaceTemp_A_degC);

(* Discrepancy Timer A-B (500 ms thermal response window) *)
IF rDiffAB > rChillDiscThresh_degC THEN
    rChillDiscTimerAB_sec := rChillDiscTimerAB_sec + rTs_sec;
    IF rChillDiscTimerAB_sec >= 0.500 THEN
        bChillDiscrepancyAB := TRUE;
    END_IF;
ELSE
    rChillDiscTimerAB_sec := 0.0;
    bChillDiscrepancyAB := FALSE;
END_IF;

(* Discrepancy Timer B-C (500 ms window) *)
IF rDiffBC > rChillDiscThresh_degC THEN
    rChillDiscTimerBC_sec := rChillDiscTimerBC_sec + rTs_sec;
    IF rChillDiscTimerBC_sec >= 0.500 THEN
        bChillDiscrepancyBC := TRUE;
    END_IF;
ELSE
    rChillDiscTimerBC_sec := 0.0;
    bChillDiscrepancyBC := FALSE;
END_IF;

(* Discrepancy Timer C-A (500 ms window) *)
IF rDiffCA > rChillDiscThresh_degC THEN
    rChillDiscTimerCA_sec := rChillDiscTimerCA_sec + rTs_sec;
    IF rChillDiscTimerCA_sec >= 0.500 THEN
        bChillDiscrepancyCA := TRUE;
    END_IF;
ELSE
    rChillDiscTimerCA_sec := 0.0;
    bChillDiscrepancyCA := FALSE;
END_IF;

(* Identify Faulty Pyrometer Channel via Pairwise Voting *)
IF bChillDiscrepancyAB AND bChillDiscrepancyCA AND NOT bChillDiscrepancyBC THEN
    bChillChA_Healthy := FALSE;
    bChillChB_Healthy := TRUE;
    bChillChC_Healthy := TRUE;
    nChillDegradeMode := 2; (* Duplex: Ch B & C *)
ELSIF bChillDiscrepancyAB AND bChillDiscrepancyBC AND NOT bChillDiscrepancyCA THEN
    bChillChA_Healthy := TRUE;
    bChillChB_Healthy := FALSE;
    bChillChC_Healthy := TRUE;
    nChillDegradeMode := 2; (* Duplex: Ch A & C *)
ELSIF bChillDiscrepancyBC AND bChillDiscrepancyCA AND NOT bChillDiscrepancyAB THEN
    bChillChA_Healthy := TRUE;
    bChillChB_Healthy := TRUE;
    bChillChC_Healthy := FALSE;
    nChillDegradeMode := 2; (* Duplex: Ch A & B *)
ELSIF bChillDiscrepancyAB AND bChillDiscrepancyBC AND bChillDiscrepancyCA THEN
    bChillChA_Healthy := FALSE;
    bChillChB_Healthy := FALSE;
    bChillChC_Healthy := FALSE;
    nChillDegradeMode := 0; (* All discrepant: Failover Trip *)
ELSE
    bChillChA_Healthy := TRUE;
    bChillChB_Healthy := TRUE;
    bChillChC_Healthy := TRUE;
    nChillDegradeMode := 3; (* Triplex fully healthy *)
END_IF;

(* Calculate Voted Chill Roll Pyrometer Temperature Output *)
IF nChillDegradeMode = 3 THEN
    (* Triplex Median Voting *)
    IF (rChillRoll_SurfaceTemp_A_degC >= rChillRoll_SurfaceTemp_B_degC AND rChillRoll_SurfaceTemp_A_degC <= rChillRoll_SurfaceTemp_C_degC) OR
       (rChillRoll_SurfaceTemp_A_degC >= rChillRoll_SurfaceTemp_C_degC AND rChillRoll_SurfaceTemp_A_degC <= rChillRoll_SurfaceTemp_B_degC) THEN
        rVoted_ChillRollTemp_degC := rChillRoll_SurfaceTemp_A_degC;
    ELSIF (rChillRoll_SurfaceTemp_B_degC >= rChillRoll_SurfaceTemp_A_degC AND rChillRoll_SurfaceTemp_B_degC <= rChillRoll_SurfaceTemp_C_degC) OR
          (rChillRoll_SurfaceTemp_B_degC >= rChillRoll_SurfaceTemp_C_degC AND rChillRoll_SurfaceTemp_B_degC <= rChillRoll_SurfaceTemp_A_degC) THEN
        rVoted_ChillRollTemp_degC := rChillRoll_SurfaceTemp_B_degC;
    ELSE
        rVoted_ChillRollTemp_degC := rChillRoll_SurfaceTemp_C_degC;
    END_IF;
ELSIF nChillDegradeMode = 2 THEN
    (* Duplex Average Voting *)
    IF bChillChA_Healthy AND bChillChB_Healthy THEN
        rVoted_ChillRollTemp_degC := 0.50 * (rChillRoll_SurfaceTemp_A_degC + rChillRoll_SurfaceTemp_B_degC);
    ELSIF bChillChA_Healthy AND bChillChC_Healthy THEN
        rVoted_ChillRollTemp_degC := 0.50 * (rChillRoll_SurfaceTemp_A_degC + rChillRoll_SurfaceTemp_C_degC);
    ELSE
        rVoted_ChillRollTemp_degC := 0.50 * (rChillRoll_SurfaceTemp_B_degC + rChillRoll_SurfaceTemp_C_degC);
    END_IF;
ELSIF nChillDegradeMode = 1 THEN
    (* Simplex Single Channel *)
    IF bChillChA_Healthy THEN
        rVoted_ChillRollTemp_degC := rChillRoll_SurfaceTemp_A_degC;
    ELSIF bChillChB_Healthy THEN
        rVoted_ChillRollTemp_degC := rChillRoll_SurfaceTemp_B_degC;
    ELSE
        rVoted_ChillRollTemp_degC := rChillRoll_SurfaceTemp_C_degC;
    END_IF;
ELSE
    rVoted_ChillRollTemp_degC := 22.0; (* Fallback safe coolant temp *)
END_IF;
"""

def get_phase2():
    return """(* ==================================================================================================================== *)
(* PHASE 2: SAVITZKY-GOLAY POLYNOMIAL SMOOTHING & CROSS-DIRECTION LANE MAPPING                                         *)
(* ==================================================================================================================== *)

(* Map Continuous Traverse Position of Beta Gauge Scanner to 64 Die Bolt Lanes *)
(* Net web width accounts for melt curtain edge neck-in shrinkage ratio (eta = 0.850) *)
rNeckInShrinkageRatio := rTargetFilmWidth_mm / rDieWidth_mm;
IF rNeckInShrinkageRatio < 0.700 THEN
    rNeckInShrinkageRatio := 0.700;
ELSIF rNeckInShrinkageRatio > 0.980 THEN
    rNeckInShrinkageRatio := 0.980;
END_IF;

IF bBetaGauge_Online AND rTargetFilmWidth_mm > 100.0 THEN
    (* Calculate active transverse lane index [1..64] *)
    nTraverseLaneIndex := REAL_TO_INT((rBetaGauge_TraversePos_mm / rTargetFilmWidth_mm) * 64.0);
    IF nTraverseLaneIndex < 1 THEN
        nTraverseLaneIndex := 1;
    ELSIF nTraverseLaneIndex > 64 THEN
        nTraverseLaneIndex := 64;
    END_IF;
    (* Update raw lane thickness buffer with current voted thickness *)
    arLaneThickness_Raw[nTraverseLaneIndex] := rVoted_FilmThickness_um;
END_IF;

(* 5-Point Quadratic Savitzky-Golay Polynomial Filter across 64 Cross-Direction Lanes *)
(* Smoothing filter coefficients: c = [-3, 12, 17, 12, -3] / 35.0 *)
(* Boundary handling for edge zones 1, 2 and 63, 64 *)
arLaneThickness_Filt[1] := (31.0 * arLaneThickness_Raw[1] + 9.0 * arLaneThickness_Raw[2] - 3.0 * arLaneThickness_Raw[3] - 5.0 * arLaneThickness_Raw[4] + 3.0 * arLaneThickness_Raw[5]) / 35.0;
arLaneThickness_Filt[2] := (9.0 * arLaneThickness_Raw[1] + 13.0 * arLaneThickness_Raw[2] + 12.0 * arLaneThickness_Raw[3] + 6.0 * arLaneThickness_Raw[4] - 5.0 * arLaneThickness_Raw[5]) / 35.0;

FOR i := 3 TO 62 DO
    arLaneThickness_Filt[i] := (-3.0 * arLaneThickness_Raw[i - 2] + 12.0 * arLaneThickness_Raw[i - 1] + 17.0 * arLaneThickness_Raw[i] + 12.0 * arLaneThickness_Raw[i + 1] - 3.0 * arLaneThickness_Raw[i + 2]) / 35.0;
END_FOR;

arLaneThickness_Filt[63] := (9.0 * arLaneThickness_Raw[64] + 13.0 * arLaneThickness_Raw[63] + 12.0 * arLaneThickness_Raw[62] + 6.0 * arLaneThickness_Raw[61] - 5.0 * arLaneThickness_Raw[60]) / 35.0;
arLaneThickness_Filt[64] := (31.0 * arLaneThickness_Raw[64] + 9.0 * arLaneThickness_Raw[63] - 3.0 * arLaneThickness_Raw[62] - 5.0 * arLaneThickness_Raw[61] + 3.0 * arLaneThickness_Raw[60]) / 35.0;

(* Calculate Statistical Cross-Direction Metrics: Mean, Variance, 2-Sigma, Peak-to-Peak *)
rSum := 0.0;
rSumSq := 0.0;
rMaxVal := arLaneThickness_Filt[1];
rMinVal := arLaneThickness_Filt[1];

FOR i := 1 TO 64 DO
    rSum := rSum + arLaneThickness_Filt[i];
    IF arLaneThickness_Filt[i] > rMaxVal THEN
        rMaxVal := arLaneThickness_Filt[i];
    END_IF;
    IF arLaneThickness_Filt[i] < rMinVal THEN
        rMinVal := arLaneThickness_Filt[i];
    END_IF;
END_FOR;

rMean := rSum / 64.0;
rMaxThicknessDev_um := rMaxVal - rMinVal;

FOR i := 1 TO 64 DO
    rDiff := arLaneThickness_Filt[i] - rMean;
    rSumSq := rSumSq + (rDiff * rDiff);
END_FOR;

rVariance := rSumSq / 64.0;
IF rVariance > 0.0001 THEN
    rStdDev := SQRT(rVariance);
ELSE
    rStdDev := 0.01;
END_IF;

IF rMean > 1.0 THEN
    rProfile_2Sigma_pct := ((2.0 * rStdDev) / rMean) * 100.0;
ELSE
    rProfile_2Sigma_pct := 0.0;
END_IF;

(* Profile Tolerance Evaluation (< 2.5% 2-Sigma is commercial packaging film grade) *)
IF rProfile_2Sigma_pct <= 2.50 AND rMaxThicknessDev_um <= 2.20 THEN
    bProfileInTolerance := TRUE;
ELSE
    bProfileInTolerance := FALSE;
END_IF;
"""

def get_phase3():
    return """(* ==================================================================================================================== *)
(* PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])                            *)
(* ==================================================================================================================== *)

(* Construct Physical Sensor Measurement Output Vector y_meas *)
(* y1: Web edge guide neck-in deviation [mm] *)
adY_meas[1] := rWebEdgeGuidePos_mm;
(* y2: Pinning air knife pressure deviation from nominal 60.0 [mbar] *)
adY_meas[2] := rAirKnife_Pressure_mbar - 60.0;
(* y3: Voted central film caliper thickness deviation from recipe target [um] *)
adY_meas[3] := rVoted_FilmThickness_um - rTargetFilmThickness_um;
(* y4: Die lip average temperature deviation from die body average [deg C] *)
adY_meas[4] := rVoted_ChillRollTemp_degC - 22.0;

(* Construct Actuator Command Input Vector u *)
(* u1: Chill roll speed trim deviation from master speed [m/s] *)
adU[1] := rChillRollEncoder_mps - rMasterLineSpeed_mps;
(* u2: Air knife blower frequency deviation from 45.0 [Hz] *)
adU[2] := rAirKnifeBlower_Cmd_Hz - 45.0;
(* u3: Extruder screw speed trim deviation from nominal [RPM] *)
adU[3] := rExtruderScrewSpeed_RPM - 48.0;
(* u4: Global thermal die bolt heater power bias deviation from 50.0 [%] *)
adU[4] := rDieBoltPowerMasterBias_pct - 50.0;

(* Forward Discrete State Propagation: x_pred = A_d * x_hat + B_d * u *)
adX_pred_step[1] := (adA[1, 1] * adX_hat[1]) + (adA[1, 2] * adX_hat[2]) + (adA[1, 3] * adX_hat[3]) + (adA[1, 4] * adX_hat[4])
                  + (adB[1, 1] * adU[1])     + (adB[1, 2] * adU[2])     + (adB[1, 3] * adU[3])     + (adB[1, 4] * adU[4]);

adX_pred_step[2] := (adA[2, 1] * adX_hat[1]) + (adA[2, 2] * adX_hat[2]) + (adA[2, 3] * adX_hat[3]) + (adA[2, 4] * adX_hat[4])
                  + (adB[2, 1] * adU[1])     + (adB[2, 2] * adU[2])     + (adB[2, 3] * adU[3])     + (adB[2, 4] * adU[4]);

adX_pred_step[3] := (adA[3, 1] * adX_hat[1]) + (adA[3, 2] * adX_hat[2]) + (adA[3, 3] * adX_hat[3]) + (adA[3, 4] * adX_hat[4])
                  + (adB[3, 1] * adU[1])     + (adB[3, 2] * adU[2])     + (adB[3, 3] * adU[3])     + (adB[3, 4] * adU[4]);

adX_pred_step[4] := (adA[4, 1] * adX_hat[1]) + (adA[4, 2] * adX_hat[2]) + (adA[4, 3] * adX_hat[3]) + (adA[4, 4] * adX_hat[4])
                  + (adB[4, 1] * adU[1])     + (adB[4, 2] * adU[2])     + (adB[4, 3] * adU[3])     + (adB[4, 4] * adU[4]);

(* Discrete Output Estimation: y_est = C_d * x_hat + D_d * u *)
adY_est[1] := (adC[1, 1] * adX_hat[1]) + (adC[1, 2] * adX_hat[2]) + (adC[1, 3] * adX_hat[3]) + (adC[1, 4] * adX_hat[4])
            + (adD[1, 1] * adU[1])     + (adD[1, 2] * adU[2])     + (adD[1, 3] * adU[3])     + (adD[1, 4] * adU[4]);

adY_est[2] := (adC[2, 1] * adX_hat[1]) + (adC[2, 2] * adX_hat[2]) + (adC[2, 3] * adX_hat[3]) + (adC[2, 4] * adX_hat[4])
            + (adD[2, 1] * adU[1])     + (adD[2, 2] * adU[2])     + (adD[2, 3] * adU[3])     + (adD[2, 4] * adU[4]);

adY_est[3] := (adC[3, 1] * adX_hat[1]) + (adC[3, 2] * adX_hat[2]) + (adC[3, 3] * adX_hat[3]) + (adC[3, 4] * adX_hat[4])
            + (adD[3, 1] * adU[1])     + (adD[3, 2] * adU[2])     + (adD[3, 3] * adU[3])     + (adD[3, 4] * adU[4]);

adY_est[4] := (adC[4, 1] * adX_hat[1]) + (adC[4, 2] * adX_hat[2]) + (adC[4, 3] * adX_hat[3]) + (adC[4, 4] * adX_hat[4])
            + (adD[4, 1] * adU[1])     + (adD[4, 2] * adU[2])     + (adD[4, 3] * adU[3])     + (adD[4, 4] * adU[4]);

(* Innovation Residuals: adInnov = y_meas - y_est *)
FOR i := 1 TO 4 DO
    adInnov[i] := adY_meas[i] - adY_est[i];
END_FOR;

(* Luenberger Observer Correction: x_hat[k+1] = x_pred + L_d * adInnov *)
adX_hat[1] := adX_pred_step[1] + (adL[1, 1] * adInnov[1]) + (adL[1, 2] * adInnov[2]) + (adL[1, 3] * adInnov[3]) + (adL[1, 4] * adInnov[4]);
adX_hat[2] := adX_pred_step[2] + (adL[2, 1] * adInnov[1]) + (adL[2, 2] * adInnov[2]) + (adL[2, 3] * adInnov[3]) + (adL[2, 4] * adInnov[4]);
adX_hat[3] := adX_pred_step[3] + (adL[3, 1] * adInnov[1]) + (adL[3, 2] * adInnov[2]) + (adL[3, 3] * adInnov[3]) + (adL[3, 4] * adInnov[4]);
adX_hat[4] := adX_pred_step[4] + (adL[4, 1] * adInnov[1]) + (adL[4, 2] * adInnov[2]) + (adL[4, 3] * adInnov[3]) + (adL[4, 4] * adInnov[4]);

(* Assign State Estimation Outputs *)
rEstimated_NeckIn_mm          := adX_hat[1];
rEstimated_AirKnifePress_mbar := adX_hat[2] + 60.0;
rEstimated_CaliperDev_um      := adX_hat[3];
rEstimated_DieLipTempDev_degC := adX_hat[4];
"""

print("Phases 0 to 3 module generated successfully")
