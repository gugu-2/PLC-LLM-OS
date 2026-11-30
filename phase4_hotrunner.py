# phase4_hotrunner.py

def get_phase4():
    return """(* === PHASE 4: 96-ZONE HOT RUNNER DYNAMIC THERMAL BALANCING & DECOUPLING === *)

(* ---------------------------------------------------------------------------------------------- *)
(* MOISTURE BAKE-OUT SOFT-START STATE MACHINE & RAMP GENERATOR                                    *)
(* ---------------------------------------------------------------------------------------------- *)
IF bHotRunnerSoftStartActive THEN
    (* Check if all 96 zones have reached bake-out soak temperature threshold (>= 92.0 deg C) *)
    rTempCalc1 := 1000.0;
    FOR i_idx := 1 TO 96 DO
        IF arrActualZoneTemp_degC[i_idx] < rTempCalc1 THEN
            rTempCalc1 := arrActualZoneTemp_degC[i_idx];
        END_IF;
    END_FOR;

    IF rTempCalc1 >= (rSoftStartSoakTemp_degC - 8.0) THEN
        (* Accumulate dwell timer at 100 deg C soak *)
        rSoftStartTimer_s := rSoftStartTimer_s + rDeltaT_Scan_s;
        IF rSoftStartTimer_s >= rSoftStartRequiredDwell_s THEN
            bHotRunnerSoftStartActive := FALSE;
            bHotRunnerSoftStartDone := TRUE;
            rSoftStartTimer_s := 0.0;
        END_IF;
    ELSE
        rSoftStartTimer_s := 0.0;
    END_IF;

    (* Force soft-start temperature setpoints *)
    FOR i_idx := 1 TO 96 DO
        arrZoneTempSP_degC[i_idx] := rSoftStartSoakTemp_degC;
    END_FOR;
    rSprueHeaterTemp_degC := rSoftStartSoakTemp_degC;
    FOR i_idx := 1 TO 4 DO
        arrBridgeManifoldTemp_degC[i_idx] := rSoftStartSoakTemp_degC;
    END_FOR;
    FOR i_idx := 1 TO 16 DO
        arrSubManifoldTemp_degC[i_idx] := rSoftStartSoakTemp_degC;
    END_FOR;
ELSE
    (* Normal Production Heating: Ramp active setpoints towards master target *)
    FOR i_idx := 1 TO 96 DO
        IF arrZoneTempSP_degC[i_idx] < rHotRunnerTempSP_degC THEN
            arrZoneTempSP_degC[i_idx] := arrZoneTempSP_degC[i_idx] + ((rSoftStartRampRate_degCmin / 60.0) * rDeltaT_Scan_s);
            IF arrZoneTempSP_degC[i_idx] > rHotRunnerTempSP_degC THEN
                arrZoneTempSP_degC[i_idx] := rHotRunnerTempSP_degC;
            END_IF;
        ELSIF arrZoneTempSP_degC[i_idx] > rHotRunnerTempSP_degC THEN
            arrZoneTempSP_degC[i_idx] := rHotRunnerTempSP_degC;
        END_IF;
    END_FOR;
END_IF;

(* ---------------------------------------------------------------------------------------------- *)
(* MAIN SPRUE BUSHING & DISTRIBUTION MANIFOLD HEATER CONTROL                                      *)
(* ---------------------------------------------------------------------------------------------- *)
(* Sprue Bushing Proportional-Integral Control *)
rTempCalc1 := rSprueHeaterTempSP_degC - rSprueHeaterTemp_degC; (* Error *)
rSprueHeaterPower_pct := (1.60 * rTempCalc1) + 42.0; (* Feedforward baseline 42% *)
IF rSprueHeaterPower_pct > 100.0 THEN
    rSprueHeaterPower_pct := 100.0;
ELSIF rSprueHeaterPower_pct < 0.0 THEN
    rSprueHeaterPower_pct := 0.0;
END_IF;

(* 4 Bridge Distribution Manifold Blocks Control *)
FOR i_idx := 1 TO 4 DO
    rTempCalc1 := rManifoldTempSP_degC - arrBridgeManifoldTemp_degC[i_idx];
    arrBridgeManifoldPower_pct[i_idx] := (1.75 * rTempCalc1) + 38.0;
    IF arrBridgeManifoldPower_pct[i_idx] > 100.0 THEN
        arrBridgeManifoldPower_pct[i_idx] := 100.0;
    ELSIF arrBridgeManifoldPower_pct[i_idx] < 0.0 THEN
        arrBridgeManifoldPower_pct[i_idx] := 0.0;
    END_IF;
END_FOR;

(* 16 Sub-Manifold Runner Blocks Control *)
FOR i_idx := 1 TO 16 DO
    rTempCalc1 := rManifoldTempSP_degC - arrSubManifoldTemp_degC[i_idx];
    arrSubManifoldPower_pct[i_idx] := (1.80 * rTempCalc1) + 40.0;
    IF arrSubManifoldPower_pct[i_idx] > 100.0 THEN
        arrSubManifoldPower_pct[i_idx] := 100.0;
    ELSIF arrSubManifoldPower_pct[i_idx] < 0.0 THEN
        arrSubManifoldPower_pct[i_idx] := 0.0;
    END_IF;
END_FOR;

(* ---------------------------------------------------------------------------------------------- *)
(* 96 INDIVIDUAL NOZZLE TIP CLOSED-LOOP BALANCING WITH THERMAL DECOUPLING                         *)
(* ---------------------------------------------------------------------------------------------- *)
FOR i_idx := 1 TO 96 DO
    (* 1. Calculate temperature tracking error e(t) = SP - PV *)
    arrZoneTempError_degC[i_idx] := arrZoneTempSP_degC[i_idx] - arrActualZoneTemp_degC[i_idx];

    (* 2. Proportional Term *)
    rTempCalc1 := rHR_Kp * arrZoneTempError_degC[i_idx];

    (* 3. Integral Term with Clamping Anti-Windup *)
    arrZoneIntegral_degC_s[i_idx] := arrZoneIntegral_degC_s[i_idx] + (rHR_Ki * arrZoneTempError_degC[i_idx] * rDeltaT_Scan_s);
    IF arrZoneIntegral_degC_s[i_idx] > rHR_IntegralClampMax THEN
        arrZoneIntegral_degC_s[i_idx] := rHR_IntegralClampMax;
    ELSIF arrZoneIntegral_degC_s[i_idx] < rHR_IntegralClampMin THEN
        arrZoneIntegral_degC_s[i_idx] := rHR_IntegralClampMin;
    END_IF;

    (* 4. Derivative Term with First-Order Low-Pass Noise Filter *)
    rTempCalc2 := (arrZoneTempError_degC[i_idx] - arrZoneTempErrorPrev_degC[i_idx]) / rDeltaT_Scan_s;
    arrZoneDerivFiltered_degC_s[i_idx] := (rHR_FilterCoeff * rTempCalc2) + ((1.0 - rHR_FilterCoeff) * arrZoneDerivFiltered_degC_s[i_idx]);
    arrZoneTempErrorPrev_degC[i_idx] := arrZoneTempError_degC[i_idx];

    rTempCalc3 := rHR_Kd * arrZoneDerivFiltered_degC_s[i_idx];

    (* 5. Raw PID Output Summation *)
    arrZonePIDPower_pct[i_idx] := rTempCalc1 + arrZoneIntegral_degC_s[i_idx] + rTempCalc3;

    (* 6. Thermal Cross-Talk Decoupling Compensation *)
    (* Determine neighboring zone indexes in 96-cavity matrix *)
    IF i_idx = 1 THEN
        j_idx := 96; (* Wrap-around left neighbor *)
    ELSE
        j_idx := i_idx - 1;
    END_IF;

    IF i_idx = 96 THEN
        k_idx := 1;  (* Wrap-around right neighbor *)
    ELSE
        k_idx := i_idx + 1;
    END_IF;

    (* Adjacent Tip Thermal Conduction Delta *)
    rTempCalc4 := (arrActualZoneTemp_degC[j_idx] - arrActualZoneTemp_degC[i_idx]) +
                  (arrActualZoneTemp_degC[k_idx] - arrActualZoneTemp_degC[i_idx]);
    
    (* Cross-coupling feedforward trimming *)
    rTempCalc2 := rHR_CrossCouplingFactor * rTempCalc4;

    (* Sub-manifold parent block conduction coupling *)
    m_idx := ((i_idx - 1) / 6) + 1; (* 16 sub-manifolds for 96 tips *)
    IF m_idx < 1 THEN
        m_idx := 1;
    ELSIF m_idx > 16 THEN
        m_idx := 16;
    END_IF;
    rTempCalc3 := 0.12 * (arrSubManifoldTemp_degC[m_idx] - arrActualZoneTemp_degC[i_idx]);

    (* Subtract cross-talk and parent conduction to decouple zone power *)
    arrZoneDecoupledPower_pct[i_idx] := arrZonePIDPower_pct[i_idx] - rTempCalc2 - rTempCalc3;

    (* 7. Power Saturation & Soft-Start Limits *)
    IF bHotRunnerSoftStartActive THEN
        IF arrZoneDecoupledPower_pct[i_idx] > rSoftStartMaxPower_pct THEN
            arrZoneDecoupledPower_pct[i_idx] := rSoftStartMaxPower_pct;
        ELSIF arrZoneDecoupledPower_pct[i_idx] < 0.0 THEN
            arrZoneDecoupledPower_pct[i_idx] := 0.0;
        END_IF;
    ELSE
        IF arrZoneDecoupledPower_pct[i_idx] > 100.0 THEN
            arrZoneDecoupledPower_pct[i_idx] := 100.0;
        ELSIF arrZoneDecoupledPower_pct[i_idx] < 0.0 THEN
            arrZoneDecoupledPower_pct[i_idx] := 0.0;
        END_IF;
    END_IF;

    arrHeaterDutyCycle_pct[i_idx] := arrZoneDecoupledPower_pct[i_idx];

    (* 8. PET Melt Leakage Detection Anomaly Monitor *)
    (* If current draw is significantly higher than baseline while zone is struggling to heat *)
    IF (arrActualZoneCurrent_A[i_idx] > (1.28 * arrZoneBaselineCurrent_A[i_idx])) AND
       (arrZoneTempError_degC[i_idx] > 4.5) AND
       (NOT bHotRunnerSoftStartActive) THEN
        arrZoneLeakDetectTimer_s[i_idx] := arrZoneLeakDetectTimer_s[i_idx] + rDeltaT_Scan_s;
        IF arrZoneLeakDetectTimer_s[i_idx] >= 15.0 THEN
            bMeltLeakDetected := TRUE;
            arrZoneAlarmBits[i_idx] := TRUE;
            dwAlarmWord1 := dwAlarmWord1 OR 16#01000000; (* Bit 24: Melt Leak Heater Anomaly Trip *)
        END_IF;
    ELSE
        IF arrZoneLeakDetectTimer_s[i_idx] > 0.0 THEN
            arrZoneLeakDetectTimer_s[i_idx] := arrZoneLeakDetectTimer_s[i_idx] - (0.5 * rDeltaT_Scan_s);
            IF arrZoneLeakDetectTimer_s[i_idx] < 0.0 THEN
                arrZoneLeakDetectTimer_s[i_idx] := 0.0;
            END_IF;
        END_IF;
    END_IF;

    (* 9. ISA-18.2 Temperature Deviation Check *)
    IF (arrZoneTempError_degC[i_idx] > rAlarmHR_TempDev_HH_degC) OR
       (arrZoneTempError_degC[i_idx] < rAlarmHR_TempDev_LL_degC) THEN
        arrZoneAlarmBits[i_idx] := TRUE;
        dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* Bit 8: Hot Runner Temp HH Trip *)
    ELSE
        arrZoneAlarmBits[i_idx] := FALSE;
    END_IF;
END_FOR;
"""
