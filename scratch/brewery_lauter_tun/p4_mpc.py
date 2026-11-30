# scratch/brewery_lauter_tun/p4_mpc.py
"""
Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits
System: Commercial Brewery Automated 12-Meter Lauter Tun
Horizon: N = 8 stages (8 * 20 ms = 160 ms predictive lookahead)
Includes:
  - Regime-dependent dynamic reference trajectory (Underlet, Mash Rest, Vorlauf, First Wort, Sparge 1/2/3, Deep-Cut, Drain)
  - Warm-start horizon shift from previous scan optimal trajectory
  - Unrolled Projected Gradient Descent (PGD) with full 8x8 forward dynamics, quadratic stage/terminal cost,
    full 8x8 adjoint costate backward recursion, and box + dP-collapse barrier projection
  - Asymmetric actuator slew-rate limiters, 78 deg C sparge thermal split-range PID/MPC cascade,
    optical turbidity Vorlauf/Kettle bumpless hysteresis valve switching, and 4-zone radial balancing
"""

def generate_mpc(num_pgd_iters=2):
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    a("(* ==================================================================================================================== *)")
    a("(* Prediction Horizon: N = 8 stages; 8 States (dP, Kperm, h_rake, Q_runoff, EBC, T_sparge, T_bed, Plato)              *)")
    a("(* Control Inputs:     u1=PumpVFD[%], u2=ZoneValves[%], u3=LiftVel[mm/s], u4=RakeRpm[rpm],                            *)")
    a("(*                     u5=KettleDivert[0..1], u6=SpargeFlow[%], u7=SpargeSteam[%], u8=SpargeColdTrim[%]               *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* Step 1: Regime-Dependent Dynamic Reference Trajectory x_ref[1..8] and u_ref[1..8] *)")
    a("IF (iPackMLState = 5) THEN")
    a("    (* PackML EXECUTE: Sub-phase specific trajectory targets *)")
    a("    IF (iLauterSubPhase = 1) THEN")
    a("        (* Sub-Phase 1: Underlet Pre-Heat Fill (76 C water below false bottom) *)")
    a("        rStateX_Ref_1 := 15.0; rStateX_Ref_2 := 240.0; rStateX_Ref_3 := 550.0; rStateX_Ref_4 := 0.0;")
    a("        rStateX_Ref_5 := 40.0; rStateX_Ref_6 := rRecipeUnderletTempDegC; rStateX_Ref_7 := 74.0; rStateX_Ref_8 := 0.0;")
    a("        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;")
    a("        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 60.0; rInputU_Ref_8 := 0.0;")
    a("    ELSIF (iLauterSubPhase = 2) THEN")
    a("        (* Sub-Phase 2: Mash Transfer & Gentle Rotary Bed Leveling *)")
    a("        rStateX_Ref_1 := 25.0; rStateX_Ref_2 := 210.0; rStateX_Ref_3 := 320.0; rStateX_Ref_4 := 0.0;")
    a("        rStateX_Ref_5 := 85.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 75.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;")
    a("        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.2;")
    a("        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 52.0; rInputU_Ref_8 := 5.0;")
    a("    ELSIF (iLauterSubPhase = 3) THEN")
    a("        (* Sub-Phase 3: Quiescent Mash Settling Rest (Natural Filter Cake Formation) *)")
    a("        rStateX_Ref_1 := 20.0; rStateX_Ref_2 := 190.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 0.0;")
    a("        rStateX_Ref_5 := 60.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 75.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;")
    a("        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;")
    a("        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 48.0; rInputU_Ref_8 := 6.0;")
    a("    ELSIF (iLauterSubPhase = 4) THEN")
    a("        (* Sub-Phase 4: Vorlauf Closed-Loop Turbidity Recirculation *)")
    a("        rStateX_Ref_1 := 65.0; rStateX_Ref_2 := 170.0; rStateX_Ref_3 := 560.0; rStateX_Ref_4 := 0.55 * rRecipeTargetRunoffFlowHLH;")
    a("        rStateX_Ref_5 := 8.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;")
    a("        rInputU_Ref_1 := 38.0; rInputU_Ref_2 := 65.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;")
    a("        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 50.0; rInputU_Ref_8 := 8.0;")
    a("    ELSIF (iLauterSubPhase = 5) THEN")
    a("        (* Sub-Phase 5: First Wort High-Gravity Run-Off to Kettle *)")
    a("        rStateX_Ref_1 := 88.0; rStateX_Ref_2 := 155.0; rStateX_Ref_3 := 260.0; rStateX_Ref_4 := 0.85 * rRecipeTargetRunoffFlowHLH;")
    a("        rStateX_Ref_5 := 6.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;")
    a("        rInputU_Ref_1 := 62.0; rInputU_Ref_2 := 82.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.6;")
    a("        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 52.0; rInputU_Ref_8 := 8.0;")
    a("    ELSIF (iLauterSubPhase = 6) OR (iLauterSubPhase = 7) THEN")
    a("        (* Sub-Phases 6 & 7: Active 78 C Sparging & Differential-Pressure Adaptive Raking *)")
    a("        rStateX_Ref_1 := 95.0; rStateX_Ref_2 := 135.0; rStateX_Ref_3 := 180.0; rStateX_Ref_4 := rRecipeTargetRunoffFlowHLH;")
    a("        rStateX_Ref_5 := 7.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 77.5; rStateX_Ref_8 := 8.5;")
    a("        rInputU_Ref_1 := 74.0; rInputU_Ref_2 := 90.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.4;")
    a("        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 75.0; rInputU_Ref_7 := 64.0; rInputU_Ref_8 := 4.0;")
    a("    ELSIF (iLauterSubPhase = 8) THEN")
    a("        (* Sub-Phase 8: Last Runnings Deep-Cut Extraction (Low Knife Elevation) *)")
    a("        rStateX_Ref_1 := 105.0; rStateX_Ref_2 := 115.0; rStateX_Ref_3 := 45.0; rStateX_Ref_4 := 0.90 * rRecipeTargetRunoffFlowHLH;")
    a("        rStateX_Ref_5 := 9.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 78.0; rStateX_Ref_8 := 2.2;")
    a("        rInputU_Ref_1 := 68.0; rInputU_Ref_2 := 95.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 2.2;")
    a("        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 55.0; rInputU_Ref_7 := 58.0; rInputU_Ref_8 := 5.0;")
    a("    ELSE")
    a("        (* Sub-Phase 9/10: Final Bed Drain / Plow Preparation *)")
    a("        rStateX_Ref_1 := 45.0; rStateX_Ref_2 := 100.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 150.0;")
    a("        rStateX_Ref_5 := 10.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := 1.0;")
    a("        rInputU_Ref_1 := 28.0; rInputU_Ref_2 := 100.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;")
    a("        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 25.0; rInputU_Ref_8 := 10.0;")
    a("    END_IF;")
    a("ELSIF (iPackMLState = 9) OR (iPackMLState = 10) OR (iPackMLState = 12) THEN")
    a("    (* PackML HOLDING / HELD / SUSPENDING: Maintain warm blanket, protect grain cake *)")
    a("    rStateX_Ref_1 := 30.0; rStateX_Ref_2 := 140.0; rStateX_Ref_3 := 550.0; rStateX_Ref_4 := 0.0;")
    a("    rStateX_Ref_5 := 10.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := rStateX_8;")
    a("    rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 10.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;")
    a("    rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 35.0; rInputU_Ref_8 := 10.0;")
    a("ELSE")
    a("    (* Safe Idle / Stopped / Aborted Reference *)")
    a("    rStateX_Ref_1 := 0.0; rStateX_Ref_2 := 180.0; rStateX_Ref_3 := 600.0; rStateX_Ref_4 := 0.0;")
    a("    rStateX_Ref_5 := 5.0; rStateX_Ref_6 := 75.0; rStateX_Ref_7 := 70.0; rStateX_Ref_8 := 0.0;")
    a("    rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;")
    a("    rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 0.0; rInputU_Ref_8 := 0.0;")
    a("END_IF;")
    a("")

    a("(* Adaptive Differential-Pressure Feedforward Rake Penetration Target *)")
    a("IF (iPackMLState = 5) AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8) THEN")
    a("    IF (rVotedDiffPress_Mbar > rRecipeMaxDifferentialPressMbar) THEN")
    a("        (* Bed compaction detected: command deep anti-compaction cut and slow pump *)")
    a("        rStateX_Ref_3 := MAX(rMinRakeSafetyFloorMm + 8.0, rVotedRakeHeight_Mm - 35.0);")
    a("        rStateX_Ref_4 := 0.72 * rRecipeTargetRunoffFlowHLH;")
    a("        rInputU_Ref_4 := 2.8; (* Elevated loosening rpm *)")
    a("    ELSIF (rVotedDiffPress_Mbar > (0.85 * rRecipeMaxDifferentialPressMbar)) THEN")
    a("        rStateX_Ref_3 := MAX(rMinRakeSafetyFloorMm + 25.0, rStateX_Ref_3 - 20.0);")
    a("        rInputU_Ref_4 := 1.9;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    a("(* Step 2: Warm-Start MPC Prediction Horizon Shift *)")
    for i in range(1, 9):
        a(f"rMPC_X_h0_{i} := rStateX_{i};")
    for h in range(0, 7):
        for i in range(1, 9):
            a(f"rMPC_U_h{h}_{i} := rMPC_U_h{h+1}_{i};")
    for i in range(1, 9):
        a(f"rMPC_U_h7_{i} := rInputU_Ref_{i};")
    a("rMPC_PrevCost := 1.0E12;")
    a("")

    # Unrolled PGD iterations
    for it in range(1, num_pgd_iters + 1):
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* MPC Unrolled Projected Gradient Descent (PGD) Iteration {it} of {num_pgd_iters} *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* {it}A: Forward State Prediction Rollout h = 0 -> 8 *)")
        for h in range(0, 8):
            a(f"(* Stage h={h} -> h={h+1} *)")
            for i in range(1, 9):
                a_sum = " + ".join([f"(rMatA_{i}_{j} * rMPC_X_h{h}_{j})" for j in range(1, 9)])
                b_sum = " + ".join([f"(rMatB_{i}_{j} * rMPC_U_h{h}_{j})" for j in range(1, 9)])
                a(f"rMPC_X_h{h+1}_{i} := ({a_sum}) + ({b_sum});")
            a("")

        a(f"(* {it}B: Unrolled Quadratic Objective Cost Evaluation J(X, U) + dP Anti-Collapse Barrier *)")
        a("rMPC_TotalCost := 0.0;")
        a("rMPC_BarrierPenalty := 0.0;")
        for h in range(0, 8):
            stage_x_cost = " + ".join([f"(rMPC_Q_{i} * (rMPC_X_h{h}_{i} - rStateX_Ref_{i}) * (rMPC_X_h{h}_{i} - rStateX_Ref_{i}))" for i in range(1, 9)])
            stage_u_cost = " + ".join([f"(rMPC_R_{i} * (rMPC_U_h{h}_{i} - rInputU_Ref_{i}) * (rMPC_U_h{h}_{i} - rInputU_Ref_{i}))" for i in range(1, 9)])
            a(f"rMPC_TotalCost := rMPC_TotalCost + ({stage_x_cost}) + ({stage_u_cost});")
            a(f"IF (rMPC_X_h{h+1}_1 > rRecipeMaxDifferentialPressMbar) THEN")
            a(f"    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h{h+1}_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h{h+1}_1 - rRecipeMaxDifferentialPressMbar);")
            a(f"END_IF;")
        term_x_cost = " + ".join([f"(rMPC_P_{i} * (rMPC_X_h8_{i} - rStateX_Ref_{i}) * (rMPC_X_h8_{i} - rStateX_Ref_{i}))" for i in range(1, 9)])
        a(f"rMPC_TotalCost := rMPC_TotalCost + ({term_x_cost}) + rMPC_BarrierPenalty;")
        a("")

        a(f"(* {it}C: Backward Adjoint Costate Recursion h = 8 -> 0 *)")
        for i in range(1, 9):
            a(f"rMPC_Lam_h8_{i} := 2.0 * rMPC_P_{i} * (rMPC_X_h8_{i} - rStateX_Ref_{i});")
        a("IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN")
        a("    rMPC_Lam_h8_1 := rMPC_Lam_h8_1 + 50.0 * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);")
        a("END_IF;")
        a("")
        for h in range(7, -1, -1):
            a(f"(* Adjoint stage h={h} *)")
            for i in range(1, 9):
                at_sum = " + ".join([f"(rMatA_{j}_{i} * rMPC_Lam_h{h+1}_{j})" for j in range(1, 9)])
                a(f"rMPC_Lam_h{h}_{i} := (2.0 * rMPC_Q_{i} * (rMPC_X_h{h}_{i} - rStateX_Ref_{i})) + ({at_sum});")
            if h > 0:
                a(f"IF (rMPC_X_h{h}_1 > rRecipeMaxDifferentialPressMbar) THEN")
                a(f"    rMPC_Lam_h{h}_1 := rMPC_Lam_h{h}_1 + 50.0 * (rMPC_X_h{h}_1 - rRecipeMaxDifferentialPressMbar);")
                a(f"END_IF;")
        a("")

        a(f"(* {it}D: Control Gradient Calculation & Projected Gradient Step *)")
        # Bounds for u1..u8
        u_bounds = [
            ("0.0", "100.0"),    # u1: Runoff Pump VFD [%]
            ("0.0", "100.0"),    # u2: Drawdown Zone Valves [%]
            ("-15.0", "15.0"),   # u3: Rake Lift Velocity [mm/s]
            ("0.0", "4.5"),      # u4: Rotary Rake Speed [rpm]
            ("0.0", "1.0"),      # u5: Kettle Divert [0..1]
            ("0.0", "100.0"),    # u6: Sparge Flow Valve [%]
            ("0.0", "100.0"),    # u7: Sparge Steam Valve [%]
            ("0.0", "100.0"),    # u8: Sparge Cold Trim Valve [%]
        ]
        for h in range(0, 8):
            for i in range(1, 9):
                bt_sum = " + ".join([f"(rMatB_{j}_{i} * rMPC_Lam_h{h+1}_{j})" for j in range(1, 9)])
                a(f"rMPC_Grad_h{h}_{i} := (2.0 * rMPC_R_{i} * (rMPC_U_h{h}_{i} - rInputU_Ref_{i})) + ({bt_sum});")
                umin, umax = u_bounds[i-1]
                a(f"rMPC_U_h{h}_{i} := MIN({umax}, MAX({umin}, rMPC_U_h{h}_{i} - (rMPC_StepAlpha * rMPC_Grad_h{h}_{i})));")
        a("")

    a("(* Convergence Diagnostic Check *)")
    a("IF (ABS(rMPC_PrevCost - rMPC_TotalCost) <= 1.0) OR (rMPC_TotalCost < 50.0) THEN")
    a("    bMPC_Converged := TRUE;")
    a("ELSE")
    a("    bMPC_Converged := FALSE;")
    a("END_IF;")
    a("rMPC_PrevCost := rMPC_TotalCost;")
    a("")

    a("(* Step 3: Extract Optimal First-Stage Control u_h0[1..8] & Enforce Asymmetric Actuator Slew-Rate Limits *)")
    slew_rates = [8.0, 12.0, 10.0, 0.35, 0.50, 10.0, 10.0, 12.0]
    for i in range(1, 9):
        a(f"rInputU_{i} := rMPC_U_h0_{i};")
        a(f"IF (rInputU_{i} - rInputU_Prev_{i}) > ({slew_rates[i-1]:.2f} * rDtSec) THEN")
        a(f"    rInputU_{i} := rInputU_Prev_{i} + ({slew_rates[i-1]:.2f} * rDtSec);")
        a(f"ELSIF (rInputU_Prev_{i} - rInputU_{i}) > ({slew_rates[i-1]:.2f} * rDtSec) THEN")
        a(f"    rInputU_{i} := rInputU_Prev_{i} - ({slew_rates[i-1]:.2f} * rDtSec);")
        a(f"END_IF;")
        a(f"rInputU_Prev_{i} := rInputU_{i};")
    a("")

    a("(* Step 4: Sparging Water 78.0 [deg C] Precision Cascade PID + Split-Range Steam/Cold-Trim Mixing *)")
    a("IF (iPackMLState = 5) AND ((iLauterSubPhase = 1) OR (iLauterSubPhase >= 4)) THEN")
    a("    (* Closed-loop sparge header temperature trim around 78.0 deg C *)")
    a("    rPID_SpargeTemp_Integ := rPID_SpargeTemp_Integ + (0.45 * (rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC) * rDtSec);")
    a("    rPID_SpargeTemp_Integ := MIN(45.0, MAX(-45.0, rPID_SpargeTemp_Integ));")
    a("    rPID_SpargeTemp_Out := 50.0 + (6.5 * (rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC)) + rPID_SpargeTemp_Integ + (1.2 * ((rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC) - rPID_SpargeTemp_PrevErr) / rDtSec);")
    a("    rPID_SpargeTemp_PrevErr := rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC;")
    a("    rPID_SpargeTemp_Out := MIN(100.0, MAX(0.0, rPID_SpargeTemp_Out));")
    a("    (* Split-range actuation: 50..100% opens Steam Heating Valve; 0..50% opens Cold Trim Valve *)")
    a("    IF (rPID_SpargeTemp_Out >= 50.0) THEN")
    a("        rCmdSpargeHotSteamValve_Pct := MIN(100.0, MAX(0.0, (0.7 * ((rPID_SpargeTemp_Out - 50.0) * 2.0)) + (0.3 * rInputU_7)));")
    a("        rCmdSpargeColdTrimValve_Pct := 0.0;")
    a("    ELSE")
    a("        rCmdSpargeHotSteamValve_Pct := 0.0;")
    a("        rCmdSpargeColdTrimValve_Pct := MIN(100.0, MAX(0.0, (0.7 * ((50.0 - rPID_SpargeTemp_Out) * 2.0)) + (0.3 * rInputU_8)));")
    a("    END_IF;")
    a("ELSE")
    a("    rPID_SpargeTemp_Integ := 0.0;")
    a("    rCmdSpargeHotSteamValve_Pct := 0.0;")
    a("    rCmdSpargeColdTrimValve_Pct := 0.0;")
    a("END_IF;")
    a("")

    a("(* Step 5: Optical Turbidity Photometer Closed-Loop Vorlauf / Kettle 3-Way Valve Cascade *)")
    a("IF (iPackMLState = 5) AND (iLauterSubPhase >= 4) AND (iLauterSubPhase <= 8) THEN")
    a("    IF (rVotedTurbidity_EBC <= rRecipeVorlaufClearLimitEBC) THEN")
    a("        rVorlaufClearTimerSec := rVorlaufClearTimerSec + rDtSec;")
    a("        rVorlaufDirtyTimerSec := 0.0;")
    a("    ELSIF (rVotedTurbidity_EBC >= rRecipeVorlaufRevertLimitEBC) THEN")
    a("        rVorlaufDirtyTimerSec := rVorlaufDirtyTimerSec + rDtSec;")
    a("        rVorlaufClearTimerSec := 0.0;")
    a("    ELSE")
    a("        (* Inside hysteresis deadband 12..25 EBC: decay timers gently *)")
    a("        rVorlaufClearTimerSec := MAX(0.0, rVorlaufClearTimerSec - 0.5 * rDtSec);")
    a("        rVorlaufDirtyTimerSec := MAX(0.0, rVorlaufDirtyTimerSec - 0.5 * rDtSec);")
    a("    END_IF;")
    a("    IF (rVorlaufClearTimerSec >= 12.0) THEN")
    a("        bVorlaufAutoKettleLatched := TRUE;")
    a("        bVorlaufPassed := TRUE;")
    a("    ELSIF (rVorlaufDirtyTimerSec >= 4.0) THEN")
    a("        bVorlaufAutoKettleLatched := FALSE;")
    a("    END_IF;")
    a("ELSE")
    a("    rVorlaufClearTimerSec := 0.0;")
    a("    rVorlaufDirtyTimerSec := 0.0;")
    a("    bVorlaufAutoKettleLatched := FALSE;")
    a("END_IF;")
    a("")
    a("IF (iPackMLState = 5) AND bVorlaufAutoKettleLatched AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8) AND bWortKettleReadyPermissive THEN")
    a("    bCmdKettleWortRouteActive := TRUE;")
    a("    rCmdVorlaufRecircValve_Pct := 0.0; (* 0% Recirc = 100% Forward to Wort Kettle *)")
    a("ELSE")
    a("    bCmdKettleWortRouteActive := FALSE;")
    a("    rCmdVorlaufRecircValve_Pct := 100.0; (* Closed-loop Vorlauf recirculation over grant *)")
    a("END_IF;")
    a("")

    a("(* Step 6: Radial 4-Zone Differential Pressure Channeling Equalizer *)")
    a("rZone1Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone1_Mbar - rZoneMeanDiffPress)));")
    a("rZone2Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone2_Mbar - rZoneMeanDiffPress)));")
    a("rZone3Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone3_Mbar - rZoneMeanDiffPress)));")
    a("rZone4Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone4_Mbar - rZoneMeanDiffPress)));")
    a("")

    return "\n".join(lines)
