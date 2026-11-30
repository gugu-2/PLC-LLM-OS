# scratch/lrf/lrf_p2_tmr.py
# -*- coding: utf-8 -*-
"""
Module 2: Phase 1 — Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers
& Bumpless Degradation.
Covers 14 redundant instrument triads:
- 3x Transformer secondary phase currents (Phase A, B, C)
- 3x Arc secondary voltages (Phase A, B, C)
- 3x Electrode hydraulic mast LVDTs (Mast 1, 2, 3)
- 2x Porous plug bottom argon pressures (Plug 1, 2)
- 1x Ladle freeboard vacuum chamber gauges
- 1x Immersion dip thermocouples
- 1x Water-cooled roof inlet RTDs
- 1x Water-cooled roof outlet RTDs
"""

def generate_phase1_tmr():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    
    triads = [
        # (name, array_var, voted_var, filt_var, tol_var, timer_var, degraded_var, unit, desc, alpha_type)
        ("ELECTRODE PHASE A SECONDARY CURRENT (2oo3 TMR)", 
         "aPhaseA_Current_CT_kA", "rVoted_PhaseA_Current_kA", "rFilt_PhaseA_Current_kA", 
         "rTol_Current_CT_kA", "nTimer_Discrep_Current_ms", "bDegraded_Current_Sensors", "[kA]",
         "Electrode Phase A AC current measurement triad", "Fast"),
        
        ("ELECTRODE PHASE B SECONDARY CURRENT (2oo3 TMR)", 
         "aPhaseB_Current_CT_kA", "rVoted_PhaseB_Current_kA", "rFilt_PhaseB_Current_kA", 
         "rTol_Current_CT_kA", "nTimer_Discrep_Current_ms", "bDegraded_Current_Sensors", "[kA]",
         "Electrode Phase B AC current measurement triad", "Fast"),
        
        ("ELECTRODE PHASE C SECONDARY CURRENT (2oo3 TMR)", 
         "aPhaseC_Current_CT_kA", "rVoted_PhaseC_Current_kA", "rFilt_PhaseC_Current_kA", 
         "rTol_Current_CT_kA", "nTimer_Discrep_Current_ms", "bDegraded_Current_Sensors", "[kA]",
         "Electrode Phase C AC current measurement triad", "Fast"),

        ("ELECTRODE PHASE A SECONDARY VOLTAGE (2oo3 TMR)", 
         "aPhaseA_Voltage_PT_V", "rVoted_PhaseA_Voltage_V", "rTemp_Calc1", 
         "rTol_Voltage_PT_V", "nTimer_Discrep_Voltage_ms", "bDegraded_Current_Sensors", "[V]",
         "Electrode Phase A secondary potential PT triad", "Fast"),

        ("ELECTRODE PHASE B SECONDARY VOLTAGE (2oo3 TMR)", 
         "aPhaseB_Voltage_PT_V", "rVoted_PhaseB_Voltage_V", "rTemp_Calc2", 
         "rTol_Voltage_PT_V", "nTimer_Discrep_Voltage_ms", "bDegraded_Current_Sensors", "[V]",
         "Electrode Phase B secondary potential PT triad", "Fast"),

        ("ELECTRODE PHASE C SECONDARY VOLTAGE (2oo3 TMR)", 
         "aPhaseC_Voltage_PT_V", "rVoted_PhaseC_Voltage_V", "rTemp_Calc3", 
         "rTol_Voltage_PT_V", "nTimer_Discrep_Voltage_ms", "bDegraded_Current_Sensors", "[V]",
         "Electrode Phase C secondary potential PT triad", "Fast"),

        ("ELECTRODE MAST 1 HYDRAULIC CYLINDER LVDT (2oo3 TMR)", 
         "aMast1_Position_LVDT_mm", "rVoted_Mast1_Pos_mm", "rFilt_Mast1_Pos_mm", 
         "rTol_Mast_LVDT_mm", "nTimer_Discrep_Mast1_ms", "bDegraded_Mast_Sensors", "[mm]",
         "Mast 1 hydraulic actuator stroke position LVDT triad", "Fast"),

        ("ELECTRODE MAST 2 HYDRAULIC CYLINDER LVDT (2oo3 TMR)", 
         "aMast2_Position_LVDT_mm", "rVoted_Mast2_Pos_mm", "rFilt_Mast2_Pos_mm", 
         "rTol_Mast_LVDT_mm", "nTimer_Discrep_Mast2_ms", "bDegraded_Mast_Sensors", "[mm]",
         "Mast 2 hydraulic actuator stroke position LVDT triad", "Fast"),

        ("ELECTRODE MAST 3 HYDRAULIC CYLINDER LVDT (2oo3 TMR)", 
         "aMast3_Position_LVDT_mm", "rVoted_Mast3_Pos_mm", "rFilt_Mast3_Pos_mm", 
         "rTol_Mast_LVDT_mm", "nTimer_Discrep_Mast3_ms", "bDegraded_Mast_Sensors", "[mm]",
         "Mast 3 hydraulic actuator stroke position LVDT triad", "Fast"),

        ("POROUS PLUG 1 BOTTOM ARGON BACKPRESSURE (2oo3 TMR)", 
         "aPlug1_Argon_Press_bar", "rVoted_Plug1_Press_bar", "rFilt_Plug1_Press_bar", 
         "rTol_Plug_Press_bar", "nTimer_Discrep_Plug1_ms", "bDegraded_Plug_Sensors", "[bar]",
         "Ladle bottom porous plug 1 line pressure transmitter triad", "Slow"),

        ("POROUS PLUG 2 BOTTOM ARGON BACKPRESSURE (2oo3 TMR)", 
         "aPlug2_Argon_Press_bar", "rVoted_Plug2_Press_bar", "rFilt_Plug2_Press_bar", 
         "rTol_Plug_Press_bar", "nTimer_Discrep_Plug2_ms", "bDegraded_Plug_Sensors", "[bar]",
         "Ladle bottom porous plug 2 line pressure transmitter triad", "Slow"),

        ("LADLE FREEBOARD VACUUM CHAMBER PRESSURE (2oo3 TMR)", 
         "aFreeboard_Vacuum_mbar", "rVoted_Freeboard_Vac_mbar", "rFilt_Vacuum_mbar", 
         "rTol_Freeboard_Vac_mbar", "nTimer_Discrep_Vacuum_ms", "bDegraded_Vacuum_Sensors", "[mbar]",
         "Vacuum degassing freeboard capacitive diaphragm gauge triad", "Slow"),

        ("IMMERSION THERMOCOUPLE DIP PROBE (2oo3 TMR)", 
         "aDip_Temp_degC", "rVoted_Dip_Temp_degC", "rTemp_Calc4", 
         "rTol_Dip_Temp_degC", "nTimer_Discrep_DipTemp_ms", "bDegraded_Current_Sensors", "[deg C]",
         "Pt-Rh disposable sub-lance immersion temperature dip triad", "Slow"),

        ("WATER-COOLED ROOF SUPPLY WATER RTD (2oo3 TMR)", 
         "aRoof_WaterInletTemp_degC", "rVoted_Roof_InletTemp_degC", "rTemp_Calc1", 
         "rTol_Roof_RTD_degC", "nTimer_Discrep_RoofRTD_ms", "bDegraded_Current_Sensors", "[deg C]",
         "Furnace roof primary cooling water supply manifold RTD triad", "Slow"),

        ("WATER-COOLED ROOF DISCHARGE WATER RTD (2oo3 TMR)", 
         "aRoof_WaterOutletTemp_degC", "rVoted_Roof_OutletTemp_degC", "rTemp_Calc2", 
         "rTol_Roof_RTD_degC", "nTimer_Discrep_RoofRTD_ms", "bDegraded_Current_Sensors", "[deg C]",
         "Furnace roof primary cooling water discharge header RTD triad", "Slow")
    ]
    
    for idx, (title, arr, voted, filt, tol, timer, degraded, unit, desc, alpha_type) in enumerate(triads, 1):
        alpha_coeff = "rFilter_Alpha_Fast" if alpha_type == "Fast" else "rFilter_Alpha_Slow"
        lines.append(f"(* --- CHANNEL {idx}: {title} --- *)")
        lines.append(f"(* Functional Description: {desc} {unit} *)")
        lines.append(f"rTemp_Diff12 := ABS({arr}[1] - {arr}[2]);")
        lines.append(f"rTemp_Diff23 := ABS({arr}[2] - {arr}[3]);")
        lines.append(f"rTemp_Diff31 := ABS({arr}[3] - {arr}[1]);")
        lines.append(f"")
        lines.append(f"IF (rTemp_Diff12 <= {tol}) AND (rTemp_Diff23 <= {tol}) AND (rTemp_Diff31 <= {tol}) THEN")
        lines.append(f"    (* Nominal 2oo3 state: All 3 sensor channels in mutual agreement within tolerance *)")
        lines.append(f"    {voted} := ({arr}[1] + {arr}[2] + {arr}[3]) / 3.0;")
        lines.append(f"    {timer} := 0;")
        lines.append(f"ELSIF (rTemp_Diff12 <= {tol}) AND ((rTemp_Diff23 > {tol}) OR (rTemp_Diff31 > {tol})) THEN")
        lines.append(f"    (* Degraded state: Channel 3 deviating, isolated via 2oo2 voting on Channels 1 and 2 *)")
        lines.append(f"    {voted} := ({arr}[1] + {arr}[2]) * 0.50;")
        lines.append(f"    {timer} := {timer} + 10;")
        lines.append(f"    IF {timer} >= nMax_Discrepancy_Time_ms THEN")
        lines.append(f"        {degraded} := TRUE;")
        lines.append(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#00000001;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF (rTemp_Diff23 <= {tol}) AND ((rTemp_Diff12 > {tol}) OR (rTemp_Diff31 > {tol})) THEN")
        lines.append(f"    (* Degraded state: Channel 1 deviating, isolated via 2oo2 voting on Channels 2 and 3 *)")
        lines.append(f"    {voted} := ({arr}[2] + {arr}[3]) * 0.50;")
        lines.append(f"    {timer} := {timer} + 10;")
        lines.append(f"    IF {timer} >= nMax_Discrepancy_Time_ms THEN")
        lines.append(f"        {degraded} := TRUE;")
        lines.append(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#00000002;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF (rTemp_Diff31 <= {tol}) AND ((rTemp_Diff12 > {tol}) OR (rTemp_Diff23 > {tol})) THEN")
        lines.append(f"    (* Degraded state: Channel 2 deviating, isolated via 2oo2 voting on Channels 3 and 1 *)")
        lines.append(f"    {voted} := ({arr}[3] + {arr}[1]) * 0.50;")
        lines.append(f"    {timer} := {timer} + 10;")
        lines.append(f"    IF {timer} >= nMax_Discrepancy_Time_ms THEN")
        lines.append(f"        {degraded} := TRUE;")
        lines.append(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#00000004;")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Catastrophic 2oo3 breakdown: No two channels agree within tolerance *)")
        lines.append(f"    {timer} := {timer} + 10;")
        lines.append(f"    IF {timer} >= nMax_Discrepancy_Time_ms THEN")
        lines.append(f"        {degraded} := TRUE;")
        lines.append(f"        bLRF_Alarm_Summary := TRUE;")
        lines.append(f"        dwAlarmWord2 := dwAlarmWord2 OR 16#00000008;")
        lines.append(f"    END_IF;")
        lines.append(f"    (* Failover strategy: Select median value to prevent step discontinuity *)")
        lines.append(f"    IF ({arr}[1] >= {arr}[2] AND {arr}[1] <= {arr}[3]) OR ({arr}[1] <= {arr}[2] AND {arr}[1] >= {arr}[3]) THEN")
        lines.append(f"        {voted} := {arr}[1];")
        lines.append(f"    ELSIF ({arr}[2] >= {arr}[1] AND {arr}[2] <= {arr}[3]) OR ({arr}[2] <= {arr}[1] AND {arr}[2] >= {arr}[3]) THEN")
        lines.append(f"        {voted} := {arr}[2];")
        lines.append(f"    ELSE")
        lines.append(f"        {voted} := {arr}[3];")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append(f"")
        lines.append(f"(* Digital First-Order Low-Pass Bumpless Filtering *)")
        lines.append(f"{filt} := {filt} + {alpha_coeff} * ({voted} - {filt});")
        lines.append(f"")
        
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase1_tmr()
    print(f"Phase 1 TMR generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
