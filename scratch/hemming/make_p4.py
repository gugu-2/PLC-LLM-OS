# scratch/hemming/make_p4.py
"""
Generates scratch/hemming/hemming_p4_mpc.py for Receding-Horizon Model Predictive Control (MPC).
Features:
- Unrolled Horizon N=8 forward state trajectory propagation.
- Adjoint costate backward recursion from k=8 down to k=1.
- Projected Gradient Descent (PGD) optimization across 2 unrolled iterations.
- Box constraints & actuator slew rate limiting.
- Feedforward springback overbending compensation on optimal force output.
"""

def build_p4():
    code = '''# scratch/hemming/hemming_p4_mpc.py
"""
P4: Receding-Horizon Model Predictive Control (MPC) with Unrolled PGD & Slew Constraints
Provides:
- Unrolled Horizon N=8 forward state predictions.
- Backward adjoint costate recursion lambda_k.
- Projected gradient descent control updates for Robot 1/2 force, feedrate, and bed balance valves.
- Slew rate limiting and quadratic cost function evaluation.
"""

def generate_p4():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION WITH UNROLLED PGD                            *)")
    lines.append("(* HORIZON: N = 8 TIME-STEPS, DUAL-ROBOT SERVO FORCES, FEEDRATE OVERRIDE & HYDRAULIC BED BALANCE                      *)")
    lines.append("(* CONSTRAINTS: ACTUATOR LOWER/UPPER BOX BOUNDS, NORMAL FORCE SLEW LIMITS, SPRINGBACK OVERBEND INJECTION              *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Section 1: Dynamic Reference Trajectory & Constraints Initialization
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 1. DYNAMIC REFERENCE TARGET TRAJECTORIES & ACTUATOR CONSTRAINT INITIALIZATION                        *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF nHemmingPhase = 5 THEN")
    lines.append("    (* Execution Sub-Phase 5: Pass 1 (30 deg) Pre-Hem Trajectory *)")
    lines.append("    rRef_x1 := rForceSetpt_Pass1_PreHem;        (* Target normal force: 3.20 kN *)")
    lines.append("    rRef_x2 := rBendingMomentPlastic * 0.40;    (* Target elastic-plastic pre-bending moment *)")
    lines.append("    rRef_x3 := 0.0;                             (* Zero springback error *)")
    lines.append("    rRef_x4 := 0.0;                             (* Zero contact slip *)")
    lines.append("    rRef_x5 := 0.350;                           (* Target mastic pre-hem clearance [mm] *)")
    lines.append("    rRef_x6 := 0.0;                             (* Zero bed deflection *)")
    lines.append("    rRef_x7 := 0.0;                             (* Zero TCP path error *)")
    lines.append("    rRef_x8 := 0.0;                             (* Minimum crease waviness *)")
    lines.append("    rRef_u1 := rForceSetpt_Pass1_PreHem;")
    lines.append("    rRef_u2 := rForceSetpt_Pass1_PreHem;")
    lines.append("    rRef_u3 := 100.0;                           (* 100% nominal feedrate override *)")
    lines.append("    rRef_u4 := 75.0;                            (* 75 bar bed balance hydraulic pressure *)")
    lines.append("ELSIF nHemmingPhase = 6 THEN")
    lines.append("    (* Execution Sub-Phase 6: Corner Crease Controlled Force Slowdown *)")
    lines.append("    rRef_x1 := rForceSetpt_Pass1_PreHem + rForceBoostCornerTransition; (* 5.0 kN corner boost *)")
    lines.append("    rRef_x2 := rBendingMomentPlastic * 0.65;")
    lines.append("    rRef_x3 := 0.0;")
    lines.append("    rRef_x4 := 0.0;")
    lines.append("    rRef_x5 := 0.280;")
    lines.append("    rRef_x6 := 0.0;")
    lines.append("    rRef_x7 := 0.0;")
    lines.append("    rRef_x8 := 0.0;")
    lines.append("    rRef_u1 := rForceSetpt_Pass1_PreHem + rForceBoostCornerTransition;")
    lines.append("    rRef_u2 := rForceSetpt_Pass1_PreHem + rForceBoostCornerTransition;")
    lines.append("    rRef_u3 := 60.0;                            (* 60% feedrate deceleration in corner *)")
    lines.append("    rRef_u4 := 85.0;")
    lines.append("ELSIF nHemmingPhase = 7 THEN")
    lines.append("    (* Execution Sub-Phase 7: Pass 2 (60 deg) Intermediate Hem Trajectory *)")
    lines.append("    rRef_x1 := rForceSetpt_Pass2_Intermediate;  (* Target normal force: 5.80 kN *)")
    lines.append("    rRef_x2 := rBendingMomentPlastic * 0.75;")
    lines.append("    rRef_x3 := 0.0;")
    lines.append("    rRef_x4 := 0.0;")
    lines.append("    rRef_x5 := 0.240;")
    lines.append("    rRef_x6 := 0.0;")
    lines.append("    rRef_x7 := 0.0;")
    lines.append("    rRef_x8 := 0.0;")
    lines.append("    rRef_u1 := rForceSetpt_Pass2_Intermediate;")
    lines.append("    rRef_u2 := rForceSetpt_Pass2_Intermediate;")
    lines.append("    rRef_u3 := 100.0;")
    lines.append("    rRef_u4 := 80.0;")
    lines.append("ELSIF nHemmingPhase = 8 THEN")
    lines.append("    (* Execution Sub-Phase 8: Pass 3 (90 deg) Final Flat Hem Trajectory *)")
    lines.append("    rRef_x1 := rForceSetpt_Pass3_FinalFlat;     (* Target normal force: 9.50 kN *)")
    lines.append("    rRef_x2 := rBendingMomentPlastic * 1.00;    (* Full plastic moment closure *)")
    lines.append("    rRef_x3 := 0.0;")
    lines.append("    rRef_x4 := 0.0;")
    lines.append("    rRef_x5 := rTargetMasticGapThickness;       (* Target 0.200 mm adhesive glue line *)")
    lines.append("    rRef_x6 := 0.0;")
    lines.append("    rRef_x7 := 0.0;")
    lines.append("    rRef_x8 := 0.0;")
    lines.append("    rRef_u1 := rForceSetpt_Pass3_FinalFlat;")
    lines.append("    rRef_u2 := rForceSetpt_Pass3_FinalFlat;")
    lines.append("    rRef_u3 := 100.0;")
    lines.append("    rRef_u4 := 90.0;")
    lines.append("ELSE")
    lines.append("    (* Standby / Inspection / Safe Dwell Setpoints *)")
    lines.append("    rRef_x1 := 1.50;")
    lines.append("    rRef_x2 := 10.0;")
    lines.append("    rRef_x3 := 0.0;")
    lines.append("    rRef_x4 := 0.0;")
    lines.append("    rRef_x5 := 0.200;")
    lines.append("    rRef_x6 := 0.0;")
    lines.append("    rRef_x7 := 0.0;")
    lines.append("    rRef_x8 := 0.0;")
    lines.append("    rRef_u1 := 1.50;")
    lines.append("    rRef_u2 := 1.50;")
    lines.append("    rRef_u3 := 100.0;")
    lines.append("    rRef_u4 := 80.0;")
    lines.append("END_IF;")
    lines.append("")

    # Actuator Box & Slew Bounds
    lines.append("(* Actuator Lower / Upper Box Bounds *)")
    lines.append("rBoxMin_u1 := 1.20;    rBoxMax_u1 := 12.00;   (* Robot 1 Normal Force [kN] *)")
    lines.append("rBoxMin_u2 := 1.20;    rBoxMax_u2 := 12.00;   (* Robot 2 Normal Force [kN] *)")
    lines.append("rBoxMin_u3 := 40.0;    rBoxMax_u3 := 120.0;   (* Trajectory Feedrate Override [%] *)")
    lines.append("rBoxMin_u4 := 20.0;    rBoxMax_u4 := 100.0;   (* Hydraulic Bed Balance Valve [bar] *)")
    lines.append("")
    lines.append("(* Actuator Maximum Dynamic Slew Rate Limits per 10 ms cycle *)")
    lines.append("rSlewMax_u1 := 0.450;  (* Max 45.0 kN/s dynamic force rate *)")
    lines.append("rSlewMax_u2 := 0.450;  (* Max 45.0 kN/s dynamic force rate *)")
    lines.append("rSlewMax_u3 := 5.000;  (* Max 500 %/s feedrate acceleration *)")
    lines.append("rSlewMax_u4 := 3.500;  (* Max 350 bar/s pressure valve ramp *)")
    lines.append("")

    # Initial Horizon Step 0 States
    lines.append("(* Step 0: Anchor initial MPC horizon state vector to current observer states *)")
    for i in range(1, 9):
        lines.append(f"rMpc_x_0_{i} := rState_x{i};")
    lines.append("")

    # Unrolled Projected Gradient Descent across 2 iterations
    for it in range(1, 3):
        lines.append(f"(* ==================================================================================================== *)")
        lines.append(f"(* UNROLLED PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION ITERATION {it} OF 2                           *)")
        lines.append(f"(* ==================================================================================================== *)")
        lines.append("")

        # 1. Forward Trajectory Propagation across k = 0 .. 7
        lines.append(f"(* Iteration {it} - Phase A: Forward State Trajectory Propagation (k = 0 to 7) *)")
        for k in range(8):
            lines.append(f"(* Step k = {k} -> k+1 = {k+1} State Evolution *)")
            for i in range(1, 9):
                a_terms = [f"(rMatA_{i}_{j} * rMpc_x_{k}_{j})" for j in range(1, 9)]
                b_terms = [f"(rMatB_{i}_{m} * rMpc_u_{k}_{m})" for m in range(1, 5)]
                lines.append(f"rMpc_x_{k+1}_{i} :=")
                lines.append(f"    (" + " + ".join(a_terms[:4]) + " +")
                lines.append(f"     " + " + ".join(a_terms[4:]) + ") +")
                lines.append(f"    (" + " + ".join(b_terms) + ");")
            lines.append("")

        # 2. Terminal Costate at k = 8
        lines.append(f"(* Iteration {it} - Phase B: Terminal Costate Adjoint Evaluation at k = 8 *)")
        for i in range(1, 9):
            lines.append(f"rMpc_lambda_8_{i} := rMatP_{i} * (rMpc_x_8_{i} - rRef_x{i});")
        lines.append("")

        # 3. Backward Adjoint Recursion from k = 7 down to k = 1
        lines.append(f"(* Iteration {it} - Phase C: Backward Adjoint Costate Recursion (k = 7 down to 1) *)")
        for k in range(7, 0, -1):
            lines.append(f"(* Backward Costate at Step k = {k} *)")
            for i in range(1, 9):
                # Row of A^T corresponds to column i of A!
                at_terms = [f"(rMatA_{j}_{i} * rMpc_lambda_{k+1}_{j})" for j in range(1, 9)]
                lines.append(f"rMpc_lambda_{k}_{i} :=")
                lines.append(f"    (rMatQ_{i} * (rMpc_x_{k}_{i} - rRef_x{i})) +")
                lines.append(f"    (" + " + ".join(at_terms[:4]) + " +")
                lines.append(f"     " + " + ".join(at_terms[4:]) + ");")
            lines.append("")

        # 4. Control Gradient Evaluation across k = 0 .. 7
        lines.append(f"(* Iteration {it} - Phase D: Control Hamiltonian Cost Gradient wrt u[k] (k = 0 to 7) *)")
        for k in range(8):
            lines.append(f"(* Hamiltonian Gradient at Step k = {k} *)")
            for m in range(1, 5):
                # B^T row m corresponds to column m of B!
                bt_terms = [f"(rMatB_{j}_{m} * rMpc_lambda_{k+1}_{j})" for j in range(1, 9)]
                prev_u = f"rInput_u{m}_Prev" if k == 0 else f"rMpc_u_{k-1}_{m}"
                lines.append(f"rMpc_grad_{k}_{m} :=")
                lines.append(f"    (rMatR_{m} * (rMpc_u_{k}_{m} - rRef_u{m})) +")
                lines.append(f"    (" + " + ".join(bt_terms[:4]) + " +")
                lines.append(f"     " + " + ".join(bt_terms[4:]) + ") +")
                lines.append(f"    (rMatS_{m} * (rMpc_u_{k}_{m} - {prev_u}));")
            lines.append("")

        # 5. Projected Gradient Step & Actuator Constraints Enforcement
        lines.append(f"(* Iteration {it} - Phase E: Projected Gradient Update with Box & Slew Clamping (k = 0 to 7) *)")
        for k in range(8):
            lines.append(f"(* Step k = {k} Candidate Update & Projection *)")
            for m in range(1, 5):
                prev_ref = f"rInput_u{m}_Prev" if k == 0 else f"rMpc_u_{k-1}_{m}"
                lines.append(f"rMpcCandidate_u{m} := rMpc_u_{k}_{m} - (rMpcStepSize * rMpc_grad_{k}_{m});")
                lines.append(f"(* Actuator Box Limits *)")
                lines.append(f"IF rMpcCandidate_u{m} < rBoxMin_u{m} THEN")
                lines.append(f"    rMpcCandidate_u{m} := rBoxMin_u{m};")
                lines.append(f"ELSIF rMpcCandidate_u{m} > rBoxMax_u{m} THEN")
                lines.append(f"    rMpcCandidate_u{m} := rBoxMax_u{m};")
                lines.append(f"END_IF;")
                lines.append(f"(* Actuator Slew Rate Constraints *)")
                lines.append(f"IF (rMpcCandidate_u{m} - {prev_ref}) > rSlewMax_u{m} THEN")
                lines.append(f"    rMpcCandidate_u{m} := {prev_ref} + rSlewMax_u{m};")
                lines.append(f"ELSIF ({prev_ref} - rMpcCandidate_u{m}) > rSlewMax_u{m} THEN")
                lines.append(f"    rMpcCandidate_u{m} := {prev_ref} - rSlewMax_u{m};")
                lines.append(f"END_IF;")
                lines.append(f"rMpc_u_{k}_{m} := rMpcCandidate_u{m};")
            lines.append("")

    # Section 6: Performance Quadratic Cost Totalization
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 6. TOTAL ACCUMULATED HORIZON QUADRATIC OBJECTIVE COST J EVALUATION                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("rMpcTotalCost := 0.0;")
    for k in range(8):
        for i in range(1, 9):
            lines.append(f"rMpcTotalCost := rMpcTotalCost + (rMatQ_{i} * (rMpc_x_{k}_{i} - rRef_x{i}) * (rMpc_x_{k}_{i} - rRef_x{i}));")
        for m in range(1, 5):
            lines.append(f"rMpcTotalCost := rMpcTotalCost + (rMatR_{m} * (rMpc_u_{k}_{m} - rRef_u{m}) * (rMpc_u_{k}_{m} - rRef_u{m}));")
    for i in range(1, 9):
        lines.append(f"rMpcTotalCost := rMpcTotalCost + (rMatP_{i} * (rMpc_x_8_{i} - rRef_x{i}) * (rMpc_x_8_{i} - rRef_x{i}));")
    lines.append("")

    # Section 7: Optimal Actuator Output Assignment & Overbend Feedforward
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 7. OPTIMAL CONTROL COMMAND EXTRACTION & SPRINGBACK OVERBEND INJECTION                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Robot 1 Normal Force Command with Dynamic Springback Overbending Boost *)")
    lines.append("rForceCmd_Robot1 := rMpc_u_0_1 + (rOverbendAngleCalculated * 0.120);")
    lines.append("IF rForceCmd_Robot1 > rBoxMax_u1 THEN")
    lines.append("    rForceCmd_Robot1 := rBoxMax_u1;")
    lines.append("ELSIF rForceCmd_Robot1 < rBoxMin_u1 THEN")
    lines.append("    rForceCmd_Robot1 := rBoxMin_u1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Robot 2 Normal Force Command with Dynamic Springback Overbending Boost *)")
    lines.append("rForceCmd_Robot2 := rMpc_u_0_2 + (rOverbendAngleCalculated * 0.120);")
    lines.append("IF rForceCmd_Robot2 > rBoxMax_u2 THEN")
    lines.append("    rForceCmd_Robot2 := rBoxMax_u2;")
    lines.append("ELSIF rForceCmd_Robot2 < rBoxMin_u2 THEN")
    lines.append("    rForceCmd_Robot2 := rBoxMin_u2;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Robot 1 & 2 Feedrate Trajectory Override Command *)")
    lines.append("rFeedrateOverride_R1 := rMpc_u_0_3;")
    lines.append("rFeedrateOverride_R2 := rMpc_u_0_3;")
    lines.append("")
    lines.append("(* Hydraulic Bed Deflection Compensation Balance Valves *)")
    lines.append("rBedDeflectionBalValve1_Cmd := rMpc_u_0_4;")
    lines.append("rBedDeflectionBalValve2_Cmd := rMpc_u_0_4 * 0.980;")
    lines.append("")
    lines.append("(* Update Actuator Previous Scan Registers for Slew Rate Filtering *)")
    lines.append("rInput_u1_Prev := rForceCmd_Robot1;")
    lines.append("rInput_u2_Prev := rForceCmd_Robot2;")
    lines.append("rInput_u3_Prev := rFeedrateOverride_R1;")
    lines.append("rInput_u4_Prev := rBedDeflectionBalValve1_Cmd;")
    lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p4()
    print(f"Generated Phase 4 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p4_mpc.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Created scratch/hemming/hemming_p4_mpc.py successfully.")

if __name__ == "__main__":
    build_p4()
