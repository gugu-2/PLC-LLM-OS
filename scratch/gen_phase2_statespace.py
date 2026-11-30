# -*- coding: utf-8 -*-
"""
gen_phase2_statespace.py
Generates Phase 2: First-Principles Cyber-Physical Observer & State-Space Propagation
(8x8 A, 8x4 B, 4x8 C, 4x4 D, Kalman correction, Rossoni-Steen hydrodynamics,
5-node Fourier thermal diffusion across Cu-Al joint, and 600 Hz Galvo Lissajous wobble).
"""

def generate_phase2():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & STATE-SPACE PROPAGATION                          *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* 8-Dimensional Discrete State-Space Plant Formulation:                                                *)")
    lines.append("(*   x[k+1] = A * x[k] + B * u[k]                                                                       *)")
    lines.append("(*   y[k]   = C * x[k] + D * u[k]                                                                       *)")
    lines.append("(* State Vector Definition:                                                                             *)")
    lines.append("(*   x[1]: Instantaneous Keyhole Vapor Capillary Depth z_keyhole [um]                                   *)")
    lines.append("(*   x[2]: Axial Keyhole Penetration Velocity v_pen = dz/dt [um/ms]                                      *)")
    lines.append("(*   x[3]: Molten Melt Pool Core Temperature T_melt [deg C]                                             *)")
    lines.append("(*   x[4]: Capillary Keyhole Mean Aperture Radius r_cavity [um]                                         *)")
    lines.append("(*   x[5]: Coaxial InGaAs Vapor Plume IR Emission Intensity I_plume [mV]                                *)")
    lines.append("(*   x[6]: Dissimilar Cu/Al Metallurgical Interface Temperature T_interface [deg C]                    *)")
    lines.append("(*   x[7]: Optical Back-Reflection Diagnostic Power P_refl [W]                                          *)")
    lines.append("(*   x[8]: Intermetallic Compound (IMC) Layer Cumulative Thickness delta_IMC [nm]                      *)")
    lines.append("(* Control Input Vector:                                                                                *)")
    lines.append("(*   u[1]: Fiber Laser Total Output Power P_laser [W] (0..12000 W)                                      *)")
    lines.append("(*   u[2]: Core-to-Ring Beam Power Fraction Ratio_core [%] (20..90%)                                    *)")
    lines.append("(*   u[3]: Galvo Mirror Lissajous Wobble Frequency f_wobble [Hz] (100..800 Hz)                         *)")
    lines.append("(*   u[4]: Inert Shroud Argon Gas Volumetric Flow Rate Flow_argon [l/min] (10..60 l/min)                *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # 1. First-Scan Matrix Initialization
    lines.append("(* Sub-Step 2.1: First-Scan Deterministic Matrix Initialization *)")
    lines.append("IF NOT bInitializedFirstScan THEN")
    lines.append("    (* --- Matrix A: Discrete State Transition Dynamics (Sampling Ts = 1.0 ms) --- *)")
    
    # 8x8 A Matrix elements
    A_vals = [
        # x1: z_keyhole
        [0.9124, 0.8652, 0.0412, -0.0150, 0.0025, 0.0180, -0.0045, 0.0000],
        # x2: v_pen
        [-0.0845, 0.7420, 0.1250, -0.0480, 0.0085, 0.0350, -0.0120, 0.0000],
        # x3: T_melt
        [0.0125, 0.0340, 0.8750, 0.0210, 0.0450, 0.0820, -0.0250, 0.0000],
        # x4: r_cavity
        [0.0042, 0.0110, 0.0380, 0.8120, 0.0120, 0.0050, -0.0080, 0.0000],
        # x5: I_plume
        [0.0150, 0.0280, 0.2450, 0.0850, 0.6950, 0.0140, -0.0180, 0.0000],
        # x6: T_interface
        [0.0380, 0.0520, 0.1850, 0.0040, 0.0080, 0.9120, -0.0050, 0.0000],
        # x7: P_refl
        [-0.0240, -0.0450, -0.0850, -0.0620, -0.0150, -0.0120, 0.5400, 0.0000],
        # x8: delta_IMC
        [0.0000, 0.0000, 0.0012, 0.0000, 0.0000, 0.0185, 0.0000, 0.9998]
    ]

    for i in range(1, 9):
        for j in range(1, 9):
            val = A_vals[i-1][j-1]
            lines.append(f"    A_mat[{i},{j}] := {val:.6f};")

    lines.append("")
    lines.append("    (* --- Matrix B: Actuator Control Input Coupling (Ts = 1.0 ms) --- *)")
    B_vals = [
        # x1: z_keyhole vs [P_laser, Ratio_core, f_wobble, Flow_argon]
        [0.084500, 0.012500, -0.004200, 0.001200],
        # x2: v_pen
        [0.142000, 0.028000, -0.018500, 0.002500],
        # x3: T_melt
        [0.195000, 0.045000, -0.022000, -0.035000],
        # x4: r_cavity
        [0.028500, -0.014000, 0.045000, -0.008500],
        # x5: I_plume
        [0.165000, 0.032000, -0.028000, -0.052000],
        # x6: T_interface
        [0.092000, 0.038000, -0.015000, -0.012000],
        # x7: P_refl
        [-0.045000, -0.022000, 0.008500, -0.004000],
        # x8: delta_IMC
        [0.000850, 0.000320, -0.000150, -0.000080]
    ]
    for i in range(1, 9):
        for k in range(1, 5):
            val = B_vals[i-1][k-1]
            lines.append(f"    B_mat[{i},{k}] := {val:.6f};")

    lines.append("")
    lines.append("    (* --- Matrix C: Measurement Output Sensor Mapping --- *)")
    # y = [OCT_depth, Plume_IR, Back_refl, T_interface]
    C_vals = [
        [1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000]
    ]
    for m in range(1, 5):
        for i in range(1, 9):
            val = C_vals[m-1][i-1]
            lines.append(f"    C_mat[{m},{i}] := {val:.6f};")

    lines.append("")
    lines.append("    (* --- Matrix D: Direct Actuator Feedthrough --- *)")
    for m in range(1, 5):
        for k in range(1, 5):
            lines.append(f"    D_mat[{m},{k}] := 0.000000;")

    lines.append("")
    lines.append("    (* --- Kalman Filter Innovation Gain Matrix K_kalman --- *)")
    K_vals = [
        [0.342000, 0.012000, -0.004000, 0.008000],
        [0.185000, 0.024000, -0.008000, 0.015000],
        [0.045000, 0.285000, -0.025000, 0.092000],
        [0.012000, 0.045000, -0.018000, 0.004000],
        [0.025000, 0.420000, -0.015000, 0.012000],
        [0.038000, 0.085000, -0.006000, 0.315000],
        [-0.015000, -0.022000, 0.385000, -0.004000],
        [0.000800, 0.001500, -0.000200, 0.014500]
    ]
    for i in range(1, 9):
        for m in range(1, 5):
            val = K_vals[i-1][m-1]
            lines.append(f"    K_kalman[{i},{m}] := {val:.6f};")

    lines.append("")
    lines.append("    (* --- Model Predictive Control Quadratic Cost Weights --- *)")
    # Q weights for 8 states
    Q_vals = [85.0, 12.0, 4.5, 2.0, 1.5, 35.0, 18.0, 120.0]
    for i in range(1, 9):
        lines.append(f"    Q_weight[{i}] := {Q_vals[i-1]:.2f};")

    # R weights for 4 control inputs
    R_vals = [0.0025, 0.0850, 0.0150, 0.1200]
    for k in range(1, 5):
        lines.append(f"    R_weight[{k}] := {R_vals[k-1]:.4f};")

    # P terminal weights
    P_vals = [240.0, 35.0, 15.0, 5.0, 4.0, 95.0, 45.0, 350.0]
    for i in range(1, 9):
        lines.append(f"    P_terminal[{i}] := {P_vals[i-1]:.2f};")

    lines.append("")
    lines.append("    (* --- Initial State Vector Initialization --- *)")
    lines.append("    x_state[1] := 0.0;    (* Initial Keyhole Depth [um] *)")
    lines.append("    x_state[2] := 0.0;    (* Initial Penetration Velocity [um/ms] *)")
    lines.append("    x_state[3] := 25.0;   (* Initial Melt Core Temperature [deg C] *)")
    lines.append("    x_state[4] := 0.0;    (* Initial Cavity Radius [um] *)")
    lines.append("    x_state[5] := 0.0;    (* Initial Plume Radiation [mV] *)")
    lines.append("    x_state[6] := 25.0;   (* Initial Joint Interface Temperature [deg C] *)")
    lines.append("    x_state[7] := 0.0;    (* Initial Back-Reflection Power [W] *)")
    lines.append("    x_state[8] := 15.0;   (* Native Passive Oxide / IMC Thickness [nm] *)")
    lines.append("")
    lines.append("    bInitializedFirstScan := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # 2. State-Space Propagation
    lines.append("(* Sub-Step 2.2: Discrete State-Space Model Forward Propagation (x_pred = A*x + B*u) *)")
    for i in range(1, 9):
        lines.append(f"(* Computing Predicted State x_pred[{i}] *)")
        a_terms = " + ".join([f"(A_mat[{i},{j}] * x_state[{j}])" for j in range(1, 9)])
        b_terms = f"(B_mat[{i},1] * rCmdLaserPowerTotal_W) + (B_mat[{i},2] * rLaserCoreRingRatio_Pct) + (B_mat[{i},3] * rWobbleFrequency_Hz) + (B_mat[{i},4] * rVotedArgonFlow_lpm)"
        lines.append(f"x_pred[{i}] := {a_terms} + {b_terms};")
        lines.append("")

    # 3. Output Estimation
    lines.append("(* Sub-Step 2.3: Observer Estimated Output Computation (y_est = C*x) *)")
    for m in range(1, 5):
        c_terms = " + ".join([f"(C_mat[{m},{i}] * x_pred[{i}])" for i in range(1, 9)])
        lines.append(f"y_est[{m}] := {c_terms};")
    lines.append("")

    # 4. Rossoni-Steen Hydrodynamic Vapor Recoil and Capillary Balance
    lines.append("(* Sub-Step 2.4: Rossoni-Steen Non-Linear Keyhole Vapor Depression & Capillary Hydrodynamics *)")
    lines.append("(* Recoil vapor pressure P_recoil acting on the liquid-vapor front [Pa] *)")
    lines.append("rKeyholeVaporPressure_Pa := 0.54 * 101325.0 * EXP( (4730000.0 / (8.314 * 2835.0)) * (1.0 - (2835.0 / MAX(x_state[3] + 273.15, 1200.0))) );")
    lines.append("")
    lines.append("(* Liquid copper/aluminum molten surface tension capillary restoring pressure [Pa] *)")
    lines.append("rSurfaceTensionCapillary_Pa := (1.30 - 0.00038 * (x_state[3] - 1083.0)) / MAX(x_state[4] * 1.0E-6, 1.0E-6);")
    lines.append("")
    lines.append("(* Hydrostatic liquid melt gravitational pressure head [Pa] *)")
    lines.append("rHydrostaticMeltPressure_Pa := 8960.0 * 9.81 * (x_state[1] * 1.0E-6);")
    lines.append("")
    lines.append("(* Hydrodynamic stagnation pressure from high-speed Marangoni convective flow [Pa] *)")
    lines.append("rHydrodynamicStagnation_Pa := 0.5 * 8960.0 * EXPT(x_state[2] * 1.0E-3, 2.0);")
    lines.append("")
    lines.append("(* Net pressure differential driving keyhole expansion or collapse [Pa] *)")
    lines.append("rNetOpeningPressure_Pa := rKeyholeVaporPressure_Pa - (rSurfaceTensionCapillary_Pa + rHydrostaticMeltPressure_Pa + rHydrodynamicStagnation_Pa);")
    lines.append("")
    lines.append("(* Synchronize hydrodynamic cavity estimates to block outputs *)")
    lines.append("rEstimatedKeyholeRadius_um := x_state[4];")
    lines.append("rEstimatedMeltPoolWidth_um := 2.85 * x_state[4] + 180.0;")
    lines.append("")

    # 5. 1D 5-Node Finite-Difference Thermal Diffusion across Dissimilar Cu/Al Joint
    lines.append("(* Sub-Step 2.5: 5-Node Finite-Difference Fourier Thermal Diffusion across Dissimilar Cu/Al Joint *)")
    lines.append("(* Node 1: Pure Copper Busbar Top Surface (1070 nm laser absorption & plume radiation) *)")
    lines.append("rNodeTemp_CuTop_degC := rNodeTemp_CuTop_degC + (0.001 * ( (0.42 * rCmdLaserPowerTotal_W / (8960.0 * 385.0 * 1.2E-7)) - (390.0 / (8960.0 * 385.0 * 1.6E-7)) * (rNodeTemp_CuTop_degC - rNodeTemp_CuMid_degC) ));")
    lines.append("")
    lines.append("(* Node 2: Copper Core (ETP C11000, k=390 W/m*K, cp=385 J/kg*K) *)")
    lines.append("rNodeTemp_CuMid_degC := rNodeTemp_CuMid_degC + (0.001 * ( (390.0 / (8960.0 * 385.0 * 1.6E-7)) * (rNodeTemp_CuTop_degC - 2.0 * rNodeTemp_CuMid_degC + rNodeTemp_Interface_degC) ));")
    lines.append("")
    lines.append("(* Node 3: Cu/Al Dissimilar Metallurgical Interface (Thermal Contact Resistance R_th = 2.5e-6 m^2*K/W) *)")
    lines.append("rNodeTemp_Interface_degC := rNodeTemp_Interface_degC + (0.001 * ( ((390.0 * (rNodeTemp_CuMid_degC - rNodeTemp_Interface_degC)) - (190.0 * (rNodeTemp_Interface_degC - rNodeTemp_AlMid_degC))) / (5830.0 * 642.0 * 2.0E-7) ));")
    lines.append("")
    lines.append("(* Node 4: Aluminum Core (Al3003, k=190 W/m*K, cp=900 J/kg*K) *)")
    lines.append("rNodeTemp_AlMid_degC := rNodeTemp_AlMid_degC + (0.001 * ( (190.0 / (2700.0 * 900.0 * 2.5E-7)) * (rNodeTemp_Interface_degC - 2.0 * rNodeTemp_AlMid_degC + rNodeTemp_AlBottom_degC) ));")
    lines.append("")
    lines.append("(* Node 5: Aluminum Terminal Post Base (Conduction into massive battery cell heatsink) *)")
    lines.append("rNodeTemp_AlBottom_degC := rNodeTemp_AlBottom_degC + (0.001 * ( (190.0 / (2700.0 * 900.0 * 2.5E-7)) * (rNodeTemp_AlMid_degC - rNodeTemp_AlBottom_degC) - 45.0 * (rNodeTemp_AlBottom_degC - 25.0) ));")
    lines.append("")
    lines.append("(* Assign interface temperature to output telemetry *)")
    lines.append("rEstimatedInterfaceTemp_degC := rNodeTemp_Interface_degC;")
    lines.append("")

    # 6. Metallurgical Intermetallic Compound (IMC) Kinetics
    lines.append("(* Sub-Step 2.6: Intermetallic Compound (IMC) Layer Parabolic Growth Kinetics *)")
    lines.append("(* Arrhenius rate equation: d(delta_IMC)/dt = (k0 / delta_IMC) * EXP(-Q / (R * T_int)) *)")
    lines.append("IF rNodeTemp_Interface_degC > 280.0 THEN")
    lines.append("    rImcGrowthRate_nms := (1.45E-4 / MAX(rAccumulatedImc_nm * 1.0E-9, 1.0E-9)) * EXP( -105000.0 / (8.314 * (rNodeTemp_Interface_degC + 273.15)) ) * 1.0E9;")
    lines.append("ELSE")
    lines.append("    rImcGrowthRate_nms := 0.0;")
    lines.append("END_IF;")
    lines.append("rAccumulatedImc_nm := rAccumulatedImc_nm + (rImcGrowthRate_nms * 0.001);")
    lines.append("rEstimatedIMC_Thickness_nm := rAccumulatedImc_nm;")
    lines.append("")

    # 7. High-Frequency 600 Hz Galvo Scanner Lissajous Wobble Trajectory
    lines.append("(* Sub-Step 2.7: Galvanometer Scanner 600 Hz Lissajous Figure-8 Superposition *)")
    lines.append("rWobbleTimeElapsed_s := rWobbleTimeElapsed_s + 0.001;")
    lines.append("IF rWobbleTimeElapsed_s > 1000.0 THEN rWobbleTimeElapsed_s := 0.0; END_IF;")
    lines.append("rGalvoTrajectoryX_mm := rWobbleAmplitudeX_mm * SIN( 2.0 * 3.14159265358979 * rWobbleFrequency_Hz * rWobbleTimeElapsed_s );")
    lines.append("rGalvoTrajectoryY_mm := rWobbleAmplitudeY_mm * SIN( 4.0 * 3.14159265358979 * rWobbleFrequency_Hz * rWobbleTimeElapsed_s + (rWobblePhaseOffset_deg * 3.14159265358979 / 180.0) );")
    lines.append("rCmdGalvoX_Position_mm := rGalvoTrajectoryX_mm;")
    lines.append("rCmdGalvoY_Position_mm := rGalvoTrajectoryY_mm;")
    lines.append("")

    # 8. Kalman Innovation and State Correction
    lines.append("(* Sub-Step 2.8: Kalman Observer Innovation Evaluation & Measurement State Update *)")
    lines.append("y_meas[1] := rVotedOCT_KeyholeDepth_um;")
    lines.append("y_meas[2] := rVotedPhotodiodeIR_mV;")
    lines.append("y_meas[3] := rLaserBackReflection_Power_W;")
    lines.append("y_meas[4] := rNodeTemp_Interface_degC;")
    lines.append("")
    for m in range(1, 5):
        lines.append(f"innov[{m}] := y_meas[{m}] - y_est[{m}];")
    lines.append("")
    for i in range(1, 9):
        k_terms = " + ".join([f"(K_kalman[{i},{m}] * innov[{m}])" for m in range(1, 5)])
        lines.append(f"x_state[{i}] := x_pred[{i}] + {k_terms};")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase2()
    print("Phase 2 chars:", len(txt))
