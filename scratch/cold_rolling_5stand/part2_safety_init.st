(* ============================================================================================== *)
(* INITIALIZATION: FIRST-CYCLE CYBER-PHYSICAL MATRICES & COEFFICIENT CALIBRATION                 *)
(* Pre-loads discrete plant dynamics A, B, C, D, MPC weights, and Legendre basis functions        *)
(* ============================================================================================== *)
IF NOT b_SystemInitialized THEN
    (* --- Base Task Cycle Period Default (2.0 ms = 0.002 s) --- *)
    IF i_rCycleTimeDelta_Sec <= 0.0001 OR i_rCycleTimeDelta_Sec > 0.1 THEN
        r_UtilityTempReal1 := 0.002; (* Default 2 ms [s] *)
    ELSE
        r_UtilityTempReal1 := i_rCycleTimeDelta_Sec;
    END_IF;

    (* --- Discrete Plant State-Space Matrix A (8x8) --- *)
    (* States: 1:h1_dev [um], 2:h5_dev [um], 3:Ten12_dev [kN], 4:Ten45_dev [kN], *)
    (*         5:Flat2_dev [I-u], 6:Flat4_dev [I-u], 7:Crown5_dev [um], 8:Slip5_dev [%] *)
    a_StateMatrix_A[1, 1] := 0.8850;
    a_StateMatrix_A[1, 2] := 0.0000;
    a_StateMatrix_A[1, 3] := -0.0125;
    a_StateMatrix_A[1, 4] := 0.0000;
    a_StateMatrix_A[1, 5] := 0.0000;
    a_StateMatrix_A[1, 6] := 0.0000;
    a_StateMatrix_A[1, 7] := 0.0000;
    a_StateMatrix_A[1, 8] := 0.0000;
    a_StateMatrix_A[2, 1] := 0.0820;
    a_StateMatrix_A[2, 2] := 0.8640;
    a_StateMatrix_A[2, 3] := 0.0000;
    a_StateMatrix_A[2, 4] := -0.0180;
    a_StateMatrix_A[2, 5] := 0.0150;
    a_StateMatrix_A[2, 6] := 0.0000;
    a_StateMatrix_A[2, 7] := 0.0240;
    a_StateMatrix_A[2, 8] := -0.0110;
    a_StateMatrix_A[3, 1] := 0.2450;
    a_StateMatrix_A[3, 2] := 0.0000;
    a_StateMatrix_A[3, 3] := 0.9200;
    a_StateMatrix_A[3, 4] := 0.0000;
    a_StateMatrix_A[3, 5] := 0.0000;
    a_StateMatrix_A[3, 6] := 0.0000;
    a_StateMatrix_A[3, 7] := 0.0000;
    a_StateMatrix_A[3, 8] := 0.0000;
    a_StateMatrix_A[4, 1] := 0.0000;
    a_StateMatrix_A[4, 2] := 0.3100;
    a_StateMatrix_A[4, 3] := 0.0000;
    a_StateMatrix_A[4, 4] := 0.9150;
    a_StateMatrix_A[4, 5] := -0.0220;
    a_StateMatrix_A[4, 6] := 0.0000;
    a_StateMatrix_A[4, 7] := 0.0000;
    a_StateMatrix_A[4, 8] := 0.0350;
    a_StateMatrix_A[5, 1] := 0.0000;
    a_StateMatrix_A[5, 2] := 0.0450;
    a_StateMatrix_A[5, 3] := 0.0000;
    a_StateMatrix_A[5, 4] := -0.0160;
    a_StateMatrix_A[5, 5] := 0.8750;
    a_StateMatrix_A[5, 6] := 0.0250;
    a_StateMatrix_A[5, 7] := 0.0850;
    a_StateMatrix_A[5, 8] := 0.0000;
    a_StateMatrix_A[6, 1] := 0.0000;
    a_StateMatrix_A[6, 2] := 0.0000;
    a_StateMatrix_A[6, 3] := 0.0000;
    a_StateMatrix_A[6, 4] := 0.0000;
    a_StateMatrix_A[6, 5] := 0.0180;
    a_StateMatrix_A[6, 6] := 0.8520;
    a_StateMatrix_A[6, 7] := 0.0420;
    a_StateMatrix_A[6, 8] := 0.0000;
    a_StateMatrix_A[7, 1] := 0.0000;
    a_StateMatrix_A[7, 2] := 0.0000;
    a_StateMatrix_A[7, 3] := 0.0000;
    a_StateMatrix_A[7, 4] := 0.0000;
    a_StateMatrix_A[7, 5] := 0.0000;
    a_StateMatrix_A[7, 6] := 0.0000;
    a_StateMatrix_A[7, 7] := 0.9920;
    a_StateMatrix_A[7, 8] := 0.0000;
    a_StateMatrix_A[8, 1] := 0.0000;
    a_StateMatrix_A[8, 2] := -0.0250;
    a_StateMatrix_A[8, 3] := 0.0000;
    a_StateMatrix_A[8, 4] := 0.0140;
    a_StateMatrix_A[8, 5] := 0.0000;
    a_StateMatrix_A[8, 6] := 0.0000;
    a_StateMatrix_A[8, 7] := 0.0000;
    a_StateMatrix_A[8, 8] := 0.8950;

    (* --- Discrete Input Coupling Matrix B (8x8) --- *)
    (* Inputs: 1:GapTrim1 [um], 2:GapTrim5 [um], 3:SpdTrim1 [rpm], 4:SpdTrim5 [rpm], *)
    (*         5:WRB_Trim [bar], 6:IRS_Trim [mm], 7:Cool_Trim [%], 8:TenBack_Trim [kN] *)
    b_InputMatrix_B[1, 1] := 0.7200;
    b_InputMatrix_B[1, 2] := 0.0000;
    b_InputMatrix_B[1, 3] := -0.0450;
    b_InputMatrix_B[1, 4] := 0.0000;
    b_InputMatrix_B[1, 5] := 0.0000;
    b_InputMatrix_B[1, 6] := 0.0000;
    b_InputMatrix_B[1, 7] := 0.0000;
    b_InputMatrix_B[1, 8] := -0.0280;
    b_InputMatrix_B[2, 1] := 0.0650;
    b_InputMatrix_B[2, 2] := 0.6950;
    b_InputMatrix_B[2, 3] := 0.0000;
    b_InputMatrix_B[2, 4] := -0.0520;
    b_InputMatrix_B[2, 5] := -0.0120;
    b_InputMatrix_B[2, 6] := -0.0080;
    b_InputMatrix_B[2, 7] := -0.0040;
    b_InputMatrix_B[2, 8] := 0.0000;
    b_InputMatrix_B[3, 1] := -0.4100;
    b_InputMatrix_B[3, 2] := 0.0000;
    b_InputMatrix_B[3, 3] := 0.3850;
    b_InputMatrix_B[3, 4] := 0.0000;
    b_InputMatrix_B[3, 5] := 0.0000;
    b_InputMatrix_B[3, 6] := 0.0000;
    b_InputMatrix_B[3, 7] := 0.0000;
    b_InputMatrix_B[3, 8] := 0.1500;
    b_InputMatrix_B[4, 1] := 0.0000;
    b_InputMatrix_B[4, 2] := -0.4850;
    b_InputMatrix_B[4, 3] := 0.0000;
    b_InputMatrix_B[4, 4] := 0.4120;
    b_InputMatrix_B[4, 5] := 0.0000;
    b_InputMatrix_B[4, 6] := 0.0000;
    b_InputMatrix_B[4, 7] := 0.0000;
    b_InputMatrix_B[4, 8] := 0.0000;
    b_InputMatrix_B[5, 1] := 0.0000;
    b_InputMatrix_B[5, 2] := -0.0250;
    b_InputMatrix_B[5, 3] := 0.0000;
    b_InputMatrix_B[5, 4] := 0.0000;
    b_InputMatrix_B[5, 5] := -0.1420;
    b_InputMatrix_B[5, 6] := -0.0350;
    b_InputMatrix_B[5, 7] := -0.0280;
    b_InputMatrix_B[5, 8] := 0.0000;
    b_InputMatrix_B[6, 1] := 0.0000;
    b_InputMatrix_B[6, 2] := 0.0000;
    b_InputMatrix_B[6, 3] := 0.0000;
    b_InputMatrix_B[6, 4] := 0.0000;
    b_InputMatrix_B[6, 5] := -0.0220;
    b_InputMatrix_B[6, 6] := -0.1650;
    b_InputMatrix_B[6, 7] := -0.0180;
    b_InputMatrix_B[6, 8] := 0.0000;
    b_InputMatrix_B[7, 1] := 0.0000;
    b_InputMatrix_B[7, 2] := 0.0000;
    b_InputMatrix_B[7, 3] := 0.0000;
    b_InputMatrix_B[7, 4] := 0.0000;
    b_InputMatrix_B[7, 5] := 0.0000;
    b_InputMatrix_B[7, 6] := 0.0000;
    b_InputMatrix_B[7, 7] := -0.0850;
    b_InputMatrix_B[7, 8] := 0.0000;
    b_InputMatrix_B[8, 1] := 0.0000;
    b_InputMatrix_B[8, 2] := 0.0350;
    b_InputMatrix_B[8, 3] := 0.0000;
    b_InputMatrix_B[8, 4] := 0.0280;
    b_InputMatrix_B[8, 5] := 0.0000;
    b_InputMatrix_B[8, 6] := 0.0000;
    b_InputMatrix_B[8, 7] := 0.0000;
    b_InputMatrix_B[8, 8] := 0.0000;

    (* --- Discrete Output Measurement Matrix C (8x8) --- *)
    c_OutputMatrix_C[1, 1] := 1.0000;
    c_OutputMatrix_C[1, 2] := 0.0000;
    c_OutputMatrix_C[1, 3] := 0.0000;
    c_OutputMatrix_C[1, 4] := 0.0000;
    c_OutputMatrix_C[1, 5] := 0.0000;
    c_OutputMatrix_C[1, 6] := 0.0000;
    c_OutputMatrix_C[1, 7] := 0.0000;
    c_OutputMatrix_C[1, 8] := 0.0000;
    c_OutputMatrix_C[2, 1] := 0.0000;
    c_OutputMatrix_C[2, 2] := 1.0000;
    c_OutputMatrix_C[2, 3] := 0.0000;
    c_OutputMatrix_C[2, 4] := 0.0000;
    c_OutputMatrix_C[2, 5] := 0.0000;
    c_OutputMatrix_C[2, 6] := 0.0000;
    c_OutputMatrix_C[2, 7] := 0.0000;
    c_OutputMatrix_C[2, 8] := 0.0000;
    c_OutputMatrix_C[3, 1] := 0.0000;
    c_OutputMatrix_C[3, 2] := 0.0000;
    c_OutputMatrix_C[3, 3] := 1.0000;
    c_OutputMatrix_C[3, 4] := 0.0000;
    c_OutputMatrix_C[3, 5] := 0.0000;
    c_OutputMatrix_C[3, 6] := 0.0000;
    c_OutputMatrix_C[3, 7] := 0.0000;
    c_OutputMatrix_C[3, 8] := 0.0000;
    c_OutputMatrix_C[4, 1] := 0.0000;
    c_OutputMatrix_C[4, 2] := 0.0000;
    c_OutputMatrix_C[4, 3] := 0.0000;
    c_OutputMatrix_C[4, 4] := 1.0000;
    c_OutputMatrix_C[4, 5] := 0.0000;
    c_OutputMatrix_C[4, 6] := 0.0000;
    c_OutputMatrix_C[4, 7] := 0.0000;
    c_OutputMatrix_C[4, 8] := 0.0000;
    c_OutputMatrix_C[5, 1] := 0.0000;
    c_OutputMatrix_C[5, 2] := 0.0000;
    c_OutputMatrix_C[5, 3] := 0.0000;
    c_OutputMatrix_C[5, 4] := 0.0000;
    c_OutputMatrix_C[5, 5] := 1.0000;
    c_OutputMatrix_C[5, 6] := 0.0000;
    c_OutputMatrix_C[5, 7] := 0.0000;
    c_OutputMatrix_C[5, 8] := 0.0000;
    c_OutputMatrix_C[6, 1] := 0.0000;
    c_OutputMatrix_C[6, 2] := 0.0000;
    c_OutputMatrix_C[6, 3] := 0.0000;
    c_OutputMatrix_C[6, 4] := 0.0000;
    c_OutputMatrix_C[6, 5] := 0.0000;
    c_OutputMatrix_C[6, 6] := 1.0000;
    c_OutputMatrix_C[6, 7] := 0.0000;
    c_OutputMatrix_C[6, 8] := 0.0000;
    c_OutputMatrix_C[7, 1] := 0.0000;
    c_OutputMatrix_C[7, 2] := 0.0000;
    c_OutputMatrix_C[7, 3] := 0.0000;
    c_OutputMatrix_C[7, 4] := 0.0000;
    c_OutputMatrix_C[7, 5] := 0.0000;
    c_OutputMatrix_C[7, 6] := 0.0000;
    c_OutputMatrix_C[7, 7] := 1.0000;
    c_OutputMatrix_C[7, 8] := 0.0000;
    c_OutputMatrix_C[8, 1] := 0.0000;
    c_OutputMatrix_C[8, 2] := 0.0000;
    c_OutputMatrix_C[8, 3] := 0.0000;
    c_OutputMatrix_C[8, 4] := 0.0000;
    c_OutputMatrix_C[8, 5] := 0.0000;
    c_OutputMatrix_C[8, 6] := 0.0000;
    c_OutputMatrix_C[8, 7] := 0.0000;
    c_OutputMatrix_C[8, 8] := 1.0000;

    (* --- Direct Feedthrough Matrix D (8x8) --- *)
    d_FeedthroughMatrix_D[1, 1] := 0.0000;
    d_FeedthroughMatrix_D[1, 2] := 0.0000;
    d_FeedthroughMatrix_D[1, 3] := 0.0000;
    d_FeedthroughMatrix_D[1, 4] := 0.0000;
    d_FeedthroughMatrix_D[1, 5] := 0.0000;
    d_FeedthroughMatrix_D[1, 6] := 0.0000;
    d_FeedthroughMatrix_D[1, 7] := 0.0000;
    d_FeedthroughMatrix_D[1, 8] := 0.0000;
    d_FeedthroughMatrix_D[2, 1] := 0.0000;
    d_FeedthroughMatrix_D[2, 2] := 0.0000;
    d_FeedthroughMatrix_D[2, 3] := 0.0000;
    d_FeedthroughMatrix_D[2, 4] := 0.0000;
    d_FeedthroughMatrix_D[2, 5] := 0.0000;
    d_FeedthroughMatrix_D[2, 6] := 0.0000;
    d_FeedthroughMatrix_D[2, 7] := 0.0000;
    d_FeedthroughMatrix_D[2, 8] := 0.0000;
    d_FeedthroughMatrix_D[3, 1] := 0.0000;
    d_FeedthroughMatrix_D[3, 2] := 0.0000;
    d_FeedthroughMatrix_D[3, 3] := 0.0000;
    d_FeedthroughMatrix_D[3, 4] := 0.0000;
    d_FeedthroughMatrix_D[3, 5] := 0.0000;
    d_FeedthroughMatrix_D[3, 6] := 0.0000;
    d_FeedthroughMatrix_D[3, 7] := 0.0000;
    d_FeedthroughMatrix_D[3, 8] := 0.0000;
    d_FeedthroughMatrix_D[4, 1] := 0.0000;
    d_FeedthroughMatrix_D[4, 2] := 0.0000;
    d_FeedthroughMatrix_D[4, 3] := 0.0000;
    d_FeedthroughMatrix_D[4, 4] := 0.0000;
    d_FeedthroughMatrix_D[4, 5] := 0.0000;
    d_FeedthroughMatrix_D[4, 6] := 0.0000;
    d_FeedthroughMatrix_D[4, 7] := 0.0000;
    d_FeedthroughMatrix_D[4, 8] := 0.0000;
    d_FeedthroughMatrix_D[5, 1] := 0.0000;
    d_FeedthroughMatrix_D[5, 2] := 0.0000;
    d_FeedthroughMatrix_D[5, 3] := 0.0000;
    d_FeedthroughMatrix_D[5, 4] := 0.0000;
    d_FeedthroughMatrix_D[5, 5] := 0.0000;
    d_FeedthroughMatrix_D[5, 6] := 0.0000;
    d_FeedthroughMatrix_D[5, 7] := 0.0000;
    d_FeedthroughMatrix_D[5, 8] := 0.0000;
    d_FeedthroughMatrix_D[6, 1] := 0.0000;
    d_FeedthroughMatrix_D[6, 2] := 0.0000;
    d_FeedthroughMatrix_D[6, 3] := 0.0000;
    d_FeedthroughMatrix_D[6, 4] := 0.0000;
    d_FeedthroughMatrix_D[6, 5] := 0.0000;
    d_FeedthroughMatrix_D[6, 6] := 0.0000;
    d_FeedthroughMatrix_D[6, 7] := 0.0000;
    d_FeedthroughMatrix_D[6, 8] := 0.0000;
    d_FeedthroughMatrix_D[7, 1] := 0.0000;
    d_FeedthroughMatrix_D[7, 2] := 0.0000;
    d_FeedthroughMatrix_D[7, 3] := 0.0000;
    d_FeedthroughMatrix_D[7, 4] := 0.0000;
    d_FeedthroughMatrix_D[7, 5] := 0.0000;
    d_FeedthroughMatrix_D[7, 6] := 0.0000;
    d_FeedthroughMatrix_D[7, 7] := 0.0000;
    d_FeedthroughMatrix_D[7, 8] := 0.0000;
    d_FeedthroughMatrix_D[8, 1] := 0.0000;
    d_FeedthroughMatrix_D[8, 2] := 0.0000;
    d_FeedthroughMatrix_D[8, 3] := 0.0000;
    d_FeedthroughMatrix_D[8, 4] := 0.0000;
    d_FeedthroughMatrix_D[8, 5] := 0.0000;
    d_FeedthroughMatrix_D[8, 6] := 0.0000;
    d_FeedthroughMatrix_D[8, 7] := 0.0000;
    d_FeedthroughMatrix_D[8, 8] := 0.0000;

    (* --- Discrete Steady-State Kalman Observer Gain L (8x8) --- *)
    r_KalmanObserverGain_L[1, 1] := 0.2500;
    r_KalmanObserverGain_L[1, 2] := 0.0050;
    r_KalmanObserverGain_L[1, 3] := 0.0000;
    r_KalmanObserverGain_L[1, 4] := 0.0000;
    r_KalmanObserverGain_L[1, 5] := 0.0000;
    r_KalmanObserverGain_L[1, 6] := 0.0000;
    r_KalmanObserverGain_L[1, 7] := 0.0000;
    r_KalmanObserverGain_L[1, 8] := 0.0000;
    r_KalmanObserverGain_L[2, 1] := 0.0050;
    r_KalmanObserverGain_L[2, 2] := 0.2800;
    r_KalmanObserverGain_L[2, 3] := 0.0050;
    r_KalmanObserverGain_L[2, 4] := 0.0000;
    r_KalmanObserverGain_L[2, 5] := 0.0000;
    r_KalmanObserverGain_L[2, 6] := 0.0000;
    r_KalmanObserverGain_L[2, 7] := 0.0000;
    r_KalmanObserverGain_L[2, 8] := 0.0000;
    r_KalmanObserverGain_L[3, 1] := 0.0000;
    r_KalmanObserverGain_L[3, 2] := 0.0050;
    r_KalmanObserverGain_L[3, 3] := 0.2200;
    r_KalmanObserverGain_L[3, 4] := 0.0050;
    r_KalmanObserverGain_L[3, 5] := 0.0000;
    r_KalmanObserverGain_L[3, 6] := 0.0000;
    r_KalmanObserverGain_L[3, 7] := 0.0000;
    r_KalmanObserverGain_L[3, 8] := 0.0000;
    r_KalmanObserverGain_L[4, 1] := 0.0000;
    r_KalmanObserverGain_L[4, 2] := 0.0000;
    r_KalmanObserverGain_L[4, 3] := 0.0050;
    r_KalmanObserverGain_L[4, 4] := 0.2400;
    r_KalmanObserverGain_L[4, 5] := 0.0050;
    r_KalmanObserverGain_L[4, 6] := 0.0000;
    r_KalmanObserverGain_L[4, 7] := 0.0000;
    r_KalmanObserverGain_L[4, 8] := 0.0000;
    r_KalmanObserverGain_L[5, 1] := 0.0000;
    r_KalmanObserverGain_L[5, 2] := 0.0000;
    r_KalmanObserverGain_L[5, 3] := 0.0000;
    r_KalmanObserverGain_L[5, 4] := 0.0050;
    r_KalmanObserverGain_L[5, 5] := 0.1800;
    r_KalmanObserverGain_L[5, 6] := 0.0050;
    r_KalmanObserverGain_L[5, 7] := 0.0000;
    r_KalmanObserverGain_L[5, 8] := 0.0000;
    r_KalmanObserverGain_L[6, 1] := 0.0000;
    r_KalmanObserverGain_L[6, 2] := 0.0000;
    r_KalmanObserverGain_L[6, 3] := 0.0000;
    r_KalmanObserverGain_L[6, 4] := 0.0000;
    r_KalmanObserverGain_L[6, 5] := 0.0050;
    r_KalmanObserverGain_L[6, 6] := 0.1600;
    r_KalmanObserverGain_L[6, 7] := 0.0050;
    r_KalmanObserverGain_L[6, 8] := 0.0000;
    r_KalmanObserverGain_L[7, 1] := 0.0000;
    r_KalmanObserverGain_L[7, 2] := 0.0000;
    r_KalmanObserverGain_L[7, 3] := 0.0000;
    r_KalmanObserverGain_L[7, 4] := 0.0000;
    r_KalmanObserverGain_L[7, 5] := 0.0000;
    r_KalmanObserverGain_L[7, 6] := 0.0050;
    r_KalmanObserverGain_L[7, 7] := 0.0950;
    r_KalmanObserverGain_L[7, 8] := 0.0050;
    r_KalmanObserverGain_L[8, 1] := 0.0000;
    r_KalmanObserverGain_L[8, 2] := 0.0000;
    r_KalmanObserverGain_L[8, 3] := 0.0000;
    r_KalmanObserverGain_L[8, 4] := 0.0000;
    r_KalmanObserverGain_L[8, 5] := 0.0000;
    r_KalmanObserverGain_L[8, 6] := 0.0000;
    r_KalmanObserverGain_L[8, 7] := 0.0050;
    r_KalmanObserverGain_L[8, 8] := 0.1500;

    (* --- MPC Stage Weights Q, R and Terminal Weight P --- *)
    q_StatePenaltyDiagonal_Q[1] := 15.00;
    r_ControlPenaltyDiagonal_R[1] := 0.80;
    p_TerminalCostDiagonal_P[1] := 45.00;
    q_StatePenaltyDiagonal_Q[2] := 25.00;
    r_ControlPenaltyDiagonal_R[2] := 1.20;
    p_TerminalCostDiagonal_P[2] := 75.00;
    q_StatePenaltyDiagonal_Q[3] := 5.00;
    r_ControlPenaltyDiagonal_R[3] := 0.40;
    p_TerminalCostDiagonal_P[3] := 15.00;
    q_StatePenaltyDiagonal_Q[4] := 8.00;
    r_ControlPenaltyDiagonal_R[4] := 0.60;
    p_TerminalCostDiagonal_P[4] := 24.00;
    q_StatePenaltyDiagonal_Q[5] := 12.00;
    r_ControlPenaltyDiagonal_R[5] := 0.50;
    p_TerminalCostDiagonal_P[5] := 36.00;
    q_StatePenaltyDiagonal_Q[6] := 10.00;
    r_ControlPenaltyDiagonal_R[6] := 0.70;
    p_TerminalCostDiagonal_P[6] := 30.00;
    q_StatePenaltyDiagonal_Q[7] := 2.00;
    r_ControlPenaltyDiagonal_R[7] := 0.30;
    p_TerminalCostDiagonal_P[7] := 6.00;
    q_StatePenaltyDiagonal_Q[8] := 4.00;
    r_ControlPenaltyDiagonal_R[8] := 0.50;
    p_TerminalCostDiagonal_P[8] := 12.00;

    (* --- Actuator Saturation Bounds & Slew Limits --- *)
    r_ActuatorLowerSaturation_UMin[1] := -150.00;
    r_ActuatorUpperSaturation_UMax[1] := 150.00;
    r_ActuatorSlewRateLimit_DeltaUMax[1] := 35.00;
    r_ActuatorLowerSaturation_UMin[2] := -120.00;
    r_ActuatorUpperSaturation_UMax[2] := 120.00;
    r_ActuatorSlewRateLimit_DeltaUMax[2] := 30.00;
    r_ActuatorLowerSaturation_UMin[3] := -80.00;
    r_ActuatorUpperSaturation_UMax[3] := 80.00;
    r_ActuatorSlewRateLimit_DeltaUMax[3] := 20.00;
    r_ActuatorLowerSaturation_UMin[4] := -100.00;
    r_ActuatorUpperSaturation_UMax[4] := 100.00;
    r_ActuatorSlewRateLimit_DeltaUMax[4] := 25.00;
    r_ActuatorLowerSaturation_UMin[5] := -40.00;
    r_ActuatorUpperSaturation_UMax[5] := 40.00;
    r_ActuatorSlewRateLimit_DeltaUMax[5] := 15.00;
    r_ActuatorLowerSaturation_UMin[6] := -80.00;
    r_ActuatorUpperSaturation_UMax[6] := 80.00;
    r_ActuatorSlewRateLimit_DeltaUMax[6] := 10.00;
    r_ActuatorLowerSaturation_UMin[7] := -50.00;
    r_ActuatorUpperSaturation_UMax[7] := 50.00;
    r_ActuatorSlewRateLimit_DeltaUMax[7] := 10.00;
    r_ActuatorLowerSaturation_UMin[8] := -60.00;
    r_ActuatorUpperSaturation_UMax[8] := 60.00;
    r_ActuatorSlewRateLimit_DeltaUMax[8] := 15.00;
    r_PGD_GradientStepSize_Alpha := 0.035;
    di_PGD_MaxIterations := 12;

    (* --- 2oo3 TMR Discrepancy Limits & Dwell Trip Thresholds --- *)
    r_TMR_Triad1_DiscrepancyLimits := 12.0; (* Thickness tolerance 12.0 [um] *)
    r_TMR_Triad2_DiscrepancyLimits := 250.0; (* Stand 1 roll force tolerance 250.0 [kN] *)
    r_TMR_Triad3_DiscrepancyLimits := 15.0;  (* Stand 4-5 strip tension tolerance 15.0 [kN] *)
    r_TMR_Triad4_DiscrepancyLimits := 8.5;   (* HAGC hydraulic pressure tolerance 8.5 [bar] *)
    r_TMR_DiscrepancyTripTimeLimit := 0.050; (* 50 ms dwell before channel isolation trip [s] *)

    (* --- BISRA Mill Spring Housing Stiffness & Zeroing Constants --- *)
    r_MillStiffnessModulus_M[1] := 5200.0; (* Stand 1 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[1] := 3200.0; (* Stand 1 F0 [kN] *)
    r_GapPositionZeroReference_S0[1] := 1850.0; (* Stand 1 S0 [um] *)
    r_OilFilmCoeff_K1[1] := 0.0350;
    r_OilFilmCoeff_K2[1] := 0.00001200;
    r_RollWearRateFactor[1] := 0.00420;
    r_EccentricityHarmonicNotchFreq[1] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[2] := 5350.0; (* Stand 2 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[2] := 3100.0; (* Stand 2 F0 [kN] *)
    r_GapPositionZeroReference_S0[2] := 1620.0; (* Stand 2 S0 [um] *)
    r_OilFilmCoeff_K1[2] := 0.0320;
    r_OilFilmCoeff_K2[2] := 0.00001100;
    r_RollWearRateFactor[2] := 0.00380;
    r_EccentricityHarmonicNotchFreq[2] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[3] := 5450.0; (* Stand 3 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[3] := 3050.0; (* Stand 3 F0 [kN] *)
    r_GapPositionZeroReference_S0[3] := 1410.0; (* Stand 3 S0 [um] *)
    r_OilFilmCoeff_K1[3] := 0.0300;
    r_OilFilmCoeff_K2[3] := 0.00001000;
    r_RollWearRateFactor[3] := 0.00350;
    r_EccentricityHarmonicNotchFreq[3] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[4] := 5600.0; (* Stand 4 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[4] := 2900.0; (* Stand 4 F0 [kN] *)
    r_GapPositionZeroReference_S0[4] := 1180.0; (* Stand 4 S0 [um] *)
    r_OilFilmCoeff_K1[4] := 0.0280;
    r_OilFilmCoeff_K2[4] := 0.00000900;
    r_RollWearRateFactor[4] := 0.00310;
    r_EccentricityHarmonicNotchFreq[4] := 4.85; (* Backup roll rotational fundamental [Hz] *)
    r_MillStiffnessModulus_M[5] := 5800.0; (* Stand 5 stiffness [kN/mm] *)
    r_RollForceZeroReference_F0[5] := 2750.0; (* Stand 5 F0 [kN] *)
    r_GapPositionZeroReference_S0[5] := 850.0; (* Stand 5 S0 [um] *)
    r_OilFilmCoeff_K1[5] := 0.0250;
    r_OilFilmCoeff_K2[5] := 0.00000800;
    r_RollWearRateFactor[5] := 0.00280;
    r_EccentricityHarmonicNotchFreq[5] := 4.85; (* Backup roll rotational fundamental [Hz] *)

    (* --- 32-Zone Lateral Coordinates & Orthogonal Legendre Polynomial Basis Vectors --- *)
    (* y in [-1.0(DS) .. +1.0(OS)], P1(y) = y, P2(y) = 3*y^2 - 1, P4(y) = 35*y^4 - 30*y^2 + 3 *)
    r_ZoneCoordinate_Y[1] := -1.00000;
    r_LegendreBasis_P1_Tilt[1] := -1.00000;
    r_LegendreBasis_P2_Parabolic[1] := 2.00000;
    r_LegendreBasis_P4_Quartic[1] := 8.00000;
    r_CoolingZoneDutyCycle_PWM[1] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[2] := -0.93548;
    r_LegendreBasis_P1_Tilt[2] := -0.93548;
    r_LegendreBasis_P2_Parabolic[2] := 1.62539;
    r_LegendreBasis_P4_Quartic[2] := 3.55094;
    r_CoolingZoneDutyCycle_PWM[2] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[3] := -0.87097;
    r_LegendreBasis_P1_Tilt[3] := -0.87097;
    r_LegendreBasis_P2_Parabolic[3] := 1.27575;
    r_LegendreBasis_P4_Quartic[3] := 0.38324;
    r_CoolingZoneDutyCycle_PWM[3] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[4] := -0.80645;
    r_LegendreBasis_P1_Tilt[4] := -0.80645;
    r_LegendreBasis_P2_Parabolic[4] := 0.95109;
    r_LegendreBasis_P4_Quartic[4] := -1.70685;
    r_CoolingZoneDutyCycle_PWM[4] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[5] := -0.74194;
    r_LegendreBasis_P1_Tilt[5] := -0.74194;
    r_LegendreBasis_P2_Parabolic[5] := 0.65140;
    r_LegendreBasis_P4_Quartic[5] := -2.90851;
    r_CoolingZoneDutyCycle_PWM[5] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[6] := -0.67742;
    r_LegendreBasis_P1_Tilt[6] := -0.67742;
    r_LegendreBasis_P2_Parabolic[6] := 0.37669;
    r_LegendreBasis_P4_Quartic[6] := -3.39638;
    r_CoolingZoneDutyCycle_PWM[6] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[7] := -0.61290;
    r_LegendreBasis_P1_Tilt[7] := -0.61290;
    r_LegendreBasis_P2_Parabolic[7] := 0.12695;
    r_LegendreBasis_P4_Quartic[7] := -3.33055;
    r_CoolingZoneDutyCycle_PWM[7] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[8] := -0.54839;
    r_LegendreBasis_P1_Tilt[8] := -0.54839;
    r_LegendreBasis_P2_Parabolic[8] := -0.09781;
    r_LegendreBasis_P4_Quartic[8] := -2.85654;
    r_CoolingZoneDutyCycle_PWM[8] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[9] := -0.48387;
    r_LegendreBasis_P1_Tilt[9] := -0.48387;
    r_LegendreBasis_P2_Parabolic[9] := -0.29761;
    r_LegendreBasis_P4_Quartic[9] := -2.10533;
    r_CoolingZoneDutyCycle_PWM[9] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[10] := -0.41935;
    r_LegendreBasis_P1_Tilt[10] := -0.41935;
    r_LegendreBasis_P2_Parabolic[10] := -0.47242;
    r_LegendreBasis_P4_Quartic[10] := -1.19334;
    r_CoolingZoneDutyCycle_PWM[10] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[11] := -0.35484;
    r_LegendreBasis_P1_Tilt[11] := -0.35484;
    r_LegendreBasis_P2_Parabolic[11] := -0.62227;
    r_LegendreBasis_P4_Quartic[11] := -0.22244;
    r_CoolingZoneDutyCycle_PWM[11] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[12] := -0.29032;
    r_LegendreBasis_P1_Tilt[12] := -0.29032;
    r_LegendreBasis_P2_Parabolic[12] := -0.74714;
    r_LegendreBasis_P4_Quartic[12] := 0.72004;
    r_CoolingZoneDutyCycle_PWM[12] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[13] := -0.22581;
    r_LegendreBasis_P1_Tilt[13] := -0.22581;
    r_LegendreBasis_P2_Parabolic[13] := -0.84703;
    r_LegendreBasis_P4_Quartic[13] := 1.56134;
    r_CoolingZoneDutyCycle_PWM[13] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[14] := -0.16129;
    r_LegendreBasis_P1_Tilt[14] := -0.16129;
    r_LegendreBasis_P2_Parabolic[14] := -0.92196;
    r_LegendreBasis_P4_Quartic[14] := 2.24325;
    r_CoolingZoneDutyCycle_PWM[14] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[15] := -0.09677;
    r_LegendreBasis_P1_Tilt[15] := -0.09677;
    r_LegendreBasis_P2_Parabolic[15] := -0.97190;
    r_LegendreBasis_P4_Quartic[15] := 2.72211;
    r_CoolingZoneDutyCycle_PWM[15] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[16] := -0.03226;
    r_LegendreBasis_P1_Tilt[16] := -0.03226;
    r_LegendreBasis_P2_Parabolic[16] := -0.99688;
    r_LegendreBasis_P4_Quartic[16] := 2.96882;
    r_CoolingZoneDutyCycle_PWM[16] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[17] := 0.03226;
    r_LegendreBasis_P1_Tilt[17] := 0.03226;
    r_LegendreBasis_P2_Parabolic[17] := -0.99688;
    r_LegendreBasis_P4_Quartic[17] := 2.96882;
    r_CoolingZoneDutyCycle_PWM[17] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[18] := 0.09677;
    r_LegendreBasis_P1_Tilt[18] := 0.09677;
    r_LegendreBasis_P2_Parabolic[18] := -0.97190;
    r_LegendreBasis_P4_Quartic[18] := 2.72211;
    r_CoolingZoneDutyCycle_PWM[18] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[19] := 0.16129;
    r_LegendreBasis_P1_Tilt[19] := 0.16129;
    r_LegendreBasis_P2_Parabolic[19] := -0.92196;
    r_LegendreBasis_P4_Quartic[19] := 2.24325;
    r_CoolingZoneDutyCycle_PWM[19] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[20] := 0.22581;
    r_LegendreBasis_P1_Tilt[20] := 0.22581;
    r_LegendreBasis_P2_Parabolic[20] := -0.84703;
    r_LegendreBasis_P4_Quartic[20] := 1.56134;
    r_CoolingZoneDutyCycle_PWM[20] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[21] := 0.29032;
    r_LegendreBasis_P1_Tilt[21] := 0.29032;
    r_LegendreBasis_P2_Parabolic[21] := -0.74714;
    r_LegendreBasis_P4_Quartic[21] := 0.72004;
    r_CoolingZoneDutyCycle_PWM[21] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[22] := 0.35484;
    r_LegendreBasis_P1_Tilt[22] := 0.35484;
    r_LegendreBasis_P2_Parabolic[22] := -0.62227;
    r_LegendreBasis_P4_Quartic[22] := -0.22244;
    r_CoolingZoneDutyCycle_PWM[22] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[23] := 0.41935;
    r_LegendreBasis_P1_Tilt[23] := 0.41935;
    r_LegendreBasis_P2_Parabolic[23] := -0.47242;
    r_LegendreBasis_P4_Quartic[23] := -1.19334;
    r_CoolingZoneDutyCycle_PWM[23] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[24] := 0.48387;
    r_LegendreBasis_P1_Tilt[24] := 0.48387;
    r_LegendreBasis_P2_Parabolic[24] := -0.29761;
    r_LegendreBasis_P4_Quartic[24] := -2.10533;
    r_CoolingZoneDutyCycle_PWM[24] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[25] := 0.54839;
    r_LegendreBasis_P1_Tilt[25] := 0.54839;
    r_LegendreBasis_P2_Parabolic[25] := -0.09781;
    r_LegendreBasis_P4_Quartic[25] := -2.85654;
    r_CoolingZoneDutyCycle_PWM[25] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[26] := 0.61290;
    r_LegendreBasis_P1_Tilt[26] := 0.61290;
    r_LegendreBasis_P2_Parabolic[26] := 0.12695;
    r_LegendreBasis_P4_Quartic[26] := -3.33055;
    r_CoolingZoneDutyCycle_PWM[26] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[27] := 0.67742;
    r_LegendreBasis_P1_Tilt[27] := 0.67742;
    r_LegendreBasis_P2_Parabolic[27] := 0.37669;
    r_LegendreBasis_P4_Quartic[27] := -3.39638;
    r_CoolingZoneDutyCycle_PWM[27] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[28] := 0.74194;
    r_LegendreBasis_P1_Tilt[28] := 0.74194;
    r_LegendreBasis_P2_Parabolic[28] := 0.65140;
    r_LegendreBasis_P4_Quartic[28] := -2.90851;
    r_CoolingZoneDutyCycle_PWM[28] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[29] := 0.80645;
    r_LegendreBasis_P1_Tilt[29] := 0.80645;
    r_LegendreBasis_P2_Parabolic[29] := 0.95109;
    r_LegendreBasis_P4_Quartic[29] := -1.70685;
    r_CoolingZoneDutyCycle_PWM[29] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[30] := 0.87097;
    r_LegendreBasis_P1_Tilt[30] := 0.87097;
    r_LegendreBasis_P2_Parabolic[30] := 1.27575;
    r_LegendreBasis_P4_Quartic[30] := 0.38324;
    r_CoolingZoneDutyCycle_PWM[30] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[31] := 0.93548;
    r_LegendreBasis_P1_Tilt[31] := 0.93548;
    r_LegendreBasis_P2_Parabolic[31] := 1.62539;
    r_LegendreBasis_P4_Quartic[31] := 3.55094;
    r_CoolingZoneDutyCycle_PWM[31] := 25.0; (* Default baseline cooling spray duty 25% [%] *)
    r_ZoneCoordinate_Y[32] := 1.00000;
    r_LegendreBasis_P1_Tilt[32] := 1.00000;
    r_LegendreBasis_P2_Parabolic[32] := 2.00000;
    r_LegendreBasis_P4_Quartic[32] := 8.00000;
    r_CoolingZoneDutyCycle_PWM[32] := 25.0; (* Default baseline cooling spray duty 25% [%] *)

    r_Sensitivity_WRB_to_Lambda2 := 0.285;  (* [bar/I-unit] *)
    r_Sensitivity_IRB_to_Lambda2 := 0.195;  (* [bar/I-unit] *)
    r_Sensitivity_IRS_to_Lambda4 := 0.420;  (* [mm/I-unit] *)
    r_Sensitivity_Tilt_to_Lambda1 := 0.650; (* [um/I-unit] *)
    r_CoolingPWM_BasePeriod := 2.5;         (* 2.5 s base PWM period for spray solenoids [s] *)

    (* --- 2D Work Roll Thermal Diffusion Model Parameters --- *)
    r_RollThermalConductivity_K := 38.5;     (* High-Cr forged roll steel [W/(m*K)] *)
    r_RollSpecificHeat_Cp := 480.0;          (* [J/(kg*K)] *)
    r_RollDensity_Rho := 7850.0;             (* [kg/m3] *)
    r_RollThermalDiffusivity_Alpha := 38.5 / (7850.0 * 480.0); (* ~1.02e-5 [m2/s] *)
    r_RollThermalExpansionCoeff := 0.0000122; (* 12.2 um/(m*K) [1/K] *)
    r_WorkRollDiameter_Nominal := 425.0;     (* Nominal diameter 425 mm [mm] *)
    r_WorkRollBarrelLength := 1950.0;        (* Barrel length 1950 mm [mm] *)
    r_RollThermalNodes_T[1, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 1] := 45.0;
    r_RollThermalNodes_T[1, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 2] := 45.0;
    r_RollThermalNodes_T[1, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 3] := 45.0;
    r_RollThermalNodes_T[1, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[1, 4] := 45.0;
    r_RollThermalNodes_T[2, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 1] := 45.0;
    r_RollThermalNodes_T[2, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 2] := 45.0;
    r_RollThermalNodes_T[2, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 3] := 45.0;
    r_RollThermalNodes_T[2, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[2, 4] := 45.0;
    r_RollThermalNodes_T[3, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 1] := 45.0;
    r_RollThermalNodes_T[3, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 2] := 45.0;
    r_RollThermalNodes_T[3, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 3] := 45.0;
    r_RollThermalNodes_T[3, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[3, 4] := 45.0;
    r_RollThermalNodes_T[4, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 1] := 45.0;
    r_RollThermalNodes_T[4, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 2] := 45.0;
    r_RollThermalNodes_T[4, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 3] := 45.0;
    r_RollThermalNodes_T[4, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[4, 4] := 45.0;
    r_RollThermalNodes_T[5, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 1] := 45.0;
    r_RollThermalNodes_T[5, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 2] := 45.0;
    r_RollThermalNodes_T[5, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 3] := 45.0;
    r_RollThermalNodes_T[5, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[5, 4] := 45.0;
    r_RollThermalNodes_T[6, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 1] := 45.0;
    r_RollThermalNodes_T[6, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 2] := 45.0;
    r_RollThermalNodes_T[6, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 3] := 45.0;
    r_RollThermalNodes_T[6, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[6, 4] := 45.0;
    r_RollThermalNodes_T[7, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 1] := 45.0;
    r_RollThermalNodes_T[7, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 2] := 45.0;
    r_RollThermalNodes_T[7, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 3] := 45.0;
    r_RollThermalNodes_T[7, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[7, 4] := 45.0;
    r_RollThermalNodes_T[8, 1] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 1] := 45.0;
    r_RollThermalNodes_T[8, 2] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 2] := 45.0;
    r_RollThermalNodes_T[8, 3] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 3] := 45.0;
    r_RollThermalNodes_T[8, 4] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)
    r_RollThermalNodes_T_Prev[8, 4] := 45.0;

    (* --- Inter-Stand Tension PI Gains & Decoupling Ratios --- *)
    r_TensionGain_Kp := 0.045;               (* Proportional gain [rpm/kN] *)
    r_TensionGain_Ti := 0.250;               (* Reset integral time [s] *)
    r_TensionDecouplingRatio_S1 := 0.88;     (* Stand 1 speed decoupling feedforward gain [-] *)
    r_TensionDecouplingRatio_S2 := 0.92;     (* Stand 2 speed decoupling feedforward gain [-] *)
    r_TensionDecouplingRatio_S3 := 0.95;     (* Stand 3 speed decoupling feedforward gain [-] *)
    r_TensionDecouplingRatio_S4 := 0.98;     (* Stand 4 speed decoupling feedforward gain [-] *)

    (* --- PackML Machine Dimensions & Defaults --- *)
    di_PackML_CurrentState := 2;             (* Initial state = STOPPED (2) [-] *)
    di_PackML_PreviousState := 2;
    r_PackML_StateDwellTimer := 0.0;
    di_PackML_InternalSubstep := 0;
    r_MillTotalLength_EntryToExit := 68.5;   (* Total strip line pass line distance 68.5 m [m] *)
    r_WeldSeamSlowdownSpeed := 120.0;        (* Crawling speed for weld seam passage 120 m/min [m/min] *)

    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands, & Debounce Durations --- *)
    r_Alarm_TripPoint_HH[1] := 25.0;
    r_Alarm_TripPoint_H[1] := 15.0;
    r_Alarm_TripPoint_L[1] := -15.0;
    r_Alarm_TripPoint_LL[1] := -25.0;
    r_Alarm_DeadbandHysteresis[1] := 2.0;
    r_Alarm_DebounceTimeOn[1] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[1] := FALSE;
    r_Alarm_TripPoint_HH[2] := 18.0;
    r_Alarm_TripPoint_H[2] := 10.0;
    r_Alarm_TripPoint_L[2] := -10.0;
    r_Alarm_TripPoint_LL[2] := -18.0;
    r_Alarm_DeadbandHysteresis[2] := 1.5;
    r_Alarm_DebounceTimeOn[2] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[2] := FALSE;
    r_Alarm_TripPoint_HH[3] := 22000.0;
    r_Alarm_TripPoint_H[3] := 20000.0;
    r_Alarm_TripPoint_L[3] := 6000.0;
    r_Alarm_TripPoint_LL[3] := 4000.0;
    r_Alarm_DeadbandHysteresis[3] := 200.0;
    r_Alarm_DebounceTimeOn[3] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[3] := FALSE;
    r_Alarm_TripPoint_HH[4] := 19500.0;
    r_Alarm_TripPoint_H[4] := 17500.0;
    r_Alarm_TripPoint_L[4] := 5500.0;
    r_Alarm_TripPoint_LL[4] := 3800.0;
    r_Alarm_DeadbandHysteresis[4] := 180.0;
    r_Alarm_DebounceTimeOn[4] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[4] := FALSE;
    r_Alarm_TripPoint_HH[5] := 240.0;
    r_Alarm_TripPoint_H[5] := 210.0;
    r_Alarm_TripPoint_L[5] := 85.0;
    r_Alarm_TripPoint_LL[5] := 50.0;
    r_Alarm_DeadbandHysteresis[5] := 5.0;
    r_Alarm_DebounceTimeOn[5] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[5] := FALSE;
    r_Alarm_TripPoint_HH[6] := 220.0;
    r_Alarm_TripPoint_H[6] := 190.0;
    r_Alarm_TripPoint_L[6] := 75.0;
    r_Alarm_TripPoint_LL[6] := 45.0;
    r_Alarm_DeadbandHysteresis[6] := 4.5;
    r_Alarm_DebounceTimeOn[6] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[6] := FALSE;
    r_Alarm_TripPoint_HH[7] := 200.0;
    r_Alarm_TripPoint_H[7] := 175.0;
    r_Alarm_TripPoint_L[7] := 65.0;
    r_Alarm_TripPoint_LL[7] := 35.0;
    r_Alarm_DeadbandHysteresis[7] := 4.0;
    r_Alarm_DebounceTimeOn[7] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[7] := FALSE;
    r_Alarm_TripPoint_HH[8] := 180.0;
    r_Alarm_TripPoint_H[8] := 155.0;
    r_Alarm_TripPoint_L[8] := 55.0;
    r_Alarm_TripPoint_LL[8] := 30.0;
    r_Alarm_DeadbandHysteresis[8] := 3.5;
    r_Alarm_DebounceTimeOn[8] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[8] := FALSE;
    r_Alarm_TripPoint_HH[9] := 28.0;
    r_Alarm_TripPoint_H[9] := 18.0;
    r_Alarm_TripPoint_L[9] := -1.0;
    r_Alarm_TripPoint_LL[9] := -2.0;
    r_Alarm_DeadbandHysteresis[9] := 1.5;
    r_Alarm_DebounceTimeOn[9] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[9] := FALSE;
    r_Alarm_TripPoint_HH[10] := 22.0;
    r_Alarm_TripPoint_H[10] := 14.0;
    r_Alarm_TripPoint_L[10] := -1.0;
    r_Alarm_TripPoint_LL[10] := -2.0;
    r_Alarm_DeadbandHysteresis[10] := 1.2;
    r_Alarm_DebounceTimeOn[10] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[10] := FALSE;
    r_Alarm_TripPoint_HH[11] := 315.0;
    r_Alarm_TripPoint_H[11] := 290.0;
    r_Alarm_TripPoint_L[11] := 180.0;
    r_Alarm_TripPoint_LL[11] := 150.0;
    r_Alarm_DeadbandHysteresis[11] := 5.0;
    r_Alarm_DebounceTimeOn[11] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[11] := FALSE;
    r_Alarm_TripPoint_HH[12] := 14.0;
    r_Alarm_TripPoint_H[12] := 12.0;
    r_Alarm_TripPoint_L[12] := 6.0;
    r_Alarm_TripPoint_LL[12] := 4.0;
    r_Alarm_DeadbandHysteresis[12] := 0.5;
    r_Alarm_DebounceTimeOn[12] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[12] := FALSE;
    r_Alarm_TripPoint_HH[13] := 140.0;
    r_Alarm_TripPoint_H[13] := 115.0;
    r_Alarm_TripPoint_L[13] := 30.0;
    r_Alarm_TripPoint_LL[13] := 15.0;
    r_Alarm_DeadbandHysteresis[13] := 3.0;
    r_Alarm_DebounceTimeOn[13] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[13] := FALSE;
    r_Alarm_TripPoint_HH[14] := 85.0;
    r_Alarm_TripPoint_H[14] := 72.0;
    r_Alarm_TripPoint_L[14] := 25.0;
    r_Alarm_TripPoint_LL[14] := 15.0;
    r_Alarm_DeadbandHysteresis[14] := 2.0;
    r_Alarm_DebounceTimeOn[14] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[14] := FALSE;
    r_Alarm_TripPoint_HH[15] := 125.0;
    r_Alarm_TripPoint_H[15] := 105.0;
    r_Alarm_TripPoint_L[15] := 15.0;
    r_Alarm_TripPoint_LL[15] := 5.0;
    r_Alarm_DeadbandHysteresis[15] := 2.5;
    r_Alarm_DebounceTimeOn[15] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[15] := FALSE;
    r_Alarm_TripPoint_HH[16] := 125.0;
    r_Alarm_TripPoint_H[16] := 105.0;
    r_Alarm_TripPoint_L[16] := 15.0;
    r_Alarm_TripPoint_LL[16] := 5.0;
    r_Alarm_DeadbandHysteresis[16] := 2.5;
    r_Alarm_DebounceTimeOn[16] := 0.050; (* 50 ms debounce delay [s] *)
    b_Alarm_Suppressed[16] := FALSE;

    (* --- ISO 13849-1 Cat 4 Safety Cross-Monitoring Limits --- *)
    r_SafetyMaxDiscrepancyLimit := 0.080;   (* Maximum allowed dual-channel discrepancy 80 ms [s] *)
    b_SafetyEStopLatched := FALSE;
    b_SafetyLightCurtainTripLatched := FALSE;
    b_SafetyInterlockFaultLatched := FALSE;
    b_FastAbortTrigger := FALSE;
    r_FastDumpHoldoffTimer := 0.0;

    (* --- Rolling 50-Coil SPC Buffer Baseline --- *)
    di_SPC_CoilBufferHeadPointer := 1;
    di_SPC_CoilsSampledCount := 0;
    b_SPC_BufferFull := FALSE;
    r_SPC_UpperSpecLimit_USL := 1010.0;     (* Nominal 1000 um +/- 10 um [um] *)
    r_SPC_LowerSpecLimit_LSL := 990.0;
    r_SPC_TargetNominal := 1000.0;
    r_SPC_CoilThicknessBuffer[1] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[2] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[3] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[4] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[5] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[6] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[7] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[8] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[9] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[10] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[11] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[12] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[13] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[14] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[15] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[16] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[17] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[18] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[19] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[20] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[21] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[22] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[23] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[24] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[25] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[26] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[27] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[28] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[29] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[30] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[31] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[32] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[33] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[34] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[35] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[36] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[37] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[38] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[39] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[40] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[41] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[42] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[43] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[44] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[45] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[46] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[47] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[48] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[49] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_CoilThicknessBuffer[50] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)
    r_SPC_SumMean := 50000.0;
    r_SPC_SumMeanSquares := 50000000.0;
    r_SPC_CalculatedMean := 1000.0;
    r_SPC_CalculatedStdDev := 1.25;
    r_SPC_Capability_Cp := 2.67;
    r_SPC_Capability_Cpk := 2.67;

    r_MaxGapSlewRate_um_per_s := 1200.0;    (* 1200 um/s maximum hydraulic servo velocity [um/s] *)
    r_MaxSpeedSlewRate_rpm_per_s := 45.0;   (* 45 rpm/s main drive speed ramp limit [rpm/s] *)
    r_MaxBendingSlewRate_bar_per_s := 150.0; (* 150 bar/s roll bending rate [bar/s] *)
    r_MaxShiftingSlewRate_mm_per_s := 25.0; (* 25 mm/s intermediate roll shift rate [mm/s] *)
    b_SystemInitialized := TRUE;            (* Latch initialization complete [BOOL] *)
END_IF;

(* ============================================================================================== *)
(* PHASE 1: ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL EVALUATION & FAST ABORT INTERLOCK     *)
(* Cross-channel discrepancy detection (<80 ms), EDM feedback validation, and fast hydraulic     *)
(* emergency roll gap opening (<15 ms) for cobble / strip rupture mitigation.                     *)
(* ============================================================================================== *)
(* --- 1.1 Operator Emergency Stop Dual-Channel Cross-Monitoring --- *)
IF (i_bMillEmergencyStopOperator XOR i_bMillEmergencyStopOperator_Ch2) THEN
    r_SafetyDiscrepancyTimer_EStop := r_SafetyDiscrepancyTimer_EStop + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_EStop >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_EStop := 0.0;
END_IF;

IF (NOT i_bMillEmergencyStopOperator) OR (NOT i_bMillEmergencyStopOperator_Ch2) THEN
    b_SafetyEStopLatched := TRUE;
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.2 Entry Perimeter Optical Light Curtain Dual-Channel Cross-Monitoring --- *)
IF (i_bSafetyLightCurtainEntry_Ch1 XOR i_bSafetyLightCurtainEntry_Ch2) THEN
    r_SafetyDiscrepancyTimer_LightCurtainEntry := r_SafetyDiscrepancyTimer_LightCurtainEntry + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_LightCurtainEntry >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_LightCurtainEntry := 0.0;
END_IF;

IF (NOT i_bSafetyLightCurtainEntry_Ch1) OR (NOT i_bSafetyLightCurtainEntry_Ch2) THEN
    b_SafetyLightCurtainTripLatched := TRUE;
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.3 Exit Perimeter Optical Light Curtain Dual-Channel Cross-Monitoring --- *)
IF (i_bSafetyLightCurtainExit_Ch1 XOR i_bSafetyLightCurtainExit_Ch2) THEN
    r_SafetyDiscrepancyTimer_LightCurtainExit := r_SafetyDiscrepancyTimer_LightCurtainExit + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_LightCurtainExit >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_LightCurtainExit := 0.0;
END_IF;

IF (NOT i_bSafetyLightCurtainExit_Ch1) OR (NOT i_bSafetyLightCurtainExit_Ch2) THEN
    b_SafetyLightCurtainTripLatched := TRUE;
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.4 Roll Change Carriage Mechanical Home Lock Dual-Channel Cross-Monitoring --- *)
IF (i_bRollChangeCarriageInSafePos_Ch1 XOR i_bRollChangeCarriageInSafePos_Ch2) THEN
    r_SafetyDiscrepancyTimer_RollCar := r_SafetyDiscrepancyTimer_RollCar + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_RollCar >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
        b_FastAbortTrigger := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_RollCar := 0.0;
END_IF;

(* --- 1.5 Fast Dump Valve External Device Monitoring (EDM) Closed-Loop Check --- *)
IF (i_bFastDumpValveEDM_Feedback_Ch1 XOR i_bFastDumpValveEDM_Feedback_Ch2) THEN
    r_SafetyDiscrepancyTimer_DumpEDM := r_SafetyDiscrepancyTimer_DumpEDM + i_rCycleTimeDelta_Sec;
    IF r_SafetyDiscrepancyTimer_DumpEDM >= r_SafetyMaxDiscrepancyLimit THEN
        b_SafetyInterlockFaultLatched := TRUE;
    END_IF;
ELSE
    r_SafetyDiscrepancyTimer_DumpEDM := 0.0;
END_IF;

(* --- 1.6 Instantaneous Strip Break / Mill Cobble Trip Evaluation --- *)
IF i_bStripBreakFastDetectorTripped THEN
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.7 Hydraulic Pump Auxiliary Permissive Check --- *)
IF NOT i_bHydraulicPumpRunningAuxOK THEN
    b_FastAbortTrigger := TRUE;
END_IF;

(* --- 1.8 Safety Fault Reset Evaluation --- *)
IF i_bCmdReset THEN
    IF i_bMillEmergencyStopOperator AND i_bMillEmergencyStopOperator_Ch2 AND
       i_bSafetyLightCurtainEntry_Ch1 AND i_bSafetyLightCurtainEntry_Ch2 AND
       i_bSafetyLightCurtainExit_Ch1 AND i_bSafetyLightCurtainExit_Ch2 AND
       i_bRollChangeCarriageInSafePos_Ch1 AND i_bRollChangeCarriageInSafePos_Ch2 AND
       i_bHydraulicPumpRunningAuxOK AND (NOT i_bStripBreakFastDetectorTripped) THEN
        b_SafetyEStopLatched := FALSE;
        b_SafetyLightCurtainTripLatched := FALSE;
        b_SafetyInterlockFaultLatched := FALSE;
        b_FastAbortTrigger := FALSE;
    END_IF;
END_IF;

(* --- 1.9 Safety System Master Outputs & Safe Torque Off (STO) Activation --- *)
o_bSafetySystemHealthy := (NOT b_SafetyEStopLatched) AND
                          (NOT b_SafetyLightCurtainTripLatched) AND
                          (NOT b_SafetyInterlockFaultLatched) AND
                          (NOT b_FastAbortTrigger);

IF b_FastAbortTrigger OR (NOT o_bSafetySystemHealthy) THEN
    o_bFastEmergencyGapDumpActive := TRUE;
    o_bSafeTorqueOff_Stand1to5_Active := TRUE;
    r_FastDumpHoldoffTimer := r_FastDumpHoldoffTimer + i_rCycleTimeDelta_Sec;
ELSE
    o_bFastEmergencyGapDumpActive := FALSE;
    o_bSafeTorqueOff_Stand1to5_Active := FALSE;
    r_FastDumpHoldoffTimer := 0.0;
END_IF;

