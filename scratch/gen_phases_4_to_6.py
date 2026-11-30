# scratch/gen_phases_4_to_6.py
# Lumina Elite Synthetic Data Architect (V7 Max-Persona)
# Domain: Plastics & Polymers Processing / 5-Layer Barrier Cast Film Line with 64-Zone Die Bolt Control
# Phases 4, 5, 6

def get_phase4():
    return """(* ==================================================================================================================== *)
(* PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                                     *)
(* ==================================================================================================================== *)

(* Initialize Receding-Horizon Predicted State Trajectory at Stage k=0 *)
FOR i := 1 TO 4 DO
    adX_traj[0, i] := adX_hat[i];
    adU_traj[0, i] := adU[i];
    adU_traj[1, i] := adU[i];
    adU_traj[2, i] := adU[i];
    adU_traj[3, i] := adU[i];
    adU_traj[4, i] := adU[i];
END_FOR;

(* Unroll Forward Predictive Simulation over Prediction Horizon Np = 5 *)
(* Stage 1: k=0 -> k=1 *)
FOR i := 1 TO 4 DO
    adX_traj[1, i] := (adA[i, 1] * adX_traj[0, 1]) + (adA[i, 2] * adX_traj[0, 2]) + (adA[i, 3] * adX_traj[0, 3]) + (adA[i, 4] * adX_traj[0, 4])
                    + (adB[i, 1] * adU_traj[0, 1]) + (adB[i, 2] * adU_traj[0, 2]) + (adB[i, 3] * adU_traj[0, 3]) + (adB[i, 4] * adU_traj[0, 4]);
END_FOR;

(* Stage 2: k=1 -> k=2 *)
FOR i := 1 TO 4 DO
    adX_traj[2, i] := (adA[i, 1] * adX_traj[1, 1]) + (adA[i, 2] * adX_traj[1, 2]) + (adA[i, 3] * adX_traj[1, 3]) + (adA[i, 4] * adX_traj[1, 4])
                    + (adB[i, 1] * adU_traj[1, 1]) + (adB[i, 2] * adU_traj[1, 2]) + (adB[i, 3] * adU_traj[1, 3]) + (adB[i, 4] * adU_traj[1, 4]);
END_FOR;

(* Stage 3: k=2 -> k=3 *)
FOR i := 1 TO 4 DO
    adX_traj[3, i] := (adA[i, 1] * adX_traj[2, 1]) + (adA[i, 2] * adX_traj[2, 2]) + (adA[i, 3] * adX_traj[2, 3]) + (adA[i, 4] * adX_traj[2, 4])
                    + (adB[i, 1] * adU_traj[2, 1]) + (adB[i, 2] * adU_traj[2, 2]) + (adB[i, 3] * adU_traj[2, 3]) + (adB[i, 4] * adU_traj[2, 4]);
END_FOR;

(* Stage 4: k=3 -> k=4 *)
FOR i := 1 TO 4 DO
    adX_traj[4, i] := (adA[i, 1] * adX_traj[3, 1]) + (adA[i, 2] * adX_traj[3, 2]) + (adA[i, 3] * adX_traj[3, 3]) + (adA[i, 4] * adX_traj[3, 4])
                    + (adB[i, 1] * adU_traj[3, 1]) + (adB[i, 2] * adU_traj[3, 2]) + (adB[i, 3] * adU_traj[3, 3]) + (adB[i, 4] * adU_traj[3, 4]);
END_FOR;

(* Stage 5: k=4 -> k=5 *)
FOR i := 1 TO 4 DO
    adX_traj[5, i] := (adA[i, 1] * adX_traj[4, 1]) + (adA[i, 2] * adX_traj[4, 2]) + (adA[i, 3] * adX_traj[4, 3]) + (adA[i, 4] * adX_traj[4, 4])
                    + (adB[i, 1] * adU_traj[4, 1]) + (adB[i, 2] * adU_traj[4, 2]) + (adB[i, 3] * adU_traj[4, 3]) + (adB[i, 4] * adU_traj[4, 4]);
END_FOR;

(* Evaluate Total Quadratic Scalar Cost Functional J *)
rMPC_Cost := 0.0;

(* Stage State Penalties: sum_{k=1..5} x_k^T * Q * x_k *)
FOR n := 1 TO 5 DO
    FOR i := 1 TO 4 DO
        FOR j := 1 TO 4 DO
            rMPC_Cost := rMPC_Cost + (adX_traj[n, i] * adQ[i, j] * adX_traj[n, j]);
        END_FOR;
    END_FOR;
END_FOR;

(* Actuation Effort Penalties: sum_{k=0..2} u_k^T * R * u_k *)
FOR n := 0 TO 2 DO
    FOR i := 1 TO 4 DO
        FOR j := 1 TO 4 DO
            rMPC_Cost := rMPC_Cost + (adU_traj[n, i] * adR[i, j] * adU_traj[n, j]);
        END_FOR;
    END_FOR;
END_FOR;

(* Actuation Slew Rate Penalties: sum_{k=0..2} Delta_u_k^T * S * Delta_u_k *)
FOR i := 1 TO 4 DO
    FOR j := 1 TO 4 DO
        rMPC_Cost := rMPC_Cost + ((adU_traj[0, i] - adU_prev[i]) * adS[i, j] * (adU_traj[0, j] - adU_prev[j]));
    END_FOR;
END_FOR;

FOR n := 1 TO 2 DO
    FOR i := 1 TO 4 DO
        FOR j := 1 TO 4 DO
            rMPC_Cost := rMPC_Cost + ((adU_traj[n, i] - adU_traj[n - 1, i]) * adS[i, j] * (adU_traj[n, j] - adU_traj[n - 1, j]));
        END_FOR;
    END_FOR;
END_FOR;

(* Terminal State Cost: x_5^T * P * x_5 *)
FOR i := 1 TO 4 DO
    FOR j := 1 TO 4 DO
        rMPC_Cost := rMPC_Cost + (adX_traj[5, i] * adP[i, j] * adX_traj[5, j]);
    END_FOR;
END_FOR;

(* Backward Adjoint Costate Recursion: lambda_{k+Np} = P * x_{k+Np} *)
FOR i := 1 TO 4 DO
    adLambda[5, i] := (adP[i, 1] * adX_traj[5, 1]) + (adP[i, 2] * adX_traj[5, 2]) + (adP[i, 3] * adX_traj[5, 3]) + (adP[i, 4] * adX_traj[5, 4]);
END_FOR;

(* Stage 4: lambda_4 = Q * x_4 + A_d^T * lambda_5 *)
FOR i := 1 TO 4 DO
    adLambda[4, i] := (adQ[i, 1] * adX_traj[4, 1]) + (adQ[i, 2] * adX_traj[4, 2]) + (adQ[i, 3] * adX_traj[4, 3]) + (adQ[i, 4] * adX_traj[4, 4])
                    + (adA[1, i] * adLambda[5, 1]) + (adA[2, i] * adLambda[5, 2]) + (adA[3, i] * adLambda[5, 3]) + (adA[4, i] * adLambda[5, 4]);
END_FOR;

(* Stage 3: lambda_3 = Q * x_3 + A_d^T * lambda_4 *)
FOR i := 1 TO 4 DO
    adLambda[3, i] := (adQ[i, 1] * adX_traj[3, 1]) + (adQ[i, 2] * adX_traj[3, 2]) + (adQ[i, 3] * adX_traj[3, 3]) + (adQ[i, 4] * adX_traj[3, 4])
                    + (adA[1, i] * adLambda[4, 1]) + (adA[2, i] * adLambda[4, 2]) + (adA[3, i] * adLambda[4, 3]) + (adA[4, i] * adLambda[4, 4]);
END_FOR;

(* Stage 2: lambda_2 = Q * x_2 + A_d^T * lambda_3 *)
FOR i := 1 TO 4 DO
    adLambda[2, i] := (adQ[i, 1] * adX_traj[2, 1]) + (adQ[i, 2] * adX_traj[2, 2]) + (adQ[i, 3] * adX_traj[2, 3]) + (adQ[i, 4] * adX_traj[2, 4])
                    + (adA[1, i] * adLambda[3, 1]) + (adA[2, i] * adLambda[3, 2]) + (adA[3, i] * adLambda[3, 3]) + (adA[4, i] * adLambda[3, 4]);
END_FOR;

(* Stage 1: lambda_1 = Q * x_1 + A_d^T * lambda_2 *)
FOR i := 1 TO 4 DO
    adLambda[1, i] := (adQ[i, 1] * adX_traj[1, 1]) + (adQ[i, 2] * adX_traj[1, 2]) + (adQ[i, 3] * adX_traj[1, 3]) + (adQ[i, 4] * adX_traj[1, 4])
                    + (adA[1, i] * adLambda[2, 1]) + (adA[2, i] * adLambda[2, 2]) + (adA[3, i] * adLambda[2, 3]) + (adA[4, i] * adLambda[2, 4]);
END_FOR;

(* Compute Projected Cost Gradients: grad_u = R * u + B_d^T * lambda_{k+1} + 2*S*(u - u_prev) *)
FOR i := 1 TO 4 DO
    adGradU[0, i] := (adR[i, 1] * adU_traj[0, 1]) + (adR[i, 2] * adU_traj[0, 2]) + (adR[i, 3] * adU_traj[0, 3]) + (adR[i, 4] * adU_traj[0, 4])
                   + (adB[1, i] * adLambda[1, 1]) + (adB[2, i] * adLambda[1, 2]) + (adB[3, i] * adLambda[1, 3]) + (adB[4, i] * adLambda[1, 4])
                   + 2.0 * ((adS[i, 1] * (adU_traj[0, 1] - adU_prev[1])) + (adS[i, 2] * (adU_traj[0, 2] - adU_prev[2])) + (adS[i, 3] * (adU_traj[0, 3] - adU_prev[3])) + (adS[i, 4] * (adU_traj[0, 4] - adU_prev[4])));
END_FOR;

(* Projected Gradient Descent Control Update Step for Stage 0 *)
FOR i := 1 TO 4 DO
    adU[i] := adU_traj[0, i] - (rPGD_StepSize * adGradU[0, i]);
END_FOR;

(* Apply Slew Rate Clamping & Actuator Saturation Projection *)
(* u1: Chill Roll Speed Trim [m/s]: Limit [-0.50 .. +0.50], Max slew 0.05 [m/s/cycle] *)
rDeltaU := adU[1] - adU_prev[1];
IF rDeltaU > 0.050 THEN
    adU[1] := adU_prev[1] + 0.050;
ELSIF rDeltaU < -0.050 THEN
    adU[1] := adU_prev[1] - 0.050;
END_IF;
IF adU[1] > 0.500 THEN
    adU[1] := 0.500;
ELSIF adU[1] < -0.500 THEN
    adU[1] := -0.500;
END_IF;

(* u2: Air Knife Blower VFD Frequency [Hz]: Limit [-15.0 .. +15.0], Max slew 1.20 [Hz/cycle] *)
rDeltaU := adU[2] - adU_prev[2];
IF rDeltaU > 1.200 THEN
    adU[2] := adU_prev[2] + 1.200;
ELSIF rDeltaU < -1.200 THEN
    adU[2] := adU_prev[2] - 1.200;
END_IF;
IF adU[2] > 15.0 THEN
    adU[2] := 15.0;
ELSIF adU[2] < -15.0 THEN
    adU[2] := -15.0;
END_IF;

(* u3: Extruder Master Screw Speed Trim [RPM]: Limit [-8.0 .. +8.0], Max slew 0.80 [RPM/cycle] *)
rDeltaU := adU[3] - adU_prev[3];
IF rDeltaU > 0.800 THEN
    adU[3] := adU_prev[3] + 0.800;
ELSIF rDeltaU < -0.800 THEN
    adU[3] := adU_prev[3] - 0.800;
END_IF;
IF adU[3] > 8.0 THEN
    adU[3] := 8.0;
ELSIF adU[3] < -8.0 THEN
    adU[3] := -8.0;
END_IF;

(* u4: Global Thermal Bolt Power Bias [%]: Limit [-20.0 .. +20.0], Max slew 1.50 [%/cycle] *)
rDeltaU := adU[4] - adU_prev[4];
IF rDeltaU > 1.500 THEN
    adU[4] := adU_prev[4] + 1.500;
ELSIF rDeltaU < -1.500 THEN
    adU[4] := adU_prev[4] - 1.500;
END_IF;
IF adU[4] > 20.0 THEN
    adU[4] := 20.0;
ELSIF adU[4] < -20.0 THEN
    adU[4] := -20.0;
END_IF;

(* Save Control Vector for Slew Limiting on Next Cycle *)
FOR i := 1 TO 4 DO
    adU_prev[i] := adU[i];
END_FOR;
"""

def get_phase5():
    return """(* ==================================================================================================================== *)
(* PHASE 5: 64-ZONE CROSS-DIRECTION (CD) THERMAL EXPANSION DIE BOLT OPTIMIZATION & DECOUPLING                           *)
(* ==================================================================================================================== *)

(* Calculate Cross-Direction Caliper Thickness Error Vector for all 64 Lanes *)
FOR i := 1 TO 64 DO
    arLaneThickness_Err[i] := arLaneThickness_Filt[i] - rTargetFilmThickness_um;
END_FOR;

(* Spatial Cross-Direction Convolution with Inverted Mexican-Hat Decoupling Matrix *)
(* Direct heat expands bolt -> narrows die lip -> reduces film thickness *)
(* Positive thickness error (too thick) requires INCREASING bolt power *)
(* Negative thickness error (too thin) requires DECREASING bolt power *)

(* Boundary Zones 1 and 2 (Left Deckle Edge Lip Bending Constraints) *)
arBoltPower_Target[1] := rDieBoltPowerMasterBias_pct + adU[4]
                       + rCD_GainMultiplier * (2.85 * arLaneThickness_Err[1] - 0.65 * arLaneThickness_Err[2] + 0.15 * arLaneThickness_Err[3]);

arBoltPower_Target[2] := rDieBoltPowerMasterBias_pct + adU[4]
                       + rCD_GainMultiplier * (-0.55 * arLaneThickness_Err[1] + 2.75 * arLaneThickness_Err[2] - 0.60 * arLaneThickness_Err[3] + 0.12 * arLaneThickness_Err[4]);

(* Core Zones 3 through 62: Full 5-Band Spatial Decoupling Kernel *)
FOR i := 3 TO 62 DO
    rDecoupledErr := (arCD_DecouplingKernel[-2] * arLaneThickness_Err[i - 2])
                   + (arCD_DecouplingKernel[-1] * arLaneThickness_Err[i - 1])
                   + (arCD_DecouplingKernel[0]  * arLaneThickness_Err[i])
                   + (arCD_DecouplingKernel[1]  * arLaneThickness_Err[i + 1])
                   + (arCD_DecouplingKernel[2]  * arLaneThickness_Err[i + 2]);

    (* Integral Error Accumulation with Anti-Windup Guard *)
    arBoltIntegralErr[i] := arBoltIntegralErr[i] + (arLaneThickness_Err[i] * rTs_sec);
    IF arBoltIntegralErr[i] > 18.0 THEN
        arBoltIntegralErr[i] := 18.0;
    ELSIF arBoltIntegralErr[i] < -18.0 THEN
        arBoltIntegralErr[i] := -18.0;
    END_IF;

    (* Target Bolt Power: Nominal Bias + MPC Global Trim - Decoupled Spatial Trim + Integral *)
    (* Note: Negative kernel center (-0.320) inverted by subtraction: - (-0.320 * err) = + 0.320 * err *)
    arBoltPower_Target[i] := rDieBoltPowerMasterBias_pct + adU[4]
                           - (rCD_GainMultiplier * 8.50 * rDecoupledErr)
                           + (0.125 * arBoltIntegralErr[i]);
END_FOR;

(* Boundary Zones 63 and 64 (Right Deckle Edge Lip Bending Constraints) *)
arBoltPower_Target[63] := rDieBoltPowerMasterBias_pct + adU[4]
                        + rCD_GainMultiplier * (-0.55 * arLaneThickness_Err[64] + 2.75 * arLaneThickness_Err[63] - 0.60 * arLaneThickness_Err[62] + 0.12 * arLaneThickness_Err[61]);

arBoltPower_Target[64] := rDieBoltPowerMasterBias_pct + adU[4]
                        + rCD_GainMultiplier * (2.85 * arLaneThickness_Err[64] - 0.65 * arLaneThickness_Err[63] + 0.15 * arLaneThickness_Err[62]);

(* Adjacent Bolt Differential Bending Stress Clamping (Maximum 12.0% between any adjacent bolts) *)
FOR i := 1 TO 63 DO
    rDiff := arBoltPower_Target[i + 1] - arBoltPower_Target[i];
    IF rDiff > 12.0 THEN
        arBoltPower_Target[i + 1] := arBoltPower_Target[i] + 12.0;
    ELSIF rDiff < -12.0 THEN
        arBoltPower_Target[i + 1] := arBoltPower_Target[i] - 12.0;
    END_IF;
END_FOR;

(* Reverse Pass Bending Stress Clamping *)
FOR i := 64 DOWNTO 2 DO
    rDiff := arBoltPower_Target[i - 1] - arBoltPower_Target[i];
    IF rDiff > 12.0 THEN
        arBoltPower_Target[i - 1] := arBoltPower_Target[i] + 12.0;
    ELSIF rDiff < -12.0 THEN
        arBoltPower_Target[i - 1] := arBoltPower_Target[i] - 12.0;
    END_IF;
END_FOR;

(* Apply Slew Rate Limiting, Power Saturation & First-Principles Thermal Bolt Dynamics *)
nActiveCount := 0;
rSum := 0.0;
rMaxVal := 0.0;
rMinVal := 100.0;

FOR i := 1 TO 64 DO
    (* Check Individual Bolt Element Health *)
    IF abBoltHeaterHealthy[i] THEN
        nActiveCount := nActiveCount + 1;

        (* Slew Rate Clamping: Maximum 1.50 % power shift per 50 ms cycle *)
        rDeltaU := arBoltPower_Target[i] - arBoltPower_Prev[i];
        IF rDeltaU > rMaxSlew THEN
            arBoltPower_Cmd[i] := arBoltPower_Prev[i] + rMaxSlew;
        ELSIF rDeltaU < -rMaxSlew THEN
            arBoltPower_Cmd[i] := arBoltPower_Prev[i] - rMaxSlew;
        ELSE
            arBoltPower_Cmd[i] := arBoltPower_Target[i];
        END_IF;

        (* Hard Hardware Saturation Bounds: [0.0 % .. 100.0 %] *)
        IF arBoltPower_Cmd[i] > 100.0 THEN
            arBoltPower_Cmd[i] := 100.0;
        ELSIF arBoltPower_Cmd[i] < 0.0 THEN
            arBoltPower_Cmd[i] := 0.0;
        END_IF;
    ELSE
        (* Failed or Burned-out Bolt: De-energize to prevent thermal runaway *)
        arBoltPower_Cmd[i] := 0.0;
    END_IF;

    arBoltPower_Prev[i] := arBoltPower_Cmd[i];

    (* First-Principles Dynamic Thermal Response Model of Cartridge Bolt *)
    (* dT_bolt/dt = (1/tau) * (T_die_body + R_th * Power - T_bolt) *)
    arBoltTemp_Est[i] := arBoltTemp_Est[i] + rBoltThermalLag * ((rDieBody_AvgTemp_degC + (rBoltThResistance * arBoltPower_Cmd[i])) - arBoltTemp_Est[i]);

    (* Modeled Cartridge Current Draw & Burnout Diagnostic *)
    (* Current I = SQRT(Power_Watts / Resistance) = SQRT((Power_pct * 1.50) / 52.8) *)
    IF arBoltPower_Cmd[i] > 5.0 THEN
        arBoltCurrent_A[i] := SQRT((arBoltPower_Cmd[i] * 1.50) / arBoltResistance_Ohm[i]);
    ELSE
        arBoltCurrent_A[i] := 0.0;
    END_IF;

    (* Burnout Detection: If power command > 25.0% but current < 0.20 A, flag open-circuit burnout *)
    IF arBoltPower_Cmd[i] > 25.0 AND arBoltCurrent_A[i] < 0.20 THEN
        abBoltHeaterBurnout[i] := TRUE;
        abBoltHeaterHealthy[i] := FALSE;
    ELSE
        abBoltHeaterBurnout[i] := FALSE;
    END_IF;

    (* Summary Statistics Accumulation *)
    rSum := rSum + arBoltPower_Cmd[i];
    IF arBoltPower_Cmd[i] > rMaxVal THEN
        rMaxVal := arBoltPower_Cmd[i];
    END_IF;
    IF arBoltPower_Cmd[i] < rMinVal THEN
        rMinVal := arBoltPower_Cmd[i];
    END_IF;
END_FOR;

(* Output Summary Registers *)
nActiveBoltsCount := nActiveCount;
rAvgBoltPower_pct := rSum / 64.0;
rMaxBoltPower_pct := rMaxVal;
rMinBoltPower_pct := rMinVal;
"""

def get_phase6():
    return """(* ==================================================================================================================== *)
(* PHASE 6: 5-LAYER CO-EXTRUSION RHEOLOGY, DRAW RESONANCE & PINNING DYNAMICS                                            *)
(* ==================================================================================================================== *)

(* Calculate Apparent Die Wall Shear Rate gamma_dot_w *)
(* Die exit speed V_0 = Q_total / (W_die * H_gap) *)
(* At nominal line conditions: V_0 approx 0.120 .. 0.180 [m/s] *)
IF rTargetFilmThickness_um > 1.0 AND rChillRollEncoder_mps > 0.10 THEN
    (* Conservation of mass: V_0 * H_gap = V_chill * H_film *)
    rDieExitSpeed_mps := (rChillRollEncoder_mps * (rTargetFilmThickness_um / 1000.0)) / rDieGap_mm;
ELSE
    rDieExitSpeed_mps := 0.150;
END_IF;

IF rDieExitSpeed_mps < 0.020 THEN
    rDieExitSpeed_mps := 0.020;
END_IF;

(* Apparent Wall Shear Rate: gamma_dot = 6.0 * V_0 / (H_gap * 0.001) [1/s] *)
rApparentShearRate := (6.0 * rDieExitSpeed_mps) / (rDieGap_mm * 0.001);

(* Ostwald-de Waele Power-Law Viscosity of Barrier Core (EVOH) & Tie Resin *)
(* eta = K * exp(-b*(T - T0)) * gamma_dot^(n - 1) *)
(* Core EVOH: n = 0.36, Tie Resin: n = 0.40 *)
IF rApparentShearRate > 10.0 THEN
    rViscosityCore := 2850.0 * EXP(-0.022 * (rExtruderC_MeltTemp_degC - 210.0)) * EXPT(rApparentShearRate, -0.64);
    rViscosityTie  := 2600.0 * EXP(-0.018 * (rExtruderB_MeltTemp_degC - 210.0)) * EXPT(rApparentShearRate, -0.60);
ELSE
    rViscosityCore := 850.0;
    rViscosityTie  := 780.0;
END_IF;

IF rViscosityTie > 10.0 THEN
    rViscosityRatio := rViscosityCore / rViscosityTie;
ELSE
    rViscosityRatio := 1.0;
END_IF;

(* Melt Draw Ratio Calculation: D_R = V_chill / V_0 *)
IF rDieExitSpeed_mps > 0.010 THEN
    rMeltDrawRatio := rChillRollEncoder_mps / rDieExitSpeed_mps;
ELSE
    rMeltDrawRatio := 28.5;
END_IF;

(* Hydrodynamic Pinning Adhesion Force & Stability Index *)
(* F_pin = C_air * P_air^1.85 + C_vac * Delta_P_vac *)
(* Air knife pressure in mbar, Vacuum box in mbar *)
rSum := (0.145 * EXPT(rAirKnife_Pressure_mbar, 1.85)) + (1.85 * rVacuumBox_Pressure_mbar);
IF rSum > 450.0 THEN
    rPinningStabilityIndex := 1.00;
ELSIF rSum > 10.0 THEN
    rPinningStabilityIndex := rSum / 450.0;
ELSE
    rPinningStabilityIndex := 0.02;
END_IF;

(* Extensional Draw Resonance Metric Evaluation *)
(* Weissenberg number Wi = lambda * (V_chill - V_0) / L_air_gap *)
(* High draw ratios (> 38) combined with high draw speed create extensional wave resonance *)
rDrawResonanceMetric := (rMeltDrawRatio / 40.0) * (rChillRollEncoder_mps / 6.50);
"""

print("Phases 4 to 6 module generated successfully")
