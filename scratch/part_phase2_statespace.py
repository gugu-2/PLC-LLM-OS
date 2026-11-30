# scratch/part_phase2_statespace.py

def get_phase2():
    return """(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k]) === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* CONTROL INPUT VECTOR ASSIGNMENT & ACTUATION PRECONDITIONING                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
Input_u[0] := rDynoTorque_Command;       (* Dynamometer Inverter Electromagnetic Torque Command [Nm] *)
Input_u[1] := rOilPump_Supply_Command;   (* Auxiliary Conditioning Skid Pump Target Delivery Pressure [bar] *)

(* Discrete State-Space Model Look-Ahead Prior State Propagation: x_pred[k+1] = A * x_hat[k] + B * u[k] *)
FOR iIter := 0 TO 3 DO
    State_x_Next[iIter] := 0.00;
    FOR jIter := 0 TO 3 DO
        State_x_Next[iIter] := State_x_Next[iIter] + (A_Matrix[iIter, jIter] * State_x_Hat[jIter]);
    END_FOR;
    FOR jIter := 0 TO 1 DO
        State_x_Next[iIter] := State_x_Next[iIter] + (B_Matrix[iIter, jIter] * Input_u[jIter]);
    END_FOR;
END_FOR;

(* Modeled Sensor Output Vector Calculation: y_model[k] = C * x_pred[k+1] + D * u[k] *)
FOR iIter := 0 TO 3 DO
    Output_y[iIter] := 0.00;
    FOR jIter := 0 TO 3 DO
        Output_y[iIter] := Output_y[iIter] + (C_Matrix[iIter, jIter] * State_x_Next[jIter]);
    END_FOR;
    FOR jIter := 0 TO 1 DO
        Output_y[iIter] := Output_y[iIter] + (D_Matrix[iIter, jIter] * Input_u[jIter]);
    END_FOR;
END_FOR;

(* Innovation Residual Measurement Error Vector: e[k] = y_meas[k] - y_model[k] *)
Observer_Error[0] := rDynoSpeed_Feedback - Output_y[0];     (* Speed Measurement Discrepancy Innovation [rpm] *)
Observer_Error[1] := rDynoTorque_Feedback - Output_y[1];    (* Torque Flange Measurement Discrepancy Innovation [Nm] *)
Observer_Error[2] := rVoted_OilPressure - Output_y[2];      (* 2oo3 Gallery Pressure Innovation Error [bar] *)
Observer_Error[3] := 0.00 - Output_y[3];                    (* Coupling Twist Nominal Centerline Null Reference Error [mrad] *)

(* Kalman Filter State Posterior Correction: x_hat[k+1] = x_pred[k+1] + L * e[k] *)
FOR iIter := 0 TO 3 DO
    rTempLReal := 0.00;
    FOR jIter := 0 TO 3 DO
        rTempLReal := rTempLReal + (Kalman_L[iIter, jIter] * Observer_Error[jIter]);
    END_FOR;
    State_x_Hat[iIter] := State_x_Next[iIter] + rTempLReal;
    State_x[iIter]     := State_x_Hat[iIter];
END_FOR;

(* Dynamic Physical Quality Metrics Derived from Estimated Internal States *)
rEvaluated_DynamicFriction := State_x[1]; (* Current Estimated Motoring Reaction Drag Torque [Nm] *)
"""
