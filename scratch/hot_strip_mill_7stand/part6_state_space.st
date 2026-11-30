(* =================================================================================================== *)
(* PHASE 5: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (14x14 DISCRETE SYSTEM)             *)
(* x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k], Luenberger Innovation State Correction            *)
(* =================================================================================================== *)

(* Step 1: Populate Measured Process Deviation Vector y_meas[1..14] *)
y_output_meas[1] := fF1_CalculatedExitThick_h - 24.000; (* Stand F1 Thickness Deviation [mm] *)
y_output_meas[2] := fF2_CalculatedExitThick_h - 15.500; (* Stand F2 Thickness Deviation [mm] *)
y_output_meas[3] := fF3_CalculatedExitThick_h - 9.800; (* Stand F3 Thickness Deviation [mm] *)
y_output_meas[4] := fF4_CalculatedExitThick_h - 6.200; (* Stand F4 Thickness Deviation [mm] *)
y_output_meas[5] := fF5_CalculatedExitThick_h - 4.100; (* Stand F5 Thickness Deviation [mm] *)
y_output_meas[6] := fF6_CalculatedExitThick_h - 3.000; (* Stand F6 Thickness Deviation [mm] *)
y_output_meas[7] := fF7_CalculatedExitThick_h - 2.500; (* Stand F7 Thickness Deviation [mm] *)
y_output_meas[8] := fL1_EstimatedSpecificTension - fL1_TargetSpecificTension; (* Looper L1 Tension Error [MPa] *)
y_output_meas[9] := fL2_EstimatedSpecificTension - fL2_TargetSpecificTension; (* Looper L2 Tension Error [MPa] *)
y_output_meas[10] := fL3_EstimatedSpecificTension - fL3_TargetSpecificTension; (* Looper L3 Tension Error [MPa] *)
y_output_meas[11] := fL4_EstimatedSpecificTension - fL4_TargetSpecificTension; (* Looper L4 Tension Error [MPa] *)
y_output_meas[12] := fL5_EstimatedSpecificTension - fL5_TargetSpecificTension; (* Looper L5 Tension Error [MPa] *)
y_output_meas[13] := fL6_EstimatedSpecificTension - fL6_TargetSpecificTension; (* Looper L6 Tension Error [MPa] *)
y_output_meas[14] := fExitFinishingTempVoted_degC - fRefFinishingTemp_FDT; (* F7 Exit Delivery Temp Error [deg C] *)

(* Step 2: Populate Active Actuator Control Vector u_control[1..14] *)
u_control[1] := (fF1_CmdRollGapPosition_DS + fF1_CmdRollGapPosition_OS) * 0.5 - fF1_DatumZeroGap_S0;
u_control[2] := (fF2_CmdRollGapPosition_DS + fF2_CmdRollGapPosition_OS) * 0.5 - fF2_DatumZeroGap_S0;
u_control[3] := (fF3_CmdRollGapPosition_DS + fF3_CmdRollGapPosition_OS) * 0.5 - fF3_DatumZeroGap_S0;
u_control[4] := (fF4_CmdRollGapPosition_DS + fF4_CmdRollGapPosition_OS) * 0.5 - fF4_DatumZeroGap_S0;
u_control[5] := (fF5_CmdRollGapPosition_DS + fF5_CmdRollGapPosition_OS) * 0.5 - fF5_DatumZeroGap_S0;
u_control[6] := (fF6_CmdRollGapPosition_DS + fF6_CmdRollGapPosition_OS) * 0.5 - fF6_DatumZeroGap_S0;
u_control[7] := (fF7_CmdRollGapPosition_DS + fF7_CmdRollGapPosition_OS) * 0.5 - fF7_DatumZeroGap_S0;
u_control[8] := fF1_CmdMainMotorSpeedTrim;
u_control[9] := fF2_CmdMainMotorSpeedTrim;
u_control[10] := fF3_CmdMainMotorSpeedTrim;
u_control[11] := fF4_CmdMainMotorSpeedTrim;
u_control[12] := fF5_CmdMainMotorSpeedTrim;
u_control[13] := fF6_CmdMainMotorSpeedTrim;
u_control[14] := fF7_CmdMainMotorSpeedTrim;

(* Step 3: Compute Model Estimated Output y_est = C*x + D*u and Residual Error e = y_meas - y_est *)
y_output_est[1] := (matC_Row1[1] * x_state[1]) + (matD_Row1[1] * u_control[1]);
y_residual_error[1] := y_output_meas[1] - y_output_est[1];
y_output_est[2] := (matC_Row2[2] * x_state[2]) + (matD_Row2[2] * u_control[2]);
y_residual_error[2] := y_output_meas[2] - y_output_est[2];
y_output_est[3] := (matC_Row3[3] * x_state[3]) + (matD_Row3[3] * u_control[3]);
y_residual_error[3] := y_output_meas[3] - y_output_est[3];
y_output_est[4] := (matC_Row4[4] * x_state[4]) + (matD_Row4[4] * u_control[4]);
y_residual_error[4] := y_output_meas[4] - y_output_est[4];
y_output_est[5] := (matC_Row5[5] * x_state[5]) + (matD_Row5[5] * u_control[5]);
y_residual_error[5] := y_output_meas[5] - y_output_est[5];
y_output_est[6] := (matC_Row6[6] * x_state[6]) + (matD_Row6[6] * u_control[6]);
y_residual_error[6] := y_output_meas[6] - y_output_est[6];
y_output_est[7] := (matC_Row7[7] * x_state[7]) + (matD_Row7[7] * u_control[7]);
y_residual_error[7] := y_output_meas[7] - y_output_est[7];
y_output_est[8] := (matC_Row8[8] * x_state[8]);
y_residual_error[8] := y_output_meas[8] - y_output_est[8];
y_output_est[9] := (matC_Row9[9] * x_state[9]);
y_residual_error[9] := y_output_meas[9] - y_output_est[9];
y_output_est[10] := (matC_Row10[10] * x_state[10]);
y_residual_error[10] := y_output_meas[10] - y_output_est[10];
y_output_est[11] := (matC_Row11[11] * x_state[11]);
y_residual_error[11] := y_output_meas[11] - y_output_est[11];
y_output_est[12] := (matC_Row12[12] * x_state[12]);
y_residual_error[12] := y_output_meas[12] - y_output_est[12];
y_output_est[13] := (matC_Row13[13] * x_state[13]);
y_residual_error[13] := y_output_meas[13] - y_output_est[13];
y_output_est[14] := (matC_Row14[14] * x_state[14]);
y_residual_error[14] := y_output_meas[14] - y_output_est[14];

(* Step 4: Luenberger Innovation Observer State Correction: x_hat = x + L*e *)
x_state_hat[1] := x_state[1] + (matL_Row1[1] * y_residual_error[1]) + (matL_Row1[2] * y_residual_error[2]);
x_state_hat[2] := x_state[2] + (matL_Row2[1] * y_residual_error[1]) + (matL_Row2[2] * y_residual_error[2]) + (matL_Row2[3] * y_residual_error[3]);
x_state_hat[3] := x_state[3] + (matL_Row3[2] * y_residual_error[2]) + (matL_Row3[3] * y_residual_error[3]) + (matL_Row3[4] * y_residual_error[4]);
x_state_hat[4] := x_state[4] + (matL_Row4[3] * y_residual_error[3]) + (matL_Row4[4] * y_residual_error[4]) + (matL_Row4[5] * y_residual_error[5]);
x_state_hat[5] := x_state[5] + (matL_Row5[4] * y_residual_error[4]) + (matL_Row5[5] * y_residual_error[5]) + (matL_Row5[6] * y_residual_error[6]);
x_state_hat[6] := x_state[6] + (matL_Row6[5] * y_residual_error[5]) + (matL_Row6[6] * y_residual_error[6]) + (matL_Row6[7] * y_residual_error[7]);
x_state_hat[7] := x_state[7] + (matL_Row7[6] * y_residual_error[6]) + (matL_Row7[7] * y_residual_error[7]) + (matL_Row7[8] * y_residual_error[8]);
x_state_hat[8] := x_state[8] + (matL_Row8[7] * y_residual_error[7]) + (matL_Row8[8] * y_residual_error[8]) + (matL_Row8[9] * y_residual_error[9]);
x_state_hat[9] := x_state[9] + (matL_Row9[8] * y_residual_error[8]) + (matL_Row9[9] * y_residual_error[9]) + (matL_Row9[10] * y_residual_error[10]);
x_state_hat[10] := x_state[10] + (matL_Row10[9] * y_residual_error[9]) + (matL_Row10[10] * y_residual_error[10]) + (matL_Row10[11] * y_residual_error[11]);
x_state_hat[11] := x_state[11] + (matL_Row11[10] * y_residual_error[10]) + (matL_Row11[11] * y_residual_error[11]) + (matL_Row11[12] * y_residual_error[12]);
x_state_hat[12] := x_state[12] + (matL_Row12[11] * y_residual_error[11]) + (matL_Row12[12] * y_residual_error[12]) + (matL_Row12[13] * y_residual_error[13]);
x_state_hat[13] := x_state[13] + (matL_Row13[12] * y_residual_error[12]) + (matL_Row13[13] * y_residual_error[13]) + (matL_Row13[14] * y_residual_error[14]);
x_state_hat[14] := x_state[14] + (matL_Row14[13] * y_residual_error[13]) + (matL_Row14[14] * y_residual_error[14]);

(* Step 5: Discrete State Propagation: x[k+1] = A*x_hat + B*u *)
x_state_next[1] := (matA_Row1[1] * x_state_hat[1]) + (matA_Row1[2] * x_state_hat[2]) + (matA_Row1[8] * x_state_hat[8]) + (matB_Row1[1] * u_control[1]) + (matB_Row1[8] * u_control[8]);
x_state_next[2] := (matA_Row2[1] * x_state_hat[1]) + (matA_Row2[2] * x_state_hat[2]) + (matA_Row2[3] * x_state_hat[3]) + (matA_Row2[9] * x_state_hat[9]) + (matB_Row2[2] * u_control[2]) + (matB_Row2[9] * u_control[9]);
x_state_next[3] := (matA_Row3[2] * x_state_hat[2]) + (matA_Row3[3] * x_state_hat[3]) + (matA_Row3[4] * x_state_hat[4]) + (matA_Row3[10] * x_state_hat[10]) + (matB_Row3[3] * u_control[3]) + (matB_Row3[10] * u_control[10]);
x_state_next[4] := (matA_Row4[3] * x_state_hat[3]) + (matA_Row4[4] * x_state_hat[4]) + (matA_Row4[5] * x_state_hat[5]) + (matA_Row4[11] * x_state_hat[11]) + (matB_Row4[4] * u_control[4]) + (matB_Row4[11] * u_control[11]);
x_state_next[5] := (matA_Row5[4] * x_state_hat[4]) + (matA_Row5[5] * x_state_hat[5]) + (matA_Row5[6] * x_state_hat[6]) + (matA_Row5[12] * x_state_hat[12]) + (matB_Row5[5] * u_control[5]) + (matB_Row5[12] * u_control[12]);
x_state_next[6] := (matA_Row6[5] * x_state_hat[5]) + (matA_Row6[6] * x_state_hat[6]) + (matA_Row6[7] * x_state_hat[7]) + (matA_Row6[13] * x_state_hat[13]) + (matB_Row6[6] * u_control[6]) + (matB_Row6[13] * u_control[13]);
x_state_next[7] := (matA_Row7[6] * x_state_hat[6]) + (matA_Row7[7] * x_state_hat[7]) + (matA_Row7[8] * x_state_hat[8]) + (matA_Row7[14] * x_state_hat[14]) + (matB_Row7[7] * u_control[7]) + (matB_Row7[14] * u_control[14]);
x_state_next[8] := (matA_Row8[1] * x_state_hat[1]) + (matA_Row8[7] * x_state_hat[7]) + (matA_Row8[8] * x_state_hat[8]) + (matA_Row8[9] * x_state_hat[9]) + (matB_Row8[1] * u_control[1]) + (matB_Row8[8] * u_control[8]);
x_state_next[9] := (matA_Row9[2] * x_state_hat[2]) + (matA_Row9[8] * x_state_hat[8]) + (matA_Row9[9] * x_state_hat[9]) + (matA_Row9[10] * x_state_hat[10]) + (matB_Row9[2] * u_control[2]) + (matB_Row9[9] * u_control[9]);
x_state_next[10] := (matA_Row10[3] * x_state_hat[3]) + (matA_Row10[9] * x_state_hat[9]) + (matA_Row10[10] * x_state_hat[10]) + (matA_Row10[11] * x_state_hat[11]) + (matB_Row10[3] * u_control[3]) + (matB_Row10[10] * u_control[10]);
x_state_next[11] := (matA_Row11[4] * x_state_hat[4]) + (matA_Row11[10] * x_state_hat[10]) + (matA_Row11[11] * x_state_hat[11]) + (matA_Row11[12] * x_state_hat[12]) + (matB_Row11[4] * u_control[4]) + (matB_Row11[11] * u_control[11]);
x_state_next[12] := (matA_Row12[5] * x_state_hat[5]) + (matA_Row12[11] * x_state_hat[11]) + (matA_Row12[12] * x_state_hat[12]) + (matA_Row12[13] * x_state_hat[13]) + (matB_Row12[5] * u_control[5]) + (matB_Row12[12] * u_control[12]);
x_state_next[13] := (matA_Row13[6] * x_state_hat[6]) + (matA_Row13[12] * x_state_hat[12]) + (matA_Row13[13] * x_state_hat[13]) + (matA_Row13[14] * x_state_hat[14]) + (matB_Row13[6] * u_control[6]) + (matB_Row13[13] * u_control[13]);
x_state_next[14] := (matA_Row14[7] * x_state_hat[7]) + (matA_Row14[13] * x_state_hat[13]) + (matA_Row14[14] * x_state_hat[14]) + (matB_Row14[7] * u_control[7]) + (matB_Row14[14] * u_control[14]);

(* Step 6: Commit Propagated States for Next Discrete Scan *)
x_state[1] := x_state_next[1];
x_state[2] := x_state_next[2];
x_state[3] := x_state_next[3];
x_state[4] := x_state_next[4];
x_state[5] := x_state_next[5];
x_state[6] := x_state_next[6];
x_state[7] := x_state_next[7];
x_state[8] := x_state_next[8];
x_state[9] := x_state_next[9];
x_state[10] := x_state_next[10];
x_state[11] := x_state_next[11];
x_state[12] := x_state_next[12];
x_state[13] := x_state_next[13];
x_state[14] := x_state_next[14];

(* Step 7: 7-Stand Tandem Mass Flow Continuity & Volumetric Delivery Rate *)
(* Stand F1 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF1_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF1_WorkRollRadiusNominal / 60000.0) * (1.0 + fF1_ForwardSlipCoeff);
(* Stand F2 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF2_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF2_WorkRollRadiusNominal / 60000.0) * (1.0 + fF2_ForwardSlipCoeff);
(* Stand F3 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF3_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF3_WorkRollRadiusNominal / 60000.0) * (1.0 + fF3_ForwardSlipCoeff);
(* Stand F4 Strip Velocity [m/s] *)
fTempRealCalc1 := (fF4_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF4_WorkRollRadiusNominal / 60000.0) * (1.0 + fF4_ForwardSlipCoeff);
(* Stand F5 Strip Velocity [m/s] *)
fTempRealCalc2 := (fF5_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF5_WorkRollRadiusNominal / 60000.0) * (1.0 + fF5_ForwardSlipCoeff);
(* Stand F6 Strip Velocity [m/s] *)
fTempRealCalc2 := (fF6_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF6_WorkRollRadiusNominal / 60000.0) * (1.0 + fF6_ForwardSlipCoeff);
(* Stand F7 Strip Velocity [m/s] *)
fTempRealCalc2 := (fF7_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF7_WorkRollRadiusNominal / 60000.0) * (1.0 + fF7_ForwardSlipCoeff);
fExitMassFlowRate_m3s := (fTempRealCalc2 * fF7_CalculatedExitThick_h * 0.001 * fRefExitWidth * 0.001);
fMassFlowBalanceDiscrepancy := ABS((fTempRealCalc1 * fF1_CalculatedExitThick_h) - (fTempRealCalc2 * fF7_CalculatedExitThick_h)) * 0.001 * (fRefExitWidth * 0.001);
