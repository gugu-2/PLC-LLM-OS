"""
scratch/czochralski/cz_p3_observer.py
Generates Phase 3: First-Principles Cyber-Physical State-Space Observer & Silicon Solidification Dynamics.
Includes:
  - Explicit unrolled 8x8 State Prediction: x_pred = A * x + B * u (96 scalar multiplications)
  - Explicit unrolled 8x8 Output Prediction: y_model = C * x_pred + D * u (96 scalar multiplications)
  - Innovation residual computation: innov = y_meas - y_model
  - Explicit unrolled 8x8 Luenberger Observer State Correction: x_hat = x_pred + L * innov (64 scalar multiplications)
  - Stefan boundary layer latent heat crystallization equation:
      ks * Gs - km * Gm = rho_s * Lf * v_growth
  - Mullins-Sekerka morphological stability criterion against constitutional supercooling
  - Voronkov point defect transition ratio (v/Gs) vs critical threshold (0.134 mm2/min/K)
  - Laplace-Young capillary meniscus profile & dynamic contact angle
  - Crucible melt level drop & geometric mass conservation compensation
  - Hydrodynamic Transport Numbers:
      * Marangoni Number (Ma): Thermocapillary surface flow
      * Hartmann Number (Ha): Superconducting magnetic damping
      * Grashof Number (Gr): Natural thermal buoyancy convection
      * Seed & Crucible Reynolds Numbers (Re_seed, Re_cruc)
  - Thermo-Mechanical Elastic Stress Tensor & Dislocation Slip Kinetics
"""

def generate_phase3_observer() -> str:
    lines = []
    
    lines.append("(*")
    lines.append("=========================================================================================")
    lines.append("  PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE OBSERVER & THERMAL SOLIDIFICATION")
    lines.append("=========================================================================================")
    lines.append("*)")
    
    # 1. Update plant measurements vector y_meas from voted values
    lines.append("(* Step 1: Assign Plant Measurement Vector y_meas from 2oo3 TMR Converged Signals *)")
    lines.append("rY_Meas_1 := rVotedDiameter_mm;             (* y1: Ingot body diameter [mm] *)")
    lines.append("rY_Meas_2 := rVotedSeedVelocity_mm_h;       (* y2: Crystal pull velocity [mm/h] *)")
    lines.append("rY_Meas_3 := rMeniscusHeightOptical_mm;     (* y3: Optical meniscus height [mm] *)")
    lines.append("rY_Meas_4 := rVotedMeltSurfaceTemp_C;       (* y4: Pyrometer melt temperature [deg C] *)")
    lines.append("rY_Meas_5 := rEstimatedSolidAxialGrad_K_mm; (* y5: Interface axial thermal gradient [K/mm] *)")
    lines.append("rY_Meas_6 := rCrucibleLiftPosActual;        (* y6: Crucible vertical displacement [mm] *)")
    lines.append("rY_Meas_7 := rRecipeTargetOxygen_ppma;      (* y7: Target interstitial oxygen [ppma] *)")
    lines.append("rY_Meas_8 := rCuspMagneticCenterFlux_T;     (* y8: Center magnetic flux density [T] *)")
    lines.append("")
    
    # 2. Update control inputs vector u
    lines.append("(* Step 2: Assign Plant Control Input Vector u *)")
    lines.append("rU_Ctrl_1 := rHeaterPowerSetpoint_kW;       (* u1: Graphite heater thyristor active power [kW] *)")
    lines.append("rU_Ctrl_2 := rSeedLiftVelocityCmd_mm_h;     (* u2: Seed pull elevator velocity command [mm/h] *)")
    lines.append("rU_Ctrl_3 := rCrucibleLiftVelocityCmd_mm_h; (* u3: Crucible lift elevator velocity command [mm/h] *)")
    lines.append("rU_Ctrl_4 := rCuspUpperCoilCurrentCmd_A;    (* u4: Superconducting Cusp magnet coil current [A] *)")
    lines.append("")

    # 3. Unrolled State Prediction x_pred = A * x_state + B * u
    lines.append("(* Step 3: Unrolled 8x8 State-Space Priori Propagation (x_pred = A*x + B*u) *)")
    for r in range(1, 9):
        state_names = [
            "Ingot Body Diameter D [mm]",
            "Crystal Pull Velocity v_pull [mm/h]",
            "Meniscus Capillary Height h_men [mm]",
            "Bulk Liquid Melt Temperature T_melt [deg C]",
            "Solid-Liquid Axial Thermal Gradient Gs [K/mm]",
            "Crucible Melt Level Drop z_c [mm]",
            "Interstitial Oxygen Concentration Oi [ppma]",
            "Cusp Magnetic Melt Damping Factor xi_B [-]"
        ]
        lines.append(f"(* State {r}: {state_names[r-1]} *)")
        lines.append(f"rX_Pred_{r} :=")
        for c in range(1, 9):
            prefix = "    " if c == 1 else "  + "
            lines.append(f"{prefix}(rA_{r}_{c} * rX_State_{c})")
        for c in range(1, 5):
            lines.append(f"  + (rB_{r}_{c} * rU_Ctrl_{c})")
        lines[-1] = lines[-1] + ";"
        lines.append("")

    # 4. Unrolled Output Prediction y_model = C * x_pred + D * u
    lines.append("(* Step 4: Unrolled 8x8 Measurement Output Propagation (y_model = C*x_pred + D*u) *)")
    for r in range(1, 9):
        lines.append(f"rY_Model_{r} :=")
        for c in range(1, 9):
            prefix = "    " if c == 1 else "  + "
            lines.append(f"{prefix}(rC_{r}_{c} * rX_Pred_{c})")
        for c in range(1, 5):
            lines.append(f"  + (rD_{r}_{c} * rU_Ctrl_{c})")
        lines[-1] = lines[-1] + ";"
        lines.append("")

    # 5. Innovation Error Residual innov = y_meas - y_model
    lines.append("(* Step 5: Observer Innovation Residual Calculation (e = y_meas - y_model) *)")
    for r in range(1, 9):
        lines.append(f"rInnov_{r} := rY_Meas_{r} - rY_Model_{r};")
    lines.append("")

    # 6. Unrolled Luenberger Observer State Correction x_hat = x_pred + L * innov
    lines.append("(* Step 6: Unrolled Luenberger Kalman Filter State Correction (x_hat = x_pred + L*innov) *)")
    for r in range(1, 9):
        lines.append(f"rX_Hat_{r} := rX_Pred_{r}")
        for c in range(1, 9):
            lines.append(f"  + (rL_Gain_{r}_{c} * rInnov_{c})")
        lines[-1] = lines[-1] + ";"
        lines.append(f"rX_State_{r} := rX_Hat_{r};")
        lines.append("")

    # 7. Physical Bounds Clamping on Estimated States
    lines.append("(* Step 7: Real-Time Physical Saturation & Boundary Clamping *)")
    lines.append("IF rX_State_1 < 1.0 THEN rX_State_1 := 1.0; ELSIF rX_State_1 > 350.0 THEN rX_State_1 := 350.0; END_IF;")
    lines.append("IF rX_State_2 < 0.0 THEN rX_State_2 := 0.0; ELSIF rX_State_2 > 600.0 THEN rX_State_2 := 600.0; END_IF;")
    lines.append("IF rX_State_3 < 0.5 THEN rX_State_3 := 0.5; ELSIF rX_State_3 > 25.0 THEN rX_State_3 := 25.0; END_IF;")
    lines.append("IF rX_State_4 < 1400.0 THEN rX_State_4 := 1400.0; ELSIF rX_State_4 > 1650.0 THEN rX_State_4 := 1650.0; END_IF;")
    lines.append("IF rX_State_5 < 5.0 THEN rX_State_5 := 5.0; ELSIF rX_State_5 > 150.0 THEN rX_State_5 := 150.0; END_IF;")
    lines.append("IF rX_State_7 < 2.0 THEN rX_State_7 := 2.0; ELSIF rX_State_7 > 45.0 THEN rX_State_7 := 45.0; END_IF;")
    lines.append("IF rX_State_8 < 0.0 THEN rX_State_8 := 0.0; ELSIF rX_State_8 > 1.0 THEN rX_State_8 := 1.0; END_IF;")
    lines.append("")
    lines.append("rEstimatedDiameter_mm         := rX_State_1;")
    lines.append("rEstimatedPullVelocity_mm_h   := rX_State_2;")
    lines.append("rEstimatedMeniscusHeight_mm   := rX_State_3;")
    lines.append("rEstimatedBulkMeltTemp_C      := rX_State_4;")
    lines.append("rEstimatedSolidAxialGrad_K_mm := rX_State_5;")
    lines.append("rEstimatedCrucibleDrop_mm     := rX_State_6;")
    lines.append("rEstimatedOxygenContent_ppma  := rX_State_7;")
    lines.append("rEstimatedCuspDampingFactor   := rX_State_8;")
    lines.append("")

    # 8. First-Principles Thermal Solidification Mechanics (Stefan condition)
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 8: STEFAN PHASE TRANSITION SOLID-LIQUID INTERFACE THERMAL BALANCE     *)")
    lines.append("(* ks * Gs - km * Gm = rho_s * Lf * v_growth                                 *)")
    lines.append("(* ========================================================================= *)")
    lines.append("rTempCalcVar1 := (rEstimatedBulkMeltTemp_C - rConst_MeltingPoint_C) / 12.5; (* Liquid gradient Gm [K/mm] *)")
    lines.append("IF rTempCalcVar1 < 0.1 THEN rTempCalcVar1 := 0.1; END_IF;")
    lines.append("")
    lines.append("rTempCalcVar2 := rConst_SolidThermCond_W_mK * (rEstimatedSolidAxialGrad_K_mm * 1000.0); (* [W/m2] *)")
    lines.append("rTempCalcVar3 := rConst_LiquidThermCond_W_mK * (rTempCalcVar1 * 1000.0); (* [W/m2] *)")
    lines.append("rTempCalcVar4 := rTempCalcVar2 - rTempCalcVar3; (* Net latent heat flux [W/m2] *)")
    lines.append("IF rTempCalcVar4 < 0.0 THEN rTempCalcVar4 := 0.0; END_IF;")
    lines.append("")
    lines.append("rTempCalcVar1 := rTempCalcVar4 / (rConst_Rho_Solid_kg_m3 * rConst_LatentHeat_J_kg); (* [m/s] *)")
    lines.append("rActualSolidificationRate_kg_h := (rTempCalcVar1 * 3600000.0); (* Temporary conversion to mm/h *)")
    lines.append("")
    lines.append("rActualSolidificationRate_kg_h :=")
    lines.append("    rConst_Rho_Solid_kg_m3")
    lines.append("  * 3.14159265")
    lines.append("  * ((rEstimatedDiameter_mm * 0.0005) * (rEstimatedDiameter_mm * 0.0005))")
    lines.append("  * (rActualSolidificationRate_kg_h * 0.001); (* Solidification rate [kg/h] *)")
    lines.append("")

    # 9. Mullins-Sekerka Morphological Interface Stability
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 9: HURLE-MULLINS-SEKERKA MORPHOLOGICAL INTERFACE STABILITY CRITERION *)")
    lines.append("(* ========================================================================= *)")
    lines.append("rTempCalcVar1 := 0.85; (* Liquidus slope factor for dopant / oxygen [K/ppma] *)")
    lines.append("rTempCalcVar2 := (rTempCalcVar1 * rEstimatedOxygenContent_ppma * (1.0 - rConst_SegregCoeffOxygen)) / (rConst_SegregCoeffOxygen * rConst_DiffusivityOxygen_cm2_s * 100.0);")
    lines.append("rTempCalcVar3 := (rConst_SolidThermCond_W_mK + rConst_LiquidThermCond_W_mK) / (2.0 * rConst_LiquidThermCond_W_mK);")
    lines.append("rTempCalcVar4 := rTempCalcVar2 * rTempCalcVar3; (* Stability critical ratio [K*s/mm2] *)")
    lines.append("")

    # 10. Voronkov Point Defect Criterion (v / Gs)
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 10: VORONKOV POINT DEFECT REGIME CALCULATION (v / Gs)                *)")
    lines.append("(* ========================================================================= *)")
    lines.append("rTempCalcVar1 := rEstimatedPullVelocity_mm_h / 60.0; (* [mm/min] *)")
    lines.append("IF rEstimatedSolidAxialGrad_K_mm > 0.5 THEN")
    lines.append("    rVoronkovDefectRatio := rTempCalcVar1 / rEstimatedSolidAxialGrad_K_mm; (* [mm2/min/K] *)")
    lines.append("ELSE")
    lines.append("    rVoronkovDefectRatio := 0.134;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("IF rVoronkovDefectRatio > rConst_VoronkovCrit_mm2_min_K THEN")
    lines.append("    bVacancyDefectDominant := TRUE;   (* Vacancy-rich COP regime *)")
    lines.append("ELSE")
    lines.append("    bVacancyDefectDominant := FALSE;  (* Interstitial-rich A/B swirl regime *)")
    lines.append("END_IF;")
    lines.append("")

    # 11. Laplace-Young Capillary Meniscus Equation
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 11: DYNAMIC LAPLACE-YOUNG CAPILLARY MENISCUS PROFILE                *)")
    lines.append("(* ========================================================================= *)")
    lines.append("rTempCalcVar1 := SQRT((2.0 * rConst_SurfaceTension_N_m) / (rConst_Rho_Liquid_kg_m3 * rConst_Gravity_m_s2)) * 1000.0; (* Capillary length [mm] *)")
    lines.append("rTempCalcVar2 := rTempCalcVar1 * SQRT(1.0 - SIN(rConst_GrowthContactAngle_deg * 3.14159265 / 180.0)); (* h_eq [mm] *)")
    lines.append("rDiameterTrackingError_mm := rRecipeTargetDiameter_mm - rEstimatedDiameter_mm;")
    lines.append("")

    # 12. Crucible Melt Level Drop & Geometric Compensation
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 12: CRUCIBLE MELT LEVEL DROP & MASS BALANCE COMPENSATION             *)")
    lines.append("(* ========================================================================= *)")
    lines.append("rTempCalcVar1 := (rEstimatedDiameter_mm * 0.5) / 406.4; (* Ratio R_xtal / R_cruc *)")
    lines.append("rTempCalcVar2 := (rConst_Rho_Solid_kg_m3 / rConst_Rho_Liquid_kg_m3) * (rTempCalcVar1 * rTempCalcVar1);")
    lines.append("rCrucibleLiftVelocityCmd_mm_h := rEstimatedPullVelocity_mm_h * (rTempCalcVar2 / (1.0 - rTempCalcVar2));")
    lines.append("")
    lines.append("rCurrentIngotLength_mm := rVotedSeedPosition_mm;")
    lines.append("rCurrentCrystalWeight_kg :=")
    lines.append("    rConst_Rho_Solid_kg_m3")
    lines.append("  * 3.14159265")
    lines.append("  * ((rEstimatedDiameter_mm * 0.0005) * (rEstimatedDiameter_mm * 0.0005))")
    lines.append("  * (rCurrentIngotLength_mm * 0.001);")
    lines.append("rRemainingSiliconMelt_kg := rVotedCrucibleWeight_kg - 85.0;")
    lines.append("IF rRemainingSiliconMelt_kg < 0.0 THEN rRemainingSiliconMelt_kg := 0.0; END_IF;")
    lines.append("")

    # 13. Hydrodynamic Transport Dimensionless Numbers
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 13: CZOCHRALSKI HYDRODYNAMIC TRANSPORT DIMENSIONLESS NUMBERS         *)")
    lines.append("(* Marangoni Number (Ma), Hartmann Number (Ha), Grashof Number (Gr)          *)")
    lines.append("(* ========================================================================= *)")
    lines.append("(* Marangoni Number: Ma = (-dgamma/dT * deltaT * L) / (mu * alpha) *)")
    lines.append("(* For silicon: dgamma/dT = -0.00028 N/(m*K), deltaT = T_melt - Tm *)")
    lines.append("rTempCalcVar1 := ABS(rEstimatedBulkMeltTemp_C - rConst_MeltingPoint_C); (* Delta T [K] *)")
    lines.append("rTempCalcVar2 := (0.00028 * rTempCalcVar1 * 0.4064) / (rConst_DynamicViscosity_Pa_s * 0.000025); (* Thermal diffusivity alpha = 2.5e-5 m2/s *)")
    lines.append("rMarangoniNumber := rTempCalcVar2;")
    lines.append("")
    lines.append("(* Hartmann Number: Ha = B0 * R_crucible * SQRT(sigma_e / mu) *)")
    lines.append("(* Quantifies magnetic Lorentz damping against buoyant/thermocapillary melt eddies *)")
    lines.append("rTempCalcVar3 := SQRT(rConst_ElecConductivity_S_m / rConst_DynamicViscosity_Pa_s); (* SQRT(1.25e6 / 7.5e-4) = 40,824 *)")
    lines.append("rHartmannNumber := rCuspMagneticCenterFlux_T * 0.4064 * rTempCalcVar3;")
    lines.append("")
    lines.append("(* Grashof Number: Gr = (g * beta * deltaT * R_c^3) / nu^2 *)")
    lines.append("(* Kinematic viscosity nu = mu / rho_L = 7.5e-4 / 2570 = 2.92e-7 m2/s *)")
    lines.append("(* Volumetric thermal expansion beta = 1.4e-4 1/K *)")
    lines.append("rTempCalcVar4 := (rConst_Gravity_m_s2 * 0.00014 * rTempCalcVar1 * (0.4064 * 0.4064 * 0.4064)) / (0.000000292 * 0.000000292);")
    lines.append("rGrashofNumber := rTempCalcVar4;")
    lines.append("")

    # 14. Thermo-Mechanical Thermal Stress & Dislocation Slip Kinetics
    lines.append("(* ========================================================================= *)")
    lines.append("(* Step 14: INGOT THERMO-MECHANICAL ELASTIC STRESS & DISLOCATION CRACK RISK   *)")
    lines.append("(* Thermal stress: sigma_th = (E * alpha_th / (1 - nu)) * Delta_T_radial      *)")
    lines.append("(* Prevents thermal stress fracture during shoulder flaring and tail-out     *)")
    lines.append("(* ========================================================================= *)")
    lines.append("(* Estimated radial temperature difference across 300 mm ingot core-to-surface *)")
    lines.append("rTempCalcVar1 := rEstimatedSolidAxialGrad_K_mm * (rEstimatedDiameter_mm * 0.12); (* Radial Delta T [K] *)")
    lines.append("rTempCalcVar2 := (rConst_YoungsModulus_GPa * 1000.0 * rConst_ThermalExpCoeff_1_K) / (1.0 - rConst_PoissonRatio); (* Elastic factor [MPa/K] *)")
    lines.append("rCalculatedThermalStress_MPa := rTempCalcVar2 * rTempCalcVar1; (* Principal thermal stress [MPa] *)")
    lines.append("")
    lines.append("(* Critical resolved shear stress for silicon {111}<110> slip systems ~ 35.0 MPa at 1000 C *)")
    lines.append("IF rCalculatedThermalStress_MPa > 35.0 THEN")
    lines.append("    bAlarm_StructureLossDislocation_H_Active := TRUE;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase3_observer()
    print(f"Generated Phase 3 Observer: {len(code):,} characters, {len(code.splitlines())} lines.")
