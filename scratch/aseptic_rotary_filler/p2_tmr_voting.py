"""
Phase 1: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
Generates exhaustive, unrolled 2oo3 voting, discrepancy timing, range plausibility,
median-of-3 selection, and bumpless degradation across 6 critical sensor triads.
"""

def _emit_triad(name: str, chA: str, chB: str, chC: str,
                okA: str, okB: str, okC: str,
                min_rng: float, max_rng: float, tol: float,
                disc_time_ms: float, safe_fallback: float,
                unit: str, desc: str, y_idx: int) -> list:
    L = []
    L.append(f"(* ---------------------------------------------------------------------------- *)")
    L.append(f"(* TMR 2oo3 Triad {y_idx}: {desc} [{unit}] *)")
    L.append(f"(* ---------------------------------------------------------------------------- *)")
    L.append(f"rTMR_{name}_Tol := {tol:.4f}; (* Discrepancy threshold [{unit}] *)")
    L.append(f"(* Step 1: Hardware transmitter health + physical plausibility range gating [{min_rng:.2f} .. {max_rng:.2f} {unit}] *)")
    L.append(f"IF (NOT {okA}) OR ({chA} < {min_rng:.4f}) OR ({chA} > {max_rng:.4f}) THEN")
    L.append(f"    bTMR_{name}_FltA := TRUE;")
    L.append("ELSE")
    L.append(f"    bTMR_{name}_FltA := FALSE;")
    L.append("END_IF;")
    L.append(f"IF (NOT {okB}) OR ({chB} < {min_rng:.4f}) OR ({chB} > {max_rng:.4f}) THEN")
    L.append(f"    bTMR_{name}_FltB := TRUE;")
    L.append("ELSE")
    L.append(f"    bTMR_{name}_FltB := FALSE;")
    L.append("END_IF;")
    L.append(f"IF (NOT {okC}) OR ({chC} < {min_rng:.4f}) OR ({chC} > {max_rng:.4f}) THEN")
    L.append(f"    bTMR_{name}_FltC := TRUE;")
    L.append("ELSE")
    L.append(f"    bTMR_{name}_FltC := FALSE;")
    L.append("END_IF;")
    L.append("")
    L.append(f"(* Step 2: Pairwise discrepancy timers (AB, BC, AC) with {disc_time_ms:.1f} [ms] persistency *)")
    L.append(f"IF (NOT bTMR_{name}_FltA) AND (NOT bTMR_{name}_FltB) THEN")
    L.append(f"    IF ABS({chA} - {chB}) > rTMR_{name}_Tol THEN")
    L.append(f"        rTMR_{name}_TimerAB_ms := rTMR_{name}_TimerAB_ms + rScanTime_ms;")
    L.append("    ELSE")
    L.append(f"        IF rTMR_{name}_TimerAB_ms > 0.0 THEN")
    L.append(f"            rTMR_{name}_TimerAB_ms := MAX(0.0, rTMR_{name}_TimerAB_ms - (2.0 * rScanTime_ms));")
    L.append("        END_IF;")
    L.append("    END_IF;")
    L.append("ELSE")
    L.append(f"    rTMR_{name}_TimerAB_ms := {disc_time_ms:.1f};")
    L.append("END_IF;")
    L.append("")
    L.append(f"IF (NOT bTMR_{name}_FltB) AND (NOT bTMR_{name}_FltC) THEN")
    L.append(f"    IF ABS({chB} - {chC}) > rTMR_{name}_Tol THEN")
    L.append(f"        rTMR_{name}_TimerBC_ms := rTMR_{name}_TimerBC_ms + rScanTime_ms;")
    L.append("    ELSE")
    L.append(f"        IF rTMR_{name}_TimerBC_ms > 0.0 THEN")
    L.append(f"            rTMR_{name}_TimerBC_ms := MAX(0.0, rTMR_{name}_TimerBC_ms - (2.0 * rScanTime_ms));")
    L.append("        END_IF;")
    L.append("    END_IF;")
    L.append("ELSE")
    L.append(f"    rTMR_{name}_TimerBC_ms := {disc_time_ms:.1f};")
    L.append("END_IF;")
    L.append("")
    L.append(f"IF (NOT bTMR_{name}_FltA) AND (NOT bTMR_{name}_FltC) THEN")
    L.append(f"    IF ABS({chA} - {chC}) > rTMR_{name}_Tol THEN")
    L.append(f"        rTMR_{name}_TimerAC_ms := rTMR_{name}_TimerAC_ms + rScanTime_ms;")
    L.append("    ELSE")
    L.append(f"        IF rTMR_{name}_TimerAC_ms > 0.0 THEN")
    L.append(f"            rTMR_{name}_TimerAC_ms := MAX(0.0, rTMR_{name}_TimerAC_ms - (2.0 * rScanTime_ms));")
    L.append("        END_IF;")
    L.append("    END_IF;")
    L.append("ELSE")
    L.append(f"    rTMR_{name}_TimerAC_ms := {disc_time_ms:.1f};")
    L.append("END_IF;")
    L.append("")
    L.append(f"(* Step 3: Drift fault isolation via persistent discrepancy correlation *)")
    L.append(f"IF (rTMR_{name}_TimerAB_ms >= {disc_time_ms:.1f}) AND (rTMR_{name}_TimerAC_ms >= {disc_time_ms:.1f}) AND (rTMR_{name}_TimerBC_ms < {disc_time_ms:.1f}) THEN")
    L.append(f"    bTMR_{name}_FltA := TRUE;")
    L.append(f"ELSIF (rTMR_{name}_TimerAB_ms >= {disc_time_ms:.1f}) AND (rTMR_{name}_TimerBC_ms >= {disc_time_ms:.1f}) AND (rTMR_{name}_TimerAC_ms < {disc_time_ms:.1f}) THEN")
    L.append(f"    bTMR_{name}_FltB := TRUE;")
    L.append(f"ELSIF (rTMR_{name}_TimerAC_ms >= {disc_time_ms:.1f}) AND (rTMR_{name}_TimerBC_ms >= {disc_time_ms:.1f}) AND (rTMR_{name}_TimerAB_ms < {disc_time_ms:.1f}) THEN")
    L.append(f"    bTMR_{name}_FltC := TRUE;")
    L.append("END_IF;")
    L.append("")
    L.append(f"(* Step 4 & 5: Median-of-3 Selection & Bumpless Degradation to 1oo2 or Safe State *)")
    L.append(f"IF (NOT bTMR_{name}_FltA) AND (NOT bTMR_{name}_FltB) AND (NOT bTMR_{name}_FltC) THEN")
    L.append(f"    (* All 3 channels fully healthy: Compute exact analytical median *)")
    L.append(f"    bTMR_{name}_Degraded := FALSE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    IF (({chA} >= {chB}) AND ({chA} <= {chC})) OR (({chA} >= {chC}) AND ({chA} <= {chB})) THEN")
    L.append(f"        rTMR_{name}_Voted := {chA};")
    L.append(f"    ELSIF (({chB} >= {chA}) AND ({chB} <= {chC})) OR (({chB} >= {chC}) AND ({chB} <= {chA})) THEN")
    L.append(f"        rTMR_{name}_Voted := {chB};")
    L.append("    ELSE")
    L.append(f"        rTMR_{name}_Voted := {chC};")
    L.append("    END_IF;")
    L.append(f"ELSIF (NOT bTMR_{name}_FltA) AND (NOT bTMR_{name}_FltB) THEN")
    L.append(f"    (* Channel C failed: Degrade to 1oo2 average of A and B *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    rTMR_{name}_Voted := 0.5 * ({chA} + {chB});")
    L.append(f"ELSIF (NOT bTMR_{name}_FltB) AND (NOT bTMR_{name}_FltC) THEN")
    L.append(f"    (* Channel A failed: Degrade to 1oo2 average of B and C *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    rTMR_{name}_Voted := 0.5 * ({chB} + {chC});")
    L.append(f"ELSIF (NOT bTMR_{name}_FltA) AND (NOT bTMR_{name}_FltC) THEN")
    L.append(f"    (* Channel B failed: Degrade to 1oo2 average of A and C *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    rTMR_{name}_Voted := 0.5 * ({chA} + {chC});")
    L.append(f"ELSIF (NOT bTMR_{name}_FltA) THEN")
    L.append(f"    (* Double failure: Degrade to single remaining Channel A *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    rTMR_{name}_Voted := {chA};")
    L.append(f"ELSIF (NOT bTMR_{name}_FltB) THEN")
    L.append(f"    (* Double failure: Degrade to single remaining Channel B *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    rTMR_{name}_Voted := {chB};")
    L.append(f"ELSIF (NOT bTMR_{name}_FltC) THEN")
    L.append(f"    (* Double failure: Degrade to single remaining Channel C *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := FALSE;")
    L.append(f"    rTMR_{name}_Voted := {chC};")
    L.append("ELSE")
    L.append(f"    (* Complete loss of triad redundancy: Fail-safe holding *)")
    L.append(f"    bTMR_{name}_Degraded := TRUE;")
    L.append(f"    bTMR_{name}_Tripped  := TRUE;")
    L.append(f"    rTMR_{name}_Voted := {safe_fallback:.4f};")
    L.append("END_IF;")
    L.append(f"y_meas[{y_idx}] := rTMR_{name}_Voted;")
    L.append("")
    return L

def generate_tmr_voting() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS       *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")

    triads = [
        ("TankPress", "rTankPress_ChA_bar", "rTankPress_ChB_bar", "rTankPress_ChC_bar",
         "bTankPress_OkA", "bTankPress_OkB", "bTankPress_OkC",
         0.0, 6.0, 0.15, 150.0, 2.20, "bar", "Product Aseptic Tank Pressure", 1),
        ("TankTemp", "rTankTemp_ChA_degC", "rTankTemp_ChB_degC", "rTankTemp_ChC_degC",
         "bTankTemp_OkA", "bTankTemp_OkB", "bTankTemp_OkC",
         0.0, 150.0, 1.20, 200.0, 4.0, "deg C", "Product Aseptic Tank Temperature", 2),
        ("IsolatorPress", "rIsolatorPress_ChA_Pa", "rIsolatorPress_ChB_Pa", "rIsolatorPress_ChC_Pa",
         "bIsolatorPress_OkA", "bIsolatorPress_OkB", "bIsolatorPress_OkC",
         0.0, 120.0, 4.0, 100.0, 45.0, "Pa", "Aseptic Isolator Differential Pressure", 3),
        ("LN2HeaderPress", "rLN2HeaderPress_ChA_bar", "rLN2HeaderPress_ChB_bar", "rLN2HeaderPress_ChC_bar",
         "bLN2HeaderPress_OkA", "bLN2HeaderPress_OkB", "bLN2HeaderPress_OkC",
         0.0, 4.0, 0.12, 120.0, 0.85, "bar", "LN2 Cryogenic Header Pressure", 4),
        ("PostCapHeadspace", "rPostCapHeadspace_ChA_bar", "rPostCapHeadspace_ChB_bar", "rPostCapHeadspace_ChC_bar",
         "bPostCapHeadspace_OkA", "bPostCapHeadspace_OkB", "bPostCapHeadspace_OkC",
         0.0, 3.5, 0.18, 100.0, 1.25, "bar", "Post-Cap Headspace Internal Pressure", 5),
        ("CIPReturnTemp", "rCIPReturnTemp_ChA_degC", "rCIPReturnTemp_ChB_degC", "rCIPReturnTemp_ChC_degC",
         "bCIPReturnTemp_OkA", "bCIPReturnTemp_OkB", "bCIPReturnTemp_OkC",
         0.0, 160.0, 1.50, 250.0, 20.0, "deg C", "CIP/SIP Sanitation Return Line Temperature", 6),
    ]

    for item in triads:
        lines.extend(_emit_triad(*item))

    return "\n".join(lines)

if __name__ == "__main__":
    t = generate_tmr_voting()
    print(f"p2_tmr_voting chars: {len(t):,}")
