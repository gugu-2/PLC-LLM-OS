#!/usr/bin/env python3
"""
gen_phase1_safety_cat4.py
Generates:
- Comprehensive cyber-physical initialization of State-Space matrices A, B, C, D,
  MPC weights Q, R, P, Kalman observer L, Legendre polynomial basis vectors, and BISRA parameters.
- Phase 1: ISO 13849-1 Category 4 PL e Safety Evaluation, Dual-Channel Cross-Monitoring,
  Discrepancy timers, EDM feedback, Fast emergency roll gap opening (<15 ms), and Safe Torque Off.
"""

def generate_phase1_safety() -> str:
    parts = []
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* INITIALIZATION: FIRST-CYCLE CYBER-PHYSICAL MATRICES & COEFFICIENT CALIBRATION                 *)\n")
    parts.append("(* Pre-loads discrete plant dynamics A, B, C, D, MPC weights, and Legendre basis functions        *)\n")
    parts.append("(* ============================================================================================== *)\n")
    parts.append("IF NOT b_SystemInitialized THEN\n")
    parts.append("    (* --- Base Task Cycle Period Default (2.0 ms = 0.002 s) --- *)\n")
    parts.append("    IF i_rCycleTimeDelta_Sec <= 0.0001 OR i_rCycleTimeDelta_Sec > 0.1 THEN\n")
    parts.append("        r_UtilityTempReal1 := 0.002; (* Default 2 ms [s] *)\n")
    parts.append("    ELSE\n")
    parts.append("        r_UtilityTempReal1 := i_rCycleTimeDelta_Sec;\n")
    parts.append("    END_IF;\n\n")

    # Initialize State-Space Matrix A (8x8)
    parts.append("    (* --- Discrete Plant State-Space Matrix A (8x8) --- *)\n")
    parts.append("    (* States: 1:h1_dev [um], 2:h5_dev [um], 3:Ten12_dev [kN], 4:Ten45_dev [kN], *)\n")
    parts.append("    (*         5:Flat2_dev [I-u], 6:Flat4_dev [I-u], 7:Crown5_dev [um], 8:Slip5_dev [%] *)\n")
    a_vals = [
        [0.8850, 0.0000, -0.0125, 0.0000,  0.0000,  0.0000, 0.0000,  0.0000],
        [0.0820, 0.8640,  0.0000, -0.0180,  0.0150,  0.0000, 0.0240, -0.0110],
        [0.2450, 0.0000,  0.9200,  0.0000,  0.0000,  0.0000, 0.0000,  0.0000],
        [0.0000, 0.3100,  0.0000,  0.9150, -0.0220,  0.0000, 0.0000,  0.0350],
        [0.0000, 0.0450,  0.0000, -0.0160,  0.8750,  0.0250, 0.0850,  0.0000],
        [0.0000, 0.0000,  0.0000,  0.0000,  0.0180,  0.8520, 0.0420,  0.0000],
        [0.0000, 0.0000,  0.0000,  0.0000,  0.0000,  0.0000, 0.9920,  0.0000],
        [0.0000, -0.0250, 0.0000,  0.0140,  0.0000,  0.0000, 0.0000,  0.8950]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = a_vals[i-1][j-1]
            parts.append(f"    a_StateMatrix_A[{i}, {j}] := {val:.4f};\n")
    parts.append("\n")

    # Initialize Input Matrix B (8x8)
    parts.append("    (* --- Discrete Input Coupling Matrix B (8x8) --- *)\n")
    parts.append("    (* Inputs: 1:GapTrim1 [um], 2:GapTrim5 [um], 3:SpdTrim1 [rpm], 4:SpdTrim5 [rpm], *)\n")
    parts.append("    (*         5:WRB_Trim [bar], 6:IRS_Trim [mm], 7:Cool_Trim [%], 8:TenBack_Trim [kN] *)\n")
    b_vals = [
        [0.7200, 0.0000, -0.0450,  0.0000,  0.0000,  0.0000,  0.0000, -0.0280],
        [0.0650, 0.6950,  0.0000, -0.0520, -0.0120, -0.0080, -0.0040,  0.0000],
        [-0.4100, 0.0000, 0.3850,  0.0000,  0.0000,  0.0000,  0.0000,  0.1500],
        [0.0000, -0.4850, 0.0000,  0.4120,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000, -0.0250, 0.0000,  0.0000, -0.1420, -0.0350, -0.0280,  0.0000],
        [0.0000,  0.0000, 0.0000,  0.0000, -0.0220, -0.1650, -0.0180,  0.0000],
        [0.0000,  0.0000, 0.0000,  0.0000,  0.0000,  0.0000, -0.0850,  0.0000],
        [0.0000,  0.0350, 0.0000,  0.0280,  0.0000,  0.0000,  0.0000,  0.0000]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = b_vals[i-1][j-1]
            parts.append(f"    b_InputMatrix_B[{i}, {j}] := {val:.4f};\n")
    parts.append("\n")

    # Initialize Output Matrix C (8x8) - Identity with small cross-coupling
    parts.append("    (* --- Discrete Output Measurement Matrix C (8x8) --- *)\n")
    for i in range(1, 9):
        for j in range(1, 9):
            val = 1.0 if i == j else 0.0
            parts.append(f"    c_OutputMatrix_C[{i}, {j}] := {val:.4f};\n")
    parts.append("\n")

    # Initialize Feedthrough Matrix D (8x8) - All zeroes
    parts.append("    (* --- Direct Feedthrough Matrix D (8x8) --- *)\n")
    for i in range(1, 9):
        for j in range(1, 9):
            parts.append(f"    d_FeedthroughMatrix_D[{i}, {j}] := 0.0000;\n")
    parts.append("\n")

    # Initialize Kalman Observer Gain Matrix L (8x8)
    parts.append("    (* --- Discrete Steady-State Kalman Observer Gain L (8x8) --- *)\n")
    l_diag = [0.2500, 0.2800, 0.2200, 0.2400, 0.1800, 0.1600, 0.0950, 0.1500]
    for i in range(1, 9):
        for j in range(1, 9):
            val = l_diag[i-1] if i == j else 0.0050 if abs(i - j) == 1 else 0.0000
            parts.append(f"    r_KalmanObserverGain_L[{i}, {j}] := {val:.4f};\n")
    parts.append("\n")

    # Initialize MPC Weights Q, R, P
    parts.append("    (* --- MPC Stage Weights Q, R and Terminal Weight P --- *)\n")
    q_weights = [15.0, 25.0, 5.0, 8.0, 12.0, 10.0, 2.0, 4.0]
    r_weights = [0.8, 1.2, 0.4, 0.6, 0.5, 0.7, 0.3, 0.5]
    p_weights = [45.0, 75.0, 15.0, 24.0, 36.0, 30.0, 6.0, 12.0]
    for i in range(1, 9):
        parts.append(f"    q_StatePenaltyDiagonal_Q[{i}] := {q_weights[i-1]:.2f};\n")
        parts.append(f"    r_ControlPenaltyDiagonal_R[{i}] := {r_weights[i-1]:.2f};\n")
        parts.append(f"    p_TerminalCostDiagonal_P[{i}] := {p_weights[i-1]:.2f};\n")
    parts.append("\n")

    # Actuator hard limits and slew rate limits
    parts.append("    (* --- Actuator Saturation Bounds & Slew Limits --- *)\n")
    u_min_vals = [-150.0, -120.0, -80.0, -100.0, -40.0, -80.0, -50.0, -60.0]
    u_max_vals = [ 150.0,  120.0,  80.0,  100.0,  40.0,  80.0,  50.0,  60.0]
    slew_limits = [ 35.0,   30.0,  20.0,   25.0,  15.0,  10.0,  10.0,  15.0]
    for i in range(1, 9):
        parts.append(f"    r_ActuatorLowerSaturation_UMin[{i}] := {u_min_vals[i-1]:.2f};\n")
        parts.append(f"    r_ActuatorUpperSaturation_UMax[{i}] := {u_max_vals[i-1]:.2f};\n")
        parts.append(f"    r_ActuatorSlewRateLimit_DeltaUMax[{i}] := {slew_limits[i-1]:.2f};\n")
    parts.append("    r_PGD_GradientStepSize_Alpha := 0.035;\n")
    parts.append("    di_PGD_MaxIterations := 12;\n")
    parts.append("\n")

    # Initialize TMR Triad Parameters
    parts.append("    (* --- 2oo3 TMR Discrepancy Limits & Dwell Trip Thresholds --- *)\n")
    parts.append("    r_TMR_Triad1_DiscrepancyLimits := 12.0; (* Thickness tolerance 12.0 [um] *)\n")
    parts.append("    r_TMR_Triad2_DiscrepancyLimits := 250.0; (* Stand 1 roll force tolerance 250.0 [kN] *)\n")
    parts.append("    r_TMR_Triad3_DiscrepancyLimits := 15.0;  (* Stand 4-5 strip tension tolerance 15.0 [kN] *)\n")
    parts.append("    r_TMR_Triad4_DiscrepancyLimits := 8.5;   (* HAGC hydraulic pressure tolerance 8.5 [bar] *)\n")
    parts.append("    r_TMR_DiscrepancyTripTimeLimit := 0.050; (* 50 ms dwell before channel isolation trip [s] *)\n")
    parts.append("\n")

    # Initialize BISRA Mill Spring Parameters for Stands 1..5
    parts.append("    (* --- BISRA Mill Spring Housing Stiffness & Zeroing Constants --- *)\n")
    m_stiff = [5200.0, 5350.0, 5450.0, 5600.0, 5800.0] # [kN/mm]
    f_zero = [3200.0, 3100.0, 3050.0, 2900.0, 2750.0]  # [kN]
    s_zero = [1850.0, 1620.0, 1410.0, 1180.0,  850.0]  # [um]
    k1_oil = [0.035, 0.032, 0.030, 0.028, 0.025]        # [um/(m/min)]
    k2_oil = [0.000012, 0.000011, 0.000010, 0.000009, 0.000008]
    wear_f = [0.0042, 0.0038, 0.0035, 0.0031, 0.0028]  # [um/ton]
    for s in range(1, 6):
        parts.append(f"    r_MillStiffnessModulus_M[{s}] := {m_stiff[s-1]:.1f}; (* Stand {s} stiffness [kN/mm] *)\n")
        parts.append(f"    r_RollForceZeroReference_F0[{s}] := {f_zero[s-1]:.1f}; (* Stand {s} F0 [kN] *)\n")
        parts.append(f"    r_GapPositionZeroReference_S0[{s}] := {s_zero[s-1]:.1f}; (* Stand {s} S0 [um] *)\n")
        parts.append(f"    r_OilFilmCoeff_K1[{s}] := {k1_oil[s-1]:.4f};\n")
        parts.append(f"    r_OilFilmCoeff_K2[{s}] := {k2_oil[s-1]:.8f};\n")
        parts.append(f"    r_RollWearRateFactor[{s}] := {wear_f[s-1]:.5f};\n")
        parts.append(f"    r_EccentricityHarmonicNotchFreq[{s}] := 4.85; (* Backup roll rotational fundamental [Hz] *)\n")
    parts.append("\n")

    # Initialize 32-Zone Normalized Lateral Coordinates & Legendre Polynomial Basis Vectors
    parts.append("    (* --- 32-Zone Lateral Coordinates & Orthogonal Legendre Polynomial Basis Vectors --- *)\n")
    parts.append("    (* y in [-1.0(DS) .. +1.0(OS)], P1(y) = y, P2(y) = 3*y^2 - 1, P4(y) = 35*y^4 - 30*y^2 + 3 *)\n")
    for z in range(1, 33):
        # normalized coordinate from -1.0 to +1.0
        y = -1.0 + (2.0 * (z - 1) / 31.0)
        p1 = y
        p2 = 3.0 * (y ** 2) - 1.0
        p4 = 35.0 * (y ** 4) - 30.0 * (y ** 2) + 3.0
        parts.append(f"    r_ZoneCoordinate_Y[{z}] := {y:.5f};\n")
        parts.append(f"    r_LegendreBasis_P1_Tilt[{z}] := {p1:.5f};\n")
        parts.append(f"    r_LegendreBasis_P2_Parabolic[{z}] := {p2:.5f};\n")
        parts.append(f"    r_LegendreBasis_P4_Quartic[{z}] := {p4:.5f};\n")
        parts.append(f"    r_CoolingZoneDutyCycle_PWM[{z}] := 25.0; (* Default baseline cooling spray duty 25% [%] *)\n")
    parts.append("\n")

    # Flatness sensitivities and cooling parameters
    parts.append("    r_Sensitivity_WRB_to_Lambda2 := 0.285;  (* [bar/I-unit] *)\n")
    parts.append("    r_Sensitivity_IRB_to_Lambda2 := 0.195;  (* [bar/I-unit] *)\n")
    parts.append("    r_Sensitivity_IRS_to_Lambda4 := 0.420;  (* [mm/I-unit] *)\n")
    parts.append("    r_Sensitivity_Tilt_to_Lambda1 := 0.650; (* [um/I-unit] *)\n")
    parts.append("    r_CoolingPWM_BasePeriod := 2.5;         (* 2.5 s base PWM period for spray solenoids [s] *)\n")
    parts.append("\n")

    # Initialize 2D Roll Thermal Crown Parameters
    parts.append("    (* --- 2D Work Roll Thermal Diffusion Model Parameters --- *)\n")
    parts.append("    r_RollThermalConductivity_K := 38.5;     (* High-Cr forged roll steel [W/(m*K)] *)\n")
    parts.append("    r_RollSpecificHeat_Cp := 480.0;          (* [J/(kg*K)] *)\n")
    parts.append("    r_RollDensity_Rho := 7850.0;             (* [kg/m3] *)\n")
    parts.append("    r_RollThermalDiffusivity_Alpha := 38.5 / (7850.0 * 480.0); (* ~1.02e-5 [m2/s] *)\n")
    parts.append("    r_RollThermalExpansionCoeff := 0.0000122; (* 12.2 um/(m*K) [1/K] *)\n")
    parts.append("    r_WorkRollDiameter_Nominal := 425.0;     (* Nominal diameter 425 mm [mm] *)\n")
    parts.append("    r_WorkRollBarrelLength := 1950.0;        (* Barrel length 1950 mm [mm] *)\n")
    for ax in range(1, 9):
        for rad in range(1, 5):
            parts.append(f"    r_RollThermalNodes_T[{ax}, {rad}] := 45.0; (* Pre-heated baseline 45 deg C [deg C] *)\n")
            parts.append(f"    r_RollThermalNodes_T_Prev[{ax}, {rad}] := 45.0;\n")
    parts.append("\n")

    # Initialize Tension Controller Gains & Decoupling Ratios
    parts.append("    (* --- Inter-Stand Tension PI Gains & Decoupling Ratios --- *)\n")
    parts.append("    r_TensionGain_Kp := 0.045;               (* Proportional gain [rpm/kN] *)\n")
    parts.append("    r_TensionGain_Ti := 0.250;               (* Reset integral time [s] *)\n")
    parts.append("    r_TensionDecouplingRatio_S1 := 0.88;     (* Stand 1 speed decoupling feedforward gain [-] *)\n")
    parts.append("    r_TensionDecouplingRatio_S2 := 0.92;     (* Stand 2 speed decoupling feedforward gain [-] *)\n")
    parts.append("    r_TensionDecouplingRatio_S3 := 0.95;     (* Stand 3 speed decoupling feedforward gain [-] *)\n")
    parts.append("    r_TensionDecouplingRatio_S4 := 0.98;     (* Stand 4 speed decoupling feedforward gain [-] *)\n")
    parts.append("\n")

    # Initialize PackML Parameters
    parts.append("    (* --- PackML Machine Dimensions & Defaults --- *)\n")
    parts.append("    di_PackML_CurrentState := 2;             (* Initial state = STOPPED (2) [-] *)\n")
    parts.append("    di_PackML_PreviousState := 2;\n")
    parts.append("    r_PackML_StateDwellTimer := 0.0;\n")
    parts.append("    di_PackML_InternalSubstep := 0;\n")
    parts.append("    r_MillTotalLength_EntryToExit := 68.5;   (* Total strip line pass line distance 68.5 m [m] *)\n")
    parts.append("    r_WeldSeamSlowdownSpeed := 120.0;        (* Crawling speed for weld seam passage 120 m/min [m/min] *)\n")
    parts.append("\n")

    # Initialize ISA-18.2 Process Alarm Trip Points (16 Channels)
    parts.append("    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands, & Debounce Durations --- *)\n")
    hh_pts = [ 25.0,  18.0, 22000.0, 19500.0, 240.0, 220.0, 200.0, 180.0, 28.0, 22.0, 315.0, 14.0, 140.0, 85.0, 125.0, 125.0]
    h_pts  = [ 15.0,  10.0, 20000.0, 17500.0, 210.0, 190.0, 175.0, 155.0, 18.0, 14.0, 290.0, 12.0, 115.0, 72.0, 105.0, 105.0]
    l_pts  = [-15.0, -10.0,  6000.0,  5500.0,  85.0,  75.0,  65.0,  55.0, -1.0, -1.0, 180.0,  6.0,  30.0, 25.0,  15.0,  15.0]
    ll_pts = [-25.0, -18.0,  4000.0,  3800.0,  50.0,  45.0,  35.0,  30.0, -2.0, -2.0, 150.0,  4.0,  15.0, 15.0,   5.0,   5.0]
    db_pts = [  2.0,   1.5,   200.0,   180.0,   5.0,   4.5,   4.0,   3.5,  1.5,  1.2,   5.0,  0.5,   3.0,  2.0,   2.5,   2.5]
    for ch in range(1, 17):
        parts.append(f"    r_Alarm_TripPoint_HH[{ch}] := {hh_pts[ch-1]:.1f};\n")
        parts.append(f"    r_Alarm_TripPoint_H[{ch}] := {h_pts[ch-1]:.1f};\n")
        parts.append(f"    r_Alarm_TripPoint_L[{ch}] := {l_pts[ch-1]:.1f};\n")
        parts.append(f"    r_Alarm_TripPoint_LL[{ch}] := {ll_pts[ch-1]:.1f};\n")
        parts.append(f"    r_Alarm_DeadbandHysteresis[{ch}] := {db_pts[ch-1]:.1f};\n")
        parts.append(f"    r_Alarm_DebounceTimeOn[{ch}] := 0.050; (* 50 ms debounce delay [s] *)\n")
        parts.append(f"    b_Alarm_Suppressed[{ch}] := FALSE;\n")
    parts.append("\n")

    # Initialize Safety Parameters
    parts.append("    (* --- ISO 13849-1 Cat 4 Safety Cross-Monitoring Limits --- *)\n")
    parts.append("    r_SafetyMaxDiscrepancyLimit := 0.080;   (* Maximum allowed dual-channel discrepancy 80 ms [s] *)\n")
    parts.append("    b_SafetyEStopLatched := FALSE;\n")
    parts.append("    b_SafetyLightCurtainTripLatched := FALSE;\n")
    parts.append("    b_SafetyInterlockFaultLatched := FALSE;\n")
    parts.append("    b_FastAbortTrigger := FALSE;\n")
    parts.append("    r_FastDumpHoldoffTimer := 0.0;\n")
    parts.append("\n")

    # Initialize SPC Baseline
    parts.append("    (* --- Rolling 50-Coil SPC Buffer Baseline --- *)\n")
    parts.append("    di_SPC_CoilBufferHeadPointer := 1;\n")
    parts.append("    di_SPC_CoilsSampledCount := 0;\n")
    parts.append("    b_SPC_BufferFull := FALSE;\n")
    parts.append("    r_SPC_UpperSpecLimit_USL := 1010.0;     (* Nominal 1000 um +/- 10 um [um] *)\n")
    parts.append("    r_SPC_LowerSpecLimit_LSL := 990.0;\n")
    parts.append("    r_SPC_TargetNominal := 1000.0;\n")
    for cb in range(1, 51):
        parts.append(f"    r_SPC_CoilThicknessBuffer[{cb}] := 1000.0; (* Seed buffer with nominal 1000 um [um] *)\n")
    parts.append("    r_SPC_SumMean := 50000.0;\n")
    parts.append("    r_SPC_SumMeanSquares := 50000000.0;\n")
    parts.append("    r_SPC_CalculatedMean := 1000.0;\n")
    parts.append("    r_SPC_CalculatedStdDev := 1.25;\n")
    parts.append("    r_SPC_Capability_Cp := 2.67;\n")
    parts.append("    r_SPC_Capability_Cpk := 2.67;\n")
    parts.append("\n")

    # Slew rate clamping variables
    parts.append("    r_MaxGapSlewRate_um_per_s := 1200.0;    (* 1200 um/s maximum hydraulic servo velocity [um/s] *)\n")
    parts.append("    r_MaxSpeedSlewRate_rpm_per_s := 45.0;   (* 45 rpm/s main drive speed ramp limit [rpm/s] *)\n")
    parts.append("    r_MaxBendingSlewRate_bar_per_s := 150.0; (* 150 bar/s roll bending rate [bar/s] *)\n")
    parts.append("    r_MaxShiftingSlewRate_mm_per_s := 25.0; (* 25 mm/s intermediate roll shift rate [mm/s] *)\n")
    parts.append("    b_SystemInitialized := TRUE;            (* Latch initialization complete [BOOL] *)\n")
    parts.append("END_IF;\n\n")

    # PHASE 1: ISO 13849-1 Category 4 PL e Dual-Channel Safety Logic
    parts.append("(* ============================================================================================== *)\n")
    parts.append("(* PHASE 1: ISO 13849-1 CATEGORY 4 PL e SAFETY DUAL-CHANNEL EVALUATION & FAST ABORT INTERLOCK     *)\n")
    parts.append("(* Cross-channel discrepancy detection (<80 ms), EDM feedback validation, and fast hydraulic     *)\n")
    parts.append("(* emergency roll gap opening (<15 ms) for cobble / strip rupture mitigation.                     *)\n")
    parts.append("(* ============================================================================================== *)\n")

    # 1.1 Operator Emergency Stop Dual-Channel Evaluation
    parts.append("(* --- 1.1 Operator Emergency Stop Dual-Channel Cross-Monitoring --- *)\n")
    parts.append("IF (i_bMillEmergencyStopOperator XOR i_bMillEmergencyStopOperator_Ch2) THEN\n")
    parts.append("    r_SafetyDiscrepancyTimer_EStop := r_SafetyDiscrepancyTimer_EStop + i_rCycleTimeDelta_Sec;\n")
    parts.append("    IF r_SafetyDiscrepancyTimer_EStop >= r_SafetyMaxDiscrepancyLimit THEN\n")
    parts.append("        b_SafetyInterlockFaultLatched := TRUE;\n")
    parts.append("        b_FastAbortTrigger := TRUE;\n")
    parts.append("    END_IF;\n")
    parts.append("ELSE\n")
    parts.append("    r_SafetyDiscrepancyTimer_EStop := 0.0;\n")
    parts.append("END_IF;\n\n")

    parts.append("IF (NOT i_bMillEmergencyStopOperator) OR (NOT i_bMillEmergencyStopOperator_Ch2) THEN\n")
    parts.append("    b_SafetyEStopLatched := TRUE;\n")
    parts.append("    b_FastAbortTrigger := TRUE;\n")
    parts.append("END_IF;\n\n")

    # 1.2 Entry Perimeter Optical Light Curtain Dual-Channel Evaluation
    parts.append("(* --- 1.2 Entry Perimeter Optical Light Curtain Dual-Channel Cross-Monitoring --- *)\n")
    parts.append("IF (i_bSafetyLightCurtainEntry_Ch1 XOR i_bSafetyLightCurtainEntry_Ch2) THEN\n")
    parts.append("    r_SafetyDiscrepancyTimer_LightCurtainEntry := r_SafetyDiscrepancyTimer_LightCurtainEntry + i_rCycleTimeDelta_Sec;\n")
    parts.append("    IF r_SafetyDiscrepancyTimer_LightCurtainEntry >= r_SafetyMaxDiscrepancyLimit THEN\n")
    parts.append("        b_SafetyInterlockFaultLatched := TRUE;\n")
    parts.append("        b_FastAbortTrigger := TRUE;\n")
    parts.append("    END_IF;\n")
    parts.append("ELSE\n")
    parts.append("    r_SafetyDiscrepancyTimer_LightCurtainEntry := 0.0;\n")
    parts.append("END_IF;\n\n")

    parts.append("IF (NOT i_bSafetyLightCurtainEntry_Ch1) OR (NOT i_bSafetyLightCurtainEntry_Ch2) THEN\n")
    parts.append("    b_SafetyLightCurtainTripLatched := TRUE;\n")
    parts.append("    b_FastAbortTrigger := TRUE;\n")
    parts.append("END_IF;\n\n")

    # 1.3 Exit Perimeter Optical Light Curtain Dual-Channel Evaluation
    parts.append("(* --- 1.3 Exit Perimeter Optical Light Curtain Dual-Channel Cross-Monitoring --- *)\n")
    parts.append("IF (i_bSafetyLightCurtainExit_Ch1 XOR i_bSafetyLightCurtainExit_Ch2) THEN\n")
    parts.append("    r_SafetyDiscrepancyTimer_LightCurtainExit := r_SafetyDiscrepancyTimer_LightCurtainExit + i_rCycleTimeDelta_Sec;\n")
    parts.append("    IF r_SafetyDiscrepancyTimer_LightCurtainExit >= r_SafetyMaxDiscrepancyLimit THEN\n")
    parts.append("        b_SafetyInterlockFaultLatched := TRUE;\n")
    parts.append("        b_FastAbortTrigger := TRUE;\n")
    parts.append("    END_IF;\n")
    parts.append("ELSE\n")
    parts.append("    r_SafetyDiscrepancyTimer_LightCurtainExit := 0.0;\n")
    parts.append("END_IF;\n\n")

    parts.append("IF (NOT i_bSafetyLightCurtainExit_Ch1) OR (NOT i_bSafetyLightCurtainExit_Ch2) THEN\n")
    parts.append("    b_SafetyLightCurtainTripLatched := TRUE;\n")
    parts.append("    b_FastAbortTrigger := TRUE;\n")
    parts.append("END_IF;\n\n")

    # 1.4 Roll Change Carriage Home Position Lock Evaluation
    parts.append("(* --- 1.4 Roll Change Carriage Mechanical Home Lock Dual-Channel Cross-Monitoring --- *)\n")
    parts.append("IF (i_bRollChangeCarriageInSafePos_Ch1 XOR i_bRollChangeCarriageInSafePos_Ch2) THEN\n")
    parts.append("    r_SafetyDiscrepancyTimer_RollCar := r_SafetyDiscrepancyTimer_RollCar + i_rCycleTimeDelta_Sec;\n")
    parts.append("    IF r_SafetyDiscrepancyTimer_RollCar >= r_SafetyMaxDiscrepancyLimit THEN\n")
    parts.append("        b_SafetyInterlockFaultLatched := TRUE;\n")
    parts.append("        b_FastAbortTrigger := TRUE;\n")
    parts.append("    END_IF;\n")
    parts.append("ELSE\n")
    parts.append("    r_SafetyDiscrepancyTimer_RollCar := 0.0;\n")
    parts.append("END_IF;\n\n")

    # 1.5 Fast Dump Valve External Device Monitoring (EDM) Cross-Check
    parts.append("(* --- 1.5 Fast Dump Valve External Device Monitoring (EDM) Closed-Loop Check --- *)\n")
    parts.append("IF (i_bFastDumpValveEDM_Feedback_Ch1 XOR i_bFastDumpValveEDM_Feedback_Ch2) THEN\n")
    parts.append("    r_SafetyDiscrepancyTimer_DumpEDM := r_SafetyDiscrepancyTimer_DumpEDM + i_rCycleTimeDelta_Sec;\n")
    parts.append("    IF r_SafetyDiscrepancyTimer_DumpEDM >= r_SafetyMaxDiscrepancyLimit THEN\n")
    parts.append("        b_SafetyInterlockFaultLatched := TRUE;\n")
    parts.append("    END_IF;\n")
    parts.append("ELSE\n")
    parts.append("    r_SafetyDiscrepancyTimer_DumpEDM := 0.0;\n")
    parts.append("END_IF;\n\n")

    # 1.6 Instantaneous Strip Break / Cobble Fast Detector
    parts.append("(* --- 1.6 Instantaneous Strip Break / Mill Cobble Trip Evaluation --- *)\n")
    parts.append("IF i_bStripBreakFastDetectorTripped THEN\n")
    parts.append("    b_FastAbortTrigger := TRUE;\n")
    parts.append("END_IF;\n\n")

    # 1.7 Hydraulic Power Supply Permissive
    parts.append("(* --- 1.7 Hydraulic Pump Auxiliary Permissive Check --- *)\n")
    parts.append("IF NOT i_bHydraulicPumpRunningAuxOK THEN\n")
    parts.append("    b_FastAbortTrigger := TRUE;\n")
    parts.append("END_IF;\n\n")

    # 1.8 Safety Fault Reset Logic
    parts.append("(* --- 1.8 Safety Fault Reset Evaluation --- *)\n")
    parts.append("IF i_bCmdReset THEN\n")
    parts.append("    IF i_bMillEmergencyStopOperator AND i_bMillEmergencyStopOperator_Ch2 AND\n")
    parts.append("       i_bSafetyLightCurtainEntry_Ch1 AND i_bSafetyLightCurtainEntry_Ch2 AND\n")
    parts.append("       i_bSafetyLightCurtainExit_Ch1 AND i_bSafetyLightCurtainExit_Ch2 AND\n")
    parts.append("       i_bRollChangeCarriageInSafePos_Ch1 AND i_bRollChangeCarriageInSafePos_Ch2 AND\n")
    parts.append("       i_bHydraulicPumpRunningAuxOK AND (NOT i_bStripBreakFastDetectorTripped) THEN\n")
    parts.append("        b_SafetyEStopLatched := FALSE;\n")
    parts.append("        b_SafetyLightCurtainTripLatched := FALSE;\n")
    parts.append("        b_SafetyInterlockFaultLatched := FALSE;\n")
    parts.append("        b_FastAbortTrigger := FALSE;\n")
    parts.append("    END_IF;\n")
    parts.append("END_IF;\n\n")

    # 1.9 Safety System Output Signals & STO
    parts.append("(* --- 1.9 Safety System Master Outputs & Safe Torque Off (STO) Activation --- *)\n")
    parts.append("o_bSafetySystemHealthy := (NOT b_SafetyEStopLatched) AND\n")
    parts.append("                          (NOT b_SafetyLightCurtainTripLatched) AND\n")
    parts.append("                          (NOT b_SafetyInterlockFaultLatched) AND\n")
    parts.append("                          (NOT b_FastAbortTrigger);\n\n")

    parts.append("IF b_FastAbortTrigger OR (NOT o_bSafetySystemHealthy) THEN\n")
    parts.append("    o_bFastEmergencyGapDumpActive := TRUE;\n")
    parts.append("    o_bSafeTorqueOff_Stand1to5_Active := TRUE;\n")
    parts.append("    r_FastDumpHoldoffTimer := r_FastDumpHoldoffTimer + i_rCycleTimeDelta_Sec;\n")
    parts.append("ELSE\n")
    parts.append("    o_bFastEmergencyGapDumpActive := FALSE;\n")
    parts.append("    o_bSafeTorqueOff_Stand1to5_Active := FALSE;\n")
    parts.append("    r_FastDumpHoldoffTimer := 0.0;\n")
    parts.append("END_IF;\n\n")

    return "".join(parts)

if __name__ == "__main__":
    content = generate_phase1_safety()
    with open("scratch/cold_rolling_5stand/part2_safety_init.st", "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated part2_safety_init.st ({len(content)} chars)")
