#!/usr/bin/env python3
"""
scratch/spotweld/spotweld_p2_tmr.py
Generates Phase 2: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
with Discrepancy Timers & Bumpless Degradation for 5 Sensor Triads across 4 Robots:
1. Secondary Weld Current Rogowski Coils [kA] (Robots 1..4)
2. Secondary Electrode Tip Voltage Differential Probes [V] (Robots 1..4)
3. Dynamic Servo Gun Force Load Cells [kN] (Robots 1..4)
4. Gun Arm Deflection Linear Encoders [um] (Robots 1..4)
5. Electrode Tip Cooling Water Flow Turbine Meters [l/min] (Robots 1..4)
"""

def generate_triad_st(robot_num: int, tag: str, triad_name: str, var_prefix: str, voted_var: str, unit: str,
                      tol_dev: float, max_discrepancy_ms: int, default_val: float) -> str:
    lines = []
    lines.append(f"    (* ------------------------------------------------------------------------------------------------ *)")
    lines.append(f"    (* ROBOT {robot_num} - TRIAD: {triad_name} [{unit}] - 2oo3 TMR & BUMPLESS DEGRADATION *)")
    lines.append(f"    (* ------------------------------------------------------------------------------------------------ *)")
    
    ch_a = f"{var_prefix}_R{robot_num}_{unit}_ChA"
    ch_b = f"{var_prefix}_R{robot_num}_{unit}_ChB"
    ch_c = f"{var_prefix}_R{robot_num}_{unit}_ChC"
    
    # Tolerances and temporary dev vars
    lines.append(f"    rTempDiffVal := ABS({ch_a} - {ch_b}); (* Pairwise deviation Channel A vs B *)")
    lines.append(f"    IF rTempDiffVal > {tol_dev:.4f} THEN")
    lines.append(f"        tDiscrepancyTimer_{tag}_R{robot_num}_AB := tDiscrepancyTimer_{tag}_R{robot_num}_AB + 1;")
    lines.append(f"    ELSE")
    lines.append(f"        IF tDiscrepancyTimer_{tag}_R{robot_num}_AB > 0 THEN")
    lines.append(f"            tDiscrepancyTimer_{tag}_R{robot_num}_AB := tDiscrepancyTimer_{tag}_R{robot_num}_AB - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append(f"    IF tDiscrepancyTimer_{tag}_R{robot_num}_AB >= {max_discrepancy_ms} THEN")
    lines.append(f"        bDegraded_{tag}_R{robot_num}_ChA := TRUE; (* Latch Channel A discrepancy *)")
    lines.append(f"    END_IF;")
    lines.append("")
    
    lines.append(f"    rTempDiffVal := ABS({ch_b} - {ch_c}); (* Pairwise deviation Channel B vs C *)")
    lines.append(f"    IF rTempDiffVal > {tol_dev:.4f} THEN")
    lines.append(f"        tDiscrepancyTimer_{tag}_R{robot_num}_BC := tDiscrepancyTimer_{tag}_R{robot_num}_BC + 1;")
    lines.append(f"    ELSE")
    lines.append(f"        IF tDiscrepancyTimer_{tag}_R{robot_num}_BC > 0 THEN")
    lines.append(f"            tDiscrepancyTimer_{tag}_R{robot_num}_BC := tDiscrepancyTimer_{tag}_R{robot_num}_BC - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append(f"    IF tDiscrepancyTimer_{tag}_R{robot_num}_BC >= {max_discrepancy_ms} THEN")
    lines.append(f"        bDegraded_{tag}_R{robot_num}_ChB := TRUE; (* Latch Channel B discrepancy *)")
    lines.append(f"    END_IF;")
    lines.append("")

    lines.append(f"    rTempDiffVal := ABS({ch_c} - {ch_a}); (* Pairwise deviation Channel C vs A *)")
    lines.append(f"    IF rTempDiffVal > {tol_dev:.4f} THEN")
    lines.append(f"        tDiscrepancyTimer_{tag}_R{robot_num}_CA := tDiscrepancyTimer_{tag}_R{robot_num}_CA + 1;")
    lines.append(f"    ELSE")
    lines.append(f"        IF tDiscrepancyTimer_{tag}_R{robot_num}_CA > 0 THEN")
    lines.append(f"            tDiscrepancyTimer_{tag}_R{robot_num}_CA := tDiscrepancyTimer_{tag}_R{robot_num}_CA - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append(f"    IF tDiscrepancyTimer_{tag}_R{robot_num}_CA >= {max_discrepancy_ms} THEN")
    lines.append(f"        bDegraded_{tag}_R{robot_num}_ChC := TRUE; (* Latch Channel C discrepancy *)")
    lines.append(f"    END_IF;")
    lines.append("")

    # Bumpless voting logic
    deg_a = f"bDegraded_{tag}_R{robot_num}_ChA"
    deg_b = f"bDegraded_{tag}_R{robot_num}_ChB"
    deg_c = f"bDegraded_{tag}_R{robot_num}_ChC"

    lines.append(f"    (* Multi-Tier Voting & Bumpless Degradation Logic for Robot {robot_num} {triad_name} *)")
    lines.append(f"    IF (NOT {deg_a}) AND (NOT {deg_b}) AND (NOT {deg_c}) THEN")
    lines.append(f"        (* Full 2oo3 Triple Modular Redundancy Mode: Closest Pair Midpoint *)")
    lines.append(f"        IF (ABS({ch_a} - {ch_b}) <= ABS({ch_b} - {ch_c})) AND (ABS({ch_a} - {ch_b}) <= ABS({ch_c} - {ch_a})) THEN")
    lines.append(f"            {voted_var} := ({ch_a} + {ch_b}) * 0.50;")
    lines.append(f"        ELSIF (ABS({ch_b} - {ch_c}) <= ABS({ch_a} - {ch_b})) AND (ABS({ch_b} - {ch_c}) <= ABS({ch_c} - {ch_a})) THEN")
    lines.append(f"            {voted_var} := ({ch_b} + {ch_c}) * 0.50;")
    lines.append(f"        ELSE")
    lines.append(f"            {voted_var} := ({ch_c} + {ch_a}) * 0.50;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF {deg_a} AND (NOT {deg_b}) AND (NOT {deg_c}) THEN")
    lines.append(f"        (* Degraded 1oo2 Mode: Channel A Faulty -> Vote between B and C *)")
    lines.append(f"        IF ABS({ch_b} - {ch_c}) <= ({tol_dev:.4f} * 1.50) THEN")
    lines.append(f"            {voted_var} := ({ch_b} + {ch_c}) * 0.50;")
    lines.append(f"        ELSE")
    lines.append(f"            {voted_var} := {ch_b}; (* Dual-fault bias toward B *)")
    lines.append(f"            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000001;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF {deg_b} AND (NOT {deg_a}) AND (NOT {deg_c}) THEN")
    lines.append(f"        (* Degraded 1oo2 Mode: Channel B Faulty -> Vote between A and C *)")
    lines.append(f"        IF ABS({ch_a} - {ch_c}) <= ({tol_dev:.4f} * 1.50) THEN")
    lines.append(f"            {voted_var} := ({ch_a} + {ch_c}) * 0.50;")
    lines.append(f"        ELSE")
    lines.append(f"            {voted_var} := {ch_a}; (* Dual-fault bias toward A *)")
    lines.append(f"            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000002;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF {deg_c} AND (NOT {deg_a}) AND (NOT {deg_b}) THEN")
    lines.append(f"        (* Degraded 1oo2 Mode: Channel C Faulty -> Vote between A and B *)")
    lines.append(f"        IF ABS({ch_a} - {ch_b}) <= ({tol_dev:.4f} * 1.50) THEN")
    lines.append(f"            {voted_var} := ({ch_a} + {ch_b}) * 0.50;")
    lines.append(f"        ELSE")
    lines.append(f"            {voted_var} := {ch_a}; (* Dual-fault bias toward A *)")
    lines.append(f"            dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000004;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSE")
    lines.append(f"        (* Critical Sensor Triad Failure: Multiple Channels Degraded *)")
    lines.append(f"        {voted_var} := {default_val:.4f}; (* Clamp to safe deterministic default *)")
    lines.append(f"        dwAlarmWord2_HardwareTrips := dwAlarmWord2_HardwareTrips OR 16#00000008; (* Triad fail trip *)")
    lines.append(f"        bStationFaultTripped := TRUE;")
    lines.append(f"    END_IF;")
    lines.append("")
    return "\n".join(lines)

def generate_phase1_tmr() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* Sensor Triads: 1. Current Rogowski, 2. Tip Voltage, 3. Gun Force, 4. Deflection, 5. Water Flow     *)")
    lines.append("(* Monitored on all 4 cooperative MFDC spot welding robots (Robots 1..4)                                *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    
    # 5 triads across 4 robots
    triad_configs = [
        ("Curr", "Current", "rWeldCurrent", "rVotedCurrent", "kA", 0.65, 12, 0.0),
        ("Volt", "Voltage", "rTipVoltage", "rVotedTipVoltage", "V", 0.35, 12, 0.0),
        ("Force", "Force", "rGunForce", "rVotedGunForce", "kN", 0.30, 20, 4.20),
        ("Defl", "Deflection", "rArmDeflection", "rVotedArmDeflection", "um", 25.0, 25, 0.0),
        ("Flow", "WaterFlow", "rWaterFlow", "rVotedWaterFlow", "lpm", 0.85, 40, 6.5)
    ]
    
    for r_num in range(1, 5):
        lines.append(f"(* ========================================== *)")
        lines.append(f"(* ROBOT {r_num} 2oo3 TMR SENSOR EVALUATIONS   *)")
        lines.append(f"(* ========================================== *)")
        for tag, triad_name, var_prefix, voted_prefix, unit, tol, disc_limit, def_val in triad_configs:
            voted_var = f"{voted_prefix}_R{r_num}_{unit}"
            lines.append(generate_triad_st(r_num, tag, triad_name, var_prefix, voted_var, unit, tol, disc_limit, def_val))
            
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase1_tmr()
    print(f"Generated Phase 1 TMR Block: {len(content):,} characters")
