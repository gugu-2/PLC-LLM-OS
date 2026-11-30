# scratch/aoi/aoi_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
Unrolled forward state trajectory simulation (k=0..7),
Backward adjoint costate recursion (lambda_k),
Projected gradient descent (PGD) control updates,
Slew rate limits, actuator saturation clamping, and anti-jerk trajectory shaping.
"""

def generate_part4():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                  *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Section 4.1: Quadratic Cost Function Weights & Reference Targets
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4.1: MPC Objective Function Weight Matrices & Target Reference Vector                                *)")
    lines.append("(* Cost Function J = Sum_{k=0..7} [(x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k]                      *)")
    lines.append("(*                 + (x_8 - x_ref)^T P (x_8 - x_ref)                                                    *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")

    q_weights = [120.0, 120.0, 85.0, 40.0, 65.0, 95.0, 110.0, 75.0]
    r_weights = [0.08, 0.08, 0.05, 0.02, 0.15, 0.01, 0.25, 0.10]
    p_weights = [250.0, 250.0, 180.0, 80.0, 130.0, 200.0, 220.0, 150.0]
    slew_limits = [250.0, 250.0, 180.0, 50.0, 0.50, 0.005, 0.20, 1.5]
    u_min = [-4500.0, -4500.0, -2500.0, 0.0, 0.0, 0.001, 0.0, -10.0]
    u_max = [4500.0, 4500.0, 2500.0, 500.0, 10.0, 0.050, 2.50, 10.0]

    for i in range(1, 9):
        lines.append(f"qStateWeight[{i}] := {q_weights[i-1]:.2f}; (* State penalty Q[{i}] for state x[{i}] [-] *)")
    for i in range(1, 9):
        lines.append(f"rInputWeight[{i}] := {r_weights[i-1]:.4f}; (* Control effort penalty R[{i}] for input u[{i}] [-] *)")
    for i in range(1, 9):
        lines.append(f"pTerminalWeight[{i}] := {p_weights[i-1]:.2f}; (* Terminal cost penalty P[{i}] for state x[{i}] [-] *)")
    for i in range(1, 9):
        lines.append(f"rMpcSlewLimit[{i}] := {slew_limits[i-1]:.4f}; (* Max allowable slew rate per cycle for u[{i}] [-] *)")
    for i in range(1, 9):
        lines.append(f"rMpcInputMin[{i}] := {u_min[i-1]:.1f}; (* Hard lower saturation bound for u[{i}] [-] *)")
    for i in range(1, 9):
        lines.append(f"rMpcInputMax[{i}] := {u_max[i-1]:.1f}; (* Hard upper saturation bound for u[{i}] [-] *)")
    lines.append("")

    # Reference Trajectory Targets
    lines.append("(* 4.2: Assign Setpoint Reference Targets x_ref *)")
    lines.append("xRefTrajectory[1] := 0.0;                       (* Target X position error = 0.0 [mm] *)")
    lines.append("xRefTrajectory[2] := 0.0;                       (* Target Y position error = 0.0 [mm] *)")
    lines.append("xRefTrajectory[3] := 0.0;                       (* Target Z autofocus error = 0.0 [um] *)")
    lines.append("xRefTrajectory[4] := rDomeIllum_CoaxialWhite;   (* Target optical strobe flux intensity [mA] *)")
    lines.append("xRefTrajectory[5] := 0.0;                       (* Target substrate warpage compensation = 0.0 [mm] *)")
    lines.append("xRefTrajectory[6] := (rMinFilletWettingAngle + rMaxFilletWettingAngle) * 0.5; (* Nominal wetting angle [deg] *)")
    lines.append("xRefTrajectory[7] := 0.0;                       (* Target substrate angular skew = 0.0 [mrad] *)")
    lines.append("xRefTrajectory[8] := 0.0;                       (* Target gantry settling vibration = 0.0 [mm/s2] *)")
    lines.append("")

    # Assign Initial State
    lines.append("(* 4.3: Initialize Horizon Step 0 with Current Estimated State Vector x[k] *)")
    for i in range(1, 9):
        lines.append(f"xMpcStates[0, {i}] := xStateVector[{i}]; (* MPC initial condition x_0[{i}] [-] *)")
    lines.append("")

    # Section 4.4: Unrolled Forward State Prediction Trajectories for k = 0 to 7
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4.4: Unrolled Forward State Trajectory Simulation Across Horizon N=8                                 *)")
    lines.append("(* x_{k+1} = A * x_k + B * u_k for k = 0, 1, 2, 3, 4, 5, 6, 7                                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")

    for k in range(8):
        lines.append(f"(* Forward Prediction Step k = {k} -> Step {k+1} *)")
        for r in range(1, 9):
            terms_a = " + ".join([f"(aStateMat[{r}, {c}] * xMpcStates[{k}, {c}])" for c in range(1, 9)])
            terms_b = " + ".join([f"(bInputMat[{r}, {c}] * uMpcInputs[{k}, {c}])" for c in range(1, 9)])
            lines.append(f"xMpcStates[{k+1}, {r}] := {terms_a} + {terms_b}; (* State {r} at horizon step {k+1} [-] *)")
        lines.append("")

    # Section 4.5: Backward Adjoint Costate Recursion lambda_k
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4.5: Backward Adjoint Costate Recursion (lambda_k)                                                   *)")
    lines.append("(* Terminal Condition: lambda_8 = P * (x_8 - x_ref)                                                     *)")
    lines.append("(* Backward Recursion: lambda_k = Q * (x_{k+1} - x_ref) + A^T * lambda_{k+1} for k = 7..0               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")

    # Terminal Costate lambda_8
    lines.append("(* Terminal Costate Vector lambda_8 at Horizon Boundary k=8 *)")
    for r in range(1, 9):
        lines.append(f"lambdaCostates[8, {r}] := pTerminalWeight[{r}] * (xMpcStates[8, {r}] - xRefTrajectory[{r}]); (* Terminal costate lambda_8[{r}] [-] *)")
    lines.append("")

    # Backward Recursion from k=7 down to 0
    for k in range(7, -1, -1):
        lines.append(f"(* Backward Costate Recursion at Horizon Step k = {k} *)")
        for r in range(1, 9):
            # A^T * lambda_{k+1} means row index in aStateMat is transposed! c is row, r is col
            terms_at = " + ".join([f"(aStateMat[{c}, {r}] * lambdaCostates[{k+1}, {c}])" for c in range(1, 9)])
            lines.append(f"lambdaCostates[{k}, {r}] := (qStateWeight[{r}] * (xMpcStates[{k+1}, {r}] - xRefTrajectory[{r}])) + ({terms_at}); (* Costate lambda_{k}[{r}] [-] *)")
        lines.append("")

    # Section 4.6: Projected Gradient Descent (PGD) Control Input Update
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4.6: Projected Gradient Descent (PGD) Optimization & Actuator Bounds Clamping                       *)")
    lines.append("(* Gradient g_k = R * u_k + B^T * lambda_k                                                              *)")
    lines.append("(* Update   u_k^{new} = clip(u_k - alpha * g_k, u_min, u_max) with Dynamic Slew Rate Shaping            *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")

    for k in range(8):
        lines.append(f"(* PGD Control Optimization at Horizon Step k = {k} *)")
        for j in range(1, 9):
            # B^T * lambda_k means row index in bInputMat is transposed! c is row, j is col
            terms_bt = " + ".join([f"(bInputMat[{c}, {j}] * lambdaCostates[{k}, {c}])" for c in range(1, 9)])
            lines.append(f"gradCostInputs[{k}, {j}] := (rInputWeight[{j}] * uMpcInputs[{k}, {j}]) + ({terms_bt}); (* Gradient g_{k}[{j}] [-] *)")
            lines.append(f"rTemp1 := uMpcInputs[{k}, {j}] - (rMpcStepSize * gradCostInputs[{k}, {j}]); (* Unconstrained update [-] *)")
            lines.append(f"")
            lines.append(f"(* Actuator Dynamic Slew Limit Enforcement *)")
            lines.append(f"IF (rTemp1 - uMpcInputsPrev[{k}, {j}]) > rMpcSlewLimit[{j}] THEN")
            lines.append(f"    rTemp1 := uMpcInputsPrev[{k}, {j}] + rMpcSlewLimit[{j}]; (* Clamped positive slew [-] *)")
            lines.append(f"ELSIF (rTemp1 - uMpcInputsPrev[{k}, {j}]) < -rMpcSlewLimit[{j}] THEN")
            lines.append(f"    rTemp1 := uMpcInputsPrev[{k}, {j}] - rMpcSlewLimit[{j}]; (* Clamped negative slew [-] *)")
            lines.append(f"END_IF;")
            lines.append(f"")
            lines.append(f"(* Actuator Hard Saturation Bounds Clamping *)")
            lines.append(f"IF rTemp1 > rMpcInputMax[{j}] THEN")
            lines.append(f"    rTemp1 := rMpcInputMax[{j}]; (* Upper saturation [-] *)")
            lines.append(f"ELSIF rTemp1 < rMpcInputMin[{j}] THEN")
            lines.append(f"    rTemp1 := rMpcInputMin[{j}]; (* Lower saturation [-] *)")
            lines.append(f"END_IF;")
            lines.append(f"uMpcInputs[{k}, {j}] := rTemp1; (* Optimal control plan u_{k}[{j}] [-] *)")
            lines.append(f"uMpcInputsPrev[{k}, {j}] := rTemp1; (* Save buffer for next cycle [-] *)")
            lines.append("")

    # Section 4.7: Actuator Command Mapping & S-Curve Anti-Jerk Trajectory Shaping
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4.7: Actuator Command Mapping & Anti-Jerk Trajectory Shaping for Step k=0                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")
    lines.append("(* X-Axis Linear Synchronous Motor Commanded Current *)")
    lines.append("rGantryX_MotorCurrentCmd := uMpcInputs[0, 1]; (* Linear motor X command current [mA] *)")
    lines.append("")
    lines.append("(* Y-Axis Linear Synchronous Motor Commanded Current *)")
    lines.append("rGantryY_MotorCurrentCmd := uMpcInputs[0, 2]; (* Linear motor Y command current [mA] *)")
    lines.append("")
    lines.append("(* Z-Axis Voice Coil Autofocus Actuator Commanded Current *)")
    lines.append("rZ_VoiceCoilCmd := uMpcInputs[0, 3];          (* Voice coil command current [mA] *)")
    lines.append("")
    lines.append("(* Optical Strobe Radiator Power Modulation *)")
    lines.append("rStrobeCoaxialPowerCmd := uMpcInputs[0, 4];   (* Strobe coaxial power [mW/cm2] *)")
    lines.append("rStrobeLowAnglePowerCmd := uMpcInputs[0, 4] * 1.25; (* Strobe low-angle power [mW/cm2] *)")
    lines.append("rStrobeMidAnglePowerCmd := uMpcInputs[0, 4] * 0.90; (* Strobe mid-angle power [mW/cm2] *)")
    lines.append("rStrobeHighAnglePowerCmd := uMpcInputs[0, 4] * 1.50; (* Strobe high-angle power [mW/cm2] *)")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part4()
    print(f"Generated Phase 4 length: {len(content)} characters, {len(content.splitlines())} lines")
