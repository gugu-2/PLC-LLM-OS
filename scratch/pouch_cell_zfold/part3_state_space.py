#!/usr/bin/env python3
"""
part3_state_space.py — Phase 2: First-Principles Cyber-Physical Discrete State-Space
Estimation & Luenberger Observer for FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl.
"""

def generate_part3() -> str:
    lines = []
    a = lines.append

    a("(* ========================================================================================= *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & LUENBERGER OBSERVER     *)")
    a("(*          Discrete Model: x_hat[k+1] = A * x_hat[k] + B * u[k] + L * (y[k] - C * x_hat[k]) *)")
    a("(*          8 Plant States (nx=8), 4 Control Inputs (nu=4), 4 Measured Outputs (ny=4)       *)")
    a("(* ========================================================================================= *)")
    a("")

    a("(* Step 2.1: Mapping Process Physical Measurements to Observer Output Vector y[1..4] *)")
    a("rTMR_Tension_Voted := rAct_VotedSeparatorTension_N;")
    a("rTMR_Dancer_Voted := rAct_VotedDancerPosition_mm;")
    a("rTMR_PressForce_Voted := rAct_VotedPressForce_kN;")
    a("rTMR_LaserHeight_Voted := rAct_VotedStackHeight_mm;")
    a("")
    a("(* Overhang Margin Analytics — EV Battery Dendrite Prevention Standards *)")
    a("(* Nominal Designed Anode Overhang: 850.0 um beyond Cathode Edge *)")
    a("rAct_OverhangMargin_Anode_um := (rVision_AnodeOffset_X_um - rVision_CathodeOffset_X_um) + 850.0;")
    a("(* Nominal Designed Separator Web Margin: 1200.0 um beyond Cathode Edge *)")
    a("rAct_OverhangMargin_Cathode_um := 1200.0 - ABS(rVision_CathodeOffset_X_um - rVision_SeparatorWebOffset_um);")
    a("")

    a("(* Map Measurements to Output Observation Vector y[1..4] *)")
    a("(* y[1]: Separator Film Tension [N] *)")
    a("(* y[2]: Dynamic Dancer Roll Position [mm] *)")
    a("(* y[3]: Average Foil Edge Offset [um] *)")
    a("(* y[4]: Finished Stack Compaction Thickness Deviation [um] *)")
    a("rY_Est_1 := 0.0;")
    a("rY_Est_2 := 0.0;")
    a("rY_Est_3 := 0.0;")
    a("rY_Est_4 := 0.0;")
    a("")

    a("(* Step 2.2: Synthesize Estimated Outputs y_hat[1..4] = C * x_hat + D * u *)")
    for r in range(1, 5):
        c_terms = " + ".join([f"(rC_{r}_{col} * rX_Hat_{col})" for col in range(1, 9)])
        d_terms = " + ".join([f"(rD_{r}_{col} * rU_Prev_{col})" for col in range(1, 5)])
        a(f"rY_Est_{r} := ({c_terms}) + ({d_terms});")
    a("")

    a("(* Step 2.3: Innovation Residual Error Vector y_err[1..4] = y[1..4] - y_hat[1..4] *)")
    a("rY_Err_1 := rAct_VotedSeparatorTension_N - rY_Est_1; (* Tension Innovation Error [N] *)")
    a("rY_Err_2 := rAct_VotedDancerPosition_mm - rY_Est_2; (* Dancer Position Innovation Error [mm] *)")
    a("rY_Err_3 := (0.5 * (rVision_AnodeOffset_X_um + rVision_CathodeOffset_X_um)) - rY_Est_3; (* Edge Alignment Error [um] *)")
    a("rY_Err_4 := ((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) - rY_Est_4; (* Stack Height Deviation [um] *)")
    a("")

    a("(* Step 2.4: Prior State Preservation *)")
    for r in range(1, 9):
        a(f"rX_Hat_Prior_{r} := rX_Hat_{r};")
    a("")

    a("(* Step 2.5: Unrolled Observer State Propagation x_hat[k+1] = A*x_hat + B*u + L*y_err *)")
    for r in range(1, 9):
        a(f"(* --- State Estimation Propagation x_hat[{r}] --- *)")
        a_terms = " + ".join([f"(rA_{r}_{col} * rX_Hat_Prior_{col})" for col in range(1, 9)])
        b_terms = " + ".join([f"(rB_{r}_{col} * rU_Prev_{col})" for col in range(1, 5)])
        l_terms = " + ".join([f"(rL_{r}_{col} * rY_Err_{col})" for col in range(1, 5)])
        a(f"rX_Hat_{r} := ({a_terms}) + ({b_terms}) + ({l_terms});")
    a("")

    a("(* Step 2.6: State Saturation Clamping & Physical Sanity Limits *)")
    a("rX_Hat_1 := MAX(0.0, MIN(25.0, rX_Hat_1));    (* Separator Web Tension: 0.0 to 25.0 N *)")
    a("rX_Hat_2 := MAX(-40.0, MIN(40.0, rX_Hat_2));  (* Dancer Roll Displacement: -40.0 to +40.0 mm *)")
    a("rX_Hat_3 := MAX(0.0, MIN(120.0, rX_Hat_3));   (* Separator Web Line Speed: 0.0 to 120.0 m/min *)")
    a("rX_Hat_4 := MAX(-50.0, MIN(50.0, rX_Hat_4));  (* Reciprocating Table Error: -50.0 to +50.0 mm *)")
    a("rX_Hat_5 := MAX(-500.0, MIN(500.0, rX_Hat_5));(* Anode Lateral Edge Drift: -500.0 to +500.0 um *)")
    a("rX_Hat_6 := MAX(-500.0, MIN(500.0, rX_Hat_6));(* Cathode Lateral Edge Drift: -500.0 to +500.0 um *)")
    a("rX_Hat_7 := MAX(-1000.0, MIN(1000.0, rX_Hat_7)); (* Stack Compaction Height Error: -1000.0 to +1000.0 um *)")
    a("rX_Hat_8 := MAX(15.0, MIN(150.0, rX_Hat_8));  (* Ultrasonic Tab Tack Temp: 15.0 to 150.0 deg C *)")
    a("")

    a("(* Step 2.7: Map Estimated States to Controller Public Telemetry Outputs *)")
    a("rAct_EstimatedTension_N := rX_Hat_1;")
    a("rAct_EstimatedDancerError_mm := rX_Hat_2;")
    a("rAct_EstimatedWebVelocity_m_min := rX_Hat_3;")
    a("rAct_EstimatedTablePos_mm := rX_Hat_4;")
    a("rAct_EstimatedAnodeEdge_um := rX_Hat_5;")
    a("rAct_EstimatedCathodeEdge_um := rX_Hat_6;")
    a("rAct_EstimatedStackThickness_um := rX_Hat_7;")
    a("rAct_EstimatedWeldTemp_degC := rX_Hat_8;")
    a("")

    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_part3()
    print(f"Generated Part 3: {len(content):,} characters, {content.count(chr(10))} lines")
