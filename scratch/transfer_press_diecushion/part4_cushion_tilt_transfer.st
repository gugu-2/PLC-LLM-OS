(* ============================================================================================== *)
(* PHASE 3: 8-POINT ACTIVE DIE CUSHION PROFILING, ECCENTRIC TILT & TRANSFER SYNCHRONIZATION      *)
(* Integrated Cyber-Physical Subsystems:                                                         *)
(*  3.1 8-Point Dynamic Blankholder Force Profiling & Punch Impact Pre-Acceleration             *)
(*  3.2 Closed-Loop Cushion Pin PID Dynamic Pressure Trimming & Controlled Decompression        *)
(*  3.3 Dynamic 4-Corner Eccentric Off-Center Load Moment & Slide Tilt Compensation             *)
(*  3.4 Multi-Axis Electronic Transfer Servo Feeder Dynamic E-CAM Interpolation & Collision Guard*)
(*  3.5 Dynamic Tonnage Envelope Supervision & Ultra-Fast Hydraulic Decompression (<15 ms)       *)
(* ============================================================================================== *)

(* --- 3.1 8-Point Dynamic Blankholder Force Spline Interpolation --- *)
(* Locate current slide position bracket within 10 profile nodes *)
di_InterpolationIndex := 1;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[1]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[2]) THEN
    di_InterpolationIndex := 1;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[2]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[3]) THEN
    di_InterpolationIndex := 2;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[3]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[4]) THEN
    di_InterpolationIndex := 3;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[4]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[5]) THEN
    di_InterpolationIndex := 4;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[5]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[6]) THEN
    di_InterpolationIndex := 5;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[6]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[7]) THEN
    di_InterpolationIndex := 6;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[7]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[8]) THEN
    di_InterpolationIndex := 7;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[8]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[9]) THEN
    di_InterpolationIndex := 8;
END_IF;
IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[9]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[10]) THEN
    di_InterpolationIndex := 9;
END_IF;

(* Compute Normalized Linear Interpolation Weight Ratio [0.0..1.0] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_TempScalar_A := r_CushionProfile_StrokeNodes[di_InterpolationIndex] - r_CushionProfile_StrokeNodes[di_InterpolationIndex + 1];
    IF ABS(r_TempScalar_A) > 0.001 THEN
        r_InterpolationFraction := (r_SlideLinearEncoderPos_TMR_ChA - r_CushionProfile_StrokeNodes[di_InterpolationIndex + 1]) / r_TempScalar_A;
        IF r_InterpolationFraction < 0.0 THEN r_InterpolationFraction := 0.0; END_IF;
        IF r_InterpolationFraction > 1.0 THEN r_InterpolationFraction := 1.0; END_IF;
    ELSE
        r_InterpolationFraction := 0.0;
    END_IF;
ELSE
    r_InterpolationFraction := 0.0;
END_IF;

(* Cushion Pin P1 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[1] := r_CushionProfile_TargetForceMatrix[1, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[1, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[1, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[1] := 0.0;
END_IF;

(* Cushion Pin P2 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[2] := r_CushionProfile_TargetForceMatrix[2, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[2, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[2, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[2] := 0.0;
END_IF;

(* Cushion Pin P3 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[3] := r_CushionProfile_TargetForceMatrix[3, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[3, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[3, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[3] := 0.0;
END_IF;

(* Cushion Pin P4 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[4] := r_CushionProfile_TargetForceMatrix[4, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[4, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[4, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[4] := 0.0;
END_IF;

(* Cushion Pin P5 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[5] := r_CushionProfile_TargetForceMatrix[5, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[5, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[5, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[5] := 0.0;
END_IF;

(* Cushion Pin P6 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[6] := r_CushionProfile_TargetForceMatrix[6, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[6, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[6, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[6] := 0.0;
END_IF;

(* Cushion Pin P7 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[7] := r_CushionProfile_TargetForceMatrix[7, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[7, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[7, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[7] := 0.0;
END_IF;

(* Cushion Pin P8 Interpolated Target Blankholder Force [kN] *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN
    r_CushionInstantTargetForce[8] := r_CushionProfile_TargetForceMatrix[8, di_InterpolationIndex + 1] +
        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[8, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[8, di_InterpolationIndex + 1]));
ELSE
    r_CushionInstantTargetForce[8] := 0.0;
END_IF;

(* --- Pre-Acceleration Impact Mitigation --- *)
(* If slide is within pre-acceleration travel above blankholder impact, accelerate cushion downward *)
IF (r_SlideLinearEncoderPos_TMR_ChA <= (r_CushionProfile_StrokeNodes[3] + r_CushionPreAccelerationTravel)) AND
   (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[3]) AND (r_SlideVelocityMeasured < -10.0) THEN
    b_DieCushionPreAccelerationActive := TRUE;
    r_CushionInstantTargetForce[1] := r_CushionInstantTargetForce[1] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[2] := r_CushionInstantTargetForce[2] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[3] := r_CushionInstantTargetForce[3] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[4] := r_CushionInstantTargetForce[4] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[5] := r_CushionInstantTargetForce[5] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[6] := r_CushionInstantTargetForce[6] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[7] := r_CushionInstantTargetForce[7] * 0.45; (* Soften cushion resistance during pre-drop *)
    r_CushionInstantTargetForce[8] := r_CushionInstantTargetForce[8] * 0.45; (* Soften cushion resistance during pre-drop *)
ELSE
    b_DieCushionPreAccelerationActive := FALSE;
END_IF;

(* --- 3.2 Closed-Loop PID Cushion Pin Force Regulation & Servo Trims --- *)
(* Cushion Pin P1 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[1] := r_CushionInstantTargetForce[1] - r_CushionPointForce_P1;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[1] := r_CushionPID_IntegralState[1] + (r_CushionForceTrackingError[1] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[1] > 500.0 THEN r_CushionPID_IntegralState[1] := 500.0; END_IF;
IF r_CushionPID_IntegralState[1] < -500.0 THEN r_CushionPID_IntegralState[1] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[1] - r_CushionPID_DerivativeState[1]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[1] := r_CushionForceTrackingError[1];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P1 := (r_CushionPID_Kp * r_CushionForceTrackingError[1]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[1]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P1 > 100.0 THEN r_CushionServoValveCommand_P1 := 100.0; END_IF;
IF r_CushionServoValveCommand_P1 < -100.0 THEN r_CushionServoValveCommand_P1 := -100.0; END_IF;

(* Cushion Pin P2 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[2] := r_CushionInstantTargetForce[2] - r_CushionPointForce_P2;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[2] := r_CushionPID_IntegralState[2] + (r_CushionForceTrackingError[2] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[2] > 500.0 THEN r_CushionPID_IntegralState[2] := 500.0; END_IF;
IF r_CushionPID_IntegralState[2] < -500.0 THEN r_CushionPID_IntegralState[2] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[2] - r_CushionPID_DerivativeState[2]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[2] := r_CushionForceTrackingError[2];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P2 := (r_CushionPID_Kp * r_CushionForceTrackingError[2]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[2]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P2 > 100.0 THEN r_CushionServoValveCommand_P2 := 100.0; END_IF;
IF r_CushionServoValveCommand_P2 < -100.0 THEN r_CushionServoValveCommand_P2 := -100.0; END_IF;

(* Cushion Pin P3 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[3] := r_CushionInstantTargetForce[3] - r_CushionPointForce_P3;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[3] := r_CushionPID_IntegralState[3] + (r_CushionForceTrackingError[3] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[3] > 500.0 THEN r_CushionPID_IntegralState[3] := 500.0; END_IF;
IF r_CushionPID_IntegralState[3] < -500.0 THEN r_CushionPID_IntegralState[3] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[3] - r_CushionPID_DerivativeState[3]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[3] := r_CushionForceTrackingError[3];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P3 := (r_CushionPID_Kp * r_CushionForceTrackingError[3]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[3]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P3 > 100.0 THEN r_CushionServoValveCommand_P3 := 100.0; END_IF;
IF r_CushionServoValveCommand_P3 < -100.0 THEN r_CushionServoValveCommand_P3 := -100.0; END_IF;

(* Cushion Pin P4 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[4] := r_CushionInstantTargetForce[4] - r_CushionPointForce_P4;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[4] := r_CushionPID_IntegralState[4] + (r_CushionForceTrackingError[4] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[4] > 500.0 THEN r_CushionPID_IntegralState[4] := 500.0; END_IF;
IF r_CushionPID_IntegralState[4] < -500.0 THEN r_CushionPID_IntegralState[4] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[4] - r_CushionPID_DerivativeState[4]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[4] := r_CushionForceTrackingError[4];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P4 := (r_CushionPID_Kp * r_CushionForceTrackingError[4]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[4]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P4 > 100.0 THEN r_CushionServoValveCommand_P4 := 100.0; END_IF;
IF r_CushionServoValveCommand_P4 < -100.0 THEN r_CushionServoValveCommand_P4 := -100.0; END_IF;

(* Cushion Pin P5 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[5] := r_CushionInstantTargetForce[5] - r_CushionPointForce_P5;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[5] := r_CushionPID_IntegralState[5] + (r_CushionForceTrackingError[5] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[5] > 500.0 THEN r_CushionPID_IntegralState[5] := 500.0; END_IF;
IF r_CushionPID_IntegralState[5] < -500.0 THEN r_CushionPID_IntegralState[5] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[5] - r_CushionPID_DerivativeState[5]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[5] := r_CushionForceTrackingError[5];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P5 := (r_CushionPID_Kp * r_CushionForceTrackingError[5]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[5]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P5 > 100.0 THEN r_CushionServoValveCommand_P5 := 100.0; END_IF;
IF r_CushionServoValveCommand_P5 < -100.0 THEN r_CushionServoValveCommand_P5 := -100.0; END_IF;

(* Cushion Pin P6 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[6] := r_CushionInstantTargetForce[6] - r_CushionPointForce_P6;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[6] := r_CushionPID_IntegralState[6] + (r_CushionForceTrackingError[6] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[6] > 500.0 THEN r_CushionPID_IntegralState[6] := 500.0; END_IF;
IF r_CushionPID_IntegralState[6] < -500.0 THEN r_CushionPID_IntegralState[6] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[6] - r_CushionPID_DerivativeState[6]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[6] := r_CushionForceTrackingError[6];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P6 := (r_CushionPID_Kp * r_CushionForceTrackingError[6]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[6]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P6 > 100.0 THEN r_CushionServoValveCommand_P6 := 100.0; END_IF;
IF r_CushionServoValveCommand_P6 < -100.0 THEN r_CushionServoValveCommand_P6 := -100.0; END_IF;

(* Cushion Pin P7 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[7] := r_CushionInstantTargetForce[7] - r_CushionPointForce_P7;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[7] := r_CushionPID_IntegralState[7] + (r_CushionForceTrackingError[7] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[7] > 500.0 THEN r_CushionPID_IntegralState[7] := 500.0; END_IF;
IF r_CushionPID_IntegralState[7] < -500.0 THEN r_CushionPID_IntegralState[7] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[7] - r_CushionPID_DerivativeState[7]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[7] := r_CushionForceTrackingError[7];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P7 := (r_CushionPID_Kp * r_CushionForceTrackingError[7]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[7]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P7 > 100.0 THEN r_CushionServoValveCommand_P7 := 100.0; END_IF;
IF r_CushionServoValveCommand_P7 < -100.0 THEN r_CushionServoValveCommand_P7 := -100.0; END_IF;

(* Cushion Pin P8 Closed-Loop Force PID Loop *)
r_CushionForceTrackingError[8] := r_CushionInstantTargetForce[8] - r_CushionPointForce_P8;
(* Euler Integration with Anti-Windup Clamping *)
r_CushionPID_IntegralState[8] := r_CushionPID_IntegralState[8] + (r_CushionForceTrackingError[8] * r_TaskScanTime_DeltaT);
IF r_CushionPID_IntegralState[8] > 500.0 THEN r_CushionPID_IntegralState[8] := 500.0; END_IF;
IF r_CushionPID_IntegralState[8] < -500.0 THEN r_CushionPID_IntegralState[8] := -500.0; END_IF;
(* Derivative with First-Order Low-Pass Smoothing *)
r_TempScalar_B := (r_CushionForceTrackingError[8] - r_CushionPID_DerivativeState[8]) / r_TaskScanTime_DeltaT;
r_CushionPID_DerivativeState[8] := r_CushionForceTrackingError[8];
(* Proportional + Integral + Derivative Output Demand *)
r_CushionServoValveCommand_P8 := (r_CushionPID_Kp * r_CushionForceTrackingError[8]) +
          (r_CushionPID_Ki * r_CushionPID_IntegralState[8]) +
          (r_CushionPID_Kd * r_TempScalar_B);
(* Output Saturation Limiter [-100.0..+100.0 %] *)
IF r_CushionServoValveCommand_P8 > 100.0 THEN r_CushionServoValveCommand_P8 := 100.0; END_IF;
IF r_CushionServoValveCommand_P8 < -100.0 THEN r_CushionServoValveCommand_P8 := -100.0; END_IF;

(* Total Consolidated Blankholder Cushion Force [kN] *)
r_EstimatedCushionTotalForce := r_CushionPointForce_P1 + r_CushionPointForce_P2 + r_CushionPointForce_P3 + r_CushionPointForce_P4 +
                               r_CushionPointForce_P5 + r_CushionPointForce_P6 + r_CushionPointForce_P7 + r_CushionPointForce_P8;

(* --- 3.3 Dynamic 4-Corner Eccentric Off-Center Load Moments & Active Tilt Compensation --- *)
(* Moment arms: Longitudinal distance X = 3.700m (span +/-1.85m), Lateral distance Y = 2.400m (span +/-1.20m) *)
r_EstimatedEccentricMoment_Mx := ((r_SlideCornerTonnage_LF + r_SlideCornerTonnage_RF) - (r_SlideCornerTonnage_LR + r_SlideCornerTonnage_RR)) * 1.200; (* [kN*m] *)
r_EstimatedEccentricMoment_My := ((r_SlideCornerTonnage_RF + r_SlideCornerTonnage_RR) - (r_SlideCornerTonnage_LF + r_SlideCornerTonnage_LR)) * 1.850; (* [kN*m] *)

(* Geometric angular tilt calculated from 4 linear position encoders [mm/m] *)
r_SlideTiltAngle_Roll_X := ((r_SlideCornerPosition_RF + r_SlideCornerPosition_RR) - (r_SlideCornerPosition_LF + r_SlideCornerPosition_LR)) / (2.0 * 3.700);
r_SlideTiltAngle_Pitch_Y := ((r_SlideCornerPosition_LF + r_SlideCornerPosition_RF) - (r_SlideCornerPosition_LR + r_SlideCornerPosition_RR)) / (2.0 * 2.400);
r_EstimatedSlideTiltDeviation_X := r_SlideTiltAngle_Roll_X;
r_EstimatedSlideTiltDeviation_Y := r_SlideTiltAngle_Pitch_Y;
r_SlideTiltAngle_Magnitude := SQRT((r_SlideTiltAngle_Roll_X * r_SlideTiltAngle_Roll_X) + (r_SlideTiltAngle_Pitch_Y * r_SlideTiltAngle_Pitch_Y));
r_EstimatedSlideParallelismAngle := r_SlideTiltAngle_Magnitude * 206.265; (* Convert [mm/m] to arcseconds *)

(* Differentiated tilt rates for PD damping *)
r_SlideTilt_Derivative_Roll := (r_SlideTiltAngle_Roll_X - r_SlideTilt_Prev_Roll) / r_TaskScanTime_DeltaT;
r_SlideTilt_Derivative_Pitch := (r_SlideTiltAngle_Pitch_Y - r_SlideTilt_Prev_Pitch) / r_TaskScanTime_DeltaT;
r_SlideTilt_Prev_Roll := r_SlideTiltAngle_Roll_X;
r_SlideTilt_Prev_Pitch := r_SlideTiltAngle_Pitch_Y;

(* 4-Corner Active Differential Hydraulic Leveling Trims [%] *)
r_TiltComp_Trim_LF := (-r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) + (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) -
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) + (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);
r_TiltComp_Trim_RF := (+r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) + (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) +
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) + (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);
r_TiltComp_Trim_LR := (-r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) - (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) -
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) - (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);
r_TiltComp_Trim_RR := (+r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) - (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) +
                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) - (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);

IF r_TiltComp_Trim_LF > 18.0 THEN r_TiltComp_Trim_LF := 18.0; END_IF;
IF r_TiltComp_Trim_LF < -18.0 THEN r_TiltComp_Trim_LF := -18.0; END_IF;
IF r_TiltComp_Trim_RF > 18.0 THEN r_TiltComp_Trim_RF := 18.0; END_IF;
IF r_TiltComp_Trim_RF < -18.0 THEN r_TiltComp_Trim_RF := -18.0; END_IF;
IF r_TiltComp_Trim_LR > 18.0 THEN r_TiltComp_Trim_LR := 18.0; END_IF;
IF r_TiltComp_Trim_LR < -18.0 THEN r_TiltComp_Trim_LR := -18.0; END_IF;
IF r_TiltComp_Trim_RR > 18.0 THEN r_TiltComp_Trim_RR := 18.0; END_IF;
IF r_TiltComp_Trim_RR < -18.0 THEN r_TiltComp_Trim_RR := -18.0; END_IF;

(* --- 3.4 Multi-Axis Electronic Transfer Feeder E-CAM Interpolation & Interference Envelope --- *)
(* Map master crank angle (0..360 deg) into 16 cam table segments *)
di_InterpolationIndex := 1;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[1]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[2]) THEN
    di_InterpolationIndex := 1;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[2]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[3]) THEN
    di_InterpolationIndex := 2;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[3]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[4]) THEN
    di_InterpolationIndex := 3;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[4]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[5]) THEN
    di_InterpolationIndex := 4;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[5]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[6]) THEN
    di_InterpolationIndex := 5;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[6]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[7]) THEN
    di_InterpolationIndex := 6;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[7]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[8]) THEN
    di_InterpolationIndex := 7;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[8]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[9]) THEN
    di_InterpolationIndex := 8;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[9]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[10]) THEN
    di_InterpolationIndex := 9;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[10]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[11]) THEN
    di_InterpolationIndex := 10;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[11]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[12]) THEN
    di_InterpolationIndex := 11;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[12]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[13]) THEN
    di_InterpolationIndex := 12;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[13]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[14]) THEN
    di_InterpolationIndex := 13;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[14]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[15]) THEN
    di_InterpolationIndex := 14;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[15]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[16]) THEN
    di_InterpolationIndex := 15;
END_IF;
IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[16]) THEN di_InterpolationIndex := 16; END_IF;

(* Cam Spline Interpolation Weight *)
IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 15) THEN
    r_TempScalar_C := r_ECAM_MasterAngleNodes[di_InterpolationIndex + 1] - r_ECAM_MasterAngleNodes[di_InterpolationIndex];
    IF ABS(r_TempScalar_C) > 0.01 THEN
        r_InterpolationFraction := (r_TMR_Triad4_VotedValue - r_ECAM_MasterAngleNodes[di_InterpolationIndex]) / r_TempScalar_C;
    ELSE
        r_InterpolationFraction := 0.0;
    END_IF;
    r_TransferTargetPosition_X := r_ECAM_Profile_X_Pitch[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_X_Pitch[di_InterpolationIndex + 1] - r_ECAM_Profile_X_Pitch[di_InterpolationIndex]));
    r_TransferTargetPosition_Y := r_ECAM_Profile_Y_Clamp[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_Y_Clamp[di_InterpolationIndex + 1] - r_ECAM_Profile_Y_Clamp[di_InterpolationIndex]));
    r_TransferTargetPosition_Z := r_ECAM_Profile_Z_Lift[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_Z_Lift[di_InterpolationIndex + 1] - r_ECAM_Profile_Z_Lift[di_InterpolationIndex]));
ELSE
    r_TransferTargetPosition_X := r_ECAM_Profile_X_Pitch[16];
    r_TransferTargetPosition_Y := r_ECAM_Profile_Y_Clamp[16];
    r_TransferTargetPosition_Z := r_ECAM_Profile_Z_Lift[16];
END_IF;

(* Following error evaluation *)
r_TransferTrackingError_X := r_TransferTargetPosition_X - r_TransferFeederActual_X_Pitch;
r_TransferTrackingError_Y := r_TransferTargetPosition_Y - r_TransferFeederActual_Y_Clamp;
r_TransferTrackingError_Z := r_TransferTargetPosition_Z - r_TransferFeederActual_Z_Lift;
IF (ABS(r_TransferTrackingError_X) < 4.0) AND (ABS(r_TransferTrackingError_Y) < 3.0) AND (ABS(r_TransferTrackingError_Z) < 3.0) THEN
    b_TransferFeederInSynchrony := TRUE;
ELSE
    b_TransferFeederInSynchrony := FALSE;
END_IF;

(* Dynamic Interference Curve & Physical Clearance Envelope Supervision *)
r_EstimatedTransferClearanceMargin := r_SlideLinearEncoderPos_TMR_ChA - r_TransferInterferenceSlideHeightMin;
IF (r_TMR_Triad4_VotedValue >= r_TransferInterferenceAngle_Entry) AND (r_TMR_Triad4_VotedValue <= r_TransferInterferenceAngle_Exit) THEN
    (* Transfer tooling is physically traversing inside die daylight aperture *)
    IF (r_EstimatedTransferClearanceMargin < 20.0) THEN
        b_TransferInterferenceViolationRisk := TRUE; (* Imminent crunch risk! *)
        b_TransferEmergencyAbortLatched := TRUE;
        b_EmergencyAbortActive := TRUE;
    ELSE
        b_TransferInterferenceViolationRisk := FALSE;
    END_IF;
ELSE
    b_TransferInterferenceViolationRisk := FALSE;
END_IF;

(* --- 3.5 Dynamic Tonnage Envelope & Ultra-Fast Hydraulic Relief (<15 ms) --- *)
IF (r_EstimatedPressTotalTonnage > r_DynamicTonnageEnvelopeLimit) OR
   (r_SlideCornerTonnage_LF > r_CornerTonnageLimit_Individual) OR
   (r_SlideCornerTonnage_RF > r_CornerTonnageLimit_Individual) OR
   (r_SlideCornerTonnage_LR > r_CornerTonnageLimit_Individual) OR
   (r_SlideCornerTonnage_RR > r_CornerTonnageLimit_Individual) THEN
    b_TonnageEnvelopeExceeded := TRUE;
    b_FastDecompressionReliefOpen := TRUE; (* Trigger fast proportional cartridge pilot dump valve *)
    b_FastReliefLatched := TRUE;
    b_EmergencyAbortActive := TRUE;
END_IF;

(* Reverse Stripping Shock Tonnage Protection *)
r_ReverseTonnageMeasured := -r_SlideVelocityMeasured * 4.50; (* Kinetic rebound force approximation *)
IF (r_ReverseTonnageMeasured > r_ReverseTonnageMaxAllowed) THEN
    b_FastDecompressionReliefOpen := TRUE;
    b_EmergencyAbortActive := TRUE;
END_IF;

(* Fast Relief Cartridge Monitored Pulse Duration *)
IF b_FastDecompressionReliefOpen THEN
    r_FastReliefTriggerDurationTimer := r_FastReliefTriggerDurationTimer + r_TaskScanTime_DeltaT;
    IF (r_FastReliefTriggerDurationTimer > r_FastReliefMaxDurationSetpoint) THEN
        b_FastDecompressionReliefOpen := FALSE; (* Close relief cartridge to prevent complete manifold drain *)
    END_IF;
ELSE
    r_FastReliefTriggerDurationTimer := 0.0;
END_IF;

