# scratch/lrf/lrf_p4_mpc.py
# -*- coding: utf-8 -*-
"""
Module 4: Phase 3 — Receding-Horizon Model Predictive Control (MPC) Optimization
Unrolled Horizon N=8 forward state trajectory, backward adjoint costate recursion (lambda_k),
projected gradient descent (PGD) control updates, actuator rate slew limiters,
arc impedance regulation, and hunting-prevention deadbands.
"""

def generate_phase3_mpc():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")
    
    # Section 1: Seed Horizon Initial States
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.1: SEED HORIZON INITIAL STATE & CONTROL TRAJECTORIES (N=8)                                 *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Horizon step k=0 state is initialized with the current observer estimated state vector *)")
    for s in range(1, 9):
        lines.append(f"aMPC_x_traj[0, {s}] := aState_x[{s}];")
    lines.append("")
    
    lines.append("(* Horizon control sequence seed: replicate current control inputs across steps k=0..7 *)")
    for k in range(8):
        for m in range(1, 6):
            lines.append(f"aMPC_u_traj[{k}, {m}] := aControl_u[{m}];")
    lines.append("")
    
    # Section 2: Unrolled Forward State Trajectory
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.2: UNROLLED FORWARD STATE TRAJECTORY PROPAGATION: x[k+1] = A*x[k] + B*u[k]                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    
    for k in range(8):
        lines.append(f"(* --- FORWARD STEP k={k} -> k={k+1} --- *)")
        for s in range(1, 9):
            a_terms = " + ".join([f"(mA[{s}, {j}] * aMPC_x_traj[{k}, {j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(mB[{s}, {m}] * aMPC_u_traj[{k}, {m}])" for m in range(1, 6)])
            lines.append(f"aMPC_x_traj[{k+1}, {s}] := {a_terms} + {b_terms};")
        lines.append("")
        
    # Section 3: Backward Adjoint Costate Recursion
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.3: BACKWARD ADJOINT COSTATE RECURSION: lambda_N = P*e_N, lambda_k = A^T*lambda_{k+1} + Q*e_k *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Terminal costate evaluation at horizon end k=8 *)")
    for s in range(1, 9):
        p_terms = " + ".join([f"(mP[{s}, {j}] * (aMPC_x_traj[8, {j}] - aState_x_SP[{j}]))" for j in range(1, 9)])
        lines.append(f"aMPC_lambda[8, {s}] := {p_terms};")
    lines.append("")
    
    for k in range(7, -1, -1):
        lines.append(f"(* --- BACKWARD ADJOINT STEP k={k} FROM k={k+1} --- *)")
        for s in range(1, 9):
            # A^T: row j of lambda_{k+1} multiplied by mA[j, s]
            at_terms = " + ".join([f"(mA[{j}, {s}] * aMPC_lambda[{k+1}, {j}])" for j in range(1, 9)])
            q_terms = " + ".join([f"(mQ[{s}, {j}] * (aMPC_x_traj[{k}, {j}] - aState_x_SP[{j}]))" for j in range(1, 9)])
            lines.append(f"aMPC_lambda[{k}, {s}] := {at_terms} + {q_terms};")
        lines.append("")
        
    # Section 4: Projected Gradient Descent Control Updates
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.4: PROJECTED GRADIENT DESCENT (PGD) EVALUATION FOR OPTIMAL CONTROL INPUTS                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for k in range(8):
        lines.append(f"(* --- GRADIENT COMPUTATION AT HORIZON STEP k={k} --- *)")
        for m in range(1, 6):
            # R * (u_k - u_sp) + B^T * lambda_{k+1}
            r_terms = " + ".join([f"(mR[{m}, {j}] * (aMPC_u_traj[{k}, {j}] - aControl_u_SP[{j}]))" for j in range(1, 6)])
            # B^T: mB[j, m] * lambda_{k+1}[j]
            bt_terms = " + ".join([f"(mB[{j}, {m}] * aMPC_lambda[{k+1}, {j}])" for j in range(1, 9)])
            lines.append(f"aMPC_grad_u[{k}, {m}] := {r_terms} + {bt_terms};")
        lines.append("")
        
    lines.append("(* Apply gradient descent update to current control step k=0 *)")
    for m in range(1, 6):
        lines.append(f"aControl_u_SP[{m}] := aControl_u[{m}] - (rMPC_LearningRate_Alpha * aMPC_grad_u[0, {m}]);")
    lines.append("")
    
    # Section 5: Actuator Slew Limits, Proportional Mast Servo Control & Anti-Hunting Deadband
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* SECTION 3.5: ACTUATOR SLEW LIMITERS & HYDRAULIC ARC IMPEDANCE REGULATION                            *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    
    # Mast 1, 2, 3 Hydraulic Arc Regulation
    masts = [
        ("Mast1", "PhaseA", "1"),
        ("Mast2", "PhaseB", "2"),
        ("Mast3", "PhaseC", "3")
    ]
    for mast, phase, num in masts:
        lines.append(f"(* --- {mast.upper()} HYDRAULIC PROPORTIONAL SERVO IMPEDANCE REGULATOR --- *)")
        lines.append(f"rTemp_Calc1 := rArc_Impedance_{phase}_mOhm - r{phase}_Impedance_SP_mOhm;")
        lines.append(f"IF ABS(rTemp_Calc1) <= rArc_Deadband_Impedance_mOhm THEN")
        lines.append(f"    (* Inside deadband: suppress servo jitter to prevent hydraulic hunting and wear *)")
        lines.append(f"    rTemp_Calc2 := 0.0;")
        lines.append(f"ELSE")
        lines.append(f"    (* Proportional impedance error response *)")
        lines.append(f"    (* If Impedance is HIGH, arc is long -> LOWER electrode (negative command) *)")
        lines.append(f"    (* If Impedance is LOW, arc is short -> RAISE electrode (positive command) *)")
        lines.append(f"    rTemp_Calc2 := -1.0 * rTemp_Calc1 * 25.0;")
        lines.append(f"END_IF;")
        lines.append(f"")
        lines.append(f"(* Slew rate limiter for {mast} *)")
        lines.append(f"rTemp_Diff12 := rTemp_Calc2 - r{mast}_ServoFlow_Pct;")
        lines.append(f"IF rTemp_Diff12 > rMaxDeltaU_Mast_Pct THEN")
        lines.append(f"    r{mast}_ServoFlow_Pct := r{mast}_ServoFlow_Pct + rMaxDeltaU_Mast_Pct;")
        lines.append(f"ELSIF rTemp_Diff12 < -rMaxDeltaU_Mast_Pct THEN")
        lines.append(f"    r{mast}_ServoFlow_Pct := r{mast}_ServoFlow_Pct - rMaxDeltaU_Mast_Pct;")
        lines.append(f"ELSE")
        lines.append(f"    r{mast}_ServoFlow_Pct := rTemp_Calc2;")
        lines.append(f"END_IF;")
        lines.append(f"")
        lines.append(f"(* Actuator physical saturation clamping *)")
        lines.append(f"IF r{mast}_ServoFlow_Pct > rU_Max_Mast_Pct THEN")
        lines.append(f"    r{mast}_ServoFlow_Pct := rU_Max_Mast_Pct;")
        lines.append(f"ELSIF r{mast}_ServoFlow_Pct < rU_Min_Mast_Pct THEN")
        lines.append(f"    r{mast}_ServoFlow_Pct := rU_Min_Mast_Pct;")
        lines.append(f"END_IF;")
        lines.append(f"")
        lines.append(f"(* Pilot-operated check valve brake release permissive *)")
        lines.append(f"b{mast}_HydraulicBrake_Release := (ABS(r{mast}_ServoFlow_Pct) > 1.0) AND bLRF_Permissive_Run AND (NOT bMast_EmergencyFreeze);")
        lines.append(f"")

    # Bottom Argon Mass Flow Regulation
    lines.append("(* --- DUAL POROUS PLUG ARGON MASS FLOW REGULATOR --- *)")
    lines.append("(* Distribute optimal MPC argon flow setpoint aControl_u_SP[2] equally between plugs *)")
    lines.append("rTemp_Calc1 := aControl_u_SP[2] * 0.50;")
    lines.append("IF rTemp_Calc1 < rU_Min_Argon_Nm3_h THEN")
    lines.append("    rTemp_Calc1 := rU_Min_Argon_Nm3_h;")
    lines.append("ELSIF rTemp_Calc1 > (rU_Max_Argon_Nm3_h * 0.50) THEN")
    lines.append("    rTemp_Calc1 := rU_Max_Argon_Nm3_h * 0.50;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Slew rate limiter for Plug 1 *)")
    lines.append("rTemp_Diff12 := rTemp_Calc1 - rPlug1_ArgonFlow_Cmd_Nm3_h;")
    lines.append("IF rTemp_Diff12 > rMaxDeltaU_Argon_Nm3_h THEN")
    lines.append("    rPlug1_ArgonFlow_Cmd_Nm3_h := rPlug1_ArgonFlow_Cmd_Nm3_h + rMaxDeltaU_Argon_Nm3_h;")
    lines.append("ELSIF rTemp_Diff12 < -rMaxDeltaU_Argon_Nm3_h THEN")
    lines.append("    rPlug1_ArgonFlow_Cmd_Nm3_h := rPlug1_ArgonFlow_Cmd_Nm3_h - rMaxDeltaU_Argon_Nm3_h;")
    lines.append("ELSE")
    lines.append("    rPlug1_ArgonFlow_Cmd_Nm3_h := rTemp_Calc1;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Slew rate limiter for Plug 2 *)")
    lines.append("rTemp_Diff23 := rTemp_Calc1 - rPlug2_ArgonFlow_Cmd_Nm3_h;")
    lines.append("IF rTemp_Diff23 > rMaxDeltaU_Argon_Nm3_h THEN")
    lines.append("    rPlug2_ArgonFlow_Cmd_Nm3_h := rPlug2_ArgonFlow_Cmd_Nm3_h + rMaxDeltaU_Argon_Nm3_h;")
    lines.append("ELSIF rTemp_Diff23 < -rMaxDeltaU_Argon_Nm3_h THEN")
    lines.append("    rPlug2_ArgonFlow_Cmd_Nm3_h := rPlug2_ArgonFlow_Cmd_Nm3_h - rMaxDeltaU_Argon_Nm3_h;")
    lines.append("ELSE")
    lines.append("    rPlug2_ArgonFlow_Cmd_Nm3_h := rTemp_Calc1;")
    lines.append("END_IF;")
    lines.append("")
    
    # Multi-Channel Cored-Wire Feeder Regulation
    lines.append("(* --- MULTI-CHANNEL CORED-WIRE FEEDER REGULATOR --- *)")
    lines.append("(* Feeder 1: Aluminum deoxidation wire *)")
    lines.append("IF aControl_u_SP[4] > 0.50 THEN")
    lines.append("    bWireFeeder1_Run := TRUE;")
    lines.append("    rTemp_Calc1 := aControl_u_SP[4] / 0.125; (* Convert kg/min to linear m/min *)")
    lines.append("    IF rTemp_Calc1 > rU_Max_Wire_m_min THEN rTemp_Calc1 := rU_Max_Wire_m_min; END_IF;")
    lines.append("    rWireFeeder1_Speed_Cmd_m_min := rTemp_Calc1;")
    lines.append("ELSE")
    lines.append("    bWireFeeder1_Run := FALSE;")
    lines.append("    rWireFeeder1_Speed_Cmd_m_min := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    
    # On-Load Tap Changer (OLTC) Transformer Optimization
    lines.append("(* --- TRANSFORMER ON-LOAD TAP CHANGER (OLTC) REGULATION --- *)")
    lines.append("(* Select target transformer tap based on MPC optimal active power aControl_u_SP[1] *)")
    lines.append("IF aControl_u_SP[1] > 20.0 THEN")
    lines.append("    nTarget_Tap_Position := 16; (* Heavy power melting tap *)")
    lines.append("ELSIF aControl_u_SP[1] > 15.0 THEN")
    lines.append("    nTarget_Tap_Position := 12; (* Medium heating tap *)")
    lines.append("ELSIF aControl_u_SP[1] > 8.0 THEN")
    lines.append("    nTarget_Tap_Position := 8;  (* Holding & slag liquefaction tap *)")
    lines.append("ELSE")
    lines.append("    nTarget_Tap_Position := 4;  (* Soft low-power trim tap *)")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* Generate pulsed contactor commands for OLTC motor drive *)")
    lines.append("IF nTransformer_Tap_Position < nTarget_Tap_Position THEN")
    lines.append("    bTapChanger_Raise_Cmd := TRUE;")
    lines.append("    bTapChanger_Lower_Cmd := FALSE;")
    lines.append("ELSIF nTransformer_Tap_Position > nTarget_Tap_Position THEN")
    lines.append("    bTapChanger_Raise_Cmd := FALSE;")
    lines.append("    bTapChanger_Lower_Cmd := TRUE;")
    lines.append("ELSE")
    lines.append("    bTapChanger_Raise_Cmd := FALSE;")
    lines.append("    bTapChanger_Lower_Cmd := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_mpc()
    print(f"Phase 3 MPC generated: {len(content):,} characters, {len(content.splitlines()):,} lines")
