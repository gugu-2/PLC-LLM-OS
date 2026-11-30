"""
part2_tmr_and_physics.py
Generates Phase 1 (7-Triad 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation)
and Phase 2 (First-Principles Cyber-Physical Modeling, Matrix Initializations, Material
Plasticity, Hertzian Contact Mechanics, Mastic Hydrodynamics, and 8x8 State Observer).
"""

def generate_part2() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION         *)")
    a("(* ============================================================================ *)")
    a("(* Step 1.0: Cycle Timing Conversion from Scan Time Input *)")
    a("rDt_s := MAX(0.001, MIN(0.100, rIn_ScanTime_ms * 0.001));")
    a("rCycleTimer_s := rCycleTimer_s + rDt_s;")
    a("")

    triads = [
        (1, "Normal Hemming Force Fz [N]", "rIn_TMR_Fz_ChA_N", "rIn_TMR_Fz_ChB_N", "rIn_TMR_Fz_ChC_N", 0.15),
        (2, "Lateral Flange Force Fy [N]", "rIn_TMR_Fy_ChA_N", "rIn_TMR_Fy_ChB_N", "rIn_TMR_Fy_ChC_N", 0.20),
        (3, "Laser Triangulation Flange Gap [mm]", "rIn_TMR_LaserGap_ChA_mm", "rIn_TMR_LaserGap_ChB_mm", "rIn_TMR_LaserGap_ChC_mm", 0.10),
        (4, "Laser Flange Upright Height [mm]", "rIn_TMR_FlangeHeight_ChA_mm", "rIn_TMR_FlangeHeight_ChB_mm", "rIn_TMR_FlangeHeight_ChC_mm", 0.10),
        (5, "Polyurethane Mastic Pressure [bar]", "rIn_TMR_MasticPress_ChA_bar", "rIn_TMR_MasticPress_ChB_bar", "rIn_TMR_MasticPress_ChC_bar", 0.25),
        (6, "Roller Tool Bearing Temp [deg C]", "rIn_TMR_RollerTemp_ChA_degC", "rIn_TMR_RollerTemp_ChB_degC", "rIn_TMR_RollerTemp_ChC_degC", 1.00),
        (7, "Anvil Fixture Clamp Pressure [bar]", "rIn_TMR_ClampPress_ChA_bar", "rIn_TMR_ClampPress_ChB_bar", "rIn_TMR_ClampPress_ChC_bar", 0.30),
    ]

    for tid, desc, chA, chB, chC, ttrip in triads:
        a(f"(* ---------------------------------------------------------------------------- *)")
        a(f"(* TMR SENSOR TRIAD {tid}: {desc} *)")
        a(f"(* ---------------------------------------------------------------------------- *)")
        a(f"(* 1.{tid}.1: Channel Physical Plausibility Qualification *)")
        a(f"IF ({chA} >= arTMR_MinScale[{tid}]) AND ({chA} <= arTMR_MaxScale[{tid}]) THEN")
        a(f"    abTMR_ChA_Valid[{tid}] := TRUE;")
        a(f"ELSE")
        a(f"    abTMR_ChA_Valid[{tid}] := FALSE;")
        a(f"END_IF;")
        a(f"IF ({chB} >= arTMR_MinScale[{tid}]) AND ({chB} <= arTMR_MaxScale[{tid}]) THEN")
        a(f"    abTMR_ChB_Valid[{tid}] := TRUE;")
        a(f"ELSE")
        a(f"    abTMR_ChB_Valid[{tid}] := FALSE;")
        a(f"END_IF;")
        a(f"IF ({chC} >= arTMR_MinScale[{tid}]) AND ({chC} <= arTMR_MaxScale[{tid}]) THEN")
        a(f"    abTMR_ChC_Valid[{tid}] := TRUE;")
        a(f"ELSE")
        a(f"    abTMR_ChC_Valid[{tid}] := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"(* 1.{tid}.2: Pairwise Absolute Discrepancy Timers (Limit={ttrip:.2f} [s]) *)")
        a(f"(* Channel A vs B Discrepancy *)")
        a(f"IF abTMR_ChA_Valid[{tid}] AND abTMR_ChB_Valid[{tid}] THEN")
        a(f"    rTmp_Diff := ABS({chA} - {chB});")
        a(f"    IF rTmp_Diff > arTMR_DiscrepLimit[{tid}] THEN")
        a(f"        arTMR_DiscrepTimer_AB_s[{tid}] := arTMR_DiscrepTimer_AB_s[{tid}] + rDt_s;")
        a(f"    ELSE")
        a(f"        arTMR_DiscrepTimer_AB_s[{tid}] := MAX(0.0, arTMR_DiscrepTimer_AB_s[{tid}] - (2.0 * rDt_s));")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    arTMR_DiscrepTimer_AB_s[{tid}] := arTMR_DiscrepTimer_AB_s[{tid}] + rDt_s;")
        a(f"END_IF;")
        a(f"abTMR_Discrep_AB[{tid}] := (arTMR_DiscrepTimer_AB_s[{tid}] >= arTMR_TripTimeout_s[{tid}]);")
        a("")
        a(f"(* Channel B vs C Discrepancy *)")
        a(f"IF abTMR_ChB_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] THEN")
        a(f"    rTmp_Diff := ABS({chB} - {chC});")
        a(f"    IF rTmp_Diff > arTMR_DiscrepLimit[{tid}] THEN")
        a(f"        arTMR_DiscrepTimer_BC_s[{tid}] := arTMR_DiscrepTimer_BC_s[{tid}] + rDt_s;")
        a(f"    ELSE")
        a(f"        arTMR_DiscrepTimer_BC_s[{tid}] := MAX(0.0, arTMR_DiscrepTimer_BC_s[{tid}] - (2.0 * rDt_s));")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    arTMR_DiscrepTimer_BC_s[{tid}] := arTMR_DiscrepTimer_BC_s[{tid}] + rDt_s;")
        a(f"END_IF;")
        a(f"abTMR_Discrep_BC[{tid}] := (arTMR_DiscrepTimer_BC_s[{tid}] >= arTMR_TripTimeout_s[{tid}]);")
        a("")
        a(f"(* Channel C vs A Discrepancy *)")
        a(f"IF abTMR_ChC_Valid[{tid}] AND abTMR_ChA_Valid[{tid}] THEN")
        a(f"    rTmp_Diff := ABS({chC} - {chA});")
        a(f"    IF rTmp_Diff > arTMR_DiscrepLimit[{tid}] THEN")
        a(f"        arTMR_DiscrepTimer_CA_s[{tid}] := arTMR_DiscrepTimer_CA_s[{tid}] + rDt_s;")
        a(f"    ELSE")
        a(f"        arTMR_DiscrepTimer_CA_s[{tid}] := MAX(0.0, arTMR_DiscrepTimer_CA_s[{tid}] - (2.0 * rDt_s));")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    arTMR_DiscrepTimer_CA_s[{tid}] := arTMR_DiscrepTimer_CA_s[{tid}] + rDt_s;")
        a(f"END_IF;")
        a(f"abTMR_Discrep_CA[{tid}] := (arTMR_DiscrepTimer_CA_s[{tid}] >= arTMR_TripTimeout_s[{tid}]);")
        a("")
        a(f"(* 1.{tid}.3: Fault Isolation & Healthy Channel Evaluation *)")
        a(f"aiTMR_HealthyCount[{tid}] := 0;")
        a(f"IF abTMR_ChA_Valid[{tid}] AND NOT (abTMR_Discrep_AB[{tid}] AND abTMR_Discrep_CA[{tid}]) THEN")
        a(f"    aiTMR_HealthyCount[{tid}] := aiTMR_HealthyCount[{tid}] + 1;")
        a(f"END_IF;")
        a(f"IF abTMR_ChB_Valid[{tid}] AND NOT (abTMR_Discrep_AB[{tid}] AND abTMR_Discrep_BC[{tid}]) THEN")
        a(f"    aiTMR_HealthyCount[{tid}] := aiTMR_HealthyCount[{tid}] + 1;")
        a(f"END_IF;")
        a(f"IF abTMR_ChC_Valid[{tid}] AND NOT (abTMR_Discrep_BC[{tid}] AND abTMR_Discrep_CA[{tid}]) THEN")
        a(f"    aiTMR_HealthyCount[{tid}] := aiTMR_HealthyCount[{tid}] + 1;")
        a(f"END_IF;")
        a("")
        a(f"(* 1.{tid}.4: Degraded Voting Logic & Bumpless Median Synthesis *)")
        a(f"IF aiTMR_HealthyCount[{tid}] >= 3 THEN")
        a(f"    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)")
        a(f"    aiTMR_DegradedMode[{tid}] := 0;")
        a(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} >= {chC}) AND ({chA} <= {chB})) THEN")
        a(f"        rTmp_Term := {chA};")
        a(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} >= {chC}) AND ({chB} <= {chA})) THEN")
        a(f"        rTmp_Term := {chB};")
        a(f"    ELSE")
        a(f"        rTmp_Term := {chC};")
        a(f"    END_IF;")
        a(f"ELSIF aiTMR_HealthyCount[{tid}] = 2 THEN")
        a(f"    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)")
        a(f"    aiTMR_DegradedMode[{tid}] := 1;")
        a(f"    IF abTMR_ChA_Valid[{tid}] AND abTMR_ChB_Valid[{tid}] AND NOT abTMR_Discrep_AB[{tid}] THEN")
        a(f"        rTmp_Term := ({chA} + {chB}) * 0.5;")
        a(f"    ELSIF abTMR_ChB_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] AND NOT abTMR_Discrep_BC[{tid}] THEN")
        a(f"        rTmp_Term := ({chB} + {chC}) * 0.5;")
        a(f"    ELSE")
        a(f"        rTmp_Term := ({chC} + {chA}) * 0.5;")
        a(f"    END_IF;")
        a(f"ELSIF aiTMR_HealthyCount[{tid}] = 1 THEN")
        a(f"    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)")
        a(f"    aiTMR_DegradedMode[{tid}] := 2;")
        a(f"    IF abTMR_ChA_Valid[{tid}] AND NOT abTMR_Discrep_AB[{tid}] AND NOT abTMR_Discrep_CA[{tid}] THEN")
        a(f"        rTmp_Term := {chA};")
        a(f"    ELSIF abTMR_ChB_Valid[{tid}] AND NOT abTMR_Discrep_AB[{tid}] AND NOT abTMR_Discrep_BC[{tid}] THEN")
        a(f"        rTmp_Term := {chB};")
        a(f"    ELSE")
        a(f"        rTmp_Term := {chC};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)")
        a(f"    aiTMR_DegradedMode[{tid}] := 3;")
        a(f"    rTmp_Term := arTMR_PreviousVoted[{tid}];")
        a(f"END_IF;")
        a("")
        a(f"(* 1.{tid}.5: Bumpless Slew Rate Limiter *)")
        a(f"rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[{tid}];")
        a(f"IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[{tid}] * rDt_s) THEN")
        a(f"    arTMR_Voted[{tid}] := arTMR_PreviousVoted[{tid}] + (arTMR_SlewMaxPerSec[{tid}] * rDt_s);")
        a(f"ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[{tid}] * rDt_s) THEN")
        a(f"    arTMR_Voted[{tid}] := arTMR_PreviousVoted[{tid}] - (arTMR_SlewMaxPerSec[{tid}] * rDt_s);")
        a(f"ELSE")
        a(f"    arTMR_Voted[{tid}] := rTmp_Term;")
        a(f"END_IF;")
        a(f"arTMR_PreviousVoted[{tid}] := arTMR_Voted[{tid}];")
        a("")

    a("(* ============================================================================ *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL MODEL & 8x8 STATE OBSERVER          *)")
    a("(* ============================================================================ *)")
    a("(* --- 2.1 One-Shot Matrix Initialization (A, B, C, D, L) --- *)")
    a("IF NOT bInitMatrixDone THEN")
    a("    (* Discrete State Transition Matrix A (8x8) at Ts = 10 ms *)")
    # Define A matrix elements
    a_mat_vals = [
        [0.9450, -0.0120, -0.0350,  0.0000,  0.0820,  0.0000, -0.0150,  0.0420],
        [0.0000,  0.8850,  0.0450, -0.0220, -0.0050,  0.0000,  0.0000,  0.0000],
        [0.0180,  0.0000,  0.9250,  0.0650,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0050, 0.0000, -0.0380,  0.9620,  0.0010,  0.0000,  0.0000, -0.0120],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.9100,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0150,  0.8650, -0.0250,  0.0000],
        [0.0085,  0.0000,  0.0000,  0.0000,  0.0320,  0.0000,  0.9820,  0.0000],
        [0.0250,  0.0000,  0.0000, -0.0150,  0.0000,  0.0000,  0.0000,  0.9400]
    ]
    for i in range(8):
        for j in range(8):
            a(f"    aA_mat[{i+1},{j+1}] := {a_mat_vals[i][j]:.4f};")

    a("")
    a("    (* Discrete Input Coupling Matrix B (8x6) *)")
    b_mat_vals = [
        [ 125.0000,    0.0000,  -15.0000,    0.8500,    0.0000,   12.5000],
        [   0.0000,    0.0095,    0.0042,   -0.0005,    0.0000,    0.0000],
        [   0.0000,    0.0000,    0.0850,    0.0000,    0.0000,    0.0000],
        [  -0.0015,    0.0000,   -0.0085,    0.0002,    0.0000,   -0.0020],
        [   0.0000,    0.0000,    0.0000,    2.8500,    0.0000,    0.0000],
        [   0.0000,    0.0000,    0.0000,    0.0000,   12.8000,    0.0000],
        [   0.0000,    0.0000,    0.0000,    0.0150,    0.0000,    0.0000],
        [   0.0000,    0.0000,    0.0000,    0.0000,    0.0000,    0.8500]
    ]
    for i in range(8):
        for j in range(6):
            a(f"    aB_mat[{i+1},{j+1}] := {b_mat_vals[i][j]:.4f};")

    a("")
    a("    (* Discrete Measurement Matrix C (8x8) *)")
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else 0.0
            a(f"    aC_mat[{i+1},{j+1}] := {val:.4f};")

    a("")
    a("    (* Discrete Direct Feedthrough Matrix D (8x6) *)")
    for i in range(8):
        for j in range(6):
            a(f"    aD_mat[{i+1},{j+1}] := 0.0000;")

    a("")
    a("    (* Observer Gain Matrix L (8x8) for Deterministic State Convergence *)")
    l_obs_vals = [
        [0.2450, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0120],
        [0.0000, 0.2850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.2200, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.1850, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.3200, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2600, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.1500, 0.0000],
        [0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2100]
    ]
    for i in range(8):
        for j in range(8):
            a(f"    aL_obs[{i+1},{j+1}] := {l_obs_vals[i][j]:.4f};")

    a("")
    a("    (* Initialize State Vectors to Safe Rest Conditions *)")
    a("    arX_hat[1] := 0.0;    (* Normal Force Fz [N] *)")
    a("    arX_hat[2] := 0.0;    (* Lateral Seam Error [mm] *)")
    a("    arX_hat[3] := 90.0;   (* Flange Upright Angle [deg] *)")
    a("    arX_hat[4] := 1.50;   (* Crease Radius [mm] *)")
    a("    arX_hat[5] := 0.0;    (* Feed Velocity [mm/s] *)")
    a("    arX_hat[6] := 0.0;    (* Mastic Flow [mg/s] *)")
    a("    arX_hat[7] := 25.0;   (* Roller Temp [deg C] *)")
    a("    arX_hat[8] := 0.0;    (* Anvil Clamping Reaction [kN] *)")
    a("")
    a("    bInitMatrixDone := TRUE;")
    a("END_IF;")
    a("")

    a("(* --- 2.2 Digital Butterworth 2nd-Order Low-Pass Signal Filtering --- *)")
    a("(* Normal Hemming Force Fz Butterworth Filter *)")
    a("rTmp_A := (rFilt_B0 * arTMR_Voted[1]) + (rFilt_B1 * arFilt_Fz_History[1]) + (rFilt_B2 * arFilt_Fz_History[2])")
    a("          - (rFilt_A1 * arFilt_Fz_History[3]) - (rFilt_A2 * arTMR_PreviousVoted[1]);")
    a("arFilt_Fz_History[2] := arFilt_Fz_History[1];")
    a("arFilt_Fz_History[1] := arTMR_Voted[1];")
    a("arFilt_Fz_History[3] := rTmp_A;")
    a("rOut_FT_ActiveNormalForce_N := rTmp_A;")
    a("")
    a("(* Lateral Flange Guiding Force Fy Butterworth Filter *)")
    a("rTmp_B := (rFilt_B0 * arTMR_Voted[2]) + (rFilt_B1 * arFilt_Fy_History[1]) + (rFilt_B2 * arFilt_Fy_History[2])")
    a("          - (rFilt_A1 * arFilt_Fy_History[3]) - (rFilt_A2 * arTMR_PreviousVoted[2]);")
    a("arFilt_Fy_History[2] := arFilt_Fy_History[1];")
    a("arFilt_Fy_History[1] := arTMR_Voted[2];")
    a("arFilt_Fy_History[3] := rTmp_B;")
    a("rOut_FT_LateralGuidingForce_N := rTmp_B;")
    a("")
    a("(* Laser Flange Gap Butterworth Filter *)")
    a("rTmp_C := (rFilt_B0 * arTMR_Voted[3]) + (rFilt_B1 * arFilt_LaserGap_History[1]) + (rFilt_B2 * arFilt_LaserGap_History[2])")
    a("          - (rFilt_A1 * arFilt_LaserGap_History[3]) - (rFilt_A2 * arTMR_PreviousVoted[3]);")
    a("arFilt_LaserGap_History[2] := arFilt_LaserGap_History[1];")
    a("arFilt_LaserGap_History[1] := arTMR_Voted[3];")
    a("arFilt_LaserGap_History[3] := rTmp_C;")
    a("")

    a("(* --- 2.3 First-Principles Sheet Metal Plasticity & Springback Model --- *)")
    a("(* Calculate Effective Plastic Bending Strain at Outer Fiber *)")
    a("rTmp_Term := MAX(0.5, arX_hat[4]); (* Guard against division by zero on crease radius *)")
    a("rTmp_Strain := LN(1.0 + (rMat_OuterSkinThick_mm / (2.0 * rTmp_Term)));")
    a("")
    a("(* Ludwik-Hollomon Flow Stress with Hill's Normal Anisotropy *)")
    a("(* FlowStress = YieldStrength + K * (Strain ^ n) *)")
    a("IF rTmp_Strain > 0.0001 THEN")
    a("    rTmp_FlowStress := rMat_YieldStrength_MPa + (rMat_HardeningCoeff_K_MPa * EXP(rMat_HardeningExponent_n * LN(rTmp_Strain)));")
    a("ELSE")
    a("    rTmp_FlowStress := rMat_YieldStrength_MPa;")
    a("END_IF;")
    a("")
    a("(* Hill's Normal Anisotropy Scale Factor *)")
    a("rTmp_Term := SQRT(1.5 * (rMat_Anisotropy_R_bar + 1.0) / ((2.0 * rMat_Anisotropy_R_bar) + 1.0));")
    a("rTmp_FlowStress := rTmp_FlowStress * rTmp_Term;")
    a("")
    a("(* Elastic Recovery & Springback Angle Prediction *)")
    a("(* Springback: DeltaTheta = Theta_bend * [3*(sigma/E)*(R/t) - 4*((sigma/E)*(R/t))^3] *)")
    a("rTmp_Term := (rTmp_FlowStress / (rMat_YoungModulus_GPa * 1000.0)) * (arX_hat[4] / rMat_OuterSkinThick_mm);")
    a("rTmp_SpringbackAngle := arX_hat[3] * ((3.0 * rTmp_Term) - (4.0 * rTmp_Term * rTmp_Term * rTmp_Term));")
    a("rTmp_SpringbackAngle := MAX(0.2, MIN(6.5, rTmp_SpringbackAngle * (1.0 + rMat_SpringbackFactor)));")
    a("")

    a("(* --- 2.4 Hertzian Contact Mechanics & Online Contact Stiffness Estimation --- *)")
    a("(* Effective Cylindrical Roller-on-Sheet Contact Radius *)")
    a("rTmp_Term := (rIn_Roller_Diameter_mm * 0.5 * arX_hat[4]) / ((rIn_Roller_Diameter_mm * 0.5) + arX_hat[4]);")
    a("(* Contact Width b = 2 * SQRT(4 * Fz * R_star / (pi * L * E_star)) *)")
    a("IF rOut_FT_ActiveNormalForce_N > 50.0 THEN")
    a("    rTmp_A := MAX(10.0, rOut_FT_ActiveNormalForce_N);")
    a("    rTmp_B := (4.0 * rTmp_A * rTmp_Term) / (3.14159265 * 15.0 * (rMat_YoungModulus_GPa * 1000.0));")
    a("    rTmp_ContactArea := 2.0 * SQRT(MAX(0.0001, rTmp_B)) * 15.0; (* Length = 15 mm *)")
    a("    rOut_FT_EstimatedStiffness_Nmm := MAX(500.0, MIN(5000.0, (rTmp_A / MAX(0.05, (rTmp_A / 2500.0)))));")
    a("    bOut_FT_ContactEstablished := TRUE;")
    a("ELSE")
    a("    rTmp_ContactArea := 0.0;")
    a("    rOut_FT_EstimatedStiffness_Nmm := 1200.0;")
    a("    bOut_FT_ContactEstablished := FALSE;")
    a("END_IF;")
    a("")

    a("(* --- 2.5 Polyurethane Mastic Extrusion Hydrodynamics & Temperature Viscosity --- *)")
    a("(* Cross-WLF Apparent Viscosity Model *)")
    a("rTmp_Term := MAX(20.0, MIN(70.0, rIn_Mastic_NozzleTemp_degC));")
    a("rTmp_MasticViscosity := 850.0 * EXP(-0.035 * (rTmp_Term - 45.0)); (* Pa*s *)")
    a("(* Volumetric Flow Sync: Target Bead Area * Robot Velocity *)")
    a("rTmp_MasticBeadSpeed := MAX(0.0, rIn_Robot_TCP_Velocity_mms);")
    a("IF bIn_DryRunMode OR (iState_PackML <> cPACKML_EXECUTE) THEN")
    a("    rOut_Mastic_DosingFlow_SP_mgs := 0.0;")
    a("    rOut_Mastic_PumpRPM_SP := 0.0;")
    a("    bOut_Mastic_SnuffValveCmd := FALSE;")
    a("ELSE")
    a("    rOut_Mastic_DosingFlow_SP_mgs := rMastic_TargetBeadArea_mm2 * rTmp_MasticBeadSpeed * rMastic_Density_gcm3;")
    a("    rOut_Mastic_PumpRPM_SP := (rOut_Mastic_DosingFlow_SP_mgs / 1000.0) / (0.12 * rMastic_Density_gcm3) * 60.0;")
    a("    bOut_Mastic_SnuffValveCmd := (rTmp_MasticBeadSpeed > 10.0) AND (rIn_Robot_PathProgress_Pct < 98.0);")
    a("END_IF;")
    a("(* Integrate Delivered Volume *)")
    a("IF bOut_Mastic_SnuffValveCmd AND (rIn_Mastic_DispenseFlow_mgs > 1.0) THEN")
    a("    rOut_Mastic_CumulativeVolume_cm3 := rOut_Mastic_CumulativeVolume_cm3 + ((rIn_Mastic_DispenseFlow_mgs / (rMastic_Density_gcm3 * 1000.0)) * rDt_s);")
    a("END_IF;")
    a("")

    a("(* --- 2.6 Roller Wheel Bearing Friction & Thermal Growth Model --- *)")
    a("(* Thermal Expansion of Roller: Delta_R = R0 * alpha * Delta_T *)")
    a("rTmp_RollerThermalDrift_mm := (rIn_Roller_Diameter_mm * 0.5) * rRoller_ThermalExpansionCoeff * (arTMR_Voted[6] - 20.0);")
    a("(* Bed Fixture Thermal Expansion: Cast Iron foundation thermal drift *)")
    a("rTmp_AnvilThermalDrift_mm := 1200.0 * 1.05E-5 * (rIn_Anvil_BedTemp_degC - 20.0);")
    a("")

    a("(* --- 2.7 Map Physical Measurements to State Measurement Vector y[k] --- *)")
    a("arX_meas[1] := rOut_FT_ActiveNormalForce_N;                           (* Contact Force Fz [N] *)")
    a("arX_meas[2] := rTmp_C;                                                (* Lateral Seam Gap Error [mm] *)")
    a("arX_meas[3] := rIn_Laser_EdgeAngle_deg;                              (* Flange Residual Angle [deg] *)")
    a("arX_meas[4] := MAX(0.8, rIn_TMR_FlangeHeight_ChA_mm * 0.15);         (* Crease Radius proxy [mm] *)")
    a("arX_meas[5] := rIn_Robot_TCP_Velocity_mms;                            (* Tangential Velocity [mm/s] *)")
    a("arX_meas[6] := rIn_Mastic_DispenseFlow_mgs;                           (* Mastic Mass Flow [mg/s] *)")
    a("arX_meas[7] := arTMR_Voted[6];                                        (* Roller Bearing Temp [deg C] *)")
    a("arX_meas[8] := arTMR_Voted[7] * 0.125;                                (* Clamping Hydraulic Reaction [kN] *)")
    a("")

    a("(* --- 2.8 Compute Observer Innovation Error: e_innov = y_meas - C * x_hat --- *)")
    for i in range(1, 9):
        terms = " + ".join([f"(aC_mat[{i},{j}] * arX_hat[{j}])" for j in range(1, 9)])
        a(f"arX_innov[{i}] := arX_meas[{i}] - ({terms});")

    a("")
    a("(* --- 2.9 Unrolled 8x8 Luenberger / Kalman Observer State Propagation --- *)")
    a("(* x_hat[k+1] = A * x_hat[k] + B * u[k] + L * e_innov[k] *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(aA_mat[{i},{j}] * arX_hat[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(aB_mat[{i},{m}] * arU_curr[{m}])" for m in range(1, 7)])
        l_terms = " + ".join([f"(aL_obs[{i},{j}] * arX_innov[{j}])" for j in range(1, 9)])
        a(f"arX_hat_next[{i}] := ({a_terms}) + ({b_terms}) + ({l_terms});")

    a("")
    a("(* Update Observer State Vector for Next Cycle *)")
    for i in range(1, 9):
        a(f"arX_hat[{i}] := arX_hat_next[{i}];")

    a("")
    a("(* --- 2.10 Estimated Output Vector y_est = C * x_hat + D * u --- *)")
    for i in range(1, 9):
        c_terms = " + ".join([f"(aC_mat[{i},{j}] * arX_hat[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(aD_mat[{i},{m}] * arU_curr[{m}])" for m in range(1, 7)])
        a(f"arY_est[{i}] := ({c_terms}) + ({d_terms});")

    a("")
    return "\n".join(lines)
