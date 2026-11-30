#!/usr/bin/env python3
"""
gen_phase5_state_space.py
Generates Phase 5: First-Principles Cyber-Physical 8x8 Discrete State-Space System Propagation:
- Ingestion of continuous physical states into state vector x[k].
- Term-by-term unrolled state propagation: x[k+1] = A*x[k] + B*u[k].
- Term-by-term unrolled output synthesis: y[k] = C*x[k] + D*u[k].
- Discrete steady-state Kalman observer innovation residual: e = y_meas - y_est.
- Innovation feedback correction: x[k+1] = x[k+1] + L*e.
- Bounded clipping to preserve numerical stability and physical constraints.
"""

def generate_phase5_state_space() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 5: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE SYSTEM PROPAGATION           *)\n")
    parts.append("(* Computes unrolled state propagation x[k+1] = A*x[k] + B*u[k], output synthesis y[k] = C*x[k]   *)\n")
    parts.append("(* Kalman observer innovation injection x_corr = x + L*(y_meas - y_est), and stability bounding.  *)\n")
    parts.append("(* ============================================================================================== *)\n\n")

    # 5.1 Ingestion of Physical Measurements into State Vector x[k]
    parts.append("(* --- 5.1 Ingestion of Physical Measurements into State Vector x[k] --- *)\n")
    parts.append("r_StateVector_X[1] := r_BISRA_EstimatedThickness_H[1] - (i_rTargetExitThickness * 2.35); (* Stand 1 gauge error [um] *)\n")
    parts.append("r_StateVector_X[2] := o_rExitThickness_Voted - i_rTargetExitThickness;                 (* Stand 5 gauge error [um] *)\n")
    parts.append("r_StateVector_X[3] := i_rInterStandTension_S1S2_Meas - i_rTargetStripTension_S1S2;       (* Tension 1-2 error [kN] *)\n")
    parts.append("r_StateVector_X[4] := o_rTension_S4S5_Voted - i_rTargetStripTension_S4S5;               (* Tension 4-5 error [kN] *)\n")
    parts.append("r_StateVector_X[5] := r_FlatnessParam_Lambda2_Crown;                                   (* 2nd-order crown error [I-units] *)\n")
    parts.append("r_StateVector_X[6] := r_FlatnessParam_Lambda4_Quarter;                                 (* 4th-order quarter error [I-units] *)\n")
    parts.append("r_StateVector_X[7] := r_RollThermalCrownProfile[4];                                    (* Stand 5 WR center thermal crown [um] *)\n")
    parts.append("r_StateVector_X[8] := (r_ForwardSlipFactor[5] * 100.0) - 2.85;                        (* Delivery slip deviation [%] *)\n\n")

    # Ingestion of Control Vector u[k]
    parts.append("(* --- Ingestion of Actuator Trims into Control Vector u[k] --- *)\n")
    parts.append("r_ControlVector_U[1] := o_rStand1_HAGC_ServoCmd_DS;   (* Stand 1 gap trim [um] *)\n")
    parts.append("r_ControlVector_U[2] := o_rStand5_HAGC_ServoCmd_DS;   (* Stand 5 gap trim [um] *)\n")
    parts.append("r_ControlVector_U[3] := o_rStand1_SpeedTrim_RPM;      (* Stand 1 speed trim [rpm] *)\n")
    parts.append("r_ControlVector_U[4] := o_rStand5_SpeedTrim_RPM;      (* Stand 5 speed trim [rpm] *)\n")
    parts.append("r_ControlVector_U[5] := o_rStand5_WR_BendingCmd_DS;   (* WR bending trim [bar] *)\n")
    parts.append("r_ControlVector_U[6] := o_rStand5_IMR_ShiftCmd;       (* IMR shifting trim [mm] *)\n")
    parts.append("r_ControlVector_U[7] := r_CoolingZoneDutyCycle_PWM[16]; (* Center spray cooling trim [%] *)\n")
    parts.append("r_ControlVector_U[8] := 0.0;                          (* Entry back tension trim [kN] *)\n\n")

    # 5.2 Unrolled State Propagation x[k+1] = A * x[k] + B * u[k]
    parts.append("(* --- 5.2 Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] --- *)\n")
    state_names = [
        "Stand 1 Exit Gauge Deviation [um]",
        "Stand 5 Exit Gauge Deviation [um]",
        "Stand 1-2 Inter-Stand Tension Deviation [kN]",
        "Stand 4-5 Inter-Stand Tension Deviation [kN]",
        "Stand 5 2nd-Order Parabolic Flatness [I-units]",
        "Stand 5 4th-Order Quartic Flatness [I-units]",
        "Stand 5 Work Roll Thermal Crown [um]",
        "Stand 5 Delivery Forward Slip Deviation [%]"
    ]

    for i in range(1, 9):
        parts.append(f"(* Row {i}: {state_names[i-1]} *)\n")
        parts.append(f"r_StateVector_X_Next[{i}] := \n")
        # A terms
        a_line = "    (" + " + ".join([f"(a_StateMatrix_A[{i}, {j}] * r_StateVector_X[{j}])" for j in range(1, 9)]) + ") +\n"
        # B terms
        b_line = "    (" + " + ".join([f"(b_InputMatrix_B[{i}, {j}] * r_ControlVector_U[{j}])" for j in range(1, 9)]) + ");\n\n"
        parts.append(a_line)
        parts.append(b_line)

    # 5.3 Unrolled Output Synthesis: y[k] = C * x[k] + D * u[k]
    parts.append("(* --- 5.3 Unrolled Output Synthesis: y[k] = C*x[k] + D*u[k] --- *)\n")
    for i in range(1, 9):
        parts.append(f"(* Output Channel {i} *)\n")
        parts.append(f"r_OutputVector_Y[{i}] := \n")
        c_line = "    (" + " + ".join([f"(c_OutputMatrix_C[{i}, {j}] * r_StateVector_X[{j}])" for j in range(1, 9)]) + ");\n\n"
        parts.append(c_line)

    # 5.4 Kalman Observer Innovation & Feedback Correction
    parts.append("(* --- 5.4 Steady-State Kalman Observer Innovation & State Correction --- *)\n")
    parts.append("(* Innovation residual e = y_meas - y_est *)\n")
    for i in range(1, 9):
        parts.append(f"r_StateEstimationError[{i}] := r_StateVector_X[{i}] - r_OutputVector_Y[{i}];\n")
    parts.append("\n")

    parts.append("(* Innovation Correction Injection: x[k+1] = x[k+1] + L * e *)\n")
    for i in range(1, 9):
        parts.append(f"r_StateVector_X_Next[{i}] := r_StateVector_X_Next[{i}] + \n")
        l_line = "    (" + " + ".join([f"(r_KalmanObserverGain_L[{i}, {j}] * r_StateEstimationError[{j}])" for j in range(1, 9)]) + ");\n\n"
        parts.append(l_line)

    # 5.5 Saturation Clamping on Next State
    parts.append("(* --- 5.5 Physical Plausibility Saturation Clamping on Propagated States --- *)\n")
    bounds = [
        (-250.0, 250.0, "um"),
        (-150.0, 150.0, "um"),
        (-120.0, 120.0, "kN"),
        (-100.0, 100.0, "kN"),
        (-80.0, 80.0, "I-units"),
        (-60.0, 60.0, "I-units"),
        (-40.0, 250.0, "um"),
        (-4.0, 10.0, "%")
    ]
    for i in range(1, 9):
        b_min, b_max, u = bounds[i-1]
        parts.append(f"IF r_StateVector_X_Next[{i}] < {b_min:.1f} THEN\n")
        parts.append(f"    r_StateVector_X_Next[{i}] := {b_min:.1f};\n")
        parts.append(f"ELSIF r_StateVector_X_Next[{i}] > {b_max:.1f} THEN\n")
        parts.append(f"    r_StateVector_X_Next[{i}] := {b_max:.1f};\n")
        parts.append(f"END_IF;\n")
    parts.append("\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase5_state_space()
    with open("scratch/cold_rolling_5stand/part6_state_space.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part6_state_space.st ({len(content)} chars)")
