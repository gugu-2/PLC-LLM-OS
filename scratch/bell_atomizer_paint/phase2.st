(* =================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & LUENBERGER OBSERVER          *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])                                     *)
(* =================================================================================================== *)

(* 1. Assemble Voted Measurement Vector y_meas (m=4) *)
y_meas[1] := rVoted_TurbineSpeed_rpm;      (* Physical Turbine Speed [rpm] *)
y_meas[2] := rVoted_PaintFlow_cc_min;      (* Physical Coriolis Paint Flow [cc/min] *)
y_meas[3] := rVoted_InnerShapingAir_bar;    (* Physical SA1 Shaping Air Pressure [bar] *)
y_meas[4] := rElectrostaticCurrent_uA;     (* Space Corona Discharge Leakage Current [uA] *)

(* 2. Assemble Current Control Input Vector u_curr (p=4) *)
(* Input 1: Proportional Drive Air Pressure [bar] *)
mpc_U_Trajectory[1,1] := rCmd_TurbineDriveAirValve_bar;
(* Input 2: Servo Dosing Gear Pump Speed [rpm] *)
mpc_U_Trajectory[1,2] := rCmd_DosingServoPumpSpeed_rpm;
(* Input 3: Shaping Air Core/Vortex Ratio Pressure [bar] *)
IF rCmd_OuterShapingAirValve_bar > 0.1 THEN
    mpc_U_Trajectory[1,3] := rCmd_InnerShapingAirValve_bar / rCmd_OuterShapingAirValve_bar;
ELSE
    mpc_U_Trajectory[1,3] := rCmd_InnerShapingAirValve_bar;
END_IF;
(* Input 4: 90kV Cascade Negative Potential Setpoint [-kV] *)
mpc_U_Trajectory[1,4] := rCmd_HighVoltageReference_kV;

(* 3. Compute Predicted Measurement y_hat = C * x_hat + D * u *)
y_hat[1] := cMat_C[1,1] * x_hat[1] + cMat_C[1,2] * x_hat[2] + cMat_C[1,3] * x_hat[3] + cMat_C[1,4] * x_hat[4] + cMat_C[1,5] * x_hat[5] + cMat_C[1,6] * x_hat[6] + cMat_C[1,7] * x_hat[7] + cMat_C[1,8] * x_hat[8] + dMat_D[1,1] * mpc_U_Trajectory[1,1] + dMat_D[1,2] * mpc_U_Trajectory[1,2] + dMat_D[1,3] * mpc_U_Trajectory[1,3] + dMat_D[1,4] * mpc_U_Trajectory[1,4];
y_hat[2] := cMat_C[2,1] * x_hat[1] + cMat_C[2,2] * x_hat[2] + cMat_C[2,3] * x_hat[3] + cMat_C[2,4] * x_hat[4] + cMat_C[2,5] * x_hat[5] + cMat_C[2,6] * x_hat[6] + cMat_C[2,7] * x_hat[7] + cMat_C[2,8] * x_hat[8] + dMat_D[2,1] * mpc_U_Trajectory[1,1] + dMat_D[2,2] * mpc_U_Trajectory[1,2] + dMat_D[2,3] * mpc_U_Trajectory[1,3] + dMat_D[2,4] * mpc_U_Trajectory[1,4];
y_hat[3] := cMat_C[3,1] * x_hat[1] + cMat_C[3,2] * x_hat[2] + cMat_C[3,3] * x_hat[3] + cMat_C[3,4] * x_hat[4] + cMat_C[3,5] * x_hat[5] + cMat_C[3,6] * x_hat[6] + cMat_C[3,7] * x_hat[7] + cMat_C[3,8] * x_hat[8] + dMat_D[3,1] * mpc_U_Trajectory[1,1] + dMat_D[3,2] * mpc_U_Trajectory[1,2] + dMat_D[3,3] * mpc_U_Trajectory[1,3] + dMat_D[3,4] * mpc_U_Trajectory[1,4];
y_hat[4] := cMat_C[4,1] * x_hat[1] + cMat_C[4,2] * x_hat[2] + cMat_C[4,3] * x_hat[3] + cMat_C[4,4] * x_hat[4] + cMat_C[4,5] * x_hat[5] + cMat_C[4,6] * x_hat[6] + cMat_C[4,7] * x_hat[7] + cMat_C[4,8] * x_hat[8] + dMat_D[4,1] * mpc_U_Trajectory[1,1] + dMat_D[4,2] * mpc_U_Trajectory[1,2] + dMat_D[4,3] * mpc_U_Trajectory[1,3] + dMat_D[4,4] * mpc_U_Trajectory[1,4];

(* 4. Compute Observer Innovation Residual y_innov = y_meas - y_hat *)
y_innov[1] := y_meas[1] - y_hat[1];
y_innov[2] := y_meas[2] - y_hat[2];
y_innov[3] := y_meas[3] - y_hat[3];
y_innov[4] := y_meas[4] - y_hat[4];

(* 5. Full First-Principles State Propagation with Explicit Unrolled Arithmetic: *)
(*    x_hat_next[i] = Sum_j(A[i,j]*x_hat[j]) + Sum_k(B[i,k]*u[k]) + Sum_m(L[i,m]*y_innov[m]) *)
(* State 1: Turbine Spindle Speed [rpm] *)
x_hat_next[1] := (aMat_A[1,1] * x_hat[1] + aMat_A[1,2] * x_hat[2] + aMat_A[1,3] * x_hat[3] + aMat_A[1,4] * x_hat[4] + aMat_A[1,5] * x_hat[5] + aMat_A[1,6] * x_hat[6] + aMat_A[1,7] * x_hat[7] + aMat_A[1,8] * x_hat[8])
                + (bMat_B[1,1] * mpc_U_Trajectory[1,1] + bMat_B[1,2] * mpc_U_Trajectory[1,2] + bMat_B[1,3] * mpc_U_Trajectory[1,3] + bMat_B[1,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[1,1] * y_innov[1] + lMat_L[1,2] * y_innov[2] + lMat_L[1,3] * y_innov[3] + lMat_L[1,4] * y_innov[4]);

(* State 2: Bell Cup Liquid Film Couette-Poiseuille Thickness [um] *)
x_hat_next[2] := (aMat_A[2,1] * x_hat[1] + aMat_A[2,2] * x_hat[2] + aMat_A[2,3] * x_hat[3] + aMat_A[2,4] * x_hat[4] + aMat_A[2,5] * x_hat[5] + aMat_A[2,6] * x_hat[6] + aMat_A[2,7] * x_hat[7] + aMat_A[2,8] * x_hat[8])
                + (bMat_B[2,1] * mpc_U_Trajectory[1,1] + bMat_B[2,2] * mpc_U_Trajectory[1,2] + bMat_B[2,3] * mpc_U_Trajectory[1,3] + bMat_B[2,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[2,1] * y_innov[1] + lMat_L[2,2] * y_innov[2] + lMat_L[2,3] * y_innov[3] + lMat_L[2,4] * y_innov[4]);

(* State 3: Aerosol Sauter Mean Droplet Diameter D32 [um] *)
x_hat_next[3] := (aMat_A[3,1] * x_hat[1] + aMat_A[3,2] * x_hat[2] + aMat_A[3,3] * x_hat[3] + aMat_A[3,4] * x_hat[4] + aMat_A[3,5] * x_hat[5] + aMat_A[3,6] * x_hat[6] + aMat_A[3,7] * x_hat[7] + aMat_A[3,8] * x_hat[8])
                + (bMat_B[3,1] * mpc_U_Trajectory[1,1] + bMat_B[3,2] * mpc_U_Trajectory[1,2] + bMat_B[3,3] * mpc_U_Trajectory[1,3] + bMat_B[3,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[3,1] * y_innov[1] + lMat_L[3,2] * y_innov[2] + lMat_L[3,3] * y_innov[3] + lMat_L[3,4] * y_innov[4]);

(* State 4: Dynamic Coriolis Paint Mass Flow Rate [cc/min] *)
x_hat_next[4] := (aMat_A[4,1] * x_hat[1] + aMat_A[4,2] * x_hat[2] + aMat_A[4,3] * x_hat[3] + aMat_A[4,4] * x_hat[4] + aMat_A[4,5] * x_hat[5] + aMat_A[4,6] * x_hat[6] + aMat_A[4,7] * x_hat[7] + aMat_A[4,8] * x_hat[8])
                + (bMat_B[4,1] * mpc_U_Trajectory[1,1] + bMat_B[4,2] * mpc_U_Trajectory[1,2] + bMat_B[4,3] * mpc_U_Trajectory[1,3] + bMat_B[4,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[4,1] * y_innov[1] + lMat_L[4,2] * y_innov[2] + lMat_L[4,3] * y_innov[3] + lMat_L[4,4] * y_innov[4]);

(* State 5: Atomizer Bell Fluid Delivery Tip Pressure [bar] *)
x_hat_next[5] := (aMat_A[5,1] * x_hat[1] + aMat_A[5,2] * x_hat[2] + aMat_A[5,3] * x_hat[3] + aMat_A[5,4] * x_hat[4] + aMat_A[5,5] * x_hat[5] + aMat_A[5,6] * x_hat[6] + aMat_A[5,7] * x_hat[7] + aMat_A[5,8] * x_hat[8])
                + (bMat_B[5,1] * mpc_U_Trajectory[1,1] + bMat_B[5,2] * mpc_U_Trajectory[1,2] + bMat_B[5,3] * mpc_U_Trajectory[1,3] + bMat_B[5,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[5,1] * y_innov[1] + lMat_L[5,2] * y_innov[2] + lMat_L[5,3] * y_innov[3] + lMat_L[5,4] * y_innov[4]);

(* State 6: Eco-Shaping Air Inner Vortex Velocity [m/s] *)
x_hat_next[6] := (aMat_A[6,1] * x_hat[1] + aMat_A[6,2] * x_hat[2] + aMat_A[6,3] * x_hat[3] + aMat_A[6,4] * x_hat[4] + aMat_A[6,5] * x_hat[5] + aMat_A[6,6] * x_hat[6] + aMat_A[6,7] * x_hat[7] + aMat_A[6,8] * x_hat[8])
                + (bMat_B[6,1] * mpc_U_Trajectory[1,1] + bMat_B[6,2] * mpc_U_Trajectory[1,2] + bMat_B[6,3] * mpc_U_Trajectory[1,3] + bMat_B[6,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[6,1] * y_innov[1] + lMat_L[6,2] * y_innov[2] + lMat_L[6,3] * y_innov[3] + lMat_L[6,4] * y_innov[4]);

(* State 7: Electrostatic Space Charge Drift Potential Gradient [kV/cm] *)
x_hat_next[7] := (aMat_A[7,1] * x_hat[1] + aMat_A[7,2] * x_hat[2] + aMat_A[7,3] * x_hat[3] + aMat_A[7,4] * x_hat[4] + aMat_A[7,5] * x_hat[5] + aMat_A[7,6] * x_hat[6] + aMat_A[7,7] * x_hat[7] + aMat_A[7,8] * x_hat[8])
                + (bMat_B[7,1] * mpc_U_Trajectory[1,1] + bMat_B[7,2] * mpc_U_Trajectory[1,2] + bMat_B[7,3] * mpc_U_Trajectory[1,3] + bMat_B[7,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[7,1] * y_innov[1] + lMat_L[7,2] * y_innov[2] + lMat_L[7,3] * y_innov[3] + lMat_L[7,4] * y_innov[4]);

(* State 8: Automotive Body Panel Deposited Wet Film Thickness [um] *)
x_hat_next[8] := (aMat_A[8,1] * x_hat[1] + aMat_A[8,2] * x_hat[2] + aMat_A[8,3] * x_hat[3] + aMat_A[8,4] * x_hat[4] + aMat_A[8,5] * x_hat[5] + aMat_A[8,6] * x_hat[6] + aMat_A[8,7] * x_hat[7] + aMat_A[8,8] * x_hat[8])
                + (bMat_B[8,1] * mpc_U_Trajectory[1,1] + bMat_B[8,2] * mpc_U_Trajectory[1,2] + bMat_B[8,3] * mpc_U_Trajectory[1,3] + bMat_B[8,4] * mpc_U_Trajectory[1,4])
                + (lMat_L[8,1] * y_innov[1] + lMat_L[8,2] * y_innov[2] + lMat_L[8,3] * y_innov[3] + lMat_L[8,4] * y_innov[4]);

(* 6. Physical Conservation Law Bounding & Saturation Clamping *)
IF x_hat_next[1] < 0.0 THEN
    x_hat[1] := 0.0; (* Clamp Minimum Safe Physical Limit: Spindle Speed [rpm] *)
ELSIF x_hat_next[1] > 75000.0 THEN
    x_hat[1] := 75000.0; (* Clamp Maximum Physical Limit: Spindle Speed [rpm] *)
ELSE
    x_hat[1] := x_hat_next[1];
END_IF;
IF x_hat_next[2] < 0.1 THEN
    x_hat[2] := 0.1; (* Clamp Minimum Safe Physical Limit: Cup Liquid Film Thickness [um] *)
ELSIF x_hat_next[2] > 150.0 THEN
    x_hat[2] := 150.0; (* Clamp Maximum Physical Limit: Cup Liquid Film Thickness [um] *)
ELSE
    x_hat[2] := x_hat_next[2];
END_IF;
IF x_hat_next[3] < 5.0 THEN
    x_hat[3] := 5.0; (* Clamp Minimum Safe Physical Limit: Sauter Droplet Diameter D32 [um] *)
ELSIF x_hat_next[3] > 80.0 THEN
    x_hat[3] := 80.0; (* Clamp Maximum Physical Limit: Sauter Droplet Diameter D32 [um] *)
ELSE
    x_hat[3] := x_hat_next[3];
END_IF;
IF x_hat_next[4] < 0.0 THEN
    x_hat[4] := 0.0; (* Clamp Minimum Safe Physical Limit: Paint Flow Rate [cc/min] *)
ELSIF x_hat_next[4] > 600.0 THEN
    x_hat[4] := 600.0; (* Clamp Maximum Physical Limit: Paint Flow Rate [cc/min] *)
ELSE
    x_hat[4] := x_hat_next[4];
END_IF;
IF x_hat_next[5] < 0.0 THEN
    x_hat[5] := 0.0; (* Clamp Minimum Safe Physical Limit: Fluid Tip Pressure [bar] *)
ELSIF x_hat_next[5] > 10.0 THEN
    x_hat[5] := 10.0; (* Clamp Maximum Physical Limit: Fluid Tip Pressure [bar] *)
ELSE
    x_hat[5] := x_hat_next[5];
END_IF;
IF x_hat_next[6] < 0.0 THEN
    x_hat[6] := 0.0; (* Clamp Minimum Safe Physical Limit: Vortex Velocity [m/s] *)
ELSIF x_hat_next[6] > 35.0 THEN
    x_hat[6] := 35.0; (* Clamp Maximum Physical Limit: Vortex Velocity [m/s] *)
ELSE
    x_hat[6] := x_hat_next[6];
END_IF;
IF x_hat_next[7] < 0.0 THEN
    x_hat[7] := 0.0; (* Clamp Minimum Safe Physical Limit: Electrostatic Drift Field [kV/cm] *)
ELSIF x_hat_next[7] > 8.0 THEN
    x_hat[7] := 8.0; (* Clamp Maximum Physical Limit: Electrostatic Drift Field [kV/cm] *)
ELSE
    x_hat[7] := x_hat_next[7];
END_IF;
IF x_hat_next[8] < 0.0 THEN
    x_hat[8] := 0.0; (* Clamp Minimum Safe Physical Limit: Panel Wet Film Thickness [um] *)
ELSIF x_hat_next[8] > 80.0 THEN
    x_hat[8] := 80.0; (* Clamp Maximum Physical Limit: Panel Wet Film Thickness [um] *)
ELSE
    x_hat[8] := x_hat_next[8];
END_IF;

(* 7. Update Cyber-Physical Observation Telemetry Outputs *)
rEst_FilmThickness_um := x_hat[2];
rEst_SauterMeanDiameter_um := x_hat[3];
rEst_WetFilmThickness_um := x_hat[8];

(* First-Principles Transfer Efficiency Calculation: *)
(* Function of Electrostatic Potential, Droplet Inertia (Stokes Number) & Air Downdraft *)
IF rRobotTcpSpeed_mm_s > 10.0 AND rPaintDensity_kg_m3 > 500.0 THEN
    rEst_TransferEfficiency_Pct := 65.0 
        + (ABS(rHighVoltageFeedback_kV) * 0.28)
        - (rVoted_BoothDowndraft_m_s * 8.5)
        - (x_hat[3] * 0.12)
        + (rTargetPanelDistance_mm * 0.02);
    IF rEst_TransferEfficiency_Pct > 96.5 THEN
        rEst_TransferEfficiency_Pct := 96.5;
    ELSIF rEst_TransferEfficiency_Pct < 45.0 THEN
        rEst_TransferEfficiency_Pct := 45.0;
    END_IF;
ELSE
    rEst_TransferEfficiency_Pct := 0.0;
END_IF;
