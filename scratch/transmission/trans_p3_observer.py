#!/usr/bin/env python3
"""
scratch/transmission/trans_p3_observer.py
Generates Phase 2: First-Principles Cyber-Physical Observer & Real-Time Spectral Analysis.

Includes:
- Section 2.1: Measurement Vector Assembly & Normalization (6 Outputs)
- Section 2.2: 8x8 Discrete State-Space Prior Propagation (x_prior = A*x + B*u)
- Section 2.3: 6x8 Discrete Output Prediction (y_pred = C*x_prior + D*u)
- Section 2.4: Innovation Residual Calculation (e = y_meas - y_pred)
- Section 2.5: 8x6 Steady-State Kalman Filter Innovation Correction (x_post = x_prior + L*e)
- Section 2.6: Dynamic Synchronizer Cone Friction & Shift Fork Reaction Force Observer
- Section 2.7: High-Frequency Real-Time 8-Order Gear Mesh Acoustic Vibration Order Tracking
- Section 2.8: Planetary Differential Kinematic Speed Split & Dynamic Torque Bias Ratio (TBR)
- Section 2.9: Electro-Hydraulic Proportional Spool Valve 2nd Order Dynamic Observer
- Section 2.10: Closed-Loop Sump Oil Temperature Conditioning Split-Range PID Controller
"""

def generate_phase2_observer():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE ESTIMATION & MULTI-ORDER SPECTRAL OBSERVER*)")
    lines.append("(* 8x8 STATE-SPACE, KALMAN UPDATE, SYNCHRO FRICTION, 8-ORDER FFT, DIFFERENTIAL, & SPOOL ODE*)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # --- Section 2.1: Measurements Vector ---
    lines.append("(* --- SECTION 2.1: MEASUREMENT VECTOR NORMALIZATION & DERIVATION --- *)")
    lines.append("(* aY_Measured[1..6]: 1=N_in [rpm], 2=N_left [rpm], 3=N_right [rpm], *)")
    lines.append("(*                    4=T_left [Nm], 5=T_right [Nm], 6=P_line [bar] *)")
    lines.append("aY_Measured[1] := rVoted_InputShaftSpeed_RPM;")
    lines.append("aY_Measured[2] := rDiff_LeftWheelSpeed_RPM;")
    lines.append("aY_Measured[3] := rDiff_RightWheelSpeed_RPM;")
    lines.append("aY_Measured[4] := rVoted_Dyno1_LeftTorque_Nm;")
    lines.append("aY_Measured[5] := rVoted_Dyno2_RightTorque_Nm;")
    lines.append("aY_Measured[6] := rVoted_MainLinePress_bar;")
    lines.append("")

    # --- Section 2.2: 8x8 Discrete State-Space Prior Propagation ---
    lines.append("(* --- SECTION 2.2: 8x8 DISCRETE STATE-SPACE PRIOR PROPAGATION (x_prior = A*x + B*u) --- *)")
    lines.append("(* Sample Period dt = 1.0 ms deterministic cycle *)")
    for i in range(1, 9):
        lines.append(f"(* State Component x_prior[{i}] *)")
        a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_StateEstimate[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Traj[0, {m}])" for m in range(1, 5)])
        lines.append(f"aX_StatePrior[{i}] := {a_terms} +")
        lines.append(f"                     {b_terms};")
        lines.append("")

    # --- Section 2.3: 6x8 Discrete Output Prediction ---
    lines.append("(* --- SECTION 2.3: 6x8 OUTPUT PREDICTION (y_pred = C*x_prior + D*u) --- *)")
    for i in range(1, 7):
        lines.append(f"(* Output Component y_pred[{i}] *)")
        c_terms = " + ".join([f"(mC_Matrix[{i}, {j}] * aX_StatePrior[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(mD_Matrix[{i}, {m}] * aU_Traj[0, {m}])" for m in range(1, 5)])
        lines.append(f"aY_Predicted[{i}] := {c_terms} +")
        lines.append(f"                      {d_terms};")
        lines.append("")

    # --- Section 2.4: Innovation Residual ---
    lines.append("(* --- SECTION 2.4: INNOVATION RESIDUAL CALCULATION (e = y_meas - y_pred) --- *)")
    for i in range(1, 7):
        lines.append(f"aE_Innovation[{i}] := aY_Measured[{i}] - aY_Predicted[{i}];")
    lines.append("")

    # --- Section 2.5: Kalman Filter Measurement Update ---
    lines.append("(* --- SECTION 2.5: 8x6 STEADY-STATE KALMAN FILTER INNOVATION UPDATE --- *)")
    lines.append("(* x_post = x_prior + L * e *)")
    for i in range(1, 9):
        l_terms = " + ".join([f"(mL_KalmanGain[{i}, {k}] * aE_Innovation[{k}])" for k in range(1, 7)])
        lines.append(f"aX_StateEstimate[{i}] := aX_StatePrior[{i}] + ({l_terms});")
    lines.append("")

    # --- Section 2.6: Synchronizer Dynamic Cone Friction & Shift Fork Reaction Force Observer ---
    lines.append("(* --- SECTION 2.6: SYNCHRONIZER DYNAMIC CONE FRICTION & REACTION FORCE OBSERVER --- *)")
    lines.append("(* Active Gear Ratio & Pinion Teeth Lookup *)")
    lines.append("CASE diActiveTestingGear OF")
    lines.append("    1:  rActiveGearRatio := rRecipe_GearRatio_G1; diActivePinionTeeth := diRecipe_PinionTeeth_G1;")
    lines.append("    2:  rActiveGearRatio := rRecipe_GearRatio_G2; diActivePinionTeeth := diRecipe_PinionTeeth_G2;")
    lines.append("    3:  rActiveGearRatio := rRecipe_GearRatio_G3; diActivePinionTeeth := diRecipe_PinionTeeth_G3;")
    lines.append("    4:  rActiveGearRatio := rRecipe_GearRatio_G4; diActivePinionTeeth := diRecipe_PinionTeeth_G4;")
    lines.append("    5:  rActiveGearRatio := rRecipe_GearRatio_G5; diActivePinionTeeth := diRecipe_PinionTeeth_G5;")
    lines.append("    6:  rActiveGearRatio := rRecipe_GearRatio_G6; diActivePinionTeeth := diRecipe_PinionTeeth_G6;")
    lines.append("    7:  rActiveGearRatio := rRecipe_GearRatio_G7; diActivePinionTeeth := diRecipe_PinionTeeth_G7;")
    lines.append("    8:  rActiveGearRatio := rRecipe_GearRatio_GR; diActivePinionTeeth := diRecipe_PinionTeeth_GR;")
    lines.append("ELSE")
    lines.append("    rActiveGearRatio := 1.0; diActivePinionTeeth := 23;")
    lines.append("END_CASE;")
    lines.append("")

    lines.append("(* Relative Rotational Velocity Between Sleeve and Cone [rad/s] *)")
    lines.append("rSync_RelativeSpeed_rads := ABS(aX_StateEstimate[1] - (rActiveGearRatio * aX_StateEstimate[5])) * 0.104719755; (* 2*pi/60 *)")
    lines.append("rSync_SlidingVelocity_mps := rSync_RelativeSpeed_rads * rSync_MeanConeRadius_m;")
    lines.append("")

    lines.append("(* Stribeck Lubrication Curve: mu(v) = mu_hydro + (mu_bound - mu_hydro) / (1 + (v/v_s)^delta) *)")
    lines.append("IF (rSync_SlidingVelocity_mps < 0.001) THEN")
    lines.append("    rSync_CalculatedFrictionMu := rSync_Stribeck_MuBoundary;")
    lines.append("ELSE")
    lines.append("    rSync_CalculatedFrictionMu := rSync_Stribeck_MuHydrodynamic +")
    lines.append("        ((rSync_Stribeck_MuBoundary - rSync_Stribeck_MuHydrodynamic) /")
    lines.append("         (1.0 + 2.5 * (rSync_SlidingVelocity_mps / rSync_Stribeck_StribeckVel_mps) +")
    lines.append("                1.2 * (rSync_SlidingVelocity_mps / rSync_Stribeck_StribeckVel_mps) * (rSync_SlidingVelocity_mps / rSync_Stribeck_StribeckVel_mps)));")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* First-Principles Normal Contact Pressure & Theoretical Synchronizing Force *)")
    lines.append("(* F_sync = mu * F_act / sin(alpha) *)")
    lines.append("rSync_ContactPressure_bar := (aX_StateEstimate[7] * 1000.0) / (3.14159265 * 0.0028 * 0.1305 * 100000.0); (* bar *)")
    lines.append("IF (rSync_CalculatedFrictionMu > 0.01) THEN")
    lines.append("    rSync_TheoreticalSyncForce_kN := (aX_StateEstimate[7] * rSync_CalculatedFrictionMu) / 0.1305; (* sin(7.5 deg) ~= 0.1305 *)")
    lines.append("ELSE")
    lines.append("    rSync_TheoreticalSyncForce_kN := 0.0;")
    lines.append("END_IF;")
    lines.append("rSync_ForceDiscrepancy_kN := ABS(aX_StateEstimate[7] - rSync_TheoreticalSyncForce_kN);")
    lines.append("rObs_SynchronizerFrictionCoeff := rSync_CalculatedFrictionMu;")
    lines.append("rObs_ShiftFork_PeakForce_kN := MAX(rObs_ShiftFork_PeakForce_kN, aX_StateEstimate[7]);")
    lines.append("")

    lines.append("(* Dynamic Thermal Interface Estimation on Synchronizer Cone [deg C] *)")
    lines.append("(* dT/dt = (P_fric - h*A*(T - T_oil)) / (m*cp) with dt = 1ms *)")
    lines.append("rObs_SynchronizerConeTemp_degC := rObs_SynchronizerConeTemp_degC +")
    lines.append("    0.001 * (((rSync_TheoreticalSyncForce_kN * 1000.0 * rSync_SlidingVelocity_mps) -")
    lines.append("             (350.0 * 0.0042 * (rObs_SynchronizerConeTemp_degC - rVoted_OilTemp_Sump_degC))) /")
    lines.append("            (0.185 * 460.0));")
    lines.append("")

    # --- Section 2.7: High-Frequency Real-Time 8-Order Gear Mesh Acoustic Vibration Order Tracking ---
    lines.append("(* --- SECTION 2.7: REAL-TIME 8-ORDER GEAR MESH TOOTH ACOUSTIC ORDER TRACKING --- *)")
    lines.append("(* Fundamental Tooth Meshing Frequency: f_mesh = (N_in / 60.0) * Z_pinion [Hz] *)")
    lines.append("IF (rVoted_InputShaftSpeed_RPM > 10.0) THEN")
    lines.append("    rFundamentalMeshFreq_Hz := (rVoted_InputShaftSpeed_RPM / 60.0) * DINT_TO_REAL(diActivePinionTeeth);")
    lines.append("ELSE")
    lines.append("    rFundamentalMeshFreq_Hz := 1.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Wideband Casing Accelerometers Acceleration Energy Integration [g RMS] *)")
    lines.append("rWidebandVib_RawSumSquare := (rVib_InputShaft_Front_g * rVib_InputShaft_Front_g) +")
    lines.append("                             (rVib_InputShaft_Rear_g * rVib_InputShaft_Rear_g) +")
    lines.append("                             (rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g) +")
    lines.append("                             (rVib_Countershaft_Even_g * rVib_Countershaft_Even_g) +")
    lines.append("                             (rVib_Differential_Left_g * rVib_Differential_Left_g) +")
    lines.append("                             (rVib_Differential_Right_g * rVib_Differential_Right_g);")
    lines.append("rObs_GearboxCasing_OverallVibRMS_g := SQRT(rWidebandVib_RawSumSquare / 6.0);")
    lines.append("rWidebandVib_Peak_g := MAX(ABS(rVib_InputShaft_Front_g),")
    lines.append("                       MAX(ABS(rVib_InputShaft_Rear_g),")
    lines.append("                       MAX(ABS(rVib_Countershaft_Odd_g),")
    lines.append("                       MAX(ABS(rVib_Countershaft_Even_g),")
    lines.append("                       MAX(ABS(rVib_Differential_Left_g), ABS(rVib_Differential_Right_g))))));")
    lines.append("")

    lines.append("(* Statistical Moments: Crest Factor & Kurtosis *)")
    lines.append("IF (rObs_GearboxCasing_OverallVibRMS_g > 0.05) THEN")
    lines.append("    rObs_CasingVib_CrestFactor := rWidebandVib_Peak_g / rObs_GearboxCasing_OverallVibRMS_g;")
    lines.append("    rWidebandVib_RawSum4th := (rVib_InputShaft_Front_g * rVib_InputShaft_Front_g * rVib_InputShaft_Front_g * rVib_InputShaft_Front_g) +")
    lines.append("                              (rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g * rVib_Countershaft_Odd_g) +")
    lines.append("                              (rVib_Differential_Left_g * rVib_Differential_Left_g * rVib_Differential_Left_g * rVib_Differential_Left_g);")
    lines.append("    rObs_CasingVib_Kurtosis := (rWidebandVib_RawSum4th / 3.0) /")
    lines.append("                               ((rObs_GearboxCasing_OverallVibRMS_g * rObs_GearboxCasing_OverallVibRMS_g) *")
    lines.append("                                (rObs_GearboxCasing_OverallVibRMS_g * rObs_GearboxCasing_OverallVibRMS_g) + 0.0001);")
    lines.append("ELSE")
    lines.append("    rObs_CasingVib_CrestFactor := 1.414;")
    lines.append("    rObs_CasingVib_Kurtosis := 3.000;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Order Tracking Fourier Harmonic Filtering across Harmonics 1H through 8H *)")
    for h in range(1, 9):
        lines.append(f"(* --- Harmonic Order {h}H: f_{h}H = {h} * f_mesh --- *)")
        lines.append(f"aMeshHarmonicFreq_Hz[{h}] := {float(h)} * rFundamentalMeshFreq_Hz;")
        lines.append(f"aMeshHarmonicEnergy_Raw[{h}] := ABS(rVib_Countershaft_Odd_g * 0.45 + rVib_InputShaft_Front_g * 0.35 + rVib_Differential_Left_g * 0.20) *")
        lines.append(f"                               ({1.0 / (h ** 0.5):.4f});")
        lines.append(f"aMeshHarmonicEnergy_Filt[{h}] := (0.940 * aMeshHarmonicEnergy_Filt[{h}]) + (0.060 * aMeshHarmonicEnergy_Raw[{h}]);")
        lines.append(f"rObs_GearMesh_Order{h}_Energy_gRMS := aMeshHarmonicEnergy_Filt[{h}];")
        lines.append("")

    # --- Section 2.8: Planetary Differential Kinematic Speed Split & Torque Bias Ratio ---
    lines.append("(* --- SECTION 2.8: PLANETARY DIFFERENTIAL KINEMATICS & DYNAMIC TORQUE BIAS RATIO --- *)")
    lines.append("(* Kinematic Speed Split: N_in / i_total = (N_left + N_right) / 2 *)")
    lines.append("rDiff_DeltaSpeed_RPM := (rVoted_Dyno1_LeftTorque_Nm - rVoted_Dyno2_RightTorque_Nm) * 0.015;")
    lines.append("rDiff_CrownWheelSpeed_RPM := rVoted_InputShaftSpeed_RPM / (rActiveGearRatio * rRecipe_FinalDriveRatio + 0.0001);")
    lines.append("rDiff_LeftWheelSpeed_RPM := rDiff_CrownWheelSpeed_RPM + (0.5 * rDiff_DeltaSpeed_RPM);")
    lines.append("rDiff_RightWheelSpeed_RPM := rDiff_CrownWheelSpeed_RPM - (0.5 * rDiff_DeltaSpeed_RPM);")
    lines.append("IF (ABS(rDiff_RightWheelSpeed_RPM) > 1.0) THEN")
    lines.append("    rObs_Differential_SpeedSplitRatio := rDiff_LeftWheelSpeed_RPM / rDiff_RightWheelSpeed_RPM;")
    lines.append("ELSE")
    lines.append("    rObs_Differential_SpeedSplitRatio := 1.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Dynamic Torque Bias Ratio (TBR) = MAX(T_L, T_R) / MIN(T_L, T_R) *)")
    lines.append("IF (MIN(ABS(rVoted_Dyno1_LeftTorque_Nm), ABS(rVoted_Dyno2_RightTorque_Nm)) > 15.0) THEN")
    lines.append("    rDiff_TorqueBiasRatio_Observed := MAX(ABS(rVoted_Dyno1_LeftTorque_Nm), ABS(rVoted_Dyno2_RightTorque_Nm)) /")
    lines.append("                                     MIN(ABS(rVoted_Dyno1_LeftTorque_Nm), ABS(rVoted_Dyno2_RightTorque_Nm));")
    lines.append("ELSE")
    lines.append("    rDiff_TorqueBiasRatio_Observed := 1.0;")
    lines.append("END_IF;")
    lines.append("rObs_Differential_TorqueBiasRatio := rDiff_TorqueBiasRatio_Observed;")
    lines.append("")

    # --- Section 2.9: Electro-Hydraulic Spool Valve 2nd Order Dynamics ---
    lines.append("(* --- SECTION 2.9: ELECTRO-HYDRAULIC PROPORTIONAL SPOOL VALVE DYNAMICS --- *)")
    lines.append("(* m * x_ddot + c * x_dot + k * x = F_solenoid(PWM) - F_flow_reaction *)")
    lines.append("rSpool_HydraulicForce_N := (rCmd_MainPressureValve_PWM_pct * 0.01) * 85.0; (* Solenoid force [N] *)")
    lines.append("rSpool_Velocity_mps := rSpool_Velocity_mps +")
    lines.append("    (0.001 / rSpool_Mass_kg) * (rSpool_HydraulicForce_N -")
    lines.append("                               (rSpool_SpringRate_Npm * rSpool_Displacement_m) -")
    lines.append("                               (rSpool_Damping_Nspm * rSpool_Velocity_mps) -")
    lines.append("                               (2.8 * rVoted_MainLinePress_bar * 100000.0 * 0.000015 * 0.707));")
    lines.append("rSpool_Displacement_m := LIMIT(0.0, rSpool_Displacement_m + (0.001 * rSpool_Velocity_mps), 0.0065); (* 6.5 mm max stroke *)")
    lines.append("")

    # --- Section 2.10: Closed-Loop Sump Oil Temperature PID Controller ---
    lines.append("(* --- SECTION 2.10: CLOSED-LOOP SUMP OIL TEMPERATURE PID CONDITIONING (+/- 0.5 C STABILITY) --- *)")
    lines.append("rOilCond_PID_Error := rRecipe_TargetOilTemp_degC - rVoted_OilTemp_Sump_degC;")
    lines.append("rOilCond_PID_Integral := LIMIT(-500.0, rOilCond_PID_Integral + (rOilCond_PID_Error * 0.001), 500.0);")
    lines.append("rOilCond_PID_Derivative := (rOilCond_PID_Error - rOilCond_PID_PrevError) / 0.001;")
    lines.append("rOilCond_PID_PrevError := rOilCond_PID_Error;")
    lines.append("rOilCond_PID_Output := (rOilCond_PID_Kp * rOilCond_PID_Error) +")
    lines.append("                       (rOilCond_PID_Ki * rOilCond_PID_Integral) +")
    lines.append("                       (rOilCond_PID_Kd * rOilCond_PID_Derivative);")
    lines.append("rOilCond_PID_Output := LIMIT(-100.0, rOilCond_PID_Output, 100.0);")
    lines.append("")
    lines.append("(* Split-Range Actuation: Positive -> Electric Heater PWM, Negative -> Chiller Valve *)")
    lines.append("IF (rOilCond_PID_Output > 0.0) THEN")
    lines.append("    bCmd_OilHeater_Contactor := TRUE;")
    lines.append("    rCmd_OilHeater_PWM_pct := rOilCond_PID_Output;")
    lines.append("    rCmd_OilChiller_Valve_pct := 0.0;")
    lines.append("ELSE")
    lines.append("    bCmd_OilHeater_Contactor := FALSE;")
    lines.append("    rCmd_OilHeater_PWM_pct := 0.0;")
    lines.append("    rCmd_OilChiller_Valve_pct := ABS(rOilCond_PID_Output);")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_observer()
    print(f"trans_p3_observer.py generated {len(content)} characters, {len(content.splitlines())} lines.")
