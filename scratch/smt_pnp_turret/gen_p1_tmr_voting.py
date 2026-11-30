# scratch/smt_pnp_turret/gen_p1_tmr_voting.py
"""
Generates Phase 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION.
Covers 4 critical triads:
1. Gantry Linear Motor X-Axis Optical Scale Triad (GantryX)
2. Gantry Linear Motor Y-Axis Optical Scale Triad (GantryY)
3. Turret Rotary Spindle Optical Encoder Triad (TurretTheta)
4. Main Vacuum Supply Header Pressure Transducer Triad (VacuumPress)
"""

def generate_phase1() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION       *)")
    lines.append("(* Triads: 1. Gantry X Optical Scales [mm], 2. Gantry Y Optical Scales [mm]                             *)")
    lines.append("(*         3. Turret Spindle Optical Encoders [deg], 4. Vacuum Supply Header Transducers [mbar]        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triad_specs = [
        {
            "name": "GantryX",
            "desc": "GANTRY LINEAR MOTOR X-AXIS OPTICAL GLASS SCALE TRIAD",
            "unit": "mm",
            "ch1": "rGantry_PosX_Ch1", "ch2": "rGantry_PosX_Ch2", "ch3": "rGantry_PosX_Ch3",
            "val1": "bGantry_PosX_Ch1_Valid", "val2": "bGantry_PosX_Ch2_Valid", "val3": "bGantry_PosX_Ch3_Valid",
            "voted_out": "rVoted_Gantry_PosX", "degraded_out": "bTMR_GantryX_Degraded",
            "thresh": "0.005", "max_slew": "5000.0", "disc_limit": "0.005"
        },
        {
            "name": "GantryY",
            "desc": "GANTRY LINEAR MOTOR Y-AXIS OPTICAL GLASS SCALE TRIAD",
            "unit": "mm",
            "ch1": "rGantry_PosY_Ch1", "ch2": "rGantry_PosY_Ch2", "ch3": "rGantry_PosY_Ch3",
            "val1": "bGantry_PosY_Ch1_Valid", "val2": "bGantry_PosY_Ch2_Valid", "val3": "bGantry_PosY_Ch3_Valid",
            "voted_out": "rVoted_Gantry_PosY", "degraded_out": "bTMR_GantryY_Degraded",
            "thresh": "0.005", "max_slew": "5000.0", "disc_limit": "0.005"
        },
        {
            "name": "TurretTheta",
            "desc": "TURRET ROTARY DIRECT-DRIVE SPINDLE OPTICAL ENCODER TRIAD",
            "unit": "deg",
            "ch1": "rTurret_Theta_Ch1", "ch2": "rTurret_Theta_Ch2", "ch3": "rTurret_Theta_Ch3",
            "val1": "bTurret_Theta_Ch1_Valid", "val2": "bTurret_Theta_Ch2_Valid", "val3": "bTurret_Theta_Ch3_Valid",
            "voted_out": "rVoted_Turret_Theta", "degraded_out": "bTMR_TurretTheta_Degraded",
            "thresh": "0.010", "max_slew": "3600.0", "disc_limit": "0.005"
        },
        {
            "name": "VacuumPress",
            "desc": "MAIN VENTURI VACUUM GENERATOR SUPPLY HEADER TRANSDUCER TRIAD",
            "unit": "mbar",
            "ch1": "rVacuum_HeaderPress_Ch1", "ch2": "rVacuum_HeaderPress_Ch2", "ch3": "rVacuum_HeaderPress_Ch3",
            "val1": "bVacuum_HeaderPress_Ch1_Valid", "val2": "bVacuum_HeaderPress_Ch2_Valid", "val3": "bVacuum_HeaderPress_Ch3_Valid",
            "voted_out": "rVoted_Vacuum_HeaderPress", "degraded_out": "bTMR_VacuumPress_Degraded",
            "thresh": "25.0", "max_slew": "50000.0", "disc_limit": "0.005"
        }
    ]

    for t in triad_specs:
        name = t["name"]
        lines.append(f"(* -------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* 2oo3 TMR EVALUATION: {t['desc']} [{t['unit']}] *)")
        lines.append(f"(* -------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Pairwise Absolute Discrepancy Computation *)")
        lines.append(f"rTMR_{name}_Diff_1_2 := ABS({t['ch1']} - {t['ch2']});")
        lines.append(f"rTMR_{name}_Diff_2_3 := ABS({t['ch2']} - {t['ch3']});")
        lines.append(f"rTMR_{name}_Diff_3_1 := ABS({t['ch3']} - {t['ch1']});")
        lines.append("")
        lines.append(f"(* Pairwise Discrepancy Persistence Integration Timers (Tolerance: {t['thresh']} [{t['unit']}]) *)")
        lines.append(f"IF (rTMR_{name}_Diff_1_2 > {t['thresh']}) OR (NOT {t['val1']}) OR (NOT {t['val2']}) THEN")
        lines.append(f"    rTMR_{name}_Timer_1_2 := rTMR_{name}_Timer_1_2 + rCycleTimeDeltaT;")
        lines.append(f"ELSE")
        lines.append(f"    rTMR_{name}_Timer_1_2 := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF (rTMR_{name}_Diff_2_3 > {t['thresh']}) OR (NOT {t['val2']}) OR (NOT {t['val3']}) THEN")
        lines.append(f"    rTMR_{name}_Timer_2_3 := rTMR_{name}_Timer_2_3 + rCycleTimeDeltaT;")
        lines.append(f"ELSE")
        lines.append(f"    rTMR_{name}_Timer_2_3 := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF (rTMR_{name}_Diff_3_1 > {t['thresh']}) OR (NOT {t['val3']}) OR (NOT {t['val1']}) THEN")
        lines.append(f"    rTMR_{name}_Timer_3_1 := rTMR_{name}_Timer_3_1 + rCycleTimeDeltaT;")
        lines.append(f"ELSE")
        lines.append(f"    rTMR_{name}_Timer_3_1 := 0.0;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Channel Fault Isolation Across Triad Pairs *)")
        lines.append(f"bTMR_{name}_Fault_Ch1 := ((rTMR_{name}_Timer_1_2 > {t['disc_limit']}) AND (rTMR_{name}_Timer_3_1 > {t['disc_limit']}) AND (rTMR_{name}_Timer_2_3 <= {t['disc_limit']})) OR (NOT {t['val1']});")
        lines.append(f"bTMR_{name}_Fault_Ch2 := ((rTMR_{name}_Timer_1_2 > {t['disc_limit']}) AND (rTMR_{name}_Timer_2_3 > {t['disc_limit']}) AND (rTMR_{name}_Timer_3_1 <= {t['disc_limit']})) OR (NOT {t['val2']});")
        lines.append(f"bTMR_{name}_Fault_Ch3 := ((rTMR_{name}_Timer_2_3 > {t['disc_limit']}) AND (rTMR_{name}_Timer_3_1 > {t['disc_limit']}) AND (rTMR_{name}_Timer_1_2 <= {t['disc_limit']})) OR (NOT {t['val3']});")
        lines.append("")
        lines.append(f"(* Degradation State Machine & Voting Execution *)")
        lines.append(f"IF (NOT bTMR_{name}_Fault_Ch1) AND (NOT bTMR_{name}_Fault_Ch2) AND (NOT bTMR_{name}_Fault_Ch3) THEN")
        lines.append(f"    (* Healthy 3-Channel State: Rigorous Mid-Value / Median Selection *)")
        lines.append(f"    nTMR_{name}_State := 0;")
        lines.append(f"    IF (({t['ch1']} >= {t['ch2']}) AND ({t['ch1']} <= {t['ch3']})) OR (({t['ch1']} <= {t['ch2']}) AND ({t['ch1']} >= {t['ch3']})) THEN")
        lines.append(f"        rTMR_{name}_Voted_Raw := {t['ch1']};")
        lines.append(f"    ELSIF (({t['ch2']} >= {t['ch1']}) AND ({t['ch2']} <= {t['ch3']})) OR (({t['ch2']} <= {t['ch1']}) AND ({t['ch2']} >= {t['ch3']})) THEN")
        lines.append(f"        rTMR_{name}_Voted_Raw := {t['ch2']};")
        lines.append(f"    ELSE")
        lines.append(f"        rTMR_{name}_Voted_Raw := {t['ch3']};")
        lines.append(f"    END_IF;")
        lines.append(f"    {t['degraded_out']} := FALSE;")
        lines.append(f"ELSIF bTMR_{name}_Fault_Ch1 AND (NOT bTMR_{name}_Fault_Ch2) AND (NOT bTMR_{name}_Fault_Ch3) THEN")
        lines.append(f"    (* Degraded Mode: Ch1 Discarded, 1oo2 Average of Ch2 and Ch3 *)")
        lines.append(f"    nTMR_{name}_State := 1;")
        lines.append(f"    rTMR_{name}_Voted_Raw := ({t['ch2']} + {t['ch3']}) * 0.5;")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"ELSIF bTMR_{name}_Fault_Ch2 AND (NOT bTMR_{name}_Fault_Ch1) AND (NOT bTMR_{name}_Fault_Ch3) THEN")
        lines.append(f"    (* Degraded Mode: Ch2 Discarded, 1oo2 Average of Ch1 and Ch3 *)")
        lines.append(f"    nTMR_{name}_State := 2;")
        lines.append(f"    rTMR_{name}_Voted_Raw := ({t['ch1']} + {t['ch3']}) * 0.5;")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"ELSIF bTMR_{name}_Fault_Ch3 AND (NOT bTMR_{name}_Fault_Ch1) AND (NOT bTMR_{name}_Fault_Ch2) THEN")
        lines.append(f"    (* Degraded Mode: Ch3 Discarded, 1oo2 Average of Ch1 and Ch2 *)")
        lines.append(f"    nTMR_{name}_State := 3;")
        lines.append(f"    rTMR_{name}_Voted_Raw := ({t['ch1']} + {t['ch2']}) * 0.5;")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    (* Critical Failure: Multi-Channel Collapse or Non-Isolatable Discrepancy *)")
        lines.append(f"    nTMR_{name}_State := 4;")
        lines.append(f"    {t['degraded_out']} := TRUE;")
        lines.append(f"    bTMR_CriticalSensorFault := TRUE;")
        lines.append(f"    rTMR_{name}_Voted_Raw := rTMR_{name}_Voted_Prev; (* Freeze on Last Valid Value *)")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Bumpless Rate-of-Change Limiting Transfer *)")
        lines.append(f"IF (ABS(rTMR_{name}_Voted_Raw - rTMR_{name}_Voted_Prev) > ({t['max_slew']} * rCycleTimeDeltaT)) THEN")
        lines.append(f"    IF (rTMR_{name}_Voted_Raw > rTMR_{name}_Voted_Prev) THEN")
        lines.append(f"        {t['voted_out']} := rTMR_{name}_Voted_Prev + ({t['max_slew']} * rCycleTimeDeltaT);")
        lines.append(f"    ELSE")
        lines.append(f"        {t['voted_out']} := rTMR_{name}_Voted_Prev - ({t['max_slew']} * rCycleTimeDeltaT);")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['voted_out']} := rTMR_{name}_Voted_Raw;")
        lines.append(f"END_IF;")
        lines.append(f"rTMR_{name}_Voted_Prev := {t['voted_out']};")
        lines.append("")

    lines.append("(* Evaluate Global TMR Critical Health Status *)")
    lines.append("IF (nTMR_GantryX_State = 4) OR (nTMR_GantryY_State = 4) OR (nTMR_TurretTheta_State = 4) OR (nTMR_VacuumPress_State = 4) THEN")
    lines.append("    bTMR_CriticalSensorFault := TRUE;")
    lines.append("ELSE")
    lines.append("    bTMR_CriticalSensorFault := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase1()
    print(f"Phase 1 generated: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
