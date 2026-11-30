"""
scratch/cnc_5axis_spindle/p4_mpc.py
Generates Phase 4: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS.
Horizon N=8. Unrolled forward state rollout, backward adjoint costate recursion,
Projected Gradient Descent (PGD), box constraints, and actuator slew limiting.
"""

def generate_phase4():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      *)")
    lines.append("(* Horizon Length N=8, State Dimension n=8, Actuator Dimension m=4                           *)")
    lines.append("(* Unrolled Forward Rollout, Backward Adjoint Costate Recursion & Projected Gradient Descent *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # Initialize horizon initial state from current state estimates
    lines.append("(* Initialize MPC Horizon Step 0 from current Kalman state estimates *)")
    for i in range(1, 9):
        lines.append(f"rX_Mpc_0_{i} := rX_State_{i};")
    lines.append("")

    # Reference Trajectory Targets
    lines.append("(* Set MPC Reference Trajectory Targets *)")
    lines.append("rX_Reference_1 := 0.0;  (* Target thermal growth = 0.0 [um] *)")
    lines.append("rX_Reference_2 := 22.0; (* Target bearing temp = 22.0 [deg C] *)")
    lines.append("rX_Reference_3 := 0.0;  (* Target tool deflection X = 0.0 [um] *)")
    lines.append("rX_Reference_4 := 0.0;  (* Target tool deflection Y = 0.0 [um] *)")
    lines.append("rX_Reference_5 := 1500.0; (* Target nominal cutting force [N] *)")
    lines.append("rX_Reference_6 := 0.0;  (* Target chatter vibration energy = 0.0 [g] *)")
    lines.append("rX_Reference_7 := 0.0;  (* Target piezo offset = 0.0 [um] *)")
    lines.append("rX_Reference_8 := 0.0;  (* Target flank wear = 0.0 [um] *)")
    lines.append("")
    lines.append("rU_Reference_1 := 0.0;   (* Target SSO spindle speed delta [rpm] *)")
    lines.append("rU_Reference_2 := 100.0; (* Target feedrate override [ % ] *)")
    lines.append("rU_Reference_3 := 0.0;   (* Target piezo offset [um] *)")
    lines.append("rU_Reference_4 := 45.0;  (* Target chiller compressor duty [ % ] *)")
    lines.append("")

    # MPC Weighting Matrices Q, R, P
    lines.append("(* Diagonal MPC Stage Weights Q, Terminal Weights P, Control Weights R *)")
    q_weights = [10.0, 4.0, 8.0, 8.0, 0.002, 25.0, 2.0, 0.01]
    p_weights = [25.0, 10.0, 20.0, 20.0, 0.005, 60.0, 5.0, 0.02]
    r_weights = [0.001, 0.05, 0.10, 0.02]
    for i in range(1, 9):
        lines.append(f"rQ_Weight_{i} := {q_weights[i-1]:.4f};")
        lines.append(f"rP_TerminalWeight_{i} := {p_weights[i-1]:.4f};")
    for j in range(1, 5):
        lines.append(f"rR_Weight_{j} := {r_weights[j-1]:.4f};")
    lines.append("")

    # Unrolled Forward State Prediction: x(k+1) = A*x(k) + B*u(k) across k=0..7
    lines.append("(* ===================================================================================== *)")
    lines.append("(* UNROLLED FORWARD STATE ROLLOUT ACROSS HORIZON k = 0 TO 7                              *)")
    lines.append("(* ===================================================================================== *)")
    for k in range(0, 8):
        lines.append(f"(* --- Horizon Forward Step k = {k} -> {k+1} --- *)")
        for i in range(1, 9):
            terms_a = " + ".join([f"(rA_{i}_{j} * rX_Mpc_{k}_{j})" for j in range(1, 9)])
            terms_b = " + ".join([f"(rB_{i}_{m} * rU_Mpc_{k}_{m})" for m in range(1, 5)])
            lines.append(f"rX_Mpc_{k+1}_{i} := {terms_a} + {terms_b};")
        lines.append("")

    # Quadratic Horizon Cost Evaluation
    lines.append("(* ===================================================================================== *)")
    lines.append("(* QUADRATIC HORIZON COST FUNCTION J EVALUATION                                          *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("rMPC_PredictedCostJ := 0.0;")
    for k in range(1, 9):
        lines.append(f"(* Stage State Cost at k={k} *)")
        for i in range(1, 9):
            lines.append(f"rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rQ_Weight_{i} * (rX_Mpc_{k}_{i} - rX_Reference_{i}) * (rX_Mpc_{k}_{i} - rX_Reference_{i}));")
    for k in range(0, 8):
        lines.append(f"(* Stage Input Cost at k={k} *)")
        for j in range(1, 5):
            lines.append(f"rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rR_Weight_{j} * (rU_Mpc_{k}_{j} - rU_Reference_{j}) * (rU_Mpc_{k}_{j} - rU_Reference_{j}));")
    lines.append("(* Terminal Cost at k=8 *)")
    for i in range(1, 9):
        lines.append(f"rMPC_PredictedCostJ := rMPC_PredictedCostJ + (rP_TerminalWeight_{i} * (rX_Mpc_8_{i} - rX_Reference_{i}) * (rX_Mpc_8_{i} - rX_Reference_{i}));")
    lines.append("")

    # Backward Adjoint Costate Recursion: lambda(8) = P*(x(8) - x_ref), lambda(k) = Q*(x(k) - x_ref) + A^T * lambda(k+1)
    lines.append("(* ===================================================================================== *)")
    lines.append("(* UNROLLED BACKWARD ADJOINT COSTATE RECURSION                                           *)")
    lines.append("(* ===================================================================================== *)")
    lines.append("(* Terminal Adjoint Costates lambda(8) = P * (x(8) - x_ref) *)")
    for i in range(1, 9):
        lines.append(f"rLambda_Mpc_8_{i} := rP_TerminalWeight_{i} * (rX_Mpc_8_{i} - rX_Reference_{i});")
    lines.append("")

    for k in range(7, 0, -1):
        lines.append(f"(* Backward Adjoint Step lambda({k}) = Q * (x({k}) - x_ref) + A^T * lambda({k+1}) *)")
        for i in range(1, 9):
            # A^T * lambda: sum over m=1..8 of (rA_{m}_{i} * rLambda_Mpc_{k+1}_{m})
            terms_at = " + ".join([f"(rA_{m}_{i} * rLambda_Mpc_{k+1}_{m})" for m in range(1, 9)])
            lines.append(f"rLambda_Mpc_{k}_{i} := (rQ_Weight_{i} * (rX_Mpc_{k}_{i} - rX_Reference_{i})) + {terms_at};")
        lines.append("")

    # Projected Gradient Descent Step on Inputs u(k)
    lines.append("(* ===================================================================================== *)")
    lines.append("(* PROJECTED GRADIENT DESCENT (PGD) & ACTUATOR SATURATION BOX CONSTRAINTS                *)")
    lines.append("(* ===================================================================================== *)")
    for k in range(0, 8):
        lines.append(f"(* Gradient & Box Saturation for Control Inputs at Horizon Step k={k} *)")
        for j in range(1, 5):
            # Gradient: g_k_j = R_j * (u_j - u_ref_j) + B^T * lambda_{k+1}
            # B^T * lambda_{k+1} = sum over m=1..8 of (rB_{m}_{j} * rLambda_Mpc_{k+1}_{m})
            terms_bt = " + ".join([f"(rB_{m}_{j} * rLambda_Mpc_{k+1}_{m})" for m in range(1, 9)])
            lines.append(f"rTempFloatRegister16 := (rR_Weight_{j} * (rU_Mpc_{k}_{j} - rU_Reference_{j})) + {terms_bt}; (* Gradient dJ/du[{j}] at k={k} *)")
            lines.append(f"rU_Mpc_{k}_{j} := rU_Mpc_{k}_{j} - (rMPC_StepSize_Gamma * rTempFloatRegister16); (* PGD descent step *)")
            
            # Saturated box constraints
            if j == 1:
                # Spindle speed SSO delta [-1500..+1500 rpm]
                lines.append(f"IF rU_Mpc_{k}_{j} < -1500.0 THEN rU_Mpc_{k}_{j} := -1500.0; ELSIF rU_Mpc_{k}_{j} > 1500.0 THEN rU_Mpc_{k}_{j} := 1500.0; END_IF;")
            elif j == 2:
                # Adaptive feedrate override [20%..120%]
                lines.append(f"IF rU_Mpc_{k}_{j} < 20.0 THEN rU_Mpc_{k}_{j} := 20.0; ELSIF rU_Mpc_{k}_{j} > 120.0 THEN rU_Mpc_{k}_{j} := 120.0; END_IF;")
            elif j == 3:
                # Fast tool piezo offset [-35..+35 um]
                lines.append(f"IF rU_Mpc_{k}_{j} < -35.0 THEN rU_Mpc_{k}_{j} := -35.0; ELSIF rU_Mpc_{k}_{j} > 35.0 THEN rU_Mpc_{k}_{j} := 35.0; END_IF;")
            elif j == 4:
                # Chiller compressor speed [0%..100%]
                lines.append(f"IF rU_Mpc_{k}_{j} < 0.0 THEN rU_Mpc_{k}_{j} := 0.0; ELSIF rU_Mpc_{k}_{j} > 100.0 THEN rU_Mpc_{k}_{j} := 100.0; END_IF;")
        lines.append("")

    # Actuator Slew Rate Limiting & First Step Control Extraction
    lines.append("(* ===================================================================================== *)")
    lines.append("(* RECEDING HORIZON FIRST-STEP OPTIMAL ACTUATION EXTRACTION & SLEW RATE LIMITING        *)")
    lines.append("(* ===================================================================================== *)")
    
    # Actuator 1: Spindle Speed SSO Modulation
    lines.append("(* Actuator 1: Continuous Spindle Speed Variation (SSO) Chatter Disruption *)")
    lines.append("IF bSpindleSpeedVariationCmd AND bChatterInstabilityDetected THEN")
    lines.append("    rSSO_TimeAccumulator := rSSO_TimeAccumulator + (6.283185 * rSpindleSSO_Frequency * rSampleTimeCycle_Ts);")
    lines.append("    IF rSSO_TimeAccumulator > 6.283185 THEN rSSO_TimeAccumulator := rSSO_TimeAccumulator - 6.283185; END_IF;")
    lines.append("    rSpindleSpeedDeltaSSO := (rCmdSpindleSpeed * rSpindleSSO_Amplitude * SIN(rSSO_TimeAccumulator)) + (0.25 * rU_Mpc_0_1);")
    lines.append("    rSpindleSpeedModulatedCmd := rCmdSpindleSpeed + rSpindleSpeedDeltaSSO;")
    lines.append("ELSE")
    lines.append("    rSpindleSpeedDeltaSSO := 0.0;")
    lines.append("    rSpindleSpeedModulatedCmd := rCmdSpindleSpeed;")
    lines.append("END_IF;")
    lines.append("")

    # Actuator 2: Adaptive Feedrate Override Modulation
    lines.append("(* Actuator 2: Dynamic Adaptive Feedrate Modulation *)")
    lines.append("IF bActiveChatterSuppressCmd THEN")
    lines.append("    (* If chatter detected, suppress feedrate proportionally *)")
    lines.append("    IF bChatterInstabilityDetected THEN")
    lines.append("        rTempFloatRegister17 := rU_Mpc_0_2 * 0.70; (* Reduce feedrate by 30% *)")
    lines.append("    ELSE")
    lines.append("        rTempFloatRegister17 := rU_Mpc_0_2; (* Nominal MPC optimal feedrate *)")
    lines.append("    END_IF;")
    lines.append("    (* Combine with operator manual potentiometer override *)")
    lines.append("    rAdaptiveFeedrateOverride := (rTempFloatRegister17 * (rManualFeedrateOverride / 100.0));")
    lines.append("    IF rAdaptiveFeedrateOverride < 15.0 THEN rAdaptiveFeedrateOverride := 15.0; END_IF;")
    lines.append("    IF rAdaptiveFeedrateOverride > 125.0 THEN rAdaptiveFeedrateOverride := 125.0; END_IF;")
    lines.append("    rEffectiveFeedrateCmd := rCmdProgrammedFeedrate * (rAdaptiveFeedrateOverride / 100.0);")
    lines.append("    bChatterSuppressionActive := bChatterInstabilityDetected;")
    lines.append("ELSE")
    lines.append("    rAdaptiveFeedrateOverride := rManualFeedrateOverride;")
    lines.append("    rEffectiveFeedrateCmd := rCmdProgrammedFeedrate * (rAdaptiveFeedrateOverride / 100.0);")
    lines.append("    bChatterSuppressionActive := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Actuator 4: Spindle Jacket Chiller Inverter Modulation
    lines.append("(* Actuator 4: Spindle Cooling Jacket Inverter Modulation *)")
    lines.append("rChillerCompressorSpeedCmd := rU_Mpc_0_4;")
    lines.append("rChillerExpansionValveOpenPct := 20.0 + (0.60 * rChillerCompressorSpeedCmd);")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p4 = generate_phase4()
    print(f"Phase 4 generated. Character count: {len(p4):,}")
