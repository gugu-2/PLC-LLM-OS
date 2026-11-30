#!/usr/bin/env python3
"""
gen_part3_mpc_thermal.py
Generates Phase 3: Stage-Scheduled 3-Phase Shot Reference Generator,
Unrolled Receding-Horizon MPC (N=8 Horizon, 5 PGD Iterations),
and 24-Zone Oil/Water Die Thermal Regulation Manifolds.
"""

def generate_part3() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) & 24-ZONE DIE THERMAL REGULATION         === *)")
    a("(* ================================================================================================== *)")
    a("")
    a("(* Step 3.1: Dynamic Stage-Scheduled State Reference Vector x_ref[1..8] & 3-Stage Shot Profile *)")
    a("x_ref[1] := 0.0; (* Target position tracking error [mm] *)")
    a("x_ref[4] := 15.0; (* Nominal rod counter-pressure [bar] *)")
    a("x_ref[5] := 310.0; (* Nominal N2 accumulator charge [bar] *)")
    a("x_ref[6] := 0.0; (* Target clamping tonnage error [kN] *)")
    a("x_ref[8] := 0.0; (* Target die thermal deviation [deg C] *)")
    a("")
    a("IF (iPackML_State = 6) AND (iDieCastSubState = 8) THEN")
    a("    (* Stage 1: Slow Pour / Shot Sleeve Fill S-Curve Velocity Profile [m/s] *)")
    a("    rSlowShotTargetVel_mps := rSlowShotTargetVel_mps + MIN(0.025, MAX(-0.025, rSpSlowShotVel_mps - rSlowShotTargetVel_mps));")
    a("    x_ref[2] := rSlowShotTargetVel_mps;")
    a("    x_ref[3] := 45.0; (* Sleeve fill hydraulic driving pressure [bar] *)")
    a("    x_ref[7] := rSpCavityVacuum_mbar;")
    a("ELSIF (iPackML_State = 6) AND (iDieCastSubState = 9) THEN")
    a("    (* Stage 2: Fast Shot Cavity Fill (>40G / 450 m/s2 servo acceleration up to 10.0 m/s) *)")
    a("    rFastShotTargetVel_mps := rFastShotTargetVel_mps + MIN(rSpFastShotAccel_mps2 * rCycleTime_s, MAX(-rSpFastShotAccel_mps2 * rCycleTime_s, rSpFastShotVel_mps - rFastShotTargetVel_mps));")
    a("    x_ref[2] := rFastShotTargetVel_mps;")
    a("    x_ref[3] := 240.0; (* Fast-shot dynamic flow pressure [bar] *)")
    a("    x_ref[7] := 18.0; (* Deep vacuum hold during cavity fill [mbar] *)")
    a("ELSIF (iPackML_State = 6) AND (iDieCastSubState = 10) THEN")
    a("    (* Stage 3: V/P Switchover & Hydraulic Intensification Pressure Squeeze (1,200 bar) *)")
    a("    x_ref[2] := 0.0; (* Plunger cushioned to solidification stall [m/s] *)")
    a("    x_ref[3] := rSpIntensPress_bar; (* 1,150..1,200 bar squeeze target [bar] *)")
    a("    x_ref[7] := 25.0;")
    a("ELSIF (iPackML_State = 6) AND (iDieCastSubState = 11) THEN")
    a("    (* Solidification Hold & Thermal Extraction *)")
    a("    x_ref[2] := 0.0;")
    a("    x_ref[3] := rSpIntensPress_bar;")
    a("    x_ref[7] := 1013.25;")
    a("ELSE")
    a("    rSlowShotTargetVel_mps := 0.0;")
    a("    rFastShotTargetVel_mps := 0.0;")
    a("    x_ref[2] := 0.0;")
    a("    x_ref[3] := 10.0;")
    a("    x_ref[7] := 1013.25;")
    a("END_IF;")
    a("")

    a("(* Step 3.2: Receding-Horizon Warm-Start Shift across N=8 Horizon Steps *)")
    for k in range(0, 7):
        for j in range(1, 7):
            a(f"U_seq[{k},{j}] := U_seq[{k+1},{j}];")
    for j in range(1, 7):
        a(f"U_seq[7,{j}] := U_seq[6,{j}];")
    a("")
    a("(* Anchor initial predicted state X_pred[0, 1..8] to current observer state x_hat[1..8] *)")
    for i in range(1, 9):
        a(f"X_pred[0,{i}] := x_hat[{i}];")
    a("")

    # 2 Unrolled PGD iterations over N=8 horizon
    num_pgd = 2
    for p in range(1, num_pgd + 1):
        a(f"(* ------------------------------------------------------------------------------------------------ *)")
        a(f"(* --- MPC PROJECTED GRADIENT DESCENT (PGD) ITERATION {p} OF {num_pgd} (HORIZON N = 8) --- *)")
        a(f"(* ------------------------------------------------------------------------------------------------ *)")
        a("rStageCostAccum := 0.0;")
        a("rSoftConstraintPenalty := 0.0;")
        a("")
        # Forward rollout k = 0..7
        for k in range(0, 8):
            a(f"(* Iteration {p}, Forward Step k = {k} -> {k+1} *)")
            for i in range(1, 9):
                a_terms = " + ".join([f"(A_mat[{i},{j}] * X_pred[{k},{j}])" for j in range(1, 9)])
                b_terms = " + ".join([f"(B_mat[{i},{j}] * U_seq[{k},{j}])" for j in range(1, 7)])
                a(f"X_pred[{k+1},{i}] := {a_terms} + {b_terms};")
            # Stage quadratic cost accumulation at step k
            q_terms = " + ".join([f"(Q_mpc[{i}] * (X_pred[{k},{i}] - x_ref[{i}]) * (X_pred[{k},{i}] - x_ref[{i}]))" for i in range(1, 9)])
            r_terms = " + ".join([f"(R_mpc[{j}] * U_seq[{k},{j}] * U_seq[{k},{j}])" for j in range(1, 7)])
            a(f"rStageCostAccum := rStageCostAccum + {q_terms} + {r_terms};")
            # Soft physical barrier penalties at step k+1 (intensifier overshoot, tie-bar overload)
            a(f"IF X_pred[{k+1},3] > 1280.0 THEN")
            a(f"    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[{k+1},3] - 1280.0) * (X_pred[{k+1},3] - 1280.0);")
            a("END_IF;")
            a(f"IF X_pred[{k+1},6] > 3500.0 THEN")
            a(f"    rSoftConstraintPenalty := rSoftConstraintPenalty + S_slack_mpc * (X_pred[{k+1},6] - 3500.0) * (X_pred[{k+1},6] - 3500.0);")
            a("END_IF;")
            a("")

        # Terminal cost at k=8
        p_terms = " + ".join([f"(P_mpc[{i}] * (X_pred[8,{i}] - x_ref[{i}]) * (X_pred[8,{i}] - x_ref[{i}]))" for i in range(1, 9)])
        a(f"rTerminalCost := {p_terms};")
        a("rMPC_OptCost_J := rStageCostAccum + rTerminalCost + rSoftConstraintPenalty;")
        a("")

        # Terminal adjoint initialization k=8
        a(f"(* Iteration {p}, Backward Adjoint Co-State Initialization at k = 8 *)")
        for i in range(1, 9):
            a(f"Lambda_adj[8,{i}] := 2.0 * P_mpc[{i}] * (X_pred[8,{i}] - x_ref[{i}]);")
        a("")

        # Backward co-state propagation k = 7 down to 0 and gradient update
        for k in range(7, -1, -1):
            a(f"(* Iteration {p}, Adjoint & Gradient Step k = {k} *)")
            for i in range(1, 9):
                at_terms = " + ".join([f"(A_mat[{m},{i}] * Lambda_adj[{k+1},{m}])" for m in range(1, 9)])
                a(f"Lambda_adj[{k},{i}] := (2.0 * Q_mpc[{i}] * (X_pred[{k},{i}] - x_ref[{i}])) + {at_terms};")
            for j in range(1, 7):
                bt_terms = " + ".join([f"(B_mat[{m},{j}] * Lambda_adj[{k+1},{m}])" for m in range(1, 9)])
                if k == 0:
                    slew_ref = f"u_prev[{j}]"
                else:
                    slew_ref = f"U_seq[{k-1},{j}]"
                a(f"Grad_U[{k},{j}] := (2.0 * R_mpc[{j}] * U_seq[{k},{j}]) + (2.0 * Rd_mpc[{j}] * (U_seq[{k},{j}] - {slew_ref})) + {bt_terms};")
                a(f"U_seq[{k},{j}] := U_seq[{k},{j}] - (rPgdStepSize * Grad_U[{k},{j}]);")
                # Box projection
                a(f"IF U_seq[{k},{j}] > U_max_box[{j}] THEN U_seq[{k},{j}] := U_max_box[{j}]; END_IF;")
                a(f"IF U_seq[{k},{j}] < U_min_box[{j}] THEN U_seq[{k},{j}] := U_min_box[{j}]; END_IF;")
                # Slew projection
                a(f"IF (U_seq[{k},{j}] - {slew_ref}) > dU_slew_max[{j}] THEN")
                a(f"    U_seq[{k},{j}] := {slew_ref} + dU_slew_max[{j}];")
                a(f"ELSIF (U_seq[{k},{j}] - {slew_ref}) < -dU_slew_max[{j}] THEN")
                a(f"    U_seq[{k},{j}] := {slew_ref} - dU_slew_max[{j}];")
                a("END_IF;")
            a("")

    a("(* Step 3.3: Store Previous Control Vector for Next Scan Slew Limit *)")
    for j in range(1, 7):
        a(f"u_prev[{j}] := U_seq[0,{j}];")
    a("")

    # 24-Zone Die Thermal Regulation Manifolds (12 Hot Oil + 12 Water Spot-Cooling)
    a("(* ================================================================================================== *)")
    a("(* === PHASE 3B: 24-ZONE OIL/WATER DIE THERMAL REGULATION MANIFOLDS (PID + HEAT-FLUX FEEDFORWARD)  === *)")
    a("(* ================================================================================================== *)")
    a("(* Estimate transient aluminum alloy latent + sensible heat flux during shot injection & solidification [kW] *)")
    a("IF (iPackML_State = 6) AND ((iDieCastSubState >= 8) AND (iDieCastSubState <= 12)) THEN")
    a("    (* Latent heat of fusion 389 kJ/kg + sensible delta-T across ~55 kg structural casting *)")
    a("    rShotHeatInput_kW := (MAX(1.0, rDosedShotWeight_kg) * 580.0) / MAX(5.0, rSpSolidifyHold_ms * 0.001);")
    a("ELSE")
    a("    rShotHeatInput_kW := 12.5; (* Standby die radiation & convection loss compensation [kW] *)")
    a("END_IF;")
    a("")
    a("rHotOilMeanTemp_degC := 0.0;")
    a("rWaterMeanTemp_degC := 0.0;")
    a("rTotalDieThermalLoad_kW := 0.0;")
    a("")

    zone_names = [
        "Fixed Die Center Sprue Spreader (Hot Oil)",
        "Fixed Die Upper Cavity Quadrant A (Hot Oil)",
        "Fixed Die Upper Cavity Quadrant B (Hot Oil)",
        "Fixed Die Lower Cavity Quadrant C (Hot Oil)",
        "Fixed Die Lower Cavity Quadrant D (Hot Oil)",
        "Fixed Die Vacuum Runner Manifold Block (Hot Oil)",
        "Moving Die Core Slide Housing Left (Hot Oil)",
        "Moving Die Core Slide Housing Right (Hot Oil)",
        "Moving Die Upper Structural Rib Cavity (Hot Oil)",
        "Moving Die Lower Structural Rib Cavity (Hot Oil)",
        "Moving Die Ejector Box Thermal Guard (Hot Oil)",
        "Shot Sleeve Jacket Pre-Heat Zone (Hot Oil)",
        "Fixed Die Gate Lip Spot-Cool Circuit 1 (Water)",
        "Fixed Die Gate Lip Spot-Cool Circuit 2 (Water)",
        "Fixed Die Biscuit Bridge High-Flux Cool 1 (Water)",
        "Fixed Die Biscuit Bridge High-Flux Cool 2 (Water)",
        "Moving Die Thick Boss Pin Spot-Cool 1 (Water)",
        "Moving Die Thick Boss Pin Spot-Cool 2 (Water)",
        "Moving Die Thick Boss Pin Spot-Cool 3 (Water)",
        "Moving Die Thick Boss Pin Spot-Cool 4 (Water)",
        "Moving Die Shock Tower Node Spot-Cool 1 (Water)",
        "Moving Die Shock Tower Node Spot-Cool 2 (Water)",
        "Shot Plunger Tip Internal Cooling Bore (Water)",
        "Shot Sleeve Pour-Hole Collar Cooling Loop (Water)",
    ]

    for z in range(1, 25):
        is_oil = (z <= 12)
        cp_rho = "0.0285" if is_oil else "0.0697" # kW / (L/min * deg C)
        min_flow = "8.0" if is_oil else "4.5"
        max_temp = "325.0" if is_oil else "165.0"
        ff_gain = "0.18" if is_oil else "-0.32"
        a(f"(* --- Thermal Zone {z}: {zone_names[z-1]} --- *)")
        a(f"arrZoneMeanTemp_degC[{z}] := 0.5 * (arrZoneTempSupply_degC[{z}] + arrZoneTempReturn_degC[{z}]);")
        a(f"arrZoneThermalPower_kW[{z}] := arrZoneFlowRate_Lpm[{z}] * {cp_rho} * (arrZoneTempReturn_degC[{z}] - arrZoneTempSupply_degC[{z}]);")
        a(f"rTotalDieThermalLoad_kW := rTotalDieThermalLoad_kW + arrZoneThermalPower_kW[{z}];")
        if is_oil:
            a(f"rHotOilMeanTemp_degC := rHotOilMeanTemp_degC + (arrZoneMeanTemp_degC[{z}] / 12.0);")
        else:
            a(f"rWaterMeanTemp_degC := rWaterMeanTemp_degC + (arrZoneMeanTemp_degC[{z}] / 12.0);")
        a(f"IF arrZoneEnable[{z}] AND bEnableCell THEN")
        a(f"    IF (arrZoneFlowRate_Lpm[{z}] < {min_flow}) OR (arrZoneTempSupply_degC[{z}] > {max_temp}) THEN")
        a(f"        arrZoneFaultFlag[{z}] := TRUE;")
        a(f"        arrCmdZoneControl_pct[{z}] := 0.0;")
        a("    ELSE")
        a(f"        arrZoneFaultFlag[{z}] := FALSE;")
        a(f"        arrZoneFeedfwd_pct[{z}] := {ff_gain} * rShotHeatInput_kW;")
        a(f"        (* PID error [deg C] *)")
        a(f"        IF ABS(arrZoneTempSp_degC[{z}] - arrZoneMeanTemp_degC[{z}]) > 0.25 THEN")
        a(f"            arrZoneInteg[{z}] := arrZoneInteg[{z}] + (arrZoneKi[{z}] * (arrZoneTempSp_degC[{z}] - arrZoneMeanTemp_degC[{z}]) * rCycleTime_s);")
        a("        END_IF;")
        a(f"        IF arrZoneInteg[{z}] > 45.0 THEN arrZoneInteg[{z}] := 45.0; END_IF;")
        a(f"        IF arrZoneInteg[{z}] < -45.0 THEN arrZoneInteg[{z}] := -45.0; END_IF;")
        a(f"        arrCmdZoneControl_pct[{z}] := (arrZoneKp[{z}] * (arrZoneTempSp_degC[{z}] - arrZoneMeanTemp_degC[{z}])) + arrZoneInteg[{z}] + (arrZoneKd[{z}] * ((arrZoneTempSp_degC[{z}] - arrZoneMeanTemp_degC[{z}]) - arrZonePrevErr[{z}]) / MAX(0.001, rCycleTime_s)) + arrZoneFeedfwd_pct[{z}];")
        a(f"        arrZonePrevErr[{z}] := arrZoneTempSp_degC[{z}] - arrZoneMeanTemp_degC[{z}];")
        a(f"        IF arrCmdZoneControl_pct[{z}] > 100.0 THEN arrCmdZoneControl_pct[{z}] := 100.0; END_IF;")
        a(f"        IF arrCmdZoneControl_pct[{z}] < -100.0 THEN arrCmdZoneControl_pct[{z}] := -100.0; END_IF;")
        a("    END_IF;")
        a("ELSE")
        a(f"    arrZoneFaultFlag[{z}] := FALSE;")
        a(f"    arrZoneInteg[{z}] := 0.0;")
        a(f"    arrCmdZoneControl_pct[{z}] := 0.0;")
        a("END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part3()
    print(f"Part 3 chars: {len(txt):,}")
