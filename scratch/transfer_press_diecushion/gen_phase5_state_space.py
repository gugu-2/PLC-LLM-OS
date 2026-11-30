#!/usr/bin/env python3
"""
gen_phase5_state_space.py
Generates Phase 4: First-Principles Cyber-Physical 8x8 Discrete State-Space Observer & Dynamic Estimator.
Fully explicit matrix vector multiplication without truncations or hidden loops.
"""

def generate_state_space() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 4: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE OBSERVER & ESTIMATOR       *)\n")
    lines.append("(* Explicit Discrete State Propagation:                                                          *)\n")
    lines.append("(*   y[k]   = C * x[k] + D * u[k]                                                                *)\n")
    lines.append("(*   e[k]   = z[k] - y[k]                                                                        *)\n")
    lines.append("(*   x[k+1] = A * x[k] + B * u[k] + K * e[k]                                                     *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    # 4.1 Assemble Active Input Vector U(8x1)
    lines.append("(* --- 4.1 Assemble Active Input Control Vector U (8x1) --- *)\n")
    lines.append("r_InputVector_U[1] := r_SlideServoValveCommand_LF + r_TiltComp_Trim_LF + r_ControlVector_U_Opt[1];\n")
    lines.append("r_InputVector_U[2] := r_SlideServoValveCommand_RF + r_TiltComp_Trim_RF + r_ControlVector_U_Opt[2];\n")
    lines.append("r_InputVector_U[3] := r_SlideServoValveCommand_LR + r_TiltComp_Trim_LR + r_ControlVector_U_Opt[3];\n")
    lines.append("r_InputVector_U[4] := r_SlideServoValveCommand_RR + r_TiltComp_Trim_RR + r_ControlVector_U_Opt[4];\n")
    lines.append("r_InputVector_U[5] := ((r_CushionServoValveCommand_P1 + r_CushionServoValveCommand_P2 + r_CushionServoValveCommand_P3 + r_CushionServoValveCommand_P4 +\n")
    lines.append("                       r_CushionServoValveCommand_P5 + r_CushionServoValveCommand_P6 + r_CushionServoValveCommand_P7 + r_CushionServoValveCommand_P8) * 0.125) + r_ControlVector_U_Opt[5];\n")
    lines.append("r_InputVector_U[6] := ((r_SlideTiltAngle_Roll_X + r_SlideTiltAngle_Pitch_Y) * 2.50) + r_ControlVector_U_Opt[6];\n")
    lines.append("r_InputVector_U[7] := (r_TransferTrackingError_X * 0.45) + r_ControlVector_U_Opt[7];\n")
    lines.append("r_InputVector_U[8] := ((r_HydraulicOilTemperature - 45.0) * 2.20) + r_ControlVector_U_Opt[8];\n\n")

    # Clamp control inputs to physical saturation limits
    for i in range(1, 9):
        lines.append(f"IF r_InputVector_U[{i}] < r_ActuatorLowerSaturation_UMin[{i}] THEN\n")
        lines.append(f"    r_InputVector_U[{i}] := r_ActuatorLowerSaturation_UMin[{i}];\n")
        lines.append(f"ELSIF r_InputVector_U[{i}] > r_ActuatorUpperSaturation_UMax[{i}] THEN\n")
        lines.append(f"    r_InputVector_U[{i}] := r_ActuatorUpperSaturation_UMax[{i}];\n")
        lines.append(f"END_IF;\n")
    lines.append("\n")

    # 4.2 Assemble Real-World Measurement Vector Z(8x1)
    lines.append("(* --- 4.2 Assemble Filtered Plant Measurement Vector Z (8x1) --- *)\n")
    lines.append("r_PlantMeasurement_Z[1] := r_SlideLinearEncoderPos_TMR_ChA - r_RecipeBottomDeadCenter_BDC; (* Position error relative to BDC [mm] *)\n")
    lines.append("r_PlantMeasurement_Z[2] := r_SlideVelocityMeasured; (* Slide velocity [mm/s] *)\n")
    lines.append("r_PlantMeasurement_Z[3] := (r_SlideCylinderPressure_LF + r_SlideCylinderPressure_RF + r_SlideCylinderPressure_LR + r_SlideCylinderPressure_RR) * 0.25; (* Cap pressure [bar] *)\n")
    lines.append("r_PlantMeasurement_Z[4] := r_SlideTiltAngle_Roll_X; (* Roll tilt [mm/m] *)\n")
    lines.append("r_PlantMeasurement_Z[5] := r_SlideTiltAngle_Pitch_Y; (* Pitch tilt [mm/m] *)\n")
    lines.append("r_PlantMeasurement_Z[6] := r_EstimatedCushionTotalForce - r_RecipeCushionHoldForceBase; (* Cushion net force deviation [kN] *)\n")
    lines.append("r_PlantMeasurement_Z[7] := r_TransferTrackingError_X * 0.15; (* Transfer sync error mapped to angle [deg] *)\n")
    lines.append("r_PlantMeasurement_Z[8] := r_HydraulicOilTemperature - 45.0; (* Thermal state deviation [deg C] *)\n\n")

    # 4.3 Compute Predicted Output Y(8x1)
    lines.append("(* --- 4.3 Compute Estimated Measurement Output Vector Y = C * X + D * U --- *)\n")
    for i in range(1, 9):
        c_terms = " + ".join([f"(c_OutputMatrix_C[{i}, {j}] * r_StateVector_X[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(d_Feedthrough_D[{i}, {j}] * r_InputVector_U[{j}])" for j in range(1, 9)])
        lines.append(f"r_OutputVector_Y[{i}] := ({c_terms}) + ({d_terms});\n")
    lines.append("\n")

    # 4.4 Compute Measurement Innovation Residual Vector E(8x1)
    lines.append("(* --- 4.4 Compute Kalman Innovation Residual Vector E = Z - Y --- *)\n")
    for i in range(1, 9):
        lines.append(f"r_InnovationVector_E[{i}] := r_PlantMeasurement_Z[{i}] - r_OutputVector_Y[{i}];\n")
    lines.append("\n")

    # 4.5 Propagate Discrete State Vector X_Next(8x1) = A * X + B * U + K * E
    lines.append("(* --- 4.5 State Propagation: X_Next = A * X + B * U + K * E --- *)\n")
    for i in range(1, 9):
        a_terms = " + ".join([f"(a_StateMatrix_A[{i}, {j}] * r_StateVector_X[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(b_InputMatrix_B[{i}, {j}] * r_InputVector_U[{j}])" for j in range(1, 9)])
        k_terms = " + ".join([f"(k_KalmanGain_K[{i}, {j}] * r_InnovationVector_E[{j}])" for j in range(1, 9)])
        lines.append(f"r_StateVector_X_Next[{i}] := ({a_terms}) +\n")
        lines.append(f"                           ({b_terms}) +\n")
        lines.append(f"                           ({k_terms});\n\n")

    # 4.6 Update Current State Vector
    lines.append("(* --- 4.6 State Vector Update & Numerical Anti-Divergence Bound Protection --- *)\n")
    for i in range(1, 9):
        lines.append(f"IF ABS(r_StateVector_X_Next[{i}]) > 100000.0 THEN\n")
        lines.append(f"    r_StateVector_X[{i}] := 0.0; (* Numerical reset if diverged *)\n")
        lines.append(f"ELSE\n")
        lines.append(f"    r_StateVector_X[{i}] := r_StateVector_X_Next[{i}];\n")
        lines.append(f"END_IF;\n")
    lines.append("\n")

    # 4.7 Cyber-Physical Derived Energy Metrics
    lines.append("(* --- 4.7 Cyber-Physical Derived Kinetic & Stamping Energy --- *)\n")
    lines.append("(* Ram mass M = 120,000 kg (120 metric tons). Kinetic Energy: Ek = 0.5 * M * v^2 [kJ] *)\n")
    lines.append("r_TempScalar_D := r_SlideVelocityMeasured * 0.001; (* Convert [mm/s] to [m/s] *)\n")
    lines.append("r_EstimatedRamKineticEnergy := 0.50 * 120000.0 * (r_TempScalar_D * r_TempScalar_D) * 0.001; (* [kJ] *)\n\n")

    lines.append("(* Forming work per stroke integration [kJ] *)\n")
    lines.append("IF (r_EstimatedPressTotalTonnage > 500.0) AND (r_SlideVelocityMeasured < 0.0) THEN\n")
    lines.append("    r_EstimatedFormingWorkPerStroke := r_EstimatedFormingWorkPerStroke + (r_EstimatedPressTotalTonnage * ABS(r_SlideVelocityMeasured) * 0.001 * r_TaskScanTime_DeltaT);\n")
    lines.append("END_IF;\n")
    lines.append("IF (r_PressCrankVirtualAngle < 15.0) THEN\n")
    lines.append("    r_EstimatedFormingWorkPerStroke := 0.0; (* Reset at TDC *)\n")
    lines.append("END_IF;\n\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_state_space()
    with open("scratch/transfer_press_diecushion/part5_state_space.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part5_state_space.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
