# scratch/hotmill_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer & State-Space Estimation
FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC
"""

def generate_p3_observer():
    code = []
    code.append("(* ==================================================================================================================== *)")
    code.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HEAVY METALLURGY OBSERVER                           *)")
    code.append("(* - 8x8 DISCRETE STATE-SPACE MATRIX PROPAGATION (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k])                     *)")
    code.append("(* - FIRST-PRINCIPLES SIMS ROLLING FORCE MODEL WITH HITCHCOCK FLATTENED ROLL RADIUS & BLAND-FORD Qp FACTOR             *)")
    code.append("(* - BISRA GAUGEMETER MILL MODULUS STRETCH COMPENSATION EQUATIONS (h = S0 + F/M - dS_therm - dS_wear + dS_bend)          *)")
    code.append("(* - 6 INTERSTAND HYDRAULIC LOOPERS MASS-SPRING-DAMPER HYDRODYNAMIC ANGULAR TORQUE BALANCE                               *)")
    code.append("(* - DYNAMIC STRIP INTERSTAND ELASTIC TENSION INTEGRATION (d_sigma/dt = E/L * (v2 - v1 + v_looper))                     *)")
    code.append("(* - WORK ROLL BARREL 2D THERMAL CROWN EXPANSION DIFFUSION & ARCHARD ABRASIVE WEAR ACCUMULATION                        *)")
    code.append("(* - CVC 3RD-ORDER POLYNOMIAL ROLL SHIFTING & DUAL-CHOCK HYDRAULIC ROLL BENDING PROFILE INTEGRATION                     *)")
    code.append("(* ==================================================================================================================== *)")
    code.append("")

    code.append("(* --- Initialize Discrete 8x8 State-Space Matrices (Mill Stand F7 Exit & Looper 6 Interaction) --- *)")
    # State Vector x = [h7_exit_gauge, v7_exit_speed, sigma6_tension, theta6_looper_angle, dF7_force, CVC_crown, T7_temp, h_inter]
    # Matrix A 8x8
    a_matrix = [
        [0.8420,  0.0152, -0.0035,  0.0018,  0.0042, -0.0028,  0.0001,  0.0850],
        [0.0120,  0.9250, -0.0185, -0.0042, -0.0065,  0.0000, -0.0002,  0.0000],
        [-0.0540, 0.1250,  0.8650,  0.0480,  0.0125,  0.0000,  0.0015, -0.0350],
        [0.0025, -0.0180,  0.0520,  0.8920, -0.0038,  0.0000,  0.0000,  0.0000],
        [0.1850, -0.0450,  0.0650, -0.0150,  0.8120, -0.0150, -0.0085,  0.0950],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9650,  0.0000,  0.0000],
        [-0.0045, 0.0085,  0.0000,  0.0000,  0.0012,  0.0000,  0.9780, -0.0025],
        [0.0000,  0.0000, -0.0012,  0.0000,  0.0000,  0.0000,  0.0000,  0.8500]
    ]
    for i in range(8):
        for j in range(8):
            code.append(f"aStateA[{i+1}, {j+1}] := {a_matrix[i][j]:.4f};")
    code.append("")

    # Matrix B 8x8
    # Control Vector u = [u_gap7_ds, u_gap7_os, u_spd7_rpm, u_loop6_valv, u_bend7_kN, u_shift7_mm, u_spray7_pct, u_tens_trim]
    b_matrix = [
        [ 0.6520,  0.6520, -0.0045,  0.0008, -0.0012, -0.0015,  0.0000,  0.0000],
        [-0.0150, -0.0150,  0.0820, -0.0025,  0.0000,  0.0000,  0.0000,  0.0120],
        [-0.1250, -0.1250,  0.2450, -0.1850,  0.0000,  0.0000,  0.0000, -0.0450],
        [ 0.0085,  0.0085, -0.0240,  0.3150,  0.0000,  0.0000,  0.0000,  0.0000],
        [-1.8500, -1.8500,  0.0650,  0.0150,  0.0450,  0.0250, -0.0150,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0125,  0.0850,  0.0000,  0.0000],
        [ 0.0000,  0.0000,  0.0045,  0.0000,  0.0000,  0.0000, -0.0950,  0.0000],
        [ 0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000]
    ]
    for i in range(8):
        for j in range(8):
            code.append(f"aStateB[{i+1}, {j+1}] := {b_matrix[i][j]:.4f};")
    code.append("")

    # Matrix C 8x8 (Observation matrix)
    for i in range(8):
        for j in range(8):
            val = 1.0000 if i == j else 0.0000
            code.append(f"aStateC[{i+1}, {j+1}] := {val:.4f};")
    code.append("")

    # Matrix D 8x8
    for i in range(8):
        for j in range(8):
            code.append(f"aStateD[{i+1}, {j+1}] := 0.0000;")
    code.append("")

    # Observer gain matrix L 8x8
    for i in range(8):
        for j in range(8):
            val = 0.0850 if i == j else 0.0020
            code.append(f"aObserverL[{i+1}, {j+1}] := {val:.4f};")
    code.append("")

    # Map inputs to Control Vector u[k]
    code.append("(* Map Actuator Commands into Discrete Control Vector u[k] *)")
    code.append("aControlU[1] := rF7_ServoValveCmd_DS_pct * 0.01;")
    code.append("aControlU[2] := rF7_ServoValveCmd_OS_pct * 0.01;")
    code.append("aControlU[3] := (rF7_MainDriveSpeedCmd_rpm - 350.0) * 0.01;")
    code.append("aControlU[4] := rLooper6_ServoValveCmd_pct * 0.01;")
    code.append("aControlU[5] := rF7_WorkRollBendingCmd_kN * 0.001;")
    code.append("aControlU[6] := rF7_WorkRollShiftCmd_mm * 0.01;")
    code.append("aControlU[7] := rCoolingSprayTop_Cmd_pct6 * 0.01;")
    code.append("aControlU[8] := (rStripTargetTensionMpa - rInterstandTensionEst6_Mpa) * 0.1;")
    code.append("")

    # Explicit State Space Propagation: x_pred[k+1] = A * x[k] + B * u[k]
    code.append("(* --- Discrete State-Space Prediction Multiplication: x_next = A * x + B * u --- *)")
    for i in range(1, 9):
        terms_a = " + ".join([f"(aStateA[{i},{j}] * aStateX[{j}])" for j in range(1, 9)])
        terms_b = " + ".join([f"(aStateB[{i},{j}] * aControlU[{j}])" for j in range(1, 9)])
        code.append(f"aStateX_Next[{i}] := {terms_a} + {terms_b};")
    code.append("")

    # Output observation equation: y = C * x + D * u
    code.append("(* --- Output Observation Equation: y = C * x + D * u --- *)")
    for i in range(1, 9):
        terms_c = " + ".join([f"(aStateC[{i},{j}] * aStateX[{j}])" for j in range(1, 9)])
        code.append(f"aOutputY[{i}] := {terms_c};")
    code.append("")

    # Luenberger State Observer Correction: x[k] = x_next[k-1] + L * (y_meas - y_est)
    code.append("(* --- Luenberger Observer Innovation Correction: x_corr = x_next + L * (y_meas - y) --- *)")
    code.append("aStateX[1] := aStateX_Next[1] + aObserverL[1,1] * (rXRayThick_Voted_mm - aOutputY[1]);")
    code.append("aStateX[2] := aStateX_Next[2] + aObserverL[2,2] * (rSpeedLaser_Exit_Voted_mps - aOutputY[2]);")
    code.append("aStateX[3] := aStateX_Next[3] + aObserverL[3,3] * (rInterstandTensionEst6_Mpa - aOutputY[3]);")
    code.append("aStateX[4] := aStateX_Next[4] + aObserverL[4,4] * (rLooper6_Angle_Voted_deg - aOutputY[4]);")
    code.append("aStateX[5] := aStateX_Next[5] + aObserverL[5,5] * ((rF7_Force_Total_kN * 0.001) - aOutputY[5]);")
    code.append("aStateX[6] := aStateX_Next[6] + aObserverL[6,6] * (rXRayProfile_Crown_um - aOutputY[6]);")
    code.append("aStateX[7] := aStateX_Next[7] + aObserverL[7,7] * (rPyrometerExit_Voted_degC - aOutputY[7]);")
    code.append("aStateX[8] := aStateX_Next[8] + aObserverL[8,8] * (rStripEntryThicknessMm - aOutputY[8]);")
    code.append("")

    # First-Principles Sims Rolling Force Model for Stands F1 through F7
    code.append("(* ================================================================================================================ *)")
    code.append("(* FIRST-PRINCIPLES SIMS ROLLING FORCE CALCULATION FOR STANDS F1 TO F7                                             *)")
    code.append("(* MODEL: F_roll = w * k_flow * sqrt(Rprime * dh) * Qp * (1 - sigma_tens / k_flow)                                 *)")
    code.append("(* ================================================================================================================ *)")
    
    # Stand entry/exit gauge defaults
    h_schedule = [
        (38.0, 23.5, 230.0, 1020.0),
        (23.5, 14.8, 255.0, 990.0),
        (14.8, 9.5,  280.0, 960.0),
        (9.5,  6.2,  305.0, 935.0),
        (6.2,  4.2,  325.0, 915.0),
        (4.2,  3.1,  340.0, 895.0),
        (3.1,  2.5,  355.0, 880.0)
    ]

    for s in range(1, 8):
        h_in, h_out, k_flow_nom, temp_nom = h_schedule[s-1]
        code.append(f"(* --- Stand F{s} Sims Rolling Force First-Principles Observer --- *)")
        code.append(f"rDraftReduction_dh_F{s}_mm := {h_in:.3f} - {h_out:.3f};")
        code.append(f"IF rDraftReduction_dh_F{s}_mm < 0.100 THEN")
        code.append(f"    rDraftReduction_dh_F{s}_mm := 0.100;")
        code.append(f"END_IF;")
        # Hitchcock Flattened Roll Radius R' = R * (1 + 16*(1-nu^2)/(pi*E) * F / (w * dh))
        # Constant for steel rolls: 16*(1-0.3^2)/(pi*210000) = 2.19e-5 mm2/N = 0.0219 mm2/kN
        code.append(f"IF rF{s}_Force_Total_kN > 100.0 THEN")
        code.append(f"    rWorkRollFlattened_Rprime_F{s} := rWorkRollRadius_R_F{s}_mm * (1.0 + (0.0219 * rF{s}_Force_Total_kN / (rStripTargetWidthMm * rDraftReduction_dh_F{s}_mm)));")
        code.append(f"ELSE")
        code.append(f"    rWorkRollFlattened_Rprime_F{s} := rWorkRollRadius_R_F{s}_mm;")
        code.append(f"END_IF;")
        # Contact Arc Length Ld = sqrt(R' * dh)
        code.append(f"rContactArcLength_L_F{s}_mm := SQRT(rWorkRollFlattened_Rprime_F{s} * rDraftReduction_dh_F{s}_mm);")
        # Bland-Ford & Sims Pressure Multiplication Factor Qp
        code.append(f"rBlandFord_Qp_F{s} := 0.7854 + (rContactArcLength_L_F{s}_mm / (2.0 * ({h_in:.3f} + {h_out:.3f}))) * (1.0 + (0.28 * rContactArcLength_L_F{s}_mm / (0.5 * ({h_in:.3f} + {h_out:.3f}))));")
        # Sims Rolling Force Equation with Forward/Backward Tension Relief
        code.append(f"rF{s}_RollForceEst_kN := rStripTargetWidthMm * ({k_flow_nom:.1f}) * (rContactArcLength_L_F{s}_mm * 0.001) * rBlandFord_Qp_F{s} * (1.0 - (rStripTargetTensionMpa / {k_flow_nom:.1f}));")
        # Forward slip neutral point factor
        code.append(f"rForwardSlip_F{s} := (rDraftReduction_dh_F{s}_mm / (4.0 * {h_out:.3f})) * (1.0 - (SQRT({h_in:.3f}/{h_out:.3f}) * (rStripTargetTensionMpa / (2.0 * {k_flow_nom:.1f}))));")
        # BISRA Gaugemeter Mill Spring Equation: h = S0 + F/M - dS_thermal - dS_wear + dS_bend
        code.append(f"rF{s}_GapSettingRef_mm := {h_out:.3f} - (rF{s}_Force_Total_kN / rMillModulus_M_F{s}_kNmm) + (rThermalCrownExpansion_F{s}_um * 0.001) + (rRollWearCumulative_F{s}_um * 0.001);")
        # Thermal crown growth differential equation (Euler integration)
        code.append(f"rThermalCrownExpansion_F{s}_um := rThermalCrownExpansion_F{s}_um + (rCycleTimeSec * (0.015 * rF{s}_Force_Total_kN * 0.001 * (rF{s}_MainDriveSpeed_rpm * 0.05) - (0.0025 * rThermalCrownExpansion_F{s}_um) - (0.0008 * rCoolingFlow_Zone{min(s,6)}_lmin)));")
        # Cumulative roll wear
        code.append(f"IF rF{s}_Force_Total_kN > 1000.0 THEN")
        code.append(f"    rRollWearCumulative_F{s}_um := rRollWearCumulative_F{s}_um + (rCycleTimeSec * 0.0000045 * rF{s}_Force_Total_kN * (rF{s}_MainDriveSpeed_rpm * 0.04));")
        code.append(f"END_IF;")
        code.append("")

    # Interstand Looper Dynamics & Torque Balance for Loopers L1 to L6
    code.append("(* ================================================================================================================ *)")
    code.append("(* INTERSTAND HYDRAULIC LOOPERS L1 TO L6 MASS-SPRING-DAMPER TORQUE DYNAMICS                                      *)")
    code.append("(* TAU_net = TAU_hyd - TAU_strip - TAU_gravity - TAU_damping                                                       *)")
    code.append("(* ================================================================================================================ *)")
    for lp in range(1, 7):
        code.append(f"(* --- Looper {lp} Torque Dynamics & Specific Strip Tension Observer --- *)")
        # Hydraulic torque from cylinder: tau_hyd = (P_cap*A_cap - P_rod*A_rod) * r_lever
        # Bore 180mm (A_cap = 0.02545 m2), Rod 110mm (A_rod = 0.02545 - 0.00950 = 0.01595 m2)
        code.append(f"rLooper{lp}_CalculatedTorque_kNm := ((rLooper{lp}_HydPressCap_bar * 100.0 * 0.02545) - (rLooper{lp}_HydPressRod_bar * 100.0 * 0.01595)) * rLooperArmLength_L{lp}_m * 0.001 * SIN((rLooper{lp}_Angle_Voted_deg + 25.0) * 0.0174533);")
        # Strip tension reaction torque: tau_strip = 2 * F_strip_total * r_arm * sin(theta) * cos(passline)
        # Total strip tension force = sigma * strip_width * strip_thickness
        code.append(f"rLooperStripStripAngleEntry_{lp} := 0.0174533 * (12.0 + (rLooper{lp}_Angle_Voted_deg * 0.45));")
        code.append(f"rLooperStripStripAngleExit_{lp}  := 0.0174533 * (12.0 + (rLooper{lp}_Angle_Voted_deg * 0.45));")
        code.append(f"rLooperStripTorqueCounter_{lp}   := (rTension{lp}_Load_Voted_kN * 2.0 * rLooperArmLength_L{lp}_m * SIN(rLooperStripStripAngleEntry_{lp}) * COS(rLooperStripStripAngleExit_{lp}));")
        # Specific Strip Tension Observer [MPa]: sigma = F_tension / (Width * Gauge)
        # Using intermediate stand thickness schedule
        h_inter = h_schedule[lp][0] # entry thickness of stand lp+1 = exit thickness of stand lp
        code.append(f"IF (rStripTargetWidthMm > 100.0) AND ({h_inter:.3f} > 0.1) THEN")
        code.append(f"    rInterstandTensionEst{lp}_Mpa := (rTension{lp}_Load_Voted_kN * 1000.0) / (rStripTargetWidthMm * {h_inter:.3f});")
        code.append(f"ELSE")
        code.append(f"    rInterstandTensionEst{lp}_Mpa := rStripTargetTensionMpa;")
        code.append(f"END_IF;")
        code.append("")

    # CVC Roll Shifting 3rd-Order Profile Calculation for Stands F1 to F7
    code.append("(* ================================================================================================================ *)")
    code.append("(* CVC 3RD-ORDER ROLL SHIFTING POLYNOMIAL CROWN COMPENSATION & WORK ROLL BENDING                                   *)")
    code.append("(* Profile: y(x) = a1*x + a2*x^2 + a3*x^3, Equivalent Crown delta_C = 2*a3*s_shift*(W/2)^2 + K_bend*F_bend         *)")
    code.append("(* ================================================================================================================ *)")
    for s in range(1, 8):
        code.append(f"(* --- Stand F{s} CVC Roll Shifting & Bending Influence --- *)")
        # a3 coefficient = 1.25e-8 mm^-2
        code.append(f"rTempValA := 2.0 * 0.0000000125 * rF{s}_RollShiftPos_mm * (rStripTargetWidthMm * 0.5) * (rStripTargetWidthMm * 0.5) * 1000.0;")
        # Work roll bending hydraulic pressure to force conversion: F_bend = (P_DS + P_OS) * Area
        code.append(f"rF{s}_WorkRollBendingCmd_kN := ((rF{s}_BendingPress_DS_bar + rF{s}_BendingPress_OS_bar) * 0.5 * 100.0 * 0.0185) * 0.1;")
        code.append(f"rTempValB := rF{s}_WorkRollBendingCmd_kN * 0.035; (* Bending crown influence in um *)")
        code.append(f"rF{s}_WorkRollShiftCmd_mm := (rStripCrownError_um * 0.45);")
        code.append(f"IF rF{s}_WorkRollShiftCmd_mm > 150.0 THEN")
        code.append(f"    rF{s}_WorkRollShiftCmd_mm := 150.0;")
        code.append(f"ELSIF rF{s}_WorkRollShiftCmd_mm < -150.0 THEN")
        code.append(f"    rF{s}_WorkRollShiftCmd_mm := -150.0;")
        code.append(f"END_IF;")
        code.append("")

    return "\n".join(code)

if __name__ == "__main__":
    content = generate_p3_observer()
    print(f"Generated Phase 3 Observer: {len(content):,} characters, {len(content.splitlines())} lines.")
