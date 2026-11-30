# scratch/gigacasting_shot_vacuum/gen_p1_tmr_voting.py
"""
Generates Phase 1: Multi-Channel 2oo3 TMR Sensor Voting with Discrepancy Timers & Bumpless Degradation
for FB_Foundry_GigaCasting_HighVacuum_ShotControl.
"""

def generate_phase1() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* IMPLEMENTS VOTING ACROSS 8 CRITICAL TRANSDUCER TRIADS:                                               *)")
    lines.append("(*   1. INJECTION CYLINDER HEAD HYDRAULIC PRESSURE [bar]                                                *)")
    lines.append("(*   2. INJECTION CYLINDER ROD HYDRAULIC PRESSURE [bar]                                                 *)")
    lines.append("(*   3. PLUNGER ABSOLUTE MAGNETOSTRICTIVE LINEAR POSITION [mm]                                          *)")
    lines.append("(*   4. DIE CAVITY ULTRA-HIGH VACUUM PIRANI TRANSDUCER [mbar]                                           *)")
    lines.append("(*   5. FAST SHOT HYDRAULIC ACCUMULATOR NITROGEN PRE-CHARGE [bar]                                       *)")
    lines.append("(*   6. TOTAL CLAMPING TONNAGE HYDRAULIC STRAIN SUM [kN]                                                *)")
    lines.append("(*   7. MOLTEN ALUMINUM LADLE POUR DUAL-COLOR IR PYROMETRY [deg C]                                      *)")
    lines.append("(*   8. 10,000L VACUUM SURGE TANK TRANSDUCER [mbar]                                                     *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    triads = [
        {
            "name": "HeadPressure",
            "desc": "Injection Cylinder Head Hydraulic Pressure",
            "unit": "bar",
            "chA": "r_P_Head_ChA_bar",
            "chB": "r_P_Head_ChB_bar",
            "chC": "r_P_Head_ChC_bar",
            "min_val": 0.0,
            "max_val": 450.0,
            "tol": 15.0,
            "timeout": 0.050,
            "safe_val": 0.0
        },
        {
            "name": "RodPressure",
            "desc": "Injection Cylinder Rod Hydraulic Pressure",
            "unit": "bar",
            "chA": "r_P_Rod_ChA_bar",
            "chB": "r_P_Rod_ChB_bar",
            "chC": "r_P_Rod_ChC_bar",
            "min_val": 0.0,
            "max_val": 450.0,
            "tol": 15.0,
            "timeout": 0.050,
            "safe_val": 0.0
        },
        {
            "name": "PlungerPos",
            "desc": "Plunger Absolute Linear Position",
            "unit": "mm",
            "chA": "r_Pos_Plunger_ChA_mm",
            "chB": "r_Pos_Plunger_ChB_mm",
            "chC": "r_Pos_Plunger_ChC_mm",
            "min_val": -10.0,
            "max_val": 1200.0,
            "tol": 4.0,
            "timeout": 0.020,
            "safe_val": 0.0
        },
        {
            "name": "CavityVac",
            "desc": "Die Cavity Ultra-High Vacuum Pressure",
            "unit": "mbar",
            "chA": "r_P_CavityVac_ChA_mbar",
            "chB": "r_P_CavityVac_ChB_mbar",
            "chC": "r_P_CavityVac_ChC_mbar",
            "min_val": 0.01,
            "max_val": 1050.0,
            "tol": 5.0,
            "timeout": 0.080,
            "safe_val": 1013.25
        },
        {
            "name": "AccumulatorP",
            "desc": "Fast Shot Hydraulic Accumulator N2 Pressure",
            "unit": "bar",
            "chA": "r_P_Accumulator_ChA_bar",
            "chB": "r_P_Accumulator_ChB_bar",
            "chC": "r_P_Accumulator_ChC_bar",
            "min_val": 50.0,
            "max_val": 350.0,
            "tol": 10.0,
            "timeout": 0.050,
            "safe_val": 0.0
        },
        {
            "name": "ClampTonnage",
            "desc": "Total Clamping Tonnage Hydraulic Load",
            "unit": "kN",
            "chA": "r_F_ClampSum_ChA_kN",
            "chB": "r_F_ClampSum_ChB_kN",
            "chC": "r_F_ClampSum_ChC_kN",
            "min_val": -100.0,
            "max_val": 95000.0,
            "tol": 2500.0,
            "timeout": 0.060,
            "safe_val": 0.0
        },
        {
            "name": "MeltTemp",
            "desc": "Molten Aluminum Ladle Pour Pyrometry",
            "unit": "deg C",
            "chA": "r_T_Melt_ChA_degC",
            "chB": "r_T_Melt_ChB_degC",
            "chC": "r_T_Melt_ChC_degC",
            "min_val": 550.0,
            "max_val": 850.0,
            "tol": 25.0,
            "timeout": 0.100,
            "safe_val": 685.0
        },
        {
            "name": "SurgeTankVac",
            "desc": "10,000L Vacuum Surge Tank Vacuum Level",
            "unit": "mbar",
            "chA": "r_P_SurgeTank_ChA_mbar",
            "chB": "r_P_SurgeTank_ChB_mbar",
            "chC": "r_P_SurgeTank_ChC_mbar",
            "min_val": 0.01,
            "max_val": 1050.0,
            "tol": 8.0,
            "timeout": 0.100,
            "safe_val": 1013.25
        }
    ]

    for tr in triads:
        nm = tr["name"]
        lines.append(f"(* ==================== 2oo3 TMR SUB-ROUTINE: {tr['desc'].upper()} [{tr['unit']}] ==================== *)")
        lines.append(f"(* Set nominal tolerance parameter *)")
        lines.append(f"r_TMR_{nm}_MaxTolerance := {tr['tol']:.2f};")
        lines.append("")
        lines.append(f"(* Step 1.1: Range boundary plausibility check for Channel A [{tr['unit']}] *)")
        lines.append(f"IF ({tr['chA']} >= {tr['min_val']:.2f}) AND ({tr['chA']} <= {tr['max_val']:.2f}) THEN")
        lines.append(f"    b_TMR_{nm}_ChA_Healthy := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    b_TMR_{nm}_ChA_Healthy := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.2: Range boundary plausibility check for Channel B [{tr['unit']}] *)")
        lines.append(f"IF ({tr['chB']} >= {tr['min_val']:.2f}) AND ({tr['chB']} <= {tr['max_val']:.2f}) THEN")
        lines.append(f"    b_TMR_{nm}_ChB_Healthy := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    b_TMR_{nm}_ChB_Healthy := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.3: Range boundary plausibility check for Channel C [{tr['unit']}] *)")
        lines.append(f"IF ({tr['chC']} >= {tr['min_val']:.2f}) AND ({tr['chC']} <= {tr['max_val']:.2f}) THEN")
        lines.append(f"    b_TMR_{nm}_ChC_Healthy := TRUE;")
        lines.append(f"ELSE")
        lines.append(f"    b_TMR_{nm}_ChC_Healthy := FALSE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)")
        lines.append(f"r_Temp_Diff := ABS({tr['chA']} - {tr['chB']});")
        lines.append(f"r_Temp_Val := ABS({tr['chB']} - {tr['chC']});")
        lines.append(f"r_Temp_Sum := ABS({tr['chC']} - {tr['chA']});")
        lines.append("")
        lines.append(f"IF (b_TMR_{nm}_ChA_Healthy AND b_TMR_{nm}_ChB_Healthy AND (r_Temp_Diff > r_TMR_{nm}_MaxTolerance)) OR")
        lines.append(f"   (b_TMR_{nm}_ChB_Healthy AND b_TMR_{nm}_ChC_Healthy AND (r_Temp_Val > r_TMR_{nm}_MaxTolerance)) OR")
        lines.append(f"   (b_TMR_{nm}_ChC_Healthy AND b_TMR_{nm}_ChA_Healthy AND (r_Temp_Sum > r_TMR_{nm}_MaxTolerance)) THEN")
        lines.append(f"    r_TMR_{nm}_DiscrepancyTimer_s := r_TMR_{nm}_DiscrepancyTimer_s + r_ScanTimeDelta_s;")
        lines.append(f"ELSE")
        lines.append(f"    IF r_TMR_{nm}_DiscrepancyTimer_s > 0.0 THEN")
        lines.append(f"        r_TMR_{nm}_DiscrepancyTimer_s := r_TMR_{nm}_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);")
        lines.append(f"        IF r_TMR_{nm}_DiscrepancyTimer_s < 0.0 THEN")
        lines.append(f"            r_TMR_{nm}_DiscrepancyTimer_s := 0.0;")
        lines.append(f"        END_IF;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.5: Discrepancy timeout persistence evaluation *)")
        lines.append(f"IF r_TMR_{nm}_DiscrepancyTimer_s >= {tr['timeout']:.3f} THEN")
        lines.append(f"    (* Identify diverging single channel out of triad *)")
        lines.append(f"    IF (r_Temp_Diff > r_TMR_{nm}_MaxTolerance) AND (r_Temp_Sum > r_TMR_{nm}_MaxTolerance) THEN")
        lines.append(f"        b_TMR_{nm}_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)")
        lines.append(f"    ELSIF (r_Temp_Diff > r_TMR_{nm}_MaxTolerance) AND (r_Temp_Val > r_TMR_{nm}_MaxTolerance) THEN")
        lines.append(f"        b_TMR_{nm}_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)")
        lines.append(f"    ELSIF (r_Temp_Val > r_TMR_{nm}_MaxTolerance) AND (r_Temp_Sum > r_TMR_{nm}_MaxTolerance) THEN")
        lines.append(f"        b_TMR_{nm}_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.6: Calculate active healthy channel count *)")
        lines.append(f"i_TMR_{nm}_HealthyCount := 0;")
        lines.append(f"IF b_TMR_{nm}_ChA_Healthy THEN i_TMR_{nm}_HealthyCount := i_TMR_{nm}_HealthyCount + 1; END_IF;")
        lines.append(f"IF b_TMR_{nm}_ChB_Healthy THEN i_TMR_{nm}_HealthyCount := i_TMR_{nm}_HealthyCount + 1; END_IF;")
        lines.append(f"IF b_TMR_{nm}_ChC_Healthy THEN i_TMR_{nm}_HealthyCount := i_TMR_{nm}_HealthyCount + 1; END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)")
        lines.append(f"IF i_TMR_{nm}_HealthyCount = 3 THEN")
        lines.append(f"    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)")
        lines.append(f"    b_TMR_{nm}_Degraded := FALSE;")
        lines.append(f"    b_TMR_{nm}_FaultTripped := FALSE;")
        lines.append(f"    IF (({tr['chA']} >= {tr['chB']}) AND ({tr['chA']} <= {tr['chC']})) OR (({tr['chA']} >= {tr['chC']}) AND ({tr['chA']} <= {tr['chB']})) THEN")
        lines.append(f"        r_TMR_{nm}_VotedVal := {tr['chA']};")
        lines.append(f"    ELSIF (({tr['chB']} >= {tr['chA']}) AND ({tr['chB']} <= {tr['chC']})) OR (({tr['chB']} >= {tr['chC']}) AND ({tr['chB']} <= {tr['chA']})) THEN")
        lines.append(f"        r_TMR_{nm}_VotedVal := {tr['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        r_TMR_{nm}_VotedVal := {tr['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF i_TMR_{nm}_HealthyCount = 2 THEN")
        lines.append(f"    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)")
        lines.append(f"    b_TMR_{nm}_Degraded := TRUE;")
        lines.append(f"    b_TMR_{nm}_FaultTripped := FALSE;")
        lines.append(f"    IF b_TMR_{nm}_ChA_Healthy AND b_TMR_{nm}_ChB_Healthy THEN")
        lines.append(f"        r_TMR_{nm}_VotedVal := 0.5 * ({tr['chA']} + {tr['chB']});")
        lines.append(f"    ELSIF b_TMR_{nm}_ChB_Healthy AND b_TMR_{nm}_ChC_Healthy THEN")
        lines.append(f"        r_TMR_{nm}_VotedVal := 0.5 * ({tr['chB']} + {tr['chC']});")
        lines.append(f"    ELSE")
        lines.append(f"        r_TMR_{nm}_VotedVal := 0.5 * ({tr['chC']} + {tr['chA']});")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF i_TMR_{nm}_HealthyCount = 1 THEN")
        lines.append(f"    (* Degraded 1oo1 Single Healthy Channel Fallback *)")
        lines.append(f"    b_TMR_{nm}_Degraded := TRUE;")
        lines.append(f"    b_TMR_{nm}_FaultTripped := FALSE;")
        lines.append(f"    IF b_TMR_{nm}_ChA_Healthy THEN")
        lines.append(f"        r_TMR_{nm}_VotedVal := {tr['chA']};")
        lines.append(f"    ELSIF b_TMR_{nm}_ChB_Healthy THEN")
        lines.append(f"        r_TMR_{nm}_VotedVal := {tr['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        r_TMR_{nm}_VotedVal := {tr['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    (* Complete Triad Failure — Safety Fallback *)")
        lines.append(f"    b_TMR_{nm}_Degraded := TRUE;")
        lines.append(f"    b_TMR_{nm}_FaultTripped := TRUE;")
        lines.append(f"    r_TMR_{nm}_VotedVal := {tr['safe_val']:.2f};")
        lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* ==================== REAL-TIME PLUNGER VELOCITY DIFFERENTIATION & FILTERING ==================== *)")
    lines.append("(* Compute differentiated velocity from voted linear displacement: v = (pos_k - pos_{k-1}) / dt *)")
    lines.append("IF r_ScanTimeDelta_s > 0.0001 THEN")
    lines.append("    r_Calculated_Velocity_mps := (r_TMR_PlungerPos_VotedVal - r_Plunger_Pos_Prev_mm) / (r_ScanTimeDelta_s * 1000.0);")
    lines.append("ELSE")
    lines.append("    r_Calculated_Velocity_mps := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* First-order low-pass filter to reject high-frequency optical encoder quantisation jitter *)")
    lines.append("r_Act_PlungerVelocity_mps := (0.82 * r_Act_PlungerVelocity_mps) + (0.18 * r_Calculated_Velocity_mps);")
    lines.append("r_Plunger_Pos_Prev_mm := r_TMR_PlungerPos_VotedVal;")
    lines.append("")
    lines.append("(* Track peak fast shot velocity achieved during active injection phase *)")
    lines.append("IF (i_SubPhase_Casting >= 9) AND (r_Act_PlungerVelocity_mps > r_Act_PeakFastShotVel_mps) THEN")
    lines.append("    r_Act_PeakFastShotVel_mps := r_Act_PlungerVelocity_mps;")
    lines.append("END_IF;")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase1()
    print(f"Phase 1 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
