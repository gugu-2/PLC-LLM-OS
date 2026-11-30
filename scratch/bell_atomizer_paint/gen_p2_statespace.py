"""
gen_p2_statespace.py - First-Principles Cyber-Physical 8x8 State-Space Estimation & Luenberger Observer.
For FB_Automotive_PaintShop_Electrostatic_BellAtomizer_Waterborne.
"""

def generate_p2():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & LUENBERGER OBSERVER          *)")
    lines.append("(*          x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])                                     *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")
    
    lines.append("(* 1. Assemble Voted Measurement Vector y_meas (m=4) *)")
    lines.append("y_meas[1] := rVoted_TurbineSpeed_rpm;      (* Physical Turbine Speed [rpm] *)")
    lines.append("y_meas[2] := rVoted_PaintFlow_cc_min;      (* Physical Coriolis Paint Flow [cc/min] *)")
    lines.append("y_meas[3] := rVoted_InnerShapingAir_bar;    (* Physical SA1 Shaping Air Pressure [bar] *)")
    lines.append("y_meas[4] := rElectrostaticCurrent_uA;     (* Space Corona Discharge Leakage Current [uA] *)")
    lines.append("")

    lines.append("(* 2. Assemble Current Control Input Vector u_curr (p=4) *)")
    lines.append("(* Input 1: Proportional Drive Air Pressure [bar] *)")
    lines.append("mpc_U_Trajectory[1,1] := rCmd_TurbineDriveAirValve_bar;")
    lines.append("(* Input 2: Servo Dosing Gear Pump Speed [rpm] *)")
    lines.append("mpc_U_Trajectory[1,2] := rCmd_DosingServoPumpSpeed_rpm;")
    lines.append("(* Input 3: Shaping Air Core/Vortex Ratio Pressure [bar] *)")
    lines.append("IF rCmd_OuterShapingAirValve_bar > 0.1 THEN")
    lines.append("    mpc_U_Trajectory[1,3] := rCmd_InnerShapingAirValve_bar / rCmd_OuterShapingAirValve_bar;")
    lines.append("ELSE")
    lines.append("    mpc_U_Trajectory[1,3] := rCmd_InnerShapingAirValve_bar;")
    lines.append("END_IF;")
    lines.append("(* Input 4: 90kV Cascade Negative Potential Setpoint [-kV] *)")
    lines.append("mpc_U_Trajectory[1,4] := rCmd_HighVoltageReference_kV;")
    lines.append("")

    lines.append("(* 3. Compute Predicted Measurement y_hat = C * x_hat + D * u *)")
    for r in range(1, 5):
        terms_c = [f"cMat_C[{r},{c}] * x_hat[{c}]" for c in range(1, 9)]
        terms_d = [f"dMat_D[{r},{c}] * mpc_U_Trajectory[1,{c}]" for c in range(1, 5)]
        all_terms = " + ".join(terms_c + terms_d)
        lines.append(f"y_hat[{r}] := {all_terms};")
    lines.append("")

    lines.append("(* 4. Compute Observer Innovation Residual y_innov = y_meas - y_hat *)")
    for r in range(1, 5):
        lines.append(f"y_innov[{r}] := y_meas[{r}] - y_hat[{r}];")
    lines.append("")

    lines.append("(* 5. Full First-Principles State Propagation with Explicit Unrolled Arithmetic: *)")
    lines.append("(*    x_hat_next[i] = Sum_j(A[i,j]*x_hat[j]) + Sum_k(B[i,k]*u[k]) + Sum_m(L[i,m]*y_innov[m]) *)")
    
    state_descriptions = [
        "Turbine Spindle Speed [rpm]",
        "Bell Cup Liquid Film Couette-Poiseuille Thickness [um]",
        "Aerosol Sauter Mean Droplet Diameter D32 [um]",
        "Dynamic Coriolis Paint Mass Flow Rate [cc/min]",
        "Atomizer Bell Fluid Delivery Tip Pressure [bar]",
        "Eco-Shaping Air Inner Vortex Velocity [m/s]",
        "Electrostatic Space Charge Drift Potential Gradient [kV/cm]",
        "Automotive Body Panel Deposited Wet Film Thickness [um]"
    ]

    for i in range(1, 9):
        lines.append(f"(* State {i}: {state_descriptions[i-1]} *)")
        a_terms = " + ".join([f"aMat_A[{i},{j}] * x_hat[{j}]" for j in range(1, 9)])
        b_terms = " + ".join([f"bMat_B[{i},{k}] * mpc_U_Trajectory[1,{k}]" for k in range(1, 5)])
        l_terms = " + ".join([f"lMat_L[{i},{m}] * y_innov[{m}]" for m in range(1, 5)])
        
        lines.append(f"x_hat_next[{i}] := ({a_terms})")
        lines.append(f"                + ({b_terms})")
        lines.append(f"                + ({l_terms});")
        lines.append("")

    lines.append("(* 6. Physical Conservation Law Bounding & Saturation Clamping *)")
    bounds = [
        (0.0, 75000.0, "Spindle Speed [rpm]"),
        (0.1, 150.0, "Cup Liquid Film Thickness [um]"),
        (5.0, 80.0, "Sauter Droplet Diameter D32 [um]"),
        (0.0, 600.0, "Paint Flow Rate [cc/min]"),
        (0.0, 10.0, "Fluid Tip Pressure [bar]"),
        (0.0, 35.0, "Vortex Velocity [m/s]"),
        (0.0, 8.0, "Electrostatic Drift Field [kV/cm]"),
        (0.0, 80.0, "Panel Wet Film Thickness [um]")
    ]

    for i, (lower, upper, name) in enumerate(bounds, start=1):
        lines.append(f"IF x_hat_next[{i}] < {lower:.1f} THEN")
        lines.append(f"    x_hat[{i}] := {lower:.1f}; (* Clamp Minimum Safe Physical Limit: {name} *)")
        lines.append(f"ELSIF x_hat_next[{i}] > {upper:.1f} THEN")
        lines.append(f"    x_hat[{i}] := {upper:.1f}; (* Clamp Maximum Physical Limit: {name} *)")
        lines.append("ELSE")
        lines.append(f"    x_hat[{i}] := x_hat_next[{i}];")
        lines.append("END_IF;")

    lines.append("")
    lines.append("(* 7. Update Cyber-Physical Observation Telemetry Outputs *)")
    lines.append("rEst_FilmThickness_um := x_hat[2];")
    lines.append("rEst_SauterMeanDiameter_um := x_hat[3];")
    lines.append("rEst_WetFilmThickness_um := x_hat[8];")
    lines.append("")
    lines.append("(* First-Principles Transfer Efficiency Calculation: *)")
    lines.append("(* Function of Electrostatic Potential, Droplet Inertia (Stokes Number) & Air Downdraft *)")
    lines.append("IF rRobotTcpSpeed_mm_s > 10.0 AND rPaintDensity_kg_m3 > 500.0 THEN")
    lines.append("    rEst_TransferEfficiency_Pct := 65.0 ")
    lines.append("        + (ABS(rHighVoltageFeedback_kV) * 0.28)")
    lines.append("        - (rVoted_BoothDowndraft_m_s * 8.5)")
    lines.append("        - (x_hat[3] * 0.12)")
    lines.append("        + (rTargetPanelDistance_mm * 0.02);")
    lines.append("    IF rEst_TransferEfficiency_Pct > 96.5 THEN")
    lines.append("        rEst_TransferEfficiency_Pct := 96.5;")
    lines.append("    ELSIF rEst_TransferEfficiency_Pct < 45.0 THEN")
    lines.append("        rEst_TransferEfficiency_Pct := 45.0;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    rEst_TransferEfficiency_Pct := 0.0;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p2()
    print(f"Generated Phase 2: {len(content)} characters, {len(content.splitlines())} lines")
    with open("scratch/bell_atomizer_paint/phase2.st", "w", encoding="utf-8") as f:
        f.write(content)
