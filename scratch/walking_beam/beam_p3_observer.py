#!/usr/bin/env python3
"""
scratch/walking_beam/beam_p3_observer.py
Generates Phase 3 ST: First-Principles Cyber-Physical Discrete State-Space Estimation,
2D Finite-Difference Transient Heat Conduction Observer (5x5 Grid), Stefan-Boltzmann Non-Linear
Radiation, Skid-Mark Cold Spot Modeling, and Arrhenius Dynamic Scale Oxidation & Decarburization.
"""

def generate_phase3_observer() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE & 2D TRANSIENT THERMAL OBSERVER                 *)")
    lines.append("(* DISCRETE STATE-SPACE: x[k+1] = A*x[k] + B*u[k] + L*(y - y_hat), y[k] = C*x[k] + D*u[k]                *)")
    lines.append("(* 2D FINITE-DIFFERENCE TRANSIENT FOURIER CONDUCTION, STEFAN-BOLTZMANN RADIATION, SKID-MARK SHADOW,    *)")
    lines.append("(* & ARRHENIUS HIGH-TEMPERATURE STEEL SCALE OXIDATION & DECARBURIZATION DEPTH MASS LOSS OBSERVER         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # --- 3.1: State-Space Matrices Initialization ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.1: ONE-SHOT COEFFICIENT MATRICES & CONTROL PARAMETER INITIALIZATION                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bStateSpaceInitialized THEN")
    lines.append("    (* Cyber-Physical State Vector Definitions: *)")
    lines.append("    (* x[0]: Billet Surface Temperature T_surf [deg C] *)")
    lines.append("    (* x[1]: Billet Center Core Temperature T_core [deg C] *)")
    lines.append("    (* x[2]: Furnace Chamber Gas Temperature T_gas [deg C] *)")
    lines.append("    (* x[3]: Flue Gas Residual Oxygen Concentration C_O2 [%] *)")
    lines.append("    (* x[4]: Metallic Recuperator Preheated Air Temperature T_air [deg C] *)")
    lines.append("    (* x[5]: Rolling Mill Pacing Delay Dwell Time t_dwell [s] *)")
    lines.append("    (* x[6]: Surface Scale Oxide Thickness x_scale [um] *)")
    lines.append("    (* x[7]: Hydraulic Walking Beam Skew Deflection Delta_y_skew [mm] *)")
    lines.append("")
    lines.append("    (* Discrete State Transition Matrix mA_Matrix (8x8) *)")

    # Discrete 8x8 A matrix for heavy metallurgical walking beam reheating furnace
    A_vals = [
        [0.9820,  0.0125,  0.0045,  0.0000,  0.0010, -0.0002, -0.0005,  0.0000],
        [0.0150,  0.9840,  0.0000,  0.0000,  0.0000, -0.0001,  0.0000,  0.0000],
        [0.0020,  0.0000,  0.9650, -0.0050,  0.0220,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000, -0.0015,  0.9120, -0.0008,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0180,  0.0000,  0.9580,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9995,  0.0000,  0.0000],
        [0.0085,  0.0000,  0.0025,  0.0150,  0.0000,  0.0040,  0.9920,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8850]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    mA_Matrix[{i}, {j}] := {A_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Control Input Coupling Matrix mB_Matrix (8x8) *)")
    lines.append("    (* Controls u = [u_gas_z1, u_gas_z2, u_gas_z3, u_gas_z4, u_air_vfd, u_draft, u_pace, u_skew_trim]^T *)")
    B_vals = [
        [0.0015,  0.0035,  0.0085,  0.0042, -0.0020,  0.0005, -0.0050,  0.0000],
        [0.0002,  0.0008,  0.0022,  0.0018, -0.0005,  0.0001, -0.0080,  0.0000],
        [0.0350,  0.0650,  0.1250,  0.0820, -0.0450,  0.0150,  0.0000,  0.0000],
        [-0.0080, -0.0120, -0.0250, -0.0150,  0.0480, -0.0040,  0.0000,  0.0000],
        [0.0050,  0.0120,  0.0280,  0.0150,  0.0220, -0.0080,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.1000,  0.0000],
        [0.0002,  0.0005,  0.0012,  0.0008,  0.0015,  0.0000,  0.0025,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000, -0.1550]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    mB_Matrix[{i}, {j}] := {B_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Measurement Output Observation Matrix mC_Matrix (8x8) *)")
    lines.append("    (* Outputs y = [T_roof_z4, O2_flue, T_air_recup, Q_gas_tot, Q_air_tot, P_draft, Skew_mm, T_pyro_dis]^T *)")
    C_vals = [
        [0.0850,  0.0000,  0.9150,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.4500, -2.5000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  4.2000, 22.5000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0001,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000],
        [0.9850,  0.0150,  0.0000,  0.0000,  0.0000,  0.0000, -0.0120,  0.0000]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    mC_Matrix[{i}, {j}] := {C_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Direct Feedthrough Matrix mD_Matrix (8x8) *)")
    for i in range(8):
        for j in range(8):
            val = 0.0
            if i == 3 and j in [0, 1, 2, 3]: # Gas valves directly feed total gas flow measurement
                val = 25.0
            elif i == 4 and j == 4: # Air VFD directly feeds total air flow
                val = 220.0
            elif i == 5 and j == 5: # Draft damper directly feeds chamber draft
                val = -0.0012
            lines.append(f"    mD_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* Observer Kalman Innovation Correction Gain Matrix mL_Gain (8x8) *)")
    L_vals = [
        [0.0450,  0.0000,  0.0000,  0.0001,  0.0000,  0.0000,  0.0000,  0.0850],
        [0.0120,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0250],
        [0.1550, -0.0150,  0.0050,  0.0005, -0.0001,  0.0020,  0.0000,  0.0000],
        [0.0000,  0.2250,  0.0000, -0.0002,  0.0005,  0.0000,  0.0000,  0.0000],
        [0.0050,  0.0000,  0.1850,  0.0001,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0005,  0.0025,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0010],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.2500,  0.0000]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    mL_Gain[{i}, {j}] := {L_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Initialize State Vector Initial Conditions *)")
    lines.append("    aState_x[0] := 25.0;   (* Billet Surface Temp [deg C] *)")
    lines.append("    aState_x[1] := 25.0;   (* Billet Core Temp [deg C] *)")
    lines.append("    aState_x[2] := 800.0;  (* Furnace Chamber Gas Temp [deg C] *)")
    lines.append("    aState_x[3] := 2.00;   (* Flue Gas O2 [%] *)")
    lines.append("    aState_x[4] := 450.0;  (* Recuperator Air Preheat [deg C] *)")
    lines.append("    aState_x[5] := 0.0;    (* Mill Pace Delay [s] *)")
    lines.append("    aState_x[6] := 10.0;   (* Initial Scale Thickness [um] *)")
    lines.append("    aState_x[7] := 0.0;    (* Beam Skew Deflection [mm] *)")
    lines.append("")

    lines.append("    (* Initialize 2D Billet Finite-Difference Grid (5x5 Nodes) *)")
    for i in range(5):
        for j in range(5):
            lines.append(f"    aBilletGrid_Temp[{i}, {j}] := 25.0;")
            lines.append(f"    aBilletGrid_Temp_next[{i}, {j}] := 25.0;")
    lines.append("")

    lines.append("    (* MPC Tuning Penalty Matrices & Actuator Limits *)")
    q_weights = [1.50, 2.50, 0.80, 5.00, 0.50, 0.20, 1.20, 8.00]
    r_weights = [0.10, 0.10, 0.10, 0.10, 0.05, 0.08, 0.20, 0.50]
    p_weights = [4.50, 8.50, 1.50, 10.0, 1.00, 0.50, 2.50, 15.0]
    u_min = [0.0, 0.0, 0.0, 0.0, 20.0, 10.0, 0.5, -20.0]
    u_max = [100.0, 100.0, 100.0, 100.0, 100.0, 100.0, 3.5, 20.0]
    slew_lim = [5.0, 5.0, 5.0, 5.0, 10.0, 8.0, 0.5, 10.0]
    for i in range(8):
        lines.append(f"    mQ_Weight[{i}] := {q_weights[i]:.2f};")
        lines.append(f"    mR_Weight[{i}] := {r_weights[i]:.2f};")
        lines.append(f"    mP_Weight[{i}] := {p_weights[i]:.2f};")
        lines.append(f"    aControlLowerLimit[{i}] := {u_min[i]:.2f};")
        lines.append(f"    aControlUpperLimit[{i}] := {u_max[i]:.2f};")
        lines.append(f"    aControlSlewLimit[{i}] := {slew_lim[i]:.2f};")
    lines.append("")
    lines.append("    bStateSpaceInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    # --- 3.2: Assemble Current Control & Measurement Vectors ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.2: CYBER-PHYSICAL VECTOR PACKING & OBSERVATION PROPAGATION                                         *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Map current actuator demands into control vector aControl_u *)")
    lines.append("aControl_u[0] := fActuator_GasValve_Zone1_Cmd_Pct;")
    lines.append("aControl_u[1] := fActuator_GasValve_Zone2_Cmd_Pct;")
    lines.append("aControl_u[2] := fActuator_GasValve_Zone3_Cmd_Pct;")
    lines.append("aControl_u[3] := fActuator_GasValve_Zone4_Cmd_Pct;")
    lines.append("aControl_u[4] := (fActuator_AirBlowerVFD_Cmd_rpm / 1500.0) * 100.0;")
    lines.append("aControl_u[5] := fActuator_DraftDamper_Cmd_Pct;")
    lines.append("aControl_u[6] := 60.0 / fRecipe_BeamCycleTargetTime_s; (* walking frequency [cpm] *)")
    lines.append("aControl_u[7] := fSkewTrim_Pct;")
    lines.append("")
    lines.append("(* Map plant feedback sensors into measurement vector aMeasurement_y *)")
    lines.append("aMeasurement_y[0] := fTMR_Zone4_Voted_degC;")
    lines.append("aMeasurement_y[1] := fTMR_FlueO2_Voted_Pct;")
    lines.append("aMeasurement_y[2] := fFeedback_RecuperatorAirTemp_degC;")
    lines.append("aMeasurement_y[3] := fFeedback_GasFlow_Zone1_Nm3h + fFeedback_GasFlow_Zone2_Nm3h + fFeedback_GasFlow_Zone3_Nm3h + fFeedback_GasFlow_Zone4_Nm3h;")
    lines.append("aMeasurement_y[4] := fFeedback_AirFlow_Zone1_Nm3h + fFeedback_AirFlow_Zone2_Nm3h + fFeedback_AirFlow_Zone3_Nm3h + fFeedback_AirFlow_Zone4_Nm3h;")
    lines.append("aMeasurement_y[5] := fFeedback_ChamberDraftPress_mbar;")
    lines.append("aMeasurement_y[6] := fSkewError_mm;")
    lines.append("aMeasurement_y[7] := fFeedback_DischargePyrometer_degC;")
    lines.append("")

    # --- 3.3: Unrolled Observer Innovation and State Propagation ---
    lines.append("(* Unroll Observer Output Estimation y_hat = C*x + D*u *)")
    for i in range(8):
        c_terms = " + ".join([f"(mC_Matrix[{i}, {j}] * aState_x[{j}])" for j in range(8)])
        d_terms = " + ".join([f"(mD_Matrix[{i}, {j}] * aControl_u[{j}])" for j in range(8)])
        lines.append(f"aObsOutput_y_hat[{i}] := {c_terms} + {d_terms};")
    lines.append("")

    lines.append("(* Calculate Output Innovation Estimation Error vector (y - y_hat) *)")
    for i in range(8):
        lines.append(f"aObsInnovation_err[{i}] := aMeasurement_y[{i}] - aObsOutput_y_hat[{i}];")
    lines.append("")

    lines.append("(* Unroll Discrete State Propagation: x[k+1] = A*x[k] + B*u[k] + L*err[k] *)")
    for i in range(8):
        a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aState_x[{j}])" for j in range(8)])
        b_terms = " + ".join([f"(mB_Matrix[{i}, {j}] * aControl_u[{j}])" for j in range(8)])
        l_terms = " + ".join([f"(mL_Gain[{i}, {j}] * aObsInnovation_err[{j}])" for j in range(8)])
        lines.append(f"aState_x_next[{i}] := {a_terms} + {b_terms} + {l_terms};")
    lines.append("")

    lines.append("(* Commit Next Estimated State with Physical Sanity Clamps *)")
    lines.append("aState_x[0] := LIMIT(20.0, aState_x_next[0], 1300.0); (* T_surf *)")
    lines.append("aState_x[1] := LIMIT(20.0, aState_x_next[1], 1280.0); (* T_core *)")
    lines.append("aState_x[2] := LIMIT(100.0, aState_x_next[2], 1400.0); (* T_gas *)")
    lines.append("aState_x[3] := LIMIT(0.05, aState_x_next[3], 20.90); (* C_O2 *)")
    lines.append("aState_x[4] := LIMIT(20.0, aState_x_next[4], 850.0); (* T_air *)")
    lines.append("aState_x[5] := LIMIT(0.0, aState_x_next[5], 7200.0); (* t_dwell *)")
    lines.append("aState_x[6] := LIMIT(0.0, aState_x_next[6], 2000.0); (* x_scale *)")
    lines.append("aState_x[7] := LIMIT(-10.0, aState_x_next[7], 10.0); (* Skew *)")
    lines.append("")

    # --- 3.4: 2D Finite-Difference Unsteady Transient Heat Conduction Observer ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.3: 2D FINITE-DIFFERENCE TRANSIENT HEAT CONDUCTION (5x5 BILLET CROSS-SECTION GRID)                  *)")
    lines.append("(* FOURIER DIFFERENTIAL EQUATION: rho*Cp * dT/dt = div(k * grad(T))                                      *)")
    lines.append("(* BOUNDARIES: STEFAN-BOLTZMANN RADIATION + HIGH-VELOCITY CONVECTION + SKID-MARK SHADOW CONDUCTANCE    *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")
    lines.append("(* Evaluate Temperature-Dependent Steel Thermal Conductivity k(T) [W/(m·K)] *)")
    lines.append("IF aState_x[0] < 800.0 THEN")
    lines.append("    fSteelThermalConductivity_W_mK := 48.0 - (0.022 * aState_x[0]);")
    lines.append("ELSE")
    lines.append("    fSteelThermalConductivity_W_mK := 26.0 + (0.004 * (aState_x[0] - 800.0));")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Evaluate Steel Specific Heat Capacity Cp(T) Accounting for Pearlite-Austenite Latent Peak *)")
    lines.append("IF (aState_x[0] >= 710.0) AND (aState_x[0] <= 760.0) THEN")
    lines.append("    fSteelSpecificHeat_J_kgK := 880.0; (* Phase transformation peak *)")
    lines.append("ELSIF aState_x[0] < 710.0 THEN")
    lines.append("    fSteelSpecificHeat_J_kgK := 480.0 + (0.35 * aState_x[0]);")
    lines.append("ELSE")
    lines.append("    fSteelSpecificHeat_J_kgK := 650.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Calculate Thermal Diffusivity alpha = k / (rho * Cp) [m2/s] *)")
    lines.append("fSteelThermalDiffusivity_m2_s := fSteelThermalConductivity_W_mK / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK);")
    lines.append("(* Fourier Stability Modulus Fo = alpha * dt / dx^2 *)")
    lines.append("fFourierNumber_Fo := fSteelThermalDiffusivity_m2_s * fCycleTime_s / (fGridSpatialStep_dx_m * fGridSpatialStep_dx_m);")
    lines.append("")

    lines.append("(* Evaluate Surface Heat Flux Boundary Conditions from Surrounding Chamber Gas *)")
    lines.append("(* Non-linear Stefan-Boltzmann Radiation: q_rad = sigma * F * eps * (T_gas_K^4 - T_surf_K^4) *)")
    lines.append("fTemp_Term := ((aState_x[2] + 273.15) / 1000.0);")
    lines.append("fTemp_RadiationFlux_W_m2 := fStefanBoltzmann_Sigma * fRadiationExchangeFactor_F * fSteelEmissivity_Epsilon *")
    lines.append("    ((fTemp_Term * fTemp_Term * fTemp_Term * fTemp_Term * 1.0E12) -")
    lines.append("     (((aState_x[0] + 273.15) / 1000.0) * ((aState_x[0] + 273.15) / 1000.0) * ((aState_x[0] + 273.15) / 1000.0) * ((aState_x[0] + 273.15) / 1000.0) * 1.0E12));")
    lines.append("(* Convective Heat Flux: q_conv = h * (T_gas - T_surf) *)")
    lines.append("fTemp_ConvectiveFlux_W_m2 := fConvectiveHeatCoeff_W_m2K * (aState_x[2] - aState_x[0]);")
    lines.append("fTemp_TotalSurfaceFlux_W_m2 := fTemp_RadiationFlux_W_m2 + fTemp_ConvectiveFlux_W_m2;")
    lines.append("")

    lines.append("(* Explicit Spatial Finite-Difference Temperature Propagation Across 5x5 Matrix *)")
    # For all 25 nodes (i=0..4, j=0..4):
    for i in range(5):
        for j in range(5):
            # Check if internal node or boundary node
            is_internal = (1 <= i <= 3) and (1 <= j <= 3)
            is_core = (i == 2 and j == 2)
            is_bottom = (j == 0)
            is_top = (j == 4)
            is_left = (i == 0)
            is_right = (i == 4)
            
            lines.append(f"(* Node ({i}, {j}): {'Core' if is_core else ('Internal' if is_internal else 'Boundary')} *)")
            if is_internal:
                # 4-neighbor standard laplacian
                lines.append(f"aBilletGrid_Temp_next[{i}, {j}] := aBilletGrid_Temp[{i}, {j}] + fFourierNumber_Fo * ("
                             f"aBilletGrid_Temp[{i+1}, {j}] + aBilletGrid_Temp[{i-1}, {j}] + "
                             f"aBilletGrid_Temp[{i}, {j+1}] + aBilletGrid_Temp[{i}, {j-1}] - "
                             f"4.0 * aBilletGrid_Temp[{i}, {j}]);")
            else:
                # Boundary node receives surface heat flux
                # Neighbor selection for boundary
                nbr_terms = []
                count = 0
                if i > 0:
                    nbr_terms.append(f"aBilletGrid_Temp[{i-1}, {j}]")
                    count += 1
                if i < 4:
                    nbr_terms.append(f"aBilletGrid_Temp[{i+1}, {j}]")
                    count += 1
                if j > 0:
                    nbr_terms.append(f"aBilletGrid_Temp[{i}, {j-1}]")
                    count += 1
                if j < 4:
                    nbr_terms.append(f"aBilletGrid_Temp[{i}, {j+1}]")
                    count += 1
                nbr_str = " + ".join(nbr_terms)
                
                # If bottom node, account for skid-mark contact heat loss to water-cooled post
                if is_bottom and (i in [1, 2, 3]):
                    lines.append(f"fTemp_Term := (aBilletGrid_Temp[{i}, {j}] - fFeedback_CoolingWaterSupply_degC) / fSkidMarkContactResistance_m2K_W;")
                    lines.append(f"aBilletGrid_Temp_next[{i}, {j}] := aBilletGrid_Temp[{i}, {j}] + fFourierNumber_Fo * ("
                                 f"{nbr_str} - {count}.0 * aBilletGrid_Temp[{i}, {j}]) + "
                                 f"(fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * (fTemp_TotalSurfaceFlux_W_m2 - fTemp_Term);")
                else:
                    lines.append(f"aBilletGrid_Temp_next[{i}, {j}] := aBilletGrid_Temp[{i}, {j}] + fFourierNumber_Fo * ("
                                 f"{nbr_str} - {count}.0 * aBilletGrid_Temp[{i}, {j}]) + "
                                 f"(fCycleTime_s / (fSteelDensity_kg_m3 * fSteelSpecificHeat_J_kgK * fGridSpatialStep_dx_m)) * fTemp_TotalSurfaceFlux_W_m2;")
    lines.append("")

    lines.append("(* Copy Next Grid State into Current Grid State Array *)")
    for i in range(5):
        for j in range(5):
            lines.append(f"aBilletGrid_Temp[{i}, {j}] := aBilletGrid_Temp_next[{i}, {j}];")
    lines.append("")

    lines.append("(* Extract Key Metallurgical Temperatures from 2D Finite Difference Grid *)")
    lines.append("fStatus_BilletAvgSurfaceTemp_degC := (aBilletGrid_Temp[0, 2] + aBilletGrid_Temp[4, 2] + aBilletGrid_Temp[2, 0] + aBilletGrid_Temp[2, 4]) * 0.25;")
    lines.append("fStatus_BilletAvgQuarterTemp_degC := (aBilletGrid_Temp[1, 1] + aBilletGrid_Temp[1, 3] + aBilletGrid_Temp[3, 1] + aBilletGrid_Temp[3, 3]) * 0.25;")
    lines.append("fStatus_BilletAvgCoreTemp_degC    := aBilletGrid_Temp[2, 2];")
    lines.append("fStatus_BilletCoreToSurfaceGradient_degC := ABS(fStatus_BilletAvgSurfaceTemp_degC - fStatus_BilletAvgCoreTemp_degC);")
    lines.append("(* Skid-mark localized cold spot delta-T between insulated surface and saddle contact *)")
    lines.append("fStatus_SkidMarkColdSpotDelta_degC := ABS(aBilletGrid_Temp[2, 4] - aBilletGrid_Temp[2, 0]);")
    lines.append("")

    # --- 3.5: Dynamic Scale Formation & Decarburization Mass Loss Observer ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.4: ARRHENIUS DYNAMIC SCALE OXIDATION & DECARBURIZATION DEPTH PREDICTOR                             *)")
    lines.append("(* PARABOLIC OXIDATION LAW: dx_scale/dt = Kp / (2 * x_scale) * (P_O2 / 0.21)^0.1667                     *)")
    lines.append("(* DECARBURIZATION DIFFUSION: d_decarb/dt = D_C(T) / (2 * d_decarb)                                     *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Parabolic Rate Constant Kp(T) via Arrhenius Exponential *)")
    lines.append("IF fStatus_BilletAvgSurfaceTemp_degC >= 650.0 THEN")
    lines.append("    fTemp_Term := -fArrheniusScale_ActivationEnergy_J / (fUniversalGasConst_R_J_molK * (fStatus_BilletAvgSurfaceTemp_degC + 273.15));")
    lines.append("    (* Taylor expansion approximation for exp(term) to maintain pure real-time determinism *)")
    lines.append("    fTemp_Sum := 1.0 + fTemp_Term + (0.5 * fTemp_Term * fTemp_Term) + (0.16667 * fTemp_Term * fTemp_Term * fTemp_Term);")
    lines.append("    IF fTemp_Sum < 0.0001 THEN fTemp_Sum := 0.0001; END_IF;")
    lines.append("    fScaleGrowthRate_um_s := (fArrheniusScale_PreExp_kp0 * fTemp_Sum * (fTMR_FlueO2_Voted_Pct / 20.90)) / (2.0 * MAX(1.0, fScaleThickness_um));")
    lines.append("    fScaleThickness_um := fScaleThickness_um + (fScaleGrowthRate_um_s * fCycleTime_s);")
    lines.append("    (* Specific Scale Loss Rate: (kg scale / ton steel) *)")
    lines.append("    fStatus_ScaleLossRate_kg_per_t := (fScaleThickness_um * 1.0E-6 * 5200.0 * (4.0 * fRecipe_BilletCrossSection_mm * 1.0E-3 * fRecipe_BilletLength_m)) /")
    lines.append("                                      (fRecipe_BilletNominalWeight_kg / 1000.0);")
    lines.append("    fStatus_CumulativeScaleLoss_t := fStatus_CumulativeScaleLoss_t + (fStatus_ScaleLossRate_kg_per_t * (fStatus_FurnaceThroughput_tph / 3600.0) * fCycleTime_s * 1.0E-3);")
    lines.append("    (* Decarburization Depth Diffusion: D_C = D0 * exp(-Q/RT) *)")
    lines.append("    fTemp_Term := -fDecarbActivationEnergy_J / (fUniversalGasConst_R_J_molK * (fStatus_BilletAvgSurfaceTemp_degC + 273.15));")
    lines.append("    fTemp_Sum := 1.0 + fTemp_Term + (0.5 * fTemp_Term * fTemp_Term);")
    lines.append("    IF fTemp_Sum < 0.00001 THEN fTemp_Sum := 0.00001; END_IF;")
    lines.append("    fCumulativeDecarbDepth_um := fCumulativeDecarbDepth_um + ((fDecarbDiffusionCoeff_m2_s * fTemp_Sum / (2.0 * MAX(1.0E-6, fCumulativeDecarbDepth_um * 1.0E-6))) * fCycleTime_s * 1.0E6);")
    lines.append("END_IF;")
    lines.append("fStatus_DecarbDepth_um := fCumulativeDecarbDepth_um;")
    lines.append("")

    # --- 3.6: Combustion Totalization & Thermal Heat Balance ---
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.5: COMBUSTION TOTALIZATION, ENERGY FLOWS & THERMAL EFFICIENCY TELEMETRY                             *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("fStatus_TotalNaturalGasFlow_Nm3h := fFeedback_GasFlow_Zone1_Nm3h + fFeedback_GasFlow_Zone2_Nm3h + fFeedback_GasFlow_Zone3_Nm3h + fFeedback_GasFlow_Zone4_Nm3h;")
    lines.append("fStatus_TotalCombustionAirFlow_Nm3h := fFeedback_AirFlow_Zone1_Nm3h + fFeedback_AirFlow_Zone2_Nm3h + fFeedback_AirFlow_Zone3_Nm3h + fFeedback_AirFlow_Zone4_Nm3h;")
    lines.append("fTemp_ThermalPowerInput_kW := (fStatus_TotalNaturalGasFlow_Nm3h / 3600.0) * fRecipe_NaturalGasCalorific_MJ_Nm3 * 1000.0;")
    lines.append("IF fStatus_FurnaceThroughput_tph > 5.0 THEN")
    lines.append("    fStatus_SpecificFuelConsumption_Nm3_per_t := fStatus_TotalNaturalGasFlow_Nm3h / fStatus_FurnaceThroughput_tph;")
    lines.append("    fStatus_SpecificEnergy_GJ_per_t := (fStatus_SpecificFuelConsumption_Nm3_per_t * fRecipe_NaturalGasCalorific_MJ_Nm3) / 1000.0;")
    lines.append("    fTemp_SteelEnthalpyGain_kW := (fStatus_FurnaceThroughput_tph * 1000.0 / 3600.0) * fSteelSpecificHeat_J_kgK * (fStatus_BilletAvgCoreTemp_degC - 25.0) / 1000.0;")
    lines.append("    IF fTemp_ThermalPowerInput_kW > 100.0 THEN")
    lines.append("        fStatus_FurnaceThermalEfficiency_Pct := LIMIT(10.0, (fTemp_SteelEnthalpyGain_kW / fTemp_ThermalPowerInput_kW) * 100.0, 92.0);")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("(* Metallic Recuperator Thermal Heat Recovery Effectiveness *)")
    lines.append("IF fFeedback_FlueGasTemp_RecupIn_degC > 200.0 THEN")
    lines.append("    fStatus_RecuperatorEfficiency_Pct := LIMIT(20.0, ((fFeedback_RecuperatorAirTemp_degC - 25.0) / (fFeedback_FlueGasTemp_RecupIn_degC - 25.0)) * 100.0, 85.0);")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase3_observer()
    print(f"Generated P3 Observer: {len(txt):,} characters, {len(txt.splitlines())} lines.")
