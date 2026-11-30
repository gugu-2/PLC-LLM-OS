"""
Part 8: Phase 7 - 32-Bit Bit-Packed Industrial Telemetry Registers &
50-Tire Rolling SPC Cpk Statistical Process Control Engine.
"""


def generate_part8_vars() -> str:
    lines = [
        "    (* --- Phase 7 SPC Cpk Calculation Scratch Variables --- *)",
        "    bSPC_UpdateEdge                  : BOOL := FALSE;       (* Rising edge of cycle complete [-] *)",
        "    rSPC_Sum                         : REAL := 0.0;         (* Summation accumulator [-] *)",
        "    rSPC_VarSum                      : REAL := 0.0;         (* Squared deviation accumulator [-] *)",
        "    rSPC_Diff                        : REAL := 0.0;         (* Sample minus mean [-] *)",
        "    rSPC_CpkUpper                    : REAL := 1.67;        (* Upper specification Cpk_u [-] *)",
        "    rSPC_CpkLower                    : REAL := 1.67;        (* Lower specification Cpk_l [-] *)",
        "    bSPC_NelsonRule1_3Sigma          : BOOL := FALSE;       (* Nelson Rule 1: Point > 3*sigma [-] *)",
        "    bSPC_NelsonRule2_9PtRun          : BOOL := FALSE;       (* Nelson Rule 2: 9 pts same side of mean [-] *)",
        "    bSPC_NelsonRule3_6PtTrend        : BOOL := FALSE;       (* Nelson Rule 3: 6 pts monotonic drift [-] *)",
        "    iSPC_RunAboveCnt                 : INT := 0;            (* Count of consecutive pts > mean [-] *)",
        "    iSPC_RunBelowCnt                 : INT := 0;            (* Count of consecutive pts < mean [-] *)",
        "    iSPC_TrendUpCnt                  : INT := 0;            (* Count of consecutive rising pts [-] *)",
        "    iSPC_TrendDnCnt                  : INT := 0;            (* Count of consecutive falling pts [-] *)",
    ]
    return "\n".join(lines)


def _spc_kpi_block(label: str, buf: str, new_val: str, mean_var: str, std_var: str,
                   cpk_var: str, usl: str, lsl: str) -> list:
    lines = []
    a = lines.append
    a(f"    (* SPC KPI: {label} (Rolling 50-Tire Window) *)")
    a(f"    FOR i := 50 TO 2 BY -1 DO")
    a(f"        {buf}[i] := {buf}[i - 1];")
    a(f"    END_FOR;")
    a(f"    {buf}[1] := {new_val};")
    a(f"    rSPC_Sum := 0.0;")
    a(f"    FOR i := 1 TO 50 DO")
    a(f"        rSPC_Sum := rSPC_Sum + {buf}[i];")
    a(f"    END_FOR;")
    a(f"    {mean_var} := rSPC_Sum / 50.0;")
    a(f"    rSPC_VarSum := 0.0;")
    a(f"    FOR i := 1 TO 50 DO")
    a(f"        rSPC_Diff := {buf}[i] - {mean_var};")
    a(f"        rSPC_VarSum := rSPC_VarSum + (rSPC_Diff * rSPC_Diff);")
    a(f"    END_FOR;")
    a(f"    {std_var} := MAX(SQRT(rSPC_VarSum / 49.0), 0.001);")
    a(f"    rSPC_CpkUpper := ({usl} - {mean_var}) / (3.0 * {std_var});")
    a(f"    rSPC_CpkLower := ({mean_var} - {lsl}) / (3.0 * {std_var});")
    a(f"    {cpk_var} := LIMIT(0.0, MIN(rSPC_CpkUpper, rSPC_CpkLower), 5.0);")
    a("")
    return lines


def generate_part8_body() -> str:
    lines = []
    a = lines.append
    a("(* ============================================================================ *)")
    a("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & 50-TIRE ROLLING SPC Cpk   *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 7.1 Rolling 50-Tire Circular Buffer & Cpk Update on Cycle Completion --- *)")
    a("bSPC_UpdateEdge := bCycleCompleteLatched AND NOT bSPC_UpdateTrigger_Prev;")
    a("bSPC_UpdateTrigger_Prev := bCycleCompleteLatched;")
    a("")
    a("IF bSPC_UpdateEdge THEN")
    a("    iSPC_SampleCount := MIN(iSPC_SampleCount + 1, 50);")
    lines.extend(_spc_kpi_block(
        "Cavity A Equivalent Cure Units [ECU]", "rSPC_Buf_ECU_A", "rObs_CureECU_A",
        "rSPC_Mean_ECU_A", "rSPC_Std_ECU_A", "rSPC_Cpk_ECU_A",
        "(rRecipe_TargetECU + 4.5)", "(rRecipe_TargetECU - 1.5)"
    ))
    lines.extend(_spc_kpi_block(
        "Cavity B Equivalent Cure Units [ECU]", "rSPC_Buf_ECU_B", "rObs_CureECU_B",
        "rSPC_Mean_ECU_B", "rSPC_Std_ECU_B", "rSPC_Cpk_ECU_B",
        "(rRecipe_TargetECU + 4.5)", "(rRecipe_TargetECU - 1.5)"
    ))
    lines.extend(_spc_kpi_block(
        "Peak Hydraulic Dome Clamping Force [kN]", "rSPC_Buf_Clamp_kN", "rPeakClampThisCycle_kN",
        "rSPC_Mean_Clamp_kN", "rSPC_Std_Clamp_kN", "rSPC_Cpk_ClampForce",
        "(rRecipe_TargetClampForce_kN + 450.0)", "(rRecipe_TargetClampForce_kN - 450.0)"
    ))
    lines.extend(_spc_kpi_block(
        "Mean Nitrogen Cure Pressure [bar]", "rSPC_Buf_N2Press_bar", "rN2MeanPressCycle_bar",
        "rSPC_Mean_N2_bar", "rSPC_Std_N2_bar", "rSPC_Cpk_N2Press",
        "(rRecipe_N2CurePress_bar + 0.65)", "(rRecipe_N2CurePress_bar - 0.65)"
    ))
    lines.extend(_spc_kpi_block(
        "Total Vulcanization Cycle Time [s]", "rSPC_Buf_CycleTime_s", "rActiveCycleTime_s",
        "rSPC_Mean_Cycle_s", "rSPC_Std_Cycle_s", "rSPC_Cpk_CycleTime",
        "680.0", "610.0"
    ))
    a("    (* --- 7.1B Western Electric / Nelson SPC Out-of-Control Trend Rules (Cavity A ECU) --- *)")
    a("    bSPC_NelsonRule1_3Sigma := ABS(rSPC_Buf_ECU_A[1] - rSPC_Mean_ECU_A) > (3.0 * rSPC_Std_ECU_A);")
    a("    iSPC_RunAboveCnt := 0; iSPC_RunBelowCnt := 0;")
    a("    FOR i := 1 TO 9 DO")
    a("        IF rSPC_Buf_ECU_A[i] > rSPC_Mean_ECU_A THEN")
    a("            iSPC_RunAboveCnt := iSPC_RunAboveCnt + 1;")
    a("        ELSIF rSPC_Buf_ECU_A[i] < rSPC_Mean_ECU_A THEN")
    a("            iSPC_RunBelowCnt := iSPC_RunBelowCnt + 1;")
    a("        END_IF;")
    a("    END_FOR;")
    a("    bSPC_NelsonRule2_9PtRun := (iSPC_RunAboveCnt >= 9) OR (iSPC_RunBelowCnt >= 9);")
    a("    iSPC_TrendUpCnt := 0; iSPC_TrendDnCnt := 0;")
    a("    FOR i := 1 TO 5 DO")
    a("        IF rSPC_Buf_ECU_A[i] > rSPC_Buf_ECU_A[i + 1] THEN")
    a("            iSPC_TrendUpCnt := iSPC_TrendUpCnt + 1;")
    a("        ELSIF rSPC_Buf_ECU_A[i] < rSPC_Buf_ECU_A[i + 1] THEN")
    a("            iSPC_TrendDnCnt := iSPC_TrendDnCnt + 1;")
    a("        END_IF;")
    a("    END_FOR;")
    a("    bSPC_NelsonRule3_6PtTrend := (iSPC_TrendUpCnt >= 5) OR (iSPC_TrendDnCnt >= 5);")
    a("END_IF;")
    a("")
    a("(* --- 7.2 Pack 32-Bit Telemetry Register 0 (PackML, TMR, MPC, Mode Bits) --- *)")
    a("dwTelemetry_Status0 := 0;")
    a("dwTelemetry_Status0 := dwTelemetry_Status0 OR INT_TO_DWORD(LIMIT(0, iPackML_State, 31));")
    a("dwTelemetry_Status0 := dwTelemetry_Status0 OR SHL(INT_TO_DWORD(LIMIT(0, iCure_SubStep, 31)), 5);")
    a("IF bEnableController        THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00000400; END_IF;")
    a("IF bCmd_AutoMPC_Enable      THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00000800; END_IF;")
    a("IF rMPC_SlewLimitedFlag     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00001000; END_IF;")
    a("IF bSimulationMode          THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00002000; END_IF;")
    a("IF bCmd_SingleCavityMode_A  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00004000; END_IF;")
    a("IF bCmd_SingleCavityMode_B  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00008000; END_IF;")
    a("IF iTMR_Mode_Clamp = 3      THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00010000; END_IF;")
    a("IF iTMR_Mode_HydPress = 3   THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00020000; END_IF;")
    a("IF iTMR_Mode_BladPressA = 3 THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00040000; END_IF;")
    a("IF iTMR_Mode_BladTempA = 3  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00080000; END_IF;")
    a("IF iTMR_Mode_BladPressB = 3 THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00100000; END_IF;")
    a("IF iTMR_Mode_BladTempB = 3  THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00200000; END_IF;")
    a("IF bTMR_Fault_Clamp         THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00400000; END_IF;")
    a("IF bTMR_Fault_HydPress      THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#00800000; END_IF;")
    a("IF bTMR_Fault_BladPressA    THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#01000000; END_IF;")
    a("IF bTMR_Fault_BladTempA     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#02000000; END_IF;")
    a("IF bTMR_Fault_BladPressB    THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#04000000; END_IF;")
    a("IF bTMR_Fault_BladTempB     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#08000000; END_IF;")
    a("IF bMoldClosed_Verified     THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#10000000; END_IF;")
    a("IF bCycleCompleteLatched    THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#20000000; END_IF;")
    a("IF bTireQualityPass_A       THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#40000000; END_IF;")
    a("IF bTireQualityPass_B       THEN dwTelemetry_Status0 := dwTelemetry_Status0 OR 16#80000000; END_IF;")
    a("")
    a("(* --- 7.3 Pack 32-Bit Telemetry Register 1 (Valves, Interlocks, Cure State) --- *)")
    a("dwTelemetry_Status1 := 0;")
    a("IF rCmd_ShapeSteamValveA_pct > 1.0 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000001; END_IF;")
    a("IF rCmd_ShapeSteamValveB_pct > 1.0 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000002; END_IF;")
    a("IF rCmd_CureSteamValveA_pct > 1.0  THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000004; END_IF;")
    a("IF rCmd_CureSteamValveB_pct > 1.0  THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000008; END_IF;")
    a("IF rCmd_N2CureValveA_pct > 1.0     THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000010; END_IF;")
    a("IF rCmd_N2CureValveB_pct > 1.0     THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000020; END_IF;")
    a("IF rCmd_ExhaustValveA_pct > 1.0    THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000040; END_IF;")
    a("IF rCmd_ExhaustValveB_pct > 1.0    THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000080; END_IF;")
    a("IF bCmd_VacuumValveA               THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000100; END_IF;")
    a("IF bCmd_VacuumValveB               THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000200; END_IF;")
    a("IF bCmd_N2RecoverySolenoidA        THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000400; END_IF;")
    a("IF bCmd_N2RecoverySolenoidB        THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00000800; END_IF;")
    a("IF bBayonetLock_Engaged_LS         THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00001000; END_IF;")
    a("IF bBayonetLock_Released_LS        THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00002000; END_IF;")
    a("IF bGreenTireLoaded_A              THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00004000; END_IF;")
    a("IF bGreenTireLoaded_B              THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00008000; END_IF;")
    a("IF bCureComplete_A                 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00010000; END_IF;")
    a("IF bCureComplete_B                 THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00020000; END_IF;")
    a("IF bLoaderArm_Clear                THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00040000; END_IF;")
    a("IF bUnloaderArm_Clear              THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00080000; END_IF;")
    a("IF bPCI_ReadyToReceive_A           THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00100000; END_IF;")
    a("IF bPCI_ReadyToReceive_B           THEN dwTelemetry_Status1 := dwTelemetry_Status1 OR 16#00200000; END_IF;")
    a("")
    a("(* --- 7.4 Pack 32-Bit ISA-18.2 Alarm Word 0 (Alarms 1..32) --- *)")
    a("dwTelemetry_Alarm0 := 0;")
    a("FOR i := 1 TO 32 DO")
    a("    IF bAlarm_Active[i] THEN")
    a("        dwTelemetry_Alarm0 := dwTelemetry_Alarm0 OR SHL(DWORD#1, i - 1);")
    a("    END_IF;")
    a("END_FOR;")
    a("")
    a("(* --- 7.5 Pack 32-Bit Cat 4 PL e Safety SIF Diagnostic Word --- *)")
    a("dwTelemetry_SafetySIF := 0;")
    a("IF bSIF_SafetyHealthy           THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000001; END_IF;")
    a("IF bSIF_SafeToOpenDome          THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000002; END_IF;")
    a("IF bSIF_ZeroEnergyOK            THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000004; END_IF;")
    a("IF bSIF_EStop_OK                THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000008; END_IF;")
    a("IF bSIF_CurtainFront_OK         THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000010; END_IF;")
    a("IF bSIF_CurtainRear_OK          THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000020; END_IF;")
    a("IF bSIF_PawlsVerified_OK        THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000040; END_IF;")
    a("IF bCmd_SafetyLockPawl_Engage   THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000080; END_IF;")
    a("IF bCmd_SteamN2_SafetyShutoff   THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000100; END_IF;")
    a("IF bSIF_EStop_Fault             THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000200; END_IF;")
    a("IF bSIF_Curtain_Fault           THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000400; END_IF;")
    a("IF bSIF_Pawl_Fault              THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00000800; END_IF;")
    a("IF bSIF_EDM_Fault               THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00001000; END_IF;")
    a("IF bSIF_OverTonnageTrip         THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00002000; END_IF;")
    a("IF bSafetyGate_SideFence_Closed THEN dwTelemetry_SafetySIF := dwTelemetry_SafetySIF OR 16#00004000; END_IF;")
    a("")
    a("END_FUNCTION_BLOCK")
    return "\n".join(lines)
