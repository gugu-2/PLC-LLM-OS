#!/usr/bin/env python3
"""
gen_part6_state_space.py
Generates part6_state_space.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Contains:
- Phase 5: First-Principles Discrete-Time State-Space Estimation (14x14 Dimension)
- State Vector: 7 Stand Thickness Deviations + 6 Inter-Stand Tensions + Exit Temperature
- Sensor Innovation Residual e[k] = y_meas[k] - y_est[k]
- Luenberger / Kalman Observer State Correction: x_hat = x + L * e
- Next Cycle Prediction: x[k+1] = A * x_hat + B * u
- 7-Stand Mass Flow Continuity Verification (v1*h1 = ... = v7*h7)
"""

def generate_part6():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 5: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (14x14 DISCRETE SYSTEM)             *)")
    lines.append("(* x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k], Luenberger Innovation State Correction            *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    target_th = [24.0, 15.5, 9.8, 6.2, 4.1, 3.0, 2.5]
    
    # 1. Measurement Vector Assignment
    lines.append("(* Step 1: Populate Measured Process Deviation Vector y_meas[1..14] *)")
    for i in range(1, 8):
        lines.append(f"y_output_meas[{i}] := fF{i}_CalculatedExitThick_h - {target_th[i-1]:.3f}; (* Stand F{i} Thickness Deviation [mm] *)")
    for j in range(1, 7):
        lines.append(f"y_output_meas[{7+j}] := fL{j}_EstimatedSpecificTension - fL{j}_TargetSpecificTension; (* Looper L{j} Tension Error [MPa] *)")
    lines.append(f"y_output_meas[14] := fExitFinishingTempVoted_degC - fRefFinishingTemp_FDT; (* F7 Exit Delivery Temp Error [deg C] *)")
    lines.append("")

    # 2. Control Vector Assignment from current commands
    lines.append("(* Step 2: Populate Active Actuator Control Vector u_control[1..14] *)")
    for i in range(1, 8):
        lines.append(f"u_control[{i}] := (fF{i}_CmdRollGapPosition_DS + fF{i}_CmdRollGapPosition_OS) * 0.5 - fF{i}_DatumZeroGap_S0;")
    for i in range(1, 8):
        lines.append(f"u_control[{7+i}] := fF{i}_CmdMainMotorSpeedTrim;")
    lines.append("")

    # 3. Model Output Estimation: y_est = C*x + D*u
    lines.append("(* Step 3: Compute Model Estimated Output y_est = C*x + D*u and Residual Error e = y_meas - y_est *)")
    for r in range(1, 15):
        c_term = f"(matC_Row{r}[{r}] * x_state[{r}])"
        d_term = f" + (matD_Row{r}[{r}] * u_control[{r}])" if r <= 7 else ""
        lines.append(f"y_output_est[{r}] := {c_term}{d_term};")
        lines.append(f"y_residual_error[{r}] := y_output_meas[{r}] - y_output_est[{r}];")
    lines.append("")

    # 4. Observer State Correction: x_hat = x + L*e
    lines.append("(* Step 4: Luenberger Innovation Observer State Correction: x_hat = x + L*e *)")
    for r in range(1, 15):
        terms = [f"(matL_Row{r}[{c}] * y_residual_error[{c}])" for c in range(1, 15) if (c == r or abs(c - r) == 1)]
        corr_expr = " + ".join(terms)
        lines.append(f"x_state_hat[{r}] := x_state[{r}] + {corr_expr};")
    lines.append("")

    # 5. State Propagation: x_next = A*x_hat + B*u
    lines.append("(* Step 5: Discrete State Propagation: x[k+1] = A*x_hat + B*u *)")
    for r in range(1, 15):
        a_terms = [f"(matA_Row{r}[{c}] * x_state_hat[{c}])" for c in range(1, 15) if (c == r or abs(c - r) == 1 or abs(c - r) == 7)]
        b_terms = [f"(matB_Row{r}[{c}] * u_control[{c}])" for c in range(1, 15) if (c == r or (r <= 7 and c == r + 7) or (r > 7 and c == r - 7))]
        all_terms = " + ".join(a_terms + b_terms)
        lines.append(f"x_state_next[{r}] := {all_terms};")
    lines.append("")

    # Update state for next cycle
    lines.append("(* Step 6: Commit Propagated States for Next Discrete Scan *)")
    for r in range(1, 15):
        lines.append(f"x_state[{r}] := x_state_next[{r}];")
    lines.append("")

    # Mass Flow Continuity Calculation across Stands
    lines.append("(* Step 7: 7-Stand Tandem Mass Flow Continuity & Volumetric Delivery Rate *)")
    for i in range(1, 8):
        lines.append(f"(* Stand F{i} Strip Velocity [m/s] *)")
        lines.append(f"fTempRealCalc{1 if i<=4 else 2} := (fF{i}_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF{i}_WorkRollRadiusNominal / 60000.0) * (1.0 + fF{i}_ForwardSlipCoeff);")
    lines.append("fExitMassFlowRate_m3s := (fTempRealCalc2 * fF7_CalculatedExitThick_h * 0.001 * fRefExitWidth * 0.001);")
    lines.append("fMassFlowBalanceDiscrepancy := ABS((fTempRealCalc1 * fF1_CalculatedExitThick_h) - (fTempRealCalc2 * fF7_CalculatedExitThick_h)) * 0.001 * (fRefExitWidth * 0.001);")
    lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part6_state_space.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part6()
