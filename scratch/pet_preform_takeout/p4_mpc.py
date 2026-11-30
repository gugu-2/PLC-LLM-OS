#!/usr/bin/env python3
"""
p4_mpc.py - Module 4 for FB_Plastics_PET_PreformMolding_RoboticCoolingTakeout
Generates:
- Phase 3: Receding-Horizon Model Predictive Control (MPC) Optimization (Horizon N=8)
- Unrolled Real-Time Iteration Projected Gradient Descent (RTI-PGD)
- Stage-Dependent 8-Step Reference Trajectory Synthesis across Injection Molding Cycles
- Unrolled N=8 Dense 8x8 Forward State Rollout & Output Prediction
- Adjoint / Costate Backward Dynamic Propagation lambda[k, st]
- Unrolled Gradient Synthesis dJ/dU[k, act]
- PGD Control Move Updates with Actuator Saturation & Slew Rate Limits
"""

def generate_p4_mpc() -> str:
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME RTI-PGD                  *)")
    lines.append("(*          STAGE-DEPENDENT MULTI-VARIABLE INJECTION & ROBOTIC COOLING TRAJECTORY TRACKING            *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    lines.append("(* Step 3.1: Synthesize 8-Step Dynamic Reference Trajectories Y_ref[k, out] Based on Sub-State *)")
    lines.append("CASE iInjectionSubState OF")
    lines.append("    1: (* Sub-Phase 1: Mold Close & Tonnage Build [kN] *)")
    for k in range(1, 9):
        tonnage_target = 5000.0 * (k / 8.0)
        lines.append(f"        aMPC_Y_Ref[{k},1] := 0.0;    (* Cavity Pressure Ref [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},2] := 245.0;  (* Screw Position Ref [mm] *)")
        lines.append(f"        aMPC_Y_Ref[{k},3] := 15.0;   (* Inj Line Pressure Ref [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 282.0;  (* Melt Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 285.0;  (* Gate Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 25.0;   (* Preform Skin Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 3.2;    (* Water Delta-T Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},8] := {tonnage_target:.1f}; (* Clamping Tonnage Target [kN] *)")

    lines.append("    2: (* Sub-Phase 2: High-Speed Injection Filling [bar] *)")
    for k in range(1, 9):
        cav_press_target = 680.0 * (k / 8.0)
        screw_pos_target = 245.0 - (195.0 * (k / 8.0))
        inj_press_target = 185.0 * (k / 8.0)
        lines.append(f"        aMPC_Y_Ref[{k},1] := {cav_press_target:.1f}; (* Cavity Pressure Fill Ramp [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},2] := {screw_pos_target:.1f}; (* Screw Position Advance [mm] *)")
        lines.append(f"        aMPC_Y_Ref[{k},3] := {inj_press_target:.1f}; (* Inj Hydraulic Line Pressure [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 282.0;  (* Melt Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 286.0;  (* Gate Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 65.0;   (* Preform Skin Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 4.5;    (* Water Delta-T Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},8] := 5000.0; (* Locked Tonnage Hold [kN] *)")

    lines.append("    3: (* Sub-Phase 3: Multi-Stage Pack & Hold Pressure Profile [bar] *)")
    for k in range(1, 9):
        factor = 1.0 - (0.04 * k)
        lines.append(f"        aMPC_Y_Ref[{k},1] := 620.0 - (8.0 * {k}.0); (* Cavity Pack Relaxation [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},2] := rTarget_Cushion_mm;   (* Target End-of-Hold Cushion [mm] *)")
        lines.append(f"        aMPC_Y_Ref[{k},3] := rTarget_HoldPress_bar * {factor:.2f}; (* Holding Hydraulic Line Pressure [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 281.0;  (* Melt Temp Ref [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 272.0 - (3.5 * {k}.0); (* Gate Freezing-Off Curve [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 55.0 - (2.0 * {k}.0);  (* Core Solidification Skin Temp [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 5.2;    (* Peak Exothermic Water Delta-T [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},8] := 5000.0; (* Locked Tonnage Hold [kN] *)")

    lines.append("    4: (* Sub-Phase 4: Screw Recovery & Dynamic Melt Plasticizing [rpm] *)")
    for k in range(1, 9):
        frac = k / 8.0
        lines.append(f"        aMPC_Y_Ref[{k},1] := 0.0;    (* Gate Frozen: Cavity Zero Gauge [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},2] := rTarget_Cushion_mm + ((245.0 - rTarget_Cushion_mm) * {frac:.4f}); (* Screw Recovery Retract [mm] *)")
        lines.append(f"        aMPC_Y_Ref[{k},3] := 95.0;   (* Screw Backpressure Line Pressure [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 282.5;  (* Extruder Shear Homogenized Melt [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 265.0;  (* Frozen Gate Temp [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 35.0;   (* Preform Core Cooling in Mold [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 3.8;    (* Sustained Water Delta-T [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},8] := 5000.0; (* Locked Tonnage Hold [kN] *)")

    lines.append("    5: (* Sub-Phase 5: Mold Decompression & High-Speed Mold Opening [mm] *)")
    for k in range(1, 9):
        tonnage_decomp = 5000.0 * (1.0 - (k / 8.0))
        lines.append(f"        aMPC_Y_Ref[{k},1] := 0.0;    (* Cavity Pressure Zero [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},2] := 245.0;  (* Screw Dosed Position [mm] *)")
        lines.append(f"        aMPC_Y_Ref[{k},3] := 0.0;    (* Inj Pressure Zero [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 282.5;  (* Melt Pool Temp [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 265.0;  (* Gate Tip Temp [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 30.0;   (* Demold Temperature [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 2.5;    (* Water Delta-T Idle [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},8] := {tonnage_decomp:.1f}; (* Tonnage Decompression Ramp [kN] *)")

    lines.append("    6: (* Sub-Phase 6: Multi-Axis Take-Out Robot Fast Dive & 4-Stage Cool-Jet Blow [bar] *)")
    for k in range(1, 9):
        lines.append(f"        aMPC_Y_Ref[{k},1] := 0.0;    (* Cavity Zero [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},2] := 245.0;  (* Screw Dosed Position [mm] *)")
        lines.append(f"        aMPC_Y_Ref[{k},3] := 0.0;    (* Inj Line Zero [bar] *)")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 282.5;  (* Melt Pool Temp [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 265.0;  (* Gate Tip Temp [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 22.0;   (* Target Preform Post-Cool Tube Skin [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 1.8;    (* Water Delta-T Idle [deg C] *)")
        lines.append(f"        aMPC_Y_Ref[{k},8] := 0.0;    (* Platen Open Zero Tonnage [kN] *)")

    lines.append("    ELSE (* Default Safe Standby Reference Trajectories *)")
    for k in range(1, 9):
        lines.append(f"        aMPC_Y_Ref[{k},1] := 0.0;")
        lines.append(f"        aMPC_Y_Ref[{k},2] := aVec_X[2];")
        lines.append(f"        aMPC_Y_Ref[{k},3] := 0.0;")
        lines.append(f"        aMPC_Y_Ref[{k},4] := 280.0;")
        lines.append(f"        aMPC_Y_Ref[{k},5] := 280.0;")
        lines.append(f"        aMPC_Y_Ref[{k},6] := 25.0;")
        lines.append(f"        aMPC_Y_Ref[{k},7] := 1.5;")
        lines.append(f"        aMPC_Y_Ref[{k},8] := 0.0;")
    lines.append("END_CASE;")
    lines.append("")

    lines.append("(* Step 3.2: Warm-Start Shift of Horizon Control Sequence U_Plan *)")
    for act in range(1, 9):
        lines.append(f"aMPC_X_Pred[0,{act}] := aVec_X[{act}];")
        for k in range(1, 8):
            lines.append(f"aMPC_U_Plan[{k},{act}] := aMPC_U_Plan[{k+1},{act}];")
        lines.append(f"aMPC_U_Plan[8,{act}] := aMPC_U_Plan[7,{act}];")
    lines.append("")

    lines.append("(* Step 3.3: Dense Unrolled N=8 Forward State Rollout & Output Prediction *)")
    for k in range(1, 9):
        lines.append(f"(* --- Horizon Step k={k}: State Rollout X[{k}] = A*X[{k-1}] + B*U[{k}] --- *)")
        for st in range(1, 9):
            a_terms = " + ".join([f"(aMat_A[{st},{j}] * aMPC_X_Pred[{k-1},{j}])" for j in range(1, 9)])
            b_terms = " + ".join([f"(aMat_B[{st},{j}] * aMPC_U_Plan[{k},{j}])" for j in range(1, 9)])
            lines.append(f"aMPC_X_Pred[{k},{st}] := {a_terms} + {b_terms};")

        lines.append(f"(* Horizon Step k={k}: Output Prediction Y[{k}] = C*X[{k}] + D*U[{k}] *)")
        for out in range(1, 9):
            c_terms = " + ".join([f"(aMat_C[{out},{j}] * aMPC_X_Pred[{k},{j}])" for j in range(1, 9)])
            d_terms = " + ".join([f"(aMat_D[{out},{j}] * aMPC_U_Plan[{k},{j}])" for j in range(1, 9)])
            lines.append(f"aMPC_Y_Pred[{k},{out}] := {c_terms} + {d_terms};")
        lines.append("")

    lines.append("(* Step 3.4: Horizon Stage Cost Accumulation J *)")
    lines.append("rMPC_Cost_Total := 0.0;")
    for k in range(1, 8):
        for st in range(1, 9):
            lines.append(f"rTempVar := aMPC_Y_Pred[{k},{st}] - aMPC_Y_Ref[{k},{st}];")
            lines.append(f"rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_Q[{st}] * rTempVar * rTempVar);")
            lines.append(f"rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[{st}] * aMPC_U_Plan[{k},{st}] * aMPC_U_Plan[{k},{st}]);")
    for st in range(1, 9):
        lines.append(f"rTempVar := aMPC_Y_Pred[8,{st}] - aMPC_Y_Ref[8,{st}];")
        lines.append(f"rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_P[{st}] * rTempVar * rTempVar);")
        lines.append(f"rMPC_Cost_Total := rMPC_Cost_Total + (aMPC_R[{st}] * aMPC_U_Plan[8,{st}] * aMPC_U_Plan[8,{st}]);")
    lines.append("")

    lines.append("(* Step 3.5: Adjoint / Costate Backward Dynamic Propagation lambda[k, st] *)")
    lines.append("(* Terminal Costate Step k=8: lambda[8] = C^T * P * (Y[8] - Y_ref[8]) *)")
    for st in range(1, 9):
        err_term = f"(aMPC_Y_Pred[8,{st}] - aMPC_Y_Ref[8,{st}])"
        lines.append(f"aMPC_Lambda[8,{st}] := aMat_C[{st},{st}] * aMPC_P[{st}] * {err_term};")
    lines.append("")

    for k in range(7, 0, -1):
        lines.append(f"(* Backward Adjoint Step k={k}: lambda[{k}] = C^T * Q * e[{k}] + A^T * lambda[{k+1}] *)")
        for st in range(1, 9):
            err_term = f"(aMPC_Y_Pred[{k},{st}] - aMPC_Y_Ref[{k},{st}])"
            stage_term = f"(aMat_C[{st},{st}] * aMPC_Q[{st}] * {err_term})"
            at_terms = " + ".join([f"(aMat_A[{j},{st}] * aMPC_Lambda[{k+1},{j}])" for j in range(1, 9)])
            lines.append(f"aMPC_Lambda[{k},{st}] := {stage_term} + {at_terms};")
        lines.append("")

    lines.append("(* Step 3.6: Unrolled Cost Functional Gradient Synthesis dJ/dU[k, act] *)")
    for k in range(1, 9):
        lines.append(f"(* --- Horizon Step k={k}: Gradient dJ/dU[{k}] = R*U + S*(U - U_prev) + B^T*lambda[{k}] --- *)")
        for act in range(1, 9):
            r_term = f"(aMPC_R[{act}] * aMPC_U_Plan[{k},{act}])"
            prev_u = f"aMPC_U_Prev[{act}]" if k == 1 else f"aMPC_U_Plan[{k-1},{act}]"
            s_term = f"(aMPC_S[{act}] * (aMPC_U_Plan[{k},{act}] - {prev_u}))"
            bt_terms = " + ".join([f"(aMat_B[{j},{act}] * aMPC_Lambda[{k},{j}])" for j in range(1, 9)])
            lines.append(f"aMPC_Grad[{k},{act}] := {r_term} + {s_term} + {bt_terms};")
        lines.append("")

    lines.append("(* Step 3.7: Projected Gradient Descent (PGD) Updates with Saturation & Slew Clamping *)")
    for k in range(1, 9):
        for act in range(1, 9):
            lines.append(f"rTempVar := aMPC_U_Plan[{k},{act}] - (rMPC_StepSize * aMPC_Grad[{k},{act}]);")
            lines.append(f"aMPC_U_Plan[{k},{act}] := LIMIT(aMPC_U_Min[{act}], rTempVar, aMPC_U_Max[{act}]);")
            if k == 1:
                lines.append(f"aMPC_U_Plan[1,{act}] := LIMIT(aMPC_U_Prev[{act}] - aMPC_dU_Max[{act}], aMPC_U_Plan[1,{act}], aMPC_U_Prev[{act}] + aMPC_dU_Max[{act}]);")
        lines.append("")

    lines.append("(* Step 3.8: Apply Optimal Control Step k=1 to Physical System Commands *)")
    lines.append("rInj_ServoVelocityCmd_mps   := aMPC_U_Plan[1,1];")
    lines.append("rInj_HoldPressureCmd_bar    := aMPC_U_Plan[1,2];")
    lines.append("rScrew_RecoverySpeedCmd_rpm := aMPC_U_Plan[1,3];")
    lines.append("rScrew_BackPressureCmd_bar  := aMPC_U_Plan[1,4];")
    lines.append("(* Manifold heater duty trim u5 [%] *)")
    lines.append("(* Post-mold Cool-Jet blow pressure u6 [bar] *)")
    lines.append("(* Mold core chilled water balancing valve u7 [%] *)")
    lines.append("(* Toggle clamp servo locking torque bias u8 [kN] *)")
    lines.append("")
    lines.append("(* Store Applied Controls as Previous History *)")
    for act in range(1, 9):
        lines.append(f"aMPC_U_Prev[{act}] := aMPC_U_Plan[1,{act}];")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_p4_mpc()
    print(f"p4_mpc: {len(content)} characters, {len(content.splitlines())} lines.")
