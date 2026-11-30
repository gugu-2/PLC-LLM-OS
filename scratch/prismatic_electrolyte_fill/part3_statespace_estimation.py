# scratch/prismatic_electrolyte_fill/part3_statespace_estimation.py
# -*- coding: utf-8 -*-
"""
Part 3: Phase 2 - First-Principles Cyber-Physical State-Space Estimation & Observers
Target: FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
"""

def get_part3():
    lines = []
    lines.append("""
(*
========================================================================================================================
PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k])
========================================================================================================================
Cyber-Physical State Vector (8-Dimensional Discrete Space, Ts = 0.002 s):
  x_0 : P_vac       - Chamber Absolute Vacuum Pressure [mbar]
  x_1 : m_inj       - Cumulative Dosed Electrolyte Mass [g]
  x_2 : dm_inj      - Coriolis Instantaneous Mass Flow Rate [g/s]
  x_3 : theta_wet   - In-Situ Ultrasonic Acoustic Wetting Saturation Degree [%]
  x_4 : T_cell      - Prismatic Cell Internal Jelly-Roll Core Temperature [deg C]
  x_5 : P_N2        - Inert Nitrogen Positive Soak Pressure Envelope [mbar abs]
  x_6 : C_solv      - Glovebox Volatile Solvent Vapor Concentration (DMC/EMC) [ppm]
  x_7 : omega_spin  - Centrifugal Planetary Degassing Rotor Angular Velocity [RPM]

Control Input Vector (6-Dimensional Actuation Space):
  u_0 : u_vac       - Vacuum Throttle Valve Demand [0.0 to 100.0 %]
  u_1 : u_pump      - Coriolis Dosing Metering Pump Velocity Setpoint [0.0 to 50.0 g/s]
  u_2 : u_N2        - Positive Pressure Nitrogen Regulating Valve Demand [0.0 to 100.0 %]
  u_3 : u_purge     - Glovebox Recirculation & Exhaust Scrubber Purge Blower [0.0 to 100.0 %]
  u_4 : u_spin      - Centrifuge Rotor Servo Motor Electromagnetic Torque [0.0 to 25.0 Nm]
  u_5 : u_us        - Ultrasonic Transducer Piezo Excitation Pulse Power Level [0.0 to 100.0 %]

State-Space Dynamics:
  - Cold Initialization of Discrete System Matrices A (8x8), B (8x6), C (8x8), D (8x6), and Luenberger Gain L (8x8)
  - Explicit A-Priori State Propagation: x_pred = A * x_hat + B * u
  - Explicit Output Measurement Prediction: y_est = C * x_pred + D * u
  - Innovation Residual Calculation: innov = y_meas - y_est
  - A-Posteriori Luenberger Filter Innovation Correction: x_hat = x_pred + L * innov
  - First-Principles Auxiliary Hydromechanical & Knudsen Conductance Equations
========================================================================================================================
*)
""")

    # 1. Cold start matrix initialization block
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* 2.1 COLD-START STATE-SPACE PARAMETER MATRIX INITIALIZATION                                           *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("IF NOT bSystemColdInitDone THEN")
    lines.append("    (* Discrete State Transition Matrix A (8x8) Coefficients - Ts = 0.002 s *)")
    
    # 8x8 A matrix coefficients
    a_matrix = [
        [0.98520,  0.00000,  0.00000,  0.00000,  0.00015,  0.00125,  0.00045,  0.00000],
        [0.00000,  1.00000,  0.00200,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [0.00000,  0.00000,  0.94180,  0.00000, -0.00025,  0.00010,  0.00000,  0.00000],
        [0.00035,  0.00085,  0.00042,  0.99120,  0.00120,  0.00045,  0.00000,  0.00065],
        [0.00005,  0.00000,  0.00420,  0.00000,  0.99820,  0.00012,  0.00000,  0.00015],
        [0.00080,  0.00000,  0.00000,  0.00000,  0.00008,  0.98250,  0.00000,  0.00000],
        [0.00025,  0.00000,  0.00850,  0.00000,  0.00035,  0.00000,  0.96540,  0.00000],
        [0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000,  0.99500]
    ]
    for r in range(8):
        for c in range(8):
            lines.append(f"    aA[{r}, {c}] := {a_matrix[r][c]:.5f};")
            
    lines.append("\n    (* Control Input Coupling Matrix B (8x6) Coefficients *)")
    b_matrix = [
        [-0.45200,  0.00000,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00200,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.85250,  0.00000,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00150,  0.00420,  0.00000,  0.00085,  0.01520],
        [ 0.00000,  0.00280,  0.00000, -0.00250,  0.00045,  0.00180],
        [ 0.00000,  0.00000,  0.65400,  0.00000,  0.00000,  0.00000],
        [ 0.00000,  0.00520,  0.00000, -0.08500,  0.00000,  0.00000],
        [ 0.00000,  0.00000,  0.00000,  0.00000,  4.25000,  0.00000]
    ]
    for r in range(8):
        for c in range(6):
            lines.append(f"    aB[{r}, {c}] := {b_matrix[r][c]:.5f};")

    lines.append("\n    (* State Output Observation Matrix C (8x8) Coefficients *)")
    for r in range(8):
        for c in range(8):
            val = 1.00000 if r == c else 0.00000
            lines.append(f"    aC[{r}, {c}] := {val:.5f};")

    lines.append("\n    (* Direct Feedforward Transmission Matrix D (8x6) Coefficients *)")
    for r in range(8):
        for c in range(6):
            lines.append(f"    aD[{r}, {c}] := 0.00000;")

    lines.append("\n    (* Luenberger State Observer Feedback Gain Matrix L (8x8) Coefficients *)")
    l_diag = [0.12500, 0.25000, 0.18500, 0.14200, 0.09500, 0.11500, 0.16500, 0.08500]
    for r in range(8):
        for c in range(8):
            val = l_diag[r] if r == c else 0.00000
            lines.append(f"    aL[{r}, {c}] := {val:.5f};")

    lines.append("\n    (* MPC State Cost Matrix Q (8x8) Diagonal Weights *)")
    q_diag = [2.50000, 15.00000, 1.20000, 8.50000, 1.00000, 0.85000, 2.00000, 0.50000]
    for r in range(8):
        for c in range(8):
            val = q_diag[r] if r == c else 0.00000
            lines.append(f"    aQ[{r}, {c}] := {val:.5f};")

    lines.append("\n    (* MPC Control Effort Cost Matrix R (6x6) Diagonal Weights *)")
    r_diag = [0.08500, 0.12000, 0.07500, 0.05000, 0.04500, 0.06000]
    for r in range(6):
        for c in range(6):
            val = r_diag[r] if r == c else 0.00000
            lines.append(f"    aR[{r}, {c}] := {val:.5f};")

    lines.append("\n    (* MPC Actuator Slew Rate Energy Penalty Matrix S (6x6) Diagonal Weights *)")
    s_diag = [0.25000, 0.35000, 0.20000, 0.15000, 0.18000, 0.12000]
    for r in range(6):
        for c in range(6):
            val = s_diag[r] if r == c else 0.00000
            lines.append(f"    aS[{r}, {c}] := {val:.5f};")

    lines.append("\n    (* MPC Terminal Cost Matrix P (8x8) Diagonal Weights (Riccati Solution) *)")
    p_diag = [5.20000, 32.50000, 2.80000, 18.40000, 2.20000, 1.80000, 4.50000, 1.10000]
    for r in range(8):
        for c in range(8):
            val = p_diag[r] if r == c else 0.00000
            lines.append(f"    aP[{r}, {c}] := {val:.5f};")

    lines.append("\n    (* Actuator Physical Box Clamping Bounds & Slew Limits *)")
    u_min_vals = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
    u_max_vals = [100.0, 50.0, 100.0, 100.0, 25.0, 100.0]
    du_max_vals = [5.0, 2.5, 5.0, 5.0, 1.5, 10.0]
    for m in range(6):
        lines.append(f"    aU_min[{m}] := {u_min_vals[m]:.1f};")
        lines.append(f"    aU_max[{m}] := {u_max_vals[m]:.1f};")
        lines.append(f"    aDeltaU_max[{m}] := {du_max_vals[m]:.1f};")
        lines.append(f"    aU_target[{m}] := 0.0;")
        lines.append(f"    aU_prev[{m}] := 0.0;")

    lines.append("\n    (* Initialize State Vectors to Standard Atmospheric Baseline *)")
    init_x = [1013.25, 0.0, 0.0, 0.0, 21.5, 1013.25, 2.5, 0.0]
    for r in range(8):
        lines.append(f"    aX_hat[{r}] := {init_x[r]:.2f};")
        lines.append(f"    aX_pred[{r}] := {init_x[r]:.2f};")
        lines.append(f"    aY_meas[{r}] := {init_x[r]:.2f};")
        lines.append(f"    aY_est[{r}] := {init_x[r]:.2f};")
        lines.append(f"    aInnovation[{r}] := 0.0;")

    lines.append("\n    bSystemColdInitDone := TRUE;")
    lines.append("END_IF;\n")

    # 2. Update sensor measurements vector Y_meas
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* 2.2 POPULATE MEASUREMENT OBSERVATION VECTOR Y_MEAS FROM ARBITRATED SENSORS                           *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("aY_meas[0] := r_VotedChamberPressure_mbar;")
    lines.append("aY_meas[1] := r_VotedCellNetWeight_g;")
    lines.append("aY_meas[2] := r_VotedCoriolisFlowRate_gs;")
    lines.append("aY_meas[3] := r_VotedAcousticWetting_Pct;")
    lines.append("aY_meas[4] := r_CellCasingThermocouple_DegC;")
    lines.append("aY_meas[5] := r_NitrogenSoakManifoldPress_bar * 1000.0;")
    lines.append("aY_meas[6] := r_GloveboxSolventVapor_ppm;")
    lines.append("aY_meas[7] := r_CentrifugeRotorActualSpeed_RPM;\n")

    # 3. Explicit unrolled a-priori state propagation: x_pred = A * x_hat + B * u_prev
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* 2.3 UNROLLED A-PRIORI STATE PROPAGATION: x_pred[k+1] = A * x_hat[k] + B * u[k-1]                    *)")
    lines.append("(* ==================================================================================================== *)")
    for r in range(8):
        term_A = " + ".join([f"(aA[{r}, {c}] * aX_hat[{c}])" for c in range(8)])
        term_B = " + ".join([f"(aB[{r}, {m}] * aU_prev[{m}])" for m in range(6)])
        lines.append(f"aX_pred[{r}] := {term_A} + {term_B};")

    lines.append("\n(* ==================================================================================================== *)")
    lines.append("(* 2.4 UNROLLED MODEL OUTPUT ESTIMATION & INNOVATION RESIDUAL CALCULATION                              *)")
    lines.append("(* ==================================================================================================== *)")
    for r in range(8):
        term_C = " + ".join([f"(aC[{r}, {c}] * aX_pred[{c}])" for c in range(8)])
        term_D = " + ".join([f"(aD[{r}, {m}] * aU_prev[{m}])" for m in range(6)])
        lines.append(f"aY_est[{r}] := {term_C} + {term_D};")
        lines.append(f"aInnovation[{r}] := aY_meas[{r}] - aY_est[{r}];")

    lines.append("\n(* ==================================================================================================== *)")
    lines.append("(* 2.5 A-POSTERIORI LUENBERGER STATE OBSERVER INNOVATION CORRECTION                                   *)")
    lines.append("(* ==================================================================================================== *)")
    for r in range(8):
        term_L = " + ".join([f"(aL[{r}, {c}] * aInnovation[{c}])" for c in range(8)])
        lines.append(f"aX_hat[{r}] := aX_pred[{r}] + {term_L};")

    lines.append("""
(* Physical Guard Clamping on Filtered State Estimates *)
IF aX_hat[0] < 0.0001 THEN aX_hat[0] := 0.0001; END_IF;
IF aX_hat[1] < 0.0 THEN aX_hat[1] := 0.0; END_IF;
IF aX_hat[2] < 0.0 THEN aX_hat[2] := 0.0; END_IF;
IF aX_hat[3] < 0.0 THEN aX_hat[3] := 0.0; ELSIF aX_hat[3] > 100.0 THEN aX_hat[3] := 100.0; END_IF;
IF aX_hat[5] < 0.0 THEN aX_hat[5] := 0.0; END_IF;
IF aX_hat[6] < 0.0 THEN aX_hat[6] := 0.0; END_IF;
IF aX_hat[7] < 0.0 THEN aX_hat[7] := 0.0; END_IF;

(* ==================================================================================================== *)
(* 2.6 CONTINUOUS MASS INTEGRATION & FIRST-PRINCIPLES VACUUM LEAK RATE EXTRACTION                       *)
(* ==================================================================================================== *)
(* Trapezoidal Numerical Integration of Coriolis Mass Flow: Mass [g] = Integral(flow * dt) *)
IF b_CellFillingActive AND r_VotedCoriolisFlowRate_gs > 0.001 THEN
    rCoriolisIntegratedMass_g := rCoriolisIntegratedMass_g + (r_VotedCoriolisFlowRate_gs * r_ScanDeltaSec);
END_IF;

(* Cumulative Injected Mass Arbitration: Fused Mass from Scale and Coriolis Totalizer *)
IF r_VotedCellNetWeight_g > 1.0 AND rCoriolisIntegratedMass_g > 1.0 THEN
    (* Cross-fused complimentary filter: 70% scale weight + 30% Coriolis flow integral *)
    r_CumulativeInjectedMass_g := (0.70 * r_VotedCellNetWeight_g) + (0.30 * rCoriolisIntegratedMass_g);
ELSIF r_VotedCellNetWeight_g > 1.0 THEN
    r_CumulativeInjectedMass_g := r_VotedCellNetWeight_g;
ELSE
    r_CumulativeInjectedMass_g := rCoriolisIntegratedMass_g;
END_IF;

(* Dynamic Vacuum Decay Leak Rate Calculation in Isolated Chamber Hold *)
IF n_PackMLStateIndex = 7 AND rVacDecayElapsedSec > 0.50 THEN
    rCalculatedDecay_mbar_min := ((r_VotedChamberPressure_mbar - rVacDecayInitialPress_mbar) / rVacDecayElapsedSec) * 60.0;
    IF rCalculatedDecay_mbar_min < 0.0 THEN
        rCalculatedDecay_mbar_min := 0.0;
    END_IF;
    r_VacuumDecayRate_mbar_min := rCalculatedDecay_mbar_min;
ELSE
    r_VacuumDecayRate_mbar_min := 0.0;
END_IF;
""")

    return "\n".join(lines)

if __name__ == '__main__':
    p3 = get_part3()
    print(f"Part 3 character length: {len(p3)}")
