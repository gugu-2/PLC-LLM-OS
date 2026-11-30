#!/usr/bin/env python3
"""
gen_part1_tmr.py
Generates Phase 1: 6-Triad 2oo3 TMR Sensor Voting with Discrepancy Timers,
Bumpless Degradation, and 4-Corner Tie-Bar Tonnage Eccentricity Observer.
"""

def generate_part1() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)")
    a("(* ================================================================================================== *)")
    a("")

    # Define the 6 triads cleanly and unroll each triad completely in IEC 61131-3 ST
    triads = [
        {
            "idx": 1,
            "name": "CLAMPING TONNAGE FORCE",
            "unit": "kN",
            "chA": "rClampForce_ChA_kN",
            "chB": "rClampForce_ChB_kN",
            "chC": "rClampForce_ChC_kN",
            "fltA": "bClampForce_ChA_Fault",
            "fltB": "bClampForce_ChB_Fault",
            "fltC": "bClampForce_ChC_Fault",
            "min_rng": "-500.0",
            "max_rng": "52000.0",
            "disc_lim": "850.0",
            "slew_lim": "1500.0",
            "obs_fb": "x_hat[6] + rSpClampForce_kN",
            "out_var": "rVotedClampForce_kN",
        },
        {
            "idx": 2,
            "name": "SERVO INJECTION PLUNGER POSITION",
            "unit": "mm",
            "chA": "rPlungerPos_ChA_mm",
            "chB": "rPlungerPos_ChB_mm",
            "chC": "rPlungerPos_ChC_mm",
            "fltA": "bPlungerPos_ChA_Fault",
            "fltB": "bPlungerPos_ChB_Fault",
            "fltC": "bPlungerPos_ChC_Fault",
            "min_rng": "-10.0",
            "max_rng": "1300.0",
            "disc_lim": "1.5",
            "slew_lim": "25.0",
            "obs_fb": "x_hat[1] + rSpVPTransferPos_mm",
            "out_var": "rVotedPlungerPos_mm",
        },
        {
            "idx": 3,
            "name": "SHOT CYLINDER & INTENSIFIER PRESSURE",
            "unit": "bar",
            "chA": "rShotPress_ChA_bar",
            "chB": "rShotPress_ChB_bar",
            "chC": "rShotPress_ChC_bar",
            "fltA": "bShotPress_ChA_Fault",
            "fltB": "bShotPress_ChB_Fault",
            "fltC": "bShotPress_ChC_Fault",
            "min_rng": "-5.0",
            "max_rng": "1450.0",
            "disc_lim": "25.0",
            "slew_lim": "180.0",
            "obs_fb": "x_hat[3]",
            "out_var": "rVotedShotPress_bar",
        },
        {
            "idx": 4,
            "name": "ACTIVE MOLD CAVITY VACUUM PRESSURE",
            "unit": "mbar",
            "chA": "rMoldVacuum_ChA_mbar",
            "chB": "rMoldVacuum_ChB_mbar",
            "chC": "rMoldVacuum_ChC_mbar",
            "fltA": "bMoldVacuum_ChA_Fault",
            "fltB": "bMoldVacuum_ChB_Fault",
            "fltC": "bMoldVacuum_ChC_Fault",
            "min_rng": "0.0",
            "max_rng": "1100.0",
            "disc_lim": "6.0",
            "slew_lim": "80.0",
            "obs_fb": "x_hat[7]",
            "out_var": "rVotedMoldVacuum_mbar",
        },
        {
            "idx": 5,
            "name": "NITROGEN ACCUMULATOR CHARGE PRESSURE",
            "unit": "bar",
            "chA": "rAccumPress_ChA_bar",
            "chB": "rAccumPress_ChB_bar",
            "chC": "rAccumPress_ChC_bar",
            "fltA": "bAccumPress_ChA_Fault",
            "fltB": "bAccumPress_ChB_Fault",
            "fltC": "bAccumPress_ChC_Fault",
            "min_rng": "0.0",
            "max_rng": "450.0",
            "disc_lim": "8.0",
            "slew_lim": "35.0",
            "obs_fb": "x_hat[5]",
            "out_var": "rVotedAccumPress_bar",
        },
        {
            "idx": 6,
            "name": "MOLTEN ALUMINUM MELT TEMPERATURE",
            "unit": "deg C",
            "chA": "rMeltTemp_ChA_degC",
            "chB": "rMeltTemp_ChB_degC",
            "chC": "rMeltTemp_ChC_degC",
            "fltA": "bMeltTemp_ChA_Fault",
            "fltB": "bMeltTemp_ChB_Fault",
            "fltC": "bMeltTemp_ChC_Fault",
            "min_rng": "450.0",
            "max_rng": "850.0",
            "disc_lim": "12.0",
            "slew_lim": "15.0",
            "obs_fb": "rSpMeltTemp_degC",
            "out_var": "rVotedMeltTemp_degC",
        },
    ]

    for t in triads:
        idx = t["idx"]
        u = t["unit"]
        a(f"(* --- TRIAD {idx}: {t['name']} [{u}] 2oo3 TMR VOTING ENGINE --- *)")
        a(f"arrTMR_DiscLimit[{idx}] := {t['disc_lim']}; (* Discrepancy threshold [{u}] *)")
        a(f"arrTMR_PrevVal[{idx}] := arrTMR_VotedVal[{idx}];")
        a("")
        a(f"(* Step {idx}.1: Hardware fault & physical out-of-range plausibility validation [{u}] *)")
        a(f"IF {t['fltA']} OR ({t['chA']} < {t['min_rng']}) OR ({t['chA']} > {t['max_rng']}) THEN")
        a(f"    arrTMR_ChA_LatchedFault[{idx}] := TRUE;")
        a("ELSE")
        a(f"    IF bCmdClear OR bCmdReset THEN")
        a(f"        arrTMR_ChA_LatchedFault[{idx}] := FALSE;")
        a("    END_IF;")
        a("END_IF;")
        a("")
        a(f"IF {t['fltB']} OR ({t['chB']} < {t['min_rng']}) OR ({t['chB']} > {t['max_rng']}) THEN")
        a(f"    arrTMR_ChB_LatchedFault[{idx}] := TRUE;")
        a("ELSE")
        a(f"    IF bCmdClear OR bCmdReset THEN")
        a(f"        arrTMR_ChB_LatchedFault[{idx}] := FALSE;")
        a("    END_IF;")
        a("END_IF;")
        a("")
        a(f"IF {t['fltC']} OR ({t['chC']} < {t['min_rng']}) OR ({t['chC']} > {t['max_rng']}) THEN")
        a(f"    arrTMR_ChC_LatchedFault[{idx}] := TRUE;")
        a("ELSE")
        a(f"    IF bCmdClear OR bCmdReset THEN")
        a(f"        arrTMR_ChC_LatchedFault[{idx}] := FALSE;")
        a("    END_IF;")
        a("END_IF;")
        a("")
        a(f"(* Step {idx}.2: Pairwise channel discrepancy persistence timers [ms] *)")
        a(f"IF (NOT arrTMR_ChA_LatchedFault[{idx}]) AND (NOT arrTMR_ChB_LatchedFault[{idx}]) THEN")
        a(f"    IF ABS({t['chA']} - {t['chB']}) > arrTMR_DiscLimit[{idx}] THEN")
        a(f"        arrTMR_DiscTimer_AB_ms[{idx}] := arrTMR_DiscTimer_AB_ms[{idx}] + rCycleTime_ms;")
        a("    ELSE")
        a(f"        arrTMR_DiscTimer_AB_ms[{idx}] := 0.0;")
        a("    END_IF;")
        a("ELSE")
        a(f"    arrTMR_DiscTimer_AB_ms[{idx}] := 0.0;")
        a("END_IF;")
        a("")
        a(f"IF (NOT arrTMR_ChB_LatchedFault[{idx}]) AND (NOT arrTMR_ChC_LatchedFault[{idx}]) THEN")
        a(f"    IF ABS({t['chB']} - {t['chC']}) > arrTMR_DiscLimit[{idx}] THEN")
        a(f"        arrTMR_DiscTimer_BC_ms[{idx}] := arrTMR_DiscTimer_BC_ms[{idx}] + rCycleTime_ms;")
        a("    ELSE")
        a(f"        arrTMR_DiscTimer_BC_ms[{idx}] := 0.0;")
        a("    END_IF;")
        a("ELSE")
        a(f"    arrTMR_DiscTimer_BC_ms[{idx}] := 0.0;")
        a("END_IF;")
        a("")
        a(f"IF (NOT arrTMR_ChA_LatchedFault[{idx}]) AND (NOT arrTMR_ChC_LatchedFault[{idx}]) THEN")
        a(f"    IF ABS({t['chA']} - {t['chC']}) > arrTMR_DiscLimit[{idx}] THEN")
        a(f"        arrTMR_DiscTimer_AC_ms[{idx}] := arrTMR_DiscTimer_AC_ms[{idx}] + rCycleTime_ms;")
        a("    ELSE")
        a(f"        arrTMR_DiscTimer_AC_ms[{idx}] := 0.0;")
        a("    END_IF;")
        a("ELSE")
        a(f"    arrTMR_DiscTimer_AC_ms[{idx}] := 0.0;")
        a("END_IF;")
        a("")
        a(f"(* Step {idx}.3: Automated single-outlier fault isolation after persistence window [ms] *)")
        a(f"IF (arrTMR_DiscTimer_AB_ms[{idx}] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[{idx}] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[{idx}] < rTMR_Persistence_ms) THEN")
        a(f"    arrTMR_ChA_LatchedFault[{idx}] := TRUE; (* Channel A isolated as rogue outlier *)")
        a("END_IF;")
        a(f"IF (arrTMR_DiscTimer_AB_ms[{idx}] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[{idx}] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AC_ms[{idx}] < rTMR_Persistence_ms) THEN")
        a(f"    arrTMR_ChB_LatchedFault[{idx}] := TRUE; (* Channel B isolated as rogue outlier *)")
        a("END_IF;")
        a(f"IF (arrTMR_DiscTimer_AC_ms[{idx}] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_BC_ms[{idx}] >= rTMR_Persistence_ms) AND (arrTMR_DiscTimer_AB_ms[{idx}] < rTMR_Persistence_ms) THEN")
        a(f"    arrTMR_ChC_LatchedFault[{idx}] := TRUE; (* Channel C isolated as rogue outlier *)")
        a("END_IF;")
        a("")
        a(f"(* Step {idx}.4: Deterministic 2oo3 -> 1oo2 -> 1oo1 -> Observer Prediction Voting *)")
        a(f"IF (NOT arrTMR_ChA_LatchedFault[{idx}]) AND (NOT arrTMR_ChB_LatchedFault[{idx}]) AND (NOT arrTMR_ChC_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 0; (* 2oo3 Healthy Triple Redundancy *)")
        a(f"    (* Exact median computation across A, B, C [{u}] *)")
        a(f"    IF (({t['chA']} >= {t['chB']}) AND ({t['chA']} <= {t['chC']})) OR (({t['chA']} <= {t['chB']}) AND ({t['chA']} >= {t['chC']})) THEN")
        a(f"        arrTMR_VotedVal[{idx}] := {t['chA']};")
        a(f"    ELSIF (({t['chB']} >= {t['chA']}) AND ({t['chB']} <= {t['chC']})) OR (({t['chB']} <= {t['chA']}) AND ({t['chB']} >= {t['chC']})) THEN")
        a(f"        arrTMR_VotedVal[{idx}] := {t['chB']};")
        a("    ELSE")
        a(f"        arrTMR_VotedVal[{idx}] := {t['chC']};")
        a("    END_IF;")
        a(f"ELSIF (NOT arrTMR_ChA_LatchedFault[{idx}]) AND (NOT arrTMR_ChB_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 1; (* 1oo2 Degraded: ChA + ChB active *)")
        a(f"    arrTMR_VotedVal[{idx}] := 0.5 * ({t['chA']} + {t['chB']});")
        a(f"ELSIF (NOT arrTMR_ChB_LatchedFault[{idx}]) AND (NOT arrTMR_ChC_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 1; (* 1oo2 Degraded: ChB + ChC active *)")
        a(f"    arrTMR_VotedVal[{idx}] := 0.5 * ({t['chB']} + {t['chC']});")
        a(f"ELSIF (NOT arrTMR_ChA_LatchedFault[{idx}]) AND (NOT arrTMR_ChC_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 1; (* 1oo2 Degraded: ChA + ChC active *)")
        a(f"    arrTMR_VotedVal[{idx}] := 0.5 * ({t['chA']} + {t['chC']});")
        a(f"ELSIF (NOT arrTMR_ChA_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 2; (* 1oo1 Critical: Only ChA active *)")
        a(f"    arrTMR_VotedVal[{idx}] := {t['chA']};")
        a(f"ELSIF (NOT arrTMR_ChB_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 2; (* 1oo1 Critical: Only ChB active *)")
        a(f"    arrTMR_VotedVal[{idx}] := {t['chB']};")
        a(f"ELSIF (NOT arrTMR_ChC_LatchedFault[{idx}]) THEN")
        a(f"    arrTMR_Mode[{idx}] := 2; (* 1oo1 Critical: Only ChC active *)")
        a(f"    arrTMR_VotedVal[{idx}] := {t['chC']};")
        a("ELSE")
        a(f"    arrTMR_Mode[{idx}] := 3; (* Observer Prediction Fallback Active *)")
        a(f"    arrTMR_VotedVal[{idx}] := {t['obs_fb']};")
        a("END_IF;")
        a("")
        a(f"(* Step {idx}.5: Bumpless transfer slew-rate limiter during degradation transitions [{u}/scan] *)")
        a(f"IF arrTMR_Mode[{idx}] > 0 THEN")
        a(f"    IF (arrTMR_VotedVal[{idx}] - arrTMR_PrevVal[{idx}]) > {t['slew_lim']} THEN")
        a(f"        arrTMR_VotedVal[{idx}] := arrTMR_PrevVal[{idx}] + {t['slew_lim']};")
        a(f"    ELSIF (arrTMR_VotedVal[{idx}] - arrTMR_PrevVal[{idx}]) < -{t['slew_lim']} THEN")
        a(f"        arrTMR_VotedVal[{idx}] := arrTMR_PrevVal[{idx}] - {t['slew_lim']};")
        a("    END_IF;")
        a("END_IF;")
        a(f"{t['out_var']} := arrTMR_VotedVal[{idx}];")
        a("")

    a("(* --- PHASE 1B: 4-CORNER TIE-BAR TONNAGE BALANCE & PLATEN ECCENTRICITY OBSERVER --- *)")
    a("rTieBarMean_kN := 0.25 * (rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN + rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN);")
    a("rTieBarMaxDev_kN := ABS(rTieBar1_TopOp_kN - rTieBarMean_kN);")
    a("IF ABS(rTieBar2_TopNonOp_kN - rTieBarMean_kN) > rTieBarMaxDev_kN THEN")
    a("    rTieBarMaxDev_kN := ABS(rTieBar2_TopNonOp_kN - rTieBarMean_kN);")
    a("END_IF;")
    a("IF ABS(rTieBar3_BotOp_kN - rTieBarMean_kN) > rTieBarMaxDev_kN THEN")
    a("    rTieBarMaxDev_kN := ABS(rTieBar3_BotOp_kN - rTieBarMean_kN);")
    a("END_IF;")
    a("IF ABS(rTieBar4_BotNonOp_kN - rTieBarMean_kN) > rTieBarMaxDev_kN THEN")
    a("    rTieBarMaxDev_kN := ABS(rTieBar4_BotNonOp_kN - rTieBarMean_kN);")
    a("END_IF;")
    a("")
    a("(* Diagonal twist load & vertical platen bending moment across 3,150 mm tie-bar pitch *)")
    a("rTieBarDiagDiff13_kN := (rTieBar1_TopOp_kN + rTieBar4_BotNonOp_kN) - (rTieBar2_TopNonOp_kN + rTieBar3_BotOp_kN);")
    a("rTieBarTopBotMoment_kNm := ((rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN) - (rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN)) * 1.575;")
    a("IF rTieBarMean_kN > 500.0 THEN")
    a("    rTieBarEccentricity_pct := (rTieBarMaxDev_kN / rTieBarMean_kN) * 100.0; (* Asymmetry [%] *)")
    a("ELSE")
    a("    rTieBarEccentricity_pct := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- PHASE 1C: HIGH-SPEED PLUNGER KINEMATIC DIFFERENTIATION & >40G ACCELERATION TELEMETRY --- *)")
    a("IF rCycleTime_s > 0.00001 THEN")
    a("    (* Blend high-bandwidth tachometer with differentiated 2oo3 TMR position [m/s] *)")
    a("    rCalcPlungerVel_mps := 0.65 * rPlungerVel_Direct_mps + 0.35 * ((rVotedPlungerPos_mm - rPrevPlungerPos_mm) / (1000.0 * rCycleTime_s));")
    a("    (* Blend piezo accelerometer with velocity derivative [m/s2] *)")
    a("    rCalcPlungerAccel_mps2 := 0.70 * rPlungerAccel_Sensor_mps2 + 0.30 * ((rCalcPlungerVel_mps - rPrevPlungerVel_mps) / rCycleTime_s);")
    a("ELSE")
    a("    rCalcPlungerVel_mps := rPlungerVel_Direct_mps;")
    a("    rCalcPlungerAccel_mps2 := rPlungerAccel_Sensor_mps2;")
    a("END_IF;")
    a("rPrevPlungerPos_mm := rVotedPlungerPos_mm;")
    a("rPrevPlungerVel_mps := rCalcPlungerVel_mps;")
    a("IF ABS(rCalcPlungerAccel_mps2 / 9.80665) > rPeakShotAccel_G THEN")
    a("    rPeakShotAccel_G := ABS(rCalcPlungerAccel_mps2 / 9.80665); (* Peak acceleration [G] *)")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part1()
    print(f"Part 1 chars: {len(txt):,}")
