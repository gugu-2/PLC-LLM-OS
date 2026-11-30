# phase1_tmr.py

def get_phase1():
    return """(* ============================================================================================== *)
(* INITIALIZATION & MATRIX PRE-POPULATION (COLD-START FIRST SCAN)                                 *)
(* ============================================================================================== *)
IF NOT bInitialized THEN
    (* Discrete State Transition Matrix A (4x4) at Delta_t = 0.002 [s] *)
    (* x1: Injection Velocity [mm/s], x2: Cavity Pressure [bar], x3: Manifold Temp [deg C], x4: Preform Skin Temp [deg C] *)
    A_Matrix[1, 1] := 0.9420;  A_Matrix[1, 2] := -0.0035; A_Matrix[1, 3] := 0.0008;  A_Matrix[1, 4] := 0.0000;
    A_Matrix[2, 1] := 0.8540;  A_Matrix[2, 2] := 0.9880;  A_Matrix[2, 3] := 0.0120;  A_Matrix[2, 4] := 0.0000;
    A_Matrix[3, 1] := 0.0000;  A_Matrix[3, 2] := 0.0000;  A_Matrix[3, 3] := 0.9965;  A_Matrix[3, 4] := 0.0000;
    A_Matrix[4, 1] := 0.0000;  A_Matrix[4, 2] := 0.0025;  A_Matrix[4, 3] := 0.0240;  A_Matrix[4, 4] := 0.9810;

    (* Discrete Input Distribution Matrix B (4x4) *)
    (* u1: Servo Flow [%], u2: Hydr Press Cmd [bar], u3: Manifold Power [%], u4: Cooling Tube Flow [L/min] *)
    B_Matrix[1, 1] := 2.4500;  B_Matrix[1, 2] := -0.0120; B_Matrix[1, 3] := 0.0000;  B_Matrix[1, 4] := 0.0000;
    B_Matrix[2, 1] := 1.1200;  B_Matrix[2, 2] := 1.8400;  B_Matrix[2, 3] := 0.0000;  B_Matrix[2, 4] := 0.0000;
    B_Matrix[3, 1] := 0.0000;  B_Matrix[3, 2] := 0.0000;  B_Matrix[3, 3] := 0.0480;  B_Matrix[3, 4] := 0.0000;
    B_Matrix[4, 1] := 0.0000;  B_Matrix[4, 2] := 0.0000;  B_Matrix[4, 3] := 0.0015;  B_Matrix[4, 4] := -0.0650;

    (* Discrete Observation Matrix C (4x4) - Direct Sensor Feedback Coupling *)
    C_Matrix[1, 1] := 1.0000;  C_Matrix[1, 2] := 0.0000;  C_Matrix[1, 3] := 0.0000;  C_Matrix[1, 4] := 0.0000;
    C_Matrix[2, 1] := 0.0000;  C_Matrix[2, 2] := 1.0000;  C_Matrix[2, 3] := 0.0000;  C_Matrix[2, 4] := 0.0000;
    C_Matrix[3, 1] := 0.0000;  C_Matrix[3, 2] := 0.0000;  C_Matrix[3, 3] := 1.0000;  C_Matrix[3, 4] := 0.0000;
    C_Matrix[4, 1] := 0.0000;  C_Matrix[4, 2] := 0.0000;  C_Matrix[4, 3] := 0.0000;  C_Matrix[4, 4] := 1.0000;

    (* Discrete Direct Transmission Matrix D (4x4) *)
    D_Matrix[1, 1] := 0.0000;  D_Matrix[1, 2] := 0.0000;  D_Matrix[1, 3] := 0.0000;  D_Matrix[1, 4] := 0.0000;
    D_Matrix[2, 1] := 0.0000;  D_Matrix[2, 2] := 0.0000;  D_Matrix[2, 3] := 0.0000;  D_Matrix[2, 4] := 0.0000;
    D_Matrix[3, 1] := 0.0000;  D_Matrix[3, 2] := 0.0000;  D_Matrix[3, 3] := 0.0000;  D_Matrix[3, 4] := 0.0000;
    D_Matrix[4, 1] := 0.0000;  D_Matrix[4, 2] := 0.0000;  D_Matrix[4, 3] := 0.0000;  D_Matrix[4, 4] := 0.0000;

    (* MPC Quadratic Cost Function Weighting Diagonal Elements *)
    Q_WeightDiag[1] := 4.50;    (* Injection velocity tracking penalty *)
    Q_WeightDiag[2] := 8.20;    (* Mold cavity pressure tracking penalty *)
    Q_WeightDiag[3] := 12.50;   (* Hot runner manifold thermal deviation penalty *)
    Q_WeightDiag[4] := 6.80;    (* Preform skin cooling temperature tracking penalty *)

    R_WeightDiag[1] := 1.25;    (* Hydraulic servo flow effort penalty *)
    R_WeightDiag[2] := 0.85;    (* Hydraulic pack pressure effort penalty *)
    R_WeightDiag[3] := 0.45;    (* Manifold heater duty cycle effort penalty *)
    R_WeightDiag[4] := 0.35;    (* Cooling water circuit valve effort penalty *)

    R_DeltaWeightDiag[1] := 3.40; (* Servo valve spool slew rate penalty *)
    R_DeltaWeightDiag[2] := 2.60; (* Hydraulic pressure relief valve slew rate penalty *)
    R_DeltaWeightDiag[3] := 0.80; (* Heater PWM rate of change penalty *)
    R_DeltaWeightDiag[4] := 0.50; (* Water circuit valve rate of change penalty *)

    P_TerminalWeightDiag[1] := 9.00;   (* Terminal velocity stability penalty *)
    P_TerminalWeightDiag[2] := 16.40;  (* Terminal cavity pressure stability penalty *)
    P_TerminalWeightDiag[3] := 25.00;  (* Terminal manifold temperature Lyapunov penalty *)
    P_TerminalWeightDiag[4] := 13.60;  (* Terminal preform skin temperature Lyapunov penalty *)

    (* Actuator Hard Saturation Bounds *)
    u_MinSat[1] := -100.0; u_MaxSat[1] := 100.0; (* Hydraulic servo flow command [%] *)
    u_MinSat[2] := 0.0;    u_MaxSat[2] := 350.0; (* Hydraulic head pressure command [bar] *)
    u_MinSat[3] := 0.0;    u_MaxSat[3] := 100.0; (* Manifold heater duty command [%] *)
    u_MinSat[4] := 0.0;    u_MaxSat[4] := 250.0; (* Robot cooling tube water flow [L/min] *)

    (* Actuator Maximum Permissible Slew Rates (per 2.0 ms execution cycle) *)
    slew_RateMax[1] := 8.5;  (* Max +/-8.5 % change per 2 ms scan for servo valve flow *)
    slew_RateMax[2] := 12.0; (* Max +/-12.0 bar change per 2 ms scan for hydraulic pressure *)
    slew_RateMax[3] := 2.0;  (* Max +/-2.0 % change per 2 ms scan for heater PWM *)
    slew_RateMax[4] := 5.0;  (* Max +/-5.0 L/min change per 2 ms scan for water circuit valve *)

    (* Initialize 96-Zone Hot Runner Arrays *)
    FOR i_idx := 1 TO 96 DO
        arrZoneTempSP_degC[i_idx] := rHotRunnerTempSP_degC;
        arrZoneTempError_degC[i_idx] := 0.0;
        arrZoneTempErrorPrev_degC[i_idx] := 0.0;
        arrZoneIntegral_degC_s[i_idx] := 0.0;
        arrZoneDerivFiltered_degC_s[i_idx] := 0.0;
        arrZonePIDPower_pct[i_idx] := 0.0;
        arrZoneDecoupledPower_pct[i_idx] := 0.0;
        arrZoneBaselineCurrent_A[i_idx] := 2.85; (* Baseline 650W heater at 230V RMS *)
        arrZoneLeakDetectTimer_s[i_idx] := 0.0;
        arrZoneAlarmBits[i_idx] := FALSE;
        arrHeaterDutyCycle_pct[i_idx] := 0.0;
    END_FOR;

    FOR i_idx := 1 TO 4 DO
        arrBridgeManifoldTemp_degC[i_idx] := rManifoldTempSP_degC;
        arrBridgeManifoldPower_pct[i_idx] := 38.0;
    END_FOR;

    FOR i_idx := 1 TO 16 DO
        arrSubManifoldTemp_degC[i_idx] := rManifoldTempSP_degC;
        arrSubManifoldPower_pct[i_idx] := 42.0;
    END_FOR;

    bInitialized := TRUE;
END_IF;

(* Master Reset Logic *)
IF bReset THEN
    bError := FALSE;
    dwAlarmWord1 := 16#00000000;
    dwAlarmWord2 := 16#00000000;
    bMeltLeakDetected := FALSE;
    bCavPress_Healthy_1 := TRUE;
    bCavPress_Healthy_2 := TRUE;
    bCavPress_Healthy_3 := TRUE;
    bHydrPress_Healthy_A := TRUE;
    bHydrPress_Healthy_B := TRUE;
    bHydrPress_Healthy_C := TRUE;
    bClampStrain_Healthy_A := TRUE;
    bClampStrain_Healthy_B := TRUE;
    bClampStrain_Healthy_C := TRUE;
    nDegradationMode_CavPress := 3;
    nDegradationMode_HydrPress := 3;
    nDegradationMode_ClampStrain := 3;
    rDiscrepancyTimer_Cav_12_s := 0.0;
    rDiscrepancyTimer_Cav_23_s := 0.0;
    rDiscrepancyTimer_Cav_31_s := 0.0;
    rDiscrepancyTimer_Hydr_AB_s := 0.0;
    rDiscrepancyTimer_Hydr_BC_s := 0.0;
    rDiscrepancyTimer_Hydr_CA_s := 0.0;
    rDiscrepancyTimer_Clamp_AB_s := 0.0;
    rDiscrepancyTimer_Clamp_BC_s := 0.0;
    rDiscrepancyTimer_Clamp_CA_s := 0.0;
    FOR i_idx := 1 TO 96 DO
        arrZoneIntegral_degC_s[i_idx] := 0.0;
        arrZoneLeakDetectTimer_s[i_idx] := 0.0;
        arrZoneAlarmBits[i_idx] := FALSE;
    END_FOR;
END_IF;

(* === PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS === *)

(* ---------------------------------------------------------------------------------------------- *)
(* TRIPLET 1: CAVITY MELT PRESSURE TRANSDUCERS (Cavity #01, Cavity #48, Cavity #96)               *)
(* ---------------------------------------------------------------------------------------------- *)
(* Calculate absolute pairwise sensor discrepancies *)
IF rRawCavityPress_Cav01_bar >= rRawCavityPress_Cav48_bar THEN
    rDelta_CavPress_12_bar := rRawCavityPress_Cav01_bar - rRawCavityPress_Cav48_bar;
ELSE
    rDelta_CavPress_12_bar := rRawCavityPress_Cav48_bar - rRawCavityPress_Cav01_bar;
END_IF;

IF rRawCavityPress_Cav48_bar >= rRawCavityPress_Cav96_bar THEN
    rDelta_CavPress_23_bar := rRawCavityPress_Cav48_bar - rRawCavityPress_Cav96_bar;
ELSE
    rDelta_CavPress_23_bar := rRawCavityPress_Cav96_bar - rRawCavityPress_Cav48_bar;
END_IF;

IF rRawCavityPress_Cav96_bar >= rRawCavityPress_Cav01_bar THEN
    rDelta_CavPress_31_bar := rRawCavityPress_Cav96_bar - rRawCavityPress_Cav01_bar;
ELSE
    rDelta_CavPress_31_bar := rRawCavityPress_Cav01_bar - rRawCavityPress_Cav96_bar;
END_IF;

(* Inter-cavity discrepancy integration timers *)
IF rDelta_CavPress_12_bar > rDiscrepancyLimit_CavPress_bar THEN
    rDiscrepancyTimer_Cav_12_s := rDiscrepancyTimer_Cav_12_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Cav_12_s > 0.0 THEN
        rDiscrepancyTimer_Cav_12_s := rDiscrepancyTimer_Cav_12_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Cav_12_s < 0.0 THEN
            rDiscrepancyTimer_Cav_12_s := 0.0;
        END_IF;
    END_IF;
END_IF;

IF rDelta_CavPress_23_bar > rDiscrepancyLimit_CavPress_bar THEN
    rDiscrepancyTimer_Cav_23_s := rDiscrepancyTimer_Cav_23_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Cav_23_s > 0.0 THEN
        rDiscrepancyTimer_Cav_23_s := rDiscrepancyTimer_Cav_23_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Cav_23_s < 0.0 THEN
            rDiscrepancyTimer_Cav_23_s := 0.0;
        END_IF;
    END_IF;
END_IF;

IF rDelta_CavPress_31_bar > rDiscrepancyLimit_CavPress_bar THEN
    rDiscrepancyTimer_Cav_31_s := rDiscrepancyTimer_Cav_31_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Cav_31_s > 0.0 THEN
        rDiscrepancyTimer_Cav_31_s := rDiscrepancyTimer_Cav_31_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Cav_31_s < 0.0 THEN
            rDiscrepancyTimer_Cav_31_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Fault Isolation Logic for Cavity Pressure Triplet *)
IF (rDiscrepancyTimer_Cav_12_s >= rDiscrepancyTimeLimit_CavPress_s) AND (rDiscrepancyTimer_Cav_31_s >= rDiscrepancyTimeLimit_CavPress_s) THEN
    (* Transducer 1 deviates from both Transducer 2 and Transducer 3 *)
    bCavPress_Healthy_1 := FALSE;
END_IF;

IF (rDiscrepancyTimer_Cav_12_s >= rDiscrepancyTimeLimit_CavPress_s) AND (rDiscrepancyTimer_Cav_23_s >= rDiscrepancyTimeLimit_CavPress_s) THEN
    (* Transducer 2 deviates from both Transducer 1 and Transducer 3 *)
    bCavPress_Healthy_2 := FALSE;
END_IF;

IF (rDiscrepancyTimer_Cav_23_s >= rDiscrepancyTimeLimit_CavPress_s) AND (rDiscrepancyTimer_Cav_31_s >= rDiscrepancyTimeLimit_CavPress_s) THEN
    (* Transducer 3 deviates from both Transducer 1 and Transducer 2 *)
    bCavPress_Healthy_3 := FALSE;
END_IF;

(* Range Check Faults: Out of physical bounds [0.0..1200.0 bar] *)
IF (rRawCavityPress_Cav01_bar < -5.0) OR (rRawCavityPress_Cav01_bar > 1200.0) THEN
    bCavPress_Healthy_1 := FALSE;
END_IF;
IF (rRawCavityPress_Cav48_bar < -5.0) OR (rRawCavityPress_Cav48_bar > 1200.0) THEN
    bCavPress_Healthy_2 := FALSE;
END_IF;
IF (rRawCavityPress_Cav96_bar < -5.0) OR (rRawCavityPress_Cav96_bar > 1200.0) THEN
    bCavPress_Healthy_3 := FALSE;
END_IF;

(* Determine Degradation Mode for Cavity Pressure *)
IF bCavPress_Healthy_1 AND bCavPress_Healthy_2 AND bCavPress_Healthy_3 THEN
    nDegradationMode_CavPress := 3; (* Triplex Mode *)
ELSIF (BOOL_TO_INT(bCavPress_Healthy_1) + BOOL_TO_INT(bCavPress_Healthy_2) + BOOL_TO_INT(bCavPress_Healthy_3)) = 2 THEN
    nDegradationMode_CavPress := 2; (* Duplex Mode *)
ELSIF (BOOL_TO_INT(bCavPress_Healthy_1) + BOOL_TO_INT(bCavPress_Healthy_2) + BOOL_TO_INT(bCavPress_Healthy_3)) = 1 THEN
    nDegradationMode_CavPress := 1; (* Simplex Mode *)
ELSE
    nDegradationMode_CavPress := 0; (* Safe Trip Abort *)
END_IF;

(* Execute Bumpless Voted Value Computation for Cavity Pressure *)
CASE nDegradationMode_CavPress OF
    3: (* Triplex Mode: 2oo3 Median Voter *)
        IF (rRawCavityPress_Cav01_bar >= rRawCavityPress_Cav48_bar AND rRawCavityPress_Cav01_bar <= rRawCavityPress_Cav96_bar) OR
           (rRawCavityPress_Cav01_bar <= rRawCavityPress_Cav48_bar AND rRawCavityPress_Cav01_bar >= rRawCavityPress_Cav96_bar) THEN
            rVotedCavityPress_bar := rRawCavityPress_Cav01_bar;
        ELSIF (rRawCavityPress_Cav48_bar >= rRawCavityPress_Cav01_bar AND rRawCavityPress_Cav48_bar <= rRawCavityPress_Cav96_bar) OR
              (rRawCavityPress_Cav48_bar <= rRawCavityPress_Cav01_bar AND rRawCavityPress_Cav48_bar >= rRawCavityPress_Cav96_bar) THEN
            rVotedCavityPress_bar := rRawCavityPress_Cav48_bar;
        ELSE
            rVotedCavityPress_bar := rRawCavityPress_Cav96_bar;
        END_IF;

    2: (* Duplex Mode: Mean of Surviving Two Transducers *)
        IF bCavPress_Healthy_1 AND bCavPress_Healthy_2 THEN
            rVotedCavityPress_bar := 0.5 * (rRawCavityPress_Cav01_bar + rRawCavityPress_Cav48_bar);
        ELSIF bCavPress_Healthy_2 AND bCavPress_Healthy_3 THEN
            rVotedCavityPress_bar := 0.5 * (rRawCavityPress_Cav48_bar + rRawCavityPress_Cav96_bar);
        ELSE
            rVotedCavityPress_bar := 0.5 * (rRawCavityPress_Cav01_bar + rRawCavityPress_Cav96_bar);
        END_IF;

    1: (* Simplex Mode: Single Surviving Transducer *)
        IF bCavPress_Healthy_1 THEN
            rVotedCavityPress_bar := rRawCavityPress_Cav01_bar;
        ELSIF bCavPress_Healthy_2 THEN
            rVotedCavityPress_bar := rRawCavityPress_Cav48_bar;
        ELSE
            rVotedCavityPress_bar := rRawCavityPress_Cav96_bar;
        END_IF;

    0: (* Safe Trip: Total Transducer Failure *)
        bError := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00100000; (* Bit 20: TMR Cavity Press Total Failure *)
END_CASE;

(* ---------------------------------------------------------------------------------------------- *)
(* TRIPLET 2: HYDRAULIC INJECTION CYLINDER HEAD PRESSURE TRANSDUCERS (Channels A, B, C)           *)
(* ---------------------------------------------------------------------------------------------- *)
IF rRawHydrHeadPress_A_bar >= rRawHydrHeadPress_B_bar THEN
    rDelta_HydrPress_AB_bar := rRawHydrHeadPress_A_bar - rRawHydrHeadPress_B_bar;
ELSE
    rDelta_HydrPress_AB_bar := rRawHydrHeadPress_B_bar - rRawHydrHeadPress_A_bar;
END_IF;

IF rRawHydrHeadPress_B_bar >= rRawHydrHeadPress_C_bar THEN
    rDelta_HydrPress_BC_bar := rRawHydrHeadPress_B_bar - rRawHydrHeadPress_C_bar;
ELSE
    rDelta_HydrPress_BC_bar := rRawHydrHeadPress_C_bar - rRawHydrHeadPress_B_bar;
END_IF;

IF rRawHydrHeadPress_C_bar >= rRawHydrHeadPress_A_bar THEN
    rDelta_HydrPress_CA_bar := rRawHydrHeadPress_C_bar - rRawHydrHeadPress_A_bar;
ELSE
    rDelta_HydrPress_CA_bar := rRawHydrHeadPress_A_bar - rRawHydrHeadPress_C_bar;
END_IF;

(* Hydraulic discrepancy accumulation timers *)
IF rDelta_HydrPress_AB_bar > rDiscrepancyLimit_HydrPress_bar THEN
    rDiscrepancyTimer_Hydr_AB_s := rDiscrepancyTimer_Hydr_AB_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Hydr_AB_s > 0.0 THEN
        rDiscrepancyTimer_Hydr_AB_s := rDiscrepancyTimer_Hydr_AB_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Hydr_AB_s < 0.0 THEN
            rDiscrepancyTimer_Hydr_AB_s := 0.0;
        END_IF;
    END_IF;
END_IF;

IF rDelta_HydrPress_BC_bar > rDiscrepancyLimit_HydrPress_bar THEN
    rDiscrepancyTimer_Hydr_BC_s := rDiscrepancyTimer_Hydr_BC_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Hydr_BC_s > 0.0 THEN
        rDiscrepancyTimer_Hydr_BC_s := rDiscrepancyTimer_Hydr_BC_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Hydr_BC_s < 0.0 THEN
            rDiscrepancyTimer_Hydr_BC_s := 0.0;
        END_IF;
    END_IF;
END_IF;

IF rDelta_HydrPress_CA_bar > rDiscrepancyLimit_HydrPress_bar THEN
    rDiscrepancyTimer_Hydr_CA_s := rDiscrepancyTimer_Hydr_CA_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Hydr_CA_s > 0.0 THEN
        rDiscrepancyTimer_Hydr_CA_s := rDiscrepancyTimer_Hydr_CA_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Hydr_CA_s < 0.0 THEN
            rDiscrepancyTimer_Hydr_CA_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Fault Isolation Logic for Hydraulic Head Pressure Triplet *)
IF (rDiscrepancyTimer_Hydr_AB_s >= rDiscrepancyTimeLimit_HydrPress_s) AND (rDiscrepancyTimer_Hydr_CA_s >= rDiscrepancyTimeLimit_HydrPress_s) THEN
    bHydrPress_Healthy_A := FALSE;
END_IF;

IF (rDiscrepancyTimer_Hydr_AB_s >= rDiscrepancyTimeLimit_HydrPress_s) AND (rDiscrepancyTimer_Hydr_BC_s >= rDiscrepancyTimeLimit_HydrPress_s) THEN
    bHydrPress_Healthy_B := FALSE;
END_IF;

IF (rDiscrepancyTimer_Hydr_BC_s >= rDiscrepancyTimeLimit_HydrPress_s) AND (rDiscrepancyTimer_Hydr_CA_s >= rDiscrepancyTimeLimit_HydrPress_s) THEN
    bHydrPress_Healthy_C := FALSE;
END_IF;

(* Range Check Faults: [0.0..400.0 bar] *)
IF (rRawHydrHeadPress_A_bar < -5.0) OR (rRawHydrHeadPress_A_bar > 400.0) THEN
    bHydrPress_Healthy_A := FALSE;
END_IF;
IF (rRawHydrHeadPress_B_bar < -5.0) OR (rRawHydrHeadPress_B_bar > 400.0) THEN
    bHydrPress_Healthy_B := FALSE;
END_IF;
IF (rRawHydrHeadPress_C_bar < -5.0) OR (rRawHydrHeadPress_C_bar > 400.0) THEN
    bHydrPress_Healthy_C := FALSE;
END_IF;

(* Degradation Mode Selection for Hydraulic Pressure *)
IF bHydrPress_Healthy_A AND bHydrPress_Healthy_B AND bHydrPress_Healthy_C THEN
    nDegradationMode_HydrPress := 3;
ELSIF (BOOL_TO_INT(bHydrPress_Healthy_A) + BOOL_TO_INT(bHydrPress_Healthy_B) + BOOL_TO_INT(bHydrPress_Healthy_C)) = 2 THEN
    nDegradationMode_HydrPress := 2;
ELSIF (BOOL_TO_INT(bHydrPress_Healthy_A) + BOOL_TO_INT(bHydrPress_Healthy_B) + BOOL_TO_INT(bHydrPress_Healthy_C)) = 1 THEN
    nDegradationMode_HydrPress := 1;
ELSE
    nDegradationMode_HydrPress := 0;
END_IF;

CASE nDegradationMode_HydrPress OF
    3:
        IF (rRawHydrHeadPress_A_bar >= rRawHydrHeadPress_B_bar AND rRawHydrHeadPress_A_bar <= rRawHydrHeadPress_C_bar) OR
           (rRawHydrHeadPress_A_bar <= rRawHydrHeadPress_B_bar AND rRawHydrHeadPress_A_bar >= rRawHydrHeadPress_C_bar) THEN
            rVotedHydrHeadPress_bar := rRawHydrHeadPress_A_bar;
        ELSIF (rRawHydrHeadPress_B_bar >= rRawHydrHeadPress_A_bar AND rRawHydrHeadPress_B_bar <= rRawHydrHeadPress_C_bar) OR
              (rRawHydrHeadPress_B_bar <= rRawHydrHeadPress_A_bar AND rRawHydrHeadPress_B_bar >= rRawHydrHeadPress_C_bar) THEN
            rVotedHydrHeadPress_bar := rRawHydrHeadPress_B_bar;
        ELSE
            rVotedHydrHeadPress_bar := rRawHydrHeadPress_C_bar;
        END_IF;

    2:
        IF bHydrPress_Healthy_A AND bHydrPress_Healthy_B THEN
            rVotedHydrHeadPress_bar := 0.5 * (rRawHydrHeadPress_A_bar + rRawHydrHeadPress_B_bar);
        ELSIF bHydrPress_Healthy_B AND bHydrPress_Healthy_C THEN
            rVotedHydrHeadPress_bar := 0.5 * (rRawHydrHeadPress_B_bar + rRawHydrHeadPress_C_bar);
        ELSE
            rVotedHydrHeadPress_bar := 0.5 * (rRawHydrHeadPress_A_bar + rRawHydrHeadPress_C_bar);
        END_IF;

    1:
        IF bHydrPress_Healthy_A THEN
            rVotedHydrHeadPress_bar := rRawHydrHeadPress_A_bar;
        ELSIF bHydrPress_Healthy_B THEN
            rVotedHydrHeadPress_bar := rRawHydrHeadPress_B_bar;
        ELSE
            rVotedHydrHeadPress_bar := rRawHydrHeadPress_C_bar;
        END_IF;

    0:
        bError := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00200000; (* Bit 21: TMR Hydr Head Press Total Failure *)
END_CASE;

(* ---------------------------------------------------------------------------------------------- *)
(* TRIPLET 3: MOLD CLAMP TOGGLE TIE-BAR STRAIN TRANSDUCERS (Channels A, B, C)                      *)
(* ---------------------------------------------------------------------------------------------- *)
IF rRawClampStrain_A_kN >= rRawClampStrain_B_kN THEN
    rDelta_ClampStrain_AB_kN := rRawClampStrain_A_kN - rRawClampStrain_B_kN;
ELSE
    rDelta_ClampStrain_AB_kN := rRawClampStrain_B_kN - rRawClampStrain_A_kN;
END_IF;

IF rRawClampStrain_B_kN >= rRawClampStrain_C_kN THEN
    rDelta_ClampStrain_BC_kN := rRawClampStrain_B_kN - rRawClampStrain_C_kN;
ELSE
    rDelta_ClampStrain_BC_kN := rRawClampStrain_C_kN - rRawClampStrain_B_kN;
END_IF;

IF rRawClampStrain_C_kN >= rRawClampStrain_A_kN THEN
    rDelta_ClampStrain_CA_kN := rRawClampStrain_C_kN - rRawClampStrain_A_kN;
ELSE
    rDelta_ClampStrain_CA_kN := rRawClampStrain_A_kN - rRawClampStrain_C_kN;
END_IF;

(* Clamp strain discrepancy accumulation timers *)
IF rDelta_ClampStrain_AB_kN > rDiscrepancyLimit_ClampStrain_kN THEN
    rDiscrepancyTimer_Clamp_AB_s := rDiscrepancyTimer_Clamp_AB_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Clamp_AB_s > 0.0 THEN
        rDiscrepancyTimer_Clamp_AB_s := rDiscrepancyTimer_Clamp_AB_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Clamp_AB_s < 0.0 THEN
            rDiscrepancyTimer_Clamp_AB_s := 0.0;
        END_IF;
    END_IF;
END_IF;

IF rDelta_ClampStrain_BC_kN > rDiscrepancyLimit_ClampStrain_kN THEN
    rDiscrepancyTimer_Clamp_BC_s := rDiscrepancyTimer_Clamp_BC_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Clamp_BC_s > 0.0 THEN
        rDiscrepancyTimer_Clamp_BC_s := rDiscrepancyTimer_Clamp_BC_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Clamp_BC_s < 0.0 THEN
            rDiscrepancyTimer_Clamp_BC_s := 0.0;
        END_IF;
    END_IF;
END_IF;

IF rDelta_ClampStrain_CA_kN > rDiscrepancyLimit_ClampStrain_kN THEN
    rDiscrepancyTimer_Clamp_CA_s := rDiscrepancyTimer_Clamp_CA_s + rDeltaT_Scan_s;
ELSE
    IF rDiscrepancyTimer_Clamp_CA_s > 0.0 THEN
        rDiscrepancyTimer_Clamp_CA_s := rDiscrepancyTimer_Clamp_CA_s - (2.0 * rDeltaT_Scan_s);
        IF rDiscrepancyTimer_Clamp_CA_s < 0.0 THEN
            rDiscrepancyTimer_Clamp_CA_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Fault Isolation Logic for Clamp Strain Triplet *)
IF (rDiscrepancyTimer_Clamp_AB_s >= rDiscrepancyTimeLimit_ClampStrain_s) AND (rDiscrepancyTimer_Clamp_CA_s >= rDiscrepancyTimeLimit_ClampStrain_s) THEN
    bClampStrain_Healthy_A := FALSE;
END_IF;

IF (rDiscrepancyTimer_Clamp_AB_s >= rDiscrepancyTimeLimit_ClampStrain_s) AND (rDiscrepancyTimer_Clamp_BC_s >= rDiscrepancyTimeLimit_ClampStrain_s) THEN
    bClampStrain_Healthy_B := FALSE;
END_IF;

IF (rDiscrepancyTimer_Clamp_BC_s >= rDiscrepancyTimeLimit_ClampStrain_s) AND (rDiscrepancyTimer_Clamp_CA_s >= rDiscrepancyTimeLimit_ClampStrain_s) THEN
    bClampStrain_Healthy_C := FALSE;
END_IF;

(* Range Check Faults: [0.0..6500.0 kN] *)
IF (rRawClampStrain_A_kN < -50.0) OR (rRawClampStrain_A_kN > 6500.0) THEN
    bClampStrain_Healthy_A := FALSE;
END_IF;
IF (rRawClampStrain_B_kN < -50.0) OR (rRawClampStrain_B_kN > 6500.0) THEN
    bClampStrain_Healthy_B := FALSE;
END_IF;
IF (rRawClampStrain_C_kN < -50.0) OR (rRawClampStrain_C_kN > 6500.0) THEN
    bClampStrain_Healthy_C := FALSE;
END_IF;

(* Degradation Mode Selection for Clamp Strain *)
IF bClampStrain_Healthy_A AND bClampStrain_Healthy_B AND bClampStrain_Healthy_C THEN
    nDegradationMode_ClampStrain := 3;
ELSIF (BOOL_TO_INT(bClampStrain_Healthy_A) + BOOL_TO_INT(bClampStrain_Healthy_B) + BOOL_TO_INT(bClampStrain_Healthy_C)) = 2 THEN
    nDegradationMode_ClampStrain := 2;
ELSIF (BOOL_TO_INT(bClampStrain_Healthy_A) + BOOL_TO_INT(bClampStrain_Healthy_B) + BOOL_TO_INT(bClampStrain_Healthy_C)) = 1 THEN
    nDegradationMode_ClampStrain := 1;
ELSE
    nDegradationMode_ClampStrain := 0;
END_IF;

CASE nDegradationMode_ClampStrain OF
    3:
        IF (rRawClampStrain_A_kN >= rRawClampStrain_B_kN AND rRawClampStrain_A_kN <= rRawClampStrain_C_kN) OR
           (rRawClampStrain_A_kN <= rRawClampStrain_B_kN AND rRawClampStrain_A_kN >= rRawClampStrain_C_kN) THEN
            rVotedClampTonnage_kN := rRawClampStrain_A_kN;
        ELSIF (rRawClampStrain_B_kN >= rRawClampStrain_A_kN AND rRawClampStrain_B_kN <= rRawClampStrain_C_kN) OR
              (rRawClampStrain_B_kN <= rRawClampStrain_A_kN AND rRawClampStrain_B_kN >= rRawClampStrain_C_kN) THEN
            rVotedClampTonnage_kN := rRawClampStrain_B_kN;
        ELSE
            rVotedClampTonnage_kN := rRawClampStrain_C_kN;
        END_IF;

    2:
        IF bClampStrain_Healthy_A AND bClampStrain_Healthy_B THEN
            rVotedClampTonnage_kN := 0.5 * (rRawClampStrain_A_kN + rRawClampStrain_B_kN);
        ELSIF bClampStrain_Healthy_B AND bClampStrain_Healthy_C THEN
            rVotedClampTonnage_kN := 0.5 * (rRawClampStrain_B_kN + rRawClampStrain_C_kN);
        ELSE
            rVotedClampTonnage_kN := 0.5 * (rRawClampStrain_A_kN + rRawClampStrain_C_kN);
        END_IF;

    1:
        IF bClampStrain_Healthy_A THEN
            rVotedClampTonnage_kN := rRawClampStrain_A_kN;
        ELSIF bClampStrain_Healthy_B THEN
            rVotedClampTonnage_kN := rRawClampStrain_B_kN;
        ELSE
            rVotedClampTonnage_kN := rRawClampStrain_C_kN;
        END_IF;

    0:
        bError := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00400000; (* Bit 22: TMR Clamp Strain Total Failure *)
END_CASE;
"""
