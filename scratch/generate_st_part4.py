# Part 4: Phase 2 (State-Space & Kalman Observer)
PART_4_PHASE2 = """(*
========================================================================================================================
PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & KALMAN OBSERVER
========================================================================================================================
*)
(* --- SUB-PHASE 2A: PHYSICAL SENSOR TELEMETRY EXTRACTION & MEASUREMENT VECTOR SYNTHESIS --- *)
(* Axis 1: Stator Direct-Drive Indexing Table Angular Tracking Deviation [mrad] *)
aOutputY_Meas[1] := (rIndexerActualAngle_deg - rIndexerTargetAngle_deg) * (rMathPI / 180.0) * 1000.0;

(* Axis 2: Laser Optical Galvo Dynamic Z-Focus Voice-Coil Positioning Deviation [um] *)
aOutputY_Meas[2] := (rGalvoZ_Actual_mm - rGalvoZ_FocusOffset_mm) * 1000.0;

(* Axis 3: Molten Copper Weld Puddle 2oo3 TMR Voted Central Core Temperature [deg C] *)
aOutputY_Meas[3] := rVotedMeltPoolTemp_DegC;

(* Axis 4: Optical/Thermal Inferred Copper Fusion Nugget Penetration Depth [um] *)
aOutputY_Meas[4] := rEstimatedMeltDepth_mm * 1000.0;

(* --- SUB-PHASE 2B: FIRST-PRINCIPLES COPPER NONLINEAR OPTICAL ABSORPTION & ENERGY BALANCE --- *)
(*
   Physics Formulation: Solid-state copper exhibits high reflectivity at 1070 nm (NIR) but strong absorption at 450 nm (Blue).
   As copper temperature approaches melting point (1,085 deg C), electrical conductivity drops, increasing optical
   Drude absorption according to Hagen-Rubens relation: A_IR(T) approx 2 * sqrt(2 * epsilon_0 * omega / sigma(T)).
   Once liquid melt occurs, blue diode laser maintains conduction pool stability, while keyhole multi-reflection traps NIR.
*)
IF (aStateX[3] < TLIQ_COPPER_DEGC) THEN
    (* Solid State Thermal Phase: High conduction heat transfer into copper hairpin bulk *)
    rTempScalarA := ETA_BLUE_SOLID; (* Blue diode solid absorption = 0.65 [-] *)
    (* Temperature-dependent Drude absorption rise for 1070nm NIR fiber laser *)
    rTempScalarB := ETA_IR_SOLID + (0.000085 * (aStateX[3] - 20.0));
    IF (rTempScalarB > 0.16) THEN
        rTempScalarB := 0.16;
    END_IF;
ELSE
    (* Liquid Melt / Keyhole Vaporization Phase: Multiple optical internal reflections *)
    rTempScalarA := ETA_BLUE_LIQUID; (* Blue diode liquid absorption = 0.68 [-] *)
    (* Nonlinear keyhole entrapment absorption enhancement up to 0.40 *)
    rTempScalarC := (aStateX[3] - TLIQ_COPPER_DEGC) / 1000.0;
    IF (rTempScalarC > 1.0) THEN
        rTempScalarC := 1.0;
    END_IF;
    rTempScalarB := ETA_IR_LIQUID + (0.12 * rTempScalarC);
END_IF;

(* Total Instantaneous Absorbed Laser Thermal Power P_abs [W] *)
rTempScalarD := (rTempScalarA * aInputU[1]) + (rTempScalarB * aInputU[2]);

(* Bulk Heat Conduction Dissipation through Rectangular Hairpin Copper Conductors (3.2mm x 1.8mm) *)
(* Q_dot_loss = (k_Cu * A_cross / L_eff) * (T_pool - T_ambient) where A_cross = 5.76e-6 [m2], L_eff = 0.015 [m] *)
(* Conduction loss conductance G_th = 401.0 * 5.76e-6 / 0.015 approx 0.154 [W/K] *)
(* Radiation loss Q_rad = sigma_SB * epsilon * A_pool * (T_pool^4 - T_amb^4) included in linearized terms *)

(* --- SUB-PHASE 2C: LUENBERGER/KALMAN OBSERVER INNOVATION & OUTPUT PREDICTION --- *)
(* Calculate estimated output y_est[k] = C_d * x[k] + D_d * u[k] fully unrolled element by element *)
aOutputY_Est[1] := (matC[1, 1] * aStateX[1]) + (matC[1, 2] * aStateX[2]) + (matC[1, 3] * aStateX[3]) + (matC[1, 4] * aStateX[4])
                 + (matD[1, 1] * aInputU[1]) + (matD[1, 2] * aInputU[2]) + (matD[1, 3] * aInputU[3]) + (matD[1, 4] * aInputU[4]);

aOutputY_Est[2] := (matC[2, 1] * aStateX[1]) + (matC[2, 2] * aStateX[2]) + (matC[2, 3] * aStateX[3]) + (matC[2, 4] * aStateX[4])
                 + (matD[2, 1] * aInputU[1]) + (matD[2, 2] * aInputU[2]) + (matD[2, 3] * aInputU[3]) + (matD[2, 4] * aInputU[4]);

aOutputY_Est[3] := (matC[3, 1] * aStateX[1]) + (matC[3, 2] * aStateX[2]) + (matC[3, 3] * aStateX[3]) + (matC[3, 4] * aStateX[4])
                 + (matD[3, 1] * aInputU[1]) + (matD[3, 2] * aInputU[2]) + (matD[3, 3] * aInputU[3]) + (matD[3, 4] * aInputU[4]);

aOutputY_Est[4] := (matC[4, 1] * aStateX[1]) + (matC[4, 2] * aStateX[2]) + (matC[4, 3] * aStateX[3]) + (matC[4, 4] * aStateX[4])
                 + (matD[4, 1] * aInputU[1]) + (matD[4, 2] * aInputU[2]) + (matD[4, 3] * aInputU[3]) + (matD[4, 4] * aInputU[4]);

(* Observer Innovation Vector e_y[k] = y_meas[k] - y_est[k] *)
aInnovation[1] := aOutputY_Meas[1] - aOutputY_Est[1];
aInnovation[2] := aOutputY_Meas[2] - aOutputY_Est[2];
aInnovation[3] := aOutputY_Meas[3] - aOutputY_Est[3];
aInnovation[4] := aOutputY_Meas[4] - aOutputY_Est[4];

(* --- SUB-PHASE 2D: DISCRETE STATE TRANSITION PROPAGATION (x[k+1] = A*x[k] + B*u[k] + L*e_y[k]) --- *)
(* State Equation 1: Indexing Table Angular Tracking Error [mrad] *)
aStateX_Next[1] := (matA[1, 1] * aStateX[1]) + (matA[1, 2] * aStateX[2]) + (matA[1, 3] * aStateX[3]) + (matA[1, 4] * aStateX[4])
                 + (matB[1, 1] * aInputU[1]) + (matB[1, 2] * aInputU[2]) + (matB[1, 3] * aInputU[3]) + (matB[1, 4] * aInputU[4])
                 + (matL_Obs[1, 1] * aInnovation[1]) + (matL_Obs[1, 2] * aInnovation[2]) + (matL_Obs[1, 3] * aInnovation[3]) + (matL_Obs[1, 4] * aInnovation[4]);

(* State Equation 2: Galvo Optical Beam Dynamic Z-Focus Displacement Error [um] *)
aStateX_Next[2] := (matA[2, 1] * aStateX[1]) + (matA[2, 2] * aStateX[2]) + (matA[2, 3] * aStateX[3]) + (matA[2, 4] * aStateX[4])
                 + (matB[2, 1] * aInputU[1]) + (matB[2, 2] * aInputU[2]) + (matB[2, 3] * aInputU[3]) + (matB[2, 4] * aInputU[4])
                 + (matL_Obs[2, 1] * aInnovation[1]) + (matL_Obs[2, 2] * aInnovation[2]) + (matL_Obs[2, 3] * aInnovation[3]) + (matL_Obs[2, 4] * aInnovation[4]);

(* State Equation 3: Copper Melt Puddle Core Temperature [deg C] *)
aStateX_Next[3] := (matA[3, 1] * aStateX[1]) + (matA[3, 2] * aStateX[2]) + (matA[3, 3] * aStateX[3]) + (matA[3, 4] * aStateX[4])
                 + (matB[3, 1] * aInputU[1]) + (matB[3, 2] * aInputU[2]) + (matB[3, 3] * aInputU[3]) + (matB[3, 4] * aInputU[4])
                 + (matL_Obs[3, 1] * aInnovation[1]) + (matL_Obs[3, 2] * aInnovation[2]) + (matL_Obs[3, 3] * aInnovation[3]) + (matL_Obs[3, 4] * aInnovation[4]);

(* State Equation 4: Weld Fusion Penetration Depth [um] *)
aStateX_Next[4] := (matA[4, 1] * aStateX[1]) + (matA[4, 2] * aStateX[2]) + (matA[4, 3] * aStateX[3]) + (matA[4, 4] * aStateX[4])
                 + (matB[4, 1] * aInputU[1]) + (matB[4, 2] * aInputU[2]) + (matB[4, 3] * aInputU[3]) + (matB[4, 4] * aInputU[4])
                 + (matL_Obs[4, 1] * aInnovation[1]) + (matL_Obs[4, 2] * aInnovation[2]) + (matL_Obs[4, 3] * aInnovation[3]) + (matL_Obs[4, 4] * aInnovation[4]);

(* Numerical Stability & Physical Bound Clamping on State Propagation *)
IF (aStateX_Next[3] < 15.0) THEN
    aStateX_Next[3] := 15.0; (* Thermal lower floor clamp at ambient [deg C] *)
ELSIF (aStateX_Next[3] > 2800.0) THEN
    aStateX_Next[3] := 2800.0; (* Upper physical saturation clamp at copper plasma threshold [deg C] *)
END_IF;

IF (aStateX_Next[4] < 0.0) THEN
    aStateX_Next[4] := 0.0; (* Penetration depth non-negative clamp [um] *)
ELSIF (aStateX_Next[4] > 2500.0) THEN
    aStateX_Next[4] := 2500.0; (* Penetration depth geometric maximum clamp [um] *)
END_IF;

(* Latch State Propagation for Next Execution Cycle *)
aStateX[1] := aStateX_Next[1];
aStateX[2] := aStateX_Next[2];
aStateX[3] := aStateX_Next[3];
aStateX[4] := aStateX_Next[4];

(* State Vector Assignment to Physical Process Output Indicators *)
rEstimatedMeltDepth_mm := aStateX[4] / 1000.0;
rEstimatedCrownWeldHeight_mm := rVisionCrownHeightZ_mm + (aStateX[4] * 0.00045);
"""

print("Part 4 defined, length:", len(PART_4_PHASE2))
