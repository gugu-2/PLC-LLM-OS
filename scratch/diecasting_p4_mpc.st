(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* ==================================================================================================== *)
(* Prediction Horizon: N = 10 Discrete Steps (dt = 1.0 [ms], Total Lookahead T_pred = 10.0 [ms])         *)
(* State Penalty Matrix Q: Diagonal Weights Penalizing Plunger Position, Velocity, Pressure Errors     *)
(* Actuator Penalty Matrix R: Diagonal Weights Penalizing Spool Travel & Hydraulic Valve Slew Rates  *)
(* Terminal Cost Matrix P: Riccati Discrete Terminal Weight Matrix                                    *)
(* Optimization Algorithm: Unrolled Projected Gradient Descent (PGD) with Adjoint Costate Propagation   *)
(* Actuators:                                                                                          *)
(*   u[1]: Injection Cartridge Servovalve Spool (0.0 to 100.0%)                                          *)
(*   u[2]: Intensification Multiplier Pilot Spool (0.0 to 100.0%)                                       *)
(*   u[3]: Cavity Vacuum Throttle Valve Spool (0.0 to 100.0%)                                           *)
(*   u[4]: Hydraulic Pump Variable Swashplate Command (0.0 to 100.0%)                                    *)
(* ==================================================================================================== *)

(* --- Dynamic Reference Trajectory Synthesis (State Reference Vector x_ref in R^8) --- *)
IF nFSM_State = 6 THEN
    (* Slow Shot Phase: Plunger Velocity Target = rSet_SlowShotVelocity (Nominal 0.20 m/s) *)
    rRef_PlungerVel := rSet_SlowShotVelocity;
    rRef_InjPres := 85.0; (* Pre-fill sleeve hydraulic pressure [bar] *)
    rRef_VacuumPres := 25.0; (* Deep vacuum pull target [mbar] *)
ELSIF nFSM_State = 7 THEN
    (* Fast Shot Injection Phase: Plunger Velocity Target = rSet_FastShotVelocity (Nominal 8.5 m/s) *)
    rRef_PlungerVel := rSet_FastShotVelocity;
    rRef_InjPres := 280.0; (* Dynamic cavity filling hydraulic pressure [bar] *)
    rRef_VacuumPres := 18.0; (* Maximum vacuum chill draw [mbar] *)
ELSIF nFSM_State = 8 OR nFSM_State = 9 OR nFSM_State = 10 OR nFSM_State = 11 THEN
    (* Intensification Squeeze & Dwell Phase: Zero Velocity, Hydrostatic Pressure = 1,200 bar *)
    rRef_PlungerVel := 0.0;
    rRef_InjPres := rSet_IntensificationPresTarget; (* 1,200 bar target *)
    rRef_VacuumPres := 15.0;
ELSE
    rRef_PlungerVel := 0.0;
    rRef_InjPres := 20.0;
    rRef_VacuumPres := 1013.0;
END_IF;

(* --- Model Predictive Control Cost Matrix Penalties (Q, R, P Diagonal Assignment) --- *)
matQ_diag[1] := 12.50; (* Penalty on State x_1 Deviation *)
matQ_diag[2] := 450.00; (* Penalty on State x_2 Deviation *)
matQ_diag[3] := 8.50; (* Penalty on State x_3 Deviation *)
matQ_diag[4] := 2.00; (* Penalty on State x_4 Deviation *)
matQ_diag[5] := 15.00; (* Penalty on State x_5 Deviation *)
matQ_diag[6] := 4.50; (* Penalty on State x_6 Deviation *)
matQ_diag[7] := 5.00; (* Penalty on State x_7 Deviation *)
matQ_diag[8] := 8.00; (* Penalty on State x_8 Deviation *)

matR_diag[1] := 0.85; (* Penalty on Actuator u_1 Movement *)
matR_diag[2] := 1.25; (* Penalty on Actuator u_2 Movement *)
matR_diag[3] := 0.45; (* Penalty on Actuator u_3 Movement *)
matR_diag[4] := 0.65; (* Penalty on Actuator u_4 Movement *)

matP_diag[1] := 25.00; (* Terminal Penalty on State x_1 *)
matP_diag[2] := 950.00; (* Terminal Penalty on State x_2 *)
matP_diag[3] := 18.00; (* Terminal Penalty on State x_3 *)
matP_diag[4] := 5.00; (* Terminal Penalty on State x_4 *)
matP_diag[5] := 30.00; (* Terminal Penalty on State x_5 *)
matP_diag[6] := 10.00; (* Terminal Penalty on State x_6 *)
matP_diag[7] := 12.00; (* Terminal Penalty on State x_7 *)
matP_diag[8] := 18.00; (* Terminal Penalty on State x_8 *)

(* --- Initialize MPC Horizon Root Node (k=0) from Current Estimated State x_hat --- *)
vecX_pred[0, 1] := vecX_hat[1];
vecX_pred[0, 2] := vecX_hat[2];
vecX_pred[0, 3] := vecX_hat[3];
vecX_pred[0, 4] := vecX_hat[4];
vecX_pred[0, 5] := vecX_hat[5];
vecX_pred[0, 6] := vecX_hat[6];
vecX_pred[0, 7] := vecX_hat[7];
vecX_pred[0, 8] := vecX_hat[8];

(* --- Warm-Start Predicted Actuator Sequence vecU_pred[k, m] --- *)
vecU_pred[0, 1] := vecU_act[1];
vecU_pred[0, 2] := vecU_act[2];
vecU_pred[0, 3] := vecU_act[3];
vecU_pred[0, 4] := vecU_act[4];
vecU_pred[1, 1] := vecU_act[1];
vecU_pred[1, 2] := vecU_act[2];
vecU_pred[1, 3] := vecU_act[3];
vecU_pred[1, 4] := vecU_act[4];
vecU_pred[2, 1] := vecU_act[1];
vecU_pred[2, 2] := vecU_act[2];
vecU_pred[2, 3] := vecU_act[3];
vecU_pred[2, 4] := vecU_act[4];
vecU_pred[3, 1] := vecU_act[1];
vecU_pred[3, 2] := vecU_act[2];
vecU_pred[3, 3] := vecU_act[3];
vecU_pred[3, 4] := vecU_act[4];
vecU_pred[4, 1] := vecU_act[1];
vecU_pred[4, 2] := vecU_act[2];
vecU_pred[4, 3] := vecU_act[3];
vecU_pred[4, 4] := vecU_act[4];
vecU_pred[5, 1] := vecU_act[1];
vecU_pred[5, 2] := vecU_act[2];
vecU_pred[5, 3] := vecU_act[3];
vecU_pred[5, 4] := vecU_act[4];
vecU_pred[6, 1] := vecU_act[1];
vecU_pred[6, 2] := vecU_act[2];
vecU_pred[6, 3] := vecU_act[3];
vecU_pred[6, 4] := vecU_act[4];
vecU_pred[7, 1] := vecU_act[1];
vecU_pred[7, 2] := vecU_act[2];
vecU_pred[7, 3] := vecU_act[3];
vecU_pred[7, 4] := vecU_act[4];
vecU_pred[8, 1] := vecU_act[1];
vecU_pred[8, 2] := vecU_act[2];
vecU_pred[8, 3] := vecU_act[3];
vecU_pred[8, 4] := vecU_act[4];
vecU_pred[9, 1] := vecU_act[1];
vecU_pred[9, 2] := vecU_act[2];
vecU_pred[9, 3] := vecU_act[3];
vecU_pred[9, 4] := vecU_act[4];
vecU_pred[10, 1] := vecU_act[1];
vecU_pred[10, 2] := vecU_act[2];
vecU_pred[10, 3] := vecU_act[3];
vecU_pred[10, 4] := vecU_act[4];

(* ==================================================================================================== *)
(* PROJECTED GRADIENT DESCENT OPTIMIZATION ITERATION 1 OF 2                                         *)
(* ==================================================================================================== *)

(* --- Iteration 1: Unrolled Forward State Propagation across Horizon N=10 --- *)
(* Forward State Step k=0 -> k+1=1 *)
vecX_pred[1, 1] := (matA[1, 1] * vecX_pred[0, 1]) + (matA[1, 2] * vecX_pred[0, 2]) + (matA[1, 3] * vecX_pred[0, 3]) + (matA[1, 4] * vecX_pred[0, 4]) + (matA[1, 5] * vecX_pred[0, 5]) + (matA[1, 6] * vecX_pred[0, 6]) + (matA[1, 7] * vecX_pred[0, 7]) + (matA[1, 8] * vecX_pred[0, 8]) + (matB[1, 1] * vecU_pred[0, 1]) + (matB[1, 2] * vecU_pred[0, 2]) + (matB[1, 3] * vecU_pred[0, 3]) + (matB[1, 4] * vecU_pred[0, 4]);
vecX_pred[1, 2] := (matA[2, 1] * vecX_pred[0, 1]) + (matA[2, 2] * vecX_pred[0, 2]) + (matA[2, 3] * vecX_pred[0, 3]) + (matA[2, 4] * vecX_pred[0, 4]) + (matA[2, 5] * vecX_pred[0, 5]) + (matA[2, 6] * vecX_pred[0, 6]) + (matA[2, 7] * vecX_pred[0, 7]) + (matA[2, 8] * vecX_pred[0, 8]) + (matB[2, 1] * vecU_pred[0, 1]) + (matB[2, 2] * vecU_pred[0, 2]) + (matB[2, 3] * vecU_pred[0, 3]) + (matB[2, 4] * vecU_pred[0, 4]);
vecX_pred[1, 3] := (matA[3, 1] * vecX_pred[0, 1]) + (matA[3, 2] * vecX_pred[0, 2]) + (matA[3, 3] * vecX_pred[0, 3]) + (matA[3, 4] * vecX_pred[0, 4]) + (matA[3, 5] * vecX_pred[0, 5]) + (matA[3, 6] * vecX_pred[0, 6]) + (matA[3, 7] * vecX_pred[0, 7]) + (matA[3, 8] * vecX_pred[0, 8]) + (matB[3, 1] * vecU_pred[0, 1]) + (matB[3, 2] * vecU_pred[0, 2]) + (matB[3, 3] * vecU_pred[0, 3]) + (matB[3, 4] * vecU_pred[0, 4]);
vecX_pred[1, 4] := (matA[4, 1] * vecX_pred[0, 1]) + (matA[4, 2] * vecX_pred[0, 2]) + (matA[4, 3] * vecX_pred[0, 3]) + (matA[4, 4] * vecX_pred[0, 4]) + (matA[4, 5] * vecX_pred[0, 5]) + (matA[4, 6] * vecX_pred[0, 6]) + (matA[4, 7] * vecX_pred[0, 7]) + (matA[4, 8] * vecX_pred[0, 8]) + (matB[4, 1] * vecU_pred[0, 1]) + (matB[4, 2] * vecU_pred[0, 2]) + (matB[4, 3] * vecU_pred[0, 3]) + (matB[4, 4] * vecU_pred[0, 4]);
vecX_pred[1, 5] := (matA[5, 1] * vecX_pred[0, 1]) + (matA[5, 2] * vecX_pred[0, 2]) + (matA[5, 3] * vecX_pred[0, 3]) + (matA[5, 4] * vecX_pred[0, 4]) + (matA[5, 5] * vecX_pred[0, 5]) + (matA[5, 6] * vecX_pred[0, 6]) + (matA[5, 7] * vecX_pred[0, 7]) + (matA[5, 8] * vecX_pred[0, 8]) + (matB[5, 1] * vecU_pred[0, 1]) + (matB[5, 2] * vecU_pred[0, 2]) + (matB[5, 3] * vecU_pred[0, 3]) + (matB[5, 4] * vecU_pred[0, 4]);
vecX_pred[1, 6] := (matA[6, 1] * vecX_pred[0, 1]) + (matA[6, 2] * vecX_pred[0, 2]) + (matA[6, 3] * vecX_pred[0, 3]) + (matA[6, 4] * vecX_pred[0, 4]) + (matA[6, 5] * vecX_pred[0, 5]) + (matA[6, 6] * vecX_pred[0, 6]) + (matA[6, 7] * vecX_pred[0, 7]) + (matA[6, 8] * vecX_pred[0, 8]) + (matB[6, 1] * vecU_pred[0, 1]) + (matB[6, 2] * vecU_pred[0, 2]) + (matB[6, 3] * vecU_pred[0, 3]) + (matB[6, 4] * vecU_pred[0, 4]);
vecX_pred[1, 7] := (matA[7, 1] * vecX_pred[0, 1]) + (matA[7, 2] * vecX_pred[0, 2]) + (matA[7, 3] * vecX_pred[0, 3]) + (matA[7, 4] * vecX_pred[0, 4]) + (matA[7, 5] * vecX_pred[0, 5]) + (matA[7, 6] * vecX_pred[0, 6]) + (matA[7, 7] * vecX_pred[0, 7]) + (matA[7, 8] * vecX_pred[0, 8]) + (matB[7, 1] * vecU_pred[0, 1]) + (matB[7, 2] * vecU_pred[0, 2]) + (matB[7, 3] * vecU_pred[0, 3]) + (matB[7, 4] * vecU_pred[0, 4]);
vecX_pred[1, 8] := (matA[8, 1] * vecX_pred[0, 1]) + (matA[8, 2] * vecX_pred[0, 2]) + (matA[8, 3] * vecX_pred[0, 3]) + (matA[8, 4] * vecX_pred[0, 4]) + (matA[8, 5] * vecX_pred[0, 5]) + (matA[8, 6] * vecX_pred[0, 6]) + (matA[8, 7] * vecX_pred[0, 7]) + (matA[8, 8] * vecX_pred[0, 8]) + (matB[8, 1] * vecU_pred[0, 1]) + (matB[8, 2] * vecU_pred[0, 2]) + (matB[8, 3] * vecU_pred[0, 3]) + (matB[8, 4] * vecU_pred[0, 4]);

(* Forward State Step k=1 -> k+1=2 *)
vecX_pred[2, 1] := (matA[1, 1] * vecX_pred[1, 1]) + (matA[1, 2] * vecX_pred[1, 2]) + (matA[1, 3] * vecX_pred[1, 3]) + (matA[1, 4] * vecX_pred[1, 4]) + (matA[1, 5] * vecX_pred[1, 5]) + (matA[1, 6] * vecX_pred[1, 6]) + (matA[1, 7] * vecX_pred[1, 7]) + (matA[1, 8] * vecX_pred[1, 8]) + (matB[1, 1] * vecU_pred[1, 1]) + (matB[1, 2] * vecU_pred[1, 2]) + (matB[1, 3] * vecU_pred[1, 3]) + (matB[1, 4] * vecU_pred[1, 4]);
vecX_pred[2, 2] := (matA[2, 1] * vecX_pred[1, 1]) + (matA[2, 2] * vecX_pred[1, 2]) + (matA[2, 3] * vecX_pred[1, 3]) + (matA[2, 4] * vecX_pred[1, 4]) + (matA[2, 5] * vecX_pred[1, 5]) + (matA[2, 6] * vecX_pred[1, 6]) + (matA[2, 7] * vecX_pred[1, 7]) + (matA[2, 8] * vecX_pred[1, 8]) + (matB[2, 1] * vecU_pred[1, 1]) + (matB[2, 2] * vecU_pred[1, 2]) + (matB[2, 3] * vecU_pred[1, 3]) + (matB[2, 4] * vecU_pred[1, 4]);
vecX_pred[2, 3] := (matA[3, 1] * vecX_pred[1, 1]) + (matA[3, 2] * vecX_pred[1, 2]) + (matA[3, 3] * vecX_pred[1, 3]) + (matA[3, 4] * vecX_pred[1, 4]) + (matA[3, 5] * vecX_pred[1, 5]) + (matA[3, 6] * vecX_pred[1, 6]) + (matA[3, 7] * vecX_pred[1, 7]) + (matA[3, 8] * vecX_pred[1, 8]) + (matB[3, 1] * vecU_pred[1, 1]) + (matB[3, 2] * vecU_pred[1, 2]) + (matB[3, 3] * vecU_pred[1, 3]) + (matB[3, 4] * vecU_pred[1, 4]);
vecX_pred[2, 4] := (matA[4, 1] * vecX_pred[1, 1]) + (matA[4, 2] * vecX_pred[1, 2]) + (matA[4, 3] * vecX_pred[1, 3]) + (matA[4, 4] * vecX_pred[1, 4]) + (matA[4, 5] * vecX_pred[1, 5]) + (matA[4, 6] * vecX_pred[1, 6]) + (matA[4, 7] * vecX_pred[1, 7]) + (matA[4, 8] * vecX_pred[1, 8]) + (matB[4, 1] * vecU_pred[1, 1]) + (matB[4, 2] * vecU_pred[1, 2]) + (matB[4, 3] * vecU_pred[1, 3]) + (matB[4, 4] * vecU_pred[1, 4]);
vecX_pred[2, 5] := (matA[5, 1] * vecX_pred[1, 1]) + (matA[5, 2] * vecX_pred[1, 2]) + (matA[5, 3] * vecX_pred[1, 3]) + (matA[5, 4] * vecX_pred[1, 4]) + (matA[5, 5] * vecX_pred[1, 5]) + (matA[5, 6] * vecX_pred[1, 6]) + (matA[5, 7] * vecX_pred[1, 7]) + (matA[5, 8] * vecX_pred[1, 8]) + (matB[5, 1] * vecU_pred[1, 1]) + (matB[5, 2] * vecU_pred[1, 2]) + (matB[5, 3] * vecU_pred[1, 3]) + (matB[5, 4] * vecU_pred[1, 4]);
vecX_pred[2, 6] := (matA[6, 1] * vecX_pred[1, 1]) + (matA[6, 2] * vecX_pred[1, 2]) + (matA[6, 3] * vecX_pred[1, 3]) + (matA[6, 4] * vecX_pred[1, 4]) + (matA[6, 5] * vecX_pred[1, 5]) + (matA[6, 6] * vecX_pred[1, 6]) + (matA[6, 7] * vecX_pred[1, 7]) + (matA[6, 8] * vecX_pred[1, 8]) + (matB[6, 1] * vecU_pred[1, 1]) + (matB[6, 2] * vecU_pred[1, 2]) + (matB[6, 3] * vecU_pred[1, 3]) + (matB[6, 4] * vecU_pred[1, 4]);
vecX_pred[2, 7] := (matA[7, 1] * vecX_pred[1, 1]) + (matA[7, 2] * vecX_pred[1, 2]) + (matA[7, 3] * vecX_pred[1, 3]) + (matA[7, 4] * vecX_pred[1, 4]) + (matA[7, 5] * vecX_pred[1, 5]) + (matA[7, 6] * vecX_pred[1, 6]) + (matA[7, 7] * vecX_pred[1, 7]) + (matA[7, 8] * vecX_pred[1, 8]) + (matB[7, 1] * vecU_pred[1, 1]) + (matB[7, 2] * vecU_pred[1, 2]) + (matB[7, 3] * vecU_pred[1, 3]) + (matB[7, 4] * vecU_pred[1, 4]);
vecX_pred[2, 8] := (matA[8, 1] * vecX_pred[1, 1]) + (matA[8, 2] * vecX_pred[1, 2]) + (matA[8, 3] * vecX_pred[1, 3]) + (matA[8, 4] * vecX_pred[1, 4]) + (matA[8, 5] * vecX_pred[1, 5]) + (matA[8, 6] * vecX_pred[1, 6]) + (matA[8, 7] * vecX_pred[1, 7]) + (matA[8, 8] * vecX_pred[1, 8]) + (matB[8, 1] * vecU_pred[1, 1]) + (matB[8, 2] * vecU_pred[1, 2]) + (matB[8, 3] * vecU_pred[1, 3]) + (matB[8, 4] * vecU_pred[1, 4]);

(* Forward State Step k=2 -> k+1=3 *)
vecX_pred[3, 1] := (matA[1, 1] * vecX_pred[2, 1]) + (matA[1, 2] * vecX_pred[2, 2]) + (matA[1, 3] * vecX_pred[2, 3]) + (matA[1, 4] * vecX_pred[2, 4]) + (matA[1, 5] * vecX_pred[2, 5]) + (matA[1, 6] * vecX_pred[2, 6]) + (matA[1, 7] * vecX_pred[2, 7]) + (matA[1, 8] * vecX_pred[2, 8]) + (matB[1, 1] * vecU_pred[2, 1]) + (matB[1, 2] * vecU_pred[2, 2]) + (matB[1, 3] * vecU_pred[2, 3]) + (matB[1, 4] * vecU_pred[2, 4]);
vecX_pred[3, 2] := (matA[2, 1] * vecX_pred[2, 1]) + (matA[2, 2] * vecX_pred[2, 2]) + (matA[2, 3] * vecX_pred[2, 3]) + (matA[2, 4] * vecX_pred[2, 4]) + (matA[2, 5] * vecX_pred[2, 5]) + (matA[2, 6] * vecX_pred[2, 6]) + (matA[2, 7] * vecX_pred[2, 7]) + (matA[2, 8] * vecX_pred[2, 8]) + (matB[2, 1] * vecU_pred[2, 1]) + (matB[2, 2] * vecU_pred[2, 2]) + (matB[2, 3] * vecU_pred[2, 3]) + (matB[2, 4] * vecU_pred[2, 4]);
vecX_pred[3, 3] := (matA[3, 1] * vecX_pred[2, 1]) + (matA[3, 2] * vecX_pred[2, 2]) + (matA[3, 3] * vecX_pred[2, 3]) + (matA[3, 4] * vecX_pred[2, 4]) + (matA[3, 5] * vecX_pred[2, 5]) + (matA[3, 6] * vecX_pred[2, 6]) + (matA[3, 7] * vecX_pred[2, 7]) + (matA[3, 8] * vecX_pred[2, 8]) + (matB[3, 1] * vecU_pred[2, 1]) + (matB[3, 2] * vecU_pred[2, 2]) + (matB[3, 3] * vecU_pred[2, 3]) + (matB[3, 4] * vecU_pred[2, 4]);
vecX_pred[3, 4] := (matA[4, 1] * vecX_pred[2, 1]) + (matA[4, 2] * vecX_pred[2, 2]) + (matA[4, 3] * vecX_pred[2, 3]) + (matA[4, 4] * vecX_pred[2, 4]) + (matA[4, 5] * vecX_pred[2, 5]) + (matA[4, 6] * vecX_pred[2, 6]) + (matA[4, 7] * vecX_pred[2, 7]) + (matA[4, 8] * vecX_pred[2, 8]) + (matB[4, 1] * vecU_pred[2, 1]) + (matB[4, 2] * vecU_pred[2, 2]) + (matB[4, 3] * vecU_pred[2, 3]) + (matB[4, 4] * vecU_pred[2, 4]);
vecX_pred[3, 5] := (matA[5, 1] * vecX_pred[2, 1]) + (matA[5, 2] * vecX_pred[2, 2]) + (matA[5, 3] * vecX_pred[2, 3]) + (matA[5, 4] * vecX_pred[2, 4]) + (matA[5, 5] * vecX_pred[2, 5]) + (matA[5, 6] * vecX_pred[2, 6]) + (matA[5, 7] * vecX_pred[2, 7]) + (matA[5, 8] * vecX_pred[2, 8]) + (matB[5, 1] * vecU_pred[2, 1]) + (matB[5, 2] * vecU_pred[2, 2]) + (matB[5, 3] * vecU_pred[2, 3]) + (matB[5, 4] * vecU_pred[2, 4]);
vecX_pred[3, 6] := (matA[6, 1] * vecX_pred[2, 1]) + (matA[6, 2] * vecX_pred[2, 2]) + (matA[6, 3] * vecX_pred[2, 3]) + (matA[6, 4] * vecX_pred[2, 4]) + (matA[6, 5] * vecX_pred[2, 5]) + (matA[6, 6] * vecX_pred[2, 6]) + (matA[6, 7] * vecX_pred[2, 7]) + (matA[6, 8] * vecX_pred[2, 8]) + (matB[6, 1] * vecU_pred[2, 1]) + (matB[6, 2] * vecU_pred[2, 2]) + (matB[6, 3] * vecU_pred[2, 3]) + (matB[6, 4] * vecU_pred[2, 4]);
vecX_pred[3, 7] := (matA[7, 1] * vecX_pred[2, 1]) + (matA[7, 2] * vecX_pred[2, 2]) + (matA[7, 3] * vecX_pred[2, 3]) + (matA[7, 4] * vecX_pred[2, 4]) + (matA[7, 5] * vecX_pred[2, 5]) + (matA[7, 6] * vecX_pred[2, 6]) + (matA[7, 7] * vecX_pred[2, 7]) + (matA[7, 8] * vecX_pred[2, 8]) + (matB[7, 1] * vecU_pred[2, 1]) + (matB[7, 2] * vecU_pred[2, 2]) + (matB[7, 3] * vecU_pred[2, 3]) + (matB[7, 4] * vecU_pred[2, 4]);
vecX_pred[3, 8] := (matA[8, 1] * vecX_pred[2, 1]) + (matA[8, 2] * vecX_pred[2, 2]) + (matA[8, 3] * vecX_pred[2, 3]) + (matA[8, 4] * vecX_pred[2, 4]) + (matA[8, 5] * vecX_pred[2, 5]) + (matA[8, 6] * vecX_pred[2, 6]) + (matA[8, 7] * vecX_pred[2, 7]) + (matA[8, 8] * vecX_pred[2, 8]) + (matB[8, 1] * vecU_pred[2, 1]) + (matB[8, 2] * vecU_pred[2, 2]) + (matB[8, 3] * vecU_pred[2, 3]) + (matB[8, 4] * vecU_pred[2, 4]);

(* Forward State Step k=3 -> k+1=4 *)
vecX_pred[4, 1] := (matA[1, 1] * vecX_pred[3, 1]) + (matA[1, 2] * vecX_pred[3, 2]) + (matA[1, 3] * vecX_pred[3, 3]) + (matA[1, 4] * vecX_pred[3, 4]) + (matA[1, 5] * vecX_pred[3, 5]) + (matA[1, 6] * vecX_pred[3, 6]) + (matA[1, 7] * vecX_pred[3, 7]) + (matA[1, 8] * vecX_pred[3, 8]) + (matB[1, 1] * vecU_pred[3, 1]) + (matB[1, 2] * vecU_pred[3, 2]) + (matB[1, 3] * vecU_pred[3, 3]) + (matB[1, 4] * vecU_pred[3, 4]);
vecX_pred[4, 2] := (matA[2, 1] * vecX_pred[3, 1]) + (matA[2, 2] * vecX_pred[3, 2]) + (matA[2, 3] * vecX_pred[3, 3]) + (matA[2, 4] * vecX_pred[3, 4]) + (matA[2, 5] * vecX_pred[3, 5]) + (matA[2, 6] * vecX_pred[3, 6]) + (matA[2, 7] * vecX_pred[3, 7]) + (matA[2, 8] * vecX_pred[3, 8]) + (matB[2, 1] * vecU_pred[3, 1]) + (matB[2, 2] * vecU_pred[3, 2]) + (matB[2, 3] * vecU_pred[3, 3]) + (matB[2, 4] * vecU_pred[3, 4]);
vecX_pred[4, 3] := (matA[3, 1] * vecX_pred[3, 1]) + (matA[3, 2] * vecX_pred[3, 2]) + (matA[3, 3] * vecX_pred[3, 3]) + (matA[3, 4] * vecX_pred[3, 4]) + (matA[3, 5] * vecX_pred[3, 5]) + (matA[3, 6] * vecX_pred[3, 6]) + (matA[3, 7] * vecX_pred[3, 7]) + (matA[3, 8] * vecX_pred[3, 8]) + (matB[3, 1] * vecU_pred[3, 1]) + (matB[3, 2] * vecU_pred[3, 2]) + (matB[3, 3] * vecU_pred[3, 3]) + (matB[3, 4] * vecU_pred[3, 4]);
vecX_pred[4, 4] := (matA[4, 1] * vecX_pred[3, 1]) + (matA[4, 2] * vecX_pred[3, 2]) + (matA[4, 3] * vecX_pred[3, 3]) + (matA[4, 4] * vecX_pred[3, 4]) + (matA[4, 5] * vecX_pred[3, 5]) + (matA[4, 6] * vecX_pred[3, 6]) + (matA[4, 7] * vecX_pred[3, 7]) + (matA[4, 8] * vecX_pred[3, 8]) + (matB[4, 1] * vecU_pred[3, 1]) + (matB[4, 2] * vecU_pred[3, 2]) + (matB[4, 3] * vecU_pred[3, 3]) + (matB[4, 4] * vecU_pred[3, 4]);
vecX_pred[4, 5] := (matA[5, 1] * vecX_pred[3, 1]) + (matA[5, 2] * vecX_pred[3, 2]) + (matA[5, 3] * vecX_pred[3, 3]) + (matA[5, 4] * vecX_pred[3, 4]) + (matA[5, 5] * vecX_pred[3, 5]) + (matA[5, 6] * vecX_pred[3, 6]) + (matA[5, 7] * vecX_pred[3, 7]) + (matA[5, 8] * vecX_pred[3, 8]) + (matB[5, 1] * vecU_pred[3, 1]) + (matB[5, 2] * vecU_pred[3, 2]) + (matB[5, 3] * vecU_pred[3, 3]) + (matB[5, 4] * vecU_pred[3, 4]);
vecX_pred[4, 6] := (matA[6, 1] * vecX_pred[3, 1]) + (matA[6, 2] * vecX_pred[3, 2]) + (matA[6, 3] * vecX_pred[3, 3]) + (matA[6, 4] * vecX_pred[3, 4]) + (matA[6, 5] * vecX_pred[3, 5]) + (matA[6, 6] * vecX_pred[3, 6]) + (matA[6, 7] * vecX_pred[3, 7]) + (matA[6, 8] * vecX_pred[3, 8]) + (matB[6, 1] * vecU_pred[3, 1]) + (matB[6, 2] * vecU_pred[3, 2]) + (matB[6, 3] * vecU_pred[3, 3]) + (matB[6, 4] * vecU_pred[3, 4]);
vecX_pred[4, 7] := (matA[7, 1] * vecX_pred[3, 1]) + (matA[7, 2] * vecX_pred[3, 2]) + (matA[7, 3] * vecX_pred[3, 3]) + (matA[7, 4] * vecX_pred[3, 4]) + (matA[7, 5] * vecX_pred[3, 5]) + (matA[7, 6] * vecX_pred[3, 6]) + (matA[7, 7] * vecX_pred[3, 7]) + (matA[7, 8] * vecX_pred[3, 8]) + (matB[7, 1] * vecU_pred[3, 1]) + (matB[7, 2] * vecU_pred[3, 2]) + (matB[7, 3] * vecU_pred[3, 3]) + (matB[7, 4] * vecU_pred[3, 4]);
vecX_pred[4, 8] := (matA[8, 1] * vecX_pred[3, 1]) + (matA[8, 2] * vecX_pred[3, 2]) + (matA[8, 3] * vecX_pred[3, 3]) + (matA[8, 4] * vecX_pred[3, 4]) + (matA[8, 5] * vecX_pred[3, 5]) + (matA[8, 6] * vecX_pred[3, 6]) + (matA[8, 7] * vecX_pred[3, 7]) + (matA[8, 8] * vecX_pred[3, 8]) + (matB[8, 1] * vecU_pred[3, 1]) + (matB[8, 2] * vecU_pred[3, 2]) + (matB[8, 3] * vecU_pred[3, 3]) + (matB[8, 4] * vecU_pred[3, 4]);

(* Forward State Step k=4 -> k+1=5 *)
vecX_pred[5, 1] := (matA[1, 1] * vecX_pred[4, 1]) + (matA[1, 2] * vecX_pred[4, 2]) + (matA[1, 3] * vecX_pred[4, 3]) + (matA[1, 4] * vecX_pred[4, 4]) + (matA[1, 5] * vecX_pred[4, 5]) + (matA[1, 6] * vecX_pred[4, 6]) + (matA[1, 7] * vecX_pred[4, 7]) + (matA[1, 8] * vecX_pred[4, 8]) + (matB[1, 1] * vecU_pred[4, 1]) + (matB[1, 2] * vecU_pred[4, 2]) + (matB[1, 3] * vecU_pred[4, 3]) + (matB[1, 4] * vecU_pred[4, 4]);
vecX_pred[5, 2] := (matA[2, 1] * vecX_pred[4, 1]) + (matA[2, 2] * vecX_pred[4, 2]) + (matA[2, 3] * vecX_pred[4, 3]) + (matA[2, 4] * vecX_pred[4, 4]) + (matA[2, 5] * vecX_pred[4, 5]) + (matA[2, 6] * vecX_pred[4, 6]) + (matA[2, 7] * vecX_pred[4, 7]) + (matA[2, 8] * vecX_pred[4, 8]) + (matB[2, 1] * vecU_pred[4, 1]) + (matB[2, 2] * vecU_pred[4, 2]) + (matB[2, 3] * vecU_pred[4, 3]) + (matB[2, 4] * vecU_pred[4, 4]);
vecX_pred[5, 3] := (matA[3, 1] * vecX_pred[4, 1]) + (matA[3, 2] * vecX_pred[4, 2]) + (matA[3, 3] * vecX_pred[4, 3]) + (matA[3, 4] * vecX_pred[4, 4]) + (matA[3, 5] * vecX_pred[4, 5]) + (matA[3, 6] * vecX_pred[4, 6]) + (matA[3, 7] * vecX_pred[4, 7]) + (matA[3, 8] * vecX_pred[4, 8]) + (matB[3, 1] * vecU_pred[4, 1]) + (matB[3, 2] * vecU_pred[4, 2]) + (matB[3, 3] * vecU_pred[4, 3]) + (matB[3, 4] * vecU_pred[4, 4]);
vecX_pred[5, 4] := (matA[4, 1] * vecX_pred[4, 1]) + (matA[4, 2] * vecX_pred[4, 2]) + (matA[4, 3] * vecX_pred[4, 3]) + (matA[4, 4] * vecX_pred[4, 4]) + (matA[4, 5] * vecX_pred[4, 5]) + (matA[4, 6] * vecX_pred[4, 6]) + (matA[4, 7] * vecX_pred[4, 7]) + (matA[4, 8] * vecX_pred[4, 8]) + (matB[4, 1] * vecU_pred[4, 1]) + (matB[4, 2] * vecU_pred[4, 2]) + (matB[4, 3] * vecU_pred[4, 3]) + (matB[4, 4] * vecU_pred[4, 4]);
vecX_pred[5, 5] := (matA[5, 1] * vecX_pred[4, 1]) + (matA[5, 2] * vecX_pred[4, 2]) + (matA[5, 3] * vecX_pred[4, 3]) + (matA[5, 4] * vecX_pred[4, 4]) + (matA[5, 5] * vecX_pred[4, 5]) + (matA[5, 6] * vecX_pred[4, 6]) + (matA[5, 7] * vecX_pred[4, 7]) + (matA[5, 8] * vecX_pred[4, 8]) + (matB[5, 1] * vecU_pred[4, 1]) + (matB[5, 2] * vecU_pred[4, 2]) + (matB[5, 3] * vecU_pred[4, 3]) + (matB[5, 4] * vecU_pred[4, 4]);
vecX_pred[5, 6] := (matA[6, 1] * vecX_pred[4, 1]) + (matA[6, 2] * vecX_pred[4, 2]) + (matA[6, 3] * vecX_pred[4, 3]) + (matA[6, 4] * vecX_pred[4, 4]) + (matA[6, 5] * vecX_pred[4, 5]) + (matA[6, 6] * vecX_pred[4, 6]) + (matA[6, 7] * vecX_pred[4, 7]) + (matA[6, 8] * vecX_pred[4, 8]) + (matB[6, 1] * vecU_pred[4, 1]) + (matB[6, 2] * vecU_pred[4, 2]) + (matB[6, 3] * vecU_pred[4, 3]) + (matB[6, 4] * vecU_pred[4, 4]);
vecX_pred[5, 7] := (matA[7, 1] * vecX_pred[4, 1]) + (matA[7, 2] * vecX_pred[4, 2]) + (matA[7, 3] * vecX_pred[4, 3]) + (matA[7, 4] * vecX_pred[4, 4]) + (matA[7, 5] * vecX_pred[4, 5]) + (matA[7, 6] * vecX_pred[4, 6]) + (matA[7, 7] * vecX_pred[4, 7]) + (matA[7, 8] * vecX_pred[4, 8]) + (matB[7, 1] * vecU_pred[4, 1]) + (matB[7, 2] * vecU_pred[4, 2]) + (matB[7, 3] * vecU_pred[4, 3]) + (matB[7, 4] * vecU_pred[4, 4]);
vecX_pred[5, 8] := (matA[8, 1] * vecX_pred[4, 1]) + (matA[8, 2] * vecX_pred[4, 2]) + (matA[8, 3] * vecX_pred[4, 3]) + (matA[8, 4] * vecX_pred[4, 4]) + (matA[8, 5] * vecX_pred[4, 5]) + (matA[8, 6] * vecX_pred[4, 6]) + (matA[8, 7] * vecX_pred[4, 7]) + (matA[8, 8] * vecX_pred[4, 8]) + (matB[8, 1] * vecU_pred[4, 1]) + (matB[8, 2] * vecU_pred[4, 2]) + (matB[8, 3] * vecU_pred[4, 3]) + (matB[8, 4] * vecU_pred[4, 4]);

(* Forward State Step k=5 -> k+1=6 *)
vecX_pred[6, 1] := (matA[1, 1] * vecX_pred[5, 1]) + (matA[1, 2] * vecX_pred[5, 2]) + (matA[1, 3] * vecX_pred[5, 3]) + (matA[1, 4] * vecX_pred[5, 4]) + (matA[1, 5] * vecX_pred[5, 5]) + (matA[1, 6] * vecX_pred[5, 6]) + (matA[1, 7] * vecX_pred[5, 7]) + (matA[1, 8] * vecX_pred[5, 8]) + (matB[1, 1] * vecU_pred[5, 1]) + (matB[1, 2] * vecU_pred[5, 2]) + (matB[1, 3] * vecU_pred[5, 3]) + (matB[1, 4] * vecU_pred[5, 4]);
vecX_pred[6, 2] := (matA[2, 1] * vecX_pred[5, 1]) + (matA[2, 2] * vecX_pred[5, 2]) + (matA[2, 3] * vecX_pred[5, 3]) + (matA[2, 4] * vecX_pred[5, 4]) + (matA[2, 5] * vecX_pred[5, 5]) + (matA[2, 6] * vecX_pred[5, 6]) + (matA[2, 7] * vecX_pred[5, 7]) + (matA[2, 8] * vecX_pred[5, 8]) + (matB[2, 1] * vecU_pred[5, 1]) + (matB[2, 2] * vecU_pred[5, 2]) + (matB[2, 3] * vecU_pred[5, 3]) + (matB[2, 4] * vecU_pred[5, 4]);
vecX_pred[6, 3] := (matA[3, 1] * vecX_pred[5, 1]) + (matA[3, 2] * vecX_pred[5, 2]) + (matA[3, 3] * vecX_pred[5, 3]) + (matA[3, 4] * vecX_pred[5, 4]) + (matA[3, 5] * vecX_pred[5, 5]) + (matA[3, 6] * vecX_pred[5, 6]) + (matA[3, 7] * vecX_pred[5, 7]) + (matA[3, 8] * vecX_pred[5, 8]) + (matB[3, 1] * vecU_pred[5, 1]) + (matB[3, 2] * vecU_pred[5, 2]) + (matB[3, 3] * vecU_pred[5, 3]) + (matB[3, 4] * vecU_pred[5, 4]);
vecX_pred[6, 4] := (matA[4, 1] * vecX_pred[5, 1]) + (matA[4, 2] * vecX_pred[5, 2]) + (matA[4, 3] * vecX_pred[5, 3]) + (matA[4, 4] * vecX_pred[5, 4]) + (matA[4, 5] * vecX_pred[5, 5]) + (matA[4, 6] * vecX_pred[5, 6]) + (matA[4, 7] * vecX_pred[5, 7]) + (matA[4, 8] * vecX_pred[5, 8]) + (matB[4, 1] * vecU_pred[5, 1]) + (matB[4, 2] * vecU_pred[5, 2]) + (matB[4, 3] * vecU_pred[5, 3]) + (matB[4, 4] * vecU_pred[5, 4]);
vecX_pred[6, 5] := (matA[5, 1] * vecX_pred[5, 1]) + (matA[5, 2] * vecX_pred[5, 2]) + (matA[5, 3] * vecX_pred[5, 3]) + (matA[5, 4] * vecX_pred[5, 4]) + (matA[5, 5] * vecX_pred[5, 5]) + (matA[5, 6] * vecX_pred[5, 6]) + (matA[5, 7] * vecX_pred[5, 7]) + (matA[5, 8] * vecX_pred[5, 8]) + (matB[5, 1] * vecU_pred[5, 1]) + (matB[5, 2] * vecU_pred[5, 2]) + (matB[5, 3] * vecU_pred[5, 3]) + (matB[5, 4] * vecU_pred[5, 4]);
vecX_pred[6, 6] := (matA[6, 1] * vecX_pred[5, 1]) + (matA[6, 2] * vecX_pred[5, 2]) + (matA[6, 3] * vecX_pred[5, 3]) + (matA[6, 4] * vecX_pred[5, 4]) + (matA[6, 5] * vecX_pred[5, 5]) + (matA[6, 6] * vecX_pred[5, 6]) + (matA[6, 7] * vecX_pred[5, 7]) + (matA[6, 8] * vecX_pred[5, 8]) + (matB[6, 1] * vecU_pred[5, 1]) + (matB[6, 2] * vecU_pred[5, 2]) + (matB[6, 3] * vecU_pred[5, 3]) + (matB[6, 4] * vecU_pred[5, 4]);
vecX_pred[6, 7] := (matA[7, 1] * vecX_pred[5, 1]) + (matA[7, 2] * vecX_pred[5, 2]) + (matA[7, 3] * vecX_pred[5, 3]) + (matA[7, 4] * vecX_pred[5, 4]) + (matA[7, 5] * vecX_pred[5, 5]) + (matA[7, 6] * vecX_pred[5, 6]) + (matA[7, 7] * vecX_pred[5, 7]) + (matA[7, 8] * vecX_pred[5, 8]) + (matB[7, 1] * vecU_pred[5, 1]) + (matB[7, 2] * vecU_pred[5, 2]) + (matB[7, 3] * vecU_pred[5, 3]) + (matB[7, 4] * vecU_pred[5, 4]);
vecX_pred[6, 8] := (matA[8, 1] * vecX_pred[5, 1]) + (matA[8, 2] * vecX_pred[5, 2]) + (matA[8, 3] * vecX_pred[5, 3]) + (matA[8, 4] * vecX_pred[5, 4]) + (matA[8, 5] * vecX_pred[5, 5]) + (matA[8, 6] * vecX_pred[5, 6]) + (matA[8, 7] * vecX_pred[5, 7]) + (matA[8, 8] * vecX_pred[5, 8]) + (matB[8, 1] * vecU_pred[5, 1]) + (matB[8, 2] * vecU_pred[5, 2]) + (matB[8, 3] * vecU_pred[5, 3]) + (matB[8, 4] * vecU_pred[5, 4]);

(* Forward State Step k=6 -> k+1=7 *)
vecX_pred[7, 1] := (matA[1, 1] * vecX_pred[6, 1]) + (matA[1, 2] * vecX_pred[6, 2]) + (matA[1, 3] * vecX_pred[6, 3]) + (matA[1, 4] * vecX_pred[6, 4]) + (matA[1, 5] * vecX_pred[6, 5]) + (matA[1, 6] * vecX_pred[6, 6]) + (matA[1, 7] * vecX_pred[6, 7]) + (matA[1, 8] * vecX_pred[6, 8]) + (matB[1, 1] * vecU_pred[6, 1]) + (matB[1, 2] * vecU_pred[6, 2]) + (matB[1, 3] * vecU_pred[6, 3]) + (matB[1, 4] * vecU_pred[6, 4]);
vecX_pred[7, 2] := (matA[2, 1] * vecX_pred[6, 1]) + (matA[2, 2] * vecX_pred[6, 2]) + (matA[2, 3] * vecX_pred[6, 3]) + (matA[2, 4] * vecX_pred[6, 4]) + (matA[2, 5] * vecX_pred[6, 5]) + (matA[2, 6] * vecX_pred[6, 6]) + (matA[2, 7] * vecX_pred[6, 7]) + (matA[2, 8] * vecX_pred[6, 8]) + (matB[2, 1] * vecU_pred[6, 1]) + (matB[2, 2] * vecU_pred[6, 2]) + (matB[2, 3] * vecU_pred[6, 3]) + (matB[2, 4] * vecU_pred[6, 4]);
vecX_pred[7, 3] := (matA[3, 1] * vecX_pred[6, 1]) + (matA[3, 2] * vecX_pred[6, 2]) + (matA[3, 3] * vecX_pred[6, 3]) + (matA[3, 4] * vecX_pred[6, 4]) + (matA[3, 5] * vecX_pred[6, 5]) + (matA[3, 6] * vecX_pred[6, 6]) + (matA[3, 7] * vecX_pred[6, 7]) + (matA[3, 8] * vecX_pred[6, 8]) + (matB[3, 1] * vecU_pred[6, 1]) + (matB[3, 2] * vecU_pred[6, 2]) + (matB[3, 3] * vecU_pred[6, 3]) + (matB[3, 4] * vecU_pred[6, 4]);
vecX_pred[7, 4] := (matA[4, 1] * vecX_pred[6, 1]) + (matA[4, 2] * vecX_pred[6, 2]) + (matA[4, 3] * vecX_pred[6, 3]) + (matA[4, 4] * vecX_pred[6, 4]) + (matA[4, 5] * vecX_pred[6, 5]) + (matA[4, 6] * vecX_pred[6, 6]) + (matA[4, 7] * vecX_pred[6, 7]) + (matA[4, 8] * vecX_pred[6, 8]) + (matB[4, 1] * vecU_pred[6, 1]) + (matB[4, 2] * vecU_pred[6, 2]) + (matB[4, 3] * vecU_pred[6, 3]) + (matB[4, 4] * vecU_pred[6, 4]);
vecX_pred[7, 5] := (matA[5, 1] * vecX_pred[6, 1]) + (matA[5, 2] * vecX_pred[6, 2]) + (matA[5, 3] * vecX_pred[6, 3]) + (matA[5, 4] * vecX_pred[6, 4]) + (matA[5, 5] * vecX_pred[6, 5]) + (matA[5, 6] * vecX_pred[6, 6]) + (matA[5, 7] * vecX_pred[6, 7]) + (matA[5, 8] * vecX_pred[6, 8]) + (matB[5, 1] * vecU_pred[6, 1]) + (matB[5, 2] * vecU_pred[6, 2]) + (matB[5, 3] * vecU_pred[6, 3]) + (matB[5, 4] * vecU_pred[6, 4]);
vecX_pred[7, 6] := (matA[6, 1] * vecX_pred[6, 1]) + (matA[6, 2] * vecX_pred[6, 2]) + (matA[6, 3] * vecX_pred[6, 3]) + (matA[6, 4] * vecX_pred[6, 4]) + (matA[6, 5] * vecX_pred[6, 5]) + (matA[6, 6] * vecX_pred[6, 6]) + (matA[6, 7] * vecX_pred[6, 7]) + (matA[6, 8] * vecX_pred[6, 8]) + (matB[6, 1] * vecU_pred[6, 1]) + (matB[6, 2] * vecU_pred[6, 2]) + (matB[6, 3] * vecU_pred[6, 3]) + (matB[6, 4] * vecU_pred[6, 4]);
vecX_pred[7, 7] := (matA[7, 1] * vecX_pred[6, 1]) + (matA[7, 2] * vecX_pred[6, 2]) + (matA[7, 3] * vecX_pred[6, 3]) + (matA[7, 4] * vecX_pred[6, 4]) + (matA[7, 5] * vecX_pred[6, 5]) + (matA[7, 6] * vecX_pred[6, 6]) + (matA[7, 7] * vecX_pred[6, 7]) + (matA[7, 8] * vecX_pred[6, 8]) + (matB[7, 1] * vecU_pred[6, 1]) + (matB[7, 2] * vecU_pred[6, 2]) + (matB[7, 3] * vecU_pred[6, 3]) + (matB[7, 4] * vecU_pred[6, 4]);
vecX_pred[7, 8] := (matA[8, 1] * vecX_pred[6, 1]) + (matA[8, 2] * vecX_pred[6, 2]) + (matA[8, 3] * vecX_pred[6, 3]) + (matA[8, 4] * vecX_pred[6, 4]) + (matA[8, 5] * vecX_pred[6, 5]) + (matA[8, 6] * vecX_pred[6, 6]) + (matA[8, 7] * vecX_pred[6, 7]) + (matA[8, 8] * vecX_pred[6, 8]) + (matB[8, 1] * vecU_pred[6, 1]) + (matB[8, 2] * vecU_pred[6, 2]) + (matB[8, 3] * vecU_pred[6, 3]) + (matB[8, 4] * vecU_pred[6, 4]);

(* Forward State Step k=7 -> k+1=8 *)
vecX_pred[8, 1] := (matA[1, 1] * vecX_pred[7, 1]) + (matA[1, 2] * vecX_pred[7, 2]) + (matA[1, 3] * vecX_pred[7, 3]) + (matA[1, 4] * vecX_pred[7, 4]) + (matA[1, 5] * vecX_pred[7, 5]) + (matA[1, 6] * vecX_pred[7, 6]) + (matA[1, 7] * vecX_pred[7, 7]) + (matA[1, 8] * vecX_pred[7, 8]) + (matB[1, 1] * vecU_pred[7, 1]) + (matB[1, 2] * vecU_pred[7, 2]) + (matB[1, 3] * vecU_pred[7, 3]) + (matB[1, 4] * vecU_pred[7, 4]);
vecX_pred[8, 2] := (matA[2, 1] * vecX_pred[7, 1]) + (matA[2, 2] * vecX_pred[7, 2]) + (matA[2, 3] * vecX_pred[7, 3]) + (matA[2, 4] * vecX_pred[7, 4]) + (matA[2, 5] * vecX_pred[7, 5]) + (matA[2, 6] * vecX_pred[7, 6]) + (matA[2, 7] * vecX_pred[7, 7]) + (matA[2, 8] * vecX_pred[7, 8]) + (matB[2, 1] * vecU_pred[7, 1]) + (matB[2, 2] * vecU_pred[7, 2]) + (matB[2, 3] * vecU_pred[7, 3]) + (matB[2, 4] * vecU_pred[7, 4]);
vecX_pred[8, 3] := (matA[3, 1] * vecX_pred[7, 1]) + (matA[3, 2] * vecX_pred[7, 2]) + (matA[3, 3] * vecX_pred[7, 3]) + (matA[3, 4] * vecX_pred[7, 4]) + (matA[3, 5] * vecX_pred[7, 5]) + (matA[3, 6] * vecX_pred[7, 6]) + (matA[3, 7] * vecX_pred[7, 7]) + (matA[3, 8] * vecX_pred[7, 8]) + (matB[3, 1] * vecU_pred[7, 1]) + (matB[3, 2] * vecU_pred[7, 2]) + (matB[3, 3] * vecU_pred[7, 3]) + (matB[3, 4] * vecU_pred[7, 4]);
vecX_pred[8, 4] := (matA[4, 1] * vecX_pred[7, 1]) + (matA[4, 2] * vecX_pred[7, 2]) + (matA[4, 3] * vecX_pred[7, 3]) + (matA[4, 4] * vecX_pred[7, 4]) + (matA[4, 5] * vecX_pred[7, 5]) + (matA[4, 6] * vecX_pred[7, 6]) + (matA[4, 7] * vecX_pred[7, 7]) + (matA[4, 8] * vecX_pred[7, 8]) + (matB[4, 1] * vecU_pred[7, 1]) + (matB[4, 2] * vecU_pred[7, 2]) + (matB[4, 3] * vecU_pred[7, 3]) + (matB[4, 4] * vecU_pred[7, 4]);
vecX_pred[8, 5] := (matA[5, 1] * vecX_pred[7, 1]) + (matA[5, 2] * vecX_pred[7, 2]) + (matA[5, 3] * vecX_pred[7, 3]) + (matA[5, 4] * vecX_pred[7, 4]) + (matA[5, 5] * vecX_pred[7, 5]) + (matA[5, 6] * vecX_pred[7, 6]) + (matA[5, 7] * vecX_pred[7, 7]) + (matA[5, 8] * vecX_pred[7, 8]) + (matB[5, 1] * vecU_pred[7, 1]) + (matB[5, 2] * vecU_pred[7, 2]) + (matB[5, 3] * vecU_pred[7, 3]) + (matB[5, 4] * vecU_pred[7, 4]);
vecX_pred[8, 6] := (matA[6, 1] * vecX_pred[7, 1]) + (matA[6, 2] * vecX_pred[7, 2]) + (matA[6, 3] * vecX_pred[7, 3]) + (matA[6, 4] * vecX_pred[7, 4]) + (matA[6, 5] * vecX_pred[7, 5]) + (matA[6, 6] * vecX_pred[7, 6]) + (matA[6, 7] * vecX_pred[7, 7]) + (matA[6, 8] * vecX_pred[7, 8]) + (matB[6, 1] * vecU_pred[7, 1]) + (matB[6, 2] * vecU_pred[7, 2]) + (matB[6, 3] * vecU_pred[7, 3]) + (matB[6, 4] * vecU_pred[7, 4]);
vecX_pred[8, 7] := (matA[7, 1] * vecX_pred[7, 1]) + (matA[7, 2] * vecX_pred[7, 2]) + (matA[7, 3] * vecX_pred[7, 3]) + (matA[7, 4] * vecX_pred[7, 4]) + (matA[7, 5] * vecX_pred[7, 5]) + (matA[7, 6] * vecX_pred[7, 6]) + (matA[7, 7] * vecX_pred[7, 7]) + (matA[7, 8] * vecX_pred[7, 8]) + (matB[7, 1] * vecU_pred[7, 1]) + (matB[7, 2] * vecU_pred[7, 2]) + (matB[7, 3] * vecU_pred[7, 3]) + (matB[7, 4] * vecU_pred[7, 4]);
vecX_pred[8, 8] := (matA[8, 1] * vecX_pred[7, 1]) + (matA[8, 2] * vecX_pred[7, 2]) + (matA[8, 3] * vecX_pred[7, 3]) + (matA[8, 4] * vecX_pred[7, 4]) + (matA[8, 5] * vecX_pred[7, 5]) + (matA[8, 6] * vecX_pred[7, 6]) + (matA[8, 7] * vecX_pred[7, 7]) + (matA[8, 8] * vecX_pred[7, 8]) + (matB[8, 1] * vecU_pred[7, 1]) + (matB[8, 2] * vecU_pred[7, 2]) + (matB[8, 3] * vecU_pred[7, 3]) + (matB[8, 4] * vecU_pred[7, 4]);

(* Forward State Step k=8 -> k+1=9 *)
vecX_pred[9, 1] := (matA[1, 1] * vecX_pred[8, 1]) + (matA[1, 2] * vecX_pred[8, 2]) + (matA[1, 3] * vecX_pred[8, 3]) + (matA[1, 4] * vecX_pred[8, 4]) + (matA[1, 5] * vecX_pred[8, 5]) + (matA[1, 6] * vecX_pred[8, 6]) + (matA[1, 7] * vecX_pred[8, 7]) + (matA[1, 8] * vecX_pred[8, 8]) + (matB[1, 1] * vecU_pred[8, 1]) + (matB[1, 2] * vecU_pred[8, 2]) + (matB[1, 3] * vecU_pred[8, 3]) + (matB[1, 4] * vecU_pred[8, 4]);
vecX_pred[9, 2] := (matA[2, 1] * vecX_pred[8, 1]) + (matA[2, 2] * vecX_pred[8, 2]) + (matA[2, 3] * vecX_pred[8, 3]) + (matA[2, 4] * vecX_pred[8, 4]) + (matA[2, 5] * vecX_pred[8, 5]) + (matA[2, 6] * vecX_pred[8, 6]) + (matA[2, 7] * vecX_pred[8, 7]) + (matA[2, 8] * vecX_pred[8, 8]) + (matB[2, 1] * vecU_pred[8, 1]) + (matB[2, 2] * vecU_pred[8, 2]) + (matB[2, 3] * vecU_pred[8, 3]) + (matB[2, 4] * vecU_pred[8, 4]);
vecX_pred[9, 3] := (matA[3, 1] * vecX_pred[8, 1]) + (matA[3, 2] * vecX_pred[8, 2]) + (matA[3, 3] * vecX_pred[8, 3]) + (matA[3, 4] * vecX_pred[8, 4]) + (matA[3, 5] * vecX_pred[8, 5]) + (matA[3, 6] * vecX_pred[8, 6]) + (matA[3, 7] * vecX_pred[8, 7]) + (matA[3, 8] * vecX_pred[8, 8]) + (matB[3, 1] * vecU_pred[8, 1]) + (matB[3, 2] * vecU_pred[8, 2]) + (matB[3, 3] * vecU_pred[8, 3]) + (matB[3, 4] * vecU_pred[8, 4]);
vecX_pred[9, 4] := (matA[4, 1] * vecX_pred[8, 1]) + (matA[4, 2] * vecX_pred[8, 2]) + (matA[4, 3] * vecX_pred[8, 3]) + (matA[4, 4] * vecX_pred[8, 4]) + (matA[4, 5] * vecX_pred[8, 5]) + (matA[4, 6] * vecX_pred[8, 6]) + (matA[4, 7] * vecX_pred[8, 7]) + (matA[4, 8] * vecX_pred[8, 8]) + (matB[4, 1] * vecU_pred[8, 1]) + (matB[4, 2] * vecU_pred[8, 2]) + (matB[4, 3] * vecU_pred[8, 3]) + (matB[4, 4] * vecU_pred[8, 4]);
vecX_pred[9, 5] := (matA[5, 1] * vecX_pred[8, 1]) + (matA[5, 2] * vecX_pred[8, 2]) + (matA[5, 3] * vecX_pred[8, 3]) + (matA[5, 4] * vecX_pred[8, 4]) + (matA[5, 5] * vecX_pred[8, 5]) + (matA[5, 6] * vecX_pred[8, 6]) + (matA[5, 7] * vecX_pred[8, 7]) + (matA[5, 8] * vecX_pred[8, 8]) + (matB[5, 1] * vecU_pred[8, 1]) + (matB[5, 2] * vecU_pred[8, 2]) + (matB[5, 3] * vecU_pred[8, 3]) + (matB[5, 4] * vecU_pred[8, 4]);
vecX_pred[9, 6] := (matA[6, 1] * vecX_pred[8, 1]) + (matA[6, 2] * vecX_pred[8, 2]) + (matA[6, 3] * vecX_pred[8, 3]) + (matA[6, 4] * vecX_pred[8, 4]) + (matA[6, 5] * vecX_pred[8, 5]) + (matA[6, 6] * vecX_pred[8, 6]) + (matA[6, 7] * vecX_pred[8, 7]) + (matA[6, 8] * vecX_pred[8, 8]) + (matB[6, 1] * vecU_pred[8, 1]) + (matB[6, 2] * vecU_pred[8, 2]) + (matB[6, 3] * vecU_pred[8, 3]) + (matB[6, 4] * vecU_pred[8, 4]);
vecX_pred[9, 7] := (matA[7, 1] * vecX_pred[8, 1]) + (matA[7, 2] * vecX_pred[8, 2]) + (matA[7, 3] * vecX_pred[8, 3]) + (matA[7, 4] * vecX_pred[8, 4]) + (matA[7, 5] * vecX_pred[8, 5]) + (matA[7, 6] * vecX_pred[8, 6]) + (matA[7, 7] * vecX_pred[8, 7]) + (matA[7, 8] * vecX_pred[8, 8]) + (matB[7, 1] * vecU_pred[8, 1]) + (matB[7, 2] * vecU_pred[8, 2]) + (matB[7, 3] * vecU_pred[8, 3]) + (matB[7, 4] * vecU_pred[8, 4]);
vecX_pred[9, 8] := (matA[8, 1] * vecX_pred[8, 1]) + (matA[8, 2] * vecX_pred[8, 2]) + (matA[8, 3] * vecX_pred[8, 3]) + (matA[8, 4] * vecX_pred[8, 4]) + (matA[8, 5] * vecX_pred[8, 5]) + (matA[8, 6] * vecX_pred[8, 6]) + (matA[8, 7] * vecX_pred[8, 7]) + (matA[8, 8] * vecX_pred[8, 8]) + (matB[8, 1] * vecU_pred[8, 1]) + (matB[8, 2] * vecU_pred[8, 2]) + (matB[8, 3] * vecU_pred[8, 3]) + (matB[8, 4] * vecU_pred[8, 4]);

(* Forward State Step k=9 -> k+1=10 *)
vecX_pred[10, 1] := (matA[1, 1] * vecX_pred[9, 1]) + (matA[1, 2] * vecX_pred[9, 2]) + (matA[1, 3] * vecX_pred[9, 3]) + (matA[1, 4] * vecX_pred[9, 4]) + (matA[1, 5] * vecX_pred[9, 5]) + (matA[1, 6] * vecX_pred[9, 6]) + (matA[1, 7] * vecX_pred[9, 7]) + (matA[1, 8] * vecX_pred[9, 8]) + (matB[1, 1] * vecU_pred[9, 1]) + (matB[1, 2] * vecU_pred[9, 2]) + (matB[1, 3] * vecU_pred[9, 3]) + (matB[1, 4] * vecU_pred[9, 4]);
vecX_pred[10, 2] := (matA[2, 1] * vecX_pred[9, 1]) + (matA[2, 2] * vecX_pred[9, 2]) + (matA[2, 3] * vecX_pred[9, 3]) + (matA[2, 4] * vecX_pred[9, 4]) + (matA[2, 5] * vecX_pred[9, 5]) + (matA[2, 6] * vecX_pred[9, 6]) + (matA[2, 7] * vecX_pred[9, 7]) + (matA[2, 8] * vecX_pred[9, 8]) + (matB[2, 1] * vecU_pred[9, 1]) + (matB[2, 2] * vecU_pred[9, 2]) + (matB[2, 3] * vecU_pred[9, 3]) + (matB[2, 4] * vecU_pred[9, 4]);
vecX_pred[10, 3] := (matA[3, 1] * vecX_pred[9, 1]) + (matA[3, 2] * vecX_pred[9, 2]) + (matA[3, 3] * vecX_pred[9, 3]) + (matA[3, 4] * vecX_pred[9, 4]) + (matA[3, 5] * vecX_pred[9, 5]) + (matA[3, 6] * vecX_pred[9, 6]) + (matA[3, 7] * vecX_pred[9, 7]) + (matA[3, 8] * vecX_pred[9, 8]) + (matB[3, 1] * vecU_pred[9, 1]) + (matB[3, 2] * vecU_pred[9, 2]) + (matB[3, 3] * vecU_pred[9, 3]) + (matB[3, 4] * vecU_pred[9, 4]);
vecX_pred[10, 4] := (matA[4, 1] * vecX_pred[9, 1]) + (matA[4, 2] * vecX_pred[9, 2]) + (matA[4, 3] * vecX_pred[9, 3]) + (matA[4, 4] * vecX_pred[9, 4]) + (matA[4, 5] * vecX_pred[9, 5]) + (matA[4, 6] * vecX_pred[9, 6]) + (matA[4, 7] * vecX_pred[9, 7]) + (matA[4, 8] * vecX_pred[9, 8]) + (matB[4, 1] * vecU_pred[9, 1]) + (matB[4, 2] * vecU_pred[9, 2]) + (matB[4, 3] * vecU_pred[9, 3]) + (matB[4, 4] * vecU_pred[9, 4]);
vecX_pred[10, 5] := (matA[5, 1] * vecX_pred[9, 1]) + (matA[5, 2] * vecX_pred[9, 2]) + (matA[5, 3] * vecX_pred[9, 3]) + (matA[5, 4] * vecX_pred[9, 4]) + (matA[5, 5] * vecX_pred[9, 5]) + (matA[5, 6] * vecX_pred[9, 6]) + (matA[5, 7] * vecX_pred[9, 7]) + (matA[5, 8] * vecX_pred[9, 8]) + (matB[5, 1] * vecU_pred[9, 1]) + (matB[5, 2] * vecU_pred[9, 2]) + (matB[5, 3] * vecU_pred[9, 3]) + (matB[5, 4] * vecU_pred[9, 4]);
vecX_pred[10, 6] := (matA[6, 1] * vecX_pred[9, 1]) + (matA[6, 2] * vecX_pred[9, 2]) + (matA[6, 3] * vecX_pred[9, 3]) + (matA[6, 4] * vecX_pred[9, 4]) + (matA[6, 5] * vecX_pred[9, 5]) + (matA[6, 6] * vecX_pred[9, 6]) + (matA[6, 7] * vecX_pred[9, 7]) + (matA[6, 8] * vecX_pred[9, 8]) + (matB[6, 1] * vecU_pred[9, 1]) + (matB[6, 2] * vecU_pred[9, 2]) + (matB[6, 3] * vecU_pred[9, 3]) + (matB[6, 4] * vecU_pred[9, 4]);
vecX_pred[10, 7] := (matA[7, 1] * vecX_pred[9, 1]) + (matA[7, 2] * vecX_pred[9, 2]) + (matA[7, 3] * vecX_pred[9, 3]) + (matA[7, 4] * vecX_pred[9, 4]) + (matA[7, 5] * vecX_pred[9, 5]) + (matA[7, 6] * vecX_pred[9, 6]) + (matA[7, 7] * vecX_pred[9, 7]) + (matA[7, 8] * vecX_pred[9, 8]) + (matB[7, 1] * vecU_pred[9, 1]) + (matB[7, 2] * vecU_pred[9, 2]) + (matB[7, 3] * vecU_pred[9, 3]) + (matB[7, 4] * vecU_pred[9, 4]);
vecX_pred[10, 8] := (matA[8, 1] * vecX_pred[9, 1]) + (matA[8, 2] * vecX_pred[9, 2]) + (matA[8, 3] * vecX_pred[9, 3]) + (matA[8, 4] * vecX_pred[9, 4]) + (matA[8, 5] * vecX_pred[9, 5]) + (matA[8, 6] * vecX_pred[9, 6]) + (matA[8, 7] * vecX_pred[9, 7]) + (matA[8, 8] * vecX_pred[9, 8]) + (matB[8, 1] * vecU_pred[9, 1]) + (matB[8, 2] * vecU_pred[9, 2]) + (matB[8, 3] * vecU_pred[9, 3]) + (matB[8, 4] * vecU_pred[9, 4]);

(* --- Iteration 1: Terminal Costate Evaluation at Horizon Boundary k=10 --- *)
vecLambda[10, 1] := matP_diag[1] * (vecX_pred[10, 1] - (vecX_pred[10, 1]));
vecLambda[10, 2] := matP_diag[2] * (vecX_pred[10, 2] - (rRef_PlungerVel));
vecLambda[10, 3] := matP_diag[3] * (vecX_pred[10, 3] - (rRef_InjPres));
vecLambda[10, 4] := matP_diag[4] * (vecX_pred[10, 4] - (350.0));
vecLambda[10, 5] := matP_diag[5] * (vecX_pred[10, 5] - (100.0));
vecLambda[10, 6] := matP_diag[6] * (vecX_pred[10, 6] - (rRef_VacuumPres));
vecLambda[10, 7] := matP_diag[7] * (vecX_pred[10, 7] - (65.0));
vecLambda[10, 8] := matP_diag[8] * (vecX_pred[10, 8] - (150.0));

(* --- Iteration 1: Backward Adjoint Costate Propagation from k=9 Down to k=0 --- *)
(* Backward Adjoint Step k=9 from k+1=10 *)
vecLambda[9, 1] := (matQ_diag[1] * (vecX_pred[9, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[10, 1]) + (matA[2, 1] * vecLambda[10, 2]) + (matA[3, 1] * vecLambda[10, 3]) + (matA[4, 1] * vecLambda[10, 4]) + (matA[5, 1] * vecLambda[10, 5]) + (matA[6, 1] * vecLambda[10, 6]) + (matA[7, 1] * vecLambda[10, 7]) + (matA[8, 1] * vecLambda[10, 8]));
vecLambda[9, 2] := (matQ_diag[2] * (vecX_pred[9, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[10, 1]) + (matA[2, 2] * vecLambda[10, 2]) + (matA[3, 2] * vecLambda[10, 3]) + (matA[4, 2] * vecLambda[10, 4]) + (matA[5, 2] * vecLambda[10, 5]) + (matA[6, 2] * vecLambda[10, 6]) + (matA[7, 2] * vecLambda[10, 7]) + (matA[8, 2] * vecLambda[10, 8]));
vecLambda[9, 3] := (matQ_diag[3] * (vecX_pred[9, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[10, 1]) + (matA[2, 3] * vecLambda[10, 2]) + (matA[3, 3] * vecLambda[10, 3]) + (matA[4, 3] * vecLambda[10, 4]) + (matA[5, 3] * vecLambda[10, 5]) + (matA[6, 3] * vecLambda[10, 6]) + (matA[7, 3] * vecLambda[10, 7]) + (matA[8, 3] * vecLambda[10, 8]));
vecLambda[9, 4] := (matQ_diag[4] * (vecX_pred[9, 4] - (350.0))) + ((matA[1, 4] * vecLambda[10, 1]) + (matA[2, 4] * vecLambda[10, 2]) + (matA[3, 4] * vecLambda[10, 3]) + (matA[4, 4] * vecLambda[10, 4]) + (matA[5, 4] * vecLambda[10, 5]) + (matA[6, 4] * vecLambda[10, 6]) + (matA[7, 4] * vecLambda[10, 7]) + (matA[8, 4] * vecLambda[10, 8]));
vecLambda[9, 5] := (matQ_diag[5] * (vecX_pred[9, 5] - (100.0))) + ((matA[1, 5] * vecLambda[10, 1]) + (matA[2, 5] * vecLambda[10, 2]) + (matA[3, 5] * vecLambda[10, 3]) + (matA[4, 5] * vecLambda[10, 4]) + (matA[5, 5] * vecLambda[10, 5]) + (matA[6, 5] * vecLambda[10, 6]) + (matA[7, 5] * vecLambda[10, 7]) + (matA[8, 5] * vecLambda[10, 8]));
vecLambda[9, 6] := (matQ_diag[6] * (vecX_pred[9, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[10, 1]) + (matA[2, 6] * vecLambda[10, 2]) + (matA[3, 6] * vecLambda[10, 3]) + (matA[4, 6] * vecLambda[10, 4]) + (matA[5, 6] * vecLambda[10, 5]) + (matA[6, 6] * vecLambda[10, 6]) + (matA[7, 6] * vecLambda[10, 7]) + (matA[8, 6] * vecLambda[10, 8]));
vecLambda[9, 7] := (matQ_diag[7] * (vecX_pred[9, 7] - (65.0))) + ((matA[1, 7] * vecLambda[10, 1]) + (matA[2, 7] * vecLambda[10, 2]) + (matA[3, 7] * vecLambda[10, 3]) + (matA[4, 7] * vecLambda[10, 4]) + (matA[5, 7] * vecLambda[10, 5]) + (matA[6, 7] * vecLambda[10, 6]) + (matA[7, 7] * vecLambda[10, 7]) + (matA[8, 7] * vecLambda[10, 8]));
vecLambda[9, 8] := (matQ_diag[8] * (vecX_pred[9, 8] - (150.0))) + ((matA[1, 8] * vecLambda[10, 1]) + (matA[2, 8] * vecLambda[10, 2]) + (matA[3, 8] * vecLambda[10, 3]) + (matA[4, 8] * vecLambda[10, 4]) + (matA[5, 8] * vecLambda[10, 5]) + (matA[6, 8] * vecLambda[10, 6]) + (matA[7, 8] * vecLambda[10, 7]) + (matA[8, 8] * vecLambda[10, 8]));

(* Backward Adjoint Step k=8 from k+1=9 *)
vecLambda[8, 1] := (matQ_diag[1] * (vecX_pred[8, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[9, 1]) + (matA[2, 1] * vecLambda[9, 2]) + (matA[3, 1] * vecLambda[9, 3]) + (matA[4, 1] * vecLambda[9, 4]) + (matA[5, 1] * vecLambda[9, 5]) + (matA[6, 1] * vecLambda[9, 6]) + (matA[7, 1] * vecLambda[9, 7]) + (matA[8, 1] * vecLambda[9, 8]));
vecLambda[8, 2] := (matQ_diag[2] * (vecX_pred[8, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[9, 1]) + (matA[2, 2] * vecLambda[9, 2]) + (matA[3, 2] * vecLambda[9, 3]) + (matA[4, 2] * vecLambda[9, 4]) + (matA[5, 2] * vecLambda[9, 5]) + (matA[6, 2] * vecLambda[9, 6]) + (matA[7, 2] * vecLambda[9, 7]) + (matA[8, 2] * vecLambda[9, 8]));
vecLambda[8, 3] := (matQ_diag[3] * (vecX_pred[8, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[9, 1]) + (matA[2, 3] * vecLambda[9, 2]) + (matA[3, 3] * vecLambda[9, 3]) + (matA[4, 3] * vecLambda[9, 4]) + (matA[5, 3] * vecLambda[9, 5]) + (matA[6, 3] * vecLambda[9, 6]) + (matA[7, 3] * vecLambda[9, 7]) + (matA[8, 3] * vecLambda[9, 8]));
vecLambda[8, 4] := (matQ_diag[4] * (vecX_pred[8, 4] - (350.0))) + ((matA[1, 4] * vecLambda[9, 1]) + (matA[2, 4] * vecLambda[9, 2]) + (matA[3, 4] * vecLambda[9, 3]) + (matA[4, 4] * vecLambda[9, 4]) + (matA[5, 4] * vecLambda[9, 5]) + (matA[6, 4] * vecLambda[9, 6]) + (matA[7, 4] * vecLambda[9, 7]) + (matA[8, 4] * vecLambda[9, 8]));
vecLambda[8, 5] := (matQ_diag[5] * (vecX_pred[8, 5] - (100.0))) + ((matA[1, 5] * vecLambda[9, 1]) + (matA[2, 5] * vecLambda[9, 2]) + (matA[3, 5] * vecLambda[9, 3]) + (matA[4, 5] * vecLambda[9, 4]) + (matA[5, 5] * vecLambda[9, 5]) + (matA[6, 5] * vecLambda[9, 6]) + (matA[7, 5] * vecLambda[9, 7]) + (matA[8, 5] * vecLambda[9, 8]));
vecLambda[8, 6] := (matQ_diag[6] * (vecX_pred[8, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[9, 1]) + (matA[2, 6] * vecLambda[9, 2]) + (matA[3, 6] * vecLambda[9, 3]) + (matA[4, 6] * vecLambda[9, 4]) + (matA[5, 6] * vecLambda[9, 5]) + (matA[6, 6] * vecLambda[9, 6]) + (matA[7, 6] * vecLambda[9, 7]) + (matA[8, 6] * vecLambda[9, 8]));
vecLambda[8, 7] := (matQ_diag[7] * (vecX_pred[8, 7] - (65.0))) + ((matA[1, 7] * vecLambda[9, 1]) + (matA[2, 7] * vecLambda[9, 2]) + (matA[3, 7] * vecLambda[9, 3]) + (matA[4, 7] * vecLambda[9, 4]) + (matA[5, 7] * vecLambda[9, 5]) + (matA[6, 7] * vecLambda[9, 6]) + (matA[7, 7] * vecLambda[9, 7]) + (matA[8, 7] * vecLambda[9, 8]));
vecLambda[8, 8] := (matQ_diag[8] * (vecX_pred[8, 8] - (150.0))) + ((matA[1, 8] * vecLambda[9, 1]) + (matA[2, 8] * vecLambda[9, 2]) + (matA[3, 8] * vecLambda[9, 3]) + (matA[4, 8] * vecLambda[9, 4]) + (matA[5, 8] * vecLambda[9, 5]) + (matA[6, 8] * vecLambda[9, 6]) + (matA[7, 8] * vecLambda[9, 7]) + (matA[8, 8] * vecLambda[9, 8]));

(* Backward Adjoint Step k=7 from k+1=8 *)
vecLambda[7, 1] := (matQ_diag[1] * (vecX_pred[7, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[8, 1]) + (matA[2, 1] * vecLambda[8, 2]) + (matA[3, 1] * vecLambda[8, 3]) + (matA[4, 1] * vecLambda[8, 4]) + (matA[5, 1] * vecLambda[8, 5]) + (matA[6, 1] * vecLambda[8, 6]) + (matA[7, 1] * vecLambda[8, 7]) + (matA[8, 1] * vecLambda[8, 8]));
vecLambda[7, 2] := (matQ_diag[2] * (vecX_pred[7, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[8, 1]) + (matA[2, 2] * vecLambda[8, 2]) + (matA[3, 2] * vecLambda[8, 3]) + (matA[4, 2] * vecLambda[8, 4]) + (matA[5, 2] * vecLambda[8, 5]) + (matA[6, 2] * vecLambda[8, 6]) + (matA[7, 2] * vecLambda[8, 7]) + (matA[8, 2] * vecLambda[8, 8]));
vecLambda[7, 3] := (matQ_diag[3] * (vecX_pred[7, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[8, 1]) + (matA[2, 3] * vecLambda[8, 2]) + (matA[3, 3] * vecLambda[8, 3]) + (matA[4, 3] * vecLambda[8, 4]) + (matA[5, 3] * vecLambda[8, 5]) + (matA[6, 3] * vecLambda[8, 6]) + (matA[7, 3] * vecLambda[8, 7]) + (matA[8, 3] * vecLambda[8, 8]));
vecLambda[7, 4] := (matQ_diag[4] * (vecX_pred[7, 4] - (350.0))) + ((matA[1, 4] * vecLambda[8, 1]) + (matA[2, 4] * vecLambda[8, 2]) + (matA[3, 4] * vecLambda[8, 3]) + (matA[4, 4] * vecLambda[8, 4]) + (matA[5, 4] * vecLambda[8, 5]) + (matA[6, 4] * vecLambda[8, 6]) + (matA[7, 4] * vecLambda[8, 7]) + (matA[8, 4] * vecLambda[8, 8]));
vecLambda[7, 5] := (matQ_diag[5] * (vecX_pred[7, 5] - (100.0))) + ((matA[1, 5] * vecLambda[8, 1]) + (matA[2, 5] * vecLambda[8, 2]) + (matA[3, 5] * vecLambda[8, 3]) + (matA[4, 5] * vecLambda[8, 4]) + (matA[5, 5] * vecLambda[8, 5]) + (matA[6, 5] * vecLambda[8, 6]) + (matA[7, 5] * vecLambda[8, 7]) + (matA[8, 5] * vecLambda[8, 8]));
vecLambda[7, 6] := (matQ_diag[6] * (vecX_pred[7, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[8, 1]) + (matA[2, 6] * vecLambda[8, 2]) + (matA[3, 6] * vecLambda[8, 3]) + (matA[4, 6] * vecLambda[8, 4]) + (matA[5, 6] * vecLambda[8, 5]) + (matA[6, 6] * vecLambda[8, 6]) + (matA[7, 6] * vecLambda[8, 7]) + (matA[8, 6] * vecLambda[8, 8]));
vecLambda[7, 7] := (matQ_diag[7] * (vecX_pred[7, 7] - (65.0))) + ((matA[1, 7] * vecLambda[8, 1]) + (matA[2, 7] * vecLambda[8, 2]) + (matA[3, 7] * vecLambda[8, 3]) + (matA[4, 7] * vecLambda[8, 4]) + (matA[5, 7] * vecLambda[8, 5]) + (matA[6, 7] * vecLambda[8, 6]) + (matA[7, 7] * vecLambda[8, 7]) + (matA[8, 7] * vecLambda[8, 8]));
vecLambda[7, 8] := (matQ_diag[8] * (vecX_pred[7, 8] - (150.0))) + ((matA[1, 8] * vecLambda[8, 1]) + (matA[2, 8] * vecLambda[8, 2]) + (matA[3, 8] * vecLambda[8, 3]) + (matA[4, 8] * vecLambda[8, 4]) + (matA[5, 8] * vecLambda[8, 5]) + (matA[6, 8] * vecLambda[8, 6]) + (matA[7, 8] * vecLambda[8, 7]) + (matA[8, 8] * vecLambda[8, 8]));

(* Backward Adjoint Step k=6 from k+1=7 *)
vecLambda[6, 1] := (matQ_diag[1] * (vecX_pred[6, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[7, 1]) + (matA[2, 1] * vecLambda[7, 2]) + (matA[3, 1] * vecLambda[7, 3]) + (matA[4, 1] * vecLambda[7, 4]) + (matA[5, 1] * vecLambda[7, 5]) + (matA[6, 1] * vecLambda[7, 6]) + (matA[7, 1] * vecLambda[7, 7]) + (matA[8, 1] * vecLambda[7, 8]));
vecLambda[6, 2] := (matQ_diag[2] * (vecX_pred[6, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[7, 1]) + (matA[2, 2] * vecLambda[7, 2]) + (matA[3, 2] * vecLambda[7, 3]) + (matA[4, 2] * vecLambda[7, 4]) + (matA[5, 2] * vecLambda[7, 5]) + (matA[6, 2] * vecLambda[7, 6]) + (matA[7, 2] * vecLambda[7, 7]) + (matA[8, 2] * vecLambda[7, 8]));
vecLambda[6, 3] := (matQ_diag[3] * (vecX_pred[6, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[7, 1]) + (matA[2, 3] * vecLambda[7, 2]) + (matA[3, 3] * vecLambda[7, 3]) + (matA[4, 3] * vecLambda[7, 4]) + (matA[5, 3] * vecLambda[7, 5]) + (matA[6, 3] * vecLambda[7, 6]) + (matA[7, 3] * vecLambda[7, 7]) + (matA[8, 3] * vecLambda[7, 8]));
vecLambda[6, 4] := (matQ_diag[4] * (vecX_pred[6, 4] - (350.0))) + ((matA[1, 4] * vecLambda[7, 1]) + (matA[2, 4] * vecLambda[7, 2]) + (matA[3, 4] * vecLambda[7, 3]) + (matA[4, 4] * vecLambda[7, 4]) + (matA[5, 4] * vecLambda[7, 5]) + (matA[6, 4] * vecLambda[7, 6]) + (matA[7, 4] * vecLambda[7, 7]) + (matA[8, 4] * vecLambda[7, 8]));
vecLambda[6, 5] := (matQ_diag[5] * (vecX_pred[6, 5] - (100.0))) + ((matA[1, 5] * vecLambda[7, 1]) + (matA[2, 5] * vecLambda[7, 2]) + (matA[3, 5] * vecLambda[7, 3]) + (matA[4, 5] * vecLambda[7, 4]) + (matA[5, 5] * vecLambda[7, 5]) + (matA[6, 5] * vecLambda[7, 6]) + (matA[7, 5] * vecLambda[7, 7]) + (matA[8, 5] * vecLambda[7, 8]));
vecLambda[6, 6] := (matQ_diag[6] * (vecX_pred[6, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[7, 1]) + (matA[2, 6] * vecLambda[7, 2]) + (matA[3, 6] * vecLambda[7, 3]) + (matA[4, 6] * vecLambda[7, 4]) + (matA[5, 6] * vecLambda[7, 5]) + (matA[6, 6] * vecLambda[7, 6]) + (matA[7, 6] * vecLambda[7, 7]) + (matA[8, 6] * vecLambda[7, 8]));
vecLambda[6, 7] := (matQ_diag[7] * (vecX_pred[6, 7] - (65.0))) + ((matA[1, 7] * vecLambda[7, 1]) + (matA[2, 7] * vecLambda[7, 2]) + (matA[3, 7] * vecLambda[7, 3]) + (matA[4, 7] * vecLambda[7, 4]) + (matA[5, 7] * vecLambda[7, 5]) + (matA[6, 7] * vecLambda[7, 6]) + (matA[7, 7] * vecLambda[7, 7]) + (matA[8, 7] * vecLambda[7, 8]));
vecLambda[6, 8] := (matQ_diag[8] * (vecX_pred[6, 8] - (150.0))) + ((matA[1, 8] * vecLambda[7, 1]) + (matA[2, 8] * vecLambda[7, 2]) + (matA[3, 8] * vecLambda[7, 3]) + (matA[4, 8] * vecLambda[7, 4]) + (matA[5, 8] * vecLambda[7, 5]) + (matA[6, 8] * vecLambda[7, 6]) + (matA[7, 8] * vecLambda[7, 7]) + (matA[8, 8] * vecLambda[7, 8]));

(* Backward Adjoint Step k=5 from k+1=6 *)
vecLambda[5, 1] := (matQ_diag[1] * (vecX_pred[5, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[6, 1]) + (matA[2, 1] * vecLambda[6, 2]) + (matA[3, 1] * vecLambda[6, 3]) + (matA[4, 1] * vecLambda[6, 4]) + (matA[5, 1] * vecLambda[6, 5]) + (matA[6, 1] * vecLambda[6, 6]) + (matA[7, 1] * vecLambda[6, 7]) + (matA[8, 1] * vecLambda[6, 8]));
vecLambda[5, 2] := (matQ_diag[2] * (vecX_pred[5, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[6, 1]) + (matA[2, 2] * vecLambda[6, 2]) + (matA[3, 2] * vecLambda[6, 3]) + (matA[4, 2] * vecLambda[6, 4]) + (matA[5, 2] * vecLambda[6, 5]) + (matA[6, 2] * vecLambda[6, 6]) + (matA[7, 2] * vecLambda[6, 7]) + (matA[8, 2] * vecLambda[6, 8]));
vecLambda[5, 3] := (matQ_diag[3] * (vecX_pred[5, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[6, 1]) + (matA[2, 3] * vecLambda[6, 2]) + (matA[3, 3] * vecLambda[6, 3]) + (matA[4, 3] * vecLambda[6, 4]) + (matA[5, 3] * vecLambda[6, 5]) + (matA[6, 3] * vecLambda[6, 6]) + (matA[7, 3] * vecLambda[6, 7]) + (matA[8, 3] * vecLambda[6, 8]));
vecLambda[5, 4] := (matQ_diag[4] * (vecX_pred[5, 4] - (350.0))) + ((matA[1, 4] * vecLambda[6, 1]) + (matA[2, 4] * vecLambda[6, 2]) + (matA[3, 4] * vecLambda[6, 3]) + (matA[4, 4] * vecLambda[6, 4]) + (matA[5, 4] * vecLambda[6, 5]) + (matA[6, 4] * vecLambda[6, 6]) + (matA[7, 4] * vecLambda[6, 7]) + (matA[8, 4] * vecLambda[6, 8]));
vecLambda[5, 5] := (matQ_diag[5] * (vecX_pred[5, 5] - (100.0))) + ((matA[1, 5] * vecLambda[6, 1]) + (matA[2, 5] * vecLambda[6, 2]) + (matA[3, 5] * vecLambda[6, 3]) + (matA[4, 5] * vecLambda[6, 4]) + (matA[5, 5] * vecLambda[6, 5]) + (matA[6, 5] * vecLambda[6, 6]) + (matA[7, 5] * vecLambda[6, 7]) + (matA[8, 5] * vecLambda[6, 8]));
vecLambda[5, 6] := (matQ_diag[6] * (vecX_pred[5, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[6, 1]) + (matA[2, 6] * vecLambda[6, 2]) + (matA[3, 6] * vecLambda[6, 3]) + (matA[4, 6] * vecLambda[6, 4]) + (matA[5, 6] * vecLambda[6, 5]) + (matA[6, 6] * vecLambda[6, 6]) + (matA[7, 6] * vecLambda[6, 7]) + (matA[8, 6] * vecLambda[6, 8]));
vecLambda[5, 7] := (matQ_diag[7] * (vecX_pred[5, 7] - (65.0))) + ((matA[1, 7] * vecLambda[6, 1]) + (matA[2, 7] * vecLambda[6, 2]) + (matA[3, 7] * vecLambda[6, 3]) + (matA[4, 7] * vecLambda[6, 4]) + (matA[5, 7] * vecLambda[6, 5]) + (matA[6, 7] * vecLambda[6, 6]) + (matA[7, 7] * vecLambda[6, 7]) + (matA[8, 7] * vecLambda[6, 8]));
vecLambda[5, 8] := (matQ_diag[8] * (vecX_pred[5, 8] - (150.0))) + ((matA[1, 8] * vecLambda[6, 1]) + (matA[2, 8] * vecLambda[6, 2]) + (matA[3, 8] * vecLambda[6, 3]) + (matA[4, 8] * vecLambda[6, 4]) + (matA[5, 8] * vecLambda[6, 5]) + (matA[6, 8] * vecLambda[6, 6]) + (matA[7, 8] * vecLambda[6, 7]) + (matA[8, 8] * vecLambda[6, 8]));

(* Backward Adjoint Step k=4 from k+1=5 *)
vecLambda[4, 1] := (matQ_diag[1] * (vecX_pred[4, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[5, 1]) + (matA[2, 1] * vecLambda[5, 2]) + (matA[3, 1] * vecLambda[5, 3]) + (matA[4, 1] * vecLambda[5, 4]) + (matA[5, 1] * vecLambda[5, 5]) + (matA[6, 1] * vecLambda[5, 6]) + (matA[7, 1] * vecLambda[5, 7]) + (matA[8, 1] * vecLambda[5, 8]));
vecLambda[4, 2] := (matQ_diag[2] * (vecX_pred[4, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[5, 1]) + (matA[2, 2] * vecLambda[5, 2]) + (matA[3, 2] * vecLambda[5, 3]) + (matA[4, 2] * vecLambda[5, 4]) + (matA[5, 2] * vecLambda[5, 5]) + (matA[6, 2] * vecLambda[5, 6]) + (matA[7, 2] * vecLambda[5, 7]) + (matA[8, 2] * vecLambda[5, 8]));
vecLambda[4, 3] := (matQ_diag[3] * (vecX_pred[4, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[5, 1]) + (matA[2, 3] * vecLambda[5, 2]) + (matA[3, 3] * vecLambda[5, 3]) + (matA[4, 3] * vecLambda[5, 4]) + (matA[5, 3] * vecLambda[5, 5]) + (matA[6, 3] * vecLambda[5, 6]) + (matA[7, 3] * vecLambda[5, 7]) + (matA[8, 3] * vecLambda[5, 8]));
vecLambda[4, 4] := (matQ_diag[4] * (vecX_pred[4, 4] - (350.0))) + ((matA[1, 4] * vecLambda[5, 1]) + (matA[2, 4] * vecLambda[5, 2]) + (matA[3, 4] * vecLambda[5, 3]) + (matA[4, 4] * vecLambda[5, 4]) + (matA[5, 4] * vecLambda[5, 5]) + (matA[6, 4] * vecLambda[5, 6]) + (matA[7, 4] * vecLambda[5, 7]) + (matA[8, 4] * vecLambda[5, 8]));
vecLambda[4, 5] := (matQ_diag[5] * (vecX_pred[4, 5] - (100.0))) + ((matA[1, 5] * vecLambda[5, 1]) + (matA[2, 5] * vecLambda[5, 2]) + (matA[3, 5] * vecLambda[5, 3]) + (matA[4, 5] * vecLambda[5, 4]) + (matA[5, 5] * vecLambda[5, 5]) + (matA[6, 5] * vecLambda[5, 6]) + (matA[7, 5] * vecLambda[5, 7]) + (matA[8, 5] * vecLambda[5, 8]));
vecLambda[4, 6] := (matQ_diag[6] * (vecX_pred[4, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[5, 1]) + (matA[2, 6] * vecLambda[5, 2]) + (matA[3, 6] * vecLambda[5, 3]) + (matA[4, 6] * vecLambda[5, 4]) + (matA[5, 6] * vecLambda[5, 5]) + (matA[6, 6] * vecLambda[5, 6]) + (matA[7, 6] * vecLambda[5, 7]) + (matA[8, 6] * vecLambda[5, 8]));
vecLambda[4, 7] := (matQ_diag[7] * (vecX_pred[4, 7] - (65.0))) + ((matA[1, 7] * vecLambda[5, 1]) + (matA[2, 7] * vecLambda[5, 2]) + (matA[3, 7] * vecLambda[5, 3]) + (matA[4, 7] * vecLambda[5, 4]) + (matA[5, 7] * vecLambda[5, 5]) + (matA[6, 7] * vecLambda[5, 6]) + (matA[7, 7] * vecLambda[5, 7]) + (matA[8, 7] * vecLambda[5, 8]));
vecLambda[4, 8] := (matQ_diag[8] * (vecX_pred[4, 8] - (150.0))) + ((matA[1, 8] * vecLambda[5, 1]) + (matA[2, 8] * vecLambda[5, 2]) + (matA[3, 8] * vecLambda[5, 3]) + (matA[4, 8] * vecLambda[5, 4]) + (matA[5, 8] * vecLambda[5, 5]) + (matA[6, 8] * vecLambda[5, 6]) + (matA[7, 8] * vecLambda[5, 7]) + (matA[8, 8] * vecLambda[5, 8]));

(* Backward Adjoint Step k=3 from k+1=4 *)
vecLambda[3, 1] := (matQ_diag[1] * (vecX_pred[3, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[4, 1]) + (matA[2, 1] * vecLambda[4, 2]) + (matA[3, 1] * vecLambda[4, 3]) + (matA[4, 1] * vecLambda[4, 4]) + (matA[5, 1] * vecLambda[4, 5]) + (matA[6, 1] * vecLambda[4, 6]) + (matA[7, 1] * vecLambda[4, 7]) + (matA[8, 1] * vecLambda[4, 8]));
vecLambda[3, 2] := (matQ_diag[2] * (vecX_pred[3, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[4, 1]) + (matA[2, 2] * vecLambda[4, 2]) + (matA[3, 2] * vecLambda[4, 3]) + (matA[4, 2] * vecLambda[4, 4]) + (matA[5, 2] * vecLambda[4, 5]) + (matA[6, 2] * vecLambda[4, 6]) + (matA[7, 2] * vecLambda[4, 7]) + (matA[8, 2] * vecLambda[4, 8]));
vecLambda[3, 3] := (matQ_diag[3] * (vecX_pred[3, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[4, 1]) + (matA[2, 3] * vecLambda[4, 2]) + (matA[3, 3] * vecLambda[4, 3]) + (matA[4, 3] * vecLambda[4, 4]) + (matA[5, 3] * vecLambda[4, 5]) + (matA[6, 3] * vecLambda[4, 6]) + (matA[7, 3] * vecLambda[4, 7]) + (matA[8, 3] * vecLambda[4, 8]));
vecLambda[3, 4] := (matQ_diag[4] * (vecX_pred[3, 4] - (350.0))) + ((matA[1, 4] * vecLambda[4, 1]) + (matA[2, 4] * vecLambda[4, 2]) + (matA[3, 4] * vecLambda[4, 3]) + (matA[4, 4] * vecLambda[4, 4]) + (matA[5, 4] * vecLambda[4, 5]) + (matA[6, 4] * vecLambda[4, 6]) + (matA[7, 4] * vecLambda[4, 7]) + (matA[8, 4] * vecLambda[4, 8]));
vecLambda[3, 5] := (matQ_diag[5] * (vecX_pred[3, 5] - (100.0))) + ((matA[1, 5] * vecLambda[4, 1]) + (matA[2, 5] * vecLambda[4, 2]) + (matA[3, 5] * vecLambda[4, 3]) + (matA[4, 5] * vecLambda[4, 4]) + (matA[5, 5] * vecLambda[4, 5]) + (matA[6, 5] * vecLambda[4, 6]) + (matA[7, 5] * vecLambda[4, 7]) + (matA[8, 5] * vecLambda[4, 8]));
vecLambda[3, 6] := (matQ_diag[6] * (vecX_pred[3, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[4, 1]) + (matA[2, 6] * vecLambda[4, 2]) + (matA[3, 6] * vecLambda[4, 3]) + (matA[4, 6] * vecLambda[4, 4]) + (matA[5, 6] * vecLambda[4, 5]) + (matA[6, 6] * vecLambda[4, 6]) + (matA[7, 6] * vecLambda[4, 7]) + (matA[8, 6] * vecLambda[4, 8]));
vecLambda[3, 7] := (matQ_diag[7] * (vecX_pred[3, 7] - (65.0))) + ((matA[1, 7] * vecLambda[4, 1]) + (matA[2, 7] * vecLambda[4, 2]) + (matA[3, 7] * vecLambda[4, 3]) + (matA[4, 7] * vecLambda[4, 4]) + (matA[5, 7] * vecLambda[4, 5]) + (matA[6, 7] * vecLambda[4, 6]) + (matA[7, 7] * vecLambda[4, 7]) + (matA[8, 7] * vecLambda[4, 8]));
vecLambda[3, 8] := (matQ_diag[8] * (vecX_pred[3, 8] - (150.0))) + ((matA[1, 8] * vecLambda[4, 1]) + (matA[2, 8] * vecLambda[4, 2]) + (matA[3, 8] * vecLambda[4, 3]) + (matA[4, 8] * vecLambda[4, 4]) + (matA[5, 8] * vecLambda[4, 5]) + (matA[6, 8] * vecLambda[4, 6]) + (matA[7, 8] * vecLambda[4, 7]) + (matA[8, 8] * vecLambda[4, 8]));

(* Backward Adjoint Step k=2 from k+1=3 *)
vecLambda[2, 1] := (matQ_diag[1] * (vecX_pred[2, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[3, 1]) + (matA[2, 1] * vecLambda[3, 2]) + (matA[3, 1] * vecLambda[3, 3]) + (matA[4, 1] * vecLambda[3, 4]) + (matA[5, 1] * vecLambda[3, 5]) + (matA[6, 1] * vecLambda[3, 6]) + (matA[7, 1] * vecLambda[3, 7]) + (matA[8, 1] * vecLambda[3, 8]));
vecLambda[2, 2] := (matQ_diag[2] * (vecX_pred[2, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[3, 1]) + (matA[2, 2] * vecLambda[3, 2]) + (matA[3, 2] * vecLambda[3, 3]) + (matA[4, 2] * vecLambda[3, 4]) + (matA[5, 2] * vecLambda[3, 5]) + (matA[6, 2] * vecLambda[3, 6]) + (matA[7, 2] * vecLambda[3, 7]) + (matA[8, 2] * vecLambda[3, 8]));
vecLambda[2, 3] := (matQ_diag[3] * (vecX_pred[2, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[3, 1]) + (matA[2, 3] * vecLambda[3, 2]) + (matA[3, 3] * vecLambda[3, 3]) + (matA[4, 3] * vecLambda[3, 4]) + (matA[5, 3] * vecLambda[3, 5]) + (matA[6, 3] * vecLambda[3, 6]) + (matA[7, 3] * vecLambda[3, 7]) + (matA[8, 3] * vecLambda[3, 8]));
vecLambda[2, 4] := (matQ_diag[4] * (vecX_pred[2, 4] - (350.0))) + ((matA[1, 4] * vecLambda[3, 1]) + (matA[2, 4] * vecLambda[3, 2]) + (matA[3, 4] * vecLambda[3, 3]) + (matA[4, 4] * vecLambda[3, 4]) + (matA[5, 4] * vecLambda[3, 5]) + (matA[6, 4] * vecLambda[3, 6]) + (matA[7, 4] * vecLambda[3, 7]) + (matA[8, 4] * vecLambda[3, 8]));
vecLambda[2, 5] := (matQ_diag[5] * (vecX_pred[2, 5] - (100.0))) + ((matA[1, 5] * vecLambda[3, 1]) + (matA[2, 5] * vecLambda[3, 2]) + (matA[3, 5] * vecLambda[3, 3]) + (matA[4, 5] * vecLambda[3, 4]) + (matA[5, 5] * vecLambda[3, 5]) + (matA[6, 5] * vecLambda[3, 6]) + (matA[7, 5] * vecLambda[3, 7]) + (matA[8, 5] * vecLambda[3, 8]));
vecLambda[2, 6] := (matQ_diag[6] * (vecX_pred[2, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[3, 1]) + (matA[2, 6] * vecLambda[3, 2]) + (matA[3, 6] * vecLambda[3, 3]) + (matA[4, 6] * vecLambda[3, 4]) + (matA[5, 6] * vecLambda[3, 5]) + (matA[6, 6] * vecLambda[3, 6]) + (matA[7, 6] * vecLambda[3, 7]) + (matA[8, 6] * vecLambda[3, 8]));
vecLambda[2, 7] := (matQ_diag[7] * (vecX_pred[2, 7] - (65.0))) + ((matA[1, 7] * vecLambda[3, 1]) + (matA[2, 7] * vecLambda[3, 2]) + (matA[3, 7] * vecLambda[3, 3]) + (matA[4, 7] * vecLambda[3, 4]) + (matA[5, 7] * vecLambda[3, 5]) + (matA[6, 7] * vecLambda[3, 6]) + (matA[7, 7] * vecLambda[3, 7]) + (matA[8, 7] * vecLambda[3, 8]));
vecLambda[2, 8] := (matQ_diag[8] * (vecX_pred[2, 8] - (150.0))) + ((matA[1, 8] * vecLambda[3, 1]) + (matA[2, 8] * vecLambda[3, 2]) + (matA[3, 8] * vecLambda[3, 3]) + (matA[4, 8] * vecLambda[3, 4]) + (matA[5, 8] * vecLambda[3, 5]) + (matA[6, 8] * vecLambda[3, 6]) + (matA[7, 8] * vecLambda[3, 7]) + (matA[8, 8] * vecLambda[3, 8]));

(* Backward Adjoint Step k=1 from k+1=2 *)
vecLambda[1, 1] := (matQ_diag[1] * (vecX_pred[1, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[2, 1]) + (matA[2, 1] * vecLambda[2, 2]) + (matA[3, 1] * vecLambda[2, 3]) + (matA[4, 1] * vecLambda[2, 4]) + (matA[5, 1] * vecLambda[2, 5]) + (matA[6, 1] * vecLambda[2, 6]) + (matA[7, 1] * vecLambda[2, 7]) + (matA[8, 1] * vecLambda[2, 8]));
vecLambda[1, 2] := (matQ_diag[2] * (vecX_pred[1, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[2, 1]) + (matA[2, 2] * vecLambda[2, 2]) + (matA[3, 2] * vecLambda[2, 3]) + (matA[4, 2] * vecLambda[2, 4]) + (matA[5, 2] * vecLambda[2, 5]) + (matA[6, 2] * vecLambda[2, 6]) + (matA[7, 2] * vecLambda[2, 7]) + (matA[8, 2] * vecLambda[2, 8]));
vecLambda[1, 3] := (matQ_diag[3] * (vecX_pred[1, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[2, 1]) + (matA[2, 3] * vecLambda[2, 2]) + (matA[3, 3] * vecLambda[2, 3]) + (matA[4, 3] * vecLambda[2, 4]) + (matA[5, 3] * vecLambda[2, 5]) + (matA[6, 3] * vecLambda[2, 6]) + (matA[7, 3] * vecLambda[2, 7]) + (matA[8, 3] * vecLambda[2, 8]));
vecLambda[1, 4] := (matQ_diag[4] * (vecX_pred[1, 4] - (350.0))) + ((matA[1, 4] * vecLambda[2, 1]) + (matA[2, 4] * vecLambda[2, 2]) + (matA[3, 4] * vecLambda[2, 3]) + (matA[4, 4] * vecLambda[2, 4]) + (matA[5, 4] * vecLambda[2, 5]) + (matA[6, 4] * vecLambda[2, 6]) + (matA[7, 4] * vecLambda[2, 7]) + (matA[8, 4] * vecLambda[2, 8]));
vecLambda[1, 5] := (matQ_diag[5] * (vecX_pred[1, 5] - (100.0))) + ((matA[1, 5] * vecLambda[2, 1]) + (matA[2, 5] * vecLambda[2, 2]) + (matA[3, 5] * vecLambda[2, 3]) + (matA[4, 5] * vecLambda[2, 4]) + (matA[5, 5] * vecLambda[2, 5]) + (matA[6, 5] * vecLambda[2, 6]) + (matA[7, 5] * vecLambda[2, 7]) + (matA[8, 5] * vecLambda[2, 8]));
vecLambda[1, 6] := (matQ_diag[6] * (vecX_pred[1, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[2, 1]) + (matA[2, 6] * vecLambda[2, 2]) + (matA[3, 6] * vecLambda[2, 3]) + (matA[4, 6] * vecLambda[2, 4]) + (matA[5, 6] * vecLambda[2, 5]) + (matA[6, 6] * vecLambda[2, 6]) + (matA[7, 6] * vecLambda[2, 7]) + (matA[8, 6] * vecLambda[2, 8]));
vecLambda[1, 7] := (matQ_diag[7] * (vecX_pred[1, 7] - (65.0))) + ((matA[1, 7] * vecLambda[2, 1]) + (matA[2, 7] * vecLambda[2, 2]) + (matA[3, 7] * vecLambda[2, 3]) + (matA[4, 7] * vecLambda[2, 4]) + (matA[5, 7] * vecLambda[2, 5]) + (matA[6, 7] * vecLambda[2, 6]) + (matA[7, 7] * vecLambda[2, 7]) + (matA[8, 7] * vecLambda[2, 8]));
vecLambda[1, 8] := (matQ_diag[8] * (vecX_pred[1, 8] - (150.0))) + ((matA[1, 8] * vecLambda[2, 1]) + (matA[2, 8] * vecLambda[2, 2]) + (matA[3, 8] * vecLambda[2, 3]) + (matA[4, 8] * vecLambda[2, 4]) + (matA[5, 8] * vecLambda[2, 5]) + (matA[6, 8] * vecLambda[2, 6]) + (matA[7, 8] * vecLambda[2, 7]) + (matA[8, 8] * vecLambda[2, 8]));

(* Backward Adjoint Step k=0 from k+1=1 *)
vecLambda[0, 1] := (matQ_diag[1] * (vecX_pred[0, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[1, 1]) + (matA[2, 1] * vecLambda[1, 2]) + (matA[3, 1] * vecLambda[1, 3]) + (matA[4, 1] * vecLambda[1, 4]) + (matA[5, 1] * vecLambda[1, 5]) + (matA[6, 1] * vecLambda[1, 6]) + (matA[7, 1] * vecLambda[1, 7]) + (matA[8, 1] * vecLambda[1, 8]));
vecLambda[0, 2] := (matQ_diag[2] * (vecX_pred[0, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[1, 1]) + (matA[2, 2] * vecLambda[1, 2]) + (matA[3, 2] * vecLambda[1, 3]) + (matA[4, 2] * vecLambda[1, 4]) + (matA[5, 2] * vecLambda[1, 5]) + (matA[6, 2] * vecLambda[1, 6]) + (matA[7, 2] * vecLambda[1, 7]) + (matA[8, 2] * vecLambda[1, 8]));
vecLambda[0, 3] := (matQ_diag[3] * (vecX_pred[0, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[1, 1]) + (matA[2, 3] * vecLambda[1, 2]) + (matA[3, 3] * vecLambda[1, 3]) + (matA[4, 3] * vecLambda[1, 4]) + (matA[5, 3] * vecLambda[1, 5]) + (matA[6, 3] * vecLambda[1, 6]) + (matA[7, 3] * vecLambda[1, 7]) + (matA[8, 3] * vecLambda[1, 8]));
vecLambda[0, 4] := (matQ_diag[4] * (vecX_pred[0, 4] - (350.0))) + ((matA[1, 4] * vecLambda[1, 1]) + (matA[2, 4] * vecLambda[1, 2]) + (matA[3, 4] * vecLambda[1, 3]) + (matA[4, 4] * vecLambda[1, 4]) + (matA[5, 4] * vecLambda[1, 5]) + (matA[6, 4] * vecLambda[1, 6]) + (matA[7, 4] * vecLambda[1, 7]) + (matA[8, 4] * vecLambda[1, 8]));
vecLambda[0, 5] := (matQ_diag[5] * (vecX_pred[0, 5] - (100.0))) + ((matA[1, 5] * vecLambda[1, 1]) + (matA[2, 5] * vecLambda[1, 2]) + (matA[3, 5] * vecLambda[1, 3]) + (matA[4, 5] * vecLambda[1, 4]) + (matA[5, 5] * vecLambda[1, 5]) + (matA[6, 5] * vecLambda[1, 6]) + (matA[7, 5] * vecLambda[1, 7]) + (matA[8, 5] * vecLambda[1, 8]));
vecLambda[0, 6] := (matQ_diag[6] * (vecX_pred[0, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[1, 1]) + (matA[2, 6] * vecLambda[1, 2]) + (matA[3, 6] * vecLambda[1, 3]) + (matA[4, 6] * vecLambda[1, 4]) + (matA[5, 6] * vecLambda[1, 5]) + (matA[6, 6] * vecLambda[1, 6]) + (matA[7, 6] * vecLambda[1, 7]) + (matA[8, 6] * vecLambda[1, 8]));
vecLambda[0, 7] := (matQ_diag[7] * (vecX_pred[0, 7] - (65.0))) + ((matA[1, 7] * vecLambda[1, 1]) + (matA[2, 7] * vecLambda[1, 2]) + (matA[3, 7] * vecLambda[1, 3]) + (matA[4, 7] * vecLambda[1, 4]) + (matA[5, 7] * vecLambda[1, 5]) + (matA[6, 7] * vecLambda[1, 6]) + (matA[7, 7] * vecLambda[1, 7]) + (matA[8, 7] * vecLambda[1, 8]));
vecLambda[0, 8] := (matQ_diag[8] * (vecX_pred[0, 8] - (150.0))) + ((matA[1, 8] * vecLambda[1, 1]) + (matA[2, 8] * vecLambda[1, 2]) + (matA[3, 8] * vecLambda[1, 3]) + (matA[4, 8] * vecLambda[1, 4]) + (matA[5, 8] * vecLambda[1, 5]) + (matA[6, 8] * vecLambda[1, 6]) + (matA[7, 8] * vecLambda[1, 7]) + (matA[8, 8] * vecLambda[1, 8]));

(* --- Iteration 1: Actuator Gradient Evaluation across Horizon k=0 to 9 --- *)
(* Gradient Step k=0 *)
vecGradU[0, 1] := (matR_diag[1] * vecU_pred[0, 1]) + ((matB[1, 1] * vecLambda[1, 1]) + (matB[2, 1] * vecLambda[1, 2]) + (matB[3, 1] * vecLambda[1, 3]) + (matB[4, 1] * vecLambda[1, 4]) + (matB[5, 1] * vecLambda[1, 5]) + (matB[6, 1] * vecLambda[1, 6]) + (matB[7, 1] * vecLambda[1, 7]) + (matB[8, 1] * vecLambda[1, 8]));
vecGradU[0, 2] := (matR_diag[2] * vecU_pred[0, 2]) + ((matB[1, 2] * vecLambda[1, 1]) + (matB[2, 2] * vecLambda[1, 2]) + (matB[3, 2] * vecLambda[1, 3]) + (matB[4, 2] * vecLambda[1, 4]) + (matB[5, 2] * vecLambda[1, 5]) + (matB[6, 2] * vecLambda[1, 6]) + (matB[7, 2] * vecLambda[1, 7]) + (matB[8, 2] * vecLambda[1, 8]));
vecGradU[0, 3] := (matR_diag[3] * vecU_pred[0, 3]) + ((matB[1, 3] * vecLambda[1, 1]) + (matB[2, 3] * vecLambda[1, 2]) + (matB[3, 3] * vecLambda[1, 3]) + (matB[4, 3] * vecLambda[1, 4]) + (matB[5, 3] * vecLambda[1, 5]) + (matB[6, 3] * vecLambda[1, 6]) + (matB[7, 3] * vecLambda[1, 7]) + (matB[8, 3] * vecLambda[1, 8]));
vecGradU[0, 4] := (matR_diag[4] * vecU_pred[0, 4]) + ((matB[1, 4] * vecLambda[1, 1]) + (matB[2, 4] * vecLambda[1, 2]) + (matB[3, 4] * vecLambda[1, 3]) + (matB[4, 4] * vecLambda[1, 4]) + (matB[5, 4] * vecLambda[1, 5]) + (matB[6, 4] * vecLambda[1, 6]) + (matB[7, 4] * vecLambda[1, 7]) + (matB[8, 4] * vecLambda[1, 8]));

(* Gradient Step k=1 *)
vecGradU[1, 1] := (matR_diag[1] * vecU_pred[1, 1]) + ((matB[1, 1] * vecLambda[2, 1]) + (matB[2, 1] * vecLambda[2, 2]) + (matB[3, 1] * vecLambda[2, 3]) + (matB[4, 1] * vecLambda[2, 4]) + (matB[5, 1] * vecLambda[2, 5]) + (matB[6, 1] * vecLambda[2, 6]) + (matB[7, 1] * vecLambda[2, 7]) + (matB[8, 1] * vecLambda[2, 8]));
vecGradU[1, 2] := (matR_diag[2] * vecU_pred[1, 2]) + ((matB[1, 2] * vecLambda[2, 1]) + (matB[2, 2] * vecLambda[2, 2]) + (matB[3, 2] * vecLambda[2, 3]) + (matB[4, 2] * vecLambda[2, 4]) + (matB[5, 2] * vecLambda[2, 5]) + (matB[6, 2] * vecLambda[2, 6]) + (matB[7, 2] * vecLambda[2, 7]) + (matB[8, 2] * vecLambda[2, 8]));
vecGradU[1, 3] := (matR_diag[3] * vecU_pred[1, 3]) + ((matB[1, 3] * vecLambda[2, 1]) + (matB[2, 3] * vecLambda[2, 2]) + (matB[3, 3] * vecLambda[2, 3]) + (matB[4, 3] * vecLambda[2, 4]) + (matB[5, 3] * vecLambda[2, 5]) + (matB[6, 3] * vecLambda[2, 6]) + (matB[7, 3] * vecLambda[2, 7]) + (matB[8, 3] * vecLambda[2, 8]));
vecGradU[1, 4] := (matR_diag[4] * vecU_pred[1, 4]) + ((matB[1, 4] * vecLambda[2, 1]) + (matB[2, 4] * vecLambda[2, 2]) + (matB[3, 4] * vecLambda[2, 3]) + (matB[4, 4] * vecLambda[2, 4]) + (matB[5, 4] * vecLambda[2, 5]) + (matB[6, 4] * vecLambda[2, 6]) + (matB[7, 4] * vecLambda[2, 7]) + (matB[8, 4] * vecLambda[2, 8]));

(* Gradient Step k=2 *)
vecGradU[2, 1] := (matR_diag[1] * vecU_pred[2, 1]) + ((matB[1, 1] * vecLambda[3, 1]) + (matB[2, 1] * vecLambda[3, 2]) + (matB[3, 1] * vecLambda[3, 3]) + (matB[4, 1] * vecLambda[3, 4]) + (matB[5, 1] * vecLambda[3, 5]) + (matB[6, 1] * vecLambda[3, 6]) + (matB[7, 1] * vecLambda[3, 7]) + (matB[8, 1] * vecLambda[3, 8]));
vecGradU[2, 2] := (matR_diag[2] * vecU_pred[2, 2]) + ((matB[1, 2] * vecLambda[3, 1]) + (matB[2, 2] * vecLambda[3, 2]) + (matB[3, 2] * vecLambda[3, 3]) + (matB[4, 2] * vecLambda[3, 4]) + (matB[5, 2] * vecLambda[3, 5]) + (matB[6, 2] * vecLambda[3, 6]) + (matB[7, 2] * vecLambda[3, 7]) + (matB[8, 2] * vecLambda[3, 8]));
vecGradU[2, 3] := (matR_diag[3] * vecU_pred[2, 3]) + ((matB[1, 3] * vecLambda[3, 1]) + (matB[2, 3] * vecLambda[3, 2]) + (matB[3, 3] * vecLambda[3, 3]) + (matB[4, 3] * vecLambda[3, 4]) + (matB[5, 3] * vecLambda[3, 5]) + (matB[6, 3] * vecLambda[3, 6]) + (matB[7, 3] * vecLambda[3, 7]) + (matB[8, 3] * vecLambda[3, 8]));
vecGradU[2, 4] := (matR_diag[4] * vecU_pred[2, 4]) + ((matB[1, 4] * vecLambda[3, 1]) + (matB[2, 4] * vecLambda[3, 2]) + (matB[3, 4] * vecLambda[3, 3]) + (matB[4, 4] * vecLambda[3, 4]) + (matB[5, 4] * vecLambda[3, 5]) + (matB[6, 4] * vecLambda[3, 6]) + (matB[7, 4] * vecLambda[3, 7]) + (matB[8, 4] * vecLambda[3, 8]));

(* Gradient Step k=3 *)
vecGradU[3, 1] := (matR_diag[1] * vecU_pred[3, 1]) + ((matB[1, 1] * vecLambda[4, 1]) + (matB[2, 1] * vecLambda[4, 2]) + (matB[3, 1] * vecLambda[4, 3]) + (matB[4, 1] * vecLambda[4, 4]) + (matB[5, 1] * vecLambda[4, 5]) + (matB[6, 1] * vecLambda[4, 6]) + (matB[7, 1] * vecLambda[4, 7]) + (matB[8, 1] * vecLambda[4, 8]));
vecGradU[3, 2] := (matR_diag[2] * vecU_pred[3, 2]) + ((matB[1, 2] * vecLambda[4, 1]) + (matB[2, 2] * vecLambda[4, 2]) + (matB[3, 2] * vecLambda[4, 3]) + (matB[4, 2] * vecLambda[4, 4]) + (matB[5, 2] * vecLambda[4, 5]) + (matB[6, 2] * vecLambda[4, 6]) + (matB[7, 2] * vecLambda[4, 7]) + (matB[8, 2] * vecLambda[4, 8]));
vecGradU[3, 3] := (matR_diag[3] * vecU_pred[3, 3]) + ((matB[1, 3] * vecLambda[4, 1]) + (matB[2, 3] * vecLambda[4, 2]) + (matB[3, 3] * vecLambda[4, 3]) + (matB[4, 3] * vecLambda[4, 4]) + (matB[5, 3] * vecLambda[4, 5]) + (matB[6, 3] * vecLambda[4, 6]) + (matB[7, 3] * vecLambda[4, 7]) + (matB[8, 3] * vecLambda[4, 8]));
vecGradU[3, 4] := (matR_diag[4] * vecU_pred[3, 4]) + ((matB[1, 4] * vecLambda[4, 1]) + (matB[2, 4] * vecLambda[4, 2]) + (matB[3, 4] * vecLambda[4, 3]) + (matB[4, 4] * vecLambda[4, 4]) + (matB[5, 4] * vecLambda[4, 5]) + (matB[6, 4] * vecLambda[4, 6]) + (matB[7, 4] * vecLambda[4, 7]) + (matB[8, 4] * vecLambda[4, 8]));

(* Gradient Step k=4 *)
vecGradU[4, 1] := (matR_diag[1] * vecU_pred[4, 1]) + ((matB[1, 1] * vecLambda[5, 1]) + (matB[2, 1] * vecLambda[5, 2]) + (matB[3, 1] * vecLambda[5, 3]) + (matB[4, 1] * vecLambda[5, 4]) + (matB[5, 1] * vecLambda[5, 5]) + (matB[6, 1] * vecLambda[5, 6]) + (matB[7, 1] * vecLambda[5, 7]) + (matB[8, 1] * vecLambda[5, 8]));
vecGradU[4, 2] := (matR_diag[2] * vecU_pred[4, 2]) + ((matB[1, 2] * vecLambda[5, 1]) + (matB[2, 2] * vecLambda[5, 2]) + (matB[3, 2] * vecLambda[5, 3]) + (matB[4, 2] * vecLambda[5, 4]) + (matB[5, 2] * vecLambda[5, 5]) + (matB[6, 2] * vecLambda[5, 6]) + (matB[7, 2] * vecLambda[5, 7]) + (matB[8, 2] * vecLambda[5, 8]));
vecGradU[4, 3] := (matR_diag[3] * vecU_pred[4, 3]) + ((matB[1, 3] * vecLambda[5, 1]) + (matB[2, 3] * vecLambda[5, 2]) + (matB[3, 3] * vecLambda[5, 3]) + (matB[4, 3] * vecLambda[5, 4]) + (matB[5, 3] * vecLambda[5, 5]) + (matB[6, 3] * vecLambda[5, 6]) + (matB[7, 3] * vecLambda[5, 7]) + (matB[8, 3] * vecLambda[5, 8]));
vecGradU[4, 4] := (matR_diag[4] * vecU_pred[4, 4]) + ((matB[1, 4] * vecLambda[5, 1]) + (matB[2, 4] * vecLambda[5, 2]) + (matB[3, 4] * vecLambda[5, 3]) + (matB[4, 4] * vecLambda[5, 4]) + (matB[5, 4] * vecLambda[5, 5]) + (matB[6, 4] * vecLambda[5, 6]) + (matB[7, 4] * vecLambda[5, 7]) + (matB[8, 4] * vecLambda[5, 8]));

(* Gradient Step k=5 *)
vecGradU[5, 1] := (matR_diag[1] * vecU_pred[5, 1]) + ((matB[1, 1] * vecLambda[6, 1]) + (matB[2, 1] * vecLambda[6, 2]) + (matB[3, 1] * vecLambda[6, 3]) + (matB[4, 1] * vecLambda[6, 4]) + (matB[5, 1] * vecLambda[6, 5]) + (matB[6, 1] * vecLambda[6, 6]) + (matB[7, 1] * vecLambda[6, 7]) + (matB[8, 1] * vecLambda[6, 8]));
vecGradU[5, 2] := (matR_diag[2] * vecU_pred[5, 2]) + ((matB[1, 2] * vecLambda[6, 1]) + (matB[2, 2] * vecLambda[6, 2]) + (matB[3, 2] * vecLambda[6, 3]) + (matB[4, 2] * vecLambda[6, 4]) + (matB[5, 2] * vecLambda[6, 5]) + (matB[6, 2] * vecLambda[6, 6]) + (matB[7, 2] * vecLambda[6, 7]) + (matB[8, 2] * vecLambda[6, 8]));
vecGradU[5, 3] := (matR_diag[3] * vecU_pred[5, 3]) + ((matB[1, 3] * vecLambda[6, 1]) + (matB[2, 3] * vecLambda[6, 2]) + (matB[3, 3] * vecLambda[6, 3]) + (matB[4, 3] * vecLambda[6, 4]) + (matB[5, 3] * vecLambda[6, 5]) + (matB[6, 3] * vecLambda[6, 6]) + (matB[7, 3] * vecLambda[6, 7]) + (matB[8, 3] * vecLambda[6, 8]));
vecGradU[5, 4] := (matR_diag[4] * vecU_pred[5, 4]) + ((matB[1, 4] * vecLambda[6, 1]) + (matB[2, 4] * vecLambda[6, 2]) + (matB[3, 4] * vecLambda[6, 3]) + (matB[4, 4] * vecLambda[6, 4]) + (matB[5, 4] * vecLambda[6, 5]) + (matB[6, 4] * vecLambda[6, 6]) + (matB[7, 4] * vecLambda[6, 7]) + (matB[8, 4] * vecLambda[6, 8]));

(* Gradient Step k=6 *)
vecGradU[6, 1] := (matR_diag[1] * vecU_pred[6, 1]) + ((matB[1, 1] * vecLambda[7, 1]) + (matB[2, 1] * vecLambda[7, 2]) + (matB[3, 1] * vecLambda[7, 3]) + (matB[4, 1] * vecLambda[7, 4]) + (matB[5, 1] * vecLambda[7, 5]) + (matB[6, 1] * vecLambda[7, 6]) + (matB[7, 1] * vecLambda[7, 7]) + (matB[8, 1] * vecLambda[7, 8]));
vecGradU[6, 2] := (matR_diag[2] * vecU_pred[6, 2]) + ((matB[1, 2] * vecLambda[7, 1]) + (matB[2, 2] * vecLambda[7, 2]) + (matB[3, 2] * vecLambda[7, 3]) + (matB[4, 2] * vecLambda[7, 4]) + (matB[5, 2] * vecLambda[7, 5]) + (matB[6, 2] * vecLambda[7, 6]) + (matB[7, 2] * vecLambda[7, 7]) + (matB[8, 2] * vecLambda[7, 8]));
vecGradU[6, 3] := (matR_diag[3] * vecU_pred[6, 3]) + ((matB[1, 3] * vecLambda[7, 1]) + (matB[2, 3] * vecLambda[7, 2]) + (matB[3, 3] * vecLambda[7, 3]) + (matB[4, 3] * vecLambda[7, 4]) + (matB[5, 3] * vecLambda[7, 5]) + (matB[6, 3] * vecLambda[7, 6]) + (matB[7, 3] * vecLambda[7, 7]) + (matB[8, 3] * vecLambda[7, 8]));
vecGradU[6, 4] := (matR_diag[4] * vecU_pred[6, 4]) + ((matB[1, 4] * vecLambda[7, 1]) + (matB[2, 4] * vecLambda[7, 2]) + (matB[3, 4] * vecLambda[7, 3]) + (matB[4, 4] * vecLambda[7, 4]) + (matB[5, 4] * vecLambda[7, 5]) + (matB[6, 4] * vecLambda[7, 6]) + (matB[7, 4] * vecLambda[7, 7]) + (matB[8, 4] * vecLambda[7, 8]));

(* Gradient Step k=7 *)
vecGradU[7, 1] := (matR_diag[1] * vecU_pred[7, 1]) + ((matB[1, 1] * vecLambda[8, 1]) + (matB[2, 1] * vecLambda[8, 2]) + (matB[3, 1] * vecLambda[8, 3]) + (matB[4, 1] * vecLambda[8, 4]) + (matB[5, 1] * vecLambda[8, 5]) + (matB[6, 1] * vecLambda[8, 6]) + (matB[7, 1] * vecLambda[8, 7]) + (matB[8, 1] * vecLambda[8, 8]));
vecGradU[7, 2] := (matR_diag[2] * vecU_pred[7, 2]) + ((matB[1, 2] * vecLambda[8, 1]) + (matB[2, 2] * vecLambda[8, 2]) + (matB[3, 2] * vecLambda[8, 3]) + (matB[4, 2] * vecLambda[8, 4]) + (matB[5, 2] * vecLambda[8, 5]) + (matB[6, 2] * vecLambda[8, 6]) + (matB[7, 2] * vecLambda[8, 7]) + (matB[8, 2] * vecLambda[8, 8]));
vecGradU[7, 3] := (matR_diag[3] * vecU_pred[7, 3]) + ((matB[1, 3] * vecLambda[8, 1]) + (matB[2, 3] * vecLambda[8, 2]) + (matB[3, 3] * vecLambda[8, 3]) + (matB[4, 3] * vecLambda[8, 4]) + (matB[5, 3] * vecLambda[8, 5]) + (matB[6, 3] * vecLambda[8, 6]) + (matB[7, 3] * vecLambda[8, 7]) + (matB[8, 3] * vecLambda[8, 8]));
vecGradU[7, 4] := (matR_diag[4] * vecU_pred[7, 4]) + ((matB[1, 4] * vecLambda[8, 1]) + (matB[2, 4] * vecLambda[8, 2]) + (matB[3, 4] * vecLambda[8, 3]) + (matB[4, 4] * vecLambda[8, 4]) + (matB[5, 4] * vecLambda[8, 5]) + (matB[6, 4] * vecLambda[8, 6]) + (matB[7, 4] * vecLambda[8, 7]) + (matB[8, 4] * vecLambda[8, 8]));

(* Gradient Step k=8 *)
vecGradU[8, 1] := (matR_diag[1] * vecU_pred[8, 1]) + ((matB[1, 1] * vecLambda[9, 1]) + (matB[2, 1] * vecLambda[9, 2]) + (matB[3, 1] * vecLambda[9, 3]) + (matB[4, 1] * vecLambda[9, 4]) + (matB[5, 1] * vecLambda[9, 5]) + (matB[6, 1] * vecLambda[9, 6]) + (matB[7, 1] * vecLambda[9, 7]) + (matB[8, 1] * vecLambda[9, 8]));
vecGradU[8, 2] := (matR_diag[2] * vecU_pred[8, 2]) + ((matB[1, 2] * vecLambda[9, 1]) + (matB[2, 2] * vecLambda[9, 2]) + (matB[3, 2] * vecLambda[9, 3]) + (matB[4, 2] * vecLambda[9, 4]) + (matB[5, 2] * vecLambda[9, 5]) + (matB[6, 2] * vecLambda[9, 6]) + (matB[7, 2] * vecLambda[9, 7]) + (matB[8, 2] * vecLambda[9, 8]));
vecGradU[8, 3] := (matR_diag[3] * vecU_pred[8, 3]) + ((matB[1, 3] * vecLambda[9, 1]) + (matB[2, 3] * vecLambda[9, 2]) + (matB[3, 3] * vecLambda[9, 3]) + (matB[4, 3] * vecLambda[9, 4]) + (matB[5, 3] * vecLambda[9, 5]) + (matB[6, 3] * vecLambda[9, 6]) + (matB[7, 3] * vecLambda[9, 7]) + (matB[8, 3] * vecLambda[9, 8]));
vecGradU[8, 4] := (matR_diag[4] * vecU_pred[8, 4]) + ((matB[1, 4] * vecLambda[9, 1]) + (matB[2, 4] * vecLambda[9, 2]) + (matB[3, 4] * vecLambda[9, 3]) + (matB[4, 4] * vecLambda[9, 4]) + (matB[5, 4] * vecLambda[9, 5]) + (matB[6, 4] * vecLambda[9, 6]) + (matB[7, 4] * vecLambda[9, 7]) + (matB[8, 4] * vecLambda[9, 8]));

(* Gradient Step k=9 *)
vecGradU[9, 1] := (matR_diag[1] * vecU_pred[9, 1]) + ((matB[1, 1] * vecLambda[10, 1]) + (matB[2, 1] * vecLambda[10, 2]) + (matB[3, 1] * vecLambda[10, 3]) + (matB[4, 1] * vecLambda[10, 4]) + (matB[5, 1] * vecLambda[10, 5]) + (matB[6, 1] * vecLambda[10, 6]) + (matB[7, 1] * vecLambda[10, 7]) + (matB[8, 1] * vecLambda[10, 8]));
vecGradU[9, 2] := (matR_diag[2] * vecU_pred[9, 2]) + ((matB[1, 2] * vecLambda[10, 1]) + (matB[2, 2] * vecLambda[10, 2]) + (matB[3, 2] * vecLambda[10, 3]) + (matB[4, 2] * vecLambda[10, 4]) + (matB[5, 2] * vecLambda[10, 5]) + (matB[6, 2] * vecLambda[10, 6]) + (matB[7, 2] * vecLambda[10, 7]) + (matB[8, 2] * vecLambda[10, 8]));
vecGradU[9, 3] := (matR_diag[3] * vecU_pred[9, 3]) + ((matB[1, 3] * vecLambda[10, 1]) + (matB[2, 3] * vecLambda[10, 2]) + (matB[3, 3] * vecLambda[10, 3]) + (matB[4, 3] * vecLambda[10, 4]) + (matB[5, 3] * vecLambda[10, 5]) + (matB[6, 3] * vecLambda[10, 6]) + (matB[7, 3] * vecLambda[10, 7]) + (matB[8, 3] * vecLambda[10, 8]));
vecGradU[9, 4] := (matR_diag[4] * vecU_pred[9, 4]) + ((matB[1, 4] * vecLambda[10, 1]) + (matB[2, 4] * vecLambda[10, 2]) + (matB[3, 4] * vecLambda[10, 3]) + (matB[4, 4] * vecLambda[10, 4]) + (matB[5, 4] * vecLambda[10, 5]) + (matB[6, 4] * vecLambda[10, 6]) + (matB[7, 4] * vecLambda[10, 7]) + (matB[8, 4] * vecLambda[10, 8]));

(* --- Iteration 1: Projected Gradient Step & Actuator Physical Clamping [0% to 100%] --- *)
vecU_pred[0, 1] := vecU_pred[0, 1] - (rMPC_StepSizeAlpha * vecGradU[0, 1]);
IF vecU_pred[0, 1] < 0.0 THEN
    vecU_pred[0, 1] := 0.0;
ELSIF vecU_pred[0, 1] > 100.0 THEN
    vecU_pred[0, 1] := 100.0;
END_IF;
vecU_pred[0, 2] := vecU_pred[0, 2] - (rMPC_StepSizeAlpha * vecGradU[0, 2]);
IF vecU_pred[0, 2] < 0.0 THEN
    vecU_pred[0, 2] := 0.0;
ELSIF vecU_pred[0, 2] > 100.0 THEN
    vecU_pred[0, 2] := 100.0;
END_IF;
vecU_pred[0, 3] := vecU_pred[0, 3] - (rMPC_StepSizeAlpha * vecGradU[0, 3]);
IF vecU_pred[0, 3] < 0.0 THEN
    vecU_pred[0, 3] := 0.0;
ELSIF vecU_pred[0, 3] > 100.0 THEN
    vecU_pred[0, 3] := 100.0;
END_IF;
vecU_pred[0, 4] := vecU_pred[0, 4] - (rMPC_StepSizeAlpha * vecGradU[0, 4]);
IF vecU_pred[0, 4] < 0.0 THEN
    vecU_pred[0, 4] := 0.0;
ELSIF vecU_pred[0, 4] > 100.0 THEN
    vecU_pred[0, 4] := 100.0;
END_IF;

vecU_pred[1, 1] := vecU_pred[1, 1] - (rMPC_StepSizeAlpha * vecGradU[1, 1]);
IF vecU_pred[1, 1] < 0.0 THEN
    vecU_pred[1, 1] := 0.0;
ELSIF vecU_pred[1, 1] > 100.0 THEN
    vecU_pred[1, 1] := 100.0;
END_IF;
vecU_pred[1, 2] := vecU_pred[1, 2] - (rMPC_StepSizeAlpha * vecGradU[1, 2]);
IF vecU_pred[1, 2] < 0.0 THEN
    vecU_pred[1, 2] := 0.0;
ELSIF vecU_pred[1, 2] > 100.0 THEN
    vecU_pred[1, 2] := 100.0;
END_IF;
vecU_pred[1, 3] := vecU_pred[1, 3] - (rMPC_StepSizeAlpha * vecGradU[1, 3]);
IF vecU_pred[1, 3] < 0.0 THEN
    vecU_pred[1, 3] := 0.0;
ELSIF vecU_pred[1, 3] > 100.0 THEN
    vecU_pred[1, 3] := 100.0;
END_IF;
vecU_pred[1, 4] := vecU_pred[1, 4] - (rMPC_StepSizeAlpha * vecGradU[1, 4]);
IF vecU_pred[1, 4] < 0.0 THEN
    vecU_pred[1, 4] := 0.0;
ELSIF vecU_pred[1, 4] > 100.0 THEN
    vecU_pred[1, 4] := 100.0;
END_IF;

vecU_pred[2, 1] := vecU_pred[2, 1] - (rMPC_StepSizeAlpha * vecGradU[2, 1]);
IF vecU_pred[2, 1] < 0.0 THEN
    vecU_pred[2, 1] := 0.0;
ELSIF vecU_pred[2, 1] > 100.0 THEN
    vecU_pred[2, 1] := 100.0;
END_IF;
vecU_pred[2, 2] := vecU_pred[2, 2] - (rMPC_StepSizeAlpha * vecGradU[2, 2]);
IF vecU_pred[2, 2] < 0.0 THEN
    vecU_pred[2, 2] := 0.0;
ELSIF vecU_pred[2, 2] > 100.0 THEN
    vecU_pred[2, 2] := 100.0;
END_IF;
vecU_pred[2, 3] := vecU_pred[2, 3] - (rMPC_StepSizeAlpha * vecGradU[2, 3]);
IF vecU_pred[2, 3] < 0.0 THEN
    vecU_pred[2, 3] := 0.0;
ELSIF vecU_pred[2, 3] > 100.0 THEN
    vecU_pred[2, 3] := 100.0;
END_IF;
vecU_pred[2, 4] := vecU_pred[2, 4] - (rMPC_StepSizeAlpha * vecGradU[2, 4]);
IF vecU_pred[2, 4] < 0.0 THEN
    vecU_pred[2, 4] := 0.0;
ELSIF vecU_pred[2, 4] > 100.0 THEN
    vecU_pred[2, 4] := 100.0;
END_IF;

vecU_pred[3, 1] := vecU_pred[3, 1] - (rMPC_StepSizeAlpha * vecGradU[3, 1]);
IF vecU_pred[3, 1] < 0.0 THEN
    vecU_pred[3, 1] := 0.0;
ELSIF vecU_pred[3, 1] > 100.0 THEN
    vecU_pred[3, 1] := 100.0;
END_IF;
vecU_pred[3, 2] := vecU_pred[3, 2] - (rMPC_StepSizeAlpha * vecGradU[3, 2]);
IF vecU_pred[3, 2] < 0.0 THEN
    vecU_pred[3, 2] := 0.0;
ELSIF vecU_pred[3, 2] > 100.0 THEN
    vecU_pred[3, 2] := 100.0;
END_IF;
vecU_pred[3, 3] := vecU_pred[3, 3] - (rMPC_StepSizeAlpha * vecGradU[3, 3]);
IF vecU_pred[3, 3] < 0.0 THEN
    vecU_pred[3, 3] := 0.0;
ELSIF vecU_pred[3, 3] > 100.0 THEN
    vecU_pred[3, 3] := 100.0;
END_IF;
vecU_pred[3, 4] := vecU_pred[3, 4] - (rMPC_StepSizeAlpha * vecGradU[3, 4]);
IF vecU_pred[3, 4] < 0.0 THEN
    vecU_pred[3, 4] := 0.0;
ELSIF vecU_pred[3, 4] > 100.0 THEN
    vecU_pred[3, 4] := 100.0;
END_IF;

vecU_pred[4, 1] := vecU_pred[4, 1] - (rMPC_StepSizeAlpha * vecGradU[4, 1]);
IF vecU_pred[4, 1] < 0.0 THEN
    vecU_pred[4, 1] := 0.0;
ELSIF vecU_pred[4, 1] > 100.0 THEN
    vecU_pred[4, 1] := 100.0;
END_IF;
vecU_pred[4, 2] := vecU_pred[4, 2] - (rMPC_StepSizeAlpha * vecGradU[4, 2]);
IF vecU_pred[4, 2] < 0.0 THEN
    vecU_pred[4, 2] := 0.0;
ELSIF vecU_pred[4, 2] > 100.0 THEN
    vecU_pred[4, 2] := 100.0;
END_IF;
vecU_pred[4, 3] := vecU_pred[4, 3] - (rMPC_StepSizeAlpha * vecGradU[4, 3]);
IF vecU_pred[4, 3] < 0.0 THEN
    vecU_pred[4, 3] := 0.0;
ELSIF vecU_pred[4, 3] > 100.0 THEN
    vecU_pred[4, 3] := 100.0;
END_IF;
vecU_pred[4, 4] := vecU_pred[4, 4] - (rMPC_StepSizeAlpha * vecGradU[4, 4]);
IF vecU_pred[4, 4] < 0.0 THEN
    vecU_pred[4, 4] := 0.0;
ELSIF vecU_pred[4, 4] > 100.0 THEN
    vecU_pred[4, 4] := 100.0;
END_IF;

vecU_pred[5, 1] := vecU_pred[5, 1] - (rMPC_StepSizeAlpha * vecGradU[5, 1]);
IF vecU_pred[5, 1] < 0.0 THEN
    vecU_pred[5, 1] := 0.0;
ELSIF vecU_pred[5, 1] > 100.0 THEN
    vecU_pred[5, 1] := 100.0;
END_IF;
vecU_pred[5, 2] := vecU_pred[5, 2] - (rMPC_StepSizeAlpha * vecGradU[5, 2]);
IF vecU_pred[5, 2] < 0.0 THEN
    vecU_pred[5, 2] := 0.0;
ELSIF vecU_pred[5, 2] > 100.0 THEN
    vecU_pred[5, 2] := 100.0;
END_IF;
vecU_pred[5, 3] := vecU_pred[5, 3] - (rMPC_StepSizeAlpha * vecGradU[5, 3]);
IF vecU_pred[5, 3] < 0.0 THEN
    vecU_pred[5, 3] := 0.0;
ELSIF vecU_pred[5, 3] > 100.0 THEN
    vecU_pred[5, 3] := 100.0;
END_IF;
vecU_pred[5, 4] := vecU_pred[5, 4] - (rMPC_StepSizeAlpha * vecGradU[5, 4]);
IF vecU_pred[5, 4] < 0.0 THEN
    vecU_pred[5, 4] := 0.0;
ELSIF vecU_pred[5, 4] > 100.0 THEN
    vecU_pred[5, 4] := 100.0;
END_IF;

vecU_pred[6, 1] := vecU_pred[6, 1] - (rMPC_StepSizeAlpha * vecGradU[6, 1]);
IF vecU_pred[6, 1] < 0.0 THEN
    vecU_pred[6, 1] := 0.0;
ELSIF vecU_pred[6, 1] > 100.0 THEN
    vecU_pred[6, 1] := 100.0;
END_IF;
vecU_pred[6, 2] := vecU_pred[6, 2] - (rMPC_StepSizeAlpha * vecGradU[6, 2]);
IF vecU_pred[6, 2] < 0.0 THEN
    vecU_pred[6, 2] := 0.0;
ELSIF vecU_pred[6, 2] > 100.0 THEN
    vecU_pred[6, 2] := 100.0;
END_IF;
vecU_pred[6, 3] := vecU_pred[6, 3] - (rMPC_StepSizeAlpha * vecGradU[6, 3]);
IF vecU_pred[6, 3] < 0.0 THEN
    vecU_pred[6, 3] := 0.0;
ELSIF vecU_pred[6, 3] > 100.0 THEN
    vecU_pred[6, 3] := 100.0;
END_IF;
vecU_pred[6, 4] := vecU_pred[6, 4] - (rMPC_StepSizeAlpha * vecGradU[6, 4]);
IF vecU_pred[6, 4] < 0.0 THEN
    vecU_pred[6, 4] := 0.0;
ELSIF vecU_pred[6, 4] > 100.0 THEN
    vecU_pred[6, 4] := 100.0;
END_IF;

vecU_pred[7, 1] := vecU_pred[7, 1] - (rMPC_StepSizeAlpha * vecGradU[7, 1]);
IF vecU_pred[7, 1] < 0.0 THEN
    vecU_pred[7, 1] := 0.0;
ELSIF vecU_pred[7, 1] > 100.0 THEN
    vecU_pred[7, 1] := 100.0;
END_IF;
vecU_pred[7, 2] := vecU_pred[7, 2] - (rMPC_StepSizeAlpha * vecGradU[7, 2]);
IF vecU_pred[7, 2] < 0.0 THEN
    vecU_pred[7, 2] := 0.0;
ELSIF vecU_pred[7, 2] > 100.0 THEN
    vecU_pred[7, 2] := 100.0;
END_IF;
vecU_pred[7, 3] := vecU_pred[7, 3] - (rMPC_StepSizeAlpha * vecGradU[7, 3]);
IF vecU_pred[7, 3] < 0.0 THEN
    vecU_pred[7, 3] := 0.0;
ELSIF vecU_pred[7, 3] > 100.0 THEN
    vecU_pred[7, 3] := 100.0;
END_IF;
vecU_pred[7, 4] := vecU_pred[7, 4] - (rMPC_StepSizeAlpha * vecGradU[7, 4]);
IF vecU_pred[7, 4] < 0.0 THEN
    vecU_pred[7, 4] := 0.0;
ELSIF vecU_pred[7, 4] > 100.0 THEN
    vecU_pred[7, 4] := 100.0;
END_IF;

vecU_pred[8, 1] := vecU_pred[8, 1] - (rMPC_StepSizeAlpha * vecGradU[8, 1]);
IF vecU_pred[8, 1] < 0.0 THEN
    vecU_pred[8, 1] := 0.0;
ELSIF vecU_pred[8, 1] > 100.0 THEN
    vecU_pred[8, 1] := 100.0;
END_IF;
vecU_pred[8, 2] := vecU_pred[8, 2] - (rMPC_StepSizeAlpha * vecGradU[8, 2]);
IF vecU_pred[8, 2] < 0.0 THEN
    vecU_pred[8, 2] := 0.0;
ELSIF vecU_pred[8, 2] > 100.0 THEN
    vecU_pred[8, 2] := 100.0;
END_IF;
vecU_pred[8, 3] := vecU_pred[8, 3] - (rMPC_StepSizeAlpha * vecGradU[8, 3]);
IF vecU_pred[8, 3] < 0.0 THEN
    vecU_pred[8, 3] := 0.0;
ELSIF vecU_pred[8, 3] > 100.0 THEN
    vecU_pred[8, 3] := 100.0;
END_IF;
vecU_pred[8, 4] := vecU_pred[8, 4] - (rMPC_StepSizeAlpha * vecGradU[8, 4]);
IF vecU_pred[8, 4] < 0.0 THEN
    vecU_pred[8, 4] := 0.0;
ELSIF vecU_pred[8, 4] > 100.0 THEN
    vecU_pred[8, 4] := 100.0;
END_IF;

vecU_pred[9, 1] := vecU_pred[9, 1] - (rMPC_StepSizeAlpha * vecGradU[9, 1]);
IF vecU_pred[9, 1] < 0.0 THEN
    vecU_pred[9, 1] := 0.0;
ELSIF vecU_pred[9, 1] > 100.0 THEN
    vecU_pred[9, 1] := 100.0;
END_IF;
vecU_pred[9, 2] := vecU_pred[9, 2] - (rMPC_StepSizeAlpha * vecGradU[9, 2]);
IF vecU_pred[9, 2] < 0.0 THEN
    vecU_pred[9, 2] := 0.0;
ELSIF vecU_pred[9, 2] > 100.0 THEN
    vecU_pred[9, 2] := 100.0;
END_IF;
vecU_pred[9, 3] := vecU_pred[9, 3] - (rMPC_StepSizeAlpha * vecGradU[9, 3]);
IF vecU_pred[9, 3] < 0.0 THEN
    vecU_pred[9, 3] := 0.0;
ELSIF vecU_pred[9, 3] > 100.0 THEN
    vecU_pred[9, 3] := 100.0;
END_IF;
vecU_pred[9, 4] := vecU_pred[9, 4] - (rMPC_StepSizeAlpha * vecGradU[9, 4]);
IF vecU_pred[9, 4] < 0.0 THEN
    vecU_pred[9, 4] := 0.0;
ELSIF vecU_pred[9, 4] > 100.0 THEN
    vecU_pred[9, 4] := 100.0;
END_IF;

(* ==================================================================================================== *)
(* PROJECTED GRADIENT DESCENT OPTIMIZATION ITERATION 2 OF 2                                         *)
(* ==================================================================================================== *)

(* --- Iteration 2: Unrolled Forward State Propagation across Horizon N=10 --- *)
(* Forward State Step k=0 -> k+1=1 *)
vecX_pred[1, 1] := (matA[1, 1] * vecX_pred[0, 1]) + (matA[1, 2] * vecX_pred[0, 2]) + (matA[1, 3] * vecX_pred[0, 3]) + (matA[1, 4] * vecX_pred[0, 4]) + (matA[1, 5] * vecX_pred[0, 5]) + (matA[1, 6] * vecX_pred[0, 6]) + (matA[1, 7] * vecX_pred[0, 7]) + (matA[1, 8] * vecX_pred[0, 8]) + (matB[1, 1] * vecU_pred[0, 1]) + (matB[1, 2] * vecU_pred[0, 2]) + (matB[1, 3] * vecU_pred[0, 3]) + (matB[1, 4] * vecU_pred[0, 4]);
vecX_pred[1, 2] := (matA[2, 1] * vecX_pred[0, 1]) + (matA[2, 2] * vecX_pred[0, 2]) + (matA[2, 3] * vecX_pred[0, 3]) + (matA[2, 4] * vecX_pred[0, 4]) + (matA[2, 5] * vecX_pred[0, 5]) + (matA[2, 6] * vecX_pred[0, 6]) + (matA[2, 7] * vecX_pred[0, 7]) + (matA[2, 8] * vecX_pred[0, 8]) + (matB[2, 1] * vecU_pred[0, 1]) + (matB[2, 2] * vecU_pred[0, 2]) + (matB[2, 3] * vecU_pred[0, 3]) + (matB[2, 4] * vecU_pred[0, 4]);
vecX_pred[1, 3] := (matA[3, 1] * vecX_pred[0, 1]) + (matA[3, 2] * vecX_pred[0, 2]) + (matA[3, 3] * vecX_pred[0, 3]) + (matA[3, 4] * vecX_pred[0, 4]) + (matA[3, 5] * vecX_pred[0, 5]) + (matA[3, 6] * vecX_pred[0, 6]) + (matA[3, 7] * vecX_pred[0, 7]) + (matA[3, 8] * vecX_pred[0, 8]) + (matB[3, 1] * vecU_pred[0, 1]) + (matB[3, 2] * vecU_pred[0, 2]) + (matB[3, 3] * vecU_pred[0, 3]) + (matB[3, 4] * vecU_pred[0, 4]);
vecX_pred[1, 4] := (matA[4, 1] * vecX_pred[0, 1]) + (matA[4, 2] * vecX_pred[0, 2]) + (matA[4, 3] * vecX_pred[0, 3]) + (matA[4, 4] * vecX_pred[0, 4]) + (matA[4, 5] * vecX_pred[0, 5]) + (matA[4, 6] * vecX_pred[0, 6]) + (matA[4, 7] * vecX_pred[0, 7]) + (matA[4, 8] * vecX_pred[0, 8]) + (matB[4, 1] * vecU_pred[0, 1]) + (matB[4, 2] * vecU_pred[0, 2]) + (matB[4, 3] * vecU_pred[0, 3]) + (matB[4, 4] * vecU_pred[0, 4]);
vecX_pred[1, 5] := (matA[5, 1] * vecX_pred[0, 1]) + (matA[5, 2] * vecX_pred[0, 2]) + (matA[5, 3] * vecX_pred[0, 3]) + (matA[5, 4] * vecX_pred[0, 4]) + (matA[5, 5] * vecX_pred[0, 5]) + (matA[5, 6] * vecX_pred[0, 6]) + (matA[5, 7] * vecX_pred[0, 7]) + (matA[5, 8] * vecX_pred[0, 8]) + (matB[5, 1] * vecU_pred[0, 1]) + (matB[5, 2] * vecU_pred[0, 2]) + (matB[5, 3] * vecU_pred[0, 3]) + (matB[5, 4] * vecU_pred[0, 4]);
vecX_pred[1, 6] := (matA[6, 1] * vecX_pred[0, 1]) + (matA[6, 2] * vecX_pred[0, 2]) + (matA[6, 3] * vecX_pred[0, 3]) + (matA[6, 4] * vecX_pred[0, 4]) + (matA[6, 5] * vecX_pred[0, 5]) + (matA[6, 6] * vecX_pred[0, 6]) + (matA[6, 7] * vecX_pred[0, 7]) + (matA[6, 8] * vecX_pred[0, 8]) + (matB[6, 1] * vecU_pred[0, 1]) + (matB[6, 2] * vecU_pred[0, 2]) + (matB[6, 3] * vecU_pred[0, 3]) + (matB[6, 4] * vecU_pred[0, 4]);
vecX_pred[1, 7] := (matA[7, 1] * vecX_pred[0, 1]) + (matA[7, 2] * vecX_pred[0, 2]) + (matA[7, 3] * vecX_pred[0, 3]) + (matA[7, 4] * vecX_pred[0, 4]) + (matA[7, 5] * vecX_pred[0, 5]) + (matA[7, 6] * vecX_pred[0, 6]) + (matA[7, 7] * vecX_pred[0, 7]) + (matA[7, 8] * vecX_pred[0, 8]) + (matB[7, 1] * vecU_pred[0, 1]) + (matB[7, 2] * vecU_pred[0, 2]) + (matB[7, 3] * vecU_pred[0, 3]) + (matB[7, 4] * vecU_pred[0, 4]);
vecX_pred[1, 8] := (matA[8, 1] * vecX_pred[0, 1]) + (matA[8, 2] * vecX_pred[0, 2]) + (matA[8, 3] * vecX_pred[0, 3]) + (matA[8, 4] * vecX_pred[0, 4]) + (matA[8, 5] * vecX_pred[0, 5]) + (matA[8, 6] * vecX_pred[0, 6]) + (matA[8, 7] * vecX_pred[0, 7]) + (matA[8, 8] * vecX_pred[0, 8]) + (matB[8, 1] * vecU_pred[0, 1]) + (matB[8, 2] * vecU_pred[0, 2]) + (matB[8, 3] * vecU_pred[0, 3]) + (matB[8, 4] * vecU_pred[0, 4]);

(* Forward State Step k=1 -> k+1=2 *)
vecX_pred[2, 1] := (matA[1, 1] * vecX_pred[1, 1]) + (matA[1, 2] * vecX_pred[1, 2]) + (matA[1, 3] * vecX_pred[1, 3]) + (matA[1, 4] * vecX_pred[1, 4]) + (matA[1, 5] * vecX_pred[1, 5]) + (matA[1, 6] * vecX_pred[1, 6]) + (matA[1, 7] * vecX_pred[1, 7]) + (matA[1, 8] * vecX_pred[1, 8]) + (matB[1, 1] * vecU_pred[1, 1]) + (matB[1, 2] * vecU_pred[1, 2]) + (matB[1, 3] * vecU_pred[1, 3]) + (matB[1, 4] * vecU_pred[1, 4]);
vecX_pred[2, 2] := (matA[2, 1] * vecX_pred[1, 1]) + (matA[2, 2] * vecX_pred[1, 2]) + (matA[2, 3] * vecX_pred[1, 3]) + (matA[2, 4] * vecX_pred[1, 4]) + (matA[2, 5] * vecX_pred[1, 5]) + (matA[2, 6] * vecX_pred[1, 6]) + (matA[2, 7] * vecX_pred[1, 7]) + (matA[2, 8] * vecX_pred[1, 8]) + (matB[2, 1] * vecU_pred[1, 1]) + (matB[2, 2] * vecU_pred[1, 2]) + (matB[2, 3] * vecU_pred[1, 3]) + (matB[2, 4] * vecU_pred[1, 4]);
vecX_pred[2, 3] := (matA[3, 1] * vecX_pred[1, 1]) + (matA[3, 2] * vecX_pred[1, 2]) + (matA[3, 3] * vecX_pred[1, 3]) + (matA[3, 4] * vecX_pred[1, 4]) + (matA[3, 5] * vecX_pred[1, 5]) + (matA[3, 6] * vecX_pred[1, 6]) + (matA[3, 7] * vecX_pred[1, 7]) + (matA[3, 8] * vecX_pred[1, 8]) + (matB[3, 1] * vecU_pred[1, 1]) + (matB[3, 2] * vecU_pred[1, 2]) + (matB[3, 3] * vecU_pred[1, 3]) + (matB[3, 4] * vecU_pred[1, 4]);
vecX_pred[2, 4] := (matA[4, 1] * vecX_pred[1, 1]) + (matA[4, 2] * vecX_pred[1, 2]) + (matA[4, 3] * vecX_pred[1, 3]) + (matA[4, 4] * vecX_pred[1, 4]) + (matA[4, 5] * vecX_pred[1, 5]) + (matA[4, 6] * vecX_pred[1, 6]) + (matA[4, 7] * vecX_pred[1, 7]) + (matA[4, 8] * vecX_pred[1, 8]) + (matB[4, 1] * vecU_pred[1, 1]) + (matB[4, 2] * vecU_pred[1, 2]) + (matB[4, 3] * vecU_pred[1, 3]) + (matB[4, 4] * vecU_pred[1, 4]);
vecX_pred[2, 5] := (matA[5, 1] * vecX_pred[1, 1]) + (matA[5, 2] * vecX_pred[1, 2]) + (matA[5, 3] * vecX_pred[1, 3]) + (matA[5, 4] * vecX_pred[1, 4]) + (matA[5, 5] * vecX_pred[1, 5]) + (matA[5, 6] * vecX_pred[1, 6]) + (matA[5, 7] * vecX_pred[1, 7]) + (matA[5, 8] * vecX_pred[1, 8]) + (matB[5, 1] * vecU_pred[1, 1]) + (matB[5, 2] * vecU_pred[1, 2]) + (matB[5, 3] * vecU_pred[1, 3]) + (matB[5, 4] * vecU_pred[1, 4]);
vecX_pred[2, 6] := (matA[6, 1] * vecX_pred[1, 1]) + (matA[6, 2] * vecX_pred[1, 2]) + (matA[6, 3] * vecX_pred[1, 3]) + (matA[6, 4] * vecX_pred[1, 4]) + (matA[6, 5] * vecX_pred[1, 5]) + (matA[6, 6] * vecX_pred[1, 6]) + (matA[6, 7] * vecX_pred[1, 7]) + (matA[6, 8] * vecX_pred[1, 8]) + (matB[6, 1] * vecU_pred[1, 1]) + (matB[6, 2] * vecU_pred[1, 2]) + (matB[6, 3] * vecU_pred[1, 3]) + (matB[6, 4] * vecU_pred[1, 4]);
vecX_pred[2, 7] := (matA[7, 1] * vecX_pred[1, 1]) + (matA[7, 2] * vecX_pred[1, 2]) + (matA[7, 3] * vecX_pred[1, 3]) + (matA[7, 4] * vecX_pred[1, 4]) + (matA[7, 5] * vecX_pred[1, 5]) + (matA[7, 6] * vecX_pred[1, 6]) + (matA[7, 7] * vecX_pred[1, 7]) + (matA[7, 8] * vecX_pred[1, 8]) + (matB[7, 1] * vecU_pred[1, 1]) + (matB[7, 2] * vecU_pred[1, 2]) + (matB[7, 3] * vecU_pred[1, 3]) + (matB[7, 4] * vecU_pred[1, 4]);
vecX_pred[2, 8] := (matA[8, 1] * vecX_pred[1, 1]) + (matA[8, 2] * vecX_pred[1, 2]) + (matA[8, 3] * vecX_pred[1, 3]) + (matA[8, 4] * vecX_pred[1, 4]) + (matA[8, 5] * vecX_pred[1, 5]) + (matA[8, 6] * vecX_pred[1, 6]) + (matA[8, 7] * vecX_pred[1, 7]) + (matA[8, 8] * vecX_pred[1, 8]) + (matB[8, 1] * vecU_pred[1, 1]) + (matB[8, 2] * vecU_pred[1, 2]) + (matB[8, 3] * vecU_pred[1, 3]) + (matB[8, 4] * vecU_pred[1, 4]);

(* Forward State Step k=2 -> k+1=3 *)
vecX_pred[3, 1] := (matA[1, 1] * vecX_pred[2, 1]) + (matA[1, 2] * vecX_pred[2, 2]) + (matA[1, 3] * vecX_pred[2, 3]) + (matA[1, 4] * vecX_pred[2, 4]) + (matA[1, 5] * vecX_pred[2, 5]) + (matA[1, 6] * vecX_pred[2, 6]) + (matA[1, 7] * vecX_pred[2, 7]) + (matA[1, 8] * vecX_pred[2, 8]) + (matB[1, 1] * vecU_pred[2, 1]) + (matB[1, 2] * vecU_pred[2, 2]) + (matB[1, 3] * vecU_pred[2, 3]) + (matB[1, 4] * vecU_pred[2, 4]);
vecX_pred[3, 2] := (matA[2, 1] * vecX_pred[2, 1]) + (matA[2, 2] * vecX_pred[2, 2]) + (matA[2, 3] * vecX_pred[2, 3]) + (matA[2, 4] * vecX_pred[2, 4]) + (matA[2, 5] * vecX_pred[2, 5]) + (matA[2, 6] * vecX_pred[2, 6]) + (matA[2, 7] * vecX_pred[2, 7]) + (matA[2, 8] * vecX_pred[2, 8]) + (matB[2, 1] * vecU_pred[2, 1]) + (matB[2, 2] * vecU_pred[2, 2]) + (matB[2, 3] * vecU_pred[2, 3]) + (matB[2, 4] * vecU_pred[2, 4]);
vecX_pred[3, 3] := (matA[3, 1] * vecX_pred[2, 1]) + (matA[3, 2] * vecX_pred[2, 2]) + (matA[3, 3] * vecX_pred[2, 3]) + (matA[3, 4] * vecX_pred[2, 4]) + (matA[3, 5] * vecX_pred[2, 5]) + (matA[3, 6] * vecX_pred[2, 6]) + (matA[3, 7] * vecX_pred[2, 7]) + (matA[3, 8] * vecX_pred[2, 8]) + (matB[3, 1] * vecU_pred[2, 1]) + (matB[3, 2] * vecU_pred[2, 2]) + (matB[3, 3] * vecU_pred[2, 3]) + (matB[3, 4] * vecU_pred[2, 4]);
vecX_pred[3, 4] := (matA[4, 1] * vecX_pred[2, 1]) + (matA[4, 2] * vecX_pred[2, 2]) + (matA[4, 3] * vecX_pred[2, 3]) + (matA[4, 4] * vecX_pred[2, 4]) + (matA[4, 5] * vecX_pred[2, 5]) + (matA[4, 6] * vecX_pred[2, 6]) + (matA[4, 7] * vecX_pred[2, 7]) + (matA[4, 8] * vecX_pred[2, 8]) + (matB[4, 1] * vecU_pred[2, 1]) + (matB[4, 2] * vecU_pred[2, 2]) + (matB[4, 3] * vecU_pred[2, 3]) + (matB[4, 4] * vecU_pred[2, 4]);
vecX_pred[3, 5] := (matA[5, 1] * vecX_pred[2, 1]) + (matA[5, 2] * vecX_pred[2, 2]) + (matA[5, 3] * vecX_pred[2, 3]) + (matA[5, 4] * vecX_pred[2, 4]) + (matA[5, 5] * vecX_pred[2, 5]) + (matA[5, 6] * vecX_pred[2, 6]) + (matA[5, 7] * vecX_pred[2, 7]) + (matA[5, 8] * vecX_pred[2, 8]) + (matB[5, 1] * vecU_pred[2, 1]) + (matB[5, 2] * vecU_pred[2, 2]) + (matB[5, 3] * vecU_pred[2, 3]) + (matB[5, 4] * vecU_pred[2, 4]);
vecX_pred[3, 6] := (matA[6, 1] * vecX_pred[2, 1]) + (matA[6, 2] * vecX_pred[2, 2]) + (matA[6, 3] * vecX_pred[2, 3]) + (matA[6, 4] * vecX_pred[2, 4]) + (matA[6, 5] * vecX_pred[2, 5]) + (matA[6, 6] * vecX_pred[2, 6]) + (matA[6, 7] * vecX_pred[2, 7]) + (matA[6, 8] * vecX_pred[2, 8]) + (matB[6, 1] * vecU_pred[2, 1]) + (matB[6, 2] * vecU_pred[2, 2]) + (matB[6, 3] * vecU_pred[2, 3]) + (matB[6, 4] * vecU_pred[2, 4]);
vecX_pred[3, 7] := (matA[7, 1] * vecX_pred[2, 1]) + (matA[7, 2] * vecX_pred[2, 2]) + (matA[7, 3] * vecX_pred[2, 3]) + (matA[7, 4] * vecX_pred[2, 4]) + (matA[7, 5] * vecX_pred[2, 5]) + (matA[7, 6] * vecX_pred[2, 6]) + (matA[7, 7] * vecX_pred[2, 7]) + (matA[7, 8] * vecX_pred[2, 8]) + (matB[7, 1] * vecU_pred[2, 1]) + (matB[7, 2] * vecU_pred[2, 2]) + (matB[7, 3] * vecU_pred[2, 3]) + (matB[7, 4] * vecU_pred[2, 4]);
vecX_pred[3, 8] := (matA[8, 1] * vecX_pred[2, 1]) + (matA[8, 2] * vecX_pred[2, 2]) + (matA[8, 3] * vecX_pred[2, 3]) + (matA[8, 4] * vecX_pred[2, 4]) + (matA[8, 5] * vecX_pred[2, 5]) + (matA[8, 6] * vecX_pred[2, 6]) + (matA[8, 7] * vecX_pred[2, 7]) + (matA[8, 8] * vecX_pred[2, 8]) + (matB[8, 1] * vecU_pred[2, 1]) + (matB[8, 2] * vecU_pred[2, 2]) + (matB[8, 3] * vecU_pred[2, 3]) + (matB[8, 4] * vecU_pred[2, 4]);

(* Forward State Step k=3 -> k+1=4 *)
vecX_pred[4, 1] := (matA[1, 1] * vecX_pred[3, 1]) + (matA[1, 2] * vecX_pred[3, 2]) + (matA[1, 3] * vecX_pred[3, 3]) + (matA[1, 4] * vecX_pred[3, 4]) + (matA[1, 5] * vecX_pred[3, 5]) + (matA[1, 6] * vecX_pred[3, 6]) + (matA[1, 7] * vecX_pred[3, 7]) + (matA[1, 8] * vecX_pred[3, 8]) + (matB[1, 1] * vecU_pred[3, 1]) + (matB[1, 2] * vecU_pred[3, 2]) + (matB[1, 3] * vecU_pred[3, 3]) + (matB[1, 4] * vecU_pred[3, 4]);
vecX_pred[4, 2] := (matA[2, 1] * vecX_pred[3, 1]) + (matA[2, 2] * vecX_pred[3, 2]) + (matA[2, 3] * vecX_pred[3, 3]) + (matA[2, 4] * vecX_pred[3, 4]) + (matA[2, 5] * vecX_pred[3, 5]) + (matA[2, 6] * vecX_pred[3, 6]) + (matA[2, 7] * vecX_pred[3, 7]) + (matA[2, 8] * vecX_pred[3, 8]) + (matB[2, 1] * vecU_pred[3, 1]) + (matB[2, 2] * vecU_pred[3, 2]) + (matB[2, 3] * vecU_pred[3, 3]) + (matB[2, 4] * vecU_pred[3, 4]);
vecX_pred[4, 3] := (matA[3, 1] * vecX_pred[3, 1]) + (matA[3, 2] * vecX_pred[3, 2]) + (matA[3, 3] * vecX_pred[3, 3]) + (matA[3, 4] * vecX_pred[3, 4]) + (matA[3, 5] * vecX_pred[3, 5]) + (matA[3, 6] * vecX_pred[3, 6]) + (matA[3, 7] * vecX_pred[3, 7]) + (matA[3, 8] * vecX_pred[3, 8]) + (matB[3, 1] * vecU_pred[3, 1]) + (matB[3, 2] * vecU_pred[3, 2]) + (matB[3, 3] * vecU_pred[3, 3]) + (matB[3, 4] * vecU_pred[3, 4]);
vecX_pred[4, 4] := (matA[4, 1] * vecX_pred[3, 1]) + (matA[4, 2] * vecX_pred[3, 2]) + (matA[4, 3] * vecX_pred[3, 3]) + (matA[4, 4] * vecX_pred[3, 4]) + (matA[4, 5] * vecX_pred[3, 5]) + (matA[4, 6] * vecX_pred[3, 6]) + (matA[4, 7] * vecX_pred[3, 7]) + (matA[4, 8] * vecX_pred[3, 8]) + (matB[4, 1] * vecU_pred[3, 1]) + (matB[4, 2] * vecU_pred[3, 2]) + (matB[4, 3] * vecU_pred[3, 3]) + (matB[4, 4] * vecU_pred[3, 4]);
vecX_pred[4, 5] := (matA[5, 1] * vecX_pred[3, 1]) + (matA[5, 2] * vecX_pred[3, 2]) + (matA[5, 3] * vecX_pred[3, 3]) + (matA[5, 4] * vecX_pred[3, 4]) + (matA[5, 5] * vecX_pred[3, 5]) + (matA[5, 6] * vecX_pred[3, 6]) + (matA[5, 7] * vecX_pred[3, 7]) + (matA[5, 8] * vecX_pred[3, 8]) + (matB[5, 1] * vecU_pred[3, 1]) + (matB[5, 2] * vecU_pred[3, 2]) + (matB[5, 3] * vecU_pred[3, 3]) + (matB[5, 4] * vecU_pred[3, 4]);
vecX_pred[4, 6] := (matA[6, 1] * vecX_pred[3, 1]) + (matA[6, 2] * vecX_pred[3, 2]) + (matA[6, 3] * vecX_pred[3, 3]) + (matA[6, 4] * vecX_pred[3, 4]) + (matA[6, 5] * vecX_pred[3, 5]) + (matA[6, 6] * vecX_pred[3, 6]) + (matA[6, 7] * vecX_pred[3, 7]) + (matA[6, 8] * vecX_pred[3, 8]) + (matB[6, 1] * vecU_pred[3, 1]) + (matB[6, 2] * vecU_pred[3, 2]) + (matB[6, 3] * vecU_pred[3, 3]) + (matB[6, 4] * vecU_pred[3, 4]);
vecX_pred[4, 7] := (matA[7, 1] * vecX_pred[3, 1]) + (matA[7, 2] * vecX_pred[3, 2]) + (matA[7, 3] * vecX_pred[3, 3]) + (matA[7, 4] * vecX_pred[3, 4]) + (matA[7, 5] * vecX_pred[3, 5]) + (matA[7, 6] * vecX_pred[3, 6]) + (matA[7, 7] * vecX_pred[3, 7]) + (matA[7, 8] * vecX_pred[3, 8]) + (matB[7, 1] * vecU_pred[3, 1]) + (matB[7, 2] * vecU_pred[3, 2]) + (matB[7, 3] * vecU_pred[3, 3]) + (matB[7, 4] * vecU_pred[3, 4]);
vecX_pred[4, 8] := (matA[8, 1] * vecX_pred[3, 1]) + (matA[8, 2] * vecX_pred[3, 2]) + (matA[8, 3] * vecX_pred[3, 3]) + (matA[8, 4] * vecX_pred[3, 4]) + (matA[8, 5] * vecX_pred[3, 5]) + (matA[8, 6] * vecX_pred[3, 6]) + (matA[8, 7] * vecX_pred[3, 7]) + (matA[8, 8] * vecX_pred[3, 8]) + (matB[8, 1] * vecU_pred[3, 1]) + (matB[8, 2] * vecU_pred[3, 2]) + (matB[8, 3] * vecU_pred[3, 3]) + (matB[8, 4] * vecU_pred[3, 4]);

(* Forward State Step k=4 -> k+1=5 *)
vecX_pred[5, 1] := (matA[1, 1] * vecX_pred[4, 1]) + (matA[1, 2] * vecX_pred[4, 2]) + (matA[1, 3] * vecX_pred[4, 3]) + (matA[1, 4] * vecX_pred[4, 4]) + (matA[1, 5] * vecX_pred[4, 5]) + (matA[1, 6] * vecX_pred[4, 6]) + (matA[1, 7] * vecX_pred[4, 7]) + (matA[1, 8] * vecX_pred[4, 8]) + (matB[1, 1] * vecU_pred[4, 1]) + (matB[1, 2] * vecU_pred[4, 2]) + (matB[1, 3] * vecU_pred[4, 3]) + (matB[1, 4] * vecU_pred[4, 4]);
vecX_pred[5, 2] := (matA[2, 1] * vecX_pred[4, 1]) + (matA[2, 2] * vecX_pred[4, 2]) + (matA[2, 3] * vecX_pred[4, 3]) + (matA[2, 4] * vecX_pred[4, 4]) + (matA[2, 5] * vecX_pred[4, 5]) + (matA[2, 6] * vecX_pred[4, 6]) + (matA[2, 7] * vecX_pred[4, 7]) + (matA[2, 8] * vecX_pred[4, 8]) + (matB[2, 1] * vecU_pred[4, 1]) + (matB[2, 2] * vecU_pred[4, 2]) + (matB[2, 3] * vecU_pred[4, 3]) + (matB[2, 4] * vecU_pred[4, 4]);
vecX_pred[5, 3] := (matA[3, 1] * vecX_pred[4, 1]) + (matA[3, 2] * vecX_pred[4, 2]) + (matA[3, 3] * vecX_pred[4, 3]) + (matA[3, 4] * vecX_pred[4, 4]) + (matA[3, 5] * vecX_pred[4, 5]) + (matA[3, 6] * vecX_pred[4, 6]) + (matA[3, 7] * vecX_pred[4, 7]) + (matA[3, 8] * vecX_pred[4, 8]) + (matB[3, 1] * vecU_pred[4, 1]) + (matB[3, 2] * vecU_pred[4, 2]) + (matB[3, 3] * vecU_pred[4, 3]) + (matB[3, 4] * vecU_pred[4, 4]);
vecX_pred[5, 4] := (matA[4, 1] * vecX_pred[4, 1]) + (matA[4, 2] * vecX_pred[4, 2]) + (matA[4, 3] * vecX_pred[4, 3]) + (matA[4, 4] * vecX_pred[4, 4]) + (matA[4, 5] * vecX_pred[4, 5]) + (matA[4, 6] * vecX_pred[4, 6]) + (matA[4, 7] * vecX_pred[4, 7]) + (matA[4, 8] * vecX_pred[4, 8]) + (matB[4, 1] * vecU_pred[4, 1]) + (matB[4, 2] * vecU_pred[4, 2]) + (matB[4, 3] * vecU_pred[4, 3]) + (matB[4, 4] * vecU_pred[4, 4]);
vecX_pred[5, 5] := (matA[5, 1] * vecX_pred[4, 1]) + (matA[5, 2] * vecX_pred[4, 2]) + (matA[5, 3] * vecX_pred[4, 3]) + (matA[5, 4] * vecX_pred[4, 4]) + (matA[5, 5] * vecX_pred[4, 5]) + (matA[5, 6] * vecX_pred[4, 6]) + (matA[5, 7] * vecX_pred[4, 7]) + (matA[5, 8] * vecX_pred[4, 8]) + (matB[5, 1] * vecU_pred[4, 1]) + (matB[5, 2] * vecU_pred[4, 2]) + (matB[5, 3] * vecU_pred[4, 3]) + (matB[5, 4] * vecU_pred[4, 4]);
vecX_pred[5, 6] := (matA[6, 1] * vecX_pred[4, 1]) + (matA[6, 2] * vecX_pred[4, 2]) + (matA[6, 3] * vecX_pred[4, 3]) + (matA[6, 4] * vecX_pred[4, 4]) + (matA[6, 5] * vecX_pred[4, 5]) + (matA[6, 6] * vecX_pred[4, 6]) + (matA[6, 7] * vecX_pred[4, 7]) + (matA[6, 8] * vecX_pred[4, 8]) + (matB[6, 1] * vecU_pred[4, 1]) + (matB[6, 2] * vecU_pred[4, 2]) + (matB[6, 3] * vecU_pred[4, 3]) + (matB[6, 4] * vecU_pred[4, 4]);
vecX_pred[5, 7] := (matA[7, 1] * vecX_pred[4, 1]) + (matA[7, 2] * vecX_pred[4, 2]) + (matA[7, 3] * vecX_pred[4, 3]) + (matA[7, 4] * vecX_pred[4, 4]) + (matA[7, 5] * vecX_pred[4, 5]) + (matA[7, 6] * vecX_pred[4, 6]) + (matA[7, 7] * vecX_pred[4, 7]) + (matA[7, 8] * vecX_pred[4, 8]) + (matB[7, 1] * vecU_pred[4, 1]) + (matB[7, 2] * vecU_pred[4, 2]) + (matB[7, 3] * vecU_pred[4, 3]) + (matB[7, 4] * vecU_pred[4, 4]);
vecX_pred[5, 8] := (matA[8, 1] * vecX_pred[4, 1]) + (matA[8, 2] * vecX_pred[4, 2]) + (matA[8, 3] * vecX_pred[4, 3]) + (matA[8, 4] * vecX_pred[4, 4]) + (matA[8, 5] * vecX_pred[4, 5]) + (matA[8, 6] * vecX_pred[4, 6]) + (matA[8, 7] * vecX_pred[4, 7]) + (matA[8, 8] * vecX_pred[4, 8]) + (matB[8, 1] * vecU_pred[4, 1]) + (matB[8, 2] * vecU_pred[4, 2]) + (matB[8, 3] * vecU_pred[4, 3]) + (matB[8, 4] * vecU_pred[4, 4]);

(* Forward State Step k=5 -> k+1=6 *)
vecX_pred[6, 1] := (matA[1, 1] * vecX_pred[5, 1]) + (matA[1, 2] * vecX_pred[5, 2]) + (matA[1, 3] * vecX_pred[5, 3]) + (matA[1, 4] * vecX_pred[5, 4]) + (matA[1, 5] * vecX_pred[5, 5]) + (matA[1, 6] * vecX_pred[5, 6]) + (matA[1, 7] * vecX_pred[5, 7]) + (matA[1, 8] * vecX_pred[5, 8]) + (matB[1, 1] * vecU_pred[5, 1]) + (matB[1, 2] * vecU_pred[5, 2]) + (matB[1, 3] * vecU_pred[5, 3]) + (matB[1, 4] * vecU_pred[5, 4]);
vecX_pred[6, 2] := (matA[2, 1] * vecX_pred[5, 1]) + (matA[2, 2] * vecX_pred[5, 2]) + (matA[2, 3] * vecX_pred[5, 3]) + (matA[2, 4] * vecX_pred[5, 4]) + (matA[2, 5] * vecX_pred[5, 5]) + (matA[2, 6] * vecX_pred[5, 6]) + (matA[2, 7] * vecX_pred[5, 7]) + (matA[2, 8] * vecX_pred[5, 8]) + (matB[2, 1] * vecU_pred[5, 1]) + (matB[2, 2] * vecU_pred[5, 2]) + (matB[2, 3] * vecU_pred[5, 3]) + (matB[2, 4] * vecU_pred[5, 4]);
vecX_pred[6, 3] := (matA[3, 1] * vecX_pred[5, 1]) + (matA[3, 2] * vecX_pred[5, 2]) + (matA[3, 3] * vecX_pred[5, 3]) + (matA[3, 4] * vecX_pred[5, 4]) + (matA[3, 5] * vecX_pred[5, 5]) + (matA[3, 6] * vecX_pred[5, 6]) + (matA[3, 7] * vecX_pred[5, 7]) + (matA[3, 8] * vecX_pred[5, 8]) + (matB[3, 1] * vecU_pred[5, 1]) + (matB[3, 2] * vecU_pred[5, 2]) + (matB[3, 3] * vecU_pred[5, 3]) + (matB[3, 4] * vecU_pred[5, 4]);
vecX_pred[6, 4] := (matA[4, 1] * vecX_pred[5, 1]) + (matA[4, 2] * vecX_pred[5, 2]) + (matA[4, 3] * vecX_pred[5, 3]) + (matA[4, 4] * vecX_pred[5, 4]) + (matA[4, 5] * vecX_pred[5, 5]) + (matA[4, 6] * vecX_pred[5, 6]) + (matA[4, 7] * vecX_pred[5, 7]) + (matA[4, 8] * vecX_pred[5, 8]) + (matB[4, 1] * vecU_pred[5, 1]) + (matB[4, 2] * vecU_pred[5, 2]) + (matB[4, 3] * vecU_pred[5, 3]) + (matB[4, 4] * vecU_pred[5, 4]);
vecX_pred[6, 5] := (matA[5, 1] * vecX_pred[5, 1]) + (matA[5, 2] * vecX_pred[5, 2]) + (matA[5, 3] * vecX_pred[5, 3]) + (matA[5, 4] * vecX_pred[5, 4]) + (matA[5, 5] * vecX_pred[5, 5]) + (matA[5, 6] * vecX_pred[5, 6]) + (matA[5, 7] * vecX_pred[5, 7]) + (matA[5, 8] * vecX_pred[5, 8]) + (matB[5, 1] * vecU_pred[5, 1]) + (matB[5, 2] * vecU_pred[5, 2]) + (matB[5, 3] * vecU_pred[5, 3]) + (matB[5, 4] * vecU_pred[5, 4]);
vecX_pred[6, 6] := (matA[6, 1] * vecX_pred[5, 1]) + (matA[6, 2] * vecX_pred[5, 2]) + (matA[6, 3] * vecX_pred[5, 3]) + (matA[6, 4] * vecX_pred[5, 4]) + (matA[6, 5] * vecX_pred[5, 5]) + (matA[6, 6] * vecX_pred[5, 6]) + (matA[6, 7] * vecX_pred[5, 7]) + (matA[6, 8] * vecX_pred[5, 8]) + (matB[6, 1] * vecU_pred[5, 1]) + (matB[6, 2] * vecU_pred[5, 2]) + (matB[6, 3] * vecU_pred[5, 3]) + (matB[6, 4] * vecU_pred[5, 4]);
vecX_pred[6, 7] := (matA[7, 1] * vecX_pred[5, 1]) + (matA[7, 2] * vecX_pred[5, 2]) + (matA[7, 3] * vecX_pred[5, 3]) + (matA[7, 4] * vecX_pred[5, 4]) + (matA[7, 5] * vecX_pred[5, 5]) + (matA[7, 6] * vecX_pred[5, 6]) + (matA[7, 7] * vecX_pred[5, 7]) + (matA[7, 8] * vecX_pred[5, 8]) + (matB[7, 1] * vecU_pred[5, 1]) + (matB[7, 2] * vecU_pred[5, 2]) + (matB[7, 3] * vecU_pred[5, 3]) + (matB[7, 4] * vecU_pred[5, 4]);
vecX_pred[6, 8] := (matA[8, 1] * vecX_pred[5, 1]) + (matA[8, 2] * vecX_pred[5, 2]) + (matA[8, 3] * vecX_pred[5, 3]) + (matA[8, 4] * vecX_pred[5, 4]) + (matA[8, 5] * vecX_pred[5, 5]) + (matA[8, 6] * vecX_pred[5, 6]) + (matA[8, 7] * vecX_pred[5, 7]) + (matA[8, 8] * vecX_pred[5, 8]) + (matB[8, 1] * vecU_pred[5, 1]) + (matB[8, 2] * vecU_pred[5, 2]) + (matB[8, 3] * vecU_pred[5, 3]) + (matB[8, 4] * vecU_pred[5, 4]);

(* Forward State Step k=6 -> k+1=7 *)
vecX_pred[7, 1] := (matA[1, 1] * vecX_pred[6, 1]) + (matA[1, 2] * vecX_pred[6, 2]) + (matA[1, 3] * vecX_pred[6, 3]) + (matA[1, 4] * vecX_pred[6, 4]) + (matA[1, 5] * vecX_pred[6, 5]) + (matA[1, 6] * vecX_pred[6, 6]) + (matA[1, 7] * vecX_pred[6, 7]) + (matA[1, 8] * vecX_pred[6, 8]) + (matB[1, 1] * vecU_pred[6, 1]) + (matB[1, 2] * vecU_pred[6, 2]) + (matB[1, 3] * vecU_pred[6, 3]) + (matB[1, 4] * vecU_pred[6, 4]);
vecX_pred[7, 2] := (matA[2, 1] * vecX_pred[6, 1]) + (matA[2, 2] * vecX_pred[6, 2]) + (matA[2, 3] * vecX_pred[6, 3]) + (matA[2, 4] * vecX_pred[6, 4]) + (matA[2, 5] * vecX_pred[6, 5]) + (matA[2, 6] * vecX_pred[6, 6]) + (matA[2, 7] * vecX_pred[6, 7]) + (matA[2, 8] * vecX_pred[6, 8]) + (matB[2, 1] * vecU_pred[6, 1]) + (matB[2, 2] * vecU_pred[6, 2]) + (matB[2, 3] * vecU_pred[6, 3]) + (matB[2, 4] * vecU_pred[6, 4]);
vecX_pred[7, 3] := (matA[3, 1] * vecX_pred[6, 1]) + (matA[3, 2] * vecX_pred[6, 2]) + (matA[3, 3] * vecX_pred[6, 3]) + (matA[3, 4] * vecX_pred[6, 4]) + (matA[3, 5] * vecX_pred[6, 5]) + (matA[3, 6] * vecX_pred[6, 6]) + (matA[3, 7] * vecX_pred[6, 7]) + (matA[3, 8] * vecX_pred[6, 8]) + (matB[3, 1] * vecU_pred[6, 1]) + (matB[3, 2] * vecU_pred[6, 2]) + (matB[3, 3] * vecU_pred[6, 3]) + (matB[3, 4] * vecU_pred[6, 4]);
vecX_pred[7, 4] := (matA[4, 1] * vecX_pred[6, 1]) + (matA[4, 2] * vecX_pred[6, 2]) + (matA[4, 3] * vecX_pred[6, 3]) + (matA[4, 4] * vecX_pred[6, 4]) + (matA[4, 5] * vecX_pred[6, 5]) + (matA[4, 6] * vecX_pred[6, 6]) + (matA[4, 7] * vecX_pred[6, 7]) + (matA[4, 8] * vecX_pred[6, 8]) + (matB[4, 1] * vecU_pred[6, 1]) + (matB[4, 2] * vecU_pred[6, 2]) + (matB[4, 3] * vecU_pred[6, 3]) + (matB[4, 4] * vecU_pred[6, 4]);
vecX_pred[7, 5] := (matA[5, 1] * vecX_pred[6, 1]) + (matA[5, 2] * vecX_pred[6, 2]) + (matA[5, 3] * vecX_pred[6, 3]) + (matA[5, 4] * vecX_pred[6, 4]) + (matA[5, 5] * vecX_pred[6, 5]) + (matA[5, 6] * vecX_pred[6, 6]) + (matA[5, 7] * vecX_pred[6, 7]) + (matA[5, 8] * vecX_pred[6, 8]) + (matB[5, 1] * vecU_pred[6, 1]) + (matB[5, 2] * vecU_pred[6, 2]) + (matB[5, 3] * vecU_pred[6, 3]) + (matB[5, 4] * vecU_pred[6, 4]);
vecX_pred[7, 6] := (matA[6, 1] * vecX_pred[6, 1]) + (matA[6, 2] * vecX_pred[6, 2]) + (matA[6, 3] * vecX_pred[6, 3]) + (matA[6, 4] * vecX_pred[6, 4]) + (matA[6, 5] * vecX_pred[6, 5]) + (matA[6, 6] * vecX_pred[6, 6]) + (matA[6, 7] * vecX_pred[6, 7]) + (matA[6, 8] * vecX_pred[6, 8]) + (matB[6, 1] * vecU_pred[6, 1]) + (matB[6, 2] * vecU_pred[6, 2]) + (matB[6, 3] * vecU_pred[6, 3]) + (matB[6, 4] * vecU_pred[6, 4]);
vecX_pred[7, 7] := (matA[7, 1] * vecX_pred[6, 1]) + (matA[7, 2] * vecX_pred[6, 2]) + (matA[7, 3] * vecX_pred[6, 3]) + (matA[7, 4] * vecX_pred[6, 4]) + (matA[7, 5] * vecX_pred[6, 5]) + (matA[7, 6] * vecX_pred[6, 6]) + (matA[7, 7] * vecX_pred[6, 7]) + (matA[7, 8] * vecX_pred[6, 8]) + (matB[7, 1] * vecU_pred[6, 1]) + (matB[7, 2] * vecU_pred[6, 2]) + (matB[7, 3] * vecU_pred[6, 3]) + (matB[7, 4] * vecU_pred[6, 4]);
vecX_pred[7, 8] := (matA[8, 1] * vecX_pred[6, 1]) + (matA[8, 2] * vecX_pred[6, 2]) + (matA[8, 3] * vecX_pred[6, 3]) + (matA[8, 4] * vecX_pred[6, 4]) + (matA[8, 5] * vecX_pred[6, 5]) + (matA[8, 6] * vecX_pred[6, 6]) + (matA[8, 7] * vecX_pred[6, 7]) + (matA[8, 8] * vecX_pred[6, 8]) + (matB[8, 1] * vecU_pred[6, 1]) + (matB[8, 2] * vecU_pred[6, 2]) + (matB[8, 3] * vecU_pred[6, 3]) + (matB[8, 4] * vecU_pred[6, 4]);

(* Forward State Step k=7 -> k+1=8 *)
vecX_pred[8, 1] := (matA[1, 1] * vecX_pred[7, 1]) + (matA[1, 2] * vecX_pred[7, 2]) + (matA[1, 3] * vecX_pred[7, 3]) + (matA[1, 4] * vecX_pred[7, 4]) + (matA[1, 5] * vecX_pred[7, 5]) + (matA[1, 6] * vecX_pred[7, 6]) + (matA[1, 7] * vecX_pred[7, 7]) + (matA[1, 8] * vecX_pred[7, 8]) + (matB[1, 1] * vecU_pred[7, 1]) + (matB[1, 2] * vecU_pred[7, 2]) + (matB[1, 3] * vecU_pred[7, 3]) + (matB[1, 4] * vecU_pred[7, 4]);
vecX_pred[8, 2] := (matA[2, 1] * vecX_pred[7, 1]) + (matA[2, 2] * vecX_pred[7, 2]) + (matA[2, 3] * vecX_pred[7, 3]) + (matA[2, 4] * vecX_pred[7, 4]) + (matA[2, 5] * vecX_pred[7, 5]) + (matA[2, 6] * vecX_pred[7, 6]) + (matA[2, 7] * vecX_pred[7, 7]) + (matA[2, 8] * vecX_pred[7, 8]) + (matB[2, 1] * vecU_pred[7, 1]) + (matB[2, 2] * vecU_pred[7, 2]) + (matB[2, 3] * vecU_pred[7, 3]) + (matB[2, 4] * vecU_pred[7, 4]);
vecX_pred[8, 3] := (matA[3, 1] * vecX_pred[7, 1]) + (matA[3, 2] * vecX_pred[7, 2]) + (matA[3, 3] * vecX_pred[7, 3]) + (matA[3, 4] * vecX_pred[7, 4]) + (matA[3, 5] * vecX_pred[7, 5]) + (matA[3, 6] * vecX_pred[7, 6]) + (matA[3, 7] * vecX_pred[7, 7]) + (matA[3, 8] * vecX_pred[7, 8]) + (matB[3, 1] * vecU_pred[7, 1]) + (matB[3, 2] * vecU_pred[7, 2]) + (matB[3, 3] * vecU_pred[7, 3]) + (matB[3, 4] * vecU_pred[7, 4]);
vecX_pred[8, 4] := (matA[4, 1] * vecX_pred[7, 1]) + (matA[4, 2] * vecX_pred[7, 2]) + (matA[4, 3] * vecX_pred[7, 3]) + (matA[4, 4] * vecX_pred[7, 4]) + (matA[4, 5] * vecX_pred[7, 5]) + (matA[4, 6] * vecX_pred[7, 6]) + (matA[4, 7] * vecX_pred[7, 7]) + (matA[4, 8] * vecX_pred[7, 8]) + (matB[4, 1] * vecU_pred[7, 1]) + (matB[4, 2] * vecU_pred[7, 2]) + (matB[4, 3] * vecU_pred[7, 3]) + (matB[4, 4] * vecU_pred[7, 4]);
vecX_pred[8, 5] := (matA[5, 1] * vecX_pred[7, 1]) + (matA[5, 2] * vecX_pred[7, 2]) + (matA[5, 3] * vecX_pred[7, 3]) + (matA[5, 4] * vecX_pred[7, 4]) + (matA[5, 5] * vecX_pred[7, 5]) + (matA[5, 6] * vecX_pred[7, 6]) + (matA[5, 7] * vecX_pred[7, 7]) + (matA[5, 8] * vecX_pred[7, 8]) + (matB[5, 1] * vecU_pred[7, 1]) + (matB[5, 2] * vecU_pred[7, 2]) + (matB[5, 3] * vecU_pred[7, 3]) + (matB[5, 4] * vecU_pred[7, 4]);
vecX_pred[8, 6] := (matA[6, 1] * vecX_pred[7, 1]) + (matA[6, 2] * vecX_pred[7, 2]) + (matA[6, 3] * vecX_pred[7, 3]) + (matA[6, 4] * vecX_pred[7, 4]) + (matA[6, 5] * vecX_pred[7, 5]) + (matA[6, 6] * vecX_pred[7, 6]) + (matA[6, 7] * vecX_pred[7, 7]) + (matA[6, 8] * vecX_pred[7, 8]) + (matB[6, 1] * vecU_pred[7, 1]) + (matB[6, 2] * vecU_pred[7, 2]) + (matB[6, 3] * vecU_pred[7, 3]) + (matB[6, 4] * vecU_pred[7, 4]);
vecX_pred[8, 7] := (matA[7, 1] * vecX_pred[7, 1]) + (matA[7, 2] * vecX_pred[7, 2]) + (matA[7, 3] * vecX_pred[7, 3]) + (matA[7, 4] * vecX_pred[7, 4]) + (matA[7, 5] * vecX_pred[7, 5]) + (matA[7, 6] * vecX_pred[7, 6]) + (matA[7, 7] * vecX_pred[7, 7]) + (matA[7, 8] * vecX_pred[7, 8]) + (matB[7, 1] * vecU_pred[7, 1]) + (matB[7, 2] * vecU_pred[7, 2]) + (matB[7, 3] * vecU_pred[7, 3]) + (matB[7, 4] * vecU_pred[7, 4]);
vecX_pred[8, 8] := (matA[8, 1] * vecX_pred[7, 1]) + (matA[8, 2] * vecX_pred[7, 2]) + (matA[8, 3] * vecX_pred[7, 3]) + (matA[8, 4] * vecX_pred[7, 4]) + (matA[8, 5] * vecX_pred[7, 5]) + (matA[8, 6] * vecX_pred[7, 6]) + (matA[8, 7] * vecX_pred[7, 7]) + (matA[8, 8] * vecX_pred[7, 8]) + (matB[8, 1] * vecU_pred[7, 1]) + (matB[8, 2] * vecU_pred[7, 2]) + (matB[8, 3] * vecU_pred[7, 3]) + (matB[8, 4] * vecU_pred[7, 4]);

(* Forward State Step k=8 -> k+1=9 *)
vecX_pred[9, 1] := (matA[1, 1] * vecX_pred[8, 1]) + (matA[1, 2] * vecX_pred[8, 2]) + (matA[1, 3] * vecX_pred[8, 3]) + (matA[1, 4] * vecX_pred[8, 4]) + (matA[1, 5] * vecX_pred[8, 5]) + (matA[1, 6] * vecX_pred[8, 6]) + (matA[1, 7] * vecX_pred[8, 7]) + (matA[1, 8] * vecX_pred[8, 8]) + (matB[1, 1] * vecU_pred[8, 1]) + (matB[1, 2] * vecU_pred[8, 2]) + (matB[1, 3] * vecU_pred[8, 3]) + (matB[1, 4] * vecU_pred[8, 4]);
vecX_pred[9, 2] := (matA[2, 1] * vecX_pred[8, 1]) + (matA[2, 2] * vecX_pred[8, 2]) + (matA[2, 3] * vecX_pred[8, 3]) + (matA[2, 4] * vecX_pred[8, 4]) + (matA[2, 5] * vecX_pred[8, 5]) + (matA[2, 6] * vecX_pred[8, 6]) + (matA[2, 7] * vecX_pred[8, 7]) + (matA[2, 8] * vecX_pred[8, 8]) + (matB[2, 1] * vecU_pred[8, 1]) + (matB[2, 2] * vecU_pred[8, 2]) + (matB[2, 3] * vecU_pred[8, 3]) + (matB[2, 4] * vecU_pred[8, 4]);
vecX_pred[9, 3] := (matA[3, 1] * vecX_pred[8, 1]) + (matA[3, 2] * vecX_pred[8, 2]) + (matA[3, 3] * vecX_pred[8, 3]) + (matA[3, 4] * vecX_pred[8, 4]) + (matA[3, 5] * vecX_pred[8, 5]) + (matA[3, 6] * vecX_pred[8, 6]) + (matA[3, 7] * vecX_pred[8, 7]) + (matA[3, 8] * vecX_pred[8, 8]) + (matB[3, 1] * vecU_pred[8, 1]) + (matB[3, 2] * vecU_pred[8, 2]) + (matB[3, 3] * vecU_pred[8, 3]) + (matB[3, 4] * vecU_pred[8, 4]);
vecX_pred[9, 4] := (matA[4, 1] * vecX_pred[8, 1]) + (matA[4, 2] * vecX_pred[8, 2]) + (matA[4, 3] * vecX_pred[8, 3]) + (matA[4, 4] * vecX_pred[8, 4]) + (matA[4, 5] * vecX_pred[8, 5]) + (matA[4, 6] * vecX_pred[8, 6]) + (matA[4, 7] * vecX_pred[8, 7]) + (matA[4, 8] * vecX_pred[8, 8]) + (matB[4, 1] * vecU_pred[8, 1]) + (matB[4, 2] * vecU_pred[8, 2]) + (matB[4, 3] * vecU_pred[8, 3]) + (matB[4, 4] * vecU_pred[8, 4]);
vecX_pred[9, 5] := (matA[5, 1] * vecX_pred[8, 1]) + (matA[5, 2] * vecX_pred[8, 2]) + (matA[5, 3] * vecX_pred[8, 3]) + (matA[5, 4] * vecX_pred[8, 4]) + (matA[5, 5] * vecX_pred[8, 5]) + (matA[5, 6] * vecX_pred[8, 6]) + (matA[5, 7] * vecX_pred[8, 7]) + (matA[5, 8] * vecX_pred[8, 8]) + (matB[5, 1] * vecU_pred[8, 1]) + (matB[5, 2] * vecU_pred[8, 2]) + (matB[5, 3] * vecU_pred[8, 3]) + (matB[5, 4] * vecU_pred[8, 4]);
vecX_pred[9, 6] := (matA[6, 1] * vecX_pred[8, 1]) + (matA[6, 2] * vecX_pred[8, 2]) + (matA[6, 3] * vecX_pred[8, 3]) + (matA[6, 4] * vecX_pred[8, 4]) + (matA[6, 5] * vecX_pred[8, 5]) + (matA[6, 6] * vecX_pred[8, 6]) + (matA[6, 7] * vecX_pred[8, 7]) + (matA[6, 8] * vecX_pred[8, 8]) + (matB[6, 1] * vecU_pred[8, 1]) + (matB[6, 2] * vecU_pred[8, 2]) + (matB[6, 3] * vecU_pred[8, 3]) + (matB[6, 4] * vecU_pred[8, 4]);
vecX_pred[9, 7] := (matA[7, 1] * vecX_pred[8, 1]) + (matA[7, 2] * vecX_pred[8, 2]) + (matA[7, 3] * vecX_pred[8, 3]) + (matA[7, 4] * vecX_pred[8, 4]) + (matA[7, 5] * vecX_pred[8, 5]) + (matA[7, 6] * vecX_pred[8, 6]) + (matA[7, 7] * vecX_pred[8, 7]) + (matA[7, 8] * vecX_pred[8, 8]) + (matB[7, 1] * vecU_pred[8, 1]) + (matB[7, 2] * vecU_pred[8, 2]) + (matB[7, 3] * vecU_pred[8, 3]) + (matB[7, 4] * vecU_pred[8, 4]);
vecX_pred[9, 8] := (matA[8, 1] * vecX_pred[8, 1]) + (matA[8, 2] * vecX_pred[8, 2]) + (matA[8, 3] * vecX_pred[8, 3]) + (matA[8, 4] * vecX_pred[8, 4]) + (matA[8, 5] * vecX_pred[8, 5]) + (matA[8, 6] * vecX_pred[8, 6]) + (matA[8, 7] * vecX_pred[8, 7]) + (matA[8, 8] * vecX_pred[8, 8]) + (matB[8, 1] * vecU_pred[8, 1]) + (matB[8, 2] * vecU_pred[8, 2]) + (matB[8, 3] * vecU_pred[8, 3]) + (matB[8, 4] * vecU_pred[8, 4]);

(* Forward State Step k=9 -> k+1=10 *)
vecX_pred[10, 1] := (matA[1, 1] * vecX_pred[9, 1]) + (matA[1, 2] * vecX_pred[9, 2]) + (matA[1, 3] * vecX_pred[9, 3]) + (matA[1, 4] * vecX_pred[9, 4]) + (matA[1, 5] * vecX_pred[9, 5]) + (matA[1, 6] * vecX_pred[9, 6]) + (matA[1, 7] * vecX_pred[9, 7]) + (matA[1, 8] * vecX_pred[9, 8]) + (matB[1, 1] * vecU_pred[9, 1]) + (matB[1, 2] * vecU_pred[9, 2]) + (matB[1, 3] * vecU_pred[9, 3]) + (matB[1, 4] * vecU_pred[9, 4]);
vecX_pred[10, 2] := (matA[2, 1] * vecX_pred[9, 1]) + (matA[2, 2] * vecX_pred[9, 2]) + (matA[2, 3] * vecX_pred[9, 3]) + (matA[2, 4] * vecX_pred[9, 4]) + (matA[2, 5] * vecX_pred[9, 5]) + (matA[2, 6] * vecX_pred[9, 6]) + (matA[2, 7] * vecX_pred[9, 7]) + (matA[2, 8] * vecX_pred[9, 8]) + (matB[2, 1] * vecU_pred[9, 1]) + (matB[2, 2] * vecU_pred[9, 2]) + (matB[2, 3] * vecU_pred[9, 3]) + (matB[2, 4] * vecU_pred[9, 4]);
vecX_pred[10, 3] := (matA[3, 1] * vecX_pred[9, 1]) + (matA[3, 2] * vecX_pred[9, 2]) + (matA[3, 3] * vecX_pred[9, 3]) + (matA[3, 4] * vecX_pred[9, 4]) + (matA[3, 5] * vecX_pred[9, 5]) + (matA[3, 6] * vecX_pred[9, 6]) + (matA[3, 7] * vecX_pred[9, 7]) + (matA[3, 8] * vecX_pred[9, 8]) + (matB[3, 1] * vecU_pred[9, 1]) + (matB[3, 2] * vecU_pred[9, 2]) + (matB[3, 3] * vecU_pred[9, 3]) + (matB[3, 4] * vecU_pred[9, 4]);
vecX_pred[10, 4] := (matA[4, 1] * vecX_pred[9, 1]) + (matA[4, 2] * vecX_pred[9, 2]) + (matA[4, 3] * vecX_pred[9, 3]) + (matA[4, 4] * vecX_pred[9, 4]) + (matA[4, 5] * vecX_pred[9, 5]) + (matA[4, 6] * vecX_pred[9, 6]) + (matA[4, 7] * vecX_pred[9, 7]) + (matA[4, 8] * vecX_pred[9, 8]) + (matB[4, 1] * vecU_pred[9, 1]) + (matB[4, 2] * vecU_pred[9, 2]) + (matB[4, 3] * vecU_pred[9, 3]) + (matB[4, 4] * vecU_pred[9, 4]);
vecX_pred[10, 5] := (matA[5, 1] * vecX_pred[9, 1]) + (matA[5, 2] * vecX_pred[9, 2]) + (matA[5, 3] * vecX_pred[9, 3]) + (matA[5, 4] * vecX_pred[9, 4]) + (matA[5, 5] * vecX_pred[9, 5]) + (matA[5, 6] * vecX_pred[9, 6]) + (matA[5, 7] * vecX_pred[9, 7]) + (matA[5, 8] * vecX_pred[9, 8]) + (matB[5, 1] * vecU_pred[9, 1]) + (matB[5, 2] * vecU_pred[9, 2]) + (matB[5, 3] * vecU_pred[9, 3]) + (matB[5, 4] * vecU_pred[9, 4]);
vecX_pred[10, 6] := (matA[6, 1] * vecX_pred[9, 1]) + (matA[6, 2] * vecX_pred[9, 2]) + (matA[6, 3] * vecX_pred[9, 3]) + (matA[6, 4] * vecX_pred[9, 4]) + (matA[6, 5] * vecX_pred[9, 5]) + (matA[6, 6] * vecX_pred[9, 6]) + (matA[6, 7] * vecX_pred[9, 7]) + (matA[6, 8] * vecX_pred[9, 8]) + (matB[6, 1] * vecU_pred[9, 1]) + (matB[6, 2] * vecU_pred[9, 2]) + (matB[6, 3] * vecU_pred[9, 3]) + (matB[6, 4] * vecU_pred[9, 4]);
vecX_pred[10, 7] := (matA[7, 1] * vecX_pred[9, 1]) + (matA[7, 2] * vecX_pred[9, 2]) + (matA[7, 3] * vecX_pred[9, 3]) + (matA[7, 4] * vecX_pred[9, 4]) + (matA[7, 5] * vecX_pred[9, 5]) + (matA[7, 6] * vecX_pred[9, 6]) + (matA[7, 7] * vecX_pred[9, 7]) + (matA[7, 8] * vecX_pred[9, 8]) + (matB[7, 1] * vecU_pred[9, 1]) + (matB[7, 2] * vecU_pred[9, 2]) + (matB[7, 3] * vecU_pred[9, 3]) + (matB[7, 4] * vecU_pred[9, 4]);
vecX_pred[10, 8] := (matA[8, 1] * vecX_pred[9, 1]) + (matA[8, 2] * vecX_pred[9, 2]) + (matA[8, 3] * vecX_pred[9, 3]) + (matA[8, 4] * vecX_pred[9, 4]) + (matA[8, 5] * vecX_pred[9, 5]) + (matA[8, 6] * vecX_pred[9, 6]) + (matA[8, 7] * vecX_pred[9, 7]) + (matA[8, 8] * vecX_pred[9, 8]) + (matB[8, 1] * vecU_pred[9, 1]) + (matB[8, 2] * vecU_pred[9, 2]) + (matB[8, 3] * vecU_pred[9, 3]) + (matB[8, 4] * vecU_pred[9, 4]);

(* --- Iteration 2: Terminal Costate Evaluation at Horizon Boundary k=10 --- *)
vecLambda[10, 1] := matP_diag[1] * (vecX_pred[10, 1] - (vecX_pred[10, 1]));
vecLambda[10, 2] := matP_diag[2] * (vecX_pred[10, 2] - (rRef_PlungerVel));
vecLambda[10, 3] := matP_diag[3] * (vecX_pred[10, 3] - (rRef_InjPres));
vecLambda[10, 4] := matP_diag[4] * (vecX_pred[10, 4] - (350.0));
vecLambda[10, 5] := matP_diag[5] * (vecX_pred[10, 5] - (100.0));
vecLambda[10, 6] := matP_diag[6] * (vecX_pred[10, 6] - (rRef_VacuumPres));
vecLambda[10, 7] := matP_diag[7] * (vecX_pred[10, 7] - (65.0));
vecLambda[10, 8] := matP_diag[8] * (vecX_pred[10, 8] - (150.0));

(* --- Iteration 2: Backward Adjoint Costate Propagation from k=9 Down to k=0 --- *)
(* Backward Adjoint Step k=9 from k+1=10 *)
vecLambda[9, 1] := (matQ_diag[1] * (vecX_pred[9, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[10, 1]) + (matA[2, 1] * vecLambda[10, 2]) + (matA[3, 1] * vecLambda[10, 3]) + (matA[4, 1] * vecLambda[10, 4]) + (matA[5, 1] * vecLambda[10, 5]) + (matA[6, 1] * vecLambda[10, 6]) + (matA[7, 1] * vecLambda[10, 7]) + (matA[8, 1] * vecLambda[10, 8]));
vecLambda[9, 2] := (matQ_diag[2] * (vecX_pred[9, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[10, 1]) + (matA[2, 2] * vecLambda[10, 2]) + (matA[3, 2] * vecLambda[10, 3]) + (matA[4, 2] * vecLambda[10, 4]) + (matA[5, 2] * vecLambda[10, 5]) + (matA[6, 2] * vecLambda[10, 6]) + (matA[7, 2] * vecLambda[10, 7]) + (matA[8, 2] * vecLambda[10, 8]));
vecLambda[9, 3] := (matQ_diag[3] * (vecX_pred[9, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[10, 1]) + (matA[2, 3] * vecLambda[10, 2]) + (matA[3, 3] * vecLambda[10, 3]) + (matA[4, 3] * vecLambda[10, 4]) + (matA[5, 3] * vecLambda[10, 5]) + (matA[6, 3] * vecLambda[10, 6]) + (matA[7, 3] * vecLambda[10, 7]) + (matA[8, 3] * vecLambda[10, 8]));
vecLambda[9, 4] := (matQ_diag[4] * (vecX_pred[9, 4] - (350.0))) + ((matA[1, 4] * vecLambda[10, 1]) + (matA[2, 4] * vecLambda[10, 2]) + (matA[3, 4] * vecLambda[10, 3]) + (matA[4, 4] * vecLambda[10, 4]) + (matA[5, 4] * vecLambda[10, 5]) + (matA[6, 4] * vecLambda[10, 6]) + (matA[7, 4] * vecLambda[10, 7]) + (matA[8, 4] * vecLambda[10, 8]));
vecLambda[9, 5] := (matQ_diag[5] * (vecX_pred[9, 5] - (100.0))) + ((matA[1, 5] * vecLambda[10, 1]) + (matA[2, 5] * vecLambda[10, 2]) + (matA[3, 5] * vecLambda[10, 3]) + (matA[4, 5] * vecLambda[10, 4]) + (matA[5, 5] * vecLambda[10, 5]) + (matA[6, 5] * vecLambda[10, 6]) + (matA[7, 5] * vecLambda[10, 7]) + (matA[8, 5] * vecLambda[10, 8]));
vecLambda[9, 6] := (matQ_diag[6] * (vecX_pred[9, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[10, 1]) + (matA[2, 6] * vecLambda[10, 2]) + (matA[3, 6] * vecLambda[10, 3]) + (matA[4, 6] * vecLambda[10, 4]) + (matA[5, 6] * vecLambda[10, 5]) + (matA[6, 6] * vecLambda[10, 6]) + (matA[7, 6] * vecLambda[10, 7]) + (matA[8, 6] * vecLambda[10, 8]));
vecLambda[9, 7] := (matQ_diag[7] * (vecX_pred[9, 7] - (65.0))) + ((matA[1, 7] * vecLambda[10, 1]) + (matA[2, 7] * vecLambda[10, 2]) + (matA[3, 7] * vecLambda[10, 3]) + (matA[4, 7] * vecLambda[10, 4]) + (matA[5, 7] * vecLambda[10, 5]) + (matA[6, 7] * vecLambda[10, 6]) + (matA[7, 7] * vecLambda[10, 7]) + (matA[8, 7] * vecLambda[10, 8]));
vecLambda[9, 8] := (matQ_diag[8] * (vecX_pred[9, 8] - (150.0))) + ((matA[1, 8] * vecLambda[10, 1]) + (matA[2, 8] * vecLambda[10, 2]) + (matA[3, 8] * vecLambda[10, 3]) + (matA[4, 8] * vecLambda[10, 4]) + (matA[5, 8] * vecLambda[10, 5]) + (matA[6, 8] * vecLambda[10, 6]) + (matA[7, 8] * vecLambda[10, 7]) + (matA[8, 8] * vecLambda[10, 8]));

(* Backward Adjoint Step k=8 from k+1=9 *)
vecLambda[8, 1] := (matQ_diag[1] * (vecX_pred[8, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[9, 1]) + (matA[2, 1] * vecLambda[9, 2]) + (matA[3, 1] * vecLambda[9, 3]) + (matA[4, 1] * vecLambda[9, 4]) + (matA[5, 1] * vecLambda[9, 5]) + (matA[6, 1] * vecLambda[9, 6]) + (matA[7, 1] * vecLambda[9, 7]) + (matA[8, 1] * vecLambda[9, 8]));
vecLambda[8, 2] := (matQ_diag[2] * (vecX_pred[8, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[9, 1]) + (matA[2, 2] * vecLambda[9, 2]) + (matA[3, 2] * vecLambda[9, 3]) + (matA[4, 2] * vecLambda[9, 4]) + (matA[5, 2] * vecLambda[9, 5]) + (matA[6, 2] * vecLambda[9, 6]) + (matA[7, 2] * vecLambda[9, 7]) + (matA[8, 2] * vecLambda[9, 8]));
vecLambda[8, 3] := (matQ_diag[3] * (vecX_pred[8, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[9, 1]) + (matA[2, 3] * vecLambda[9, 2]) + (matA[3, 3] * vecLambda[9, 3]) + (matA[4, 3] * vecLambda[9, 4]) + (matA[5, 3] * vecLambda[9, 5]) + (matA[6, 3] * vecLambda[9, 6]) + (matA[7, 3] * vecLambda[9, 7]) + (matA[8, 3] * vecLambda[9, 8]));
vecLambda[8, 4] := (matQ_diag[4] * (vecX_pred[8, 4] - (350.0))) + ((matA[1, 4] * vecLambda[9, 1]) + (matA[2, 4] * vecLambda[9, 2]) + (matA[3, 4] * vecLambda[9, 3]) + (matA[4, 4] * vecLambda[9, 4]) + (matA[5, 4] * vecLambda[9, 5]) + (matA[6, 4] * vecLambda[9, 6]) + (matA[7, 4] * vecLambda[9, 7]) + (matA[8, 4] * vecLambda[9, 8]));
vecLambda[8, 5] := (matQ_diag[5] * (vecX_pred[8, 5] - (100.0))) + ((matA[1, 5] * vecLambda[9, 1]) + (matA[2, 5] * vecLambda[9, 2]) + (matA[3, 5] * vecLambda[9, 3]) + (matA[4, 5] * vecLambda[9, 4]) + (matA[5, 5] * vecLambda[9, 5]) + (matA[6, 5] * vecLambda[9, 6]) + (matA[7, 5] * vecLambda[9, 7]) + (matA[8, 5] * vecLambda[9, 8]));
vecLambda[8, 6] := (matQ_diag[6] * (vecX_pred[8, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[9, 1]) + (matA[2, 6] * vecLambda[9, 2]) + (matA[3, 6] * vecLambda[9, 3]) + (matA[4, 6] * vecLambda[9, 4]) + (matA[5, 6] * vecLambda[9, 5]) + (matA[6, 6] * vecLambda[9, 6]) + (matA[7, 6] * vecLambda[9, 7]) + (matA[8, 6] * vecLambda[9, 8]));
vecLambda[8, 7] := (matQ_diag[7] * (vecX_pred[8, 7] - (65.0))) + ((matA[1, 7] * vecLambda[9, 1]) + (matA[2, 7] * vecLambda[9, 2]) + (matA[3, 7] * vecLambda[9, 3]) + (matA[4, 7] * vecLambda[9, 4]) + (matA[5, 7] * vecLambda[9, 5]) + (matA[6, 7] * vecLambda[9, 6]) + (matA[7, 7] * vecLambda[9, 7]) + (matA[8, 7] * vecLambda[9, 8]));
vecLambda[8, 8] := (matQ_diag[8] * (vecX_pred[8, 8] - (150.0))) + ((matA[1, 8] * vecLambda[9, 1]) + (matA[2, 8] * vecLambda[9, 2]) + (matA[3, 8] * vecLambda[9, 3]) + (matA[4, 8] * vecLambda[9, 4]) + (matA[5, 8] * vecLambda[9, 5]) + (matA[6, 8] * vecLambda[9, 6]) + (matA[7, 8] * vecLambda[9, 7]) + (matA[8, 8] * vecLambda[9, 8]));

(* Backward Adjoint Step k=7 from k+1=8 *)
vecLambda[7, 1] := (matQ_diag[1] * (vecX_pred[7, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[8, 1]) + (matA[2, 1] * vecLambda[8, 2]) + (matA[3, 1] * vecLambda[8, 3]) + (matA[4, 1] * vecLambda[8, 4]) + (matA[5, 1] * vecLambda[8, 5]) + (matA[6, 1] * vecLambda[8, 6]) + (matA[7, 1] * vecLambda[8, 7]) + (matA[8, 1] * vecLambda[8, 8]));
vecLambda[7, 2] := (matQ_diag[2] * (vecX_pred[7, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[8, 1]) + (matA[2, 2] * vecLambda[8, 2]) + (matA[3, 2] * vecLambda[8, 3]) + (matA[4, 2] * vecLambda[8, 4]) + (matA[5, 2] * vecLambda[8, 5]) + (matA[6, 2] * vecLambda[8, 6]) + (matA[7, 2] * vecLambda[8, 7]) + (matA[8, 2] * vecLambda[8, 8]));
vecLambda[7, 3] := (matQ_diag[3] * (vecX_pred[7, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[8, 1]) + (matA[2, 3] * vecLambda[8, 2]) + (matA[3, 3] * vecLambda[8, 3]) + (matA[4, 3] * vecLambda[8, 4]) + (matA[5, 3] * vecLambda[8, 5]) + (matA[6, 3] * vecLambda[8, 6]) + (matA[7, 3] * vecLambda[8, 7]) + (matA[8, 3] * vecLambda[8, 8]));
vecLambda[7, 4] := (matQ_diag[4] * (vecX_pred[7, 4] - (350.0))) + ((matA[1, 4] * vecLambda[8, 1]) + (matA[2, 4] * vecLambda[8, 2]) + (matA[3, 4] * vecLambda[8, 3]) + (matA[4, 4] * vecLambda[8, 4]) + (matA[5, 4] * vecLambda[8, 5]) + (matA[6, 4] * vecLambda[8, 6]) + (matA[7, 4] * vecLambda[8, 7]) + (matA[8, 4] * vecLambda[8, 8]));
vecLambda[7, 5] := (matQ_diag[5] * (vecX_pred[7, 5] - (100.0))) + ((matA[1, 5] * vecLambda[8, 1]) + (matA[2, 5] * vecLambda[8, 2]) + (matA[3, 5] * vecLambda[8, 3]) + (matA[4, 5] * vecLambda[8, 4]) + (matA[5, 5] * vecLambda[8, 5]) + (matA[6, 5] * vecLambda[8, 6]) + (matA[7, 5] * vecLambda[8, 7]) + (matA[8, 5] * vecLambda[8, 8]));
vecLambda[7, 6] := (matQ_diag[6] * (vecX_pred[7, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[8, 1]) + (matA[2, 6] * vecLambda[8, 2]) + (matA[3, 6] * vecLambda[8, 3]) + (matA[4, 6] * vecLambda[8, 4]) + (matA[5, 6] * vecLambda[8, 5]) + (matA[6, 6] * vecLambda[8, 6]) + (matA[7, 6] * vecLambda[8, 7]) + (matA[8, 6] * vecLambda[8, 8]));
vecLambda[7, 7] := (matQ_diag[7] * (vecX_pred[7, 7] - (65.0))) + ((matA[1, 7] * vecLambda[8, 1]) + (matA[2, 7] * vecLambda[8, 2]) + (matA[3, 7] * vecLambda[8, 3]) + (matA[4, 7] * vecLambda[8, 4]) + (matA[5, 7] * vecLambda[8, 5]) + (matA[6, 7] * vecLambda[8, 6]) + (matA[7, 7] * vecLambda[8, 7]) + (matA[8, 7] * vecLambda[8, 8]));
vecLambda[7, 8] := (matQ_diag[8] * (vecX_pred[7, 8] - (150.0))) + ((matA[1, 8] * vecLambda[8, 1]) + (matA[2, 8] * vecLambda[8, 2]) + (matA[3, 8] * vecLambda[8, 3]) + (matA[4, 8] * vecLambda[8, 4]) + (matA[5, 8] * vecLambda[8, 5]) + (matA[6, 8] * vecLambda[8, 6]) + (matA[7, 8] * vecLambda[8, 7]) + (matA[8, 8] * vecLambda[8, 8]));

(* Backward Adjoint Step k=6 from k+1=7 *)
vecLambda[6, 1] := (matQ_diag[1] * (vecX_pred[6, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[7, 1]) + (matA[2, 1] * vecLambda[7, 2]) + (matA[3, 1] * vecLambda[7, 3]) + (matA[4, 1] * vecLambda[7, 4]) + (matA[5, 1] * vecLambda[7, 5]) + (matA[6, 1] * vecLambda[7, 6]) + (matA[7, 1] * vecLambda[7, 7]) + (matA[8, 1] * vecLambda[7, 8]));
vecLambda[6, 2] := (matQ_diag[2] * (vecX_pred[6, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[7, 1]) + (matA[2, 2] * vecLambda[7, 2]) + (matA[3, 2] * vecLambda[7, 3]) + (matA[4, 2] * vecLambda[7, 4]) + (matA[5, 2] * vecLambda[7, 5]) + (matA[6, 2] * vecLambda[7, 6]) + (matA[7, 2] * vecLambda[7, 7]) + (matA[8, 2] * vecLambda[7, 8]));
vecLambda[6, 3] := (matQ_diag[3] * (vecX_pred[6, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[7, 1]) + (matA[2, 3] * vecLambda[7, 2]) + (matA[3, 3] * vecLambda[7, 3]) + (matA[4, 3] * vecLambda[7, 4]) + (matA[5, 3] * vecLambda[7, 5]) + (matA[6, 3] * vecLambda[7, 6]) + (matA[7, 3] * vecLambda[7, 7]) + (matA[8, 3] * vecLambda[7, 8]));
vecLambda[6, 4] := (matQ_diag[4] * (vecX_pred[6, 4] - (350.0))) + ((matA[1, 4] * vecLambda[7, 1]) + (matA[2, 4] * vecLambda[7, 2]) + (matA[3, 4] * vecLambda[7, 3]) + (matA[4, 4] * vecLambda[7, 4]) + (matA[5, 4] * vecLambda[7, 5]) + (matA[6, 4] * vecLambda[7, 6]) + (matA[7, 4] * vecLambda[7, 7]) + (matA[8, 4] * vecLambda[7, 8]));
vecLambda[6, 5] := (matQ_diag[5] * (vecX_pred[6, 5] - (100.0))) + ((matA[1, 5] * vecLambda[7, 1]) + (matA[2, 5] * vecLambda[7, 2]) + (matA[3, 5] * vecLambda[7, 3]) + (matA[4, 5] * vecLambda[7, 4]) + (matA[5, 5] * vecLambda[7, 5]) + (matA[6, 5] * vecLambda[7, 6]) + (matA[7, 5] * vecLambda[7, 7]) + (matA[8, 5] * vecLambda[7, 8]));
vecLambda[6, 6] := (matQ_diag[6] * (vecX_pred[6, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[7, 1]) + (matA[2, 6] * vecLambda[7, 2]) + (matA[3, 6] * vecLambda[7, 3]) + (matA[4, 6] * vecLambda[7, 4]) + (matA[5, 6] * vecLambda[7, 5]) + (matA[6, 6] * vecLambda[7, 6]) + (matA[7, 6] * vecLambda[7, 7]) + (matA[8, 6] * vecLambda[7, 8]));
vecLambda[6, 7] := (matQ_diag[7] * (vecX_pred[6, 7] - (65.0))) + ((matA[1, 7] * vecLambda[7, 1]) + (matA[2, 7] * vecLambda[7, 2]) + (matA[3, 7] * vecLambda[7, 3]) + (matA[4, 7] * vecLambda[7, 4]) + (matA[5, 7] * vecLambda[7, 5]) + (matA[6, 7] * vecLambda[7, 6]) + (matA[7, 7] * vecLambda[7, 7]) + (matA[8, 7] * vecLambda[7, 8]));
vecLambda[6, 8] := (matQ_diag[8] * (vecX_pred[6, 8] - (150.0))) + ((matA[1, 8] * vecLambda[7, 1]) + (matA[2, 8] * vecLambda[7, 2]) + (matA[3, 8] * vecLambda[7, 3]) + (matA[4, 8] * vecLambda[7, 4]) + (matA[5, 8] * vecLambda[7, 5]) + (matA[6, 8] * vecLambda[7, 6]) + (matA[7, 8] * vecLambda[7, 7]) + (matA[8, 8] * vecLambda[7, 8]));

(* Backward Adjoint Step k=5 from k+1=6 *)
vecLambda[5, 1] := (matQ_diag[1] * (vecX_pred[5, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[6, 1]) + (matA[2, 1] * vecLambda[6, 2]) + (matA[3, 1] * vecLambda[6, 3]) + (matA[4, 1] * vecLambda[6, 4]) + (matA[5, 1] * vecLambda[6, 5]) + (matA[6, 1] * vecLambda[6, 6]) + (matA[7, 1] * vecLambda[6, 7]) + (matA[8, 1] * vecLambda[6, 8]));
vecLambda[5, 2] := (matQ_diag[2] * (vecX_pred[5, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[6, 1]) + (matA[2, 2] * vecLambda[6, 2]) + (matA[3, 2] * vecLambda[6, 3]) + (matA[4, 2] * vecLambda[6, 4]) + (matA[5, 2] * vecLambda[6, 5]) + (matA[6, 2] * vecLambda[6, 6]) + (matA[7, 2] * vecLambda[6, 7]) + (matA[8, 2] * vecLambda[6, 8]));
vecLambda[5, 3] := (matQ_diag[3] * (vecX_pred[5, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[6, 1]) + (matA[2, 3] * vecLambda[6, 2]) + (matA[3, 3] * vecLambda[6, 3]) + (matA[4, 3] * vecLambda[6, 4]) + (matA[5, 3] * vecLambda[6, 5]) + (matA[6, 3] * vecLambda[6, 6]) + (matA[7, 3] * vecLambda[6, 7]) + (matA[8, 3] * vecLambda[6, 8]));
vecLambda[5, 4] := (matQ_diag[4] * (vecX_pred[5, 4] - (350.0))) + ((matA[1, 4] * vecLambda[6, 1]) + (matA[2, 4] * vecLambda[6, 2]) + (matA[3, 4] * vecLambda[6, 3]) + (matA[4, 4] * vecLambda[6, 4]) + (matA[5, 4] * vecLambda[6, 5]) + (matA[6, 4] * vecLambda[6, 6]) + (matA[7, 4] * vecLambda[6, 7]) + (matA[8, 4] * vecLambda[6, 8]));
vecLambda[5, 5] := (matQ_diag[5] * (vecX_pred[5, 5] - (100.0))) + ((matA[1, 5] * vecLambda[6, 1]) + (matA[2, 5] * vecLambda[6, 2]) + (matA[3, 5] * vecLambda[6, 3]) + (matA[4, 5] * vecLambda[6, 4]) + (matA[5, 5] * vecLambda[6, 5]) + (matA[6, 5] * vecLambda[6, 6]) + (matA[7, 5] * vecLambda[6, 7]) + (matA[8, 5] * vecLambda[6, 8]));
vecLambda[5, 6] := (matQ_diag[6] * (vecX_pred[5, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[6, 1]) + (matA[2, 6] * vecLambda[6, 2]) + (matA[3, 6] * vecLambda[6, 3]) + (matA[4, 6] * vecLambda[6, 4]) + (matA[5, 6] * vecLambda[6, 5]) + (matA[6, 6] * vecLambda[6, 6]) + (matA[7, 6] * vecLambda[6, 7]) + (matA[8, 6] * vecLambda[6, 8]));
vecLambda[5, 7] := (matQ_diag[7] * (vecX_pred[5, 7] - (65.0))) + ((matA[1, 7] * vecLambda[6, 1]) + (matA[2, 7] * vecLambda[6, 2]) + (matA[3, 7] * vecLambda[6, 3]) + (matA[4, 7] * vecLambda[6, 4]) + (matA[5, 7] * vecLambda[6, 5]) + (matA[6, 7] * vecLambda[6, 6]) + (matA[7, 7] * vecLambda[6, 7]) + (matA[8, 7] * vecLambda[6, 8]));
vecLambda[5, 8] := (matQ_diag[8] * (vecX_pred[5, 8] - (150.0))) + ((matA[1, 8] * vecLambda[6, 1]) + (matA[2, 8] * vecLambda[6, 2]) + (matA[3, 8] * vecLambda[6, 3]) + (matA[4, 8] * vecLambda[6, 4]) + (matA[5, 8] * vecLambda[6, 5]) + (matA[6, 8] * vecLambda[6, 6]) + (matA[7, 8] * vecLambda[6, 7]) + (matA[8, 8] * vecLambda[6, 8]));

(* Backward Adjoint Step k=4 from k+1=5 *)
vecLambda[4, 1] := (matQ_diag[1] * (vecX_pred[4, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[5, 1]) + (matA[2, 1] * vecLambda[5, 2]) + (matA[3, 1] * vecLambda[5, 3]) + (matA[4, 1] * vecLambda[5, 4]) + (matA[5, 1] * vecLambda[5, 5]) + (matA[6, 1] * vecLambda[5, 6]) + (matA[7, 1] * vecLambda[5, 7]) + (matA[8, 1] * vecLambda[5, 8]));
vecLambda[4, 2] := (matQ_diag[2] * (vecX_pred[4, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[5, 1]) + (matA[2, 2] * vecLambda[5, 2]) + (matA[3, 2] * vecLambda[5, 3]) + (matA[4, 2] * vecLambda[5, 4]) + (matA[5, 2] * vecLambda[5, 5]) + (matA[6, 2] * vecLambda[5, 6]) + (matA[7, 2] * vecLambda[5, 7]) + (matA[8, 2] * vecLambda[5, 8]));
vecLambda[4, 3] := (matQ_diag[3] * (vecX_pred[4, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[5, 1]) + (matA[2, 3] * vecLambda[5, 2]) + (matA[3, 3] * vecLambda[5, 3]) + (matA[4, 3] * vecLambda[5, 4]) + (matA[5, 3] * vecLambda[5, 5]) + (matA[6, 3] * vecLambda[5, 6]) + (matA[7, 3] * vecLambda[5, 7]) + (matA[8, 3] * vecLambda[5, 8]));
vecLambda[4, 4] := (matQ_diag[4] * (vecX_pred[4, 4] - (350.0))) + ((matA[1, 4] * vecLambda[5, 1]) + (matA[2, 4] * vecLambda[5, 2]) + (matA[3, 4] * vecLambda[5, 3]) + (matA[4, 4] * vecLambda[5, 4]) + (matA[5, 4] * vecLambda[5, 5]) + (matA[6, 4] * vecLambda[5, 6]) + (matA[7, 4] * vecLambda[5, 7]) + (matA[8, 4] * vecLambda[5, 8]));
vecLambda[4, 5] := (matQ_diag[5] * (vecX_pred[4, 5] - (100.0))) + ((matA[1, 5] * vecLambda[5, 1]) + (matA[2, 5] * vecLambda[5, 2]) + (matA[3, 5] * vecLambda[5, 3]) + (matA[4, 5] * vecLambda[5, 4]) + (matA[5, 5] * vecLambda[5, 5]) + (matA[6, 5] * vecLambda[5, 6]) + (matA[7, 5] * vecLambda[5, 7]) + (matA[8, 5] * vecLambda[5, 8]));
vecLambda[4, 6] := (matQ_diag[6] * (vecX_pred[4, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[5, 1]) + (matA[2, 6] * vecLambda[5, 2]) + (matA[3, 6] * vecLambda[5, 3]) + (matA[4, 6] * vecLambda[5, 4]) + (matA[5, 6] * vecLambda[5, 5]) + (matA[6, 6] * vecLambda[5, 6]) + (matA[7, 6] * vecLambda[5, 7]) + (matA[8, 6] * vecLambda[5, 8]));
vecLambda[4, 7] := (matQ_diag[7] * (vecX_pred[4, 7] - (65.0))) + ((matA[1, 7] * vecLambda[5, 1]) + (matA[2, 7] * vecLambda[5, 2]) + (matA[3, 7] * vecLambda[5, 3]) + (matA[4, 7] * vecLambda[5, 4]) + (matA[5, 7] * vecLambda[5, 5]) + (matA[6, 7] * vecLambda[5, 6]) + (matA[7, 7] * vecLambda[5, 7]) + (matA[8, 7] * vecLambda[5, 8]));
vecLambda[4, 8] := (matQ_diag[8] * (vecX_pred[4, 8] - (150.0))) + ((matA[1, 8] * vecLambda[5, 1]) + (matA[2, 8] * vecLambda[5, 2]) + (matA[3, 8] * vecLambda[5, 3]) + (matA[4, 8] * vecLambda[5, 4]) + (matA[5, 8] * vecLambda[5, 5]) + (matA[6, 8] * vecLambda[5, 6]) + (matA[7, 8] * vecLambda[5, 7]) + (matA[8, 8] * vecLambda[5, 8]));

(* Backward Adjoint Step k=3 from k+1=4 *)
vecLambda[3, 1] := (matQ_diag[1] * (vecX_pred[3, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[4, 1]) + (matA[2, 1] * vecLambda[4, 2]) + (matA[3, 1] * vecLambda[4, 3]) + (matA[4, 1] * vecLambda[4, 4]) + (matA[5, 1] * vecLambda[4, 5]) + (matA[6, 1] * vecLambda[4, 6]) + (matA[7, 1] * vecLambda[4, 7]) + (matA[8, 1] * vecLambda[4, 8]));
vecLambda[3, 2] := (matQ_diag[2] * (vecX_pred[3, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[4, 1]) + (matA[2, 2] * vecLambda[4, 2]) + (matA[3, 2] * vecLambda[4, 3]) + (matA[4, 2] * vecLambda[4, 4]) + (matA[5, 2] * vecLambda[4, 5]) + (matA[6, 2] * vecLambda[4, 6]) + (matA[7, 2] * vecLambda[4, 7]) + (matA[8, 2] * vecLambda[4, 8]));
vecLambda[3, 3] := (matQ_diag[3] * (vecX_pred[3, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[4, 1]) + (matA[2, 3] * vecLambda[4, 2]) + (matA[3, 3] * vecLambda[4, 3]) + (matA[4, 3] * vecLambda[4, 4]) + (matA[5, 3] * vecLambda[4, 5]) + (matA[6, 3] * vecLambda[4, 6]) + (matA[7, 3] * vecLambda[4, 7]) + (matA[8, 3] * vecLambda[4, 8]));
vecLambda[3, 4] := (matQ_diag[4] * (vecX_pred[3, 4] - (350.0))) + ((matA[1, 4] * vecLambda[4, 1]) + (matA[2, 4] * vecLambda[4, 2]) + (matA[3, 4] * vecLambda[4, 3]) + (matA[4, 4] * vecLambda[4, 4]) + (matA[5, 4] * vecLambda[4, 5]) + (matA[6, 4] * vecLambda[4, 6]) + (matA[7, 4] * vecLambda[4, 7]) + (matA[8, 4] * vecLambda[4, 8]));
vecLambda[3, 5] := (matQ_diag[5] * (vecX_pred[3, 5] - (100.0))) + ((matA[1, 5] * vecLambda[4, 1]) + (matA[2, 5] * vecLambda[4, 2]) + (matA[3, 5] * vecLambda[4, 3]) + (matA[4, 5] * vecLambda[4, 4]) + (matA[5, 5] * vecLambda[4, 5]) + (matA[6, 5] * vecLambda[4, 6]) + (matA[7, 5] * vecLambda[4, 7]) + (matA[8, 5] * vecLambda[4, 8]));
vecLambda[3, 6] := (matQ_diag[6] * (vecX_pred[3, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[4, 1]) + (matA[2, 6] * vecLambda[4, 2]) + (matA[3, 6] * vecLambda[4, 3]) + (matA[4, 6] * vecLambda[4, 4]) + (matA[5, 6] * vecLambda[4, 5]) + (matA[6, 6] * vecLambda[4, 6]) + (matA[7, 6] * vecLambda[4, 7]) + (matA[8, 6] * vecLambda[4, 8]));
vecLambda[3, 7] := (matQ_diag[7] * (vecX_pred[3, 7] - (65.0))) + ((matA[1, 7] * vecLambda[4, 1]) + (matA[2, 7] * vecLambda[4, 2]) + (matA[3, 7] * vecLambda[4, 3]) + (matA[4, 7] * vecLambda[4, 4]) + (matA[5, 7] * vecLambda[4, 5]) + (matA[6, 7] * vecLambda[4, 6]) + (matA[7, 7] * vecLambda[4, 7]) + (matA[8, 7] * vecLambda[4, 8]));
vecLambda[3, 8] := (matQ_diag[8] * (vecX_pred[3, 8] - (150.0))) + ((matA[1, 8] * vecLambda[4, 1]) + (matA[2, 8] * vecLambda[4, 2]) + (matA[3, 8] * vecLambda[4, 3]) + (matA[4, 8] * vecLambda[4, 4]) + (matA[5, 8] * vecLambda[4, 5]) + (matA[6, 8] * vecLambda[4, 6]) + (matA[7, 8] * vecLambda[4, 7]) + (matA[8, 8] * vecLambda[4, 8]));

(* Backward Adjoint Step k=2 from k+1=3 *)
vecLambda[2, 1] := (matQ_diag[1] * (vecX_pred[2, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[3, 1]) + (matA[2, 1] * vecLambda[3, 2]) + (matA[3, 1] * vecLambda[3, 3]) + (matA[4, 1] * vecLambda[3, 4]) + (matA[5, 1] * vecLambda[3, 5]) + (matA[6, 1] * vecLambda[3, 6]) + (matA[7, 1] * vecLambda[3, 7]) + (matA[8, 1] * vecLambda[3, 8]));
vecLambda[2, 2] := (matQ_diag[2] * (vecX_pred[2, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[3, 1]) + (matA[2, 2] * vecLambda[3, 2]) + (matA[3, 2] * vecLambda[3, 3]) + (matA[4, 2] * vecLambda[3, 4]) + (matA[5, 2] * vecLambda[3, 5]) + (matA[6, 2] * vecLambda[3, 6]) + (matA[7, 2] * vecLambda[3, 7]) + (matA[8, 2] * vecLambda[3, 8]));
vecLambda[2, 3] := (matQ_diag[3] * (vecX_pred[2, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[3, 1]) + (matA[2, 3] * vecLambda[3, 2]) + (matA[3, 3] * vecLambda[3, 3]) + (matA[4, 3] * vecLambda[3, 4]) + (matA[5, 3] * vecLambda[3, 5]) + (matA[6, 3] * vecLambda[3, 6]) + (matA[7, 3] * vecLambda[3, 7]) + (matA[8, 3] * vecLambda[3, 8]));
vecLambda[2, 4] := (matQ_diag[4] * (vecX_pred[2, 4] - (350.0))) + ((matA[1, 4] * vecLambda[3, 1]) + (matA[2, 4] * vecLambda[3, 2]) + (matA[3, 4] * vecLambda[3, 3]) + (matA[4, 4] * vecLambda[3, 4]) + (matA[5, 4] * vecLambda[3, 5]) + (matA[6, 4] * vecLambda[3, 6]) + (matA[7, 4] * vecLambda[3, 7]) + (matA[8, 4] * vecLambda[3, 8]));
vecLambda[2, 5] := (matQ_diag[5] * (vecX_pred[2, 5] - (100.0))) + ((matA[1, 5] * vecLambda[3, 1]) + (matA[2, 5] * vecLambda[3, 2]) + (matA[3, 5] * vecLambda[3, 3]) + (matA[4, 5] * vecLambda[3, 4]) + (matA[5, 5] * vecLambda[3, 5]) + (matA[6, 5] * vecLambda[3, 6]) + (matA[7, 5] * vecLambda[3, 7]) + (matA[8, 5] * vecLambda[3, 8]));
vecLambda[2, 6] := (matQ_diag[6] * (vecX_pred[2, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[3, 1]) + (matA[2, 6] * vecLambda[3, 2]) + (matA[3, 6] * vecLambda[3, 3]) + (matA[4, 6] * vecLambda[3, 4]) + (matA[5, 6] * vecLambda[3, 5]) + (matA[6, 6] * vecLambda[3, 6]) + (matA[7, 6] * vecLambda[3, 7]) + (matA[8, 6] * vecLambda[3, 8]));
vecLambda[2, 7] := (matQ_diag[7] * (vecX_pred[2, 7] - (65.0))) + ((matA[1, 7] * vecLambda[3, 1]) + (matA[2, 7] * vecLambda[3, 2]) + (matA[3, 7] * vecLambda[3, 3]) + (matA[4, 7] * vecLambda[3, 4]) + (matA[5, 7] * vecLambda[3, 5]) + (matA[6, 7] * vecLambda[3, 6]) + (matA[7, 7] * vecLambda[3, 7]) + (matA[8, 7] * vecLambda[3, 8]));
vecLambda[2, 8] := (matQ_diag[8] * (vecX_pred[2, 8] - (150.0))) + ((matA[1, 8] * vecLambda[3, 1]) + (matA[2, 8] * vecLambda[3, 2]) + (matA[3, 8] * vecLambda[3, 3]) + (matA[4, 8] * vecLambda[3, 4]) + (matA[5, 8] * vecLambda[3, 5]) + (matA[6, 8] * vecLambda[3, 6]) + (matA[7, 8] * vecLambda[3, 7]) + (matA[8, 8] * vecLambda[3, 8]));

(* Backward Adjoint Step k=1 from k+1=2 *)
vecLambda[1, 1] := (matQ_diag[1] * (vecX_pred[1, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[2, 1]) + (matA[2, 1] * vecLambda[2, 2]) + (matA[3, 1] * vecLambda[2, 3]) + (matA[4, 1] * vecLambda[2, 4]) + (matA[5, 1] * vecLambda[2, 5]) + (matA[6, 1] * vecLambda[2, 6]) + (matA[7, 1] * vecLambda[2, 7]) + (matA[8, 1] * vecLambda[2, 8]));
vecLambda[1, 2] := (matQ_diag[2] * (vecX_pred[1, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[2, 1]) + (matA[2, 2] * vecLambda[2, 2]) + (matA[3, 2] * vecLambda[2, 3]) + (matA[4, 2] * vecLambda[2, 4]) + (matA[5, 2] * vecLambda[2, 5]) + (matA[6, 2] * vecLambda[2, 6]) + (matA[7, 2] * vecLambda[2, 7]) + (matA[8, 2] * vecLambda[2, 8]));
vecLambda[1, 3] := (matQ_diag[3] * (vecX_pred[1, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[2, 1]) + (matA[2, 3] * vecLambda[2, 2]) + (matA[3, 3] * vecLambda[2, 3]) + (matA[4, 3] * vecLambda[2, 4]) + (matA[5, 3] * vecLambda[2, 5]) + (matA[6, 3] * vecLambda[2, 6]) + (matA[7, 3] * vecLambda[2, 7]) + (matA[8, 3] * vecLambda[2, 8]));
vecLambda[1, 4] := (matQ_diag[4] * (vecX_pred[1, 4] - (350.0))) + ((matA[1, 4] * vecLambda[2, 1]) + (matA[2, 4] * vecLambda[2, 2]) + (matA[3, 4] * vecLambda[2, 3]) + (matA[4, 4] * vecLambda[2, 4]) + (matA[5, 4] * vecLambda[2, 5]) + (matA[6, 4] * vecLambda[2, 6]) + (matA[7, 4] * vecLambda[2, 7]) + (matA[8, 4] * vecLambda[2, 8]));
vecLambda[1, 5] := (matQ_diag[5] * (vecX_pred[1, 5] - (100.0))) + ((matA[1, 5] * vecLambda[2, 1]) + (matA[2, 5] * vecLambda[2, 2]) + (matA[3, 5] * vecLambda[2, 3]) + (matA[4, 5] * vecLambda[2, 4]) + (matA[5, 5] * vecLambda[2, 5]) + (matA[6, 5] * vecLambda[2, 6]) + (matA[7, 5] * vecLambda[2, 7]) + (matA[8, 5] * vecLambda[2, 8]));
vecLambda[1, 6] := (matQ_diag[6] * (vecX_pred[1, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[2, 1]) + (matA[2, 6] * vecLambda[2, 2]) + (matA[3, 6] * vecLambda[2, 3]) + (matA[4, 6] * vecLambda[2, 4]) + (matA[5, 6] * vecLambda[2, 5]) + (matA[6, 6] * vecLambda[2, 6]) + (matA[7, 6] * vecLambda[2, 7]) + (matA[8, 6] * vecLambda[2, 8]));
vecLambda[1, 7] := (matQ_diag[7] * (vecX_pred[1, 7] - (65.0))) + ((matA[1, 7] * vecLambda[2, 1]) + (matA[2, 7] * vecLambda[2, 2]) + (matA[3, 7] * vecLambda[2, 3]) + (matA[4, 7] * vecLambda[2, 4]) + (matA[5, 7] * vecLambda[2, 5]) + (matA[6, 7] * vecLambda[2, 6]) + (matA[7, 7] * vecLambda[2, 7]) + (matA[8, 7] * vecLambda[2, 8]));
vecLambda[1, 8] := (matQ_diag[8] * (vecX_pred[1, 8] - (150.0))) + ((matA[1, 8] * vecLambda[2, 1]) + (matA[2, 8] * vecLambda[2, 2]) + (matA[3, 8] * vecLambda[2, 3]) + (matA[4, 8] * vecLambda[2, 4]) + (matA[5, 8] * vecLambda[2, 5]) + (matA[6, 8] * vecLambda[2, 6]) + (matA[7, 8] * vecLambda[2, 7]) + (matA[8, 8] * vecLambda[2, 8]));

(* Backward Adjoint Step k=0 from k+1=1 *)
vecLambda[0, 1] := (matQ_diag[1] * (vecX_pred[0, 1] - (vecX_pred[10, 1]))) + ((matA[1, 1] * vecLambda[1, 1]) + (matA[2, 1] * vecLambda[1, 2]) + (matA[3, 1] * vecLambda[1, 3]) + (matA[4, 1] * vecLambda[1, 4]) + (matA[5, 1] * vecLambda[1, 5]) + (matA[6, 1] * vecLambda[1, 6]) + (matA[7, 1] * vecLambda[1, 7]) + (matA[8, 1] * vecLambda[1, 8]));
vecLambda[0, 2] := (matQ_diag[2] * (vecX_pred[0, 2] - (rRef_PlungerVel))) + ((matA[1, 2] * vecLambda[1, 1]) + (matA[2, 2] * vecLambda[1, 2]) + (matA[3, 2] * vecLambda[1, 3]) + (matA[4, 2] * vecLambda[1, 4]) + (matA[5, 2] * vecLambda[1, 5]) + (matA[6, 2] * vecLambda[1, 6]) + (matA[7, 2] * vecLambda[1, 7]) + (matA[8, 2] * vecLambda[1, 8]));
vecLambda[0, 3] := (matQ_diag[3] * (vecX_pred[0, 3] - (rRef_InjPres))) + ((matA[1, 3] * vecLambda[1, 1]) + (matA[2, 3] * vecLambda[1, 2]) + (matA[3, 3] * vecLambda[1, 3]) + (matA[4, 3] * vecLambda[1, 4]) + (matA[5, 3] * vecLambda[1, 5]) + (matA[6, 3] * vecLambda[1, 6]) + (matA[7, 3] * vecLambda[1, 7]) + (matA[8, 3] * vecLambda[1, 8]));
vecLambda[0, 4] := (matQ_diag[4] * (vecX_pred[0, 4] - (350.0))) + ((matA[1, 4] * vecLambda[1, 1]) + (matA[2, 4] * vecLambda[1, 2]) + (matA[3, 4] * vecLambda[1, 3]) + (matA[4, 4] * vecLambda[1, 4]) + (matA[5, 4] * vecLambda[1, 5]) + (matA[6, 4] * vecLambda[1, 6]) + (matA[7, 4] * vecLambda[1, 7]) + (matA[8, 4] * vecLambda[1, 8]));
vecLambda[0, 5] := (matQ_diag[5] * (vecX_pred[0, 5] - (100.0))) + ((matA[1, 5] * vecLambda[1, 1]) + (matA[2, 5] * vecLambda[1, 2]) + (matA[3, 5] * vecLambda[1, 3]) + (matA[4, 5] * vecLambda[1, 4]) + (matA[5, 5] * vecLambda[1, 5]) + (matA[6, 5] * vecLambda[1, 6]) + (matA[7, 5] * vecLambda[1, 7]) + (matA[8, 5] * vecLambda[1, 8]));
vecLambda[0, 6] := (matQ_diag[6] * (vecX_pred[0, 6] - (rRef_VacuumPres))) + ((matA[1, 6] * vecLambda[1, 1]) + (matA[2, 6] * vecLambda[1, 2]) + (matA[3, 6] * vecLambda[1, 3]) + (matA[4, 6] * vecLambda[1, 4]) + (matA[5, 6] * vecLambda[1, 5]) + (matA[6, 6] * vecLambda[1, 6]) + (matA[7, 6] * vecLambda[1, 7]) + (matA[8, 6] * vecLambda[1, 8]));
vecLambda[0, 7] := (matQ_diag[7] * (vecX_pred[0, 7] - (65.0))) + ((matA[1, 7] * vecLambda[1, 1]) + (matA[2, 7] * vecLambda[1, 2]) + (matA[3, 7] * vecLambda[1, 3]) + (matA[4, 7] * vecLambda[1, 4]) + (matA[5, 7] * vecLambda[1, 5]) + (matA[6, 7] * vecLambda[1, 6]) + (matA[7, 7] * vecLambda[1, 7]) + (matA[8, 7] * vecLambda[1, 8]));
vecLambda[0, 8] := (matQ_diag[8] * (vecX_pred[0, 8] - (150.0))) + ((matA[1, 8] * vecLambda[1, 1]) + (matA[2, 8] * vecLambda[1, 2]) + (matA[3, 8] * vecLambda[1, 3]) + (matA[4, 8] * vecLambda[1, 4]) + (matA[5, 8] * vecLambda[1, 5]) + (matA[6, 8] * vecLambda[1, 6]) + (matA[7, 8] * vecLambda[1, 7]) + (matA[8, 8] * vecLambda[1, 8]));

(* --- Iteration 2: Actuator Gradient Evaluation across Horizon k=0 to 9 --- *)
(* Gradient Step k=0 *)
vecGradU[0, 1] := (matR_diag[1] * vecU_pred[0, 1]) + ((matB[1, 1] * vecLambda[1, 1]) + (matB[2, 1] * vecLambda[1, 2]) + (matB[3, 1] * vecLambda[1, 3]) + (matB[4, 1] * vecLambda[1, 4]) + (matB[5, 1] * vecLambda[1, 5]) + (matB[6, 1] * vecLambda[1, 6]) + (matB[7, 1] * vecLambda[1, 7]) + (matB[8, 1] * vecLambda[1, 8]));
vecGradU[0, 2] := (matR_diag[2] * vecU_pred[0, 2]) + ((matB[1, 2] * vecLambda[1, 1]) + (matB[2, 2] * vecLambda[1, 2]) + (matB[3, 2] * vecLambda[1, 3]) + (matB[4, 2] * vecLambda[1, 4]) + (matB[5, 2] * vecLambda[1, 5]) + (matB[6, 2] * vecLambda[1, 6]) + (matB[7, 2] * vecLambda[1, 7]) + (matB[8, 2] * vecLambda[1, 8]));
vecGradU[0, 3] := (matR_diag[3] * vecU_pred[0, 3]) + ((matB[1, 3] * vecLambda[1, 1]) + (matB[2, 3] * vecLambda[1, 2]) + (matB[3, 3] * vecLambda[1, 3]) + (matB[4, 3] * vecLambda[1, 4]) + (matB[5, 3] * vecLambda[1, 5]) + (matB[6, 3] * vecLambda[1, 6]) + (matB[7, 3] * vecLambda[1, 7]) + (matB[8, 3] * vecLambda[1, 8]));
vecGradU[0, 4] := (matR_diag[4] * vecU_pred[0, 4]) + ((matB[1, 4] * vecLambda[1, 1]) + (matB[2, 4] * vecLambda[1, 2]) + (matB[3, 4] * vecLambda[1, 3]) + (matB[4, 4] * vecLambda[1, 4]) + (matB[5, 4] * vecLambda[1, 5]) + (matB[6, 4] * vecLambda[1, 6]) + (matB[7, 4] * vecLambda[1, 7]) + (matB[8, 4] * vecLambda[1, 8]));

(* Gradient Step k=1 *)
vecGradU[1, 1] := (matR_diag[1] * vecU_pred[1, 1]) + ((matB[1, 1] * vecLambda[2, 1]) + (matB[2, 1] * vecLambda[2, 2]) + (matB[3, 1] * vecLambda[2, 3]) + (matB[4, 1] * vecLambda[2, 4]) + (matB[5, 1] * vecLambda[2, 5]) + (matB[6, 1] * vecLambda[2, 6]) + (matB[7, 1] * vecLambda[2, 7]) + (matB[8, 1] * vecLambda[2, 8]));
vecGradU[1, 2] := (matR_diag[2] * vecU_pred[1, 2]) + ((matB[1, 2] * vecLambda[2, 1]) + (matB[2, 2] * vecLambda[2, 2]) + (matB[3, 2] * vecLambda[2, 3]) + (matB[4, 2] * vecLambda[2, 4]) + (matB[5, 2] * vecLambda[2, 5]) + (matB[6, 2] * vecLambda[2, 6]) + (matB[7, 2] * vecLambda[2, 7]) + (matB[8, 2] * vecLambda[2, 8]));
vecGradU[1, 3] := (matR_diag[3] * vecU_pred[1, 3]) + ((matB[1, 3] * vecLambda[2, 1]) + (matB[2, 3] * vecLambda[2, 2]) + (matB[3, 3] * vecLambda[2, 3]) + (matB[4, 3] * vecLambda[2, 4]) + (matB[5, 3] * vecLambda[2, 5]) + (matB[6, 3] * vecLambda[2, 6]) + (matB[7, 3] * vecLambda[2, 7]) + (matB[8, 3] * vecLambda[2, 8]));
vecGradU[1, 4] := (matR_diag[4] * vecU_pred[1, 4]) + ((matB[1, 4] * vecLambda[2, 1]) + (matB[2, 4] * vecLambda[2, 2]) + (matB[3, 4] * vecLambda[2, 3]) + (matB[4, 4] * vecLambda[2, 4]) + (matB[5, 4] * vecLambda[2, 5]) + (matB[6, 4] * vecLambda[2, 6]) + (matB[7, 4] * vecLambda[2, 7]) + (matB[8, 4] * vecLambda[2, 8]));

(* Gradient Step k=2 *)
vecGradU[2, 1] := (matR_diag[1] * vecU_pred[2, 1]) + ((matB[1, 1] * vecLambda[3, 1]) + (matB[2, 1] * vecLambda[3, 2]) + (matB[3, 1] * vecLambda[3, 3]) + (matB[4, 1] * vecLambda[3, 4]) + (matB[5, 1] * vecLambda[3, 5]) + (matB[6, 1] * vecLambda[3, 6]) + (matB[7, 1] * vecLambda[3, 7]) + (matB[8, 1] * vecLambda[3, 8]));
vecGradU[2, 2] := (matR_diag[2] * vecU_pred[2, 2]) + ((matB[1, 2] * vecLambda[3, 1]) + (matB[2, 2] * vecLambda[3, 2]) + (matB[3, 2] * vecLambda[3, 3]) + (matB[4, 2] * vecLambda[3, 4]) + (matB[5, 2] * vecLambda[3, 5]) + (matB[6, 2] * vecLambda[3, 6]) + (matB[7, 2] * vecLambda[3, 7]) + (matB[8, 2] * vecLambda[3, 8]));
vecGradU[2, 3] := (matR_diag[3] * vecU_pred[2, 3]) + ((matB[1, 3] * vecLambda[3, 1]) + (matB[2, 3] * vecLambda[3, 2]) + (matB[3, 3] * vecLambda[3, 3]) + (matB[4, 3] * vecLambda[3, 4]) + (matB[5, 3] * vecLambda[3, 5]) + (matB[6, 3] * vecLambda[3, 6]) + (matB[7, 3] * vecLambda[3, 7]) + (matB[8, 3] * vecLambda[3, 8]));
vecGradU[2, 4] := (matR_diag[4] * vecU_pred[2, 4]) + ((matB[1, 4] * vecLambda[3, 1]) + (matB[2, 4] * vecLambda[3, 2]) + (matB[3, 4] * vecLambda[3, 3]) + (matB[4, 4] * vecLambda[3, 4]) + (matB[5, 4] * vecLambda[3, 5]) + (matB[6, 4] * vecLambda[3, 6]) + (matB[7, 4] * vecLambda[3, 7]) + (matB[8, 4] * vecLambda[3, 8]));

(* Gradient Step k=3 *)
vecGradU[3, 1] := (matR_diag[1] * vecU_pred[3, 1]) + ((matB[1, 1] * vecLambda[4, 1]) + (matB[2, 1] * vecLambda[4, 2]) + (matB[3, 1] * vecLambda[4, 3]) + (matB[4, 1] * vecLambda[4, 4]) + (matB[5, 1] * vecLambda[4, 5]) + (matB[6, 1] * vecLambda[4, 6]) + (matB[7, 1] * vecLambda[4, 7]) + (matB[8, 1] * vecLambda[4, 8]));
vecGradU[3, 2] := (matR_diag[2] * vecU_pred[3, 2]) + ((matB[1, 2] * vecLambda[4, 1]) + (matB[2, 2] * vecLambda[4, 2]) + (matB[3, 2] * vecLambda[4, 3]) + (matB[4, 2] * vecLambda[4, 4]) + (matB[5, 2] * vecLambda[4, 5]) + (matB[6, 2] * vecLambda[4, 6]) + (matB[7, 2] * vecLambda[4, 7]) + (matB[8, 2] * vecLambda[4, 8]));
vecGradU[3, 3] := (matR_diag[3] * vecU_pred[3, 3]) + ((matB[1, 3] * vecLambda[4, 1]) + (matB[2, 3] * vecLambda[4, 2]) + (matB[3, 3] * vecLambda[4, 3]) + (matB[4, 3] * vecLambda[4, 4]) + (matB[5, 3] * vecLambda[4, 5]) + (matB[6, 3] * vecLambda[4, 6]) + (matB[7, 3] * vecLambda[4, 7]) + (matB[8, 3] * vecLambda[4, 8]));
vecGradU[3, 4] := (matR_diag[4] * vecU_pred[3, 4]) + ((matB[1, 4] * vecLambda[4, 1]) + (matB[2, 4] * vecLambda[4, 2]) + (matB[3, 4] * vecLambda[4, 3]) + (matB[4, 4] * vecLambda[4, 4]) + (matB[5, 4] * vecLambda[4, 5]) + (matB[6, 4] * vecLambda[4, 6]) + (matB[7, 4] * vecLambda[4, 7]) + (matB[8, 4] * vecLambda[4, 8]));

(* Gradient Step k=4 *)
vecGradU[4, 1] := (matR_diag[1] * vecU_pred[4, 1]) + ((matB[1, 1] * vecLambda[5, 1]) + (matB[2, 1] * vecLambda[5, 2]) + (matB[3, 1] * vecLambda[5, 3]) + (matB[4, 1] * vecLambda[5, 4]) + (matB[5, 1] * vecLambda[5, 5]) + (matB[6, 1] * vecLambda[5, 6]) + (matB[7, 1] * vecLambda[5, 7]) + (matB[8, 1] * vecLambda[5, 8]));
vecGradU[4, 2] := (matR_diag[2] * vecU_pred[4, 2]) + ((matB[1, 2] * vecLambda[5, 1]) + (matB[2, 2] * vecLambda[5, 2]) + (matB[3, 2] * vecLambda[5, 3]) + (matB[4, 2] * vecLambda[5, 4]) + (matB[5, 2] * vecLambda[5, 5]) + (matB[6, 2] * vecLambda[5, 6]) + (matB[7, 2] * vecLambda[5, 7]) + (matB[8, 2] * vecLambda[5, 8]));
vecGradU[4, 3] := (matR_diag[3] * vecU_pred[4, 3]) + ((matB[1, 3] * vecLambda[5, 1]) + (matB[2, 3] * vecLambda[5, 2]) + (matB[3, 3] * vecLambda[5, 3]) + (matB[4, 3] * vecLambda[5, 4]) + (matB[5, 3] * vecLambda[5, 5]) + (matB[6, 3] * vecLambda[5, 6]) + (matB[7, 3] * vecLambda[5, 7]) + (matB[8, 3] * vecLambda[5, 8]));
vecGradU[4, 4] := (matR_diag[4] * vecU_pred[4, 4]) + ((matB[1, 4] * vecLambda[5, 1]) + (matB[2, 4] * vecLambda[5, 2]) + (matB[3, 4] * vecLambda[5, 3]) + (matB[4, 4] * vecLambda[5, 4]) + (matB[5, 4] * vecLambda[5, 5]) + (matB[6, 4] * vecLambda[5, 6]) + (matB[7, 4] * vecLambda[5, 7]) + (matB[8, 4] * vecLambda[5, 8]));

(* Gradient Step k=5 *)
vecGradU[5, 1] := (matR_diag[1] * vecU_pred[5, 1]) + ((matB[1, 1] * vecLambda[6, 1]) + (matB[2, 1] * vecLambda[6, 2]) + (matB[3, 1] * vecLambda[6, 3]) + (matB[4, 1] * vecLambda[6, 4]) + (matB[5, 1] * vecLambda[6, 5]) + (matB[6, 1] * vecLambda[6, 6]) + (matB[7, 1] * vecLambda[6, 7]) + (matB[8, 1] * vecLambda[6, 8]));
vecGradU[5, 2] := (matR_diag[2] * vecU_pred[5, 2]) + ((matB[1, 2] * vecLambda[6, 1]) + (matB[2, 2] * vecLambda[6, 2]) + (matB[3, 2] * vecLambda[6, 3]) + (matB[4, 2] * vecLambda[6, 4]) + (matB[5, 2] * vecLambda[6, 5]) + (matB[6, 2] * vecLambda[6, 6]) + (matB[7, 2] * vecLambda[6, 7]) + (matB[8, 2] * vecLambda[6, 8]));
vecGradU[5, 3] := (matR_diag[3] * vecU_pred[5, 3]) + ((matB[1, 3] * vecLambda[6, 1]) + (matB[2, 3] * vecLambda[6, 2]) + (matB[3, 3] * vecLambda[6, 3]) + (matB[4, 3] * vecLambda[6, 4]) + (matB[5, 3] * vecLambda[6, 5]) + (matB[6, 3] * vecLambda[6, 6]) + (matB[7, 3] * vecLambda[6, 7]) + (matB[8, 3] * vecLambda[6, 8]));
vecGradU[5, 4] := (matR_diag[4] * vecU_pred[5, 4]) + ((matB[1, 4] * vecLambda[6, 1]) + (matB[2, 4] * vecLambda[6, 2]) + (matB[3, 4] * vecLambda[6, 3]) + (matB[4, 4] * vecLambda[6, 4]) + (matB[5, 4] * vecLambda[6, 5]) + (matB[6, 4] * vecLambda[6, 6]) + (matB[7, 4] * vecLambda[6, 7]) + (matB[8, 4] * vecLambda[6, 8]));

(* Gradient Step k=6 *)
vecGradU[6, 1] := (matR_diag[1] * vecU_pred[6, 1]) + ((matB[1, 1] * vecLambda[7, 1]) + (matB[2, 1] * vecLambda[7, 2]) + (matB[3, 1] * vecLambda[7, 3]) + (matB[4, 1] * vecLambda[7, 4]) + (matB[5, 1] * vecLambda[7, 5]) + (matB[6, 1] * vecLambda[7, 6]) + (matB[7, 1] * vecLambda[7, 7]) + (matB[8, 1] * vecLambda[7, 8]));
vecGradU[6, 2] := (matR_diag[2] * vecU_pred[6, 2]) + ((matB[1, 2] * vecLambda[7, 1]) + (matB[2, 2] * vecLambda[7, 2]) + (matB[3, 2] * vecLambda[7, 3]) + (matB[4, 2] * vecLambda[7, 4]) + (matB[5, 2] * vecLambda[7, 5]) + (matB[6, 2] * vecLambda[7, 6]) + (matB[7, 2] * vecLambda[7, 7]) + (matB[8, 2] * vecLambda[7, 8]));
vecGradU[6, 3] := (matR_diag[3] * vecU_pred[6, 3]) + ((matB[1, 3] * vecLambda[7, 1]) + (matB[2, 3] * vecLambda[7, 2]) + (matB[3, 3] * vecLambda[7, 3]) + (matB[4, 3] * vecLambda[7, 4]) + (matB[5, 3] * vecLambda[7, 5]) + (matB[6, 3] * vecLambda[7, 6]) + (matB[7, 3] * vecLambda[7, 7]) + (matB[8, 3] * vecLambda[7, 8]));
vecGradU[6, 4] := (matR_diag[4] * vecU_pred[6, 4]) + ((matB[1, 4] * vecLambda[7, 1]) + (matB[2, 4] * vecLambda[7, 2]) + (matB[3, 4] * vecLambda[7, 3]) + (matB[4, 4] * vecLambda[7, 4]) + (matB[5, 4] * vecLambda[7, 5]) + (matB[6, 4] * vecLambda[7, 6]) + (matB[7, 4] * vecLambda[7, 7]) + (matB[8, 4] * vecLambda[7, 8]));

(* Gradient Step k=7 *)
vecGradU[7, 1] := (matR_diag[1] * vecU_pred[7, 1]) + ((matB[1, 1] * vecLambda[8, 1]) + (matB[2, 1] * vecLambda[8, 2]) + (matB[3, 1] * vecLambda[8, 3]) + (matB[4, 1] * vecLambda[8, 4]) + (matB[5, 1] * vecLambda[8, 5]) + (matB[6, 1] * vecLambda[8, 6]) + (matB[7, 1] * vecLambda[8, 7]) + (matB[8, 1] * vecLambda[8, 8]));
vecGradU[7, 2] := (matR_diag[2] * vecU_pred[7, 2]) + ((matB[1, 2] * vecLambda[8, 1]) + (matB[2, 2] * vecLambda[8, 2]) + (matB[3, 2] * vecLambda[8, 3]) + (matB[4, 2] * vecLambda[8, 4]) + (matB[5, 2] * vecLambda[8, 5]) + (matB[6, 2] * vecLambda[8, 6]) + (matB[7, 2] * vecLambda[8, 7]) + (matB[8, 2] * vecLambda[8, 8]));
vecGradU[7, 3] := (matR_diag[3] * vecU_pred[7, 3]) + ((matB[1, 3] * vecLambda[8, 1]) + (matB[2, 3] * vecLambda[8, 2]) + (matB[3, 3] * vecLambda[8, 3]) + (matB[4, 3] * vecLambda[8, 4]) + (matB[5, 3] * vecLambda[8, 5]) + (matB[6, 3] * vecLambda[8, 6]) + (matB[7, 3] * vecLambda[8, 7]) + (matB[8, 3] * vecLambda[8, 8]));
vecGradU[7, 4] := (matR_diag[4] * vecU_pred[7, 4]) + ((matB[1, 4] * vecLambda[8, 1]) + (matB[2, 4] * vecLambda[8, 2]) + (matB[3, 4] * vecLambda[8, 3]) + (matB[4, 4] * vecLambda[8, 4]) + (matB[5, 4] * vecLambda[8, 5]) + (matB[6, 4] * vecLambda[8, 6]) + (matB[7, 4] * vecLambda[8, 7]) + (matB[8, 4] * vecLambda[8, 8]));

(* Gradient Step k=8 *)
vecGradU[8, 1] := (matR_diag[1] * vecU_pred[8, 1]) + ((matB[1, 1] * vecLambda[9, 1]) + (matB[2, 1] * vecLambda[9, 2]) + (matB[3, 1] * vecLambda[9, 3]) + (matB[4, 1] * vecLambda[9, 4]) + (matB[5, 1] * vecLambda[9, 5]) + (matB[6, 1] * vecLambda[9, 6]) + (matB[7, 1] * vecLambda[9, 7]) + (matB[8, 1] * vecLambda[9, 8]));
vecGradU[8, 2] := (matR_diag[2] * vecU_pred[8, 2]) + ((matB[1, 2] * vecLambda[9, 1]) + (matB[2, 2] * vecLambda[9, 2]) + (matB[3, 2] * vecLambda[9, 3]) + (matB[4, 2] * vecLambda[9, 4]) + (matB[5, 2] * vecLambda[9, 5]) + (matB[6, 2] * vecLambda[9, 6]) + (matB[7, 2] * vecLambda[9, 7]) + (matB[8, 2] * vecLambda[9, 8]));
vecGradU[8, 3] := (matR_diag[3] * vecU_pred[8, 3]) + ((matB[1, 3] * vecLambda[9, 1]) + (matB[2, 3] * vecLambda[9, 2]) + (matB[3, 3] * vecLambda[9, 3]) + (matB[4, 3] * vecLambda[9, 4]) + (matB[5, 3] * vecLambda[9, 5]) + (matB[6, 3] * vecLambda[9, 6]) + (matB[7, 3] * vecLambda[9, 7]) + (matB[8, 3] * vecLambda[9, 8]));
vecGradU[8, 4] := (matR_diag[4] * vecU_pred[8, 4]) + ((matB[1, 4] * vecLambda[9, 1]) + (matB[2, 4] * vecLambda[9, 2]) + (matB[3, 4] * vecLambda[9, 3]) + (matB[4, 4] * vecLambda[9, 4]) + (matB[5, 4] * vecLambda[9, 5]) + (matB[6, 4] * vecLambda[9, 6]) + (matB[7, 4] * vecLambda[9, 7]) + (matB[8, 4] * vecLambda[9, 8]));

(* Gradient Step k=9 *)
vecGradU[9, 1] := (matR_diag[1] * vecU_pred[9, 1]) + ((matB[1, 1] * vecLambda[10, 1]) + (matB[2, 1] * vecLambda[10, 2]) + (matB[3, 1] * vecLambda[10, 3]) + (matB[4, 1] * vecLambda[10, 4]) + (matB[5, 1] * vecLambda[10, 5]) + (matB[6, 1] * vecLambda[10, 6]) + (matB[7, 1] * vecLambda[10, 7]) + (matB[8, 1] * vecLambda[10, 8]));
vecGradU[9, 2] := (matR_diag[2] * vecU_pred[9, 2]) + ((matB[1, 2] * vecLambda[10, 1]) + (matB[2, 2] * vecLambda[10, 2]) + (matB[3, 2] * vecLambda[10, 3]) + (matB[4, 2] * vecLambda[10, 4]) + (matB[5, 2] * vecLambda[10, 5]) + (matB[6, 2] * vecLambda[10, 6]) + (matB[7, 2] * vecLambda[10, 7]) + (matB[8, 2] * vecLambda[10, 8]));
vecGradU[9, 3] := (matR_diag[3] * vecU_pred[9, 3]) + ((matB[1, 3] * vecLambda[10, 1]) + (matB[2, 3] * vecLambda[10, 2]) + (matB[3, 3] * vecLambda[10, 3]) + (matB[4, 3] * vecLambda[10, 4]) + (matB[5, 3] * vecLambda[10, 5]) + (matB[6, 3] * vecLambda[10, 6]) + (matB[7, 3] * vecLambda[10, 7]) + (matB[8, 3] * vecLambda[10, 8]));
vecGradU[9, 4] := (matR_diag[4] * vecU_pred[9, 4]) + ((matB[1, 4] * vecLambda[10, 1]) + (matB[2, 4] * vecLambda[10, 2]) + (matB[3, 4] * vecLambda[10, 3]) + (matB[4, 4] * vecLambda[10, 4]) + (matB[5, 4] * vecLambda[10, 5]) + (matB[6, 4] * vecLambda[10, 6]) + (matB[7, 4] * vecLambda[10, 7]) + (matB[8, 4] * vecLambda[10, 8]));

(* --- Iteration 2: Projected Gradient Step & Actuator Physical Clamping [0% to 100%] --- *)
vecU_pred[0, 1] := vecU_pred[0, 1] - (rMPC_StepSizeAlpha * vecGradU[0, 1]);
IF vecU_pred[0, 1] < 0.0 THEN
    vecU_pred[0, 1] := 0.0;
ELSIF vecU_pred[0, 1] > 100.0 THEN
    vecU_pred[0, 1] := 100.0;
END_IF;
vecU_pred[0, 2] := vecU_pred[0, 2] - (rMPC_StepSizeAlpha * vecGradU[0, 2]);
IF vecU_pred[0, 2] < 0.0 THEN
    vecU_pred[0, 2] := 0.0;
ELSIF vecU_pred[0, 2] > 100.0 THEN
    vecU_pred[0, 2] := 100.0;
END_IF;
vecU_pred[0, 3] := vecU_pred[0, 3] - (rMPC_StepSizeAlpha * vecGradU[0, 3]);
IF vecU_pred[0, 3] < 0.0 THEN
    vecU_pred[0, 3] := 0.0;
ELSIF vecU_pred[0, 3] > 100.0 THEN
    vecU_pred[0, 3] := 100.0;
END_IF;
vecU_pred[0, 4] := vecU_pred[0, 4] - (rMPC_StepSizeAlpha * vecGradU[0, 4]);
IF vecU_pred[0, 4] < 0.0 THEN
    vecU_pred[0, 4] := 0.0;
ELSIF vecU_pred[0, 4] > 100.0 THEN
    vecU_pred[0, 4] := 100.0;
END_IF;

vecU_pred[1, 1] := vecU_pred[1, 1] - (rMPC_StepSizeAlpha * vecGradU[1, 1]);
IF vecU_pred[1, 1] < 0.0 THEN
    vecU_pred[1, 1] := 0.0;
ELSIF vecU_pred[1, 1] > 100.0 THEN
    vecU_pred[1, 1] := 100.0;
END_IF;
vecU_pred[1, 2] := vecU_pred[1, 2] - (rMPC_StepSizeAlpha * vecGradU[1, 2]);
IF vecU_pred[1, 2] < 0.0 THEN
    vecU_pred[1, 2] := 0.0;
ELSIF vecU_pred[1, 2] > 100.0 THEN
    vecU_pred[1, 2] := 100.0;
END_IF;
vecU_pred[1, 3] := vecU_pred[1, 3] - (rMPC_StepSizeAlpha * vecGradU[1, 3]);
IF vecU_pred[1, 3] < 0.0 THEN
    vecU_pred[1, 3] := 0.0;
ELSIF vecU_pred[1, 3] > 100.0 THEN
    vecU_pred[1, 3] := 100.0;
END_IF;
vecU_pred[1, 4] := vecU_pred[1, 4] - (rMPC_StepSizeAlpha * vecGradU[1, 4]);
IF vecU_pred[1, 4] < 0.0 THEN
    vecU_pred[1, 4] := 0.0;
ELSIF vecU_pred[1, 4] > 100.0 THEN
    vecU_pred[1, 4] := 100.0;
END_IF;

vecU_pred[2, 1] := vecU_pred[2, 1] - (rMPC_StepSizeAlpha * vecGradU[2, 1]);
IF vecU_pred[2, 1] < 0.0 THEN
    vecU_pred[2, 1] := 0.0;
ELSIF vecU_pred[2, 1] > 100.0 THEN
    vecU_pred[2, 1] := 100.0;
END_IF;
vecU_pred[2, 2] := vecU_pred[2, 2] - (rMPC_StepSizeAlpha * vecGradU[2, 2]);
IF vecU_pred[2, 2] < 0.0 THEN
    vecU_pred[2, 2] := 0.0;
ELSIF vecU_pred[2, 2] > 100.0 THEN
    vecU_pred[2, 2] := 100.0;
END_IF;
vecU_pred[2, 3] := vecU_pred[2, 3] - (rMPC_StepSizeAlpha * vecGradU[2, 3]);
IF vecU_pred[2, 3] < 0.0 THEN
    vecU_pred[2, 3] := 0.0;
ELSIF vecU_pred[2, 3] > 100.0 THEN
    vecU_pred[2, 3] := 100.0;
END_IF;
vecU_pred[2, 4] := vecU_pred[2, 4] - (rMPC_StepSizeAlpha * vecGradU[2, 4]);
IF vecU_pred[2, 4] < 0.0 THEN
    vecU_pred[2, 4] := 0.0;
ELSIF vecU_pred[2, 4] > 100.0 THEN
    vecU_pred[2, 4] := 100.0;
END_IF;

vecU_pred[3, 1] := vecU_pred[3, 1] - (rMPC_StepSizeAlpha * vecGradU[3, 1]);
IF vecU_pred[3, 1] < 0.0 THEN
    vecU_pred[3, 1] := 0.0;
ELSIF vecU_pred[3, 1] > 100.0 THEN
    vecU_pred[3, 1] := 100.0;
END_IF;
vecU_pred[3, 2] := vecU_pred[3, 2] - (rMPC_StepSizeAlpha * vecGradU[3, 2]);
IF vecU_pred[3, 2] < 0.0 THEN
    vecU_pred[3, 2] := 0.0;
ELSIF vecU_pred[3, 2] > 100.0 THEN
    vecU_pred[3, 2] := 100.0;
END_IF;
vecU_pred[3, 3] := vecU_pred[3, 3] - (rMPC_StepSizeAlpha * vecGradU[3, 3]);
IF vecU_pred[3, 3] < 0.0 THEN
    vecU_pred[3, 3] := 0.0;
ELSIF vecU_pred[3, 3] > 100.0 THEN
    vecU_pred[3, 3] := 100.0;
END_IF;
vecU_pred[3, 4] := vecU_pred[3, 4] - (rMPC_StepSizeAlpha * vecGradU[3, 4]);
IF vecU_pred[3, 4] < 0.0 THEN
    vecU_pred[3, 4] := 0.0;
ELSIF vecU_pred[3, 4] > 100.0 THEN
    vecU_pred[3, 4] := 100.0;
END_IF;

vecU_pred[4, 1] := vecU_pred[4, 1] - (rMPC_StepSizeAlpha * vecGradU[4, 1]);
IF vecU_pred[4, 1] < 0.0 THEN
    vecU_pred[4, 1] := 0.0;
ELSIF vecU_pred[4, 1] > 100.0 THEN
    vecU_pred[4, 1] := 100.0;
END_IF;
vecU_pred[4, 2] := vecU_pred[4, 2] - (rMPC_StepSizeAlpha * vecGradU[4, 2]);
IF vecU_pred[4, 2] < 0.0 THEN
    vecU_pred[4, 2] := 0.0;
ELSIF vecU_pred[4, 2] > 100.0 THEN
    vecU_pred[4, 2] := 100.0;
END_IF;
vecU_pred[4, 3] := vecU_pred[4, 3] - (rMPC_StepSizeAlpha * vecGradU[4, 3]);
IF vecU_pred[4, 3] < 0.0 THEN
    vecU_pred[4, 3] := 0.0;
ELSIF vecU_pred[4, 3] > 100.0 THEN
    vecU_pred[4, 3] := 100.0;
END_IF;
vecU_pred[4, 4] := vecU_pred[4, 4] - (rMPC_StepSizeAlpha * vecGradU[4, 4]);
IF vecU_pred[4, 4] < 0.0 THEN
    vecU_pred[4, 4] := 0.0;
ELSIF vecU_pred[4, 4] > 100.0 THEN
    vecU_pred[4, 4] := 100.0;
END_IF;

vecU_pred[5, 1] := vecU_pred[5, 1] - (rMPC_StepSizeAlpha * vecGradU[5, 1]);
IF vecU_pred[5, 1] < 0.0 THEN
    vecU_pred[5, 1] := 0.0;
ELSIF vecU_pred[5, 1] > 100.0 THEN
    vecU_pred[5, 1] := 100.0;
END_IF;
vecU_pred[5, 2] := vecU_pred[5, 2] - (rMPC_StepSizeAlpha * vecGradU[5, 2]);
IF vecU_pred[5, 2] < 0.0 THEN
    vecU_pred[5, 2] := 0.0;
ELSIF vecU_pred[5, 2] > 100.0 THEN
    vecU_pred[5, 2] := 100.0;
END_IF;
vecU_pred[5, 3] := vecU_pred[5, 3] - (rMPC_StepSizeAlpha * vecGradU[5, 3]);
IF vecU_pred[5, 3] < 0.0 THEN
    vecU_pred[5, 3] := 0.0;
ELSIF vecU_pred[5, 3] > 100.0 THEN
    vecU_pred[5, 3] := 100.0;
END_IF;
vecU_pred[5, 4] := vecU_pred[5, 4] - (rMPC_StepSizeAlpha * vecGradU[5, 4]);
IF vecU_pred[5, 4] < 0.0 THEN
    vecU_pred[5, 4] := 0.0;
ELSIF vecU_pred[5, 4] > 100.0 THEN
    vecU_pred[5, 4] := 100.0;
END_IF;

vecU_pred[6, 1] := vecU_pred[6, 1] - (rMPC_StepSizeAlpha * vecGradU[6, 1]);
IF vecU_pred[6, 1] < 0.0 THEN
    vecU_pred[6, 1] := 0.0;
ELSIF vecU_pred[6, 1] > 100.0 THEN
    vecU_pred[6, 1] := 100.0;
END_IF;
vecU_pred[6, 2] := vecU_pred[6, 2] - (rMPC_StepSizeAlpha * vecGradU[6, 2]);
IF vecU_pred[6, 2] < 0.0 THEN
    vecU_pred[6, 2] := 0.0;
ELSIF vecU_pred[6, 2] > 100.0 THEN
    vecU_pred[6, 2] := 100.0;
END_IF;
vecU_pred[6, 3] := vecU_pred[6, 3] - (rMPC_StepSizeAlpha * vecGradU[6, 3]);
IF vecU_pred[6, 3] < 0.0 THEN
    vecU_pred[6, 3] := 0.0;
ELSIF vecU_pred[6, 3] > 100.0 THEN
    vecU_pred[6, 3] := 100.0;
END_IF;
vecU_pred[6, 4] := vecU_pred[6, 4] - (rMPC_StepSizeAlpha * vecGradU[6, 4]);
IF vecU_pred[6, 4] < 0.0 THEN
    vecU_pred[6, 4] := 0.0;
ELSIF vecU_pred[6, 4] > 100.0 THEN
    vecU_pred[6, 4] := 100.0;
END_IF;

vecU_pred[7, 1] := vecU_pred[7, 1] - (rMPC_StepSizeAlpha * vecGradU[7, 1]);
IF vecU_pred[7, 1] < 0.0 THEN
    vecU_pred[7, 1] := 0.0;
ELSIF vecU_pred[7, 1] > 100.0 THEN
    vecU_pred[7, 1] := 100.0;
END_IF;
vecU_pred[7, 2] := vecU_pred[7, 2] - (rMPC_StepSizeAlpha * vecGradU[7, 2]);
IF vecU_pred[7, 2] < 0.0 THEN
    vecU_pred[7, 2] := 0.0;
ELSIF vecU_pred[7, 2] > 100.0 THEN
    vecU_pred[7, 2] := 100.0;
END_IF;
vecU_pred[7, 3] := vecU_pred[7, 3] - (rMPC_StepSizeAlpha * vecGradU[7, 3]);
IF vecU_pred[7, 3] < 0.0 THEN
    vecU_pred[7, 3] := 0.0;
ELSIF vecU_pred[7, 3] > 100.0 THEN
    vecU_pred[7, 3] := 100.0;
END_IF;
vecU_pred[7, 4] := vecU_pred[7, 4] - (rMPC_StepSizeAlpha * vecGradU[7, 4]);
IF vecU_pred[7, 4] < 0.0 THEN
    vecU_pred[7, 4] := 0.0;
ELSIF vecU_pred[7, 4] > 100.0 THEN
    vecU_pred[7, 4] := 100.0;
END_IF;

vecU_pred[8, 1] := vecU_pred[8, 1] - (rMPC_StepSizeAlpha * vecGradU[8, 1]);
IF vecU_pred[8, 1] < 0.0 THEN
    vecU_pred[8, 1] := 0.0;
ELSIF vecU_pred[8, 1] > 100.0 THEN
    vecU_pred[8, 1] := 100.0;
END_IF;
vecU_pred[8, 2] := vecU_pred[8, 2] - (rMPC_StepSizeAlpha * vecGradU[8, 2]);
IF vecU_pred[8, 2] < 0.0 THEN
    vecU_pred[8, 2] := 0.0;
ELSIF vecU_pred[8, 2] > 100.0 THEN
    vecU_pred[8, 2] := 100.0;
END_IF;
vecU_pred[8, 3] := vecU_pred[8, 3] - (rMPC_StepSizeAlpha * vecGradU[8, 3]);
IF vecU_pred[8, 3] < 0.0 THEN
    vecU_pred[8, 3] := 0.0;
ELSIF vecU_pred[8, 3] > 100.0 THEN
    vecU_pred[8, 3] := 100.0;
END_IF;
vecU_pred[8, 4] := vecU_pred[8, 4] - (rMPC_StepSizeAlpha * vecGradU[8, 4]);
IF vecU_pred[8, 4] < 0.0 THEN
    vecU_pred[8, 4] := 0.0;
ELSIF vecU_pred[8, 4] > 100.0 THEN
    vecU_pred[8, 4] := 100.0;
END_IF;

vecU_pred[9, 1] := vecU_pred[9, 1] - (rMPC_StepSizeAlpha * vecGradU[9, 1]);
IF vecU_pred[9, 1] < 0.0 THEN
    vecU_pred[9, 1] := 0.0;
ELSIF vecU_pred[9, 1] > 100.0 THEN
    vecU_pred[9, 1] := 100.0;
END_IF;
vecU_pred[9, 2] := vecU_pred[9, 2] - (rMPC_StepSizeAlpha * vecGradU[9, 2]);
IF vecU_pred[9, 2] < 0.0 THEN
    vecU_pred[9, 2] := 0.0;
ELSIF vecU_pred[9, 2] > 100.0 THEN
    vecU_pred[9, 2] := 100.0;
END_IF;
vecU_pred[9, 3] := vecU_pred[9, 3] - (rMPC_StepSizeAlpha * vecGradU[9, 3]);
IF vecU_pred[9, 3] < 0.0 THEN
    vecU_pred[9, 3] := 0.0;
ELSIF vecU_pred[9, 3] > 100.0 THEN
    vecU_pred[9, 3] := 100.0;
END_IF;
vecU_pred[9, 4] := vecU_pred[9, 4] - (rMPC_StepSizeAlpha * vecGradU[9, 4]);
IF vecU_pred[9, 4] < 0.0 THEN
    vecU_pred[9, 4] := 0.0;
ELSIF vecU_pred[9, 4] > 100.0 THEN
    vecU_pred[9, 4] := 100.0;
END_IF;

(* --- Dynamic Actuator Slew Rate Limiting & Command Dispatch (dt = 1.0 ms) --- *)
(* Valve Spool Slew Limit: Injection Servovalve max slew = 450.0 %/s -> 0.450 %/ms *)
rDeltaAct1 := vecU_pred[0, 1] - rCmd_InjectionServoCartridgeSpool;
IF rDeltaAct1 > 0.450 THEN
    rCmd_InjectionServoCartridgeSpool := rCmd_InjectionServoCartridgeSpool + 0.450;
ELSIF rDeltaAct1 < -0.450 THEN
    rCmd_InjectionServoCartridgeSpool := rCmd_InjectionServoCartridgeSpool - 0.450;
ELSE
    rCmd_InjectionServoCartridgeSpool := vecU_pred[0, 1];
END_IF;

(* Intensification Multiplier Slew Limit: Fast Switching Cartridge max slew = 1200.0 %/s -> 1.20 %/ms *)
rDeltaAct2 := vecU_pred[0, 2] - rCmd_IntensificationServoValve;
IF rDeltaAct2 > 1.200 THEN
    rCmd_IntensificationServoValve := rCmd_IntensificationServoValve + 1.200;
ELSIF rDeltaAct2 < -1.200 THEN
    rCmd_IntensificationServoValve := rCmd_IntensificationServoValve - 1.200;
ELSE
    rCmd_IntensificationServoValve := vecU_pred[0, 2];
END_IF;

(* Vacuum Throttle Valve Slew Limit: max slew = 250.0 %/s -> 0.250 %/ms *)
rDeltaAct3 := vecU_pred[0, 3] - rCmd_CavityVacuumThrottleValve;
IF rDeltaAct3 > 0.250 THEN
    rCmd_CavityVacuumThrottleValve := rCmd_CavityVacuumThrottleValve + 0.250;
ELSIF rDeltaAct3 < -0.250 THEN
    rCmd_CavityVacuumThrottleValve := rCmd_CavityVacuumThrottleValve - 0.250;
ELSE
    rCmd_CavityVacuumThrottleValve := vecU_pred[0, 3];
END_IF;

(* Hydraulic Swashplate Pump Slew Limit: max slew = 180.0 %/s -> 0.180 %/ms *)
rDeltaAct4 := vecU_pred[0, 4] - rCmd_HydraulicPumpSwashplate;
IF rDeltaAct4 > 0.180 THEN
    rCmd_HydraulicPumpSwashplate := rCmd_HydraulicPumpSwashplate + 0.180;
ELSIF rDeltaAct4 < -0.180 THEN
    rCmd_HydraulicPumpSwashplate := rCmd_HydraulicPumpSwashplate - 0.180;
ELSE
    rCmd_HydraulicPumpSwashplate := vecU_pred[0, 4];
END_IF;
