(* =================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME PGD                      *)
(*          QUADRATIC COST MINIMIZATION OVER ROTATIONAL SPEED, FLUID DELIVERY, SHAPING AIR & HV      *)
(* =================================================================================================== *)

IF bAutonomousMpcPermissive AND bAutoModePermissive AND (ePackMLCurrentState = 4) THEN
    (* 1. Setpoint Trajectory Construction from Recipe Parameters *)
    mpc_StateSetpoint[1] := rSet_TargetTurbineSpeed_rpm;   (* State 1: Spindle Speed Target [rpm] *)
    mpc_StateSetpoint[2] := 24.5;                          (* State 2: Bell Cup Ideal Film Thickness [um] *)
    mpc_StateSetpoint[3] := 22.0;                          (* State 3: Target Droplet Sauter Mean Diameter D32 [um] *)
    mpc_StateSetpoint[4] := rSet_TargetPaintFlow_cc_min;   (* State 4: Coriolis Paint Mass Flow Target [cc/min] *)
    mpc_StateSetpoint[5] := 4.2;                           (* State 5: Optimum Fluid Delivery Pressure [bar] *)
    mpc_StateSetpoint[6] := 18.5;                          (* State 6: Eco-Shaping Air Vortex Velocity [m/s] *)
    mpc_StateSetpoint[7] := 4.8;                           (* State 7: Space Electrostatic Potential Gradient [kV/cm] *)
    mpc_StateSetpoint[8] := rTargetWetFilmThickness_um;    (* State 8: Target Uniform Wet Film Thickness [um] *)

    mpc_InputSetpoint[1] := 4.2;                           (* Input 1: Nominal Drive Air Valve [bar] *)
    mpc_InputSetpoint[2] := rSet_TargetPaintFlow_cc_min / 3.15; (* Input 2: Nominal Servo Gear Pump Speed [rpm] *)
    mpc_InputSetpoint[3] := 1.45;                          (* Input 3: Nominal Shaping Air Ratio [bar] *)
    mpc_InputSetpoint[4] := rSet_TargetHighVoltage_kV;     (* Input 4: Nominal Cascade Negative Potential [-kV] *)

    (* 2. Receding Horizon Shift: Warm-Start Trajectory with Predecessor Horizon (k -> k-1) *)
    mpc_U_Trajectory[1,1] := mpc_U_Trajectory[2,1];
    mpc_U_Trajectory[1,2] := mpc_U_Trajectory[2,2];
    mpc_U_Trajectory[1,3] := mpc_U_Trajectory[2,3];
    mpc_U_Trajectory[1,4] := mpc_U_Trajectory[2,4];
    mpc_U_Trajectory[2,1] := mpc_U_Trajectory[3,1];
    mpc_U_Trajectory[2,2] := mpc_U_Trajectory[3,2];
    mpc_U_Trajectory[2,3] := mpc_U_Trajectory[3,3];
    mpc_U_Trajectory[2,4] := mpc_U_Trajectory[3,4];
    mpc_U_Trajectory[3,1] := mpc_U_Trajectory[4,1];
    mpc_U_Trajectory[3,2] := mpc_U_Trajectory[4,2];
    mpc_U_Trajectory[3,3] := mpc_U_Trajectory[4,3];
    mpc_U_Trajectory[3,4] := mpc_U_Trajectory[4,4];
    mpc_U_Trajectory[4,1] := mpc_U_Trajectory[5,1];
    mpc_U_Trajectory[4,2] := mpc_U_Trajectory[5,2];
    mpc_U_Trajectory[4,3] := mpc_U_Trajectory[5,3];
    mpc_U_Trajectory[4,4] := mpc_U_Trajectory[5,4];
    mpc_U_Trajectory[5,1] := mpc_U_Trajectory[6,1];
    mpc_U_Trajectory[5,2] := mpc_U_Trajectory[6,2];
    mpc_U_Trajectory[5,3] := mpc_U_Trajectory[6,3];
    mpc_U_Trajectory[5,4] := mpc_U_Trajectory[6,4];
    mpc_U_Trajectory[6,1] := mpc_U_Trajectory[7,1];
    mpc_U_Trajectory[6,2] := mpc_U_Trajectory[7,2];
    mpc_U_Trajectory[6,3] := mpc_U_Trajectory[7,3];
    mpc_U_Trajectory[6,4] := mpc_U_Trajectory[7,4];
    mpc_U_Trajectory[7,1] := mpc_U_Trajectory[8,1];
    mpc_U_Trajectory[7,2] := mpc_U_Trajectory[8,2];
    mpc_U_Trajectory[7,3] := mpc_U_Trajectory[8,3];
    mpc_U_Trajectory[7,4] := mpc_U_Trajectory[8,4];
    mpc_U_Trajectory[8,1] := mpc_InputSetpoint[1]; (* Terminal Stage Input Default *)
    mpc_U_Trajectory[8,2] := mpc_InputSetpoint[2]; (* Terminal Stage Input Default *)
    mpc_U_Trajectory[8,3] := mpc_InputSetpoint[3]; (* Terminal Stage Input Default *)
    mpc_U_Trajectory[8,4] := mpc_InputSetpoint[4]; (* Terminal Stage Input Default *)

    (* 3. Real-Time Iterative Projected Gradient Descent (PGD) Optimizations (1 Iteration) *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 1 OF 1: FORWARD TRAJECTORY PREDICTION (k=1 TO 8)                                *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Stage k=1: State Prediction from Current Observed State x_hat *)
    mpc_X_Trajectory[1,1] := (aMat_A[1,1] * x_hat[1] + aMat_A[1,2] * x_hat[2] + aMat_A[1,3] * x_hat[3] + aMat_A[1,4] * x_hat[4] + aMat_A[1,5] * x_hat[5] + aMat_A[1,6] * x_hat[6] + aMat_A[1,7] * x_hat[7] + aMat_A[1,8] * x_hat[8]) + (bMat_B[1,1] * mpc_U_Trajectory[1,1] + bMat_B[1,2] * mpc_U_Trajectory[1,2] + bMat_B[1,3] * mpc_U_Trajectory[1,3] + bMat_B[1,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,2] := (aMat_A[2,1] * x_hat[1] + aMat_A[2,2] * x_hat[2] + aMat_A[2,3] * x_hat[3] + aMat_A[2,4] * x_hat[4] + aMat_A[2,5] * x_hat[5] + aMat_A[2,6] * x_hat[6] + aMat_A[2,7] * x_hat[7] + aMat_A[2,8] * x_hat[8]) + (bMat_B[2,1] * mpc_U_Trajectory[1,1] + bMat_B[2,2] * mpc_U_Trajectory[1,2] + bMat_B[2,3] * mpc_U_Trajectory[1,3] + bMat_B[2,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,3] := (aMat_A[3,1] * x_hat[1] + aMat_A[3,2] * x_hat[2] + aMat_A[3,3] * x_hat[3] + aMat_A[3,4] * x_hat[4] + aMat_A[3,5] * x_hat[5] + aMat_A[3,6] * x_hat[6] + aMat_A[3,7] * x_hat[7] + aMat_A[3,8] * x_hat[8]) + (bMat_B[3,1] * mpc_U_Trajectory[1,1] + bMat_B[3,2] * mpc_U_Trajectory[1,2] + bMat_B[3,3] * mpc_U_Trajectory[1,3] + bMat_B[3,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,4] := (aMat_A[4,1] * x_hat[1] + aMat_A[4,2] * x_hat[2] + aMat_A[4,3] * x_hat[3] + aMat_A[4,4] * x_hat[4] + aMat_A[4,5] * x_hat[5] + aMat_A[4,6] * x_hat[6] + aMat_A[4,7] * x_hat[7] + aMat_A[4,8] * x_hat[8]) + (bMat_B[4,1] * mpc_U_Trajectory[1,1] + bMat_B[4,2] * mpc_U_Trajectory[1,2] + bMat_B[4,3] * mpc_U_Trajectory[1,3] + bMat_B[4,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,5] := (aMat_A[5,1] * x_hat[1] + aMat_A[5,2] * x_hat[2] + aMat_A[5,3] * x_hat[3] + aMat_A[5,4] * x_hat[4] + aMat_A[5,5] * x_hat[5] + aMat_A[5,6] * x_hat[6] + aMat_A[5,7] * x_hat[7] + aMat_A[5,8] * x_hat[8]) + (bMat_B[5,1] * mpc_U_Trajectory[1,1] + bMat_B[5,2] * mpc_U_Trajectory[1,2] + bMat_B[5,3] * mpc_U_Trajectory[1,3] + bMat_B[5,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,6] := (aMat_A[6,1] * x_hat[1] + aMat_A[6,2] * x_hat[2] + aMat_A[6,3] * x_hat[3] + aMat_A[6,4] * x_hat[4] + aMat_A[6,5] * x_hat[5] + aMat_A[6,6] * x_hat[6] + aMat_A[6,7] * x_hat[7] + aMat_A[6,8] * x_hat[8]) + (bMat_B[6,1] * mpc_U_Trajectory[1,1] + bMat_B[6,2] * mpc_U_Trajectory[1,2] + bMat_B[6,3] * mpc_U_Trajectory[1,3] + bMat_B[6,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,7] := (aMat_A[7,1] * x_hat[1] + aMat_A[7,2] * x_hat[2] + aMat_A[7,3] * x_hat[3] + aMat_A[7,4] * x_hat[4] + aMat_A[7,5] * x_hat[5] + aMat_A[7,6] * x_hat[6] + aMat_A[7,7] * x_hat[7] + aMat_A[7,8] * x_hat[8]) + (bMat_B[7,1] * mpc_U_Trajectory[1,1] + bMat_B[7,2] * mpc_U_Trajectory[1,2] + bMat_B[7,3] * mpc_U_Trajectory[1,3] + bMat_B[7,4] * mpc_U_Trajectory[1,4]);
    mpc_X_Trajectory[1,8] := (aMat_A[8,1] * x_hat[1] + aMat_A[8,2] * x_hat[2] + aMat_A[8,3] * x_hat[3] + aMat_A[8,4] * x_hat[4] + aMat_A[8,5] * x_hat[5] + aMat_A[8,6] * x_hat[6] + aMat_A[8,7] * x_hat[7] + aMat_A[8,8] * x_hat[8]) + (bMat_B[8,1] * mpc_U_Trajectory[1,1] + bMat_B[8,2] * mpc_U_Trajectory[1,2] + bMat_B[8,3] * mpc_U_Trajectory[1,3] + bMat_B[8,4] * mpc_U_Trajectory[1,4]);

    (* Stage k=2: State Prediction from Predecessor Stage k=1 *)
    mpc_X_Trajectory[2,1] := (aMat_A[1,1] * mpc_X_Trajectory[1,1] + aMat_A[1,2] * mpc_X_Trajectory[1,2] + aMat_A[1,3] * mpc_X_Trajectory[1,3] + aMat_A[1,4] * mpc_X_Trajectory[1,4] + aMat_A[1,5] * mpc_X_Trajectory[1,5] + aMat_A[1,6] * mpc_X_Trajectory[1,6] + aMat_A[1,7] * mpc_X_Trajectory[1,7] + aMat_A[1,8] * mpc_X_Trajectory[1,8]) + (bMat_B[1,1] * mpc_U_Trajectory[2,1] + bMat_B[1,2] * mpc_U_Trajectory[2,2] + bMat_B[1,3] * mpc_U_Trajectory[2,3] + bMat_B[1,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,2] := (aMat_A[2,1] * mpc_X_Trajectory[1,1] + aMat_A[2,2] * mpc_X_Trajectory[1,2] + aMat_A[2,3] * mpc_X_Trajectory[1,3] + aMat_A[2,4] * mpc_X_Trajectory[1,4] + aMat_A[2,5] * mpc_X_Trajectory[1,5] + aMat_A[2,6] * mpc_X_Trajectory[1,6] + aMat_A[2,7] * mpc_X_Trajectory[1,7] + aMat_A[2,8] * mpc_X_Trajectory[1,8]) + (bMat_B[2,1] * mpc_U_Trajectory[2,1] + bMat_B[2,2] * mpc_U_Trajectory[2,2] + bMat_B[2,3] * mpc_U_Trajectory[2,3] + bMat_B[2,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,3] := (aMat_A[3,1] * mpc_X_Trajectory[1,1] + aMat_A[3,2] * mpc_X_Trajectory[1,2] + aMat_A[3,3] * mpc_X_Trajectory[1,3] + aMat_A[3,4] * mpc_X_Trajectory[1,4] + aMat_A[3,5] * mpc_X_Trajectory[1,5] + aMat_A[3,6] * mpc_X_Trajectory[1,6] + aMat_A[3,7] * mpc_X_Trajectory[1,7] + aMat_A[3,8] * mpc_X_Trajectory[1,8]) + (bMat_B[3,1] * mpc_U_Trajectory[2,1] + bMat_B[3,2] * mpc_U_Trajectory[2,2] + bMat_B[3,3] * mpc_U_Trajectory[2,3] + bMat_B[3,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,4] := (aMat_A[4,1] * mpc_X_Trajectory[1,1] + aMat_A[4,2] * mpc_X_Trajectory[1,2] + aMat_A[4,3] * mpc_X_Trajectory[1,3] + aMat_A[4,4] * mpc_X_Trajectory[1,4] + aMat_A[4,5] * mpc_X_Trajectory[1,5] + aMat_A[4,6] * mpc_X_Trajectory[1,6] + aMat_A[4,7] * mpc_X_Trajectory[1,7] + aMat_A[4,8] * mpc_X_Trajectory[1,8]) + (bMat_B[4,1] * mpc_U_Trajectory[2,1] + bMat_B[4,2] * mpc_U_Trajectory[2,2] + bMat_B[4,3] * mpc_U_Trajectory[2,3] + bMat_B[4,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,5] := (aMat_A[5,1] * mpc_X_Trajectory[1,1] + aMat_A[5,2] * mpc_X_Trajectory[1,2] + aMat_A[5,3] * mpc_X_Trajectory[1,3] + aMat_A[5,4] * mpc_X_Trajectory[1,4] + aMat_A[5,5] * mpc_X_Trajectory[1,5] + aMat_A[5,6] * mpc_X_Trajectory[1,6] + aMat_A[5,7] * mpc_X_Trajectory[1,7] + aMat_A[5,8] * mpc_X_Trajectory[1,8]) + (bMat_B[5,1] * mpc_U_Trajectory[2,1] + bMat_B[5,2] * mpc_U_Trajectory[2,2] + bMat_B[5,3] * mpc_U_Trajectory[2,3] + bMat_B[5,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,6] := (aMat_A[6,1] * mpc_X_Trajectory[1,1] + aMat_A[6,2] * mpc_X_Trajectory[1,2] + aMat_A[6,3] * mpc_X_Trajectory[1,3] + aMat_A[6,4] * mpc_X_Trajectory[1,4] + aMat_A[6,5] * mpc_X_Trajectory[1,5] + aMat_A[6,6] * mpc_X_Trajectory[1,6] + aMat_A[6,7] * mpc_X_Trajectory[1,7] + aMat_A[6,8] * mpc_X_Trajectory[1,8]) + (bMat_B[6,1] * mpc_U_Trajectory[2,1] + bMat_B[6,2] * mpc_U_Trajectory[2,2] + bMat_B[6,3] * mpc_U_Trajectory[2,3] + bMat_B[6,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,7] := (aMat_A[7,1] * mpc_X_Trajectory[1,1] + aMat_A[7,2] * mpc_X_Trajectory[1,2] + aMat_A[7,3] * mpc_X_Trajectory[1,3] + aMat_A[7,4] * mpc_X_Trajectory[1,4] + aMat_A[7,5] * mpc_X_Trajectory[1,5] + aMat_A[7,6] * mpc_X_Trajectory[1,6] + aMat_A[7,7] * mpc_X_Trajectory[1,7] + aMat_A[7,8] * mpc_X_Trajectory[1,8]) + (bMat_B[7,1] * mpc_U_Trajectory[2,1] + bMat_B[7,2] * mpc_U_Trajectory[2,2] + bMat_B[7,3] * mpc_U_Trajectory[2,3] + bMat_B[7,4] * mpc_U_Trajectory[2,4]);
    mpc_X_Trajectory[2,8] := (aMat_A[8,1] * mpc_X_Trajectory[1,1] + aMat_A[8,2] * mpc_X_Trajectory[1,2] + aMat_A[8,3] * mpc_X_Trajectory[1,3] + aMat_A[8,4] * mpc_X_Trajectory[1,4] + aMat_A[8,5] * mpc_X_Trajectory[1,5] + aMat_A[8,6] * mpc_X_Trajectory[1,6] + aMat_A[8,7] * mpc_X_Trajectory[1,7] + aMat_A[8,8] * mpc_X_Trajectory[1,8]) + (bMat_B[8,1] * mpc_U_Trajectory[2,1] + bMat_B[8,2] * mpc_U_Trajectory[2,2] + bMat_B[8,3] * mpc_U_Trajectory[2,3] + bMat_B[8,4] * mpc_U_Trajectory[2,4]);

    (* Stage k=3: State Prediction from Predecessor Stage k=2 *)
    mpc_X_Trajectory[3,1] := (aMat_A[1,1] * mpc_X_Trajectory[2,1] + aMat_A[1,2] * mpc_X_Trajectory[2,2] + aMat_A[1,3] * mpc_X_Trajectory[2,3] + aMat_A[1,4] * mpc_X_Trajectory[2,4] + aMat_A[1,5] * mpc_X_Trajectory[2,5] + aMat_A[1,6] * mpc_X_Trajectory[2,6] + aMat_A[1,7] * mpc_X_Trajectory[2,7] + aMat_A[1,8] * mpc_X_Trajectory[2,8]) + (bMat_B[1,1] * mpc_U_Trajectory[3,1] + bMat_B[1,2] * mpc_U_Trajectory[3,2] + bMat_B[1,3] * mpc_U_Trajectory[3,3] + bMat_B[1,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,2] := (aMat_A[2,1] * mpc_X_Trajectory[2,1] + aMat_A[2,2] * mpc_X_Trajectory[2,2] + aMat_A[2,3] * mpc_X_Trajectory[2,3] + aMat_A[2,4] * mpc_X_Trajectory[2,4] + aMat_A[2,5] * mpc_X_Trajectory[2,5] + aMat_A[2,6] * mpc_X_Trajectory[2,6] + aMat_A[2,7] * mpc_X_Trajectory[2,7] + aMat_A[2,8] * mpc_X_Trajectory[2,8]) + (bMat_B[2,1] * mpc_U_Trajectory[3,1] + bMat_B[2,2] * mpc_U_Trajectory[3,2] + bMat_B[2,3] * mpc_U_Trajectory[3,3] + bMat_B[2,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,3] := (aMat_A[3,1] * mpc_X_Trajectory[2,1] + aMat_A[3,2] * mpc_X_Trajectory[2,2] + aMat_A[3,3] * mpc_X_Trajectory[2,3] + aMat_A[3,4] * mpc_X_Trajectory[2,4] + aMat_A[3,5] * mpc_X_Trajectory[2,5] + aMat_A[3,6] * mpc_X_Trajectory[2,6] + aMat_A[3,7] * mpc_X_Trajectory[2,7] + aMat_A[3,8] * mpc_X_Trajectory[2,8]) + (bMat_B[3,1] * mpc_U_Trajectory[3,1] + bMat_B[3,2] * mpc_U_Trajectory[3,2] + bMat_B[3,3] * mpc_U_Trajectory[3,3] + bMat_B[3,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,4] := (aMat_A[4,1] * mpc_X_Trajectory[2,1] + aMat_A[4,2] * mpc_X_Trajectory[2,2] + aMat_A[4,3] * mpc_X_Trajectory[2,3] + aMat_A[4,4] * mpc_X_Trajectory[2,4] + aMat_A[4,5] * mpc_X_Trajectory[2,5] + aMat_A[4,6] * mpc_X_Trajectory[2,6] + aMat_A[4,7] * mpc_X_Trajectory[2,7] + aMat_A[4,8] * mpc_X_Trajectory[2,8]) + (bMat_B[4,1] * mpc_U_Trajectory[3,1] + bMat_B[4,2] * mpc_U_Trajectory[3,2] + bMat_B[4,3] * mpc_U_Trajectory[3,3] + bMat_B[4,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,5] := (aMat_A[5,1] * mpc_X_Trajectory[2,1] + aMat_A[5,2] * mpc_X_Trajectory[2,2] + aMat_A[5,3] * mpc_X_Trajectory[2,3] + aMat_A[5,4] * mpc_X_Trajectory[2,4] + aMat_A[5,5] * mpc_X_Trajectory[2,5] + aMat_A[5,6] * mpc_X_Trajectory[2,6] + aMat_A[5,7] * mpc_X_Trajectory[2,7] + aMat_A[5,8] * mpc_X_Trajectory[2,8]) + (bMat_B[5,1] * mpc_U_Trajectory[3,1] + bMat_B[5,2] * mpc_U_Trajectory[3,2] + bMat_B[5,3] * mpc_U_Trajectory[3,3] + bMat_B[5,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,6] := (aMat_A[6,1] * mpc_X_Trajectory[2,1] + aMat_A[6,2] * mpc_X_Trajectory[2,2] + aMat_A[6,3] * mpc_X_Trajectory[2,3] + aMat_A[6,4] * mpc_X_Trajectory[2,4] + aMat_A[6,5] * mpc_X_Trajectory[2,5] + aMat_A[6,6] * mpc_X_Trajectory[2,6] + aMat_A[6,7] * mpc_X_Trajectory[2,7] + aMat_A[6,8] * mpc_X_Trajectory[2,8]) + (bMat_B[6,1] * mpc_U_Trajectory[3,1] + bMat_B[6,2] * mpc_U_Trajectory[3,2] + bMat_B[6,3] * mpc_U_Trajectory[3,3] + bMat_B[6,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,7] := (aMat_A[7,1] * mpc_X_Trajectory[2,1] + aMat_A[7,2] * mpc_X_Trajectory[2,2] + aMat_A[7,3] * mpc_X_Trajectory[2,3] + aMat_A[7,4] * mpc_X_Trajectory[2,4] + aMat_A[7,5] * mpc_X_Trajectory[2,5] + aMat_A[7,6] * mpc_X_Trajectory[2,6] + aMat_A[7,7] * mpc_X_Trajectory[2,7] + aMat_A[7,8] * mpc_X_Trajectory[2,8]) + (bMat_B[7,1] * mpc_U_Trajectory[3,1] + bMat_B[7,2] * mpc_U_Trajectory[3,2] + bMat_B[7,3] * mpc_U_Trajectory[3,3] + bMat_B[7,4] * mpc_U_Trajectory[3,4]);
    mpc_X_Trajectory[3,8] := (aMat_A[8,1] * mpc_X_Trajectory[2,1] + aMat_A[8,2] * mpc_X_Trajectory[2,2] + aMat_A[8,3] * mpc_X_Trajectory[2,3] + aMat_A[8,4] * mpc_X_Trajectory[2,4] + aMat_A[8,5] * mpc_X_Trajectory[2,5] + aMat_A[8,6] * mpc_X_Trajectory[2,6] + aMat_A[8,7] * mpc_X_Trajectory[2,7] + aMat_A[8,8] * mpc_X_Trajectory[2,8]) + (bMat_B[8,1] * mpc_U_Trajectory[3,1] + bMat_B[8,2] * mpc_U_Trajectory[3,2] + bMat_B[8,3] * mpc_U_Trajectory[3,3] + bMat_B[8,4] * mpc_U_Trajectory[3,4]);

    (* Stage k=4: State Prediction from Predecessor Stage k=3 *)
    mpc_X_Trajectory[4,1] := (aMat_A[1,1] * mpc_X_Trajectory[3,1] + aMat_A[1,2] * mpc_X_Trajectory[3,2] + aMat_A[1,3] * mpc_X_Trajectory[3,3] + aMat_A[1,4] * mpc_X_Trajectory[3,4] + aMat_A[1,5] * mpc_X_Trajectory[3,5] + aMat_A[1,6] * mpc_X_Trajectory[3,6] + aMat_A[1,7] * mpc_X_Trajectory[3,7] + aMat_A[1,8] * mpc_X_Trajectory[3,8]) + (bMat_B[1,1] * mpc_U_Trajectory[4,1] + bMat_B[1,2] * mpc_U_Trajectory[4,2] + bMat_B[1,3] * mpc_U_Trajectory[4,3] + bMat_B[1,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,2] := (aMat_A[2,1] * mpc_X_Trajectory[3,1] + aMat_A[2,2] * mpc_X_Trajectory[3,2] + aMat_A[2,3] * mpc_X_Trajectory[3,3] + aMat_A[2,4] * mpc_X_Trajectory[3,4] + aMat_A[2,5] * mpc_X_Trajectory[3,5] + aMat_A[2,6] * mpc_X_Trajectory[3,6] + aMat_A[2,7] * mpc_X_Trajectory[3,7] + aMat_A[2,8] * mpc_X_Trajectory[3,8]) + (bMat_B[2,1] * mpc_U_Trajectory[4,1] + bMat_B[2,2] * mpc_U_Trajectory[4,2] + bMat_B[2,3] * mpc_U_Trajectory[4,3] + bMat_B[2,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,3] := (aMat_A[3,1] * mpc_X_Trajectory[3,1] + aMat_A[3,2] * mpc_X_Trajectory[3,2] + aMat_A[3,3] * mpc_X_Trajectory[3,3] + aMat_A[3,4] * mpc_X_Trajectory[3,4] + aMat_A[3,5] * mpc_X_Trajectory[3,5] + aMat_A[3,6] * mpc_X_Trajectory[3,6] + aMat_A[3,7] * mpc_X_Trajectory[3,7] + aMat_A[3,8] * mpc_X_Trajectory[3,8]) + (bMat_B[3,1] * mpc_U_Trajectory[4,1] + bMat_B[3,2] * mpc_U_Trajectory[4,2] + bMat_B[3,3] * mpc_U_Trajectory[4,3] + bMat_B[3,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,4] := (aMat_A[4,1] * mpc_X_Trajectory[3,1] + aMat_A[4,2] * mpc_X_Trajectory[3,2] + aMat_A[4,3] * mpc_X_Trajectory[3,3] + aMat_A[4,4] * mpc_X_Trajectory[3,4] + aMat_A[4,5] * mpc_X_Trajectory[3,5] + aMat_A[4,6] * mpc_X_Trajectory[3,6] + aMat_A[4,7] * mpc_X_Trajectory[3,7] + aMat_A[4,8] * mpc_X_Trajectory[3,8]) + (bMat_B[4,1] * mpc_U_Trajectory[4,1] + bMat_B[4,2] * mpc_U_Trajectory[4,2] + bMat_B[4,3] * mpc_U_Trajectory[4,3] + bMat_B[4,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,5] := (aMat_A[5,1] * mpc_X_Trajectory[3,1] + aMat_A[5,2] * mpc_X_Trajectory[3,2] + aMat_A[5,3] * mpc_X_Trajectory[3,3] + aMat_A[5,4] * mpc_X_Trajectory[3,4] + aMat_A[5,5] * mpc_X_Trajectory[3,5] + aMat_A[5,6] * mpc_X_Trajectory[3,6] + aMat_A[5,7] * mpc_X_Trajectory[3,7] + aMat_A[5,8] * mpc_X_Trajectory[3,8]) + (bMat_B[5,1] * mpc_U_Trajectory[4,1] + bMat_B[5,2] * mpc_U_Trajectory[4,2] + bMat_B[5,3] * mpc_U_Trajectory[4,3] + bMat_B[5,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,6] := (aMat_A[6,1] * mpc_X_Trajectory[3,1] + aMat_A[6,2] * mpc_X_Trajectory[3,2] + aMat_A[6,3] * mpc_X_Trajectory[3,3] + aMat_A[6,4] * mpc_X_Trajectory[3,4] + aMat_A[6,5] * mpc_X_Trajectory[3,5] + aMat_A[6,6] * mpc_X_Trajectory[3,6] + aMat_A[6,7] * mpc_X_Trajectory[3,7] + aMat_A[6,8] * mpc_X_Trajectory[3,8]) + (bMat_B[6,1] * mpc_U_Trajectory[4,1] + bMat_B[6,2] * mpc_U_Trajectory[4,2] + bMat_B[6,3] * mpc_U_Trajectory[4,3] + bMat_B[6,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,7] := (aMat_A[7,1] * mpc_X_Trajectory[3,1] + aMat_A[7,2] * mpc_X_Trajectory[3,2] + aMat_A[7,3] * mpc_X_Trajectory[3,3] + aMat_A[7,4] * mpc_X_Trajectory[3,4] + aMat_A[7,5] * mpc_X_Trajectory[3,5] + aMat_A[7,6] * mpc_X_Trajectory[3,6] + aMat_A[7,7] * mpc_X_Trajectory[3,7] + aMat_A[7,8] * mpc_X_Trajectory[3,8]) + (bMat_B[7,1] * mpc_U_Trajectory[4,1] + bMat_B[7,2] * mpc_U_Trajectory[4,2] + bMat_B[7,3] * mpc_U_Trajectory[4,3] + bMat_B[7,4] * mpc_U_Trajectory[4,4]);
    mpc_X_Trajectory[4,8] := (aMat_A[8,1] * mpc_X_Trajectory[3,1] + aMat_A[8,2] * mpc_X_Trajectory[3,2] + aMat_A[8,3] * mpc_X_Trajectory[3,3] + aMat_A[8,4] * mpc_X_Trajectory[3,4] + aMat_A[8,5] * mpc_X_Trajectory[3,5] + aMat_A[8,6] * mpc_X_Trajectory[3,6] + aMat_A[8,7] * mpc_X_Trajectory[3,7] + aMat_A[8,8] * mpc_X_Trajectory[3,8]) + (bMat_B[8,1] * mpc_U_Trajectory[4,1] + bMat_B[8,2] * mpc_U_Trajectory[4,2] + bMat_B[8,3] * mpc_U_Trajectory[4,3] + bMat_B[8,4] * mpc_U_Trajectory[4,4]);

    (* Stage k=5: State Prediction from Predecessor Stage k=4 *)
    mpc_X_Trajectory[5,1] := (aMat_A[1,1] * mpc_X_Trajectory[4,1] + aMat_A[1,2] * mpc_X_Trajectory[4,2] + aMat_A[1,3] * mpc_X_Trajectory[4,3] + aMat_A[1,4] * mpc_X_Trajectory[4,4] + aMat_A[1,5] * mpc_X_Trajectory[4,5] + aMat_A[1,6] * mpc_X_Trajectory[4,6] + aMat_A[1,7] * mpc_X_Trajectory[4,7] + aMat_A[1,8] * mpc_X_Trajectory[4,8]) + (bMat_B[1,1] * mpc_U_Trajectory[5,1] + bMat_B[1,2] * mpc_U_Trajectory[5,2] + bMat_B[1,3] * mpc_U_Trajectory[5,3] + bMat_B[1,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,2] := (aMat_A[2,1] * mpc_X_Trajectory[4,1] + aMat_A[2,2] * mpc_X_Trajectory[4,2] + aMat_A[2,3] * mpc_X_Trajectory[4,3] + aMat_A[2,4] * mpc_X_Trajectory[4,4] + aMat_A[2,5] * mpc_X_Trajectory[4,5] + aMat_A[2,6] * mpc_X_Trajectory[4,6] + aMat_A[2,7] * mpc_X_Trajectory[4,7] + aMat_A[2,8] * mpc_X_Trajectory[4,8]) + (bMat_B[2,1] * mpc_U_Trajectory[5,1] + bMat_B[2,2] * mpc_U_Trajectory[5,2] + bMat_B[2,3] * mpc_U_Trajectory[5,3] + bMat_B[2,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,3] := (aMat_A[3,1] * mpc_X_Trajectory[4,1] + aMat_A[3,2] * mpc_X_Trajectory[4,2] + aMat_A[3,3] * mpc_X_Trajectory[4,3] + aMat_A[3,4] * mpc_X_Trajectory[4,4] + aMat_A[3,5] * mpc_X_Trajectory[4,5] + aMat_A[3,6] * mpc_X_Trajectory[4,6] + aMat_A[3,7] * mpc_X_Trajectory[4,7] + aMat_A[3,8] * mpc_X_Trajectory[4,8]) + (bMat_B[3,1] * mpc_U_Trajectory[5,1] + bMat_B[3,2] * mpc_U_Trajectory[5,2] + bMat_B[3,3] * mpc_U_Trajectory[5,3] + bMat_B[3,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,4] := (aMat_A[4,1] * mpc_X_Trajectory[4,1] + aMat_A[4,2] * mpc_X_Trajectory[4,2] + aMat_A[4,3] * mpc_X_Trajectory[4,3] + aMat_A[4,4] * mpc_X_Trajectory[4,4] + aMat_A[4,5] * mpc_X_Trajectory[4,5] + aMat_A[4,6] * mpc_X_Trajectory[4,6] + aMat_A[4,7] * mpc_X_Trajectory[4,7] + aMat_A[4,8] * mpc_X_Trajectory[4,8]) + (bMat_B[4,1] * mpc_U_Trajectory[5,1] + bMat_B[4,2] * mpc_U_Trajectory[5,2] + bMat_B[4,3] * mpc_U_Trajectory[5,3] + bMat_B[4,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,5] := (aMat_A[5,1] * mpc_X_Trajectory[4,1] + aMat_A[5,2] * mpc_X_Trajectory[4,2] + aMat_A[5,3] * mpc_X_Trajectory[4,3] + aMat_A[5,4] * mpc_X_Trajectory[4,4] + aMat_A[5,5] * mpc_X_Trajectory[4,5] + aMat_A[5,6] * mpc_X_Trajectory[4,6] + aMat_A[5,7] * mpc_X_Trajectory[4,7] + aMat_A[5,8] * mpc_X_Trajectory[4,8]) + (bMat_B[5,1] * mpc_U_Trajectory[5,1] + bMat_B[5,2] * mpc_U_Trajectory[5,2] + bMat_B[5,3] * mpc_U_Trajectory[5,3] + bMat_B[5,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,6] := (aMat_A[6,1] * mpc_X_Trajectory[4,1] + aMat_A[6,2] * mpc_X_Trajectory[4,2] + aMat_A[6,3] * mpc_X_Trajectory[4,3] + aMat_A[6,4] * mpc_X_Trajectory[4,4] + aMat_A[6,5] * mpc_X_Trajectory[4,5] + aMat_A[6,6] * mpc_X_Trajectory[4,6] + aMat_A[6,7] * mpc_X_Trajectory[4,7] + aMat_A[6,8] * mpc_X_Trajectory[4,8]) + (bMat_B[6,1] * mpc_U_Trajectory[5,1] + bMat_B[6,2] * mpc_U_Trajectory[5,2] + bMat_B[6,3] * mpc_U_Trajectory[5,3] + bMat_B[6,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,7] := (aMat_A[7,1] * mpc_X_Trajectory[4,1] + aMat_A[7,2] * mpc_X_Trajectory[4,2] + aMat_A[7,3] * mpc_X_Trajectory[4,3] + aMat_A[7,4] * mpc_X_Trajectory[4,4] + aMat_A[7,5] * mpc_X_Trajectory[4,5] + aMat_A[7,6] * mpc_X_Trajectory[4,6] + aMat_A[7,7] * mpc_X_Trajectory[4,7] + aMat_A[7,8] * mpc_X_Trajectory[4,8]) + (bMat_B[7,1] * mpc_U_Trajectory[5,1] + bMat_B[7,2] * mpc_U_Trajectory[5,2] + bMat_B[7,3] * mpc_U_Trajectory[5,3] + bMat_B[7,4] * mpc_U_Trajectory[5,4]);
    mpc_X_Trajectory[5,8] := (aMat_A[8,1] * mpc_X_Trajectory[4,1] + aMat_A[8,2] * mpc_X_Trajectory[4,2] + aMat_A[8,3] * mpc_X_Trajectory[4,3] + aMat_A[8,4] * mpc_X_Trajectory[4,4] + aMat_A[8,5] * mpc_X_Trajectory[4,5] + aMat_A[8,6] * mpc_X_Trajectory[4,6] + aMat_A[8,7] * mpc_X_Trajectory[4,7] + aMat_A[8,8] * mpc_X_Trajectory[4,8]) + (bMat_B[8,1] * mpc_U_Trajectory[5,1] + bMat_B[8,2] * mpc_U_Trajectory[5,2] + bMat_B[8,3] * mpc_U_Trajectory[5,3] + bMat_B[8,4] * mpc_U_Trajectory[5,4]);

    (* Stage k=6: State Prediction from Predecessor Stage k=5 *)
    mpc_X_Trajectory[6,1] := (aMat_A[1,1] * mpc_X_Trajectory[5,1] + aMat_A[1,2] * mpc_X_Trajectory[5,2] + aMat_A[1,3] * mpc_X_Trajectory[5,3] + aMat_A[1,4] * mpc_X_Trajectory[5,4] + aMat_A[1,5] * mpc_X_Trajectory[5,5] + aMat_A[1,6] * mpc_X_Trajectory[5,6] + aMat_A[1,7] * mpc_X_Trajectory[5,7] + aMat_A[1,8] * mpc_X_Trajectory[5,8]) + (bMat_B[1,1] * mpc_U_Trajectory[6,1] + bMat_B[1,2] * mpc_U_Trajectory[6,2] + bMat_B[1,3] * mpc_U_Trajectory[6,3] + bMat_B[1,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,2] := (aMat_A[2,1] * mpc_X_Trajectory[5,1] + aMat_A[2,2] * mpc_X_Trajectory[5,2] + aMat_A[2,3] * mpc_X_Trajectory[5,3] + aMat_A[2,4] * mpc_X_Trajectory[5,4] + aMat_A[2,5] * mpc_X_Trajectory[5,5] + aMat_A[2,6] * mpc_X_Trajectory[5,6] + aMat_A[2,7] * mpc_X_Trajectory[5,7] + aMat_A[2,8] * mpc_X_Trajectory[5,8]) + (bMat_B[2,1] * mpc_U_Trajectory[6,1] + bMat_B[2,2] * mpc_U_Trajectory[6,2] + bMat_B[2,3] * mpc_U_Trajectory[6,3] + bMat_B[2,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,3] := (aMat_A[3,1] * mpc_X_Trajectory[5,1] + aMat_A[3,2] * mpc_X_Trajectory[5,2] + aMat_A[3,3] * mpc_X_Trajectory[5,3] + aMat_A[3,4] * mpc_X_Trajectory[5,4] + aMat_A[3,5] * mpc_X_Trajectory[5,5] + aMat_A[3,6] * mpc_X_Trajectory[5,6] + aMat_A[3,7] * mpc_X_Trajectory[5,7] + aMat_A[3,8] * mpc_X_Trajectory[5,8]) + (bMat_B[3,1] * mpc_U_Trajectory[6,1] + bMat_B[3,2] * mpc_U_Trajectory[6,2] + bMat_B[3,3] * mpc_U_Trajectory[6,3] + bMat_B[3,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,4] := (aMat_A[4,1] * mpc_X_Trajectory[5,1] + aMat_A[4,2] * mpc_X_Trajectory[5,2] + aMat_A[4,3] * mpc_X_Trajectory[5,3] + aMat_A[4,4] * mpc_X_Trajectory[5,4] + aMat_A[4,5] * mpc_X_Trajectory[5,5] + aMat_A[4,6] * mpc_X_Trajectory[5,6] + aMat_A[4,7] * mpc_X_Trajectory[5,7] + aMat_A[4,8] * mpc_X_Trajectory[5,8]) + (bMat_B[4,1] * mpc_U_Trajectory[6,1] + bMat_B[4,2] * mpc_U_Trajectory[6,2] + bMat_B[4,3] * mpc_U_Trajectory[6,3] + bMat_B[4,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,5] := (aMat_A[5,1] * mpc_X_Trajectory[5,1] + aMat_A[5,2] * mpc_X_Trajectory[5,2] + aMat_A[5,3] * mpc_X_Trajectory[5,3] + aMat_A[5,4] * mpc_X_Trajectory[5,4] + aMat_A[5,5] * mpc_X_Trajectory[5,5] + aMat_A[5,6] * mpc_X_Trajectory[5,6] + aMat_A[5,7] * mpc_X_Trajectory[5,7] + aMat_A[5,8] * mpc_X_Trajectory[5,8]) + (bMat_B[5,1] * mpc_U_Trajectory[6,1] + bMat_B[5,2] * mpc_U_Trajectory[6,2] + bMat_B[5,3] * mpc_U_Trajectory[6,3] + bMat_B[5,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,6] := (aMat_A[6,1] * mpc_X_Trajectory[5,1] + aMat_A[6,2] * mpc_X_Trajectory[5,2] + aMat_A[6,3] * mpc_X_Trajectory[5,3] + aMat_A[6,4] * mpc_X_Trajectory[5,4] + aMat_A[6,5] * mpc_X_Trajectory[5,5] + aMat_A[6,6] * mpc_X_Trajectory[5,6] + aMat_A[6,7] * mpc_X_Trajectory[5,7] + aMat_A[6,8] * mpc_X_Trajectory[5,8]) + (bMat_B[6,1] * mpc_U_Trajectory[6,1] + bMat_B[6,2] * mpc_U_Trajectory[6,2] + bMat_B[6,3] * mpc_U_Trajectory[6,3] + bMat_B[6,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,7] := (aMat_A[7,1] * mpc_X_Trajectory[5,1] + aMat_A[7,2] * mpc_X_Trajectory[5,2] + aMat_A[7,3] * mpc_X_Trajectory[5,3] + aMat_A[7,4] * mpc_X_Trajectory[5,4] + aMat_A[7,5] * mpc_X_Trajectory[5,5] + aMat_A[7,6] * mpc_X_Trajectory[5,6] + aMat_A[7,7] * mpc_X_Trajectory[5,7] + aMat_A[7,8] * mpc_X_Trajectory[5,8]) + (bMat_B[7,1] * mpc_U_Trajectory[6,1] + bMat_B[7,2] * mpc_U_Trajectory[6,2] + bMat_B[7,3] * mpc_U_Trajectory[6,3] + bMat_B[7,4] * mpc_U_Trajectory[6,4]);
    mpc_X_Trajectory[6,8] := (aMat_A[8,1] * mpc_X_Trajectory[5,1] + aMat_A[8,2] * mpc_X_Trajectory[5,2] + aMat_A[8,3] * mpc_X_Trajectory[5,3] + aMat_A[8,4] * mpc_X_Trajectory[5,4] + aMat_A[8,5] * mpc_X_Trajectory[5,5] + aMat_A[8,6] * mpc_X_Trajectory[5,6] + aMat_A[8,7] * mpc_X_Trajectory[5,7] + aMat_A[8,8] * mpc_X_Trajectory[5,8]) + (bMat_B[8,1] * mpc_U_Trajectory[6,1] + bMat_B[8,2] * mpc_U_Trajectory[6,2] + bMat_B[8,3] * mpc_U_Trajectory[6,3] + bMat_B[8,4] * mpc_U_Trajectory[6,4]);

    (* Stage k=7: State Prediction from Predecessor Stage k=6 *)
    mpc_X_Trajectory[7,1] := (aMat_A[1,1] * mpc_X_Trajectory[6,1] + aMat_A[1,2] * mpc_X_Trajectory[6,2] + aMat_A[1,3] * mpc_X_Trajectory[6,3] + aMat_A[1,4] * mpc_X_Trajectory[6,4] + aMat_A[1,5] * mpc_X_Trajectory[6,5] + aMat_A[1,6] * mpc_X_Trajectory[6,6] + aMat_A[1,7] * mpc_X_Trajectory[6,7] + aMat_A[1,8] * mpc_X_Trajectory[6,8]) + (bMat_B[1,1] * mpc_U_Trajectory[7,1] + bMat_B[1,2] * mpc_U_Trajectory[7,2] + bMat_B[1,3] * mpc_U_Trajectory[7,3] + bMat_B[1,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,2] := (aMat_A[2,1] * mpc_X_Trajectory[6,1] + aMat_A[2,2] * mpc_X_Trajectory[6,2] + aMat_A[2,3] * mpc_X_Trajectory[6,3] + aMat_A[2,4] * mpc_X_Trajectory[6,4] + aMat_A[2,5] * mpc_X_Trajectory[6,5] + aMat_A[2,6] * mpc_X_Trajectory[6,6] + aMat_A[2,7] * mpc_X_Trajectory[6,7] + aMat_A[2,8] * mpc_X_Trajectory[6,8]) + (bMat_B[2,1] * mpc_U_Trajectory[7,1] + bMat_B[2,2] * mpc_U_Trajectory[7,2] + bMat_B[2,3] * mpc_U_Trajectory[7,3] + bMat_B[2,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,3] := (aMat_A[3,1] * mpc_X_Trajectory[6,1] + aMat_A[3,2] * mpc_X_Trajectory[6,2] + aMat_A[3,3] * mpc_X_Trajectory[6,3] + aMat_A[3,4] * mpc_X_Trajectory[6,4] + aMat_A[3,5] * mpc_X_Trajectory[6,5] + aMat_A[3,6] * mpc_X_Trajectory[6,6] + aMat_A[3,7] * mpc_X_Trajectory[6,7] + aMat_A[3,8] * mpc_X_Trajectory[6,8]) + (bMat_B[3,1] * mpc_U_Trajectory[7,1] + bMat_B[3,2] * mpc_U_Trajectory[7,2] + bMat_B[3,3] * mpc_U_Trajectory[7,3] + bMat_B[3,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,4] := (aMat_A[4,1] * mpc_X_Trajectory[6,1] + aMat_A[4,2] * mpc_X_Trajectory[6,2] + aMat_A[4,3] * mpc_X_Trajectory[6,3] + aMat_A[4,4] * mpc_X_Trajectory[6,4] + aMat_A[4,5] * mpc_X_Trajectory[6,5] + aMat_A[4,6] * mpc_X_Trajectory[6,6] + aMat_A[4,7] * mpc_X_Trajectory[6,7] + aMat_A[4,8] * mpc_X_Trajectory[6,8]) + (bMat_B[4,1] * mpc_U_Trajectory[7,1] + bMat_B[4,2] * mpc_U_Trajectory[7,2] + bMat_B[4,3] * mpc_U_Trajectory[7,3] + bMat_B[4,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,5] := (aMat_A[5,1] * mpc_X_Trajectory[6,1] + aMat_A[5,2] * mpc_X_Trajectory[6,2] + aMat_A[5,3] * mpc_X_Trajectory[6,3] + aMat_A[5,4] * mpc_X_Trajectory[6,4] + aMat_A[5,5] * mpc_X_Trajectory[6,5] + aMat_A[5,6] * mpc_X_Trajectory[6,6] + aMat_A[5,7] * mpc_X_Trajectory[6,7] + aMat_A[5,8] * mpc_X_Trajectory[6,8]) + (bMat_B[5,1] * mpc_U_Trajectory[7,1] + bMat_B[5,2] * mpc_U_Trajectory[7,2] + bMat_B[5,3] * mpc_U_Trajectory[7,3] + bMat_B[5,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,6] := (aMat_A[6,1] * mpc_X_Trajectory[6,1] + aMat_A[6,2] * mpc_X_Trajectory[6,2] + aMat_A[6,3] * mpc_X_Trajectory[6,3] + aMat_A[6,4] * mpc_X_Trajectory[6,4] + aMat_A[6,5] * mpc_X_Trajectory[6,5] + aMat_A[6,6] * mpc_X_Trajectory[6,6] + aMat_A[6,7] * mpc_X_Trajectory[6,7] + aMat_A[6,8] * mpc_X_Trajectory[6,8]) + (bMat_B[6,1] * mpc_U_Trajectory[7,1] + bMat_B[6,2] * mpc_U_Trajectory[7,2] + bMat_B[6,3] * mpc_U_Trajectory[7,3] + bMat_B[6,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,7] := (aMat_A[7,1] * mpc_X_Trajectory[6,1] + aMat_A[7,2] * mpc_X_Trajectory[6,2] + aMat_A[7,3] * mpc_X_Trajectory[6,3] + aMat_A[7,4] * mpc_X_Trajectory[6,4] + aMat_A[7,5] * mpc_X_Trajectory[6,5] + aMat_A[7,6] * mpc_X_Trajectory[6,6] + aMat_A[7,7] * mpc_X_Trajectory[6,7] + aMat_A[7,8] * mpc_X_Trajectory[6,8]) + (bMat_B[7,1] * mpc_U_Trajectory[7,1] + bMat_B[7,2] * mpc_U_Trajectory[7,2] + bMat_B[7,3] * mpc_U_Trajectory[7,3] + bMat_B[7,4] * mpc_U_Trajectory[7,4]);
    mpc_X_Trajectory[7,8] := (aMat_A[8,1] * mpc_X_Trajectory[6,1] + aMat_A[8,2] * mpc_X_Trajectory[6,2] + aMat_A[8,3] * mpc_X_Trajectory[6,3] + aMat_A[8,4] * mpc_X_Trajectory[6,4] + aMat_A[8,5] * mpc_X_Trajectory[6,5] + aMat_A[8,6] * mpc_X_Trajectory[6,6] + aMat_A[8,7] * mpc_X_Trajectory[6,7] + aMat_A[8,8] * mpc_X_Trajectory[6,8]) + (bMat_B[8,1] * mpc_U_Trajectory[7,1] + bMat_B[8,2] * mpc_U_Trajectory[7,2] + bMat_B[8,3] * mpc_U_Trajectory[7,3] + bMat_B[8,4] * mpc_U_Trajectory[7,4]);

    (* Stage k=8: State Prediction from Predecessor Stage k=7 *)
    mpc_X_Trajectory[8,1] := (aMat_A[1,1] * mpc_X_Trajectory[7,1] + aMat_A[1,2] * mpc_X_Trajectory[7,2] + aMat_A[1,3] * mpc_X_Trajectory[7,3] + aMat_A[1,4] * mpc_X_Trajectory[7,4] + aMat_A[1,5] * mpc_X_Trajectory[7,5] + aMat_A[1,6] * mpc_X_Trajectory[7,6] + aMat_A[1,7] * mpc_X_Trajectory[7,7] + aMat_A[1,8] * mpc_X_Trajectory[7,8]) + (bMat_B[1,1] * mpc_U_Trajectory[8,1] + bMat_B[1,2] * mpc_U_Trajectory[8,2] + bMat_B[1,3] * mpc_U_Trajectory[8,3] + bMat_B[1,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,2] := (aMat_A[2,1] * mpc_X_Trajectory[7,1] + aMat_A[2,2] * mpc_X_Trajectory[7,2] + aMat_A[2,3] * mpc_X_Trajectory[7,3] + aMat_A[2,4] * mpc_X_Trajectory[7,4] + aMat_A[2,5] * mpc_X_Trajectory[7,5] + aMat_A[2,6] * mpc_X_Trajectory[7,6] + aMat_A[2,7] * mpc_X_Trajectory[7,7] + aMat_A[2,8] * mpc_X_Trajectory[7,8]) + (bMat_B[2,1] * mpc_U_Trajectory[8,1] + bMat_B[2,2] * mpc_U_Trajectory[8,2] + bMat_B[2,3] * mpc_U_Trajectory[8,3] + bMat_B[2,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,3] := (aMat_A[3,1] * mpc_X_Trajectory[7,1] + aMat_A[3,2] * mpc_X_Trajectory[7,2] + aMat_A[3,3] * mpc_X_Trajectory[7,3] + aMat_A[3,4] * mpc_X_Trajectory[7,4] + aMat_A[3,5] * mpc_X_Trajectory[7,5] + aMat_A[3,6] * mpc_X_Trajectory[7,6] + aMat_A[3,7] * mpc_X_Trajectory[7,7] + aMat_A[3,8] * mpc_X_Trajectory[7,8]) + (bMat_B[3,1] * mpc_U_Trajectory[8,1] + bMat_B[3,2] * mpc_U_Trajectory[8,2] + bMat_B[3,3] * mpc_U_Trajectory[8,3] + bMat_B[3,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,4] := (aMat_A[4,1] * mpc_X_Trajectory[7,1] + aMat_A[4,2] * mpc_X_Trajectory[7,2] + aMat_A[4,3] * mpc_X_Trajectory[7,3] + aMat_A[4,4] * mpc_X_Trajectory[7,4] + aMat_A[4,5] * mpc_X_Trajectory[7,5] + aMat_A[4,6] * mpc_X_Trajectory[7,6] + aMat_A[4,7] * mpc_X_Trajectory[7,7] + aMat_A[4,8] * mpc_X_Trajectory[7,8]) + (bMat_B[4,1] * mpc_U_Trajectory[8,1] + bMat_B[4,2] * mpc_U_Trajectory[8,2] + bMat_B[4,3] * mpc_U_Trajectory[8,3] + bMat_B[4,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,5] := (aMat_A[5,1] * mpc_X_Trajectory[7,1] + aMat_A[5,2] * mpc_X_Trajectory[7,2] + aMat_A[5,3] * mpc_X_Trajectory[7,3] + aMat_A[5,4] * mpc_X_Trajectory[7,4] + aMat_A[5,5] * mpc_X_Trajectory[7,5] + aMat_A[5,6] * mpc_X_Trajectory[7,6] + aMat_A[5,7] * mpc_X_Trajectory[7,7] + aMat_A[5,8] * mpc_X_Trajectory[7,8]) + (bMat_B[5,1] * mpc_U_Trajectory[8,1] + bMat_B[5,2] * mpc_U_Trajectory[8,2] + bMat_B[5,3] * mpc_U_Trajectory[8,3] + bMat_B[5,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,6] := (aMat_A[6,1] * mpc_X_Trajectory[7,1] + aMat_A[6,2] * mpc_X_Trajectory[7,2] + aMat_A[6,3] * mpc_X_Trajectory[7,3] + aMat_A[6,4] * mpc_X_Trajectory[7,4] + aMat_A[6,5] * mpc_X_Trajectory[7,5] + aMat_A[6,6] * mpc_X_Trajectory[7,6] + aMat_A[6,7] * mpc_X_Trajectory[7,7] + aMat_A[6,8] * mpc_X_Trajectory[7,8]) + (bMat_B[6,1] * mpc_U_Trajectory[8,1] + bMat_B[6,2] * mpc_U_Trajectory[8,2] + bMat_B[6,3] * mpc_U_Trajectory[8,3] + bMat_B[6,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,7] := (aMat_A[7,1] * mpc_X_Trajectory[7,1] + aMat_A[7,2] * mpc_X_Trajectory[7,2] + aMat_A[7,3] * mpc_X_Trajectory[7,3] + aMat_A[7,4] * mpc_X_Trajectory[7,4] + aMat_A[7,5] * mpc_X_Trajectory[7,5] + aMat_A[7,6] * mpc_X_Trajectory[7,6] + aMat_A[7,7] * mpc_X_Trajectory[7,7] + aMat_A[7,8] * mpc_X_Trajectory[7,8]) + (bMat_B[7,1] * mpc_U_Trajectory[8,1] + bMat_B[7,2] * mpc_U_Trajectory[8,2] + bMat_B[7,3] * mpc_U_Trajectory[8,3] + bMat_B[7,4] * mpc_U_Trajectory[8,4]);
    mpc_X_Trajectory[8,8] := (aMat_A[8,1] * mpc_X_Trajectory[7,1] + aMat_A[8,2] * mpc_X_Trajectory[7,2] + aMat_A[8,3] * mpc_X_Trajectory[7,3] + aMat_A[8,4] * mpc_X_Trajectory[7,4] + aMat_A[8,5] * mpc_X_Trajectory[7,5] + aMat_A[8,6] * mpc_X_Trajectory[7,6] + aMat_A[8,7] * mpc_X_Trajectory[7,7] + aMat_A[8,8] * mpc_X_Trajectory[7,8]) + (bMat_B[8,1] * mpc_U_Trajectory[8,1] + bMat_B[8,2] * mpc_U_Trajectory[8,2] + bMat_B[8,3] * mpc_U_Trajectory[8,3] + bMat_B[8,4] * mpc_U_Trajectory[8,4]);

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 1 OF 1: BACKWARD ADJOINT RECURSION & COST GRADIENTS (k=8 DOWNTO 1)              *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Gradient Evaluation for Stage k=8 Control Inputs *)
    mpc_Grad_Cost[8,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]);
    mpc_Grad_Cost[8,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]);
    mpc_Grad_Cost[8,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]);
    mpc_Grad_Cost[8,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]);

    (* Gradient Evaluation for Stage k=7 Control Inputs *)
    mpc_Grad_Cost[7,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]);
    mpc_Grad_Cost[7,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]);
    mpc_Grad_Cost[7,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]);
    mpc_Grad_Cost[7,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]);

    (* Gradient Evaluation for Stage k=6 Control Inputs *)
    mpc_Grad_Cost[6,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]);
    mpc_Grad_Cost[6,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]);
    mpc_Grad_Cost[6,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]);
    mpc_Grad_Cost[6,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]);

    (* Gradient Evaluation for Stage k=5 Control Inputs *)
    mpc_Grad_Cost[5,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]);
    mpc_Grad_Cost[5,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]);
    mpc_Grad_Cost[5,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]);
    mpc_Grad_Cost[5,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]);

    (* Gradient Evaluation for Stage k=4 Control Inputs *)
    mpc_Grad_Cost[4,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]);
    mpc_Grad_Cost[4,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]);
    mpc_Grad_Cost[4,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]);
    mpc_Grad_Cost[4,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]);

    (* Gradient Evaluation for Stage k=3 Control Inputs *)
    mpc_Grad_Cost[3,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]);
    mpc_Grad_Cost[3,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]);
    mpc_Grad_Cost[3,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]);
    mpc_Grad_Cost[3,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]);

    (* Gradient Evaluation for Stage k=2 Control Inputs *)
    mpc_Grad_Cost[2,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]);
    mpc_Grad_Cost[2,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]);
    mpc_Grad_Cost[2,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]);
    mpc_Grad_Cost[2,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]);

    (* Gradient Evaluation for Stage k=1 Control Inputs *)
    mpc_Grad_Cost[1,1] := mpc_R_Weights[1] * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1])
                            + (bMat_B[1,1] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,1] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,1] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,1] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,1] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,1] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,1] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,1] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[1] * (mpc_U_Trajectory[1,1] - mpc_U_Trajectory[1,1]);
    mpc_Grad_Cost[1,2] := mpc_R_Weights[2] * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2])
                            + (bMat_B[1,2] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,2] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,2] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,2] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,2] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,2] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,2] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,2] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[2] * (mpc_U_Trajectory[1,2] - mpc_U_Trajectory[1,2]);
    mpc_Grad_Cost[1,3] := mpc_R_Weights[3] * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3])
                            + (bMat_B[1,3] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,3] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,3] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,3] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,3] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,3] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,3] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,3] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[3] * (mpc_U_Trajectory[1,3] - mpc_U_Trajectory[1,3]);
    mpc_Grad_Cost[1,4] := mpc_R_Weights[4] * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4])
                            + (bMat_B[1,4] * mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) + bMat_B[2,4] * mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) + bMat_B[3,4] * mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) + bMat_B[4,4] * mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) + bMat_B[5,4] * mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) + bMat_B[6,4] * mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) + bMat_B[7,4] * mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) + bMat_B[8,4] * mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]))
                            + mpc_S_SlewWeights[4] * (mpc_U_Trajectory[1,4] - mpc_U_Trajectory[1,4]);

    (* --------------------------------------------------------------------------------------------------- *)
    (* ITERATION 1 OF 1: PROJECTED GRADIENT DESCENT UPDATE WITH BOX & SLEW BOUNDS                 *)
    (* --------------------------------------------------------------------------------------------------- *)
    (* Update Input 1 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,1] := mpc_U_Trajectory[1,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,1]);
    IF mpc_U_Trajectory[1,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[1,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[1,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[1,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,2] := mpc_U_Trajectory[1,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,2]);
    IF mpc_U_Trajectory[1,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[1,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[1,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[1,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,3] := mpc_U_Trajectory[1,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,3]);
    IF mpc_U_Trajectory[1,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[1,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[1,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[1,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 1 *)
    mpc_U_Trajectory[1,4] := mpc_U_Trajectory[1,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[1,4]);
    IF mpc_U_Trajectory[1,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[1,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[1,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[1,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,1] := mpc_U_Trajectory[2,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,1]);
    IF (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_Trajectory[1,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[2,1] - mpc_U_Trajectory[1,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_Trajectory[1,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[2,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[2,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[2,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,2] := mpc_U_Trajectory[2,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,2]);
    IF (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_Trajectory[1,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[2,2] - mpc_U_Trajectory[1,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_Trajectory[1,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[2,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[2,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[2,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,3] := mpc_U_Trajectory[2,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,3]);
    IF (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_Trajectory[1,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[2,3] - mpc_U_Trajectory[1,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_Trajectory[1,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[2,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[2,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[2,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 2 *)
    mpc_U_Trajectory[2,4] := mpc_U_Trajectory[2,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[2,4]);
    IF (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_Trajectory[1,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[2,4] - mpc_U_Trajectory[1,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_Trajectory[1,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[2,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[2,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[2,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,1] := mpc_U_Trajectory[3,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,1]);
    IF (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_Trajectory[2,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[3,1] - mpc_U_Trajectory[2,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_Trajectory[2,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[3,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[3,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[3,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,2] := mpc_U_Trajectory[3,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,2]);
    IF (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_Trajectory[2,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[3,2] - mpc_U_Trajectory[2,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_Trajectory[2,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[3,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[3,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[3,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,3] := mpc_U_Trajectory[3,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,3]);
    IF (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_Trajectory[2,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[3,3] - mpc_U_Trajectory[2,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_Trajectory[2,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[3,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[3,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[3,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 3 *)
    mpc_U_Trajectory[3,4] := mpc_U_Trajectory[3,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[3,4]);
    IF (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_Trajectory[2,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[3,4] - mpc_U_Trajectory[2,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_Trajectory[2,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[3,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[3,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[3,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,1] := mpc_U_Trajectory[4,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,1]);
    IF (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_Trajectory[3,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[4,1] - mpc_U_Trajectory[3,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_Trajectory[3,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[4,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[4,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[4,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,2] := mpc_U_Trajectory[4,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,2]);
    IF (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_Trajectory[3,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[4,2] - mpc_U_Trajectory[3,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_Trajectory[3,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[4,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[4,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[4,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,3] := mpc_U_Trajectory[4,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,3]);
    IF (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_Trajectory[3,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[4,3] - mpc_U_Trajectory[3,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_Trajectory[3,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[4,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[4,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[4,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 4 *)
    mpc_U_Trajectory[4,4] := mpc_U_Trajectory[4,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[4,4]);
    IF (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_Trajectory[3,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[4,4] - mpc_U_Trajectory[3,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_Trajectory[3,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[4,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[4,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[4,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,1] := mpc_U_Trajectory[5,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,1]);
    IF (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_Trajectory[4,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[5,1] - mpc_U_Trajectory[4,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_Trajectory[4,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[5,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[5,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[5,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,2] := mpc_U_Trajectory[5,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,2]);
    IF (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_Trajectory[4,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[5,2] - mpc_U_Trajectory[4,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_Trajectory[4,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[5,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[5,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[5,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,3] := mpc_U_Trajectory[5,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,3]);
    IF (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_Trajectory[4,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[5,3] - mpc_U_Trajectory[4,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_Trajectory[4,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[5,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[5,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[5,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 5 *)
    mpc_U_Trajectory[5,4] := mpc_U_Trajectory[5,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[5,4]);
    IF (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_Trajectory[4,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[5,4] - mpc_U_Trajectory[4,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_Trajectory[4,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[5,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[5,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[5,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,1] := mpc_U_Trajectory[6,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,1]);
    IF (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_Trajectory[5,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[6,1] - mpc_U_Trajectory[5,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_Trajectory[5,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[6,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[6,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[6,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,2] := mpc_U_Trajectory[6,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,2]);
    IF (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_Trajectory[5,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[6,2] - mpc_U_Trajectory[5,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_Trajectory[5,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[6,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[6,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[6,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,3] := mpc_U_Trajectory[6,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,3]);
    IF (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_Trajectory[5,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[6,3] - mpc_U_Trajectory[5,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_Trajectory[5,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[6,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[6,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[6,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 6 *)
    mpc_U_Trajectory[6,4] := mpc_U_Trajectory[6,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[6,4]);
    IF (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_Trajectory[5,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[6,4] - mpc_U_Trajectory[5,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_Trajectory[5,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[6,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[6,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[6,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,1] := mpc_U_Trajectory[7,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,1]);
    IF (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_Trajectory[6,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[7,1] - mpc_U_Trajectory[6,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_Trajectory[6,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[7,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[7,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[7,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,2] := mpc_U_Trajectory[7,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,2]);
    IF (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_Trajectory[6,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[7,2] - mpc_U_Trajectory[6,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_Trajectory[6,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[7,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[7,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[7,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,3] := mpc_U_Trajectory[7,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,3]);
    IF (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_Trajectory[6,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[7,3] - mpc_U_Trajectory[6,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_Trajectory[6,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[7,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[7,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[7,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 7 *)
    mpc_U_Trajectory[7,4] := mpc_U_Trajectory[7,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[7,4]);
    IF (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_Trajectory[6,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[7,4] - mpc_U_Trajectory[6,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_Trajectory[6,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[7,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[7,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[7,4] := mpc_U_MaxBox[4];
    END_IF;

    (* Update Input 1 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,1] := mpc_U_Trajectory[8,1] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,1]);
    IF (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]) > mpc_SlewMax[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_Trajectory[7,1] + mpc_SlewMax[1];
    ELSIF (mpc_U_Trajectory[8,1] - mpc_U_Trajectory[7,1]) < -mpc_SlewMax[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_Trajectory[7,1] - mpc_SlewMax[1];
    END_IF;
    IF mpc_U_Trajectory[8,1] < mpc_U_MinBox[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_MinBox[1];
    ELSIF mpc_U_Trajectory[8,1] > mpc_U_MaxBox[1] THEN
        mpc_U_Trajectory[8,1] := mpc_U_MaxBox[1];
    END_IF;
    (* Update Input 2 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,2] := mpc_U_Trajectory[8,2] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,2]);
    IF (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]) > mpc_SlewMax[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_Trajectory[7,2] + mpc_SlewMax[2];
    ELSIF (mpc_U_Trajectory[8,2] - mpc_U_Trajectory[7,2]) < -mpc_SlewMax[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_Trajectory[7,2] - mpc_SlewMax[2];
    END_IF;
    IF mpc_U_Trajectory[8,2] < mpc_U_MinBox[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_MinBox[2];
    ELSIF mpc_U_Trajectory[8,2] > mpc_U_MaxBox[2] THEN
        mpc_U_Trajectory[8,2] := mpc_U_MaxBox[2];
    END_IF;
    (* Update Input 3 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,3] := mpc_U_Trajectory[8,3] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,3]);
    IF (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]) > mpc_SlewMax[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_Trajectory[7,3] + mpc_SlewMax[3];
    ELSIF (mpc_U_Trajectory[8,3] - mpc_U_Trajectory[7,3]) < -mpc_SlewMax[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_Trajectory[7,3] - mpc_SlewMax[3];
    END_IF;
    IF mpc_U_Trajectory[8,3] < mpc_U_MinBox[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_MinBox[3];
    ELSIF mpc_U_Trajectory[8,3] > mpc_U_MaxBox[3] THEN
        mpc_U_Trajectory[8,3] := mpc_U_MaxBox[3];
    END_IF;
    (* Update Input 4 at Horizon Stage 8 *)
    mpc_U_Trajectory[8,4] := mpc_U_Trajectory[8,4] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[8,4]);
    IF (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]) > mpc_SlewMax[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_Trajectory[7,4] + mpc_SlewMax[4];
    ELSIF (mpc_U_Trajectory[8,4] - mpc_U_Trajectory[7,4]) < -mpc_SlewMax[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_Trajectory[7,4] - mpc_SlewMax[4];
    END_IF;
    IF mpc_U_Trajectory[8,4] < mpc_U_MinBox[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_MinBox[4];
    ELSIF mpc_U_Trajectory[8,4] > mpc_U_MaxBox[4] THEN
        mpc_U_Trajectory[8,4] := mpc_U_MaxBox[4];
    END_IF;

    (* 4. Evaluate Total Quadratic Objective Cost Function J *)
    rMpc_ObjectiveCostJ := 0.0;
    (* Stage k=1 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[1,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[1,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[1,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[1,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[1,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[1,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[1,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[1,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[1,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[1,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[1,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[1,4] - mpc_InputSetpoint[4]));
    (* Stage k=2 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[2,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[2,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[2,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[2,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[2,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[2,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[2,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[2,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[2,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[2,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[2,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[2,4] - mpc_InputSetpoint[4]));
    (* Stage k=3 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[3,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[3,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[3,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[3,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[3,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[3,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[3,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[3,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[3,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[3,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[3,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[3,4] - mpc_InputSetpoint[4]));
    (* Stage k=4 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[4,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[4,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[4,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[4,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[4,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[4,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[4,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[4,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[4,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[4,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[4,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[4,4] - mpc_InputSetpoint[4]));
    (* Stage k=5 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[5,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[5,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[5,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[5,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[5,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[5,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[5,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[5,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[5,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[5,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[5,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[5,4] - mpc_InputSetpoint[4]));
    (* Stage k=6 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[6,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[6,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[6,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[6,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[6,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[6,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[6,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[6,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[6,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[6,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[6,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[6,4] - mpc_InputSetpoint[4]));
    (* Stage k=7 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[7,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[7,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[7,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[7,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[7,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[7,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[7,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[7,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[7,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[7,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[7,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[7,4] - mpc_InputSetpoint[4]));
    (* Stage k=8 Tracking and Actuation Costs *)
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[1] * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1]) * (mpc_U_Trajectory[8,1] - mpc_InputSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[2] * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2]) * (mpc_U_Trajectory[8,2] - mpc_InputSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[3] * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3]) * (mpc_U_Trajectory[8,3] - mpc_InputSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[4] * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4]) * (mpc_U_Trajectory[8,4] - mpc_InputSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[1] * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]) * (mpc_X_Trajectory[8,1] - mpc_StateSetpoint[1]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[2] * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]) * (mpc_X_Trajectory[8,2] - mpc_StateSetpoint[2]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[3] * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]) * (mpc_X_Trajectory[8,3] - mpc_StateSetpoint[3]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[4] * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]) * (mpc_X_Trajectory[8,4] - mpc_StateSetpoint[4]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[5] * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]) * (mpc_X_Trajectory[8,5] - mpc_StateSetpoint[5]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[6] * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]) * (mpc_X_Trajectory[8,6] - mpc_StateSetpoint[6]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[7] * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]) * (mpc_X_Trajectory[8,7] - mpc_StateSetpoint[7]));
    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[8] * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]) * (mpc_X_Trajectory[8,8] - mpc_StateSetpoint[8]));

    (* 5. Actuator Command Dispatch from First Receding Horizon Stage (k=1) *)
    rCmd_TurbineDriveAirValve_bar   := mpc_U_Trajectory[1,1];
    rCmd_DosingServoPumpSpeed_rpm   := mpc_U_Trajectory[1,2];
    rCmd_InnerShapingAirValve_bar   := mpc_U_Trajectory[1,3] * 1.5;
    rCmd_OuterShapingAirValve_bar   := mpc_U_Trajectory[1,3] * 0.9;
    rCmd_HighVoltageReference_kV    := mpc_U_Trajectory[1,4];
    rCmd_TurbineBrakingAirValve_bar := 0.0; (* Dynamic Braking Disengaged During Normal Spray *)

ELSE
    (* MPC Inactive / Standby or Safety Hold Fallback *)
    IF (ePackMLCurrentState <> 4) THEN
        (* Idle / Stopped / Standby Setpoints *)
        rCmd_TurbineDriveAirValve_bar   := 0.8;  (* Low Purge Air [bar] *)
        rCmd_TurbineBrakingAirValve_bar := 0.0;
        rCmd_DosingServoPumpSpeed_rpm   := 0.0;  (* Zero Paint Flow *)
        rCmd_InnerShapingAirValve_bar   := 0.5;
        rCmd_OuterShapingAirValve_bar   := 0.5;
        rCmd_HighVoltageReference_kV    := 0.0;  (* HV Grounded / Zero *)
    END_IF;
END_IF;
