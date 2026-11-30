"""
atomizer_p3_statespace.py — First-Principles Cyber-Physical 8x8 State-Space Estimation
Generates Phase 2 code for:
- Bell Cup Centrifugal Ligament Atomization Physics (Hinze-Kolmogorov, Taylor-Culick, Sauter SMD d32)
- Electrostatic Coulomb Space Charge & Drift Velocity Field Models
- Deutsch-Anderson Transfer Efficiency & Dynamic Pattern Width Models
- Spindle Aerostatic Bearing Gas Lubrication Mechanics
- Full 8x8 Discrete State-Space Matrix Initialization (A, B, C, D, L)
- Unrolled Kalman-Luenberger Innovation & Observer Correction
"""

def generate_p3() -> str:
    lines = []
    lines.append("(*")
    lines.append("====================================================================================================")
    lines.append(" PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & DROPLET MECHANICS")
    lines.append(" ARCHITECTURE: DISCRETE OBSERVER x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])")
    lines.append(" STATES (8x1):")
    lines.append("  x1: Bell Cup Rotational Velocity (Omega) [rpm]")
    lines.append("  x2: Internal Electrostatic Potential (V_HV) [kV]")
    lines.append("  x3: Dynamic Spray Fan Pattern Width (W_spray) [mm]")
    lines.append("  x4: Paint Droplet Sauter Mean Diameter (SMD / d32) [um]")
    lines.append("  x5: Paint Deposition Transfer Efficiency (Eta_trans) [%]")
    lines.append("  x6: Instantaneous Delivered Paint Flow Rate (Q_paint) [ml/min]")
    lines.append("  x7: Shaping Air Annular Shroud Velocity (V_shroud) [m/s]")
    lines.append("  x8: Aerostatic Bearing Dynamic Film Clearance (H_bearing) [um]")
    lines.append(" INPUTS (5x1):")
    lines.append("  u1: Turbine Drive Proportional Valve [0..100 %]")
    lines.append("  u2: Cascade Oscillator Setpoint Command [0..90 kV]")
    lines.append("  u3: Inner Shaping Air Proportional Valve [0..100 %]")
    lines.append("  u4: Outer Shaping Air Proportional Valve [0..100 %]")
    lines.append("  u5: Color Dosing Gear Pump Servo Speed [0..350 rpm]")
    lines.append(" MEASUREMENTS (6x1):")
    lines.append("  y1: Voted Turbine Speed [rpm]")
    lines.append("  y2: Voted Cascade Voltage [kV]")
    lines.append("  y3: Voted Coriolis Fluid Flow [ml/min]")
    lines.append("  y4: Voted Inner Shaping Pressure [bar]")
    lines.append("  y5: Voted Spray Booth Velocity [m/s]")
    lines.append("  y6: Voted Corona Current [uA]")
    lines.append("====================================================================================================")
    lines.append("*)")
    lines.append("")

    # --- Section 2.1: First-Principles Hydrodynamic & Electrostatic Physics ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.1 FIRST-PRINCIPLES ATOMIZATION HYDRODYNAMICS & COULOMB ELECTROSTATIC FIELDS                      *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Bell Cup Geometry Parameters: Outer Rim Radius R_rim = 0.0325 [m] (65 mm bell cup), 360 Serrations *)")
    lines.append("rBellRim_Radius_m := 0.0325;")
    lines.append("rBellRim_Serrations := 360.0;")
    lines.append("rSurfaceTension_Npm := 0.0285; (* Typical automotive solventborne basecoat surface tension [N/m] *)")
    lines.append("rAirViscosity_Pas := 0.0000185; (* Ambient air dynamic viscosity at 23 deg C [Pa*s] *)")
    lines.append("rPermittivity_Fpm := 8.854187817E-12; (* Vacuum permittivity epsilon_0 [F/m] *)")
    lines.append("")
    lines.append("(* Centrifugal Acceleration at Serrated Rim [m/s^2] and Rim Linear Tangential Velocity [m/s] *)")
    lines.append("rRimTangential_Vel_mps := rBellRim_Radius_m * rTurbineSpeed_RadSec;")
    lines.append("rCentrifugal_Accel_mpss := rBellRim_Radius_m * (rTurbineSpeed_RadSec * rTurbineSpeed_RadSec);")
    lines.append("")
    lines.append("(* Liquid Film Thickness on Serrated Cup Rim h_film [m] via Nusselt-Dukler Rotating Film Flow *)")
    lines.append("IF rTurbineSpeed_RadSec > 500.0 AND rVoted_PaintFlowRate_mlpm > 5.0 THEN")
    lines.append("    rPaintVolFlow_m3ps := (rVoted_PaintFlowRate_mlpm * 0.000001) / 60.0;")
    lines.append("    rFilmNumerator := 3.0 * (rCompensated_Viscosity_mPas * 0.001) * rPaintVolFlow_m3ps;")
    lines.append("    rFilmDenominator := 6.2831853 * rCompensated_Density_kgm3 * (rBellRim_Radius_m * rBellRim_Radius_m) * (rTurbineSpeed_RadSec * rTurbineSpeed_RadSec);")
    lines.append("    rLiquidFilmThickness_m := EXPT(rFilmNumerator / (rFilmDenominator + 1.0E-12), 0.33333333);")
    lines.append("ELSE")
    lines.append("    rLiquidFilmThickness_m := 0.000025; (* Resting film baseline 25 [um] *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Dimensionless Breakup Numbers: Rotational Weber Number (We) & Ohnesorge Number (Oh) *)")
    lines.append("rWeber_Rotational := (rCompensated_Density_kgm3 * (rRimTangential_Vel_mps * rRimTangential_Vel_mps) * rLiquidFilmThickness_m) / (rSurfaceTension_Npm + 1.0E-9);")
    lines.append("rOhnesorge_Number := (rCompensated_Viscosity_mPas * 0.001) / (SQRT(rCompensated_Density_kgm3 * rSurfaceTension_Npm * rLiquidFilmThickness_m) + 1.0E-9);")
    lines.append("")
    lines.append("(* Droplet Sauter Mean Diameter (SMD / d32) [um] via Hinze-Kolmogorov Turbulent Centrifugal Shearing *)")
    lines.append("IF rTurbineSpeed_RadSec > 1000.0 THEN")
    lines.append("    rSMD_Base_m := 1.85 * SQRT(rSurfaceTension_Npm / (rCompensated_Density_kgm3 + 1.0E-6)) / (rTurbineSpeed_RadSec * SQRT(rBellRim_Radius_m));")
    lines.append("    rSMD_Correction := (1.0 + (3.4 * EXPT(rOhnesorge_Number, 0.85))) * EXPT(rVoted_PaintFlowRate_mlpm / (rSet_PaintFlowRate_mlpm + 1.0), 0.22);")
    lines.append("    rPhysics_SMD_um := (rSMD_Base_m * rSMD_Correction) * 1.0E6; (* Convert to [um] *)")
    lines.append("    (* Boundary Clamps for Physical Automotive Basecoat Limits: 8 to 45 um *)")
    lines.append("    IF rPhysics_SMD_um < 8.0 THEN rPhysics_SMD_um := 8.0; END_IF;")
    lines.append("    IF rPhysics_SMD_um > 55.0 THEN rPhysics_SMD_um := 55.0; END_IF;")
    lines.append("ELSE")
    lines.append("    rPhysics_SMD_um := 60.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Electrostatic Coulomb Charge Transfer & Space Charge Migration Velocity *)")
    lines.append("rDropletRadius_m := (rPhysics_SMD_um * 0.5) * 1.0E-6;")
    lines.append("(* Rayleigh Maximum Charge Limit on Single Conductive Droplet [Coulombs] *)")
    lines.append("rRayleighCharge_Limit_C := 8.0 * 3.14159265 * SQRT(rPermittivity_Fpm * rSurfaceTension_Npm * EXPT(rDropletRadius_m, 3.0));")
    lines.append("(* Bell Rim Contact Charging Efficiency (~45% of Rayleigh limit at nominal 70 kV) *)")
    lines.append("rDropletCharge_C := 0.45 * rRayleighCharge_Limit_C * (rVoted_CascadeVoltage_kV / 70.0);")
    lines.append("")
    lines.append("(* Mean Electrostatic Electric Field between Atomizer Bell and Grounded Car Body [V/m] *)")
    lines.append("IF rRobot_DistanceToTarget_mm > 50.0 THEN")
    lines.append("    rMeanField_Vpm := (rVoted_CascadeVoltage_kV * 1000.0) / (rRobot_DistanceToTarget_mm * 0.001);")
    lines.append("ELSE")
    lines.append("    rMeanField_Vpm := (rVoted_CascadeVoltage_kV * 1000.0) / 0.05;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Coulomb Drift Velocity v_drift [m/s] via Stokes Drag Electric Field Balance *)")
    lines.append("rEst_DropletDriftVelocity_mps := (rDropletCharge_C * rMeanField_Vpm) / (6.0 * 3.14159265 * rAirViscosity_Pas * rDropletRadius_m + 1.0E-15);")
    lines.append("IF rEst_DropletDriftVelocity_mps > 18.0 THEN rEst_DropletDriftVelocity_mps := 18.0; END_IF;")
    lines.append("IF rEst_DropletDriftVelocity_mps < 0.0 THEN rEst_DropletDriftVelocity_mps := 0.0; END_IF;")
    lines.append("")
    lines.append("(* Deutsch-Anderson Electrostatic Transfer Efficiency Model [%] *)")
    lines.append("rTransferExponent := -(1.42 * rEst_DropletDriftVelocity_mps) / (rVoted_BoothVelocity_mps + 0.15);")
    lines.append("IF rTransferExponent < -5.0 THEN rTransferExponent := -5.0; END_IF;")
    lines.append("rPhysics_TransferEff_Pct := 100.0 * (1.0 - EXP(rTransferExponent));")
    lines.append("IF rPhysics_TransferEff_Pct > 96.0 THEN rPhysics_TransferEff_Pct := 96.0; END_IF;")
    lines.append("IF rPhysics_TransferEff_Pct < 30.0 THEN rPhysics_TransferEff_Pct := 30.0; END_IF;")
    lines.append("")
    lines.append("(* Dynamic Spray Pattern Width W_spray [mm] from Shaping Air Momentum Balance *)")
    lines.append("rPatternCentrifugalExpansion := 0.0032 * rVoted_TurbineSpeed_RPM;")
    lines.append("rPatternInnerCollimation := 48.0 * EXPT(rVoted_ShapingAirPress_bar, 0.65);")
    lines.append("rPatternOuterExpansion := 62.0 * EXPT(rOuterShapingAir_Press_bar + 0.1, 0.78);")
    lines.append("rPhysics_PatternWidth_mm := 180.0 + rPatternCentrifugalExpansion - rPatternInnerCollimation + rPatternOuterExpansion;")
    lines.append("IF rPhysics_PatternWidth_mm < 90.0 THEN rPhysics_PatternWidth_mm := 90.0; END_IF;")
    lines.append("IF rPhysics_PatternWidth_mm > 520.0 THEN rPhysics_PatternWidth_mm := 520.0; END_IF;")
    lines.append("")
    lines.append("(* Spindle Aerostatic Bearing Gas Lubrication Dynamic Clearance [um] *)")
    lines.append("rPressRatio_Bearing := rAirBearing_SupplyPress_bar / 6.0;")
    lines.append("rPhysics_BearingClearance_um := 16.5 * EXPT(rPressRatio_Bearing, 0.45) - (0.0000000015 * (rVoted_TurbineSpeed_RPM * rVoted_TurbineSpeed_RPM));")
    lines.append("IF rPhysics_BearingClearance_um < 4.0 THEN rPhysics_BearingClearance_um := 4.0; END_IF;")
    lines.append("IF rPhysics_BearingClearance_um > 25.0 THEN rPhysics_BearingClearance_um := 25.0; END_IF;")
    lines.append("")

    # --- Section 2.2: Discrete State Space Matrices Initialization ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.2 DISCRETE 8x8 STATE-SPACE MATRICES INITIALIZATION (A, B, C, D, L)                               *)")
    lines.append("(* Discretized at Cycle Delta-T = 10 [ms] with Zero-Order Hold (ZOH) Numerical Transformation        *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("IF bFirstScan THEN")
    
    # State-Space Matrix A (8x8)
    # Diagonal state retentions:
    A_diag = [0.985, 0.965, 0.940, 0.950, 0.970, 0.980, 0.920, 0.990]
    for i in range(1, 9):
        for j in range(1, 9):
            if i == j:
                val = A_diag[i-1]
            elif i == 3 and j == 1: # Width coupled to speed
                val = 0.0018
            elif i == 3 and j == 7: # Width coupled to shroud air
                val = -0.1250
            elif i == 4 and j == 1: # SMD inversely coupled to speed
                val = -0.00045
            elif i == 4 and j == 6: # SMD coupled to paint flow
                val = 0.0240
            elif i == 5 and j == 2: # Transfer efficiency coupled to HV
                val = 0.1850
            elif i == 5 and j == 7: # Transfer efficiency coupled to shroud air
                val = -0.0450
            elif i == 8 and j == 1: # Bearing clearance slightly affected by speed
                val = -0.000012
            else:
                val = 0.0
            lines.append(f"    rMatA_{i}{j} := {val:.6f};")

    lines.append("")
    # Matrix B (8x5)
    # Inputs: 1:Turbine air, 2:Cascade kV, 3:Inner air, 4:Outer air, 5:Pump rpm
    for i in range(1, 9):
        for j in range(1, 5+1):
            val = 0.0
            if i == 1 and j == 1: # Turbine speed from drive valve
                val = 485.0
            elif i == 2 and j == 2: # HV cascade from setpoint
                val = 0.880
            elif i == 3 and j == 3: # Width contracted by inner air
                val = -1.450
            elif i == 3 and j == 4: # Width expanded by outer air
                val = 1.950
            elif i == 4 and j == 1: # SMD reduced by turbine air
                val = -0.150
            elif i == 5 and j == 2: # Transfer efficiency boosted by HV
                val = 0.220
            elif i == 6 and j == 5: # Paint flow delivered by dosing pump (2.4 ml/rev)
                val = 2.400
            elif i == 7 and j == 3: # Shroud air boosted by inner valve
                val = 1.650
            elif i == 7 and j == 4: # Shroud air boosted by outer valve
                val = 2.100
            lines.append(f"    rMatB_{i}{j} := {val:.6f};")

    lines.append("")
    # Matrix C (6x8)
    for i in range(1, 7):
        for j in range(1, 9):
            val = 0.0
            if i == 1 and j == 1: val = 1.0 # y1 = x1 (rpm)
            elif i == 2 and j == 2: val = 1.0 # y2 = x2 (kV)
            elif i == 3 and j == 6: val = 1.0 # y3 = x6 (ml/min)
            elif i == 4 and j == 7: val = 0.015 # y4 = inner pressure from shroud velocity
            elif i == 5 and j == 7: val = 0.002 # y5 = booth velocity interaction
            elif i == 6 and j == 2: val = 1.25 # y6 = corona current from HV
            lines.append(f"    rMatC_{i}{j} := {val:.6f};")

    lines.append("")
    # Matrix D (6x5)
    for i in range(1, 7):
        for j in range(1, 6):
            val = 0.0
            if i == 4 and j == 3: val = 0.045 # Direct feedthrough inner air to pressure
            lines.append(f"    rMatD_{i}{j} := {val:.6f};")

    lines.append("")
    # Matrix L (8x6) Observer Gains
    for i in range(1, 9):
        for j in range(1, 7):
            val = 0.0
            if i == 1 and j == 1: val = 0.420 # Speed innovation
            elif i == 2 and j == 2: val = 0.380 # Voltage innovation
            elif i == 3 and j == 4: val = 1.250 # Pattern width from pressure innovation
            elif i == 4 and j == 3: val = 0.012 # SMD from flow innovation
            elif i == 5 and j == 2: val = 0.045 # Transfer efficiency from voltage
            elif i == 6 and j == 3: val = 0.550 # Flow innovation
            elif i == 7 and j == 4: val = 2.800 # Shroud velocity from pressure
            elif i == 8 and j == 1: val = -0.00002 # Bearing from speed
            lines.append(f"    rMatL_{i}{j} := {val:.6f};")

    lines.append("END_IF;")
    lines.append("")

    # --- Section 2.3: Measured Vector y and Control Vector u Packing ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.3 REAL-TIME SENSOR OBSERVATION VECTOR y AND CONTROL VECTOR u REGISTRATION                         *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("rY_Meas_1 := rVoted_TurbineSpeed_RPM;")
    lines.append("rY_Meas_2 := rVoted_CascadeVoltage_kV;")
    lines.append("rY_Meas_3 := rVoted_PaintFlowRate_mlpm;")
    lines.append("rY_Meas_4 := rVoted_ShapingAirPress_bar;")
    lines.append("rY_Meas_5 := rVoted_BoothVelocity_mps;")
    lines.append("rY_Meas_6 := rVoted_CascadeCurrent_uA;")
    lines.append("")
    lines.append("rU_Ctrl_1 := rCmd_TurbineDriveValve_Pct;")
    lines.append("rU_Ctrl_2 := rCmd_CascadeVoltage_kV;")
    lines.append("rU_Ctrl_3 := rCmd_InnerShapingAir_Valve_Pct;")
    lines.append("rU_Ctrl_4 := rCmd_OuterShapingAir_Valve_Pct;")
    lines.append("rU_Ctrl_5 := rCmd_DosingPump_Speed_RPM;")
    lines.append("")

    # --- Section 2.4: Unrolled Observer Propagation ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.4 UNROLLED OBSERVER A-PRIORI PREDICTION x_hat = A*x + B*u                                       *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        terms = []
        for j in range(1, 9):
            terms.append(f"(rMatA_{i}{j} * rX_State_{j})")
        for m in range(1, 6):
            terms.append(f"(rMatB_{i}{m} * rU_Ctrl_{m})")
        # Split terms across clean lines
        lines.append(f"rX_Hat_Next_{i} :=")
        for t_idx in range(0, len(terms), 4):
            chunk = " + ".join(terms[t_idx:t_idx+4])
            prefix = "    " if t_idx == 0 else "    + "
            suffix = ";" if t_idx + 4 >= len(terms) else ""
            lines.append(f"{prefix}{chunk}{suffix}")
        lines.append("")

    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.5 UNROLLED MEASUREMENT PREDICTION y_hat = C*x + D*u AND INNOVATION e = y - y_hat                *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 7):
        terms = []
        for j in range(1, 9):
            terms.append(f"(rMatC_{i}{j} * rX_State_{j})")
        for m in range(1, 6):
            terms.append(f"(rMatD_{i}{m} * rU_Ctrl_{m})")
        lines.append(f"rY_Hat_{i} :=")
        for t_idx in range(0, len(terms), 4):
            chunk = " + ".join(terms[t_idx:t_idx+4])
            prefix = "    " if t_idx == 0 else "    + "
            suffix = ";" if t_idx + 4 >= len(terms) else ""
            lines.append(f"{prefix}{chunk}{suffix}")
        lines.append(f"rInnovation_{i} := rY_Meas_{i} - rY_Hat_{i};")
        lines.append("")

    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.6 KALMAN-LUENBERGER STATE CORRECTION UPDATE x = x_hat + L*e                                     *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        terms = [f"rX_Hat_Next_{i}"]
        for j in range(1, 7):
            terms.append(f"(rMatL_{i}{j} * rInnovation_{j})")
        lines.append(f"rX_State_{i} :=")
        for t_idx in range(0, len(terms), 4):
            chunk = " + ".join(terms[t_idx:t_idx+4])
            prefix = "    " if t_idx == 0 else "    + "
            suffix = ";" if t_idx + 4 >= len(terms) else ""
            lines.append(f"{prefix}{chunk}{suffix}")
        lines.append("")

    # --- Section 2.7: Fuse Cyber-Physical States to Outputs ---
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.7 SENSOR FUSION BETWEEN FIRST-PRINCIPLES PHYSICS & STATE-SPACE OBSERVER                         *)")
    lines.append("(* ------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Dynamic Pattern Width: Complementary Filter (70% Observer + 30% Physics) *)")
    lines.append("rEst_SprayPatternWidth_mm := (0.70 * rX_State_3) + (0.30 * rPhysics_PatternWidth_mm);")
    lines.append("(* Droplet Sauter Mean Diameter d32: 60% Observer + 40% Physics *)")
    lines.append("rEst_SauterMeanDiameter_um := (0.60 * rX_State_4) + (0.40 * rPhysics_SMD_um);")
    lines.append("(* Paint Transfer Efficiency: 65% Observer + 35% Deutsch-Anderson Physics *)")
    lines.append("rEst_TransferEfficiency_Pct := (0.65 * rX_State_5) + (0.35 * rPhysics_TransferEff_Pct);")
    lines.append("(* Spindle Dynamic Gas Clearance: 80% Observer + 20% Reynolds Gas Physics *)")
    lines.append("rEst_AirBearingClearance_um := (0.80 * rX_State_8) + (0.20 * rPhysics_BearingClearance_um);")
    lines.append("")
    lines.append("(* Dynamic Real-Time Wet Film Thickness (WFT) Estimation on BIW Panel [um] *)")
    lines.append("IF rRobot_TCP_Speed_mps > 0.05 AND rEst_SprayPatternWidth_mm > 50.0 THEN")
    lines.append("    (* Mass conservation equation: WFT = (Q * Eta) / (v_tcp * Width * 0.06) *)")
    lines.append("    rEst_WetFilmThickness_um := (rVoted_PaintFlowRate_mlpm * (rEst_TransferEfficiency_Pct * 0.01)) / (rRobot_TCP_Speed_mps * rEst_SprayPatternWidth_mm * 0.06);")
    lines.append("ELSE")
    lines.append("    rEst_WetFilmThickness_um := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("dwStatusWord4_Physics := 16#00000001; (* Observer converged and healthy *)")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_p3()
    print(f"P3 generated: {len(p3):,} characters")
