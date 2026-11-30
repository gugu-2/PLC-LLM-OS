# -*- coding: utf-8 -*-
"""
gen_phase2_state_space.py - Phase 2: First-Principles Cyber-Physical State-Space Estimation
Model: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k]
8 Cyber-Physical States x 6 Control Actuators.
"""

def generate_phase2_state_space():
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1]=A*x[k]+B*u[k], y[k]=C*x[k]+D*u[k]) === *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(*")
    lines.append("   Discrete Cyber-Physical State-Space System Formulation (Sampling Period Ts = 10 ms):")
    lines.append("   State Vector x in R^8:")
    lines.append("     x[1] : Molten Solder Pot Bulk Temperature [deg C] (550 kg SAC305 molten reservoir)")
    lines.append("     x[2] : PCB Top-Side Temperature at Preheat Exit / Wave Entry [deg C] (FR4 glass transition safety)")
    lines.append("     x[3] : Turbulent Chip Wave Dynamic Crest Height [mm] (SMT shadow penetration nozzle)")
    lines.append("     x[4] : Laminar Finishing Wave Dynamic Crest Height [mm] (peel-back drainage crest)")
    lines.append("     x[5] : Wave Chamber Residual Oxygen (O2) Concentration [ppm] (inert gas boundary purity)")
    lines.append("     x[6] : Preheat Zone 4 Quartz IR Peak Emitter Temperature [deg C]")
    lines.append("     x[7] : Titanium Finger Conveyor Linear Velocity [mm/s]")
    lines.append("     x[8] : Nitrogen Inertion Boundary Tunnel Static Differential Overpressure [Pa]")
    lines.append("   Control Input Vector u in R^6:")
    lines.append("     u[1] : Solder Pot Electric Immersion Heaters SCR Duty Cycle [%]")
    lines.append("     u[2] : Preheat Zone 4 Quartz IR Emitter SCR Duty Cycle [%]")
    lines.append("     u[3] : Chip Wave Electromagnetic Induction Pump Drive Command [%]")
    lines.append("     u[4] : Laminar Wave Electromagnetic Induction Pump Drive Command [%]")
    lines.append("     u[5] : Wave Chamber Nitrogen Proportional MFC Flow Rate Command [Nm3/h]")
    lines.append("     u[6] : Conveyor Titanium Finger Chain Drive Servo Velocity Reference [mm/s]")
    lines.append("*)")
    lines.append("")

    # Matrix A coefficients
    A_coeffs = [
        [0.99420,  0.00045,  0.00000,  0.00000,  0.00000,  0.00012, -0.01520,  0.00000],
        [0.00000,  0.96540,  0.00000,  0.00000,  0.00000,  0.04520, -0.08200,  0.00000],
        [0.00210,  0.00000,  0.82450, -0.01200,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00185,  0.00000, -0.00850,  0.85600,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.92400,  0.00000,  0.02400, -0.15200],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.94800,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.91200,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000, -0.01800,  0.88500]
    ]

    # Matrix B coefficients
    B_coeffs = [
        [0.02240,  0.00000, -0.00120, -0.00150,  0.00000,  0.00000],
        [0.00000,  0.01280,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.07850,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.06520,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000, -0.85400,  0.00000],
        [0.00000,  0.12540,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.09050],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.18200,  0.00000]
    ]

    # Observer gain matrix L
    L_gains = [0.185, 0.220, 0.350, 0.320, 0.260, 0.280, 0.420, 0.310]

    lines.append("(* Step 2.1: Populate Discrete State Transition Matrix A_mat[1..8, 1..8] *)")
    for i in range(8):
        for j in range(8):
            lines.append(f"A_mat[{i+1}, {j+1}] := {A_coeffs[i][j]:0.5f};")
    lines.append("")

    lines.append("(* Step 2.2: Populate Discrete Control Input Coupling Matrix B_mat[1..8, 1..6] *)")
    for i in range(8):
        for m in range(6):
            lines.append(f"B_mat[{i+1}, {m+1}] := {B_coeffs[i][m]:0.5f};")
    lines.append("")

    lines.append("(* Step 2.3: Populate Observation Matrix C_mat (Identity Observer) and Feedthrough D_mat *)")
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else 0.0
            lines.append(f"C_mat[{i+1}, {j+1}] := {val:0.1f};")
    lines.append("")
    for i in range(8):
        for m in range(6):
            lines.append(f"D_mat[{i+1}, {m+1}] := 0.0;")
    lines.append("")

    lines.append("(* Step 2.4: Assemble Plant Actuator Command Vector u_act[1..6] *)")
    lines.append("u_act[1] := rSolderPotHeatersSCR_DutyCycle;     (* Solder pot primary immersion heaters SCR duty cycle [%] *)")
    lines.append("u_act[2] := rPreheatZone4_SCR_BottomHeaterDuty; (* Zone 4 bottom rapid-response IR thyristor duty [%] *)")
    lines.append("u_act[3] := rChipWavePumpSpeedCmd;              (* Chip wave turbulent pump inverter speed setpoint [%] *)")
    lines.append("u_act[4] := rLaminarWavePumpSpeedCmd;           (* Laminar wave finishing pump inverter speed setpoint [%] *)")
    lines.append("u_act[5] := rN2ProportionalValveMainPot_Cmd;    (* Main solder pot N2 mass flow controller command [Nm3/h] *)")
    lines.append("u_act[6] := rConveyorDriveVelocityTarget;       (* Conveyor titanium chain drive servo velocity reference [mm/s] *)")
    lines.append("")

    lines.append("(* Step 2.5: Assemble Sensor Observation Vector y_obs[1..8] from Voted Triads and Encoders *)")
    lines.append("y_obs[1] := rVotedSolderPotTemperature;         (* 2oo3 TMR voted bulk solder pot temperature [deg C] *)")
    lines.append("y_obs[2] := rVotedExitPyrometerTemperature;     (* 2oo3 TMR voted PCB top exit pyrometer reading [deg C] *)")
    lines.append("y_obs[3] := rChipWaveHeightMeasured;            (* Laser triangulation crest height sensor for chip wave [mm] *)")
    lines.append("y_obs[4] := rLaminarWaveHeightMeasured;         (* Laser triangulation crest height sensor for laminar wave [mm] *)")
    lines.append("y_obs[5] := rVotedChamberResidualO2;            (* 2oo3 TMR voted wave chamber residual oxygen [ppm] *)")
    lines.append("y_obs[6] := rPreheatZone4_BottomTempAct;        (* Zone 4 bottom rapid-response IR thermocouple [deg C] *)")
    lines.append("y_obs[7] := rConveyorFingerVelocityActual;      (* Conveyor titanium chain actual linear velocity [mm/s] *)")
    lines.append("y_obs[8] := rTunnelStaticDifferentialPressure;  (* Process tunnel interior differential overpressure [Pa] *)")
    lines.append("")

    lines.append("(* Step 2.6: Compute One-Step Ahead Forward State Prediction x_pred = A * x_state + B * u_act *)")
    for i in range(8):
        terms_A = " + ".join([f"(A_mat[{i+1}, {j+1}] * x_state[{j+1}])" for j in range(8)])
        terms_B = " + ".join([f"(B_mat[{i+1}, {m+1}] * u_act[{m+1}])" for m in range(6)])
        lines.append(f"x_pred[{i+1}] := {terms_A} + {terms_B};")
    lines.append("")

    lines.append("(* Step 2.7: Cyber-Physical Observer Innovation Update with Kalman Gains L[1..8] *)")
    for i in range(8):
        lines.append(f"x_state[{i+1}] := x_pred[{i+1}] + {L_gains[i]:0.3f} * (y_obs[{i+1}] - x_pred[{i+1}]);")
    lines.append("")

    lines.append("(* Step 2.8: Sanity Clamping and State Boundary Verification *)")
    lines.append("IF x_state[1] < 150.0 THEN x_state[1] := 150.0; ELSIF x_state[1] > 320.0 THEN x_state[1] := 320.0; END_IF;")
    lines.append("IF x_state[2] < 20.0  THEN x_state[2] := 20.0;  ELSIF x_state[2] > 200.0 THEN x_state[2] := 200.0; END_IF;")
    lines.append("IF x_state[3] < 0.0   THEN x_state[3] := 0.0;   ELSIF x_state[3] > 18.0  THEN x_state[3] := 18.0;  END_IF;")
    lines.append("IF x_state[4] < 0.0   THEN x_state[4] := 0.0;   ELSIF x_state[4] > 18.0  THEN x_state[4] := 18.0;  END_IF;")
    lines.append("IF x_state[5] < 0.0   THEN x_state[5] := 0.0;   ELSIF x_state[5] > 500.0 THEN x_state[5] := 500.0; END_IF;")
    lines.append("IF x_state[6] < 20.0  THEN x_state[6] := 20.0;  ELSIF x_state[6] > 350.0 THEN x_state[6] := 350.0; END_IF;")
    lines.append("IF x_state[7] < 0.0   THEN x_state[7] := 0.0;   ELSIF x_state[7] > 50.0  THEN x_state[7] := 50.0;  END_IF;")
    lines.append("IF x_state[8] < -50.0 THEN x_state[8] := -50.0; ELSIF x_state[8] > 100.0 THEN x_state[8] := 100.0; END_IF;")
    lines.append("")

    return "\n".join(lines)
