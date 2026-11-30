"""
gen_p3_mpc.py - Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
with Unrolled Projected Gradient Descent (PGD), Slew Limits, and Cost Function Evaluation.
For FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.
"""

def generate_p3(num_iterations=1):
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME PGD                      *)")
    lines.append("(*          QUADRATIC COST MINIMIZATION OVER ROTATIONAL SPEED, FLUID DELIVERY, SHAPING AIR & HV      *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    lines.append("IF bAutonomousMpcPermissive AND bAutoModePermissive AND (ePackMLCurrentState = 4) THEN")
    lines.append("    (* 1. Setpoint Trajectory Construction from Recipe Parameters *)")
    lines.append("    mpc_StateSetpoint[1] := rSet_TargetTurbineSpeed_rpm;   (* State 1: Spindle Speed Target [rpm] *)")
    lines.append("    mpc_StateSetpoint[2] := 24.5;                          (* State 2: Bell Cup Ideal Film Thickness [um] *)")
    lines.append("    mpc_StateSetpoint[3] := 22.0;                          (* State 3: Target Droplet Sauter Mean Diameter D32 [um] *)")
    lines.append("    mpc_StateSetpoint[4] := rSet_TargetPaintFlow_cc_min;   (* State 4: Coriolis Paint Mass Flow Target [cc/min] *)")
    lines.append("    mpc_StateSetpoint[5] := 4.2;                           (* State 5: Optimum Fluid Delivery Pressure [bar] *)")
    lines.append("    mpc_StateSetpoint[6] := 18.5;                          (* State 6: Eco-Shaping Air Vortex Velocity [m/s] *)")
    lines.append("    mpc_StateSetpoint[7] := 4.8;                           (* State 7: Space Electrostatic Potential Gradient [kV/cm] *)")
    lines.append("    mpc_StateSetpoint[8] := rTargetWetFilmThickness_um;    (* State 8: Target Uniform Wet Film Thickness [um] *)")
    lines.append("")
    lines.append("    mpc_InputSetpoint[1] := 4.2;                           (* Input 1: Nominal Drive Air Valve [bar] *)")
    lines.append("    mpc_InputSetpoint[2] := rSet_TargetPaintFlow_cc_min / 3.15; (* Input 2: Nominal Servo Gear Pump Speed [rpm] *)")
    lines.append("    mpc_InputSetpoint[3] := 1.45;                          (* Input 3: Nominal Shaping Air Ratio [bar] *)")
    lines.append("    mpc_InputSetpoint[4] := rSet_TargetHighVoltage_kV;     (* Input 4: Nominal Cascade Negative Potential [-kV] *)")
    lines.append("")

    lines.append("    (* 2. Receding Horizon Shift: Warm-Start Trajectory with Predecessor Horizon (k -> k-1) *)")
    for k in range(1, 8):
        for m in range(1, 5):
            lines.append(f"    mpc_U_Trajectory[{k},{m}] := mpc_U_Trajectory[{k+1},{m}];")
    for m in range(1, 5):
        lines.append(f"    mpc_U_Trajectory[8,{m}] := mpc_InputSetpoint[{m}]; (* Terminal Stage Input Default *)")
    lines.append("")

    lines.append(f"    (* 3. Real-Time Iterative Projected Gradient Descent (PGD) Optimizations ({num_iterations} Iteration) *)")
    
    for iteration in range(1, num_iterations + 1):
        lines.append(f"    (* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"    (* ITERATION {iteration} OF {num_iterations}: FORWARD TRAJECTORY PREDICTION (k=1 TO 8)                                *)")
        lines.append(f"    (* --------------------------------------------------------------------------------------------------- *)")
        
        # Step k=1 (from current state x_hat)
        lines.append(f"    (* Stage k=1: State Prediction from Current Observed State x_hat *)")
        for i in range(1, 9):
            a_terms = " + ".join([f"aMat_A[{i},{j}] * x_hat[{j}]" for j in range(1, 9)])
            b_terms = " + ".join([f"bMat_B[{i},{m}] * mpc_U_Trajectory[1,{m}]" for m in range(1, 5)])
            lines.append(f"    mpc_X_Trajectory[1,{i}] := ({a_terms}) + ({b_terms});")
        lines.append("")

        # Step k=2..8
        for k in range(2, 9):
            lines.append(f"    (* Stage k={k}: State Prediction from Predecessor Stage k={k-1} *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"aMat_A[{i},{j}] * mpc_X_Trajectory[{k-1},{j}]" for j in range(1, 9)])
                b_terms = " + ".join([f"bMat_B[{i},{m}] * mpc_U_Trajectory[{k},{m}]" for m in range(1, 5)])
                lines.append(f"    mpc_X_Trajectory[{k},{i}] := ({a_terms}) + ({b_terms});")
            lines.append("")

        lines.append(f"    (* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"    (* ITERATION {iteration} OF {num_iterations}: BACKWARD ADJOINT RECURSION & COST GRADIENTS (k=8 DOWNTO 1)              *)")
        lines.append(f"    (* --------------------------------------------------------------------------------------------------- *)")
        
        for k in range(8, 0, -1):
            lines.append(f"    (* Gradient Evaluation for Stage k={k} Control Inputs *)")
            for m in range(1, 5):
                lines.append(f"    mpc_Grad_Cost[{k},{m}] := mpc_R_Weights[{m}] * (mpc_U_Trajectory[{k},{m}] - mpc_InputSetpoint[{m}])")
                bt_terms = " + ".join([f"bMat_B[{i},{m}] * mpc_Q_Weights[{i}] * (mpc_X_Trajectory[{k},{i}] - mpc_StateSetpoint[{i}])" for i in range(1, 9)])
                lines.append(f"                            + ({bt_terms})")
                if k > 1:
                    lines.append(f"                            + mpc_S_SlewWeights[{m}] * (mpc_U_Trajectory[{k},{m}] - mpc_U_Trajectory[{k-1},{m}]);")
                else:
                    lines.append(f"                            + mpc_S_SlewWeights[{m}] * (mpc_U_Trajectory[1,{m}] - mpc_U_Trajectory[1,{m}]);")
            lines.append("")

        lines.append(f"    (* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"    (* ITERATION {iteration} OF {num_iterations}: PROJECTED GRADIENT DESCENT UPDATE WITH BOX & SLEW BOUNDS                 *)")
        lines.append(f"    (* --------------------------------------------------------------------------------------------------- *)")
        for k in range(1, 9):
            for m in range(1, 5):
                lines.append(f"    (* Update Input {m} at Horizon Stage {k} *)")
                lines.append(f"    mpc_U_Trajectory[{k},{m}] := mpc_U_Trajectory[{k},{m}] - (rMpc_StepSizeAlpha * mpc_Grad_Cost[{k},{m}]);")
                if k > 1:
                    lines.append(f"    IF (mpc_U_Trajectory[{k},{m}] - mpc_U_Trajectory[{k-1},{m}]) > mpc_SlewMax[{m}] THEN")
                    lines.append(f"        mpc_U_Trajectory[{k},{m}] := mpc_U_Trajectory[{k-1},{m}] + mpc_SlewMax[{m}];")
                    lines.append(f"    ELSIF (mpc_U_Trajectory[{k},{m}] - mpc_U_Trajectory[{k-1},{m}]) < -mpc_SlewMax[{m}] THEN")
                    lines.append(f"        mpc_U_Trajectory[{k},{m}] := mpc_U_Trajectory[{k-1},{m}] - mpc_SlewMax[{m}];")
                    lines.append("    END_IF;")
                lines.append(f"    IF mpc_U_Trajectory[{k},{m}] < mpc_U_MinBox[{m}] THEN")
                lines.append(f"        mpc_U_Trajectory[{k},{m}] := mpc_U_MinBox[{m}];")
                lines.append(f"    ELSIF mpc_U_Trajectory[{k},{m}] > mpc_U_MaxBox[{m}] THEN")
                lines.append(f"        mpc_U_Trajectory[{k},{m}] := mpc_U_MaxBox[{m}];")
                lines.append("    END_IF;")
            lines.append("")

    lines.append("    (* 4. Evaluate Total Quadratic Objective Cost Function J *)")
    lines.append("    rMpc_ObjectiveCostJ := 0.0;")
    for k in range(1, 9):
        lines.append(f"    (* Stage k={k} Tracking and Actuation Costs *)")
        for i in range(1, 9):
            lines.append(f"    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_Q_Weights[{i}] * (mpc_X_Trajectory[{k},{i}] - mpc_StateSetpoint[{i}]) * (mpc_X_Trajectory[{k},{i}] - mpc_StateSetpoint[{i}]));")
        for m in range(1, 5):
            lines.append(f"    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_R_Weights[{m}] * (mpc_U_Trajectory[{k},{m}] - mpc_InputSetpoint[{m}]) * (mpc_U_Trajectory[{k},{m}] - mpc_InputSetpoint[{m}]));")
    # Terminal cost
    for i in range(1, 9):
        lines.append(f"    rMpc_ObjectiveCostJ := rMpc_ObjectiveCostJ + (mpc_P_TerminalWeights[{i}] * (mpc_X_Trajectory[8,{i}] - mpc_StateSetpoint[{i}]) * (mpc_X_Trajectory[8,{i}] - mpc_StateSetpoint[{i}]));")
    lines.append("")

    lines.append("    (* 5. Actuator Command Dispatch from First Receding Horizon Stage (k=1) *)")
    lines.append("    rCmd_TurbineDriveAirValve_bar   := mpc_U_Trajectory[1,1];")
    lines.append("    rCmd_DosingServoPumpSpeed_rpm   := mpc_U_Trajectory[1,2];")
    lines.append("    rCmd_InnerShapingAirValve_bar   := mpc_U_Trajectory[1,3] * 1.5;")
    lines.append("    rCmd_OuterShapingAirValve_bar   := mpc_U_Trajectory[1,3] * 0.9;")
    lines.append("    rCmd_HighVoltageReference_kV    := mpc_U_Trajectory[1,4];")
    lines.append("    rCmd_TurbineBrakingAirValve_bar := 0.0; (* Dynamic Braking Disengaged During Normal Spray *)")
    lines.append("")
    lines.append("ELSE")
    lines.append("    (* MPC Inactive / Standby or Safety Hold Fallback *)")
    lines.append("    IF (ePackMLCurrentState <> 4) THEN")
    lines.append("        (* Idle / Stopped / Standby Setpoints *)")
    lines.append("        rCmd_TurbineDriveAirValve_bar   := 0.8;  (* Low Purge Air [bar] *)")
    lines.append("        rCmd_TurbineBrakingAirValve_bar := 0.0;")
    lines.append("        rCmd_DosingServoPumpSpeed_rpm   := 0.0;  (* Zero Paint Flow *)")
    lines.append("        rCmd_InnerShapingAirValve_bar   := 0.5;")
    lines.append("        rCmd_OuterShapingAirValve_bar   := 0.5;")
    lines.append("        rCmd_HighVoltageReference_kV    := 0.0;  (* HV Grounded / Zero *)")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p3(1)
    print(f"Generated Phase 3: {len(content)} characters, {len(content.splitlines())} lines")
    with open("scratch/bell_atomizer_paint/phase3.st", "w", encoding="utf-8") as f:
        f.write(content)
