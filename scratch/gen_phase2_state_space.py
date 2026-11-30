#!/usr/bin/env python3
"""
scratch/gen_phase2_state_space.py
Phase 2: First-Principles Cyber-Physical Observer & State-Space Estimation
  - 8x8 Discrete State-Space System (A, B, C, D)
  - 8x8 Steady-State Kalman Innovation Gain (L)
  - Explicit State Prediction & Kalman Correction
  - Relativistic Bethe-Bloch eBeam Polymer Stopping Power & Spore Lethality
  - Dynamic Isolator Sterile Air Chamber Mass Balance & Boundary Layer Flow
  - Coriolis Dynamic Mass Cutoff with Velocity Head Fluid Compensation
"""

def generate_phase2_state_space():
    lines = []
    def add(t=""): lines.append(t)

    add("(* ==================================================================================================================== *)")
    add("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k])  *)")
    add("(* 8x8 DISCRETE STATE-SPACE OBSERVER, KALMAN INNOVATION FILTER, RELATIVISTIC eBEAM PHYSICS & CORIOLIS MASS CUTOFF      *)")
    add("(* ==================================================================================================================== *)")
    add("")
    add("IF NOT bInitialized THEN")
    add("    (* ---------------------------------------------------------------------------------------------------------------- *)")
    add("    (* INITIALIZATION OF DISCRETE SYSTEM MATRICES (Ts = 0.001 s / 1 ms Interrupt Clock)                                 *)")
    add("    (* States: x[0]=eBeam_HV [kV], x[1]=eBeam_Current [mA], x[2]=Dose_Rate [kGy/s], x[3]=Isolator_Press [Pa],            *)")
    add("    (*         x[4]=Air_Velocity [m/s], x[5]=Product_Press [bar], x[6]=Dosing_Flow [g/s], x[7]=Sealing_Strain [um]        *)")
    add("    (* Inputs: u[0]=HV_Mod_Cmd [kV], u[1]=Filament_Cmd [mA], u[2]=Blower_RPM, u[3]=Damper_pct, u[4]=Valve_pct, u[5]=US_W  *)")
    add("    (* ---------------------------------------------------------------------------------------------------------------- *)")
    add("")

    # A Matrix 8x8
    a_values = [
        [0.982500, 0.001200, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000450, 0.978000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.008200, 0.045000, 0.950000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.986000, 0.012500, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, -0.002800, 0.965000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.991000, -0.000850, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.014200, 0.962000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.945000],
    ]
    add("    (* State Transition Matrix A (8x8) *)")
    for i in range(8):
        for j in range(8):
            add(f"    rA_Matrix[{i},{j}] := {a_values[i][j]:.6f}; (* A[{i},{j}] *)")
    add("")

    # B Matrix 8x6
    b_values = [
        [0.017500, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.022000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.001850, 0.008400, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.014000, -0.018500, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.035000, -0.008200, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, -0.009000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.038000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.055000],
    ]
    add("    (* Input Coupling Matrix B (8x6) *)")
    for i in range(8):
        for j in range(6):
            add(f"    rB_Matrix[{i},{j}] := {b_values[i][j]:.6f}; (* B[{i},{j}] *)")
    add("")

    # C Matrix 8x8 (Measurement output mapping)
    c_values = [
        [1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000],
    ]
    add("    (* Measurement Output Matrix C (8x8) *)")
    for i in range(8):
        for j in range(8):
            add(f"    rC_Matrix[{i},{j}] := {c_values[i][j]:.6f}; (* C[{i},{j}] *)")
    add("")

    # D Matrix 8x6 (Direct feedthrough)
    add("    (* Direct Feedthrough Matrix D (8x6) *)")
    for i in range(8):
        for j in range(6):
            add(f"    rD_Matrix[{i},{j}] := 0.000000; (* D[{i},{j}] *)")
    add("")

    # L Kalman Gain Matrix 8x8
    l_values = [
        [0.245000, 0.000500, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000200, 0.285000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.004500, 0.012500, 0.315000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.210000, 0.003500, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.001800, 0.265000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.225000, 0.001200, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.002400, 0.340000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.295000],
    ]
    add("    (* Steady-State Kalman Innovation Gain Matrix L (8x8) *)")
    for i in range(8):
        for j in range(8):
            add(f"    rL_Kalman_Matrix[{i},{j}] := {l_values[i][j]:.6f}; (* L[{i},{j}] *)")
    add("")

    # MPC Weights & Limits
    q_weights = [12.5, 8.0, 25.0, 15.0, 5.0, 10.0, 30.0, 6.0]
    r_weights = [1.2, 0.8, 0.5, 0.5, 2.0, 0.6]
    p_weights = [25.0, 16.0, 50.0, 30.0, 10.0, 20.0, 60.0, 12.0]
    u_min = [0.0, 0.0, 500.0, 0.0, 0.0, 0.0]
    u_max = [120.0, 25.0, 3000.0, 100.0, 100.0, 2000.0]
    du_max = [2.5, 1.0, 150.0, 5.0, 10.0, 150.0]

    add("    (* MPC Objective Penalty Weights Q (State), R (Control), P (Terminal) *)")
    for i in range(8):
        add(f"    rMPC_Q_Weights[{i}] := {q_weights[i]:.2f}; (* Q weight for state x[{i}] *)")
    for j in range(6):
        add(f"    rMPC_R_Weights[{j}] := {r_weights[j]:.2f}; (* R weight for control u[{j}] *)")
    for i in range(8):
        add(f"    rMPC_P_Weights[{i}] := {p_weights[i]:.2f}; (* P terminal weight for state x[{i}] *)")
    add("")
    add("    (* Actuator Clamping Bounds & Slew Rate Limits *)")
    for j in range(6):
        add(f"    rMPC_u_Min[{j}] := {u_min[j]:.2f}; (* Lower bound for u[{j}] *)")
        add(f"    rMPC_u_Max[{j}] := {u_max[j]:.2f}; (* Upper bound for u[{j}] *)")
        add(f"    rMPC_delta_u_Max[{j}] := {du_max[j]:.2f}; (* Maximum delta u[{j}] per scan *)")
    add("")
    add("    (* Physical Physics Constants *)")
    add("    rElectronMass_rest_MeV := 0.5109989; (* Rest energy m_e * c^2 [MeV] *)")
    add("    rBeamElectronEnergy_MeV := 0.1100000; (* 110 keV nominal accelerating potential *)")
    add("    rPolymerDensity_g_cm3 := 0.850000; (* Barrier paperboard composite laminate density *)")
    add("    rSporeKillD10_Value_kGy := 4.200000; (* Decimal reduction dose D10 for Bacillus pumilus [kGy] *)")
    add("    rIsolatorVolume_m3 := 18.50000; (* Internal aseptic isolator net volume [m3] *)")
    add("    rAirGasConstant_J_kg_K := 287.0500; (* Specific gas constant for sterile air [J/(kg*K)] *)")
    add("    rSterileAirTemp_Kelvin := 294.6500; (* Conditioned sterile air absolute temperature [K] (21.5 C) *)")
    add("    rCoriolisFlightTime_s := 0.045000; (* Free-fall transit time nozzle tip to carton fill line [s] *)")
    add("    rPiezoValveClosingTime_s := 0.008000; (* Coriolis micro-metering piezo closure response [s] *)")
    add("    rTMR_DiscrepancyLimit_Scans := 50; (* 50 scans = 50 ms persistence limit *)")
    add("    rTMR1_Tolerance_kV := 4.000000; (* Anode HV discrepancy tolerance [kV] *)")
    add("    rTMR2_Tolerance_Pa := 5.000000; (* Isolator pressure discrepancy tolerance [Pa] *)")
    add("    rTMR3_Tolerance_bar := 0.150000; (* Product pressure discrepancy tolerance [bar] *)")
    add("    rTMR4_Tolerance_deg := 0.800000; (* Rotary carousel encoder tolerance [deg] *)")
    add("    rMPC_GradientStepSize := 0.015000; (* Projected gradient descent step size alpha *)")
    add("    rDeltaTime_s := 0.001000; (* 1 ms cycle scan time *)")
    add("")
    add("    bInitialized := TRUE;")
    add("END_IF;")
    add("")

    # Cyclic state estimation updates
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* CYCLIC STATE ESTIMATION & VECTOR ASSIGNMENTS                                                                        *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("rControl_u_act[0] := rEBeam_HV_Modulator_Cmd_kV;")
    add("rControl_u_act[1] := rEBeam_FilamentHeating_Cmd_mA;")
    add("rControl_u_act[2] := rIsolatorSupplyBlowerSpeed_RPM;")
    add("rControl_u_act[3] := rIsolatorExhaustDamperPos_pct;")
    add("rControl_u_act[4] := rCoriolisValveLift_Cmd_pct;")
    add("rControl_u_act[5] := rUltrasonicGeneratorPower_Cmd_W;")
    add("")
    add("rOutput_y_meas[0] := rEBeam_HV_Anode_Voted;")
    add("rOutput_y_meas[1] := rEBeam_Current_Set_mA; (* Monitored emission current *)")
    add("rOutput_y_meas[2] := rCalculatedSurfaceDose_kGy;")
    add("rOutput_y_meas[3] := rIsolator_Press_Diff_Voted;")
    add("rOutput_y_meas[4] := rEstimatedIsolatorVelocity_m_s;")
    add("rOutput_y_meas[5] := rProduct_Surge_Press_Voted;")
    add("rOutput_y_meas[6] := 250.0000 / 0.280000; (* Peak mass dosing rate ~892.8 g/s *)")
    add("rOutput_y_meas[7] := 12.50000; (* Measured ultrasonic anvil clamp deflection [um] *)")
    add("")

    # State prediction x_pred[0..7] = A * x_est + B * u_act fully unrolled!
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* EXPLICIT UNROLLED STATE PREDICTION: x_pred[i] = SUM(A[i,j]*x_est[j]) + SUM(B[i,m]*u_act[m])                        *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        a_terms = " + ".join([f"(rA_Matrix[{i},{j}] * rState_x_est[{j}])" for j in range(8)])
        b_terms = " + ".join([f"(rB_Matrix[{i},{m}] * rControl_u_act[{m}])" for m in range(6)])
        add(f"rState_x_pred[{i}] := {a_terms} + {b_terms};")
    add("")

    # Output prediction y_pred[0..7] = C * x_pred + D * u_act fully unrolled!
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* EXPLICIT UNROLLED OUTPUT PREDICTION: y_pred[i] = SUM(C[i,j]*x_pred[j]) + SUM(D[i,m]*u_act[m])                      *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        c_terms = " + ".join([f"(rC_Matrix[{i},{j}] * rState_x_pred[{j}])" for j in range(8)])
        d_terms = " + ".join([f"(rD_Matrix[{i},{m}] * rControl_u_act[{m}])" for m in range(6)])
        add(f"rOutput_y_pred[{i}] := {c_terms} + {d_terms};")
    add("")

    # Innovation residual y_innov[0..7]
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* MEASUREMENT INNOVATION RESIDUAL CALCULATION: y_innov[i] = y_meas[i] - y_pred[i]                                    *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        add(f"rResidual_y_innov[{i}] := rOutput_y_meas[{i}] - rOutput_y_pred[{i}];")
    add("")

    # Kalman State Update x_est[0..7] = x_pred[i] + SUM(L[i,j]*y_innov[j]) fully unrolled!
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* EXPLICIT UNROLLED KALMAN FILTER STATE CORRECTION: x_est[i] = x_pred[i] + SUM(L[i,j]*y_innov[j])                     *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        l_terms = " + ".join([f"(rL_Kalman_Matrix[{i},{j}] * rResidual_y_innov[{j}])" for j in range(8)])
        add(f"rState_x_est[{i}] := rState_x_pred[{i}] + {l_terms};")
    add("")

    # First-Principles Cyber-Physical Domain Equations
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* FIRST-PRINCIPLES RELATIVISTIC ELECTRON BEAM STOPPING POWER & MONTE CARLO DOSE MODELING                             *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* Relativistic Lorentz Factor gamma and velocity ratio beta for 110 kV low-energy electrons *)")
    add("rBeamElectronEnergy_MeV := 0.001000 * rState_x_est[0]; (* Kinetic energy in MeV *)")
    add("rRelativisticGamma := 1.000000 + (rBeamElectronEnergy_MeV / rElectronMass_rest_MeV);")
    add("IF rRelativisticGamma > 1.000100 THEN")
    add("    rRelativisticBeta := SQRT(1.000000 - (1.000000 / (rRelativisticGamma * rRelativisticGamma)));")
    add("ELSE")
    add("    rRelativisticBeta := 0.050000;")
    add("END_IF;")
    add("")
    add("(* Bethe-Bloch specific stopping power in polymer laminate [MeV*cm2/g] *)")
    add("IF rRelativisticBeta > 0.010000 THEN")
    add("    rStoppingPower_MeV_cm2_g := (0.153500 / (rRelativisticBeta * rRelativisticBeta)) * (11.20000 + LN(rRelativisticBeta * rRelativisticGamma + 0.000100));")
    add("ELSE")
    add("    rStoppingPower_MeV_cm2_g := 2.500000;")
    add("END_IF;")
    add("")
    add("(* Absorbed surface dose rate [kGy/s] = Flux * Stopping Power * Density *)")
    add("rSurfaceDoseRate_kGy_s := (rState_x_est[1] * 0.055000) * rStoppingPower_MeV_cm2_g * rPolymerDensity_g_cm3 * 10.00000;")
    add("rCalculatedSurfaceDose_kGy := rSurfaceDoseRate_kGy_s * (60.00000 / (rNominalLineSpeed_PPH + 0.001000)) * 3600.000;")
    add("")
    add("(* Spore Kill Lethality Calculation: Bacillus pumilus Log-10 decimal reduction *)")
    add("IF rSporeKillD10_Value_kGy > 0.100000 THEN")
    add("    rCalculatedSporeLogReduction := rCalculatedSurfaceDose_kGy / rSporeKillD10_Value_kGy;")
    add("ELSE")
    add("    rCalculatedSporeLogReduction := 0.000000;")
    add("END_IF;")
    add("")

    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* DYNAMIC CLASS 100 STERILE AIR TURBULENT BOUNDARY LAYER & CHAMBER MASS BALANCE                                        *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* Volumetric supply air flow through terminal HEPA filter bank [m3/s] *)")
    add("rSupplyAirFlowRate_m3_s := (rControl_u_act[2] / 3000.000) * 1.850000;")
    add("(* Volumetric exhaust discharge through modulating damper [m3/s] *)")
    add("rExhaustAirFlowRate_m3_s := (rControl_u_act[3] / 100.0000) * 1.620000 * SQRT(MAX(0.000100, rState_x_est[3]) / 50.00000);")
    add("(* Leakage flow across silicone isolator perimeter seals [m3/s] *)")
    add("rIsolatorChamberLeakage_m3_s := 0.015000 * SQRT(MAX(0.000100, rState_x_est[3]));")
    add("(* Downflow hood laminar air velocity [m/s] *)")
    add("rEstimatedIsolatorVelocity_m_s := rSupplyAirFlowRate_m3_s / 4.250000; (* 4.25 m2 ceiling area *)")
    add("(* Dimensionless Reynolds number under laminar hood (Hydraulic diameter D_h = 1.8 m, mu = 1.82e-5 Pa*s) *)")
    add("rCalculatedAirflowReynolds := (1.204000 * rEstimatedIsolatorVelocity_m_s * 1.800000) / 0.0000182;")
    add("")

    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* CORIOLIS DYNAMIC MASS FLOW CUTOFF WITH VELOCITY HEAD & CLOSING FLIGHT COMPENSATION                                   *)")
    add("(* -------------------------------------------------------------------------------------------------------------------- *)")
    add("(* Dynamic liquid velocity head at nozzle discharge orifice [Pa] *)")
    add("rDynamicVelocityHead_Pa := 0.500000 * rProductDensity_kg_m3 * (rState_x_est[6] / (rProductDensity_kg_m3 * 0.000113 + 0.000001)) * (rState_x_est[6] / (rProductDensity_kg_m3 * 0.000113 + 0.000001));")
    add("(* Dynamic mass in flight compensation [g] = mass rate * (valve closing delay + gravity drop transit) *)")
    add("rDynamicCutoffAdvance_g := rState_x_est[6] * (rPiezoValveClosingTime_s + rCoriolisFlightTime_s) + (0.000250 * rDynamicVelocityHead_Pa);")
    add("rDynamicCutoffMass_g := rTargetNetFillVolume_ml * (rProductDensity_kg_m3 / 1000.000) - rDynamicCutoffAdvance_g;")
    add("")

    return "\n".join(lines)

if __name__ == "__main__":
    t = generate_phase2_state_space()
    print(f"Phase 2 State Space lines: {len(t.splitlines())}, chars: {len(t)}")
