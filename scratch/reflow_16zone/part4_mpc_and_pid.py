"""
part4_mpc_and_pid.py
Generates Phase 3:
- Unrolled Receding-Horizon MPC (N=8) Forward Trajectory, Stage/Terminal Quadratic Cost,
  Backward Adjoint Costate Propagation, Projected Gradient Descent & Actuator Slew Clamp
- 32 Independent Closed-Loop Zone Heating PIDs (Zones 1..16 Top/Bottom)
- Dual Water-Cooled Radiator PIDs w/ Dewpoint Guard, 5-Manifold N2 O2 Cascade (<50 ppm),
  and Mesh Belt + Dual-Lane Pin-Chain Servo Sync (<0.1 mm/s)
"""

def generate_part4() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & ACTUATOR SLEW      *)")
    a("(* ============================================================================ *)")
    a("(* --- Phase 3A: Construct Dynamic MPC Target Reference x_ref[0..7] & u_ref --- *)")
    a("x_ref[0] := 0.25 * (rZone01_TopSP_degC + rZone02_TopSP_degC + rZone03_TopSP_degC + rZone04_TopSP_degC);")
    a("x_ref[1] := 0.25 * (rZone05_TopSP_degC + rZone06_TopSP_degC + rZone07_TopSP_degC + rZone08_TopSP_degC);")
    a("x_ref[2] := 0.25 * (rZone10_TopSP_degC + rZone11_TopSP_degC + rZone12_TopSP_degC + rZone13_TopSP_degC);")
    a("x_ref[3] := rTargetPeakBoardTemp_degC + 2.0;")
    a("x_ref[4] := rTargetPeakBoardTemp_degC;")
    a("IF bInertModeEnable THEN")
    a("    x_ref[5] := LIMIT(10.0, rTargetO2_ppm, 48.0); (* Strictly < 50 ppm O2 mandate *)")
    a("ELSE")
    a("    x_ref[5] := 209000.0;")
    a("END_IF;")
    a("x_ref[6] := rCool1_SP_degC;")
    a("x_ref[7] := rCool2_SP_degC;")
    a("")
    a("u_ref[0] := 42.0; u_ref[1] := 38.0; u_ref[2] := 48.0; u_ref[3] := 56.0;")
    a("u_ref[4] := 45.0; u_ref[5] := 40.0; u_ref[6] := 28.0; u_ref[7] := 0.0;")
    a("")
    a("(* Initialize horizon root state x_pred[0, 0..7] & warm-shift control sequence *)")
    for i in range(8):
        a(f"x_pred[0,{i}] := x_k[{i}];")
    for k in range(7):
        for m in range(8):
            a(f"u_pred[{k},{m}] := LIMIT(u_min_lim[{m}], u_pred[{k+1},{m}], u_max_lim[{m}]);")
    for m in range(8):
        a(f"u_pred[7,{m}] := LIMIT(u_min_lim[{m}], u_ref[{m}], u_max_lim[{m}]);")
    a("")

    a("(* --- Phase 3B: Explicit Unrolled N=8 Forward Dynamics & Quadratic Stage Cost --- *)")
    a("rMPC_StageCost := 0.0;")
    for k in range(8):
        a(f"(* Horizon Step k = {k} -> {k+1} Explicit State Rollout *)")
        for i in range(8):
            a_terms = " + ".join([f"A_Mat[{i},{j}]*x_pred[{k},{j}]" for j in range(8)])
            b_terms = " + ".join([f"B_Mat[{i},{j}]*u_pred[{k},{j}]" for j in range(8)])
            a(f"x_pred[{k+1},{i}] := ({a_terms}) + ({b_terms}) + w_dist[{i}];")
        for i in range(8):
            a(f"rMPC_StageCost := rMPC_StageCost + Q_Mat[{i},{i}]*(x_pred[{k},{i}]-x_ref[{i}])*(x_pred[{k},{i}]-x_ref[{i}]) + R_Mat[{i},{i}]*(u_pred[{k},{i}]-u_ref[{i}])*(u_pred[{k},{i}]-u_ref[{i}]);")
        a(f"rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[{k},3]-x_ref[3])*(x_pred[{k},4]-x_ref[4]);")
        a("")

    a("(* Terminal Cost at Horizon End k = N = 8: (x_pred[8]-xref)^T P (x_pred[8]-xref) *)")
    a("rMPC_TerminalCost := 0.0;")
    for i in range(8):
        a(f"rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[{i},{i}]*(x_pred[8,{i}]-x_ref[{i}])*(x_pred[8,{i}]-x_ref[{i}]);")
    a("rMPC_TerminalCost := rMPC_TerminalCost + 2.0*P_Mat[3,4]*(x_pred[8,3]-x_ref[3])*(x_pred[8,4]-x_ref[4]);")
    a("rMPC_TotalCost_J := rMPC_StageCost + rMPC_TerminalCost;")
    a("")

    a("(* --- Phase 3C: Explicit Unrolled Backward Adjoint Costate Sweep (k = 8 down to 0) --- *)")
    a("(* Terminal Costate Boundary Condition lambda_costate[8, 0..7] = 2 * P * (x[8] - x_ref) *)")
    for i in range(8):
        p_terms = " + ".join([f"P_Mat[{i},{j}]*(x_pred[8,{j}]-x_ref[{j}])" for j in range(8)])
        a(f"lambda_costate[8,{i}] := 2.0*({p_terms});")
    a("")
    for k in range(7, -1, -1):
        a(f"(* Backward Costate & Control Gradient at Horizon Step k = {k} *)")
        for m in range(8):
            r_terms = " + ".join([f"R_Mat[{m},{j}]*(u_pred[{k},{j}]-u_ref[{j}])" for j in range(8)])
            bt_terms = " + ".join([f"B_Mat[{i},{m}]*lambda_costate[{k+1},{i}]" for i in range(8)])
            a(f"grad_u[{k},{m}] := 2.0*({r_terms}) + ({bt_terms});")
        if k > 0:
            for i in range(8):
                q_terms = " + ".join([f"Q_Mat[{i},{j}]*(x_pred[{k},{j}]-x_ref[{j}])" for j in range(8)])
                at_terms = " + ".join([f"A_Mat[{r},{i}]*lambda_costate[{k+1},{r}]" for r in range(8)])
                a(f"lambda_costate[{k},{i}] := 2.0*({q_terms}) + ({at_terms});")
        a("")

    a("(* --- Phase 3D: Projected Gradient Descent Update, Box Projection & Slew Clamping --- *)")
    a("rMPC_GradNorm := 0.0;")
    for k in range(8):
        for m in range(8):
            a(f"rMPC_GradNorm := rMPC_GradNorm + (grad_u[{k},{m}] * grad_u[{k},{m}]);")
            a(f"u_pred[{k},{m}] := LIMIT(u_min_lim[{m}], u_pred[{k},{m}] - rMPC_StepSize * grad_u[{k},{m}], u_max_lim[{m}]);")
    a("rMPC_GradNorm := SQRT(rMPC_GradNorm);")
    a("")
    a("(* Apply first horizon control u_pred[0, 0..7] with strict actuator slew-rate clamping *)")
    for m in range(8):
        a(f"rTmpVal := u_pred[0,{m}] - u_prev_step[{m}];")
        a(f"IF rTmpVal > du_slew_lim[{m}] THEN rTmpVal := du_slew_lim[{m}]; END_IF;")
        a(f"IF rTmpVal < -du_slew_lim[{m}] THEN rTmpVal := -du_slew_lim[{m}]; END_IF;")
        a(f"u_k[{m}] := LIMIT(u_min_lim[{m}], u_prev_step[{m}] + rTmpVal, u_max_lim[{m}]);")
        a(f"u_prev_step[{m}] := u_k[{m}];")
    a("")

    # -------------------------------------------------------------------------
    # PHASE 3E: 32 INDEPENDENT CLOSED-LOOP ZONE HEATING PIDs (TOP & BOTTOM)
    # -------------------------------------------------------------------------
    a("(* ============================================================================ *)")
    a("(* PHASE 3E: 32 CLOSED-LOOP ZONE PID REGULATORS (ZONES 01..16 TOP & BOTTOM)     *)")
    a("(*           With MPC Supervisory Trim, Board Load Feedforward & Anti-Windup  *)")
    a("(* ============================================================================ *)")
    a("IF bSafe_ChainHealthy AND ((ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 10) OR (ePackMLState = 11) OR (ePackMLState = 12) OR (ePackMLState = 13) OR (ePackMLState = 14) OR (ePackMLState = 16)) THEN")
    for z in range(1, 17):
        zstr = f"{z:02d}"
        # Map zone to MPC group trim u_k[0..3]
        if z <= 4:
            mpc_idx = 0
        elif z <= 8:
            mpc_idx = 1
        elif z <= 11:
            mpc_idx = 2
        else:
            mpc_idx = 3

        a(f"    (* --- Zone {zstr} Top & Bottom Independent PID Loops --- *)")
        for side in ("Top", "Bot"):
            sp = f"rZone{zstr}_{side}SP_degC"
            pv = f"rZone{zstr}_{side}_Filt_degC"
            kp = f"rPID_Z{zstr}_{side}_Kp"
            ki = f"rPID_Z{zstr}_{side}_Ki"
            kd = f"rPID_Z{zstr}_{side}_Kd"
            integ = f"rPID_Z{zstr}_{side}_Int"
            prevpv = f"rPID_Z{zstr}_{side}_PrevPV"
            dfilt = f"rPID_Z{zstr}_{side}_D_Filt"
            ff = f"rPID_Z{zstr}_{side}_FF"
            outp = f"rPID_Z{zstr}_{side}_Out"
            sflt = f"bZone{zstr}_{side}_SensorFlt"
            scrflt = f"bZone{zstr}_{side}_SCR_Flt"
            cmd = f"rZone{zstr}_{side}HeaterCmd_pct"

            a(f"    IF NOT {sflt} THEN")
            a(f"        rTmpVal := {sp} - {pv};")
            a(f"        rTmpSum := ({pv} - {prevpv}) / rTs_s;")
            a(f"        {dfilt} := {dfilt} + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - {dfilt});")
            a(f"        {prevpv} := {pv};")
            a(f"        IF iActiveBoardZone = {z} THEN {ff} := 4.2 + 0.12*(u_k[{mpc_idx}]-u_ref[{mpc_idx}]); ELSE {ff} := 0.12*(u_k[{mpc_idx}]-u_ref[{mpc_idx}]); END_IF;")
            a(f"        rTmpSum := ({kp} * rTmpVal) + {integ} - ({kd} * {dfilt}) + {ff};")
            a(f"        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN")
            a(f"            {integ} := LIMIT(-35.0, {integ} + ({ki} * rTmpVal * rTs_s), 65.0);")
            a(f"        END_IF;")
            a(f"        {outp} := LIMIT(0.0, ({kp} * rTmpVal) + {integ} - ({kd} * {dfilt}) + {ff}, 100.0);")
            a(f"        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN {cmd} := {outp} * 0.85; ELSE {cmd} := {outp}; END_IF;")
            a(f"        IF {scrflt} THEN {cmd} := 0.0; END_IF;")
            a(f"    ELSE")
            a(f"        {cmd} := 0.0;")
            a(f"    END_IF;")

        # Blower VFD control for zone z
        blower_nom = 65.0 if z <= 8 else (82.0 if z <= 14 else 70.0)
        a(f"    (* Zone {zstr} Forced Convection Recirculation Blower VFD Command [%] *)")
        a(f"    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN")
        a(f"        rZone{zstr}_BlowerCmd_pct := {blower_nom:.1f};")
        a(f"    ELSE")
        a(f"        rZone{zstr}_BlowerCmd_pct := 45.0;")
        a(f"    END_IF;")
    a("ELSE")
    a("    (* Safety Interlock Open or Stopped/Aborted: Zero All 32 SCR Heaters *)")
    for z in range(1, 17):
        zstr = f"{z:02d}"
        a(f"    rZone{zstr}_TopHeaterCmd_pct := 0.0; rZone{zstr}_BotHeaterCmd_pct := 0.0;")
        a(f"    IF rZone{zstr}_Top_Filt_degC > 65.0 THEN rZone{zstr}_BlowerCmd_pct := 60.0; ELSE rZone{zstr}_BlowerCmd_pct := 0.0; END_IF;")
    a("END_IF;")
    a("")

    # -------------------------------------------------------------------------
    # PHASE 3F: COOLING RADIATORS, N2 O2 CASCADE & CONVEYOR SYNC
    # -------------------------------------------------------------------------
    a("(* ============================================================================ *)")
    a("(* PHASE 3F: DUAL WATER-COOLED RADIATORS, N2 O2 CASCADE & CONVEYOR SYNC         *)")
    a("(* ============================================================================ *)")
    a("(* --- 1. Cooling Zones 1 & 2 Proportional Chilled Water + Dewpoint Guard --- *)")
    a("IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 7) OR (ePackMLState = 16) THEN")
    a("    (* Cooling Zone 1 Reverse-Acting PID + MPC u_k[4] Trim *)")
    a("    rTmpVal := rCool1_AirTemp_degC - rCool1_SP_degC;")
    a("    rPID_Cool1_Int := LIMIT(0.0, rPID_Cool1_Int + 0.16 * rTmpVal * rTs_s, 75.0);")
    a("    rCool1_WaterValveCmd_pct := LIMIT(5.0, (4.2 * rTmpVal) + rPID_Cool1_Int + 0.25 * u_k[4], 100.0);")
    a("    rCool1_BlowerCmd_pct     := 85.0;")
    a("")
    a("    (* Cooling Zone 2 Reverse-Acting PID + MPC u_k[5] Trim *)")
    a("    rTmpVal := rCool2_AirTemp_degC - rCool2_SP_degC;")
    a("    rPID_Cool2_Int := LIMIT(0.0, rPID_Cool2_Int + 0.14 * rTmpVal * rTs_s, 75.0);")
    a("    rCool2_WaterValveCmd_pct := LIMIT(5.0, (4.0 * rTmpVal) + rPID_Cool2_Int + 0.25 * u_k[5], 100.0);")
    a("    rCool2_BlowerCmd_pct     := 80.0;")
    a("")
    a("    (* Dynamic Dewpoint Condensation Protection: limit cooling if supply approaches dewpoint + 2.0 deg C *)")
    a("    IF rChillerSupplyTemp_degC < (rAmbientDewpoint_degC + 2.0) THEN")
    a("        rCool1_WaterValveCmd_pct := MIN(rCool1_WaterValveCmd_pct, 20.0);")
    a("        rCool2_WaterValveCmd_pct := MIN(rCool2_WaterValveCmd_pct, 15.0);")
    a("    END_IF;")
    a("ELSE")
    a("    rCool1_WaterValveCmd_pct := 0.0;")
    a("    rCool2_WaterValveCmd_pct := 0.0;")
    a("    rCool1_BlowerCmd_pct     := 0.0;")
    a("    rCool2_BlowerCmd_pct     := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- 2. Residual O2 < 50 ppm Cascade N2 Inerting Purge Manifold Control --- *)")
    a("IF bInertModeEnable AND bSafe_ChainHealthy AND ((ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 10) OR (ePackMLState = 11) OR (ePackMLState = 12) OR (ePackMLState = 13) OR (ePackMLState = 14) OR (ePackMLState = 16)) THEN")
    a("    (* Peak Zone O2 Feedback Cascade using 2oo3 Voted O2 [ppm] *)")
    a("    rTmpVal := rVoted_O2_Peak_ppm - rTargetO2_ppm;")
    a("    rPID_O2_Peak_Int := LIMIT(0.0, rPID_O2_Peak_Int + 0.045 * rTmpVal * rTs_s, 35.0);")
    a("    rTmpSum := u_k[6] + (0.38 * rTmpVal) + rPID_O2_Peak_Int;")
    a("    (* Pre-Reflow O2 Feedback Cascade *)")
    a("    rTmpVal := rVoted_O2_Pre_ppm - (rTargetO2_ppm + 10.0);")
    a("    rPID_O2_Pre_Int := LIMIT(0.0, rPID_O2_Pre_Int + 0.035 * rTmpVal * rTs_s, 25.0);")
    a("    (* Boost purge if O2 approaches 45 ppm ceiling *)")
    a("    IF rVoted_O2_Peak_ppm > 45.0 THEN rTmpSum := rTmpSum + 12.0; END_IF;")
    a("    rN2_TargetFlow_m3_h := LIMIT(8.0, rTmpSum, 65.0);")
    a("    (* Distribute flow across 5 proportional manifolds *)")
    a("    rN2_EntryCurtainCmd_pct := LIMIT(15.0, 22.0 + 0.85 * rN2_TargetFlow_m3_h, 95.0);")
    a("    rN2_PreheatValveCmd_pct := LIMIT(10.0, 14.0 + 0.65 * rN2_TargetFlow_m3_h + 0.25 * rPID_O2_Pre_Int, 90.0);")
    a("    rN2_SoakValveCmd_pct    := LIMIT(12.0, 18.0 + 0.78 * rN2_TargetFlow_m3_h + 0.30 * rPID_O2_Pre_Int, 92.0);")
    a("    rN2_PeakValveCmd_pct    := LIMIT(20.0, 28.0 + 1.05 * rN2_TargetFlow_m3_h, 100.0);")
    a("    rN2_CoolingValveCmd_pct := LIMIT(15.0, 20.0 + 0.72 * rN2_TargetFlow_m3_h, 92.0);")
    a("ELSE")
    a("    rN2_TargetFlow_m3_h     := 0.0;")
    a("    rN2_EntryCurtainCmd_pct := 0.0;")
    a("    rN2_PreheatValveCmd_pct := 0.0;")
    a("    rN2_SoakValveCmd_pct    := 0.0;")
    a("    rN2_PeakValveCmd_pct    := 0.0;")
    a("    rN2_CoolingValveCmd_pct := 0.0;")
    a("END_IF;")
    a("")
    a("(* --- 3. Mesh Belt & Dual-Lane Pin-Chain Electronic Gearing Sync (< 0.1 mm/s) --- *)")
    a("IF bSafe_ChainHealthy AND ((ePackMLState = 6) OR (ePackMLState = 16)) THEN")
    a("    (* Master reference = recipe belt speed + MPC velocity trim u_k[7] *)")
    a("    rTmpVal := LIMIT(5.0, rTargetBeltSpeed_mm_s + u_k[7], 35.0);")
    a("    (* Mesh belt closed-loop velocity trim *)")
    a("    rTmpSum := rTmpVal - rBeltSpeedFilt_mm_s;")
    a("    rPID_Belt_Int := LIMIT(-2.5, rPID_Belt_Int + 0.85 * rTmpSum * rTs_s, 2.5);")
    a("    rMeshBelt_SpeedCmd_mm_s := LIMIT(0.0, rTmpVal + (0.65 * rTmpSum) + rPID_Belt_Int, 40.0);")
    a("    (* Lane 1 Pin-Chain electronic gearing locked to Mesh Belt actual feedback *)")
    a("    rTmpSum := rBeltSpeedFilt_mm_s - rLane1SpeedFilt_mm_s;")
    a("    rPID_Lane1_Sync_Int := LIMIT(-2.0, rPID_Lane1_Sync_Int + 1.45 * rTmpSum * rTs_s, 2.0);")
    a("    rLane1Chain_SpeedCmd_mm_s := LIMIT(0.0, rMeshBelt_SpeedCmd_mm_s + (1.20 * rTmpSum) + rPID_Lane1_Sync_Int, 40.0);")
    a("    (* Lane 2 Pin-Chain electronic gearing locked to Lane 1 if enabled *)")
    a("    IF bLane2Enable THEN")
    a("        rTmpSum := rLane1SpeedFilt_mm_s - rLane2SpeedFilt_mm_s;")
    a("        rPID_Lane2_Sync_Int := LIMIT(-2.0, rPID_Lane2_Sync_Int + 1.45 * rTmpSum * rTs_s, 2.0);")
    a("        rLane2Chain_SpeedCmd_mm_s := LIMIT(0.0, rLane1Chain_SpeedCmd_mm_s + (1.20 * rTmpSum) + rPID_Lane2_Sync_Int, 40.0);")
    a("    ELSE")
    a("        rLane2Chain_SpeedCmd_mm_s := 0.0;")
    a("    END_IF;")
    a("    (* Flux Exhaust Condensation Extraction VFD Modulation *)")
    a("    rFluxBlower_Cmd_pct := LIMIT(35.0, 55.0 + 0.04 * (rFluxCondenserDeltaP_Pa - 150.0), 100.0);")
    a("ELSE")
    a("    rMeshBelt_SpeedCmd_mm_s   := 0.0;")
    a("    rLane1Chain_SpeedCmd_mm_s := 0.0;")
    a("    rLane2Chain_SpeedCmd_mm_s := 0.0;")
    a("    IF (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 7) THEN")
    a("        rFluxBlower_Cmd_pct := 50.0;")
    a("    ELSE")
    a("        rFluxBlower_Cmd_pct := 0.0;")
    a("    END_IF;")
    a("END_IF;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    txt = generate_part4()
    print(f"Part 4 length: {len(txt):,} chars")
