#!/usr/bin/env python3
"""
scratch/transmission/trans_p1b_init.py
Generates the Cold-Start One-Time Initialization Block for:
FB_Automotive_Powertrain_TransmissionEOL_SpinTest15kRPM

Initializes:
- 8x8 Discrete State Transition Matrix A
- 8x4 Discrete Input Coupling Matrix B
- 6x8 Discrete Observation Matrix C
- 6x4 Discrete Feedthrough Matrix D
- 8x6 Steady-State Kalman Observer Gain L
- 8x8 MPC State Error Weight Matrix Q
- 4x4 MPC Actuator Effort Weight Matrix R
- 8x8 MPC Terminal Cost Matrix P
- MPC Reference & Initial Control Trajectories
- Gear Train Ratios, Pinion Tooth Counts & Acoustic Orders
- Stribeck Friction Parameters & Park Lock Test Parameters
"""

def generate_cold_start_init():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* INITIALIZATION PHASE: DETERMINISTIC ONE-TIME COLD-START CALIBRATION                     *)")
    lines.append("(* CONFIGURATION OF DISCRETE STATE-SPACE MATRICES, MPC WEIGHTS, KALMAN GAINS, & PARAMETERS*)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")
    lines.append("IF NOT bFirstScanDone THEN")
    lines.append("    (* --- SECTION 0.1: DISCRETE STATE-SPACE MATRIX A (8x8) --- *)")
    lines.append("    (* x[k+1] = A * x[k] + B * u[k] with sample time dt = 1.0 ms *)")
    
    # 8x8 A Matrix realistic values for transmission dynamics
    a_matrix = [
        [0.9850,  0.0120,  0.0000, -0.0050,  0.0000, -0.0820,  0.0000,  0.0000],
        [0.0150,  0.9720,  0.0000, -0.0180, -0.0040,  0.0450,  0.0012,  0.0000],
        [0.0000,  0.0000,  0.9750, -0.0150, -0.0035,  0.0380,  0.0010,  0.0000],
        [-0.0040, -0.0120, -0.0110,  0.9680,  0.0320,  0.0000, -0.0025,  0.0000],
        [0.0000, -0.0030, -0.0025,  0.0280,  0.9710,  0.0000,  0.0000,  0.0000],
        [0.0010, -0.0005, -0.0005,  0.0000,  0.0000,  0.9920,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9250,  0.0450],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9520]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = a_matrix[i-1][j-1]
            lines.append(f"    mA_Matrix[{i}, {j}] := {val:.6f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.2: DISCRETE INPUT MATRIX B (8x4) --- *)")
    b_matrix = [
        [0.008500,  0.000000,  0.000000,  0.000000],
        [0.001200, -0.000450,  0.000000,  0.000000],
        [0.001100,  0.000000, -0.000420,  0.000000],
        [0.000000, -0.002800, -0.002800,  0.000000],
        [0.000000, -0.006500, -0.006500,  0.000000],
        [0.000045,  0.000000,  0.000000,  0.000000],
        [0.000000,  0.000000,  0.000000,  0.015000],
        [0.000000,  0.000000,  0.000000,  0.048000]
    ]
    for i in range(1, 9):
        for j in range(1, 5):
            val = b_matrix[i-1][j-1]
            lines.append(f"    mB_Matrix[{i}, {j}] := {val:.6f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.3: DISCRETE OBSERVATION MATRIX C (6x8) --- *)")
    c_matrix = [
        [1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.243605, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.243605, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1850.000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1850.000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000]
    ]
    for i in range(1, 7):
        for j in range(1, 9):
            val = c_matrix[i-1][j-1]
            lines.append(f"    mC_Matrix[{i}, {j}] := {val:.6f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.4: DISCRETE FEEDTHROUGH MATRIX D (6x4) --- *)")
    for i in range(1, 7):
        for j in range(1, 5):
            lines.append(f"    mD_Matrix[{i}, {j}] := 0.000000;")
    lines.append("")

    lines.append("    (* --- SECTION 0.5: STEADY-STATE KALMAN OBSERVER GAIN L (8x6) --- *)")
    l_gain = [
        [0.1850, 0.0020, 0.0020, 0.0005, 0.0005, 0.0000],
        [0.0450, 0.0150, 0.0120, 0.0008, 0.0008, 0.0000],
        [0.0420, 0.0120, 0.0150, 0.0007, 0.0007, 0.0000],
        [0.0120, 0.0350, 0.0350, 0.0015, 0.0015, 0.0000],
        [0.0050, 0.0950, 0.0950, 0.0022, 0.0022, 0.0000],
        [0.0080, 0.0015, 0.0015, 0.0120, 0.0120, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0450],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.1250]
    ]
    for i in range(1, 9):
        for j in range(1, 7):
            val = l_gain[i-1][j-1]
            lines.append(f"    mL_KalmanGain[{i}, {j}] := {val:.6f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.6: MPC STATE ERROR PENALTY MATRIX Q (8x8 DIAGONAL) --- *)")
    q_diag = [12.50, 8.00, 8.00, 4.50, 15.00, 25.00, 5.00, 2.00]
    for i in range(1, 9):
        for j in range(1, 9):
            val = q_diag[i-1] if i == j else 0.0
            lines.append(f"    mQ_StateWeight[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.7: MPC ACTUATOR EFFORT PENALTY MATRIX R (4x4 DIAGONAL) --- *)")
    r_diag = [0.050, 0.080, 0.080, 0.120]
    for i in range(1, 5):
        for j in range(1, 5):
            val = r_diag[i-1] if i == j else 0.0
            lines.append(f"    mR_ActuatorWeight[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.8: MPC TERMINAL COST MATRIX P (8x8 DIAGONAL) --- *)")
    p_diag = [25.00, 16.00, 16.00, 9.00, 30.00, 50.00, 10.00, 4.00]
    for i in range(1, 9):
        for j in range(1, 9):
            val = p_diag[i-1] if i == j else 0.0
            lines.append(f"    mP_TerminalWeight[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* --- SECTION 0.9: INITIALIZE TRAJECTORY BUFFERS OVER HORIZON N=8 --- *)")
    for k in range(0, 9):
        for s in range(1, 9):
            lines.append(f"    aX_Traj[{k}, {s}] := 0.0;")
            lines.append(f"    aX_Ref_Traj[{k}, {s}] := 0.0;")
            lines.append(f"    aLambda_Traj[{k}, {s}] := 0.0;")
    for k in range(0, 8):
        for u in range(1, 5):
            lines.append(f"    aU_Traj[{k}, {u}] := 0.0;")
            lines.append(f"    aU_Grad[{k}, {u}] := 0.0;")
    lines.append("")

    lines.append("    (* --- SECTION 0.10: INITIALIZE CYBER-PHYSICAL STATE ESTIMATE VECTOR --- *)")
    for s in range(1, 9):
        lines.append(f"    aX_StateEstimate[{s}] := 0.0;")
        lines.append(f"    aX_StatePrior[{s}] := 0.0;")
    for m in range(1, 7):
        lines.append(f"    aY_Predicted[{m}] := 0.0;")
        lines.append(f"    aY_Measured[{m}] := 0.0;")
        lines.append(f"    aE_Innovation[{m}] := 0.0;")
    lines.append("")

    lines.append("    (* --- SECTION 0.11: INITIALIZE GEAR MESH HARMONIC ENERGY ARRAYS --- *)")
    for h in range(1, 9):
        lines.append(f"    aMeshHarmonicFreq_Hz[{h}] := 0.0;")
        lines.append(f"    aMeshHarmonicEnergy_Raw[{h}] := 0.0;")
        lines.append(f"    aMeshHarmonicEnergy_Filt[{h}] := 0.0;")
    lines.append("")

    lines.append("    (* --- SECTION 0.12: INITIALIZE STRIBECK FRICTION & PARK LOCK CONSTANTS --- *)")
    lines.append("    rSync_ConeHalfAngle_rad := 0.1309;       (* 7.5 degrees cone angle [rad] *)")
    lines.append("    rSync_MeanConeRadius_m := 0.0520;        (* 52 mm synchro ring mean radius [m] *)")
    lines.append("    rSync_Stribeck_MuBoundary := 0.1350;     (* Boundary friction coefficient [-] *)")
    lines.append("    rSync_Stribeck_MuHydrodynamic := 0.0450; (* Fluid film friction coefficient [-] *)")
    lines.append("    rSync_Stribeck_StribeckVel_mps := 0.850; (* Transition velocity [m/s] *)")
    lines.append("    rSync_Stribeck_Exponent := 1.750;        (* Stribeck power exponent [-] *)")
    lines.append("    rSpool_Mass_kg := 0.045;                 (* Hydraulic solenoid spool mass [kg] *)")
    lines.append("    rSpool_SpringRate_Npm := 12500.0;        (* Solenoid return spring stiffness [N/m] *)")
    lines.append("    rSpool_Damping_Nspm := 18.5;             (* Viscous damping coefficient [N*s/m] *)")
    lines.append("    rOilCond_PID_Kp := 8.50;                 (* Sump oil PID proportional gain [%/C] *)")
    lines.append("    rOilCond_PID_Ki := 0.12;                 (* Sump oil PID integral gain [%/(C*s)] *)")
    lines.append("    rOilCond_PID_Kd := 4.20;                 (* Sump oil PID derivative gain [%*s/C] *)")
    lines.append("    rMPC_StepSize := 0.0018;                 (* Projected gradient descent step size [-] *)")
    lines.append("    rMaxDynoAcceleration_RPMps := 4500.0;   (* Max dyno ramp rate [rpm/s] *)")
    lines.append("    rMaxHydPressureRamp_barps := 80.0;       (* Max hydraulic pressure slew [bar/s] *)")
    lines.append("")
    lines.append("    (* Cold-start initialization sequence finalized *)")
    lines.append("    bFirstScanDone := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"trans_p1b_init.py generated {len(content)} characters, {len(content.splitlines())} lines.")
