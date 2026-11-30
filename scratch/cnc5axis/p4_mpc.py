"""
scratch/cnc5axis/p4_mpc.py
Generates Phase 4: Receding-Horizon Model Predictive Control (MPC) with Horizon N=8.
Features:
- Unrolled forward state trajectory prediction across N=8 stages (64 state equations)
- Backward adjoint costate vector recursion (lambda_k = A^T * lambda_k+1 + Q * e_k)
- Projected Gradient Descent (PGD) optimization with unrolled gradient steps
- Box constraints & slew-rate limiting across all 4 control actuators
"""

def generate_phase4():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      *)")
    lines.append("(* Horizon N=8 Stages, State Dim nx=8, Control Dim nu=4                                      *)")
    lines.append("(* State Pen: Q=diag([150.0, 10.0, 10.0, 5.0, 0.05, 120.0, 80.0, 2.0])                     *)")
    lines.append("(* Input Pen: R=diag([0.15, 0.50, 0.02, 0.08]), R_delta=diag([0.8, 2.5, 0.1, 0.4])         *)")
    lines.append("(* Terminal Cost: P=2.5 * Q                                                                  *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    # Weight matrices initialization
    Q_weights = [150.0, 10.0, 10.0, 5.0, 0.05, 120.0, 80.0, 2.0]
    R_weights = [0.15, 0.50, 0.02, 0.08]
    R_delta_weights = [0.80, 2.50, 0.10, 0.40]
    P_weights = [w * 2.5 for w in Q_weights]
    
    lines.append("(* Setup Quadratic Cost Diagonal Weight Matrices *)")
    for i, w in enumerate(Q_weights):
        lines.append(f"aMPC_Weight_Q[{i+1}] := {w:.4f};")
    for m, w in enumerate(R_weights):
        lines.append(f"aMPC_Weight_R[{m+1}] := {w:.4f};")
    for m, w in enumerate(R_delta_weights):
        lines.append(f"aMPC_Weight_R_delta[{m+1}] := {w:.4f};")
    for i, w in enumerate(P_weights):
        lines.append(f"aMPC_Weight_P_terminal[{i+1}] := {w:.4f};")
    lines.append("")
    
    # State references across horizon
    lines.append("(* Setup State Reference Trajectory x_ref[0..8] across Horizon *)")
    lines.append("FOR kHorizonIterator := 0 TO 8 DO")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 1] := 0.0;     (* Target nose thermal growth = 0.0 [um] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 2] := 22.0;    (* Target front bearing temp = 22.0 [deg C] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 3] := 22.0;    (* Target rear bearing temp = 22.0 [deg C] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 4] := 25.0;    (* Target stator core temp = 25.0 [deg C] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 5] := 1200.0;  (* Target cutting force magnitude [N] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 6] := 0.20;    (* Target chatter vibration < 0.20 [g] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 7] := 0.0;     (* Target ballscrew thermal elongation = 0.0 [um] *)")
    lines.append("    aMPC_StateReference_xref[kHorizonIterator, 8] := 1.85;    (* Target chiller heat extraction = 1.85 [kW] *)")
    lines.append("END_FOR;")
    lines.append("")
    
    # Initialize Stage 0 state from observer state
    lines.append("(* Stage 0 Initial State Boundary Condition from Observer State *)")
    for i in range(8):
        lines.append(f"aMPC_Trajectory_x[0, {i+1}] := aStateVector_x[{i+1}];")
    lines.append("")
    
    # 1 full unrolled PGD iteration
    lines.append("(* ========================================================================= *)")
    lines.append("(* MPC PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION PASS                    *)")
    lines.append("(* ========================================================================= *)")
    lines.append("")
    
    # Forward state prediction across stages 0 to 7
    lines.append("(* --- Step 1: Unrolled Forward State Trajectory Propagation (Stages 0..7) --- *)")
    for k in range(8):
        lines.append(f"(* Stage k = {k} -> Stage k+1 = {k+1} State Evolution *)")
        for i in range(8):
            terms_A = [f"aStateSpace_A[{i+1}, {j+1}] * aMPC_Trajectory_x[{k}, {j+1}]" for j in range(8)]
            terms_B = [f"aStateSpace_B[{i+1}, {m+1}] * aMPC_Control_u[{k}, {m+1}]" for m in range(4)]
            expr_A = " + ".join(terms_A)
            expr_B = " + ".join(terms_B)
            lines.append(f"aMPC_Trajectory_x[{k+1}, {i+1}] := ({expr_A})")
            lines.append(f"    + ({expr_B});")
        lines.append("")
        
    # Cost accumulation
    lines.append("(* --- Step 2: Quadratic Horizon Tracking Cost Evaluation --- *)")
    lines.append("rMPC_TotalObjectiveCost := 0.0;")
    for k in range(8):
        lines.append(f"(* Stage k = {k} Quadratic Stage Cost *)")
        for i in range(8):
            lines.append(f"rTempFloatRegister1 := aMPC_Trajectory_x[{k}, {i+1}] - aMPC_StateReference_xref[{k}, {i+1}];")
            lines.append(f"rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_Q[{i+1}] * rTempFloatRegister1 * rTempFloatRegister1;")
        for m in range(4):
            lines.append(f"rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R[{m+1}] * aMPC_Control_u[{k}, {m+1}] * aMPC_Control_u[{k}, {m+1}];")
            if k > 0:
                lines.append(f"rTempFloatRegister2 := aMPC_Control_u[{k}, {m+1}] - aMPC_Control_u[{k-1}, {m+1}];")
                lines.append(f"rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_R_delta[{m+1}] * rTempFloatRegister2 * rTempFloatRegister2;")
        lines.append("")
        
    # Terminal cost at stage 8
    lines.append("(* Terminal Stage k = 8 State Penalty Cost *)")
    for i in range(8):
        lines.append(f"rTempFloatRegister1 := aMPC_Trajectory_x[8, {i+1}] - aMPC_StateReference_xref[8, {i+1}];")
        lines.append(f"rMPC_TotalObjectiveCost := rMPC_TotalObjectiveCost + aMPC_Weight_P_terminal[{i+1}] * rTempFloatRegister1 * rTempFloatRegister1;")
    lines.append("")
    
    # Backward adjoint costate propagation: lambda_8 = P * (x_8 - x_ref_8)
    lines.append("(* --- Step 3: Backward Adjoint Costate Vector Recursion --- *)")
    lines.append("(* Terminal Costate Boundary Condition: lambda[8] = P * (x[8] - x_ref[8]) *)")
    for i in range(8):
        lines.append(f"aMPC_AdjointCostate_lambda[8, {i+1}] := aMPC_Weight_P_terminal[{i+1}] * (aMPC_Trajectory_x[8, {i+1}] - aMPC_StateReference_xref[8, {i+1}]);")
    lines.append("")
    
    # Costate recursion: lambda_k = A^T * lambda_{k+1} + Q * (x_k - x_ref_k) for k = 7 down to 0
    for k in range(7, -1, -1):
        lines.append(f"(* Backward Adjoint Costate Recursion Stage k = {k}: lambda[{k}] = A^T * lambda[{k+1}] + Q * e[{k}] *)")
        for i in range(8):
            terms_AT = [f"aStateSpace_A[{j+1}, {i+1}] * aMPC_AdjointCostate_lambda[{k+1}, {j+1}]" for j in range(8)]
            expr_AT = " + ".join(terms_AT)
            lines.append(f"aMPC_AdjointCostate_lambda[{k}, {i+1}] := ({expr_AT})")
            lines.append(f"    + (aMPC_Weight_Q[{i+1}] * (aMPC_Trajectory_x[{k}, {i+1}] - aMPC_StateReference_xref[{k}, {i+1}]));")
        lines.append("")
        
    # Projected Gradient Descent Update for each stage k = 0 to 7
    lines.append("(* --- Step 4: Projected Gradient Descent Step & Slew Clamping --- *)")
    actuator_bounds = [
        ("Valve", 1, 0.0, 100.0, 5.0),       # Chiller valve [%], slew 5 %/cycle
        ("Override", 2, 50.0, 120.0, 15.0),   # Feed override [%], slew 15 %/cycle
        ("SSV", 3, 0.0, 450.0, 50.0),         # SSV modulation [rpm], slew 50 rpm/cycle
        ("Coolant", 4, 10.0, 70.0, 10.0)      # Coolant pump [bar], slew 10 bar/cycle
    ]
    
    for k in range(8):
        lines.append(f"(* Stage k = {k} Actuator Control Updates *)")
        for name, m, u_min, u_max, slew in actuator_bounds:
            terms_BT = [f"aStateSpace_B[{i+1}, {m}] * aMPC_AdjointCostate_lambda[{k+1}, {i+1}]" for i in range(8)]
            expr_BT = " + ".join(terms_BT)
            if k > 0:
                delta_term = f" + aMPC_Weight_R_delta[{m}] * (aMPC_Control_u[{k}, {m}] - aMPC_Control_u[{k-1}, {m}])"
            else:
                delta_term = ""
            lines.append(f"aMPC_Gradient_g[{k}, {m}] := (aMPC_Weight_R[{m}] * aMPC_Control_u[{k}, {m}])")
            lines.append(f"    + ({expr_BT}){delta_term};")
            
            # Cand = u - gamma * g
            lines.append(f"rTempFloatRegister1 := aMPC_Control_u[{k}, {m}] - (rMPC_GradientStepSize * aMPC_Gradient_g[{k}, {m}]);")
            
            # Slew constraint relative to previous control
            if k > 0:
                lines.append(f"IF (rTempFloatRegister1 - aMPC_Control_u[{k-1}, {m}]) > {slew:.1f} THEN")
                lines.append(f"    rTempFloatRegister1 := aMPC_Control_u[{k-1}, {m}] + {slew:.1f};")
                lines.append(f"ELSIF (rTempFloatRegister1 - aMPC_Control_u[{k-1}, {m}]) < -{slew:.1f} THEN")
                lines.append(f"    rTempFloatRegister1 := aMPC_Control_u[{k-1}, {m}] - {slew:.1f};")
                lines.append(f"END_IF;")
            
            # Box constraint clamp
            lines.append(f"IF rTempFloatRegister1 > {u_max:.1f} THEN")
            lines.append(f"    aMPC_Control_u[{k}, {m}] := {u_max:.1f};")
            lines.append(f"ELSIF rTempFloatRegister1 < {u_min:.1f} THEN")
            lines.append(f"    aMPC_Control_u[{k}, {m}] := {u_min:.1f};")
            lines.append(f"ELSE")
            lines.append(f"    aMPC_Control_u[{k}, {m}] := rTempFloatRegister1;")
            lines.append(f"END_IF;")
        lines.append("")
    
    # Apply optimal receding horizon control u[0] to physical outputs
    lines.append("(* Apply Stage 0 Receding Horizon Optimal Commands to Physical Actuators *)")
    lines.append("rSpindleChillerValvePosCmd      := aMPC_Control_u[0, 1]; (* Chiller proportional valve [%] *)")
    lines.append("rAdaptiveFeedrateOverrideCmd    := aMPC_Control_u[0, 2]; (* Dynamic feedrate override [%] *)")
    lines.append("rSpindleSpeedVariationModAmp    := aMPC_Control_u[0, 3]; (* SSV modulation amplitude [rpm] *)")
    lines.append("rCoolantProportionalValveCmd    := aMPC_Control_u[0, 4]; (* Coolant pump setpoint [bar] *)")
    lines.append("")
    lines.append("(* SSV Frequency Modulation Parameter *)")
    lines.append("IF rSpindleSpeedVariationModAmp > 20.0 THEN")
    lines.append("    rSpindleSpeedVariationModFreq := 1.5; (* 1.5 Hz sinusoidal speed oscillation *)")
    lines.append("    bChatterSuppressionActive := TRUE;")
    lines.append("ELSE")
    lines.append("    rSpindleSpeedVariationModFreq := 0.0;")
    lines.append("    bChatterSuppressionActive := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase4()
    print(f"Phase 4 generated: {len(code)} characters")
