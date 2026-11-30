#!/usr/bin/env python3
"""
scratch/brew_p2_tmr.py
Generates Phase 1: Multi-Channel 2oo3 Triple Modular Redundancy (TMR) Sensor Voting
for 5 critical brewhouse sensor triads:
1. Bed Differential Pressure (PT_Bed_DiffPress) [mbar]
2. Wort Runoff Optical Turbidity (AT_Turbidity_Wort) [EBC]
3. Sparging Water Temperature RTDs (TT_SpargeWater) [deg C]
4. Mash Transfer Magnetic Flowmeters (FT_MashTransfer) [hl/h]
5. Rake Knife Height Position LVDTs (ZT_RakeHeight) [mm]
Includes discrepancy timers, degradation to 2oo2/1oo1, fail-safe freeze, and bumpless transfer.
"""

def generate_triad_block(idx, name, desc, unit, tag_in, max_disc, disc_time_ms, max_slew, out_var):
    lines = []
    lines.append(f"    (* ----------------------------------------------------------------------------------------- *)")
    lines.append(f"    (* SENSOR TRIAD {idx}: {desc.upper()} [{unit}] *)")
    lines.append(f"    (* ----------------------------------------------------------------------------------------- *)")
    lines.append(f"    rTMR{idx}_ChA_Val := {tag_in}_ChA_{unit};")
    lines.append(f"    rTMR{idx}_ChB_Val := {tag_in}_ChB_{unit};")
    lines.append(f"    rTMR{idx}_ChC_Val := {tag_in}_ChC_{unit};")
    lines.append(f"    rTMR{idx}_MaxDiscrepancy_{unit} := {max_disc:.2f};")
    lines.append(f"    udiTMR{idx}_MaxDiscrepTime_ms := {disc_time_ms};")
    lines.append("")
    lines.append(f"    (* Pairwise Absolute Discrepancy Computation *)")
    lines.append(f"    rTMR{idx}_Diff_AB := ABS(rTMR{idx}_ChA_Val - rTMR{idx}_ChB_Val);")
    lines.append(f"    rTMR{idx}_Diff_BC := ABS(rTMR{idx}_ChB_Val - rTMR{idx}_ChC_Val);")
    lines.append(f"    rTMR{idx}_Diff_CA := ABS(rTMR{idx}_ChC_Val - rTMR{idx}_ChA_Val);")
    lines.append("")
    lines.append(f"    (* Pair A-B Discrepancy Timer Accumulator & Debounce *)")
    lines.append(f"    IF rTMR{idx}_Diff_AB > rTMR{idx}_MaxDiscrepancy_{unit} THEN")
    lines.append(f"        IF udiTMR{idx}_DiscrepTimer_AB_ms < 60000 THEN")
    lines.append(f"            udiTMR{idx}_DiscrepTimer_AB_ms := udiTMR{idx}_DiscrepTimer_AB_ms + 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSE")
    lines.append(f"        IF udiTMR{idx}_DiscrepTimer_AB_ms > 0 THEN")
    lines.append(f"            udiTMR{idx}_DiscrepTimer_AB_ms := udiTMR{idx}_DiscrepTimer_AB_ms - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Pair B-C Discrepancy Timer Accumulator & Debounce *)")
    lines.append(f"    IF rTMR{idx}_Diff_BC > rTMR{idx}_MaxDiscrepancy_{unit} THEN")
    lines.append(f"        IF udiTMR{idx}_DiscrepTimer_BC_ms < 60000 THEN")
    lines.append(f"            udiTMR{idx}_DiscrepTimer_BC_ms := udiTMR{idx}_DiscrepTimer_BC_ms + 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSE")
    lines.append(f"        IF udiTMR{idx}_DiscrepTimer_BC_ms > 0 THEN")
    lines.append(f"            udiTMR{idx}_DiscrepTimer_BC_ms := udiTMR{idx}_DiscrepTimer_BC_ms - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Pair C-A Discrepancy Timer Accumulator & Debounce *)")
    lines.append(f"    IF rTMR{idx}_Diff_CA > rTMR{idx}_MaxDiscrepancy_{unit} THEN")
    lines.append(f"        IF udiTMR{idx}_DiscrepTimer_CA_ms < 60000 THEN")
    lines.append(f"            udiTMR{idx}_DiscrepTimer_CA_ms := udiTMR{idx}_DiscrepTimer_CA_ms + 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSE")
    lines.append(f"        IF udiTMR{idx}_DiscrepTimer_CA_ms > 0 THEN")
    lines.append(f"            udiTMR{idx}_DiscrepTimer_CA_ms := udiTMR{idx}_DiscrepTimer_CA_ms - 1;")
    lines.append(f"        END_IF;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Channel Individual Fault Isolation & Health Bit Assignment *)")
    lines.append(f"    IF (udiTMR{idx}_DiscrepTimer_AB_ms >= udiTMR{idx}_MaxDiscrepTime_ms) AND (udiTMR{idx}_DiscrepTimer_CA_ms >= udiTMR{idx}_MaxDiscrepTime_ms) THEN")
    lines.append(f"        bTMR{idx}_ChA_Healthy := FALSE; (* Channel A isolated as divergent *)")
    lines.append(f"    ELSIF bResetSystem THEN")
    lines.append(f"        bTMR{idx}_ChA_Healthy := TRUE;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    IF (udiTMR{idx}_DiscrepTimer_AB_ms >= udiTMR{idx}_MaxDiscrepTime_ms) AND (udiTMR{idx}_DiscrepTimer_BC_ms >= udiTMR{idx}_MaxDiscrepTime_ms) THEN")
    lines.append(f"        bTMR{idx}_ChB_Healthy := FALSE; (* Channel B isolated as divergent *)")
    lines.append(f"    ELSIF bResetSystem THEN")
    lines.append(f"        bTMR{idx}_ChB_Healthy := TRUE;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    IF (udiTMR{idx}_DiscrepTimer_BC_ms >= udiTMR{idx}_MaxDiscrepTime_ms) AND (udiTMR{idx}_DiscrepTimer_CA_ms >= udiTMR{idx}_MaxDiscrepTime_ms) THEN")
    lines.append(f"        bTMR{idx}_ChC_Healthy := FALSE; (* Channel C isolated as divergent *)")
    lines.append(f"    ELSIF bResetSystem THEN")
    lines.append(f"        bTMR{idx}_ChC_Healthy := TRUE;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Multi-Tier Voting Logic & Bumpless Degradation State Selection *)")
    lines.append(f"    IF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChB_Healthy AND bTMR{idx}_ChC_Healthy THEN")
    lines.append(f"        (* Nominal 2oo3 Median Voting *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := FALSE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := FALSE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        IF ((rTMR{idx}_ChA_Val >= rTMR{idx}_ChB_Val) AND (rTMR{idx}_ChA_Val <= rTMR{idx}_ChC_Val)) OR ((rTMR{idx}_ChA_Val <= rTMR{idx}_ChB_Val) AND (rTMR{idx}_ChA_Val >= rTMR{idx}_ChC_Val)) THEN")
    lines.append(f"            rTMR{idx}_Voted_Raw := rTMR{idx}_ChA_Val;")
    lines.append(f"        ELSIF ((rTMR{idx}_ChB_Val >= rTMR{idx}_ChA_Val) AND (rTMR{idx}_ChB_Val <= rTMR{idx}_ChC_Val)) OR ((rTMR{idx}_ChB_Val <= rTMR{idx}_ChA_Val) AND (rTMR{idx}_ChB_Val >= rTMR{idx}_ChC_Val)) THEN")
    lines.append(f"            rTMR{idx}_Voted_Raw := rTMR{idx}_ChB_Val;")
    lines.append(f"        ELSE")
    lines.append(f"            rTMR{idx}_Voted_Raw := rTMR{idx}_ChC_Val;")
    lines.append(f"        END_IF;")
    lines.append(f"    ELSIF (NOT bTMR{idx}_ChA_Healthy) AND bTMR{idx}_ChB_Healthy AND bTMR{idx}_ChC_Healthy THEN")
    lines.append(f"        (* Degraded 2oo2 Averaging Mode (B + C) *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := TRUE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := FALSE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        rTMR{idx}_Voted_Raw := (rTMR{idx}_ChB_Val + rTMR{idx}_ChC_Val) * 0.50;")
    lines.append(f"    ELSIF bTMR{idx}_ChA_Healthy AND (NOT bTMR{idx}_ChB_Healthy) AND bTMR{idx}_ChC_Healthy THEN")
    lines.append(f"        (* Degraded 2oo2 Averaging Mode (A + C) *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := TRUE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := FALSE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        rTMR{idx}_Voted_Raw := (rTMR{idx}_ChA_Val + rTMR{idx}_ChC_Val) * 0.50;")
    lines.append(f"    ELSIF bTMR{idx}_ChA_Healthy AND bTMR{idx}_ChB_Healthy AND (NOT bTMR{idx}_ChC_Healthy) THEN")
    lines.append(f"        (* Degraded 2oo2 Averaging Mode (A + B) *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := TRUE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := FALSE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        rTMR{idx}_Voted_Raw := (rTMR{idx}_ChA_Val + rTMR{idx}_ChB_Val) * 0.50;")
    lines.append(f"    ELSIF bTMR{idx}_ChA_Healthy AND (NOT bTMR{idx}_ChB_Healthy) AND (NOT bTMR{idx}_ChC_Healthy) THEN")
    lines.append(f"        (* Degraded 1oo1 Single-Channel Mode (A Only) *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := FALSE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := TRUE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        rTMR{idx}_Voted_Raw := rTMR{idx}_ChA_Val;")
    lines.append(f"    ELSIF (NOT bTMR{idx}_ChA_Healthy) AND bTMR{idx}_ChB_Healthy AND (NOT bTMR{idx}_ChC_Healthy) THEN")
    lines.append(f"        (* Degraded 1oo1 Single-Channel Mode (B Only) *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := FALSE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := TRUE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        rTMR{idx}_Voted_Raw := rTMR{idx}_ChB_Val;")
    lines.append(f"    ELSIF (NOT bTMR{idx}_ChA_Healthy) AND (NOT bTMR{idx}_ChB_Healthy) AND bTMR{idx}_ChC_Healthy THEN")
    lines.append(f"        (* Degraded 1oo1 Single-Channel Mode (C Only) *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := FALSE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := TRUE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := FALSE;")
    lines.append(f"        rTMR{idx}_Voted_Raw := rTMR{idx}_ChC_Val;")
    lines.append(f"    ELSE")
    lines.append(f"        (* Critical Total Triad Failure: Latch Last Valid Value & Alarm *)")
    lines.append(f"        bTMR{idx}_Degraded_2oo2 := FALSE;")
    lines.append(f"        bTMR{idx}_Degraded_1oo1 := FALSE;")
    lines.append(f"        bTMR{idx}_TotalFailure  := TRUE;")
    lines.append(f"        rTMR{idx}_Voted_Raw     := rTMR{idx}_Voted_Last;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* First-Scan Bumpless Seeding *)")
    lines.append(f"    IF udiScanCounter <= 1 THEN")
    lines.append(f"        rTMR{idx}_Voted_Last := rTMR{idx}_Voted_Raw;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Bumpless Slew Rate Limiting Filter *)")
    lines.append(f"    IF (rTMR{idx}_Voted_Raw - rTMR{idx}_Voted_Last) > ({max_slew:.3f} * rDeltaTime_sec) THEN")
    lines.append(f"        rTMR{idx}_Voted_Last := rTMR{idx}_Voted_Last + ({max_slew:.3f} * rDeltaTime_sec);")
    lines.append(f"    ELSIF (rTMR{idx}_Voted_Raw - rTMR{idx}_Voted_Last) < (-{max_slew:.3f} * rDeltaTime_sec) THEN")
    lines.append(f"        rTMR{idx}_Voted_Last := rTMR{idx}_Voted_Last - ({max_slew:.3f} * rDeltaTime_sec);")
    lines.append(f"    ELSE")
    lines.append(f"        rTMR{idx}_Voted_Last := rTMR{idx}_Voted_Raw;")
    lines.append(f"    END_IF;")
    lines.append("")
    lines.append(f"    (* Assign Final Calibrated Output *)")
    lines.append(f"    {out_var} := rTMR{idx}_Voted_Last;")
    lines.append("")
    return lines

def generate_phase1_tmr():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION     *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("(* Evaluates 5 redundant sensor triads with pairwise deviation monitoring and bumpless transfer:     *)")
    lines.append("(*  Triad 1: Lauter Tun False Bottom Differential Pressure Transducers (PT_Bed_DiffPress) [mbar]     *)")
    lines.append("(*  Triad 2: Dynamic Wort Runoff Optical Absorption Spectrophotometers (AT_Turbidity_Wort) [EBC]     *)")
    lines.append("(*  Triad 3: Sparging Hot Liquor Distribution Water Temperature RTDs (TT_SpargeWater) [deg C]       *)")
    lines.append("(*  Triad 4: Mash Infeed Transfer Magnetic Inductive Flowmeters (FT_MashTransfer) [hl/h]            *)")
    lines.append("(*  Triad 5: Rake Machine Knife Vertical Height Position Encoders (ZT_RakeHeight) [mm]             *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")

    # Triad 1
    lines.extend(generate_triad_block(
        idx=1,
        name="Bed_DiffPress",
        desc="Lauter Tun Bed Differential Pressure Transducers",
        unit="mbar",
        tag_in="rPT_Bed_DiffPress",
        max_disc=2.50,
        disc_time_ms=500,
        max_slew=20.0,
        out_var="rVoted_Bed_DiffPress_mbar"
    ))

    # Triad 2
    lines.extend(generate_triad_block(
        idx=2,
        name="WortTurbidity",
        desc="Wort Flow Turbidity Optical Absorption Photometers",
        unit="EBC",
        tag_in="rAT_Turbidity_Wort",
        max_disc=3.00,
        disc_time_ms=800,
        max_slew=15.0,
        out_var="rVoted_WortTurbidity_EBC"
    ))

    # Triad 3
    lines.extend(generate_triad_block(
        idx=3,
        name="SpargeWaterTemp",
        desc="Sparging Water Temperature Pt100 RTDs",
        unit="degC",
        tag_in="rTT_SpargeWater",
        max_disc=0.80,
        disc_time_ms=1000,
        max_slew=2.5,
        out_var="rVoted_SpargeWaterTemp_degC"
    ))

    # Triad 4
    lines.extend(generate_triad_block(
        idx=4,
        name="MashTransferFlow",
        desc="Mash Infeed Electromagnetic Flowmeters",
        unit="hlh",
        tag_in="rFT_MashTransfer",
        max_disc=12.0,
        disc_time_ms=600,
        max_slew=80.0,
        out_var="rVoted_MashTransferFlow_hlh"
    ))

    # Triad 5
    lines.extend(generate_triad_block(
        idx=5,
        name="RakeHeight",
        desc="Rake Machine Knife Vertical Height Position LVDTs",
        unit="mm",
        tag_in="rZT_RakeHeight",
        max_disc=5.00,
        disc_time_ms=400,
        max_slew=30.0,
        out_var="rVoted_RakeHeight_mm"
    ))

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase1_tmr()
    print(f"Generated {len(content)} characters in brew_p2_tmr.py")
