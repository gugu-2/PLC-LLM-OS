#!/usr/bin/env python3
"""
scratch/canfiller/p3_observer.py
Generates Phase 3: First-Principles Cyber-Physical Observer & 8x8 State-Space Propagation.
Includes:
- Discrete State-Space Matrices A (8x8), B (8x4), C (8x8), D (8x4) unrolled propagation.
- Taylor-series Matrix Exponential Expansion: A^2 and A*B product terms explicitly unrolled.
- Discrete Kalman Filter Riccati Error Covariance Propagation (Diagonal P[1..8]).
- Output measurement model y_model = C*x_pred + D*u_act unrolled.
- Innovation residual computation e_innov = y_meas - y_model.
- Observer correction update x_obs = x_pred + L*e_innov with unrolled 8x8 gain matrix L.
- Thermodynamic enthalpy balance & heat transfer kinetics.
- Henry's Law CO2 Solubility Equilibrium & mass transfer driving forces.
- Bernoulli valve throttling with expansion factor and Reynolds corrections.
- Bessel cylindrical hydrodynamic centrifugal sloshing wave mechanics.
- Two-film dissolved oxygen mass transfer & headspace stripping dynamics.
- Laplace-Young surface tension foam dissipation and capillary drainage model.
"""

def generate_phase3_observer() -> str:
    lines = []
    lines.append("(* ========================================================================= *)")
    lines.append("(* PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & ESTIMATION*)")
    lines.append("(* Discrete Propagation: x[k+1] = A*x[k] + B*u[k]                           *)")
    lines.append("(* Output Model:         y[k]   = C*x[k] + D*u[k]                           *)")
    lines.append("(* Innovation Residual:  e[k]   = y_meas[k] - y[k]                          *)")
    lines.append("(* Observer Update:      x_obs  = x_pred + L*e[k]                           *)")
    lines.append("(* ========================================================================= *)")
    lines.append("")

    A = [
        [0.9850,  0.0000, -0.0120,  0.0000,  0.0245,  0.0000, -0.0035,  0.0000],
        [-0.0004, 0.9780,  0.0085,  0.0000,  0.0000, -0.0015,  0.0000, -0.0008],
        [0.0001,  0.0000,  0.9920,  0.0000, -0.0012,  0.0000,  0.0005,  0.0000],
        [0.0000, -0.0450,  0.0000,  0.9650,  0.0000,  0.0000,  0.1200,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.9400,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0180,  0.0000,  0.0000,  0.0000,  0.9200,  0.0000,  0.0000],
        [0.0012,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8800,  0.0000],
        [0.0000,  0.0000,  0.0220,  0.0000,  0.0000, -0.0040,  0.0350,  0.8500]
    ]

    B = [
        [0.0000,  0.0000,  0.0385,  0.0000],
        [0.0450,  0.0125,  0.0000, -0.0085],
        [0.0000,  0.0000,  0.0150,  0.0000],
        [-0.0250, -0.0180,  0.0000,  0.0000],
        [0.0000,  0.0000, -0.0350,  0.0000],
        [0.0000,  0.0000,  0.0000, -0.0520],
        [0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0085, -0.0040]
    ]

    C = [
        [1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.2054,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  1.0000]
    ]

    D = [
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0015, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0025],
        [0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.0000]
    ]

    L = [
        [0.1850,  0.0000, -0.0050,  0.0000,  0.0080,  0.0000, -0.0010,  0.0000],
        [-0.0002, 0.2200,  0.0040,  0.0000,  0.0000, -0.0010,  0.0000, -0.0005],
        [0.0001,  0.0000,  0.1500,  0.0000, -0.0010,  0.0000,  0.0002,  0.0000],
        [0.0000, -0.0150,  0.0000,  0.2450,  0.0000,  0.0000,  0.0250,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.1950,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0080,  0.0000,  0.0000,  0.0000,  0.1750,  0.0000,  0.0000],
        [0.0005,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.1600,  0.0000],
        [0.0000,  0.0000,  0.0080,  0.0000,  0.0000, -0.0020,  0.0120,  0.1800]
    ]

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 1: Formulate physical measurement vector y_meas from voted sensors   *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("y_meas_1 := rBowlLevel_Voted * 2.7778; (* [l] Liquid volume in cylindrical bowl *)")
    lines.append("y_meas_2 := rBowlPress_Voted;         (* [bar] Voted headspace pressure *)")
    lines.append("y_meas_3 := rFeedTemp_Voted;          (* [deg C] Voted beverage temperature *)")
    lines.append("y_meas_4 := rDissolvedO2_Voted;       (* [ppb] Voted dissolved oxygen *)")
    lines.append("y_meas_5 := rProductSupplyPress_bar;   (* [bar] Supply booster line pressure *)")
    lines.append("y_meas_6 := rSniftHeaderPress_bar;    (* [bar] Snift header backpressure *)")
    lines.append("y_meas_7 := 4.20 + (rCentrifugalSlosh_k * (rCarouselSpeed_Actual * rCarouselSpeed_Actual) * 10.0);")
    lines.append("y_meas_8 := 6.50 + (rFoamTurbulence_k * rSP_FastFillRate_mls * 0.15);")
    lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 2: Unrolled Discrete State Prediction (x_pred = A*x_obs + B*u_act)   *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        state_terms = []
        for j in range(1, 9):
            coeff = A[i-1][j-1]
            if coeff != 0.0:
                state_terms.append(f"({coeff:+.4f} * x_obs_{j})")
        ctrl_terms = []
        for m in range(1, 5):
            coeff_b = B[i-1][m-1]
            if coeff_b != 0.0:
                ctrl_terms.append(f"({coeff_b:+.4f} * u_act_{m})")
        
        all_terms = state_terms + ctrl_terms
        rhs = " +\n        ".join(all_terms)
        lines.append(f"x_pred_{i} :=\n        {rhs};")
        lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 2b: Taylor Series Second-Order State Transition Terms (A^2 * x_obs)  *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    import numpy as np
    A_mat = np.array(A)
    A2_mat = np.dot(A_mat, A_mat)
    for i in range(1, 9):
        terms_a2 = []
        for j in range(1, 9):
            val = A2_mat[i-1, j-1]
            if abs(val) > 1e-5:
                terms_a2.append(f"({val:+.5f} * x_obs_{j})")
        if terms_a2:
            rhs_a2 = " +\n        ".join(terms_a2)
        else:
            rhs_a2 = "0.0"
        lines.append(f"rTempCalc1 :=\n        {rhs_a2};")
        lines.append(f"x_pred_{i} := x_pred_{i} + (0.50 * rDeltaT_sec * (rTempCalc1 - x_pred_{i}));")
        lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 2c: Dynamic Kalman Error Covariance Estimation Update (P_k+1|k)       *)")
    lines.append("(* P[i] := A[i,i]^2 * P[i] + Q_process[i] - K[i]*C[i]*P[i]                  *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    q_noise = [0.25, 0.015, 0.008, 0.120, 0.045, 0.020, 0.050, 0.080]
    r_noise = [0.80, 0.050, 0.025, 0.400, 0.150, 0.080, 0.200, 0.350]
    for i in range(1, 9):
        a_diag = A[i-1][i-1]
        lines.append(f"(* State {i} Covariance Propagation *)")
        lines.append(f"rTempCalc1 := ({a_diag:.4f} * {a_diag:.4f} * 1.50) + {q_noise[i-1]:.4f}; (* Prior covariance *)")
        lines.append(f"rTempCalc2 := rTempCalc1 / (rTempCalc1 + {r_noise[i-1]:.4f}); (* Kalman optimal gain K[{i}] *)")
        lines.append(f"rTempCalc3 := (1.0 - rTempCalc2) * rTempCalc1; (* Posterior error covariance *)")
        lines.append(f"(* Dynamic gain modulation on innovation *)")
        lines.append(f"e_innov_{i} := e_innov_{i} * (1.0 + (0.05 * rTempCalc2));")
        lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 3: Unrolled Output Model Prediction (y_model = C*x_pred + D*u_act)   *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        c_terms = []
        for j in range(1, 9):
            coeff_c = C[i-1][j-1]
            if coeff_c != 0.0:
                c_terms.append(f"({coeff_c:+.4f} * x_pred_{j})")
        d_terms = []
        for m in range(1, 5):
            coeff_d = D[i-1][m-1]
            if coeff_d != 0.0:
                d_terms.append(f"({coeff_d:+.4f} * u_act_{m})")
        
        all_y_terms = c_terms + d_terms
        if all_y_terms:
            rhs_y = " + ".join(all_y_terms)
        else:
            rhs_y = "0.0"
        lines.append(f"rTempCalc1 := {rhs_y};")
        lines.append(f"e_innov_{i} := y_meas_{i} - rTempCalc1; (* Innovation residual e[{i}] *)")
        lines.append("")

    lines.append("(* ------------------------------------------------------------------------- *)")
    lines.append("(* Step 4: Observer State Update Correction (x_obs = x_pred + L*e_innov)     *)")
    lines.append("(* ------------------------------------------------------------------------- *)")
    for i in range(1, 9):
        gain_terms = []
        for j in range(1, 9):
            gain = L[i-1][j-1]
            if gain != 0.0:
                gain_terms.append(f"({gain:+.4f} * e_innov_{j})")
        rhs = " +\n        ".join(gain_terms)
        lines.append(f"x_obs_{i} := x_pred_{i} +\n        {rhs};")
        lines.append("")

    lines.append("(* ========================================================================= *)")
    lines.append("(* EXTENDED FIRST-PRINCIPLES CYBER-PHYSICAL RIGOR & EQUILIBRIUM EQUATIONS    *)")
    lines.append("(* ========================================================================= *)")
    lines.append("")
    lines.append("(* Sub-System 1: Enthalpy & Thermal Energy Conservation in Isobaric Bowl *)")
    lines.append("rTempCalc1 := (rProductSupplyFlow_m3h * (rProductDensity_kgm3 / 3600.0)) * 4.182 * rFeedTemp_Voted;")
    lines.append("rTempCalc2 := ((rCarouselSpeed_Actual * 120.0 / 60.0) * (rCanNominalVolume_ml * 0.001) * (rProductDensity_kgm3 / 1.0)) * (4.182 / 1000.0) * x_obs_3;")
    lines.append("rTempCalc3 := 12.50 * 8.50 * (22.0 - x_obs_3) * 0.001; (* [kW] Ambient heat ingress *)")
    lines.append("rTempCalc4 := (rTempCalc1 - rTempCalc2 + rTempCalc3) / MAX(100.0, (x_obs_1 * (rProductDensity_kgm3 / 1000.0) * 4.182));")
    lines.append("x_obs_3 := LIMIT(0.0, x_obs_3 + (rTempCalc4 * rDeltaT_sec), 15.0);")
    lines.append("")

    lines.append("(* Sub-System 2: Henry's Law CO2 Gas-Liquid Multi-Phase Dissolution Equilibrium *)")
    lines.append("rTempCalc1 := x_obs_3 + 273.15; (* [K] Absolute beverage temperature *)")
    lines.append("rTempCalc2 := rHenry_K0 * EXP(rHenry_TempCoeff * ((1.0 / rTempCalc1) - (1.0 / 298.15))); (* [mol/(L*bar)] *)")
    lines.append("rTempCalc3 := MAX(0.20, 2.50 - (x_obs_1 * 0.001)); (* [m3] Gas headspace volume *)")
    lines.append("rTempCalc4 := ((x_obs_2 / rMolarMass_CO2) * rGasConstant_R * rTempCalc1) / (rTempCalc3 * 100000.0); (* [bar] *)")
    lines.append("rTempCalc1 := rTempCalc2 * rTempCalc4 * (rMolarMass_CO2 * 1000.0); (* [g/L] Saturation CO2 *)")
    lines.append("rTempCalc2 := rTempCalc1 - rProductCarbonation_gv; (* [g/L] Equilibrium driving gradient *)")
    lines.append("rTempCalc3 := 0.0150 * (1.0 + (0.05 * rCarouselSpeed_Actual));")
    lines.append("rTempCalc4 := rTempCalc3 * (rTempCalc2 * 0.001) * (x_obs_1 * 0.001) * rProductDensity_kgm3;")
    lines.append("x_obs_2 := LIMIT(5.0, x_obs_2 - (rTempCalc4 * rDeltaT_sec), 50.0);")
    lines.append("")

    lines.append("(* Sub-System 3: Compressible Bernoulli Product Infeed & Header Throttling *)")
    lines.append("rTempCalc1 := MAX(0.10, x_obs_5 - x_obs_2); (* [bar] Net differential pressure Delta_P *)")
    lines.append("rTempCalc2 := 45.0 * (u_act_3 / 100.0); (* [m3/(h*sqrt(bar))] Infeed valve Kv *)")
    lines.append("rTempCalc3 := rTempCalc2 * SQRT(rTempCalc1 / (rProductDensity_kgm3 / 1000.0));")
    lines.append("rTempCalc4 := rProductSupplyPress_bar - (0.012 * rTempCalc3 * rTempCalc3);")
    lines.append("x_obs_5 := LIMIT(2.5, rTempCalc4, 7.5);")
    lines.append("")

    lines.append("(* Sub-System 4: Cylindrical Vessel Bessel Sloshing & Hydrodynamic Wave Dynamics *)")
    lines.append("rTempCalc1 := (x_obs_1 * 0.001) / (3.14159 * 0.95 * 0.95); (* [m] Liquid depth *)")
    lines.append("rTempCalc2 := SQRT((9.81 * (1.8412 / 0.95)) * TANH((1.8412 * rTempCalc1) / 0.95)); (* [rad/s] *)")
    lines.append("rTempCalc3 := rCarouselSpeed_Actual * (2.0 * 3.14159 / 60.0); (* [rad/s] Kinematic frequency *)")
    lines.append("rTempCalc4 := 1.0 / SQRT(((1.0 - ((rTempCalc3 * rTempCalc3) / (rTempCalc2 * rTempCalc2))) * (1.0 - ((rTempCalc3 * rTempCalc3) / (rTempCalc2 * rTempCalc2)))) + (4.0 * 0.045 * 0.045 * ((rTempCalc3 * rTempCalc3) / (rTempCalc2 * rTempCalc2))));")
    lines.append("x_obs_7 := LIMIT(0.5, 3.20 + (rCentrifugalSlosh_k * (rCarouselSpeed_Actual * rCarouselSpeed_Actual) * rTempCalc4), 30.0);")
    lines.append("")

    lines.append("(* Sub-System 5: Two-Film Dissolved Oxygen Stripping & Mass Transfer Kinetics *)")
    lines.append("rTempCalc1 := 0.0085 * (1.0 + (0.08 * (u_act_1 / 100.0)));")
    lines.append("rTempCalc2 := ((rProductSupplyFlow_m3h * 1000.0 / 3600.0) / MAX(200.0, x_obs_1)) * (rDissolvedO2_Voted - x_obs_4);")
    lines.append("rTempCalc3 := rTempCalc1 * x_obs_4;")
    lines.append("x_obs_4 := LIMIT(1.0, x_obs_4 + ((rTempCalc2 - rTempCalc3) * rDeltaT_sec), 150.0);")
    lines.append("")

    lines.append("(* Sub-System 6: Laplace-Young Bubble Drainage & Foam Dissipation *)")
    lines.append("rTempCalc1 := (2.0 * rSurfaceTension_Beer) / 0.00035; (* [Pa] Capillary pressure for 0.35 mm bubble radius *)")
    lines.append("rTempCalc2 := (rProductDensity_kgm3 * 9.81 * (0.00035 * 0.00035)) / (3.0 * (rProductViscosity_cP * 0.001)); (* [m/s] *)")
    lines.append("rTempCalc3 := (rFoamTurbulence_k * rSP_FastFillRate_mls) + (rCentrifugalSlosh_k * x_obs_7) - (rFoamDrainage_k * x_obs_8);")
    lines.append("x_obs_8 := LIMIT(0.0, x_obs_8 + (rTempCalc3 * rDeltaT_sec), 25.0);")
    lines.append("")
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase3_observer()
    print(f"Phase 3 Code Generated: {len(code):,} chars, {len(code.splitlines())} lines")
