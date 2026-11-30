#!/usr/bin/env python3
"""
scratch/battery_formation/p3_observer.py
Generates Phase 2 ST: First-Principles Cyber-Physical State-Space Estimation
(x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]) for EV Battery Formation Cycler.
Includes:
- Discrete State-Space Matrices A, B, C, D (8x8) and Observer Gain L (8x8) Element-by-Element Initializations
- MPC Weights Q, R, P, Limits & Slew Rates Initializations
- Randles Equivalent Circuit (OCV, R_ohm, R_ct, C_dl) Observer
- Butler-Volmer Charge-Transfer Overpotential Kinetics
- Arrhenius Temperature-Dependent SEI Layer Passivation Growth Rate
- Discrete State Propagation and Output Innovation Filtering Unrolled Term-by-Term
"""

def generate_phase3_observer() -> str:
    lines = []
    
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION                                      *)")
    lines.append("(* DISCRETE STATE-SPACE: x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]                                *)")
    lines.append("(* RANDLES CIRCUIT, BUTLER-VOLMER KINETICS, ARRHENIUS SEI GROWTH, & REGENERATIVE DC BUS OBSERVER        *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.1: ONE-SHOT COEFFICIENT MATRICES & CONTROL PARAMETER INITIALIZATION                                *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("IF NOT bStateSpaceInitialized THEN")
    lines.append("    (* State Vector Definitions: *)")
    lines.append("    (* x[0]: Battery cell State-of-Charge (SoC) [%] *)")
    lines.append("    (* x[1]: State-of-Health (SoH) capacity retention [%] *)")
    lines.append("    (* x[2]: Bulk electrolyte core temperature T_core [deg C] *)")
    lines.append("    (* x[3]: SEI passivation layer growth rate r_sei [nm/h] *)")
    lines.append("    (* x[4]: Charge-transfer polarization resistance R_ct [mOhm] *)")
    lines.append("    (* x[5]: Double-layer diffusion capacitance C_dl [F] *)")
    lines.append("    (* x[6]: DC-bus regenerative energy balance P_dcbus [kW] *)")
    lines.append("    (* x[7]: Tray thermal dissipation heat flux Q_cool [W] *)")
    lines.append("")
    lines.append("    (* Discrete State Transition Matrix mA_Matrix (8x8) *)")
    
    # 8x8 stable discrete matrix coefficients for EV battery cell formation and thermal regeneration
    A_vals = [
        [0.9992,  0.0000, -0.0005,  0.0000, -0.0012,  0.0001,  0.0002,  0.0000],
        [0.0000,  0.9999, -0.0001, -0.0008,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0015,  0.0000,  0.9420,  0.0000,  0.0250, -0.0010,  0.0080, -0.0350],
        [0.0002, -0.0005,  0.0125,  0.9650,  0.0020,  0.0000,  0.0000, -0.0015],
        [0.0008, -0.0025, -0.0180,  0.0450,  0.9520, -0.0050,  0.0000,  0.0020],
        [-0.0010, 0.0000,  0.0350, -0.0120, -0.0080,  0.9850,  0.0000,  0.0010],
        [0.0050,  0.0000,  0.0020,  0.0000,  0.0000,  0.0000,  0.8850,  0.0000],
        [0.0000,  0.0000,  0.0450,  0.0000,  0.0010,  0.0000,  0.0000,  0.8250]
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    mA_Matrix[{i}, {j}] := {A_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Control Input Coupling Matrix mB_Matrix (8x8) *)")
    lines.append("    (* Controls u = [I_cmd, d_afe, F_clamp, v_chiller, n_fan, I_eis, f_eis, d_exhaust]^T *)")
    B_vals = [
        [0.0045,  0.0002,  0.0000,  0.0000,  0.0000,  0.0001,  0.0000,  0.0000],
        [-0.0001, 0.0000,  0.0001,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0850, -0.0020, -0.0050, -0.0420, -0.0280,  0.0015,  0.0000, -0.0150],
        [0.0018,  0.0000,  0.0000, -0.0005, -0.0003,  0.0000,  0.0000,  0.0000],
        [-0.0035, 0.0000, -0.0080,  0.0020,  0.0010, -0.0005,  0.0002,  0.0000],
        [0.0120,  0.0000,  0.0050, -0.0010,  0.0000,  0.0085, -0.0040,  0.0000],
        [-0.0950, 0.1250,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0450,  0.0000,  0.0020,  0.0650,  0.0380,  0.0000,  0.0000,  0.0120]
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    mB_Matrix[{i}, {j}] := {B_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Measurement Output Observation Matrix mC_Matrix (8x8) *)")
    lines.append("    (* Measurements y = [V_cell_avg, V_dcbus, T_tray, I_dcbus_total, IR_avg, VOC_ppm, T_chiller_ret, P_clamp]^T *)")
    C_vals = [
        [0.0125,  0.0005,  0.0010, -0.0002,  0.0015, -0.0001,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.1500,  0.0000],
        [0.0000,  0.0000,  0.9850,  0.0000,  0.0050,  0.0000,  0.0000, -0.0120],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.8500,  0.0000],
        [0.0000, -0.0150, -0.0080,  0.0250,  0.9200, -0.0020,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.0550,  0.1200,  0.0000,  0.0000,  0.0000,  0.0000],
        [0.0000,  0.0000,  0.3200,  0.0000,  0.0000,  0.0000,  0.0000,  0.0450],
        [0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000,  0.0000]
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    mC_Matrix[{i}, {j}] := {C_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* Direct Feedthrough Matrix mD_Matrix (8x8) *)")
    for i in range(8):
        for j in range(8):
            val = 0.0
            if i == 0 and j == 0:
                val = 0.0025  # Instantaneous ohmic dV/dI
            elif i == 1 and j == 1:
                val = 0.0500  # AFE duty to DC bus voltage feedthrough
            elif i == 3 and j == 0:
                val = 512.0000 # Direct current draw to DC bus
            elif i == 7 and j == 2:
                val = 0.2450  # Clamping force feedthrough to pressure
            lines.append(f"    mD_Matrix[{i}, {j}] := {val:.4f};")
    lines.append("")

    lines.append("    (* Observer Kalman Innovation Correction Gain Matrix mL_Gain (8x8) *)")
    L_vals = [
        [0.1850, 0.0000, 0.0010, 0.0005, -0.0020, 0.0000, 0.0000, 0.0000],
        [0.0120, 0.0000, 0.0000, 0.0000, -0.0080, 0.0000, 0.0000, 0.0000],
        [0.0050, 0.0000, 0.2450, 0.0010,  0.0000, 0.0050, 0.0850, 0.0000],
        [0.0002, 0.0000, 0.0080, 0.0000,  0.0120, 0.0150, 0.0000, 0.0000],
        [0.0015, 0.0000, -0.0050,0.0000,  0.2200, 0.0000, 0.0000, 0.0000],
        [-0.0020,0.0000, 0.0120, 0.0000, -0.0150, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.1650, 0.0000, 0.1850,  0.0000, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0450, 0.0000,  0.0000, 0.0000, 0.1250, 0.0000]
    ]

    for i in range(8):
        for j in range(8):
            lines.append(f"    mL_Gain[{i}, {j}] := {L_vals[i][j]:.4f};")
    lines.append("")

    lines.append("    (* MPC Diagonal State Penalty Weights Q *)")
    Q_vals = [25.0, 100.0, 15.0, 50.0, 40.0, 5.0, 10.0, 8.0]
    for i in range(8):
        lines.append(f"    mQ_Weight[{i}] := {Q_vals[i]:.2f};")
    lines.append("")

    lines.append("    (* MPC Diagonal Control Effort Penalty Weights R *)")
    R_vals = [2.50, 5.00, 1.20, 3.50, 1.00, 0.50, 0.20, 1.50]
    for i in range(8):
        lines.append(f"    mR_Weight[{i}] := {R_vals[i]:.2f};")
    lines.append("")

    lines.append("    (* MPC Terminal State Penalty Weights P *)")
    P_vals = [50.0, 250.0, 35.0, 120.0, 90.0, 12.0, 25.0, 20.0]
    for i in range(8):
        lines.append(f"    mP_Weight[{i}] := {P_vals[i]:.2f};")
    lines.append("")

    lines.append("    (* Physical Control Saturation Box Limits *)")
    u_min = [-10.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.05, 0.0]
    u_max = [10.0, 100.0, 35.0, 100.0, 3000.0, 500.0, 2000.0, 100.0]
    slew = [50.0, 200.0, 10.0, 50.0, 1500.0, 1000.0, 500.0, 100.0]
    for i in range(8):
        lines.append(f"    aControlLowerLimit[{i}] := {u_min[i]:.2f};")
        lines.append(f"    aControlUpperLimit[{i}] := {u_max[i]:.2f};")
        lines.append(f"    aControlSlewLimit[{i}]  := {slew[i]:.2f};")
    lines.append("")

    lines.append("    (* Sub-Module Slice Hardware Calibration Constants *)")
    for s in range(16):
        lines.append(f"    aSlice_CalGain_Volt[{s}] := 1.0002;")
        lines.append(f"    aSlice_CalOffset_Volt_mV[{s}] := -0.15;")
        lines.append(f"    aSlice_CalGain_Current[{s}] := 0.9998;")
        lines.append(f"    aSlice_CalOffset_Current_mA[{s}] := 0.25;")
    lines.append("")

    lines.append("    (* Initialize State Vector to Ambient Quiescent Baseline *)")
    lines.append("    aState_x[0] := 0.0;    (* Initial SoC 0% *)")
    lines.append("    aState_x[1] := 100.0;  (* Initial SoH 100% *)")
    lines.append("    aState_x[2] := 25.0;   (* Core temperature 25 deg C *)")
    lines.append("    aState_x[3] := 0.05;   (* Baseline SEI growth rate [nm/h] *)")
    lines.append("    aState_x[4] := 8.45;   (* Baseline R_ct [mOhm] *)")
    lines.append("    aState_x[5] := 1420.0; (* Baseline C_dl [F] *)")
    lines.append("    aState_x[6] := 0.0;    (* DC bus power balance [kW] *)")
    lines.append("    aState_x[7] := 0.0;    (* Cold plate heat flux [W] *)")
    lines.append("")
    lines.append("    bStateSpaceInitialized := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.2: ELECTROCHEMICAL FIRST-PRINCIPLES KINETICS & THERMAL OBSERVERS                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Arrhenius Temperature-Dependent Kinetic Scaling Factor *)")
    lines.append("(* T_Kelvin = T_core + 273.15 | Reference T_0 = 298.15 K (25 deg C) *)")
    lines.append("(* Arrhenius exponential approximation: k_arr = exp(-Ea / (R * T)) *)")
    lines.append("(* Linearized Taylor expansion around nominal 298.15 K: k_arr ~= 1.0 + (Ea/(R*T0^2))*(T - 25.0) *)")
    lines.append("fArrheniusThermalFactor := 1.0 + (0.052 * (aState_x[2] - 25.0));")
    lines.append("IF fArrheniusThermalFactor < 0.20 THEN")
    lines.append("    fArrheniusThermalFactor := 0.20;")
    lines.append("ELSIF fArrheniusThermalFactor > 5.00 THEN")
    lines.append("    fArrheniusThermalFactor := 5.00;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* SEI Passivation Layer Growth Rate Kinetics (nm/h) *)")
    lines.append("fSEI_GrowthRate_nm_per_h := 0.05 * fArrheniusThermalFactor * (1.0 + 0.15 * ABS(aControl_u[0]));")
    lines.append("fSEI_CumulativeThickness_nm := fSEI_CumulativeThickness_nm + (fSEI_GrowthRate_nm_per_h * (fCycleTime_s / 3600.0));")
    lines.append("aState_x[3] := fSEI_GrowthRate_nm_per_h;")
    lines.append("")
    lines.append("(* Butler-Volmer Kinetic Charge-Transfer Overpotential & R_ct Evolution *)")
    lines.append("(* eta = (R*T / (alpha*F)) * arcsinh(I / (2*I0)) *)")
    lines.append("(* Hyperbolic arcsinh approximation: arcsinh(z) ~= z - z^3/6 for small z *)")
    lines.append("fElectrochemicalOverpotential_eta_V := 0.025 * (aControl_u[0] / 10.0);")
    lines.append("fRandles_Rct_mOhm := 8.45 * (1.0 + 0.012 * fSEI_CumulativeThickness_nm) / fArrheniusThermalFactor;")
    lines.append("aState_x[4] := fRandles_Rct_mOhm;")
    lines.append("")
    lines.append("(* Electrochemical Double-Layer Diffusion Capacitance C_dl Evolution *)")
    lines.append("fRandles_Cdl_F := 1420.0 * (1.0 - 0.005 * fSEI_CumulativeThickness_nm) * fArrheniusThermalFactor;")
    lines.append("aState_x[5] := fRandles_Cdl_F;")
    lines.append("")
    lines.append("(* Lumped Carrier Tray Thermal Mass Energy Balance *)")
    lines.append("(* Q_joule = 512 * (I^2 * R_cell) | Q_cool = h_cool * (T_tray - T_chiller) *)")
    lines.append("fTemp_Power_W := 512.0 * (aControl_u[0] * aControl_u[0]) * ((fRandles_Rohm_mOhm + fRandles_Rct_mOhm) * 0.001);")
    lines.append("fTray_DissipatedHeatFlux_W := fTray_ConvectiveCoolingCoeff_W_K * (fTMR_TrayTemp_Voted_degC - fFeedback_CoolingLoopSupplyTemp_degC);")
    lines.append("aState_x[7] := fTray_DissipatedHeatFlux_W;")
    lines.append("")
    lines.append("(* Bidirectional DC Common Bus Active Power Balance (kW) *)")
    lines.append("(* P_dcbus = V_bus * I_bus_net / 1000 *)")
    lines.append("fDCBus_ActivePowerRegen_kW := (fTMR_DCBus_Voted_V * fFeedback_DCBusCurrent_Total_A) * 0.001;")
    lines.append("aState_x[6] := fDCBus_ActivePowerRegen_kW;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.3: UNROLLED 8x8 DISCRETE STATE PROPAGATION (x[k+1] = A*x[k] + B*u[k])                               *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"(* Row {i}: Compute propagated next state component aState_x_next[{i}] *)")
        a_terms = [f"(mA_Matrix[{i}, {j}] * aState_x[{j}])" for j in range(8)]
        b_terms = [f"(mB_Matrix[{i}, {m}] * aControl_u[{m}])" for m in range(8)]
        all_terms = a_terms + b_terms
        expr = " +\n        ".join(all_terms)
        lines.append(f"aState_x_next[{i}] :=\n        {expr};")
        lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.4: UNROLLED ESTIMATED OUTPUT EVALUATION (y_hat = C*x[k] + D*u[k])                                   *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"(* Output Measurement {i}: aObsOutput_y_hat[{i}] *)")
        c_terms = [f"(mC_Matrix[{i}, {j}] * aState_x[{j}])" for j in range(8)]
        d_terms = [f"(mD_Matrix[{i}, {m}] * aControl_u[{m}])" for m in range(8)]
        all_terms = c_terms + d_terms
        expr = " +\n        ".join(all_terms)
        lines.append(f"aObsOutput_y_hat[{i}] :=\n        {expr};")
        lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.5: MEASUREMENT VECTOR REFRESH & INNOVATION ERROR (e = y - y_hat)                                  *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* Assemble current physical process measurements into vector y *)")
    lines.append("aMeasurement_y[0] := fStatus_TrayAvgCellVolt_V;     (* Measured average cell voltage [V] *)")
    lines.append("aMeasurement_y[1] := fTMR_DCBus_Voted_V;             (* Voted DC bus voltage [V] *)")
    lines.append("aMeasurement_y[2] := fTMR_TrayTemp_Voted_degC;        (* Voted tray surface temperature [deg C] *)")
    lines.append("aMeasurement_y[3] := fFeedback_DCBusCurrent_Total_A;  (* Total DC bus current [A] *)")
    lines.append("aMeasurement_y[4] := fStatus_TrayAvgIR_mOhm;         (* Measured tray internal resistance [mOhm] *)")
    lines.append("aMeasurement_y[5] := fTMR_VOC_Voted_ppm;             (* Voted exhaust VOC off-gas [ppm] *)")
    lines.append("aMeasurement_y[6] := fFeedback_CoolingLoopReturnTemp_degC; (* Cooling glycol return temperature [deg C] *)")
    lines.append("aMeasurement_y[7] := fTMR_ClampPress_Voted_bar;       (* Voted clamping pressure [bar] *)")
    lines.append("")
    lines.append("(* Calculate innovation estimation error vector *)")
    for i in range(8):
        lines.append(f"aObsInnovation_err[{i}] := aMeasurement_y[{i}] - aObsOutput_y_hat[{i}];")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.6: OBSERVER KALMAN GAIN CORRECTION (x[k+1] = x[k+1] + L * e)                                       *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    for i in range(8):
        lines.append(f"(* Row {i}: Innovation correction for state {i} *)")
        l_terms = [f"(mL_Gain[{i}, {j}] * aObsInnovation_err[{j}])" for j in range(8)]
        expr = " +\n        ".join(l_terms)
        lines.append(f"aState_x[{i}] := aState_x_next[{i}] +\n        {expr};")
        lines.append("")

    lines.append("(* Clamp estimated states to physical non-negative boundaries *)")
    lines.append("IF aState_x[0] < 0.0 THEN aState_x[0] := 0.0; ELSIF aState_x[0] > 105.0 THEN aState_x[0] := 105.0; END_IF;")
    lines.append("IF aState_x[1] < 0.0 THEN aState_x[1] := 0.0; ELSIF aState_x[1] > 100.0 THEN aState_x[1] := 100.0; END_IF;")
    lines.append("IF aState_x[2] < -10.0 THEN aState_x[2] := -10.0; ELSIF aState_x[2] > 120.0 THEN aState_x[2] := 120.0; END_IF;")
    lines.append("IF aState_x[3] < 0.0 THEN aState_x[3] := 0.0; END_IF;")
    lines.append("IF aState_x[4] < 0.5 THEN aState_x[4] := 0.5; END_IF;")
    lines.append("IF aState_x[5] < 100.0 THEN aState_x[5] := 100.0; END_IF;")
    lines.append("")

    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("(* 2.7: PARALLEL 512-CHANNEL DISCRETE INTEGRATION (COULOMB COUNTING & REAL-TIME WH)                     *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("FOR nIdx_Channel := 0 TO 511 DO")
    lines.append("    (* Coulomb counting integration for discharge / charge capacity: dAh = (I * dt) / 3600.0 *)")
    lines.append("    IF aCell_Current_A[nIdx_Channel] < -0.010 THEN")
    lines.append("        (* Discharging: accumulate capacity *)")
    lines.append("        aCell_Capacity_Ah[nIdx_Channel] := aCell_Capacity_Ah[nIdx_Channel] + (ABS(aCell_Current_A[nIdx_Channel]) * (fCycleTime_s / 3600.0));")
    lines.append("    END_IF;")
    lines.append("    (* Cumulative Energy throughput: dWh = (V * |I| * dt) / 3600.0 *)")
    lines.append("    fTemp_Power_W := aCell_Voltage_V[nIdx_Channel] * ABS(aCell_Current_A[nIdx_Channel]);")
    lines.append("    aCell_Energy_Wh[nIdx_Channel] := aCell_Energy_Wh[nIdx_Channel] + (fTemp_Power_W * (fCycleTime_s / 3600.0));")
    lines.append("    (* Real-time State-of-Charge tracking: SoC = (Capacity / Nominal) * 100% *)")
    lines.append("    IF fRecipe_Cell_NominalCapacity_Ah > 0.001 THEN")
    lines.append("        aCell_SoC_Pct[nIdx_Channel] := (aCell_Capacity_Ah[nIdx_Channel] / fRecipe_Cell_NominalCapacity_Ah) * 100.0;")
    lines.append("    END_IF;")
    lines.append("    (* State-of-Health degradation tracking *)")
    lines.append("    aCell_SoH_Pct[nIdx_Channel] := 100.0 - (0.005 * fSEI_CumulativeThickness_nm) - (0.010 * aCell_IR_mOhm[nIdx_Channel]);")
    lines.append("END_FOR;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_phase3_observer()
    print(f"p3_observer: {len(content)} characters, {len(content.splitlines())} lines")
