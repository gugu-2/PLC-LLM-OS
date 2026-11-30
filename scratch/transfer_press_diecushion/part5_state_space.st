(* ============================================================================================== *)
(* PHASE 4: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE OBSERVER & ESTIMATOR       *)
(* Explicit Discrete State Propagation:                                                          *)
(*   y[k]   = C * x[k] + D * u[k]                                                                *)
(*   e[k]   = z[k] - y[k]                                                                        *)
(*   x[k+1] = A * x[k] + B * u[k] + K * e[k]                                                     *)
(* ============================================================================================== *)

(* --- 4.1 Assemble Active Input Control Vector U (8x1) --- *)
r_InputVector_U[1] := r_SlideServoValveCommand_LF + r_TiltComp_Trim_LF + r_ControlVector_U_Opt[1];
r_InputVector_U[2] := r_SlideServoValveCommand_RF + r_TiltComp_Trim_RF + r_ControlVector_U_Opt[2];
r_InputVector_U[3] := r_SlideServoValveCommand_LR + r_TiltComp_Trim_LR + r_ControlVector_U_Opt[3];
r_InputVector_U[4] := r_SlideServoValveCommand_RR + r_TiltComp_Trim_RR + r_ControlVector_U_Opt[4];
r_InputVector_U[5] := ((r_CushionServoValveCommand_P1 + r_CushionServoValveCommand_P2 + r_CushionServoValveCommand_P3 + r_CushionServoValveCommand_P4 +
                       r_CushionServoValveCommand_P5 + r_CushionServoValveCommand_P6 + r_CushionServoValveCommand_P7 + r_CushionServoValveCommand_P8) * 0.125) + r_ControlVector_U_Opt[5];
r_InputVector_U[6] := ((r_SlideTiltAngle_Roll_X + r_SlideTiltAngle_Pitch_Y) * 2.50) + r_ControlVector_U_Opt[6];
r_InputVector_U[7] := (r_TransferTrackingError_X * 0.45) + r_ControlVector_U_Opt[7];
r_InputVector_U[8] := ((r_HydraulicOilTemperature - 45.0) * 2.20) + r_ControlVector_U_Opt[8];

IF r_InputVector_U[1] < r_ActuatorLowerSaturation_UMin[1] THEN
    r_InputVector_U[1] := r_ActuatorLowerSaturation_UMin[1];
ELSIF r_InputVector_U[1] > r_ActuatorUpperSaturation_UMax[1] THEN
    r_InputVector_U[1] := r_ActuatorUpperSaturation_UMax[1];
END_IF;
IF r_InputVector_U[2] < r_ActuatorLowerSaturation_UMin[2] THEN
    r_InputVector_U[2] := r_ActuatorLowerSaturation_UMin[2];
ELSIF r_InputVector_U[2] > r_ActuatorUpperSaturation_UMax[2] THEN
    r_InputVector_U[2] := r_ActuatorUpperSaturation_UMax[2];
END_IF;
IF r_InputVector_U[3] < r_ActuatorLowerSaturation_UMin[3] THEN
    r_InputVector_U[3] := r_ActuatorLowerSaturation_UMin[3];
ELSIF r_InputVector_U[3] > r_ActuatorUpperSaturation_UMax[3] THEN
    r_InputVector_U[3] := r_ActuatorUpperSaturation_UMax[3];
END_IF;
IF r_InputVector_U[4] < r_ActuatorLowerSaturation_UMin[4] THEN
    r_InputVector_U[4] := r_ActuatorLowerSaturation_UMin[4];
ELSIF r_InputVector_U[4] > r_ActuatorUpperSaturation_UMax[4] THEN
    r_InputVector_U[4] := r_ActuatorUpperSaturation_UMax[4];
END_IF;
IF r_InputVector_U[5] < r_ActuatorLowerSaturation_UMin[5] THEN
    r_InputVector_U[5] := r_ActuatorLowerSaturation_UMin[5];
ELSIF r_InputVector_U[5] > r_ActuatorUpperSaturation_UMax[5] THEN
    r_InputVector_U[5] := r_ActuatorUpperSaturation_UMax[5];
END_IF;
IF r_InputVector_U[6] < r_ActuatorLowerSaturation_UMin[6] THEN
    r_InputVector_U[6] := r_ActuatorLowerSaturation_UMin[6];
ELSIF r_InputVector_U[6] > r_ActuatorUpperSaturation_UMax[6] THEN
    r_InputVector_U[6] := r_ActuatorUpperSaturation_UMax[6];
END_IF;
IF r_InputVector_U[7] < r_ActuatorLowerSaturation_UMin[7] THEN
    r_InputVector_U[7] := r_ActuatorLowerSaturation_UMin[7];
ELSIF r_InputVector_U[7] > r_ActuatorUpperSaturation_UMax[7] THEN
    r_InputVector_U[7] := r_ActuatorUpperSaturation_UMax[7];
END_IF;
IF r_InputVector_U[8] < r_ActuatorLowerSaturation_UMin[8] THEN
    r_InputVector_U[8] := r_ActuatorLowerSaturation_UMin[8];
ELSIF r_InputVector_U[8] > r_ActuatorUpperSaturation_UMax[8] THEN
    r_InputVector_U[8] := r_ActuatorUpperSaturation_UMax[8];
END_IF;

(* --- 4.2 Assemble Filtered Plant Measurement Vector Z (8x1) --- *)
r_PlantMeasurement_Z[1] := r_SlideLinearEncoderPos_TMR_ChA - r_RecipeBottomDeadCenter_BDC; (* Position error relative to BDC [mm] *)
r_PlantMeasurement_Z[2] := r_SlideVelocityMeasured; (* Slide velocity [mm/s] *)
r_PlantMeasurement_Z[3] := (r_SlideCylinderPressure_LF + r_SlideCylinderPressure_RF + r_SlideCylinderPressure_LR + r_SlideCylinderPressure_RR) * 0.25; (* Cap pressure [bar] *)
r_PlantMeasurement_Z[4] := r_SlideTiltAngle_Roll_X; (* Roll tilt [mm/m] *)
r_PlantMeasurement_Z[5] := r_SlideTiltAngle_Pitch_Y; (* Pitch tilt [mm/m] *)
r_PlantMeasurement_Z[6] := r_EstimatedCushionTotalForce - r_RecipeCushionHoldForceBase; (* Cushion net force deviation [kN] *)
r_PlantMeasurement_Z[7] := r_TransferTrackingError_X * 0.15; (* Transfer sync error mapped to angle [deg] *)
r_PlantMeasurement_Z[8] := r_HydraulicOilTemperature - 45.0; (* Thermal state deviation [deg C] *)

(* --- 4.3 Compute Estimated Measurement Output Vector Y = C * X + D * U --- *)
r_OutputVector_Y[1] := ((c_OutputMatrix_C[1, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[1, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[1, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[1, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[1, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[1, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[1, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[1, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[1, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[1, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[1, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[1, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[1, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[1, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[1, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[1, 8] * r_InputVector_U[8]));
r_OutputVector_Y[2] := ((c_OutputMatrix_C[2, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[2, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[2, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[2, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[2, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[2, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[2, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[2, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[2, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[2, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[2, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[2, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[2, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[2, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[2, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[2, 8] * r_InputVector_U[8]));
r_OutputVector_Y[3] := ((c_OutputMatrix_C[3, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[3, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[3, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[3, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[3, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[3, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[3, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[3, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[3, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[3, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[3, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[3, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[3, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[3, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[3, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[3, 8] * r_InputVector_U[8]));
r_OutputVector_Y[4] := ((c_OutputMatrix_C[4, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[4, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[4, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[4, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[4, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[4, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[4, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[4, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[4, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[4, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[4, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[4, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[4, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[4, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[4, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[4, 8] * r_InputVector_U[8]));
r_OutputVector_Y[5] := ((c_OutputMatrix_C[5, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[5, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[5, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[5, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[5, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[5, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[5, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[5, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[5, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[5, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[5, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[5, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[5, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[5, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[5, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[5, 8] * r_InputVector_U[8]));
r_OutputVector_Y[6] := ((c_OutputMatrix_C[6, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[6, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[6, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[6, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[6, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[6, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[6, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[6, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[6, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[6, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[6, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[6, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[6, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[6, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[6, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[6, 8] * r_InputVector_U[8]));
r_OutputVector_Y[7] := ((c_OutputMatrix_C[7, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[7, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[7, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[7, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[7, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[7, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[7, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[7, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[7, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[7, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[7, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[7, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[7, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[7, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[7, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[7, 8] * r_InputVector_U[8]));
r_OutputVector_Y[8] := ((c_OutputMatrix_C[8, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[8, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[8, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[8, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[8, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[8, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[8, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[8, 8] * r_StateVector_X[8])) + ((d_Feedthrough_D[8, 1] * r_InputVector_U[1]) + (d_Feedthrough_D[8, 2] * r_InputVector_U[2]) + (d_Feedthrough_D[8, 3] * r_InputVector_U[3]) + (d_Feedthrough_D[8, 4] * r_InputVector_U[4]) + (d_Feedthrough_D[8, 5] * r_InputVector_U[5]) + (d_Feedthrough_D[8, 6] * r_InputVector_U[6]) + (d_Feedthrough_D[8, 7] * r_InputVector_U[7]) + (d_Feedthrough_D[8, 8] * r_InputVector_U[8]));

(* --- 4.4 Compute Kalman Innovation Residual Vector E = Z - Y --- *)
r_InnovationVector_E[1] := r_PlantMeasurement_Z[1] - r_OutputVector_Y[1];
r_InnovationVector_E[2] := r_PlantMeasurement_Z[2] - r_OutputVector_Y[2];
r_InnovationVector_E[3] := r_PlantMeasurement_Z[3] - r_OutputVector_Y[3];
r_InnovationVector_E[4] := r_PlantMeasurement_Z[4] - r_OutputVector_Y[4];
r_InnovationVector_E[5] := r_PlantMeasurement_Z[5] - r_OutputVector_Y[5];
r_InnovationVector_E[6] := r_PlantMeasurement_Z[6] - r_OutputVector_Y[6];
r_InnovationVector_E[7] := r_PlantMeasurement_Z[7] - r_OutputVector_Y[7];
r_InnovationVector_E[8] := r_PlantMeasurement_Z[8] - r_OutputVector_Y[8];

(* --- 4.5 State Propagation: X_Next = A * X + B * U + K * E --- *)
r_StateVector_X_Next[1] := ((a_StateMatrix_A[1, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[1, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[1, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[1, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[1, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[1, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[1, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[1, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[1, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[1, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[1, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[1, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[1, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[1, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[1, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[1, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[1, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[1, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[1, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[1, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[1, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[1, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[1, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[1, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[2] := ((a_StateMatrix_A[2, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[2, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[2, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[2, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[2, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[2, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[2, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[2, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[2, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[2, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[2, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[2, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[2, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[2, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[2, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[2, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[2, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[2, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[2, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[2, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[2, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[2, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[2, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[2, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[3] := ((a_StateMatrix_A[3, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[3, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[3, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[3, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[3, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[3, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[3, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[3, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[3, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[3, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[3, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[3, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[3, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[3, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[3, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[3, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[3, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[3, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[3, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[3, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[3, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[3, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[3, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[3, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[4] := ((a_StateMatrix_A[4, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[4, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[4, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[4, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[4, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[4, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[4, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[4, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[4, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[4, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[4, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[4, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[4, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[4, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[4, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[4, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[4, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[4, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[4, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[4, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[4, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[4, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[4, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[4, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[5] := ((a_StateMatrix_A[5, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[5, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[5, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[5, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[5, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[5, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[5, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[5, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[5, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[5, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[5, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[5, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[5, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[5, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[5, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[5, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[5, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[5, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[5, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[5, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[5, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[5, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[5, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[5, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[6] := ((a_StateMatrix_A[6, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[6, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[6, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[6, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[6, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[6, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[6, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[6, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[6, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[6, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[6, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[6, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[6, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[6, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[6, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[6, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[6, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[6, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[6, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[6, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[6, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[6, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[6, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[6, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[7] := ((a_StateMatrix_A[7, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[7, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[7, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[7, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[7, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[7, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[7, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[7, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[7, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[7, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[7, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[7, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[7, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[7, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[7, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[7, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[7, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[7, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[7, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[7, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[7, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[7, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[7, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[7, 8] * r_InnovationVector_E[8]));

r_StateVector_X_Next[8] := ((a_StateMatrix_A[8, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[8, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[8, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[8, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[8, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[8, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[8, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[8, 8] * r_StateVector_X[8])) +
                           ((b_InputMatrix_B[8, 1] * r_InputVector_U[1]) + (b_InputMatrix_B[8, 2] * r_InputVector_U[2]) + (b_InputMatrix_B[8, 3] * r_InputVector_U[3]) + (b_InputMatrix_B[8, 4] * r_InputVector_U[4]) + (b_InputMatrix_B[8, 5] * r_InputVector_U[5]) + (b_InputMatrix_B[8, 6] * r_InputVector_U[6]) + (b_InputMatrix_B[8, 7] * r_InputVector_U[7]) + (b_InputMatrix_B[8, 8] * r_InputVector_U[8])) +
                           ((k_KalmanGain_K[8, 1] * r_InnovationVector_E[1]) + (k_KalmanGain_K[8, 2] * r_InnovationVector_E[2]) + (k_KalmanGain_K[8, 3] * r_InnovationVector_E[3]) + (k_KalmanGain_K[8, 4] * r_InnovationVector_E[4]) + (k_KalmanGain_K[8, 5] * r_InnovationVector_E[5]) + (k_KalmanGain_K[8, 6] * r_InnovationVector_E[6]) + (k_KalmanGain_K[8, 7] * r_InnovationVector_E[7]) + (k_KalmanGain_K[8, 8] * r_InnovationVector_E[8]));

(* --- 4.6 State Vector Update & Numerical Anti-Divergence Bound Protection --- *)
IF ABS(r_StateVector_X_Next[1]) > 100000.0 THEN
    r_StateVector_X[1] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[1] := r_StateVector_X_Next[1];
END_IF;
IF ABS(r_StateVector_X_Next[2]) > 100000.0 THEN
    r_StateVector_X[2] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[2] := r_StateVector_X_Next[2];
END_IF;
IF ABS(r_StateVector_X_Next[3]) > 100000.0 THEN
    r_StateVector_X[3] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[3] := r_StateVector_X_Next[3];
END_IF;
IF ABS(r_StateVector_X_Next[4]) > 100000.0 THEN
    r_StateVector_X[4] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[4] := r_StateVector_X_Next[4];
END_IF;
IF ABS(r_StateVector_X_Next[5]) > 100000.0 THEN
    r_StateVector_X[5] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[5] := r_StateVector_X_Next[5];
END_IF;
IF ABS(r_StateVector_X_Next[6]) > 100000.0 THEN
    r_StateVector_X[6] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[6] := r_StateVector_X_Next[6];
END_IF;
IF ABS(r_StateVector_X_Next[7]) > 100000.0 THEN
    r_StateVector_X[7] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[7] := r_StateVector_X_Next[7];
END_IF;
IF ABS(r_StateVector_X_Next[8]) > 100000.0 THEN
    r_StateVector_X[8] := 0.0; (* Numerical reset if diverged *)
ELSE
    r_StateVector_X[8] := r_StateVector_X_Next[8];
END_IF;

(* --- 4.7 Cyber-Physical Derived Kinetic & Stamping Energy --- *)
(* Ram mass M = 120,000 kg (120 metric tons). Kinetic Energy: Ek = 0.5 * M * v^2 [kJ] *)
r_TempScalar_D := r_SlideVelocityMeasured * 0.001; (* Convert [mm/s] to [m/s] *)
r_EstimatedRamKineticEnergy := 0.50 * 120000.0 * (r_TempScalar_D * r_TempScalar_D) * 0.001; (* [kJ] *)

(* Forming work per stroke integration [kJ] *)
IF (r_EstimatedPressTotalTonnage > 500.0) AND (r_SlideVelocityMeasured < 0.0) THEN
    r_EstimatedFormingWorkPerStroke := r_EstimatedFormingWorkPerStroke + (r_EstimatedPressTotalTonnage * ABS(r_SlideVelocityMeasured) * 0.001 * r_TaskScanTime_DeltaT);
END_IF;
IF (r_PressCrankVirtualAngle < 15.0) THEN
    r_EstimatedFormingWorkPerStroke := 0.0; (* Reset at TDC *)
END_IF;

