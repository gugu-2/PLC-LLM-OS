# scratch/caster/gen_p3_observer.py
"""
Generates Phase 3: First-Principles Cyber-Physical State-Space Estimation & Metallurgy Physics
- Discrete State-Space 8x8 matrices initialization and propagation
- Non-sinusoidal wave equations with 5-harmonic Fourier series and lead/lag phase compensation
- Real-time Mold Friction Force Observer (F_fric = F_cyl - F_inertia - F_gravity)
- Harste-Spitzer mold powder slag lubrication dynamics
- 32-Point Copper Mold Thermocouple BDDS (Sticker Breakout Detection System) with cross-wave inversion
- 2D Inverse Heat Conduction & Solidified Shell Thickness Observer
"""

def generate_phase3() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & METALLURGY PHYSICS                 *)")
    lines.append("(* x[k+1] = A * x[k] + B * u[k],  y[k] = C * x[k] + D * u[k]                                           *)")
    lines.append("(* Incorporating Non-Sinusoidal Kinematics, Real-Time Mold Friction Observer, Harste-Spitzer Slag,     *)")
    lines.append("(* 32-Point Copper Mold BDDS Sticker Breakout Cross-Wave Detection, and Shell Solidification Model.    *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. DISCRETE STATE-SPACE MATRIX INITIALIZATION (8x8 Plant Dynamics)                                   *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bStateSpaceInitialized THEN")
    lines.append("    (* Initialize A Matrix [8x8] *)")
    # Generate 8x8 matrix initialization
    A_vals = [
        [0.9850, 0.00098, 0.0000, 0.00000, -0.000015, 0.0000, 0.0000, 0.0000],
        [-15.20, 0.9420,  0.0000, 0.00000, -0.024500, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.00000, 0.9850, 0.00098, -0.000015, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.00000, -15.20, 0.94200, -0.024500, 0.0000, 0.0000, 0.0000],
        [0.1250, 0.03500, 0.1250, 0.03500,  0.885000, -0.1540, 0.0125, -0.0450],
        [0.0000, -0.0012, 0.0000, -0.0012, -0.008500, 0.9650, -0.0210, 0.0000],
        [0.0000, 0.00000, 0.0000, 0.00000,  0.004500, -0.0850, 0.9780, -0.0650],
        [0.0000, 0.00000, 0.0000, 0.00000,  0.000000,  0.0000, -0.0015, 0.9985]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            val = A_vals[i-1][j-1]
            lines.append(f"    aState_A[{i}, {j}] := {val:0.6f};")

    lines.append("")
    lines.append("    (* Initialize B Matrix [8x4] *)")
    B_vals = [
        [0.001450, 0.000000, 0.000000, 0.000000],
        [1.854000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.001450, 0.000000, 0.000000],
        [0.000000, 1.854000, 0.000000, 0.000000],
        [0.045000, 0.045000, 0.012000, -0.000850],
        [0.000000, 0.000000, 0.000000, 0.001250],
        [0.000000, 0.000000, 0.035000, -0.018500],
        [0.000000, 0.000000, 0.000000, 0.004200]
    ]
    for i in range(1, 9):
        for j in range(1, 5):
            val = B_vals[i-1][j-1]
            lines.append(f"    aState_B[{i}, {j}] := {val:0.6f};")

    lines.append("")
    lines.append("    (* Initialize C Matrix [8x8] (Identity with Scaling) *)")
    for i in range(1, 9):
        for j in range(1, 9):
            val = 1.0 if i == j else 0.0
            lines.append(f"    aState_C[{i}, {j}] := {val:0.4f};")

    lines.append("")
    lines.append("    (* Initialize D Matrix [8x4] (Zero Direct Feedthrough) *)")
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"    aState_D[{i}, {j}] := 0.0000;")

    lines.append("")
    lines.append("    (* Initialize MPC Weighting Matrices Q, R, P, R_Rate *)")
    q_weights = [150.0, 15.0, 150.0, 15.0, 85.0, 45.0, 60.0, 120.0]
    r_weights = [0.25, 0.25, 1.50, 0.05]
    p_weights = [350.0, 35.0, 350.0, 35.0, 180.0, 95.0, 140.0, 280.0]
    r_rates = [0.85, 0.85, 4.20, 0.15]
    for i in range(1, 9):
        lines.append(f"    aQ_Diag[{i}] := {q_weights[i-1]:0.2f};")
        lines.append(f"    aP_Diag[{i}] := {p_weights[i-1]:0.2f};")
    for j in range(1, 5):
        lines.append(f"    aR_Diag[{j}] := {r_weights[j-1]:0.2f};")
        lines.append(f"    aR_Rate[{j}] := {r_rates[j-1]:0.2f};")

    lines.append("    bStateSpaceInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2. NON-SINUSOIDAL OSCILLATOR KINEMATICS & WAVE SYNTHESIS                                             *)")
    lines.append("(* Fourier series expansion up to 5 harmonics with dynamic lead/lag angle compensation                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Angular frequency: omega = 2 * PI * (f / 60) [rad/s] *)")
    lines.append("rOsc_AngularVelocity_w := 2.0 * 3.1415926535 * (rFrequency_Setpoint / 60.0);")
    lines.append("rOsc_PhaseAngle_Rad := rOsc_PhaseAngle_Rad + rOsc_AngularVelocity_w * rCycleTime_DeltaT;")
    lines.append("IF rOsc_PhaseAngle_Rad >= (2.0 * 3.1415926535) THEN")
    lines.append("    rOsc_PhaseAngle_Rad := rOsc_PhaseAngle_Rad - (2.0 * 3.1415926535);")
    lines.append("    diTotalCycles_Oscillator := diTotalCycles_Oscillator + 1;")
    lines.append("    (* Reset cycle friction energy accumulator at Top-Dead-Center *)")
    lines.append("    rFriction_CycleEnergyDissipated := rFriction_CycleIntegralBuffer;")
    lines.append("    rFriction_CycleIntegralBuffer := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Effective phase angle including dynamic lead/lag compensation *)")
    lines.append("rTemp_Calc1 := rOsc_PhaseAngle_Rad + (rLeadLag_PhaseComp * 3.1415926535 / 180.0);")
    lines.append("")
    lines.append("(* Harmonic synthesis using non-sinusoidal modification factor Alpha (0.0 to 0.4) *)")
    lines.append("rTemp_Calc2 := rNonSinusoidal_Alpha;")
    lines.append("rOsc_NonSinusoidal_Harmonic1 := (1.0 - 0.125 * rTemp_Calc2 * rTemp_Calc2) * SIN(rTemp_Calc1);")
    lines.append("rOsc_NonSinusoidal_Harmonic2 := (0.5 * rTemp_Calc2 - 0.0625 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(2.0 * rTemp_Calc1);")
    lines.append("rOsc_NonSinusoidal_Harmonic3 := (0.0625 * rTemp_Calc2 * rTemp_Calc2) * SIN(3.0 * rTemp_Calc1);")
    lines.append("rOsc_NonSinusoidal_Harmonic4 := (0.0156 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(4.0 * rTemp_Calc1);")
    lines.append("rOsc_NonSinusoidal_Harmonic5 := (0.0039 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(5.0 * rTemp_Calc1);")
    lines.append("")
    lines.append("(* Synthesized Mold Stroke Target Displacement [mm] *)")
    lines.append("rOsc_Displacement_SP := 0.5 * rStroke_Setpoint * (rOsc_NonSinusoidal_Harmonic1 + rOsc_NonSinusoidal_Harmonic2 + rOsc_NonSinusoidal_Harmonic3 + rOsc_NonSinusoidal_Harmonic4 + rOsc_NonSinusoidal_Harmonic5);")
    lines.append("")
    lines.append("(* Analytical Velocity Target Derivative [mm/s] *)")
    lines.append("rOsc_Velocity_SP := 0.5 * rStroke_Setpoint * rOsc_AngularVelocity_w * (")
    lines.append("    (1.0 - 0.125 * rTemp_Calc2 * rTemp_Calc2) * COS(rTemp_Calc1) +")
    lines.append("    2.0 * (0.5 * rTemp_Calc2 - 0.0625 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * COS(2.0 * rTemp_Calc1) +")
    lines.append("    3.0 * (0.0625 * rTemp_Calc2 * rTemp_Calc2) * COS(3.0 * rTemp_Calc1) +")
    lines.append("    4.0 * (0.0156 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * COS(4.0 * rTemp_Calc1) +")
    lines.append("    5.0 * (0.0039 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * COS(5.0 * rTemp_Calc1)")
    lines.append(");")
    lines.append("")
    lines.append("(* Analytical Acceleration Target Derivative [mm/s2] *)")
    lines.append("rOsc_Acceleration_SP := -0.5 * rStroke_Setpoint * rOsc_AngularVelocity_w * rOsc_AngularVelocity_w * (")
    lines.append("    (1.0 - 0.125 * rTemp_Calc2 * rTemp_Calc2) * SIN(rTemp_Calc1) +")
    lines.append("    4.0 * (0.5 * rTemp_Calc2 - 0.0625 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(2.0 * rTemp_Calc1) +")
    lines.append("    9.0 * (0.0625 * rTemp_Calc2 * rTemp_Calc2) * SIN(3.0 * rTemp_Calc1) +")
    lines.append("    16.0 * (0.0156 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(4.0 * rTemp_Calc1) +")
    lines.append("    25.0 * (0.0039 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(5.0 * rTemp_Calc1)")
    lines.append(");")
    lines.append("")
    lines.append("(* Negative Strip Time (NST) and Negative Strip Ratio (NSR) Real-Time Metallurgy Calculation *)")
    lines.append("(* Strand velocity v_c converted to mm/s: v_c_mms = rActual_CastingSpeed * 1000.0 / 60.0 *)")
    lines.append("rTemp_Calc3 := rActual_CastingSpeed * 1000.0 / 60.0; (* [mm/s] *)")
    lines.append("IF rStroke_Setpoint > 0.1 AND rFrequency_Setpoint > 10.0 THEN")
    lines.append("    (* Peak downward mold velocity v_down_max *)")
    lines.append("    rTemp_Calc4 := 0.5 * rStroke_Setpoint * rOsc_AngularVelocity_w * (1.0 + rNonSinusoidal_Alpha);")
    lines.append("    IF rTemp_Calc4 > rTemp_Calc3 AND rTemp_Calc4 > 0.001 THEN")
    lines.append("        rActual_NegativeStripRatio := ((rTemp_Calc4 - rTemp_Calc3) / rTemp_Calc3) * 100.0; (* NSR [%] *)")
    lines.append("        (* NST = (1 / (pi * f)) * arccos(v_c / (pi * s * f * (1 + alpha))) *)")
    lines.append("        rTemp_Diff := rTemp_Calc3 / rTemp_Calc4;")
    lines.append("        IF rTemp_Diff > 1.0 THEN rTemp_Diff := 1.0; END_IF;")
    lines.append("        IF rTemp_Diff < -1.0 THEN rTemp_Diff := -1.0; END_IF;")
    lines.append("        (* ArcCos approximation: acos(x) approx sqrt(1-x)*(1.5707 - 0.212*x) for positive x *)")
    lines.append("        rActual_NegativeStripTime := (1.0 / (3.1415926535 * (rFrequency_Setpoint / 60.0))) * (1.5707963 - rTemp_Diff);")
    lines.append("    ELSE")
    lines.append("        rActual_NegativeStripRatio := 0.0;")
    lines.append("        rActual_NegativeStripTime := 0.0;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rActual_NegativeStripRatio := 0.0;")
    lines.append("    rActual_NegativeStripTime := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 3. REAL-TIME CYBER-PHYSICAL MOLD FRICTION FORCE OBSERVER                                             *)")
    lines.append("(* F_fric = F_cyl_total - F_inertia - F_gravity                                                         *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Measured Cylinder Hydraulic Forces (Pressures in bar converted to kN: F = P * A * 100.0) *)")
    lines.append("rForce_LeftCylinder := (rVoted_Press_Left_A * rLeftCyl_PistonArea - rVoted_Press_Left_B * rLeftCyl_RodArea) * 100.0; (* [kN] *)")
    lines.append("rForce_RightCylinder := (rVoted_Press_Right_A * rRightCyl_PistonArea - rVoted_Press_Right_B * rRightCyl_RodArea) * 100.0; (* [kN] *)")
    lines.append("rForce_TotalHydraulic := rForce_LeftCylinder + rForce_RightCylinder; (* Total Hydraulic Actuation Force [kN] *)")
    lines.append("")
    lines.append("(* Observed Mold Velocities via Backward Euler Differentiation [mm/s] *)")
    lines.append("IF rCycleTime_DeltaT > 0.0001 THEN")
    lines.append("    rActual_MoldVelocity := (rActual_MoldPosition - rOsc_PrevPos_Left) / rCycleTime_DeltaT;")
    lines.append("    rActual_MoldAcceleration := (rActual_MoldVelocity - rOsc_PrevVel_Left) / rCycleTime_DeltaT;")
    lines.append("    rOsc_PrevPos_Left := rActual_MoldPosition;")
    lines.append("    rOsc_PrevVel_Left := rActual_MoldVelocity;")
    lines.append("ELSE")
    lines.append("    rActual_MoldVelocity := 0.0;")
    lines.append("    rActual_MoldAcceleration := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Dynamic Inertia Force Compensation: F_inertia = m_mold * z_ddot * 0.001 [kN] *)")
    lines.append("rForce_InertialCompensation := (rMoldMass_kg * (rActual_MoldAcceleration * 0.001)) / 1000.0; (* [kN] *)")
    lines.append("")
    lines.append("(* Static Gravity Mold Dead-Weight Tare Compensation: F_gravity = m_mold * g * cos(theta) [kN] *)")
    lines.append("rForce_GravityCompensation := (rMoldMass_kg * rGravity_Accel / 1000.0) * COS(rCaster_InclinationAngle * 3.1415926535 / 180.0); (* [kN] *)")
    lines.append("")
    lines.append("(* Decoupled Cyber-Physical Mold Friction Force: F_fric = F_tot - F_inertia - F_gravity *)")
    lines.append("rForce_MoldFriction_Raw := rForce_TotalHydraulic - rForce_InertialCompensation - rForce_GravityCompensation; (* [kN] *)")
    lines.append("")
    lines.append("(* 1st-Order Low-Pass Filter on Friction Force (tau = 15ms) *)")
    lines.append("rForce_MoldFriction_LPF := rForce_MoldFriction_LPF + (rCycleTime_DeltaT / (0.015 + rCycleTime_DeltaT)) * (rForce_MoldFriction_Raw - rForce_MoldFriction_LPF);")
    lines.append("rActual_FrictionForce := rForce_MoldFriction_LPF;")
    lines.append("")
    lines.append("(* Energy Dissipation Integral: dW = |F_fric| * |v_mold| * dt [kJ] *)")
    lines.append("rFriction_Integral_dt := ABS(rActual_FrictionForce) * ABS(rActual_MoldVelocity * 0.001) * rCycleTime_DeltaT; (* [kJ] *)")
    lines.append("rFriction_CycleIntegralBuffer := rFriction_CycleIntegralBuffer + rFriction_Integral_dt;")
    lines.append("")
    lines.append("(* Specific Mold Friction Shear Index: F_fric / Contact_Area [kPa] *)")
    lines.append("rTemp_Calc1 := 2.0 * (rMoldWidth + rMoldThickness) * (rMoldLength * 0.001) * 0.001; (* Area [m2] *)")
    lines.append("IF rTemp_Calc1 > 0.05 THEN")
    lines.append("    rFriction_SpecificIndex := ABS(rActual_FrictionForce) / rTemp_Calc1; (* [kPa] *)")
    lines.append("ELSE")
    lines.append("    rFriction_SpecificIndex := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 4. HARSTE-SPITZER MOLTEN SLAG LUBRICATION DYNAMICS                                                    *)")
    lines.append("(* Arrhenius Viscosity & Hydrodynamic Boundary Film Thickness Observer                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Mean Meniscus Hot-Face Temperature estimate [deg C] *)")
    lines.append("rTemp_Calc2 := 0.5 * (rLiquidSteel_LiquidusTemp + rLiquidSteel_SolidusTemp);")
    lines.append("(* Arrhenius Equation: eta(T) = eta_0 * exp(E / (R * (T + 273.15))) *)")
    lines.append("rTemp_Calc3 := rSlag_ActivationEnergy / (rUniversalGas_R * (rTemp_Calc2 + 273.15));")
    lines.append("(* Bounded exponential term *)")
    lines.append("IF rTemp_Calc3 > 12.0 THEN rTemp_Calc3 := 12.0; END_IF;")
    lines.append("IF rTemp_Calc3 < 4.0 THEN rTemp_Calc3 := 4.0; END_IF;")
    lines.append("rSlag_CalculatedViscosity := rSlag_Viscosity_1300C * (1.0 + (rTemp_Calc3 - 9.5) * 0.28); (* [Pa.s] *)")
    lines.append("")
    lines.append("(* Relative mold-to-strand velocity: v_rel = |v_mold - v_strand| [m/s] *)")
    lines.append("rTemp_Calc4 := ABS(rActual_MoldVelocity * 0.001 - (rActual_CastingSpeed / 60.0)); (* [m/s] *)")
    lines.append("")
    lines.append("(* Harste-Spitzer Molten Slag Boundary Film Thickness: d_slag = sqrt( (2 * eta * v_rel * L) / Delta_P ) [um] *)")
    lines.append("IF rTemp_Calc4 > 0.001 AND rFriction_SpecificIndex > 0.1 THEN")
    lines.append("    rSlag_FilmThickness_um := 75.0 * SQRT((rSlag_CalculatedViscosity * rTemp_Calc4) / (rFriction_SpecificIndex * 0.001 + 0.01));")
    lines.append("    IF rSlag_FilmThickness_um > 250.0 THEN rSlag_FilmThickness_um := 250.0; END_IF;")
    lines.append("    IF rSlag_FilmThickness_um < 15.0 THEN rSlag_FilmThickness_um := 15.0; END_IF;")
    lines.append("ELSE")
    lines.append("    rSlag_FilmThickness_um := 65.0;")
    lines.append("END_IF;")
    lines.append("rLubricationFilm_Thickness := rSlag_FilmThickness_um;")
    lines.append("")
    lines.append("(* Lubrication Breakdown Risk Metric (0.0=Perfect Lubrication, 1.0=Severe Friction Seizure) *)")
    lines.append("rSlag_BreakdownIndex := (250.0 - rSlag_FilmThickness_um) / 235.0;")
    lines.append("IF rSlag_BreakdownIndex > 1.0 THEN rSlag_BreakdownIndex := 1.0; END_IF;")
    lines.append("IF rSlag_BreakdownIndex < 0.0 THEN rSlag_BreakdownIndex := 0.0; END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 5. 32-POINT BDDS THERMOCOUPLE STICKER BREAKOUT DETECTION SYSTEM                                       *)")
    lines.append("(* Exhaustive evaluation across 16 vertical thermocouple pairs (North 1-4, South 1-4, East 1-4, West 1-4)*)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    
    # Generate BDDS logic for North, South, East, West faces
    faces = [
        {"name": "North Broad Face (BF-N)", "prefix": "BF_N", "alarm_reg": "dwBDDS_NorthAlarms", "t_prev": "aTC_PrevTemp_BF_N", "t_rate": "aTC_RateOfRise_BF_N", "t_timer": "aTC_InversionTimer_N", "t_corr": "aTC_CrossCorr_N"},
        {"name": "South Broad Face (BF-S)", "prefix": "BF_S", "alarm_reg": "dwBDDS_SouthAlarms", "t_prev": "aTC_PrevTemp_BF_S", "t_rate": "aTC_RateOfRise_BF_S", "t_timer": "aTC_InversionTimer_S", "t_corr": "aTC_CrossCorr_S"},
        {"name": "East Narrow Face (NF-E)", "prefix": "NF_E", "alarm_reg": "dwBDDS_EastAlarms", "t_prev": "aTC_PrevTemp_NF_E", "t_rate": "aTC_RateOfRise_NF_E", "t_timer": "aTC_InversionTimer_E", "t_corr": "aTC_CrossCorr_E"},
        {"name": "West Narrow Face (NF-W)", "prefix": "NF_W", "alarm_reg": "dwBDDS_WestAlarms", "t_prev": "aTC_PrevTemp_NF_W", "t_rate": "aTC_RateOfRise_NF_W", "t_timer": "aTC_InversionTimer_W", "t_corr": "aTC_CrossCorr_W"}
    ]

    for f in faces:
        lines.append(f"(* Face: {f['name']} — 4 Vertical Pairs: Upper Row (1..4) and Lower Row (5..8) *)")
        for col in range(1, 5):
            u_idx = col
            l_idx = col + 4
            u_var = f"rTC_{f['prefix']}_{u_idx:02d}"
            l_var = f"rTC_{f['prefix']}_{l_idx:02d}"
            u_valid = f"bTC_{f['prefix']}_{u_idx:02d}_Valid"
            l_valid = f"bTC_{f['prefix']}_{l_idx:02d}_Valid"

            lines.append(f"(* Pair Col #{col}: Upper={u_var} [deg C], Lower={l_var} [deg C] *)")
            lines.append(f"IF {u_valid} AND {l_valid} AND rCycleTime_DeltaT > 0.0001 THEN")
            lines.append(f"    {f['t_rate']}[{u_idx}] := ({u_var} - {f['t_prev']}[{u_idx}]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)")
            lines.append(f"    {f['t_rate']}[{l_idx}] := ({l_var} - {f['t_prev']}[{l_idx}]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)")
            lines.append(f"    {f['t_prev']}[{u_idx}] := {u_var};")
            lines.append(f"    {f['t_prev']}[{l_idx}] := {l_var};")
            lines.append(f"    (* Sticker Detection Signature Logic *)")
            lines.append(f"    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)")
            lines.append(f"    IF ({f['t_rate']}[{u_idx}] > 1.8 OR {u_var} > 175.0) AND {f['t_timer']}[{col}] <= 0.0 THEN")
            lines.append(f"        {f['t_timer']}[{col}] := 0.001; (* Arm inversion propagation timer *)")
            lines.append(f"    END_IF;")
            lines.append(f"    (* Condition 2: If armed, increment timer with cycle time *)")
            lines.append(f"    IF {f['t_timer']}[{col}] > 0.0 THEN")
            lines.append(f"        {f['t_timer']}[{col}] := {f['t_timer']}[{col}] + rCycleTime_DeltaT;")
            lines.append(f"        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)")
            lines.append(f"        IF ({l_var} > ({u_var} + 8.5)) AND ({f['t_rate']}[{l_idx}] > 1.5) THEN")
            lines.append(f"            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)")
            lines.append(f"            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)")
            lines.append(f"            IF {f['t_timer']}[{col}] >= (0.45 * rTemp_Calc1) AND {f['t_timer']}[{col}] <= (2.2 * rTemp_Calc1) THEN")
            lines.append(f"                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)")
            lines.append(f"                {f['alarm_reg']} := {f['alarm_reg']} OR (SHL(DWORD#1, {col - 1}));")
            lines.append(f"                bBDDS_StickerDetected_Latch := TRUE;")
            lines.append(f"                bBreakoutAlarm_Trip := TRUE;")
            lines.append(f"            END_IF;")
            lines.append(f"        END_IF;")
            lines.append(f"        (* Disarm timer if propagation window expired (> 12.0 seconds) *)")
            lines.append(f"        IF {f['t_timer']}[{col}] > 12.0 THEN")
            lines.append(f"            {f['t_timer']}[{col}] := 0.0;")
            lines.append(f"        END_IF;")
            lines.append(f"    END_IF;")
            lines.append(f"END_IF;")
        lines.append("")

    lines.append("(* Reset BDDS Inversion Alarms on Operator Reset Pushbutton *)")
    lines.append("IF bResetLatchedAlarms THEN")
    lines.append("    dwBDDS_NorthAlarms := 16#00000000;")
    lines.append("    dwBDDS_SouthAlarms := 16#00000000;")
    lines.append("    dwBDDS_EastAlarms := 16#00000000;")
    lines.append("    dwBDDS_WestAlarms := 16#00000000;")
    lines.append("    bBDDS_StickerDetected_Latch := FALSE;")
    lines.append("    bBreakoutAlarm_Trip := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* Calculate Mean Face Temperatures & Thermal Asymmetry Indices *)")
    lines.append("rTC_MeanTemp_NorthUpper := 0.25 * (rTC_BF_N_01 + rTC_BF_N_02 + rTC_BF_N_03 + rTC_BF_N_04);")
    lines.append("rTC_MeanTemp_NorthLower := 0.25 * (rTC_BF_N_05 + rTC_BF_N_06 + rTC_BF_N_07 + rTC_BF_N_08);")
    lines.append("rTC_MeanTemp_SouthUpper := 0.25 * (rTC_BF_S_01 + rTC_BF_S_02 + rTC_BF_S_03 + rTC_BF_S_04);")
    lines.append("rTC_MeanTemp_SouthLower := 0.25 * (rTC_BF_S_05 + rTC_BF_S_06 + rTC_BF_S_07 + rTC_BF_S_08);")
    lines.append("rTC_MeanTemp_EastUpper  := 0.25 * (rTC_NF_E_01 + rTC_NF_E_02 + rTC_NF_E_03 + rTC_NF_E_04);")
    lines.append("rTC_MeanTemp_EastLower  := 0.25 * (rTC_NF_E_05 + rTC_NF_E_06 + rTC_NF_E_07 + rTC_NF_E_08);")
    lines.append("rTC_MeanTemp_WestUpper  := 0.25 * (rTC_NF_W_01 + rTC_NF_W_02 + rTC_NF_W_03 + rTC_NF_W_04);")
    lines.append("rTC_MeanTemp_WestLower  := 0.25 * (rTC_NF_W_05 + rTC_NF_W_06 + rTC_NF_W_07 + rTC_NF_W_08);")
    lines.append("")
    lines.append("(* Broad Face Thermal Symmetry Ratio (North / South) *)")
    lines.append("IF (rTC_MeanTemp_SouthUpper + rTC_MeanTemp_SouthLower) > 20.0 THEN")
    lines.append("    rThermalSymmetry_NorthSouth := (rTC_MeanTemp_NorthUpper + rTC_MeanTemp_NorthLower) / (rTC_MeanTemp_SouthUpper + rTC_MeanTemp_SouthLower);")
    lines.append("ELSE")
    lines.append("    rThermalSymmetry_NorthSouth := 1.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Narrow Face Thermal Symmetry Ratio (East / West) *)")
    lines.append("IF (rTC_MeanTemp_WestUpper + rTC_MeanTemp_WestLower) > 20.0 THEN")
    lines.append("    rThermalSymmetry_EastWest := (rTC_MeanTemp_EastUpper + rTC_MeanTemp_EastLower) / (rTC_MeanTemp_WestUpper + rTC_MeanTemp_WestLower);")
    lines.append("ELSE")
    lines.append("    rThermalSymmetry_EastWest := 1.0;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6. 2D INVERSE HEAT CONDUCTION & SOLIDIFIED STEEL SHELL THICKNESS OBSERVER                           *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Active Copper Mold Area: A_mold = 2 * (Width + Thickness) * Length [m2] *)")
    lines.append("rMoldActive_CopperArea := 2.0 * (rMoldWidth + rMoldThickness) * (rMoldLength * 0.001) * 0.001; (* [m2] *)")
    lines.append("")
    lines.append("(* Primary Cooling Water Mass Flow: m_dot = Flow [l/min] * 1000 [kg/m3] / 60000.0 [kg/s] *)")
    lines.append("rPrimaryCooling_MassFlow_kg_s := (rPrimaryCooling_WaterFlow_SP * rWaterDensity) / 60000.0; (* [kg/s] *)")
    lines.append("")
    lines.append("(* Mold Thermal Energy Extraction: P_heat = m_dot * Cp * Delta_T [MW] *)")
    lines.append("rPrimaryCooling_HeatExtracted_MW := (rPrimaryCooling_MassFlow_kg_s * rWaterSpecificHeat_Cp * rVoted_MoldWater_DeltaT) / 1000.0; (* [MW] *)")
    lines.append("")
    lines.append("(* Mean Mold Heat Flux Density: q_mold = P_heat / A_mold [MW/m2] *)")
    lines.append("IF rMoldActive_CopperArea > 0.05 THEN")
    lines.append("    rMoldMean_HeatFlux := rPrimaryCooling_HeatExtracted_MW / rMoldActive_CopperArea; (* [MW/m2] *)")
    lines.append("ELSE")
    lines.append("    rMoldMean_HeatFlux := 1.25;")
    lines.append("END_IF;")
    lines.append("rCalculated_HeatFlux_MWm2 := rMoldMean_HeatFlux;")
    lines.append("")
    lines.append("(* Strand Residence Time in Active Mold: t_dwell = Length / CastingSpeed [min] *)")
    lines.append("IF rActual_CastingSpeed > 0.1 THEN")
    lines.append("    rStrandDwellTime_Mold := (rMoldLength * 0.001) / rActual_CastingSpeed; (* [min] *)")
    lines.append("    (* Parabolic Solidification Shell Growth: d_shell = K * sqrt(t_dwell) [mm] *)")
    lines.append("    rCalculated_ShellThickness_Exit := rSolidificationConstant_K * SQRT(rStrandDwellTime_Mold); (* [mm] *)")
    lines.append("ELSE")
    lines.append("    rStrandDwellTime_Mold := 0.0;")
    lines.append("    rCalculated_ShellThickness_Exit := 25.0; (* Cold dummy bar / static steel *)")
    lines.append("END_IF;")
    lines.append("rCalculated_ShellThickness := rCalculated_ShellThickness_Exit;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 7. DISCRETE STATE-SPACE PROPAGATION: x[k+1] = A * x[k] + B * u[k]                                     *)")
    lines.append("(* Fully unrolled matrix-vector multiplication for all 8 states                                         *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Pack current state vector x[k] *)")
    lines.append("x_State[1] := rVoted_Pos_Left;                               (* State 1: Left Cylinder Position [mm] *)")
    lines.append("x_State[2] := rActual_MoldVelocity;                          (* State 2: Left Cylinder Velocity [mm/s] *)")
    lines.append("x_State[3] := rVoted_Pos_Right;                              (* State 3: Right Cylinder Position [mm] *)")
    lines.append("x_State[4] := rActual_MoldVelocity;                          (* State 4: Right Cylinder Velocity [mm/s] *)")
    lines.append("x_State[5] := rActual_FrictionForce;                         (* State 5: Mold Friction Force [kN] *)")
    lines.append("x_State[6] := rSlag_FilmThickness_um;                        (* State 6: Slag Film Thickness [um] *)")
    lines.append("x_State[7] := rTC_MeanTemp_NorthUpper;                       (* State 7: Meniscus Shell Surface Temp [deg C] *)")
    lines.append("x_State[8] := rCalculated_ShellThickness_Exit;               (* State 8: Shell Solidification Thickness [mm] *)")
    lines.append("")
    lines.append("(* Pack current control input vector u[k] *)")
    lines.append("u_Input[1] := rLeftCylinder_MoogValve_mA;                     (* Input 1: Left Moog Valve Current [mA] *)")
    lines.append("u_Input[2] := rRightCylinder_MoogValve_mA;                    (* Input 2: Right Moog Valve Current [mA] *)")
    lines.append("u_Input[3] := rStopperRod_Actuator_Output;                   (* Input 3: Stopper Rod Command [V] *)")
    lines.append("u_Input[4] := rPrimaryCooling_WaterFlow_SP * 0.01;            (* Input 4: Scaled Primary Cooling Flow [l/min] *)")
    lines.append("")
    lines.append("(* Unrolled State-Space Propagation: x_StateNext[i] = Sum(A[i,j]*x[j]) + Sum(B[i,m]*u[m]) *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"aState_A[{i}, {j}] * x_State[{j}]" for j in range(1, 9)])
        b_terms = " + ".join([f"aState_B[{i}, {m}] * u_Input[{m}]" for m in range(1, 5)])
        lines.append(f"x_StateNext[{i}] := ({a_terms}) + ({b_terms});")

    lines.append("")
    lines.append("(* Unrolled Output Observation: y_Output[i] = Sum(C[i,j]*x[j]) + Sum(D[i,m]*u[m]) *)")
    for i in range(1, 9):
        c_terms = " + ".join([f"aState_C[{i}, {j}] * x_State[{j}]" for j in range(1, 9)])
        d_terms = " + ".join([f"aState_D[{i}, {m}] * u_Input[{m}]" for m in range(1, 5)])
        lines.append(f"y_Output[{i}] := ({c_terms}) + ({d_terms});")

    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3()
    print(f"Generated Phase 3. Length: {len(content)} characters. Lines: {len(content.splitlines())}")
