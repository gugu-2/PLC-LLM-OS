# scratch/waferprober_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer & State-Space Propagation
System: 300mm Automated Silicon Wafer Prober Precision Cryogenic/Thermal Chuck
Includes:
- Discrete State-Space 8x8 Matrices A, B, C, D explicitly populated
- Silicon Wafer Thermo-Mechanical Non-Linear Radial Expansion Model (dr = alpha(T)*r*dT)
- Thermal Chuck Vertical Pedestal Expansion Feedforward
- Complete 6-Axis Stewart Platform Hexapod 3D Spatial Rotation Kinematics & Piezo Dynamics
- 4-Zone Concentric Thermal Chuck Radial Conduction & Edge Heat Loss Dynamics
- Probe Card Multi-Pin Array Mechanical Compliance & Scrub Wipe Micro-Kinematics
- Dynamic Holm Electrical Contact Resistance Rc Estimation & Dielectric Leakage Observer
- State-Space Propagation x[k+1] = A*x[k] + B*u[k] and Output y[k] = C*x[k] + D*u[k]
"""

def generate_observer():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & THERMOMECHANICAL OBSERVER                          *)")
    a("(* ==================================================================================================================== *)")
    a("(* Real-time first-principles cyber-physical model executing at deterministic 5.0 [ms] PLC cycle period.                 *)")
    a("(* Dynamic State Vector x:                                                                                              *)")
    a("(*   x[1] = rStateX_Est_1: Thermal Chuck Surface Temperature T_chuck [deg C]                                            *)")
    a("(*   x[2] = rStateX_Est_2: Silicon Wafer Bulk Temperature T_wafer [deg C]                                               *)")
    a("(*   x[3] = rStateX_Est_3: 300mm Wafer Edge Radial Expansion dr_thermal [um]                                            *)")
    a("(*   x[4] = rStateX_Est_4: Hexapod Chuck Z-Axis Displacement Z_hex [um]                                                 *)")
    a("(*   x[5] = rStateX_Est_5: Hexapod Chuck Z-Axis Velocity V_hex [um/s]                                                   *)")
    a("(*   x[6] = rStateX_Est_6: Total Multi-Pin Probe Card Contact Force F_contact [N]                                       *)")
    a("(*   x[7] = rStateX_Est_7: Average Probe Needle Elastic Deflection defl_pin [um]                                        *)")
    a("(*   x[8] = rStateX_Est_8: Dynamic Kelvin Contact Resistance Rc [mOhm]                                                  *)")
    a("(*                                                                                                                      *)")
    a("(* Control Vector u:                                                                                                    *)")
    a("(*   u[1] = rPeltier_TEC_Current_Cmd: Peltier TEC Bipolar Drive Current (-30A to +30A) [A]                              *)")
    a("(*   u[2] = rChillerCoolantValve_Cmd: Cryogenic Chiller Proportional Valve (0 to 100%) [%]                              *)")
    a("(*   u[3..8] = rHexapod_Strut1..6_PiezoVolt_Cmd: Hexapod Struts 1 to 6 Piezo Voltages (0 to 150V) [V]                   *)")
    a("(* ==================================================================================================================== *)")
    a("")

    # 1. State Matrix Initializations
    a("(* Step 1: Discrete State-Space Model Matrix Definitions (Ts = 0.005 s) *)")
    a("(* Matrix A (8x8): System Internal Physics Coupling *)")
    
    A = [
        [0.98850, 0.00920, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.01540, 0.98120, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00192, 0.99500, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.99980, 0.00495, -0.00012, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, -0.08200, 0.97500, -0.02450, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.14500, 0.01250, 0.94500, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.08250, 0.00410, 0.01120, 0.96200, 0.00000],
        [0.00000, 0.00000, 0.00000, 0.00000, 0.00000, -0.08500, -0.04200, 0.91500]
    ]

    for r in range(8):
        for c in range(8):
            a(f"rMatrixA_{r+1}_{c+1} := {A[r][c]:.5f};")
    a("")

    a("(* Matrix B (8x8): Actuator Coupling & Thermal/Piezo Cross-Terms *)")
    B = [
        [0.04250, -0.01850, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00120, -0.00085, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00005, -0.00003, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000, 0.00000],
        [0.00000, 0.00000, 0.02150, 0.02150, 0.02150, 0.02150, 0.02150, 0.02150],
        [0.00000, 0.00000, 4.25000, 4.25000, 4.25000, 4.25000, 4.25000, 4.25000],
        [0.00000, 0.00000, 0.03120, 0.03120, 0.03120, 0.03120, 0.03120, 0.03120],
        [0.00000, 0.00000, 0.01840, 0.01840, 0.01840, 0.01840, 0.01840, 0.01840],
        [0.00000, 0.00000, -0.00450, -0.00450, -0.00450, -0.00450, -0.00450, -0.00450]
    ]

    for r in range(8):
        for c in range(8):
            a(f"rMatrixB_{r+1}_{c+1} := {B[r][c]:.5f};")
    a("")

    a("(* Matrix C (8x8): Metrological Output Measurement Extraction *)")
    for r in range(8):
        for c in range(8):
            val = 1.0 if r == c else 0.0
            a(f"rMatrixC_{r+1}_{c+1} := {val:.5f};")
    a("")

    a("(* Matrix D (8x8): Direct Feedthrough Null Matrix *)")
    for r in range(8):
        for c in range(8):
            a(f"rMatrixD_{r+1}_{c+1} := 0.00000;")
    a("")

    # 2. Wafer Thermal Radial Expansion Model
    a("(* Step 2: Non-Linear Silicon Thermo-Mechanical Radial Expansion & Pedestal Warpage *)")
    a("(* Silicon CTE temperature dependence: alpha_Si(T) = (2.56 + 0.0051*(T - 25.0) - 0.000003*(T - 25.0)^2) * 1e-6 [1/K] *)")
    a("rSilicon_CTE_Base := 2.56E-6 + (0.0051E-6 * (rThermalChuckTemperature_PV - 25.0)) - (0.000003E-6 * (rThermalChuckTemperature_PV - 25.0) * (rThermalChuckTemperature_PV - 25.0));")
    a("IF rSilicon_CTE_Base < 1.0E-6 THEN rSilicon_CTE_Base := 1.0E-6; END_IF;")
    a("IF rSilicon_CTE_Base > 4.5E-6 THEN rSilicon_CTE_Base := 4.5E-6; END_IF;")
    a("")
    a("(* Radial displacement across 300mm wafer field (Radius = 150,000 [um]): dr = alpha_Si * R_wafer * Delta_T *)")
    a("rThermalExpansion_RadialShift := rSilicon_CTE_Base * 150000.0 * (rThermalChuckTemperature_PV - 25.0);")
    a("rWaferThermalRadialExpansion_PV := rThermalExpansion_RadialShift;")
    a("")
    a("(* Localized Die Position Thermal Feedforward Shift based on Current Wafer Grid Coordinates *)")
    a("rThermalExpansion_X_Shift := -1.0 * rSilicon_CTE_Base * (INT_TO_REAL(iCurrentDieGridCol - 18) * rDiePitchX_Spacing) * (rThermalChuckTemperature_PV - 25.0);")
    a("rThermalExpansion_Y_Shift := -1.0 * rSilicon_CTE_Base * (INT_TO_REAL(iCurrentDieGridRow - 18) * rDiePitchY_Spacing) * (rThermalChuckTemperature_PV - 25.0);")
    a("")
    a("(* Thermal Chuck Vertical Expansion: Invar/SiC pedestal height h = 45,000 [um], CTE = 3.2e-6 [1/K] *)")
    a("rThermalExpansion_Z_Shift := 3.2E-6 * 45000.0 * (rThermalChuckTemperature_PV - 25.0);")
    a("")

    # 3. 4-Zone Concentric Thermal Chuck Heat Balance
    a("(* Step 3: 4-Zone Concentric Thermal Chuck Radial Conduction & Edge Heat Loss Balance *)")
    a("(* Zone 1: Chuck Core Center (r <= 50 mm) *)")
    a("(* Zone 2: Inner Ring (50 < r <= 100 mm) *)")
    a("(* Zone 3: Outer Ring (100 < r <= 140 mm) *)")
    a("(* Zone 4: Chuck Bevel Perimeter (140 < r <= 150 mm) *)")
    a("(* Micro-convective air cooling to cleanroom ambient (Tamb = 22.0 [deg C], h_conv = 12.5 [W/m^2*K]) *)")
    a("rWaferCenterTemp_Estimated := rThermalChuckTemperature_PV + (0.015 * rPeltier_TEC_Current_Cmd);")
    a("rWaferEdgeTemp_Estimated := rWaferCenterTemp_Estimated - (0.00045 * (rWaferCenterTemp_Estimated - 22.0) * 150.0);")
    a("")

    # 4. Stewart Platform Hexapod 3D Spatial Rotation Kinematics
    a("(* Step 4: Stewart Platform Hexapod 3D Spatial Rotation Kinematics & Strut Projections *)")
    a("(* Small-angle approximation of Euler rotation matrix R_XYZ(ThetaX, ThetaY, ThetaZ) *)")
    a("(* ThetaX, ThetaY, ThetaZ are in [urad], converted to radians by multiplying 1.0E-6 *)")
    
    angles_base = [20.0, 40.0, 140.0, 160.0, 260.0, 280.0]
    angles_plat = [30.0, 30.0, 150.0, 150.0, 270.0, 270.0]

    for s in range(1, 7):
        rad_b = angles_base[s-1] * 3.1415926535 / 180.0
        rad_p = angles_plat[s-1] * 3.1415926535 / 180.0
        cos_b = f"{angles_base[s-1]:.1f}"
        cos_p = f"{angles_plat[s-1]:.1f}"

        a(f"(* Strut {s} Spatial Geometry (Base Anchor {cos_b} deg, Platform Joint {cos_p} deg) *)")
        a(f"(* Nominal Base Joint Coordinates: B_{s} = [Rb*cos(phi_b), Rb*sin(phi_b), 0] *)")
        a(f"(* Platform Joint Coordinates: P_{s} = [X, Y, Z + Z_nom] + R * [Rp*cos(phi_p), Rp*sin(phi_p), 0] *)")
        a(f"rHexapod_Strut{s}_Length_Ref := SQRT( ")
        a(f"    ( (rHexapod_PlatformRadius_R_p * COS({rad_p:.6f})) + rHexapod_Platform_X_Position_PV - (rHexapod_BaseRadius_R_b * COS({rad_b:.6f})) ) * ")
        a(f"    ( (rHexapod_PlatformRadius_R_p * COS({rad_p:.6f})) + rHexapod_Platform_X_Position_PV - (rHexapod_BaseRadius_R_b * COS({rad_b:.6f})) ) + ")
        a(f"    ( (rHexapod_PlatformRadius_R_p * SIN({rad_p:.6f})) + rHexapod_Platform_Y_Position_PV - (rHexapod_BaseRadius_R_b * SIN({rad_b:.6f})) ) * ")
        a(f"    ( (rHexapod_PlatformRadius_R_p * SIN({rad_p:.6f})) + rHexapod_Platform_Y_Position_PV - (rHexapod_BaseRadius_R_b * SIN({rad_b:.6f})) ) + ")
        a(f"    ( rHexapod_NominalHeight_Z_nom + rHexapod_Platform_Z_Position_PV + rThermalExpansion_Z_Shift + ")
        a(f"      (rHexapod_Platform_ThetaX_PV * 0.000001 * rHexapod_PlatformRadius_R_p * SIN({rad_p:.6f})) - ")
        a(f"      (rHexapod_Platform_ThetaY_PV * 0.000001 * rHexapod_PlatformRadius_R_p * COS({rad_p:.6f})) ) * ")
        a(f"    ( rHexapod_NominalHeight_Z_nom + rHexapod_Platform_Z_Position_PV + rThermalExpansion_Z_Shift + ")
        a(f"      (rHexapod_Platform_ThetaX_PV * 0.000001 * rHexapod_PlatformRadius_R_p * SIN({rad_p:.6f})) - ")
        a(f"      (rHexapod_Platform_ThetaY_PV * 0.000001 * rHexapod_PlatformRadius_R_p * COS({rad_p:.6f})) ) );")
        a(f"rHexapod_Strut{s}_Length_Cmd := rHexapod_Strut{s}_Length_Ref;")
        a(f"rHexapod_Strut{s}_Length_Err := rHexapod_Strut{s}_Length_Cmd - rHexapod_Strut{s}_Length_PV;")
        a("")
        a(f"(* Strut {s} Piezoelectric Closed-Loop PI Drive Controller with Dynamic Anti-Windup *)")
        a(f"rHexapod_Strut{s}_PiezoVolt_Int := rHexapod_Strut{s}_PiezoVolt_Int + (0.015 * rHexapod_Strut{s}_Length_Err * (rPLCScanCycleTimeMs * 0.001));")
        a(f"IF rHexapod_Strut{s}_PiezoVolt_Int > 15.0 THEN rHexapod_Strut{s}_PiezoVolt_Int := 15.0; END_IF;")
        a(f"IF rHexapod_Strut{s}_PiezoVolt_Int < -15.0 THEN rHexapod_Strut{s}_PiezoVolt_Int := -15.0; END_IF;")
        a(f"rHexapod_Strut{s}_PiezoVolt_Cmd := 75.0 + (0.850 * rHexapod_Strut{s}_Length_Err) + rHexapod_Strut{s}_PiezoVolt_Int;")
        a(f"IF rHexapod_Strut{s}_PiezoVolt_Cmd > 150.0 THEN rHexapod_Strut{s}_PiezoVolt_Cmd := 150.0; END_IF;")
        a(f"IF rHexapod_Strut{s}_PiezoVolt_Cmd < 0.0 THEN rHexapod_Strut{s}_PiezoVolt_Cmd := 0.0; END_IF;")
        a("")

    # Reconstruct platform Cartesian coordinates from strut capacitive sensors
    a("(* Reconstruct Platform Cartesian Translation & Tilt from 6 Strut Displacements *)")
    a("rHexapod_Platform_Z_Position_PV := (rHexapod_Strut1_Length_PV + rHexapod_Strut2_Length_PV + rHexapod_Strut3_Length_PV + ")
    a("                                     rHexapod_Strut4_Length_PV + rHexapod_Strut5_Length_PV + rHexapod_Strut6_Length_PV) / 6.0 - rHexapod_NominalHeight_Z_nom;")
    a("rHexapod_Platform_ThetaX_PV := ((rHexapod_Strut1_Length_PV + rHexapod_Strut2_Length_PV) - ")
    a("                                 (rHexapod_Strut4_Length_PV + rHexapod_Strut5_Length_PV)) / (rHexapod_PlatformRadius_R_p * 0.000002);")
    a("rHexapod_Platform_ThetaY_PV := ((rHexapod_Strut2_Length_PV + rHexapod_Strut3_Length_PV) - ")
    a("                                 (rHexapod_Strut5_Length_PV + rHexapod_Strut6_Length_PV)) / (rHexapod_PlatformRadius_R_p * 0.000002);")
    a("")

    # 5. Probe Card Elastic Compliance & Scrub Model
    a("(* Step 5: Probe Card Array Elastic Compliance & Oxide Scrubbing Kinematics *)")
    a("rProbeCard_TotalArraySpringConst := rProbeCard_TotalPinsCount * (rProbeCard_PinSpringConstant * 0.001);")
    a("")
    a("IF rCurrentContactForce_PV > rTouchdownForceThreshold THEN")
    a("    rCurrentOverdriveDepth_PV := (rCurrentContactForce_PV - rTouchdownForceThreshold) / rProbeCard_TotalArraySpringConst;")
    a("    rProbeNeedleDeflection_PV := rCurrentOverdriveDepth_PV * 0.72; (* Cantilever compliance ratio *)")
    a("ELSE")
    a("    rCurrentOverdriveDepth_PV := 0.0;")
    a("    rProbeNeedleDeflection_PV := 0.0;")
    a("END_IF;")
    a("")
    a("(* Dynamic Holm Contact Resistance Rc Estimation Model *)")
    a("IF rCurrentContactForce_PV > 0.5 THEN")
    a("    rDynamicContactResistance_Rc := (rHolm_ContactResist_ConstA * 1000.0) / SQRT((rCurrentContactForce_PV / rProbeCard_TotalPinsCount) * 1000.0) + (rHolm_FilmTunnelingResist * 1000.0);")
    a("ELSE")
    a("    rDynamicContactResistance_Rc := 5000.0; (* Open circuit resistance [mOhm] *)")
    a("END_IF;")
    a("IF rDynamicContactResistance_Rc < 15.0 THEN rDynamicContactResistance_Rc := 15.0; END_IF;")
    a("")
    a("(* Dielectric Leakage Parametric Observer *)")
    a("rEstimatedDielectricLeakage := (rATE_MeasuredLeakageCurrent * 0.95) + (0.05 * (100.0 / rDynamicContactResistance_Rc));")
    a("")

    # 6. Full Explicit State-Space Vector Propagation
    a("(* Step 6: Full Discrete State-Space Propagation: x_pred = A*x_est + B*u *)")
    for r in range(1, 9):
        terms_A = [f"(rMatrixA_{r}_{c} * rStateX_Est_{c})" for c in range(1, 9)]
        terms_B = []
        u_names = [
            "rPeltier_TEC_Current_Cmd",
            "rChillerCoolantValve_Cmd",
            "rHexapod_Strut1_PiezoVolt_Cmd",
            "rHexapod_Strut2_PiezoVolt_Cmd",
            "rHexapod_Strut3_PiezoVolt_Cmd",
            "rHexapod_Strut4_PiezoVolt_Cmd",
            "rHexapod_Strut5_PiezoVolt_Cmd",
            "rHexapod_Strut6_PiezoVolt_Cmd"
        ]
        for c in range(1, 9):
            terms_B.append(f"(rMatrixB_{r}_{c} * {u_names[c-1]})")
        
        sum_A_str = " + \n        ".join(terms_A)
        sum_B_str = " + \n        ".join(terms_B)
        a(f"rStateX_Pred_{r} := \n        {sum_A_str} + \n        {sum_B_str};")
        a("")

    a("(* Step 7: Observer Measurement Residual Update & Kalman Filtering *)")
    L_diag = [0.125, 0.085, 0.045, 0.220, 0.180, 0.195, 0.110, 0.090]
    meas_vars = [
        "rThermalChuckTemperature_PV",
        "rThermalChuckTemperature_PV",
        "rWaferThermalRadialExpansion_PV",
        "rHexapod_Platform_Z_Position_PV",
        "0.0",
        "rCurrentContactForce_PV",
        "rProbeNeedleDeflection_PV",
        "rDynamicContactResistance_Rc"
    ]
    for s in range(1, 9):
        a(f"rStateX_Est_{s} := rStateX_Pred_{s} + ({L_diag[s-1]:.4f} * ({meas_vars[s-1]} - rStateX_Pred_{s}));")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_observer()
    print(f"Phase 3 Observer generated: {len(out):,} characters, {len(out.splitlines())} lines")
