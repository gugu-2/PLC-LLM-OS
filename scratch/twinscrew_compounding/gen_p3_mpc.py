"""gen_p3_mpc.py: Phase 3 - Unrolled N=8 Receding-Horizon MPC (PGD), 12-Zone Thermal PID,
6-Component Gravimetric Feeders with Dynamic Decoupling, Melt Pump Cascade & Screen Changer
for FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.
"""

from common_helpers import banner, section_comment


def build_phase3(pgd_iters: int = 1) -> str:
    lines = []
    lines.append(banner(
        "PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & MULTI-LOOP PROCESS CONTROLLERS",
        "Explicit N=8 Forward State Rollout, Discrete Adjoint Co-State Backpropagation,\n"
        "   Projected Gradient Descent with Slew & Torque Clamping, 12-Zone Split-Range PID,\n"
        "   6-Feeder Gravimetric LIW PID with Dynamic Screw Decoupling, Melt Pump Cascade,\n"
        "   Continuous Dual-Piston Screen Changer & Underwater Pelletizer Cavitation Control"
    ))

    # 3.0 Dynamic MPC Reference & Operating Envelope Update
    lines.append(section_comment("3.0 Dynamic MPC Reference Trajectory & Torque/Cavitation Envelope"))
    lines.append("vecX_Ref[1] := rSP_MeltTempTarget_degC;\n")
    lines.append("vecX_Ref[2] := 65.0;  (* Optimal screw channel fill ratio [%] *)\n")
    lines.append("vecX_Ref[3] := rSP_MeltPumpSuctionPress_bar;\n")
    lines.append("vecX_Ref[4] := rSP_DiePressureMax_bar * 0.75;\n")
    lines.append("vecX_Ref[5] := 0.245; (* Optimal SME [kWh/kg] *)\n")
    lines.append("vecX_Ref[6] := 60.0;  (* Devolatilization volatile target [ppm] *)\n")
    lines.append("vecX_Ref[7] := rRecipe_ZeroShearVisc_Pas * 0.32;\n")
    lines.append("vecX_Ref[8] := rSP_PelletWaterTemp_degC;\n\n")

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
        lines.append("    (* Terminal Co-State Step k+8: lambda[8] = P * (x[8] - x_ref) *)\n")
        for i in range(1, 9):
            lines.append(f"    matLam_Horizon[8, {i}] := vecP_TermWeight[{i}] * (matX_Horizon[8, {i}] - vecX_Ref[{i}]);\n")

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
                lines.append(f"    IF (rTempCalc1 - {prev_ref}) > vecDU_Max[{m}] THEN rTempCalc1 := {prev_ref} + vecDU_Max[{m}]; ELSIF ({prev_ref} - rTempCalc1) > vecDU_Max[{m}] THEN rTempCalc1 := {prev_ref} - vecDU_Max[{m}]; END_IF;\n")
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
    lines.append("    IF rTMR3_Voted > (rSP_SpecificTorqueMax_Nmcm3 * 0.94) THEN\n")
    lines.append("        (* Torque-limiting projection: derate total feed throughput and increase screw speed *)\n")
    lines.append("        matU_Horizon[1, 2] := matU_Horizon[1, 2] * 0.96;\n")
    lines.append("        matU_Horizon[1, 1] := MIN(vecU_Max[1], matU_Horizon[1, 1] * 1.02);\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTMR2_Voted > (rSP_DiePressureMax_bar * 0.92) THEN\n")
    lines.append("        matU_Horizon[1, 2] := matU_Horizon[1, 2] * 0.95;\n")
    lines.append("        matU_Horizon[1, 8] := MIN(vecU_Max[8], matU_Horizon[1, 8] * 1.03); (* Speed up melt pump to relieve die entry *)\n")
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
    lines.append("    vecU_Prev[6] := rTMR5_Voted;\n")
    lines.append("    vecU_Prev[7] := rAO_PelletHXCoolingValve_pct;\n")
    lines.append("    vecU_Prev[8] := rAI_GearPumpSpeed_rpm;\n")
    lines.append("END_IF;\n\n")

    # 3.2 12-Zone Barrel Split-Range PID Thermal Controllers with Anti-Flash-Steam Solenoids
    lines.append(section_comment("3.2 12-Zone Barrel Split-Range Thermal PID & Anti-Flash-Steam Cooling Solenoid Control"))
    lines.append("(* Master 5.0-second deterministic thermal SSR / cooling pulse window *)\n")
    lines.append("rPWMTimer_s := rPWMTimer_s + rDt;\n")
    lines.append("IF rPWMTimer_s >= 5.0 THEN\n")
    lines.append("    rPWMTimer_s := rPWMTimer_s - 5.0;\n")
    lines.append("END_IF;\n\n")

    zone_specs = [
        (1,  "Feed Throat Water-Cooled",       2.80, 0.035, 4.5, 0.35),
        (2,  "Solid Conveying Transition",     2.40, 0.042, 6.0, 0.50),
        (3,  "Primary Kneading Melting 1",     2.10, 0.048, 7.2, 0.65),
        (4,  "Primary Kneading Melting 2",     2.10, 0.048, 7.2, 0.70),
        (5,  "Liquid Injection & Mixing",      2.25, 0.052, 6.8, 0.65),
        (6,  "Atmospheric Vent Seal",          2.30, 0.050, 6.5, 0.60),
        (7,  "Side-Stuffer Glass/Mineral Feed",2.45, 0.055, 6.0, 0.55),
        (8,  "Distributive Filler Dispersion", 2.35, 0.050, 6.5, 0.60),
        (9,  "Dispersive Homogenization",      2.50, 0.055, 5.8, 0.58),
        (10, "High-Vacuum Devolatilization",   2.60, 0.058, 5.5, 0.55),
        (11, "Pressure Build-Up Metering",     2.85, 0.062, 5.0, 0.50),
        (12, "Die Adapter & Melt Pump Flange", 3.20, 0.075, 4.0, 0.40),
    ]
    for z, z_desc, kp, ki, kd, cool_ratio in zone_specs:
        lines.append(f"(* Barrel Zone {z:02d}: {z_desc} *)\n")
        lines.append(f"IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 11) THEN\n")
        if z >= 11:
            lines.append(f"    rTempCalc1 := rSP_ZoneTemp_{z:02d}_degC + (0.04 * (vecX_Ref[1] - rTMR4_Voted));\n")
        else:
            lines.append(f"    rTempCalc1 := rSP_ZoneTemp_{z:02d}_degC;\n")
        lines.append(f"    rZ{z:02d}_Err := rTempCalc1 - rAI_ZoneTemp_{z:02d}_degC;\n")
        lines.append(f"    rTempCalc2 := (rZ{z:02d}_Err - rZ{z:02d}_ErrPrev) / rDt;\n")
        lines.append(f"    rZ{z:02d}_DerivFilt := rZ{z:02d}_DerivFilt + (rDt / (2.0 + rDt)) * (rTempCalc2 - rZ{z:02d}_DerivFilt);\n")
        lines.append(f"    rZ{z:02d}_ErrPrev := rZ{z:02d}_Err;\n")
        lines.append(f"    rTempCalc3 := -0.035 * rViscousDissipation_kW * 0.0833;\n")
        lines.append(f"    rZ{z:02d}_OutSplit := ({kp:.3f} * rZ{z:02d}_Err) + rZ{z:02d}_Integ + ({kd:.3f} * rZ{z:02d}_DerivFilt) + rTempCalc3;\n")
        lines.append(f"    IF (rZ{z:02d}_OutSplit > -100.0) AND (rZ{z:02d}_OutSplit < 100.0) THEN\n")
        lines.append(f"        rZ{z:02d}_Integ := rZ{z:02d}_Integ + ({ki:.4f} * rZ{z:02d}_Err * rDt);\n")
        lines.append("    END_IF;\n")
        lines.append(f"    IF rZ{z:02d}_Integ > 65.0 THEN rZ{z:02d}_Integ := 65.0; ELSIF rZ{z:02d}_Integ < -65.0 THEN rZ{z:02d}_Integ := -65.0; END_IF;\n")
        lines.append(f"    IF rZ{z:02d}_OutSplit > 100.0 THEN rZ{z:02d}_OutSplit := 100.0; ELSIF rZ{z:02d}_OutSplit < -100.0 THEN rZ{z:02d}_OutSplit := -100.0; END_IF;\n")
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

    # 3.3 6-Component Gravimetric LIW Feeder Loops with Dynamic Decoupling
    lines.append(section_comment("3.3 6-Component Gravimetric Loss-in-Weight Feeder Ratio PID & Dynamic Decoupling"))
    feeder_ctrl = [
        (1, "BaseResin",     "rSP_FeederRatio_1_BaseResin_pct",     0.025, 0.080, 0.005, 40.0, 480.0),
        (2, "Masterbatch",   "rSP_FeederRatio_2_Masterbatch_pct",   0.180, 0.450, 0.020, 12.0, 180.0),
        (3, "GlassFiber",    "rSP_FeederRatio_3_GlassFiber_pct",    0.045, 0.120, 0.008, 25.0, 320.0),
        (4, "MineralFiller", "rSP_FeederRatio_4_MineralFiller_pct", 0.065, 0.150, 0.010, 20.0, 280.0),
        (5, "ImpactMod",     "rSP_FeederRatio_5_ImpactMod_pct",     0.120, 0.320, 0.015, 15.0, 220.0),
        (6, "LiquidAdd",     "rSP_FeederRatio_6_LiquidAdd_pct",     0.220, 0.550, 0.025, 10.0, 140.0),
    ]

    lines.append("(* Dynamic Screw Speed Decoupling Trim: compensates main drive speed acceleration *)\n")
    lines.append("rTempCalc4 := (rAO_ScrewSpeedSP_rpm - rAI_ScrewSpeed_rpm) * 0.015;\n")
    lines.append("IF NOT bEnableDynamicDecoupling THEN rTempCalc4 := 0.0; END_IF;\n\n")

    for f_idx, f_name, ratio_var, kp, ki, kd, low_wt, hi_wt in feeder_ctrl:
        lines.append(f"(* Gravimetric Feeder {f_idx}: {f_name} Continuous Mass-Flow Control *)\n")
        lines.append(f"(* Filtered dM/dt actual mass flow rate from load cell weight delta *)\n")
        lines.append(f"rTempCalc1 := MAX(0.0, (rF{f_idx}_WeightPrev_kg - rAI_Feeder{f_idx}_{f_name}_Weight_kg) * (3600.0 / rDt));\n")
        lines.append(f"rF{f_idx}_WeightPrev_kg := rAI_Feeder{f_idx}_{f_name}_Weight_kg;\n")
        lines.append(f"rF{f_idx}_FlowFilt_kgh := rF{f_idx}_FlowFilt_kgh + (rDt / (1.5 + rDt)) * (rTempCalc1 - rF{f_idx}_FlowFilt_kgh);\n\n")

        lines.append(f"(* Hopper Refill Gate Scheduling: Open below {low_wt:.1f} kg, Close above {hi_wt:.1f} kg *)\n")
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
        lines.append(f"    IF bEnableMPC THEN\n")
        lines.append(f"        rTempCalc1 := (matU_Horizon[1, 2] * {ratio_var}) / 100.0;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTempCalc1 := (rSP_TotalThroughput_kgh * {ratio_var}) / 100.0;\n")
        lines.append("    END_IF;\n")
        lines.append(f"    rF{f_idx}_TargetFlow_kgh := rTempCalc1;\n")
        lines.append(f"    IF bDI_Feeder{f_idx}_{f_name}_RefillAct THEN\n")
        lines.append(f"        (* Volumetric Hold Mode during active hopper refill *)\n")
        lines.append(f"        rAO_Feeder{f_idx}_{f_name}_Cmd_pct := rF{f_idx}_LastGoodCmd_pct;\n")
        lines.append("    ELSE\n")
        lines.append(f"        rTempCalc2 := rTempCalc1 - rF{f_idx}_FlowFilt_kgh;\n")
        lines.append(f"        rTempCalc3 := (rTempCalc2 - rF{f_idx}_PID_ErrPrev) / rDt;\n")
        lines.append(f"        rF{f_idx}_PID_ErrPrev := rTempCalc2;\n")
        lines.append(f"        rF{f_idx}_PID_Integ := rF{f_idx}_PID_Integ + ({ki:.4f} * rTempCalc2 * rDt);\n")
        lines.append(f"        IF rF{f_idx}_PID_Integ > 85.0 THEN rF{f_idx}_PID_Integ := 85.0; ELSIF rF{f_idx}_PID_Integ < 0.0 THEN rF{f_idx}_PID_Integ := 0.0; END_IF;\n")
        lines.append(f"        rF{f_idx}_DecoupleTrim_pct := rTempCalc4 * ({ratio_var} / 100.0);\n")
        lines.append(f"        rTempCalc1 := ({kp:.4f} * rTempCalc2) + rF{f_idx}_PID_Integ + ({kd:.4f} * rTempCalc3) + rF{f_idx}_DecoupleTrim_pct;\n")
        lines.append("        IF rTempCalc1 < 0.0 THEN rTempCalc1 := 0.0; ELSIF rTempCalc1 > 100.0 THEN rTempCalc1 := 100.0; END_IF;\n")
        lines.append(f"        rAO_Feeder{f_idx}_{f_name}_Cmd_pct := rTempCalc1;\n")
        lines.append(f"        rF{f_idx}_LastGoodCmd_pct := rTempCalc1;\n")
        lines.append("    END_IF;\n")
        lines.append("ELSE\n")
        lines.append(f"    rAO_Feeder{f_idx}_{f_name}_Cmd_pct := 0.0;\n")
        lines.append("END_IF;\n\n")

    # 3.4 Positive Displacement Melt Gear Pump Pressure Cascade Loop
    lines.append(section_comment("3.4 Positive Displacement Melt Gear Pump Suction & Discharge Cascade"))
    lines.append("IF (ePackMLState = 6) AND bEnableGearPumpCascade THEN\n")
    lines.append("    bDO_MeltPumpEnable := TRUE;\n")
    lines.append("    (* Suction Pressure PI Controller: trims twin-screw drive speed to maintain steady P_in *)\n")
    lines.append("    rTempCalc1 := rSP_MeltPumpSuctionPress_bar - rTMR1_Voted;\n")
    lines.append("    rMeltPump_SuctionInteg := rMeltPump_SuctionInteg + (0.045 * rTempCalc1 * rDt);\n")
    lines.append("    IF rMeltPump_SuctionInteg > 40.0 THEN rMeltPump_SuctionInteg := 40.0; ELSIF rMeltPump_SuctionInteg < -40.0 THEN rMeltPump_SuctionInteg := -40.0; END_IF;\n")
    lines.append("    rScrew_SpeedTrimFromPump_rpm := (0.65 * rTempCalc1) + rMeltPump_SuctionInteg;\n\n")

    lines.append("    (* Discharge Pressure PI Controller: adjusts melt gear pump speed command to meet die flow *)\n")
    lines.append("    rTempCalc2 := rSP_MeltPumpDischargePress_bar - rTMR2_Voted;\n")
    lines.append("    rMeltPump_DischargeInteg := rMeltPump_DischargeInteg + (0.035 * rTempCalc2 * rDt);\n")
    lines.append("    IF rMeltPump_DischargeInteg > 25.0 THEN rMeltPump_DischargeInteg := 25.0; ELSIF rMeltPump_DischargeInteg < -25.0 THEN rMeltPump_DischargeInteg := -25.0; END_IF;\n")
    lines.append("    rTempCalc3 := 38.0 + (0.15 * rTempCalc2) + rMeltPump_DischargeInteg;\n")
    lines.append("    IF bEnableMPC THEN\n")
    lines.append("        rTempCalc3 := 0.70 * rTempCalc3 + 0.30 * matU_Horizon[1, 8];\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTempCalc3 < 5.0 THEN rTempCalc3 := 5.0; ELSIF rTempCalc3 > 85.0 THEN rTempCalc3 := 85.0; END_IF;\n")
    lines.append("    rAO_MeltPumpSpeedSP_rpm := rTempCalc3;\n")
    lines.append("ELSIF (ePackMLState = 3) THEN\n")
    lines.append("    bDO_MeltPumpEnable := TRUE;\n")
    lines.append("    rAO_MeltPumpSpeedSP_rpm := 12.0; (* Pre-fill jog speed *)\n")
    lines.append("    rScrew_SpeedTrimFromPump_rpm := 0.0;\n")
    lines.append("ELSE\n")
    lines.append("    bDO_MeltPumpEnable := FALSE;\n")
    lines.append("    rAO_MeltPumpSpeedSP_rpm := 0.0;\n")
    lines.append("    rScrew_SpeedTrimFromPump_rpm := 0.0;\n")
    lines.append("END_IF;\n\n")

    # 3.5 Continuous Dual-Piston Hydraulic Screen Changer Control
    lines.append(section_comment("3.5 Continuous Dual-Piston Hydraulic Screen Changer Control"))
    lines.append("IF rScreenIndexCooldown_s > 0.0 THEN\n")
    lines.append("    rScreenIndexCooldown_s := MAX(0.0, rScreenIndexCooldown_s - rDt);\n")
    lines.append("END_IF;\n")
    lines.append("IF (ePackMLState = 6) AND (rAI_ScreenChangerDiff_bar >= rSP_ScreenChangerMaxDiff_bar) AND (rScreenIndexCooldown_s <= 0.0) THEN\n")
    lines.append("    IF NOT bScreenIndexingActive THEN\n")
    lines.append("        bScreenIndexingActive := TRUE;\n")
    lines.append("        rScreenPreFillTimer_s := 0.0;\n")
    lines.append("        bDO_ScreenChanger_PreFillCmd := TRUE;\n")
    lines.append("    END_IF;\n")
    lines.append("END_IF;\n")
    lines.append("IF bScreenIndexingActive THEN\n")
    lines.append("    rScreenPreFillTimer_s := rScreenPreFillTimer_s + rDt;\n")
    lines.append("    IF rScreenPreFillTimer_s >= 8.0 THEN (* 8-second de-gas & pre-fill *)\n")
    lines.append("        bDO_ScreenChanger_IndexCmd := TRUE;\n")
    lines.append("        IF rScreenPreFillTimer_s >= 14.0 THEN (* Complete piston translation *)\n")
    lines.append("            bDO_ScreenChanger_IndexCmd := FALSE;\n")
    lines.append("            bDO_ScreenChanger_PreFillCmd := FALSE;\n")
    lines.append("            bScreenIndexingActive := FALSE;\n")
    lines.append("            rScreenIndexCooldown_s := 300.0; (* 5-minute lockout between screen index shifts *)\n")
    lines.append("        END_IF;\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    bDO_ScreenChanger_IndexCmd := FALSE;\n")
    lines.append("    bDO_ScreenChanger_PreFillCmd := FALSE;\n")
    lines.append("END_IF;\n\n")

    # 3.6 Two-Stage Vacuum Devolatilization
    lines.append(section_comment("3.6 Two-Stage Vacuum Devolatilization Control & Vent-Stuffing Protection"))
    lines.append("IF (ePackMLState = 6) OR (ePackMLState = 3) THEN\n")
    lines.append("    (* Stage-1 Coarse Vacuum Liquid-Ring Pump Control *)\n")
    lines.append("    rTempCalc1 := rAI_VacStage1_Press_mbar - rSP_VacStage1_mbar;\n")
    lines.append("    rVac1_Integ := rVac1_Integ + (0.045 * rTempCalc1 * rDt);\n")
    lines.append("    IF rVac1_Integ > 90.0 THEN rVac1_Integ := 90.0; ELSIF rVac1_Integ < 20.0 THEN rVac1_Integ := 20.0; END_IF;\n")
    lines.append("    rTempCalc2 := 35.0 + (0.18 * rTempCalc1) + rVac1_Integ;\n")
    lines.append("    IF rAI_VacVent1_PolymerLvl_pct > 65.0 THEN\n")
    lines.append("        rTempCalc2 := rTempCalc2 * 0.65; (* Reduce suction on melt foam rise *)\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTempCalc2 < 20.0 THEN rTempCalc2 := 20.0; ELSIF rTempCalc2 > 100.0 THEN rTempCalc2 := 100.0; END_IF;\n")
    lines.append("    rAO_VacStage1_PumpVFD_pct := rTempCalc2;\n\n")

    lines.append("    (* Stage-2 High-Vacuum Roots Booster & Proportional Bleed Control (2oo3 Voted Pressure) *)\n")
    lines.append("    rTempCalc1 := rTMR6_Voted - rSP_VacStage2_mbar;\n")
    lines.append("    rVac2_Integ := rVac2_Integ + (0.065 * rTempCalc1 * rDt);\n")
    lines.append("    IF rVac2_Integ > 95.0 THEN rVac2_Integ := 95.0; ELSIF rVac2_Integ < 0.0 THEN rVac2_Integ := 0.0; END_IF;\n")
    lines.append("    IF rAI_VacStage1_Press_mbar < 450.0 THEN\n")
    lines.append("        rAO_VacStage2_RootsVFD_pct := MIN(100.0, MAX(30.0, 45.0 + 0.12 * rTempCalc1 + rVac2_Integ));\n")
    lines.append("    ELSE\n")
    lines.append("        rAO_VacStage2_RootsVFD_pct := 0.0;\n")
    lines.append("    END_IF;\n")
    lines.append("    rTempCalc3 := 50.0 - (0.35 * rTempCalc1) - (0.40 * rVac2_Integ);\n")
    lines.append("    IF rAI_VacVent2_PolymerLvl_pct > 60.0 THEN\n")
    lines.append("        rTempCalc3 := 85.0; (* Open bleed valve rapidly to break vacuum on foam rise *)\n")
    lines.append("    END_IF;\n")
    lines.append("    IF rTempCalc3 < 0.0 THEN rTempCalc3 := 0.0; ELSIF rTempCalc3 > 100.0 THEN rTempCalc3 := 100.0; END_IF;\n")
    lines.append("    rAO_VacStage2_BleedValve_pct := rTempCalc3;\n")
    lines.append("ELSE\n")
    lines.append("    rAO_VacStage1_PumpVFD_pct := 0.0;\n")
    lines.append("    rAO_VacStage2_RootsVFD_pct := 0.0;\n")
    lines.append("    rAO_VacStage2_BleedValve_pct := 100.0;\n")
    lines.append("END_IF;\n\n")

    # 3.7 Underwater Pelletizer Water Loop & Knife Hydraulic Contact Control
    lines.append(section_comment("3.7 Underwater Pelletizer Cavitation-Avoidance Water Loop & Knife Control"))
    lines.append("IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 10) OR (ePackMLState = 11) THEN\n")
    lines.append("    (* Tempered Water Circulation Pump VFD with Cavitation Avoidance Flow Floor *)\n")
    lines.append("    rTempCalc1 := rSP_PelletWaterFlow_m3h;\n")
    lines.append("    IF bEnableMPC AND (ePackMLState = 6) THEN\n")
    lines.append("        rTempCalc1 := 0.70 * rSP_PelletWaterFlow_m3h + 0.30 * matU_Horizon[1, 6];\n")
    lines.append("    END_IF;\n")
    lines.append("    IF (rEst_CavitationIndex < 2.2) OR (rEst_NPSH_Margin_m < 3.5) THEN\n")
    lines.append("        rTempCalc1 := MAX(rTempCalc1, rSP_PelletWaterFlow_m3h * 1.15);\n")
    lines.append("    END_IF;\n")
    lines.append("    rTempCalc2 := rTempCalc1 - rTMR5_Voted;\n")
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
    lines.append("    IF bDI_DiverterPos_Pelletize AND bDI_PelletHoodClosed AND (rTMR5_Voted >= 40.0) THEN\n")
    lines.append("        rAO_PelletBypassValve_pct := 0.0;\n")
    lines.append("        IF bEnableMPC AND (ePackMLState = 6) THEN\n")
    lines.append("            rAO_KnifeSpeedSP_rpm := matU_Horizon[1, 5];\n")
    lines.append("        ELSE\n")
    lines.append("            rAO_KnifeSpeedSP_rpm := rSP_KnifeSpeed_rpm;\n")
    lines.append("        END_IF;\n")
    lines.append("        rKnifeWearHours_h := rKnifeWearHours_h + (rDt / 3600.0);\n")
    lines.append("        rTempCalc1 := rSP_KnifeHydAdvance_bar + MIN(4.5, 0.025 * rKnifeWearHours_h); (* Auto-wear compensation *)\n")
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

    return "".join(lines)
