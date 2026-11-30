(* =================================================================================================== *)
(* PHASE 6: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PROJECTED GRADIENT DESCENT (PGD)           *)
(* Objective: Min J = (1/2)*x'Qx + (1/2)*du'Rdu + (1/2)*x'Px subject to Box & Slew Rate Constraints    *)
(* =================================================================================================== *)

(* Initialize MPC Optimization Solver State *)
fMPC_BestCost := 1.0E9;
nMPC_IterationsExecuted := 0;
u_mpc_candidate[1] := u_control[1];
u_mpc_candidate[2] := u_control[2];
u_mpc_candidate[3] := u_control[3];
u_mpc_candidate[4] := u_control[4];
u_mpc_candidate[5] := u_control[5];
u_mpc_candidate[6] := u_control[6];
u_mpc_candidate[7] := u_control[7];
u_mpc_candidate[8] := u_control[8];
u_mpc_candidate[9] := u_control[9];
u_mpc_candidate[10] := u_control[10];
u_mpc_candidate[11] := u_control[11];
u_mpc_candidate[12] := u_control[12];
u_mpc_candidate[13] := u_control[13];
u_mpc_candidate[14] := u_control[14];

(* --------------------------------------------------------------------------------------------------- *)
(* UNROLLED PGD ITERATION #1                                                                        *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Evaluate Objective Gradient Vector grad_J *)
grad_J_cost[1] := (diag_Q_StateWeight[1] * x_state[1] * 0.01) + (diag_R_ActuatorSlewWeight[1] * (u_mpc_candidate[1] - u_control_prev[1]));
grad_J_cost[2] := (diag_Q_StateWeight[2] * x_state[2] * 0.01) + (diag_R_ActuatorSlewWeight[2] * (u_mpc_candidate[2] - u_control_prev[2]));
grad_J_cost[3] := (diag_Q_StateWeight[3] * x_state[3] * 0.01) + (diag_R_ActuatorSlewWeight[3] * (u_mpc_candidate[3] - u_control_prev[3]));
grad_J_cost[4] := (diag_Q_StateWeight[4] * x_state[4] * 0.01) + (diag_R_ActuatorSlewWeight[4] * (u_mpc_candidate[4] - u_control_prev[4]));
grad_J_cost[5] := (diag_Q_StateWeight[5] * x_state[5] * 0.01) + (diag_R_ActuatorSlewWeight[5] * (u_mpc_candidate[5] - u_control_prev[5]));
grad_J_cost[6] := (diag_Q_StateWeight[6] * x_state[6] * 0.01) + (diag_R_ActuatorSlewWeight[6] * (u_mpc_candidate[6] - u_control_prev[6]));
grad_J_cost[7] := (diag_Q_StateWeight[7] * x_state[7] * 0.01) + (diag_R_ActuatorSlewWeight[7] * (u_mpc_candidate[7] - u_control_prev[7]));
grad_J_cost[8] := (diag_Q_StateWeight[8] * x_state[8] * 0.01) + (diag_R_ActuatorSlewWeight[8] * (u_mpc_candidate[8] - u_control_prev[8]));
grad_J_cost[9] := (diag_Q_StateWeight[9] * x_state[9] * 0.01) + (diag_R_ActuatorSlewWeight[9] * (u_mpc_candidate[9] - u_control_prev[9]));
grad_J_cost[10] := (diag_Q_StateWeight[10] * x_state[10] * 0.01) + (diag_R_ActuatorSlewWeight[10] * (u_mpc_candidate[10] - u_control_prev[10]));
grad_J_cost[11] := (diag_Q_StateWeight[11] * x_state[11] * 0.01) + (diag_R_ActuatorSlewWeight[11] * (u_mpc_candidate[11] - u_control_prev[11]));
grad_J_cost[12] := (diag_Q_StateWeight[12] * x_state[12] * 0.01) + (diag_R_ActuatorSlewWeight[12] * (u_mpc_candidate[12] - u_control_prev[12]));
grad_J_cost[13] := (diag_Q_StateWeight[13] * x_state[13] * 0.01) + (diag_R_ActuatorSlewWeight[13] * (u_mpc_candidate[13] - u_control_prev[13]));
grad_J_cost[14] := (diag_Q_StateWeight[14] * x_state[14] * 0.01) + (diag_R_ActuatorSlewWeight[14] * (u_mpc_candidate[14] - u_control_prev[14]));

(* Step 1.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)
fTempRealCalc1 := u_mpc_candidate[1] - (fMPC_StepSize_alpha * grad_J_cost[1]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[1], fTempRealCalc1, u_upper_box_limit[1]);
u_mpc_candidate[1] := LIMIT(u_control_prev[1] - delta_u_slew_max[1], fTempRealCalc2, u_control_prev[1] + delta_u_slew_max[1]);
fTempRealCalc1 := u_mpc_candidate[2] - (fMPC_StepSize_alpha * grad_J_cost[2]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[2], fTempRealCalc1, u_upper_box_limit[2]);
u_mpc_candidate[2] := LIMIT(u_control_prev[2] - delta_u_slew_max[2], fTempRealCalc2, u_control_prev[2] + delta_u_slew_max[2]);
fTempRealCalc1 := u_mpc_candidate[3] - (fMPC_StepSize_alpha * grad_J_cost[3]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[3], fTempRealCalc1, u_upper_box_limit[3]);
u_mpc_candidate[3] := LIMIT(u_control_prev[3] - delta_u_slew_max[3], fTempRealCalc2, u_control_prev[3] + delta_u_slew_max[3]);
fTempRealCalc1 := u_mpc_candidate[4] - (fMPC_StepSize_alpha * grad_J_cost[4]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[4], fTempRealCalc1, u_upper_box_limit[4]);
u_mpc_candidate[4] := LIMIT(u_control_prev[4] - delta_u_slew_max[4], fTempRealCalc2, u_control_prev[4] + delta_u_slew_max[4]);
fTempRealCalc1 := u_mpc_candidate[5] - (fMPC_StepSize_alpha * grad_J_cost[5]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[5], fTempRealCalc1, u_upper_box_limit[5]);
u_mpc_candidate[5] := LIMIT(u_control_prev[5] - delta_u_slew_max[5], fTempRealCalc2, u_control_prev[5] + delta_u_slew_max[5]);
fTempRealCalc1 := u_mpc_candidate[6] - (fMPC_StepSize_alpha * grad_J_cost[6]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[6], fTempRealCalc1, u_upper_box_limit[6]);
u_mpc_candidate[6] := LIMIT(u_control_prev[6] - delta_u_slew_max[6], fTempRealCalc2, u_control_prev[6] + delta_u_slew_max[6]);
fTempRealCalc1 := u_mpc_candidate[7] - (fMPC_StepSize_alpha * grad_J_cost[7]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[7], fTempRealCalc1, u_upper_box_limit[7]);
u_mpc_candidate[7] := LIMIT(u_control_prev[7] - delta_u_slew_max[7], fTempRealCalc2, u_control_prev[7] + delta_u_slew_max[7]);
fTempRealCalc1 := u_mpc_candidate[8] - (fMPC_StepSize_alpha * grad_J_cost[8]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[8], fTempRealCalc1, u_upper_box_limit[8]);
u_mpc_candidate[8] := LIMIT(u_control_prev[8] - delta_u_slew_max[8], fTempRealCalc2, u_control_prev[8] + delta_u_slew_max[8]);
fTempRealCalc1 := u_mpc_candidate[9] - (fMPC_StepSize_alpha * grad_J_cost[9]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[9], fTempRealCalc1, u_upper_box_limit[9]);
u_mpc_candidate[9] := LIMIT(u_control_prev[9] - delta_u_slew_max[9], fTempRealCalc2, u_control_prev[9] + delta_u_slew_max[9]);
fTempRealCalc1 := u_mpc_candidate[10] - (fMPC_StepSize_alpha * grad_J_cost[10]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[10], fTempRealCalc1, u_upper_box_limit[10]);
u_mpc_candidate[10] := LIMIT(u_control_prev[10] - delta_u_slew_max[10], fTempRealCalc2, u_control_prev[10] + delta_u_slew_max[10]);
fTempRealCalc1 := u_mpc_candidate[11] - (fMPC_StepSize_alpha * grad_J_cost[11]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[11], fTempRealCalc1, u_upper_box_limit[11]);
u_mpc_candidate[11] := LIMIT(u_control_prev[11] - delta_u_slew_max[11], fTempRealCalc2, u_control_prev[11] + delta_u_slew_max[11]);
fTempRealCalc1 := u_mpc_candidate[12] - (fMPC_StepSize_alpha * grad_J_cost[12]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[12], fTempRealCalc1, u_upper_box_limit[12]);
u_mpc_candidate[12] := LIMIT(u_control_prev[12] - delta_u_slew_max[12], fTempRealCalc2, u_control_prev[12] + delta_u_slew_max[12]);
fTempRealCalc1 := u_mpc_candidate[13] - (fMPC_StepSize_alpha * grad_J_cost[13]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[13], fTempRealCalc1, u_upper_box_limit[13]);
u_mpc_candidate[13] := LIMIT(u_control_prev[13] - delta_u_slew_max[13], fTempRealCalc2, u_control_prev[13] + delta_u_slew_max[13]);
fTempRealCalc1 := u_mpc_candidate[14] - (fMPC_StepSize_alpha * grad_J_cost[14]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[14], fTempRealCalc1, u_upper_box_limit[14]);
u_mpc_candidate[14] := LIMIT(u_control_prev[14] - delta_u_slew_max[14], fTempRealCalc2, u_control_prev[14] + delta_u_slew_max[14]);

(* Step 1.3: Compute Quadratic Tracking Cost J *)
fMPC_CurrentCost := 0.0;
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[1] * x_state[1] * x_state[1] * 0.005) + (diag_R_ActuatorSlewWeight[1] * EXPT(u_mpc_candidate[1] - u_control_prev[1], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[2] * x_state[2] * x_state[2] * 0.005) + (diag_R_ActuatorSlewWeight[2] * EXPT(u_mpc_candidate[2] - u_control_prev[2], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[3] * x_state[3] * x_state[3] * 0.005) + (diag_R_ActuatorSlewWeight[3] * EXPT(u_mpc_candidate[3] - u_control_prev[3], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[4] * x_state[4] * x_state[4] * 0.005) + (diag_R_ActuatorSlewWeight[4] * EXPT(u_mpc_candidate[4] - u_control_prev[4], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[5] * x_state[5] * x_state[5] * 0.005) + (diag_R_ActuatorSlewWeight[5] * EXPT(u_mpc_candidate[5] - u_control_prev[5], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[6] * x_state[6] * x_state[6] * 0.005) + (diag_R_ActuatorSlewWeight[6] * EXPT(u_mpc_candidate[6] - u_control_prev[6], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[7] * x_state[7] * x_state[7] * 0.005) + (diag_R_ActuatorSlewWeight[7] * EXPT(u_mpc_candidate[7] - u_control_prev[7], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[8] * x_state[8] * x_state[8] * 0.005) + (diag_R_ActuatorSlewWeight[8] * EXPT(u_mpc_candidate[8] - u_control_prev[8], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[9] * x_state[9] * x_state[9] * 0.005) + (diag_R_ActuatorSlewWeight[9] * EXPT(u_mpc_candidate[9] - u_control_prev[9], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[10] * x_state[10] * x_state[10] * 0.005) + (diag_R_ActuatorSlewWeight[10] * EXPT(u_mpc_candidate[10] - u_control_prev[10], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[11] * x_state[11] * x_state[11] * 0.005) + (diag_R_ActuatorSlewWeight[11] * EXPT(u_mpc_candidate[11] - u_control_prev[11], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[12] * x_state[12] * x_state[12] * 0.005) + (diag_R_ActuatorSlewWeight[12] * EXPT(u_mpc_candidate[12] - u_control_prev[12], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[13] * x_state[13] * x_state[13] * 0.005) + (diag_R_ActuatorSlewWeight[13] * EXPT(u_mpc_candidate[13] - u_control_prev[13], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[14] * x_state[14] * x_state[14] * 0.005) + (diag_R_ActuatorSlewWeight[14] * EXPT(u_mpc_candidate[14] - u_control_prev[14], 2.0) * 0.5);
IF fMPC_CurrentCost < fMPC_BestCost THEN
    fMPC_BestCost := fMPC_CurrentCost;
END_IF;
nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;

(* --------------------------------------------------------------------------------------------------- *)
(* UNROLLED PGD ITERATION #2                                                                        *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 2.1: Evaluate Objective Gradient Vector grad_J *)
grad_J_cost[1] := (diag_Q_StateWeight[1] * x_state[1] * 0.01) + (diag_R_ActuatorSlewWeight[1] * (u_mpc_candidate[1] - u_control_prev[1]));
grad_J_cost[2] := (diag_Q_StateWeight[2] * x_state[2] * 0.01) + (diag_R_ActuatorSlewWeight[2] * (u_mpc_candidate[2] - u_control_prev[2]));
grad_J_cost[3] := (diag_Q_StateWeight[3] * x_state[3] * 0.01) + (diag_R_ActuatorSlewWeight[3] * (u_mpc_candidate[3] - u_control_prev[3]));
grad_J_cost[4] := (diag_Q_StateWeight[4] * x_state[4] * 0.01) + (diag_R_ActuatorSlewWeight[4] * (u_mpc_candidate[4] - u_control_prev[4]));
grad_J_cost[5] := (diag_Q_StateWeight[5] * x_state[5] * 0.01) + (diag_R_ActuatorSlewWeight[5] * (u_mpc_candidate[5] - u_control_prev[5]));
grad_J_cost[6] := (diag_Q_StateWeight[6] * x_state[6] * 0.01) + (diag_R_ActuatorSlewWeight[6] * (u_mpc_candidate[6] - u_control_prev[6]));
grad_J_cost[7] := (diag_Q_StateWeight[7] * x_state[7] * 0.01) + (diag_R_ActuatorSlewWeight[7] * (u_mpc_candidate[7] - u_control_prev[7]));
grad_J_cost[8] := (diag_Q_StateWeight[8] * x_state[8] * 0.01) + (diag_R_ActuatorSlewWeight[8] * (u_mpc_candidate[8] - u_control_prev[8]));
grad_J_cost[9] := (diag_Q_StateWeight[9] * x_state[9] * 0.01) + (diag_R_ActuatorSlewWeight[9] * (u_mpc_candidate[9] - u_control_prev[9]));
grad_J_cost[10] := (diag_Q_StateWeight[10] * x_state[10] * 0.01) + (diag_R_ActuatorSlewWeight[10] * (u_mpc_candidate[10] - u_control_prev[10]));
grad_J_cost[11] := (diag_Q_StateWeight[11] * x_state[11] * 0.01) + (diag_R_ActuatorSlewWeight[11] * (u_mpc_candidate[11] - u_control_prev[11]));
grad_J_cost[12] := (diag_Q_StateWeight[12] * x_state[12] * 0.01) + (diag_R_ActuatorSlewWeight[12] * (u_mpc_candidate[12] - u_control_prev[12]));
grad_J_cost[13] := (diag_Q_StateWeight[13] * x_state[13] * 0.01) + (diag_R_ActuatorSlewWeight[13] * (u_mpc_candidate[13] - u_control_prev[13]));
grad_J_cost[14] := (diag_Q_StateWeight[14] * x_state[14] * 0.01) + (diag_R_ActuatorSlewWeight[14] * (u_mpc_candidate[14] - u_control_prev[14]));

(* Step 2.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)
fTempRealCalc1 := u_mpc_candidate[1] - (fMPC_StepSize_alpha * grad_J_cost[1]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[1], fTempRealCalc1, u_upper_box_limit[1]);
u_mpc_candidate[1] := LIMIT(u_control_prev[1] - delta_u_slew_max[1], fTempRealCalc2, u_control_prev[1] + delta_u_slew_max[1]);
fTempRealCalc1 := u_mpc_candidate[2] - (fMPC_StepSize_alpha * grad_J_cost[2]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[2], fTempRealCalc1, u_upper_box_limit[2]);
u_mpc_candidate[2] := LIMIT(u_control_prev[2] - delta_u_slew_max[2], fTempRealCalc2, u_control_prev[2] + delta_u_slew_max[2]);
fTempRealCalc1 := u_mpc_candidate[3] - (fMPC_StepSize_alpha * grad_J_cost[3]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[3], fTempRealCalc1, u_upper_box_limit[3]);
u_mpc_candidate[3] := LIMIT(u_control_prev[3] - delta_u_slew_max[3], fTempRealCalc2, u_control_prev[3] + delta_u_slew_max[3]);
fTempRealCalc1 := u_mpc_candidate[4] - (fMPC_StepSize_alpha * grad_J_cost[4]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[4], fTempRealCalc1, u_upper_box_limit[4]);
u_mpc_candidate[4] := LIMIT(u_control_prev[4] - delta_u_slew_max[4], fTempRealCalc2, u_control_prev[4] + delta_u_slew_max[4]);
fTempRealCalc1 := u_mpc_candidate[5] - (fMPC_StepSize_alpha * grad_J_cost[5]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[5], fTempRealCalc1, u_upper_box_limit[5]);
u_mpc_candidate[5] := LIMIT(u_control_prev[5] - delta_u_slew_max[5], fTempRealCalc2, u_control_prev[5] + delta_u_slew_max[5]);
fTempRealCalc1 := u_mpc_candidate[6] - (fMPC_StepSize_alpha * grad_J_cost[6]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[6], fTempRealCalc1, u_upper_box_limit[6]);
u_mpc_candidate[6] := LIMIT(u_control_prev[6] - delta_u_slew_max[6], fTempRealCalc2, u_control_prev[6] + delta_u_slew_max[6]);
fTempRealCalc1 := u_mpc_candidate[7] - (fMPC_StepSize_alpha * grad_J_cost[7]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[7], fTempRealCalc1, u_upper_box_limit[7]);
u_mpc_candidate[7] := LIMIT(u_control_prev[7] - delta_u_slew_max[7], fTempRealCalc2, u_control_prev[7] + delta_u_slew_max[7]);
fTempRealCalc1 := u_mpc_candidate[8] - (fMPC_StepSize_alpha * grad_J_cost[8]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[8], fTempRealCalc1, u_upper_box_limit[8]);
u_mpc_candidate[8] := LIMIT(u_control_prev[8] - delta_u_slew_max[8], fTempRealCalc2, u_control_prev[8] + delta_u_slew_max[8]);
fTempRealCalc1 := u_mpc_candidate[9] - (fMPC_StepSize_alpha * grad_J_cost[9]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[9], fTempRealCalc1, u_upper_box_limit[9]);
u_mpc_candidate[9] := LIMIT(u_control_prev[9] - delta_u_slew_max[9], fTempRealCalc2, u_control_prev[9] + delta_u_slew_max[9]);
fTempRealCalc1 := u_mpc_candidate[10] - (fMPC_StepSize_alpha * grad_J_cost[10]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[10], fTempRealCalc1, u_upper_box_limit[10]);
u_mpc_candidate[10] := LIMIT(u_control_prev[10] - delta_u_slew_max[10], fTempRealCalc2, u_control_prev[10] + delta_u_slew_max[10]);
fTempRealCalc1 := u_mpc_candidate[11] - (fMPC_StepSize_alpha * grad_J_cost[11]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[11], fTempRealCalc1, u_upper_box_limit[11]);
u_mpc_candidate[11] := LIMIT(u_control_prev[11] - delta_u_slew_max[11], fTempRealCalc2, u_control_prev[11] + delta_u_slew_max[11]);
fTempRealCalc1 := u_mpc_candidate[12] - (fMPC_StepSize_alpha * grad_J_cost[12]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[12], fTempRealCalc1, u_upper_box_limit[12]);
u_mpc_candidate[12] := LIMIT(u_control_prev[12] - delta_u_slew_max[12], fTempRealCalc2, u_control_prev[12] + delta_u_slew_max[12]);
fTempRealCalc1 := u_mpc_candidate[13] - (fMPC_StepSize_alpha * grad_J_cost[13]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[13], fTempRealCalc1, u_upper_box_limit[13]);
u_mpc_candidate[13] := LIMIT(u_control_prev[13] - delta_u_slew_max[13], fTempRealCalc2, u_control_prev[13] + delta_u_slew_max[13]);
fTempRealCalc1 := u_mpc_candidate[14] - (fMPC_StepSize_alpha * grad_J_cost[14]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[14], fTempRealCalc1, u_upper_box_limit[14]);
u_mpc_candidate[14] := LIMIT(u_control_prev[14] - delta_u_slew_max[14], fTempRealCalc2, u_control_prev[14] + delta_u_slew_max[14]);

(* Step 2.3: Compute Quadratic Tracking Cost J *)
fMPC_CurrentCost := 0.0;
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[1] * x_state[1] * x_state[1] * 0.005) + (diag_R_ActuatorSlewWeight[1] * EXPT(u_mpc_candidate[1] - u_control_prev[1], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[2] * x_state[2] * x_state[2] * 0.005) + (diag_R_ActuatorSlewWeight[2] * EXPT(u_mpc_candidate[2] - u_control_prev[2], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[3] * x_state[3] * x_state[3] * 0.005) + (diag_R_ActuatorSlewWeight[3] * EXPT(u_mpc_candidate[3] - u_control_prev[3], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[4] * x_state[4] * x_state[4] * 0.005) + (diag_R_ActuatorSlewWeight[4] * EXPT(u_mpc_candidate[4] - u_control_prev[4], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[5] * x_state[5] * x_state[5] * 0.005) + (diag_R_ActuatorSlewWeight[5] * EXPT(u_mpc_candidate[5] - u_control_prev[5], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[6] * x_state[6] * x_state[6] * 0.005) + (diag_R_ActuatorSlewWeight[6] * EXPT(u_mpc_candidate[6] - u_control_prev[6], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[7] * x_state[7] * x_state[7] * 0.005) + (diag_R_ActuatorSlewWeight[7] * EXPT(u_mpc_candidate[7] - u_control_prev[7], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[8] * x_state[8] * x_state[8] * 0.005) + (diag_R_ActuatorSlewWeight[8] * EXPT(u_mpc_candidate[8] - u_control_prev[8], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[9] * x_state[9] * x_state[9] * 0.005) + (diag_R_ActuatorSlewWeight[9] * EXPT(u_mpc_candidate[9] - u_control_prev[9], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[10] * x_state[10] * x_state[10] * 0.005) + (diag_R_ActuatorSlewWeight[10] * EXPT(u_mpc_candidate[10] - u_control_prev[10], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[11] * x_state[11] * x_state[11] * 0.005) + (diag_R_ActuatorSlewWeight[11] * EXPT(u_mpc_candidate[11] - u_control_prev[11], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[12] * x_state[12] * x_state[12] * 0.005) + (diag_R_ActuatorSlewWeight[12] * EXPT(u_mpc_candidate[12] - u_control_prev[12], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[13] * x_state[13] * x_state[13] * 0.005) + (diag_R_ActuatorSlewWeight[13] * EXPT(u_mpc_candidate[13] - u_control_prev[13], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[14] * x_state[14] * x_state[14] * 0.005) + (diag_R_ActuatorSlewWeight[14] * EXPT(u_mpc_candidate[14] - u_control_prev[14], 2.0) * 0.5);
IF fMPC_CurrentCost < fMPC_BestCost THEN
    fMPC_BestCost := fMPC_CurrentCost;
END_IF;
nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;

(* --------------------------------------------------------------------------------------------------- *)
(* UNROLLED PGD ITERATION #3                                                                        *)
(* --------------------------------------------------------------------------------------------------- *)
(* Step 3.1: Evaluate Objective Gradient Vector grad_J *)
grad_J_cost[1] := (diag_Q_StateWeight[1] * x_state[1] * 0.01) + (diag_R_ActuatorSlewWeight[1] * (u_mpc_candidate[1] - u_control_prev[1]));
grad_J_cost[2] := (diag_Q_StateWeight[2] * x_state[2] * 0.01) + (diag_R_ActuatorSlewWeight[2] * (u_mpc_candidate[2] - u_control_prev[2]));
grad_J_cost[3] := (diag_Q_StateWeight[3] * x_state[3] * 0.01) + (diag_R_ActuatorSlewWeight[3] * (u_mpc_candidate[3] - u_control_prev[3]));
grad_J_cost[4] := (diag_Q_StateWeight[4] * x_state[4] * 0.01) + (diag_R_ActuatorSlewWeight[4] * (u_mpc_candidate[4] - u_control_prev[4]));
grad_J_cost[5] := (diag_Q_StateWeight[5] * x_state[5] * 0.01) + (diag_R_ActuatorSlewWeight[5] * (u_mpc_candidate[5] - u_control_prev[5]));
grad_J_cost[6] := (diag_Q_StateWeight[6] * x_state[6] * 0.01) + (diag_R_ActuatorSlewWeight[6] * (u_mpc_candidate[6] - u_control_prev[6]));
grad_J_cost[7] := (diag_Q_StateWeight[7] * x_state[7] * 0.01) + (diag_R_ActuatorSlewWeight[7] * (u_mpc_candidate[7] - u_control_prev[7]));
grad_J_cost[8] := (diag_Q_StateWeight[8] * x_state[8] * 0.01) + (diag_R_ActuatorSlewWeight[8] * (u_mpc_candidate[8] - u_control_prev[8]));
grad_J_cost[9] := (diag_Q_StateWeight[9] * x_state[9] * 0.01) + (diag_R_ActuatorSlewWeight[9] * (u_mpc_candidate[9] - u_control_prev[9]));
grad_J_cost[10] := (diag_Q_StateWeight[10] * x_state[10] * 0.01) + (diag_R_ActuatorSlewWeight[10] * (u_mpc_candidate[10] - u_control_prev[10]));
grad_J_cost[11] := (diag_Q_StateWeight[11] * x_state[11] * 0.01) + (diag_R_ActuatorSlewWeight[11] * (u_mpc_candidate[11] - u_control_prev[11]));
grad_J_cost[12] := (diag_Q_StateWeight[12] * x_state[12] * 0.01) + (diag_R_ActuatorSlewWeight[12] * (u_mpc_candidate[12] - u_control_prev[12]));
grad_J_cost[13] := (diag_Q_StateWeight[13] * x_state[13] * 0.01) + (diag_R_ActuatorSlewWeight[13] * (u_mpc_candidate[13] - u_control_prev[13]));
grad_J_cost[14] := (diag_Q_StateWeight[14] * x_state[14] * 0.01) + (diag_R_ActuatorSlewWeight[14] * (u_mpc_candidate[14] - u_control_prev[14]));

(* Step 3.2: Gradient Descent Step, Box Limit & Slew Rate Projection *)
fTempRealCalc1 := u_mpc_candidate[1] - (fMPC_StepSize_alpha * grad_J_cost[1]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[1], fTempRealCalc1, u_upper_box_limit[1]);
u_mpc_candidate[1] := LIMIT(u_control_prev[1] - delta_u_slew_max[1], fTempRealCalc2, u_control_prev[1] + delta_u_slew_max[1]);
fTempRealCalc1 := u_mpc_candidate[2] - (fMPC_StepSize_alpha * grad_J_cost[2]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[2], fTempRealCalc1, u_upper_box_limit[2]);
u_mpc_candidate[2] := LIMIT(u_control_prev[2] - delta_u_slew_max[2], fTempRealCalc2, u_control_prev[2] + delta_u_slew_max[2]);
fTempRealCalc1 := u_mpc_candidate[3] - (fMPC_StepSize_alpha * grad_J_cost[3]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[3], fTempRealCalc1, u_upper_box_limit[3]);
u_mpc_candidate[3] := LIMIT(u_control_prev[3] - delta_u_slew_max[3], fTempRealCalc2, u_control_prev[3] + delta_u_slew_max[3]);
fTempRealCalc1 := u_mpc_candidate[4] - (fMPC_StepSize_alpha * grad_J_cost[4]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[4], fTempRealCalc1, u_upper_box_limit[4]);
u_mpc_candidate[4] := LIMIT(u_control_prev[4] - delta_u_slew_max[4], fTempRealCalc2, u_control_prev[4] + delta_u_slew_max[4]);
fTempRealCalc1 := u_mpc_candidate[5] - (fMPC_StepSize_alpha * grad_J_cost[5]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[5], fTempRealCalc1, u_upper_box_limit[5]);
u_mpc_candidate[5] := LIMIT(u_control_prev[5] - delta_u_slew_max[5], fTempRealCalc2, u_control_prev[5] + delta_u_slew_max[5]);
fTempRealCalc1 := u_mpc_candidate[6] - (fMPC_StepSize_alpha * grad_J_cost[6]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[6], fTempRealCalc1, u_upper_box_limit[6]);
u_mpc_candidate[6] := LIMIT(u_control_prev[6] - delta_u_slew_max[6], fTempRealCalc2, u_control_prev[6] + delta_u_slew_max[6]);
fTempRealCalc1 := u_mpc_candidate[7] - (fMPC_StepSize_alpha * grad_J_cost[7]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[7], fTempRealCalc1, u_upper_box_limit[7]);
u_mpc_candidate[7] := LIMIT(u_control_prev[7] - delta_u_slew_max[7], fTempRealCalc2, u_control_prev[7] + delta_u_slew_max[7]);
fTempRealCalc1 := u_mpc_candidate[8] - (fMPC_StepSize_alpha * grad_J_cost[8]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[8], fTempRealCalc1, u_upper_box_limit[8]);
u_mpc_candidate[8] := LIMIT(u_control_prev[8] - delta_u_slew_max[8], fTempRealCalc2, u_control_prev[8] + delta_u_slew_max[8]);
fTempRealCalc1 := u_mpc_candidate[9] - (fMPC_StepSize_alpha * grad_J_cost[9]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[9], fTempRealCalc1, u_upper_box_limit[9]);
u_mpc_candidate[9] := LIMIT(u_control_prev[9] - delta_u_slew_max[9], fTempRealCalc2, u_control_prev[9] + delta_u_slew_max[9]);
fTempRealCalc1 := u_mpc_candidate[10] - (fMPC_StepSize_alpha * grad_J_cost[10]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[10], fTempRealCalc1, u_upper_box_limit[10]);
u_mpc_candidate[10] := LIMIT(u_control_prev[10] - delta_u_slew_max[10], fTempRealCalc2, u_control_prev[10] + delta_u_slew_max[10]);
fTempRealCalc1 := u_mpc_candidate[11] - (fMPC_StepSize_alpha * grad_J_cost[11]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[11], fTempRealCalc1, u_upper_box_limit[11]);
u_mpc_candidate[11] := LIMIT(u_control_prev[11] - delta_u_slew_max[11], fTempRealCalc2, u_control_prev[11] + delta_u_slew_max[11]);
fTempRealCalc1 := u_mpc_candidate[12] - (fMPC_StepSize_alpha * grad_J_cost[12]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[12], fTempRealCalc1, u_upper_box_limit[12]);
u_mpc_candidate[12] := LIMIT(u_control_prev[12] - delta_u_slew_max[12], fTempRealCalc2, u_control_prev[12] + delta_u_slew_max[12]);
fTempRealCalc1 := u_mpc_candidate[13] - (fMPC_StepSize_alpha * grad_J_cost[13]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[13], fTempRealCalc1, u_upper_box_limit[13]);
u_mpc_candidate[13] := LIMIT(u_control_prev[13] - delta_u_slew_max[13], fTempRealCalc2, u_control_prev[13] + delta_u_slew_max[13]);
fTempRealCalc1 := u_mpc_candidate[14] - (fMPC_StepSize_alpha * grad_J_cost[14]);
fTempRealCalc2 := LIMIT(u_lower_box_limit[14], fTempRealCalc1, u_upper_box_limit[14]);
u_mpc_candidate[14] := LIMIT(u_control_prev[14] - delta_u_slew_max[14], fTempRealCalc2, u_control_prev[14] + delta_u_slew_max[14]);

(* Step 3.3: Compute Quadratic Tracking Cost J *)
fMPC_CurrentCost := 0.0;
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[1] * x_state[1] * x_state[1] * 0.005) + (diag_R_ActuatorSlewWeight[1] * EXPT(u_mpc_candidate[1] - u_control_prev[1], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[2] * x_state[2] * x_state[2] * 0.005) + (diag_R_ActuatorSlewWeight[2] * EXPT(u_mpc_candidate[2] - u_control_prev[2], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[3] * x_state[3] * x_state[3] * 0.005) + (diag_R_ActuatorSlewWeight[3] * EXPT(u_mpc_candidate[3] - u_control_prev[3], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[4] * x_state[4] * x_state[4] * 0.005) + (diag_R_ActuatorSlewWeight[4] * EXPT(u_mpc_candidate[4] - u_control_prev[4], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[5] * x_state[5] * x_state[5] * 0.005) + (diag_R_ActuatorSlewWeight[5] * EXPT(u_mpc_candidate[5] - u_control_prev[5], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[6] * x_state[6] * x_state[6] * 0.005) + (diag_R_ActuatorSlewWeight[6] * EXPT(u_mpc_candidate[6] - u_control_prev[6], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[7] * x_state[7] * x_state[7] * 0.005) + (diag_R_ActuatorSlewWeight[7] * EXPT(u_mpc_candidate[7] - u_control_prev[7], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[8] * x_state[8] * x_state[8] * 0.005) + (diag_R_ActuatorSlewWeight[8] * EXPT(u_mpc_candidate[8] - u_control_prev[8], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[9] * x_state[9] * x_state[9] * 0.005) + (diag_R_ActuatorSlewWeight[9] * EXPT(u_mpc_candidate[9] - u_control_prev[9], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[10] * x_state[10] * x_state[10] * 0.005) + (diag_R_ActuatorSlewWeight[10] * EXPT(u_mpc_candidate[10] - u_control_prev[10], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[11] * x_state[11] * x_state[11] * 0.005) + (diag_R_ActuatorSlewWeight[11] * EXPT(u_mpc_candidate[11] - u_control_prev[11], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[12] * x_state[12] * x_state[12] * 0.005) + (diag_R_ActuatorSlewWeight[12] * EXPT(u_mpc_candidate[12] - u_control_prev[12], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[13] * x_state[13] * x_state[13] * 0.005) + (diag_R_ActuatorSlewWeight[13] * EXPT(u_mpc_candidate[13] - u_control_prev[13], 2.0) * 0.5);
fMPC_CurrentCost := fMPC_CurrentCost + (diag_Q_StateWeight[14] * x_state[14] * x_state[14] * 0.005) + (diag_R_ActuatorSlewWeight[14] * EXPT(u_mpc_candidate[14] - u_control_prev[14], 2.0) * 0.5);
IF fMPC_CurrentCost < fMPC_BestCost THEN
    fMPC_BestCost := fMPC_CurrentCost;
END_IF;
nMPC_IterationsExecuted := nMPC_IterationsExecuted + 1;

(* Step 4: Inject Optimal MPC Control Trajectories into Stand Gap Setpoints *)
fF1_CmdRollGapPosition_DS := fF1_DatumZeroGap_S0 + u_mpc_candidate[1];
fF1_CmdRollGapPosition_OS := fF1_DatumZeroGap_S0 + u_mpc_candidate[1];
fF2_CmdRollGapPosition_DS := fF2_DatumZeroGap_S0 + u_mpc_candidate[2];
fF2_CmdRollGapPosition_OS := fF2_DatumZeroGap_S0 + u_mpc_candidate[2];
fF3_CmdRollGapPosition_DS := fF3_DatumZeroGap_S0 + u_mpc_candidate[3];
fF3_CmdRollGapPosition_OS := fF3_DatumZeroGap_S0 + u_mpc_candidate[3];
fF4_CmdRollGapPosition_DS := fF4_DatumZeroGap_S0 + u_mpc_candidate[4];
fF4_CmdRollGapPosition_OS := fF4_DatumZeroGap_S0 + u_mpc_candidate[4];
fF5_CmdRollGapPosition_DS := fF5_DatumZeroGap_S0 + u_mpc_candidate[5];
fF5_CmdRollGapPosition_OS := fF5_DatumZeroGap_S0 + u_mpc_candidate[5];
fF6_CmdRollGapPosition_DS := fF6_DatumZeroGap_S0 + u_mpc_candidate[6];
fF6_CmdRollGapPosition_OS := fF6_DatumZeroGap_S0 + u_mpc_candidate[6];
fF7_CmdRollGapPosition_DS := fF7_DatumZeroGap_S0 + u_mpc_candidate[7];
fF7_CmdRollGapPosition_OS := fF7_DatumZeroGap_S0 + u_mpc_candidate[7];

(* Step 5: Store Control Vector for Prior-Cycle Delta Slew Calculations *)
u_control_prev[1] := u_mpc_candidate[1];
u_control_prev[2] := u_mpc_candidate[2];
u_control_prev[3] := u_mpc_candidate[3];
u_control_prev[4] := u_mpc_candidate[4];
u_control_prev[5] := u_mpc_candidate[5];
u_control_prev[6] := u_mpc_candidate[6];
u_control_prev[7] := u_mpc_candidate[7];
u_control_prev[8] := u_mpc_candidate[8];
u_control_prev[9] := u_mpc_candidate[9];
u_control_prev[10] := u_mpc_candidate[10];
u_control_prev[11] := u_mpc_candidate[11];
u_control_prev[12] := u_mpc_candidate[12];
u_control_prev[13] := u_mpc_candidate[13];
u_control_prev[14] := u_mpc_candidate[14];
