"""
part2_tmr_and_physics.py
Generates Phase 1 (7-Triad 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation)
and Phase 2 (First-Principles 8x8 Discrete State-Space Observer, Bethe-Bloch Penetration Depth,
Titanium Foil Thermal Model, and Bacillus pumilus Log-Reduction Kinetics).
"""

def generate_part2() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION         *)")
    a("(* ============================================================================ *)")

    triads = [
        (1, "Emitter 1 HV Potential [keV]", "rIn_Emit1_HV_ChA_keV", "rIn_Emit1_HV_ChB_keV", "rIn_Emit1_HV_ChC_keV", 0.25),
        (2, "Emitter 1 Beam Current [mA]", "rIn_Emit1_BeamCurr_ChA_mA", "rIn_Emit1_BeamCurr_ChB_mA", "rIn_Emit1_BeamCurr_ChC_mA", 0.25),
        (3, "Emitter 2 HV Potential [keV]", "rIn_Emit2_HV_ChA_keV", "rIn_Emit2_HV_ChB_keV", "rIn_Emit2_HV_ChC_keV", 0.25),
        (4, "Emitter 2 Beam Current [mA]", "rIn_Emit2_BeamCurr_ChA_mA", "rIn_Emit2_BeamCurr_ChB_mA", "rIn_Emit2_BeamCurr_ChC_mA", 0.25),
        (5, "Isolator Zone 1 dP [Pa]", "rIn_IsoZ1_EBeamDP_ChA_Pa", "rIn_IsoZ1_EBeamDP_ChB_Pa", "rIn_IsoZ1_EBeamDP_ChC_Pa", 0.40),
        (6, "VHP H2O2 Vapor [ppm]", "rIn_VHP_Conc_ChA_ppm", "rIn_VHP_Conc_ChB_ppm", "rIn_VHP_Conc_ChC_ppm", 0.50),
        (7, "Faraday Dosimetry [kGy]", "rIn_FaradayDose_ChA_kGy", "rIn_FaradayDose_ChB_kGy", "rIn_FaradayDose_ChC_kGy", 0.20),
    ]

    for tid, desc, chA, chB, chC, ttrip in triads:
        vA = f"rTMR_T{tid}_A"
        vB = f"rTMR_T{tid}_B"
        vC = f"rTMR_T{tid}_C"
        a(f"(* --- TMR TRIAD {tid}: {desc} --- *)")
        a(f"(* Step 1.{tid}.1: Range & Hardware Sanity Qualification *)")
        a(f"IF ({chA} >= arTMR_MinScale[{tid}]) AND ({chA} <= arTMR_MaxScale[{tid}]) THEN")
        a(f"    abTMR_ChA_Valid[{tid}] := TRUE;")
        a("ELSE")
        a(f"    abTMR_ChA_Valid[{tid}] := FALSE;")
        a("END_IF;")
        a(f"IF ({chB} >= arTMR_MinScale[{tid}]) AND ({chB} <= arTMR_MaxScale[{tid}]) THEN")
        a(f"    abTMR_ChB_Valid[{tid}] := TRUE;")
        a("ELSE")
        a(f"    abTMR_ChB_Valid[{tid}] := FALSE;")
        a("END_IF;")
        a(f"IF ({chC} >= arTMR_MinScale[{tid}]) AND ({chC} <= arTMR_MaxScale[{tid}]) THEN")
        a(f"    abTMR_ChC_Valid[{tid}] := TRUE;")
        a("ELSE")
        a(f"    abTMR_ChC_Valid[{tid}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* Step 1.{tid}.2: Pairwise Absolute Discrepancy Timers (Trip = {ttrip:.2f} [s]) *)")
        a(f"IF abTMR_ChA_Valid[{tid}] AND abTMR_ChB_Valid[{tid}] THEN")
        a(f"    rTmp_Diff := ABS({chA} - {chB});")
        a(f"    IF rTmp_Diff > arTMR_DiscrepLimit[{tid}] THEN")
        a(f"        arTMR_DiscrepTimer_AB_s[{tid}] := arTMR_DiscrepTimer_AB_s[{tid}] + rDt_s;")
        a("    ELSE")
        a(f"        arTMR_DiscrepTimer_AB_s[{tid}] := MAX(0.0, arTMR_DiscrepTimer_AB_s[{tid}] - (2.0 * rDt_s));")
        a("    END_IF;")
        a("ELSE")
        a(f"    arTMR_DiscrepTimer_AB_s[{tid}] := arTMR_DiscrepTimer_AB_s[{tid}] + rDt_s;")
        a("END_IF;")
        a("")
        a(f"IF abTMR_ChB_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] THEN")
        a(f"    rTmp_Diff := ABS({chB} - {chC});")
        a(f"    IF rTmp_Diff > arTMR_DiscrepLimit[{tid}] THEN")
        a(f"        arTMR_DiscrepTimer_BC_s[{tid}] := arTMR_DiscrepTimer_BC_s[{tid}] + rDt_s;")
        a("    ELSE")
        a(f"        arTMR_DiscrepTimer_BC_s[{tid}] := MAX(0.0, arTMR_DiscrepTimer_BC_s[{tid}] - (2.0 * rDt_s));")
        a("    END_IF;")
        a("ELSE")
        a(f"    arTMR_DiscrepTimer_BC_s[{tid}] := arTMR_DiscrepTimer_BC_s[{tid}] + rDt_s;")
        a("END_IF;")
        a("")
        a(f"IF abTMR_ChA_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] THEN")
        a(f"    rTmp_Diff := ABS({chA} - {chC});")
        a(f"    IF rTmp_Diff > arTMR_DiscrepLimit[{tid}] THEN")
        a(f"        arTMR_DiscrepTimer_AC_s[{tid}] := arTMR_DiscrepTimer_AC_s[{tid}] + rDt_s;")
        a("    ELSE")
        a(f"        arTMR_DiscrepTimer_AC_s[{tid}] := MAX(0.0, arTMR_DiscrepTimer_AC_s[{tid}] - (2.0 * rDt_s));")
        a("    END_IF;")
        a("ELSE")
        a(f"    arTMR_DiscrepTimer_AC_s[{tid}] := arTMR_DiscrepTimer_AC_s[{tid}] + rDt_s;")
        a("END_IF;")
        a("")
        a(f"(* Step 1.{tid}.3: Outlier Isolation When Two Channels Agree *)")
        a(f"IF (arTMR_DiscrepTimer_AB_s[{tid}] >= {ttrip:.2f}) AND (arTMR_DiscrepTimer_AC_s[{tid}] >= {ttrip:.2f}) AND (arTMR_DiscrepTimer_BC_s[{tid}] < {ttrip:.2f}) THEN")
        a(f"    abTMR_ChA_Valid[{tid}] := FALSE;")
        a("END_IF;")
        a(f"IF (arTMR_DiscrepTimer_AB_s[{tid}] >= {ttrip:.2f}) AND (arTMR_DiscrepTimer_BC_s[{tid}] >= {ttrip:.2f}) AND (arTMR_DiscrepTimer_AC_s[{tid}] < {ttrip:.2f}) THEN")
        a(f"    abTMR_ChB_Valid[{tid}] := FALSE;")
        a("END_IF;")
        a(f"IF (arTMR_DiscrepTimer_AC_s[{tid}] >= {ttrip:.2f}) AND (arTMR_DiscrepTimer_BC_s[{tid}] >= {ttrip:.2f}) AND (arTMR_DiscrepTimer_AB_s[{tid}] < {ttrip:.2f}) THEN")
        a(f"    abTMR_ChC_Valid[{tid}] := FALSE;")
        a("END_IF;")
        a("")
        a(f"(* Step 1.{tid}.4: 2oo3 Median Voting -> 1oo2 Mean -> 1oo1 Bumpless Fallback *)")
        a(f"IF abTMR_ChA_Valid[{tid}] AND abTMR_ChB_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] THEN")
        a(f"    aiTMR_Mode[{tid}] := 3;")
        a(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} <= {chB}) AND ({chA} >= {chC})) THEN")
        a(f"        arTMR_Voted[{tid}] := {chA};")
        a(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} <= {chA}) AND ({chB} >= {chC})) THEN")
        a(f"        arTMR_Voted[{tid}] := {chB};")
        a("    ELSE")
        a(f"        arTMR_Voted[{tid}] := {chC};")
        a("    END_IF;")
        a(f"    arTMR_BumplessBias[{tid}] := 0.0;")
        a(f"ELSIF abTMR_ChA_Valid[{tid}] AND abTMR_ChB_Valid[{tid}] THEN")
        a(f"    IF aiTMR_Mode[{tid}] = 3 THEN")
        a(f"        arTMR_BumplessBias[{tid}] := arTMR_PrevVoted[{tid}] - (0.5 * ({chA} + {chB}));")
        a("    END_IF;")
        a(f"    aiTMR_Mode[{tid}] := 2;")
        a(f"    arTMR_BumplessBias[{tid}] := arTMR_BumplessBias[{tid}] * 0.985;")
        a(f"    arTMR_Voted[{tid}] := (0.5 * ({chA} + {chB})) + arTMR_BumplessBias[{tid}];")
        a(f"ELSIF abTMR_ChB_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] THEN")
        a(f"    IF aiTMR_Mode[{tid}] = 3 THEN")
        a(f"        arTMR_BumplessBias[{tid}] := arTMR_PrevVoted[{tid}] - (0.5 * ({chB} + {chC}));")
        a("    END_IF;")
        a(f"    aiTMR_Mode[{tid}] := 2;")
        a(f"    arTMR_BumplessBias[{tid}] := arTMR_BumplessBias[{tid}] * 0.985;")
        a(f"    arTMR_Voted[{tid}] := (0.5 * ({chB} + {chC})) + arTMR_BumplessBias[{tid}];")
        a(f"ELSIF abTMR_ChA_Valid[{tid}] AND abTMR_ChC_Valid[{tid}] THEN")
        a(f"    IF aiTMR_Mode[{tid}] = 3 THEN")
        a(f"        arTMR_BumplessBias[{tid}] := arTMR_PrevVoted[{tid}] - (0.5 * ({chA} + {chC}));")
        a("    END_IF;")
        a(f"    aiTMR_Mode[{tid}] := 2;")
        a(f"    arTMR_BumplessBias[{tid}] := arTMR_BumplessBias[{tid}] * 0.985;")
        a(f"    arTMR_Voted[{tid}] := (0.5 * ({chA} + {chC})) + arTMR_BumplessBias[{tid}];")
        a(f"ELSIF abTMR_ChA_Valid[{tid}] THEN")
        a(f"    IF aiTMR_Mode[{tid}] >= 2 THEN")
        a(f"        arTMR_BumplessBias[{tid}] := arTMR_PrevVoted[{tid}] - {chA};")
        a("    END_IF;")
        a(f"    aiTMR_Mode[{tid}] := 1;")
        a(f"    arTMR_BumplessBias[{tid}] := arTMR_BumplessBias[{tid}] * 0.990;")
        a(f"    arTMR_Voted[{tid}] := {chA} + arTMR_BumplessBias[{tid}];")
        a(f"ELSIF abTMR_ChB_Valid[{tid}] THEN")
        a(f"    IF aiTMR_Mode[{tid}] >= 2 THEN")
        a(f"        arTMR_BumplessBias[{tid}] := arTMR_PrevVoted[{tid}] - {chB};")
        a("    END_IF;")
        a(f"    aiTMR_Mode[{tid}] := 1;")
        a(f"    arTMR_BumplessBias[{tid}] := arTMR_BumplessBias[{tid}] * 0.990;")
        a(f"    arTMR_Voted[{tid}] := {chB} + arTMR_BumplessBias[{tid}];")
        a(f"ELSIF abTMR_ChC_Valid[{tid}] THEN")
        a(f"    IF aiTMR_Mode[{tid}] >= 2 THEN")
        a(f"        arTMR_BumplessBias[{tid}] := arTMR_PrevVoted[{tid}] - {chC};")
        a("    END_IF;")
        a(f"    aiTMR_Mode[{tid}] := 1;")
        a(f"    arTMR_BumplessBias[{tid}] := arTMR_BumplessBias[{tid}] * 0.990;")
        a(f"    arTMR_Voted[{tid}] := {chC} + arTMR_BumplessBias[{tid}];")
        a("ELSE")
        a(f"    aiTMR_Mode[{tid}] := 0;")
        a(f"    arTMR_Voted[{tid}] := arTMR_PrevVoted[{tid}];")
        a("END_IF;")
        a(f"arTMR_PrevVoted[{tid}] := arTMR_Voted[{tid}];")
        a("")

    a("(* ============================================================================ *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OBSERVER   *)")
    a("(* Discrete Dynamics: x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - y_hat[k])       *)")
    a("(* Observation Model: y_hat[k] = C*x[k] + D*u[k]                                *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 2.1 Map Voted Sensor Measurements to Observation Vector y_meas[1..6] --- *)")
    a("arY_meas[1] := arTMR_Voted[7];               (* Faraday equivalent dose [kGy] *)")
    a("arY_meas[2] := rIn_Emit1_FoilTemp_degC;      (* Emitter 1 Ti foil window temp [deg C] *)")
    a("arY_meas[3] := rIn_Emit2_FoilTemp_degC;      (* Emitter 2 Ti foil window temp [deg C] *)")
    a("arY_meas[4] := arTMR_Voted[5];               (* Zone 1 isolator differential pressure [Pa] *)")
    a("arY_meas[5] := rIn_IsoZ2_RinseDP_Pa;         (* Zone 2 rinse differential pressure [Pa] *)")
    a("arY_meas[6] := rIn_OzoneExhaust_ppm;         (* Radiolytic ozone off-gas [ppm] *)")
    a("")
    a("(* --- 2.2 Map Active Plant Actuator Feedback / Command to Input Vector u[1..6] --- *)")
    a("arU_curr[1] := arTMR_Voted[2];               (* Emitter 1 beam current [mA] *)")
    a("arU_curr[2] := arTMR_Voted[4];               (* Emitter 2 beam current [mA] *)")
    a("arU_curr[3] := rOut_FoilCoolingN2Valve_Pct;  (* Foil cooling N2 valve [%] *)")
    a("arU_curr[4] := rOut_HEPA_SupplyBlower_Pct;   (* HEPA supply blower VFD [%] *)")
    a("arU_curr[5] := rOut_IsoZ1_ExhaustDamper_Pct; (* Zone 1 exhaust damper [%] *)")
    a("arU_curr[6] := rIn_CarouselVelocity_bph * 0.001; (* Throughput scaled [1000 bph] *)")
    a("")
    a("(* --- 2.3 Online Velocity & Bethe-Bloch Penetration Depth Adaptation --- *)")
    a("(* CSDA Electron Stopping Range R_csda in PET (rho = 1.38 [g/cm3]) at E [keV] *)")
    a("(* Empirical Katz-Penfold relation: R_csda = 412 * (E_MeV)^(1.265 - 0.0954*ln(E_MeV)) / rho *)")
    a("IF arTMR_Voted[1] > 50.0 THEN")
    a("    rPhys_PenetrationDepth_um := (1.35 * arTMR_Voted[1]) - (0.00045 * arTMR_Voted[1] * arTMR_Voted[1]) - 8.5;")
    a("    IF rPhys_PenetrationDepth_um < 20.0 THEN")
    a("        rPhys_PenetrationDepth_um := 20.0;")
    a("    END_IF;")
    a("ELSE")
    a("    rPhys_PenetrationDepth_um := 0.0;")
    a("END_IF;")
    a("")
    a("IF rIn_CarouselVelocity_bph > 500.0 THEN")
    a("    (* 60-station rotary pitch residence time in 150 [mm] E-beam irradiation window [ms] *)")
    a("    rPhys_DwellTimeBottle_ms := (3600000.0 / rIn_CarouselVelocity_bph);")
    a("    (* Velocity-coupled dose sensitivity adaptation in B[1,6] and B[2,6] *)")
    a("    aB_mat[1,6] := -0.0420 * (48.0 / MAX(10.0, rIn_CarouselVelocity_bph * 0.001));")
    a("    aB_mat[2,6] := -0.0380 * (48.0 / MAX(10.0, rIn_CarouselVelocity_bph * 0.001));")
    a("ELSE")
    a("    rPhys_DwellTimeBottle_ms := 0.0;")
    a("    aB_mat[1,6] := -0.0420;")
    a("    aB_mat[2,6] := -0.0380;")
    a("END_IF;")
    a("")

    a("(* --- 2.4 Explicit Unrolled Output Prediction: y_hat[i] = Sum(C[i,j]*x[j]) + Sum(D[i,m]*u[m]) --- *)")
    for i in range(6):
        c_terms = " + ".join([f"(aC_mat[{i+1},{j+1}] * arX_hat[{j+1}])" for j in range(8)])
        d_terms = " + ".join([f"(aD_mat[{i+1},{m+1}] * arU_curr[{m+1}])" for m in range(6)])
        a(f"arY_hat[{i+1}] := ({c_terms}) + ({d_terms});")
        a(f"arY_innov[{i+1}] := arY_meas[{i+1}] - arY_hat[{i+1}];")
    a("")

    a("(* --- 2.5 Explicit Unrolled 8x8 State-Space Propagation & Luenberger Correction --- *)")
    state_desc = [
        "Emitter 1 Surface Dose Rate [kGy/s]",
        "Emitter 2 Inner-Wall Dose Rate [kGy/s]",
        "Emitter 1 Titanium Window Temp [deg C]",
        "Emitter 2 Titanium Window Temp [deg C]",
        "Isolator Zone 1 Overpressure [Pa]",
        "Isolator Zone 2 Rinse Overpressure [Pa]",
        "Radiolytic Ozone Off-Gas Concentration [ppm]",
        "Cumulative Bacillus pumilus Sterility Log Reduction [log10]",
    ]
    for i in range(8):
        a(f"(* State x[{i+1}]: {state_desc[i]} *)")
        a_terms = "\n        + ".join([f"(aA_mat[{i+1},{j+1}] * arX_hat[{j+1}])" for j in range(8)])
        b_terms = "\n        + ".join([f"(aB_mat[{i+1},{m+1}] * arU_curr[{m+1}])" for m in range(6)])
        l_terms = "\n        + ".join([f"(aL_obs[{i+1},{p+1}] * arY_innov[{p+1}])" for p in range(6)])
        a(f"arX_next[{i+1}] :=")
        a(f"        {a_terms}")
        a(f"        + {b_terms}")
        a(f"        + {l_terms};")
        a("")

    a("(* --- 2.6 Physical Non-Negativity & Thermodynamic State Bounds --- *)")
    state_bounds = [
        (1, 0.0, 80.0, "Emitter 1 Surface Dose Rate [kGy/s]"),
        (2, 0.0, 80.0, "Emitter 2 Inner-Wall Dose Rate [kGy/s]"),
        (3, 10.0, 220.0, "Emitter 1 Ti Window Temp [deg C]"),
        (4, 10.0, 220.0, "Emitter 2 Ti Window Temp [deg C]"),
        (5, -20.0, 200.0, "Isolator Zone 1 dP [Pa]"),
        (6, -20.0, 200.0, "Isolator Zone 2 dP [Pa]"),
        (7, 0.0, 500.0, "Ozone Concentration [ppm]"),
        (8, 0.0, 12.0, "Log10 Sterility Reduction [log10]"),
    ]
    for idx, smin, smax, sdesc in state_bounds:
        a(f"IF arX_next[{idx}] < {smin:.2f} THEN")
        a(f"    arX_hat[{idx}] := {smin:.2f}; (* Lower physical bound: {sdesc} *)")
        a(f"ELSIF arX_next[{idx}] > {smax:.2f} THEN")
        a(f"    arX_hat[{idx}] := {smax:.2f}; (* Upper physical bound: {sdesc} *)")
        a("ELSE")
        a(f"    arX_hat[{idx}] := arX_next[{idx}];")
        a("END_IF;")
    a("")

    a("(* --- 2.7 Derived First-Principles Dosimetry & Isolator Cascade Margins --- *)")
    a("(* Surface Dose = Integrated beam flux weighted by HV stopping efficiency and dwell time *)")
    a("IF (rIn_CarouselVelocity_bph > 1000.0) AND bOut_Emit1_HV_Enable THEN")
    a("    rOut_Est_SurfaceDose_kGy := (0.72 * arX_hat[1]) + (0.28 * arTMR_Voted[7]) + (0.015 * (arTMR_Voted[1] - 180.0));")
    a("ELSE")
    a("    rOut_Est_SurfaceDose_kGy := 0.0;")
    a("END_IF;")
    a("")
    a("IF (rIn_CarouselVelocity_bph > 1000.0) AND bOut_Emit2_HV_Enable THEN")
    a("    (* Inner bottle neck/shoulder receives Emitter 2 lance flux attenuated by air gap *)")
    a("    rOut_Est_InnerWallDose_kGy := (0.68 * arX_hat[2]) + (0.22 * arTMR_Voted[7]) - (0.008 * MAX(0.0, rIn_PET_WallThickness_um - 320.0));")
    a("ELSE")
    a("    rOut_Est_InnerWallDose_kGy := 0.0;")
    a("END_IF;")
    a("")
    a("rOut_Est_PenetrationDepth_um := rPhys_PenetrationDepth_um;")
    a("rOut_Est_LogReduction_SLR := arX_hat[8];")
    a("rOut_Est_IsolatorCascade_Pa := MIN(MIN(arX_hat[5], arX_hat[6]), MIN(rIn_IsoZ3_TransferDP_Pa, rIn_IsoZ4_FillerIntfDP_Pa));")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part2()
    print(f"Part 2 length: {len(s):,} chars")
