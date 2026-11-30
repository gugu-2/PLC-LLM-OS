# scratch/selective_soldering_multi/tmr_builder.py
# -*- coding: utf-8 -*-
"""
Phase 2: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation.
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* Deterministic 2oo3 Triple Modular Redundancy (TMR) arbitration executing across 7 critical sensor triads:            *)")
    a("(*   Triad 1: Solder Pot 1 SAC305 Molten Bath Temperature Thermocouples [deg C]                                         *)")
    a("(*   Triad 2: Solder Pot 2 SN100C Molten Bath Temperature Thermocouples [deg C]                                         *)")
    a("(*   Triad 3: Pot 1 Solder Wave Dynamic Height Laser Triangulation Sensors [mm]                                         *)")
    a("(*   Triad 4: Pot 2 Solder Wave Dynamic Height Laser Triangulation Sensors [mm]                                         *)")
    a("(*   Triad 5: High-Purity Heated Nitrogen Inerting Tunnel Zirconia Residual Oxygen Analyzers [ppm]                      *)")
    a("(*   Triad 6: Bottom-Side IR PCB Pre-Heating Closed-Loop Pyrometers [deg C]                                             *)")
    a("(*   Triad 7: Micro-Fluxing Fluid Manifold Pressure Transducers [bar]                                                   *)")
    a("(* ==================================================================================================================== *)")
    a("")

    triads = [
        {
            "name": "Pot 1 SAC305 Solder Pot Molten Bath Temperature",
            "tag": "Pot1",
            "var_in": "rTMR_Pot1_Temp",
            "valid_in": "bTMR_Pot1_Temp_Valid",
            "voted_out": "rVoted_Pot1_Temperature_degC",
            "filt_var": "rPot1_VotedFiltered",
            "prev_var": "rPot1_PrevVotedVal",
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
            "filt_var": "rPot2_VotedFiltered",
            "prev_var": "rPot2_PrevVotedVal",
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
            "name": "Pot 1 Solder Wave Dynamic Height Laser Triangulation",
            "tag": "Wave1",
            "var_in": "rTMR_Wave1_Height",
            "valid_in": "bTMR_Wave1_Height_Valid",
            "voted_out": "rVoted_Wave1_Height_mm",
            "filt_var": "rWave1_VotedFiltered",
            "prev_var": "rWave1_PrevVotedVal",
            "mode_var": "iWave1_DegradedModeState",
            "unit": "mm",
            "thresh": "0.15",
            "max_discrep_time": "0.350",
            "fallback_val": "3.50",
            "filter_alpha": "0.150",
            "max_slew_rate": "5.0",
            "range_min": "0.0",
            "range_max": "10.0"
        },
        {
            "name": "Pot 2 Solder Wave Dynamic Height Laser Triangulation",
            "tag": "Wave2",
            "var_in": "rTMR_Wave2_Height",
            "valid_in": "bTMR_Wave2_Height_Valid",
            "voted_out": "rVoted_Wave2_Height_mm",
            "filt_var": "rWave2_VotedFiltered",
            "prev_var": "rWave2_PrevVotedVal",
            "mode_var": "iWave2_DegradedModeState",
            "unit": "mm",
            "thresh": "0.15",
            "max_discrep_time": "0.350",
            "fallback_val": "2.80",
            "filter_alpha": "0.150",
            "max_slew_rate": "5.0",
            "range_min": "0.0",
            "range_max": "10.0"
        },
        {
            "name": "Nitrogen Inerting Tunnel Residual Oxygen Concentration",
            "tag": "N2O2",
            "var_in": "rTMR_N2_Oxygen",
            "valid_in": "bTMR_N2_Oxygen_Valid",
            "voted_out": "rVoted_N2_Oxygen_ppm",
            "filt_var": "rN2O2_VotedFiltered",
            "prev_var": "rN2O2_PrevVotedVal",
            "mode_var": "iN2O2_DegradedModeState",
            "unit": "ppm",
            "thresh": "3.50",
            "max_discrep_time": "1.500",
            "fallback_val": "15.0",
            "filter_alpha": "0.060",
            "max_slew_rate": "15.0",
            "range_min": "0.0",
            "range_max": "100.0"
        },
        {
            "name": "Bottom-Side IR PCB Pre-Heating Closed-Loop Pyrometers",
            "tag": "Preheat",
            "var_in": "rTMR_Preheat_Temp",
            "valid_in": "bTMR_Preheat_Temp_Valid",
            "voted_out": "rVoted_Preheat_Temp_degC",
            "filt_var": "rPreheat_VotedFiltered",
            "prev_var": "rPreheat_PrevVotedVal",
            "mode_var": "iPreheat_DegradedModeState",
            "unit": "deg C",
            "thresh": "5.00",
            "max_discrep_time": "0.800",
            "fallback_val": "115.0",
            "filter_alpha": "0.100",
            "max_slew_rate": "35.0",
            "range_min": "20.0",
            "range_max": "220.0"
        },
        {
            "name": "Micro-Fluxing Fluid Manifold Pressure Transducers",
            "tag": "FluxP",
            "var_in": "rTMR_Flux_Pressure",
            "valid_in": "bTMR_Flux_Pressure_Valid",
            "voted_out": "rVoted_Flux_Pressure_bar",
            "filt_var": "rFluxP_VotedFiltered",
            "prev_var": "rFluxP_PrevVotedVal",
            "mode_var": "iFluxP_DegradedModeState",
            "unit": "bar",
            "thresh": "0.12",
            "max_discrep_time": "0.500",
            "fallback_val": "1.85",
            "filter_alpha": "0.120",
            "max_slew_rate": "2.5",
            "range_min": "0.5",
            "range_max": "5.0"
        }
    ]

    for item in triads:
        tag = item["tag"]
        name = item["name"]
        vin = item["var_in"]
        val_in = item["valid_in"]
        vout = item["voted_out"]
        filt = item["filt_var"]
        prev = item["prev_var"]
        mode = item["mode_var"]
        unit = item["unit"]
        thresh = item["thresh"]
        max_dt = item["max_discrep_time"]
        fallback = item["fallback_val"]
        alpha = item["filter_alpha"]
        max_slew = item["max_slew_rate"]
        rmin = item["range_min"]
        rmax = item["range_max"]

        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* 2oo3 TMR SENSOR ARBITRATION: {name.upper()} [{unit}] *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Step 1: Channel Plausibility Range & Hardware Diagnostic Qualification *)")
        a(f"IF ({vin}_ChA < {rmin}) OR ({vin}_ChA > {rmax}) THEN {val_in}_ChA := FALSE; END_IF;")
        a(f"IF ({vin}_ChB < {rmin}) OR ({vin}_ChB > {rmax}) THEN {val_in}_ChB := FALSE; END_IF;")
        a(f"IF ({vin}_ChC < {rmin}) OR ({vin}_ChC > {rmax}) THEN {val_in}_ChC := FALSE; END_IF;")
        a("")

        a(f"(* Step 2: Inter-Channel Absolute Discrepancy Evaluation *)")
        a(f"IF ({val_in}_ChA AND {val_in}_ChB) THEN")
        a(f"    rTMR_{tag}_DiffAB := ABS({vin}_ChA - {vin}_ChB);")
        a(f"    bTMR_{tag}_PairAB_Ok := (rTMR_{tag}_DiffAB <= {thresh});")
        a(f"ELSE")
        a(f"    rTMR_{tag}_DiffAB := 999.9;")
        a(f"    bTMR_{tag}_PairAB_Ok := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"IF ({val_in}_ChB AND {val_in}_ChC) THEN")
        a(f"    rTMR_{tag}_DiffBC := ABS({vin}_ChB - {vin}_ChC);")
        a(f"    bTMR_{tag}_PairBC_Ok := (rTMR_{tag}_DiffBC <= {thresh});")
        a(f"ELSE")
        a(f"    rTMR_{tag}_DiffBC := 999.9;")
        a(f"    bTMR_{tag}_PairBC_Ok := FALSE;")
        a(f"END_IF;")
        a("")
        a(f"IF ({val_in}_ChC AND {val_in}_ChA) THEN")
        a(f"    rTMR_{tag}_DiffCA := ABS({vin}_ChC - {vin}_ChA);")
        a(f"    bTMR_{tag}_PairCA_Ok := (rTMR_{tag}_DiffCA <= {thresh});")
        a(f"ELSE")
        a(f"    rTMR_{tag}_DiffCA := 999.9;")
        a(f"    bTMR_{tag}_PairCA_Ok := FALSE;")
        a(f"END_IF;")
        a("")

        a(f"(* Step 3: 2oo3 Median Voting & Bumpless Degradation Hierarchy *)")
        a(f"IF ({val_in}_ChA AND {val_in}_ChB AND {val_in}_ChC) THEN")
        a(f"    IF (bTMR_{tag}_PairAB_Ok AND bTMR_{tag}_PairBC_Ok AND bTMR_{tag}_PairCA_Ok) THEN")
        a(f"        (* Full 3oo3 Concordance: Select Mid-Value Median *)")
        a(f"        IF (({vin}_ChA >= {vin}_ChB AND {vin}_ChA <= {vin}_ChC) OR ({vin}_ChA >= {vin}_ChC AND {vin}_ChA <= {vin}_ChB)) THEN")
        a(f"            {vout} := {vin}_ChA;")
        a(f"        ELSIF (({vin}_ChB >= {vin}_ChA AND {vin}_ChB <= {vin}_ChC) OR ({vin}_ChB >= {vin}_ChC AND {vin}_ChB <= {vin}_ChA)) THEN")
        a(f"            {vout} := {vin}_ChB;")
        a(f"        ELSE")
        a(f"            {vout} := {vin}_ChC;")
        a(f"        END_IF;")
        a(f"        {mode} := 3; (* Mode 3: 3oo3 Fully Redundant Healthy *)")
        a(f"        rTMR_{tag}_DiscrepTimer_s := 0.0;")
        a(f"    ELSIF (bTMR_{tag}_PairAB_Ok) THEN")
        a(f"        (* Channel C Discrepant: Degrade to 2oo3 Pair AB Mean *)")
        a(f"        {vout} := ({vin}_ChA + {vin}_ChB) / 2.0;")
        a(f"        {mode} := 2; (* Mode 2: Degraded 2oo3 *)")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSIF (bTMR_{tag}_PairBC_Ok) THEN")
        a(f"        (* Channel A Discrepant: Degrade to 2oo3 Pair BC Mean *)")
        a(f"        {vout} := ({vin}_ChB + {vin}_ChC) / 2.0;")
        a(f"        {mode} := 2;")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSIF (bTMR_{tag}_PairCA_Ok) THEN")
        a(f"        (* Channel B Discrepant: Degrade to 2oo3 Pair CA Mean *)")
        a(f"        {vout} := ({vin}_ChC + {vin}_ChA) / 2.0;")
        a(f"        {mode} := 2;")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSE")
        a(f"        (* All Pairs Disagree: Triad Complete Discrepancy *)")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"        IF (rTMR_{tag}_DiscrepTimer_s >= {max_dt}) THEN")
        a(f"            {vout} := {fallback}; (* Failsafe trip setpoint *)")
        a(f"            {mode} := 0; (* Mode 0: Failsafe Tripped *)")
        a(f"        ELSE")
        a(f"            {vout} := ({vin}_ChA + {vin}_ChB + {vin}_ChC) / 3.0; (* Hold provisional average *)")
        a(f"            {mode} := 2;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSIF ({val_in}_ChA AND {val_in}_ChB) THEN")
        a(f"    (* Only ChA and ChB Valid: 1oo2 Redundancy *)")
        a(f"    IF (bTMR_{tag}_PairAB_Ok) THEN")
        a(f"        {vout} := ({vin}_ChA + {vin}_ChB) / 2.0;")
        a(f"        {mode} := 2;")
        a(f"    ELSE")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"        IF (rTMR_{tag}_DiscrepTimer_s >= {max_dt}) THEN")
        a(f"            {vout} := {fallback};")
        a(f"            {mode} := 0;")
        a(f"        ELSE")
        a(f"            {vout} := {vin}_ChA;")
        a(f"            {mode} := 1; (* Simplex ChA *)")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSIF ({val_in}_ChB AND {val_in}_ChC) THEN")
        a(f"    IF (bTMR_{tag}_PairBC_Ok) THEN")
        a(f"        {vout} := ({vin}_ChB + {vin}_ChC) / 2.0;")
        a(f"        {mode} := 2;")
        a(f"    ELSE")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"        IF (rTMR_{tag}_DiscrepTimer_s >= {max_dt}) THEN")
        a(f"            {vout} := {fallback};")
        a(f"            {mode} := 0;")
        a(f"        ELSE")
        a(f"            {vout} := {vin}_ChB;")
        a(f"            {mode} := 1;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSIF ({val_in}_ChC AND {val_in}_ChA) THEN")
        a(f"    IF (bTMR_{tag}_PairCA_Ok) THEN")
        a(f"        {vout} := ({vin}_ChC + {vin}_ChA) / 2.0;")
        a(f"        {mode} := 2;")
        a(f"    ELSE")
        a(f"        rTMR_{tag}_DiscrepTimer_s := rTMR_{tag}_DiscrepTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"        IF (rTMR_{tag}_DiscrepTimer_s >= {max_dt}) THEN")
        a(f"            {vout} := {fallback};")
        a(f"            {mode} := 0;")
        a(f"        ELSE")
        a(f"            {vout} := {vin}_ChC;")
        a(f"            {mode} := 1;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"ELSIF ({val_in}_ChA) THEN")
        a(f"    {vout} := {vin}_ChA; {mode} := 1;")
        a(f"ELSIF ({val_in}_ChB) THEN")
        a(f"    {vout} := {vin}_ChB; {mode} := 1;")
        a(f"ELSIF ({val_in}_ChC) THEN")
        a(f"    {vout} := {vin}_ChC; {mode} := 1;")
        a(f"ELSE")
        a(f"    {vout} := {fallback}; {mode} := 0; (* Zero valid channels *)")
        a(f"END_IF;")
        a("")

        a(f"(* Step 4: Actuator-Safe Dynamic Slew Rate Clamping *)")
        a(f"IF ({vout} - {prev} > ({max_slew} * (rControllerScanPeriodMs / 1000.0))) THEN")
        a(f"    {vout} := {prev} + ({max_slew} * (rControllerScanPeriodMs / 1000.0));")
        a(f"ELSIF ({vout} - {prev} < (-{max_slew} * (rControllerScanPeriodMs / 1000.0))) THEN")
        a(f"    {vout} := {prev} - ({max_slew} * (rControllerScanPeriodMs / 1000.0));")
        a(f"END_IF;")
        a(f"{prev} := {vout};")
        a("")

        a(f"(* Step 5: First-Order Exponential Smoothing Filter *)")
        a(f"{filt} := ({alpha} * {vout}) + ((1.0 - {alpha}) * {filt});")
        a(f"{vout} := {filt};")
        a("")

    a("(* Process Stability Flag Evaluations *)")
    a("bPot1_AtSolderingTemp := (ABS(rVoted_Pot1_Temperature_degC - rSet_Pot1_Temperature_degC) <= 2.50);")
    a("bPot2_AtSolderingTemp := (ABS(rVoted_Pot2_Temperature_degC - rSet_Pot2_Temperature_degC) <= 2.50);")
    a("bWaveHeightLockedPot1 := (ABS(rVoted_Wave1_Height_mm - rSet_WaveHeightPot1_mm) <= 0.050);")
    a("bWaveHeightLockedPot2 := (ABS(rVoted_Wave2_Height_mm - rSet_WaveHeightPot2_mm) <= 0.050);")
    a("bNitrogenInertingAchieved := (rVoted_N2_Oxygen_ppm < 20.0);")
    a("bPreheatThermalTargetMet := (rVoted_Preheat_Temp_degC >= rSet_PreheatTopTargetTemp_degC);")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_tmr()
    print(f"Generated Phase 1 TMR: {len(content):,} characters, {len(content.splitlines()):,} lines")
