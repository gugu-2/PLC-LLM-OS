# -*- coding: utf-8 -*-
"""
Phase 4: Receding-Horizon Model Predictive Control (Horizon N=8) & 360-Sector Actuator Optimization
Generates:
1. Complete unrolled forward state trajectories x[k+p|k] for p = 0..8
2. Backward adjoint costate recursion lambda[k+p] for p = 8..0
3. Projected Gradient Descent (PGD) multi-variable control updates with slew rate limits
4. Dynamic Haul-Off spiral twist kinematic angle mapping
5. 360-Sector cross-directional (CD) thermal cartridge heater PID profile regulation
6. 11-tap Gaussian spatial convolution kernel across all 360 circumferential sectors
"""

def generate_p4_mpc():
    st = []
    st.append("(*")
    st.append("====================================================================================================")
    st.append(" PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) & 360-SECTOR THERMAL PROFILER")
    st.append(" UNROLLED HORIZON N=8 ADJOINT COSTATE RECURSION, PROJECTED GRADIENT DESCENT & CD CONVOLUTION")
    st.append("====================================================================================================")
    st.append("*)")
    st.append("")
    
    # Target Setpoint State Vector
    st.append("(* --- Define MPC Target Setpoint Vector x_sp --- *)")
    st.append("aDesiredState_x_SP[1] := rNominalFilmThickness_SP;      (* x1 target: Nominal thickness [um] *)")
    st.append("aDesiredState_x_SP[2] := 0.0;                           (* x2 target: Minimum profile variance [um2] *)")
    st.append("aDesiredState_x_SP[3] := 4.85 * (rBubbleDiameter_SP / 1200.0); (* x3 target: Scaled bubble volume [m3] *)")
    st.append("aDesiredState_x_SP[4] := rFrostLineHeight_SP;            (* x4 target: Frost line height [mm] *)")
    st.append("aDesiredState_x_SP[5] := rAirRingSupplyTemp_SP;          (* x5 target: Supply air temp [deg C] *)")
    st.append("aDesiredState_x_SP[6] := 22.4;                           (* x6 target: Baseline lip velocity [m/s] *)")
    st.append("aDesiredState_x_SP[7] := 14200.0;                        (* x7 target: Melt extensional viscosity [Pa*s] *)")
    st.append("aDesiredState_x_SP[8] := rWebTension_SP;                 (* x8 target: Web tension [N] *)")
    st.append("")
    
    # Initialize horizon seed state
    st.append("(* Seed Horizon Initial State x[0|k] from Current Observer State x[k] *)")
    st.append("FOR i := 1 TO 8 DO")
    st.append("    aStatePredTrajectory[0, i] := aStateVector_x[i];")
    st.append("END_FOR;")
    st.append("")
    st.append("(* Seed Initial Control Guess Across Horizon from Current Commands *)")
    st.append("FOR kStep := 0 TO 7 DO")
    st.append("    aControlPredTrajectory[kStep, 1] := aControlInputVector_u[1];")
    st.append("    aControlPredTrajectory[kStep, 2] := aControlInputVector_u[2];")
    st.append("    aControlPredTrajectory[kStep, 3] := aControlInputVector_u[3];")
    st.append("    aControlPredTrajectory[kStep, 4] := aControlInputVector_u[4];")
    st.append("    aControlPredTrajectory[kStep, 5] := aControlInputVector_u[5];")
    st.append("END_FOR;")
    st.append("")
    
    # Unrolled Forward State Propagation for N=8
    st.append("(* ==================================================================================== *)")
    st.append("(* 1. UNROLLED FORWARD STATE TRAJECTORY PROPAGATION (k = 0 TO 7 -> x[k+1])             *)")
    st.append("(* x[k+1] = A * x[k] + B * u[k]                                                        *)")
    st.append("(* ==================================================================================== *)")
    for step in range(8):
        st.append(f"(* --- Prediction Horizon Step k = {step} -> x[{step+1}] --- *)")
        for i in range(1, 9):
            row_terms = [f"(mA[{i}, {j}] * aStatePredTrajectory[{step}, {j}])" for j in range(1, 9)]
            b_terms = [f"(mB[{i}, {m}] * aControlPredTrajectory[{step}, {m}])" for m in range(1, 6)]
            all_terms = " + ".join(row_terms + b_terms)
            st.append(f"aStatePredTrajectory[{step+1}, {i}] := {all_terms};")
        st.append("")
    
    # Quadratic Cost Evaluation
    st.append("(* ==================================================================================== *)")
    st.append("(* 2. QUADRATIC COST FUNCTIONAL EVALUATION (STAGE COSTS + TERMINAL COST)               *)")
    st.append("(* J = SUM_{k=0..7} [ (x[k]-x_sp)^T * Q * (x[k]-x_sp) + du[k]^T * R * du[k] ]        *)")
    st.append("(*     + (x[8]-x_sp)^T * P * (x[8]-x_sp)                                                *)")
    st.append("(* ==================================================================================== *)")
    st.append("rCostTracking := 0.0;")
    st.append("rCostEffort := 0.0;")
    st.append("rCostTerminal := 0.0;")
    st.append("")
    for step in range(8):
        st.append(f"(* Stage Cost k = {step} *)")
        for i in range(1, 9):
            st.append(f"rCostTracking := rCostTracking + (mQ_StateWeight[{i}, {i}] * (aStatePredTrajectory[{step}, {i}] - aDesiredState_x_SP[{i}]) * (aStatePredTrajectory[{step}, {i}] - aDesiredState_x_SP[{i}]));")
        for m in range(1, 6):
            if step == 0:
                st.append(f"rCostEffort := rCostEffort + (mR_ActuatorWeight[{m}, {m}] * (aControlPredTrajectory[0, {m}] - aControlInputVector_u[{m}]) * (aControlPredTrajectory[0, {m}] - aControlInputVector_u[{m}]));")
            else:
                st.append(f"rCostEffort := rCostEffort + (mR_ActuatorWeight[{m}, {m}] * (aControlPredTrajectory[{step}, {m}] - aControlPredTrajectory[{step-1}, {m}]) * (aControlPredTrajectory[{step}, {m}] - aControlPredTrajectory[{step-1}, {m}]));")
        st.append("")
    
    st.append("(* Terminal Cost at k = 8 *)")
    for i in range(1, 9):
        st.append(f"rCostTerminal := rCostTerminal + (mP_TerminalWeight[{i}, {i}] * (aStatePredTrajectory[8, {i}] - aDesiredState_x_SP[{i}]) * (aStatePredTrajectory[8, {i}] - aDesiredState_x_SP[{i}]));")
    st.append("")
    st.append("rCostFunction_J := rCostTracking + rCostEffort + rCostTerminal;")
    st.append("")
    
    # Backward Adjoint Costate Recursion (k = 8 down to 0)
    st.append("(* ==================================================================================== *)")
    st.append("(* 3. BACKWARD ADJOINT COSTATE RECURSION (PONTRYAGIN MAXIMUM PRINCIPLE)                *)")
    st.append("(* lambda[8] = 2 * P * (x[8] - x_sp)                                                  *)")
    st.append("(* lambda[k] = 2 * Q * (x[k] - x_sp) + A^T * lambda[k+1]                              *)")
    st.append("(* ==================================================================================== *)")
    st.append("(* Terminal Adjoint Vector lambda[8] *)")
    for i in range(1, 9):
        st.append(f"aAdjointLambdaTraj[8, {i}] := 2.0 * mP_TerminalWeight[{i}, {i}] * (aStatePredTrajectory[8, {i}] - aDesiredState_x_SP[{i}]);")
    st.append("")
    
    for step in range(7, -1, -1):
        st.append(f"(* Adjoint Vector lambda[{step}] *)")
        for i in range(1, 9):
            at_terms = [f"(mA[{j}, {i}] * aAdjointLambdaTraj[{step+1}, {j}])" for j in range(1, 9)]
            at_sum = " + ".join(at_terms)
            st.append(f"aAdjointLambdaTraj[{step}, {i}] := (2.0 * mQ_StateWeight[{i}, {i}] * (aStatePredTrajectory[{step}, {i}] - aDesiredState_x_SP[{i}])) + ({at_sum});")
        st.append("")
    
    # Projected Gradient Descent Control Updates
    st.append("(* ==================================================================================== *)")
    st.append("(* 4. PROJECTED GRADIENT COMPUTATION & ACTUATOR SLEW RATE CONSTRAINTS                   *)")
    st.append("(* g[k] = 2 * R * du[k] + B^T * lambda[k+1]                                            *)")
    st.append("(* u_new[k] = Clamp(u[k] - alpha * g[k], u_min, u_max)                                 *)")
    st.append("(* ==================================================================================== *)")
    for step in range(8):
        st.append(f"(* Control Gradient g[{step}] & PGD Update *)")
        for m in range(1, 6):
            bt_terms = [f"(mB[{j}, {m}] * aAdjointLambdaTraj[{step+1}, {j}])" for j in range(1, 9)]
            bt_sum = " + ".join(bt_terms)
            if step == 0:
                du_term = f"(2.0 * mR_ActuatorWeight[{m}, {m}] * (aControlPredTrajectory[0, {m}] - aControlInputVector_u[{m}]))"
            else:
                du_term = f"(2.0 * mR_ActuatorWeight[{m}, {m}] * (aControlPredTrajectory[{step}, {m}] - aControlPredTrajectory[{step-1}, {m}]))"
            st.append(f"aControlGradientTraj[{step}, {m}] := {du_term} + ({bt_sum});")
            st.append(f"aControlPredTrajectory[{step}, {m}] := aControlPredTrajectory[{step}, {m}] - (rMpcStepSizeAlpha * aControlGradientTraj[{step}, {m}]);")
        st.append("")
    
    # Clamping & Slew Rate Limits for First Control Step u[0]
    st.append("(* Enforce Hard Operational Clamps and Slew Limits on Target Actuator Vector u[0] *)")
    st.append("(* Actuator 1: Air Ring Supply Blower VFD [%] *)")
    st.append("IF aControlPredTrajectory[0, 1] > aControlInputVector_u[1] + rSlewLimitBlower THEN")
    st.append("    aControlPredTrajectory[0, 1] := aControlInputVector_u[1] + rSlewLimitBlower;")
    st.append("ELSIF aControlPredTrajectory[0, 1] < aControlInputVector_u[1] - rSlewLimitBlower THEN")
    st.append("    aControlPredTrajectory[0, 1] := aControlInputVector_u[1] - rSlewLimitBlower;")
    st.append("END_IF;")
    st.append("IF aControlPredTrajectory[0, 1] < 15.0 THEN aControlPredTrajectory[0, 1] := 15.0; END_IF;")
    st.append("IF aControlPredTrajectory[0, 1] > 100.0 THEN aControlPredTrajectory[0, 1] := 100.0; END_IF;")
    st.append("rAirRingSupplyBlower_Cmd_Pct := aControlPredTrajectory[0, 1];")
    st.append("")
    st.append("(* Actuator 2: IBC Supply Blower VFD [%] *)")
    st.append("IF aControlPredTrajectory[0, 2] > aControlInputVector_u[2] + rSlewLimitIBC_In THEN")
    st.append("    aControlPredTrajectory[0, 2] := aControlInputVector_u[2] + rSlewLimitIBC_In;")
    st.append("ELSIF aControlPredTrajectory[0, 2] < aControlInputVector_u[2] - rSlewLimitIBC_In THEN")
    st.append("    aControlPredTrajectory[0, 2] := aControlInputVector_u[2] - rSlewLimitIBC_In;")
    st.append("END_IF;")
    st.append("IF aControlPredTrajectory[0, 2] < 10.0 THEN aControlPredTrajectory[0, 2] := 10.0; END_IF;")
    st.append("IF aControlPredTrajectory[0, 2] > 100.0 THEN aControlPredTrajectory[0, 2] := 100.0; END_IF;")
    st.append("rIBC_SupplyBlower_Cmd_Pct := aControlPredTrajectory[0, 2];")
    st.append("")
    st.append("(* Actuator 3: IBC Exhaust Blower VFD [%] *)")
    st.append("IF aControlPredTrajectory[0, 3] > aControlInputVector_u[3] + rSlewLimitIBC_Ex THEN")
    st.append("    aControlPredTrajectory[0, 3] := aControlInputVector_u[3] + rSlewLimitIBC_Ex;")
    st.append("ELSIF aControlPredTrajectory[0, 3] < aControlInputVector_u[3] - rSlewLimitIBC_Ex THEN")
    st.append("    aControlPredTrajectory[0, 3] := aControlInputVector_u[3] - rSlewLimitIBC_Ex;")
    st.append("END_IF;")
    st.append("IF aControlPredTrajectory[0, 3] < 10.0 THEN aControlPredTrajectory[0, 3] := 10.0; END_IF;")
    st.append("IF aControlPredTrajectory[0, 3] > 100.0 THEN aControlPredTrajectory[0, 3] := 100.0; END_IF;")
    st.append("rIBC_ExhaustBlower_Cmd_Pct := aControlPredTrajectory[0, 3];")
    st.append("")
    st.append("(* Actuator 4: Haul-Off Linear Line Speed [m/min] *)")
    st.append("IF aControlPredTrajectory[0, 4] > aControlInputVector_u[4] + rSlewLimitHaulOff THEN")
    st.append("    aControlPredTrajectory[0, 4] := aControlInputVector_u[4] + rSlewLimitHaulOff;")
    st.append("ELSIF aControlPredTrajectory[0, 4] < aControlInputVector_u[4] - rSlewLimitHaulOff THEN")
    st.append("    aControlPredTrajectory[0, 4] := aControlInputVector_u[4] - rSlewLimitHaulOff;")
    st.append("END_IF;")
    st.append("IF aControlPredTrajectory[0, 4] < 5.0 THEN aControlPredTrajectory[0, 4] := 5.0; END_IF;")
    st.append("IF aControlPredTrajectory[0, 4] > 160.0 THEN aControlPredTrajectory[0, 4] := 160.0; END_IF;")
    st.append("rHaulOffSpeed_Cmd_m_min := aControlPredTrajectory[0, 4];")
    st.append("")
    st.append("(* Actuator 5: Collapsing Nip Clamping Pressure [bar] *)")
    st.append("IF aControlPredTrajectory[0, 5] > aControlInputVector_u[5] + rSlewLimitNip THEN")
    st.append("    aControlPredTrajectory[0, 5] := aControlInputVector_u[5] + rSlewLimitNip;")
    st.append("ELSIF aControlPredTrajectory[0, 5] < aControlInputVector_u[5] - rSlewLimitNip THEN")
    st.append("    aControlPredTrajectory[0, 5] := aControlInputVector_u[5] - rSlewLimitNip;")
    st.append("END_IF;")
    st.append("IF aControlPredTrajectory[0, 5] < 1.0 THEN aControlPredTrajectory[0, 5] := 1.0; END_IF;")
    st.append("IF aControlPredTrajectory[0, 5] > 6.0 THEN aControlPredTrajectory[0, 5] := 6.0; END_IF;")
    st.append("rCollapsingFrameNipPneumatic_bar := aControlPredTrajectory[0, 5];")
    st.append("")
    
    # 360-Sector Dynamic Spatial CD Mapping & Haul-Off Twist Angle
    st.append("(* ==================================================================================== *)")
    st.append("(* 5. DYNAMIC HAUL-OFF SPATIAL SPIRAL TWIST TRANSFORMATION & CD MAPPING                *)")
    st.append("(* ==================================================================================== *)")
    st.append("(* The oscillating haul-off platform rotates between -360 and +360 degrees to randomize *)")
    st.append("(* gauge bands across the winder roll. The bubble twists proportionally along its height *)")
    st.append("(* theta_twist(z) = theta_osc * (z_gauge / H_collapsing_tower)                          *)")
    st.append("rDynamicHaulOffTwist_Deg := rOscillatingAngle_Deg * (2.8 / 14.5); (* Height ratio gauge to tower *)")
    st.append("rSensorAngularOffset_Deg := rGaugeScannerAngle_Deg - rDynamicHaulOffTwist_Deg;")
    st.append("")
    st.append("(* Wrap effective angular offset into [0.0 .. 360.0) range *)")
    st.append("WHILE rSensorAngularOffset_Deg < 0.0 DO")
    st.append("    rSensorAngularOffset_Deg := rSensorAngularOffset_Deg + 360.0;")
    st.append("END_WHILE;")
    st.append("WHILE rSensorAngularOffset_Deg >= 360.0 DO")
    st.append("    rSensorAngularOffset_Deg := rSensorAngularOffset_Deg - 360.0;")
    st.append("END_WHILE;")
    st.append("")
    st.append("nSpatialShiftSectors := REAL_TO_INT(rSensorAngularOffset_Deg);")
    st.append("IF nSpatialShiftSectors < 0 THEN nSpatialShiftSectors := 0; END_IF;")
    st.append("IF nSpatialShiftSectors > 359 THEN nSpatialShiftSectors := 359; END_IF;")
    st.append("rSpatialAlignmentRemainder := rSensorAngularOffset_Deg - INT_TO_REAL(nSpatialShiftSectors);")
    st.append("")
    
    # 360-Sector PID Calculation & Mapping
    st.append("(* ==================================================================================== *)")
    st.append("(* 6. 360-SECTOR THERMAL CARTRIDGE HEATER PID PROFILE REGULATION                       *)")
    st.append("(* ==================================================================================== *)")
    st.append("FOR nSectorIdx := 1 TO 360 DO")
    st.append("    (* Determine source thickness index from mapped rotating scanner *)")
    st.append("    nSourceSector := nSectorIdx + nSpatialShiftSectors;")
    st.append("    IF nSourceSector > 360 THEN")
    st.append("        nSourceSector := nSourceSector - 360;")
    st.append("    END_IF;")
    st.append("")
    st.append("    (* Compute local thickness error: Positive error = film too thick *)")
    st.append("    aThicknessError_Profile_um[nSectorIdx] := aFilmThickness_CD_Profile_um[nSourceSector] - rNominalFilmThickness_SP;")
    st.append("")
    st.append("    (* PID Feedback Regulation per Sector *)")
    st.append("    (* Proportional term: Heating increases -> local draw ratio increases -> thickness decreases *)")
    st.append("    aThermalSector_RawP_Pct[nSectorIdx] := rSectorGain_Kp * aThicknessError_Profile_um[nSectorIdx];")
    st.append("")
    st.append("    (* Integral term with anti-windup clamping [-25.0 .. +25.0 %] *)")
    st.append("    aThermalSector_IntegErr_um[nSectorIdx] := aThermalSector_IntegErr_um[nSectorIdx] + (aThicknessError_Profile_um[nSectorIdx] * rTaskCycleSec);")
    st.append("    IF aThermalSector_IntegErr_um[nSectorIdx] > 150.0 THEN aThermalSector_IntegErr_um[nSectorIdx] := 150.0; END_IF;")
    st.append("    IF aThermalSector_IntegErr_um[nSectorIdx] < -150.0 THEN aThermalSector_IntegErr_um[nSectorIdx] := -150.0; END_IF;")
    st.append("    aThermalSector_RawI_Pct[nSectorIdx] := rSectorGain_Ki * aThermalSector_IntegErr_um[nSectorIdx];")
    st.append("")
    st.append("    (* Derivative term *)")
    st.append("    aThermalSector_RawD_Pct[nSectorIdx] := rSectorGain_Kd * (aThicknessError_Profile_um[nSectorIdx] - aThermalSector_PrevErr_um[nSectorIdx]) / rTaskCycleSec;")
    st.append("    aThermalSector_PrevErr_um[nSectorIdx] := aThicknessError_Profile_um[nSectorIdx];")
    st.append("")
    st.append("    (* Target unconstrained cartridge power: nominal 50.0% + PID *)")
    st.append("    aThermalSectors_Target_Pct[nSectorIdx] := 50.0 + aThermalSector_RawP_Pct[nSectorIdx] + aThermalSector_RawI_Pct[nSectorIdx] + aThermalSector_RawD_Pct[nSectorIdx];")
    st.append("    IF aThermalSectors_Target_Pct[nSectorIdx] < 0.0 THEN aThermalSectors_Target_Pct[nSectorIdx] := 0.0; END_IF;")
    st.append("    IF aThermalSectors_Target_Pct[nSectorIdx] > 100.0 THEN aThermalSectors_Target_Pct[nSectorIdx] := 100.0; END_IF;")
    st.append("END_FOR;")
    st.append("")
    
    # Spatial 11-Tap Gaussian Convolution Smoothing across 360 sectors
    st.append("(* ==================================================================================== *)")
    st.append("(* 7. SPATIAL GAUSSIAN 11-TAP CIRCULAR CONVOLUTION SMOOTHING                           *)")
    st.append("(* u_smooth[s] = SUM_{m=-5..5} [ w[m] * u_target[Wrap(s + m)] ]                        *)")
    st.append("(* ==================================================================================== *)")
    st.append("FOR nSectorIdx := 1 TO 360 DO")
    st.append("    rWeightedPower := 0.0;")
    st.append("    FOR nKernelIdx := -5 TO 5 DO")
    st.append("        nSourceSector := nSectorIdx + nKernelIdx;")
    st.append("        IF nSourceSector < 1 THEN")
    st.append("            nSourceSector := nSourceSector + 360;")
    st.append("        ELSIF nSourceSector > 360 THEN")
    st.append("            nSourceSector := nSourceSector - 360;")
    st.append("        END_IF;")
    st.append("        rWeightedPower := rWeightedPower + (aSpatialKernel[nKernelIdx] * aThermalSectors_Target_Pct[nSourceSector]);")
    st.append("    END_FOR;")
    st.append("    aThermalSectors_Smoothed_Pct[nSectorIdx] := rWeightedPower;")
    st.append("")
    st.append("    (* Enforce Cartridge Heater Thermal Slew Limits (+/- 1.5 %/s) & Final Clamp *)")
    st.append("    IF aThermalSectors_Smoothed_Pct[nSectorIdx] > aAirRingThermalSectors_Cmd_Pct[nSectorIdx] + (1.5 * rTaskCycleSec) THEN")
    st.append("        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := aAirRingThermalSectors_Cmd_Pct[nSectorIdx] + (1.5 * rTaskCycleSec);")
    st.append("    ELSIF aThermalSectors_Smoothed_Pct[nSectorIdx] < aAirRingThermalSectors_Cmd_Pct[nSectorIdx] - (1.5 * rTaskCycleSec) THEN")
    st.append("        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := aAirRingThermalSectors_Cmd_Pct[nSectorIdx] - (1.5 * rTaskCycleSec);")
    st.append("    ELSE")
    st.append("        aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := aThermalSectors_Smoothed_Pct[nSectorIdx];")
    st.append("    END_IF;")
    st.append("    IF aAirRingThermalSectors_Cmd_Pct[nSectorIdx] < 0.0 THEN aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 0.0; END_IF;")
    st.append("    IF aAirRingThermalSectors_Cmd_Pct[nSectorIdx] > 100.0 THEN aAirRingThermalSectors_Cmd_Pct[nSectorIdx] := 100.0; END_IF;")
    st.append("END_FOR;")
    st.append("")
    st.append("dwStatusWord3 := 16#00000001; (* MPC profile optimizer active *)")
    st.append("")
    return "\n".join(st)

if __name__ == "__main__":
    code = generate_p4_mpc()
    print(f"Phase 4 generated: {len(code)} characters, {len(code.splitlines())} lines.")
