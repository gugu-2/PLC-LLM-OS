#!/usr/bin/env python3
"""
scratch/spotweld/spotweld_p3_observer.py
Generates Phase 3: Cyber-Physical State-Space Observer & Dynamic Resistance UIR Engine
- Discrete 8x8 State-Space Estimation (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k) for Robots 1..4
- Kalman / Luenberger Innovation Residual Error Correction (x = x_pred + L * e)
- Real-Time Dynamic Resistance UIR Calculation (R = U / I), dR/dt and d2R/dt2
- Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off (< 2.0 ms)
- Thermal Expansion Electrode Separation Displacement Observer s(t)
- Cumulative Joulean Energy Integration [J]
- Electrode Cap Face Wear Geometric Growth Model
"""

def generate_observer_robot(robot_num: int) -> str:
    lines = []
    lines.append(f"    (* -------------------------------------------------------------------------------------------- *)")
    lines.append(f"    (* ROBOT {robot_num}: 8x8 DISCRETE STATE-SPACE OBSERVER & INNOVATION CORRECTION                   *)")
    lines.append(f"    (* -------------------------------------------------------------------------------------------- *)")
    
    # 1. Measured Dynamic Resistance
    lines.append(f"    IF rVotedCurrent_R{robot_num}_kA > 0.750 THEN")
    lines.append(f"        (* Ohm's Law in Secondary Circuit: R [uOhm] = (U_tip [V] / I_weld [kA]) * 1000.0 *)")
    lines.append(f"        rTempTermVal := (rVotedTipVoltage_R{robot_num}_V / rVotedCurrent_R{robot_num}_kA) * 1000.0;")
    lines.append(f"    ELSE")
    lines.append(f"        rTempTermVal := vecX_StateEst_R{robot_num}[7]; (* Hold estimated state during zero-crossing *)")
    lines.append(f"    END_IF;")
    lines.append(f"    vecY_Meas[1] := rVotedTipVoltage_R{robot_num}_V;")
    lines.append(f"    vecY_Meas[2] := rVotedGunForce_R{robot_num}_kN;")
    lines.append(f"    vecY_Meas[3] := rVotedArmDeflection_R{robot_num}_um;")
    lines.append(f"    vecY_Meas[4] := rTempTermVal;")
    lines.append("")
    
    # 2. Input vector u
    lines.append(f"    (* Actuator Input Vector: u1 = I_weld^2 [kA^2], u2 = F_servo_demand [kN] *)")
    lines.append(f"    rTempAccumSum := rVotedCurrent_R{robot_num}_kA * rVotedCurrent_R{robot_num}_kA; (* u1 *)")
    lines.append(f"    rTempDiffVal  := rServoGunForceDemand_R{robot_num}_kN;                      (* u2 *)")
    lines.append("")

    # 3. State Prediction: vecX_Pred = matA_SS * vecX_StateEst + matB_SS * u
    lines.append(f"    (* State Vector Propagation: vecX_Pred = matA_SS * vecX_StateEst_R{robot_num} + matB_SS * u *)")
    for r in range(1, 9):
        terms = [f"(matA_SS[{r}, {c}] * vecX_StateEst_R{robot_num}[{c}])" for c in range(1, 9)]
        expr_a = " + ".join(terms)
        lines.append(f"    vecX_Pred[{r}] := {expr_a} + (matB_SS[{r}, 1] * rTempAccumSum) + (matB_SS[{r}, 2] * rTempDiffVal);")
    lines.append("")

    # 4. Output Prediction: vecY_Pred = matC_SS * vecX_Pred + matD_SS * u
    lines.append(f"    (* Output Measurement Prediction: vecY_Pred = matC_SS * vecX_Pred + matD_SS * u *)")
    for r in range(1, 5):
        terms = [f"(matC_SS[{r}, {c}] * vecX_Pred[{c}])" for c in range(1, 9)]
        expr_c = " + ".join(terms)
        lines.append(f"    vecY_Pred[{r}] := {expr_c} + (matD_SS[{r}, 1] * rTempAccumSum) + (matD_SS[{r}, 2] * rTempDiffVal);")
    lines.append("")

    # 5. Innovation residual error: vecInnovError = vecY_Meas - vecY_Pred
    lines.append(f"    (* Kalman Innovation Residual Error: e = y_meas - y_pred *)")
    for r in range(1, 5):
        lines.append(f"    vecInnovError[{r}] := vecY_Meas[{r}] - vecY_Pred[{r}];")
    lines.append("")

    # 6. Corrected State: vecX_StateEst = vecX_Pred + matL_Kalman * vecInnovError
    lines.append(f"    (* Luenberger / Kalman Observer Correction: x_est = x_pred + L * e *)")
    for r in range(1, 9):
        terms = [f"(matL_Kalman[{r}, {m}] * vecInnovError[{m}])" for m in range(1, 5)]
        expr_l = " + ".join(terms)
        lines.append(f"    vecX_StateEst_R{robot_num}[{r}] := vecX_Pred[{r}] + {expr_l};")
    lines.append("")

    # 7. Clamp states to physical boundaries
    lines.append(f"    (* Physical State Bound Clamping *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[1] < 15.0 THEN vecX_StateEst_R{robot_num}[1] := 15.0; END_IF; (* T_nugget min room temp *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[1] > 1850.0 THEN vecX_StateEst_R{robot_num}[1] := 1850.0; END_IF; (* T_nugget steel boiling *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[2] < 10.0 THEN vecX_StateEst_R{robot_num}[2] := 10.0; END_IF; (* T_cap chilled water min *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[2] > 750.0 THEN vecX_StateEst_R{robot_num}[2] := 750.0; END_IF; (* T_cap copper annealing *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[3] < 0.0 THEN vecX_StateEst_R{robot_num}[3] := 0.0; END_IF; (* d_nugget non-negative *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[3] > 10.0 THEN vecX_StateEst_R{robot_num}[3] := 10.0; END_IF; (* d_nugget max cap face *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[7] < 20.0 THEN vecX_StateEst_R{robot_num}[7] := 20.0; END_IF; (* R_dynamic min shunt *)")
    lines.append(f"    IF vecX_StateEst_R{robot_num}[7] > 350.0 THEN vecX_StateEst_R{robot_num}[7] := 350.0; END_IF; (* R_dynamic max open *)")
    lines.append(f"    rEstimatedNuggetDiameter_mm_R{robot_num} := vecX_StateEst_R{robot_num}[3];")
    lines.append("")

    # 8. Dynamic Resistance derivative tracking & expulsion spatter detection
    lines.append(f"    (* Real-Time Dynamic Resistance First and Second Time Derivatives *)")
    lines.append(f"    rDynamicResDeriv_dR_dt := vecX_StateEst_R{robot_num}[7] - rPreviousDynamicRes_uOhm;")
    lines.append(f"    rDynamicResDeriv_d2R_dt2 := rDynamicResDeriv_dR_dt - rPriorDeriv_dR_dt;")
    lines.append(f"    rPriorDeriv_dR_dt := rDynamicResDeriv_dR_dt;")
    lines.append(f"    rPreviousDynamicRes_uOhm := vecX_StateEst_R{robot_num}[7];")
    lines.append("")

    lines.append(f"    (* Ultra-Fast Expulsion Spatter Detection & Current Pinch-Off Response (< 2.0 ms) *)")
    lines.append(f"    IF (rDynamicResDeriv_dR_dt < rExpulsionThresholdDropRate) AND (vecX_StateEst_R{robot_num}[1] > 1250.0) AND (tMasterWeldPulseTimeAccumMs > 20) THEN")
    lines.append(f"        bExpulsionDetected_R{robot_num} := TRUE; (* Liquid steel expulsion collapse detected *)")
    lines.append(f"        tExpulsionPinchOffTimerMs := 1;")
    lines.append(f"        nExpulsionCountStationTotal := nExpulsionCountStationTotal + 1;")
    lines.append(f"        dwStatusWord4_QualityStatus := dwStatusWord4_QualityStatus OR 16#00000001; (* Expulsion flag bit 0 *)")
    lines.append(f"        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000010; (* Quality expulsion warning *)")
    lines.append(f"    END_IF;")
    lines.append("")

    lines.append(f"    (* High-Speed Current Pinch-Off Control Action *)")
    lines.append(f"    IF bExpulsionDetected_R{robot_num} AND (tExpulsionPinchOffTimerMs > 0) AND (tExpulsionPinchOffTimerMs <= 6) THEN")
    lines.append(f"        rMFDC_InverterPWM_Duty_R{robot_num}_Pct := rMFDC_InverterPWM_Duty_R{robot_num}_Pct * 0.45; (* Pinch-off current step-down *)")
    lines.append(f"        rServoGunForceDemand_R{robot_num}_kN := rServoGunForceDemand_R{robot_num}_kN + 0.75; (* Active forge pinch force *)")
    lines.append(f"        tExpulsionPinchOffTimerMs := tExpulsionPinchOffTimerMs + 1;")
    lines.append(f"    ELSIF tExpulsionPinchOffTimerMs > 6 THEN")
    lines.append(f"        tExpulsionPinchOffTimerMs := 0; (* Pinch-off dwell complete *)")
    lines.append(f"    END_IF;")
    lines.append("")

    # 9. Energy accumulation
    lines.append(f"    (* Real-Time Joulean Heat Energy Integration: E = integral( I^2 * R * dt ) *)")
    lines.append(f"    IF bMFDC_InverterFireGate_R{robot_num} THEN")
    lines.append(f"        rLastWeldEnergyJoules_R{robot_num} := rLastWeldEnergyJoules_R{robot_num} + (rVotedCurrent_R{robot_num}_kA * rVotedCurrent_R{robot_num}_kA * vecX_StateEst_R{robot_num}[7] * 0.001);")
    lines.append(f"        IF vecX_StateEst_R{robot_num}[7] > rLastWeldDynamicResPeak_uOhm_R{robot_num} THEN")
    lines.append(f"            rLastWeldDynamicResPeak_uOhm_R{robot_num} := vecX_StateEst_R{robot_num}[7];")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")

    # 10. Cap Wear Model
    lines.append(f"    (* Progressive Electrode Tip Diameter Wear Growth Model *)")
    lines.append(f"    rElectrodeCapFaceDiameter_R{robot_num}_mm := 6.00 + (INT_TO_REAL(nRobot{robot_num}_WeldCountSinceDress) * rCapWearPerSpotCoefficient);")
    lines.append(f"    IF rElectrodeCapFaceDiameter_R{robot_num}_mm >= rCapMaxAllowedDiameter_mm THEN")
    lines.append(f"        dwAlarmWord4_QualityWarnings := dwAlarmWord4_QualityWarnings OR 16#00000020; (* Tip dress required *)")
    lines.append(f"    END_IF;")
    lines.append("")
    return "\n".join(lines)

def generate_phase2_observer() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & DYNAMIC UIR RESISTANCE ENGINE     *)")
    lines.append("(* Explicit 8x8 State-Space Matrix Multiplication, Kalman Innovation Correction, Expulsion Pinch-Off   *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    
    for r_num in range(1, 5):
        lines.append(generate_observer_robot(r_num))
        
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_observer()
    print(f"Generated Phase 2 Observer Block: {len(content):,} characters")
