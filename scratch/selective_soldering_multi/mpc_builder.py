# scratch/selective_soldering_multi/mpc_builder.py
# -*- coding: utf-8 -*-
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits.
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
"""

def generate_mpc(num_iterations=2):
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    a("(* ==================================================================================================================== *)")
    a("(* Optimization Horizon: N = 8 prediction stages (8 * 2.5 ms = 20.0 ms prediction horizon)                             *)")
    a("(* Cost Function: J = sum_{h=0..7} [ (x_h - x_ref)^T * Q * (x_h - x_ref) + Delta_u_h^T * R * Delta_u_h ]             *)")
    a("(*                 + (x_8 - x_ref)^T * P * (x_8 - x_ref)                                                             *)")
    a("(* Solution Method: Analytic unrolled forward trajectory propagation followed by backward adjoint costate recursion     *)")
    a("(*                  and Projected Gradient Descent (PGD) with physical actuator saturation and slew rate clamping.   *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. State Reference Vector Setup
    a("(* Step 1: Assign Dynamic Target Reference Setpoints for 8 Process States *)")
    a("IF (iActivePackMLState = 8) OR (iActivePackMLState = 9) OR (iActivePackMLState = 10) THEN")
    a("    rStateX_Ref_1 := rSet_WaveHeightPot1_mm; (* Target Pot 1 solder wave height [mm] *)")
    a("    rStateX_Ref_2 := 0.0; (* Pot 2 wave idle *)")
    a("    rStateX_Ref_6 := rSet_BoardThickness_mm + 0.35; (* Target capillary barrel fill [mm] *)")
    a("ELSIF (iActivePackMLState = 11) OR (iActivePackMLState = 12) THEN")
    a("    rStateX_Ref_1 := 0.0; (* Pot 1 wave idle *)")
    a("    rStateX_Ref_2 := rSet_WaveHeightPot2_mm; (* Target Pot 2 fine-pitch solder wave height [mm] *)")
    a("    rStateX_Ref_6 := rSet_BoardThickness_mm + 0.25; (* Target micro-barrel fill [mm] *)")
    a("ELSE")
    a("    rStateX_Ref_1 := 0.0; (* Wave off *)")
    a("    rStateX_Ref_2 := 0.0; (* Wave off *)")
    a("    rStateX_Ref_6 := 0.0; (* Zero climb *)")
    a("END_IF;")
    a("rStateX_Ref_3 := rSet_Pot1_Temperature_degC; (* Pot 1 target molten alloy temperature [deg C] *)")
    a("rStateX_Ref_4 := rSet_Pot2_Temperature_degC; (* Pot 2 target molten alloy temperature [deg C] *)")
    a("IF (iActivePackMLState = 6) OR (iActivePackMLState = 7) OR (iActivePackMLState = 10) OR (iActivePackMLState = 12) THEN")
    a("    rStateX_Ref_5 := rSet_PreheatTopTargetTemp_degC; (* PCB top-side joint soak temperature [deg C] *)")
    a("ELSE")
    a("    rStateX_Ref_5 := 45.0; (* Standby / cool-down temperature [deg C] *)")
    a("END_IF;")
    a("rStateX_Ref_7 := 12.0; (* High-purity nitrogen residual oxygen target [ppm] *)")
    a("IF (iActivePackMLState = 5) THEN")
    a("    rStateX_Ref_8 := 8.50; (* Drop-jet droplet jetting velocity [m/s] *)")
    a("ELSE")
    a("    rStateX_Ref_8 := 0.0;")
    a("END_IF;")
    a("")

    # 2. Quadratic Weights Q, R, P
    a("(* Step 2: Quadratic Cost Weighting Matrices Q, R, P Configuration *)")
    q_diag = [380.0, 360.0, 48.0, 45.0, 190.0, 240.0, 90.0, 15.0]
    r_diag = [0.90, 0.85, 2.40, 1.30]
    p_diag = [q * 3.2 for q in q_diag]

    for s in range(1, 9):
        a(f"rWeightQ_{s}_{s} := {q_diag[s-1]:.4f};")
        a(f"rWeightP_{s}_{s} := {p_diag[s-1]:.4f};")
    for m in range(1, 5):
        a(f"rWeightR_{m}_{m} := {r_diag[m-1]:.4f};")
    a("")

    # 3. Seed Horizon 0 with current observer state
    a("(* Step 3: Seed Forward Prediction Horizon Step 0 with Active Observer State Estimates *)")
    for s in range(1, 9):
        a(f"rPredX_h0_s{s} := rStateX_{s};")
    a("")

    # 4. Actuator Limits Setup
    a("(* Step 4: Actuator Physical Saturation & Slew Rate Limits Setup *)")
    a("rControlU_Min_1 := 0.0;     rControlU_Max_1 := 1850.0;  rControlU_MaxRate_1 := 480.0; (* Pot 1 wave pump [rpm] *)")
    a("rControlU_Min_2 := 0.0;     rControlU_Max_2 := 1850.0;  rControlU_MaxRate_2 := 480.0; (* Pot 2 wave pump [rpm] *)")
    a("rControlU_Min_3 := 0.0;     rControlU_Max_3 := 100.0;   rControlU_MaxRate_3 := 22.0;  (* Immersion heaters [%] *)")
    a("rControlU_Min_4 := 10.0;    rControlU_Max_4 := 100.0;   rControlU_MaxRate_4 := 35.0;  (* Nitrogen shroud valve [%] *)")
    a("")

    # 5. PGD Iterations
    for it in range(1, num_iterations + 1):
        a(f"(* ================================================================================================================ *)")
        a(f"(* PGD OPTIMIZATION PASS {it} OF {num_iterations}: UNROLLED FORWARD PROPAGATION & BACKWARD ADJOINT RECURSION             *)")
        a(f"(* ================================================================================================================ *)")

        # Forward Trajectory Propagation
        a(f"(* Pass {it}: Forward Trajectory Propagation across Horizon Stages h=0 to 7 *)")
        for h in range(0, 8):
            a(f"(* --- Prediction Stage h = {h} -> {h+1} --- *)")
            for s in range(1, 9):
                a(f"rPredX_h{h+1}_s{s} := (rMatrixA_{s}_1 * rPredX_h{h}_s1)")
                for c in range(2, 9):
                    a(f"    + (rMatrixA_{s}_{c} * rPredX_h{h}_s{c})")
                for u in range(1, 5):
                    a(f"    + (rMatrixB_{s}_{u} * rPredU_h{h}_m{u})")
                a(f";")
            a("")

        # Terminal Costate Evaluation at h=8
        a(f"(* Pass {it}: Terminal Costate Evaluation at Horizon Stage h=8: lambda_8 = P * (x_8 - x_ref) *)")
        for s in range(1, 9):
            a(f"rCostateLambda_h8_s{s} := rWeightP_{s}_{s} * (rPredX_h8_s{s} - rStateX_Ref_{s});")
        a("")

        # Backward Adjoint Costate Recursion from h=7 down to 0
        a(f"(* Pass {it}: Backward Adjoint Costate Recursion: lambda_h = Q * (x_h - x_ref) + A^T * lambda_{{h+1}} *)")
        for h in range(7, -1, -1):
            a(f"(* --- Backward Adjoint Recursion at Stage h = {h} --- *)")
            for s in range(1, 9):
                a(f"rCostateLambda_h{h}_s{s} := (rWeightQ_{s}_{s} * (rPredX_h{h}_s{s} - rStateX_Ref_{s}))")
                for r in range(1, 9):
                    a(f"    + (rMatrixA_{r}_{s} * rCostateLambda_h{h+1}_s{r})")
                a(f";")
            a("")

        # Gradient Computation & Projected Update
        a(f"(* Pass {it}: Gradient Computation & Projected Actuator Update *)")
        for h in range(0, 8):
            a(f"(* Horizon Stage h = {h} Control Input Updates *)")
            for m in range(1, 5):
                a(f"rGradJ_h{h}_m{m} := (rWeightR_{m}_{m} * (rPredU_h{h}_m{m} - rControlU_Prev_{m}))")
                for r in range(1, 9):
                    a(f"    + (rMatrixB_{r}_{m} * rCostateLambda_h{h+1}_s{r})")
                a(f";")
                a(f"rPredU_h{h}_m{m} := rPredU_h{h}_m{m} - (rMPC_StepSizeAlpha * rGradJ_h{h}_m{m});")
                a(f"IF (rPredU_h{h}_m{m} < rControlU_Min_{m}) THEN")
                a(f"    rPredU_h{h}_m{m} := rControlU_Min_{m};")
                a(f"ELSIF (rPredU_h{h}_m{m} > rControlU_Max_{m}) THEN")
                a(f"    rPredU_h{h}_m{m} := rControlU_Max_{m};")
                a(f"END_IF;")
            a("")

    # 6. Apply Optimal Actuator Command u_0 with Slew-Rate Limiting
    a("(* Step 5: Extract Stage h=0 Optimal Actuator Command & Apply Dynamic Slew Clamping *)")
    actuators = [
        ("rControlU_1", "rPot1_PumpSpeedCmd_rpm", "1", "rControlU_MaxRate_1"),
        ("rControlU_2", "rPot2_PumpSpeedCmd_rpm", "2", "rControlU_MaxRate_2"),
        ("rControlU_3", "rPot1_HeaterPowerCmd_pct", "3", "rControlU_MaxRate_3"),
        ("rControlU_4", "rNitrogenMassFlowValveCmd_pct", "4", "rControlU_MaxRate_4")
    ]

    for ctrl_var, cmd_out, idx, rate_limit in actuators:
        a(f"(* Actuator {idx} Slew-Rate Limiter *)")
        a(f"rControlU_Delta_{idx} := rPredU_h0_m{idx} - rControlU_Prev_{idx};")
        a(f"IF (rControlU_Delta_{idx} > ({rate_limit} * (rControllerScanPeriodMs / 1000.0))) THEN")
        a(f"    {ctrl_var} := rControlU_Prev_{idx} + ({rate_limit} * (rControllerScanPeriodMs / 1000.0));")
        a(f"ELSIF (rControlU_Delta_{idx} < (-{rate_limit} * (rControllerScanPeriodMs / 1000.0))) THEN")
        a(f"    {ctrl_var} := rControlU_Prev_{idx} - ({rate_limit} * (rControllerScanPeriodMs / 1000.0));")
        a(f"ELSE")
        a(f"    {ctrl_var} := rPredU_h0_m{idx};")
        a(f"END_IF;")
        a(f"{cmd_out} := {ctrl_var};")
        a(f"rControlU_Prev_{idx} := {ctrl_var};")
        a("")

    a("(* Secondary Actuator Coupling Outputs *)")
    a("rPot2_HeaterPowerCmd_pct := rPot1_HeaterPowerCmd_pct * 0.965; (* Pot 2 thermal tracking *)")
    a("rPreheatBottomQuartzDuty_pct := 72.5; (* Base bottom preheat duty [%] *)")
    a("rPreheatTopQuartzDuty_pct := 48.0; (* Top-side radiant trim [%] *)")
    a("rNitrogenShroudHeaterCmd_pct := 84.0; (* Steady 290 deg C gas preheater duty [%] *)")
    a("rDropJetPiezoVoltageCmd_V := 42.0; (* Calibrated piezo pulse peak voltage [V] *)")
    a("rDropJetFrequencyCmd_Hz := rSet_FluxDropletFrequency_Hz; (* Firing frequency [Hz] *)")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_mpc(num_iterations=2)
    print(f"Generated Phase 3 MPC: {len(content):,} characters, {len(content.splitlines()):,} lines")
