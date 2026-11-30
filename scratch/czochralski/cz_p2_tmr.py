"""
scratch/czochralski/cz_p2_tmr.py
Generates Phase 1 & 2 logic: Cold Start Initialization & Multi-Channel 2oo3 TMR Voting.
Covers 7 sensor triads:
  1. Melt Surface Optical Two-Color Pyrometers
  2. Graphite Heater Top Zone Thermocouples
  3. Graphite Heater Mid Core Zone Thermocouples
  4. Graphite Heater Bottom Zone Thermocouples
  5. Vacuum Capacitance Diaphragm Gauges
  6. Seed Pull Lift Linear Optical Encoders
  7. Crucible Weighing Beam Load Cells
"""

def generate_phase2_tmr() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 1: COLD START INITIALIZATION & SYSTEM MATRICES PARAMETERIZATION")
    lines.append("=========================================================================================")
    lines.append("*)")
    lines.append("IF NOT bFirstScanInitialized THEN")
    lines.append("    (* Initialize Discrete State-Space Model Matrices (A 8x8, B 8x4, C 8x8, D 8x4) *)")
    lines.append("    (* Silicon physical growth model linearized around 12-inch (300 mm) pulling operating point *)")
    
    a_diag = [0.9982, 0.9850, 0.9720, 0.9940, 0.9910, 0.9995, 0.9970, 0.9890]
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                val = a_diag[r - 1]
            elif r == 1 and c == 2:
                val = -0.0125
            elif r == 1 and c == 3:
                val = 0.0450
            elif r == 1 and c == 4:
                val = -0.0380
            elif r == 3 and c == 2:
                val = 0.0085
            elif r == 3 and c == 4:
                val = -0.0055
            elif r == 4 and c == 8:
                val = 0.0120
            elif r == 5 and c == 2:
                val = -0.0180
            elif r == 5 and c == 4:
                val = -0.0240
            elif r == 6 and c == 2:
                val = 0.0062
            elif r == 7 and c == 8:
                val = -0.0150
            else:
                val = 0.0000
            lines.append(f"    rA_{r}_{c} := {val:.4f};")
            
    for r in range(1, 9):
        for c in range(1, 5):
            val = 0.0000
            if r == 4 and c == 1:
                val = 0.0450
            elif r == 1 and c == 2:
                val = -0.0280
            elif r == 2 and c == 2:
                val = 0.1500
            elif r == 6 and c == 3:
                val = 0.0850
            elif r == 8 and c == 4:
                val = 0.0650
            elif r == 7 and c == 4:
                val = -0.0320
            lines.append(f"    rB_{r}_{c} := {val:.4f};")

    for r in range(1, 9):
        for c in range(1, 9):
            val = 1.0000 if r == c else 0.0000
            lines.append(f"    rC_{r}_{c} := {val:.4f};")

    for r in range(1, 9):
        for c in range(1, 5):
            lines.append(f"    rD_{r}_{c} := 0.0000;")

    l_diag = [0.1250, 0.0950, 0.0820, 0.1100, 0.0750, 0.0500, 0.0400, 0.0600]
    for r in range(1, 9):
        for c in range(1, 9):
            val = l_diag[r - 1] if r == c else 0.0000
            lines.append(f"    rL_Gain_{r}_{c} := {val:.4f};")

    q_weights = [150.0, 10.0, 45.0, 85.0, 20.0, 5.0, 15.0, 8.0]
    p_weights = [300.0, 20.0, 90.0, 170.0, 40.0, 10.0, 30.0, 16.0]
    r_weights = [0.080, 0.150, 0.120, 0.050]
    rdelta_weights = [0.250, 0.450, 0.350, 0.100]
    
    for s in range(1, 9):
        lines.append(f"    rMPC_Q_Diag_{s} := {q_weights[s - 1]:.3f};")
        lines.append(f"    rMPC_P_Diag_{s} := {p_weights[s - 1]:.3f};")
    for u in range(1, 5):
        lines.append(f"    rMPC_R_Diag_{u} := {r_weights[u - 1]:.3f};")
        lines.append(f"    rMPC_RDelta_Diag_{u} := {rdelta_weights[u - 1]:.3f};")

    lines.append("    (* Initialize ISA-18.2 Process Alarm Trip Points *)")
    lines.append("    rAlarm_MeltTempRunaway_HH_Limit := 1550.0;    (* Critical thermal trip [deg C] *)")
    lines.append("    rAlarm_MeltTempRunaway_H_Limit  := 1520.0;    (* High temperature advisory [deg C] *)")
    lines.append("    rAlarm_MeltTempRunaway_Deadband := 5.0;       (* Clearing deadband [deg C] *)")
    lines.append("    rAlarm_MeltTempFreeze_L_Limit   := 1420.0;    (* Low temperature advisory [deg C] *)")
    lines.append("    rAlarm_MeltTempFreeze_LL_Limit  := 1414.5;    (* Meniscus freeze-up trip [deg C] *)")
    lines.append("    rAlarm_MeltTempFreeze_Deadband  := 3.0;       (* Clearing deadband [deg C] *)")
    lines.append("    rAlarm_ChamberVacuumLoss_HH_Limit := 25.0;    (* Gross vacuum breach [mbar] *)")
    lines.append("    rAlarm_ChamberVacuumLoss_H_Limit  := 1.0;     (* Crystal pulling vacuum loss [mbar] *)")
    lines.append("    rAlarm_ChamberVacuumLoss_Deadband := 0.1;     (* Vacuum clearing deadband [mbar] *)")
    lines.append("    rAlarm_DiameterHighDev_HH_Limit := 2.5;       (* Ingot bulge diameter HH [mm] *)")
    lines.append("    rAlarm_DiameterHighDev_H_Limit  := 0.8;       (* Ingot bulge diameter H [mm] *)")
    lines.append("    rAlarm_DiameterLowDev_L_Limit   := -0.8;      (* Ingot necking diameter L [mm] *)")
    lines.append("    rAlarm_DiameterLowDev_LL_Limit  := -2.5;      (* Ingot necking diameter LL [mm] *)")
    lines.append("    rAlarm_DiameterHighDev_Deadband := 0.2;       (* Ingot diameter deadband [mm] *)")
    lines.append("    rAlarm_CoolingFlowLoss_L_Limit  := 450.0;     (* Low water flow advisory [L/min] *)")
    lines.append("    rAlarm_CoolingFlowLoss_LL_Limit := 380.0;     (* Critical cooling loss trip [L/min] *)")
    lines.append("    rAlarm_CoolingFlowLoss_Deadband := 15.0;      (* Water flow deadband [L/min] *)")
    lines.append("    rAlarm_SeedDriveTorqueOver_H_Limit  := 85.0;  (* Warning seed torque [%] *)")
    lines.append("    rAlarm_SeedDriveTorqueOver_HH_Limit := 98.0;  (* Seed drive overload trip [%] *)")
    lines.append("    rAlarm_SeedDriveTorqueOver_Deadband := 5.0;   (* Torque deadband [%] *)")
    lines.append("    rAlarm_StructureLossDislocation_H_Limit := 50.0; (* Dislocation ripple alert [%] *)")
    lines.append("    rAlarm_StructureLossDislocation_HH_Limit:= 80.0; (* Loss of single crystal structure trip [%] *)")
    lines.append("    rAlarm_StructureLossDislocation_Deadband:= 10.0; (* Structure deadband [%] *)")

    lines.append("    rX_State_1 := 300.0;    (* Initial diameter [mm] *)")
    lines.append("    rX_State_2 := 85.0;     (* Initial pull velocity [mm/h] *)")
    lines.append("    rX_State_3 := 6.5;      (* Initial meniscus height [mm] *)")
    lines.append("    rX_State_4 := 1425.0;   (* Initial melt bulk temp [deg C] *)")
    lines.append("    rX_State_5 := 32.0;     (* Initial axial thermal gradient Gs [K/mm] *)")
    lines.append("    rX_State_6 := 0.0;      (* Initial crucible drop [mm] *)")
    lines.append("    rX_State_7 := 18.5;     (* Initial interstitial oxygen [ppma] *)")
    lines.append("    rX_State_8 := 0.85;     (* Initial magnetic damping factor [-] *)")
    
    for i in range(1, 9):
        lines.append(f"    rX_Hat_{i} := rX_State_{i};")
        lines.append(f"    rX_Pred_{i} := rX_State_{i};")

    lines.append("    bFirstScanInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    
    # =========================================================================
    # PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING (7 TRIADS)
    # =========================================================================
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS FAILOVER")
    lines.append("=========================================================================================")
    lines.append("*)")
    
    # Helper for generic triad generation
    def build_triad(tag, chA, chB, chC, faultA, faultB, faultC, max_dev, slew, pt_time, desc, unit, out_var):
        t_lines = []
        t_lines.append(f"(* --- 2oo3 TRIAD: {desc} [{unit}] --- *)")
        t_lines.append(f"r{tag}_MaxDevAllowed := {max_dev:.2f};")
        t_lines.append(f"r{tag}_SlewLimit := {slew:.2f};")
        t_lines.append(f"r{tag}_DevAB := ABS({chA} - {chB});")
        t_lines.append(f"r{tag}_DevBC := ABS({chB} - {chC});")
        t_lines.append(f"r{tag}_DevCA := ABS({chC} - {chA});")
        t_lines.append("")
        t_lines.append(f"t{tag}_DiscrepancyTimerAB(IN := (r{tag}_DevAB > r{tag}_MaxDevAllowed) OR {faultA} OR {faultB}, PT := {pt_time});")
        t_lines.append(f"t{tag}_DiscrepancyTimerBC(IN := (r{tag}_DevBC > r{tag}_MaxDevAllowed) OR {faultB} OR {faultC}, PT := {pt_time});")
        t_lines.append(f"t{tag}_DiscrepancyTimerCA(IN := (r{tag}_DevCA > r{tag}_MaxDevAllowed) OR {faultC} OR {faultA}, PT := {pt_time});")
        t_lines.append("")
        t_lines.append(f"b{tag}_ChA_Healthy := (NOT {faultA}) AND NOT (t{tag}_DiscrepancyTimerAB.Q AND t{tag}_DiscrepancyTimerCA.Q);")
        t_lines.append(f"b{tag}_ChB_Healthy := (NOT {faultB}) AND NOT (t{tag}_DiscrepancyTimerAB.Q AND t{tag}_DiscrepancyTimerBC.Q);")
        t_lines.append(f"b{tag}_ChC_Healthy := (NOT {faultC}) AND NOT (t{tag}_DiscrepancyTimerBC.Q AND t{tag}_DiscrepancyTimerCA.Q);")
        t_lines.append("")
        t_lines.append(f"i{tag}_HealthyChannelCount := 0;")
        t_lines.append(f"IF b{tag}_ChA_Healthy THEN i{tag}_HealthyChannelCount := i{tag}_HealthyChannelCount + 1; END_IF;")
        t_lines.append(f"IF b{tag}_ChB_Healthy THEN i{tag}_HealthyChannelCount := i{tag}_HealthyChannelCount + 1; END_IF;")
        t_lines.append(f"IF b{tag}_ChC_Healthy THEN i{tag}_HealthyChannelCount := i{tag}_HealthyChannelCount + 1; END_IF;")
        t_lines.append("")
        t_lines.append(f"IF i{tag}_HealthyChannelCount = 3 THEN")
        t_lines.append(f"    IF ({chA} >= {chB} AND {chA} <= {chC}) OR ({chA} >= {chC} AND {chA} <= {chB}) THEN")
        t_lines.append(f"        rTempCalcVar1 := {chA};")
        t_lines.append(f"    ELSIF ({chB} >= {chA} AND {chB} <= {chC}) OR ({chB} >= {chC} AND {chB} <= {chA}) THEN")
        t_lines.append(f"        rTempCalcVar1 := {chB};")
        t_lines.append(f"    ELSE")
        t_lines.append(f"        rTempCalcVar1 := {chC};")
        t_lines.append(f"    END_IF;")
        t_lines.append(f"    b{tag}_DegradedOperation := FALSE;")
        t_lines.append(f"    b{tag}_CompleteFailure := FALSE;")
        t_lines.append(f"ELSIF i{tag}_HealthyChannelCount = 2 THEN")
        t_lines.append(f"    IF b{tag}_ChA_Healthy AND b{tag}_ChB_Healthy THEN")
        t_lines.append(f"        rTempCalcVar1 := ({chA} + {chB}) * 0.5;")
        t_lines.append(f"    ELSIF b{tag}_ChB_Healthy AND b{tag}_ChC_Healthy THEN")
        t_lines.append(f"        rTempCalcVar1 := ({chB} + {chC}) * 0.5;")
        t_lines.append(f"    ELSE")
        t_lines.append(f"        rTempCalcVar1 := ({chA} + {chC}) * 0.5;")
        t_lines.append(f"    END_IF;")
        t_lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        t_lines.append(f"    b{tag}_CompleteFailure := FALSE;")
        t_lines.append(f"ELSIF i{tag}_HealthyChannelCount = 1 THEN")
        t_lines.append(f"    IF b{tag}_ChA_Healthy THEN")
        t_lines.append(f"        rTempCalcVar1 := {chA};")
        t_lines.append(f"    ELSIF b{tag}_ChB_Healthy THEN")
        t_lines.append(f"        rTempCalcVar1 := {chB};")
        t_lines.append(f"    ELSE")
        t_lines.append(f"        rTempCalcVar1 := {chC};")
        t_lines.append(f"    END_IF;")
        t_lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        t_lines.append(f"    b{tag}_CompleteFailure := FALSE;")
        t_lines.append(f"ELSE")
        t_lines.append(f"    rTempCalcVar1 := r{tag}_PrevOutput;")
        t_lines.append(f"    b{tag}_DegradedOperation := TRUE;")
        t_lines.append(f"    b{tag}_CompleteFailure := TRUE;")
        t_lines.append(f"END_IF;")
        t_lines.append("")
        t_lines.append(f"IF (rTempCalcVar1 - r{tag}_PrevOutput) > r{tag}_SlewLimit THEN")
        t_lines.append(f"    r{tag}_VotedOutput := r{tag}_PrevOutput + r{tag}_SlewLimit;")
        t_lines.append(f"ELSIF (rTempCalcVar1 - r{tag}_PrevOutput) < -r{tag}_SlewLimit THEN")
        t_lines.append(f"    r{tag}_VotedOutput := r{tag}_PrevOutput - r{tag}_SlewLimit;")
        t_lines.append(f"ELSE")
        t_lines.append(f"    r{tag}_VotedOutput := rTempCalcVar1;")
        t_lines.append(f"END_IF;")
        t_lines.append(f"r{tag}_PrevOutput := r{tag}_VotedOutput;")
        t_lines.append(f"{out_var} := r{tag}_VotedOutput;")
        t_lines.append("")
        return t_lines

    # 1. Pyrometer
    lines.extend(build_triad(
        "Pyrometer", "rPyrometerMeltTemp_ChA", "rPyrometerMeltTemp_ChB", "rPyrometerMeltTemp_ChC",
        "bPyrometerOpticalFault_ChA", "bPyrometerOpticalFault_ChB", "bPyrometerOpticalFault_ChC",
        15.0, 5.0, "T#500MS", "Melt Surface Two-Color Optical Pyrometers", "deg C", "rVotedMeltSurfaceTemp_C"
    ))

    # 2. Heater Top Zone TC
    lines.extend(build_triad(
        "HeaterTCTop", "rHeaterTempTop_ChA", "rHeaterTempTop_ChB", "rHeaterTempTop_ChC",
        "bHeaterTopTcBurnout_ChA", "bHeaterTopTcBurnout_ChB", "bHeaterTopTcBurnout_ChC",
        30.0, 10.0, "T#1000MS", "Graphite Heater Top Zone Thermocouples Type B", "deg C", "rVotedHeaterTempTop_C"
    ))

    # 3. Heater Mid Core TC
    lines.extend(build_triad(
        "HeaterTC", "rHeaterTempMid_ChA", "rHeaterTempMid_ChB", "rHeaterTempMid_ChC",
        "bHeaterTcBurnout_ChA", "bHeaterTcBurnout_ChB", "bHeaterTcBurnout_ChC",
        25.0, 10.0, "T#1000MS", "Graphite Heater Core Middle Zone Thermocouples Type B", "deg C", "rVotedHeaterTemp_C"
    ))

    # 4. Heater Bottom Zone TC
    lines.extend(build_triad(
        "HeaterTCBot", "rHeaterTempBot_ChA", "rHeaterTempBot_ChB", "rHeaterTempBot_ChC",
        "bHeaterBotTcBurnout_ChA", "bHeaterBotTcBurnout_ChB", "bHeaterBotTcBurnout_ChC",
        30.0, 10.0, "T#1000MS", "Graphite Heater Bottom Zone Thermocouples Type B", "deg C", "rVotedHeaterTempBot_C"
    ))

    # 5. Vacuum Diaphragm Gauge
    lines.extend(build_triad(
        "Vacuum", "rChamberVacuum_ChA", "rChamberVacuum_ChB", "rChamberVacuum_ChC",
        "(NOT bVacuumGaugeHealthy_ChA)", "(NOT bVacuumGaugeHealthy_ChB)", "(NOT bVacuumGaugeHealthy_ChC)",
        0.25, 0.50, "T#500MS", "Vacuum Capacitance Diaphragm Gauges", "mbar", "rVotedChamberVacuum_mbar"
    ))

    # 6. Seed Linear Encoder
    lines.extend(build_triad(
        "SeedEncoder", "rSeedLiftPos_ChA", "rSeedLiftPos_ChB", "rSeedLiftPos_ChC",
        "bSeedEncoderFault_ChA", "bSeedEncoderFault_ChB", "bSeedEncoderFault_ChC",
        0.15, 2.0, "T#300MS", "Seed Pull Lift Optical Linear Scales", "mm", "rVotedSeedPosition_mm"
    ))

    # 7. Crucible Load Cell
    lines.extend(build_triad(
        "LoadCell", "rCrucibleWeight_ChA", "rCrucibleWeight_ChB", "rCrucibleWeight_ChC",
        "bLoadCellExcitationFail_ChA", "bLoadCellExcitationFail_ChB", "bLoadCellExcitationFail_ChC",
        2.0, 1.0, "T#500MS", "Crucible Weighing Beam Load Cells", "kg", "rVotedCrucibleWeight_kg"
    ))

    # Optical CCD Diameter Convergence
    lines.append("(* --- MULTI-SENSOR OPTICAL INGOT DIAMETER CONVERGENCE --- *)")
    lines.append("IF bCCD_ImageValid_ChA AND bCCD_ImageValid_ChB THEN")
    lines.append("    IF ABS(rCCD_DiameterMeas_ChA - rCCD_DiameterMeas_ChB) < 1.0 THEN")
    lines.append("        rVotedDiameter_mm := (rCCD_DiameterMeas_ChA + rCCD_DiameterMeas_ChB) * 0.5;")
    lines.append("    ELSE")
    lines.append("        rVotedDiameter_mm := rCCD_DiameterMeas_ChA;")
    lines.append("    END_IF;")
    lines.append("ELSIF bCCD_ImageValid_ChA THEN")
    lines.append("    rVotedDiameter_mm := rCCD_DiameterMeas_ChA;")
    lines.append("ELSIF bCCD_ImageValid_ChB THEN")
    lines.append("    rVotedDiameter_mm := rCCD_DiameterMeas_ChB;")
    lines.append("ELSE")
    lines.append("    rVotedDiameter_mm := rEstimatedDiameter_mm;  (* Fallback to state observer *)")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase2_tmr()
    print(f"Generated Phase 2 TMR: {len(code):,} characters, {len(code.splitlines())} lines.")
