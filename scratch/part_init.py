# scratch/part_init.py

def get_init():
    return """(* === FIRST-SCAN CYBER-PHYSICAL SYSTEM MATRIX & BASIS TABLE INITIALIZATION === *)
IF NOT bInitialized THEN
    (* 4x4 Discrete State-Space System Matrix A (Sampling Time Ts = 0.001 s) *)
    A_Matrix[0, 0] := 0.98500;  A_Matrix[0, 1] := 0.00820;  A_Matrix[0, 2] := -0.00120; A_Matrix[0, 3] := -0.04500;
    A_Matrix[1, 0] := 0.00000;  A_Matrix[1, 1] := 0.81873;  A_Matrix[1, 2] := 0.00000;  A_Matrix[1, 3] := 0.00000;
    A_Matrix[2, 0] := 0.00000;  A_Matrix[2, 1] := 0.00000;  A_Matrix[2, 2] := 0.94176;  A_Matrix[2, 3] := 0.00000;
    A_Matrix[3, 0] := -0.00150; A_Matrix[3, 1] := 0.00120;  A_Matrix[3, 2] := 0.00000;  A_Matrix[3, 3] := 0.95200;

    (* 4x2 Discrete Input Coupling Matrix B *)
    B_Matrix[0, 0] := 0.00150;  B_Matrix[0, 1] := 0.00000;
    B_Matrix[1, 0] := 0.18127;  B_Matrix[1, 1] := 0.00000;
    B_Matrix[2, 0] := 0.00000;  B_Matrix[2, 1] := 0.05824;
    B_Matrix[3, 0] := 0.00080;  B_Matrix[3, 1] := 0.00000;

    (* 4x4 Discrete Output Matrix C *)
    C_Matrix[0, 0] := 1.00000;  C_Matrix[0, 1] := 0.00000;  C_Matrix[0, 2] := 0.00000;  C_Matrix[0, 3] := 0.00000;
    C_Matrix[1, 0] := 0.00000;  C_Matrix[1, 1] := 1.00000;  C_Matrix[1, 2] := 0.00000;  C_Matrix[1, 3] := 0.00000;
    C_Matrix[2, 0] := 0.00000;  C_Matrix[2, 1] := 0.00000;  C_Matrix[2, 2] := 1.00000;  C_Matrix[2, 3] := 0.00000;
    C_Matrix[3, 0] := 0.00000;  C_Matrix[3, 1] := 0.00000;  C_Matrix[3, 2] := 0.00000;  C_Matrix[3, 3] := 1.00000;

    (* 4x2 Discrete Direct Transmission Matrix D *)
    D_Matrix[0, 0] := 0.00000;  D_Matrix[0, 1] := 0.00000;
    D_Matrix[1, 0] := 0.00000;  D_Matrix[1, 1] := 0.00000;
    D_Matrix[2, 0] := 0.00000;  D_Matrix[2, 1] := 0.00000;
    D_Matrix[3, 0] := 0.00000;  D_Matrix[3, 1] := 0.00000;

    (* 4x4 Steady-State Kalman Filter Observer Innovation Gain Matrix L *)
    Kalman_L[0, 0] := 0.12500;  Kalman_L[0, 1] := 0.00420;  Kalman_L[0, 2] := 0.00000;  Kalman_L[0, 3] := -0.00150;
    Kalman_L[1, 0] := 0.00850;  Kalman_L[1, 1] := 0.21500;  Kalman_L[1, 2] := 0.00000;  Kalman_L[1, 3] := 0.00280;
    Kalman_L[2, 0] := 0.00000;  Kalman_L[2, 1] := 0.00000;  Kalman_L[2, 2] := 0.18500;  Kalman_L[2, 3] := 0.00000;
    Kalman_L[3, 0] := -0.00220; Kalman_L[3, 1] := 0.00350;  Kalman_L[3, 2] := 0.00000;  Kalman_L[3, 3] := 0.14500;

    (* 4x4 MPC State Tracking Penalty Quadratic Weight Matrix Q *)
    Q_Matrix[0, 0] := 2.50000;  Q_Matrix[0, 1] := 0.00000;  Q_Matrix[0, 2] := 0.00000;  Q_Matrix[0, 3] := 0.00000;
    Q_Matrix[1, 0] := 0.00000;  Q_Matrix[1, 1] := 0.80000;  Q_Matrix[1, 2] := 0.00000;  Q_Matrix[1, 3] := 0.00000;
    Q_Matrix[2, 0] := 0.00000;  Q_Matrix[2, 1] := 0.00000;  Q_Matrix[2, 2] := 5.00000;  Q_Matrix[2, 3] := 0.00000;
    Q_Matrix[3, 0] := 0.00000;  Q_Matrix[3, 1] := 0.00000;  Q_Matrix[3, 2] := 0.00000;  Q_Matrix[3, 3] := 15.00000;

    (* 2x2 MPC Control Energy and Slew Penalty Matrix R *)
    R_Matrix[0, 0] := 0.05000;  R_Matrix[0, 1] := 0.00000;
    R_Matrix[1, 0] := 0.00000;  R_Matrix[1, 1] := 0.10000;

    (* 4x4 MPC Terminal State Penalty Matrix P *)
    P_Matrix[0, 0] := 5.00000;  P_Matrix[0, 1] := 0.00000;  P_Matrix[0, 2] := 0.00000;  P_Matrix[0, 3] := 0.00000;
    P_Matrix[1, 0] := 0.00000;  P_Matrix[1, 1] := 1.50000;  P_Matrix[1, 2] := 0.00000;  P_Matrix[1, 3] := 0.00000;
    P_Matrix[2, 0] := 0.00000;  P_Matrix[2, 1] := 0.00000;  P_Matrix[2, 2] := 10.00000; P_Matrix[2, 3] := 0.00000;
    P_Matrix[3, 0] := 0.00000;  P_Matrix[3, 1] := 0.00000;  P_Matrix[3, 2] := 0.00000;  P_Matrix[3, 3] := 30.00000;

    (* Harmonic Order Spectral Basis Tables (8 Engine Orders across 64 Crank Angle Bins) *)
    FOR kIter := 0 TO 7 DO
        FOR jIter := 0 TO 63 DO
            Fourier_Cos[kIter, jIter] := COS((INT_TO_LREAL(kIter + 1) * 0.5) * (4.0 * rPI_Const * INT_TO_LREAL(jIter) / 64.0));
            Fourier_Sin[kIter, jIter] := SIN((INT_TO_LREAL(kIter + 1) * 0.5) * (4.0 * rPI_Const * INT_TO_LREAL(jIter) / 64.0));
        END_FOR;
    END_FOR;

    (* Engine Order Diagnostic Defect Thresholds [g] *)
    Order_Thresholds[0] := 0.85; (* Order 0.5x: Camshaft Valve Train / HLA Collapse Defect Limit [g] *)
    Order_Thresholds[1] := 1.60; (* Order 1.0x: Crankshaft Unbalance / Flywheel Runout Limit [g] *)
    Order_Thresholds[2] := 0.75; (* Order 1.5x: Connecting Rod Journal Clearance Limit [g] *)
    Order_Thresholds[3] := 2.20; (* Order 2.0x: Piston Slap / 4-Cylinder Firing Pulse Imbalance Limit [g] *)
    Order_Thresholds[4] := 0.65; (* Order 2.5x: Crankshaft Torsional Secondary Resonance Limit [g] *)
    Order_Thresholds[5] := 0.90; (* Order 3.0x: Timing Drive Sprocket / Chain Meshing Defect Limit [g] *)
    Order_Thresholds[6] := 0.55; (* Order 3.5x: Balance Shaft Gear Backlash Defect Limit [g] *)
    Order_Thresholds[7] := 1.80; (* Order 4.0x: Main Bearing Cap Chatter & Secondary Inertia Limit [g] *)

    (* Initialize State Vectors and Buffers *)
    FOR iIter := 0 TO 3 DO
        State_x[iIter] := 0.0;
        State_x_Next[iIter] := 0.0;
        State_x_Hat[iIter] := 0.0;
        Output_y[iIter] := 0.0;
        Observer_Error[iIter] := 0.0;
    END_FOR;

    Input_u[0] := 0.0;
    Input_u[1] := 0.0;

    FOR jIter := 0 TO 63 DO
        SampleBuffer_Vib[jIter] := 0.0;
    END_FOR;

    FOR jIter := 0 TO 29 DO
        Leak_PressBuffer[jIter] := 0.0;
        Leak_TimeBuffer[jIter] := 0.0;
    END_FOR;

    bInitialized := TRUE;
END_IF;
"""
