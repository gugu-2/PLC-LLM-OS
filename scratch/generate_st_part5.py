# Part 5: Phase 3 (MPC Optimization with PGD)
PART_5_PHASE3 = """(*
========================================================================================================================
PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD) & SLEW LIMITS
========================================================================================================================
*)
(* --- SUB-PHASE 3A: DYNAMIC REFERENCE TRAJECTORY SYNTHESIS BASED ON ACTIVE FSM STAGE --- *)
IF (eCurrentState = STATE_HYBRID_LASER_PULSE) THEN
    (* Hybrid Blue/NIR Laser Welding Phase: Active Thermal Stabilization & Penetration Depth Tracking *)
    aReferenceX[1] := 0.0; (* Zero indexer angular drift [mrad] *)
    aReferenceX[2] := 0.0; (* Zero optical focus offset [um] *)
    aReferenceX[3] := 1550.0; (* Stable molten copper puddle temperature setpoint [deg C] *)
    aReferenceX[4] := 850.0; (* Target copper weld nugget penetration depth [um] *)
ELSIF (eCurrentState = STATE_LASER_ENAMEL_STRIP) THEN
    (* Insulation Enamel Stripping Phase: Moderate Heating to Polyimide Vaporization (450 deg C), Zero Melt *)
    aReferenceX[1] := 0.0;
    aReferenceX[2] := 0.0;
    aReferenceX[3] := 450.0; (* Enamel pyrolysis temperature [deg C] *)
    aReferenceX[4] := 0.0; (* Strict zero copper base melting [um] *)
ELSIF (eCurrentState = STATE_MELT_POOL_FREEZE) THEN
    (* Solidification Phase: Controlled Decay Below Solidus (1,085 deg C) to Prevent Hot Tearing *)
    aReferenceX[1] := 0.0;
    aReferenceX[2] := 0.0;
    aReferenceX[3] := 950.0; (* Solidus freeze temperature target [deg C] *)
    aReferenceX[4] := 850.0; (* Preserve achieved fusion depth [um] *)
ELSE
    (* Quiescent / Positioning States: Standby Thermal Baseline at Ambient *)
    aReferenceX[1] := 0.0;
    aReferenceX[2] := 0.0;
    aReferenceX[3] := 20.0;
    aReferenceX[4] := 0.0;
END_IF;

(* Initialize Forward Prediction Root with Instantaneous State Estimation *)
aPredX[1, 1] := aStateX[1];
aPredX[1, 2] := aStateX[2];
aPredX[1, 3] := aStateX[3];
aPredX[1, 4] := aStateX[4];

(* --- SUB-PHASE 3B: MULTI-STEP PROJECTED GRADIENT DESCENT (PGD) RECURSIVE OPTIMIZATION --- *)
(* Execute 2 Complete PGD Iteration Passes per 1.0 [ms] PLC Task Scan for Deterministic Bounded Execution *)
FOR idx_iter := 1 TO 2 DO
    (* 1. Forward Trajectory Simulation Across Prediction Horizon Np = 5 *)
    FOR idx_k := 1 TO 4 DO
        (* Map Control Horizon Nc = 3 with Zero-Order Hold for Steps k > Nc *)
        IF (idx_k = 1) THEN
            idx_j := 1;
        ELSIF (idx_k = 2) THEN
            idx_j := 2;
        ELSE
            idx_j := 3;
        END_IF;

        (* Unrolled State Prediction Propagation: x_pred[k+1] = A_d * x_pred[k] + B_d * u_pred[j] *)
        aPredX[idx_k + 1, 1] := (matA[1, 1] * aPredX[idx_k, 1]) + (matA[1, 2] * aPredX[idx_k, 2]) + (matA[1, 3] * aPredX[idx_k, 3]) + (matA[1, 4] * aPredX[idx_k, 4])
                              + (matB[1, 1] * aPredU[idx_j, 1]) + (matB[1, 2] * aPredU[idx_j, 2]) + (matB[1, 3] * aPredU[idx_j, 3]) + (matB[1, 4] * aPredU[idx_j, 4]);

        aPredX[idx_k + 1, 2] := (matA[2, 1] * aPredX[idx_k, 1]) + (matA[2, 2] * aPredX[idx_k, 2]) + (matA[2, 3] * aPredX[idx_k, 3]) + (matA[2, 4] * aPredX[idx_k, 4])
                              + (matB[2, 1] * aPredU[idx_j, 1]) + (matB[2, 2] * aPredU[idx_j, 2]) + (matB[2, 3] * aPredU[idx_j, 3]) + (matB[2, 4] * aPredU[idx_j, 4]);

        aPredX[idx_k + 1, 3] := (matA[3, 1] * aPredX[idx_k, 1]) + (matA[3, 2] * aPredX[idx_k, 2]) + (matA[3, 3] * aPredX[idx_k, 3]) + (matA[3, 4] * aPredX[idx_k, 4])
                              + (matB[3, 1] * aPredU[idx_j, 1]) + (matB[3, 2] * aPredU[idx_j, 2]) + (matB[3, 3] * aPredU[idx_j, 3]) + (matB[3, 4] * aPredU[idx_j, 4]);

        aPredX[idx_k + 1, 4] := (matA[4, 1] * aPredX[idx_k, 1]) + (matA[4, 2] * aPredX[idx_k, 2]) + (matA[4, 3] * aPredX[idx_k, 3]) + (matA[4, 4] * aPredX[idx_k, 4])
                              + (matB[4, 1] * aPredU[idx_j, 1]) + (matB[4, 2] * aPredU[idx_j, 2]) + (matB[4, 3] * aPredU[idx_j, 3]) + (matB[4, 4] * aPredU[idx_j, 4]);
    END_FOR;

    (* 2. Cumulative Objective Cost Evaluation J(u) *)
    rCostState := 0.0;
    rCostInput := 0.0;
    rCostTerminal := 0.0;

    (* State Tracking Error Quadratic Cost Summation across Horizon *)
    FOR idx_k := 1 TO 5 DO
        rCostState := rCostState + (matQ[1, 1] * (aPredX[idx_k, 1] - aReferenceX[1]) * (aPredX[idx_k, 1] - aReferenceX[1]))
                                + (matQ[2, 2] * (aPredX[idx_k, 2] - aReferenceX[2]) * (aPredX[idx_k, 2] - aReferenceX[2]))
                                + (matQ[3, 3] * (aPredX[idx_k, 3] - aReferenceX[3]) * (aPredX[idx_k, 3] - aReferenceX[3]))
                                + (matQ[4, 4] * (aPredX[idx_k, 4] - aReferenceX[4]) * (aPredX[idx_k, 4] - aReferenceX[4]));
    END_FOR;

    (* Actuator Slew Rate Increment Cost Summation *)
    FOR idx_j := 1 TO 3 DO
        IF (idx_j = 1) THEN
            aPredDeltaU[1, 1] := aPredU[1, 1] - aInputU_Prev[1];
            aPredDeltaU[1, 2] := aPredU[1, 2] - aInputU_Prev[2];
            aPredDeltaU[1, 3] := aPredU[1, 3] - aInputU_Prev[3];
            aPredDeltaU[1, 4] := aPredU[1, 4] - aInputU_Prev[4];
        ELSE
            aPredDeltaU[idx_j, 1] := aPredU[idx_j, 1] - aPredU[idx_j - 1, 1];
            aPredDeltaU[idx_j, 2] := aPredU[idx_j, 2] - aPredU[idx_j - 1, 2];
            aPredDeltaU[idx_j, 3] := aPredU[idx_j, 3] - aPredU[idx_j - 1, 3];
            aPredDeltaU[idx_j, 4] := aPredU[idx_j, 4] - aPredU[idx_j - 1, 4];
        END_IF;

        rCostInput := rCostInput + (matR[1, 1] * aPredDeltaU[idx_j, 1] * aPredDeltaU[idx_j, 1])
                                 + (matR[2, 2] * aPredDeltaU[idx_j, 2] * aPredDeltaU[idx_j, 2])
                                 + (matR[3, 3] * aPredDeltaU[idx_j, 3] * aPredDeltaU[idx_j, 3])
                                 + (matR[4, 4] * aPredDeltaU[idx_j, 4] * aPredDeltaU[idx_j, 4]);
    END_FOR;

    (* Terminal State Penalty Cost at Step Np = 5 *)
    rCostTerminal := (matP_Terminal[1, 1] * (aPredX[5, 1] - aReferenceX[1]) * (aPredX[5, 1] - aReferenceX[1]))
                   + (matP_Terminal[2, 2] * (aPredX[5, 2] - aReferenceX[2]) * (aPredX[5, 2] - aReferenceX[2]))
                   + (matP_Terminal[3, 3] * (aPredX[5, 3] - aReferenceX[3]) * (aPredX[5, 3] - aReferenceX[3]))
                   + (matP_Terminal[4, 4] * (aPredX[5, 4] - aReferenceX[4]) * (aPredX[5, 4] - aReferenceX[4]));

    rCostTotal := rCostState + rCostInput + rCostTerminal;

    (* 3. Analytical Cost Gradient Computation dJ/du across Control Horizon Nc = 3 *)
    FOR idx_j := 1 TO 3 DO
        (* State Error Gradient Coupling via B_d Transpose *)
        aGradU[idx_j, 1] := 2.0 * ((matB[1, 1] * matQ[1, 1] * (aPredX[idx_j + 1, 1] - aReferenceX[1]))
                                 + (matB[2, 1] * matQ[2, 2] * (aPredX[idx_j + 1, 2] - aReferenceX[2]))
                                 + (matB[3, 1] * matQ[3, 3] * (aPredX[idx_j + 1, 3] - aReferenceX[3]))
                                 + (matB[4, 1] * matQ[4, 4] * (aPredX[idx_j + 1, 4] - aReferenceX[4])))
                          + (2.0 * matR[1, 1] * aPredDeltaU[idx_j, 1]);

        aGradU[idx_j, 2] := 2.0 * ((matB[1, 2] * matQ[1, 1] * (aPredX[idx_j + 1, 1] - aReferenceX[1]))
                                 + (matB[2, 2] * matQ[2, 2] * (aPredX[idx_j + 1, 2] - aReferenceX[2]))
                                 + (matB[3, 2] * matQ[3, 3] * (aPredX[idx_j + 1, 3] - aReferenceX[3]))
                                 + (matB[4, 2] * matQ[4, 4] * (aPredX[idx_j + 1, 4] - aReferenceX[4])))
                          + (2.0 * matR[2, 2] * aPredDeltaU[idx_j, 2]);

        aGradU[idx_j, 3] := 2.0 * ((matB[1, 3] * matQ[1, 1] * (aPredX[idx_j + 1, 1] - aReferenceX[1]))
                                 + (matB[2, 3] * matQ[2, 2] * (aPredX[idx_j + 1, 2] - aReferenceX[2]))
                                 + (matB[3, 3] * matQ[3, 3] * (aPredX[idx_j + 1, 3] - aReferenceX[3]))
                                 + (matB[4, 3] * matQ[4, 4] * (aPredX[idx_j + 1, 4] - aReferenceX[4])))
                          + (2.0 * matR[3, 3] * aPredDeltaU[idx_j, 3]);

        aGradU[idx_j, 4] := 2.0 * ((matB[1, 4] * matQ[1, 1] * (aPredX[idx_j + 1, 1] - aReferenceX[1]))
                                 + (matB[2, 4] * matQ[2, 2] * (aPredX[idx_j + 1, 2] - aReferenceX[2]))
                                 + (matB[3, 4] * matQ[3, 3] * (aPredX[idx_j + 1, 3] - aReferenceX[3]))
                                 + (matB[4, 4] * matQ[4, 4] * (aPredX[idx_j + 1, 4] - aReferenceX[4])))
                          + (2.0 * matR[4, 4] * aPredDeltaU[idx_j, 4]);

        (* 4. Gradient Descent Update Step: u_new = u_old - alpha * grad *)
        aPredU[idx_j, 1] := aPredU[idx_j, 1] - (rAlphaPGD * aGradU[idx_j, 1]);
        aPredU[idx_j, 2] := aPredU[idx_j, 2] - (rAlphaPGD * aGradU[idx_j, 2]);
        aPredU[idx_j, 3] := aPredU[idx_j, 3] - (rAlphaPGD * aGradU[idx_j, 3]);
        aPredU[idx_j, 4] := aPredU[idx_j, 4] - (rAlphaPGD * aGradU[idx_j, 4]);

        (* 5. Actuator Slew Rate Projection Clamping *)
        IF (idx_j = 1) THEN
            rTempScalarA := aInputU_Prev[1];
            rTempScalarB := aInputU_Prev[2];
            rTempScalarC := aInputU_Prev[3];
            rTempScalarD := aInputU_Prev[4];
        ELSE
            rTempScalarA := aPredU[idx_j - 1, 1];
            rTempScalarB := aPredU[idx_j - 1, 2];
            rTempScalarC := aPredU[idx_j - 1, 3];
            rTempScalarD := aPredU[idx_j - 1, 4];
        END_IF;

        (* Slew Clamp u[1] (Blue Laser Power) *)
        IF ((aPredU[idx_j, 1] - rTempScalarA) > rBluePowerSlewMax_W_ms) THEN
            aPredU[idx_j, 1] := rTempScalarA + rBluePowerSlewMax_W_ms;
        ELSIF ((aPredU[idx_j, 1] - rTempScalarA) < (-1.0 * rBluePowerSlewMax_W_ms)) THEN
            aPredU[idx_j, 1] := rTempScalarA - rBluePowerSlewMax_W_ms;
        END_IF;

        (* Slew Clamp u[2] (NIR Fiber Laser Power) *)
        IF ((aPredU[idx_j, 2] - rTempScalarB) > rIRPowerSlewMax_W_ms) THEN
            aPredU[idx_j, 2] := rTempScalarB + rIRPowerSlewMax_W_ms;
        ELSIF ((aPredU[idx_j, 2] - rTempScalarB) < (-1.0 * rIRPowerSlewMax_W_ms)) THEN
            aPredU[idx_j, 2] := rTempScalarB - rIRPowerSlewMax_W_ms;
        END_IF;

        (* Slew Clamp u[3] (Dynamic Z-Focus Velocity) *)
        IF ((aPredU[idx_j, 3] - rTempScalarC) > rZFocusVelSlewMax_um_s) THEN
            aPredU[idx_j, 3] := rTempScalarC + rZFocusVelSlewMax_um_s;
        ELSIF ((aPredU[idx_j, 3] - rTempScalarC) < (-1.0 * rZFocusVelSlewMax_um_s)) THEN
            aPredU[idx_j, 3] := rTempScalarC - rZFocusVelSlewMax_um_s;
        END_IF;

        (* Slew Clamp u[4] (Direct-Drive Table Torque / Accel) *)
        IF ((aPredU[idx_j, 4] - rTempScalarD) > rIndexerAccelSlewMax_mrad_s2) THEN
            aPredU[idx_j, 4] := rTempScalarD + rIndexerAccelSlewMax_mrad_s2;
        ELSIF ((aPredU[idx_j, 4] - rTempScalarD) < (-1.0 * rIndexerAccelSlewMax_mrad_s2)) THEN
            aPredU[idx_j, 4] := rTempScalarD - rIndexerAccelSlewMax_mrad_s2;
        END_IF;

        (* 6. Hard Actuator Box Constraint Projections *)
        IF (aPredU[idx_j, 1] < rBluePowerMin_W) THEN aPredU[idx_j, 1] := rBluePowerMin_W; END_IF;
        IF (aPredU[idx_j, 1] > rBluePowerMax_W) THEN aPredU[idx_j, 1] := rBluePowerMax_W; END_IF;

        IF (aPredU[idx_j, 2] < rIRPowerMin_W) THEN aPredU[idx_j, 2] := rIRPowerMin_W; END_IF;
        IF (aPredU[idx_j, 2] > rIRPowerMax_W) THEN aPredU[idx_j, 2] := rIRPowerMax_W; END_IF;

        IF (aPredU[idx_j, 3] < rZFocusOffsetMin_um) THEN aPredU[idx_j, 3] := rZFocusOffsetMin_um; END_IF;
        IF (aPredU[idx_j, 3] > rZFocusOffsetMax_um) THEN aPredU[idx_j, 3] := rZFocusOffsetMax_um; END_IF;

        IF (aPredU[idx_j, 4] < rIndexerAccelMin_mrad_s2) THEN aPredU[idx_j, 4] := rIndexerAccelMin_mrad_s2; END_IF;
        IF (aPredU[idx_j, 4] > rIndexerAccelMax_mrad_s2) THEN aPredU[idx_j, 4] := rIndexerAccelMax_mrad_s2; END_IF;
    END_FOR;
END_FOR;

(* --- SUB-PHASE 3C: RECEDING HORIZON FIRST CONTROL ACTION EXTRACTION & ACTUATION --- *)
(* In Receding Horizon Strategy, only the first control vector u*(k) = aPredU[1, :] is injected into the plant *)
IF (eCurrentState = STATE_HYBRID_LASER_PULSE) THEN
    aInputU[1] := aPredU[1, 1];
    aInputU[2] := aPredU[1, 2];
    aInputU[3] := aPredU[1, 3];
    aInputU[4] := aPredU[1, 4];
ELSIF (eCurrentState = STATE_LASER_ENAMEL_STRIP) THEN
    (* Modulate pulsed stripping laser power (blue diode pre-heat at 150 W) *)
    aInputU[1] := 150.0;
    aInputU[2] := 0.0;
    aInputU[3] := aPredU[1, 3];
    aInputU[4] := 0.0;
ELSIF (eCurrentState = STATE_MELT_POOL_FREEZE) THEN
    (* Power decay ramp down under MPC control *)
    aInputU[1] := aPredU[1, 1] * 0.45;
    aInputU[2] := aPredU[1, 2] * 0.20;
    aInputU[3] := 0.0;
    aInputU[4] := 0.0;
ELSE
    aInputU[1] := 0.0;
    aInputU[2] := 0.0;
    aInputU[3] := 0.0;
    aInputU[4] := 0.0;
END_IF;

(* Track Actuation Rates and Commit Previous Input Vector *)
aDeltaU[1] := aInputU[1] - aInputU_Prev[1];
aDeltaU[2] := aInputU[2] - aInputU_Prev[2];
aDeltaU[3] := aInputU[3] - aInputU_Prev[3];
aDeltaU[4] := aInputU[4] - aInputU_Prev[4];

aInputU_Prev[1] := aInputU[1];
aInputU_Prev[2] := aInputU[2];
aInputU_Prev[3] := aInputU[3];
aInputU_Prev[4] := aInputU[4];
"""

print("Part 5 defined, length:", len(PART_5_PHASE3))
