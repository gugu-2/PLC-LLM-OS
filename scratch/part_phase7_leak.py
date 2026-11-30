# scratch/part_phase7_leak.py

def get_phase7():
    return """(* === PHASE 7: SUB-ATMOSPHERIC & DIFFERENTIAL PRESSURE DECAY LEAK TESTING === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* LEAST-SQUARES LINEAR REGRESSION SLOPE (dP/dt) & VOLUMETRIC MASS FLOW CONVERSION                      *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState = STATE_LEAK_DECAY_EVAL) THEN
    (* Control Pneumatic Charge and Vent Valves *)
    bLeakAirCharge_SolCmd := FALSE; (* Isolate Air Pressure Charge Supply Line [bool] *)
    bLeakAirVent_SolCmd   := FALSE; (* Maintain Closed Cavity for Decay Measurement [bool] *)

    (* Sequential Data Sampling into Regression Array Window (30 Continuous Samples) *)
    IF (iLeakSampleCount < 30) AND (rStateStepTime_Sec >= 0.50) THEN
        Leak_PressBuffer[iLeakSampleCount] := rLeakTest_LinePressure;
        Leak_TimeBuffer[iLeakSampleCount]  := rStateStepTime_Sec;
        iLeakSampleCount := iLeakSampleCount + 1;
        IF iLeakSampleCount >= 30 THEN
            bLeakBufferFilled := TRUE;
        END_IF;
    END_IF;

    (* Execute Least-Squares Normal Equations Once Sample Buffer Window is Full *)
    IF bLeakBufferFilled THEN
        rLeak_SumT  := 0.00;
        rLeak_SumP  := 0.00;
        rLeak_SumTT := 0.00;
        rLeak_SumTP := 0.00;

        FOR jIter := 0 TO 29 DO
            rLeak_SumT  := rLeak_SumT  + Leak_TimeBuffer[jIter];
            rLeak_SumP  := rLeak_SumP  + Leak_PressBuffer[jIter];
            rLeak_SumTT := rLeak_SumTT + (Leak_TimeBuffer[jIter] * Leak_TimeBuffer[jIter]);
            rLeak_SumTP := rLeak_SumTP + (Leak_TimeBuffer[jIter] * Leak_PressBuffer[jIter]);
        END_FOR;

        rLeak_Delta := (30.00 * rLeak_SumTT) - (rLeak_SumT * rLeak_SumT);

        IF ABS(rLeak_Delta) > 0.00010 THEN
            rLeak_Slope_dPdT := ((30.00 * rLeak_SumTP) - (rLeak_SumT * rLeak_SumP)) / rLeak_Delta;
        ELSE
            rLeak_Slope_dPdT := 0.00;
        END_IF;

        (* Thermodynamic Ideal Gas Law Reference Temperature Compensation *)
        IF (rOilTemp_Supply > -20.00) AND (rOilTemp_Supply < 150.00) THEN
            rLeak_TempComp_Factor := (293.15) / (rOilTemp_Supply + 273.15);
        ELSE
            rLeak_TempComp_Factor := 1.00;
        END_IF;

        rLeak_CompensatedSlope := ABS(rLeak_Slope_dPdT) * rLeak_TempComp_Factor;

        (* Convert Pressure Loss Slope [bar/s] to Normalized Leakage Volume Flow Rate [sccm] *)
        IF rAmbientPressure > 0.50 THEN
            rEvaluated_CrankLeakRate := (rLeak_CrankcaseVolume_Liters * rLeak_CompensatedSlope * 60.00 * 1000.00) / rAmbientPressure;
        ELSE
            rEvaluated_CrankLeakRate := (rLeak_CrankcaseVolume_Liters * rLeak_CompensatedSlope * 60.00 * 1000.00) / 1.01325;
        END_IF;

        (* Quality Acceptance Evaluation: Class II Acceptance Limit (15.00 sccm) *)
        IF rEvaluated_CrankLeakRate <= rLeak_Limit_Class2 THEN
            bQualityGate_LeakDecayOk := TRUE;
            bLeak_RejectFault        := FALSE;
        ELSIF rEvaluated_CrankLeakRate > rLeak_Limit_Reject THEN
            bQualityGate_LeakDecayOk := FALSE;
            bLeak_RejectFault        := TRUE;
        ELSE
            bQualityGate_LeakDecayOk := FALSE;
            bLeak_RejectFault        := TRUE;
        END_IF;
    END_IF;
ELSE
    iLeakSampleCount  := 0;
    bLeakBufferFilled := FALSE;
END_IF;
"""
