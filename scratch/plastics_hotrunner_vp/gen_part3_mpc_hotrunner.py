#!/usr/bin/env python3
"""
gen_part3_mpc_hotrunner.py
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC N=8, unrolled PGD Iterations),
32-Zone Hot Runner Manifold PID Temperature Control with Dewetting Soft-Start,
and 96-Cavity Peak Pressure Equalization with 32-Zone Sequential Valve Gating (SVG).
"""

def generate_part3() -> str:
    lines = []
    a = lines.append

    a("(* ================================================================================================== *)")
    a("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) & 32-ZONE HOT RUNNER MANIFOLD SVG CONTROL === *)")
    a("(* ================================================================================================== *)")
    a("")

    a("(* Step 3.1: Dynamic Stage-Scheduled State Reference Vector x_ref[1..8] *)")
    a("x_ref[1] := 0.0; (* Target screw position error [mm] *)")
    a("x_ref[2] := 0.0; (* Target screw velocity [mm/s] *)")
    a("x_ref[3] := 10.0; (* Target injection driving pressure [bar] *)")
    a("x_ref[4] := 0.0; (* Target cavity pressure [bar] *)")
    a("x_ref[5] := 15.0; (* Target backpressure [bar] *)")
    a("x_ref[6] := 0.0; (* Target clamp tonnage deviation [kN] *)")
    a("x_ref[7] := 0.0; (* Target platen tilt deviation [kN] *)")
    a("x_ref[8] := 0.0; (* Target hot runner temperature deviation [deg C] *)")
    a("")

    a("IF (iPackML_State = 6) THEN")
    a("    IF (iInjectionSubState = 4) THEN")
    a("        (* Sub-State 4: Multi-Step High-Speed Injection Filling Phase *)")
    a("        IF rVoted_Triad2 > rSpFillSwitchPos_Stage1_mm THEN")
    a("            (* Step 1: Initial sprue/runner high-speed acceleration fill *)")
    a("            x_ref[1] := rSpFillSwitchPos_Stage1_mm;")
    a("            x_ref[2] := rSpFillVelocity_Stage1_mms;")
    a("            x_ref[3] := 1450.0;")
    a("        ELSIF rVoted_Triad2 > rSpFillSwitchPos_Stage2_mm THEN")
    a("            (* Step 2: Main cavity high-velocity volumetric filling *)")
    a("            x_ref[1] := rSpFillSwitchPos_Stage2_mm;")
    a("            x_ref[2] := rSpFillVelocity_Stage2_mms;")
    a("            x_ref[3] := 1950.0;")
    a("        ELSIF rVoted_Triad2 > rSpFillSwitchPos_Stage3_mm THEN")
    a("            (* Step 3: Flow front deceleration approaching 90% cavity volume *)")
    a("            x_ref[1] := rSpFillSwitchPos_Stage3_mm;")
    a("            x_ref[2] := rSpFillVelocity_Stage3_mms;")
    a("            x_ref[3] := 1650.0;")
    a("        ELSE")
    a("            (* Step 4: Final micro-cushion approach prior to V/P switchover *)")
    a("            x_ref[1] := rSpVPCushionPosThreshold_mm;")
    a("            x_ref[2] := rSpFillVelocity_Stage4_mms;")
    a("            x_ref[3] := 1250.0;")
    a("        END_IF;")
    a("        x_ref[4] := rSpVPCavityPressThreshold_bar;")
    a("    ELSIF (iInjectionSubState = 5) THEN")
    a("        (* Sub-State 5: V/P Switchover Instantaneous Cushion Transition *)")
    a("        x_ref[1] := rSpTargetCushion_mm;")
    a("        x_ref[2] := 0.0;")
    a("        x_ref[3] := rSpHoldPress_Stage1_bar;")
    a("        x_ref[4] := rSpVPCavityPressThreshold_bar;")
    a("    ELSIF (iInjectionSubState = 6) THEN")
    a("        (* Sub-State 6: Multi-Stage Holding Pressure Profiling *)")
    a("        x_ref[1] := rSpTargetCushion_mm;")
    a("        x_ref[2] := 0.0;")
    a("        IF iHoldActiveStage = 1 THEN")
    a("            x_ref[3] := rSpHoldPress_Stage1_bar;")
    a("            x_ref[4] := 750.0;")
    a("        ELSIF iHoldActiveStage = 2 THEN")
    a("            x_ref[3] := rSpHoldPress_Stage2_bar;")
    a("            x_ref[4] := 620.0;")
    a("        ELSIF iHoldActiveStage = 3 THEN")
    a("            x_ref[3] := rSpHoldPress_Stage3_bar;")
    a("            x_ref[4] := 480.0;")
    a("        ELSE")
    a("            x_ref[3] := rSpHoldPress_Stage4_bar;")
    a("            x_ref[4] := 320.0;")
    a("        END_IF;")
    a("    ELSIF (iInjectionSubState = 9) THEN")
    a("        (* Sub-State 9: Electric Screw Recovery / Metering Plasticizing *)")
    a("        x_ref[1] := rSpMeteringStroke_mm;")
    a("        x_ref[2] := -18.0; (* Retracting screw velocity [mm/s] *)")
    a("        x_ref[3] := 25.0;")
    a("        x_ref[5] := rSpBackpressure_bar; (* 110 bar backpressure regulation *)")
    a("    ELSIF (iInjectionSubState = 10) THEN")
    a("        (* Sub-State 10: Melt Suck-Back / Decompression *)")
    a("        x_ref[1] := rSpMeteringStroke_mm + rSpSuckBackStroke_mm;")
    a("        x_ref[2] := -25.0;")
    a("        x_ref[3] := 5.0;")
    a("        x_ref[5] := 10.0;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    a("(* Step 3.2: Receding-Horizon Control Sequence Shift (Warm-Start) *)")
    for k in range(0, 7):
        for j in range(1, 7):
            a(f"U_seq[{k},{j}] := U_seq[{k+1},{j}];")
    for j in range(1, 7):
        a(f"U_seq[7,{j}] := U_seq[6,{j}];")
    a("")

    a("(* Step 3.3: Unrolled Receding-Horizon MPC Optimization via Projected Gradient Descent (PGD) *)")
    a("(* Explicit Unrolled PGD Iteration across N=8 Horizon Steps *)")
    a("(* Sub-Step 3.3.1: Forward State Trajectory Propagation across N=8 Horizon Steps *)")
    for i in range(1, 9):
        a(f"x_pred_mpc[0,{i}] := x_est[{i}];")
    a("")

    for k in range(0, 8):
        a(f"(* Horizon Step k={k} -> k={k+1} State Evolution *)")
        for i in range(1, 9):
            terms_A = " + ".join([f"(A_mat[{i},{j}] * x_pred_mpc[{k},{j}])" for j in range(1, 9)])
            terms_B = " + ".join([f"(B_mat[{i},{m}] * U_seq[{k},{m}])" for m in range(1, 7)])
            a(f"x_pred_mpc[{k+1},{i}] := {terms_A} + {terms_B};")
        a("")

    a("(* Sub-Step 3.3.2: Unrolled Gradient Evaluation & Backward Cost Sensitivity *)")
    for k in range(0, 8):
        a(f"(* Cost Gradient at Horizon Step k={k} *)")
        for m in range(1, 7):
            if k < 7:
                grad_terms = " + ".join([f"(B_mat[{i},{m}] * Q_diag[{i}] * (x_pred_mpc[{k+1},{i}] - x_ref[{i}]))" for i in range(1, 9)])
                a(f"grad_U[{k},{m}] := (R_diag[{m}] * U_seq[{k},{m}]) + {grad_terms};")
            else:
                grad_terms = " + ".join([f"(B_mat[{i},{m}] * P_diag[{i}] * (x_pred_mpc[{k+1},{i}] - x_ref[{i}]))" for i in range(1, 9)])
                a(f"grad_U[{k},{m}] := (R_diag[{m}] * U_seq[{k},{m}]) + {grad_terms};")
        a("")

    a("(* Sub-Step 3.3.3: Gradient Descent Update with Box & Slew Projection *)")
    for k in range(0, 8):
        for m in range(1, 7):
            a(f"U_seq[{k},{m}] := U_seq[{k},{m}] - (rPGD_StepSize * grad_U[{k},{m}]);")
            a(f"U_seq[{k},{m}] := MAX(u_min[{m}], MIN(u_max[{m}], U_seq[{k},{m}]));")
            if k == 0:
                a(f"U_seq[0,{m}] := MAX(u_cmd[{m}] - du_max[{m}], MIN(u_cmd[{m}] + du_max[{m}], U_seq[0,{m}]));")
            else:
                a(f"U_seq[{k},{m}] := MAX(U_seq[{k-1},{m}] - du_max[{m}], MIN(U_seq[{k-1},{m}] + du_max[{m}], U_seq[{k},{m}]));")
        a("")

    a("(* Step 3.4: Extract MPC Actuator Output Commands from Horizon Step 0 *)")
    for m in range(1, 7):
        a(f"u_cmd[{m}] := U_seq[0,{m}];")
    a("")

    a("(* Map MPC Output Vector to Physical Actuator Setpoints *)")
    a("rCmdInjServoVelocity_mms      := u_cmd[1];")
    a("rCmdInjServoPressure_bar      := u_cmd[2] * 21.0; (* Scaled to 0..2,100 bar *)")
    a("rCmdInjServoTorque_pct        := MAX(10.0, MIN(100.0, u_cmd[1] * 1.1));")
    a("rCmdScrewPlasticizeSpeed_rpm  := u_cmd[3];")
    a("rCmdProportionalBackpress_bar := u_cmd[4];")
    a("rCmdPlatenLevelingTilt_pct    := u_cmd[5];")
    a("")

    a("(* Step 3.5: 32-Zone Hot Runner Manifold PID Temperature Regulation with Dewetting Soft-Start *)")
    for z in range(1, 33):
        a(f"(* --- Hot Runner Zone {z:02d} Thermal Loop --- *)")
        a(f"IF bHR_TC_Break_{z:02d} THEN")
        a(f"    (* Primary thermocouple failed - Switchover to redundant secondary *)")
        a(f"    bHR_TC_Active_Sec_{z:02d} := TRUE;")
        a(f"    rHR_ActiveTemp_{z:02d}_degC := rHR_Temp_Sec_{z:02d}_degC;")
        a(f"ELSE")
        a(f"    bHR_TC_Active_Sec_{z:02d} := FALSE;")
        a(f"    rHR_ActiveTemp_{z:02d}_degC := rHR_Temp_Pri_{z:02d}_degC;")
        a(f"END_IF;")
        a("")
        a(f"(* Dewetting Soft-Start Moisture Bakeout Phase *)")
        a(f"IF NOT bHR_SoftStartDone_{z:02d} THEN")
        a(f"    IF rHR_SoftStartRamp_{z:02d}_degC < rHR_SoftStartBakeTemp_degC THEN")
        a(f"        rHR_SoftStartRamp_{z:02d}_degC := rHR_SoftStartRamp_{z:02d}_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);")
        a(f"    ELSE")
        a(f"        rHR_SoftStartRamp_{z:02d}_degC := rHR_SoftStartBakeTemp_degC;")
        a(f"        IF rHR_ActiveTemp_{z:02d}_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN")
        a(f"            bHR_SoftStartDone_{z:02d} := TRUE;")
        a(f"        END_IF;")
        a(f"    END_IF;")
        a(f"    rHR_Error_{z:02d}_degC := rHR_SoftStartRamp_{z:02d}_degC - rHR_ActiveTemp_{z:02d}_degC;")
        a(f"ELSE")
        a(f"    rHR_Error_{z:02d}_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_{z:02d}_degC;")
        a(f"END_IF;")
        a("")
        a(f"(* Anti-Windup Integral Accumulation *)")
        a(f"rHR_Integral_{z:02d} := rHR_Integral_{z:02d} + (rHR_Pid_Ki * rHR_Error_{z:02d}_degC * rCycleTime_s);")
        a(f"rHR_Integral_{z:02d} := MAX(-20.0, MIN(100.0, rHR_Integral_{z:02d}));")
        a("")
        a(f"(* Derivative on Measurement *)")
        a(f"rHR_Derivative_{z:02d} := -rHR_Pid_Kd * ((rHR_ActiveTemp_{z:02d}_degC - rHR_PrevTemp_{z:02d}_degC) / MAX(0.0001, rCycleTime_s));")
        a(f"rHR_PrevTemp_{z:02d}_degC := rHR_ActiveTemp_{z:02d}_degC;")
        a("")
        a(f"(* Total PID Output with Injection Volume Feedforward Compensation *)")
        a(f"rCmdHR_PWM_Duty_{z:02d}_pct := (rHR_Pid_Kp * rHR_Error_{z:02d}_degC) + rHR_Integral_{z:02d} + rHR_Derivative_{z:02d};")
        a(f"IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN")
        a(f"    rCmdHR_PWM_Duty_{z:02d}_pct := rCmdHR_PWM_Duty_{z:02d}_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);")
        a(f"END_IF;")
        a(f"rCmdHR_PWM_Duty_{z:02d}_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_{z:02d}_pct));")
        a("")

    a("(* Step 3.6: 32-Zone Sequential Valve Gating (SVG) & 96-Cavity Peak Pressure Equalization *)")
    a("(* Mapping 96 Cavities into 32 Valve Gate Zones (3 Cavities per Zone) *)")
    for z in range(1, 33):
        c1 = (z - 1) * 3 + 1
        c2 = (z - 1) * 3 + 2
        c3 = (z - 1) * 3 + 3
        a(f"rSVG_ZonePeakPress[{z}] := (rCavPressPeak[{c1}] + rCavPressPeak[{c2}] + rCavPressPeak[{c3}]) / 3.0;")
    a("")

    a("(* Valve Gate Solenoid Firing Control during Shot Cycle *)")
    for z in range(1, 33):
        a(f"IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN")
        a(f"    rSVG_ZoneActualDelay_s[{z}] := MAX(0.0, rSVG_ZoneTargetDelay_s[{z}] + rSVG_ZoneTrimDelay_s[{z}]);")
        a(f"    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[{z}] THEN")
        a(f"        bCmdValveGateOpen_{z:02d} := TRUE;")
        a(f"        bSVG_ZoneOpened[{z}] := TRUE;")
        a(f"    ELSE")
        a(f"        bCmdValveGateOpen_{z:02d} := FALSE;")
        a(f"        bSVG_ZoneOpened[{z}] := FALSE;")
        a(f"    END_IF;")
        a(f"ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN")
        a(f"    (* Keep open during V/P transfer *)")
        a(f"    bCmdValveGateOpen_{z:02d} := TRUE;")
        a(f"ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN")
        a(f"    (* Keep open during packing and holding *)")
        a(f"    bCmdValveGateOpen_{z:02d} := TRUE;")
        a(f"ELSE")
        a(f"    (* SubState 7 onward: Close all valve gates to seal cavities *)")
        a(f"    bCmdValveGateOpen_{z:02d} := FALSE;")
        a(f"    bSVG_ZoneOpened[{z}] := FALSE;")
        a(f"END_IF;")
        a("")

    a("(* Step 3.7: 5-Zone Extruder Barrel PID Temperature Regulation *)")
    for b in range(1, 6):
        a(f"rBarrel_ActiveTemp_Z{b}_degC := rBarrelTemp_Z{b}_degC;")
        a(f"rBarrel_Error_Z{b}_degC := rSpBarrel_GlobalTargetTemp_degC - rBarrel_ActiveTemp_Z{b}_degC;")
        a(f"rBarrel_Integral_Z{b} := rBarrel_Integral_Z{b} + (rBarrel_Pid_Ki * rBarrel_Error_Z{b}_degC * rCycleTime_s);")
        a(f"rBarrel_Integral_Z{b} := MAX(-15.0, MIN(100.0, rBarrel_Integral_Z{b}));")
        a(f"rCmdBarrel_PWM_Duty_Z{b}_pct := (rBarrel_Pid_Kp * rBarrel_Error_Z{b}_degC) + rBarrel_Integral_Z{b};")
        a(f"rCmdBarrel_PWM_Duty_Z{b}_pct := MAX(0.0, MIN(100.0, rCmdBarrel_PWM_Duty_Z{b}_pct));")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part3()
    print(f"Part 3 generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
