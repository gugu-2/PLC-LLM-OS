# scratch/ev_builder/mod_phase3_mpc.py
"""
Generates Phase 3: Receding-Horizon Model Predictive Control (MPC) with Unrolled N=8 Horizon.
Includes:
- State reference trajectory generation
- Quadratic cost weights Q, R, P initialization
- Unrolled forward state prediction (k=0..7, states 1..8)
- Unrolled quadratic cost evaluation
- Unrolled backward adjoint costate recursion (k=7..0, costates 1..8)
- Projected Gradient Descent (PGD) with 6 iterations
- Space Vector PWM (SVPWM) hexagon voltage limit clamping
- Battery pack discharge and regen power limits clamping
- Final voltage command synthesis and modulation index calculation
"""

def generate_phase3():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED HORIZON N=8                                   *)")
    a("(* ==================================================================================================================== *)")
    a("(* Formulates analytical forward state trajectory prediction over N=8 preview steps (Ts = 1.0 [ms], Horizon = 8.0 [ms]).*)")
    a("(* Backward adjoint costate recursion evaluates exact analytical gradients. Projected Gradient Descent (PGD) enforces    *)")
    a("(* physical Space Vector PWM voltage hexagon limits and battery pack electrical power slew rate limits.                 *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* Step 3.1: Initialize Quadratic Cost Functional Weighting Matrices Q, R, P *)")
    a("arrMPC_Q_Weights[1] := 180.0; (* omega_e_L speed tracking penalty *)")
    a("arrMPC_Q_Weights[2] := 180.0; (* omega_e_R speed tracking penalty *)")
    a("arrMPC_Q_Weights[3] := 45.0;  (* id_L demagnetization tracking penalty *)")
    a("arrMPC_Q_Weights[4] := 120.0; (* iq_L torque current tracking penalty *)")
    a("arrMPC_Q_Weights[5] := 45.0;  (* id_R demagnetization tracking penalty *)")
    a("arrMPC_Q_Weights[6] := 120.0; (* iq_R torque current tracking penalty *)")
    a("arrMPC_Q_Weights[7] := 350.0; (* DeltaTheta_sh half-shaft windup suppression penalty *)")
    a("arrMPC_Q_Weights[8] := 250.0; (* vdc_ripple DC-link capacitor ripple suppression penalty *)")
    a("")
    a("arrMPC_R_Weights[1] := 0.085; (* vd_L control effort penalty *)")
    a("arrMPC_R_Weights[2] := 0.085; (* vq_L control effort penalty *)")
    a("arrMPC_R_Weights[3] := 0.085; (* vd_R control effort penalty *)")
    a("arrMPC_R_Weights[4] := 0.085; (* vq_R control effort penalty *)")
    a("")
    a("arrMPC_P_Weights[1] := 450.0; (* Terminal state penalties *)")
    a("arrMPC_P_Weights[2] := 450.0;")
    a("arrMPC_P_Weights[3] := 95.0;")
    a("arrMPC_P_Weights[4] := 280.0;")
    a("arrMPC_P_Weights[5] := 95.0;")
    a("arrMPC_P_Weights[6] := 280.0;")
    a("arrMPC_P_Weights[7] := 800.0;")
    a("arrMPC_P_Weights[8] := 550.0;")
    a("")

    a("(* Step 3.2: Compute Physical Actuator Constraints *)")
    a("(* Space Vector Inscribed Voltage Hexagon Radius: V_max = V_dc / Sqrt(3) *)")
    a("rMPC_VoltageLimitHexagon := rTMR_DCLinkVolt_VotedOutput * rConst_InvSqrt3;")
    a("rMPC_BatteryPowerDischargeLimit := rBatteryMaxDischargePowerLimit * 1000.0; (* [W] *)")
    a("rMPC_BatteryPowerRegenLimit := -rBatteryMaxRegenChargePowerLimit * 1000.0; (* [W] *)")
    a("")

    a("(* Step 3.3: Reference State Trajectory Formulation across Preview Horizon k=0..8 *)")
    for k in range(9):
        a(f"(* Reference Vector for Step k={k} *)")
        a(f"arrMPC_Ref_x{k}[1] := (rVehicleSpeedKmh / 3.6 / rParam_WheelRadius_Rw) * rParam_GearRatio_iAxle * rParam_MotorPolePairs_p;")
        a(f"arrMPC_Ref_x{k}[2] := (rVehicleSpeedKmh / 3.6 / rParam_WheelRadius_Rw) * rParam_GearRatio_iAxle * rParam_MotorPolePairs_p;")
        a(f"arrMPC_Ref_x{k}[3] := rFSM_MTPA_Id_Setpoint_L + rFSM_FluxWeakening_Id_L;")
        a(f"arrMPC_Ref_x{k}[4] := rFSM_MTPA_Iq_Setpoint_L;")
        a(f"arrMPC_Ref_x{k}[5] := rFSM_MTPA_Id_Setpoint_R + rFSM_FluxWeakening_Id_R;")
        a(f"arrMPC_Ref_x{k}[6] := rFSM_MTPA_Iq_Setpoint_R;")
        a(f"arrMPC_Ref_x{k}[7] := 0.0; (* Anti-twist target: zero residual shaft windup *)")
        a(f"arrMPC_Ref_x{k}[8] := 0.0; (* Anti-ripple target: zero DC-link capacitor ripple *)")
    a("")

    a("(* Step 3.4: Seed Initial State Trajectory at Horizon Step k=0 *)")
    for i in range(1, 9):
        a(f"arrMPC_State_x0[{i}] := arrState_x[{i}];")
    a("")

    a("(* Seed Warm-Start Control Trajectories across Horizon k=0..7 *)")
    for k in range(8):
        for m in range(1, 5):
            a(f"arrMPC_Control_u{k}[{m}] := arrControl_u_prev[{m}];")
    a("")

    a("(* Step 3.5: Projected Gradient Descent (PGD) Optimization Loop (6 Iterations) *)")
    a("FOR iMPC_IterCount := 1 TO 6 DO")
    a("")
    a("    (* 3.5.1: Unrolled Forward State Propagation across Horizon k=0..7 *)")
    for k in range(8):
        next_k = k + 1
        a(f"    (* Step k={k} -> k={next_k} *)")
        for i in range(1, 9):
            terms_A = [f"(arrA_Matrix[{i}, {j}] * arrMPC_State_x{k}[{j}])" for j in range(1, 9)]
            terms_B = [f"(arrB_Matrix[{i}, {m}] * arrMPC_Control_u{k}[{m}])" for m in range(1, 5)]
            sum_str = " + ".join(terms_A + terms_B)
            a(f"    arrMPC_State_x{next_k}[{i}] := {sum_str};")
        a("")

    a("    (* 3.5.2: Terminal Adjoint Costate Vector lambda_8 = P * (x_8 - x_ref_8) *)")
    for i in range(1, 9):
        a(f"    arrMPC_Costate_lambda8[{i}] := arrMPC_P_Weights[{i}] * (arrMPC_State_x8[{i}] - arrMPC_Ref_x8[{i}]);")
    a("")

    a("    (* 3.5.3: Backward Adjoint Costate Recursion lambda_k = Q * (x_k - x_ref_k) + A^T * lambda_k+1 *)")
    for k in range(7, -1, -1):
        next_k = k + 1
        a(f"    (* Backward Step k={k} from Costate k={next_k} *)")
        for i in range(1, 9):
            # A^T * lambda_next: sum over j of A[j, i] * lambda_next[j]
            terms_AT = [f"(arrA_Matrix[{j}, {i}] * arrMPC_Costate_lambda{next_k}[{j}])" for j in range(1, 9)]
            sum_AT = " + ".join(terms_AT)
            a(f"    arrMPC_Costate_lambda{k}[{i}] := (arrMPC_Q_Weights[{i}] * (arrMPC_State_x{k}[{i}] - arrMPC_Ref_x{k}[{i}])) + {sum_AT};")
        a("")

    a("    (* 3.5.4: Projected Gradient Descent Step & Hexagon Boundary Projection *)")
    for k in range(8):
        next_k = k + 1
        a(f"    (* Gradient Evaluation & Projection for Step k={k} *)")
        for m in range(1, 5):
            # B^T * lambda_next: sum over i of B[i, m] * lambda_next[i]
            terms_BT = [f"(arrB_Matrix[{i}, {m}] * arrMPC_Costate_lambda{next_k}[{i}])" for i in range(1, 9)]
            sum_BT = " + ".join(terms_BT)
            a(f"    arrMPC_Grad_u{k}[{m}] := (arrMPC_R_Weights[{m}] * arrMPC_Control_u{k}[{m}]) + {sum_BT};")
            a(f"    arrMPC_Control_u{k}[{m}] := arrMPC_Control_u{k}[{m}] - (rMPC_StepSize_Gamma * arrMPC_Grad_u{k}[{m}]);")
        a("")
        a(f"    (* Left Inverter Space Vector Hexagon Voltage Limit Projection *)")
        a(f"    rTempCalc_A := SQRT((arrMPC_Control_u{k}[1] * arrMPC_Control_u{k}[1]) + (arrMPC_Control_u{k}[2] * arrMPC_Control_u{k}[2]));")
        a(f"    IF (rTempCalc_A > rMPC_VoltageLimitHexagon AND rTempCalc_A > 0.001) THEN")
        a(f"        arrMPC_Control_u{k}[1] := arrMPC_Control_u{k}[1] * (rMPC_VoltageLimitHexagon / rTempCalc_A);")
        a(f"        arrMPC_Control_u{k}[2] := arrMPC_Control_u{k}[2] * (rMPC_VoltageLimitHexagon / rTempCalc_A);")
        a(f"    END_IF;")
        a("")
        a(f"    (* Right Inverter Space Vector Hexagon Voltage Limit Projection *)")
        a(f"    rTempCalc_B := SQRT((arrMPC_Control_u{k}[3] * arrMPC_Control_u{k}[3]) + (arrMPC_Control_u{k}[4] * arrMPC_Control_u{k}[4]));")
        a(f"    IF (rTempCalc_B > rMPC_VoltageLimitHexagon AND rTempCalc_B > 0.001) THEN")
        a(f"        arrMPC_Control_u{k}[3] := arrMPC_Control_u{k}[3] * (rMPC_VoltageLimitHexagon / rTempCalc_B);")
        a(f"        arrMPC_Control_u{k}[4] := arrMPC_Control_u{k}[4] * (rMPC_VoltageLimitHexagon / rTempCalc_B);")
        a(f"    END_IF;")
        a("")
        a(f"    (* Battery Pack Real-Time Electrical Power Envelope Projection *)")
        a(f"    rTempCalc_C := 1.50 * ((arrMPC_Control_u{k}[1] * arrMPC_State_x{k}[3]) + (arrMPC_Control_u{k}[2] * arrMPC_State_x{k}[4]) + (arrMPC_Control_u{k}[3] * arrMPC_State_x{k}[5]) + (arrMPC_Control_u{k}[4] * arrMPC_State_x{k}[6]));")
        a(f"    IF (rTempCalc_C > rMPC_BatteryPowerDischargeLimit AND rTempCalc_C > 1000.0) THEN")
        a(f"        rTempCalc_D := rMPC_BatteryPowerDischargeLimit / rTempCalc_C;")
        a(f"        arrMPC_Control_u{k}[2] := arrMPC_Control_u{k}[2] * rTempCalc_D;")
        a(f"        arrMPC_Control_u{k}[4] := arrMPC_Control_u{k}[4] * rTempCalc_D;")
        a(f"    ELSIF (rTempCalc_C < rMPC_BatteryPowerRegenLimit AND rTempCalc_C < -1000.0) THEN")
        a(f"        rTempCalc_E := rMPC_BatteryPowerRegenLimit / rTempCalc_C;")
        a(f"        arrMPC_Control_u{k}[2] := arrMPC_Control_u{k}[2] * rTempCalc_E;")
        a(f"        arrMPC_Control_u{k}[4] := arrMPC_Control_u{k}[4] * rTempCalc_E;")
        a(f"    END_IF;")
        a("")

    a("END_FOR; (* End of Projected Gradient Descent Loop *)")
    a("")

    a("(* Step 3.6: Receding Horizon Policy - Extract and Apply Control at Horizon Step k=0 *)")
    a("arrControl_u[1] := arrMPC_Control_u0[1];")
    a("arrControl_u[2] := arrMPC_Control_u0[2];")
    a("arrControl_u[3] := arrMPC_Control_u0[3];")
    a("arrControl_u[4] := arrMPC_Control_u0[4];")
    a("")
    a("(* Save Preceding Controls for Slew-Rate Evaluation and Warm-Start Initialization *)")
    for m in range(1, 5):
        a(f"arrControl_u_prev[{m}] := arrControl_u[{m}];")
    a("")

    a("(* Step 3.7: Space Vector Voltage Command Synthesis & Active Ripple Damping Injection *)")
    a("rVoltageCommand_Vd_L := arrControl_u[1];")
    a("rVoltageCommand_Vq_L := arrControl_u[2] + rDCLinkCapacitorDampingVoltage;")
    a("rVoltageCommand_Vd_R := arrControl_u[3];")
    a("rVoltageCommand_Vq_R := arrControl_u[4] - rDCLinkCapacitorDampingVoltage;")
    a("")

    a("(* Space Vector Modulation Linear Modulation Index Calculation (m = V_phase_peak / (V_dc / Sqrt(3))) *)")
    a("IF (rTMR_DCLinkVolt_VotedOutput > 100.0) THEN")
    a("    rModulationIndex_L := SQRT((rVoltageCommand_Vd_L * rVoltageCommand_Vd_L) + (rVoltageCommand_Vq_L * rVoltageCommand_Vq_L)) / (rTMR_DCLinkVolt_VotedOutput * rConst_InvSqrt3);")
    a("    rModulationIndex_R := SQRT((rVoltageCommand_Vd_R * rVoltageCommand_Vd_R) + (rVoltageCommand_Vq_R * rVoltageCommand_Vq_R)) / (rTMR_DCLinkVolt_VotedOutput * rConst_InvSqrt3);")
    a("ELSE")
    a("    rModulationIndex_L := 0.0;")
    a("    rModulationIndex_R := 0.0;")
    a("END_IF;")
    a("")

    return lines

print("mod_phase3_mpc loaded.")
