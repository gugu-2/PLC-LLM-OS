# -*- coding: utf-8 -*-
"""
p3_state_space_observer.py - Phase 2: First-Principles Cyber-Physical State-Space Estimation
and Luenberger Observer / Kalman Filter for FB_FoodBev_Dairy_SprayDryer_FluidizedBed_Agglomeration.
"""

def generate_p3_state_space_observer() -> str:
    lines = []
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (8x8 Plant & Luenberger Observer)                       *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("(* Plant State Dynamics:                                                                                                    *)")
    lines.append("(*   x[k+1] = A * x[k] + B * u[k]                                                                                           *)")
    lines.append("(*   y[k]   = C * x[k] + D * u[k]                                                                                           *)")
    lines.append("(* Observer State Correction:                                                                                               *)")
    lines.append("(*   x_pred = A * x_state + B * u_ctrl                                                                                      *)")
    lines.append("(*   y_est  = C * x_pred + D * u_ctrl                                                                                       *)")
    lines.append("(*   innov  = y_meas - y_est                                                                                                *)")
    lines.append("(*   x_state = x_pred + L * innov                                                                                           *)")
    lines.append("(* Physical State Definitions:                                                                                              *)")
    lines.append("(*   x1: Spray Chamber Bulk Air Temperature T_chamb [deg C]                                                                 *)")
    lines.append("(*   x2: Spray Chamber Exhaust Air Absolute Humidity Ratio X_chamb [kg H2O / kg dry air]                                    *)")
    lines.append("(*   x3: Droplet Evaporative Crust Moisture Content W_evap [% wet basis]                                                   *)")
    lines.append("(*   x4: Static Cone Fluid Bed Zone 1 Powder Moisture W_fb1 [%]                                                            *)")
    lines.append("(*   x5: Fluid Bed Zone 2 Powder Bed Temperature T_fb2 [deg C]                                                              *)")
    lines.append("(*   x6: Powder Agglomerate Median Particle Size D50 [um]                                                                   *)")
    lines.append("(*   x7: Chamber Static Draft Vacuum Differential Pressure Delta_P_chamb [Pa]                                               *)")
    lines.append("(*   x8: Sanitary Baghouse Tube Sheet Differential Pressure Delta_P_baghouse [Pa]                                           *)")
    lines.append("(* ======================================================================================================================== *)")
    lines.append("")

    # 8x8 Continuous/Discrete Plant Matrices A, B, C, D, L
    A = [
        [0.9820, -0.0450,  0.0120,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0008,  0.9650,  0.0210,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0150, 0.0850,  0.9420,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0480,  0.9510, -0.0120,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0220,  0.9740,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.1250,  0.0850,  0.9860,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8950, -0.0150],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.9880]
    ]

    B = [
        [0.0850, -0.0045,  0.0320, -0.0280,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0002,  0.0018, -0.0012,  0.0015,  0.0000,  0.0000,  0.0000,  0.0000],
        [-0.0085, 0.0052, -0.0022,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0012,  0.0000,  0.0000, -0.0145,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0350, -0.0280,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0820,  0.0650],
        [0.0000,  0.0000,  0.6500, -0.7200,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0250,  0.0000,  0.0450,  0.0000,  0.0000,  0.0000,  0.0180]
    ]

    L = [
        [0.2450, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0012, 0.1850, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [-0.0150, 0.0450, 0.2200, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.2100, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.2350, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.1950, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2850, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.2250]
    ]

    lines.append("(* 2.1 First-Scan Initialization of Discrete Plant Matrices & Initial State *)")
    lines.append("IF bSysFirstScan THEN")
    # Initialize A_mat
    for i in range(8):
        for j in range(8):
            lines.append(f"    A_mat[{i+1}, {j+1}] := {A[i][j]:.4f};")
    lines.append("")
    # Initialize B_mat
    for i in range(8):
        for m in range(8):
            lines.append(f"    B_mat[{i+1}, {m+1}] := {B[i][m]:.4f};")
    lines.append("")
    # Initialize C_mat (Identity 8x8)
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else 0.0
            lines.append(f"    C_mat[{i+1}, {j+1}] := {val:.4f};")
    lines.append("")
    # Initialize D_mat (Zero 8x8)
    for i in range(8):
        for m in range(8):
            lines.append(f"    D_mat[{i+1}, {m+1}] := 0.0000;")
    lines.append("")
    # Initialize L_obs
    for i in range(8):
        for j in range(8):
            lines.append(f"    L_obs[{i+1}, {j+1}] := {L[i][j]:.4f};")
    lines.append("")
    # Initial states
    init_states = [85.0, 0.0450, 9.50, 4.80, 62.0, 280.0, -80.0, 1100.0]
    for i in range(8):
        lines.append(f"    x_state[{i+1}] := {init_states[i]:.4f};")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* 2.2 Assemble Measured Vector y_meas from TMR Sensors & In-Line Analyzers *)")
    lines.append("y_meas[1] := rVotedExhaustTemp_degC;          (* y1: Chamber Exhaust Temperature [deg C] *)")
    lines.append("y_meas[2] := (rPsychrometricAmbientRatio_gkg / 1000.0) + (rEvaporativeWaterRemoval_kgh / MAX(1000.0, rInletAirFlow_m3h * 1.20)); (* y2: Exhaust Absolute Humidity [kg/kg] *)")
    lines.append("y_meas[3] := rPowderMoisture_pct * 2.15;        (* y3: Droplet semi-moist crust moisture [%] *)")
    lines.append("y_meas[4] := rPowderMoisture_pct;               (* y4: Fluid bed final powder moisture [%] *)")
    lines.append("y_meas[5] := rFluidBedZ2Temp_degC;              (* y5: Fluid bed Zone 2 powder temperature [deg C] *)")
    lines.append("y_meas[6] := rEstimatedAgglomerateD50_um;       (* y6: Estimated powder median particle size [um] *)")
    lines.append("y_meas[7] := rVotedChamberDraft_Pa;             (* y7: Spray chamber static draft vacuum [Pa] *)")
    lines.append("y_meas[8] := rBaghouseDiffPress_Pa;             (* y8: Sanitary baghouse tube sheet differential [Pa] *)")
    lines.append("")

    lines.append("(* 2.3 Assemble Control Input Vector u_ctrl *)")
    lines.append("u_ctrl[1] := rBurnerGasValveCmd_pct;            (* u1: Burner gas modulating valve [%] *)")
    lines.append("u_ctrl[2] := rFeedConcentrateFlow_Lh / 100.0;    (* u2: Scaled concentrate feed flow [x100 L/h] *)")
    lines.append("u_ctrl[3] := rIntakeAirFanCmd_pct;              (* u3: Fresh air supply fan VFD [%] *)")
    lines.append("u_ctrl[4] := rExhaustDraftFanCmd_pct;           (* u4: Chamber induced draft fan VFD [%] *)")
    lines.append("u_ctrl[5] := rFluidBedZ1SteamValveCmd_pct;      (* u5: Fluid bed secondary steam valve [%] *)")
    lines.append("u_ctrl[6] := rFluidBedZ3CoolingDamperCmd_pct;   (* u6: Fluid bed chilled air damper [%] *)")
    lines.append("u_ctrl[7] := rLecithinDosingPumpCmd_pct;        (* u7: Lecithin injection dosing pump [%] *)")
    lines.append("u_ctrl[8] := rFinesBlowerSpeedCmd_pct;          (* u8: Fines recycling pneumatic blower [%] *)")
    lines.append("")

    lines.append("(* 2.4 Forward Plant Prediction Step: x_pred = A * x_state + B * u_ctrl *)")
    for i in range(8):
        terms_a = [f"(A_mat[{i+1}, {j+1}] * x_state[{j+1}])" for j in range(8) if abs(A[i][j]) > 1e-5]
        terms_b = [f"(B_mat[{i+1}, {m+1}] * u_ctrl[{m+1}])" for m in range(8) if abs(B[i][m]) > 1e-5]
        expr = " + ".join(terms_a + terms_b)
        lines.append(f"x_pred[{i+1}] := {expr};")
    lines.append("")

    lines.append("(* 2.5 Estimated Measurement Step: y_est = C * x_pred + D * u_ctrl *)")
    for i in range(8):
        lines.append(f"y_est[{i+1}] := x_pred[{i+1}]; (* C is Identity 8x8, D is Zero *)")
    lines.append("")

    lines.append("(* 2.6 Innovation Residual Calculation: rObsInnovation = y_meas - y_est *)")
    for i in range(8):
        lines.append(f"rObsInnovation[{i+1}] := y_meas[{i+1}] - y_est[{i+1}];")
    lines.append("")

    lines.append("(* 2.7 Observer State Correction: x_state = x_pred + L * rObsInnovation *)")
    for i in range(8):
        terms_l = [f"(L_obs[{i+1}, {j+1}] * rObsInnovation[{j+1}])" for j in range(8) if abs(L[i][j]) > 1e-5]
        expr = " + ".join(["x_pred[" + str(i+1) + "]"] + terms_l)
        lines.append(f"x_state[{i+1}] := {expr};")
    lines.append("")

    lines.append("(* 2.8 Physical Plausibility Clamping on Estimated State Variables *)")
    lines.append("x_state[1] := LIMIT(20.0,   x_state[1], 150.0);   (* x1: Chamber Air Temp [deg C] *)")
    lines.append("x_state[2] := LIMIT(0.005,  x_state[2], 0.150);   (* x2: Exhaust Absolute Humidity [kg/kg] *)")
    lines.append("x_state[3] := LIMIT(1.0,    x_state[3], 35.0);    (* x3: Droplet Evaporative Moisture [%] *)")
    lines.append("x_state[4] := LIMIT(1.0,    x_state[4], 15.0);    (* x4: Fluid Bed Powder Moisture [%] *)")
    lines.append("x_state[5] := LIMIT(15.0,   x_state[5], 100.0);   (* x5: Fluid Bed Bed Temp [deg C] *)")
    lines.append("x_state[6] := LIMIT(50.0,   x_state[6], 800.0);   (* x6: Powder Median Size D50 [um] *)")
    lines.append("x_state[7] := LIMIT(-500.0, x_state[7], 150.0);   (* x7: Chamber Static Draft [Pa] *)")
    lines.append("x_state[8] := LIMIT(50.0,   x_state[8], 4000.0);  (* x8: Baghouse Differential Pressure [Pa] *)")
    lines.append("")

    lines.append("(* Assign Estimated Process Outputs *)")
    lines.append("rEstimatedPowderMoisture_pct := x_state[4];")
    lines.append("rEstimatedAgglomerateD50_um  := x_state[6];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_p3_state_space_observer()
    print(f"p3_state_space_observer generated: {len(p3):,} characters")
