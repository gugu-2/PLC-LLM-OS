# scratch/injection_molding_4500ton/part3_phase2_observer.py
"""
Part 3: Phase 2 — First-Principles Cyber-Physical Observer
Domain: Plastics & Polymer Processing (Automotive Structural Component Molding)
"""

def generate_part3():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & MELT RHEOLOGY OBSERVER")
    a(" * ====================================================================================================================")
    a(" * Cyber-Physical Modeling Components:")
    a(" *   1. 8-State Discrete State-Space Dynamic Model (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k])")
    a(" *      States: x1=ScrewPos [mm], x2=ScrewVel [mm/s], x3=HydPress [bar], x4=MeltPress [bar],")
    a(" *              x5=RunnerPress [bar], x6=CavityPress [bar], x7=MeltTemp [deg C], x8=ToggleAngle [rad]")
    a(" *      Controls: u1=ValveFlow [%], u2=ValvePress [bar], u3=ScrewTorque [Nm], u4=ClampValve [%]")
    a(" *   2. Full 8x4 Luenberger Innovation Observer Matrix Multiplication (x_est = x_pred + L*(y - y_pred))")
    a(" *   3. Cross-WLF Non-Newtonian Polymer Melt Rheology with Shift Factor & Dynamic Apparent Shear Rate")
    a(" *   4. Spencer-Gilmore Equation of State for High-Pressure Polymer Compressibility in Barrel & Manifold")
    a(" *   5. 5-Point Double Toggle Kinematic Non-Linear Mechanical Advantage Curve & Tie-Bar Strain Balancing")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # Section 2.1: Initialize State Matrices A, B, C, D, L
    a("(* Section 2.1: Initialize Discrete State-Space System Matrices *)")
    a("(* Continuous-time linear approximation discretized at DeltaT = 0.002 s *)")
    
    # Generate A matrix (8x8)
    a("(* Matrix A: State Transition Dynamics (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            if r == c:
                val = "0.9850" if r in [1, 7, 8] else ("0.9420" if r in [2, 3] else "0.9150")
            elif r == 1 and c == 2:
                val = "0.0020"  # pos = pos + vel * dt
            elif r == 2 and c == 3:
                val = "0.0145"  # vel driven by hyd pressure
            elif r == 2 and c == 4:
                val = "-0.0085" # vel opposed by melt pressure
            elif r == 3 and c == 2:
                val = "-0.0120" # back-EMF / load reaction
            elif r == 4 and c == 3:
                val = "0.0820"  # melt pressure driven by hydraulic head
            elif r == 4 and c == 5:
                val = "-0.0450" # flow into runner reduces nozzle melt press
            elif r == 5 and c == 4:
                val = "0.0420"  # runner supplied by nozzle
            elif r == 5 and c == 6:
                val = "-0.0380" # runner flow into cavity
            elif r == 6 and c == 5:
                val = "0.0360"  # cavity pressure buildup
            elif r == 7 and c == 2:
                val = "0.0045"  # viscous dissipation shear heating from screw velocity
            elif r == 8 and c == 8:
                val = "0.9920"  # toggle kinematic angle persistence
            else:
                val = "0.0000"
            a(f"rMatrix_A_{r}_{c} := {val};")

    # Generate B matrix (8x4)
    a("")
    a("(* Matrix B: Control Input Transmission (8x4) *)")
    for r in range(1, 9):
        for c in range(1, 5):
            if r == 2 and c == 1:
                val = "0.0450"  # flow valve directly drives screw velocity
            elif r == 3 and c == 2:
                val = "0.0850"  # pressure valve drives hydraulic pressure
            elif r == 4 and c == 1:
                val = "0.0210"  # flow valve increases nozzle pressurization rate
            elif r == 7 and c == 3:
                val = "0.0035"  # screw drive torque adds plasticizing shear heat
            elif r == 8 and c == 4:
                val = "0.0250"  # clamp valve rotates toggle crank angle
            else:
                val = "0.0000"
            a(f"rMatrix_B_{r}_{c} := {val};")

    # Generate C matrix (4x8)
    a("")
    a("(* Matrix C: Output Measurement Mapping (4x8) *)")
    for r in range(1, 5):
        for c in range(1, 9):
            if (r == 1 and c == 1) or (r == 2 and c == 3) or (r == 3 and c == 6) or (r == 4 and c == 8):
                val = "1.0000"
            else:
                val = "0.0000"
            a(f"rMatrix_C_{r}_{c} := {val};")

    # Generate D matrix (4x4)
    a("")
    a("(* Matrix D: Direct Feedthrough (4x4) *)")
    for r in range(1, 5):
        for c in range(1, 5):
            a(f"rMatrix_D_{r}_{c} := 0.0000;")

    # Generate L matrix (8x4) - Observer innovation gain
    a("")
    a("(* Matrix L: Luenberger Innovation Observer Gains (8x4) *)")
    for r in range(1, 9):
        for c in range(1, 5):
            if r == 1 and c == 1:
                val = "0.1500"
            elif r == 2 and c == 1:
                val = "0.0850"
            elif r == 3 and c == 2:
                val = "0.2200"
            elif r == 4 and c == 2:
                val = "0.1150"
            elif r == 5 and c == 3:
                val = "0.0950"
            elif r == 6 and c == 3:
                val = "0.2600"
            elif r == 7 and c == 2:
                val = "0.0400"
            elif r == 8 and c == 4:
                val = "0.1800"
            else:
                val = "0.0000"
            a(f"rMatrix_L_{r}_{c} := {val};")

    # Section 2.2: Measurement Ingestion & Unrolled State Prediction
    a("")
    a("(* Section 2.2: Measurement Vector Ingestion & Prior Control Assignment *)")
    a("rMeas_y1 := rTMR_ScrewPosition_Voted; (* Physical screw position measurement [mm] *)")
    a("rMeas_y2 := rTMR_HydraulicPressure_Voted; (* Physical hydraulic cylinder pressure [bar] *)")
    a("rMeas_y3 := rTMR_CavityPressure_Voted; (* Physical in-mold cavity piezo pressure [bar] *)")
    a("rMeas_y4 := rToggle_CrankAngle_rad; (* Physical toggle crank kinematic angle [rad] *)")
    a("")
    a("rControl_u1 := rValve_Injection_FlowCommand_pct; (* Control input 1: Flow spool [%] *)")
    a("rControl_u2 := rValve_Injection_PressureCommand_bar; (* Control input 2: Pilot pressure [bar] *)")
    a("rControl_u3 := rScrewDrive_TorqueLimit_Nm; (* Control input 3: Motor torque [Nm] *)")
    a("rControl_u4 := rValve_MoldClose_FlowCommand_pct; (* Control input 4: Clamp valve [%] *)")
    a("")
    a("(* Unrolled State Forward Prediction x_pred = A * x + B * u *)")
    for r in range(1, 9):
        terms_A = " + ".join([f"(rMatrix_A_{r}_{c} * rState_x{c})" for c in range(1, 9)])
        terms_B = " + ".join([f"(rMatrix_B_{r}_{c} * rControl_u{c})" for c in range(1, 5)])
        a(f"rState_x{r}_pred := {terms_A} + {terms_B};")

    # Output prediction y_pred = C * x_pred + D * u
    a("")
    a("(* Unrolled Output Prediction y_pred = C * x_pred + D * u *)")
    for r in range(1, 5):
        terms_C = " + ".join([f"(rMatrix_C_{r}_{c} * rState_x{c}_pred)" for c in range(1, 9)])
        terms_D = " + ".join([f"(rMatrix_D_{r}_{c} * rControl_u{c})" for c in range(1, 5)])
        a(f"rMeas_y{r}_pred := {terms_C} + {terms_D};")
        a(f"rMeas_y{r}_innov := rMeas_y{r} - rMeas_y{r}_pred; (* Innovation residual *)")

    # Observer Correction: x = x_pred + L * innov
    a("")
    a("(* Observer State Update: x_est = x_pred + L * (y - y_pred) *)")
    for r in range(1, 9):
        innov_terms = " + ".join([f"(rMatrix_L_{r}_{c} * rMeas_y{c}_innov)" for c in range(1, 5)])
        a(f"rState_x{r} := rState_x{r}_pred + {innov_terms};")

    # Section 2.3: Cross-WLF Polymer Melt Rheological Formulation
    a("")
    a("(* Section 2.3: Cross-WLF Non-Newtonian Polymer Melt Rheology Observer *)")
    a("(* Polymer Compound: Polypropylene / TPO Copolymer with 20% Talc Reinforcement *)")
    a("rMath_Temp1 := rState_x7 + 273.15; (* Absolute melt temperature T [K] *)")
    a("rMath_Temp2 := rCrossWLF_D2; (* Reference transition temperature D2 [K] *)")
    a("rMath_Temp3 := rMath_Temp1 - rMath_Temp2; (* Temperature difference (T - D2) [K] *)")
    a("IF rMath_Temp3 < 5.0 THEN rMath_Temp3 := 5.0; END_IF;")
    a("")
    a("(* WLF Temperature Shift Factor: a_T = EXP( -(A1 * (T - D2)) / (A2 + (T - D2)) ) *)")
    a("rMath_Temp4 := -(rCrossWLF_A1 * rMath_Temp3) / (rCrossWLF_A2 + rMath_Temp3);")
    a("IF rMath_Temp4 > 20.0 THEN rMath_Temp4 := 20.0; ELSIF rMath_Temp4 < -25.0 THEN rMath_Temp4 := -25.0; END_IF;")
    a("rMath_Temp4 := EXP(rMath_Temp4); (* Dimensionless thermal shift factor a_T [-] *)")
    a("")
    a("(* Pressure-Dependent Zero-Shear Viscosity: eta_0 = D1 * a_T * EXP(beta_p * P_melt) *)")
    a("rMath_Temp2 := rCrossWLF_Beta_p * (rState_x4 * 1.0E5); (* Piezoviscous exponential argument *)")
    a("IF rMath_Temp2 > 4.0 THEN rMath_Temp2 := 4.0; ELSIF rMath_Temp2 < -2.0 THEN rMath_Temp2 := -2.0; END_IF;")
    a("rRheo_ZeroShearViscosity_Pas := rCrossWLF_D1 * rMath_Temp4 * EXP(rMath_Temp2);")
    a("IF rRheo_ZeroShearViscosity_Pas < 50.0 THEN rRheo_ZeroShearViscosity_Pas := 50.0; END_IF;")
    a("")
    a("(* Apparent Shear Rate in Hot Runner Nozzle Gate (Radius R_gate = 3.5 mm) *)")
    a("(* Volumetric Flow Rate Q_vol = ScrewArea * ScrewVel [cm3/s] *)")
    a("(* Screw Diameter D = 165 mm -> Screw Area = 213.82 cm2 *)")
    a("rMath_Temp1 := 21.382 * rState_x2; (* Volumetric injection rate [cm3/s] *)")
    a("IF rMath_Temp1 < 0.1 THEN rMath_Temp1 := 0.1; END_IF;")
    a("rRheo_ApparentShearRate_s1 := (4.0 * (rMath_Temp1 * 1.0E-6)) / (3.14159265 * 0.0035 * 0.0035 * 0.0035); (* [1/s] *)")
    a("IF rRheo_ApparentShearRate_s1 < 1.0 THEN rRheo_ApparentShearRate_s1 := 1.0; END_IF;")
    a("")
    a("(* Cross Non-Newtonian Shear Thinning Viscosity: eta = eta_0 / (1 + (eta_0 * gamma_dot / tau_star)^(1 - n)) *)")
    a("rMath_Temp2 := (rRheo_ZeroShearViscosity_Pas * rRheo_ApparentShearRate_s1) / rCrossWLF_TauStar;")
    a("IF rMath_Temp2 > 0.001 THEN")
    a("    (* Compute power law term using natural log and exponential *)")
    a("    rMath_Temp3 := (1.0 - rCrossWLF_PowerLaw_n) * LN(rMath_Temp2);")
    a("    IF rMath_Temp3 > 15.0 THEN rMath_Temp3 := 15.0; ELSIF rMath_Temp3 < -15.0 THEN rMath_Temp3 := -15.0; END_IF;")
    a("    rRheo_DynamicViscosity_Pas := rRheo_ZeroShearViscosity_Pas / (1.0 + EXP(rMath_Temp3));")
    a("ELSE")
    a("    rRheo_DynamicViscosity_Pas := rRheo_ZeroShearViscosity_Pas;")
    a("END_IF;")
    a("")
    a("(* Dynamic Online Melt Viscosity Index Integration *)")
    a("IF iPackML_State = 5 (* Filling *) THEN")
    a("    rRheo_MeltViscosityIntegral := rRheo_MeltViscosityIntegral + (rState_x3 * rMath_DeltaT_s);")
    a("    IF (rRecipe_Dosing_TargetPosition_mm - rState_x1) > 2.0 THEN")
    a("        rActual_MeltViscosityIndex_Pas := (rRheo_MeltViscosityIntegral * 100.0) / (rRecipe_Dosing_TargetPosition_mm - rState_x1);")
    a("    END_IF;")
    a("ELSE")
    a("    IF iPackML_State = 2 (* Idle *) THEN")
    a("        rRheo_MeltViscosityIntegral := 0.0;")
    a("    END_IF;")
    a("END_IF;")

    # Section 2.4: Spencer-Gilmore Equation of State for Polymer Compressibility
    a("")
    a("(* Section 2.4: Spencer-Gilmore Polymer Melt Compressibility Observer *)")
    a("(* Equation of State: (P + P0) * (v - v0) = R * T_K *)")
    a("rMath_Temp1 := rState_x7 + 273.15; (* Absolute melt temperature [K] *)")
    a("rSG_BulkModulus_bar := rState_x4 + rSG_P0; (* Isothermal bulk modulus K_T [bar] *)")
    a("IF rSG_BulkModulus_bar > 100.0 THEN")
    a("    rSG_CompressibilityFactor := 1.0 / rSG_BulkModulus_bar; (* Dynamic compressibility [1/bar] *)")
    a("ELSE")
    a("    rSG_CompressibilityFactor := 0.00045; (* Default PP compressibility [1/bar] *)")
    a("END_IF;")
    a("")
    a("(* Specific Volume Calculation: v = v0 + (R * T_K) / (P + P0) [cm3/g] *)")
    a("rMath_Temp2 := rSG_V0 + ((rSG_R * rMath_Temp1) / rSG_BulkModulus_bar);")
    a("IF rMath_Temp2 < 0.5 THEN rMath_Temp2 := 0.5; END_IF;")
    a("")
    a("(* Total Compressed Polymer Inventory in Hot Runner & Barrel Chamber *)")
    a("(* Hot Runner Manifold Volume = 4,200 cm3; Barrel Cushion Volume = Area * CushionPos *)")
    a("rMath_Temp3 := 4200.0 + (21.382 * rState_x1); (* Uncompressed geometrical volume [cm3] *)")
    a("rSG_MeltInventory_cm3 := rMath_Temp3 * (1.0 - (rSG_CompressibilityFactor * rState_x4));")

    # Section 2.5: Toggle Mechanism Kinematics & Force Amplification
    a("")
    a("(* Section 2.5: 5-Point Double Toggle Kinematics & Platen Force Amplification *)")
    a("(* Mechanical Advantage mu(theta) = 1.0 / (SIN(theta) + mu_fric * COS(theta)) *)")
    a("rToggle_CrankAngle_rad := rState_x8;")
    a("IF rToggle_CrankAngle_rad < 0.015 THEN")
    a("    rToggle_CrankAngle_rad := 0.015; (* Mechanical dead-center singularity clamp *)")
    a("ELSIF rToggle_CrankAngle_rad > 0.850 THEN")
    a("    rToggle_CrankAngle_rad := 0.850; (* Fully open toggle clamp angle *)")
    a("END_IF;")
    a("")
    a("(* Kinematic Force Amplification Ratio Calculation *)")
    a("rMath_Temp1 := SIN(rToggle_CrankAngle_rad) + (0.045 * COS(rToggle_CrankAngle_rad)); (* Friction coefficient 0.045 *)")
    a("IF rMath_Temp1 > 0.01 THEN")
    a("    rToggle_MechAdvantage := 1.85 / rMath_Temp1; (* Linkage ratio factor *)")
    a("ELSE")
    a("    rToggle_MechAdvantage := 35.0; (* Peak toggle amplification clamp *)")
    a("END_IF;")
    a("")
    a("(* Clamping Cylinder Hydraulic Thrust Force: F_cyl = P_cyl * A_piston [kN] *)")
    a("(* Twin Clamping Cylinders: Bore = 320 mm -> Total Area = 1,608 cm2 *)")
    a("rToggle_CylinderForce_kN := (rTMR_HydraulicPressure_Voted * 160.8) * 0.1; (* Hydraulic force [kN] *)")
    a("rToggle_TheoreticalClampingForce_kN := rToggle_CylinderForce_kN * rToggle_MechAdvantage;")
    a("")
    a("(* Tie-Bar Column Elastic Tensile Strain Balancing (4 Tie-Bars) *)")
    a("rTieBar_TotalStrain_um_m := (rTieBar01_Strain_um_m + rTieBar02_Strain_um_m + rTieBar03_Strain_um_m + rTieBar04_Strain_um_m) * 0.25;")
    a("rActual_ClampingTonnage_kN := (rTieBar_TotalStrain_um_m * 45000.0) / 750.0; (* 750 um/m corresponds to 45 MN *)")
    a("")
    a("(* Platen Asymmetric Bending Moment Imbalance *)")
    a("rMath_Temp1 := (rTieBar01_Strain_um_m + rTieBar02_Strain_um_m) - (rTieBar03_Strain_um_m + rTieBar04_Strain_um_m); (* Top-Bottom delta *)")
    a("rMath_Temp2 := (rTieBar01_Strain_um_m + rTieBar03_Strain_um_m) - (rTieBar02_Strain_um_m + rTieBar04_Strain_um_m); (* Left-Right delta *)")
    a("rTieBar_BendingMoment_kN_m := SQRT((rMath_Temp1 * rMath_Temp1) + (rMath_Temp2 * rMath_Temp2)) * 0.85;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p3 = generate_part3()
    print(f"Part 3 generated successfully! Length: {len(p3)} characters, {p3.count('\n')} lines.")
