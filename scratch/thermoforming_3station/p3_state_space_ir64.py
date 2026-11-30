"""
Module 3: Phase 2 - 8x8 Discrete Cyber-Physical State-Space Observer & 64-Zone IR Thermal Control
"""

def generate_p3() -> str:
    L = []
    L.append("(* ============================================================================ *)")
    L.append("(* PHASE 2: 8x8 DISCRETE STATE-SPACE OBSERVER & 64-ZONE IR THERMAL CONTROL      *)")
    L.append("(*   State Vector x:                                                            *)")
    L.append("(*     x[1]: Polymer Sheet Core Temp [deg C]   x[5]: Plug Assist Vel [mm/s]     *)")
    L.append("(*     x[2]: Polymer Sheet Surf Temp [deg C]   x[6]: Cavity Pressure [bar]      *)")
    L.append("(*     x[3]: Sheet Catenary Sag [mm]           x[7]: Toggle Clamp Force [kN]    *)")
    L.append("(*     x[4]: Plug Assist Position [mm]         x[8]: Trim Press Force [kN]      *)")
    L.append("(*   Control Vector u:                                                          *)")
    L.append("(*     u[1]: IR Master Power Trim [%]          u[4]: Vacuum Boost Valve [%]     *)")
    L.append("(*     u[2]: Plug Servo Vel Ref [mm/s]         u[5]: Toggle Clamp Cmd [kN]      *)")
    L.append("(*     u[3]: 6-bar Blow Air Valve [%]          u[6]: Trim Press Force Ref [kN]  *)")
    L.append("(* ============================================================================ *)")
    L.append("")
    L.append("IF NOT bInitialized THEN")
    L.append("    (* --- Discrete State Transition Matrix A (8x8, Ts = 2 ms) --- *)")
    A_mat = [
        [0.9965, 0.0032, -0.0004, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0048, 0.9910, -0.0011, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0018, 0.0024,  0.9850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000,  0.0000, 1.0000, 0.0020, 0.0000, 0.0000, 0.0000],
        [-0.0015, 0.0000, 0.0000, -0.0120, 0.9620, -0.0085, 0.0000, 0.0000],
        [0.0005, 0.0000, -0.0008, 0.0004, 0.0006, 0.9450, 0.0012, 0.0000],
        [0.0000, 0.0000,  0.0000, 0.0000, 0.0000, 0.0045, 0.9580, 0.0000],
        [-0.0020, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0008, 0.9350],
    ]
    for i in range(8):
        for j in range(8):
            L.append(f"    arSS_A[{i+1},{j+1}] := {A_mat[i][j]:.6f};")

    L.append("")
    L.append("    (* --- Discrete Input Matrix B (8x6, Ts = 2 ms) --- *)")
    B_mat = [
        [0.0185, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0420, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0012, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0010, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0380, -0.0025, 0.0015, 0.0000, 0.0000],
        [0.0000, 0.0002, 0.0540, -0.0310, 0.0008, 0.0000],
        [0.0000, 0.0000, 0.0010, 0.0000, 0.0420, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0650],
    ]
    for i in range(8):
        for j in range(6):
            L.append(f"    arSS_B[{i+1},{j+1}] := {B_mat[i][j]:.6f};")

    L.append("")
    L.append("    (* --- Output Observation Matrix C (8x8) & Direct Feedthrough D (8x6) --- *)")
    C_mat = [
        [0.9850, 0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0250, 0.9750, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000],
    ]
    for i in range(8):
        for j in range(8):
            L.append(f"    arSS_C[{i+1},{j+1}] := {C_mat[i][j]:.6f};")
    for i in range(8):
        for j in range(6):
            d_val = 0.0010 if (i == 5 and j == 2) else (0.0005 if (i == 6 and j == 4) else 0.0)
            L.append(f"    arSS_D[{i+1},{j+1}] := {d_val:.6f};")

    L.append("")
    L.append("    (* --- Luenberger Observer Innovation Gain Matrix L (8x8) --- *)")
    L_mat = [
        [0.2400, 0.0650, -0.0120, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0550, 0.3100, -0.0150, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0100, 0.0120,  0.3800, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000,  0.0000, 0.4200, 0.0250, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000,  0.0000, 0.0450, 0.3600, -0.0100, 0.0000, 0.0000],
        [0.0000, 0.0000,  0.0000, 0.0000, 0.0000, 0.4100, 0.0080, 0.0000],
        [0.0000, 0.0000,  0.0000, 0.0000, 0.0000, 0.0150, 0.3900, 0.0000],
        [0.0000, 0.0000,  0.0000, 0.0000, 0.0000, 0.0000, 0.0050, 0.3700],
    ]
    for i in range(8):
        for j in range(8):
            L.append(f"    arSS_L[{i+1},{j+1}] := {L_mat[i][j]:.6f};")

    L.append("")
    L.append("    (* --- MPC Quadratic Weight Matrices Q (8x8), R (6x6), P (8x8) --- *)")
    Q_diag = [18.0, 12.0, 8.5, 22.0, 4.5, 25.0, 16.0, 14.0]
    R_diag = [0.45, 0.25, 0.60, 0.55, 0.35, 0.40]
    P_diag = [42.0, 28.0, 19.0, 50.0, 10.5, 58.0, 38.0, 32.0]
    for i in range(8):
        for j in range(8):
            q_val = Q_diag[i] if i == j else (1.5 if (i == 0 and j == 1) or (i == 1 and j == 0) else 0.0)
            p_val = P_diag[i] if i == j else (3.0 if (i == 0 and j == 1) or (i == 1 and j == 0) else 0.0)
            L.append(f"    arMPC_Q[{i+1},{j+1}] := {q_val:.4f};")
            L.append(f"    arMPC_P[{i+1},{j+1}] := {p_val:.4f};")
    for i in range(6):
        for j in range(6):
            r_val = R_diag[i] if i == j else 0.0
            L.append(f"    arMPC_R[{i+1},{j+1}] := {r_val:.4f};")

    L.append("")
    L.append("    (* --- MPC Physical Box & Slew-Rate Constraints --- *)")
    u_min = [0.0, -1200.0, 0.0, 0.0, 0.0, 0.0]
    u_max = [100.0, 1200.0, 100.0, 100.0, 360.0, 140.0]
    du_max = [2.5, 85.0, 4.0, 4.0, 18.0, 12.0]
    for i in range(6):
        L.append(f"    arMPC_uMin[{i+1}] := {u_min[i]:.2f};")
        L.append(f"    arMPC_uMax[{i+1}] := {u_max[i]:.2f};")
        L.append(f"    arMPC_duMax[{i+1}] := {du_max[i]:.2f};")
        L.append(f"    arMPC_uPrev[{i+1}] := 0.0;")

    L.append("")
    L.append("    (* --- Initial State Vector x[0] & Pyrometer LPF Seeding --- *)")
    L.append("    arSS_x[1] := 25.0; arSS_x[2] := 25.0; arSS_x[3] := 0.0; arSS_x[4] := 0.0;")
    L.append("    arSS_x[5] := 0.0;  arSS_x[6] := 1.01; arSS_x[7] := 0.0; arSS_x[8] := 0.0;")
    L.append("    FOR iLoopIdx := 1 TO 64 DO")
    L.append("        arIR_ZoneFiltTemp_degC[iLoopIdx] := 25.0;")
    L.append("        arIR_ZoneErrInt_degCs[iLoopIdx] := 0.0;")
    L.append("        arIR_ZoneErrPrev_degC[iLoopIdx] := 0.0;")
    L.append("    END_FOR;")
    L.append("    bInitialized := TRUE;")
    L.append("END_IF;")
    L.append("")

    # Populate measurement vector y_meas and current input u
    L.append("(* --- Assemble Voted Measurement Vector y_meas[1..8] & Control Vector u[1..6] --- *)")
    L.append("arSS_y_meas[1] := rT4_Temp_Voted;")
    L.append("arSS_y_meas[2] := rOut_SheetMeanTemp_degC;")
    L.append("arSS_y_meas[3] := rIn_SheetSagLaser_mm;")
    L.append("arSS_y_meas[4] := rIn_PlugPos_mm;")
    L.append("arSS_y_meas[5] := rIn_PlugVel_mms;")
    L.append("arSS_y_meas[6] := rIn_CavityPressure_bar;")
    L.append("arSS_y_meas[7] := rT3_Clamp_Voted;")
    L.append("arSS_y_meas[8] := rT6_Trim_Voted;")
    L.append("")
    L.append("arSS_u[1] := arMPC_uPrev[1];")
    L.append("arSS_u[2] := arMPC_uPrev[2];")
    L.append("arSS_u[3] := arMPC_uPrev[3];")
    L.append("arSS_u[4] := arMPC_uPrev[4];")
    L.append("arSS_u[5] := arMPC_uPrev[5];")
    L.append("arSS_u[6] := arMPC_uPrev[6];")
    L.append("")

    # Explicit unrolled y_hat = C*x + D*u
    L.append("(* --- Explicit Unrolled Output Prediction: y_hat[k] = C*x[k] + D*u[k] --- *)")
    for i in range(1, 9):
        cx_terms = "+".join([f"arSS_C[{i},{j}]*arSS_x[{j}]" for j in range(1, 9)])
        du_terms = "+".join([f"arSS_D[{i},{j}]*arSS_u[{j}]" for j in range(1, 7)])
        L.append(f"arSS_y_hat[{i}]:={cx_terms}+{du_terms};")
    L.append("")

    # Innovation and norm
    L.append("(* --- Observer Innovation Vector & L2 Residual Norm --- *)")
    for i in range(1, 9):
        L.append(f"arSS_innov[{i}] := arSS_y_meas[{i}] - arSS_y_hat[{i}];")
    L.append("rSS_ObserverResidualNorm := SQRT((arSS_innov[1]*arSS_innov[1])+(arSS_innov[2]*arSS_innov[2])+(arSS_innov[3]*arSS_innov[3])+(arSS_innov[4]*arSS_innov[4])+(arSS_innov[5]*arSS_innov[5])+(arSS_innov[6]*arSS_innov[6])+(arSS_innov[7]*arSS_innov[7])+(arSS_innov[8]*arSS_innov[8]));")
    L.append("")

    # Explicit unrolled x_next = A*x + B*u + L*innov
    L.append("(* --- Explicit Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] + L*innov[k] --- *)")
    for i in range(1, 9):
        ax_terms = "+".join([f"arSS_A[{i},{j}]*arSS_x[{j}]" for j in range(1, 9)])
        bu_terms = "+".join([f"arSS_B[{i},{j}]*arSS_u[{j}]" for j in range(1, 7)])
        li_terms = "+".join([f"arSS_L[{i},{j}]*arSS_innov[{j}]" for j in range(1, 9)])
        L.append(f"arSS_x_next[{i}]:={ax_terms}+{bu_terms}+{li_terms};")
    L.append("")
    L.append("(* Commit Estimated State Vector with Physical Anti-Divergence Bounds *)")
    bounds = [
        (1, 10.0, 350.0), (2, 10.0, 350.0), (3, -5.0, 80.0), (4, -10.0, 220.0),
        (5, -1500.0, 1500.0), (6, 0.0, 8.5), (7, -10.0, 400.0), (8, -10.0, 200.0)
    ]
    for idx, lo, hi in bounds:
        L.append(f"IF arSS_x_next[{idx}] < {lo:.2f} THEN")
        L.append(f"    arSS_x[{idx}] := {lo:.2f};")
        L.append(f"ELSIF arSS_x_next[{idx}] > {hi:.2f} THEN")
        L.append(f"    arSS_x[{idx}] := {hi:.2f};")
        L.append(f"ELSE")
        L.append(f"    arSS_x[{idx}] := arSS_x_next[{idx}];")
        L.append(f"END_IF;")
    L.append("")

    # 64-Zone Ceramic IR Array Thermal Control (Unrolled 64 zones with 2D cross-coupling & line-speed FF)
    L.append("(* ============================================================================ *)")
    L.append("(* STATION 1: 64-ZONE CERAMIC INFRARED ARRAY CLOSED-LOOP THERMAL CONTROL        *)")
    L.append("(*   - 8x8 Matrix Spatial Mapping (8 Transverse Width x 8 Longitudinal Banks)   *)")
    L.append("(*   - Radiative Sheet Velocity Feedforward + Exhaust & Ambient Compensation    *)")
    L.append("(*   - Adjacent Zone Cross-Coupling Decoupling + Back-Calculation Anti-Windup   *)")
    L.append("(* ============================================================================ *)")
    L.append("rIR_MasterFF_pct := (rCmdSpeedRamp_cpm * 0.42) + (rSP_SheetThickness_mm * 14.5) - ((rIn_AmbientAirTemp_degC - 25.0) * 0.18) + (rIn_OvenExhaustFlow_m3h * 0.004);")
    L.append("IF rIR_MasterFF_pct < 0.0 THEN rIR_MasterFF_pct := 0.0; END_IF;")
    L.append("IF rIR_MasterFF_pct > 55.0 THEN rIR_MasterFF_pct := 55.0; END_IF;")
    L.append("")
    L.append("rOut_SheetMeanTemp_degC := 0.0;")
    L.append("rOut_IR_TotalPower_kW := 0.0;")
    L.append("")
    for z in range(1, 65):
        left_z = z - 1 if (z - 1) % 8 != 0 else z
        right_z = z + 1 if z % 8 != 0 else z
        edge_boost = 1.08 if ((z - 1) % 8 == 0 or z % 8 == 0) else 1.00
        L.append(f"(* IR Zone {z:02d} [deg C, %] *)")
        L.append(f"arIR_ZoneErr_degC[{z}]:=arIR_ZoneSetpoint_degC[{z}]-arIR_ZoneFiltTemp_degC[{z}];")
        L.append(f"IF ((iPackML_CurrState=6) OR (iPackML_CurrState=3) OR (iPackML_CurrState=4) OR (iPackML_CurrState=11)) AND NOT (abIR_ZonePyroFault[{z}] OR abIR_ZoneOpenFault[{z}] OR abIR_ZoneShortFault[{z}]) THEN")
        L.append(f"    arIR_ZoneErrInt_degCs[{z}]:=arIR_ZoneErrInt_degCs[{z}]+(arIR_ZoneErr_degC[{z}]*rDt_s);")
        L.append(f"    IF arIR_ZoneErrInt_degCs[{z}]>250.0 THEN arIR_ZoneErrInt_degCs[{z}]:=250.0; ELSIF arIR_ZoneErrInt_degCs[{z}]<-250.0 THEN arIR_ZoneErrInt_degCs[{z}]:=-250.0; END_IF;")
        L.append(f"    arIR_ZoneDutyRaw_pct[{z}]:=(rIR_MasterFF_pct*{edge_boost:.2f})+(1.85*arIR_ZoneErr_degC[{z}])+(0.24*arIR_ZoneErrInt_degCs[{z}])+(0.42*(arIR_ZoneErr_degC[{z}]-arIR_ZoneErrPrev_degC[{z}])/rDt_s)+(0.12*((arIR_ZoneFiltTemp_degC[{left_z}]+arIR_ZoneFiltTemp_degC[{right_z}])*0.5-arIR_ZoneFiltTemp_degC[{z}]))+(0.35*(arSS_u[1]-50.0));")
        L.append(f"    IF arIR_ZoneDutyRaw_pct[{z}]>100.0 THEN arOut_IR_HeaterDuty_pct[{z}]:=100.0; arIR_ZoneErrInt_degCs[{z}]:=arIR_ZoneErrInt_degCs[{z}]-((arIR_ZoneDutyRaw_pct[{z}]-100.0)*0.15*rDt_s);")
        L.append(f"    ELSIF arIR_ZoneDutyRaw_pct[{z}]<0.0 THEN arOut_IR_HeaterDuty_pct[{z}]:=0.0; arIR_ZoneErrInt_degCs[{z}]:=arIR_ZoneErrInt_degCs[{z}]-(arIR_ZoneDutyRaw_pct[{z}]*0.15*rDt_s);")
        L.append(f"    ELSE arOut_IR_HeaterDuty_pct[{z}]:=arIR_ZoneDutyRaw_pct[{z}]; END_IF;")
        L.append(f"ELSE")
        L.append(f"    arOut_IR_HeaterDuty_pct[{z}]:=0.0; arIR_ZoneErrInt_degCs[{z}]:=0.0;")
        L.append(f"END_IF;")
        L.append(f"arIR_ZoneErrPrev_degC[{z}]:=arIR_ZoneErr_degC[{z}]; rOut_SheetMeanTemp_degC:=rOut_SheetMeanTemp_degC+arIR_ZoneFiltTemp_degC[{z}]; rOut_IR_TotalPower_kW:=rOut_IR_TotalPower_kW+(arOut_IR_HeaterDuty_pct[{z}]*0.0085);")

    L.append("rOut_SheetMeanTemp_degC := rOut_SheetMeanTemp_degC / 64.0;")
    L.append("(* Compute Max-Min Spatial Temperature Uniformity Spread across 64 IR Zones [deg C] *)")
    L.append("rTempCalc := arIR_ZoneFiltTemp_degC[1];")
    L.append("rMPC_J_Term := arIR_ZoneFiltTemp_degC[1]; (* Temporarily reuse as min tracker before MPC *)")
    L.append("FOR iLoopIdx := 2 TO 64 DO")
    L.append("    IF arIR_ZoneFiltTemp_degC[iLoopIdx] > rTempCalc THEN rTempCalc := arIR_ZoneFiltTemp_degC[iLoopIdx]; END_IF;")
    L.append("    IF arIR_ZoneFiltTemp_degC[iLoopIdx] < rMPC_J_Term THEN rMPC_J_Term := arIR_ZoneFiltTemp_degC[iLoopIdx]; END_IF;")
    L.append("END_FOR;")
    L.append("rOut_SheetTempSpread_degC := rTempCalc - rMPC_J_Term;")
    L.append("")
    return "\n".join(L)
