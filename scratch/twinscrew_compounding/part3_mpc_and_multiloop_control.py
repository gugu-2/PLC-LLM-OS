"""Part 3: Phase 3 - Unrolled N=8 Receding-Horizon MPC (PGD) + 12-Zone Thermal PID + 4 LIW Feeders + Vacuum + Pelletizer Loops."""

from common_helpers import banner, section_comment


def build_phase3(pgd_iters: int = 2) -> str:
    lines = []
    lines.append(banner(
        "PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & MULTI-LOOP PROCESS CONTROLLERS",
        "Explicit N=8 Forward State Rollout, Discrete Adjoint Co-State Backpropagation, "
        "Projected Gradient Descent with Slew & Torque Clamping, 12-Zone Split-Range PID, "
        "4-Feeder Gravimetric LIW PID, 2-Stage Vacuum & Pelletizer Cavitation Control"
    ))

    # 3.0 Dynamic MPC Reference & Operating Envelope Update
    lines.append(section_comment("3.0 Dynamic MPC Reference Trajectory & Torque/Cavitation Envelope"))
    lines.append("vecX_Ref[1] := rSP_MeltTempTarget_degC;\n")
    lines.append("vecX_Ref[2] := 65.0;\n")
    lines.append("vecX_Ref[3] := rSP_DiePressureMax_bar * 0.72;\n")
    lines.append("vecX_Ref[4] := 0.24;\n")
    lines.append("vecX_Ref[5] := 80.0;\n")
    lines.append("vecX_Ref[6] := rRecipe_ZeroShearVisc_Pas * 0.30;\n")
    lines.append("vecX_Ref[7] := rSP_PelletWaterTemp_degC;\n")
    lines.append("vecX_Ref[8] := 5.5;\n\n")

    lines.append("(* Warm-start shift of receding horizon control trajectory u[k] <- u[k+1] *)\n")
    lines.append("FOR iLoopA := 1 TO 7 DO\n")
    lines.append("    FOR iLoopB := 1 TO 8 DO\n")
    lines.append("        matU_Horizon[iLoopA, iLoopB] := matU_Horizon[iLoopA + 1, iLoopB];\n")
    lines.append("    END_FOR;\n")
    lines.append("END_FOR;\n")
    lines.append("FOR iLoopB := 1 TO 8 DO\n")
    lines.append("    matU_Horizon[8, iLoopB] := matU_Horizon[7, iLoopB];\n")
    lines.append("END_FOR;\n\n")

    # 3.1 Unrolled N=8 MPC Optimization (only active when PackML EXECUTE=6 and bEnableMPC)
    lines.append(section_comment("3.1 Unrolled N=8 Receding-Horizon MPC Optimization via Projected Gradient Descent (PGD)"))
    lines.append("IF bEnableMPC AND (ePackMLState = 6) THEN\n")

    for it in range(1, pgd_iters + 1):
        lines.append(f"    (* === PGD ITERATION {it}: UNROLLED N=8 FORWARD ROLLOUT === *)\n")
        for step in range(1, 9):
            lines.append(f"    (* Horizon Step k+{step} Explicit 8x8 State Propagation *)\n")
            for i in range(1, 9):
                if step == 1:
                    a_terms = [f"(matA[{i}, {j}] * vecX_Hat[{j}])" for j in range(1, 9)]
                else:
                    a_terms = [f"(matA[{i}, {j}] * matX_Horizon[{step-1}, {j}])" for j in range(1, 9)]
                b_terms = [f"(matB[{i}, {j}] * matU_Horizon[{step}, {j}])" for j in range(1, 9)]
                lines.append(f"    matX_Horizon[{step}, {i}] := " + " + ".join(a_terms) + " + " + " + ".join(b_terms) + ";\n")

        lines.append(f"\n    (* === PGD ITERATION {it}: TERMINAL & RUNNING ADJOINT CO-STATE BACKPROPAGATION === *)\n")
        # Terminal step k=8 adjoint: lam[8,i] = P[i] * (x[8,i] - xRef[i])
        lines.append("    (* Terminal Co-State Step k+8: lambda[8] = P * (x[8] - x_ref) *)\n")
        for i in range(1, 9):
            lines.append(f"    matLam_Horizon[8, {i}] := vecP_TermWeight[{i}] * (matX_Horizon[8, {i}] - vecX_Ref[{i}]);\n")

        # Backward adjoint steps k=7 down to 1: lam[k,i] = Q[i]*(x[k,i]-xRef[i]) + sum_j(A[j,i] * lam[k+1,j])
        for step in range(7, 0, -1):
            lines.append(f"    (* Backward Co-State Step k+{step}: lambda[{step}] = Q*(x[{step}] - x_ref) + A^T * lambda[{step+1}] *)\n")
            for i in range(1, 9):
                at_terms = [f"(matA[{j}, {i}] * matLam_Horizon[{step+1}, {j}])" for j in range(1, 9)]
                lines.append(
                    f"    matLam_Horizon[{step}, {i}] := vecQ_Weight[{i}] * (matX_Horizon[{step}, {i}] - vecX_Ref[{i}]) + "
                    + " + ".join(at_terms) + ";\n"
                )

        lines.append(f"\n    (* === PGD ITERATION {it}: CONTROL GRADIENT dJ/du & PROJECTED Slew/Constraint UPDATE === *)\n")
        for step in range(1, 9):
            lines.append(f"    (* Gradient & Projection Step k+{step} *)\n")
            for m in range(1, 9):
                bt_terms = [f"(matB[{j}, {m}] * matLam_Horizon[{step}, {j}])" for j in range(1, 9)]
                if step == 1:
                    slew_term = f"vecS_SlewWeight[{m}] * (matU_Horizon[1, {m}] - vecU_Prev[{m}])"
                    prev_ref = f"vecU_Prev[{m}]"
                else:
                    slew_term = f"vecS_SlewWeight[{m}] * (matU_Horizon[{step}, {m}] - matU_Horizon[{step-1}, {m}])"
                    prev_ref = f"matU_Horizon[{step-1}, {m}]"
                lines.append(
                    f"    matGradU[{step}, {m}] := (vecR_Weight[{m}] * matU_Horizon[{step}, {m}]) + ({slew_term}) + "
                    + " + ".join(bt_terms) + ";\n"
                )
                lines.append(f"    rTempCalc1 := matU_Horizon[{step}, {m}] - (rMPC_StepAlpha * matGradU[{step}, {m}]);\n")
                # Slew clamp relative to previous step
                lines.append(f"    IF (rTempCalc1 - {prev_ref}) > vecDU_Max[{m}] THEN rTempCalc1 := {prev_ref} + vecDU_Max[{m}]; ELSIF ({prev_ref} - rTempCalc1) > vecDU_Max[{m}] THEN rTempCalc1 := {prev_ref} - vecDU_Max[{m}]; END_IF;\n")
                # Box constraint clamp
                lines.append(f"    IF rTempCalc1 < vecU_Min[{m}] THEN matU_Horizon[{step}, {m}] := vecU_Min[{m}]; ELSIF rTempCalc1 > vecU_Max[{m}] THEN matU_Horizon[{step}, {m}] := vecU_Max[{m}]; ELSE matU_Horizon[{step}, {m}] := rTempCalc1; END_IF;\n")

    lines.append("\n    (* Evaluate Final Receding-Horizon Quadratic Cost Function J *)\n")
    lines.append("    rMPC_ObjectiveCost_J := 0.0;\n")
    for step in range(1, 9):
        q_terms = [f"(vecQ_Weight[{i}] * (matX_Horizon[{step}, {i}] - vecX_Ref[{i}]) * (matX_Horizon[{step}, {i}] - vecX_Ref[{i}]))" for i in range(1, 9)]
        r_terms = [f"(vecR_Weight[{m}] * matU_Horizon[{step}, {m}] * matU_Horizon[{step}, {m}])" for m in range(1, 9)]
        lines.append(f"    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + " + " + ".join(q_terms) + " + " + " + ".join(r_terms) + ";\n")
    p_terms = [f"(vecP_TermWeight[{i}] * (matX_Horizon[8, {i}] - vecX_Ref[{i}]) * (matX_Horizon[8, {i}] - vecX_Ref[{i}]))" for i in range(1, 9)]
    lines.append("    rMPC_ObjectiveCost_J := rMPC_ObjectiveCost_J + " + " + ".join(p_terms) + ";\n\n")

    lines.append("    (* Apply Coupled Hard Physical Constraints: 15.5 Nm/cm3 Torque Envelope & Die Overpressure Derating *)\n")
    lines.append("    IF rTMR2_Voted > (rSP_SpecificTorqueMax_Nmcm3 * 0.94) THEN\n")
    lines.append("        (* Torque-limiting projection: reduce throughput feed & raise screw speed within limit *)\n")
    lines.append("        matU_Horizon[1, 2] := matU_Horizon[1, 2] * 0.96;\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTMR1_Voted > (rSP_DiePressureMax_bar * 0.92) THEN\n")
    lines.append("        matU_Horizon[1, 2] := matU_Horizon[1, 2] * 0.95;\n")
    lines.append("    END_IF;\n")
    lines.append("    FOR iLoopB := 1 TO 8 DO\n")
    lines.append("        vecU_Prev[iLoopB] := matU_Horizon[1, iLoopB];\n")
    lines.append("    END_FOR;\n")
    lines.append("ELSE\n")
    lines.append("    rMPC_ObjectiveCost_J := 0.0;\n")
    lines.append("    vecU_Prev[1] := rAI_ScrewSpeed_rpm;\n")
    lines.append("    vecU_Prev[2] := rEst_TotalThroughput_kgh;\n")
    lines.append("    vecU_Prev[3] := rBarrelNetHeatFlux_kW;\n")
    lines.append("    vecU_Prev[4] := 120.0;\n")
    lines.append("    vecU_Prev[5] := rAI_KnifeSpeed_rpm;\n")
    lines.append("    vecU_Prev[6] := rTMR4_Voted;\n")
    lines.append("    vecU_Prev[7] := rAO_PelletHXCoolingValve_pct;\n")
    lines.append("    vecU_Prev[8] := rAI_KnifeHydPress_bar;\n")
    lines.append("END_IF;\n\n")

    # 3.2 12-Zone Barrel Split-Range PID Thermal Controllers with Anti-Waterhammer Gating
    lines.append(section_comment("3.2 12-Zone Barrel Split-Range Thermal PID & Anti-Flash-Steam Cooling Solenoid Control"))
    lines.append("(* Master 5.0-second deterministic thermal SSR / cooling pulse window *)\n")
    lines.append("rPWMTimer_s := rPWMTimer_s + rDt;\n")
    lines.append("IF rPWMTimer_s >= 5.0 THEN\n")
    lines.append("    rPWMTimer_s := rPWMTimer_s - 5.0;\n")
    lines.append("END_IF;\n\n")

    # Zone-specific gains (Feed zone 1 is water-cooled high gain; melting zones 2-6 moderate; devolatilization 7-9; metering/die 10-12 tight)
    zone_specs = [
        (1,  "Feed Throat Water-Cooled",       2.80, 0.035, 4.5, 0.35),
        (2,  "Solid Conveying Transition",     2.40, 0.042, 6.0, 0.50),
        (3,  "Primary Kneading Melting 1",     2.10, 0.048, 7.2, 0.65),
        (4,  "Primary Kneading Melting 2",     2.10, 0.048, 7.2, 0.70),
        (5,  "Liquid Injection & Mixing",      2.25, 0.052, 6.8, 0.65),
        (6,  "Atmospheric Vent Seal",          2.30, 0.050, 6.5, 0.60),
        (7,  "Side-Stuffer Glass Fiber Feed",  2.45, 0.055, 6.0, 0.55),
        (8,  "Distributive Fiber Dispersion",  2.35, 0.050, 6.5, 0.60),
        (9,  "High-Vacuum Devolatilization",   2.60, 0.058, 5.5, 0.55),
        (10, "Pressure Build-Up Metering 1",   2.85, 0.062, 5.0, 0.50),
        (11, "Pressure Build-Up Metering 2",   3.00, 0.068, 4.5, 0.45),
        (12, "Die Adapter & Screen Changer",   3.20, 0.075, 4.0, 0.40),
    ]
    for z, z_desc, kp, ki, kd, cool_ratio in zone_specs:
        lines.append(f"(* Barrel Zone {z:02d}: {z_desc} *)\n")
        lines.append(f"IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN\n")
        lines.append(f"    (* Apply minor MPC thermal trim on melting/metering zones during EXECUTE *)\n")
        if z >= 10:
            lines.append(f"    rTempCalc1 := rSP_ZoneTemp_{z:02d}_degC + (0.04 * (vecX_Ref[1] - rTMR3_Voted));\n")
        else:
            lines.append(f"    rTempCalc1 := rSP_ZoneTemp_{z:02d}_degC;\n")
        lines.append(f"    rZ{z:02d}_Err := rTempCalc1 - rAI_ZoneTemp_{z:02d}_degC;\n")
        lines.append(f"    (* Filtered Derivative (tau_d = 2.0 s) *)\n")
        lines.append(f"    rTempCalc2 := (rZ{z:02d}_Err - rZ{z:02d}_ErrPrev) / rDt;\n")
        lines.append(f"    rZ{z:02d}_DerivFilt := rZ{z:02d}_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ{z:02d}_DerivFilt);\n")
        lines.append(f"    rZ{z:02d}_ErrPrev := rZ{z:02d}_Err;\n")
        lines.append(f"    (* Viscous shear heat feedforward disturbance compensation *)\n")
        lines.append(f"    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;\n")
        lines.append(f"    rZ{z:02d}_OutSplit := ({kp:.3f} * rZ{z:02d}_Err) + rZ{z:02d}_Integ + ({kd:.3f} * rZ{z:02d}_DerivFilt) + rTempCalc3;\n")
        lines.append(f"    (* Anti-windup integral clamping [-100..+100 %] *)\n")
        lines.append(f"    IF (rZ{z:02d}_OutSplit > -100.0) AND (rZ{z:02d}_OutSplit < 100.0) THEN\n")
        lines.append(f"        rZ{z:02d}_Integ := rZ{z:02d}_Integ + ({ki:.4f} * rZ{z:02d}_Err * rDt);\n")
        lines.append("    END_IF;\n")
        lines.append(f"    IF rZ{z:02d}_Integ > 65.0 THEN rZ{z:02d}_Integ := 65.0; ELSIF rZ{z:02d}_Integ < -65.0 THEN rZ{z:02d}_Integ := -65.0; END_IF;\n")
        lines.append(f"    IF rZ{z:02d}_OutSplit > 100.0 THEN rZ{z:02d}_OutSplit := 100.0; ELSIF rZ{z:02d}_OutSplit < -100.0 THEN rZ{z:02d}_OutSplit := -100.0; END_IF;\n")
        lines.append(f"    (* Split-Range Deadband (+/- 1.5 % around 0) *)\n")
        lines.append(f"    IF rZ{z:02d}_OutSplit > 1.5 THEN\n")
        lines.append(f"        rAO_ZoneHeatDuty_{z:02d}_pct := rZ{z:02d}_OutSplit;\n")
        lines.append(f"        rAO_ZoneCoolDuty_{z:02d}_pct := 0.0;\n")
        lines.append(f"    ELSIF rZ{z:02d}_OutSplit < -1.5 THEN\n")
        lines.append(f"        rAO_ZoneHeatDuty_{z:02d}_pct := 0.0;\n")
        lines.append(f"        rAO_ZoneCoolDuty_{z:02d}_pct := MIN(100.0, ABS(rZ{z:02d}_OutSplit) * {1.0/cool_ratio:.3f});\n")
        lines.append("    ELSE\n")
        lines.append(f"        rAO_ZoneHeatDuty_{z:02d}_pct := 0.0;\n")
        lines.append(f"        rAO_ZoneCoolDuty_{z:02d}_pct := 0.0;\n")
        lines.append("    END_IF;\n")
        lines.append(f"    (* Anti-Flash-Steam High-Pressure Cooling Solenoid Pulse Modulation (min pulse = 0.25 s) *)\n")
        lines.append(f"    IF (rAO_ZoneCoolDuty_{z:02d}_pct >= 5.0) AND (rAI_CoolWaterHeader_bar >= 2.5) THEN\n")
        lines.append(f"        rTempCalc1 := (rAO_ZoneCoolDuty_{z:02d}_pct / 100.0) * 5.0;\n")
        lines.append(f"        IF rPWMTimer_s < rTempCalc1 THEN\n")
        lines.append(f"            bDO_ZoneCoolSolenoid_{z:02d} := TRUE;\n")
        lines.append(f"            rZ{z:02d}_CoolMinOnTimer_s := rZ{z:02d}_CoolMinOnTimer_s + rDt;\n")
        lines.append("        ELSE\n")
        lines.append(f"            IF rZ{z:02d}_CoolMinOnTimer_s >= 0.25 THEN\n")
        lines.append(f"                bDO_ZoneCoolSolenoid_{z:02d} := FALSE;\n")
        lines.append("            END_IF;\n")
        lines.append("        END_IF;\n")
        lines.append("    ELSE\n")
        lines.append(f"        bDO_ZoneCoolSolenoid_{z:02d} := FALSE;\n")
        lines.append(f"        rZ{z:02d}_CoolMinOnTimer_s := 0.0;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rAO_ZoneHeatDuty_{z:02d}_pct := 0.0;\n")
        lines.append(f"    rAO_ZoneCoolDuty_{z:02d}_pct := 0.0;\n")
        lines.append(f"    bDO_ZoneCoolSolenoid_{z:02d} := FALSE;\n")
        lines.append("END_IF;\n\n")

    # 3.3 4-Component Gravimetric Loss-in-Weight Feeder PID Loops
    lines.append(section_comment("3.3 4-Component Gravimetric Loss-in-Weight Feeder Ratio PID & Volumetric Refill Hold"))
    feeder_ctrl = [
        (1, "BaseResin",   "rSP_FeederRatio_BaseResin_pct", 0.025, 0.080, 0.005, 40.0, 480.0),
        (2, "Masterbatch", "rSP_FeederRatio_Master_pct",    0.180, 0.450, 0.020, 12.0, 180.0),
        (3, "GlassFiller", "rSP_FeederRatio_Filler_pct",    0.045, 0.120, 0.008, 25.0, 320.0),
        (4, "LiquidAdd",   "rSP_FeederRatio_Liquid_pct",    0.220, 0.550, 0.025, 10.0, 140.0),
    ]
    for f_idx, f_name, ratio_var, kp, ki, kd, low_wt, hi_wt in feeder_ctrl:
        lines.append(f"(* Gravimetric Feeder {f_idx}: {f_name} Continuous Mass-Flow Control *)\n")
        lines.append(f"(* Automatic Hopper Refill Gate Scheduling: Open below {low_wt:.1f} kg, Close at {hi_wt:.1f} kg *)\n")
        lines.append(f"IF (ePackMLState = 6) OR (ePackMLState = 3) THEN\n")
        lines.append(f"    IF rAI_Feeder{f_idx}_{f_name}_Weight_kg <= {low_wt:.1f} THEN\n")
        lines.append(f"        bDO_Feeder{f_idx}_{f_name}_RefillGate := TRUE;\n")
        lines.append(f"    ELSIF rAI_Feeder{f_idx}_{f_name}_Weight_kg >= {hi_wt:.1f} THEN\n")
        lines.append(f"        bDO_Feeder{f_idx}_{f_name}_RefillGate := FALSE;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    bDO_Feeder{f_idx}_{f_name}_RefillGate := FALSE;\n")
        lines.append("END_IF;\n\n")

        lines.append(f"IF (ePackMLState = 6) AND bDI_Feeder{f_idx}_{f_name}_Ready THEN\n")
        lines.append(f"    (* Blend MPC total throughput trim when MPC is enabled *)\n")
        lines.append("    IF bEnableMPC THEN\n")
        lines.append(f"        rTempCalc1 := (matU_Horizon[1, 2] * {ratio_var}) / 100.0;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTempCalc1 := rF{f_idx}_TargetFlow_kgh;\n")
        lines.append("    END_IF;\n")
        lines.append(f"    IF bDI_Feeder{f_idx}_{f_name}_RefillAct THEN\n")
        lines.append(f"        (* Volumetric Hold Mode during refill: lock last calibrated speed command *)\n")
        lines.append(f"        rAO_Feeder{f_idx}_{f_name}_Cmd_pct := rF{f_idx}_LastGoodCmd_pct;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTempCalc2 := rTempCalc1 - rF{f_idx}_FlowFilt_kgh;\n")
        lines.append(f"        rTempCalc3 := (rTempCalc2 - rF{f_idx}_PID_ErrPrev) / rDt;\n")
        lines.append(f"        rF{f_idx}_PID_ErrPrev := rTempCalc2;\n")
        lines.append(f"        rF{f_idx}_PID_Integ := rF{f_idx}_PID_Integ + ({ki:.4f} * rTempCalc2 * rDt);\n")
        lines.append(f"        IF rF{f_idx}_PID_Integ > 85.0 THEN rF{f_idx}_PID_Integ := 85.0; ELSIF rF{f_idx}_PID_Integ < 0.0 THEN rF{f_idx}_PID_Integ := 0.0; END_IF;\n")
        lines.append(f"        rTempCalc1 := ({kp:.4f} * rTempCalc2) + rF{f_idx}_PID_Integ + ({kd:.4f} * rTempCalc3);\n")
        lines.append("        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;\n")
        lines.append(f"        rAO_Feeder{f_idx}_{f_name}_Cmd_pct := rTempCalc1;\n")
        lines.append(f"        rF{f_idx}_LastGoodCmd_pct := rTempCalc1;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rAO_Feeder{f_idx}_{f_name}_Cmd_pct := 0.0;\n")
        lines.append("END_IF;\n\n")

    # 3.4 2-Stage Vacuum Devolatilization & Vent-Stuffing Protection
    lines.append(section_comment("3.4 Two-Stage Vacuum Devolatilization Control & Vent-Stuffing Protection"))
    lines.append("IF (ePackMLState = 6) OR (ePackMLState = 3) THEN\n")
    lines.append("    (* Stage-1 Coarse Vacuum Liquid-Ring Pump Control *)\n")
    lines.append("    rTempCalc1 := rAI_VacStage1_Press_mbar - rSP_VacStage1_mbar;\n")
    lines.append("    rVac1_Integ := rVac1_Integ + (0.045 * rTempCalc1 * rDt);\n")
    lines.append("    IF rVac1_Integ > 90.0 THEN rVac1_Integ := 90.0; ELSIF rVac1_Integ < 20.0 THEN rVac1_Integ := 20.0; END_IF;\n")
    lines.append("    rTempCalc2 := 35.0 + (0.18 * rTempCalc1) + rVac1_Integ;\n")
    lines.append("    (* Vent-stuffing melt-rise derating: reduce vacuum draw if polymer level > 65% *)\n")
    lines.append("    IF rAI_VacVent1_PolymerLvl_pct > 65.0 THEN\n")
    lines.append("        rTempCalc2 := rTempCalc2 * 0.65;\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTempCalc2 < 20.0 THEN rTempCalc2 := 20.0; ELSIF rTempCalc2 > 100.0 THEN rTempCalc2 := 100.0; END_IF;\n")
    lines.append("    rAO_VacStage1_PumpVFD_pct := rTempCalc2;\n\n")

    lines.append("    (* Stage-2 High-Vacuum Roots Booster & Proportional Bleed Control (2oo3 Voted Pressure) *)\n")
    lines.append("    rTempCalc1 := rTMR5_Voted - rSP_VacStage2_mbar;\n")
    lines.append("    rVac2_Integ := rVac2_Integ + (0.065 * rTempCalc1 * rDt);\n")
    lines.append("    IF rVac2_Integ > 95.0 THEN rVac2_Integ := 95.0; ELSIF rVac2_Integ < 0.0 THEN rVac2_Integ := 0.0; END_IF;\n")
    lines.append("    IF rAI_VacStage1_Press_mbar < 450.0 THEN\n")
    lines.append("        rAO_VacStage2_RootsVFD_pct := MIN(100.0, MAX(30.0, 45.0 + 0.12 * rTempCalc1 + rVac2_Integ));\n")
    lines.append("    ELSE\n")
    lines.append("        rAO_VacStage2_RootsVFD_pct := 0.0;\n")
    lines.append("    END_IF;\n")
    lines.append("    rTempCalc3 := 50.0 - (0.35 * rTempCalc1) - (0.40 * rVac2_Integ);\n")
    lines.append("    IF rAI_VacVent2_PolymerLvl_pct > 60.0 THEN\n")
    lines.append("        rTempCalc3 := 85.0; (* Open bleed rapidly to drop dome suction during melt foam rise *)\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTempCalc3 < 0.0 THEN rTempCalc3 := 0.0; ELSIF rTempCalc3 > 100.0 THEN rTempCalc3 := 100.0; END_IF;\n")
    lines.append("    rAO_VacStage2_BleedValve_pct := rTempCalc3;\n")
    lines.append("ELSE\n")
    lines.append("    rAO_VacStage1_PumpVFD_pct := 0.0;\n")
    lines.append("    rAO_VacStage2_RootsVFD_pct := 0.0;\n")
    lines.append("    rAO_VacStage2_BleedValve_pct := 100.0;\n")
    lines.append("END_IF;\n\n")

    # 3.5 Underwater Pelletizer Cavitation-Avoidance Water Loop & Knife Pressure Control
    lines.append(section_comment("3.5 Underwater Pelletizer Cavitation-Avoidance Water Loop & Knife Hydraulic Control"))
    lines.append("IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 10) OR (ePackMLState = 11) THEN\n")
    lines.append("    (* Tempered Water Circulation Pump VFD with Cavitation Avoidance Flow Floor *)\n")
    lines.append("    rTempCalc1 := rSP_PelletWaterFlow_m3h;\n")
    lines.append("    IF bEnableMPC AND (ePackMLState = 6) THEN\n")
    lines.append("        rTempCalc1 := 0.70 * rSP_PelletWaterFlow_m3h + 0.30 * matU_Horizon[1, 6];\n")
    lines.append("    END_IF;\n")
    lines.append("    (* Cavitation Avoidance: boost flow and pressure floor if sigma_cav < 2.2 or NPSH < 3.5 m *)\n")
    lines.append("    IF (rEst_CavitationIndex < 2.2) OR (rEst_NPSH_Margin_m < 3.5) THEN\n")
    lines.append("        rTempCalc1 := MAX(rTempCalc1, rSP_PelletWaterFlow_m3h * 1.15);\n")
    lines.append("    END_IF;\n")
    lines.append("    rTempCalc2 := rTempCalc1 - rTMR4_Voted;\n")
    lines.append("    rPelletFlow_Integ := rPelletFlow_Integ + (0.28 * rTempCalc2 * rDt);\n")
    lines.append("    IF rPelletFlow_Integ > 90.0 THEN rPelletFlow_Integ := 90.0; ELSIF rPelletFlow_Integ < 20.0 THEN rPelletFlow_Integ := 20.0; END_IF;\n")
    lines.append("    rTempCalc3 := 55.0 + (1.45 * rTempCalc2) + rPelletFlow_Integ;\n")
    lines.append("    IF rTempCalc3 < 25.0 THEN rTempCalc3 := 25.0; ELSIF rTempCalc3 > 100.0 THEN rTempCalc3 := 100.0; END_IF;\n")
    lines.append("    rAO_PelletWaterPumpVFD_pct := rTempCalc3;\n\n")

    lines.append("    (* Plate Heat Exchanger Tempered Water Temperature Loop *)\n")
    lines.append("    rTempCalc1 := rAI_PelletWaterTemp_degC - rSP_PelletWaterTemp_degC;\n")
    lines.append("    rPelletTemp_Integ := rPelletTemp_Integ + (0.12 * rTempCalc1 * rDt);\n")
    lines.append("    IF rPelletTemp_Integ > 95.0 THEN rPelletTemp_Integ := 95.0; ELSIF rPelletTemp_Integ < 0.0 THEN rPelletTemp_Integ := 0.0; END_IF;\n")
    lines.append("    rTempCalc2 := (3.5 * rTempCalc1) + rPelletTemp_Integ;\n")
    lines.append("    IF rTempCalc2 < 0.0 THEN rTempCalc2 := 0.0; ELSIF rTempCalc2 > 100.0 THEN rTempCalc2 := 100.0; END_IF;\n")
    lines.append("    rAO_PelletHXCoolingValve_pct := rTempCalc2;\n\n")

    lines.append("    (* Cutter Speed & Proportional Hydraulic Die-Face Knife Advance Pressure *)\n")
    lines.append("    IF bDI_DiverterPos_Pelletize AND bDI_PelletHoodClosed AND (rTMR4_Voted >= 40.0) THEN\n")
    lines.append("        rAO_PelletBypassValve_pct := 0.0;\n")
    lines.append("        IF bEnableMPC AND (ePackMLState = 6) THEN\n")
    lines.append("            rAO_KnifeSpeedSP_rpm := matU_Horizon[1, 5];\n")
    lines.append("            rTempCalc1 := matU_Horizon[1, 8];\n")
    lines.append("        ELSE\n")
    lines.append("            rAO_KnifeSpeedSP_rpm := rSP_KnifeSpeed_rpm;\n")
    lines.append("            rTempCalc1 := rSP_KnifeHydAdvance_bar;\n")
    lines.append("        END_IF;\n")
    lines.append("        rTempCalc2 := rTempCalc1 - rAI_KnifeHydPress_bar;\n")
    lines.append("        rKnifeHyd_Integ := rKnifeHyd_Integ + (0.45 * rTempCalc2 * rDt);\n")
    lines.append("        IF rKnifeHyd_Integ > 35.0 THEN rKnifeHyd_Integ := 35.0; ELSIF rKnifeHyd_Integ < 0.0 THEN rKnifeHyd_Integ := 0.0; END_IF;\n")
    lines.append("        rAO_KnifeHydAdvance_bar := MIN(35.0, MAX(4.0, rTempCalc1 + (0.65 * rTempCalc2) + (0.25 * rKnifeHyd_Integ)));\n")
    lines.append("    ELSE\n")
    lines.append("        rAO_PelletBypassValve_pct := 100.0;\n")
    lines.append("        rAO_KnifeSpeedSP_rpm := 400.0;\n")
    lines.append("        rAO_KnifeHydAdvance_bar := 0.0;\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    rAO_PelletWaterPumpVFD_pct := 0.0;\n")
    lines.append("    rAO_PelletHXCoolingValve_pct := 0.0;\n")
    lines.append("    rAO_PelletBypassValve_pct := 100.0;\n")
    lines.append("    rAO_KnifeSpeedSP_rpm := 0.0;\n")
    lines.append("    rAO_KnifeHydAdvance_bar := 0.0;\n")
    lines.append("END_IF;\n\n")

    lines.append(section_comment("3.6 Screen Changer Hydraulic Auto-Index & Cutter Blade Wear Compensation"))
    lines.append("IF (ePackMLState = 6) AND bDI_DiverterPos_Pelletize THEN\n")
    lines.append("    rKnifeWearHours_h := rKnifeWearHours_h + (rDt / 3600.0);\n")
    lines.append("    (* Compensate knife advance pressure +0.025 bar per wear-hour up to +4.5 bar max *)\n")
    lines.append("    rAO_KnifeHydAdvance_bar := MIN(35.0, rAO_KnifeHydAdvance_bar + MIN(4.5, 0.025 * rKnifeWearHours_h));\n")
    lines.append("END_IF;\n")
    lines.append("IF rScreenIndexCooldown_s > 0.0 THEN\n")
    lines.append("    rScreenIndexCooldown_s := MAX(0.0, rScreenIndexCooldown_s - rDt);\n")
    lines.append("END_IF;\n")
    lines.append("IF (ePackMLState = 6) AND (rAI_ScreenChangerDiff_bar >= 48.0) AND (rScreenIndexCooldown_s <= 0.0) THEN\n")
    lines.append("    bDO_ScreenChanger_IndexCmd := TRUE;\n")
    lines.append("    rScreenIndexCooldown_s := 180.0;\n")
    lines.append("ELSE\n")
    lines.append("    bDO_ScreenChanger_IndexCmd := FALSE;\n")
    lines.append("END_IF;\n\n")

    return "".join(lines)
