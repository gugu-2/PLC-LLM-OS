# scratch/gigacasting_shot_vacuum/gen_p7_telemetry_spc.py
"""
Generates Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & 50-Shot SPC Engine
for FB_Foundry_GigaCasting_HighVacuum_ShotControl.
"""

def generate_phase7() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & 50-SHOT SPC ENGINE                   *)")
    lines.append("(* INDUSTRIAL TELEMETRY REGISTERS (MODBUS / OPC-UA / PROFINET MAPPING):                                 *)")
    lines.append("(*   dw_StatusWord1_FSM: PACKML STATE, CASTING SUBPHASE, READY FLAGS                                    *)")
    lines.append("(*   dw_StatusWord2_Hydraulics: ACCUMULATOR, PUMPS & INJECTION SERVO VALVES                             *)")
    lines.append("(*   dw_StatusWord3_Vacuum: VACUUM PUMPS, CHILL-VENTS & SURGE TANK VALVES                              *)")
    lines.append("(*   dw_StatusWord4_TieBars: 4-CORNER TIE-BAR ACTIVE STRAIN & PLATEN TILT HEALTH                        *)")
    lines.append("(*   dw_StatusWord5_Cores: HYDRAULIC CORE PULLS 1..8 POSITION LIMIT SWITCHES                           *)")
    lines.append("(*   dw_StatusWord6_Alarms: ISA-18.2 MULTI-TIER ACTIVE ALARM BITFIELD                                  *)")
    lines.append("(* 50-SHOT STATISTICAL PROCESS CONTROL (SPC) ROLLING CIRCULAR BUFFER ENGINE:                            *)")
    lines.append("(*   - ROLLING MEAN & STANDARD DEVIATION ACROSS PREVIOUS 50 AUTOMATIC CASTINGS                          *)")
    lines.append("(*   - REAL-TIME Cp & Cpk CAPABILITY METRICS FOR CRITICAL QUALITY PARAMETERS                           *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Step 7.1: 32-Bit Bit-Packed Telemetry Registers
    lines.append("(* ==================== STEP 7.1: BIT-PACKED TELEMETRY REGISTERS ==================== *)")
    lines.append("(* Register 1: PackML State & Megacasting Subphase *)")
    lines.append("dw_StatusWord1_FSM := 16#00000000;")
    lines.append("dw_StatusWord1_FSM := dw_StatusWord1_FSM OR INT_TO_DWORD(i_FSM_State);")
    lines.append("dw_StatusWord1_FSM := dw_StatusWord1_FSM OR SHL(INT_TO_DWORD(i_SubPhase_Casting), 8);")
    lines.append("IF b_CycleBusy THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00010000; END_IF;")
    lines.append("IF b_CycleComplete THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00020000; END_IF;")
    lines.append("IF b_ShotTriggerReady THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00040000; END_IF;")
    lines.append("IF b_IntensificationActive THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00080000; END_IF;")
    lines.append("IF b_SafetyInterlocksOk THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00100000; END_IF;")
    lines.append("IF b_EmergencyStopTripped THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00200000; END_IF;")
    lines.append("IF b_AlarmActive_Summary THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00400000; END_IF;")
    lines.append("IF b_AlarmActive_HH THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00800000; END_IF;")
    lines.append("")

    lines.append("(* Register 2: Hydraulics & Pressure Status *)")
    lines.append("dw_StatusWord2_Hydraulics := 16#00000000;")
    lines.append("IF b_Cmd_FastShotAccumulator_Charge THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000001; END_IF;")
    lines.append("IF b_Cmd_FastShotAccumulator_Discharge THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000002; END_IF;")
    lines.append("IF b_Cmd_PlatenClose_Fast THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000004; END_IF;")
    lines.append("IF b_Cmd_PlatenClose_Lock THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000008; END_IF;")
    lines.append("IF b_Cmd_PlatenOpen THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000010; END_IF;")
    lines.append("IF b_Cmd_EjectorPins_Extend THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000020; END_IF;")
    lines.append("IF b_Cmd_EjectorPins_Retract THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000040; END_IF;")
    lines.append("IF b_HydraulicDumpValves_Feedback THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000080; END_IF;")
    lines.append("dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR SHL(REAL_TO_DWORD(r_Cmd_InjServoValve_Pct), 8);")
    lines.append("dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR SHL(REAL_TO_DWORD(r_Cmd_IntensificationValve_Pct), 16);")
    lines.append("")

    lines.append("(* Register 3: Vacuum & Chill-Vent Status *)")
    lines.append("dw_StatusWord3_Vacuum := 16#00000000;")
    lines.append("IF b_Cmd_VacuumPump_Run THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000001; END_IF;")
    lines.append("IF b_Cmd_VacPrimaryValve_Open THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000002; END_IF;")
    lines.append("IF b_Cmd_VacSurgeValve_Open THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000004; END_IF;")
    lines.append("IF b_Cmd_ChillVent1_SlamShut THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000008; END_IF;")
    lines.append("IF b_Cmd_ChillVent2_SlamShut THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000010; END_IF;")
    lines.append("IF b_ChillVent1_ValveClosed_LS THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000020; END_IF;")
    lines.append("IF b_ChillVent2_ValveClosed_LS THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000040; END_IF;")
    lines.append("IF b_ChillVent1_MetalArrival THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000080; END_IF;")
    lines.append("IF b_ChillVent2_MetalArrival THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000100; END_IF;")
    lines.append("IF b_Cmd_VacuumLine_PurgeAir THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000200; END_IF;")
    lines.append("")

    lines.append("(* Register 4: Tie-Bar Strain & Tonnage Equalization *)")
    lines.append("dw_StatusWord4_TieBars := 16#00000000;")
    lines.append("IF ABS(r_TB1_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000001; END_IF;")
    lines.append("IF ABS(r_TB2_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000002; END_IF;")
    lines.append("IF ABS(r_TB3_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000004; END_IF;")
    lines.append("IF ABS(r_TB4_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000008; END_IF;")
    lines.append("IF r_Act_TieBarImbalance_Pct < 3.5 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000010; END_IF;")
    lines.append("IF r_Act_TotalTonnage_kN >= 78000.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000020; END_IF;")
    lines.append("")

    lines.append("(* Register 5: Hydraulic Core Pull 1..8 Status *)")
    lines.append("dw_StatusWord5_Cores := 16#00000000;")
    for c in range(1, 9):
        shift_in = (c - 1) * 3
        shift_out = shift_in + 1
        shift_lock = shift_in + 2
        lines.append(f"IF b_Core{c}_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, {shift_in}); END_IF;")
        lines.append(f"IF b_Core{c}_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, {shift_out}); END_IF;")
        lines.append(f"IF b_Core{c}_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, {shift_lock}); END_IF;")
    lines.append("")

    lines.append("(* Register 6: ISA-18.2 Active Alarms Bitfield *)")
    alarm_identifiers = [
        "ClampTonnageLow", "ClampTonnageHigh", "TieBarImbalance", "CavityVacuumLow",
        "ChillVentMetalIngress", "PlungerFastVelLow", "PlungerFastVelHigh", "IntensificationPLow",
        "IntensRiseTimeHigh", "BiscuitThicknessLow", "BiscuitThicknessHigh", "AccumulatorPLow",
        "HydOilTempHigh", "CorePullDiscrepancy", "DieHotspotDetected", "DieColdspotDetected",
        "MeltPourTempLow", "MeltPourTempHigh", "SurgeTankVacLow", "EjectorForceHigh",
        "SprayPressureLow", "ChillVentSensorFault", "PlungerLubeDepleted", "SafetyGateDiscrepancy"
    ]
    lines.append("dw_StatusWord6_Alarms := 16#00000000;")
    for idx, alm in enumerate(alarm_identifiers):
        lines.append(f"IF b_Alm_{alm}_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, {idx}); END_IF;")
    lines.append("")

    # Step 7.2: 50-Shot Statistical Process Control (SPC) Engine
    lines.append("(* ==================== STEP 7.2: 50-SHOT ROLLING STATISTICAL PROCESS CONTROL (SPC) ==================== *)")
    lines.append("(* Circular buffer storage triggered on casting cycle completion *)")
    lines.append("IF b_CycleComplete THEN")
    lines.append("    (* Store current shot parameters at active pointer index *)")
    for s in range(1, 51):
        lines.append(f"    IF i_SPC_ShotPointer = {s} THEN")
        lines.append(f"        r_Buf_FastVel_{s:02d} := r_Act_PeakFastShotVel_mps;")
        lines.append(f"        r_Buf_IntensP_{s:02d} := r_Act_IntensificationPressure_bar;")
        lines.append(f"        r_Buf_Biscuit_{s:02d} := r_Act_BiscuitThickness_mm;")
        lines.append(f"        r_Buf_Vacuum_{s:02d}  := r_Act_CavityVacuum_mbar;")
        lines.append(f"    END_IF;")
    lines.append("")
    lines.append("    (* Advance circular buffer write index *)")
    lines.append("    i_SPC_ShotPointer := i_SPC_ShotPointer + 1;")
    lines.append("    IF i_SPC_ShotPointer > 50 THEN")
    lines.append("        i_SPC_ShotPointer := 1;")
    lines.append("    END_IF;")
    lines.append("    IF i_SPC_ValidShotCount < 50 THEN")
    lines.append("        i_SPC_ValidShotCount := i_SPC_ValidShotCount + 1;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Unrolled Mean Calculations across 50 buffer slots
    lines.append("(* Unrolled Arithmetic Mean Calculation for 50-Shot Quality Buffers *)")
    lines.append("r_SPC_FastVel_Mean := (0.02) * (")
    lines.append("    " + " + ".join([f"r_Buf_FastVel_{s:02d}" for s in range(1, 26)]) + " +")
    lines.append("    " + " + ".join([f"r_Buf_FastVel_{s:02d}" for s in range(26, 51)]) + ");")
    lines.append("")
    lines.append("r_SPC_IntensP_Mean := (0.02) * (")
    lines.append("    " + " + ".join([f"r_Buf_IntensP_{s:02d}" for s in range(1, 26)]) + " +")
    lines.append("    " + " + ".join([f"r_Buf_IntensP_{s:02d}" for s in range(26, 51)]) + ");")
    lines.append("")
    lines.append("r_SPC_Biscuit_Mean := (0.02) * (")
    lines.append("    " + " + ".join([f"r_Buf_Biscuit_{s:02d}" for s in range(1, 26)]) + " +")
    lines.append("    " + " + ".join([f"r_Buf_Biscuit_{s:02d}" for s in range(26, 51)]) + ");")
    lines.append("")
    lines.append("r_SPC_Vacuum_Mean := (0.02) * (")
    lines.append("    " + " + ".join([f"r_Buf_Vacuum_{s:02d}" for s in range(1, 26)]) + " +")
    lines.append("    " + " + ".join([f"r_Buf_Vacuum_{s:02d}" for s in range(26, 51)]) + ");")
    lines.append("")

    # Unrolled Standard Deviation & Variance
    lines.append("(* Unrolled Sample Variance & Standard Deviation Calculations *)")
    lines.append("r_Temp_Sum := 0.0;")
    for s in range(1, 51):
        lines.append(f"r_Temp_Diff := r_Buf_FastVel_{s:02d} - r_SPC_FastVel_Mean;")
        lines.append(f"r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);")
    lines.append("r_SPC_FastVel_StdDev := SQRT(r_Temp_Sum / 49.0);")
    lines.append("")

    lines.append("r_Temp_Sum := 0.0;")
    for s in range(1, 51):
        lines.append(f"r_Temp_Diff := r_Buf_IntensP_{s:02d} - r_SPC_IntensP_Mean;")
        lines.append(f"r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);")
    lines.append("r_SPC_IntensP_StdDev := SQRT(r_Temp_Sum / 49.0);")
    lines.append("")

    lines.append("r_Temp_Sum := 0.0;")
    for s in range(1, 51):
        lines.append(f"r_Temp_Diff := r_Buf_Biscuit_{s:02d} - r_SPC_Biscuit_Mean;")
        lines.append(f"r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);")
    lines.append("r_SPC_Biscuit_StdDev := SQRT(r_Temp_Sum / 49.0);")
    lines.append("")

    lines.append("r_Temp_Sum := 0.0;")
    for s in range(1, 51):
        lines.append(f"r_Temp_Diff := r_Buf_Vacuum_{s:02d} - r_SPC_Vacuum_Mean;")
        lines.append(f"r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);")
    lines.append("r_SPC_Vacuum_StdDev := SQRT(r_Temp_Sum / 49.0);")
    lines.append("")

    # Real-Time Process Capability Cpk and Cp
    lines.append("(* Real-Time Process Capability (Cp & Cpk) Calculations *)")
    lines.append("(* Metric 1: Peak Fast Shot Velocity (LSL = 9.5 m/s, USL = 11.5 m/s) *)")
    lines.append("IF r_SPC_FastVel_StdDev > 0.001 THEN")
    lines.append("    r_Temp_Val := (11.5 - r_SPC_FastVel_Mean) / (3.0 * r_SPC_FastVel_StdDev);")
    lines.append("    r_Temp_Diff := (r_SPC_FastVel_Mean - 9.5) / (3.0 * r_SPC_FastVel_StdDev);")
    lines.append("    IF r_Temp_Val < r_Temp_Diff THEN")
    lines.append("        r_SPC_Cpk_FastShotVel := r_Temp_Val;")
    lines.append("    ELSE")
    lines.append("        r_SPC_Cpk_FastShotVel := r_Temp_Diff;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    r_SPC_Cpk_FastShotVel := 1.67;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Metric 2: Intensification Pressure (LSL = 1,100 bar, USL = 1,250 bar) *)")
    lines.append("IF r_SPC_IntensP_StdDev > 0.1 THEN")
    lines.append("    r_Temp_Val := (1250.0 - r_SPC_IntensP_Mean) / (3.0 * r_SPC_IntensP_StdDev);")
    lines.append("    r_Temp_Diff := (r_SPC_IntensP_Mean - 1100.0) / (3.0 * r_SPC_IntensP_StdDev);")
    lines.append("    IF r_Temp_Val < r_Temp_Diff THEN")
    lines.append("        r_SPC_Cpk_IntensPressure := r_Temp_Val;")
    lines.append("    ELSE")
    lines.append("        r_SPC_Cpk_IntensPressure := r_Temp_Diff;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    r_SPC_Cpk_IntensPressure := 1.67;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Metric 3: Residual Biscuit Thickness (LSL = 22.0 mm, USL = 34.0 mm) *)")
    lines.append("IF r_SPC_Biscuit_StdDev > 0.05 THEN")
    lines.append("    r_Temp_Val := (34.0 - r_SPC_Biscuit_Mean) / (3.0 * r_SPC_Biscuit_StdDev);")
    lines.append("    r_Temp_Diff := (r_SPC_Biscuit_Mean - 22.0) / (3.0 * r_SPC_Biscuit_StdDev);")
    lines.append("    IF r_Temp_Val < r_Temp_Diff THEN")
    lines.append("        r_SPC_Cpk_BiscuitThickness := r_Temp_Val;")
    lines.append("    ELSE")
    lines.append("        r_SPC_Cpk_BiscuitThickness := r_Temp_Diff;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    r_SPC_Cpk_BiscuitThickness := 1.67;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Metric 4: Cavity Vacuum Level at Shot (USL = 30.0 mbar, Target = 15.0 mbar) *)")
    lines.append("IF r_SPC_Vacuum_StdDev > 0.05 THEN")
    lines.append("    r_SPC_Cpk_CavityVacuum := (30.0 - r_SPC_Vacuum_Mean) / (3.0 * r_SPC_Vacuum_StdDev);")
    lines.append("ELSE")
    lines.append("    r_SPC_Cpk_CavityVacuum := 1.67;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Reset First PLC Execution Scan Flag *)")
    lines.append("b_FirstScanInit := FALSE;")
    lines.append("")
    lines.append("END_FUNCTION_BLOCK")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase7()
    print(f"Phase 7 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
