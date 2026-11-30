#!/usr/bin/env python3
"""
scratch/battery_busbar/p3_observer.py
Generates Phase 2 ST: First-Principles Cyber-Physical State-Space Estimation
(x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]) for EV Battery Module Busbar Laser Welding.
Includes:
- Discrete State-Space Matrices A, B, C, D (8x8) Element-by-Element Initializations
- MPC Weights Q, R, P, Limits & Slew Rates Initializations
- Lissajous Wobble Oscillation Kinematics & Tangential Velocity Integration
- Keyhole Vapor Recoil Pressure vs Surface Tension Force Equilibrium
- Copper-Aluminum Dissimilar Metal Thermal Diffusion & Al2Cu IMC Layer Growth Kinetics
- In-line Four-Point Kelvin Micro-Resistance Observer & Innovation Filtering
"""

def generate_phase3_observer() -> str:
    lines = []
    
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION                                      *)")
    lines.append("(* DISCRETE STATE-SPACE: x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]                                *)")
    lines.append("(* THERMAL DISSIMILAR DIFFUSION, DYNAMIC KEYHOLE PENETRATION, Al2Cu IMC KINETICS & KELVIN RESISTANCE    *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.1: ONE-SHOT COEFFICIENT MATRICES & CONTROL PARAMETER INITIALIZATION                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bStateSpaceInitialized THEN")
    lines.append("    (* State Vector Definitions: *)")
    lines.append("    (* x[0]: Molten pool peak temperature T_pool [deg C] *)")
    lines.append("    (* x[1]: Dynamic keyhole penetration depth d_pen [um] *)")
    lines.append("    (* x[2]: Molten bead transverse width w_pool [um] *)")
    lines.append("    (* x[3]: Brittle intermetallic compound (Al2Cu) layer thickness delta_IMC [um] *)")
    lines.append("    (* x[4]: Optical laser back-reflection intensity I_refl [%] *)")
    lines.append("    (* x[5]: Galvanometer dynamic trajectory tracking error e_galvo [um] *)")
    lines.append("    (* x[6]: Pneumatic clamp finger contact force F_clamp [N] *)")
    lines.append("    (* x[7]: 4-wire electrical joint contact micro-resistance R_joint [uOhm] *)")
    lines.append("")
    lines.append("    (* Discrete State Transition Matrix mA_Matrix (8x8) *)")
    
    # Realistic 8x8 stable discrete matrix coefficients for laser busbar welding
    A_vals = [
        [0.8650, 0.0120, -0.0080, 0.0000, 0.0450, 0.0000, 0.0020, -0.0010],
        [0.0820, 0.9150,  0.0350, 0.0000, -0.0650, -0.0120, 0.0040, 0.0000],
        [0.0450, 0.0280,  0.8920, 0.0000, -0.0220,  0.0080, 0.0010, 0.0000],
        [0.0035, 0.0012,  0.0008, 0.9850,  0.0000,  0.0000, -0.0005, 0.0025],
        [-0.0150, -0.0450, -0.0120, 0.0000, 0.7200, 0.0350, 0.0000, 0.0000],
        [0.0000,  0.0000,  0.0000, 0.0000, 0.0000,  0.8100, 0.0000, 0.0000],
        [0.0000,  0.0000,  0.0000, 0.0000, 0.0000,  0.0000, 0.9400, 0.0000],
        [0.0018, -0.0042, -0.0025, 0.0380, 0.0000,  0.0000, -0.0085, 0.9650]
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    mA_Matrix[{i}, {j}] := {A_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Control Input Coupling Matrix mB_Matrix (8x8) *)")
    lines.append("    (* Controls u = [P_laser, f_wobble, A_wobble, v_weld, P_clamp, Q_gas, dz_focus, F_kelvin]^T *)")
    
    B_vals = [
        [0.2450, -0.0850, -0.1250, -0.3200, 0.0000, -0.0450, 0.0150, 0.0000],
        [0.1850,  0.0450,  0.0650, -0.4100, 0.0120,  0.0000, 0.0380, 0.0000],
        [0.0920,  0.1150,  0.2200, -0.2800, 0.0000,  0.0000, -0.0180, 0.0000],
        [0.0015, -0.0008, -0.0012, -0.0035, 0.0000,  0.0000, 0.0000, 0.0000],
        [-0.0350, -0.0150, -0.0250, 0.0450, 0.0000,  0.0000, 0.0280, 0.0000],
        [0.0000,  0.0420,  0.0580,  0.0120, 0.0000,  0.0000, 0.0000, 0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000, 65.500,  0.0000, 0.0000, 0.0000],
        [-0.0008, 0.0002,  0.0004,  0.0015, -0.0025, 0.0000, 0.0000, -0.0120]
    ]

    for i in range(8):
        for m in range(8):
            lines.append(f"    mB_Matrix[{i}, {m}] := {B_vals[i][m]:.4f};")
    lines.append("")

    lines.append("    (* Measurement Output Matrix mC_Matrix (8x8) *)")
    for i in range(8):
        for j in range(8):
            val = 1.0000 if i == j else 0.0000
            lines.append(f"    mC_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* Direct Feedthrough Transmission Matrix mD_Matrix (8x8) *)")
    for i in range(8):
        for m in range(8):
            lines.append(f"    mD_Matrix[{i}, {m}] := 0.0000;")
    lines.append("")

    lines.append("    (* Model Predictive Control Quadratic Cost Penalty Diagonals *)")
    lines.append("    (* Q: Penalty on state deviation from nominal setpoint *)")
    Q_weights = [0.08, 0.85, 0.45, 1.20, 0.35, 0.50, 0.25, 1.50]
    for i in range(8):
        lines.append(f"    mQ_Weight[{i}] := {Q_weights[i]:.4f};")
    lines.append("")

    lines.append("    (* R: Penalty on control actuator magnitude and slew *)")
    R_weights = [0.00025, 0.00150, 0.0500, 0.0200, 0.0100, 0.0050, 0.0020, 0.0080]
    for m in range(8):
        lines.append(f"    mR_Weight[{m}] := {R_weights[m]:.5f};")
    lines.append("")

    lines.append("    (* P: Terminal cost penalty matrix diagonal *)")
    P_weights = [0.25, 2.50, 1.20, 3.80, 0.95, 1.40, 0.80, 4.50]
    for i in range(8):
        lines.append(f"    mP_TerminalWeight[{i}] := {P_weights[i]:.4f};")
    lines.append("")

    lines.append("    (* Actuator Physical Saturation Minimum & Maximum Bounds *)")
    lines.append("    aControlMin[0] := 0.0;     aControlMax[0] := 6000.0;  aControlSlewMax[0] := 250.0; (* P_laser [W] *)")
    lines.append("    aControlMin[1] := 150.0;   aControlMax[1] := 1000.0;  aControlSlewMax[1] := 50.0;  (* f_wobble [Hz] *)")
    lines.append("    aControlMin[2] := 0.10;    aControlMax[2] := 4.00;    aControlSlewMax[2] := 0.25;  (* A_wobble [mm] *)")
    lines.append("    aControlMin[3] := 5.0;     aControlMax[3] := 120.0;   aControlSlewMax[3] := 10.0;  (* v_weld [mm/s] *)")
    lines.append("    aControlMin[4] := 1.0;     aControlMax[4] := 6.5;     aControlSlewMax[4] := 0.5;   (* P_clamp [bar] *)")
    lines.append("    aControlMin[5] := 10.0;    aControlMax[5] := 45.0;    aControlSlewMax[5] := 3.0;   (* Q_gas [l/min] *)")
    lines.append("    aControlMin[6] := -800.0;  aControlMax[6] := 800.0;   aControlSlewMax[6] := 100.0; (* dz_focus [um] *)")
    lines.append("    aControlMin[7] := 5.0;     aControlMax[7] := 35.0;    aControlSlewMax[7] := 5.0;   (* F_kelvin [N] *)")
    lines.append("")

    lines.append("    (* Initialize State Vectors to Nominal Ambient / Clamped Conditions *)")
    lines.append("    aState_x[0] := 25.0;    (* Ambient melt pool temperature [deg C] *)")
    lines.append("    aState_x[1] := 0.0;     (* Zero initial penetration [um] *)")
    lines.append("    aState_x[2] := 0.0;     (* Zero initial bead width [um] *)")
    lines.append("    aState_x[3] := 0.0;     (* Zero initial IMC thickness [um] *)")
    lines.append("    aState_x[4] := 0.0;     (* Zero initial back reflection [%] *)")
    lines.append("    aState_x[5] := 0.0;     (* Zero initial galvo tracking error [um] *)")
    lines.append("    aState_x[6] := 350.0;   (* Initial clamp force [N] *)")
    lines.append("    aState_x[7] := 5.2;     (* Initial nominal contact resistance [uOhm] *)")
    lines.append("")
    lines.append("    bStateSpaceInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.2: LISSAJOUS WOBBLE OSCILLATION KINEMATICS & TRAJECTORY INTEGRATION                               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Continuous Angular Phase Integration: theta[k] = theta[k-1] + 2*pi*f_wobble * dt *)")
    lines.append("fWobble_OscillationPhase_rad := fWobble_OscillationPhase_rad + (2.0 * 3.141592653589793 * fGalvo_DynamicWobbleFreq_Hz * fCycleTime_s);")
    lines.append("IF fWobble_OscillationPhase_rad >= 6.283185307179586 THEN")
    lines.append("    fWobble_OscillationPhase_rad := fWobble_OscillationPhase_rad - 6.283185307179586;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Lissajous Circular/Elliptical High-Frequency Wobble Trajectory Offsets *)")
    lines.append("fWobble_Instantaneous_X_um := (fGalvo_DynamicWobbleAmp_mm * 1000.0 * 0.5) * COS(fWobble_OscillationPhase_rad);")
    lines.append("fWobble_Instantaneous_Y_um := (fGalvo_DynamicWobbleAmp_mm * 1000.0 * 0.5) * SIN(fWobble_OscillationPhase_rad);")
    lines.append("")
    lines.append("(* Dynamic Tangential Wobble Speed: v_tangential = pi * Amplitude * Frequency *)")
    lines.append("(* Effective Seam Laser Traverse Speed: v_eff = sqrt(v_weld^2 + v_tangential^2) *)")
    lines.append("aControl_u[0] := fLaser_PowerCommand_W;")
    lines.append("aControl_u[1] := fGalvo_DynamicWobbleFreq_Hz;")
    lines.append("aControl_u[2] := fGalvo_DynamicWobbleAmp_mm;")
    lines.append("aControl_u[3] := fRecipe_WeldVelocity_Target;")
    lines.append("aControl_u[4] := fClampBar_ProportionalPressure_bar;")
    lines.append("aControl_u[5] := fArgonFlow_MassFlowCmd_l_min;")
    lines.append("aControl_u[6] := fGalvo_Command_Z_Focus_um;")
    lines.append("aControl_u[7] := 15.0; (* Kelvin probe contact force [N] *)")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.3: THERMAL DIFFUSION, KEYHOLE FORCE BALANCE & IMC GROWTH KINETICS                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Fresnel Absorption Transition from Solid Cold Copper (12%) to Vapor Keyhole (42%) *)")
    lines.append("IF aState_x[0] < 1085.0 THEN")
    lines.append("    (* Below copper melting point 1085 C *)")
    lines.append("    fLaser_FresnelAbsorptionCoeff := 0.12 + (0.08 * (aState_x[0] / 1085.0));")
    lines.append("ELSE")
    lines.append("    (* Molten pool & keyhole multiple internal reflections *)")
    lines.append("    fLaser_FresnelAbsorptionCoeff := 0.20 + (0.22 * ((aState_x[0] - 1085.0) / 1500.0));")
    lines.append("    IF fLaser_FresnelAbsorptionCoeff > 0.48 THEN fLaser_FresnelAbsorptionCoeff := 0.48; END_IF;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Dynamic Vapor Recoil Pressure keeping keyhole open against capillary collapse *)")
    lines.append("IF aState_x[0] > 1800.0 THEN")
    lines.append("    (* Clausius-Clapeyron recoil pressure approximation *)")
    lines.append("    fKeyhole_RecoilPressure_bar := 0.54 * 1.013 * EXP(12.5 * (1.0 - (2560.0 / (aState_x[0] + 273.15))));")
    lines.append("    fKeyhole_SurfaceTensionPressure_bar := 1.25 / (0.15 + (aState_x[2] * 0.0005));")
    lines.append("ELSE")
    lines.append("    fKeyhole_RecoilPressure_bar := 0.01;")
    lines.append("    fKeyhole_SurfaceTensionPressure_bar := 2.50;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Intermetallic Compound (Al2Cu) Growth Rate: Arrhenius Reaction Model *)")
    lines.append("(* Rapid exponential growth when interfacial temperature exceeds 548 C eutectic *)")
    lines.append("IF aState_x[0] > 548.0 THEN")
    lines.append("    fIMC_GrowthKineticRate_um_s := 0.015 * EXP(-45000.0 / (8.314 * (aState_x[0] + 273.15)));")
    lines.append("    aState_x[3] := aState_x[3] + (fIMC_GrowthKineticRate_um_s * fCycleTime_s);")
    lines.append("ELSE")
    lines.append("    fIMC_GrowthKineticRate_um_s := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.4: DISCRETE STATE-SPACE MATRIX MULTIPLICATION (x[k+1] = A*x[k] + B*u[k])                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"(* Compute Next State Candidate x_next[{i}] *)")
        a_terms = [f"(mA_Matrix[{i}, {j}] * aState_x[{j}])" for j in range(8)]
        b_terms = [f"(mB_Matrix[{i}, {m}] * aControl_u[{m}])" for m in range(8)]
        all_terms = a_terms + b_terms
        expr = " +\n    ".join(all_terms)
        lines.append(f"aStateNext_x[{i}] :=\n    {expr};")
        lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.5: OBSERVER MEASUREMENT INNOVATION UPDATE (Luenberger Correction from 2oo3 Sensors)               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* State 0: Molten Pool Temperature Correction from 2oo3 Pyrometer *)")
    lines.append("aState_x[0] := aStateNext_x[0] + 0.18 * (fTMR_Pyrometer_Voted - aStateNext_x[0]);")
    lines.append("")
    lines.append("(* State 1: Penetration Depth Dynamic Estimator bounded by physical tab thickness (1500 um) *)")
    lines.append("aState_x[1] := aStateNext_x[1];")
    lines.append("IF aState_x[1] < 0.0 THEN aState_x[1] := 0.0; END_IF;")
    lines.append("IF aState_x[1] > 1600.0 THEN aState_x[1] := 1600.0; END_IF;")
    lines.append("")
    lines.append("(* State 2: Molten Bead Width *)")
    lines.append("aState_x[2] := aStateNext_x[2];")
    lines.append("IF aState_x[2] < 0.0 THEN aState_x[2] := 0.0; END_IF;")
    lines.append("")
    lines.append("(* State 3: Al2Cu Intermetallic Compound Layer Thickness [um] *)")
    lines.append("IF aState_x[3] > 15.0 THEN aState_x[3] := 15.0; END_IF;")
    lines.append("")
    lines.append("(* State 4: Back-Reflection Intensity from Photodiode Sensor *)")
    lines.append("aState_x[4] := aStateNext_x[4] + 0.25 * (fLaser_BackReflection_Raw - aStateNext_x[4]);")
    lines.append("")
    lines.append("(* State 5: Galvanometer Dynamic Tracking Error *)")
    lines.append("aState_x[5] := ABS(fGalvo_Command_X_um - fTMR_GalvoPos_X_Voted);")
    lines.append("")
    lines.append("(* State 6: Clamp Finger Force from 2oo3 Load Cell *)")
    lines.append("aState_x[6] := aStateNext_x[6] + 0.22 * (fTMR_ClampForce_Voted - aStateNext_x[6]);")
    lines.append("")
    lines.append("(* State 7: 4-Point Kelvin Joint Micro-Resistance In-Line Reading Integration *)")
    lines.append("IF bKelvin_MeasurementReady AND bKelvin_SenseCircuitContinuity THEN")
    lines.append("    fKelvin_FilteredResistance_uOhm := 0.85 * fKelvin_FilteredResistance_uOhm + 0.15 * fKelvin_Resistance_Raw_uOhm;")
    lines.append("    aState_x[7] := fKelvin_FilteredResistance_uOhm;")
    lines.append("ELSE")
    lines.append("    (* Resistance estimated from constriction and IMC layer when Kelvin probe is retracted *)")
    lines.append("    aState_x[7] := 4.50 + (0.35 * aState_x[3]) + (120.0 / (aState_x[6] + 10.0));")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.6: DISPATCH OBSERVER OUTPUTS TO FUNCTION BLOCK TELEMETRY                                          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("fObserver_MeltPoolTemp_degC         := aState_x[0];")
    lines.append("fObserver_KeyholePenetration_um     := aState_x[1];")
    lines.append("fObserver_MeltPoolWidth_um          := aState_x[2];")
    lines.append("fObserver_IMCLayerThickness_um      := aState_x[3];")
    lines.append("fObserver_BackReflection_pct        := aState_x[4];")
    lines.append("fObserver_GalvoTrackingError_um     := aState_x[5];")
    lines.append("fObserver_ClampFingerForce_N        := aState_x[6];")
    lines.append("fObserver_JointContactMicroOhm      := aState_x[7];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_observer()
    print(f"Generated Phase 3 Observer: {len(content):,} characters")
