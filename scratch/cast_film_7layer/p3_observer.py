# -*- coding: utf-8 -*-
"""
p3_observer.py — Phase 2: First-Principles Cyber-Physical State-Space Estimation
Explicitly unrolled 8x8 LTI discrete observer:
  y_hat[k] = C*x[k] + D*u[k]
  e[k]     = y_meas[k] - y_hat[k]
  x[k+1]   = A*x[k] + B*u[k] + L*e[k]
Plus 7-extruder Arrhenius-Cross melt rheology & wall shear rate estimators.
"""

def generate_p3_observer() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================================================ *)")
    a("(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (8x8 OBSERVER & MELT RHEOLOGY) === *)")
    a("(* ============================================================================================================ *)")
    a("(* 2.1: 7-Extruder Apparent Wall Shear Rate [1/s] and Arrhenius-Cross Melt Viscosity [Pa*s] *)")
    ext_rheo = [
        ("A", 195.0, 420.0, 0.022, 0.42, "mLLDPE Sealant"),
        ("B", 205.0, 380.0, 0.020, 0.45, "MAH-g-PE Tie"),
        ("C", 248.0, 510.0, 0.031, 0.38, "PA6 Structural"),
        ("D", 218.0, 740.0, 0.036, 0.34, "EVOH-32 Core Barrier"),
        ("E", 248.0, 510.0, 0.031, 0.38, "PA6 Structural"),
        ("F", 205.0, 380.0, 0.020, 0.45, "MAH-g-PE Tie"),
        ("G", 212.0, 445.0, 0.024, 0.41, "PP/LLDPE Outer Skin"),
    ]
    for code, t_ref, eta0, beta_t, n_pow, label in ext_rheo:
        a(f"(* Extruder {code} ({label}): T_ref={t_ref:.1f} [deg C], eta0={eta0:.1f} [Pa*s], n={n_pow:.2f} *)")
        a(f"rExt{code}_ShearRate_1s := (rExt{code}_GearPumpRpm * 3.85) + (rExt{code}_MassFlow_kgh * 0.145);")
        a(f"IF rExt{code}_ShearRate_1s < 5.0 THEN")
        a(f"    rExt{code}_ShearRate_1s := 5.0;")
        a(f"END_IF;")
        a(f"rExt{code}_AppVisc_Pas := {eta0:.1f} * EXP(-{beta_t:.4f} * (rExt{code}_MeltTemp_C - {t_ref:.1f})) / (1.0 + 0.018 * rExt{code}_ShearRate_1s);")
        a(f"IF rExt{code}_AppVisc_Pas < 40.0 THEN")
        a(f"    rExt{code}_AppVisc_Pas := 40.0;")
        a(f"ELSIF rExt{code}_AppVisc_Pas > 4500.0 THEN")
        a(f"    rExt{code}_AppVisc_Pas := 4500.0;")
        a(f"END_IF;")
        a(f"IF rExt{code}_MassFlow_kgh > 2.0 THEN")
        a(f"    rExt{code}_SpecEnergy_kWhkg := rExt{code}_MotorPower_kW / rExt{code}_MassFlow_kgh;")
        a(f"ELSE")
        a(f"    rExt{code}_SpecEnergy_kWhkg := 0.0;")
        a(f"END_IF;")
        a("")

    a("(* 2.2: Assemble Normalized Deviation Measurement Vector y[k] from TMR Voted Sensors *)")
    a("arY_Meas[1] := rVotedGaugeThick_um - rTargetThickness_um;             (* State 1: Total thickness error [um] *)")
    a("arY_Meas[2] := rIrEvohLayerMeas_pct - rTargetEvohShare_pct;          (* State 2: EVOH barrier share error [%] *)")
    a("arY_Meas[3] := rVotedFbMeltPress_bar - 145.0;                        (* State 3: Feedblock pressure dev [bar] *)")
    a("arY_Meas[4] := rVotedEvohMeltTemp_C - 218.0;                         (* State 4: Die melt temperature dev [deg C] *)")
    a("arY_Meas[5] := rVotedVacBoxCh1_mbar - (-12.5);                       (* State 5: Vacuum Ch-1 pressure dev [mbar] *)")
    a("arY_Meas[6] := rVotedChillWaterTemp_C - 22.0;                        (* State 6: Chill water supply dev [deg C] *)")
    a("arY_Meas[7] := (rWebTensionNip_N - 410.0) * 0.05;                    (* State 7: Web tension normalized [N/mm2] *)")
    a("arY_Meas[8] := (0.5 * (rElectroPinVoltLeft_kV + rElectroPinVoltRight_kV)) - 16.5; (* State 8: Pinning [kV] *)")
    a("")

    a("(* 2.3: Explicit Unrolled Output Prediction: y_hat[k] = C*x[k] + D*u[k] *)")
    for i in range(1, 9):
        c_terms = " + ".join([f"(rC_{i}_{j} * arX_State[{j}])" for j in range(1, 9)])
        d_terms = " + ".join([f"(rD_{i}_{j} * arU_Control[{j}])" for j in range(1, 9)])
        a(f"arY_Hat[{i}] := {c_terms}")
        a(f"             + {d_terms};")
    a("")

    a("(* 2.4: Innovation Residual e[k] = y_meas[k] - y_hat[k] with Outlier Clamping *)")
    for i in range(1, 9):
        a(f"arY_Innov[{i}] := arY_Meas[{i}] - arY_Hat[{i}];")
        a(f"IF arY_Innov[{i}] > 50.0 THEN")
        a(f"    arY_Innov[{i}] := 50.0;")
        a(f"ELSIF arY_Innov[{i}] < -50.0 THEN")
        a(f"    arY_Innov[{i}] := -50.0;")
        a(f"END_IF;")
    a("")

    a("(* 2.5: Explicit Unrolled Luenberger State Propagation: x[k+1] = A*x[k] + B*u[k] + L*e[k] *)")
    for i in range(1, 9):
        a_terms = " + ".join([f"(rA_{i}_{j} * arX_State[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(rB_{i}_{j} * arU_Control[{j}])" for j in range(1, 9)])
        l_terms = " + ".join([f"(rL_{i}_{j} * arY_Innov[{j}])" for j in range(1, 9)])
        a(f"arX_Next[{i}] := {a_terms}")
        a(f"              + {b_terms}")
        a(f"              + {l_terms};")
    a("")

    a("(* 2.6: Commit State Vector Update x[k] <- x[k+1] with Physical State Bounds *)")
    bounds = [
        (1, -60.0, 60.0, "Total film gauge deviation [um]"),
        (2, -10.0, 10.0, "EVOH layer share deviation [%]"),
        (3, -120.0, 120.0, "Feedblock melt pressure deviation [bar]"),
        (4, -40.0, 40.0, "EVOH melt temperature deviation [deg C]"),
        (5, -25.0, 25.0, "Vacuum box pressure deviation [mbar]"),
        (6, -15.0, 25.0, "Chill roll thermal deviation [deg C]"),
        (7, -30.0, 30.0, "Web draw-down tension deviation [N/mm2]"),
        (8, -16.5, 16.5, "Electrostatic pinning voltage deviation [kV]"),
    ]
    for idx, lo, hi, desc in bounds:
        a(f"IF arX_Next[{idx}] > {hi:.1f} THEN")
        a(f"    arX_State[{idx}] := {hi:.1f}; (* Clamp {desc} *)")
        a(f"ELSIF arX_Next[{idx}] < {lo:.1f} THEN")
        a(f"    arX_State[{idx}] := {lo:.1f}; (* Clamp {desc} *)")
        a(f"ELSE")
        a(f"    arX_State[{idx}] := arX_Next[{idx}];")
        a(f"END_IF;")
    a("")

    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    txt = generate_p3_observer()
    print(f"p3_observer length: {len(txt):,} chars")
