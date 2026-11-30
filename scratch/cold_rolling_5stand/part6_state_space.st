(* ============================================================================================== *)
(* PHASE 5: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE SYSTEM PROPAGATION           *)
(* Computes unrolled state propagation x[k+1] = A*x[k] + B*u[k], output synthesis y[k] = C*x[k]   *)
(* Kalman observer innovation injection x_corr = x + L*(y_meas - y_est), and stability bounding.  *)
(* ============================================================================================== *)

(* --- 5.1 Ingestion of Physical Measurements into State Vector x[k] --- *)
r_StateVector_X[1] := r_BISRA_EstimatedThickness_H[1] - (i_rTargetExitThickness * 2.35); (* Stand 1 gauge error [um] *)
r_StateVector_X[2] := o_rExitThickness_Voted - i_rTargetExitThickness;                 (* Stand 5 gauge error [um] *)
r_StateVector_X[3] := i_rInterStandTension_S1S2_Meas - i_rTargetStripTension_S1S2;       (* Tension 1-2 error [kN] *)
r_StateVector_X[4] := o_rTension_S4S5_Voted - i_rTargetStripTension_S4S5;               (* Tension 4-5 error [kN] *)
r_StateVector_X[5] := r_FlatnessParam_Lambda2_Crown;                                   (* 2nd-order crown error [I-units] *)
r_StateVector_X[6] := r_FlatnessParam_Lambda4_Quarter;                                 (* 4th-order quarter error [I-units] *)
r_StateVector_X[7] := r_RollThermalCrownProfile[4];                                    (* Stand 5 WR center thermal crown [um] *)
r_StateVector_X[8] := (r_ForwardSlipFactor[5] * 100.0) - 2.85;                        (* Delivery slip deviation [%] *)

(* --- Ingestion of Actuator Trims into Control Vector u[k] --- *)
r_ControlVector_U[1] := o_rStand1_HAGC_ServoCmd_DS;   (* Stand 1 gap trim [um] *)
r_ControlVector_U[2] := o_rStand5_HAGC_ServoCmd_DS;   (* Stand 5 gap trim [um] *)
r_ControlVector_U[3] := o_rStand1_SpeedTrim_RPM;      (* Stand 1 speed trim [rpm] *)
r_ControlVector_U[4] := o_rStand5_SpeedTrim_RPM;      (* Stand 5 speed trim [rpm] *)
r_ControlVector_U[5] := o_rStand5_WR_BendingCmd_DS;   (* WR bending trim [bar] *)
r_ControlVector_U[6] := o_rStand5_IMR_ShiftCmd;       (* IMR shifting trim [mm] *)
r_ControlVector_U[7] := r_CoolingZoneDutyCycle_PWM[16]; (* Center spray cooling trim [%] *)
r_ControlVector_U[8] := 0.0;                          (* Entry back tension trim [kN] *)

(* --- 5.2 Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] --- *)
(* Row 1: Stand 1 Exit Gauge Deviation [um] *)
r_StateVector_X_Next[1] := 
    ((a_StateMatrix_A[1, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[1, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[1, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[1, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[1, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[1, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[1, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[1, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[1, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[1, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[1, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[1, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[1, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[1, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[1, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[1, 8] * r_ControlVector_U[8]));

(* Row 2: Stand 5 Exit Gauge Deviation [um] *)
r_StateVector_X_Next[2] := 
    ((a_StateMatrix_A[2, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[2, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[2, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[2, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[2, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[2, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[2, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[2, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[2, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[2, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[2, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[2, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[2, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[2, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[2, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[2, 8] * r_ControlVector_U[8]));

(* Row 3: Stand 1-2 Inter-Stand Tension Deviation [kN] *)
r_StateVector_X_Next[3] := 
    ((a_StateMatrix_A[3, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[3, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[3, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[3, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[3, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[3, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[3, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[3, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[3, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[3, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[3, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[3, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[3, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[3, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[3, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[3, 8] * r_ControlVector_U[8]));

(* Row 4: Stand 4-5 Inter-Stand Tension Deviation [kN] *)
r_StateVector_X_Next[4] := 
    ((a_StateMatrix_A[4, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[4, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[4, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[4, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[4, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[4, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[4, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[4, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[4, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[4, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[4, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[4, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[4, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[4, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[4, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[4, 8] * r_ControlVector_U[8]));

(* Row 5: Stand 5 2nd-Order Parabolic Flatness [I-units] *)
r_StateVector_X_Next[5] := 
    ((a_StateMatrix_A[5, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[5, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[5, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[5, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[5, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[5, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[5, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[5, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[5, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[5, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[5, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[5, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[5, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[5, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[5, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[5, 8] * r_ControlVector_U[8]));

(* Row 6: Stand 5 4th-Order Quartic Flatness [I-units] *)
r_StateVector_X_Next[6] := 
    ((a_StateMatrix_A[6, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[6, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[6, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[6, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[6, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[6, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[6, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[6, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[6, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[6, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[6, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[6, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[6, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[6, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[6, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[6, 8] * r_ControlVector_U[8]));

(* Row 7: Stand 5 Work Roll Thermal Crown [um] *)
r_StateVector_X_Next[7] := 
    ((a_StateMatrix_A[7, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[7, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[7, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[7, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[7, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[7, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[7, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[7, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[7, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[7, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[7, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[7, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[7, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[7, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[7, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[7, 8] * r_ControlVector_U[8]));

(* Row 8: Stand 5 Delivery Forward Slip Deviation [%] *)
r_StateVector_X_Next[8] := 
    ((a_StateMatrix_A[8, 1] * r_StateVector_X[1]) + (a_StateMatrix_A[8, 2] * r_StateVector_X[2]) + (a_StateMatrix_A[8, 3] * r_StateVector_X[3]) + (a_StateMatrix_A[8, 4] * r_StateVector_X[4]) + (a_StateMatrix_A[8, 5] * r_StateVector_X[5]) + (a_StateMatrix_A[8, 6] * r_StateVector_X[6]) + (a_StateMatrix_A[8, 7] * r_StateVector_X[7]) + (a_StateMatrix_A[8, 8] * r_StateVector_X[8])) +
    ((b_InputMatrix_B[8, 1] * r_ControlVector_U[1]) + (b_InputMatrix_B[8, 2] * r_ControlVector_U[2]) + (b_InputMatrix_B[8, 3] * r_ControlVector_U[3]) + (b_InputMatrix_B[8, 4] * r_ControlVector_U[4]) + (b_InputMatrix_B[8, 5] * r_ControlVector_U[5]) + (b_InputMatrix_B[8, 6] * r_ControlVector_U[6]) + (b_InputMatrix_B[8, 7] * r_ControlVector_U[7]) + (b_InputMatrix_B[8, 8] * r_ControlVector_U[8]));

(* --- 5.3 Unrolled Output Synthesis: y[k] = C*x[k] + D*u[k] --- *)
(* Output Channel 1 *)
r_OutputVector_Y[1] := 
    ((c_OutputMatrix_C[1, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[1, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[1, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[1, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[1, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[1, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[1, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[1, 8] * r_StateVector_X[8]));

(* Output Channel 2 *)
r_OutputVector_Y[2] := 
    ((c_OutputMatrix_C[2, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[2, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[2, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[2, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[2, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[2, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[2, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[2, 8] * r_StateVector_X[8]));

(* Output Channel 3 *)
r_OutputVector_Y[3] := 
    ((c_OutputMatrix_C[3, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[3, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[3, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[3, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[3, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[3, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[3, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[3, 8] * r_StateVector_X[8]));

(* Output Channel 4 *)
r_OutputVector_Y[4] := 
    ((c_OutputMatrix_C[4, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[4, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[4, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[4, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[4, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[4, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[4, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[4, 8] * r_StateVector_X[8]));

(* Output Channel 5 *)
r_OutputVector_Y[5] := 
    ((c_OutputMatrix_C[5, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[5, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[5, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[5, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[5, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[5, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[5, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[5, 8] * r_StateVector_X[8]));

(* Output Channel 6 *)
r_OutputVector_Y[6] := 
    ((c_OutputMatrix_C[6, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[6, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[6, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[6, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[6, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[6, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[6, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[6, 8] * r_StateVector_X[8]));

(* Output Channel 7 *)
r_OutputVector_Y[7] := 
    ((c_OutputMatrix_C[7, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[7, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[7, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[7, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[7, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[7, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[7, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[7, 8] * r_StateVector_X[8]));

(* Output Channel 8 *)
r_OutputVector_Y[8] := 
    ((c_OutputMatrix_C[8, 1] * r_StateVector_X[1]) + (c_OutputMatrix_C[8, 2] * r_StateVector_X[2]) + (c_OutputMatrix_C[8, 3] * r_StateVector_X[3]) + (c_OutputMatrix_C[8, 4] * r_StateVector_X[4]) + (c_OutputMatrix_C[8, 5] * r_StateVector_X[5]) + (c_OutputMatrix_C[8, 6] * r_StateVector_X[6]) + (c_OutputMatrix_C[8, 7] * r_StateVector_X[7]) + (c_OutputMatrix_C[8, 8] * r_StateVector_X[8]));

(* --- 5.4 Steady-State Kalman Observer Innovation & State Correction --- *)
(* Innovation residual e = y_meas - y_est *)
r_StateEstimationError[1] := r_StateVector_X[1] - r_OutputVector_Y[1];
r_StateEstimationError[2] := r_StateVector_X[2] - r_OutputVector_Y[2];
r_StateEstimationError[3] := r_StateVector_X[3] - r_OutputVector_Y[3];
r_StateEstimationError[4] := r_StateVector_X[4] - r_OutputVector_Y[4];
r_StateEstimationError[5] := r_StateVector_X[5] - r_OutputVector_Y[5];
r_StateEstimationError[6] := r_StateVector_X[6] - r_OutputVector_Y[6];
r_StateEstimationError[7] := r_StateVector_X[7] - r_OutputVector_Y[7];
r_StateEstimationError[8] := r_StateVector_X[8] - r_OutputVector_Y[8];

(* Innovation Correction Injection: x[k+1] = x[k+1] + L * e *)
r_StateVector_X_Next[1] := r_StateVector_X_Next[1] + 
    ((r_KalmanObserverGain_L[1, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[1, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[1, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[1, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[1, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[1, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[1, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[1, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[2] := r_StateVector_X_Next[2] + 
    ((r_KalmanObserverGain_L[2, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[2, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[2, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[2, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[2, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[2, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[2, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[2, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[3] := r_StateVector_X_Next[3] + 
    ((r_KalmanObserverGain_L[3, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[3, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[3, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[3, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[3, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[3, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[3, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[3, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[4] := r_StateVector_X_Next[4] + 
    ((r_KalmanObserverGain_L[4, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[4, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[4, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[4, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[4, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[4, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[4, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[4, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[5] := r_StateVector_X_Next[5] + 
    ((r_KalmanObserverGain_L[5, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[5, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[5, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[5, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[5, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[5, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[5, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[5, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[6] := r_StateVector_X_Next[6] + 
    ((r_KalmanObserverGain_L[6, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[6, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[6, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[6, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[6, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[6, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[6, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[6, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[7] := r_StateVector_X_Next[7] + 
    ((r_KalmanObserverGain_L[7, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[7, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[7, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[7, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[7, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[7, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[7, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[7, 8] * r_StateEstimationError[8]));

r_StateVector_X_Next[8] := r_StateVector_X_Next[8] + 
    ((r_KalmanObserverGain_L[8, 1] * r_StateEstimationError[1]) + (r_KalmanObserverGain_L[8, 2] * r_StateEstimationError[2]) + (r_KalmanObserverGain_L[8, 3] * r_StateEstimationError[3]) + (r_KalmanObserverGain_L[8, 4] * r_StateEstimationError[4]) + (r_KalmanObserverGain_L[8, 5] * r_StateEstimationError[5]) + (r_KalmanObserverGain_L[8, 6] * r_StateEstimationError[6]) + (r_KalmanObserverGain_L[8, 7] * r_StateEstimationError[7]) + (r_KalmanObserverGain_L[8, 8] * r_StateEstimationError[8]));

(* --- 5.5 Physical Plausibility Saturation Clamping on Propagated States --- *)
IF r_StateVector_X_Next[1] < -250.0 THEN
    r_StateVector_X_Next[1] := -250.0;
ELSIF r_StateVector_X_Next[1] > 250.0 THEN
    r_StateVector_X_Next[1] := 250.0;
END_IF;
IF r_StateVector_X_Next[2] < -150.0 THEN
    r_StateVector_X_Next[2] := -150.0;
ELSIF r_StateVector_X_Next[2] > 150.0 THEN
    r_StateVector_X_Next[2] := 150.0;
END_IF;
IF r_StateVector_X_Next[3] < -120.0 THEN
    r_StateVector_X_Next[3] := -120.0;
ELSIF r_StateVector_X_Next[3] > 120.0 THEN
    r_StateVector_X_Next[3] := 120.0;
END_IF;
IF r_StateVector_X_Next[4] < -100.0 THEN
    r_StateVector_X_Next[4] := -100.0;
ELSIF r_StateVector_X_Next[4] > 100.0 THEN
    r_StateVector_X_Next[4] := 100.0;
END_IF;
IF r_StateVector_X_Next[5] < -80.0 THEN
    r_StateVector_X_Next[5] := -80.0;
ELSIF r_StateVector_X_Next[5] > 80.0 THEN
    r_StateVector_X_Next[5] := 80.0;
END_IF;
IF r_StateVector_X_Next[6] < -60.0 THEN
    r_StateVector_X_Next[6] := -60.0;
ELSIF r_StateVector_X_Next[6] > 60.0 THEN
    r_StateVector_X_Next[6] := 60.0;
END_IF;
IF r_StateVector_X_Next[7] < -40.0 THEN
    r_StateVector_X_Next[7] := -40.0;
ELSIF r_StateVector_X_Next[7] > 250.0 THEN
    r_StateVector_X_Next[7] := 250.0;
END_IF;
IF r_StateVector_X_Next[8] < -4.0 THEN
    r_StateVector_X_Next[8] := -4.0;
ELSIF r_StateVector_X_Next[8] > 10.0 THEN
    r_StateVector_X_Next[8] := 10.0;
END_IF;

