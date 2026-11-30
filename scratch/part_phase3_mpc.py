# scratch/part_phase3_mpc.py

def get_phase3():
    return """(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PGD & SLEW LIMITS === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* REFERENCE TRAJECTORY GENERATION ACROSS PREDICTION HORIZON (N = 10 STEPS)                            *)
(* ---------------------------------------------------------------------------------------------------- *)
FOR stepIter := 0 TO N_HORIZON DO
    Ref_Traj[stepIter, 0] := rDynoSpeed_Setpoint;   (* Target Crankshaft Angular Velocity Reference [rpm] *)
    Ref_Traj[stepIter, 1] := 18.50;                  (* Nominal Estimated Engine Viscous Drag Baseline [Nm] *)
    Ref_Traj[stepIter, 2] := 3.80;                   (* Desired Main Gallery Priming / Running Pressure [bar] *)
    Ref_Traj[stepIter, 3] := 0.00;                   (* Desired Shaft Coupling Torsional Deflection Null [mrad] *)
END_FOR;

(* Seed Trajectory: Initialize Horizon Step 0 from Current State Observer Posterior *)
FOR iIter := 0 TO 3 DO
    Mpc_X_Traj[0, iIter] := State_x_Hat[iIter];
END_FOR;

(* Projected Gradient Descent (PGD) Iterative Quadratic Solver (4 Sub-Iterations / Cycle) *)
FOR pgdIter := 0 TO 3 DO
    Cost_State := 0.00;
    Cost_Actuation := 0.00;
    Cost_Terminal := 0.00;

    (* Forward Dynamic Trajectory Rollout over Prediction Horizon N = 10 *)
    FOR stepIter := 0 TO (N_HORIZON - 1) DO
        (* State Transition Evolution: x[k+1] = A * x[k] + B * u[k] *)
        FOR iIter := 0 TO 3 DO
            Mpc_X_Traj[stepIter + 1, iIter] := 0.00;
            FOR jIter := 0 TO 3 DO
                Mpc_X_Traj[stepIter + 1, iIter] := Mpc_X_Traj[stepIter + 1, iIter] + (A_Matrix[iIter, jIter] * Mpc_X_Traj[stepIter, jIter]);
            END_FOR;
            FOR jIter := 0 TO 1 DO
                Mpc_X_Traj[stepIter + 1, iIter] := Mpc_X_Traj[stepIter + 1, iIter] + (B_Matrix[iIter, jIter] * Control_Traj[stepIter, jIter]);
            END_FOR;
        END_FOR;

        (* State Tracking Quadratic Cost Accumulation: (x - r)^T * Q * (x - r) *)
        FOR iIter := 0 TO 3 DO
            rTempDiff := Mpc_X_Traj[stepIter, iIter] - Ref_Traj[stepIter, iIter];
            Cost_State := Cost_State + (rTempDiff * Q_Matrix[iIter, iIter] * rTempDiff);
        END_FOR;

        (* Actuator Slew Rate Quadratic Penalty Accumulation: Delta_u^T * R * Delta_u *)
        IF stepIter = 0 THEN
            rDeltaU := Control_Traj[0, 0] - rDynoTorque_Prev;
        ELSE
            rDeltaU := Control_Traj[stepIter, 0] - Control_Traj[stepIter - 1, 0];
        END_IF;
        Cost_Actuation := Cost_Actuation + (rDeltaU * R_Matrix[0, 0] * rDeltaU);

        (* Control Action Cost Gradient Estimation via Adjoint Formulation *)
        Grad_u[stepIter, 0] := (2.00 * R_Matrix[0, 0] * rDeltaU)
                              + (2.00 * B_Matrix[0, 0] * Q_Matrix[0, 0] * (Mpc_X_Traj[stepIter + 1, 0] - Ref_Traj[stepIter + 1, 0]))
                              + (2.00 * B_Matrix[1, 0] * Q_Matrix[1, 1] * (Mpc_X_Traj[stepIter + 1, 1] - Ref_Traj[stepIter + 1, 1]))
                              + (2.00 * B_Matrix[3, 0] * Q_Matrix[3, 3] * (Mpc_X_Traj[stepIter + 1, 3] - Ref_Traj[stepIter + 1, 3]));

        Grad_u[stepIter, 1] := (2.00 * R_Matrix[1, 1] * (Control_Traj[stepIter, 1] - 3.80))
                              + (2.00 * B_Matrix[2, 1] * Q_Matrix[2, 2] * (Mpc_X_Traj[stepIter + 1, 2] - Ref_Traj[stepIter + 1, 2]));

        (* Gradient Descent Parameter Step Update *)
        Control_Traj[stepIter, 0] := Control_Traj[stepIter, 0] - (rMPC_StepSize * Grad_u[stepIter, 0]);
        Control_Traj[stepIter, 1] := Control_Traj[stepIter, 1] - (rMPC_StepSize * Grad_u[stepIter, 1]);

        (* Box Constraint Projection: Torque Hard Limits [-150.0 Nm, +250.0 Nm] *)
        IF Control_Traj[stepIter, 0] > rMaxTorque_Upper THEN
            Control_Traj[stepIter, 0] := rMaxTorque_Upper;
        ELSIF Control_Traj[stepIter, 0] < rMaxTorque_Lower THEN
            Control_Traj[stepIter, 0] := rMaxTorque_Lower;
        END_IF;

        (* Box Constraint Projection: Lubrication Pump Limits [0.0 bar, 8.0 bar] *)
        IF Control_Traj[stepIter, 1] > rMaxOil_Upper THEN
            Control_Traj[stepIter, 1] := rMaxOil_Upper;
        ELSIF Control_Traj[stepIter, 1] < rMaxOil_Lower THEN
            Control_Traj[stepIter, 1] := rMaxOil_Lower;
        END_IF;

        (* Actuator Slew Rate Dynamic Limiter: |du/dt| <= 1200 Nm/s *)
        IF stepIter = 0 THEN
            rTempDiff := Control_Traj[0, 0] - rDynoTorque_Prev;
            IF rTempDiff > (rMaxTorqueSlew * rScanCycle_Sec) THEN
                Control_Traj[0, 0] := rDynoTorque_Prev + (rMaxTorqueSlew * rScanCycle_Sec);
            ELSIF rTempDiff < (-1.00 * rMaxTorqueSlew * rScanCycle_Sec) THEN
                Control_Traj[0, 0] := rDynoTorque_Prev - (rMaxTorqueSlew * rScanCycle_Sec);
            END_IF;
        END_IF;
    END_FOR;

    (* Terminal Boundary State Quadratic Cost Penalty: (x[N] - r[N])^T * P * (x[N] - r[N]) *)
    FOR iIter := 0 TO 3 DO
        rTempDiff := Mpc_X_Traj[N_HORIZON, iIter] - Ref_Traj[N_HORIZON, iIter];
        Cost_Terminal := Cost_Terminal + (rTempDiff * P_Matrix[iIter, iIter] * rTempDiff);
    END_FOR;

    Cost_Total := Cost_State + Cost_Actuation + Cost_Terminal;
END_FOR;

(* Extract First Optimal Horizon Action for Real-Time Execution *)
rDynoTorque_Command     := Control_Traj[0, 0];
rOilPump_Supply_Command := Control_Traj[0, 1];
rDynoTorque_Prev        := rDynoTorque_Command;
"""
