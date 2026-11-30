# -*- coding: utf-8 -*-
"""
p4_mpc_diebolt.py — Phase 3: Receding-Horizon MPC (N=8 Unrolled PGD + Slew Limits)
& Explicit 64-Zone Automatic Die Bolt Cross-Direction (CD) Thermal Lip Controller.
"""

def generate_p4_mpc_diebolt() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) & 64-BOLT AUTOMATIC DIE LIP CONTROL === *)")
    a("(* ============================================================================================================ *)")
    a("(* 3.1: Receding-Horizon MPC Optimization over N=8 Steps with Unrolled PGD *)")
    a("IF (ePackML_State = 6) AND bAutoMpcEnable AND (NOT bSafetyTripActive) THEN")
    a("    (* Warm-start horizon control moves from previous shifted sequence *)")
    for k in range(1, 8):
        for i in range(1, 9):
            a(f"    rMpcU_H{k}_I{i} := rMpcU_H{k+1}_I{i};")
    for i in range(1, 9):
        a(f"    rMpcU_H8_I{i} := 0.5 * rMpcU_H7_I{i};")
    a("")

    a("    (* Unrolled PGD Optimization: Forward N=8 State Rollout, Adjoint Gradient & Box Projection *)")
    a("    (* Horizon Step k=1 propagation from current estimated state arX_State *)")
    for i in range(1, 9):
        a_terms = "+".join([f"(rA_{i}_{j}*arX_State[{j}])" for j in range(1, 9)])
        b_terms = "+".join([f"(rB_{i}_{j}*rMpcU_H1_I{j})" for j in range(1, 9)])
        a(f"    rMpcX_H1_S{i} := {a_terms}+{b_terms};")
    for k in range(2, 9):
        a(f"    (* Horizon Step k={k} propagation *)")
        for i in range(1, 9):
            a_terms = "+".join([f"(rA_{i}_{j}*rMpcX_H{k-1}_S{j})" for j in range(1, 9)])
            b_terms = "+".join([f"(rB_{i}_{j}*rMpcU_H{k}_I{j})" for j in range(1, 9)])
            a(f"    rMpcX_H{k}_S{i} := {a_terms}+{b_terms};")

    a("    (* Unrolled Sensitivity Gradient dJ/du and Projected Gradient Step for Horizon Steps k=1..8 *)")
    for k in range(1, 9):
        q_vec = [f"rP_Term_{s}" if k == 8 else f"rQ_Diag_{s}" for s in range(1, 9)]
        for u_idx in range(1, 9):
            sens_terms = "+".join([f"({q_vec[s-1]}*rMpcX_H{k}_S{s}*rB_{s}_{u_idx})" for s in range(1, 9)])
            a(f"    rMpcGrad_H{k}_I{u_idx} := 2.0*((rR_Diag_{u_idx}*rMpcU_H{k}_I{u_idx})+{sens_terms});")
            a(f"    rMpcU_H{k}_I{u_idx} := rMpcU_H{k}_I{u_idx}-(rMpcStepAlpha*rMpcGrad_H{k}_I{u_idx});")

    a("    (* Box Constraints on Horizon Control Moves *)")
    u_limits = [
        (1, -120.0, 120.0),
        (2, -18.0, 18.0),
        (3, -35.0, 35.0),
        (4, -15.0, 15.0),
        (5, -20.0, 20.0),
        (6, -25.0, 25.0),
        (7, -12.0, 12.0),
        (8, -6.0, 6.0),
    ]
    for k in range(1, 9):
        for u_idx, u_lo, u_hi in u_limits:
            a(f"    IF rMpcU_H{k}_I{u_idx} > {u_hi:.1f} THEN rMpcU_H{k}_I{u_idx} := {u_hi:.1f}; ELSIF rMpcU_H{k}_I{u_idx} < {u_lo:.1f} THEN rMpcU_H{k}_I{u_idx} := {u_lo:.1f}; END_IF;")
    a("")

    a("    (* Evaluate Quadratic Receding-Horizon Objective Cost J *)")
    a("    rMpcObjectiveCost_J := 0.0;")
    for k in range(1, 8):
        x_cost = "+".join([f"(rQ_Diag_{s}*rMpcX_H{k}_S{s}*rMpcX_H{k}_S{s})" for s in range(1, 9)])
        u_cost = "+".join([f"(rR_Diag_{u}*rMpcU_H{k}_I{u}*rMpcU_H{k}_I{u})" for u in range(1, 9)])
        a(f"    rMpcObjectiveCost_J := rMpcObjectiveCost_J+{x_cost}+{u_cost};")
    term_cost = "+".join([f"(rP_Term_{s}*rMpcX_H8_S{s}*rMpcX_H8_S{s})" for s in range(1, 9)])
    u8_cost = "+".join([f"(rR_Diag_{u}*rMpcU_H8_I{u}*rMpcU_H8_I{u})" for u in range(1, 9)])
    a(f"    rMpcObjectiveCost_J := rMpcObjectiveCost_J+{term_cost}+{u8_cost};")
    a("")

    a("    (* Apply Slew-Rate Limiting to First-Step MPC Move u[0] *)")
    slew_rates = [
        (1, 1.50, "Mass flow slew [kg/h/scan]"),
        (2, 0.25, "EVOH gear pump slew [rpm/scan]"),
        (3, 0.40, "Chill roll speed slew [m/min/scan]"),
        (4, 0.20, "Die bolt bias slew [%/scan]"),
        (5, 0.60, "Vacuum blower slew [%/scan]"),
        (6, 0.50, "Chill water valve slew [%/scan]"),
        (7, 0.30, "Heater cascade slew [%/scan]"),
        (8, 0.15, "Pinning voltage slew [kV/scan]"),
    ]
    for u_idx, sr, sdesc in slew_rates:
        a(f"    IF (rMpcU_H1_I{u_idx} - arU_PrevApplied[{u_idx}]) > {sr:.3f} THEN")
        a(f"        arU_Control[{u_idx}] := arU_PrevApplied[{u_idx}] + {sr:.3f}; (* Slew+ {sdesc} *)")
        a(f"    ELSIF (rMpcU_H1_I{u_idx} - arU_PrevApplied[{u_idx}]) < -{sr:.3f} THEN")
        a(f"        arU_Control[{u_idx}] := arU_PrevApplied[{u_idx}] - {sr:.3f}; (* Slew- {sdesc} *)")
        a(f"    ELSE")
        a(f"        arU_Control[{u_idx}] := rMpcU_H1_I{u_idx};")
        a(f"    END_IF;")
        a(f"    arU_PrevApplied[{u_idx}] := arU_Control[{u_idx}];")
    a("ELSE")
    a("    (* Smooth bumpless decay of MPC trims when outside automatic EXECUTE *)")
    for u_idx in range(1, 9):
        a(f"    arU_Control[{u_idx}] := 0.92 * arU_PrevApplied[{u_idx}];")
        a(f"    arU_PrevApplied[{u_idx}] := arU_Control[{u_idx}];")
    a("    rMpcObjectiveCost_J := 0.0;")
    a("END_IF;")
    a("")

    a("(* 3.2: 7-Extruder Gear-Pump Metering & Screw Inlet-Pressure Cascade Mapping *)")
    ext_map = [
        ("A", 14.5, 210.0, 0.12, 0.008),
        ("B", 11.0, 195.0, 0.14, 0.010),
        ("C", 13.8, 240.0, 0.11, 0.007),
        ("D", 12.2, 235.0, 0.15, 0.011),
        ("E", 13.8, 240.0, 0.11, 0.007),
        ("F", 11.0, 195.0, 0.14, 0.010),
        ("G", 14.2, 215.0, 0.12, 0.008),
    ]
    a("IF (ePackML_State = 6) OR (ePackML_State = 3) OR (ePackML_State = 10) OR (ePackML_State = 11) OR (ePackML_State = 12) THEN")
    for code, pump_gain, p_sp, kp_p, ki_p in ext_map:
        a(f"    (* Extruder {code} Gear Pump & Screw Suction Pressure Cascade *)")
        if code == "D":
            a(f"    rCmdExt{code}_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExt{code}_TargetShare_pct / 100.0) / {pump_gain:.2f} + arU_Control[2]) * (rRampFactor_pct / 100.0);")
        else:
            a(f"    rCmdExt{code}_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExt{code}_TargetShare_pct / 100.0) / {pump_gain:.2f}) * (rRampFactor_pct / 100.0);")
        a(f"    IF rCmdExt{code}_GearPump_rpm < 0.0 THEN rCmdExt{code}_GearPump_rpm := 0.0; ELSIF rCmdExt{code}_GearPump_rpm > 95.0 THEN rCmdExt{code}_GearPump_rpm := 95.0; END_IF;")
        a(f"    rExt{code}_PressErrInt := rExt{code}_PressErrInt + (({p_sp:.1f} - rExt{code}_MeltPress1_bar) * rDt_s);")
        a(f"    IF rExt{code}_PressErrInt > 120.0 THEN rExt{code}_PressErrInt := 120.0; ELSIF rExt{code}_PressErrInt < -120.0 THEN rExt{code}_PressErrInt := -120.0; END_IF;")
        a(f"    rCmdExt{code}_Screw_rpm := (rCmdExt{code}_GearPump_rpm * 1.48) + ({kp_p:.3f} * ({p_sp:.1f} - rExt{code}_MeltPress1_bar)) + ({ki_p:.4f} * rExt{code}_PressErrInt);")
        a(f"    IF rCmdExt{code}_Screw_rpm < 0.0 THEN rCmdExt{code}_Screw_rpm := 0.0; ELSIF rCmdExt{code}_Screw_rpm > 140.0 THEN rCmdExt{code}_Screw_rpm := 140.0; END_IF;")
    a("    (* Primary Chill Roll, Multi-Chamber Vacuum Box & Electrostatic Edge Pinning Commands *)")
    a("    rCmdChillRollSpeed_mpm := (rTargetLineSpeed_mpm + arU_Control[3]) * (rRampFactor_pct / 100.0);")
    a("    IF rCmdChillRollSpeed_mpm < 0.0 THEN rCmdChillRollSpeed_mpm := 0.0; ELSIF rCmdChillRollSpeed_mpm > 450.0 THEN rCmdChillRollSpeed_mpm := 450.0; END_IF;")
    a("    rCmdVacBlowerSpeed_pct := (64.0 + arU_Control[5]) * (rRampFactor_pct / 100.0);")
    a("    IF rCmdVacBlowerSpeed_pct < 0.0 THEN rCmdVacBlowerSpeed_pct := 0.0; ELSIF rCmdVacBlowerSpeed_pct > 100.0 THEN rCmdVacBlowerSpeed_pct := 100.0; END_IF;")
    a("    rCmdVacBleedValve_pct := 15.0 - (0.4 * arU_Control[5]);")
    a("    IF rCmdVacBleedValve_pct < 0.0 THEN rCmdVacBleedValve_pct := 0.0; ELSIF rCmdVacBleedValve_pct > 100.0 THEN rCmdVacBleedValve_pct := 100.0; END_IF;")
    a("    rCmdChillWaterValve_pct := 45.0 + arU_Control[6];")
    a("    IF rCmdChillWaterValve_pct < 5.0 THEN rCmdChillWaterValve_pct := 5.0; ELSIF rCmdChillWaterValve_pct > 100.0 THEN rCmdChillWaterValve_pct := 100.0; END_IF;")
    a("    IF bHvPinEnableOut THEN")
    a("        rCmdPinVoltLeft_kV := 16.5 + arU_Control[8];")
    a("        rCmdPinVoltRight_kV := 16.5 + arU_Control[8];")
    a("        IF rCmdPinVoltLeft_kV < 0.0 THEN rCmdPinVoltLeft_kV := 0.0; ELSIF rCmdPinVoltLeft_kV > 28.5 THEN rCmdPinVoltLeft_kV := 28.5; END_IF;")
    a("        IF rCmdPinVoltRight_kV < 0.0 THEN rCmdPinVoltRight_kV := 0.0; ELSIF rCmdPinVoltRight_kV > 28.5 THEN rCmdPinVoltRight_kV := 28.5; END_IF;")
    a("    ELSE")
    a("        rCmdPinVoltLeft_kV := 0.0;")
    a("        rCmdPinVoltRight_kV := 0.0;")
    a("    END_IF;")
    a("ELSE")
    for code, _, _, _, _ in ext_map:
        a(f"    rCmdExt{code}_GearPump_rpm := 0.0;")
        a(f"    rCmdExt{code}_Screw_rpm := 0.0;")
        a(f"    rExt{code}_PressErrInt := 0.0;")
    a("    rCmdChillRollSpeed_mpm := 0.0;")
    a("    rCmdVacBlowerSpeed_pct := 0.0;")
    a("    rCmdVacBleedValve_pct := 100.0;")
    a("    rCmdChillWaterValve_pct := 25.0;")
    a("    rCmdPinVoltLeft_kV := 0.0;")
    a("    rCmdPinVoltRight_kV := 0.0;")
    a("END_IF;")
    a("")

    a("(* ============================================================================================================ *)")
    a("(* 3.3: 64-BOLT CROSS-DIRECTION (CD) AUTOMATIC DIE LIP THERMAL EXPANSION CONTROLLER (BOLTS 01..64) *)")
    a("(* ============================================================================================================ *)")
    a("rTmpSum := 0.0;")
    a("rCdProfileMaxErr_um := 0.0;")
    a("FOR iIdx := 1 TO 64 DO")
    a("    rTmpSum := rTmpSum + arCdGaugeLane_um[iIdx];")
    a("    IF ABS(arCdGaugeLane_um[iIdx] - rTargetThickness_um) > rCdProfileMaxErr_um THEN")
    a("        rCdProfileMaxErr_um := ABS(arCdGaugeLane_um[iIdx] - rTargetThickness_um);")
    a("    END_IF;")
    a("END_FOR;")
    a("rCdProfileMean_um := rTmpSum / 64.0;")
    a("rTmpVar := 0.0;")
    a("FOR iIdx := 1 TO 64 DO")
    a("    rTmpVar := rTmpVar + ((arCdGaugeLane_um[iIdx] - rCdProfileMean_um) * (arCdGaugeLane_um[iIdx] - rCdProfileMean_um));")
    a("END_FOR;")
    a("rTmpStd := SQRT(rTmpVar / 63.0);")
    a("IF rCdProfileMean_um > 1.0 THEN")
    a("    rCdProfile2Sigma_pct := (2.0 * rTmpStd / rCdProfileMean_um) * 100.0;")
    a("ELSE")
    a("    rCdProfile2Sigma_pct := 0.0;")
    a("END_IF;")
    a("")
    a("(* Step 3.3.2: Explicit Unrolled 64-Bolt Spatial Decoupling, Anti-Windup PID & Thermal State Estimation *)")
    a("nBoltFaultCount := 0;")
    a("IF (ePackML_State = 6) AND bAutoDieBoltEnable AND (NOT bSafetyTripActive) THEN")
    a("    rTmpSum := 0.0;")
    for b in range(1, 65):
        edge_gain = "0.72" if (b <= 4 or b >= 61) else "1.00"
        m2 = b - 2 if b >= 3 else 1
        m1 = b - 1 if b >= 2 else 1
        p1 = b + 1 if b <= 63 else 64
        p2 = b + 2 if b <= 62 else 64
        a(f"    (* Bolt {b:02d} (Pitch {(b-1)*43.75:6.2f} [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)")
        a(f"    rTmpLaneErr := (arCdGaugeLane_um[{b}] - rCdProfileMean_um) * {edge_gain};")
        a(f"    arBoltErr_um[{b}] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[{m1}]-rCdProfileMean_um)+(arCdGaugeLane_um[{p1}]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[{m2}]-rCdProfileMean_um)+(arCdGaugeLane_um[{p2}]-rCdProfileMean_um)));")
        a(f"    IF ABS(arBoltErr_um[{b}]) < rBoltDeadband_um THEN arBoltErr_um[{b}] := 0.0; END_IF;")
        a(f"    abBoltFault[{b}] := ((arCmdDieBoltDuty_pct[{b}] > 25.0) AND (arDieBoltCurrentFb_A[{b}] < 0.15)) OR (arDieBoltCurrentFb_A[{b}] > 6.50) OR (arDieBoltTempFb_C[{b}] > 315.0);")
        a(f"    IF NOT abBoltFault[{b}] THEN")
        a(f"        arBoltIntegral[{b}] := arBoltIntegral[{b}] + (rBoltKi * arBoltErr_um[{b}] * rDt_s);")
        a(f"        IF arBoltIntegral[{b}] > 35.0 THEN arBoltIntegral[{b}] := 35.0; ELSIF arBoltIntegral[{b}] < -35.0 THEN arBoltIntegral[{b}] := -35.0; END_IF;")
        a(f"        arBoltRawDuty_pct[{b}] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[{b}]) + arBoltIntegral[{b}] + (rBoltKd * (arBoltErr_um[{b}] - arBoltPrevErr_um[{b}]) / rDt_s);")
        a(f"    ELSE")
        a(f"        arBoltRawDuty_pct[{b}] := 0.0;")
        a(f"        nBoltFaultCount := nBoltFaultCount + 1;")
        a(f"    END_IF;")
        a(f"    arBoltPrevErr_um[{b}] := arBoltErr_um[{b}];")
        a(f"    IF arBoltRawDuty_pct[{b}] > 100.0 THEN arBoltRawDuty_pct[{b}] := 100.0; ELSIF arBoltRawDuty_pct[{b}] < 0.0 THEN arBoltRawDuty_pct[{b}] := 0.0; END_IF;")
        a(f"    arBoltThermalState_C[{b}] := arBoltThermalState_C[{b}] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[{b}]))-arBoltThermalState_C[{b}]);")
        a(f"    arEstDieBoltGap_um[{b}] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[{b}] - rDieBodyMeanTemp_C) * 2.45);")
        a(f"    IF arEstDieBoltGap_um[{b}] < 80.0 THEN arEstDieBoltGap_um[{b}] := 80.0; ELSIF arEstDieBoltGap_um[{b}] > 650.0 THEN arEstDieBoltGap_um[{b}] := 650.0; END_IF;")
        a(f"    rTmpSum := rTmpSum + arBoltRawDuty_pct[{b}];")
    a("")
    a("    (* Step 3.3.3: Zero-Mean Power Balancing to Prevent Net Die-Lip Thermal Drift *)")
    a("    rDieBoltMeanDuty_pct := rTmpSum / 64.0;")
    a("    rTmpMeanShift := rBoltBiasBase_pct - rDieBoltMeanDuty_pct;")
    a("    FOR iIdx := 1 TO 64 DO")
    a("        IF NOT abBoltFault[iIdx] THEN")
    a("            arCmdDieBoltDuty_pct[iIdx] := arBoltRawDuty_pct[iIdx] + rTmpMeanShift;")
    a("            IF arCmdDieBoltDuty_pct[iIdx] > 100.0 THEN arCmdDieBoltDuty_pct[iIdx] := 100.0; ELSIF arCmdDieBoltDuty_pct[iIdx] < 0.0 THEN arCmdDieBoltDuty_pct[iIdx] := 0.0; END_IF;")
    a("        ELSE")
    a("            arCmdDieBoltDuty_pct[iIdx] := 0.0;")
    a("        END_IF;")
    a("    END_FOR;")
    a("ELSE")
    a("    rDieBoltMeanDuty_pct := rBoltBiasBase_pct;")
    a("    FOR iIdx := 1 TO 64 DO")
    a("        abBoltFault[iIdx] := (arDieBoltCurrentFb_A[iIdx] > 6.50) OR (arDieBoltTempFb_C[iIdx] > 315.0);")
    a("        IF abBoltFault[iIdx] THEN")
    a("            arCmdDieBoltDuty_pct[iIdx] := 0.0;")
    a("            nBoltFaultCount := nBoltFaultCount + 1;")
    a("        ELSE")
    a("            arCmdDieBoltDuty_pct[iIdx] := 25.0;")
    a("        END_IF;")
    a("        arBoltIntegral[iIdx] := 0.0;")
    a("        arBoltPrevErr_um[iIdx] := 0.0;")
    a("    END_FOR;")
    a("END_IF;")
    a("")

    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    txt = generate_p4_mpc_diebolt()
    print(f"p4_mpc_diebolt length: {len(txt):,} chars")
