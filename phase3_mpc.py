# phase3_mpc.py

def get_phase3():
    return """(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PGD & SLEW LIMITS === *)

(* ---------------------------------------------------------------------------------------------- *)
(* REFERENCE TRAJECTORY GENERATION BASED ON ACTIVE INJECTION CYCLE PHASE                          *)
(* ---------------------------------------------------------------------------------------------- *)
CASE nFSM_State OF
    3: (* Injection Phase 1: High-Speed Velocity Profiling *)
        x_StateRef[1] := rInjectionSpeedSP_mms;
        x_StateRef[2] := rVP_SwitchoverPressSP_bar;
        x_StateRef[3] := rHotRunnerTempSP_degC;
        x_StateRef[4] := 180.0; (* Skin quenching initial temperature *)

    5: (* Dynamic Pack & Hold Phase 2: High Hydrostatic Compression *)
        x_StateRef[1] := 3.5;   (* Minimal creep velocity during crystallization pack *)
        x_StateRef[2] := rPackHoldPressSP_bar;
        x_StateRef[3] := rHotRunnerTempSP_degC;
        x_StateRef[4] := 95.0;  (* Solidification cooling skin target *)

    6: (* Plasticizing Screw Recovery: Backpressure Holding *)
        x_StateRef[1] := -15.0; (* Screw retraction velocity *)
        x_StateRef[2] := 15.0;  (* Low cavity residual pressure *)
        x_StateRef[3] := rHotRunnerTempSP_degC;
        x_StateRef[4] := 75.0;

    8, 9, 10, 11: (* Robot Take-Out Cooling Stages *)
        x_StateRef[1] := 0.0;
        x_StateRef[2] := 0.0;
        x_StateRef[3] := rHotRunnerTempSP_degC;
        x_StateRef[4] := rPreformSkinTempMax_degC;

    ELSE (* Idle, Clamp Lockup, or Standby *)
        x_StateRef[1] := 0.0;
        x_StateRef[2] := 0.0;
        x_StateRef[3] := rHotRunnerTempSP_degC;
        x_StateRef[4] := 25.0;
END_CASE;

(* ---------------------------------------------------------------------------------------------- *)
(* FORWARD STATE TRAJECTORY UNROLLING ACROSS PREDICTION HORIZON Np = 5                            *)
(* ---------------------------------------------------------------------------------------------- *)
(* Horizon Step k = 1 *)
x_HorizonPred[1, 1] := (A_Matrix[1, 1] * x_State[1]) + (A_Matrix[1, 2] * x_State[2]) +
                       (A_Matrix[1, 3] * x_State[3]) + (A_Matrix[1, 4] * x_State[4]) +
                       (B_Matrix[1, 1] * u_HorizonPred[1, 1]) + (B_Matrix[1, 2] * u_HorizonPred[1, 2]) +
                       (B_Matrix[1, 3] * u_HorizonPred[1, 3]) + (B_Matrix[1, 4] * u_HorizonPred[1, 4]);

x_HorizonPred[1, 2] := (A_Matrix[2, 1] * x_State[1]) + (A_Matrix[2, 2] * x_State[2]) +
                       (A_Matrix[2, 3] * x_State[3]) + (A_Matrix[2, 4] * x_State[4]) +
                       (B_Matrix[2, 1] * u_HorizonPred[1, 1]) + (B_Matrix[2, 2] * u_HorizonPred[1, 2]) +
                       (B_Matrix[2, 3] * u_HorizonPred[1, 3]) + (B_Matrix[2, 4] * u_HorizonPred[1, 4]);

x_HorizonPred[1, 3] := (A_Matrix[3, 1] * x_State[1]) + (A_Matrix[3, 2] * x_State[2]) +
                       (A_Matrix[3, 3] * x_State[3]) + (A_Matrix[3, 4] * x_State[4]) +
                       (B_Matrix[3, 1] * u_HorizonPred[1, 1]) + (B_Matrix[3, 2] * u_HorizonPred[1, 2]) +
                       (B_Matrix[3, 3] * u_HorizonPred[1, 3]) + (B_Matrix[3, 4] * u_HorizonPred[1, 4]);

x_HorizonPred[1, 4] := (A_Matrix[4, 1] * x_State[1]) + (A_Matrix[4, 2] * x_State[2]) +
                       (A_Matrix[4, 3] * x_State[3]) + (A_Matrix[4, 4] * x_State[4]) +
                       (B_Matrix[4, 1] * u_HorizonPred[1, 1]) + (B_Matrix[4, 2] * u_HorizonPred[1, 2]) +
                       (B_Matrix[4, 3] * u_HorizonPred[1, 3]) + (B_Matrix[4, 4] * u_HorizonPred[1, 4]);

(* Horizon Step k = 2 *)
x_HorizonPred[2, 1] := (A_Matrix[1, 1] * x_HorizonPred[1, 1]) + (A_Matrix[1, 2] * x_HorizonPred[1, 2]) +
                       (A_Matrix[1, 3] * x_HorizonPred[1, 3]) + (A_Matrix[1, 4] * x_HorizonPred[1, 4]) +
                       (B_Matrix[1, 1] * u_HorizonPred[2, 1]) + (B_Matrix[1, 2] * u_HorizonPred[2, 2]) +
                       (B_Matrix[1, 3] * u_HorizonPred[2, 3]) + (B_Matrix[1, 4] * u_HorizonPred[2, 4]);

x_HorizonPred[2, 2] := (A_Matrix[2, 1] * x_HorizonPred[1, 1]) + (A_Matrix[2, 2] * x_HorizonPred[1, 2]) +
                       (A_Matrix[2, 3] * x_HorizonPred[1, 3]) + (A_Matrix[2, 4] * x_HorizonPred[1, 4]) +
                       (B_Matrix[2, 1] * u_HorizonPred[2, 1]) + (B_Matrix[2, 2] * u_HorizonPred[2, 2]) +
                       (B_Matrix[2, 3] * u_HorizonPred[2, 3]) + (B_Matrix[2, 4] * u_HorizonPred[2, 4]);

x_HorizonPred[2, 3] := (A_Matrix[3, 1] * x_HorizonPred[1, 1]) + (A_Matrix[3, 2] * x_HorizonPred[1, 2]) +
                       (A_Matrix[3, 3] * x_HorizonPred[1, 3]) + (A_Matrix[3, 4] * x_HorizonPred[1, 4]) +
                       (B_Matrix[3, 1] * u_HorizonPred[2, 1]) + (B_Matrix[3, 2] * u_HorizonPred[2, 2]) +
                       (B_Matrix[3, 3] * u_HorizonPred[2, 3]) + (B_Matrix[3, 4] * u_HorizonPred[2, 4]);

x_HorizonPred[2, 4] := (A_Matrix[4, 1] * x_HorizonPred[1, 1]) + (A_Matrix[4, 2] * x_HorizonPred[1, 2]) +
                       (A_Matrix[4, 3] * x_HorizonPred[1, 3]) + (A_Matrix[4, 4] * x_HorizonPred[1, 4]) +
                       (B_Matrix[4, 1] * u_HorizonPred[2, 1]) + (B_Matrix[4, 2] * u_HorizonPred[2, 2]) +
                       (B_Matrix[4, 3] * u_HorizonPred[2, 3]) + (B_Matrix[4, 4] * u_HorizonPred[2, 4]);

(* Horizon Step k = 3 *)
x_HorizonPred[3, 1] := (A_Matrix[1, 1] * x_HorizonPred[2, 1]) + (A_Matrix[1, 2] * x_HorizonPred[2, 2]) +
                       (A_Matrix[1, 3] * x_HorizonPred[2, 3]) + (A_Matrix[1, 4] * x_HorizonPred[2, 4]) +
                       (B_Matrix[1, 1] * u_HorizonPred[3, 1]) + (B_Matrix[1, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[1, 3] * u_HorizonPred[3, 3]) + (B_Matrix[1, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[3, 2] := (A_Matrix[2, 1] * x_HorizonPred[2, 1]) + (A_Matrix[2, 2] * x_HorizonPred[2, 2]) +
                       (A_Matrix[2, 3] * x_HorizonPred[2, 3]) + (A_Matrix[2, 4] * x_HorizonPred[2, 4]) +
                       (B_Matrix[2, 1] * u_HorizonPred[3, 1]) + (B_Matrix[2, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[2, 3] * u_HorizonPred[3, 3]) + (B_Matrix[2, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[3, 3] := (A_Matrix[3, 1] * x_HorizonPred[2, 1]) + (A_Matrix[3, 2] * x_HorizonPred[2, 2]) +
                       (A_Matrix[3, 3] * x_HorizonPred[2, 3]) + (A_Matrix[3, 4] * x_HorizonPred[2, 4]) +
                       (B_Matrix[3, 1] * u_HorizonPred[3, 1]) + (B_Matrix[3, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[3, 3] * u_HorizonPred[3, 3]) + (B_Matrix[3, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[3, 4] := (A_Matrix[4, 1] * x_HorizonPred[2, 1]) + (A_Matrix[4, 2] * x_HorizonPred[2, 2]) +
                       (A_Matrix[4, 3] * x_HorizonPred[2, 3]) + (A_Matrix[4, 4] * x_HorizonPred[2, 4]) +
                       (B_Matrix[4, 1] * u_HorizonPred[3, 1]) + (B_Matrix[4, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[4, 3] * u_HorizonPred[3, 3]) + (B_Matrix[4, 4] * u_HorizonPred[3, 4]);

(* Horizon Step k = 4 (Control holds constant at step 3: u_pred[4] = u_pred[3]) *)
x_HorizonPred[4, 1] := (A_Matrix[1, 1] * x_HorizonPred[3, 1]) + (A_Matrix[1, 2] * x_HorizonPred[3, 2]) +
                       (A_Matrix[1, 3] * x_HorizonPred[3, 3]) + (A_Matrix[1, 4] * x_HorizonPred[3, 4]) +
                       (B_Matrix[1, 1] * u_HorizonPred[3, 1]) + (B_Matrix[1, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[1, 3] * u_HorizonPred[3, 3]) + (B_Matrix[1, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[4, 2] := (A_Matrix[2, 1] * x_HorizonPred[3, 1]) + (A_Matrix[2, 2] * x_HorizonPred[3, 2]) +
                       (A_Matrix[2, 3] * x_HorizonPred[3, 3]) + (A_Matrix[2, 4] * x_HorizonPred[3, 4]) +
                       (B_Matrix[2, 1] * u_HorizonPred[3, 1]) + (B_Matrix[2, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[2, 3] * u_HorizonPred[3, 3]) + (B_Matrix[2, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[4, 3] := (A_Matrix[3, 1] * x_HorizonPred[3, 1]) + (A_Matrix[3, 2] * x_HorizonPred[3, 2]) +
                       (A_Matrix[3, 3] * x_HorizonPred[3, 3]) + (A_Matrix[3, 4] * x_HorizonPred[3, 4]) +
                       (B_Matrix[3, 1] * u_HorizonPred[3, 1]) + (B_Matrix[3, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[3, 3] * u_HorizonPred[3, 3]) + (B_Matrix[3, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[4, 4] := (A_Matrix[4, 1] * x_HorizonPred[3, 1]) + (A_Matrix[4, 2] * x_HorizonPred[3, 2]) +
                       (A_Matrix[4, 3] * x_HorizonPred[3, 3]) + (A_Matrix[4, 4] * x_HorizonPred[3, 4]) +
                       (B_Matrix[4, 1] * u_HorizonPred[3, 1]) + (B_Matrix[4, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[4, 3] * u_HorizonPred[3, 3]) + (B_Matrix[4, 4] * u_HorizonPred[3, 4]);

(* Horizon Step k = 5 (Terminal Step) *)
x_HorizonPred[5, 1] := (A_Matrix[1, 1] * x_HorizonPred[4, 1]) + (A_Matrix[1, 2] * x_HorizonPred[4, 2]) +
                       (A_Matrix[1, 3] * x_HorizonPred[4, 3]) + (A_Matrix[1, 4] * x_HorizonPred[4, 4]) +
                       (B_Matrix[1, 1] * u_HorizonPred[3, 1]) + (B_Matrix[1, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[1, 3] * u_HorizonPred[3, 3]) + (B_Matrix[1, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[5, 2] := (A_Matrix[2, 1] * x_HorizonPred[4, 1]) + (A_Matrix[2, 2] * x_HorizonPred[4, 2]) +
                       (A_Matrix[2, 3] * x_HorizonPred[4, 3]) + (A_Matrix[2, 4] * x_HorizonPred[4, 4]) +
                       (B_Matrix[2, 1] * u_HorizonPred[3, 1]) + (B_Matrix[2, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[2, 3] * u_HorizonPred[3, 3]) + (B_Matrix[2, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[5, 3] := (A_Matrix[3, 1] * x_HorizonPred[4, 1]) + (A_Matrix[3, 2] * x_HorizonPred[4, 2]) +
                       (A_Matrix[3, 3] * x_HorizonPred[4, 3]) + (A_Matrix[3, 4] * x_HorizonPred[4, 4]) +
                       (B_Matrix[3, 1] * u_HorizonPred[3, 1]) + (B_Matrix[3, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[3, 3] * u_HorizonPred[3, 3]) + (B_Matrix[3, 4] * u_HorizonPred[3, 4]);

x_HorizonPred[5, 4] := (A_Matrix[4, 1] * x_HorizonPred[4, 1]) + (A_Matrix[4, 2] * x_HorizonPred[4, 2]) +
                       (A_Matrix[4, 3] * x_HorizonPred[4, 3]) + (A_Matrix[4, 4] * x_HorizonPred[4, 4]) +
                       (B_Matrix[4, 1] * u_HorizonPred[3, 1]) + (B_Matrix[4, 2] * u_HorizonPred[3, 2]) +
                       (B_Matrix[4, 3] * u_HorizonPred[3, 3]) + (B_Matrix[4, 4] * u_HorizonPred[3, 4]);

(* ---------------------------------------------------------------------------------------------- *)
(* QUADRATIC COST FUNCTIONAL EVALUATION: J_total = J_track + J_u + J_slew + J_term                 *)
(* ---------------------------------------------------------------------------------------------- *)
rCost_TrackingTotal := 0.0;
FOR k_idx := 1 TO 5 DO
    FOR m_idx := 1 TO 4 DO
        rTempCalc1 := x_HorizonPred[k_idx, m_idx] - x_StateRef[m_idx];
        rCost_TrackingTotal := rCost_TrackingTotal + (Q_WeightDiag[m_idx] * (rTempCalc1 * rTempCalc1));
    END_FOR;
END_FOR;

rCost_ControlTotal := 0.0;
FOR k_idx := 1 TO 3 DO
    FOR m_idx := 1 TO 4 DO
        rTempCalc1 := u_HorizonPred[k_idx, m_idx];
        rCost_ControlTotal := rCost_ControlTotal + (R_WeightDiag[m_idx] * (rTempCalc1 * rTempCalc1));
    END_FOR;
END_FOR;

rCost_SlewTotal := 0.0;
FOR m_idx := 1 TO 4 DO
    rTempCalc1 := u_HorizonPred[1, m_idx] - u_ControlPrev[m_idx];
    rCost_SlewTotal := rCost_SlewTotal + (R_DeltaWeightDiag[m_idx] * (rTempCalc1 * rTempCalc1));
END_FOR;
FOR k_idx := 2 TO 3 DO
    FOR m_idx := 1 TO 4 DO
        rTempCalc1 := u_HorizonPred[k_idx, m_idx] - u_HorizonPred[k_idx - 1, m_idx];
        rCost_SlewTotal := rCost_SlewTotal + (R_DeltaWeightDiag[m_idx] * (rTempCalc1 * rTempCalc1));
    END_FOR;
END_FOR;

rCost_TerminalTotal := 0.0;
FOR m_idx := 1 TO 4 DO
    rTempCalc1 := x_HorizonPred[5, m_idx] - x_StateRef[m_idx];
    rCost_TerminalTotal := rCost_TerminalTotal + (P_TerminalWeightDiag[m_idx] * (rTempCalc1 * rTempCalc1));
END_FOR;

rMPC_CostValue := rCost_TrackingTotal + rCost_ControlTotal + rCost_SlewTotal + rCost_TerminalTotal;

(* ---------------------------------------------------------------------------------------------- *)
(* BACKWARD ADJOINT COSTATE RECURSION (lambda_k)                                                  *)
(* ---------------------------------------------------------------------------------------------- *)
(* Terminal Adjoint Costate Vector at Horizon Step k = 5: lambda[5] = 2 * P * e[5] *)
lambda_Costate[5, 1] := 2.0 * P_TerminalWeightDiag[1] * (x_HorizonPred[5, 1] - x_StateRef[1]);
lambda_Costate[5, 2] := 2.0 * P_TerminalWeightDiag[2] * (x_HorizonPred[5, 2] - x_StateRef[2]);
lambda_Costate[5, 3] := 2.0 * P_TerminalWeightDiag[3] * (x_HorizonPred[5, 3] - x_StateRef[3]);
lambda_Costate[5, 4] := 2.0 * P_TerminalWeightDiag[4] * (x_HorizonPred[5, 4] - x_StateRef[4]);

(* Backward Adjoint Costate Recursion: lambda[k] = 2 * Q * e[k] + A^T * lambda[k+1] *)
(* Step k = 4 *)
lambda_Costate[4, 1] := (2.0 * Q_WeightDiag[1] * (x_HorizonPred[4, 1] - x_StateRef[1])) +
                        (A_Matrix[1, 1] * lambda_Costate[5, 1]) + (A_Matrix[2, 1] * lambda_Costate[5, 2]) +
                        (A_Matrix[3, 1] * lambda_Costate[5, 3]) + (A_Matrix[4, 1] * lambda_Costate[5, 4]);

lambda_Costate[4, 2] := (2.0 * Q_WeightDiag[2] * (x_HorizonPred[4, 2] - x_StateRef[2])) +
                        (A_Matrix[1, 2] * lambda_Costate[5, 1]) + (A_Matrix[2, 2] * lambda_Costate[5, 2]) +
                        (A_Matrix[3, 2] * lambda_Costate[5, 3]) + (A_Matrix[4, 2] * lambda_Costate[5, 4]);

lambda_Costate[4, 3] := (2.0 * Q_WeightDiag[3] * (x_HorizonPred[4, 3] - x_StateRef[3])) +
                        (A_Matrix[1, 3] * lambda_Costate[5, 1]) + (A_Matrix[2, 3] * lambda_Costate[5, 2]) +
                        (A_Matrix[3, 3] * lambda_Costate[5, 3]) + (A_Matrix[4, 3] * lambda_Costate[5, 4]);

lambda_Costate[4, 4] := (2.0 * Q_WeightDiag[4] * (x_HorizonPred[4, 4] - x_StateRef[4])) +
                        (A_Matrix[1, 4] * lambda_Costate[5, 1]) + (A_Matrix[2, 4] * lambda_Costate[5, 2]) +
                        (A_Matrix[3, 4] * lambda_Costate[5, 3]) + (A_Matrix[4, 4] * lambda_Costate[5, 4]);

(* Step k = 3 *)
lambda_Costate[3, 1] := (2.0 * Q_WeightDiag[1] * (x_HorizonPred[3, 1] - x_StateRef[1])) +
                        (A_Matrix[1, 1] * lambda_Costate[4, 1]) + (A_Matrix[2, 1] * lambda_Costate[4, 2]) +
                        (A_Matrix[3, 1] * lambda_Costate[4, 3]) + (A_Matrix[4, 1] * lambda_Costate[4, 4]);

lambda_Costate[3, 2] := (2.0 * Q_WeightDiag[2] * (x_HorizonPred[3, 2] - x_StateRef[2])) +
                        (A_Matrix[1, 2] * lambda_Costate[4, 1]) + (A_Matrix[2, 2] * lambda_Costate[4, 2]) +
                        (A_Matrix[3, 2] * lambda_Costate[4, 3]) + (A_Matrix[4, 2] * lambda_Costate[4, 4]);

lambda_Costate[3, 3] := (2.0 * Q_WeightDiag[3] * (x_HorizonPred[3, 3] - x_StateRef[3])) +
                        (A_Matrix[1, 3] * lambda_Costate[4, 1]) + (A_Matrix[2, 3] * lambda_Costate[4, 2]) +
                        (A_Matrix[3, 3] * lambda_Costate[4, 3]) + (A_Matrix[4, 3] * lambda_Costate[4, 4]);

lambda_Costate[3, 4] := (2.0 * Q_WeightDiag[4] * (x_HorizonPred[3, 4] - x_StateRef[4])) +
                        (A_Matrix[1, 4] * lambda_Costate[4, 1]) + (A_Matrix[2, 4] * lambda_Costate[4, 2]) +
                        (A_Matrix[3, 4] * lambda_Costate[4, 3]) + (A_Matrix[4, 4] * lambda_Costate[4, 4]);

(* Step k = 2 *)
lambda_Costate[2, 1] := (2.0 * Q_WeightDiag[1] * (x_HorizonPred[2, 1] - x_StateRef[1])) +
                        (A_Matrix[1, 1] * lambda_Costate[3, 1]) + (A_Matrix[2, 1] * lambda_Costate[3, 2]) +
                        (A_Matrix[3, 1] * lambda_Costate[3, 3]) + (A_Matrix[4, 1] * lambda_Costate[3, 4]);

lambda_Costate[2, 2] := (2.0 * Q_WeightDiag[2] * (x_HorizonPred[2, 2] - x_StateRef[2])) +
                        (A_Matrix[1, 2] * lambda_Costate[3, 1]) + (A_Matrix[2, 2] * lambda_Costate[3, 2]) +
                        (A_Matrix[3, 2] * lambda_Costate[3, 3]) + (A_Matrix[4, 2] * lambda_Costate[3, 4]);

lambda_Costate[2, 3] := (2.0 * Q_WeightDiag[3] * (x_HorizonPred[2, 3] - x_StateRef[3])) +
                        (A_Matrix[1, 3] * lambda_Costate[3, 1]) + (A_Matrix[2, 3] * lambda_Costate[3, 2]) +
                        (A_Matrix[3, 3] * lambda_Costate[3, 3]) + (A_Matrix[4, 3] * lambda_Costate[3, 4]);

lambda_Costate[2, 4] := (2.0 * Q_WeightDiag[4] * (x_HorizonPred[2, 4] - x_StateRef[4])) +
                        (A_Matrix[1, 4] * lambda_Costate[3, 1]) + (A_Matrix[2, 4] * lambda_Costate[3, 2]) +
                        (A_Matrix[3, 4] * lambda_Costate[3, 3]) + (A_Matrix[4, 4] * lambda_Costate[3, 4]);

(* Step k = 1 *)
lambda_Costate[1, 1] := (2.0 * Q_WeightDiag[1] * (x_HorizonPred[1, 1] - x_StateRef[1])) +
                        (A_Matrix[1, 1] * lambda_Costate[2, 1]) + (A_Matrix[2, 1] * lambda_Costate[2, 2]) +
                        (A_Matrix[3, 1] * lambda_Costate[2, 3]) + (A_Matrix[4, 1] * lambda_Costate[2, 4]);

lambda_Costate[1, 2] := (2.0 * Q_WeightDiag[2] * (x_HorizonPred[1, 2] - x_StateRef[2])) +
                        (A_Matrix[1, 2] * lambda_Costate[2, 1]) + (A_Matrix[2, 2] * lambda_Costate[2, 2]) +
                        (A_Matrix[3, 2] * lambda_Costate[2, 3]) + (A_Matrix[4, 2] * lambda_Costate[2, 4]);

lambda_Costate[1, 3] := (2.0 * Q_WeightDiag[3] * (x_HorizonPred[1, 3] - x_StateRef[3])) +
                        (A_Matrix[1, 3] * lambda_Costate[2, 1]) + (A_Matrix[2, 3] * lambda_Costate[2, 2]) +
                        (A_Matrix[3, 3] * lambda_Costate[2, 3]) + (A_Matrix[4, 3] * lambda_Costate[2, 4]);

lambda_Costate[1, 4] := (2.0 * Q_WeightDiag[4] * (x_HorizonPred[1, 4] - x_StateRef[4])) +
                        (A_Matrix[1, 4] * lambda_Costate[2, 1]) + (A_Matrix[2, 4] * lambda_Costate[2, 2]) +
                        (A_Matrix[3, 4] * lambda_Costate[2, 3]) + (A_Matrix[4, 4] * lambda_Costate[2, 4]);

(* ---------------------------------------------------------------------------------------------- *)
(* COST FUNCTIONAL GRADIENT COMPUTATION: grad_J = 2 * R * u + B^T * lambda                        *)
(* ---------------------------------------------------------------------------------------------- *)
FOR k_idx := 1 TO 3 DO
    grad_Cost[k_idx, 1] := (2.0 * R_WeightDiag[1] * u_HorizonPred[k_idx, 1]) +
                           (B_Matrix[1, 1] * lambda_Costate[k_idx, 1]) + (B_Matrix[2, 1] * lambda_Costate[k_idx, 2]) +
                           (B_Matrix[3, 1] * lambda_Costate[k_idx, 3]) + (B_Matrix[4, 1] * lambda_Costate[k_idx, 4]);

    grad_Cost[k_idx, 2] := (2.0 * R_WeightDiag[2] * u_HorizonPred[k_idx, 2]) +
                           (B_Matrix[1, 2] * lambda_Costate[k_idx, 1]) + (B_Matrix[2, 2] * lambda_Costate[k_idx, 2]) +
                           (B_Matrix[3, 2] * lambda_Costate[k_idx, 3]) + (B_Matrix[4, 2] * lambda_Costate[k_idx, 4]);

    grad_Cost[k_idx, 3] := (2.0 * R_WeightDiag[3] * u_HorizonPred[k_idx, 3]) +
                           (B_Matrix[1, 3] * lambda_Costate[k_idx, 1]) + (B_Matrix[2, 3] * lambda_Costate[k_idx, 2]) +
                           (B_Matrix[3, 3] * lambda_Costate[k_idx, 3]) + (B_Matrix[4, 3] * lambda_Costate[k_idx, 4]);

    grad_Cost[k_idx, 4] := (2.0 * R_WeightDiag[4] * u_HorizonPred[k_idx, 4]) +
                           (B_Matrix[1, 4] * lambda_Costate[k_idx, 1]) + (B_Matrix[2, 4] * lambda_Costate[k_idx, 2]) +
                           (B_Matrix[3, 4] * lambda_Costate[k_idx, 3]) + (B_Matrix[4, 4] * lambda_Costate[k_idx, 4]);
END_FOR;

(* ---------------------------------------------------------------------------------------------- *)
(* PROJECTED GRADIENT DESCENT (PGD) ACTUATOR UPDATE & SLEW RATE LIMITING                         *)
(* ---------------------------------------------------------------------------------------------- *)
FOR k_idx := 1 TO 3 DO
    FOR m_idx := 1 TO 4 DO
        (* Gradient descent step: u_new = u_old - alpha * grad *)
        rTempCalc1 := u_HorizonPred[k_idx, m_idx] - (rPGD_AlphaStep * grad_Cost[k_idx, m_idx]);

        (* Slew Rate Clamping *)
        IF k_idx = 1 THEN
            rTempCalc2 := rTempCalc1 - u_ControlPrev[m_idx];
            IF rTempCalc2 > slew_RateMax[m_idx] THEN
                rTempCalc1 := u_ControlPrev[m_idx] + slew_RateMax[m_idx];
            ELSIF rTempCalc2 < -slew_RateMax[m_idx] THEN
                rTempCalc1 := u_ControlPrev[m_idx] - slew_RateMax[m_idx];
            END_IF;
        ELSE
            rTempCalc2 := rTempCalc1 - u_HorizonPred[k_idx - 1, m_idx];
            IF rTempCalc2 > slew_RateMax[m_idx] THEN
                rTempCalc1 := u_HorizonPred[k_idx - 1, m_idx] + slew_RateMax[m_idx];
            ELSIF rTempCalc2 < -slew_RateMax[m_idx] THEN
                rTempCalc1 := u_HorizonPred[k_idx - 1, m_idx] - slew_RateMax[m_idx];
            END_IF;
        END_IF;

        (* Box Hard Saturation Projection *)
        IF rTempCalc1 > u_MaxSat[m_idx] THEN
            rTempCalc1 := u_MaxSat[m_idx];
        ELSIF rTempCalc1 < u_MinSat[m_idx] THEN
            rTempCalc1 := u_MinSat[m_idx];
        END_IF;

        u_HorizonPred[k_idx, m_idx] := rTempCalc1;
    END_FOR;
END_FOR;

(* V/P Transfer Cushion Constraint Projection *)
(* When screw approaches cushion boundary (within 3.0 mm of switchover limit), force velocity down *)
IF (nFSM_State = 3) AND (rActualScrewPos_mm <= (rVP_SwitchoverPosSP_mm + 3.0)) THEN
    IF u_HorizonPred[1, 1] > 25.0 THEN
        u_HorizonPred[1, 1] := 25.0; (* Decelerate injection servo spool to avoid mold slamming *)
    END_IF;
END_IF;

(* Store plant control commands for next scan *)
u_ControlPrev[1] := u_HorizonPred[1, 1];
u_ControlPrev[2] := u_HorizonPred[1, 2];
u_ControlPrev[3] := u_HorizonPred[1, 3];
u_ControlPrev[4] := u_HorizonPred[1, 4];
"""
