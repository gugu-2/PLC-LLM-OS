#!/usr/bin/env python3
"""
part3_state_space.py — Phase 2: First-Principles Cyber-Physical 8x8 Discrete
State-Space Luenberger Observer & Laser-Material Physics Estimation.
"""

def generate_part3() -> str:
    lines = []
    a = lines.append

    a("(* ============================================================================ *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION         *)")
    a("(*          y_hat[k] = C*x[k] + D*u[k]                                          *)")
    a("(*          x[k+1]   = A*x[k] + B*u[k] + L*(y_meas[k] - y_hat[k])             *)")
    a("(* ============================================================================ *)")
    a("")
    a("(* Step 2.1: Latch Active Control Input Vector u[1..4] from Feedback/Actuators *)")
    a("rU_Input_1 := rLaserCorePowerFb_kW;     (* Core 1070nm beam optical power [kW] *)")
    a("rU_Input_2 := rLaserRingPowerFb_kW;     (* Ring 1070nm beam optical power [kW] *)")
    a("IF rCmdGalvo_ScanVel_mm_s >= 1.0 THEN")
    a("    rU_Input_3 := rCmdGalvo_ScanVel_mm_s; (* Active galvo vector scan speed [mm/s] *)")
    a("ELSE")
    a("    rU_Input_3 := 1.0;")
    a("END_IF;")
    a("rU_Input_4 := rTMR4_ValOut;             (* Voted pneumatic clamp pressure [bar] *)")
    a("")
    a("(* Step 2.2: First-Principles 1070 nm Fiber Laser-Material Physics Coupling *)")
    a("rPhys_LineEnergy_J_mm := ((rU_Input_1 + rU_Input_2) * 1000.0) / MAX(10.0, rU_Input_3); (* [J/mm] *)")
    a("IF (rU_Input_1 + rU_Input_2) > 0.05 THEN")
    a("    rPhys_CoreRingRatio_pct := (rU_Input_1 / (rU_Input_1 + rU_Input_2)) * 100.0; (* [%] *)")
    a("ELSE")
    a("    rPhys_CoreRingRatio_pct := 75.0;")
    a("END_IF;")
    a("(* Beer-Lambert Plasma Plume Attenuation: alpha = 1 - exp(-k_pl * V_plasma) *)")
    a("rPhys_BeerLambertAtten_pct := (1.0 - EXP(-0.085 * MAX(0.0, rPyro_PlasmaEmission_V))) * 100.0; (* [%] *)")
    a("(* Clausius-Clapeyron Keyhole Vapor Recoil Pressure Approximation [bar] *)")
    a("IF rTMR3_ValOut > 1200.0 THEN")
    a("    rPhys_RecoilPressure_bar := 1.013 * EXP(4.65 * (1.0 - (2450.0 / MAX(1200.0, rTMR3_ValOut)))); (* [bar] *)")
    a("ELSE")
    a("    rPhys_RecoilPressure_bar := 0.0;")
    a("END_IF;")
    a("(* Keyhole Aspect Ratio = Depth[um] / Effective Core Spot Diameter (80 um) *)")
    a("rPhys_KeyholeAspectRatio := MAX(0.0, rX_State_1) / 80.0; (* [-] *)")
    a("(* Optical Cover-Glass Thermal Lensing Focal Shift [mm] *)")
    a("rPhys_ThermalLensShift_mm := (rCoverGlassTemp_degC - 25.0) * 0.0042 + (rCoverGlassScatter_pct * 0.0115); (* [mm] *)")
    a("(* Composite Spatter Ejection Risk Index [%] *)")
    a("rPhys_SpatterRiskIndex_pct := MIN(100.0, MAX(0.0, (rPyro_SpatterEvents_Hz * 0.11) + (rX_State_6 * 0.28) + (rPhys_CoreRingRatio_pct - 68.0) * 0.45)); (* [%] *)")
    a("")

    state_names = [
        "Keyhole Vapor Capillary Depth [um]",
        "Melt Pool Surface Temperature [deg C]",
        "Core Beam Absorbed Energy Density [J/mm^2]",
        "Ring Beam Pre-Heating Thermal Field [deg C]",
        "Metal Vapor Plasma Plume Attenuation [%]",
        "Residual Busbar-to-Terminal Air Gap [um]",
        "Effective Pneumatic Clamp Force [kN]",
        "Cover-Glass Thermal Lensing Z-Focus Drift [um]",
    ]
    out_names = [
        "Predicted OCT Keyhole Depth [um]",
        "Predicted Melt Pool Temperature [deg C]",
        "Predicted LVDT Clamp Force [kN]",
        "Predicted Galvo Thermal Z-Drift [um]",
    ]

    a("(* Step 2.3: Explicit Unrolled Output Observation Matrix Product y_hat[k] = C*x[k] + D*u[k] *)")
    for i in range(1, 5):
        c_terms = " + ".join([f"(rC_{i}_{j} * rX_State_{j})" for j in range(1, 9)])
        d_terms = " + ".join([f"(rD_{i}_{j} * rU_Input_{j})" for j in range(1, 5)])
        a(f"(* Output {i}: {out_names[i-1]} *)")
        a(f"rY_Hat_{i} := ({c_terms}) + ({d_terms});")
        a(f"rY_Innov_{i} := rY_Meas_{i} - rY_Hat_{i};")
    a("")

    a("(* Step 2.4: Explicit Unrolled State Transition Matrix Product (A * x[k]) *)")
    for i in range(1, 9):
        a(f"(* State Row {i}: {state_names[i-1]} *)")
        terms = [f"(rA_{i}_{j} * rX_State_{j})" for j in range(1, 9)]
        a(f"rAx_Term_{i} := {terms[0]} + {terms[1]} + {terms[2]} + {terms[3]}")
        a(f"            + {terms[4]} + {terms[5]} + {terms[6]} + {terms[7]};")
    a("")

    a("(* Step 2.5: Explicit Unrolled Control Input Coupling Matrix Product (B * u[k]) *)")
    for i in range(1, 9):
        b_terms = [f"(rB_{i}_{j} * rU_Input_{j})" for j in range(1, 5)]
        a(f"rBu_Term_{i} := {b_terms[0]} + {b_terms[1]} + {b_terms[2]} + {b_terms[3]};")
    a("")

    a("(* Step 2.6: Explicit Unrolled Luenberger Observer Innovation Correction (L * e[k]) *)")
    for i in range(1, 9):
        l_terms = [f"(rL_{i}_{j} * rY_Innov_{j})" for j in range(1, 5)]
        a(f"rLe_Term_{i} := {l_terms[0]} + {l_terms[1]} + {l_terms[2]} + {l_terms[3]};")
    a("")

    a("(* Step 2.7: Discrete-Time State Vector Propagation x[k+1] = Ax + Bu + Le & Physical Clamping *)")
    bounds = [
        (0.0, 3200.0, "Keyhole Depth [um]"),
        (20.0, 3100.0, "Melt Pool Temperature [deg C]"),
        (0.0, 250.0, "Core Energy Density [J/mm^2]"),
        (20.0, 1400.0, "Ring Preheat Field [deg C]"),
        (0.0, 65.0, "Plasma Plume Attenuation [%]"),
        (0.0, 450.0, "Terminal Air Gap [um]"),
        (0.0, 5.0, "Pneumatic Clamp Force [kN]"),
        (-150.0, 450.0, "Cover-Glass Z-Focus Drift [um]"),
    ]
    for i in range(1, 9):
        lo, hi, desc = bounds[i - 1]
        a(f"rX_Next_{i} := rAx_Term_{i} + rBu_Term_{i} + rLe_Term_{i}; (* {desc} *)")
        a(f"IF rX_Next_{i} < {lo:.2f} THEN")
        a(f"    rX_Next_{i} := {lo:.2f};")
        a(f"ELSIF rX_Next_{i} > {hi:.2f} THEN")
        a(f"    rX_Next_{i} := {hi:.2f};")
        a(f"END_IF;")
        a(f"rX_State_{i} := rX_Next_{i};")
    a("")

    a("(* Step 2.8: Map Fused State Estimates to Diagnostic Outputs *)")
    a("rEstKeyholeDepth_um  := rX_State_1; (* Fused keyhole penetration [um] *)")
    a("rEstMeltPoolTemp_degC := rX_State_2; (* Fused melt pool temp [deg C] *)")
    a("rEstTerminalGap_um   := rX_State_6; (* Fused residual busbar-terminal gap [um] *)")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_part3()
    print(f"Part 3 length: {len(s):,} chars")
