# scratch/retort_p4_mpc.py
"""
Phase 4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Actuator Slew Limits
System: Continuous Rotary Overpressure Hydrostatic Retort Autoclave Sterilization Line
Prediction Horizon: N = 8 execution stages
States: 8 states (Tv, Pv, Tcs, Tcp, Pint, Fo, Tw, Omega_r)
Actuators: 8 inputs (Ysteam, Yair, Yvent, Yspray, Ydrain, Omega_cmd, M_infeed, K_sync)
Adjoint Costate Backward Recursion: lambda_k = Q*(x_k - x_ref) + A^T * lambda_{k+1}
Projected Gradient Descent (PGD) with physical actuator clamping and slew limits.
"""

def generate_mpc():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)")
    a("(* ==================================================================================================================== *)")
    a("(* Prediction Horizon: N = 8 execution stages (8 * 10.0 ms = 80.0 ms prediction horizon)                                *)")
    a("(* Quadratic Cost Function:                                                                                            *)")
    a("(*   J = sum_{h=0..7} [ (x_h - x_ref)^T * Q * (x_h - x_ref) + u_h^T * R * u_h ] + (x_8 - x_ref)^T * P * (x_8 - x_ref)   *)")
    a("(* Optimization Algorithm: Analytic unrolled forward trajectory propagation followed by backward adjoint costate     *)")
    a("(* recursion and Projected Gradient Descent (PGD) with physical saturation and actuator slew rate limiters.          *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # Step 1: Target Reference Vector
    a("(* Step 1: Dynamic Target Reference Trajectory Assignment based on Operational Regimes *)")
    a("IF (iPackMLState = 4) THEN")
    a("    (* PackML Heating Ramp: Target 128.0 C and initial 2.20 bar saturated cushion *)")
    a("    rStateX_Ref_1 := rTargetSterilTemperature; (* Retort temperature setpoint [deg C] *)")
    a("    rStateX_Ref_2 := 2.20; (* Ramp overpressure target [bar] *)")
    a("    rStateX_Ref_3 := rTargetSterilTemperature;")
    a("    rStateX_Ref_4 := rTargetSterilTemperature;")
    a("    rStateX_Ref_5 := 2.05; (* Saturated can internal vapor target [bar] *)")
    a("    rStateX_Ref_6 := rTargetFoLethalityMin;")
    a("    rStateX_Ref_7 := 60.0;")
    a("    rStateX_Ref_8 := 18.0; (* Rotary reel nominal rpm *)")
    a("ELSIF (iPackMLState = 5) OR (iPackMLState = 6) OR (iPackMLState = 11) THEN")
    a("    (* PackML Overpressure Cushion & Sterilization Hold Dwell & Continuous Production *)")
    a("    rStateX_Ref_1 := rTargetSterilTemperature; (* Saturated steam hold 128.0 C [deg C] *)")
    a("    rStateX_Ref_2 := rTargetOverpressureHoldBar; (* Total overpressure hold 2.80 [bar] *)")
    a("    rStateX_Ref_3 := rTargetSterilTemperature;")
    a("    rStateX_Ref_4 := rTargetSterilTemperature;")
    a("    rStateX_Ref_5 := 2.55; (* Equilibrium internal can pressure [bar] *)")
    a("    rStateX_Ref_6 := rTargetFoLethalityMin; (* Target Fo [min] *)")
    a("    rStateX_Ref_7 := 75.0;")
    a("    rStateX_Ref_8 := 20.0; (* Full speed continuous 1,200 cans/min *)")
    a("ELSIF (iPackMLState = 7) THEN")
    a("    (* PackML Pre-Cooling Tempered Spray: Controlled envelope cooling *)")
    a("    rStateX_Ref_1 := 95.0;")
    a("    rStateX_Ref_2 := 2.45; (* Hold overpressure above can internal pressure to prevent bursting *)")
    a("    rStateX_Ref_3 := 90.0;")
    a("    rStateX_Ref_4 := 115.0; (* Cold point thermal conduction lag *)")
    a("    rStateX_Ref_5 := 2.10;")
    a("    rStateX_Ref_6 := rTargetFoLethalityMin;")
    a("    rStateX_Ref_7 := 45.0;")
    a("    rStateX_Ref_8 := 20.0;")
    a("ELSIF (iPackMLState = 8) THEN")
    a("    (* PackML Full Water Immersion Cooling: Deep cooling to safe handling temperature *)")
    a("    rStateX_Ref_1 := 40.0;")
    a("    rStateX_Ref_2 := 1.80; (* Gradually lower overpressure cushion *)")
    a("    rStateX_Ref_3 := 38.0;")
    a("    rStateX_Ref_4 := 45.0;")
    a("    rStateX_Ref_5 := 1.25;")
    a("    rStateX_Ref_6 := rTargetFoLethalityMin;")
    a("    rStateX_Ref_7 := 25.0;")
    a("    rStateX_Ref_8 := 20.0;")
    a("ELSIF (iPackMLState = 9) OR (iPackMLState = 10) THEN")
    a("    (* PackML Vessel Decompression Ramp & Drainage *)")
    a("    rStateX_Ref_1 := 35.0;")
    a("    rStateX_Ref_2 := rAtmosphericPressureBar; (* Decompress to atmospheric [bar] *)")
    a("    rStateX_Ref_3 := 35.0;")
    a("    rStateX_Ref_4 := 38.0;")
    a("    rStateX_Ref_5 := 1.05;")
    a("    rStateX_Ref_6 := rTargetFoLethalityMin;")
    a("    rStateX_Ref_7 := 22.0;")
    a("    rStateX_Ref_8 := 5.0; (* Slow crawl for emptying *)")
    a("ELSE")
    a("    (* Idle / Stopped / Safe Default *)")
    a("    rStateX_Ref_1 := 25.0;")
    a("    rStateX_Ref_2 := rAtmosphericPressureBar;")
    a("    rStateX_Ref_3 := 25.0;")
    a("    rStateX_Ref_4 := 25.0;")
    a("    rStateX_Ref_5 := 1.013;")
    a("    rStateX_Ref_6 := 0.0;")
    a("    rStateX_Ref_7 := 20.0;")
    a("    rStateX_Ref_8 := 0.0;")
    a("END_IF;")
    a("")

    # Step 2: Weight matrices Q, R, P
    a("(* Step 2: Assign MPC Quadratic State Penalty Weights Q, Actuator Weights R, Terminal Weights P *)")
    q_vals = [55.0, 120.0, 35.0, 85.0, 180.0, 240.0, 15.0, 45.0]
    r_vals = [1.20,  1.50,  2.10,  1.80,  2.50,  0.85, 0.45, 0.65]
    p_vals = [q * 2.8 for q in q_vals]

    for s in range(1, 9):
        a(f"rWeightQ_{s}_{s} := {q_vals[s-1]:.4f};")
        a(f"rWeightR_{s}_{s} := {r_vals[s-1]:.4f};")
        a(f"rWeightP_{s}_{s} := {p_vals[s-1]:.4f};")
    a("")

    # Step 3: Seed Horizon Step 0
    a("(* Step 3: Seed Forward Prediction Trajectory Horizon Stage 0 with Active State Estimates *)")
    for s in range(1, 9):
        a(f"rTrajX_0_{s} := rStateX_Est_{s};")
    a("")

    # Initialize control trajectory seeds with prior commands
    a("(* Initialize Control Trajectory Seeds across Horizon Stages *)")
    for h in range(8):
        for u in range(1, 9):
            a(f"rTrajU_{h}_{u} := rControlU_Cmd_{u};")
    a("")

    # Step 4: Unrolled Forward State Propagation for Horizon Stages h=0..7
    a("(* Step 4: Unrolled Forward State Trajectory Propagation: x[h+1] = A * x[h] + B * u[h] *)")
    for h in range(8):
        a(f"(* Forward Prediction Horizon Stage k+{h+1} *)")
        for r in range(1, 9):
            terms_A = [f"(rMatrixA_{r}_{c} * rTrajX_{h}_{c})" for c in range(1, 9)]
            terms_B = [f"(rMatrixB_{r}_{c} * rTrajU_{h}_{c})" for c in range(1, 9)]
            all_terms = " + ".join(terms_A + terms_B)
            a(f"rTrajX_{h+1}_{r} := {all_terms};")
        a("")

    # Step 5: Backward Adjoint Costate Recursion
    a("(* Step 5: Backward Adjoint Costate Recursion *)")
    a("(* Terminal Costate Evaluation at Horizon Stage k+8: lambda_8 = P * (x_8 - x_ref) *)")
    for s in range(1, 9):
        a(f"rLambda_8_{s} := rWeightP_{s}_{s} * (rTrajX_8_{s} - rStateX_Ref_{s});")
    a("")

    a("(* Backward Costate Recursion: lambda_h = Q * (x_h - x_ref) + A^T * lambda_{h+1} *)")
    for h in range(7, -1, -1):
        a(f"(* Backward Adjoint Costate Vector at Horizon Stage k+{h} *)")
        for s in range(1, 9):
            # A^T * lambda_{h+1} means row s of A^T, which is col s of A: sum over r=1..8 of (rMatrixA_{r}_{s} * rLambda_{h+1}_{r})
            terms_AT = [f"(rMatrixA_{r}_{s} * rLambda_{h+1}_{r})" for r in range(1, 9)]
            sum_AT = " + ".join(terms_AT)
            a(f"rLambda_{h}_{s} := (rWeightQ_{s}_{s} * (rTrajX_{h}_{s} - rStateX_Ref_{s})) + {sum_AT};")
        a("")

    # Step 6: Projected Gradient Descent (PGD)
    a("(* Step 6: Projected Gradient Descent (PGD) & Actuator Effort Updates *)")
    a("(* Cost Function Gradient: dJ/du[h] = R * u[h] + B^T * lambda_{h+1} *)")
    for h in range(8):
        a(f"(* PGD Gradient & Control Vector at Horizon Stage k+{h} *)")
        for u in range(1, 9):
            # B^T * lambda_{h+1}: row u of B^T, which is col u of B: sum over r=1..8 of (rMatrixB_{r}_{u} * rLambda_{h+1}_{r})
            terms_BT = [f"(rMatrixB_{r}_{u} * rLambda_{h+1}_{r})" for r in range(1, 9)]
            sum_BT = " + ".join(terms_BT)
            a(f"rGradJ_{h}_{u} := (rWeightR_{u}_{u} * rTrajU_{h}_{u}) + {sum_BT};")
            a(f"rTrajU_{h}_{u} := rTrajU_{h}_{u} - (rMPCLearningRateAlpha * rGradJ_{h}_{u});")
        a("")

    # Step 7: Physical Actuator Clamping and Slew Rate Limiting for Stage 0 (Action to PLC Actuators)
    a("(* Step 7: Physical Actuator Saturation Clamping & Scan Slew Rate Limiters (Stage 0 Action) *)")
    
    # Actuator 1: Steam Valve (0..100 %)
    a("(* Actuator 1: Steam Admission Proportional Valve [0-100 %] *)")
    a("IF (rTrajU_0_1 > 100.0) THEN rTrajU_0_1 := 100.0; ELSIF (rTrajU_0_1 < 0.0) THEN rTrajU_0_1 := 0.0; END_IF;")
    a("rActuatorDeltaU := rTrajU_0_1 - rControlU_Prev_1;")
    a("IF (rActuatorDeltaU > rMaxSteamSlewPctPerScan) THEN")
    a("    rControlU_Cmd_1 := rControlU_Prev_1 + rMaxSteamSlewPctPerScan;")
    a("ELSIF (rActuatorDeltaU < -rMaxSteamSlewPctPerScan) THEN")
    a("    rControlU_Cmd_1 := rControlU_Prev_1 - rMaxSteamSlewPctPerScan;")
    a("ELSE")
    a("    rControlU_Cmd_1 := rTrajU_0_1;")
    a("END_IF;")
    a("rControlU_Prev_1 := rControlU_Cmd_1;")
    a("rSteamAdmissionValve_CmdPct := rControlU_Cmd_1;")
    a("")

    # Actuator 2: Compressed Air Injection Valve (0..100 %)
    a("(* Actuator 2: Sterile Compressed Air Overpressure Valve [0-100 %] *)")
    a("IF (rTrajU_0_2 > 100.0) THEN rTrajU_0_2 := 100.0; ELSIF (rTrajU_0_2 < 0.0) THEN rTrajU_0_2 := 0.0; END_IF;")
    a("rActuatorDeltaU := rTrajU_0_2 - rControlU_Prev_2;")
    a("IF (rActuatorDeltaU > rMaxAirSlewPctPerScan) THEN")
    a("    rControlU_Cmd_2 := rControlU_Prev_2 + rMaxAirSlewPctPerScan;")
    a("ELSIF (rActuatorDeltaU < -rMaxAirSlewPctPerScan) THEN")
    a("    rControlU_Cmd_2 := rControlU_Prev_2 - rMaxAirSlewPctPerScan;")
    a("ELSE")
    a("    rControlU_Cmd_2 := rTrajU_0_2;")
    a("END_IF;")
    a("rControlU_Prev_2 := rControlU_Cmd_2;")
    a("rAirInjectionValve_CmdPct := rControlU_Cmd_2;")
    a("")

    # Actuator 3: Vessel Vent Bleed Valve (0..100 %)
    a("(* Actuator 3: Vessel Top Bleed & Vent Valve [0-100 %] *)")
    a("IF (rTrajU_0_3 > 100.0) THEN rTrajU_0_3 := 100.0; ELSIF (rTrajU_0_3 < 0.0) THEN rTrajU_0_3 := 0.0; END_IF;")
    a("rActuatorDeltaU := rTrajU_0_3 - rControlU_Prev_3;")
    a("IF (rActuatorDeltaU > rMaxVentSlewPctPerScan) THEN")
    a("    rControlU_Cmd_3 := rControlU_Prev_3 + rMaxVentSlewPctPerScan;")
    a("ELSIF (rActuatorDeltaU < -rMaxVentSlewPctPerScan) THEN")
    a("    rControlU_Cmd_3 := rControlU_Prev_3 - rMaxVentSlewPctPerScan;")
    a("ELSE")
    a("    rControlU_Cmd_3 := rTrajU_0_3;")
    a("END_IF;")
    a("rControlU_Prev_3 := rControlU_Cmd_3;")
    a("rVesselBleedVentValve_CmdPct := rControlU_Cmd_3;")
    a("")

    # Actuator 4: Cold Water Spray Valve (0..100 %)
    a("(* Actuator 4: Cold Water Spray Quenching Valve [0-100 %] *)")
    a("IF (rTrajU_0_4 > 100.0) THEN rTrajU_0_4 := 100.0; ELSIF (rTrajU_0_4 < 0.0) THEN rTrajU_0_4 := 0.0; END_IF;")
    a("rActuatorDeltaU := rTrajU_0_4 - rControlU_Prev_4;")
    a("IF (rActuatorDeltaU > rMaxSpraySlewPctPerScan) THEN")
    a("    rControlU_Cmd_4 := rControlU_Prev_4 + rMaxSpraySlewPctPerScan;")
    a("ELSIF (rActuatorDeltaU < -rMaxSpraySlewPctPerScan) THEN")
    a("    rControlU_Cmd_4 := rControlU_Prev_4 - rMaxSpraySlewPctPerScan;")
    a("ELSE")
    a("    rControlU_Cmd_4 := rTrajU_0_4;")
    a("END_IF;")
    a("rControlU_Prev_4 := rControlU_Cmd_4;")
    a("rCoolWaterSprayValve_CmdPct := rControlU_Cmd_4;")
    a("")

    # Actuator 5: Sump Water Drain Valve (0..100 %)
    a("(* Actuator 5: Sump Water Evacuation & Drainage Valve [0-100 %] *)")
    a("IF (rTrajU_0_5 > 100.0) THEN rTrajU_0_5 := 100.0; ELSIF (rTrajU_0_5 < 0.0) THEN rTrajU_0_5 := 0.0; END_IF;")
    a("rActuatorDeltaU := rTrajU_0_5 - rControlU_Prev_5;")
    a("IF (rActuatorDeltaU > rMaxDrainSlewPctPerScan) THEN")
    a("    rControlU_Cmd_5 := rControlU_Prev_5 + rMaxDrainSlewPctPerScan;")
    a("ELSIF (rActuatorDeltaU < -rMaxDrainSlewPctPerScan) THEN")
    a("    rControlU_Cmd_5 := rControlU_Prev_5 - rMaxDrainSlewPctPerScan;")
    a("ELSE")
    a("    rControlU_Cmd_5 := rTrajU_0_5;")
    a("END_IF;")
    a("rControlU_Prev_5 := rControlU_Cmd_5;")
    a("rWaterDrainDumpValve_CmdPct := rControlU_Cmd_5;")
    a("")

    # Actuator 6: Retort Rotor VFD Speed (0..25 rpm)
    a("(* Actuator 6: Retort Main Drive Rotor Speed Reference [rpm] *)")
    a("IF (rTrajU_0_6 > 25.0) THEN rTrajU_0_6 := 25.0; ELSIF (rTrajU_0_6 < 0.0) THEN rTrajU_0_6 := 0.0; END_IF;")
    a("rActuatorDeltaU := rTrajU_0_6 - rControlU_Prev_6;")
    a("IF (rActuatorDeltaU > rMaxRotorAccelRpmPerScan) THEN")
    a("    rControlU_Cmd_6 := rControlU_Prev_6 + rMaxRotorAccelRpmPerScan;")
    a("ELSIF (rActuatorDeltaU < -rMaxRotorAccelRpmPerScan) THEN")
    a("    rControlU_Cmd_6 := rControlU_Prev_6 - rMaxRotorAccelRpmPerScan;")
    a("ELSE")
    a("    rControlU_Cmd_6 := rTrajU_0_6;")
    a("END_IF;")
    a("rControlU_Prev_6 := rControlU_Cmd_6;")
    a("rRotorMainDrive_SpeedCmdRpm := rControlU_Cmd_6;")
    a("")

    # Actuators 7 & 8: Infeed & Discharge Starwheels
    a("(* Actuators 7 & 8: Starwheel Infeed & Discharge Synchronized Drives *)")
    a("rControlU_Cmd_7 := rTrajU_0_7;")
    a("rControlU_Prev_7 := rControlU_Cmd_7;")
    a("rInfeedStarwheel_SpeedCmdRpm := rControlU_Cmd_6 * 1.000; (* 1:1 Synchronous speed ratio *)")
    a("")
    a("rControlU_Cmd_8 := rTrajU_0_8;")
    a("rControlU_Prev_8 := rControlU_Cmd_8;")
    a("rDischargeStarwheel_SpeedCmdRpm := rControlU_Cmd_6 * 1.000;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_mpc()
    print(f"Generated MPC logic: {len(code):,} characters, {len(code.splitlines())} lines.")
