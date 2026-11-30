#!/usr/bin/env python3
"""
scratch/walking_beam/beam_p2_tmr.py
Generates Phase 2 ST: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers
and Bumpless Degradation for Continuous Walking Beam Billet Reheating Furnace.
10 Triads:
  - Triads 1..4: Zone 1..4 Roof Refractory Thermocouples (Type S/B) [deg C]
  - Triad 5: Natural Gas Header Pressure Transmitters [mbar]
  - Triad 6: Combustion Air Blower Differential Pressure Transmitters [mbar]
  - Triad 7: In-Situ Flue Gas Zirconia O2 Analyzers [%]
  - Triads 8..10: Walking Beam Lift Left, Lift Right, and Traverse Cylinder LVDTs [mm]
"""

def generate_phase2_tmr() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE FOR 10 CRITICAL METALLURGICAL SENSOR TRIADS            *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    # Helper function to generate a complete TMR block for a sensor triad
    def make_tmr_triad(name, tag, unit, var_a, var_b, var_c, healthy_a, healthy_b, healthy_c,
                       voted_var, timer_var, fault_var, mode_var, max_disc_var, weight_a, weight_b, weight_c,
                       sanity_min, sanity_max, timeout_s, fallback_val):
        b = []
        b.append("(* ---------------------------------------------------------------------------------------------------- *)")
        b.append(f"(* SENSOR TRIAD: {name.upper()} ({unit}) *)")
        b.append(f"(* Range: {sanity_min} to {sanity_max} {unit} | Discrepancy Limit: {max_disc_var} | Timeout: {timeout_s} s *)")
        b.append("(* ---------------------------------------------------------------------------------------------------- *)")
        b.append(f"(* 1. Sanity boundary checks on raw analog channel readings *)")
        b.append(f"{healthy_a} := ({var_a} >= {sanity_min}) AND ({var_a} <= {sanity_max});")
        b.append(f"{healthy_b} := ({var_b} >= {sanity_min}) AND ({var_b} <= {sanity_max});")
        b.append(f"{healthy_c} := ({var_c} >= {sanity_min}) AND ({var_c} <= {sanity_max});")
        b.append("")
        b.append(f"(* 2. Evaluate pairwise inter-channel absolute discrepancies *)")
        b.append(f"fTemp_DiffAB := ABS({var_a} - {var_b});")
        b.append(f"fTemp_DiffBC := ABS({var_b} - {var_c});")
        b.append(f"fTemp_DiffAC := ABS({var_a} - {var_c});")
        b.append("")
        b.append(f"(* 3. Discrepancy accumulation filtering and outlier channel isolation *)")
        b.append(f"IF {healthy_a} AND {healthy_b} AND {healthy_c} THEN")
        b.append(f"    IF (fTemp_DiffAB > {max_disc_var}) OR (fTemp_DiffBC > {max_disc_var}) OR (fTemp_DiffAC > {max_disc_var}) THEN")
        b.append(f"        {timer_var} := {timer_var} + fCycleTime_s;")
        b.append(f"        IF {timer_var} >= {timeout_s} THEN")
        b.append(f"            {fault_var} := TRUE;")
        b.append(f"            (* Isolate channel with greatest cumulative divergence *)")
        b.append(f"            IF ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffAB + fTemp_DiffBC)) AND ((fTemp_DiffAB + fTemp_DiffAC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN")
        b.append(f"                {healthy_a} := FALSE;")
        b.append(f"            ELSIF ((fTemp_DiffAB + fTemp_DiffBC) > (fTemp_DiffBC + fTemp_DiffAC)) THEN")
        b.append(f"                {healthy_b} := FALSE;")
        b.append(f"            ELSE")
        b.append(f"                {healthy_c} := FALSE;")
        b.append(f"            END_IF;")
        b.append(f"        END_IF;")
        b.append(f"    ELSE")
        b.append(f"        {timer_var} := 0.0;")
        b.append(f"        {fault_var} := FALSE;")
        b.append(f"    END_IF;")
        b.append(f"END_IF;")
        b.append("")
        b.append(f"(* 4. Redundancy mode determination and bumpless voted output synthesis *)")
        b.append(f"IF {healthy_a} AND {healthy_b} AND {healthy_c} THEN")
        b.append(f"    {mode_var} := 3; (* Full 2oo3 Triple Modular Redundancy Mode *)")
        b.append(f"    IF (({var_a} >= {var_b}) AND ({var_a} <= {var_c})) OR (({var_a} >= {var_c}) AND ({var_a} <= {var_b})) THEN")
        b.append(f"        {voted_var} := {var_a};")
        b.append(f"    ELSIF (({var_b} >= {var_a}) AND ({var_b} <= {var_c})) OR (({var_b} >= {var_c}) AND ({var_b} <= {var_a})) THEN")
        b.append(f"        {voted_var} := {var_b};")
        b.append(f"    ELSE")
        b.append(f"        {voted_var} := {var_c};")
        b.append(f"    END_IF;")
        if weight_a:
            b.append(f"    {weight_a} := 0.33333;")
            b.append(f"    {weight_b} := 0.33333;")
            b.append(f"    {weight_c} := 0.33333;")
        b.append(f"ELSIF {healthy_a} AND {healthy_b} THEN")
        b.append(f"    {mode_var} := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + B) *)")
        b.append(f"    {voted_var} := ({var_a} + {var_b}) * 0.5;")
        if weight_a:
            b.append(f"    {weight_a} := 0.50000;")
            b.append(f"    {weight_b} := 0.50000;")
            b.append(f"    {weight_c} := 0.00000;")
        b.append(f"ELSIF {healthy_b} AND {healthy_c} THEN")
        b.append(f"    {mode_var} := 2; (* Degraded 1oo2 Redundancy Mode (Channels B + C) *)")
        b.append(f"    {voted_var} := ({var_b} + {var_c}) * 0.5;")
        if weight_a:
            b.append(f"    {weight_a} := 0.00000;")
            b.append(f"    {weight_b} := 0.50000;")
            b.append(f"    {weight_c} := 0.50000;")
        b.append(f"ELSIF {healthy_a} AND {healthy_c} THEN")
        b.append(f"    {mode_var} := 2; (* Degraded 1oo2 Redundancy Mode (Channels A + C) *)")
        b.append(f"    {voted_var} := ({var_a} + {var_c}) * 0.5;")
        if weight_a:
            b.append(f"    {weight_a} := 0.50000;")
            b.append(f"    {weight_b} := 0.00000;")
            b.append(f"    {weight_c} := 0.50000;")
        b.append(f"ELSIF {healthy_a} THEN")
        b.append(f"    {mode_var} := 1; (* Degraded Single Channel Mode (Channel A only) *)")
        b.append(f"    {voted_var} := {var_a};")
        if weight_a:
            b.append(f"    {weight_a} := 1.00000;")
            b.append(f"    {weight_b} := 0.00000;")
            b.append(f"    {weight_c} := 0.00000;")
        b.append(f"ELSIF {healthy_b} THEN")
        b.append(f"    {mode_var} := 1; (* Degraded Single Channel Mode (Channel B only) *)")
        b.append(f"    {voted_var} := {var_b};")
        if weight_a:
            b.append(f"    {weight_a} := 0.00000;")
            b.append(f"    {weight_b} := 1.00000;")
            b.append(f"    {weight_c} := 0.00000;")
        b.append(f"ELSIF {healthy_c} THEN")
        b.append(f"    {mode_var} := 1; (* Degraded Single Channel Mode (Channel C only) *)")
        b.append(f"    {voted_var} := {var_c};")
        if weight_a:
            b.append(f"    {weight_a} := 0.00000;")
            b.append(f"    {weight_b} := 0.00000;")
            b.append(f"    {weight_c} := 1.00000;")
        b.append(f"ELSE")
        b.append(f"    {mode_var} := 0; (* Complete Sensor Failure Safe Fallback State *)")
        b.append(f"    {voted_var} := {fallback_val};")
        if weight_a:
            b.append(f"    {weight_a} := 0.00000;")
            b.append(f"    {weight_b} := 0.00000;")
            b.append(f"    {weight_c} := 0.00000;")
        b.append(f"END_IF;")
        b.append("")
        return "\n".join(b)

    # 1. Zone 1 Roof Thermocouples
    lines.append(make_tmr_triad(
        "Zone 1 Roof Thermocouples Type S/B (Recovery Zone)", "Zone1", "[deg C]",
        "fSensor_Zone1_RoofTemp_ChA", "fSensor_Zone1_RoofTemp_ChB", "fSensor_Zone1_RoofTemp_ChC",
        "bTMR_Zone1_ChA_Healthy", "bTMR_Zone1_ChB_Healthy", "bTMR_Zone1_ChC_Healthy",
        "fTMR_Zone1_Voted_degC", "tTMR_Zone1_DiscrepTimer", "bTMR_Zone1_DiscrepFault",
        "nTMR_Zone1_DegradedMode", "fTMR_Zone1_MaxDiscrepancy_degC",
        "fTMR_Zone1_SensorWeight_ChA", "fTMR_Zone1_SensorWeight_ChB", "fTMR_Zone1_SensorWeight_ChC",
        "50.0", "1350.0", "0.500", "800.0"
    ))
    lines.append("fStatus_Zone1_Temp_degC := fTMR_Zone1_Voted_degC;")
    lines.append("")

    # 2. Zone 2 Roof Thermocouples
    lines.append(make_tmr_triad(
        "Zone 2 Roof Thermocouples Type S/B (Pre-Heat Zone)", "Zone2", "[deg C]",
        "fSensor_Zone2_RoofTemp_ChA", "fSensor_Zone2_RoofTemp_ChB", "fSensor_Zone2_RoofTemp_ChC",
        "bTMR_Zone2_ChA_Healthy", "bTMR_Zone2_ChB_Healthy", "bTMR_Zone2_ChC_Healthy",
        "fTMR_Zone2_Voted_degC", "tTMR_Zone2_DiscrepTimer", "bTMR_Zone2_DiscrepFault",
        "nTMR_Zone2_DegradedMode", "fTMR_Zone2_MaxDiscrepancy_degC",
        "fTMR_Zone2_SensorWeight_ChA", "fTMR_Zone2_SensorWeight_ChB", "fTMR_Zone2_SensorWeight_ChC",
        "50.0", "1350.0", "0.500", "1000.0"
    ))
    lines.append("fStatus_Zone2_Temp_degC := fTMR_Zone2_Voted_degC;")
    lines.append("")

    # 3. Zone 3 Roof Thermocouples
    lines.append(make_tmr_triad(
        "Zone 3 Roof Thermocouples Type S/B (Main Heating Zone)", "Zone3", "[deg C]",
        "fSensor_Zone3_RoofTemp_ChA", "fSensor_Zone3_RoofTemp_ChB", "fSensor_Zone3_RoofTemp_ChC",
        "bTMR_Zone3_ChA_Healthy", "bTMR_Zone3_ChB_Healthy", "bTMR_Zone3_ChC_Healthy",
        "fTMR_Zone3_Voted_degC", "tTMR_Zone3_DiscrepTimer", "bTMR_Zone3_DiscrepFault",
        "nTMR_Zone3_DegradedMode", "fTMR_Zone3_MaxDiscrepancy_degC",
        "fTMR_Zone3_SensorWeight_ChA", "fTMR_Zone3_SensorWeight_ChB", "fTMR_Zone3_SensorWeight_ChC",
        "50.0", "1350.0", "0.500", "1200.0"
    ))
    lines.append("fStatus_Zone3_Temp_degC := fTMR_Zone3_Voted_degC;")
    lines.append("")

    # 4. Zone 4 Roof Thermocouples
    lines.append(make_tmr_triad(
        "Zone 4 Roof Thermocouples Type S/B (Equalizing Soaking Zone)", "Zone4", "[deg C]",
        "fSensor_Zone4_RoofTemp_ChA", "fSensor_Zone4_RoofTemp_ChB", "fSensor_Zone4_RoofTemp_ChC",
        "bTMR_Zone4_ChA_Healthy", "bTMR_Zone4_ChB_Healthy", "bTMR_Zone4_ChC_Healthy",
        "fTMR_Zone4_Voted_degC", "tTMR_Zone4_DiscrepTimer", "bTMR_Zone4_DiscrepFault",
        "nTMR_Zone4_DegradedMode", "fTMR_Zone4_MaxDiscrepancy_degC",
        "fTMR_Zone4_SensorWeight_ChA", "fTMR_Zone4_SensorWeight_ChB", "fTMR_Zone4_SensorWeight_ChC",
        "50.0", "1350.0", "0.500", "1240.0"
    ))
    lines.append("fStatus_Zone4_Temp_degC := fTMR_Zone4_Voted_degC;")
    lines.append("")

    # 5. Natural Gas Header Pressure Transmitters
    lines.append(make_tmr_triad(
        "Natural Gas Supply Header Pressure Transmitters", "GasPres", "[mbar]",
        "fSensor_GasHeaderPressure_ChA", "fSensor_GasHeaderPressure_ChB", "fSensor_GasHeaderPressure_ChC",
        "bTMR_GasPres_ChA_Healthy", "bTMR_GasPres_ChB_Healthy", "bTMR_GasPres_ChC_Healthy",
        "fTMR_GasPres_Voted_mbar", "tTMR_GasPres_DiscrepTimer", "bTMR_GasPres_DiscrepFault",
        "nTMR_GasPres_DegradedMode", "fTMR_GasPres_MaxDiscrepancy_mbar",
        "fTMR_GasPres_SensorWeight_ChA", "fTMR_GasPres_SensorWeight_ChB", "fTMR_GasPres_SensorWeight_ChC",
        "20.0", "300.0", "0.100", "150.0"
    ))

    # 6. Combustion Air Blower Differential Pressure
    lines.append(make_tmr_triad(
        "Combustion Air Main Supply Blower Differential Pressure", "AirDiff", "[mbar]",
        "fSensor_AirDiffPressure_ChA", "fSensor_AirDiffPressure_ChB", "fSensor_AirDiffPressure_ChC",
        "bTMR_AirDiff_ChA_Healthy", "bTMR_AirDiff_ChB_Healthy", "bTMR_AirDiff_ChC_Healthy",
        "fTMR_AirDiff_Voted_mbar", "tTMR_AirDiff_DiscrepTimer", "bTMR_AirDiff_DiscrepFault",
        "nTMR_AirDiff_DegradedMode", "fTMR_AirDiff_MaxDiscrepancy_mbar",
        "fTMR_AirDiff_SensorWeight_ChA", "fTMR_AirDiff_SensorWeight_ChB", "fTMR_AirDiff_SensorWeight_ChC",
        "5.0", "100.0", "0.200", "45.0"
    ))

    # 7. In-Situ Flue Gas Zirconia O2 Analyzers
    lines.append(make_tmr_triad(
        "In-Situ Zirconium Oxide Flue Gas Oxygen Analyzers", "FlueO2", "[%]",
        "fSensor_FlueGasO2_ChA", "fSensor_FlueGasO2_ChB", "fSensor_FlueGasO2_ChC",
        "bTMR_FlueO2_ChA_Healthy", "bTMR_FlueO2_ChB_Healthy", "bTMR_FlueO2_ChC_Healthy",
        "fTMR_FlueO2_Voted_Pct", "tTMR_FlueO2_DiscrepTimer", "bTMR_FlueO2_DiscrepFault",
        "nTMR_FlueO2_DegradedMode", "fTMR_FlueO2_MaxDiscrepancy_Pct",
        "fTMR_FlueO2_SensorWeight_ChA", "fTMR_FlueO2_SensorWeight_ChB", "fTMR_FlueO2_SensorWeight_ChC",
        "0.10", "15.00", "0.500", "2.00"
    ))
    lines.append("fStatus_FlueGasAvgO2_Pct := fTMR_FlueO2_Voted_Pct;")
    lines.append("(* Real-time stoichiometric excess air ratio lambda calculation *)")
    lines.append("IF fTMR_FlueO2_Voted_Pct < 20.90 THEN")
    lines.append("    fStatus_ExcessAirRatio_Lambda := 20.90 / (20.90 - fTMR_FlueO2_Voted_Pct);")
    lines.append("ELSE")
    lines.append("    fStatus_ExcessAirRatio_Lambda := 1.000;")
    lines.append("END_IF;")
    lines.append("")

    # 8. Hydraulic Walking Beam Lift Left LVDT
    lines.append(make_tmr_triad(
        "Hydraulic Walking Beam Lift Left Cylinder LVDT Position", "LiftL", "[mm]",
        "fSensor_BeamLiftLeft_Pos_ChA", "fSensor_BeamLiftLeft_Pos_ChB", "fSensor_BeamLiftLeft_Pos_ChC",
        "bTMR_LiftL_ChA_Healthy", "bTMR_LiftL_ChB_Healthy", "bTMR_LiftL_ChC_Healthy",
        "fTMR_LiftL_Voted_mm", "tTMR_LiftL_DiscrepTimer", "bTMR_LiftL_DiscrepFault",
        "nTMR_LiftL_DegradedMode", "fTMR_LiftL_MaxDiscrepancy_mm",
        None, None, None,
        "-10.0", "150.0", "0.050", "0.0"
    ))
    lines.append("fStatus_BeamLiftLeft_Pos_mm := fTMR_LiftL_Voted_mm;")
    lines.append("")

    # 9. Hydraulic Walking Beam Lift Right LVDT
    lines.append(make_tmr_triad(
        "Hydraulic Walking Beam Lift Right Cylinder LVDT Position", "LiftR", "[mm]",
        "fSensor_BeamLiftRight_Pos_ChA", "fSensor_BeamLiftRight_Pos_ChB", "fSensor_BeamLiftRight_Pos_ChC",
        "bTMR_LiftR_ChA_Healthy", "bTMR_LiftR_ChB_Healthy", "bTMR_LiftR_ChC_Healthy",
        "fTMR_LiftR_Voted_mm", "tTMR_LiftR_DiscrepTimer", "bTMR_LiftR_DiscrepFault",
        "nTMR_LiftR_DegradedMode", "fTMR_LiftR_MaxDiscrepancy_mm",
        None, None, None,
        "-10.0", "150.0", "0.050", "0.0"
    ))
    lines.append("fStatus_BeamLiftRight_Pos_mm := fTMR_LiftR_Voted_mm;")
    lines.append("")

    # 10. Hydraulic Walking Beam Traverse LVDT
    lines.append(make_tmr_triad(
        "Hydraulic Walking Beam Longitudinal Traverse Cylinder LVDT", "Trav", "[mm]",
        "fSensor_BeamTraverse_Pos_ChA", "fSensor_BeamTraverse_Pos_ChB", "fSensor_BeamTraverse_Pos_ChC",
        "bTMR_Trav_ChA_Healthy", "bTMR_Trav_ChB_Healthy", "bTMR_Trav_ChC_Healthy",
        "fTMR_Trav_Voted_mm", "tTMR_Trav_DiscrepTimer", "bTMR_Trav_DiscrepFault",
        "nTMR_Trav_DegradedMode", "fTMR_Trav_MaxDiscrepancy_mm",
        None, None, None,
        "-20.0", "350.0", "0.050", "0.0"
    ))
    lines.append("fStatus_BeamTraverse_Pos_mm := fTMR_Trav_Voted_mm;")
    lines.append("")

    # Hydraulic Skew Tilt Error Evaluation
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* HYDRAULIC WALKING BEAM SKEW TILT DEFLECTION & POSITION DATUM EVALUATION                            *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("fSkewError_mm := fTMR_LiftL_Voted_mm - fTMR_LiftR_Voted_mm;")
    lines.append("fStatus_BeamSkewTilt_mm := fSkewError_mm;")
    lines.append("bStatus_BeamInLowerDatum := (fTMR_LiftL_Voted_mm <= 3.0) AND (fTMR_LiftR_Voted_mm <= 3.0);")
    lines.append("bStatus_BeamInUpperDatum := (fTMR_LiftL_Voted_mm >= (fRecipe_BeamLiftStroke_mm - 3.0)) AND (fTMR_LiftR_Voted_mm >= (fRecipe_BeamLiftStroke_mm - 3.0));")
    lines.append("bStatus_BeamInForwardLimit := fTMR_Trav_Voted_mm >= (fRecipe_BeamTraverseStroke_mm - 5.0);")
    lines.append("bStatus_BeamInReverseLimit := fTMR_Trav_Voted_mm <= 5.0;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_phase2_tmr()
    print(f"Generated P2 TMR: {len(txt):,} characters, {len(txt.splitlines())} lines.")
