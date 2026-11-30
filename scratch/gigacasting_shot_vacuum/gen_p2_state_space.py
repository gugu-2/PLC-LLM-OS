# scratch/gigacasting_shot_vacuum/gen_p2_state_space.py
"""
Generates Phase 2: First-Principles Cyber-Physical State-Space Estimation & Observer
for FB_Foundry_GigaCasting_HighVacuum_ShotControl.
"""

def generate_phase2() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OBSERVER                           *)")
    lines.append("(* DISCRETE STATE-SPACE FORMULATION (dt = 1.0 ms):                                                      *)")
    lines.append("(*   x[k+1] = A * x[k] + B * u[k]                                                                       *)")
    lines.append("(*   y[k]   = C * x[k] + D * u[k]                                                                       *)")
    lines.append("(*   x_est[k+1] = x_pred[k+1] + L * (y_meas[k] - y_est[k])                                              *)")
    lines.append("(* INTEGRATED CYBER-PHYSICAL SUBSYSTEMS:                                                                *)")
    lines.append("(*   - 8x8 HYDRAULIC INJECTION & DIE CAVITY COUPLED DYNAMICS                                            *)")
    lines.append("(*   - P-Q2 FLUID DYNAMICS (MOLTEN AL-ALLOY FLOW, RUNNER HEAD LOSSES, INGATE VELOCITY)                   *)")
    lines.append("(*   - 4-CORNER TIE-BAR THERMO-ELASTIC STRAIN & PLATEN TILT EQUALIZATION (80,000 kN)                   *)")
    lines.append("(*   - 32-ZONE DIE SURFACE HEAT FLUX & TEMPERATURE ESTIMATION                                           *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # First Scan Matrix Initialization
    lines.append("(* ==================== FIRST-SCAN MATRIX & PARAMETER INITIALIZATION ==================== *)")
    lines.append("IF b_FirstScanInit THEN")
    lines.append("    (* Mechanical & Hydraulic Geometry Initialization *)")
    lines.append("    r_Cyl_HeadArea_m2 := 0.096211275;      (* 350 mm bore injection cylinder head area [m2] *)")
    lines.append("    r_Cyl_RodArea_m2 := 0.064795349;       (* 200 mm rod annular piston area [m2] *)")
    lines.append("    r_Plunger_Area_m2 := 0.020106193;      (* 160 mm shot sleeve plunger tip area [m2] *)")
    lines.append("    r_Gate_Area_m2 := 0.004200000;         (* Megacasting total ingate cross-section [m2] *)")
    lines.append("    r_Alu_Density_kg_m3 := 2450.0;         (* Liquid AlSi10MnMg density at 685 deg C [kg/m3] *)")
    lines.append("    r_Hyd_OilDensity_kg_m3 := 870.0;        (* HFC water-glycol fire-resistant fluid density [kg/m3] *)")
    lines.append("    r_TieBar_Diameter_mm := 680.0;         (* 680 mm solid forged alloy tie-bar column [mm] *)")
    lines.append("    r_TieBar_CrossSection_mm2 := 363168.1; (* Calculated tie-bar column area [mm2] *)")
    lines.append("    r_TieBar_YoungsModulus_MPa := 210000.0;(* Structural steel elastic modulus [MPa] *)")
    lines.append("    r_TieBar_ThermalExpansionCoeff := 0.000012; (* Thermal linear expansion [1/K] *)")
    lines.append("    r_TieBar_ReferenceTemp_degC := 25.0;   (* Ambient strain zero calibration temperature [deg C] *)")
    lines.append("    r_TieBar_NominalLength_mm := 12500.0;  (* Column effective tensile length [mm] *)")
    lines.append("")

    # Matrix A coefficients (8x8)
    lines.append("    (* Discrete State Transition Matrix A (8x8) — Sampling Period Ts = 0.001 s *)")
    a_vals = [
        [0.9850, -0.1250, 0.0000, -0.0450, 0.0000, 0.0000, 0.0350, 0.0020],
        [0.0840,  0.9420, 0.0000, -0.0620, 0.0000, 0.0000, 0.0480, -0.0150],
        [0.0000,  0.0010, 1.0000,  0.0000, 0.0000, 0.0000, 0.0000,  0.0000],
        [0.0120,  0.0850, 0.0000,  0.9650, 0.0000, 0.0000, 0.0000,  0.0450],
        [0.0050,  0.0000, 0.0000,  0.0350, 0.9920, 0.0000, 0.0000,  0.0000],
        [0.0000,  0.0000, 0.0000,  0.0000, 0.0000, 0.9780, 0.0000,  0.0000],
        [-0.0180, -0.0420, 0.0000, 0.0000, 0.0000, 0.0000, 0.9890, 0.0000],
        [0.0240,  0.1150, 0.0000, -0.0550, 0.0000, 0.0000, 0.0000,  0.9250]
    ]
    for i in range(8):
        for j in range(8):
            lines.append(f"    r_MatrixA_{i+1}_{j+1} := {a_vals[i][j]:.6f};")
    lines.append("")

    # Matrix B coefficients (8x6)
    lines.append("    (* Discrete Input Coupling Matrix B (8x6) *)")
    b_vals = [
        [0.1450, 0.0850, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0920, 0.0350, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0001, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0150, 0.1250, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0780, 0.0000, 0.0000],
        [0.0000, 0.0000, -0.1650, 0.0000, 0.0000, -0.0820],
        [-0.0850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0650, 0.0450, 0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for i in range(8):
        for j in range(6):
            lines.append(f"    r_MatrixB_{i+1}_{j+1} := {b_vals[i][j]:.6f};")
    lines.append("")

    # Matrix C coefficients (6x8)
    lines.append("    (* Discrete Output Observation Matrix C (6x8) *)")
    c_vals = [
        [1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000]
    ]
    for i in range(6):
        for j in range(8):
            lines.append(f"    r_MatrixC_{i+1}_{j+1} := {c_vals[i][j]:.6f};")
    lines.append("")

    # Matrix D coefficients (6x6)
    lines.append("    (* Discrete Feedthrough Matrix D (6x6) *)")
    for i in range(6):
        for j in range(6):
            lines.append(f"    r_MatrixD_{i+1}_{j+1} := 0.000000;")
    lines.append("")

    # Observer Gain Matrix L (8x6)
    lines.append("    (* Luenberger / Kalman Filter Observer Gain Matrix L (8x6) *)")
    l_vals = [
        [0.2850, 0.0120, 0.0000, 0.0000, 0.0000, 0.0250],
        [0.0150, 0.3150, 0.0020, 0.0000, 0.0000, 0.0180],
        [0.0000, 0.0050, 0.3800, 0.0000, 0.0000, 0.0000],
        [0.0820, 0.0450, 0.0000, 0.0000, 0.0120, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.2950, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.3450, 0.0000, 0.0000],
        [0.0210, 0.0180, 0.0000, 0.0000, 0.0000, 0.2850],
        [0.0350, 0.0920, 0.0000, 0.0000, 0.0000, 0.0000]
    ]
    for i in range(8):
        for j in range(6):
            lines.append(f"    r_MatrixL_Obs_{i+1}_{j+1} := {l_vals[i][j]:.6f};")
    lines.append("")

    # MPC Quadratic Penalty Weights (Q, R, P)
    lines.append("    (* Receding Horizon MPC Cost Approximation Diagonal Weights *)")
    q_diag = [0.080, 1.250, 0.015, 0.450, 0.010, 0.850, 0.020, 0.150]
    p_diag = [0.150, 2.500, 0.030, 0.900, 0.020, 1.700, 0.040, 0.300]
    r_diag = [0.050, 0.080, 0.040, 0.020, 0.010, 0.060]
    for i in range(8):
        lines.append(f"    r_DiagQ_StateCost_{i+1} := {q_diag[i]:.6f};")
        lines.append(f"    r_DiagP_TerminalCost_{i+1} := {p_diag[i]:.6f};")
    for i in range(6):
        lines.append(f"    r_DiagR_ActuatorCost_{i+1} := {r_diag[i]:.6f};")
    lines.append("")

    # Initial state estimates
    for i in range(8):
        lines.append(f"    r_State_x_est_{i+1} := 0.0;")
        lines.append(f"    r_State_x_pred_{i+1} := 0.0;")
    for i in range(6):
        lines.append(f"    r_Input_u_cmd_{i+1} := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # Map Voted Measurements to Output Measurement Vector
    lines.append("(* ==================== VOTED MEASUREMENT VECTOR FORMULATION ==================== *)")
    lines.append("r_Output_y_meas_1 := r_TMR_HeadPressure_VotedVal;    (* [bar] *)")
    lines.append("r_Output_y_meas_2 := r_Act_PlungerVelocity_mps;       (* [m/s] *)")
    lines.append("r_Output_y_meas_3 := r_TMR_PlungerPos_VotedVal;       (* [mm] *)")
    lines.append("r_Output_y_meas_4 := r_TMR_CavityVac_VotedVal;        (* [mbar] *)")
    lines.append("r_Output_y_meas_5 := r_TMR_ClampTonnage_VotedVal;     (* [kN] *)")
    lines.append("r_Output_y_meas_6 := r_TMR_AccumulatorP_VotedVal;     (* [bar] *)")
    lines.append("")

    # Unrolled State Propagation x_pred = A * x_est + B * u_cmd
    lines.append("(* ==================== UNROLLED STATE PREDICTION (x_pred = A*x_est + B*u) ==================== *)")
    for i in range(1, 9):
        terms_a = " + ".join([f"(r_MatrixA_{i}_{j} * r_State_x_est_{j})" for j in range(1, 9)])
        terms_b = " + ".join([f"(r_MatrixB_{i}_{j} * r_Input_u_cmd_{j})" for j in range(1, 7)])
        lines.append(f"r_State_x_pred_{i} := ({terms_a}) + ({terms_b});")
    lines.append("")

    # Unrolled Output Estimation y_est = C * x_est + D * u_cmd
    lines.append("(* ==================== UNROLLED OUTPUT ESTIMATION (y_est = C*x_est + D*u) ==================== *)")
    for i in range(1, 7):
        terms_c = " + ".join([f"(r_MatrixC_{i}_{j} * r_State_x_est_{j})" for j in range(1, 9)])
        terms_d = " + ".join([f"(r_MatrixD_{i}_{j} * r_Input_u_cmd_{j})" for j in range(1, 7)])
        lines.append(f"r_Output_y_est_{i} := ({terms_c}) + ({terms_d});")
    lines.append("")

    # Innovation Residual Calculation
    lines.append("(* ==================== OBSERVER INNOVATION RESIDUAL (e = y_meas - y_est) ==================== *)")
    for i in range(1, 7):
        lines.append(f"r_Output_Innov_{i} := r_Output_y_meas_{i} - r_Output_y_est_{i};")
    lines.append("")

    # Luenberger Observer Correction x_est = x_pred + L * Innov
    lines.append("(* ==================== OBSERVER STATE CORRECTION (x_est = x_pred + L*Innov) ==================== *)")
    for i in range(1, 9):
        terms_l = " + ".join([f"(r_MatrixL_Obs_{i}_{j} * r_Output_Innov_{j})" for j in range(1, 7)])
        lines.append(f"r_State_x_est_{i} := r_State_x_pred_{i} + ({terms_l});")
    lines.append("")

    # Cyber-Physical P-Q2 Fluid Dynamics Equations
    lines.append("(* ==================== REAL-TIME P-Q2 FLUID DYNAMICS (MOLTEN ALLOY FILL) ==================== *)")
    lines.append("(* Dynamic hydraulic friction loss along injection cylinder and manifold *)")
    lines.append("r_Hyd_FrictionLoss_bar := 4.85 + (0.78 * ABS(r_State_x_est_2)) + (0.038 * r_State_x_est_2 * r_State_x_est_2);")
    lines.append("")
    lines.append("(* Plunger effective metal pressure: P_metal = (P_head*A_head - P_rod*A_rod - Friction) / A_plunger *)")
    lines.append("r_PQ2_MetalPressure_bar := ((r_State_x_est_1 * r_Cyl_HeadArea_m2 * 100.0) - ")
    lines.append("                            (r_TMR_RodPressure_VotedVal * r_Cyl_RodArea_m2 * 100.0) - ")
    lines.append("                            (r_Hyd_FrictionLoss_bar * r_Cyl_HeadArea_m2 * 100.0)) / (r_Plunger_Area_m2 * 100.0);")
    lines.append("IF r_PQ2_MetalPressure_bar < 0.0 THEN")
    lines.append("    r_PQ2_MetalPressure_bar := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Volumetric metal flow rate through shot sleeve: Q = v_plunger * A_plunger [m3/s] *)")
    lines.append("r_PQ2_MetalFlowRate_m3_s := r_State_x_est_2 * r_Plunger_Area_m2;")
    lines.append("IF r_PQ2_MetalFlowRate_m3_s < 0.0 THEN")
    lines.append("    r_PQ2_MetalFlowRate_m3_s := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Molten aluminum velocity through die cavity ingates: v_gate = Q / A_gate [m/s] *)")
    lines.append("IF r_Gate_Area_m2 > 0.0001 THEN")
    lines.append("    r_PQ2_GateVelocity_mps := r_PQ2_MetalFlowRate_m3_s / r_Gate_Area_m2;")
    lines.append("ELSE")
    lines.append("    r_PQ2_GateVelocity_mps := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Machine hydraulic impedance slope Z_mach [bar / (m3/s)^2] *)")
    lines.append("r_PQ2_MachineCharacteristic_Z := (r_TMR_AccumulatorP_VotedVal - 15.0) / (0.020106 * 0.020106 * 144.0);")
    lines.append("(* Die runner and ingate hydraulic resistance slope Z_die [bar / (m3/s)^2] *)")
    lines.append("r_PQ2_DieCharacteristic_Z := (r_Alu_Density_kg_m3 * 0.00001) / (2.0 * 0.42 * 0.42 * r_Gate_Area_m2 * r_Gate_Area_m2);")
    lines.append("(* Operating point intersection fill flow rate and pressure *)")
    lines.append("IF (r_PQ2_MachineCharacteristic_Z + r_PQ2_DieCharacteristic_Z) > 0.001 THEN")
    lines.append("    r_PQ2_OperatingPointFlow_m3_s := SQRT(r_TMR_AccumulatorP_VotedVal / (r_PQ2_MachineCharacteristic_Z + r_PQ2_DieCharacteristic_Z));")
    lines.append("    r_PQ2_OperatingPointPressure_bar := r_PQ2_DieCharacteristic_Z * r_PQ2_OperatingPointFlow_m3_s * r_PQ2_OperatingPointFlow_m3_s;")
    lines.append("ELSE")
    lines.append("    r_PQ2_OperatingPointFlow_m3_s := 0.0;")
    lines.append("    r_PQ2_OperatingPointPressure_bar := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # 4-Corner Tie-Bar Active Strain Gauge Tonnage Equalization
    lines.append("(* ==================== 4-CORNER TIE-BAR THERMO-ELASTIC STRAIN & PLATEN TILT ==================== *)")
    for tb in range(1, 5):
        tb_strain_var = f"r_Strain_TB{tb}_UpperOp_ue" if tb == 1 else (
            f"r_Strain_TB{tb}_UpperNonOp_ue" if tb == 2 else (
                f"r_Strain_TB{tb}_LowerOp_ue" if tb == 3 else f"r_Strain_TB{tb}_LowerNonOp_ue"
            )
        )
        lines.append(f"(* Corner Tie-Bar {tb} Axial Force with Thermal Compensation *)")
        lines.append(f"r_Temp_Diff := r_Temp_TB{tb}_degC - r_TieBar_ReferenceTemp_degC;")
        lines.append(f"r_Temp_Val := {tb_strain_var} - (r_TieBar_ThermalExpansionCoeff * r_Temp_Diff * 1000000.0);")
        lines.append(f"r_TB{tb}_Force_kN := r_TieBar_YoungsModulus_MPa * (r_TieBar_CrossSection_mm2 * 0.001) * (r_Temp_Val * 0.000001);")
        lines.append(f"r_TB{tb}_Force_Filtered_kN := (0.85 * r_TB{tb}_Force_Filtered_kN) + (0.15 * r_TB{tb}_Force_kN);")
        lines.append("")

    lines.append("(* Arithmetic Mean Tensile Force across all 4 Tie-Bars [kN] *)")
    lines.append("r_TB_MeanForce_kN := 0.25 * (r_TB1_Force_Filtered_kN + r_TB2_Force_Filtered_kN + r_TB3_Force_Filtered_kN + r_TB4_Force_Filtered_kN);")
    lines.append("r_Act_TotalTonnage_kN := r_TB1_Force_Filtered_kN + r_TB2_Force_Filtered_kN + r_TB3_Force_Filtered_kN + r_TB4_Force_Filtered_kN;")
    lines.append("")
    lines.append("(* Deviation from Mean per Corner Tie-Bar [kN] *)")
    for tb in range(1, 5):
        lines.append(f"r_TB{tb}_Error_kN := r_TB{tb}_Force_Filtered_kN - r_TB_MeanForce_kN;")
    lines.append("")
    lines.append("(* Platen Angular Tilt Calculations (Pitch & Yaw) [mrad] *)")
    lines.append("IF r_Act_TotalTonnage_kN > 1000.0 THEN")
    lines.append("    r_TB_PlatenTilt_Pitch_mrad := ((r_TB1_Force_Filtered_kN + r_TB2_Force_Filtered_kN) - (r_TB3_Force_Filtered_kN + r_TB4_Force_Filtered_kN)) / (r_Act_TotalTonnage_kN * 0.001);")
    lines.append("    r_TB_PlatenTilt_Yaw_mrad := ((r_TB1_Force_Filtered_kN + r_TB3_Force_Filtered_kN) - (r_TB2_Force_Filtered_kN + r_TB4_Force_Filtered_kN)) / (r_Act_TotalTonnage_kN * 0.001);")
    lines.append("ELSE")
    lines.append("    r_TB_PlatenTilt_Pitch_mrad := 0.0;")
    lines.append("    r_TB_PlatenTilt_Yaw_mrad := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Maximum Corner Force Imbalance [kN] and Imbalance Percentage [%] *)")
    lines.append("r_TB_MaxImbalance_kN := ABS(r_TB1_Error_kN);")
    lines.append("IF ABS(r_TB2_Error_kN) > r_TB_MaxImbalance_kN THEN r_TB_MaxImbalance_kN := ABS(r_TB2_Error_kN); END_IF;")
    lines.append("IF ABS(r_TB3_Error_kN) > r_TB_MaxImbalance_kN THEN r_TB_MaxImbalance_kN := ABS(r_TB3_Error_kN); END_IF;")
    lines.append("IF ABS(r_TB4_Error_kN) > r_TB_MaxImbalance_kN THEN r_TB_MaxImbalance_kN := ABS(r_TB4_Error_kN); END_IF;")
    lines.append("")
    lines.append("IF r_TB_MeanForce_kN > 500.0 THEN")
    lines.append("    r_Act_TieBarImbalance_Pct := (r_TB_MaxImbalance_kN / r_TB_MeanForce_kN) * 100.0;")
    lines.append("ELSE")
    lines.append("    r_Act_TieBarImbalance_Pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Closed-Loop Tie-Bar Hydraulic Nut Rotary Travel Adjustment Command [mm] *)")
    for tb in range(1, 5):
        lines.append(f"r_Cmd_TieBarNut_Adj{tb}_mm := -0.000045 * r_TB{tb}_Error_kN;")
        lines.append(f"IF r_Cmd_TieBarNut_Adj{tb}_mm > 2.5 THEN r_Cmd_TieBarNut_Adj{tb}_mm := 2.5; END_IF;")
        lines.append(f"IF r_Cmd_TieBarNut_Adj{tb}_mm < -2.5 THEN r_Cmd_TieBarNut_Adj{tb}_mm := -2.5; END_IF;")
        lines.append(f"r_Cmd_TieBarTension_bar{tb} := 180.0 + (0.0085 * r_TB{tb}_Error_kN);")
    lines.append("")

    # 32-Zone Die Thermal Observer Equations
    lines.append("(* ==================== 32-ZONE DIE SURFACE THERMAL OBSERVER & SPRAY MODEL ==================== *)")
    for z in range(1, 33):
        lines.append(f"(* Thermal Node {z:02d} Heat Flux Balance *)")
        lines.append(f"IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN")
        lines.append(f"    r_DieTherm_HeatFlux_in_{z:02d} := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);")
        lines.append(f"ELSE")
        lines.append(f"    r_DieTherm_HeatFlux_in_{z:02d} := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"r_DieTherm_CoolFlux_out_{z:02d} := 165.0;")
        lines.append(f"IF i_SubPhase_Casting = 16 THEN")
        lines.append(f"    r_DieTherm_SprayFlux_out_{z:02d} := 310.0;")
        lines.append(f"ELSE")
        lines.append(f"    r_DieTherm_SprayFlux_out_{z:02d} := 0.0;")
        lines.append(f"END_IF;")
        lines.append(f"r_DieTherm_Temp_est_{z:02d} := r_DieTherm_Temp_est_{z:02d} + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_{z:02d} - r_DieTherm_CoolFlux_out_{z:02d} - r_DieTherm_SprayFlux_out_{z:02d}));")
        lines.append(f"(* Fuse with IR pyrometer feedback *)")
        lines.append(f"r_DieTherm_Temp_est_{z:02d} := (0.92 * r_DieTherm_Temp_est_{z:02d}) + (0.08 * r_T_DieZone_{z:02d}_degC);")
        lines.append(f"(* Dynamic tailored spray robot nozzle dwell duration [s] *)")
        lines.append(f"IF r_DieTherm_Temp_est_{z:02d} > 280.0 THEN")
        lines.append(f"    r_DieTherm_SprayDuration_{z:02d}_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_{z:02d} - 280.0));")
        lines.append(f"    IF r_DieTherm_SprayDuration_{z:02d}_s > 8.0 THEN r_DieTherm_SprayDuration_{z:02d}_s := 8.0; END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    r_DieTherm_SprayDuration_{z:02d}_s := 1.2;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase2()
    print(f"Phase 2 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
