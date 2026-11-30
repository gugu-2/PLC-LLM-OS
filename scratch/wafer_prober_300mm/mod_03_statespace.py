"""
mod_03_statespace.py
Generates PHASE 2: First-Principles Cyber-Physical 8x8 Discrete State-Space
Observer (completely unrolled A*x, B*u, Ew*w, C*x, D*u, L*innov) and
6-DOF Hexapod Stewart-Platform Inverse Kinematics + Silicon Thermal/Abbe Comp.
"""

def generate_phase2_statespace() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 2: FIRST-PRINCIPLES 8x8 DISCRETE STATE-SPACE ESTIMATION & KINEMATICS   *)")
    a("(*          x[k+1] = A*x[k] + B*u[k] + Ew*w[k], y_hat[k] = C*x[k] + D*u[k]    *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* --- 2.1 Assemble Voted Physical Measurement Vector y_meas[1..8] & Disturbances w[1..4] --- *)")
    a("arrY_Meas[1] := rVotedChuckCore_degC;                       (* y1: Core Temp [deg C] *)")
    a("arrY_Meas[2] := rChuckTempMid_degC;                         (* y2: Mid-Ring Temp [deg C] *)")
    a("arrY_Meas[3] := rVotedChuckEdge_degC;                       (* y3: Edge Guard Temp [deg C] *)")
    a("arrY_Meas[4] := (rVotedChuckCore_degC - rVotedChuckEdge_degC) * 4.2 + (rProbeCardTiltX_um * 0.35); (* y4: Thermal Bow Proxy [um] *)")
    a("arrY_Meas[5] := rTargetX_um - rHexEncX_um + rVisAlignErrX_um; (* y5: Hexapod X Err [um] *)")
    a("arrY_Meas[6] := rTargetY_um - rHexEncY_um + rVisAlignErrY_um; (* y6: Hexapod Y Err [um] *)")
    a("arrY_Meas[7] := rVotedHexZ_um - rTargetZ_um;                (* y7: Z Overdrive Defl [um] *)")
    a("arrY_Meas[8] := rVotedContactForce_N;                       (* y8: Piezo Contact Force [N] *)")
    a("")
    a("arrW_Dist[1] := rCoolantSupplyTemp_degC - 20.0;             (* w1: Coolant deviation [deg C] *)")
    a("arrW_Dist[2] := rAmbientCleanroom_degC - 21.0;              (* w2: Cleanroom ambient drift [deg C] *)")
    a("arrW_Dist[3] := rProbeCardTemp_degC - 25.0;                 (* w3: Probe card sink drift [deg C] *)")
    a("arrW_Dist[4] := (rVotedVacZ1_mbar + 850.0) * 0.001;         (* w4: Chuck vacuum thermal resistance [bar] *)")
    a("")

    state_names = [
        "x1: Chuck Core Thermal Core Temp [deg C]",
        "x2: Chuck Mid-Ring Radial Temp [deg C]",
        "x3: Chuck Outer Edge Guard Temp [deg C]",
        "x4: Thermo-Elastic Wafer Bow Deflection [um]",
        "x5: Hexapod X Micro-Stage Tracking Error [um]",
        "x6: Hexapod Y Micro-Stage Tracking Error [um]",
        "x7: Piezo Z-Overdrive Structural Compliance [um]",
        "x8: Probe-to-Pad Contact Force Dynamics [N]"
    ]

    a("(* --- 2.2 Explicit Unrolled State Propagation: x_pred = A*x_est + B*u_act + Ew*w_dist --- *)")
    for i in range(1, 9):
        a(f"(* State Row {i}: {state_names[i-1]} *)")
        a(f"arrX_Pred[{i}] :=")
        # A*x terms
        for j in range(1, 9):
            a(f"    (arrA[{i}, {j}] * arrX_Est[{j}]) +")
        # B*u terms
        for j in range(1, 7):
            a(f"    (arrB[{i}, {j}] * arrU_Act[{j}]) +")
        # Ew*w terms
        for j in range(1, 5):
            sep = ";" if j == 4 else " +"
            a(f"    (arrEw[{i}, {j}] * arrW_Dist[{j}]){sep}")
        a("")

    a("(* --- 2.3 Explicit Unrolled Output Measurement Prediction: y_hat = C*x_pred + D*u_act --- *)")
    for i in range(1, 9):
        a(f"(* Output Prediction Row {i} *)")
        a(f"arrY_Hat[{i}] :=")
        for j in range(1, 9):
            a(f"    (arrC[{i}, {j}] * arrX_Pred[{j}]) +")
        for j in range(1, 7):
            sep = ";" if j == 6 else " +"
            a(f"    (arrD[{i}, {j}] * arrU_Act[{j}]){sep}")
        a("")

    a("(* --- 2.4 Compute Observer Innovation Vector e_obs = y_meas - y_hat --- *)")
    for i in range(1, 9):
        a(f"arrInnov[{i}] := arrY_Meas[{i}] - arrY_Hat[{i}];")
    a("")

    a("(* --- 2.5 Explicit Unrolled Luenberger / Steady-State Kalman State Update: x_est = x_pred + L*innov --- *)")
    for i in range(1, 9):
        a(f"(* Corrected State Estimate Row {i}: {state_names[i-1]} *)")
        a(f"arrX_Est[{i}] := arrX_Pred[{i}] +")
        for j in range(1, 9):
            sep = ";" if j == 8 else " +"
            a(f"    (arrL_Obs[{i}, {j}] * arrInnov[{j}]){sep}")
        a("")

    a("(* --- 2.6 Physical Clamping & Wafer Bow State Export --- *)")
    a("IF arrX_Est[1] < -55.0 THEN arrX_Est[1] := -55.0; ELSIF arrX_Est[1] > 175.0 THEN arrX_Est[1] := 175.0; END_IF;")
    a("IF arrX_Est[2] < -55.0 THEN arrX_Est[2] := -55.0; ELSIF arrX_Est[2] > 175.0 THEN arrX_Est[2] := 175.0; END_IF;")
    a("IF arrX_Est[3] < -55.0 THEN arrX_Est[3] := -55.0; ELSIF arrX_Est[3] > 175.0 THEN arrX_Est[3] := 175.0; END_IF;")
    a("IF arrX_Est[4] < -150.0 THEN arrX_Est[4] := -150.0; ELSIF arrX_Est[4] > 150.0 THEN arrX_Est[4] := 150.0; END_IF;")
    a("IF arrX_Est[8] < -10.0 THEN arrX_Est[8] := -10.0; ELSIF arrX_Est[8] > 160.0 THEN arrX_Est[8] := 160.0; END_IF;")
    a("rEstWaferBow_um := arrX_Est[4];")
    a("")

    a("(* --- 2.7 Silicon Wafer CTE Thermal Expansion & Abbe Offset Compensation --- *)")
    a("(* Reference calibration temperature = 25.0 [deg C]. Compensates 300mm Si radial growth + Invar chuck Z-growth *)")
    a("rTmp1 := arrX_Est[1] - 25.0; (* Core delta T [K] *)")
    a("rTmp2 := (rTargetX_um * rSiCTE_ppmK * rTmp1) + (0.45e-6 * rTargetX_um * (arrX_Est[3] - 25.0));")
    a("rTmp3 := (rTargetY_um * rSiCTE_ppmK * rTmp1) + (0.45e-6 * rTargetY_um * (arrX_Est[3] - 25.0));")
    a("rThermalExpCorrX_um := -rTmp2;")
    a("rThermalExpCorrY_um := -rTmp3;")
    a("(* Chuck vertical Z-stack thermal expansion (1.8 [um/K] effective ceramic + Cu base) *)")
    a("rThermalExpCorrZ_um := -(1.82 * rTmp1) - (0.35 * (rEstWaferBow_um));")
    a("(* Abbe lateral offset compensation from interferometric pitch/roll [urad] * arm [um] *)")
    a("rAbbeCompX_um := -(rHexEncRy_urad * 1.0e-6) * rAbbeOffsetZ_um;")
    a("rAbbeCompY_um :=  (rHexEncRx_urad * 1.0e-6) * rAbbeOffsetZ_um;")
    a("")

    a("(* --- 2.8 6-DOF Hexapod Stewart-Platform SO(3) Rotation & Inverse Kinematics --- *)")
    a("(* Compute small-angle + full trigonometric SO(3) rotation matrix R = Rz(rz)*Ry(ry)*Rx(rx) *)")
    a("rTmp1 := rCmdHexRx_urad * 1.0e-6; (* Roll Rx [rad] *)")
    a("rTmp2 := rCmdHexRy_urad * 1.0e-6; (* Pitch Ry [rad] *)")
    a("rTmp3 := rCmdHexRz_urad * 1.0e-6; (* Yaw Rz [rad] *)")
    a("arrRotMat[1, 1] := COS(rTmp3) * COS(rTmp2);")
    a("arrRotMat[1, 2] := (COS(rTmp3) * SIN(rTmp2) * SIN(rTmp1)) - (SIN(rTmp3) * COS(rTmp1));")
    a("arrRotMat[1, 3] := (COS(rTmp3) * SIN(rTmp2) * COS(rTmp1)) + (SIN(rTmp3) * SIN(rTmp1));")
    a("arrRotMat[2, 1] := SIN(rTmp3) * COS(rTmp2);")
    a("arrRotMat[2, 2] := (SIN(rTmp3) * SIN(rTmp2) * SIN(rTmp1)) + (COS(rTmp3) * COS(rTmp1));")
    a("arrRotMat[2, 3] := (SIN(rTmp3) * SIN(rTmp2) * COS(rTmp1)) - (COS(rTmp3) * SIN(rTmp1));")
    a("arrRotMat[3, 1] := -SIN(rTmp2);")
    a("arrRotMat[3, 2] := COS(rTmp2) * SIN(rTmp1);")
    a("arrRotMat[3, 3] := COS(rTmp2) * COS(rTmp1);")
    a("")
    a("(* Unrolled Inverse Kinematics for Struts 1..6: L_i = || P_vec + R*p_i - b_i ||_2 [um] *)")
    for s in range(1, 7):
        a(f"(* Strut {s} Vector Calculation *)")
        a(f"rTmp4 := (rCmdHexPosX_um + (arrRotMat[1,1]*arrHexPlatPosX[{s}]) + (arrRotMat[1,2]*arrHexPlatPosY[{s}]) + (arrRotMat[1,3]*arrHexPlatPosZ[{s}])) - arrHexBasePosX[{s}];")
        a(f"rTmp5 := (rCmdHexPosY_um + (arrRotMat[2,1]*arrHexPlatPosX[{s}]) + (arrRotMat[2,2]*arrHexPlatPosY[{s}]) + (arrRotMat[2,3]*arrHexPlatPosZ[{s}])) - arrHexBasePosY[{s}];")
        a(f"rTmp6 := (rHexNomHeight_um + rCmdHexPosZ_um + (arrRotMat[3,1]*arrHexPlatPosX[{s}]) + (arrRotMat[3,2]*arrHexPlatPosY[{s}]) + (arrRotMat[3,3]*arrHexPlatPosZ[{s}])) - arrHexBasePosZ[{s}];")
        a(f"arrCmdStrutLen_um[{s}] := SQRT((rTmp4 * rTmp4) + (rTmp5 * rTmp5) + (rTmp6 * rTmp6));")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase2_statespace()
    print(f"mod_03_statespace.py length: {len(s):,} chars")
