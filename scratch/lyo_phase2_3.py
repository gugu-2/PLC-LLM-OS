# -*- coding: utf-8 -*-
"""
lyo_phase2_3.py — Phase 2 (Savitzky-Golay Filtering & State-Space Observer) and
Phase 3 (Receding-Horizon MPC with Adjoint Costate Recursion & PGD)
for FB_Pharma_Lyophilization_SublimationChamberVacuum
"""

def get_phase2_3():
    return """
(* ================================================================================================================== *)
(* PHASE 2: SAVITZKY-GOLAY 5-POINT FILTERING & FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION                   *)
(* ================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 2A: SAVITZKY-GOLAY 5-POINT DIGITAL POLYNOMIAL SMOOTHING FILTERS                                         *)
(* Rejects instrumentation electrical noise and sensor quantization ripple without introducing phase lag              *)
(* Quadratic polynomial convolution weights: [-3, 12, 17, 12, -3] / 35                                               *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* Shift FIFO History Buffers *)
rBuf_Baratron[1] := rBuf_Baratron[2];
rBuf_Baratron[2] := rBuf_Baratron[3];
rBuf_Baratron[3] := rBuf_Baratron[4];
rBuf_Baratron[4] := rBuf_Baratron[5];
rBuf_Baratron[5] := rPressure_Baratron_Voted_ubar;

rBuf_Pirani[1] := rBuf_Pirani[2];
rBuf_Pirani[2] := rBuf_Pirani[3];
rBuf_Pirani[3] := rBuf_Pirani[4];
rBuf_Pirani[4] := rBuf_Pirani[5];
rBuf_Pirani[5] := rPressure_Pirani_Voted_ubar;

rBuf_ProdTemp[1] := rBuf_ProdTemp[2];
rBuf_ProdTemp[2] := rBuf_ProdTemp[3];
rBuf_ProdTemp[3] := rBuf_ProdTemp[4];
rBuf_ProdTemp[4] := rBuf_ProdTemp[5];
rBuf_ProdTemp[5] := rProduct_Temp_Core_Voted_degC;

rBuf_ShelfTemp[1] := rBuf_ShelfTemp[2];
rBuf_ShelfTemp[2] := rBuf_ShelfTemp[3];
rBuf_ShelfTemp[3] := rBuf_ShelfTemp[4];
rBuf_ShelfTemp[4] := rBuf_ShelfTemp[5];
rBuf_ShelfTemp[5] := rShelf_Oil_Temp_Inlet_Voted_degC;

rBuf_CondTemp[1] := rBuf_CondTemp[2];
rBuf_CondTemp[2] := rBuf_CondTemp[3];
rBuf_CondTemp[3] := rBuf_CondTemp[4];
rBuf_CondTemp[4] := rBuf_CondTemp[5];
rBuf_CondTemp[5] := rCondenser_Temp_Voted_degC;

(* Apply Savitzky-Golay 5-Point Kernel *)
rFiltered_Baratron_ubar  := (-3.0 * rBuf_Baratron[1] + 12.0 * rBuf_Baratron[2] + 17.0 * rBuf_Baratron[3] + 12.0 * rBuf_Baratron[4] - 3.0 * rBuf_Baratron[5]) / 35.0;
rFiltered_Pirani_ubar    := (-3.0 * rBuf_Pirani[1] + 12.0 * rBuf_Pirani[2] + 17.0 * rBuf_Pirani[3] + 12.0 * rBuf_Pirani[4] - 3.0 * rBuf_Pirani[5]) / 35.0;
rFiltered_ProdTemp_degC  := (-3.0 * rBuf_ProdTemp[1] + 12.0 * rBuf_ProdTemp[2] + 17.0 * rBuf_ProdTemp[3] + 12.0 * rBuf_ProdTemp[4] - 3.0 * rBuf_ProdTemp[5]) / 35.0;
rFiltered_ShelfTemp_degC := (-3.0 * rBuf_ShelfTemp[1] + 12.0 * rBuf_ShelfTemp[2] + 17.0 * rBuf_ShelfTemp[3] + 12.0 * rBuf_ShelfTemp[4] - 3.0 * rBuf_ShelfTemp[5]) / 35.0;
rFiltered_CondTemp_degC  := (-3.0 * rBuf_CondTemp[1] + 12.0 * rBuf_CondTemp[2] + 17.0 * rBuf_CondTemp[3] + 12.0 * rBuf_CondTemp[4] - 3.0 * rBuf_CondTemp[5]) / 35.0;

(* Boundary Clamping of Filtered States *)
rFiltered_Baratron_ubar  := MAX(0.01, rFiltered_Baratron_ubar);
rFiltered_Pirani_ubar    := MAX(0.01, rFiltered_Pirani_ubar);
rFiltered_ProdTemp_degC  := LIMIT(-65.0, rFiltered_ProdTemp_degC, 60.0);
rFiltered_ShelfTemp_degC := LIMIT(-65.0, rFiltered_ShelfTemp_degC, 90.0);
rFiltered_CondTemp_degC  := LIMIT(-105.0, rFiltered_CondTemp_degC, 40.0);

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 2B: FIRST-PRINCIPLES SUBLIMATION THERMODYNAMICS & POROUS CAKE MASS TRANSFER                              *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* 1. Clausius-Clapeyron Ice Saturation Vapor Pressure [ubar] *)
(* Empirical Goff-Gratch / Antoine correlation for hexagonal water ice sublimation *)
rSat_Vapor_Pressure_ubar := 1000.0 * 6.1115 * EXP((22.464 * rFiltered_ProdTemp_degC) / (rFiltered_ProdTemp_degC + 272.62));

(* 2. Vial Heat Transfer Coefficient K_v in Low-Pressure Knudsen Regime [W / (m2 * K)] *)
(* K_v = K_contact_radiation + K_gas_conduction(P_ch) *)
rVial_Heat_Transfer_Kv := 10.50 + (0.1850 * rFiltered_Baratron_ubar) / (1.0 + 0.00620 * rFiltered_Baratron_ubar);

(* 3. Porous Dry Cake Layer Thickness Growth L_dry [mm] *)
IF rTotal_Initial_Ice_kg > 0.001 THEN
    rEstimated_DryLayer_Thickness_mm := rCake_Total_Height_mm * (1.0 - (rRemaining_Ice_kg / rTotal_Initial_Ice_kg));
ELSE
    rEstimated_DryLayer_Thickness_mm := rCake_Total_Height_mm;
END_IF;
rEstimated_DryLayer_Thickness_mm := LIMIT(0.0, rEstimated_DryLayer_Thickness_mm, rCake_Total_Height_mm);

(* 4. Dynamic Product Cake Mass Transfer Resistance R_p [ubar * s * m2 / kg] *)
(* Nonlinear Pikal-Roy-Nail semi-empirical resistance formulation as dry cake thickens *)
rCake_Resistance_Rp := 12000.0 + (4500000.0 * (rEstimated_DryLayer_Thickness_mm * 0.001)) / (1.0 + 85.0 * (rEstimated_DryLayer_Thickness_mm * 0.001));

(* 5. Sublimation Mass Flow Rate dm/dt [kg/s] and [kg/h] *)
IF (nPackML_State = 8) OR (nPackML_State = 9) THEN
    IF rSat_Vapor_Pressure_ubar > rFiltered_Baratron_ubar THEN
        rSublimation_MassFlow_kgs := rTotal_Batch_Area_m2 * (rSat_Vapor_Pressure_ubar - rFiltered_Baratron_ubar) / rCake_Resistance_Rp;
    ELSE
        rSublimation_MassFlow_kgs := 0.0;
    END_IF;
ELSE
    rSublimation_MassFlow_kgs := 0.0;
END_IF;

rSublimation_MassFlow_kgh := rSublimation_MassFlow_kgs * 3600.0;

(* 6. Cumulative Mass Inventory Tracking *)
IF (nPackML_State = 8) OR (nPackML_State = 9) THEN
    rRemaining_Ice_kg := MAX(0.0, rRemaining_Ice_kg - (rSublimation_MassFlow_kgs * rScanTime_s));
    rAccumulated_Condenser_Ice_kg := rTotal_Initial_Ice_kg - rRemaining_Ice_kg;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 2C: 4x4 DISCRETE STATE-SPACE OBSERVER & INNOVATION RESIDUAL CALCULATION                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* Current State Deviation Vector x_k *)
x_State_k[1] := rFiltered_Baratron_ubar - rRecipe_Vacuum_Target_ubar;
x_State_k[2] := rFiltered_ShelfTemp_degC - rRecipe_ShelfTemp_Target_degC;
x_State_k[3] := rFiltered_ProdTemp_degC - (rCritical_Collapse_Temp_degC - rCollapse_Safety_Margin_degC);
x_State_k[4] := rAccumulated_Condenser_Ice_kg;

(* Applied Actuator Vector u_k *)
u_Actuator_k[1] := rActuator_N2_Bleed_Previous_pct;
u_Actuator_k[2] := rActuator_Heater_Previous_pct;
u_Actuator_k[3] := rActuator_Cooling_Previous_pct;
u_Actuator_k[4] := rActuator_Condenser_Previous_pct;

(* Compute Modeled Output Vector: y_k = C * x_k + D * u_k *)
FOR nLoop_Index_i := 1 TO 4 DO
    y_Output_k[nLoop_Index_i] := 0.0;
    FOR nLoop_Index_j := 1 TO 4 DO
        y_Output_k[nLoop_Index_i] := y_Output_k[nLoop_Index_i] + (C_Matrix[nLoop_Index_i, nLoop_Index_j] * x_State_k[nLoop_Index_j])
                                                               + (D_Matrix[nLoop_Index_i, nLoop_Index_j] * u_Actuator_k[nLoop_Index_j]);
    END_FOR;
END_FOR;

(* Calculate Observer Residual Innovation Vector *)
FOR nLoop_Index_i := 1 TO 4 DO
    x_State_Residual[nLoop_Index_i] := x_State_k[nLoop_Index_i] - y_Output_k[nLoop_Index_i];
END_FOR;

(* Propagate One-Step State-Space Prediction: x[k+1] = A * x[k] + B * u[k] *)
FOR nLoop_Index_i := 1 TO 4 DO
    x_State_k_plus_1[nLoop_Index_i] := 0.0;
    FOR nLoop_Index_j := 1 TO 4 DO
        x_State_k_plus_1[nLoop_Index_i] := x_State_k_plus_1[nLoop_Index_i] + (A_Matrix[nLoop_Index_i, nLoop_Index_j] * x_State_k[nLoop_Index_j])
                                                                           + (B_Matrix[nLoop_Index_i, nLoop_Index_j] * u_Actuator_k[nLoop_Index_j]);
    END_FOR;
END_FOR;

(* ================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC WITH ADJOINT COSTATE RECURSION & PROJECTED GRADIENT DESCENT                            *)
(* ================================================================================================================== *)

(* Initialize Step 0 of MPC Horizon Np = 5 *)
FOR nLoop_Index_i := 1 TO 4 DO
    x_pred[0, nLoop_Index_i] := x_State_k[nLoop_Index_i];
END_FOR;

(* Define MPC Reference Trajectory across Prediction Horizon (Horizon Np = 5) *)
FOR nLoop_Index_k := 0 TO 5 DO
    x_ref[nLoop_Index_k, 1] := 0.0; (* Vacuum tracking error reference = 0.0 [ubar] *)
    x_ref[nLoop_Index_k, 2] := 0.0; (* Shelf temperature error reference = 0.0 [deg C] *)
    x_ref[nLoop_Index_k, 3] := -3.0;(* Product temperature margin reference = -3.0 [deg C] below collapse *)
    x_ref[nLoop_Index_k, 4] := 0.0; (* Condenser ice accumulation reference offset = 0.0 [kg] *)
END_FOR;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 3A: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 TO 4)                                                    *)
(* Explicitly integrates x_pred[k+1] = A * x_pred[k] + B * u_pred[k] term-by-term                                    *)
(* ------------------------------------------------------------------------------------------------------------------ *)
FOR nLoop_Index_k := 0 TO 4 DO
    FOR nLoop_Index_i := 1 TO 4 DO
        x_pred[nLoop_Index_k + 1, nLoop_Index_i] := 0.0;
        FOR nLoop_Index_j := 1 TO 4 DO
            x_pred[nLoop_Index_k + 1, nLoop_Index_i] := x_pred[nLoop_Index_k + 1, nLoop_Index_i]
                + (A_Matrix[nLoop_Index_i, nLoop_Index_j] * x_pred[nLoop_Index_k, nLoop_Index_j])
                + (B_Matrix[nLoop_Index_i, nLoop_Index_j] * u_pred[nLoop_Index_k, nLoop_Index_j]);
        END_FOR;
    END_FOR;
END_FOR;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 3B: BACKWARD ADJOINT COSTATE RECURSION (lambda_k)                                                       *)
(* Terminal condition: lambda[5] = P * (x_pred[5] - x_ref[5])                                                        *)
(* Costate recurrence: lambda[k] = A^T * lambda[k+1] + Q * (x_pred[k] - x_ref[k])                                    *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* Terminal Costate Evaluation at Horizon End k = 5 *)
FOR nLoop_Index_i := 1 TO 4 DO
    lambda_costate[5, nLoop_Index_i] := 0.0;
    FOR nLoop_Index_j := 1 TO 4 DO
        lambda_costate[5, nLoop_Index_i] := lambda_costate[5, nLoop_Index_i]
            + (P_Weight[nLoop_Index_i, nLoop_Index_j] * (x_pred[5, nLoop_Index_j] - x_ref[5, nLoop_Index_j]));
    END_FOR;
END_FOR;

(* Unrolled Backward Adjoint Recursion for k = 4 down to 0 *)
FOR nLoop_Index_k := 4 TO 0 BY -1 DO
    FOR nLoop_Index_i := 1 TO 4 DO
        lambda_costate[nLoop_Index_k, nLoop_Index_i] := 0.0;
        FOR nLoop_Index_j := 1 TO 4 DO
            (* A^T transpose multiplication: A_Matrix[j, i] *)
            lambda_costate[nLoop_Index_k, nLoop_Index_i] := lambda_costate[nLoop_Index_k, nLoop_Index_i]
                + (A_Matrix[nLoop_Index_j, nLoop_Index_i] * lambda_costate[nLoop_Index_k + 1, nLoop_Index_j])
                + (Q_Weight[nLoop_Index_i, nLoop_Index_j] * (x_pred[nLoop_Index_k, nLoop_Index_j] - x_ref[nLoop_Index_k, nLoop_Index_j]));
        END_FOR;
    END_FOR;
END_FOR;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 3C: PROJECTED GRADIENT DESCENT (PGD) ACTUATOR TRAJECTORY OPTIMIZATION                                   *)
(* Actuator gradient: grad_u[k] = R * u_pred[k] + B^T * lambda[k+1]                                                  *)
(* Projected update:  u_pred[k] := Project(u_pred[k] - alpha_pgd * grad_u[k])                                        *)
(* ------------------------------------------------------------------------------------------------------------------ *)
FOR nLoop_Index_k := 0 TO 4 DO
    FOR nLoop_Index_i := 1 TO 4 DO
        grad_u[nLoop_Index_k, nLoop_Index_i] := 0.0;
        FOR nLoop_Index_j := 1 TO 4 DO
            (* B^T transpose multiplication: B_Matrix[j, i] *)
            grad_u[nLoop_Index_k, nLoop_Index_i] := grad_u[nLoop_Index_k, nLoop_Index_i]
                + (R_Weight[nLoop_Index_i, nLoop_Index_j] * u_pred[nLoop_Index_k, nLoop_Index_j])
                + (B_Matrix[nLoop_Index_j, nLoop_Index_i] * lambda_costate[nLoop_Index_k + 1, nLoop_Index_j]);
        END_FOR;

        (* Perform Projected Gradient Step *)
        u_pred[nLoop_Index_k, nLoop_Index_i] := u_pred[nLoop_Index_k, nLoop_Index_i] - (rStepSize_PGD * grad_u[nLoop_Index_k, nLoop_Index_i]);
    END_FOR;

    (* Apply Physical Actuator Bounds: 0.0% to 100.0% *)
    u_pred[nLoop_Index_k, 1] := LIMIT(0.0, u_pred[nLoop_Index_k, 1], 100.0); (* Micro-Bleed N2 Valve Command [%] *)
    u_pred[nLoop_Index_k, 2] := LIMIT(0.0, u_pred[nLoop_Index_k, 2], 100.0); (* Electric Heater Duty [%] *)
    u_pred[nLoop_Index_k, 3] := LIMIT(0.0, u_pred[nLoop_Index_k, 3], 100.0); (* Shelf Cooling Expansion Valve [%] *)
    u_pred[nLoop_Index_k, 4] := LIMIT(0.0, u_pred[nLoop_Index_k, 4], 100.0); (* Condenser Refrigeration Duty [%] *)
END_FOR;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 3D: ACTUATOR SLEW-RATE LIMITING & RECEDING-HORIZON COMMAND ASSIGNMENT                                    *)
(* Applies the first optimal control vector u_pred[0] to the physical plant with dynamic rate-of-change limits        *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* Actuator 1: Sterile Nitrogen Micro-Bleed Proportional Dosing Valve *)
IF (nPackML_State = 8) THEN
    (* Micro-bleed active only during primary drying pressure control state *)
    rValve_MicroBleed_N2_cmd_pct := LIMIT(rActuator_N2_Bleed_Previous_pct - rSlewLimit_MicroBleed_pct,
                                          u_pred[0, 1],
                                          rActuator_N2_Bleed_Previous_pct + rSlewLimit_MicroBleed_pct);
ELSIF (nPackML_State = 11) OR (nPackML_State = 12) THEN
    (* Full backfill / aeration mode *)
    rValve_MicroBleed_N2_cmd_pct := 100.0;
ELSE
    (* Micro-bleed closed in all other states *)
    rValve_MicroBleed_N2_cmd_pct := 0.0;
END_IF;
rActuator_N2_Bleed_Previous_pct := rValve_MicroBleed_N2_cmd_pct;

(* Actuator 2: Shelf Silicone Oil Circulation Electric Heating Thyristor *)
IF (nPackML_State = 5) OR (nPackML_State = 7) OR (nPackML_State = 14) THEN
    (* Pure cooling or defrost state — Electric heater locked out *)
    rHeater_Thyristor_Duty_pct := 0.0;
ELSE
    rHeater_Thyristor_Duty_pct := LIMIT(rActuator_Heater_Previous_pct - rSlewLimit_Heater_pct,
                                        u_pred[0, 2],
                                        rActuator_Heater_Previous_pct + rSlewLimit_Heater_pct);
END_IF;
rActuator_Heater_Previous_pct := rHeater_Thyristor_Duty_pct;

(* Actuator 3: Shelf Thermal Oil Cascade Cooling Expansion Valve *)
IF (nPackML_State = 2) OR (nPackML_State = 10) THEN
    (* SIP heating or secondary drying max desorption ramp — Cooling locked out *)
    rCooling_Valve_Duty_pct := 0.0;
ELSE
    rCooling_Valve_Duty_pct := LIMIT(rActuator_Cooling_Previous_pct - rSlewLimit_Cooling_pct,
                                     u_pred[0, 3],
                                     rActuator_Cooling_Previous_pct + rSlewLimit_Cooling_pct);
END_IF;
rActuator_Cooling_Previous_pct := rCooling_Valve_Duty_pct;

(* Actuator 4: Ice Condenser Cascade Refrigeration Expansion Valve / Compressor *)
IF (nPackML_State = 1) OR (nPackML_State = 2) OR (nPackML_State = 14) THEN
    (* Condenser warm / defrost states *)
    rCondenser_ExpValve_Duty_pct := 0.0;
ELSE
    rCondenser_ExpValve_Duty_pct := LIMIT(rActuator_Condenser_Previous_pct - rSlewLimit_Condenser_pct,
                                          u_pred[0, 4],
                                          rActuator_Condenser_Previous_pct + rSlewLimit_Condenser_pct);
END_IF;
rActuator_Condenser_Previous_pct := rCondenser_ExpValve_Duty_pct;
"""

if __name__ == "__main__":
    s = get_phase2_3()
    print("Phase 2 and 3 length:", len(s))
