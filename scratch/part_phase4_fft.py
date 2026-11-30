# scratch/part_phase4_fft.py

def get_phase4():
    return """(* === PHASE 4: CRANKSHAFT TORSIONAL VIBRATION SPECTRAL ORDER ANALYSIS (FFT / DFT) === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* SYNCHRONOUS CRANK-ANGLE TIME-SERIES INGESTION INTO 64-POINT CIRCULAR BUFFER                         *)
(* ---------------------------------------------------------------------------------------------------- *)
SampleBuffer_Vib[iVibSampleIndex] := rVoted_DamperVibration;
iVibSampleIndex := iVibSampleIndex + 1;
IF iVibSampleIndex >= 64 THEN
    iVibSampleIndex := 0;
    bVibBufferFull := TRUE;
END_IF;

(* Execute Discrete Fourier Transform Order Extraction When Motoring at Target Test Speed *)
IF (iFSM_CurrentState = STATE_TORSIONAL_VIBRATION_FFT) AND bVibBufferFull THEN
    rOrder_Max_Peak := 0.00;
    iOrder_Max_Index := 0;

    FOR kIter := 0 TO 7 DO
        Order_Real[kIter] := 0.00;
        Order_Imag[kIter] := 0.00;

        (* Unrolled Harmonic Basis Dot-Product Accumulation Across 64 Sample Points *)
        FOR jIter := 0 TO 63 DO
            Order_Real[kIter] := Order_Real[kIter] + (SampleBuffer_Vib[jIter] * Fourier_Cos[kIter, jIter]);
            Order_Imag[kIter] := Order_Imag[kIter] + (SampleBuffer_Vib[jIter] * Fourier_Sin[kIter, jIter]);
        END_FOR;

        (* Discrete Fourier Transform Normalization: Scaling Factor 2.0 / N (N = 64) *)
        Order_Real[kIter] := Order_Real[kIter] * 0.03125;
        Order_Imag[kIter] := Order_Imag[kIter] * 0.03125;

        (* Vector Magnitude Calculation: Mag = SQRT(Real^2 + Imag^2) *)
        Order_Magnitude[kIter] := SQRT((Order_Real[kIter] * Order_Real[kIter]) + (Order_Imag[kIter] * Order_Imag[kIter]));

        (* Track Dominant Harmonic Spectral Peak *)
        IF Order_Magnitude[kIter] > rOrder_Max_Peak THEN
            rOrder_Max_Peak  := Order_Magnitude[kIter];
            iOrder_Max_Index := kIter;
        END_IF;

        (* Diagnostic Defect Threshold Exceedance Classification *)
        IF Order_Magnitude[kIter] > Order_Thresholds[kIter] THEN
            Order_DefectFlags[kIter] := TRUE;
        ELSE
            Order_DefectFlags[kIter] := FALSE;
        END_IF;
    END_FOR;

    (* Consolidated Vibration Quality Gate Certification Flag *)
    IF NOT Order_DefectFlags[0] AND NOT Order_DefectFlags[1] AND NOT Order_DefectFlags[2] AND NOT Order_DefectFlags[3]
       AND NOT Order_DefectFlags[4] AND NOT Order_DefectFlags[5] AND NOT Order_DefectFlags[6] AND NOT Order_DefectFlags[7] THEN
        bQualityGate_VibrationFFTOk := TRUE;
    ELSE
        bQualityGate_VibrationFFTOk := FALSE;
    END_IF;
END_IF;
"""
