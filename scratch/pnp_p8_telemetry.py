# scratch/pnp_p8_telemetry.py
"""
Phase 8: 32-Bit Industrial Telemetry, Diagnostics, Real-Time Statistical Process Control (SPC) & Closing
System: High-Speed Multi-Head Surface Mount Technology (SMT) Component Pick-and-Place Machine
Features:
- 32-bit bit-packed industrial telemetry words (dwStatusWord1..4, dwAlarmWord1..8)
- Real-time rolling sample accumulation for placement centroid errors (dX, dY, dTheta)
- Variance, Standard Deviation, and Process Capability Index (Cpk_X, Cpk_Y, Cpk_Theta) calculation
- Normalized Component-Per-Hour (CPH) throughput calculation
- Lifetime placement yield percentage calculation
- Final END_FUNCTION_BLOCK closing statement
"""

def generate_telemetry():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                                      *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* --- 1. PACK 32-BIT MOTION & SUPERVISORY STATUS WORD 1 --- *)")
    a("dwStatusWord1 := 16#00000000;")
    a("IF bSystemRunning THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;")
    a("IF bSystemIdle THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;")
    a("IF bSystemHalted THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;")
    a("IF bSystemFaulted THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;")
    a("IF bSafetySystemOk THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;")
    a("IF bSafetyBrakeRelease_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;")
    a("IF bPCBConveyorMotorRun_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;")
    a("IF bPCBClampCylinderExtend_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;")
    a("IF bPCBVacuumNestEngage_Cmd THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;")
    a("IF bSMEMA_ReadyToReceive_Upstream THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;")
    a("IF bSMEMA_ReadyToSend_Downstream THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;")
    a("IF bCycleCompleted THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;")
    a("IF bVisionInspectionComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;")
    a("IF bDryRunMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;")
    a("IF bEmergencyStopActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;")
    a("IF bSafetyTripPL_e THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;")
    a("")

    a("(* --- 2. PACK 32-BIT NOZZLE VACUUM & BLOW-OFF TELEMETRY STATUS WORD 2 --- *)")
    a("dwStatusWord2 := 16#00000000;")
    for i in range(1, 17):
        a(f"IF bComponentHeldOk_H{i:02d} THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, {i-1}); END_IF;")
        a(f"IF bNozzleBlowOffValve_H{i:02d}_Cmd THEN dwStatusWord2 := dwStatusWord2 OR SHL(DWORD#1, {i+15}); END_IF;")
    a("")

    a("(* --- 3. PACK 32-BIT FEEDER BANK TELEMETRY STATUS WORD 3 --- *)")
    a("dwStatusWord3 := 16#00000000;")
    for i in range(1, 17):
        a(f"IF bFeederStepAdvance_F{i:02d}_Cmd THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, {i-1}); END_IF;")
        a(f"IF bFeederTapeEmpty_F{i:02d}_Alarm THEN dwStatusWord3 := dwStatusWord3 OR SHL(DWORD#1, {i+15}); END_IF;")
    a("")

    a("(* --- 4. PACK 32-BIT PACKML & PRODUCTION TELEMETRY STATUS WORD 4 --- *)")
    a("dwStatusWord4 := (DINT_TO_DWORD(nPackML_State) AND 16#000000FF) OR")
    a("                 SHL(DINT_TO_DWORD(nPackML_SubStep) AND 16#000000FF, 8) OR")
    a("                 SHL(DINT_TO_DWORD(nBoardProductionCounter) AND 16#0000FFFF, 16);")
    a("")

    a("(* --- 5. REAL-TIME STATISTICAL PROCESS CONTROL (SPC) & Cpk METRIC CALCULATIONS --- *)")
    a("(* Continuous rolling update of placement accuracy metrics from fly-by vision offsets *)")
    for i in range(1, 17):
        a(f"fSPC_Sum_ErrX := fSPC_Sum_ErrX + fVisionOffset_X_H{i:02d}_um;")
        a(f"fSPC_SumSq_ErrX := fSPC_SumSq_ErrX + (fVisionOffset_X_H{i:02d}_um * fVisionOffset_X_H{i:02d}_um);")
        a(f"fSPC_Sum_ErrY := fSPC_Sum_ErrY + fVisionOffset_Y_H{i:02d}_um;")
        a(f"fSPC_SumSq_ErrY := fSPC_SumSq_ErrY + (fVisionOffset_Y_H{i:02d}_um * fVisionOffset_Y_H{i:02d}_um);")
        a(f"fSPC_Sum_ErrTheta := fSPC_Sum_ErrTheta + fVisionOffset_Theta_H{i:02d}_deg;")
        a(f"fSPC_SumSq_ErrTheta := fSPC_SumSq_ErrTheta + (fVisionOffset_Theta_H{i:02d}_deg * fVisionOffset_Theta_H{i:02d}_deg);")
    a("nSPC_SampleCount := nSPC_SampleCount + 16;")
    a("")
    a("IF nSPC_SampleCount >= 64 THEN")
    a("    (* Arithmetic Mean Errors *)")
    a("    fSPC_Mean_ErrX := fSPC_Sum_ErrX / DINT_TO_LREAL(nSPC_SampleCount);")
    a("    fSPC_Mean_ErrY := fSPC_Sum_ErrY / DINT_TO_LREAL(nSPC_SampleCount);")
    a("    fSPC_Mean_ErrTheta := fSPC_Sum_ErrTheta / DINT_TO_LREAL(nSPC_SampleCount);")
    a("")
    a("    (* Sample Variance & Standard Deviations *)")
    a("    fSPC_StdDev_ErrX := SQRT(ABS(fSPC_SumSq_ErrX - (DINT_TO_LREAL(nSPC_SampleCount) * fSPC_Mean_ErrX * fSPC_Mean_ErrX)) / DINT_TO_LREAL(nSPC_SampleCount - 1));")
    a("    fSPC_StdDev_ErrY := SQRT(ABS(fSPC_SumSq_ErrY - (DINT_TO_LREAL(nSPC_SampleCount) * fSPC_Mean_ErrY * fSPC_Mean_ErrY)) / DINT_TO_LREAL(nSPC_SampleCount - 1));")
    a("    fSPC_StdDev_ErrTheta := SQRT(ABS(fSPC_SumSq_ErrTheta - (DINT_TO_LREAL(nSPC_SampleCount) * fSPC_Mean_ErrTheta * fSPC_Mean_ErrTheta)) / DINT_TO_LREAL(nSPC_SampleCount - 1));")
    a("")
    a("    (* Prevent Zero Division In Cpk Computation *)")
    a("    IF fSPC_StdDev_ErrX < 0.0001 THEN fSPC_StdDev_ErrX := 0.0001; END_IF;")
    a("    IF fSPC_StdDev_ErrY < 0.0001 THEN fSPC_StdDev_ErrY := 0.0001; END_IF;")
    a("    IF fSPC_StdDev_ErrTheta < 0.0001 THEN fSPC_StdDev_ErrTheta := 0.0001; END_IF;")
    a("")
    a("    (* Process Capability Indices Cpk = min((USL - mean)/(3*sigma), (mean - LSL)/(3*sigma)) *)")
    a("    IF ((fSPC_USL_Pos_um - fSPC_Mean_ErrX) / (3.0 * fSPC_StdDev_ErrX)) < ((fSPC_Mean_ErrX - fSPC_LSL_Pos_um) / (3.0 * fSPC_StdDev_ErrX)) THEN")
    a("        fPlacementCpk_X := (fSPC_USL_Pos_um - fSPC_Mean_ErrX) / (3.0 * fSPC_StdDev_ErrX);")
    a("    ELSE")
    a("        fPlacementCpk_X := (fSPC_Mean_ErrX - fSPC_LSL_Pos_um) / (3.0 * fSPC_StdDev_ErrX);")
    a("    END_IF;")
    a("")
    a("    IF ((fSPC_USL_Pos_um - fSPC_Mean_ErrY) / (3.0 * fSPC_StdDev_ErrY)) < ((fSPC_Mean_ErrY - fSPC_LSL_Pos_um) / (3.0 * fSPC_StdDev_ErrY)) THEN")
    a("        fPlacementCpk_Y := (fSPC_USL_Pos_um - fSPC_Mean_ErrY) / (3.0 * fSPC_StdDev_ErrY);")
    a("    ELSE")
    a("        fPlacementCpk_Y := (fSPC_Mean_ErrY - fSPC_LSL_Pos_um) / (3.0 * fSPC_StdDev_ErrY);")
    a("    END_IF;")
    a("")
    a("    IF ((fSPC_USL_Theta_deg - fSPC_Mean_ErrTheta) / (3.0 * fSPC_StdDev_ErrTheta)) < ((fSPC_Mean_ErrTheta - fSPC_LSL_Theta_deg) / (3.0 * fSPC_StdDev_ErrTheta)) THEN")
    a("        fPlacementCpk_Theta := (fSPC_USL_Theta_deg - fSPC_Mean_ErrTheta) / (3.0 * fSPC_StdDev_ErrTheta);")
    a("    ELSE")
    a("        fPlacementCpk_Theta := (fSPC_Mean_ErrTheta - fSPC_LSL_Theta_deg) / (3.0 * fSPC_StdDev_ErrTheta);")
    a("    END_IF;")
    a("")
    a("    (* Reset Rolling Accumulators to maintain moving window *)")
    a("    fSPC_Sum_ErrX := 0.0;")
    a("    fSPC_SumSq_ErrX := 0.0;")
    a("    fSPC_Sum_ErrY := 0.0;")
    a("    fSPC_SumSq_ErrY := 0.0;")
    a("    fSPC_Sum_ErrTheta := 0.0;")
    a("    fSPC_SumSq_ErrTheta := 0.0;")
    a("    nSPC_SampleCount := 0;")
    a("END_IF;")
    a("")

    a("(* --- 6. FIRST-PASS YIELD RATE & CPH THROUGHPUT MONITORING --- *)")
    a("IF (nTotalPlacementsCount + nDefectivePurgedCount) > 0 THEN")
    a("    fComponentYield_Percent := (DINT_TO_LREAL(nTotalPlacementsCount) / DINT_TO_LREAL(nTotalPlacementsCount + nDefectivePurgedCount)) * 100.0;")
    a("ELSE")
    a("    fComponentYield_Percent := 100.0;")
    a("END_IF;")
    a("")
    a("(* Instantaneous Normalized Placement Rate CPH = (16 / cycle_time_s) * 3600 *)")
    a("IF fCalculatedCycleDuration_s > 0.05 THEN")
    a("    fCurrentCPH_Rate := (16.0 / fCalculatedCycleDuration_s) * 3600.0;")
    a("ELSE")
    a("    fCurrentCPH_Rate := 120000.0;")
    a("END_IF;")
    a("")

    a("END_FUNCTION_BLOCK")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_telemetry()
    print(f"Phase 8 Generated: {len(content)} characters, {len(content.splitlines())} lines.")
