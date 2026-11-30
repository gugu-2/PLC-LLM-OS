# scratch/smt_pnp_turret/gen_p2_statespace_observer.py
"""
Generates Phase 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & LUENBERGER OBSERVER.
Equations:
  x[k+1|k] = A*x[k|k] + B*u[k]
  y[k]     = C*x[k|k] + D*u[k]
  e_y[k]   = y_meas[k] - y[k]
  x[k+1|k+1] = x[k+1|k] + L*e_y[k]
Every matrix element (8x8 A, 8x4 B, 4x8 C, 4x4 D, 8x4 L) explicitly populated and calculated.
"""

def generate_phase2() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & LUENBERGER OBSERVER                *)")
    lines.append("(* States: x1=PosX [mm], x2=VelX [mm/s], x3=PosY [mm], x4=VelY [mm/s],                                  *)")
    lines.append("(*         x5=TurretTheta [deg], x6=TurretOmega [deg/s], x7=NozzleZ [mm], x8=NozzleVelZ [mm/s]         *)")
    lines.append("(* Inputs: u1=ForceX [N], u2=ForceY [N], u3=TorqueTurret [N.m], u4=ForceZ [N]                           *)")
    lines.append("(* Sampling Interval: Ts = 0.001 s (1000 Hz deterministic servo loop)                                   *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* Static Matrix Initialization on Startup *)")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete State Matrix A (8x8) Discretized at Ts = 0.001 s [kg, N, m, s units converted]     *)")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")

    # A matrix values (8x8)
    a_vals = [
        [1.000000, 0.001000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.999502, 0.000000, -0.000120, 0.000000, 0.000015, 0.000000, 0.000000],
        [0.000000, 0.000000, 1.000000, 0.001000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, -0.000085, 0.000000, 0.999476, 0.000000, 0.000022, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.001000, 0.000000, 0.000000],
        [0.000000, 0.000450, 0.000000, 0.000380, 0.000000, 0.999811, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.001000],
        [0.000000, 0.000180, 0.000000, 0.000220, 0.000000, 0.000150, -0.243240, 0.987027]
    ]

    for r in range(1, 9):
        for c in range(1, 9):
            val = a_vals[r-1][c-1]
            lines.append(f"    rMatrix_A_{r}_{c} := {val:.6f};")

    lines.append("")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete Input Coupling Matrix B (8x4)                                                        *)")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    b_vals = [
        [0.000017, 0.000000, 0.000000, 0.000000],
        [0.035088, -0.000420, 0.000050, 0.000000],
        [0.000000, 0.000008, 0.000000, 0.000000],
        [-0.000310, 0.016129, 0.000075, 0.000000],
        [0.000000, 0.000000, 0.000636, 0.000000],
        [0.001250, 0.000950, 1.273240, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.002702],
        [0.000550, 0.000680, 0.000420, 5.405400]
    ]
    for r in range(1, 9):
        for c in range(1, 5):
            val = b_vals[r-1][c-1]
            lines.append(f"    rMatrix_B_{r}_{c} := {val:.6f};")

    lines.append("")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    lines.append("    (* Discrete Measurement Matrix C (4x8)                                                          *)")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    c_vals = [
        [1.000000, 0.000000, 0.000050, 0.000000, 0.000010, 0.000000, 0.000000, 0.000000],
        [0.000040, 0.000000, 1.000000, 0.000000, 0.000012, 0.000000, 0.000000, 0.000000],
        [0.000015, 0.000000, 0.000018, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 1.000000, 0.000000]
    ]
    for r in range(1, 5):
        for c in range(1, 9):
            val = c_vals[r-1][c-1]
            lines.append(f"    rMatrix_C_{r}_{c} := {val:.6f};")

    lines.append("")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    lines.append("    (* Direct Feedthrough Matrix D (4x4)                                                            *)")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    for r in range(1, 5):
        for c in range(1, 5):
            lines.append(f"    rMatrix_D_{r}_{c} := 0.000000;")

    lines.append("")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    lines.append("    (* Luenberger Observer Gain Matrix L (8x4)                                                      *)")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    l_vals = [
        [0.450000, 0.002500, 0.001200, 0.000000],
        [185.0000, -1.25000, 0.450000, 0.000000],
        [0.002200, 0.420000, 0.001500, 0.000000],
        [-1.10000, 160.0000, 0.520000, 0.000000],
        [0.001500, 0.001800, 0.520000, 0.000000],
        [0.850000, 0.920000, 220.0000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.650000],
        [0.350000, 0.420000, 0.280000, 310.0000]
    ]
    for r in range(1, 9):
        for c in range(1, 5):
            val = l_vals[r-1][c-1]
            lines.append(f"    rMatrix_L_{r}_{c} := {val:.6f};")

    lines.append("")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    lines.append("    (* MPC Penalty Matrices Q, P, R, R_delta Diagonal Elements                                       *)")
    lines.append("    (* ---------------------------------------------------------------------------------------------- *)")
    q_diags = [150.0, 1.5, 150.0, 1.5, 80.0, 0.8, 120.0, 1.2]
    p_diags = [375.0, 3.75, 375.0, 3.75, 200.0, 2.0, 300.0, 3.0]
    r_diags = [0.015, 0.012, 0.045, 0.025]
    rd_diags = [0.060, 0.050, 0.120, 0.075]

    for r in range(1, 9):
        lines.append(f"    rMPC_Weight_Q_{r}_{r} := {q_diags[r-1]:.4f};")
        lines.append(f"    rMPC_Weight_P_{r}_{r} := {p_diags[r-1]:.4f};")
    for r in range(1, 5):
        lines.append(f"    rMPC_Weight_R_{r}_{r} := {r_diags[r-1]:.4f};")
        lines.append(f"    rMPC_Weight_Rdelta_{r}_{r} := {rd_diags[r-1]:.4f};")

    lines.append("    rMPC_StepSize_Gamma := 0.00025; (* PGD Learning Rate *)")
    lines.append("    rSPC_USL_X := 25.0;            (* +25 um Placement Spec *)")
    lines.append("    rSPC_LSL_X := -25.0;           (* -25 um Placement Spec *)")
    lines.append("    rSPC_USL_Y := 25.0;")
    lines.append("    rSPC_LSL_Y := -25.0;")
    lines.append("    rSPC_USL_Theta := 100.0;       (* +100 mdeg Rotation Spec *)")
    lines.append("    rSPC_LSL_Theta := -100.0;")
    lines.append("    rSPC_USL_Coplanar := 50.0;     (* 50 um Max Coplanarity *)")
    lines.append("    rSPC_LSL_Coplanar := 0.0;")
    lines.append("    bInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SENSOR MEASUREMENT VECTOR ACQUISITION FROM PHASE 1 TMR VOTED CHANNELS                              *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("rOutput_Meas_y_1 := rVoted_Gantry_PosX;        (* y1 = X-Position [mm] *)")
    lines.append("rOutput_Meas_y_2 := rVoted_Gantry_PosY;        (* y2 = Y-Position [mm] *)")
    lines.append("rOutput_Meas_y_3 := rVoted_Turret_Theta;       (* y3 = Turret Angle [deg] *)")
    lines.append("(* Dynamic Selection of Active Nozzle Z Position *)")
    lines.append("CASE nActiveNozzleIndex OF")
    for i in range(1, 17):
        lines.append(f"    {i}: rOutput_Meas_y_4 := rNozzle_{i:02d}_PosZ;")
    lines.append("ELSE")
    lines.append("    rOutput_Meas_y_4 := rNozzle_01_PosZ;")
    lines.append("END_CASE;")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* OUTPUT ESTIMATION STEP: y_hat = C * x_hat + D * u                                                  *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    for r in range(1, 5):
        terms = [f"(rMatrix_C_{r}_{c} * rState_Est_x_{c})" for c in range(1, 9)]
        expr = " + ".join(terms)
        lines.append(f"rOutput_Est_y_{r} := {expr};")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* INNOVATION RESIDUAL & OUTLIER GLITCH SUPPRESSION                                                   *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    max_innovs = ["2.50", "2.50", "1.50", "1.00"]
    for r in range(1, 5):
        lines.append(f"rInnovation_e_{r} := rOutput_Meas_y_{r} - rOutput_Est_y_{r};")
        lines.append(f"IF ABS(rInnovation_e_{r}) > {max_innovs[r-1]} THEN")
        lines.append(f"    IF rInnovation_e_{r} > 0.0 THEN")
        lines.append(f"        rInnovation_e_{r} := {max_innovs[r-1]};")
        lines.append(f"    ELSE")
        lines.append(f"        rInnovation_e_{r} := -{max_innovs[r-1]};")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* ONE-STEP STATE PREDICTION: x_pred[k+1] = A * x_hat[k] + B * u[k]                                   *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    for r in range(1, 9):
        a_terms = [f"(rMatrix_A_{r}_{c} * rState_Est_x_{c})" for c in range(1, 9)]
        b_terms = [f"(rMatrix_B_{r}_{c} * rControl_u_{c})" for c in range(1, 5)]
        a_expr = " + ".join(a_terms)
        b_expr = " + ".join(b_terms)
        lines.append(f"rState_Pred_x_{r} := {a_expr} + {b_expr};")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* STATE CORRECTION (OBSERVER UPDATE): x_hat[k+1] = x_pred[k+1] + L * e_y[k]                         *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    for r in range(1, 9):
        l_terms = [f"(rMatrix_L_{r}_{c} * rInnovation_e_{c})" for c in range(1, 5)]
        l_expr = " + ".join(l_terms)
        lines.append(f"rState_Est_x_{r} := rState_Pred_x_{r} + {l_expr};")
    lines.append("")

    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    lines.append("(* TRACKING ERROR EVALUATION AGAINST REFERENCE TRAJECTORY                                             *)")
    lines.append("(* -------------------------------------------------------------------------------------------------- *)")
    for r in range(1, 9):
        lines.append(f"rState_Err_x_{r} := rState_Ref_x_{r} - rState_Est_x_{r};")
    lines.append("")

    lines.append("(* Dynamic Turret Centrifugal Acceleration Limit Calculation *)")
    lines.append("(* a_c = (omega_deg * pi / 180)^2 * R_turret [m/s2] with R_turret = 0.165 m *)")
    lines.append("IF (rState_Est_x_6 * rState_Est_x_6 * 0.0003046 * 0.165) > 25.0 THEN")
    lines.append("    (* Centrifugal force exceeds 2.5G - SMT component shift warning *)")
    lines.append("    bAlarm_TurretAngleError_H := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase2()
    print(f"Phase 2 generated: {len(code):,d} chars, {len(code.splitlines()):,d} lines")
