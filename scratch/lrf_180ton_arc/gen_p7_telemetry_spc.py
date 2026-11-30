# scratch/lrf_180ton_arc/gen_p7_telemetry_spc.py
"""
Phase 7: 32-Bit Bit-Packed Telemetry, Circular FIFO Event Log, and 50-Heat Statistical Process Control (SPC)
for FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance.
Includes:
  1) 32-bit Modbus TCP / OPC UA status telemetry packing
  2) 16-slot circular FIFO event ring buffer
  3) 50-heat rolling SPC buffers for arc impedance, tapping temperature, and sulfur content
  4) Explicit sum, sum-of-squares, Newton-Raphson standard deviation, Cp, and Cpk capability analysis
  5) Closing END_FUNCTION_BLOCK
"""

def generate_phase7():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY, EVENT FIFO & 50-HEAT STATISTICAL PROCESS CONTROL (SPC)         *)")
    lines.append("(* Standards: AIAG SPC-3 Statistical Process Control, OPC Unified Architecture Part 8 Data Access       *)")
    lines.append("(* Computes Rolling Mean, Sample Variance, Newton-Raphson StdDev, Cp, and Cpk for 3 Critical Metrics    *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # -------------------------------------------------------------------------
    # 32-BIT INDUSTRIAL TELEMETRY REGISTERS PACKING
    # -------------------------------------------------------------------------
    lines.append("(* ==================== 32-BIT INDUSTRIAL TELEMETRY BIT-PACKING ==================== *)")
    lines.append("dwTelemetry_Status_01 := 0;")
    lines.append("IF bTransformer_VCB_Closed THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000001; END_IF;")
    lines.append("IF bTransformer_Tap_Raise THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000002; END_IF;")
    lines.append("IF bTransformer_Tap_Lower THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000004; END_IF;")
    lines.append("IF nHealth_Current_PhaseA = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000010; END_IF;")
    lines.append("IF nHealth_Current_PhaseB = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000020; END_IF;")
    lines.append("IF nHealth_Current_PhaseC = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000040; END_IF;")
    lines.append("IF nHealth_Voltage_PhaseA = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000080; END_IF;")
    lines.append("IF nHealth_Voltage_PhaseB = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000100; END_IF;")
    lines.append("IF nHealth_Voltage_PhaseC = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000200; END_IF;")
    lines.append("IF nHealth_Mast1_Pos = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000400; END_IF;")
    lines.append("IF nHealth_Mast2_Pos = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00000800; END_IF;")
    lines.append("IF nHealth_Mast3_Pos = 3 THEN dwTelemetry_Status_01 := dwTelemetry_Status_01 OR 16#00001000; END_IF;")
    lines.append("")

    lines.append("dwTelemetry_Status_02 := 0;")
    lines.append("IF rDynamic_Basicity_B2 >= 2.8 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000001; END_IF;")
    lines.append("IF rSlag_Arc_Shielding_Ratio >= 0.85 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000002; END_IF;")
    lines.append("IF bDesulfurization_Active THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000004; END_IF;")
    lines.append("IF bSoftRinse_Active THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000008; END_IF;")
    lines.append("IF bElectrode_BoreIn_Active THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000010; END_IF;")
    lines.append("IF nHealth_Plug1_Press = 3 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000020; END_IF;")
    lines.append("IF nHealth_Plug2_Press = 3 THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000040; END_IF;")
    lines.append("IF bPlug1_Clogged_Alarm THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000080; END_IF;")
    lines.append("IF bPlug2_Clogged_Alarm THEN dwTelemetry_Status_02 := dwTelemetry_Status_02 OR 16#00000100; END_IF;")
    lines.append("")

    lines.append("dwTelemetry_Status_03 := 0;")
    lines.append("IF bRoof_Heat_Flux_Alert THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000001; END_IF;")
    lines.append("IF bRoof_Water_Leak_Hazard THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000002; END_IF;")
    lines.append("IF bRoof_AntiDrop_Valve_Energized THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000004; END_IF;")
    lines.append("IF rHydraulic_Supply_Press_bar >= 180.0 THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000008; END_IF;")
    lines.append("IF rHydraulic_Oil_Temp_degC <= 50.0 THEN dwTelemetry_Status_03 := dwTelemetry_Status_03 OR 16#00000010; END_IF;")
    lines.append("")

    lines.append("dwTelemetry_Status_04 := 0;")
    lines.append("IF bPackML_Status_Executing THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000001; END_IF;")
    lines.append("IF bPackML_Status_Holding THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000002; END_IF;")
    lines.append("IF bPackML_Status_Faulted THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000004; END_IF;")
    lines.append("IF bSafety_Master_Tripped THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000008; END_IF;")
    lines.append("IF bSPC_Buffer_Full THEN dwTelemetry_Status_04 := dwTelemetry_Status_04 OR 16#00000010; END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # CIRCULAR FIFO EVENT RING BUFFER
    # -------------------------------------------------------------------------
    lines.append("(* ==================== CIRCULAR FIFO EVENT RING BUFFER ==================== *)")
    lines.append("IF (nPackML_NextState <> nPackML_State) OR bSafety_Master_Tripped OR bAlarm_Summary_Critical THEN")
    lines.append("    CASE nEvent_FIFO_Head OF")
    for f in range(1, 17):
        lines.append(f"        {f}:")
        lines.append(f"            dint_FIFO_Time_{f:02d} := dintPackML_State_Timer_ms;")
        lines.append(f"            dw_FIFO_Code_{f:02d} := dwPackML_Current_State OR (dwISA182_Alarm_Word_01 AND 16#FFFF0000);")
        lines.append(f"            r_FIFO_Val1_{f:02d} := r_State_x_est_4;")
        lines.append(f"            r_FIFO_Val2_{f:02d} := rTotal_Active_Power_MW;")
    lines.append("    END_CASE;")
    lines.append("    nEvent_FIFO_Head := nEvent_FIFO_Head + 1;")
    lines.append("    IF nEvent_FIFO_Head > 16 THEN nEvent_FIFO_Head := 1; END_IF;")
    lines.append("    IF nEvent_FIFO_Count < 16 THEN nEvent_FIFO_Count := nEvent_FIFO_Count + 1; END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 50-HEAT STATISTICAL PROCESS CONTROL (SPC) ENGINE
    # -------------------------------------------------------------------------
    lines.append("(* ==================== 50-HEAT STATISTICAL PROCESS CONTROL (SPC) ENGINE ==================== *)")
    lines.append("(* Triggered on heat completion (PackML state 16 COMPLETING) *)")
    lines.append("IF (nPackML_State = 16) AND (dintPackML_State_Timer_ms = 10) THEN")
    lines.append("    CASE nSPC_Heat_Index OF")
    for s in range(1, 51):
        lines.append(f"        {s}:")
        lines.append(f"            r_SPC_Hist_Impedance_{s:02d} := (rPhaseA_Impedance_Actual_mOhm - rPhaseA_Impedance_SP_mOhm);")
        lines.append(f"            r_SPC_Hist_Temp_{s:02d} := (r_State_x_est_4 - rTarget_Steel_Temp_degC);")
        lines.append(f"            r_SPC_Hist_Sulfur_{s:02d} := r_State_x_est_6;")
    lines.append("    END_CASE;")
    lines.append("    nSPC_Heat_Index := nSPC_Heat_Index + 1;")
    lines.append("    IF nSPC_Heat_Index > 50 THEN")
    lines.append("        nSPC_Heat_Index := 1;")
    lines.append("        bSPC_Buffer_Full := TRUE;")
    lines.append("    END_IF;")
    lines.append("    nSPC_Heat_Count_Total := nSPC_Heat_Count_Total + 1;")
    lines.append("END_IF;")
    lines.append("")

    # Explicit 50-slot summation for Impedance Error
    lines.append("(* --- SPC METRIC 1: ARC IMPEDANCE REGULATION ACCURACY --- *)")
    lines.append("rSPC_Sum_Impedance := 0.0;")
    lines.append("rSPC_SumSq_Impedance := 0.0;")
    for s in range(1, 51):
        lines.append(f"rSPC_Sum_Impedance := rSPC_Sum_Impedance + r_SPC_Hist_Impedance_{s:02d};")
        lines.append(f"rSPC_SumSq_Impedance := rSPC_SumSq_Impedance + (r_SPC_Hist_Impedance_{s:02d} * r_SPC_Hist_Impedance_{s:02d});")
    lines.append("rSPC_Mean_Impedance := rSPC_Sum_Impedance / 50.0;")
    lines.append("rTempCalc1 := (rSPC_SumSq_Impedance - ((rSPC_Sum_Impedance * rSPC_Sum_Impedance) / 50.0)) / 49.0; (* Sample Variance *)")
    lines.append("IF rTempCalc1 > 0.00001 THEN")
    lines.append("    rSqrtGuess := 0.15;")
    lines.append("    FOR iSqrtIter := 1 TO 6 DO")
    lines.append("        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));")
    lines.append("    END_FOR;")
    lines.append("    rSPC_StdDev_Impedance := rSqrtGuess;")
    lines.append("ELSE")
    lines.append("    rSPC_StdDev_Impedance := 0.01;")
    lines.append("END_IF;")
    lines.append("IF rSPC_StdDev_Impedance > 0.001 THEN")
    lines.append("    rSPC_Impedance_Cp := (rSPC_USL_Impedance - rSPC_LSL_Impedance) / (6.0 * rSPC_StdDev_Impedance);")
    lines.append("    rTempCalc2 := (rSPC_USL_Impedance - rSPC_Mean_Impedance) / (3.0 * rSPC_StdDev_Impedance);")
    lines.append("    rTempCalc3 := (rSPC_Mean_Impedance - rSPC_LSL_Impedance) / (3.0 * rSPC_StdDev_Impedance);")
    lines.append("    IF rTempCalc2 < rTempCalc3 THEN rSPC_Impedance_Cpk := rTempCalc2; ELSE rSPC_Impedance_Cpk := rTempCalc3; END_IF;")
    lines.append("ELSE")
    lines.append("    rSPC_Impedance_Cp := 2.0; rSPC_Impedance_Cpk := 2.0;")
    lines.append("END_IF;")
    lines.append("")

    # Explicit 50-slot summation for Bath Temperature Error
    lines.append("(* --- SPC METRIC 2: BATH TAPPING TEMPERATURE ACCURACY --- *)")
    lines.append("rSPC_Sum_Temp := 0.0;")
    lines.append("rSPC_SumSq_Temp := 0.0;")
    for s in range(1, 51):
        lines.append(f"rSPC_Sum_Temp := rSPC_Sum_Temp + r_SPC_Hist_Temp_{s:02d};")
        lines.append(f"rSPC_SumSq_Temp := rSPC_SumSq_Temp + (r_SPC_Hist_Temp_{s:02d} * r_SPC_Hist_Temp_{s:02d});")
    lines.append("rSPC_Mean_Temp := rSPC_Sum_Temp / 50.0;")
    lines.append("rTempCalc1 := (rSPC_SumSq_Temp - ((rSPC_Sum_Temp * rSPC_Sum_Temp) / 50.0)) / 49.0;")
    lines.append("IF rTempCalc1 > 0.00001 THEN")
    lines.append("    rSqrtGuess := 2.5;")
    lines.append("    FOR iSqrtIter := 1 TO 6 DO")
    lines.append("        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));")
    lines.append("    END_FOR;")
    lines.append("    rSPC_StdDev_Temp := rSqrtGuess;")
    lines.append("ELSE")
    lines.append("    rSPC_StdDev_Temp := 0.5;")
    lines.append("END_IF;")
    lines.append("IF rSPC_StdDev_Temp > 0.01 THEN")
    lines.append("    rSPC_Temp_Cp := (rSPC_USL_Temp - rSPC_LSL_Temp) / (6.0 * rSPC_StdDev_Temp);")
    lines.append("    rTempCalc2 := (rSPC_USL_Temp - rSPC_Mean_Temp) / (3.0 * rSPC_StdDev_Temp);")
    lines.append("    rTempCalc3 := (rSPC_Mean_Temp - rSPC_LSL_Temp) / (3.0 * rSPC_StdDev_Temp);")
    lines.append("    IF rTempCalc2 < rTempCalc3 THEN rSPC_Temp_Cpk := rTempCalc2; ELSE rSPC_Temp_Cpk := rTempCalc3; END_IF;")
    lines.append("ELSE")
    lines.append("    rSPC_Temp_Cp := 2.0; rSPC_Temp_Cpk := 2.0;")
    lines.append("END_IF;")
    lines.append("")

    # Explicit 50-slot summation for Desulfurization Sulfur Content
    lines.append("(* --- SPC METRIC 3: FINAL BATH DESULFURIZATION ACCURACY --- *)")
    lines.append("rSPC_Sum_Sulfur := 0.0;")
    lines.append("rSPC_SumSq_Sulfur := 0.0;")
    for s in range(1, 51):
        lines.append(f"rSPC_Sum_Sulfur := rSPC_Sum_Sulfur + r_SPC_Hist_Sulfur_{s:02d};")
        lines.append(f"rSPC_SumSq_Sulfur := rSPC_SumSq_Sulfur + (r_SPC_Hist_Sulfur_{s:02d} * r_SPC_Hist_Sulfur_{s:02d});")
    lines.append("rSPC_Mean_Sulfur := rSPC_Sum_Sulfur / 50.0;")
    lines.append("rTempCalc1 := (rSPC_SumSq_Sulfur - ((rSPC_Sum_Sulfur * rSPC_Sum_Sulfur) / 50.0)) / 49.0;")
    lines.append("IF rTempCalc1 > 0.00000001 THEN")
    lines.append("    rSqrtGuess := 0.002;")
    lines.append("    FOR iSqrtIter := 1 TO 6 DO")
    lines.append("        rSqrtGuess := 0.5 * (rSqrtGuess + (rTempCalc1 / rSqrtGuess));")
    lines.append("    END_FOR;")
    lines.append("    rSPC_StdDev_Sulfur := rSqrtGuess;")
    lines.append("ELSE")
    lines.append("    rSPC_StdDev_Sulfur := 0.0002;")
    lines.append("END_IF;")
    lines.append("IF rSPC_StdDev_Sulfur > 0.00001 THEN")
    lines.append("    rSPC_Sulfur_Cp := (rSPC_USL_Sulfur - rSPC_LSL_Sulfur) / (6.0 * rSPC_StdDev_Sulfur);")
    lines.append("    rTempCalc2 := (rSPC_USL_Sulfur - rSPC_Mean_Sulfur) / (3.0 * rSPC_StdDev_Sulfur);")
    lines.append("    rTempCalc3 := (rSPC_Mean_Sulfur - rSPC_LSL_Sulfur) / (3.0 * rSPC_StdDev_Sulfur);")
    lines.append("    IF rTempCalc2 < rTempCalc3 THEN rSPC_Sulfur_Cpk := rTempCalc2; ELSE rSPC_Sulfur_Cpk := rTempCalc3; END_IF;")
    lines.append("ELSE")
    lines.append("    rSPC_Sulfur_Cp := 2.0; rSPC_Sulfur_Cpk := 2.0;")
    lines.append("END_IF;")
    lines.append("")

    # Closing block declaration
    lines.append("END_FUNCTION_BLOCK")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    res = generate_phase7()
    print(f"Phase 7 characters: {len(res):,}")
    print(f"Phase 7 lines: {len(res.splitlines()):,}")
