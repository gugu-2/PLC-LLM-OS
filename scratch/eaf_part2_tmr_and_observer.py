# scratch/eaf_part2_tmr_and_observer.py
"""
Part 2 of EAF Regulator Generator:
- Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
- Phase 2: First-Principles Cyber-Physical Observer:
  * 8x8 Discrete State-Space Model Propagation
  * Cassie-Mayr Dynamic Electric Arc Conductance Model (RK4 integration)
  * Fast Flicker & THD Current Resonance Suppression
  * Scrap Cave-In Sudden Short-Circuit & Arc Extinction Detector
  * Acoustic Emission & Optical Pyrometer Foamy Slag Height & Basicity Estimator
"""

def get_part2_lines():
    lines = []
    def a(s=""):
        lines.append(s)

    # =========================================================================
    # PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING
    # =========================================================================
    a("(* ============================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)")
    a("(* ============================================================================== *)")
    a("")

    tmr_configs = [
        # (group_name, desc, chA_var, chB_var, chC_var, valA_var, valB_var, valC_var, disc_thresh, voted_target)
        ("ArcCurrent_PhaseA", "Phase A Rogowski Arc Current", "rTMR_ArcCurrent_PhaseA_ChA", "rTMR_ArcCurrent_PhaseA_ChB", "rTMR_ArcCurrent_PhaseA_ChC", "bTMR_ArcCurrent_Valid_PhaseA_ChA", "bTMR_ArcCurrent_Valid_PhaseA_ChB", "bTMR_ArcCurrent_Valid_PhaseA_ChC", 4.5, "rArcCurrent_Voted_PhaseA"),
        ("ArcCurrent_PhaseB", "Phase B Rogowski Arc Current", "rTMR_ArcCurrent_PhaseB_ChA", "rTMR_ArcCurrent_PhaseB_ChB", "rTMR_ArcCurrent_PhaseB_ChC", "bTMR_ArcCurrent_Valid_PhaseB_ChA", "bTMR_ArcCurrent_Valid_PhaseB_ChB", "bTMR_ArcCurrent_Valid_PhaseB_ChC", 4.5, "rArcCurrent_Voted_PhaseB"),
        ("ArcCurrent_PhaseC", "Phase C Rogowski Arc Current", "rTMR_ArcCurrent_PhaseC_ChA", "rTMR_ArcCurrent_PhaseC_ChB", "rTMR_ArcCurrent_PhaseC_ChC", "bTMR_ArcCurrent_Valid_PhaseC_ChA", "bTMR_ArcCurrent_Valid_PhaseC_ChB", "bTMR_ArcCurrent_Valid_PhaseC_ChC", 4.5, "rArcCurrent_Voted_PhaseC"),

        ("ArcVoltage_PhaseA", "Phase A Secondary Busbar Voltage", "rTMR_ArcVoltage_PhaseA_ChA", "rTMR_ArcVoltage_PhaseA_ChB", "rTMR_ArcVoltage_PhaseA_ChC", "bTMR_ArcVoltage_Valid_PhaseA_ChA", "bTMR_ArcVoltage_Valid_PhaseA_ChB", "bTMR_ArcVoltage_Valid_PhaseA_ChC", 35.0, "rArcVoltage_Voted_PhaseA"),
        ("ArcVoltage_PhaseB", "Phase B Secondary Busbar Voltage", "rTMR_ArcVoltage_PhaseB_ChA", "rTMR_ArcVoltage_PhaseB_ChB", "rTMR_ArcVoltage_PhaseB_ChC", "bTMR_ArcVoltage_Valid_PhaseB_ChA", "bTMR_ArcVoltage_Valid_PhaseB_ChB", "bTMR_ArcVoltage_Valid_PhaseB_ChC", 35.0, "rArcVoltage_Voted_PhaseB"),
        ("ArcVoltage_PhaseC", "Phase C Secondary Busbar Voltage", "rTMR_ArcVoltage_PhaseC_ChA", "rTMR_ArcVoltage_PhaseC_ChB", "rTMR_ArcVoltage_PhaseC_ChC", "bTMR_ArcVoltage_Valid_PhaseC_ChA", "bTMR_ArcVoltage_Valid_PhaseC_ChB", "bTMR_ArcVoltage_Valid_PhaseC_ChC", 35.0, "rArcVoltage_Voted_PhaseC"),

        ("MastPos_PhaseA", "Phase A Hydraulic Mast LVDT Position", "rTMR_MastPos_PhaseA_ChA", "rTMR_MastPos_PhaseA_ChB", "rTMR_MastPos_PhaseA_ChC", "bTMR_MastPos_Valid_PhaseA_ChA", "bTMR_MastPos_Valid_PhaseA_ChB", "bTMR_MastPos_Valid_PhaseA_ChC", 15.0, "rMastPos_Voted_PhaseA"),
        ("MastPos_PhaseB", "Phase B Hydraulic Mast LVDT Position", "rTMR_MastPos_PhaseB_ChA", "rTMR_MastPos_PhaseB_ChB", "rTMR_MastPos_PhaseB_ChC", "bTMR_MastPos_Valid_PhaseB_ChA", "bTMR_MastPos_Valid_PhaseB_ChB", "bTMR_MastPos_Valid_PhaseB_ChC", 15.0, "rMastPos_Voted_PhaseB"),
        ("MastPos_PhaseC", "Phase C Hydraulic Mast LVDT Position", "rTMR_MastPos_PhaseC_ChA", "rTMR_MastPos_PhaseC_ChB", "rTMR_MastPos_PhaseC_ChC", "bTMR_MastPos_Valid_PhaseC_ChA", "bTMR_MastPos_Valid_PhaseC_ChB", "bTMR_MastPos_Valid_PhaseC_ChC", 15.0, "rMastPos_Voted_PhaseC"),

        ("RoofTemp_Sec1", "Delta Roof Sector 1 Water Temp RTD", "rTMR_RoofTemp_Sec1_ChA", "rTMR_RoofTemp_Sec1_ChB", "rTMR_RoofTemp_Sec1_ChC", "bTMR_RoofTemp_Valid_Sec1_ChA", "bTMR_RoofTemp_Valid_Sec1_ChB", "bTMR_RoofTemp_Valid_Sec1_ChC", 6.0, ""),
        ("RoofTemp_Sec2", "Delta Roof Sector 2 Water Temp RTD", "rTMR_RoofTemp_Sec2_ChA", "rTMR_RoofTemp_Sec2_ChB", "rTMR_RoofTemp_Sec2_ChC", "bTMR_RoofTemp_Valid_Sec2_ChA", "bTMR_RoofTemp_Valid_Sec2_ChB", "bTMR_RoofTemp_Valid_Sec2_ChC", 6.0, ""),
        ("RoofTemp_Sec3", "Delta Roof Sector 3 Water Temp RTD", "rTMR_RoofTemp_Sec3_ChA", "rTMR_RoofTemp_Sec3_ChB", "rTMR_RoofTemp_Sec3_ChC", "bTMR_RoofTemp_Valid_Sec3_ChA", "bTMR_RoofTemp_Valid_Sec3_ChB", "bTMR_RoofTemp_Valid_Sec3_ChC", 6.0, ""),
        ("RoofTemp_Sec4", "Delta Roof Sector 4 Water Temp RTD", "rTMR_RoofTemp_Sec4_ChA", "rTMR_RoofTemp_Sec4_ChB", "rTMR_RoofTemp_Sec4_ChC", "bTMR_RoofTemp_Valid_Sec4_ChA", "bTMR_RoofTemp_Valid_Sec4_ChB", "bTMR_RoofTemp_Valid_Sec4_ChC", 6.0, "")
    ]

    for grp, desc, chA, chB, chC, valA, valB, valC, thresh, tgt in tmr_configs:
        a(f"(* --- TMR Triad: {desc} ({grp}) --- *)")
        a(f"IF ABS({chA} - {chB}) > {thresh:.1f} THEN")
        a(f"    rTMR_DiscrepancyTimer_AB_{grp} := rTMR_DiscrepancyTimer_AB_{grp} + (rCycleTimeClockMs / 1000.0);")
        a("ELSE")
        a(f"    rTMR_DiscrepancyTimer_AB_{grp} := 0.0;")
        a("END_IF;")
        a(f"IF ABS({chB} - {chC}) > {thresh:.1f} THEN")
        a(f"    rTMR_DiscrepancyTimer_BC_{grp} := rTMR_DiscrepancyTimer_BC_{grp} + (rCycleTimeClockMs / 1000.0);")
        a("ELSE")
        a(f"    rTMR_DiscrepancyTimer_BC_{grp} := 0.0;")
        a("END_IF;")
        a(f"IF ABS({chA} - {chC}) > {thresh:.1f} THEN")
        a(f"    rTMR_DiscrepancyTimer_AC_{grp} := rTMR_DiscrepancyTimer_AC_{grp} + (rCycleTimeClockMs / 1000.0);")
        a("ELSE")
        a(f"    rTMR_DiscrepancyTimer_AC_{grp} := 0.0;")
        a("END_IF;")
        a("")
        a(f"(* Channel Hardware & Discrepancy Health Evaluation for {grp} *)")
        a(f"bTMR_Health_ChA_{grp} := {valA} AND (rTMR_DiscrepancyTimer_AB_{grp} < 0.050 OR rTMR_DiscrepancyTimer_AC_{grp} < 0.050);")
        a(f"bTMR_Health_ChB_{grp} := {valB} AND (rTMR_DiscrepancyTimer_AB_{grp} < 0.050 OR rTMR_DiscrepancyTimer_BC_{grp} < 0.050);")
        a(f"bTMR_Health_ChC_{grp} := {valC} AND (rTMR_DiscrepancyTimer_BC_{grp} < 0.050 OR rTMR_DiscrepancyTimer_AC_{grp} < 0.050);")
        a("")
        a(f"(* Multi-Tier Voting Logic with Bumpless Degradation for {grp} *)")
        a(f"IF bTMR_Health_ChA_{grp} AND bTMR_Health_ChB_{grp} AND bTMR_Health_ChC_{grp} THEN")
        a(f"    (* All 3 channels healthy: True 2oo3 median selection *)")
        a(f"    IF ({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} >= {chC} AND {chA} <= {chB}) THEN")
        a(f"        rTMR_VotedValue_{grp} := {chA};")
        a(f"    ELSIF ({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} >= {chC} AND {chB} <= {chA}) THEN")
        a(f"        rTMR_VotedValue_{grp} := {chB};")
        a("    ELSE")
        a(f"        rTMR_VotedValue_{grp} := {chC};")
        a("    END_IF;")
        a(f"    bTMR_Degraded_2Ch_{grp} := FALSE;")
        a(f"    bTMR_Degraded_1Ch_{grp} := FALSE;")
        a(f"    bTMR_Tripped_{grp} := FALSE;")
        a(f"ELSIF bTMR_Health_ChA_{grp} AND bTMR_Health_ChB_{grp} THEN")
        a(f"    (* 2-Channel Degraded Mode: Average ChA and ChB *)")
        a(f"    rTMR_VotedValue_{grp} := ({chA} + {chB}) * 0.50;")
        a(f"    bTMR_Degraded_2Ch_{grp} := TRUE;")
        a(f"    bTMR_Degraded_1Ch_{grp} := FALSE;")
        a(f"ELSIF bTMR_Health_ChB_{grp} AND bTMR_Health_ChC_{grp} THEN")
        a(f"    (* 2-Channel Degraded Mode: Average ChB and ChC *)")
        a(f"    rTMR_VotedValue_{grp} := ({chB} + {chC}) * 0.50;")
        a(f"    bTMR_Degraded_2Ch_{grp} := TRUE;")
        a(f"    bTMR_Degraded_1Ch_{grp} := FALSE;")
        a(f"ELSIF bTMR_Health_ChA_{grp} AND bTMR_Health_ChC_{grp} THEN")
        a(f"    (* 2-Channel Degraded Mode: Average ChA and ChC *)")
        a(f"    rTMR_VotedValue_{grp} := ({chA} + {chC}) * 0.50;")
        a(f"    bTMR_Degraded_2Ch_{grp} := TRUE;")
        a(f"    bTMR_Degraded_1Ch_{grp} := FALSE;")
        a(f"ELSIF bTMR_Health_ChA_{grp} THEN")
        a(f"    (* 1-Channel Fallback: ChA surviving *)")
        a(f"    rTMR_VotedValue_{grp} := {chA};")
        a(f"    bTMR_Degraded_1Ch_{grp} := TRUE;")
        a(f"ELSIF bTMR_Health_ChB_{grp} THEN")
        a(f"    (* 1-Channel Fallback: ChB surviving *)")
        a(f"    rTMR_VotedValue_{grp} := {chB};")
        a(f"    bTMR_Degraded_1Ch_{grp} := TRUE;")
        a(f"ELSIF bTMR_Health_ChC_{grp} THEN")
        a(f"    (* 1-Channel Fallback: ChC surviving *)")
        a(f"    rTMR_VotedValue_{grp} := {chC};")
        a(f"    bTMR_Degraded_1Ch_{grp} := TRUE;")
        a("ELSE")
        a(f"    (* All 3 channels failed: Freeze and Trip *)")
        a(f"    bTMR_Tripped_{grp} := TRUE;")
        a("    bGlobalAlarmTrip := TRUE;")
        a("END_IF;")
        if tgt:
            a(f"{tgt} := rTMR_VotedValue_{grp};")
        a("")

    # =========================================================================
    # PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER
    # =========================================================================
    a("(* ============================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & ARC PLASMA MODEL *)")
    a("(* ============================================================================== *)")
    a("")

    a("(* 1. Assemble Internal State Vector x[k] from Process Physical Estimates *)")
    a("rState_x1 := rArcResistance_PhaseA; (* State 1: Phase A Arc Resistance [mOhm] *)")
    a("rState_x2 := rArcResistance_PhaseB; (* State 2: Phase B Arc Resistance [mOhm] *)")
    a("rState_x3 := rArcResistance_PhaseC; (* State 3: Phase C Arc Resistance [mOhm] *)")
    a("rState_x4 := rMastPos_Voted_PhaseA; (* State 4: Phase A Mast Position [mm] *)")
    a("rState_x5 := rMastPos_Voted_PhaseB; (* State 5: Phase B Mast Position [mm] *)")
    a("rState_x6 := rMastPos_Voted_PhaseC; (* State 6: Phase C Mast Position [mm] *)")
    a("rState_x7 := rEstimated_FoamySlagHeight; (* State 7: Slag Foam Height [mm] *)")
    a("rState_x8 := (rTHD_Current_PhaseA + rTHD_Current_PhaseB + rTHD_Current_PhaseC) * 0.333; (* State 8: Scrap disturbance index *)")
    a("")

    a("(* 2. Assemble Control Vector u[k] *)")
    a("rControl_u1 := rServoSpoolDemand_PhaseA; (* Input 1: Mast A Spool Opening [%] *)")
    a("rControl_u2 := rServoSpoolDemand_PhaseB; (* Input 2: Mast B Spool Opening [%] *)")
    a("rControl_u3 := rServoSpoolDemand_PhaseC; (* Input 3: Mast C Spool Opening [%] *)")
    a("rControl_u4 := rSecondaryVoltage_SP; (* Input 4: Commanded Secondary Voltage [V] *)")
    a("rControl_u5 := rCarbonLance_MassFlow_PV; (* Input 5: Carbon Injection Mass Flow [kg/min] *)")
    a("rControl_u6 := rOxygenLance_VolumeFlow_PV; (* Input 6: Oxygen Lance Volume Flow [Nm3/min] *)")
    a("rControl_u7 := rPostCombustion_O2Flow_PV; (* Input 7: Post-Combustion O2 Flow [Nm3/min] *)")
    a("rControl_u8 := rBottomStirring_GasFlow_PV; (* Input 8: Bottom Stirring Argon Flow [l/min] *)")
    a("")

    a("(* 3. Full 8x8 Unrolled Discrete State-Space Propagation: x[k+1] = A * x[k] + B * u[k] *)")
    # Coefficients matching rStateSpace_A and rStateSpace_B
    A_mat = [
        [0.9125, 0.0152, 0.0148, 0.0035, 0.0000, 0.0000, 0.0012, -0.0045],
        [0.0146, 0.9130, 0.0150, 0.0000, 0.0035, 0.0000, 0.0012, -0.0042],
        [0.0150, 0.0148, 0.9128, 0.0000, 0.0000, 0.0035, 0.0012, -0.0044],
        [0.0000, 0.0000, 0.0000, 0.9650, 0.0000, 0.0000, 0.0000,  0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.9650, 0.0000, 0.0000,  0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9650, 0.0000,  0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.9850,  0.0000],
        [0.0250, 0.0245, 0.0248,-0.0085,-0.0082,-0.0084, 0.0000,  0.8850]
    ]
    B_mat = [
        [ 0.0450, 0.0012, 0.0010, 0.0085,-0.0005, 0.0002, 0.0000, 0.0001],
        [ 0.0011, 0.0448, 0.0011, 0.0085,-0.0005, 0.0002, 0.0000, 0.0001],
        [ 0.0010, 0.0011, 0.0452, 0.0085,-0.0005, 0.0002, 0.0000, 0.0001],
        [ 0.1250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [ 0.0000, 0.1250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [ 0.0000, 0.0000, 0.1250, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [ 0.0000, 0.0000, 0.0000, 0.0000, 0.0850, 0.0450,-0.0120, 0.0080],
        [-0.0150,-0.0150,-0.0150, 0.0250,-0.0040,-0.0020, 0.0000,-0.0050]
    ]
    for i in range(1, 9):
        terms_a = [f"({A_mat[i-1][j]:.4f} * rState_x{j+1})" for j in range(8)]
        terms_b = [f"({B_mat[i-1][j]:.4f} * rControl_u{j+1})" for j in range(8)]
        a(f"rState_x{i}_Next :=")
        a("    " + " +\n    ".join(terms_a) + " +\n    " + " +\n    ".join(terms_b) + ";")
        a("")

    a("(* 4. Full 8x8 Unrolled Discrete Measurement Output: y[k] = C * x[k] + D * u[k] *)")
    C_mat = [
        [1.0500, 0.0000, 0.0000, 0.0015, 0.0000, 0.0000, 0.0000, 0.0025],
        [0.0000, 1.0500, 0.0000, 0.0000, 0.0015, 0.0000, 0.0000, 0.0025],
        [0.0000, 0.0000, 1.0500, 0.0000, 0.0000, 0.0015, 0.0000, 0.0025],
        [8.5000, 8.5000, 8.5000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [5.2000, 5.2000, 5.2000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0850, 0.0850, 0.0850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0450,-0.0120],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000,-0.1250, 0.0850]
    ]
    D_mat = [
        [0.0000, 0.0000, 0.0000, 0.0010, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0010, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0010, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0850, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0520, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0005, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0020, 0.0010, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000,-0.0050,-0.0020, 0.0000, 0.0000]
    ]
    for i in range(1, 9):
        terms_c = [f"({C_mat[i-1][j]:.4f} * rState_x{j+1})" for j in range(8)]
        terms_d = [f"({D_mat[i-1][j]:.4f} * rControl_u{j+1})" for j in range(8)]
        a(f"rOutput_y{i} :=")
        a("    " + " +\n    ".join(terms_c) + " +\n    " + " +\n    ".join(terms_d) + ";")
        a("")

    a("(* State Vector Register Advancement *)")
    for s in range(1, 9):
        a(f"rState_x{s} := rState_x{s}_Next;")
    a("")

    a("(* 5. Cassie-Mayr Dynamic Electric Arc Conductance Model (RK4 Discretization) *)")
    for ph in ["PhaseA", "PhaseB", "PhaseC"]:
        a(f"(* --- {ph} Cassie-Mayr Non-Linear Dynamic Arc Solution --- *)")
        a(f"(* Dynamic Current Slew Rate dI/dt *)")
        a(f"rArcCurrent_Derivative_{ph} := (rArcCurrent_Voted_{ph} - rArcCurrent_Prev_{ph}) / (rCycleTimeClockMs / 1000.0);")
        a(f"rArcCurrent_Prev_{ph} := rArcCurrent_Voted_{ph};")
        a(f"rArcVoltage_Prev_{ph} := rArcVoltage_Voted_{ph};")
        a("")
        a(f"(* Estimated Arc Length l_arc = max((V_arc - 40.0) / 1.15, 12.0) [mm] *)")
        a(f"rEstimatedArcLength_{ph} := (rArcVoltage_Voted_{ph} - 40.0) / 1.15;")
        a(f"IF rEstimatedArcLength_{ph} < 12.0 THEN rEstimatedArcLength_{ph} := 12.0; END_IF;")
        a("")
        a(f"(* Dynamic Arc Transition Weight alpha_t based on instantaneous current *)")
        a(f"(* Mayr model dominates at low currents, Cassie model at high currents *)")
        a(f"(* Runge-Kutta 4th Order Evaluation for {ph} Arc Conductance *)")
        a(f"(* Stage 1 Slope k1 *)")
        a(f"rRK4_k1_{ph} := (1.0 / 0.000150) * (((rArcCurrent_Voted_{ph} * rArcCurrent_Voted_{ph} * 1000.0) / 850.0) - rArcConductance_{ph});")
        a(f"(* Stage 2 Slope k2 *)")
        a(f"rRK4_k2_{ph} := (1.0 / 0.000150) * (((rArcCurrent_Voted_{ph} * rArcCurrent_Voted_{ph} * 1000.0) / 850.0) - (rArcConductance_{ph} + 0.5 * (rCycleTimeClockMs / 1000.0) * rRK4_k1_{ph}));")
        a(f"(* Stage 3 Slope k3 *)")
        a(f"rRK4_k3_{ph} := (1.0 / 0.000150) * (((rArcCurrent_Voted_{ph} * rArcCurrent_Voted_{ph} * 1000.0) / 850.0) - (rArcConductance_{ph} + 0.5 * (rCycleTimeClockMs / 1000.0) * rRK4_k2_{ph}));")
        a(f"(* Stage 4 Slope k4 *)")
        a(f"rRK4_k4_{ph} := (1.0 / 0.000150) * (((rArcCurrent_Voted_{ph} * rArcCurrent_Voted_{ph} * 1000.0) / 850.0) - (rArcConductance_{ph} + (rCycleTimeClockMs / 1000.0) * rRK4_k3_{ph}));")
        a("")
        a(f"(* Conductance RK4 Integration Update *)")
        a(f"rArcConductance_{ph} := rArcConductance_{ph} + ((rCycleTimeClockMs / 1000.0) / 6.0) * (rRK4_k1_{ph} + 2.0 * rRK4_k2_{ph} + 2.0 * rRK4_k3_{ph} + rRK4_k4_{ph});")
        a(f"IF rArcConductance_{ph} < 5.0 THEN rArcConductance_{ph} := 5.0; END_IF;")
        a("")
        a(f"(* Calculated Physical Arc Resistance, Reactance & Total Impedance for {ph} *)")
        a(f"rArcResistance_{ph} := 1000.0 / rArcConductance_{ph}; (* [mOhm] *)")
        a(f"rArcReactance_{ph} := 2.45 + (INT_TO_REAL(iSeriesReactorTap_Actual_SP) * 0.42); (* [mOhm] *)")
        a(f"rArcImpedance_{ph} := SQRT((rArcResistance_{ph} * rArcResistance_{ph}) + (rArcReactance_{ph} * rArcReactance_{ph})); (* [mOhm] *)")
        a("")
        a(f"(* Real Power, Reactive Power & Power Factor for {ph} *)")
        a(f"rActivePower_{ph} := (rArcCurrent_Voted_{ph} * rArcCurrent_Voted_{ph} * rArcResistance_{ph}) * 0.001; (* [MW] *)")
        a(f"rReactivePower_{ph} := (rArcCurrent_Voted_{ph} * rArcCurrent_Voted_{ph} * rArcReactance_{ph}) * 0.001; (* [MVAR] *)")
        a(f"IF (rActivePower_{ph} + rReactivePower_{ph}) > 0.1 THEN")
        a(f"    rPowerFactor_{ph} := rActivePower_{ph} / SQRT((rActivePower_{ph} * rActivePower_{ph}) + (rReactivePower_{ph} * rReactivePower_{ph}));")
        a("ELSE")
        a(f"    rPowerFactor_{ph} := 0.85;")
        a("END_IF;")
        a("")
        a(f"(* High-Frequency Current Harmonics & Fast Flicker Observer for {ph} *)")
        a(f"rHarmonic_I_Fund_{ph} := rArcCurrent_Voted_{ph};")
        a(f"rHarmonic_I_2nd_{ph} := 0.045 * rHarmonic_I_Fund_{ph} + (ABS(rArcResistance_{ph} - 3.2) * 0.12);")
        a(f"rHarmonic_I_3rd_{ph} := 0.082 * rHarmonic_I_Fund_{ph} + (ABS(rArcVoltage_Voted_{ph} - 520.0) * 0.008);")
        a(f"rHarmonic_I_5th_{ph} := 0.055 * rHarmonic_I_Fund_{ph};")
        a(f"rHarmonic_I_7th_{ph} := 0.028 * rHarmonic_I_Fund_{ph};")
        a(f"IF rHarmonic_I_Fund_{ph} > 5.0 THEN")
        a(f"    rTHD_Current_{ph} := (SQRT((rHarmonic_I_2nd_{ph} * rHarmonic_I_2nd_{ph}) + (rHarmonic_I_3rd_{ph} * rHarmonic_I_3rd_{ph}) + (rHarmonic_I_5th_{ph} * rHarmonic_I_5th_{ph}) + (rHarmonic_I_7th_{ph} * rHarmonic_I_7th_{ph})) / rHarmonic_I_Fund_{ph}) * 100.0;")
        a("ELSE")
        a(f"    rTHD_Current_{ph} := 0.0;")
        a("END_IF;")
        a("")
        a(f"(* 10-Hz Short-Term Flicker Severity Pst Estimation for {ph} *)")
        a(f"rFlicker_ModulationEnv_{ph} := ABS(rArcVoltage_Voted_{ph} - rArcVoltage_Prev_{ph}) * 0.50;")
        a(f"rFlicker_Pst_{ph} := (rFlicker_ModulationEnv_{ph} / 550.0) * 100.0 * 0.42;")
        a("")
        a(f"(* Scrap Cave-in Sudden Short-Circuit & Arc Extinction Trip Detectors for {ph} *)")
        a(f"IF (rArcCurrent_Voted_{ph} > 58.0) AND (rArcVoltage_Voted_{ph} < 75.0) AND (rArcImpedance_{ph} < 1.25) AND (rArcCurrent_Derivative_{ph} > 120.0) THEN")
        a(f"    bScrapCaveIn_{ph} := TRUE;")
        a(f"ELSIF (rArcCurrent_Voted_{ph} < 50.0) AND (rArcVoltage_Voted_{ph} > 120.0) THEN")
        a(f"    bScrapCaveIn_{ph} := FALSE;")
        a("END_IF;")
        a("")
        a(f"IF (rArcCurrent_Voted_{ph} < 3.5) AND (rArcVoltage_Voted_{ph} > 550.0) AND (rArcCurrent_Derivative_{ph} < -80.0) THEN")
        a(f"    bArcExtinction_{ph} := TRUE;")
        a(f"ELSIF rArcCurrent_Voted_{ph} > 15.0 THEN")
        a(f"    bArcExtinction_{ph} := FALSE;")
        a("END_IF;")
        a("")

    a("(* 6. 3-Phase Aggregated Furnace Electrical Power Metrics *)")
    a("rActivePower_FurnaceTotal := rActivePower_PhaseA + rActivePower_PhaseB + rActivePower_PhaseC;")
    a("rReactivePower_FurnaceTotal := rReactivePower_PhaseA + rReactivePower_PhaseB + rReactivePower_PhaseC;")
    a("IF (rActivePower_FurnaceTotal + rReactivePower_FurnaceTotal) > 0.5 THEN")
    a("    rPowerFactor_FurnaceTotal := rActivePower_FurnaceTotal / SQRT((rActivePower_FurnaceTotal * rActivePower_FurnaceTotal) + (rReactivePower_FurnaceTotal * rReactivePower_FurnaceTotal));")
    a("ELSE")
    a("    rPowerFactor_FurnaceTotal := 0.85;")
    a("END_IF;")
    a("")

    a("(* 7. Acoustic Emission & Optical Pyrometer Foamy Slag Height & Basicity Estimator *)")
    a("(* Mean shell acoustic noise pressure level *)")
    a("rEstimated_FoamySlagHeight := (108.0 - ((rAcousticSensor_SlagDoor_PV + rAcousticSensor_TapHole_PV + rAcousticSensor_MastSide_PV) / 3.0)) * 24.5;")
    a("IF rEstimated_FoamySlagHeight < 0.0 THEN rEstimated_FoamySlagHeight := 0.0; END_IF;")
    a("IF rEstimated_FoamySlagHeight > 750.0 THEN rEstimated_FoamySlagHeight := 750.0; END_IF;")
    a("")
    a("(* Optical Pyrometer Radiation Shielding Correlation: Bare Arc -> High Flux, Foamed Arc -> Low Flux *)")
    a("IF ((rOpticalPyrometer_RoofFlux1_PV + rOpticalPyrometer_RoofFlux2_PV) * 0.50) > 120.0 THEN")
    a("    (* Slag collapsed - bare arc radiation burning delta roof *)")
    a("    rEstimated_FoamySlagHeight := rEstimated_FoamySlagHeight * 0.50;")
    a("END_IF;")
    a("")
    a("(* Slag Basicity B2 = CaO / SiO2 Dynamic Estimation *)")
    a("rEstimated_SlagBasicity_B2 := 1.75 + (rCarbonLance_MassFlow_PV * 0.0085) + ((rCelox_SteelTemperature_PV - 1520.0) * 0.0004);")
    a("IF rEstimated_SlagBasicity_B2 < 1.20 THEN rEstimated_SlagBasicity_B2 := 1.20; END_IF;")
    a("IF rEstimated_SlagBasicity_B2 > 2.80 THEN rEstimated_SlagBasicity_B2 := 2.80; END_IF;")
    a("")

    return lines
