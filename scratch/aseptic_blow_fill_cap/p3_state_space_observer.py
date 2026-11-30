# -*- coding: utf-8 -*-
"""
p3_state_space_observer.py - Phase 2: First-Principles Cyber-Physical 8x8 Discrete State-Space Model & Observer
for FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock.
"""

def generate_p3_state_space_observer() -> str:
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 DISCRETE STATE-SPACE MODEL & LUENBERGER OBSERVER                            *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* Discrete State Vector x[k] in R^8 (Sampling period Ts = 1.0 ms):                                                         *)")
    lines.append("(*   x[1] : Infrared Preform Heating Body Temperature [deg C]                                                               *)")
    lines.append("(*   x[2] : Blow Mold Cavity Internal Pneumatic Pressure [bar]                                                              *)")
    lines.append("(*   x[3] : Servo Stretch Rod Axial Linear Velocity [mm/s]                                                                  *)")
    lines.append("(*   x[4] : Dynamic Air Recovery System (ARS) Intermediate Receiver Pressure [bar]                                          *)")
    lines.append("(*   x[5] : Cleanroom Sterile Isolator Core Positive Differential Pressure [Pa]                                             *)")
    lines.append("(*   x[6] : Sanitary Liquid Product Dosing Manifold Pressure [bar]                                                          *)")
    lines.append("(*   x[7] : Aseptic Dosing Nozzle Fluid Jet Velocity [m/s]                                                                  *)")
    lines.append("(*   x[8] : Capper Spindle Magnetic Hysteresis Dynamic Tightening Torque [Nm]                                               *)")
    lines.append("(*                                                                                                                          *)")
    lines.append("(* Control Input Vector u[k] in R^6:                                                                                        *)")
    lines.append("(*   u[1] : Infrared Oven Thyristor Firing Angle / Master Lamp Heating Duty [%]                                             *)")
    lines.append("(*   u[2] : Brushless Servo Stretch Rod Motor Quadrature Torque Current Iq [A]                                              *)")
    lines.append("(*   u[3] : High-Pressure Blow Valve Fast Proportional Pilot Pulse Duty [%]                                                  *)")
    lines.append("(*   u[4] : Dynamic Air Recovery Proportional Directional Recycling Valve [%]                                              *)")
    lines.append("(*   u[5] : Isolator HEPA H14 Laminar Supply Air Blower Inverter Speed [%]                                                  *)")
    lines.append("(*   u[6] : Sanitary Dosing Diaphragm Valve Proportional Actuator Lift [%]                                                  *)")
    lines.append("(*                                                                                                                          *)")
    lines.append("(* Output Measurement Vector y[k] in R^6:                                                                                   *)")
    lines.append("(*   y[1] : 2oo3 Voted Preform Temperature [deg C]                                                                          *)")
    lines.append("(*   y[2] : 2oo3 Voted P2 High-Pressure Blow Molding Pressure [bar]                                                         *)")
    lines.append("(*   y[3] : Measured Air Recovery Receiver Tank Pressure [bar]                                                              *)")
    lines.append("(*   y[4] : 2oo3 Voted Isolator Differential Barrier Pressure [Pa]                                                          *)")
    lines.append("(*   y[5] : 2oo3 Voted Product Manifold Dosing Pressure [bar]                                                               *)")
    lines.append("(*   y[6] : High-Speed Electromagnetic Inductive Flowmeter Instantaneous Rate [mL/s]                                        *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("")

    # Discrete system matrices (Ts = 1.0 ms)
    # A matrix (8x8)
    A = [
        [0.9955,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0018,  0.9880,  0.0042, -0.0025,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000, -0.0120,  0.9620,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0215,  0.0000,  0.9810,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.9912,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9845, -0.0085,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0450,  0.9520,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9780],
    ]

    # B matrix (8x6)
    B = [
        [0.0185,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0035,  0.0450, -0.0180,  0.0000,  0.0000],
        [0.0000,  0.0820,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0380,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0240,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.0125],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0750],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
    ]

    # C matrix (6x8)
    C = [
        [1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  140.625, 0.0000],
    ]

    # D matrix (6x6)
    D = [
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0015,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
    ]

    # Luenberger Gain matrix L (8x6)
    L = [
        [0.3200,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.3800,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0450,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.3400,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.3100,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.3600,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0150,  0.0022],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
    ]

    lines.append("(* 2.1 One-Time Discrete Matrix Initialization *)")
    lines.append("IF bSysFirstScan OR (NOT bObsInitialized) THEN")
    lines.append("    (* State Transition Matrix A [8x8] *)")
    for i in range(8):
        for j in range(8):
            lines.append(f"    A_mat[{i+1}, {j+1}] := {A[i][j]:.4f};")
    lines.append("")
    lines.append("    (* Input Coupling Matrix B [8x6] *)")
    for i in range(8):
        for m in range(6):
            lines.append(f"    B_mat[{i+1}, {m+1}] := {B[i][m]:.4f};")
    lines.append("")
    lines.append("    (* Measurement Output Matrix C [6x8] *)")
    for i in range(6):
        for j in range(8):
            lines.append(f"    C_mat[{i+1}, {j+1}] := {C[i][j]:.4f};")
    lines.append("")
    lines.append("    (* Direct Feedthrough Matrix D [6x6] *)")
    for i in range(6):
        for m in range(6):
            lines.append(f"    D_mat[{i+1}, {m+1}] := {D[i][m]:.4f};")
    lines.append("")
    lines.append("    (* Luenberger Observer Gain Matrix L [8x6] *)")
    for i in range(8):
        for k in range(6):
            lines.append(f"    L_obs[{i+1}, {k+1}] := {L[i][k]:.4f};")
    lines.append("")
    lines.append("    (* Initialize State Vectors to Nominal Operating Point *)")
    lines.append("    x_state[1] := rSpPreformTemp_degC;          (* Preform body temp [deg C] *)")
    lines.append("    x_state[2] := 0.0;                          (* Cavity gauge pressure [bar] *)")
    lines.append("    x_state[3] := 0.0;                          (* Stretch rod speed [mm/s] *)")
    lines.append("    x_state[4] := rSpAirRecoveryPress_bar;      (* Air recovery receiver [bar] *)")
    lines.append("    x_state[5] := rSpIsolatorDiffPress_Pa;      (* Isolator differential overpressure [Pa] *)")
    lines.append("    x_state[6] := rSpProductTankPress_bar;      (* Dosing manifold pressure [bar] *)")
    lines.append("    x_state[7] := 0.0;                          (* Dosing fluid jet velocity [m/s] *)")
    lines.append("    x_state[8] := 0.0;                          (* Capper dynamic torque [Nm] *)")
    lines.append("    bObsInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 2.2 Construct Measured Output Vector y_meas from Voted Telemetry *)")
    lines.append("y_meas[1] := rVotedPreformTemp_degC;        (* y1: Voted preform pyrometer [deg C] *)")
    lines.append("y_meas[2] := rVotedP2BlowPress_bar;          (* y2: Voted P2 blow molding pressure [bar] *)")
    lines.append("y_meas[3] := rAirRecoveryTankPress_bar;      (* y3: Intermediate recovery receiver [bar] *)")
    lines.append("y_meas[4] := rVotedIsolatorPress_Pa;         (* y4: Voted cleanroom isolator barrier [Pa] *)")
    lines.append("y_meas[5] := rVotedProductPress_bar;         (* y5: Voted product manifold pressure [bar] *)")
    lines.append("y_meas[6] := aValve_FlowRate_mLs[1];         (* y6: Sample active filling valve rate [mL/s] *)")
    lines.append("")

    lines.append("(* 2.3 Construct Actuator Control Input Vector u_ctrl *)")
    lines.append("u_ctrl[1] := rInfraredLampPower_pct;         (* u1: Infrared oven lamp heating power [%] *)")
    lines.append("u_ctrl[2] := rServoStretchSpeed_mms / 250.0; (* u2: Stretch rod normalized torque current [A] *)")
    lines.append("IF bCmdP2FinalBlowValve THEN")
    lines.append("    u_ctrl[3] := 100.0;                      (* u3: P2 final blow solenoid energized [%] *)")
    lines.append("ELSIF bCmdP1PreBlowValve THEN")
    lines.append("    u_ctrl[3] := 35.0;                       (* u3: P1 pre-blow solenoid energized [%] *)")
    lines.append("ELSE")
    lines.append("    u_ctrl[3] := 0.0;                        (* u3: Blow valve closed [%] *)")
    lines.append("END_IF;")
    lines.append("IF bCmdAirRecoveryValve THEN")
    lines.append("    u_ctrl[4] := 100.0;                      (* u4: ARS air recovery valve open [%] *)")
    lines.append("ELSE")
    lines.append("    u_ctrl[4] := 0.0;                        (* u4: ARS air recovery valve closed [%] *)")
    lines.append("END_IF;")
    lines.append("u_ctrl[5] := rIsolatorFanVFD_pct;            (* u5: Isolator HEPA blower inverter speed [%] *)")
    lines.append("u_ctrl[6] := rProductDosingValveLift_pct;    (* u6: Product dosing valve lift [%] *)")
    lines.append("")

    lines.append("(* 2.4 Unrolled Forward Output Prediction: y_est = C * x_state + D * u_ctrl *)")
    for i in range(6):
        terms_c = [f"(C_mat[{i+1}, {j+1}] * x_state[{j+1}])" for j in range(8) if abs(C[i][j]) > 1e-6]
        terms_d = [f"(D_mat[{i+1}, {m+1}] * u_ctrl[{m+1}])" for m in range(6) if abs(D[i][m]) > 1e-6]
        all_terms = terms_c + terms_d
        if all_terms:
            expr = " + ".join(all_terms)
        else:
            expr = "0.0"
        lines.append(f"y_est[{i+1}] := {expr};")
    lines.append("")

    lines.append("(* 2.5 Innovation Error Vector: obs_err = y_meas - y_est *)")
    for i in range(6):
        lines.append(f"obs_err[{i+1}] := y_meas[{i+1}] - y_est[{i+1}];")
    lines.append("")

    lines.append("(* 2.6 Full State Propagation & Observer Correction: x_pred = A*x + B*u + L*obs_err *)")
    for i in range(8):
        terms_a = [f"(A_mat[{i+1}, {j+1}] * x_state[{j+1}])" for j in range(8) if abs(A[i][j]) > 1e-6]
        terms_b = [f"(B_mat[{i+1}, {m+1}] * u_ctrl[{m+1}])" for m in range(6) if abs(B[i][m]) > 1e-6]
        terms_l = [f"(L_obs[{i+1}, {k+1}] * obs_err[{k+1}])" for k in range(6) if abs(L[i][k]) > 1e-6]
        all_terms = terms_a + terms_b + terms_l
        if all_terms:
            expr = " + ".join(all_terms)
        else:
            expr = "0.0"
        lines.append(f"x_pred[{i+1}] := {expr};")
    lines.append("")

    lines.append("(* 2.7 State Physical Sanity Limits & State Vector Update: x_state[k+1] = x_pred *)")
    lines.append("(* x1: Preform Temperature [20.0 .. 150.0 deg C] *)")
    lines.append("x_state[1] := LIMIT(20.0, x_pred[1], 150.0);")
    lines.append("(* x2: Cavity Internal Pressure [0.0 .. 45.0 bar] *)")
    lines.append("x_state[2] := LIMIT(0.0, x_pred[2], 45.0);")
    lines.append("(* x3: Servo Stretch Rod Speed [-500.0 .. 2500.0 mm/s] *)")
    lines.append("x_state[3] := LIMIT(-500.0, x_pred[3], 2500.0);")
    lines.append("(* x4: Air Recovery Tank Pressure [0.0 .. 25.0 bar] *)")
    lines.append("x_state[4] := LIMIT(0.0, x_pred[4], 25.0);")
    lines.append("(* x5: Isolator Differential Pressure [-20.0 .. 120.0 Pa] *)")
    lines.append("x_state[5] := LIMIT(-20.0, x_pred[5], 120.0);")
    lines.append("(* x6: Product Manifold Pressure [0.0 .. 6.0 bar] *)")
    lines.append("x_state[6] := LIMIT(0.0, x_pred[6], 6.0);")
    lines.append("(* x7: Dosing Liquid Jet Velocity [0.0 .. 12.0 m/s] *)")
    lines.append("x_state[7] := LIMIT(0.0, x_pred[7], 12.0);")
    lines.append("(* x8: Capping Torque [0.0 .. 5.0 Nm] *)")
    lines.append("x_state[8] := LIMIT(0.0, x_pred[8], 5.0);")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_p3_state_space_observer()
    print(f"p3_state_space_observer generated: {len(p3):,} characters")
