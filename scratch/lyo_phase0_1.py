# -*- coding: utf-8 -*-
"""
lyo_phase0_1.py — Phase 0 (Matrix & Parameter Initialization) and
Phase 1 (2oo3 TMR Sensor Voting across 5 banks) for FB_Pharma_Lyophilization_SublimationChamberVacuum
"""

def get_phase0_1():
    return """
(* ================================================================================================================== *)
(* PHASE 0: DETERMINISTIC ONE-TIME INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                              *)
(* ================================================================================================================== *)
IF NOT bMatrices_Initialized THEN
    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Discrete State-Space System Matrix A (4x4) — Sampling Period Ts = 0.20 [s]                                    *)
    (* Linearized around Nominal Primary Drying Operating Point (P_ch = 100 ubar, T_shelf = -10 C, T_ice = -32 C)    *)
    (* x1 = Delta_P_ch [ubar], x2 = Delta_T_shelf [deg C], x3 = Delta_T_ice [deg C], x4 = Delta_M_cond [kg]         *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Row 1: Chamber Vacuum Pressure Evolution *)
    A_Matrix[1, 1] := 0.945000; (* Pressure self-regulation via vacuum pumping volumetric evacuation rate [dimensionless] *)
    A_Matrix[1, 2] := 0.082500; (* Pressure increase caused by shelf temperature thermal expansion & sublimation boost [ubar/C] *)
    A_Matrix[1, 3] := 0.145000; (* Ice core temperature vapor pressure sublimation coupling term [ubar/C] *)
    A_Matrix[1, 4] := -0.01200; (* Ice condenser surface fouling / vapor capture impedance term [ubar/kg] *)

    (* Row 2: Shelf Silicone Thermal Oil Circulation Temperature Evolution *)
    A_Matrix[2, 1] := 0.000120; (* Pressure-dependent heat transfer back-coupling from chamber gas to shelf [C/ubar] *)
    A_Matrix[2, 2] := 0.982000; (* Silicone thermal oil thermal mass self-decay time constant [dimensionless] *)
    A_Matrix[2, 3] := 0.014500; (* Thermal conductive back-coupling from vial batch to shelf [dimensionless] *)
    A_Matrix[2, 4] := 0.000000; (* Condenser ice decoupling from shelf oil loop [dimensionless] *)

    (* Row 3: Product Frozen Ice Core Temperature Evolution *)
    A_Matrix[3, 1] := 0.003500; (* Pressure-dependent Knudsen thermal conduction increase term [C/ubar] *)
    A_Matrix[3, 2] := 0.028000; (* Shelf heat transfer flux to product via vial base conduction [dimensionless] *)
    A_Matrix[3, 3] := 0.965000; (* Product ice thermal inertia minus sublimation latent heat removal [dimensionless] *)
    A_Matrix[3, 4] := 0.000000; (* Condenser ice decoupling from product cake core [dimensionless] *)

    (* Row 4: Ice Condenser Sublimation Accumulation Mass Evolution *)
    A_Matrix[4, 1] := 0.000850; (* Chamber pressure driving force ice condensation capture rate [kg/(ubar*step)] *)
    A_Matrix[4, 2] := 0.001200; (* Shelf warming sublimation sublimation mass flow increase [kg/(C*step)] *)
    A_Matrix[4, 3] := 0.002800; (* Ice sublimation front Clausius-Clapeyron vapor flux capture [kg/(C*step)] *)
    A_Matrix[4, 4] := 1.000000; (* Pure cumulative integrator for ice mass load on condenser coils [dimensionless] *)

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Discrete State-Space Input Coupling Matrix B (4x4)                                                            *)
    (* Inputs: u1 = N2 Bleed [%], u2 = Electric Heat [%], u3 = Oil Cool [%], u4 = Condenser Cool [%]                 *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Row 1: Effect of Actuators on Chamber Pressure [ubar / %] *)
    B_Matrix[1, 1] := 0.850000; (* Proportional sterile N2 micro-bleed gas dosing into vacuum chamber [ubar/%] *)
    B_Matrix[1, 2] := 0.012500; (* Electric heater duty sublimation vapor generation acceleration [ubar/%] *)
    B_Matrix[1, 3] := -0.00850; (* Shelf chilling sublimation suppression effect [ubar/%] *)
    B_Matrix[1, 4] := -0.06500; (* Condenser refrigeration chilling vapor pumping / capture capacity [ubar/%] *)

    (* Row 2: Effect of Actuators on Shelf Silicone Oil Temperature [deg C / %] *)
    B_Matrix[2, 1] := 0.000000; (* N2 bleed decoupling from shelf oil circuit [C/%] *)
    B_Matrix[2, 2] := 0.045000; (* Electric heating thyristor proportional thermal power input [C/%] *)
    B_Matrix[2, 3] := -0.04800; (* Cascade cooling heat exchanger refrigerant expansion cooling [C/%] *)
    B_Matrix[2, 4] := 0.000000; (* Condenser circuit decoupling from shelf circulation loop [C/%] *)

    (* Row 3: Effect of Actuators on Product Ice Core Temperature [deg C / %] *)
    B_Matrix[3, 1] := 0.000500; (* Micro-bleed convection enhancement term [C/%] *)
    B_Matrix[3, 2] := 0.001800; (* Indirect shelf heating transmission to product core [C/%] *)
    B_Matrix[3, 3] := -0.00210; (* Indirect shelf chilling transmission to product core [C/%] *)
    B_Matrix[3, 4] := 0.000000; (* Condenser decoupling from product ice core [C/%] *)

    (* Row 4: Effect of Actuators on Condenser Ice Accumulation Load [kg / %] *)
    B_Matrix[4, 1] := 0.000000; (* Nitrogen gas does not condense on condenser coils at -80 C [kg/%] *)
    B_Matrix[4, 2] := 0.000450; (* Shelf heating induced sublimation accumulation [kg/%] *)
    B_Matrix[4, 3] := -0.00035; (* Shelf cooling sublimation reduction [kg/%] *)
    B_Matrix[4, 4] := 0.000150; (* Enhanced ice capture efficiency at lower coil surface temperatures [kg/%] *)

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Discrete State-Space Output Measurement Matrix C (4x4) & Feedforward Matrix D (4x4)                           *)
    (* Direct state observation identity mapping with minor sensor calibration offsets                               *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    FOR nLoop_Index_i := 1 TO 4 DO
        FOR nLoop_Index_j := 1 TO 4 DO
            IF nLoop_Index_i = nLoop_Index_j THEN
                C_Matrix[nLoop_Index_i, nLoop_Index_j] := 1.0;
            ELSE
                C_Matrix[nLoop_Index_i, nLoop_Index_j] := 0.0;
            END_IF;
            D_Matrix[nLoop_Index_i, nLoop_Index_j] := 0.0;
        END_FOR;
    END_FOR;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Model Predictive Control (MPC) Cost Weight Matrices: Q (State), R (Actuator), P (Terminal)                    *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    FOR nLoop_Index_i := 1 TO 4 DO
        FOR nLoop_Index_j := 1 TO 4 DO
            Q_Weight[nLoop_Index_i, nLoop_Index_j] := 0.0;
            R_Weight[nLoop_Index_i, nLoop_Index_j] := 0.0;
            P_Weight[nLoop_Index_i, nLoop_Index_j] := 0.0;
        END_FOR;
    END_FOR;

    (* State tracking penalty weights (Diagonal elements) *)
    Q_Weight[1, 1] := 2.50;  (* Chamber absolute vacuum pressure deviation penalty [1/ubar^2] *)
    Q_Weight[2, 2] := 5.00;  (* Shelf silicone thermal oil temperature deviation penalty [1/C^2] *)
    Q_Weight[3, 3] := 25.00; (* Product core temperature penalty — Highest to prevent cake collapse! [1/C^2] *)
    Q_Weight[4, 4] := 0.05;  (* Condenser ice accumulation deviation penalty [1/kg^2] *)

    (* Actuator effort and slew penalty weights (Diagonal elements) *)
    R_Weight[1, 1] := 0.15;  (* Proportional N2 micro-bleed valve throttling penalty [1/%^2] *)
    R_Weight[2, 2] := 0.30;  (* Shelf electric heating thyristor duty penalty [1/%^2] *)
    R_Weight[3, 3] := 0.30;  (* Shelf cascade cooling expansion valve duty penalty [1/%^2] *)
    R_Weight[4, 4] := 0.10;  (* Condenser refrigeration compressor expansion duty penalty [1/%^2] *)

    (* Terminal costate penalty weights (Terminal Lyapunov stability enforcement) *)
    P_Weight[1, 1] := 5.00;  (* Terminal vacuum error penalty *)
    P_Weight[2, 2] := 10.00; (* Terminal shelf temperature error penalty *)
    P_Weight[3, 3] := 50.00; (* Terminal product temperature error penalty *)
    P_Weight[4, 4] := 0.10;  (* Terminal ice accumulation error penalty *)

    (* Clear MPC State and Actuator Trajectories *)
    FOR nLoop_Index_k := 0 TO 5 DO
        FOR nLoop_Index_i := 1 TO 4 DO
            x_pred[nLoop_Index_k, nLoop_Index_i] := 0.0;
            x_ref[nLoop_Index_k, nLoop_Index_i]  := 0.0;
            lambda_costate[nLoop_Index_k, nLoop_Index_i] := 0.0;
        END_FOR;
    END_FOR;
    FOR nLoop_Index_k := 0 TO 4 DO
        FOR nLoop_Index_i := 1 TO 4 DO
            u_pred[nLoop_Index_k, nLoop_Index_i] := 0.0;
            grad_u[nLoop_Index_k, nLoop_Index_i] := 0.0;
        END_FOR;
    END_FOR;

    (* Initialize Savitzky-Golay 5-Point Buffer Registers *)
    FOR nLoop_Index_i := 1 TO 5 DO
        rBuf_Baratron[nLoop_Index_i]  := rBaratron_Pressure_Chamber_1_ubar;
        rBuf_Pirani[nLoop_Index_i]    := rPirani_Pressure_Chamber_1_ubar;
        rBuf_ProdTemp[nLoop_Index_i]  := rProduct_Temp_Core_1_degC;
        rBuf_ShelfTemp[nLoop_Index_i] := rShelf_Oil_Temp_Inlet_1_degC;
        rBuf_CondTemp[nLoop_Index_i]  := rCondenser_Coil_Temp_1_degC;
    END_FOR;

    (* Set Initialization Completed *)
    bMatrices_Initialized := TRUE;
END_IF;

(* ================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS                                *)
(* ================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1A: BANK 1 — MKS BARATRON CAPACITANCE MANOMETERS (PT-101A, PT-101B, PT-101C)                           *)
(* Measures true physical vacuum pressure [ubar] independent of gas molecular weight or thermal conductivity         *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDelta_Baratron_12 := ABS(rBaratron_Pressure_Chamber_1_ubar - rBaratron_Pressure_Chamber_2_ubar);
rDelta_Baratron_23 := ABS(rBaratron_Pressure_Chamber_2_ubar - rBaratron_Pressure_Chamber_3_ubar);
rDelta_Baratron_31 := ABS(rBaratron_Pressure_Chamber_3_ubar - rBaratron_Pressure_Chamber_1_ubar);

(* Discrepancy Timer Accumulation (Tolerance Threshold = 15.0 [ubar], Persisting > 5.0 [s]) *)
IF rDelta_Baratron_12 > 15.0 THEN
    rTimer_Discrep_Baratron_12 := rTimer_Discrep_Baratron_12 + rScanTime_s;
ELSE
    rTimer_Discrep_Baratron_12 := MAX(0.0, rTimer_Discrep_Baratron_12 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_Baratron_23 > 15.0 THEN
    rTimer_Discrep_Baratron_23 := rTimer_Discrep_Baratron_23 + rScanTime_s;
ELSE
    rTimer_Discrep_Baratron_23 := MAX(0.0, rTimer_Discrep_Baratron_23 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_Baratron_31 > 15.0 THEN
    rTimer_Discrep_Baratron_31 := rTimer_Discrep_Baratron_31 + rScanTime_s;
ELSE
    rTimer_Discrep_Baratron_31 := MAX(0.0, rTimer_Discrep_Baratron_31 - (rScanTime_s * 0.5));
END_IF;

(* Fault Isolation Logic: Channel Outlier Identification *)
bSensorHealthy_Baratron_1 := TRUE;
bSensorHealthy_Baratron_2 := TRUE;
bSensorHealthy_Baratron_3 := TRUE;

IF (rTimer_Discrep_Baratron_12 > 5.0) AND (rTimer_Discrep_Baratron_31 > 5.0) THEN
    bSensorHealthy_Baratron_1 := FALSE; (* Sensor 1 deviates from both 2 and 3 *)
END_IF;
IF (rTimer_Discrep_Baratron_12 > 5.0) AND (rTimer_Discrep_Baratron_23 > 5.0) THEN
    bSensorHealthy_Baratron_2 := FALSE; (* Sensor 2 deviates from both 1 and 3 *)
END_IF;
IF (rTimer_Discrep_Baratron_23 > 5.0) AND (rTimer_Discrep_Baratron_31 > 5.0) THEN
    bSensorHealthy_Baratron_3 := FALSE; (* Sensor 3 deviates from both 1 and 2 *)
END_IF;

(* Range Boundary Check: 0.05 ubar to 1500.0 ubar *)
IF (rBaratron_Pressure_Chamber_1_ubar < 0.05) OR (rBaratron_Pressure_Chamber_1_ubar > 1500.0) THEN
    bSensorHealthy_Baratron_1 := FALSE;
END_IF;
IF (rBaratron_Pressure_Chamber_2_ubar < 0.05) OR (rBaratron_Pressure_Chamber_2_ubar > 1500.0) THEN
    bSensorHealthy_Baratron_2 := FALSE;
END_IF;
IF (rBaratron_Pressure_Chamber_3_ubar < 0.05) OR (rBaratron_Pressure_Chamber_3_ubar > 1500.0) THEN
    bSensorHealthy_Baratron_3 := FALSE;
END_IF;

(* Determine Degradation State and Calculate Voted Output *)
IF bSensorHealthy_Baratron_1 AND bSensorHealthy_Baratron_2 AND bSensorHealthy_Baratron_3 THEN
    nDegradationState_Baratron := 3; (* Triplex Mode: True Median Voting *)
    IF (rBaratron_Pressure_Chamber_1_ubar >= rBaratron_Pressure_Chamber_2_ubar AND rBaratron_Pressure_Chamber_1_ubar <= rBaratron_Pressure_Chamber_3_ubar) OR
       (rBaratron_Pressure_Chamber_1_ubar <= rBaratron_Pressure_Chamber_2_ubar AND rBaratron_Pressure_Chamber_1_ubar >= rBaratron_Pressure_Chamber_3_ubar) THEN
        rPressure_Baratron_Voted_ubar := rBaratron_Pressure_Chamber_1_ubar;
    ELSIF (rBaratron_Pressure_Chamber_2_ubar >= rBaratron_Pressure_Chamber_1_ubar AND rBaratron_Pressure_Chamber_2_ubar <= rBaratron_Pressure_Chamber_3_ubar) OR
          (rBaratron_Pressure_Chamber_2_ubar <= rBaratron_Pressure_Chamber_1_ubar AND rBaratron_Pressure_Chamber_2_ubar >= rBaratron_Pressure_Chamber_3_ubar) THEN
        rPressure_Baratron_Voted_ubar := rBaratron_Pressure_Chamber_2_ubar;
    ELSE
        rPressure_Baratron_Voted_ubar := rBaratron_Pressure_Chamber_3_ubar;
    END_IF;
ELSIF bSensorHealthy_Baratron_1 AND bSensorHealthy_Baratron_2 THEN
    nDegradationState_Baratron := 2; (* Duplex Mode: Average of 1 and 2 *)
    rPressure_Baratron_Voted_ubar := (rBaratron_Pressure_Chamber_1_ubar + rBaratron_Pressure_Chamber_2_ubar) * 0.5;
    bDiscrepancy_Baratron_Latched := TRUE;
ELSIF bSensorHealthy_Baratron_2 AND bSensorHealthy_Baratron_3 THEN
    nDegradationState_Baratron := 2; (* Duplex Mode: Average of 2 and 3 *)
    rPressure_Baratron_Voted_ubar := (rBaratron_Pressure_Chamber_2_ubar + rBaratron_Pressure_Chamber_3_ubar) * 0.5;
    bDiscrepancy_Baratron_Latched := TRUE;
ELSIF bSensorHealthy_Baratron_3 AND bSensorHealthy_Baratron_1 THEN
    nDegradationState_Baratron := 2; (* Duplex Mode: Average of 3 and 1 *)
    rPressure_Baratron_Voted_ubar := (rBaratron_Pressure_Chamber_3_ubar + rBaratron_Pressure_Chamber_1_ubar) * 0.5;
    bDiscrepancy_Baratron_Latched := TRUE;
ELSIF bSensorHealthy_Baratron_1 THEN
    nDegradationState_Baratron := 1; (* Simplex Mode: Channel 1 Passthrough *)
    rPressure_Baratron_Voted_ubar := rBaratron_Pressure_Chamber_1_ubar;
    bDiscrepancy_Baratron_Latched := TRUE;
ELSIF bSensorHealthy_Baratron_2 THEN
    nDegradationState_Baratron := 1; (* Simplex Mode: Channel 2 Passthrough *)
    rPressure_Baratron_Voted_ubar := rBaratron_Pressure_Chamber_2_ubar;
    bDiscrepancy_Baratron_Latched := TRUE;
ELSIF bSensorHealthy_Baratron_3 THEN
    nDegradationState_Baratron := 1; (* Simplex Mode: Channel 3 Passthrough *)
    rPressure_Baratron_Voted_ubar := rBaratron_Pressure_Chamber_3_ubar;
    bDiscrepancy_Baratron_Latched := TRUE;
ELSE
    nDegradationState_Baratron := 0; (* Fail-Safe Trip: All Sensors Faulted *)
    rPressure_Baratron_Voted_ubar := 1000.0; (* Fail-safe elevated pressure trip indication *)
    bDiscrepancy_Baratron_Latched := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1B: BANK 2 — PIRANI THERMAL CONDUCTIVITY VACUUM GAUGES (PT-102A, PT-102B, PT-102C)                      *)
(* Sensitive to gas thermal conductivity: reads ~1.60x higher during water vapor sublimation than Baratron           *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDelta_Pirani_12 := ABS(rPirani_Pressure_Chamber_1_ubar - rPirani_Pressure_Chamber_2_ubar);
rDelta_Pirani_23 := ABS(rPirani_Pressure_Chamber_2_ubar - rPirani_Pressure_Chamber_3_ubar);
rDelta_Pirani_31 := ABS(rPirani_Pressure_Chamber_3_ubar - rPirani_Pressure_Chamber_1_ubar);

(* Discrepancy Timer Accumulation (Tolerance Threshold = 25.0 [ubar], Persisting > 5.0 [s]) *)
IF rDelta_Pirani_12 > 25.0 THEN
    rTimer_Discrep_Pirani_12 := rTimer_Discrep_Pirani_12 + rScanTime_s;
ELSE
    rTimer_Discrep_Pirani_12 := MAX(0.0, rTimer_Discrep_Pirani_12 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_Pirani_23 > 25.0 THEN
    rTimer_Discrep_Pirani_23 := rTimer_Discrep_Pirani_23 + rScanTime_s;
ELSE
    rTimer_Discrep_Pirani_23 := MAX(0.0, rTimer_Discrep_Pirani_23 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_Pirani_31 > 25.0 THEN
    rTimer_Discrep_Pirani_31 := rTimer_Discrep_Pirani_31 + rScanTime_s;
ELSE
    rTimer_Discrep_Pirani_31 := MAX(0.0, rTimer_Discrep_Pirani_31 - (rScanTime_s * 0.5));
END_IF;

(* Fault Isolation Logic *)
bSensorHealthy_Pirani_1 := TRUE;
bSensorHealthy_Pirani_2 := TRUE;
bSensorHealthy_Pirani_3 := TRUE;

IF (rTimer_Discrep_Pirani_12 > 5.0) AND (rTimer_Discrep_Pirani_31 > 5.0) THEN
    bSensorHealthy_Pirani_1 := FALSE;
END_IF;
IF (rTimer_Discrep_Pirani_12 > 5.0) AND (rTimer_Discrep_Pirani_23 > 5.0) THEN
    bSensorHealthy_Pirani_2 := FALSE;
END_IF;
IF (rTimer_Discrep_Pirani_23 > 5.0) AND (rTimer_Discrep_Pirani_31 > 5.0) THEN
    bSensorHealthy_Pirani_3 := FALSE;
END_IF;

(* Range Check: 0.1 ubar to 2500.0 ubar *)
IF (rPirani_Pressure_Chamber_1_ubar < 0.1) OR (rPirani_Pressure_Chamber_1_ubar > 2500.0) THEN
    bSensorHealthy_Pirani_1 := FALSE;
END_IF;
IF (rPirani_Pressure_Chamber_2_ubar < 0.1) OR (rPirani_Pressure_Chamber_2_ubar > 2500.0) THEN
    bSensorHealthy_Pirani_2 := FALSE;
END_IF;
IF (rPirani_Pressure_Chamber_3_ubar < 0.1) OR (rPirani_Pressure_Chamber_3_ubar > 2500.0) THEN
    bSensorHealthy_Pirani_3 := FALSE;
END_IF;

(* Determine Degradation State and Calculate Voted Output *)
IF bSensorHealthy_Pirani_1 AND bSensorHealthy_Pirani_2 AND bSensorHealthy_Pirani_3 THEN
    nDegradationState_Pirani := 3; (* Triplex: Median Voting *)
    IF (rPirani_Pressure_Chamber_1_ubar >= rPirani_Pressure_Chamber_2_ubar AND rPirani_Pressure_Chamber_1_ubar <= rPirani_Pressure_Chamber_3_ubar) OR
       (rPirani_Pressure_Chamber_1_ubar <= rPirani_Pressure_Chamber_2_ubar AND rPirani_Pressure_Chamber_1_ubar >= rPirani_Pressure_Chamber_3_ubar) THEN
        rPressure_Pirani_Voted_ubar := rPirani_Pressure_Chamber_1_ubar;
    ELSIF (rPirani_Pressure_Chamber_2_ubar >= rPirani_Pressure_Chamber_1_ubar AND rPirani_Pressure_Chamber_2_ubar <= rPirani_Pressure_Chamber_3_ubar) OR
          (rPirani_Pressure_Chamber_2_ubar <= rPirani_Pressure_Chamber_1_ubar AND rPirani_Pressure_Chamber_2_ubar >= rPirani_Pressure_Chamber_3_ubar) THEN
        rPressure_Pirani_Voted_ubar := rPirani_Pressure_Chamber_2_ubar;
    ELSE
        rPressure_Pirani_Voted_ubar := rPirani_Pressure_Chamber_3_ubar;
    END_IF;
ELSIF bSensorHealthy_Pirani_1 AND bSensorHealthy_Pirani_2 THEN
    nDegradationState_Pirani := 2; (* Duplex *)
    rPressure_Pirani_Voted_ubar := (rPirani_Pressure_Chamber_1_ubar + rPirani_Pressure_Chamber_2_ubar) * 0.5;
    bDiscrepancy_Pirani_Latched := TRUE;
ELSIF bSensorHealthy_Pirani_2 AND bSensorHealthy_Pirani_3 THEN
    nDegradationState_Pirani := 2; (* Duplex *)
    rPressure_Pirani_Voted_ubar := (rPirani_Pressure_Chamber_2_ubar + rPirani_Pressure_Chamber_3_ubar) * 0.5;
    bDiscrepancy_Pirani_Latched := TRUE;
ELSIF bSensorHealthy_Pirani_3 AND bSensorHealthy_Pirani_1 THEN
    nDegradationState_Pirani := 2; (* Duplex *)
    rPressure_Pirani_Voted_ubar := (rPirani_Pressure_Chamber_3_ubar + rPirani_Pressure_Chamber_1_ubar) * 0.5;
    bDiscrepancy_Pirani_Latched := TRUE;
ELSIF bSensorHealthy_Pirani_1 THEN
    nDegradationState_Pirani := 1; (* Simplex *)
    rPressure_Pirani_Voted_ubar := rPirani_Pressure_Chamber_1_ubar;
    bDiscrepancy_Pirani_Latched := TRUE;
ELSIF bSensorHealthy_Pirani_2 THEN
    nDegradationState_Pirani := 1; (* Simplex *)
    rPressure_Pirani_Voted_ubar := rPirani_Pressure_Chamber_2_ubar;
    bDiscrepancy_Pirani_Latched := TRUE;
ELSIF bSensorHealthy_Pirani_3 THEN
    nDegradationState_Pirani := 1; (* Simplex *)
    rPressure_Pirani_Voted_ubar := rPirani_Pressure_Chamber_3_ubar;
    bDiscrepancy_Pirani_Latched := TRUE;
ELSE
    nDegradationState_Pirani := 0; (* Trip *)
    rPressure_Pirani_Voted_ubar := 1500.0;
    bDiscrepancy_Pirani_Latched := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1C: BANK 3 — 4-WIRE Pt100 VIAL PRODUCT FROZEN CORE TEMPERATURE (TT-101A, TT-101B, TT-101C)              *)
(* Measures critical product sublimation interface temperature [deg C]                                               *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDelta_ProdTemp_12 := ABS(rProduct_Temp_Core_1_degC - rProduct_Temp_Core_2_degC);
rDelta_ProdTemp_23 := ABS(rProduct_Temp_Core_2_degC - rProduct_Temp_Core_3_degC);
rDelta_ProdTemp_31 := ABS(rProduct_Temp_Core_3_degC - rProduct_Temp_Core_1_degC);

(* Discrepancy Timer Accumulation (Tolerance Threshold = 2.0 [deg C], Persisting > 5.0 [s]) *)
IF rDelta_ProdTemp_12 > 2.0 THEN
    rTimer_Discrep_ProdTemp_12 := rTimer_Discrep_ProdTemp_12 + rScanTime_s;
ELSE
    rTimer_Discrep_ProdTemp_12 := MAX(0.0, rTimer_Discrep_ProdTemp_12 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_ProdTemp_23 > 2.0 THEN
    rTimer_Discrep_ProdTemp_23 := rTimer_Discrep_ProdTemp_23 + rScanTime_s;
ELSE
    rTimer_Discrep_ProdTemp_23 := MAX(0.0, rTimer_Discrep_ProdTemp_23 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_ProdTemp_31 > 2.0 THEN
    rTimer_Discrep_ProdTemp_31 := rTimer_Discrep_ProdTemp_31 + rScanTime_s;
ELSE
    rTimer_Discrep_ProdTemp_31 := MAX(0.0, rTimer_Discrep_ProdTemp_31 - (rScanTime_s * 0.5));
END_IF;

(* Fault Isolation Logic *)
bSensorHealthy_ProdTemp_1 := TRUE;
bSensorHealthy_ProdTemp_2 := TRUE;
bSensorHealthy_ProdTemp_3 := TRUE;

IF (rTimer_Discrep_ProdTemp_12 > 5.0) AND (rTimer_Discrep_ProdTemp_31 > 5.0) THEN
    bSensorHealthy_ProdTemp_1 := FALSE;
END_IF;
IF (rTimer_Discrep_ProdTemp_12 > 5.0) AND (rTimer_Discrep_ProdTemp_23 > 5.0) THEN
    bSensorHealthy_ProdTemp_2 := FALSE;
END_IF;
IF (rTimer_Discrep_ProdTemp_23 > 5.0) AND (rTimer_Discrep_ProdTemp_31 > 5.0) THEN
    bSensorHealthy_ProdTemp_3 := FALSE;
END_IF;

(* Range Check: -65.0 C to +60.0 C *)
IF (rProduct_Temp_Core_1_degC < -65.0) OR (rProduct_Temp_Core_1_degC > 60.0) THEN
    bSensorHealthy_ProdTemp_1 := FALSE;
END_IF;
IF (rProduct_Temp_Core_2_degC < -65.0) OR (rProduct_Temp_Core_2_degC > 60.0) THEN
    bSensorHealthy_ProdTemp_2 := FALSE;
END_IF;
IF (rProduct_Temp_Core_3_degC < -65.0) OR (rProduct_Temp_Core_3_degC > 60.0) THEN
    bSensorHealthy_ProdTemp_3 := FALSE;
END_IF;

(* Determine Degradation State and Calculate Voted Output *)
IF bSensorHealthy_ProdTemp_1 AND bSensorHealthy_ProdTemp_2 AND bSensorHealthy_ProdTemp_3 THEN
    nDegradationState_ProdTemp := 3; (* Triplex: Median Voting *)
    IF (rProduct_Temp_Core_1_degC >= rProduct_Temp_Core_2_degC AND rProduct_Temp_Core_1_degC <= rProduct_Temp_Core_3_degC) OR
       (rProduct_Temp_Core_1_degC <= rProduct_Temp_Core_2_degC AND rProduct_Temp_Core_1_degC >= rProduct_Temp_Core_3_degC) THEN
        rProduct_Temp_Core_Voted_degC := rProduct_Temp_Core_1_degC;
    ELSIF (rProduct_Temp_Core_2_degC >= rProduct_Temp_Core_1_degC AND rProduct_Temp_Core_2_degC <= rProduct_Temp_Core_3_degC) OR
          (rProduct_Temp_Core_2_degC <= rProduct_Temp_Core_1_degC AND rProduct_Temp_Core_2_degC >= rProduct_Temp_Core_3_degC) THEN
        rProduct_Temp_Core_Voted_degC := rProduct_Temp_Core_2_degC;
    ELSE
        rProduct_Temp_Core_Voted_degC := rProduct_Temp_Core_3_degC;
    END_IF;
ELSIF bSensorHealthy_ProdTemp_1 AND bSensorHealthy_ProdTemp_2 THEN
    nDegradationState_ProdTemp := 2; (* Duplex *)
    rProduct_Temp_Core_Voted_degC := (rProduct_Temp_Core_1_degC + rProduct_Temp_Core_2_degC) * 0.5;
    bDiscrepancy_ProdTemp_Latched := TRUE;
ELSIF bSensorHealthy_ProdTemp_2 AND bSensorHealthy_ProdTemp_3 THEN
    nDegradationState_ProdTemp := 2; (* Duplex *)
    rProduct_Temp_Core_Voted_degC := (rProduct_Temp_Core_2_degC + rProduct_Temp_Core_3_degC) * 0.5;
    bDiscrepancy_ProdTemp_Latched := TRUE;
ELSIF bSensorHealthy_ProdTemp_3 AND bSensorHealthy_ProdTemp_1 THEN
    nDegradationState_ProdTemp := 2; (* Duplex *)
    rProduct_Temp_Core_Voted_degC := (rProduct_Temp_Core_3_degC + rProduct_Temp_Core_1_degC) * 0.5;
    bDiscrepancy_ProdTemp_Latched := TRUE;
ELSIF bSensorHealthy_ProdTemp_1 THEN
    nDegradationState_ProdTemp := 1; (* Simplex *)
    rProduct_Temp_Core_Voted_degC := rProduct_Temp_Core_1_degC;
    bDiscrepancy_ProdTemp_Latched := TRUE;
ELSIF bSensorHealthy_ProdTemp_2 THEN
    nDegradationState_ProdTemp := 1; (* Simplex *)
    rProduct_Temp_Core_Voted_degC := rProduct_Temp_Core_2_degC;
    bDiscrepancy_ProdTemp_Latched := TRUE;
ELSIF bSensorHealthy_ProdTemp_3 THEN
    nDegradationState_ProdTemp := 1; (* Simplex *)
    rProduct_Temp_Core_Voted_degC := rProduct_Temp_Core_3_degC;
    bDiscrepancy_ProdTemp_Latched := TRUE;
ELSE
    nDegradationState_ProdTemp := 0; (* Trip *)
    rProduct_Temp_Core_Voted_degC := 0.0; (* Trip indication *)
    bDiscrepancy_ProdTemp_Latched := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1D: BANK 4 — SHELF SILICONE THERMAL OIL INLET TEMPERATURE (TT-102A, TT-102B, TT-102C)                   *)
(* Controls circulating silicone oil thermal cascade [deg C]                                                          *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDelta_ShelfTemp_12 := ABS(rShelf_Oil_Temp_Inlet_1_degC - rShelf_Oil_Temp_Inlet_2_degC);
rDelta_ShelfTemp_23 := ABS(rShelf_Oil_Temp_Inlet_2_degC - rShelf_Oil_Temp_Inlet_3_degC);
rDelta_ShelfTemp_31 := ABS(rShelf_Oil_Temp_Inlet_3_degC - rShelf_Oil_Temp_Inlet_1_degC);

(* Discrepancy Timer Accumulation (Tolerance Threshold = 1.5 [deg C], Persisting > 5.0 [s]) *)
IF rDelta_ShelfTemp_12 > 1.5 THEN
    rTimer_Discrep_ShelfTemp_12 := rTimer_Discrep_ShelfTemp_12 + rScanTime_s;
ELSE
    rTimer_Discrep_ShelfTemp_12 := MAX(0.0, rTimer_Discrep_ShelfTemp_12 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_ShelfTemp_23 > 1.5 THEN
    rTimer_Discrep_ShelfTemp_23 := rTimer_Discrep_ShelfTemp_23 + rScanTime_s;
ELSE
    rTimer_Discrep_ShelfTemp_23 := MAX(0.0, rTimer_Discrep_ShelfTemp_23 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_ShelfTemp_31 > 1.5 THEN
    rTimer_Discrep_ShelfTemp_31 := rTimer_Discrep_ShelfTemp_31 + rScanTime_s;
ELSE
    rTimer_Discrep_ShelfTemp_31 := MAX(0.0, rTimer_Discrep_ShelfTemp_31 - (rScanTime_s * 0.5));
END_IF;

(* Fault Isolation Logic *)
bSensorHealthy_ShelfTemp_1 := TRUE;
bSensorHealthy_ShelfTemp_2 := TRUE;
bSensorHealthy_ShelfTemp_3 := TRUE;

IF (rTimer_Discrep_ShelfTemp_12 > 5.0) AND (rTimer_Discrep_ShelfTemp_31 > 5.0) THEN
    bSensorHealthy_ShelfTemp_1 := FALSE;
END_IF;
IF (rTimer_Discrep_ShelfTemp_12 > 5.0) AND (rTimer_Discrep_ShelfTemp_23 > 5.0) THEN
    bSensorHealthy_ShelfTemp_2 := FALSE;
END_IF;
IF (rTimer_Discrep_ShelfTemp_23 > 5.0) AND (rTimer_Discrep_ShelfTemp_31 > 5.0) THEN
    bSensorHealthy_ShelfTemp_3 := FALSE;
END_IF;

(* Range Check: -65.0 C to +90.0 C *)
IF (rShelf_Oil_Temp_Inlet_1_degC < -65.0) OR (rShelf_Oil_Temp_Inlet_1_degC > 90.0) THEN
    bSensorHealthy_ShelfTemp_1 := FALSE;
END_IF;
IF (rShelf_Oil_Temp_Inlet_2_degC < -65.0) OR (rShelf_Oil_Temp_Inlet_2_degC > 90.0) THEN
    bSensorHealthy_ShelfTemp_2 := FALSE;
END_IF;
IF (rShelf_Oil_Temp_Inlet_3_degC < -65.0) OR (rShelf_Oil_Temp_Inlet_3_degC > 90.0) THEN
    bSensorHealthy_ShelfTemp_3 := FALSE;
END_IF;

(* Determine Degradation State and Calculate Voted Output *)
IF bSensorHealthy_ShelfTemp_1 AND bSensorHealthy_ShelfTemp_2 AND bSensorHealthy_ShelfTemp_3 THEN
    nDegradationState_ShelfTemp := 3; (* Triplex *)
    IF (rShelf_Oil_Temp_Inlet_1_degC >= rShelf_Oil_Temp_Inlet_2_degC AND rShelf_Oil_Temp_Inlet_1_degC <= rShelf_Oil_Temp_Inlet_3_degC) OR
       (rShelf_Oil_Temp_Inlet_1_degC <= rShelf_Oil_Temp_Inlet_2_degC AND rShelf_Oil_Temp_Inlet_1_degC >= rShelf_Oil_Temp_Inlet_3_degC) THEN
        rShelf_Oil_Temp_Inlet_Voted_degC := rShelf_Oil_Temp_Inlet_1_degC;
    ELSIF (rShelf_Oil_Temp_Inlet_2_degC >= rShelf_Oil_Temp_Inlet_1_degC AND rShelf_Oil_Temp_Inlet_2_degC <= rShelf_Oil_Temp_Inlet_3_degC) OR
          (rShelf_Oil_Temp_Inlet_2_degC <= rShelf_Oil_Temp_Inlet_1_degC AND rShelf_Oil_Temp_Inlet_2_degC >= rShelf_Oil_Temp_Inlet_3_degC) THEN
        rShelf_Oil_Temp_Inlet_Voted_degC := rShelf_Oil_Temp_Inlet_2_degC;
    ELSE
        rShelf_Oil_Temp_Inlet_Voted_degC := rShelf_Oil_Temp_Inlet_3_degC;
    END_IF;
ELSIF bSensorHealthy_ShelfTemp_1 AND bSensorHealthy_ShelfTemp_2 THEN
    nDegradationState_ShelfTemp := 2; (* Duplex *)
    rShelf_Oil_Temp_Inlet_Voted_degC := (rShelf_Oil_Temp_Inlet_1_degC + rShelf_Oil_Temp_Inlet_2_degC) * 0.5;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
ELSIF bSensorHealthy_ShelfTemp_2 AND bSensorHealthy_ShelfTemp_3 THEN
    nDegradationState_ShelfTemp := 2; (* Duplex *)
    rShelf_Oil_Temp_Inlet_Voted_degC := (rShelf_Oil_Temp_Inlet_2_degC + rShelf_Oil_Temp_Inlet_3_degC) * 0.5;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
ELSIF bSensorHealthy_ShelfTemp_3 AND bSensorHealthy_ShelfTemp_1 THEN
    nDegradationState_ShelfTemp := 2; (* Duplex *)
    rShelf_Oil_Temp_Inlet_Voted_degC := (rShelf_Oil_Temp_Inlet_3_degC + rShelf_Oil_Temp_Inlet_1_degC) * 0.5;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
ELSIF bSensorHealthy_ShelfTemp_1 THEN
    nDegradationState_ShelfTemp := 1; (* Simplex *)
    rShelf_Oil_Temp_Inlet_Voted_degC := rShelf_Oil_Temp_Inlet_1_degC;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
ELSIF bSensorHealthy_ShelfTemp_2 THEN
    nDegradationState_ShelfTemp := 1; (* Simplex *)
    rShelf_Oil_Temp_Inlet_Voted_degC := rShelf_Oil_Temp_Inlet_2_degC;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
ELSIF bSensorHealthy_ShelfTemp_3 THEN
    nDegradationState_ShelfTemp := 1; (* Simplex *)
    rShelf_Oil_Temp_Inlet_Voted_degC := rShelf_Oil_Temp_Inlet_3_degC;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
ELSE
    nDegradationState_ShelfTemp := 0; (* Trip *)
    rShelf_Oil_Temp_Inlet_Voted_degC := 25.0;
    bDiscrepancy_ShelfTemp_Latched := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1E: BANK 5 — ICE CONDENSER REFRIGERATION COIL TEMPERATURE (TT-103A, TT-103B, TT-103C)                    *)
(* Monitors ice trapping cold surface [deg C]                                                                         *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDelta_CondTemp_12 := ABS(rCondenser_Coil_Temp_1_degC - rCondenser_Coil_Temp_2_degC);
rDelta_CondTemp_23 := ABS(rCondenser_Coil_Temp_2_degC - rCondenser_Coil_Temp_3_degC);
rDelta_CondTemp_31 := ABS(rCondenser_Coil_Temp_3_degC - rCondenser_Coil_Temp_1_degC);

(* Discrepancy Timer Accumulation (Tolerance Threshold = 3.0 [deg C], Persisting > 5.0 [s]) *)
IF rDelta_CondTemp_12 > 3.0 THEN
    rTimer_Discrep_CondTemp_12 := rTimer_Discrep_CondTemp_12 + rScanTime_s;
ELSE
    rTimer_Discrep_CondTemp_12 := MAX(0.0, rTimer_Discrep_CondTemp_12 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_CondTemp_23 > 3.0 THEN
    rTimer_Discrep_CondTemp_23 := rTimer_Discrep_CondTemp_23 + rScanTime_s;
ELSE
    rTimer_Discrep_CondTemp_23 := MAX(0.0, rTimer_Discrep_CondTemp_23 - (rScanTime_s * 0.5));
END_IF;

IF rDelta_CondTemp_31 > 3.0 THEN
    rTimer_Discrep_CondTemp_31 := rTimer_Discrep_CondTemp_31 + rScanTime_s;
ELSE
    rTimer_Discrep_CondTemp_31 := MAX(0.0, rTimer_Discrep_CondTemp_31 - (rScanTime_s * 0.5));
END_IF;

(* Fault Isolation Logic *)
bSensorHealthy_CondTemp_1 := TRUE;
bSensorHealthy_CondTemp_2 := TRUE;
bSensorHealthy_CondTemp_3 := TRUE;

IF (rTimer_Discrep_CondTemp_12 > 5.0) AND (rTimer_Discrep_CondTemp_31 > 5.0) THEN
    bSensorHealthy_CondTemp_1 := FALSE;
END_IF;
IF (rTimer_Discrep_CondTemp_12 > 5.0) AND (rTimer_Discrep_CondTemp_23 > 5.0) THEN
    bSensorHealthy_CondTemp_2 := FALSE;
END_IF;
IF (rTimer_Discrep_CondTemp_23 > 5.0) AND (rTimer_Discrep_CondTemp_31 > 5.0) THEN
    bSensorHealthy_CondTemp_3 := FALSE;
END_IF;

(* Range Check: -105.0 C to +40.0 C *)
IF (rCondenser_Coil_Temp_1_degC < -105.0) OR (rCondenser_Coil_Temp_1_degC > 40.0) THEN
    bSensorHealthy_CondTemp_1 := FALSE;
END_IF;
IF (rCondenser_Coil_Temp_2_degC < -105.0) OR (rCondenser_Coil_Temp_2_degC > 40.0) THEN
    bSensorHealthy_CondTemp_2 := FALSE;
END_IF;
IF (rCondenser_Coil_Temp_3_degC < -105.0) OR (rCondenser_Coil_Temp_3_degC > 40.0) THEN
    bSensorHealthy_CondTemp_3 := FALSE;
END_IF;

(* Determine Degradation State and Calculate Voted Output *)
IF bSensorHealthy_CondTemp_1 AND bSensorHealthy_CondTemp_2 AND bSensorHealthy_CondTemp_3 THEN
    nDegradationState_CondTemp := 3; (* Triplex *)
    IF (rCondenser_Coil_Temp_1_degC >= rCondenser_Coil_Temp_2_degC AND rCondenser_Coil_Temp_1_degC <= rCondenser_Coil_Temp_3_degC) OR
       (rCondenser_Coil_Temp_1_degC <= rCondenser_Coil_Temp_2_degC AND rCondenser_Coil_Temp_1_degC >= rCondenser_Coil_Temp_3_degC) THEN
        rCondenser_Temp_Voted_degC := rCondenser_Coil_Temp_1_degC;
    ELSIF (rCondenser_Coil_Temp_2_degC >= rCondenser_Coil_Temp_1_degC AND rCondenser_Coil_Temp_2_degC <= rCondenser_Coil_Temp_3_degC) OR
          (rCondenser_Coil_Temp_2_degC <= rCondenser_Coil_Temp_1_degC AND rCondenser_Coil_Temp_2_degC >= rCondenser_Coil_Temp_3_degC) THEN
        rCondenser_Temp_Voted_degC := rCondenser_Coil_Temp_2_degC;
    ELSE
        rCondenser_Temp_Voted_degC := rCondenser_Coil_Temp_3_degC;
    END_IF;
ELSIF bSensorHealthy_CondTemp_1 AND bSensorHealthy_CondTemp_2 THEN
    nDegradationState_CondTemp := 2; (* Duplex *)
    rCondenser_Temp_Voted_degC := (rCondenser_Coil_Temp_1_degC + rCondenser_Coil_Temp_2_degC) * 0.5;
    bDiscrepancy_CondTemp_Latched := TRUE;
ELSIF bSensorHealthy_CondTemp_2 AND bSensorHealthy_CondTemp_3 THEN
    nDegradationState_CondTemp := 2; (* Duplex *)
    rCondenser_Temp_Voted_degC := (rCondenser_Coil_Temp_2_degC + rCondenser_Coil_Temp_3_degC) * 0.5;
    bDiscrepancy_CondTemp_Latched := TRUE;
ELSIF bSensorHealthy_CondTemp_3 AND bSensorHealthy_CondTemp_1 THEN
    nDegradationState_CondTemp := 2; (* Duplex *)
    rCondenser_Temp_Voted_degC := (rCondenser_Coil_Temp_3_degC + rCondenser_Coil_Temp_1_degC) * 0.5;
    bDiscrepancy_CondTemp_Latched := TRUE;
ELSIF bSensorHealthy_CondTemp_1 THEN
    nDegradationState_CondTemp := 1; (* Simplex *)
    rCondenser_Temp_Voted_degC := rCondenser_Coil_Temp_1_degC;
    bDiscrepancy_CondTemp_Latched := TRUE;
ELSIF bSensorHealthy_CondTemp_2 THEN
    nDegradationState_CondTemp := 1; (* Simplex *)
    rCondenser_Temp_Voted_degC := rCondenser_Coil_Temp_2_degC;
    bDiscrepancy_CondTemp_Latched := TRUE;
ELSIF bSensorHealthy_CondTemp_3 THEN
    nDegradationState_CondTemp := 1; (* Simplex *)
    rCondenser_Temp_Voted_degC := rCondenser_Coil_Temp_3_degC;
    bDiscrepancy_CondTemp_Latched := TRUE;
ELSE
    nDegradationState_CondTemp := 0; (* Trip *)
    rCondenser_Temp_Voted_degC := 0.0;
    bDiscrepancy_CondTemp_Latched := TRUE;
END_IF;
"""

if __name__ == "__main__":
    s = get_phase0_1()
    print("Phase 0 and 1 length:", len(s))
