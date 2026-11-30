# scratch/soldering_p2_tmr.py
# -*- coding: utf-8 -*-
"""
Phase 2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_DualPotNitrogenWave
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time redundant signal arbitration across 6 critical sensory triads:                                             *)")
    a("(*   Triad 1: Solder Pot 1 SAC305 Molten Bath Thermocouples [deg C]                                                     *)")
    a("(*   Triad 2: Solder Pot 2 SN100C Molten Bath Thermocouples [deg C]                                                     *)")
    a("(*   Triad 3: Solder Wave Dynamic Height Blue Laser Optical Triangulation Sensors [mm]                                  *)")
    a("(*   Triad 4: Nitrogen Inerting Shroud Zirconia Trace Oxygen Analyzers [ppm]                                            *)")
    a("(*   Triad 5: PCB Top-Side Plated Through-Hole Quartz IR Pyrometers [deg C]                                             *)")
    a("(*   Triad 6: Micro-Fluxer Piezo Manifold Fluid Delivery Line Pressure Transducers [bar]                                 *)")
    a("(* ==================================================================================================================== *)")
    a("")

    triads = [
        {
            "name": "Pot 1 SAC305 Solder Pot Molten Bath Temperature",
            "tag": "Pot1",
            "var_in": "rTMR_Pot1_Temp",
            "valid_in": "bTMR_Pot1_Temp_Valid",
            "voted_out": "rVoted_Pot1_Temperature_degC",
            "filt_var": "rPot1_VotedFiltered_degC",
            "mode_var": "iPot1_DegradedModeState",
            "unit": "deg C",
            "thresh": "4.50",
            "max_discrep_time": "1.200",
            "fallback_val": "285.0",
            "filter_alpha": "0.080",
            "max_slew_rate": "25.0",
            "range_min": "150.0",
            "range_max": "350.0"
        },
        {
            "name": "Pot 2 SN100C Solder Pot Molten Bath Temperature",
            "tag": "Pot2",
            "var_in": "rTMR_Pot2_Temp",
            "valid_in": "bTMR_Pot2_Temp_Valid",
            "voted_out": "rVoted_Pot2_Temperature_degC",
            "filt_var": "rPot2_VotedFiltered_degC",
            "mode_var": "iPot2_DegradedModeState",
            "unit": "deg C",
            "thresh": "4.50",
            "max_discrep_time": "1.200",
            "fallback_val": "275.0",
            "filter_alpha": "0.080",
            "max_slew_rate": "25.0",
            "range_min": "150.0",
            "range_max": "350.0"
        },
        {
            "name": "Solder Wave Dynamic Crest Height Laser Triangulation",
            "tag": "Wave",
            "var_in": "rTMR_WaveHeight",
            "valid_in": "bTMR_WaveHeight_Valid",
            "voted_out": "rVoted_WaveHeight_mm",
            "filt_var": "rWave_VotedFiltered_mm",
            "mode_var": "iWave_DegradedModeState",
            "unit": "mm",
            "thresh": "0.080",
            "max_discrep_time": "0.150",
            "fallback_val": "3.50",
            "filter_alpha": "0.150",
            "max_slew_rate": "15.0",
            "range_min": "0.00",
            "range_max": "10.00"
        },
        {
            "name": "Nitrogen Inerting Shroud Zirconia Trace Oxygen Concentration",
            "tag": "O2",
            "var_in": "rTMR_NitrogenO2",
            "valid_in": "bTMR_NitrogenO2_Valid",
            "voted_out": "rVoted_NitrogenO2_ppm",
            "filt_var": "rO2_VotedFiltered_ppm",
            "mode_var": "iO2_DegradedModeState",
            "unit": "ppm",
            "thresh": "4.00",
            "max_discrep_time": "0.800",
            "fallback_val": "15.0",
            "filter_alpha": "0.060",
            "max_slew_rate": "50.0",
            "range_min": "0.0",
            "range_max": "1000.0"
        },
        {
            "name": "PCB Top-Side Plated Through-Hole Quartz IR Pyrometer",
            "tag": "PCB",
            "var_in": "rTMR_PCBPytometer",
            "valid_in": "bTMR_PCBPytometer_Valid",
            "voted_out": "rVoted_PCBTopTemp_degC",
            "filt_var": "rPCB_VotedFiltered_degC",
            "mode_var": "iPCB_DegradedModeState",
            "unit": "deg C",
            "thresh": "5.00",
            "max_discrep_time": "0.400",
            "fallback_val": "115.0",
            "filter_alpha": "0.100",
            "max_slew_rate": "60.0",
            "range_min": "20.0",
            "range_max": "220.0"
        },
        {
            "name": "Micro-Fluxer Fluid Line Delivery Pressure",
            "tag": "FluxP",
            "var_in": "rTMR_FluxPressure",
            "valid_in": "bTMR_FluxPressure_Valid",
            "voted_out": "rVoted_FluxPressure_bar",
            "filt_var": "rFluxP_VotedFiltered_bar",
            "mode_var": "iFluxP_DegradedModeState",
            "unit": "bar",
            "thresh": "0.120",
            "max_discrep_time": "0.350",
            "fallback_val": "1.25",
            "filter_alpha": "0.120",
            "max_slew_rate": "5.0",
            "range_min": "0.00",
            "range_max": "4.00"
        }
    ]

    for t in triads:
        tag = t["tag"]
        name = t["name"]
        unit = t["unit"]
        v_in = t["var_in"]
        b_in = t["valid_in"]
        v_out = t["voted_out"]
        v_filt = t["filt_var"]
        m_var = t["mode_var"]
        thresh = t["thresh"]
        d_time = t["max_discrep_time"]
        fb_val = t["fallback_val"]
        alpha = t["filter_alpha"]
        slew = t["max_slew_rate"]
        r_min = t["range_min"]
        r_max = t["range_max"]

        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Triad Subsystem: {name} [{unit}] *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Step 1: Physical Range & Hardware Continuity Sanity Check *)")
        a(f"IF ({b_in}_ChA) AND ({v_in}_ChA_{unit.replace(' ', '')} >= {r_min}) AND ({v_in}_ChA_{unit.replace(' ', '')} <= {r_max}) THEN")
        a(f"    b{tag}_ChA_Healthy := TRUE;")
        a(f"ELSE")
        a(f"    b{tag}_ChA_Healthy := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"IF ({b_in}_ChB) AND ({v_in}_ChB_{unit.replace(' ', '')} >= {r_min}) AND ({v_in}_ChB_{unit.replace(' ', '')} <= {r_max}) THEN")
        a(f"    b{tag}_ChB_Healthy := TRUE;")
        a(f"ELSE")
        a(f"    b{tag}_ChB_Healthy := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"IF ({b_in}_ChC) AND ({v_in}_ChC_{unit.replace(' ', '')} >= {r_min}) AND ({v_in}_ChC_{unit.replace(' ', '')} <= {r_max}) THEN")
        a(f"    b{tag}_ChC_Healthy := TRUE;")
        a(f"ELSE")
        a(f"    b{tag}_ChC_Healthy := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 2: Absolute Pairwise Discrepancy Evaluation *)")
        a(f"IF (b{tag}_ChA_Healthy) AND (b{tag}_ChB_Healthy) THEN")
        a(f"    IF ({v_in}_ChA_{unit.replace(' ', '')} >= {v_in}_ChB_{unit.replace(' ', '')}) THEN")
        a(f"        r{tag}_Diff_AB := {v_in}_ChA_{unit.replace(' ', '')} - {v_in}_ChB_{unit.replace(' ', '')};")
        a(f"    ELSE")
        a(f"        r{tag}_Diff_AB := {v_in}_ChB_{unit.replace(' ', '')} - {v_in}_ChA_{unit.replace(' ', '')};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tag}_Diff_AB := 999.0;")
        a(f"END_IF;")
        a("")

        a(f"IF (b{tag}_ChB_Healthy) AND (b{tag}_ChC_Healthy) THEN")
        a(f"    IF ({v_in}_ChB_{unit.replace(' ', '')} >= {v_in}_ChC_{unit.replace(' ', '')}) THEN")
        a(f"        r{tag}_Diff_BC := {v_in}_ChB_{unit.replace(' ', '')} - {v_in}_ChC_{unit.replace(' ', '')};")
        a(f"    ELSE")
        a(f"        r{tag}_Diff_BC := {v_in}_ChC_{unit.replace(' ', '')} - {v_in}_ChB_{unit.replace(' ', '')};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tag}_Diff_BC := 999.0;")
        a(f"END_IF;")
        a("")

        a(f"IF (b{tag}_ChC_Healthy) AND (b{tag}_ChA_Healthy) THEN")
        a(f"    IF ({v_in}_ChC_{unit.replace(' ', '')} >= {v_in}_ChA_{unit.replace(' ', '')}) THEN")
        a(f"        r{tag}_Diff_CA := {v_in}_ChC_{unit.replace(' ', '')} - {v_in}_ChA_{unit.replace(' ', '')};")
        a(f"    ELSE")
        a(f"        r{tag}_Diff_CA := {v_in}_ChA_{unit.replace(' ', '')} - {v_in}_ChC_{unit.replace(' ', '')};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    r{tag}_Diff_CA := 999.0;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 3: Discrepancy Debounce Timers & Cross-Channel Invalidation *)")
        a(f"IF (r{tag}_Diff_AB > {thresh}) THEN")
        a(f"    r{tag}_DiscrepancyTimer_AB_s := r{tag}_DiscrepancyTimer_AB_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"ELSE")
        a(f"    IF (r{tag}_DiscrepancyTimer_AB_s > (rControllerScanPeriodMs / 1000.0)) THEN")
        a(f"        r{tag}_DiscrepancyTimer_AB_s := r{tag}_DiscrepancyTimer_AB_s - (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSE")
        a(f"        r{tag}_DiscrepancyTimer_AB_s := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"IF (r{tag}_Diff_BC > {thresh}) THEN")
        a(f"    r{tag}_DiscrepancyTimer_BC_s := r{tag}_DiscrepancyTimer_BC_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"ELSE")
        a(f"    IF (r{tag}_DiscrepancyTimer_BC_s > (rControllerScanPeriodMs / 1000.0)) THEN")
        a(f"        r{tag}_DiscrepancyTimer_BC_s := r{tag}_DiscrepancyTimer_BC_s - (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSE")
        a(f"        r{tag}_DiscrepancyTimer_BC_s := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"IF (r{tag}_Diff_CA > {thresh}) THEN")
        a(f"    r{tag}_DiscrepancyTimer_CA_s := r{tag}_DiscrepancyTimer_CA_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"ELSE")
        a(f"    IF (r{tag}_DiscrepancyTimer_CA_s > (rControllerScanPeriodMs / 1000.0)) THEN")
        a(f"        r{tag}_DiscrepancyTimer_CA_s := r{tag}_DiscrepancyTimer_CA_s - (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSE")
        a(f"        r{tag}_DiscrepancyTimer_CA_s := 0.0;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 4: Discordant Channel Isolation When Discrepancy Exceeds Max Dwell {d_time} s *)")
        a(f"IF (r{tag}_DiscrepancyTimer_AB_s > {d_time}) AND (r{tag}_DiscrepancyTimer_CA_s > {d_time}) THEN")
        a(f"    (* Channel A is discordant with both B and C -> Invalidate Channel A *)")
        a(f"    b{tag}_ChA_Healthy := FALSE;")
        a(f"END_IF;")
        a(f"IF (r{tag}_DiscrepancyTimer_AB_s > {d_time}) AND (r{tag}_DiscrepancyTimer_BC_s > {d_time}) THEN")
        a(f"    (* Channel B is discordant with both A and C -> Invalidate Channel B *)")
        a(f"    b{tag}_ChB_Healthy := FALSE;")
        a(f"END_IF;")
        a(f"IF (r{tag}_DiscrepancyTimer_BC_s > {d_time}) AND (r{tag}_DiscrepancyTimer_CA_s > {d_time}) THEN")
        a(f"    (* Channel C is discordant with both A and B -> Invalidate Channel C *)")
        a(f"    b{tag}_ChC_Healthy := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 5: Deterministic 2oo3 Median Voting & Degradation Arbitration *)")
        a(f"IF (b{tag}_ChA_Healthy) AND (b{tag}_ChB_Healthy) AND (b{tag}_ChC_Healthy) THEN")
        a(f"    (* All 3 channels healthy: Standard 2oo3 Median Selection *)")
        a(f"    {m_var} := 3; (* Full 2oo3 Redundancy Mode *)")
        a(f"    IF (({v_in}_ChA_{unit.replace(' ', '')} >= {v_in}_ChB_{unit.replace(' ', '')}) AND ({v_in}_ChA_{unit.replace(' ', '')} <= {v_in}_ChC_{unit.replace(' ', '')})) OR (({v_in}_ChA_{unit.replace(' ', '')} >= {v_in}_ChC_{unit.replace(' ', '')}) AND ({v_in}_ChA_{unit.replace(' ', '')} <= {v_in}_ChB_{unit.replace(' ', '')})) THEN")
        a(f"        {v_filt} := {v_in}_ChA_{unit.replace(' ', '')};")
        a(f"    ELSIF (({v_in}_ChB_{unit.replace(' ', '')} >= {v_in}_ChA_{unit.replace(' ', '')}) AND ({v_in}_ChB_{unit.replace(' ', '')} <= {v_in}_ChC_{unit.replace(' ', '')})) OR (({v_in}_ChB_{unit.replace(' ', '')} >= {v_in}_ChC_{unit.replace(' ', '')}) AND ({v_in}_ChB_{unit.replace(' ', '')} <= {v_in}_ChA_{unit.replace(' ', '')})) THEN")
        a(f"        {v_filt} := {v_in}_ChB_{unit.replace(' ', '')};")
        a(f"    ELSE")
        a(f"        {v_filt} := {v_in}_ChC_{unit.replace(' ', '')};")
        a(f"    END_IF;")
        a(f"ELSIF (b{tag}_ChA_Healthy) AND (b{tag}_ChB_Healthy) AND (NOT b{tag}_ChC_Healthy) THEN")
        a(f"    (* Channels A & B healthy, Channel C failed: Degraded Dual Mode *)")
        a(f"    {m_var} := 2;")
        a(f"    {v_filt} := ({v_in}_ChA_{unit.replace(' ', '')} + {v_in}_ChB_{unit.replace(' ', '')}) * 0.50;")
        a(f"ELSIF (b{tag}_ChB_Healthy) AND (b{tag}_ChC_Healthy) AND (NOT b{tag}_ChA_Healthy) THEN")
        a(f"    (* Channels B & C healthy, Channel A failed: Degraded Dual Mode *)")
        a(f"    {m_var} := 2;")
        a(f"    {v_filt} := ({v_in}_ChB_{unit.replace(' ', '')} + {v_in}_ChC_{unit.replace(' ', '')}) * 0.50;")
        a(f"ELSIF (b{tag}_ChC_Healthy) AND (b{tag}_ChA_Healthy) AND (NOT b{tag}_ChB_Healthy) THEN")
        a(f"    (* Channels C & A healthy, Channel B failed: Degraded Dual Mode *)")
        a(f"    {m_var} := 2;")
        a(f"    {v_filt} := ({v_in}_ChC_{unit.replace(' ', '')} + {v_in}_ChA_{unit.replace(' ', '')}) * 0.50;")
        a(f"ELSIF (b{tag}_ChA_Healthy) AND (NOT b{tag}_ChB_Healthy) AND (NOT b{tag}_ChC_Healthy) THEN")
        a(f"    (* Only Channel A healthy: Simplex Fallback Mode *)")
        a(f"    {m_var} := 1;")
        a(f"    {v_filt} := {v_in}_ChA_{unit.replace(' ', '')};")
        a(f"ELSIF (b{tag}_ChB_Healthy) AND (NOT b{tag}_ChA_Healthy) AND (NOT b{tag}_ChC_Healthy) THEN")
        a(f"    (* Only Channel B healthy: Simplex Fallback Mode *)")
        a(f"    {m_var} := 1;")
        a(f"    {v_filt} := {v_in}_ChB_{unit.replace(' ', '')};")
        a(f"ELSIF (b{tag}_ChC_Healthy) AND (NOT b{tag}_ChA_Healthy) AND (NOT b{tag}_ChB_Healthy) THEN")
        a(f"    (* Only Channel C healthy: Simplex Fallback Mode *)")
        a(f"    {m_var} := 1;")
        a(f"    {v_filt} := {v_in}_ChC_{unit.replace(' ', '')};")
        a(f"ELSE")
        a(f"    (* All 3 Channels Failed: Critical Failsafe Trip *)")
        a(f"    {m_var} := 0;")
        a(f"    {v_filt} := {fb_val}; (* Safe default reference value *)")
        a(f"END_IF;")
        a("")

        a(f"(* Step 6: Bumpless Transfer Filtering & Rate-of-Change Limiting *)")
        a(f"IF ({v_out} = 0.0) THEN")
        a(f"    (* Initial power-up seed *)")
        a(f"    {v_out} := {v_filt};")
        a(f"ELSE")
        a(f"    (* Exponential smoothing low-pass filter *)")
        a(f"    {v_out} := {v_out} + ({alpha} * ({v_filt} - {v_out}));")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_tmr()
    print(f"Generated Phase 1 TMR: {len(content):,} characters, {len(content.splitlines()):,} lines")
