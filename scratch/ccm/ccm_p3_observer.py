# scratch/ccm/ccm_p3_observer.py
# -*- coding: utf-8 -*-
"""
Module 3: Phase 2 First-Principles Cyber-Physical Observer
Includes:
- 8x8 State-Space Matrix Multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k)
- Mold Copper Plate Heat Flux & Breakout Early Warning System (BOEW)
  64-Thermocouple Ring Buffer History, Derivative, Dip-Surge Inversion Wave Tracking
- Strand Shell Solidification Growth Profile (s(t) = K_solid * sqrt(t)) & Liquid Crater End
- High-Frequency Non-Sinusoidal Hydraulic Mold Oscillator Waveform Tracking & Negative Strip Time
- 10-Zone Secondary Air-Mist Dynamic Water Spray Distribution & Nozzle Clog Diagnostics
"""

def generate_phase2_observer():
    lines = []
    lines.append("(* ======================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & METALLURGY DYNAMICS    *)")
    lines.append("(* ======================================================================================= *)")
    lines.append("")

    # -------------------------------------------------------------------------
    # 2.1 State-Space State Estimation: x_{k+1} = A*x_k + B*u_k
    # -------------------------------------------------------------------------
    lines.append("(* --- SECTION 2.1: DISCRETE STATE PROPAGATION (x[k+1] = A * x[k] + B * u[k]) --- *)")
    lines.append("(* Unrolled Matrix Propagation for 8 Continuous Casting State Variables *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Current[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Current[{m}])" for m in range(1, 5)])
        lines.append(f"aX_Current[{i}] := {a_terms} +")
        lines.append(f"                  {b_terms};")
    lines.append("")

    lines.append("(* --- SECTION 2.2: SENSOR OBSERVATION RESIDUAL & OUTPUT ESTIMATE (y[k] = C*x + D*u) --- *)")
    for i in range(1, 5):
        c_terms = " + ".join([f"(mC_Matrix[{i}, {j}] * aX_Current[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(mD_Matrix[{i}, {m}] * aU_Current[{m}])" for m in range(1, 5)])
        lines.append(f"rTemp{i} := {c_terms} + {d_terms};")
    lines.append("")

    lines.append("(* Sensor Innovation Fusion into Observer States *)")
    lines.append("aX_Current[1] := (0.75 * aX_Current[1]) + (0.25 * (rVoted_Mold_Level_mm - rMold_Level_Setpoint_mm));")
    lines.append("aX_Current[3] := (0.80 * aX_Current[3]) + (0.20 * (rVoted_Osc_LVDT_mm - rOsc_Instantaneous_Pos_mm));")
    lines.append("aX_Current[8] := (0.85 * aX_Current[8]) + (0.15 * (rVoted_Strand_Speed_m_min - rStrand_Speed_Setpoint_m_min));")
    lines.append("")

    # -------------------------------------------------------------------------
    # 2.3 Mold Copper Plate Heat Flux Calculation
    # -------------------------------------------------------------------------
    lines.append("(* --- SECTION 2.3: MOLD COPPER PLATE TOTAL HEAT FLUX EXTRACTION --- *)")
    lines.append("(* Q = (m_dot * c_p * Delta_T) / Area_copper *)")
    lines.append("(* Mass flow rate of cooling water: m_dot = Flow [l/min] / 60.0 [kg/s] *)")
    lines.append("(* Copper surface area: 4 faces * (Width [m] * Effective Length [m]) *)")
    lines.append("rTemp1 := (rMold_WaterFlowRate_lpm / 60.0) * 4.186 * rVoted_Mold_DeltaT_degC; (* Heat extracted [kW] *)")
    lines.append("rTemp2 := 4.0 * (rBillet_Section_Width_mm / 1000.0) * rMold_Effective_Length_m; (* Total mold area [m2] *)")
    lines.append("IF rTemp2 > 0.05 THEN")
    lines.append("    rMold_HeatFlux_Avg_kW_m2 := rTemp1 / rTemp2;")
    lines.append("ELSE")
    lines.append("    rMold_HeatFlux_Avg_kW_m2 := 1250.0; (* Failsafe fallback heat flux *)")
    lines.append("END_IF;")
    lines.append("aX_Current[7] := rMold_HeatFlux_Avg_kW_m2;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 2.4 Solidification Shell Thickness & Liquid Crater End
    # -------------------------------------------------------------------------
    lines.append("(* --- SECTION 2.4: SOLIDIFICATION SHELL THICKNESS & CRATER END PROFILE --- *)")
    lines.append("(* Shell thickness growth law: s(t) = K * sqrt(t) [mm] *)")
    lines.append("IF rVoted_Strand_Speed_m_min > 0.05 THEN")
    lines.append("    (* Mold dwell time: t_mold = Mold_Length / Casting_Speed [min] *)")
    lines.append("    rTemp1 := rMold_Effective_Length_m / rVoted_Strand_Speed_m_min; (* Dwell time in mold [min] *)")
    lines.append("    IF rTemp1 > 0.001 THEN")
    lines.append("        rShell_Thickness_Exit_mm := rK_Solidification_Const * SQRT(rTemp1);")
    lines.append("    ELSE")
    lines.append("        rShell_Thickness_Exit_mm := 12.0;")
    lines.append("    END_IF;")
    lines.append("    (* Metallurgical pool length / Liquid crater end: L_crater = (Half_Thickness / K)^2 * Speed *)")
    lines.append("    rTemp2 := (rBillet_Section_Thickness_mm * 0.5) / rK_Solidification_Const;")
    lines.append("    rLiquid_Crater_End_Pos_m := (rTemp2 * rTemp2) * rVoted_Strand_Speed_m_min;")
    lines.append("ELSE")
    lines.append("    rShell_Thickness_Exit_mm := 25.0;")
    lines.append("    rLiquid_Crater_End_Pos_m := 1.0;")
    lines.append("END_IF;")
    lines.append("aX_Current[5] := rShell_Thickness_Exit_mm;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 2.5 High-Frequency Non-Sinusoidal Hydraulic Mold Oscillator Waveform Tracking
    # -------------------------------------------------------------------------
    lines.append("(* --- SECTION 2.5: NON-SINUSOIDAL MOLD OSCILLATOR HARMONIC SYNTHESIS --- *)")
    lines.append("(* Target stroke peak-to-peak H = 2 * Stroke_Amplitude [mm] *)")
    lines.append("(* Waveform modification factor alpha = t_down / t_cycle (0.55 .. 0.70) *)")
    lines.append("IF rOsc_Frequency_Cmd_cpm > 10.0 THEN")
    lines.append("    rOsc_Angular_Velocity_rad_s := (2.0 * 3.14159265 * rOsc_Frequency_Cmd_cpm) / 60.0;")
    lines.append("    (* Advance phase angle with 1ms integration *)")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        rOsc_Phase_Angle_rad := rOsc_Phase_Angle_rad + (rOsc_Angular_Velocity_rad_s * 0.001);")
    lines.append("        IF rOsc_Phase_Angle_rad >= 6.2831853 THEN")
    lines.append("            rOsc_Phase_Angle_rad := rOsc_Phase_Angle_rad - 6.2831853;")
    lines.append("            (* Reset cycle sample counters for negative strip time computation *)")
    lines.append("            IF nOsc_Cycle_Sample_Count > 0 THEN")
    lines.append("                rOsc_NegativeStripTime_ms := (DINT_TO_REAL(nOsc_NegStrip_Sample_Count) / DINT_TO_REAL(nOsc_Cycle_Sample_Count)) * (60000.0 / rOsc_Frequency_Cmd_cpm);")
    lines.append("                rOsc_NegativeStripTime_Calc := rOsc_NegativeStripTime_ms;")
    lines.append("                IF rVoted_Strand_Speed_m_min > 0.1 THEN")
    lines.append("                    rOsc_NegativeStripRatio_Pct := ((rOsc_Instantaneous_Vel_mm_s - (rVoted_Strand_Speed_m_min * 1000.0 / 60.0)) / (rVoted_Strand_Speed_m_min * 1000.0 / 60.0)) * 100.0;")
    lines.append("                END_IF;")
    lines.append("            END_IF;")
    lines.append("            nOsc_Cycle_Sample_Count := 0;")
    lines.append("            nOsc_NegStrip_Sample_Count := 0;")
    lines.append("        END_IF;")
    lines.append("        nOsc_Cycle_Sample_Count := nOsc_Cycle_Sample_Count + 1;")
    lines.append("    END_IF;")
    lines.append("    ")
    lines.append("    (* Non-Sinusoidal Waveform Synthesis: Combination of Fundamental + 2nd Harmonic *)")
    lines.append("    (* Displacement: z(t) = s * (sin(omega*t) - (alpha - 0.5) * sin(2*omega*t)) *)")
    lines.append("    rTemp1 := rOsc_Stroke_Cmd_mm * 0.5; (* Stroke amplitude [mm] *)")
    lines.append("    rTemp2 := (rOsc_Waveform_Factor_Alpha - 0.50) * 0.5; (* Harmonic skew factor *)")
    lines.append("    rOsc_Instantaneous_Pos_mm := rTemp1 * (SIN(rOsc_Phase_Angle_rad) - (rTemp2 * SIN(2.0 * rOsc_Phase_Angle_rad)));")
    lines.append("    rOsc_Cylinder_Pos_Cmd_mm := rOsc_Instantaneous_Pos_mm;")
    lines.append("    ")
    lines.append("    (* Velocity: dz/dt = s * omega * (cos(omega*t) - 2 * (alpha - 0.5) * cos(2*omega*t)) *)")
    lines.append("    rOsc_Instantaneous_Vel_mm_s := rTemp1 * rOsc_Angular_Velocity_rad_s * (COS(rOsc_Phase_Angle_rad) - (2.0 * rTemp2 * COS(2.0 * rOsc_Phase_Angle_rad)));")
    lines.append("    ")
    lines.append("    (* Acceleration: d2z/dt2 = -s * omega^2 * (sin(omega*t) - 4 * (alpha - 0.5) * sin(2*omega*t)) *)")
    lines.append("    rOsc_Instantaneous_Acc_mm_s2 := -rTemp1 * (rOsc_Angular_Velocity_rad_s * rOsc_Angular_Velocity_rad_s) * (SIN(rOsc_Phase_Angle_rad) - (4.0 * rTemp2 * SIN(2.0 * rOsc_Phase_Angle_rad)));")
    lines.append("    ")
    lines.append("    (* Check for Negative Strip Condition: V_mold_down > V_cast *)")
    lines.append("    (* Convention: Positive downward velocity *)")
    lines.append("    IF bClock_Pulse_1ms THEN")
    lines.append("        IF (-rOsc_Instantaneous_Vel_mm_s) > (rVoted_Strand_Speed_m_min * 1000.0 / 60.0) THEN")
    lines.append("            nOsc_NegStrip_Sample_Count := nOsc_NegStrip_Sample_Count + 1;")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rOsc_Instantaneous_Pos_mm := 0.0;")
    lines.append("    rOsc_Instantaneous_Vel_mm_s := 0.0;")
    lines.append("    rOsc_Instantaneous_Acc_mm_s2 := 0.0;")
    lines.append("    rOsc_Cylinder_Pos_Cmd_mm := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 2.6 Breakout Early Warning System (BOEW) 64 Thermocouples Cross-Correlation
    # -------------------------------------------------------------------------
    lines.append("(* --- SECTION 2.6: BREAKOUT EARLY WARNING SYSTEM (BOEW) THERMAL WAVE TRACKING --- *)")
    lines.append("(* 64 Copper Plate Embedded Thermocouples (4 Faces x 4 Rows x 4 Columns) *)")
    lines.append("(* Sticker Defect Mechanism: Meniscus Shell Sticking -> Dip then Surge Wave propagating downward *)")
    lines.append("IF bClock_Pulse_10ms THEN")
    lines.append("    (* Shift History Ring Buffer & Calculate First Derivatives for All 64 Channels *)")
    for tc in range(1, 65):
        # Shift ring buffer 10 -> 9 -> ... -> 1
        lines.append(f"    aTC_History_degC[{tc}, 10] := aTC_History_degC[{tc}, 9];")
        lines.append(f"    aTC_History_degC[{tc}, 9] := aTC_History_degC[{tc}, 8];")
        lines.append(f"    aTC_History_degC[{tc}, 8] := aTC_History_degC[{tc}, 7];")
        lines.append(f"    aTC_History_degC[{tc}, 7] := aTC_History_degC[{tc}, 6];")
        lines.append(f"    aTC_History_degC[{tc}, 6] := aTC_History_degC[{tc}, 5];")
        lines.append(f"    aTC_History_degC[{tc}, 5] := aTC_History_degC[{tc}, 4];")
        lines.append(f"    aTC_History_degC[{tc}, 4] := aTC_History_degC[{tc}, 3];")
        lines.append(f"    aTC_History_degC[{tc}, 3] := aTC_History_degC[{tc}, 2];")
        lines.append(f"    aTC_History_degC[{tc}, 2] := aTC_History_degC[{tc}, 1];")
        lines.append(f"    aTC_History_degC[{tc}, 1] := aMold_TC_Raw_degC[{tc}];")
        lines.append(f"    (* Rate of change dT/dt over 100ms window [deg C/s] *)")
        lines.append(f"    aTC_Derivative_degC_s[{tc}] := (aMold_TC_Raw_degC[{tc}] - aTC_History_degC[{tc}, 10]) * 10.0;")
        lines.append(f"    (* Check Initial Temperature Dip Below Baseline *)")
        lines.append(f"    IF (aTC_Baseline_Temp_degC[{tc}] - aMold_TC_Raw_degC[{tc}]) > rBOEW_Threshold_TempDip_degC THEN")
        lines.append(f"        IF NOT aTC_InvertedWave_Detected[{tc}] THEN")
        lines.append(f"            aTC_InvertedWave_Detected[{tc}] := TRUE;")
        lines.append(f"            aTC_WaveStartTime_ms[{tc}] := nFSM_DwellTimer_ms;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Check Subsequent Steep Temperature Surge *)")
        lines.append(f"    IF aTC_InvertedWave_Detected[{tc}] AND ((aMold_TC_Raw_degC[{tc}] - aTC_Baseline_Temp_degC[{tc}]) > rBOEW_Threshold_TempSurge_degC) THEN")
        lines.append(f"        (* Active Sticker Thermal Surge in progress on TC {tc} *)")
        lines.append(f"        nBOEW_Suspect_TC_Channel := {tc};")
        lines.append(f"    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Cross-row propagation speed check:
    # 4 Faces: Face 1: TCs 1..16, Face 2: TCs 17..32, Face 3: TCs 33..48, Face 4: TCs 49..64.
    # In each face, Row 1 = col 1..4 (e.g. 1,2,3,4), Row 2 = col 1..4 (e.g. 5,6,7,8), Row 3 = col 1..4 (9,10,11,12), Row 4 = col 1..4 (13,14,15,16).
    # Pairwise column pairs: (1, 5), (2, 6), (3, 7), (4, 8) and (5, 9), (6, 10), etc.
    # Vertical distance between thermocouple rows is delta_z = 0.12 m (120 mm).
    lines.append("(* --- SECTION 2.7: BOEW CROSS-ROW INVERSE WAVE PROPAGATION VELOCITY TRACKING --- *)")
    lines.append("(* Vertical spacing between thermocouple rows: Delta_z = 0.120 m [m] *)")
    for face in range(4):
        offset = face * 16
        for col in range(1, 5):
            tc_row1 = offset + col
            tc_row2 = offset + col + 4
            tc_row3 = offset + col + 8
            tc_row4 = offset + col + 12
            lines.append(f"(* Face {face+1}, Column {col}: Pair Row 1 (TC {tc_row1}) -> Row 2 (TC {tc_row2}) *)")
            lines.append(f"IF aTC_InvertedWave_Detected[{tc_row1}] AND aTC_InvertedWave_Detected[{tc_row2}] THEN")
            lines.append(f"    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[{tc_row2}] - aTC_WaveStartTime_ms[{tc_row1}]) * 0.001; (* Elapsed time dt [s] *)")
            lines.append(f"    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN")
            lines.append(f"        rTemp2 := 0.120 / rTemp1; (* Wave velocity V_prop = dz / dt [m/s] *)")
            lines.append(f"        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN")
            lines.append(f"            (* Defect velocity matches downward strand withdrawal: CONFIRMED STICKER BREAKOUT WAVE *)")
            lines.append(f"            bBOEW_Sticker_Warning_Latched := TRUE;")
            lines.append(f"            rBOEW_PropagationVelocity_m_s := rTemp2;")
            lines.append(f"            nBOEW_Suspect_TC_Channel := {tc_row2};")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
            lines.append(f"(* Face {face+1}, Column {col}: Pair Row 2 (TC {tc_row2}) -> Row 3 (TC {tc_row3}) *)")
            lines.append(f"IF aTC_InvertedWave_Detected[{tc_row2}] AND aTC_InvertedWave_Detected[{tc_row3}] THEN")
            lines.append(f"    rTemp1 := DINT_TO_REAL(aTC_WaveStartTime_ms[{tc_row3}] - aTC_WaveStartTime_ms[{tc_row2}]) * 0.001;")
            lines.append(f"    IF rTemp1 > 0.50 AND rTemp1 < 15.0 THEN")
            lines.append(f"        rTemp2 := 0.120 / rTemp1;")
            lines.append(f"        IF rTemp2 >= rBOEW_Min_Propagation_Speed AND rTemp2 <= rBOEW_Max_Propagation_Speed THEN")
            lines.append(f"            bBOEW_Sticker_Warning_Latched := TRUE;")
            lines.append(f"            rBOEW_PropagationVelocity_m_s := rTemp2;")
            lines.append(f"            nBOEW_Suspect_TC_Channel := {tc_row3};")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
    lines.append("")

    # -------------------------------------------------------------------------
    # 2.8 Secondary Air-Mist Cooling Dynamic Distribution (10 Zones)
    # -------------------------------------------------------------------------
    lines.append("(* --- SECTION 2.8: SECONDARY AIR-MIST COOLING METALLURGICAL WATER DISTRIBUTION --- *)")
    lines.append("(* Dynamic Flow: Q_zone = SpecificWaterRatio * BilletMassFlow + PyrometerFeedbackBias *)")
    lines.append("(* Billet Mass Flow rate: m_dot_billet = Area * Density * Casting_Speed *)")
    lines.append("(* Steel Density rho = 7850 kg/m3. Area = Width [m] * Thickness [m] *)")
    lines.append("rTemp1 := (rBillet_Section_Width_mm / 1000.0) * (rBillet_Section_Thickness_mm / 1000.0) * 7850.0; (* kg per meter [kg/m] *)")
    lines.append("rTemp2 := rTemp1 * (rVoted_Strand_Speed_m_min / 60.0); (* Strand production throughput [kg/s] *)")
    lines.append("")
    for z in range(1, 11):
        lines.append(f"(* Secondary Cooling Zone {z} Dynamic Water & Air Distribution *)")
        lines.append(f"aSecCool_WaterSetpoint_lpm[{z}] := (aSecCool_SpecificWaterRatio[{z}] * rTemp2 * 60.0);")
        lines.append(f"(* Closed-Loop Surface Temperature Pyrometer Correction (Target 950 - 750 deg C tapering) *)")
        target_temp = 980.0 - (z * 22.0)
        lines.append(f"rTemp3 := aSecCool_SlabSurfaceTemp_degC[{z}] - {target_temp:.1f}; (* Temp Error *)")
        lines.append(f"IF rTemp3 > 15.0 THEN")
        lines.append(f"    aSecCool_WaterSetpoint_lpm[{z}] := aSecCool_WaterSetpoint_lpm[{z}] + (rTemp3 * 0.35); (* Overheating: add spray *)")
        lines.append(f"ELSIF rTemp3 < -15.0 THEN")
        lines.append(f"    aSecCool_WaterSetpoint_lpm[{z}] := aSecCool_WaterSetpoint_lpm[{z}] + (rTemp3 * 0.25); (* Undercooling: trim spray *)")
        lines.append(f"END_IF;")
        lines.append(f"(* Clamp Water Setpoint between physical nozzle limits *)")
        lines.append(f"IF aSecCool_WaterSetpoint_lpm[{z}] < rWaterSpray_Min_lpm THEN")
        lines.append(f"    aSecCool_WaterSetpoint_lpm[{z}] := rWaterSpray_Min_lpm;")
        lines.append(f"ELSIF aSecCool_WaterSetpoint_lpm[{z}] > rWaterSpray_Max_lpm THEN")
        lines.append(f"    aSecCool_WaterSetpoint_lpm[{z}] := rWaterSpray_Max_lpm;")
        lines.append(f"END_IF;")
        lines.append(f"aSecCool_WaterValve_Cmd_Pct[{z}] := (aSecCool_WaterSetpoint_lpm[{z}] / rWaterSpray_Max_lpm) * 100.0;")
        lines.append(f"")
        lines.append(f"(* Air Atomization Pressure Tracking Setpoint: P_air = 2.0 bar + (Water_Flow / 100.0) * 1.5 bar *)")
        lines.append(f"aSecCool_AirSetpoint_bar[{z}] := 2.0 + (aSecCool_WaterSetpoint_lpm[{z}] * 0.015);")
        lines.append(f"IF aSecCool_AirSetpoint_bar[{z}] > 6.0 THEN")
        lines.append(f"    aSecCool_AirSetpoint_bar[{z}] := 6.0;")
        lines.append(f"END_IF;")
        lines.append(f"aSecCool_AirValve_Cmd_Pct[{z}] := (aSecCool_AirSetpoint_bar[{z}] / 6.0) * 100.0;")
        lines.append(f"")
        lines.append(f"(* Nozzle Clogging Hydraulic Diagnostics: High Air Press + Low Water Flow *)")
        lines.append(f"IF (aSecCool_AirPress_Act_bar[{z}] > (aSecCool_AirSetpoint_bar[{z}] + 1.2)) AND (aSecCool_WaterFlow_Act_lpm[{z}] < (aSecCool_WaterSetpoint_lpm[{z}] * 0.65)) THEN")
        lines.append(f"    aSecCool_NozzleClogged_Flag[{z}] := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    aSecCool_NozzleClogged_Flag[{z}] := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase2_observer()
    print(f"Phase 2 Observer length: {len(content):,} characters, {len(content.splitlines()):,} lines.")
