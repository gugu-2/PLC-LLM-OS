# -*- coding: utf-8 -*-
"""
lyo_header_io.py — Header, VAR_INPUT, VAR_OUTPUT, and VAR internal declarations
for FB_Pharma_Lyophilization_SublimationChamberVacuum
"""

def get_header_io():
    return """FUNCTION_BLOCK FB_Pharma_Lyophilization_SublimationChamberVacuum
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
 ====================================================================================================================
  Sector: Food, Beverage & Biopharmaceutical Processing (Sterile Injectables & Vaccine Manufacturing)
  System: Industrial Production-Scale Biopharmaceutical Freeze Dryer (Lyophilizer, 45.0 m2 Usable Shelf Area)
  Module: Dynamic Sublimation Chamber Vacuum, Silicone Thermal Oil Cascade & Ratio End-Point Controller
  Target Controller: IEC 61131-3 Industrial Automation Platform (TwinCAT 3 / CoDeSys V3.5 / SIMATIC S7-1500)
  Metrology & Reliability: 2oo3 Triple Modular Redundancy (TMR) / Bumpless Degradation Architecture
  Compliance: ASME BPE-2019 / cGMP 21 CFR Part 11 / GAMP5 / ISA-88 Batch / PackML TR88.00.02 / ISA-18.2
 ====================================================================================================================

  1. CYBER-PHYSICAL PROCESS OVERVIEW & FIRST-PRINCIPLES THERMODYNAMICS:
     Lyophilization (freeze drying) of parenteral biopharmaceuticals, therapeutic proteins, and monoclonal
     antibodies (mAbs) involves three consecutive physical transport phenomena under high vacuum:
       a) Freezing & Thermal Annealing: Solidification of bulk formulation water into hexagonal ice Ih crystals
          at -45.0 [deg C], followed by controlled thermal annealing at -15.0 [deg C] to induce Ostwald ripening,
          enlarging ice crystal pore diameter and dramatically reducing dry cake mass transfer resistance.
       b) Primary Drying (Sublimation Phase): Sublimation of crystalline ice directly into water vapor under
          fine vacuum (40.0..180.0 [ubar]). Heat is delivered from circulating silicone thermal oil (Dowtherm M)
          through 45.0 [m2] hollow shelves, glass vial bases, and frozen product matrices via conduction,
          radiation, and low-pressure gas molecular conduction (Knudsen regime).
       c) Secondary Drying (Desorption Phase): Removal of bound un-frozen water adsorbed to amorphous excipient
          matrices via thermal desorption at +25.0..+35.0 [deg C] under ultimate vacuum (< 15.0 [ubar]), targeting
          final vial residual moisture < 1.0 [%].

  2. MATHEMATICAL MODEL OF SUBLIMATION MASS & HEAT TRANSFER:
     a) Sublimation Mass Flow Rate through Porous Cake:
          dm/dt = A_batch * (P_sub(T_ice) - P_ch) / R_p(L_dry)   [kg/s]
          where:
            A_batch   = Effective sublimation area = N_vials * (pi * D_vial^2 / 4) [m2]
            P_sub     = Saturation ice vapor pressure at sublimation front [ubar]
            P_ch      = Absolute chamber vacuum pressure [ubar]
            R_p       = Dynamic product cake mass transfer resistance [ubar * s * m2 / kg]
            L_dry     = Dry cake layer thickness [mm] = L_cake_total * (1.0 - m_ice(t) / m_ice_0)
            R_p(L_dry)= R_0 + (A_1 * L_dry) / (1.0 + A_2 * L_dry)

     b) Clausius-Clapeyron Saturation Vapor Pressure of Ice:
          P_sub(T_ice) = 1000.0 * 6.1115 * exp( (22.464 * T_ice) / (T_ice + 272.62) )   [ubar]

     c) Vial Heat Transfer Coefficient (K_v in Knudsen Low-Pressure Regime):
          K_v(P_ch) = K_c + (K_p * P_ch) / (1.0 + alpha_kd * P_ch)   [W / (m2 * K)]
          where:
            K_c       = Direct glass-to-shelf contact conduction and radiation = 10.5 [W / (m2 * K)]
            K_p       = Gas molecular conduction slope parameter = 0.185 [W / (m2 * K * ubar)]
            alpha_kd  = Knudsen accommodation coefficient = 0.0062 [1 / ubar]

     d) Sublimation Interface Energy Balance:
          Delta_H_sub * (dm/dt) = K_v * A_vial_base * (T_shelf - T_ice) - Q_loss
          where Delta_H_sub = 2.835e6 [J / kg] (latent heat of sublimation for water ice).

     e) Critical Product Collapse Temperature Threshold (T_c):
          To prevent catastrophic product cake collapse, micro-collapse, eutectic meltback, or active pharmaceutical
          ingredient (API) degradation, frozen product core temperature T_ice MUST remain strictly below the
          critical collapse temperature: T_ice < T_collapse - Margin_Safety = -28.0 - 2.5 = -30.5 [deg C].

  3. DUAL-MANOMETRY METROLOGY (PIRANI VS. CAPACITANCE RATIO CONTROL):
     a) MKS Baratron Capacitance Manometer: Diaphragm mechanical deflection transducer measures absolute gas
        pressure P_baratron [ubar] independent of gas composition, molecular weight, or thermal properties.
     b) Thermal Conductivity Pirani Gauge: Heated platinum filament Wheatstone bridge measures thermal loss to gas.
        Water vapor (H2O) exhibits thermal conductivity approximately 1.60x higher than dry nitrogen (N2).
        Thus, during active primary drying when chamber atmosphere is pure water vapor, P_pirani / P_baratron = 1.60.
     c) Sublimation End-Point Detection:
        As primary drying nears completion and ice in vials is depleted, water vapor mass flow rate ceases,
        and chamber gas composition transitions to 100% sterile nitrogen micro-bleed gas.
        The ratio R_pir_cap = P_pirani / P_baratron converges monotonically from ~1.60 down to <= 1.05.
        Concurrently, product core RTDs exhibit a sharp thermal offset inflection, converging toward T_shelf.

  4. 4x4 DISCRETE STATE-SPACE FORMULATION (Sampling Interval Ts = 0.20 [s]):
     Discretized via zero-order hold (ZOH):
       x[k+1] = A * x[k] + B * u[k]
       y[k]   = C * x[k] + D * u[k]

     State Vector (x in R^4):
       x_1 = Chamber absolute vacuum pressure deviation Delta_P_ch [ubar]
       x_2 = Shelf heat transfer silicone oil inlet temperature Delta_T_shelf [deg C]
       x_3 = Product frozen core temperature Delta_T_ice [deg C]
       x_4 = Condenser coil surface ice accumulation load Delta_M_cond [kg]

     Control Input Vector (u in R^4):
       u_1 = Proportional sterile nitrogen micro-bleed dosing valve command [0.0..100.0 %]
       u_2 = Electric shelf heating thyristor duty cycle [0.0..100.0 %]
       u_3 = Shelf thermal oil cascade cooling heat exchanger expansion duty [0.0..100.0 %]
       u_4 = Condenser cascade refrigeration expansion valve / compressor duty [0.0..100.0 %]

  5. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT:
     Prediction horizon Np = 5 steps (look-ahead window = 1.00 [s]).
     Quadratic Cost Objective:
       J = 0.5 * sum_{k=0}^{4} [ (x[k] - x_ref[k])^T * Q * (x[k] - x_ref[k]) + u[k]^T * R * u[k] ]
           + 0.5 * (x[5] - x_ref[5])^T * P * (x[5] - x_ref[5])
     Adjoint costate backward recursion:
       lambda[5] = P * (x[5] - x_ref[5])
       lambda[k] = A^T * lambda[k+1] + Q * (x[k] - x_ref[k])   (for k = 4 down to 0)
     Actuator gradient:
       grad_u[k] = R * u[k] + B^T * lambda[k+1]
     Projected gradient descent update with step size alpha_pgd = 0.045:
       u_trial[k] = u[k] - alpha_pgd * grad_u[k]
     Actuator constraints: u_min <= u[k] <= u_max, and slew rate limits |Delta u| <= Delta_u_max.

  6. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING ARCHITECTURE:
     Five critical instrumentation banks implemented in 2oo3 TMR:
       Bank 1: MKS Baratron Capacitance Manometers (PT-101A, PT-101B, PT-101C) [ubar]
       Bank 2: Pirani Thermal Conductivity Gauges (PT-102A, PT-102B, PT-102C) [ubar]
       Bank 3: 4-Wire Pt100 Vial Core Product Temperature RTDs (TT-101A, TT-101B, TT-101C) [deg C]
       Bank 4: Silicone Thermal Oil Circulation Temperature RTDs (TT-102A, TT-102B, TT-102C) [deg C]
       Bank 5: Ice Condenser Surface Temperature RTDs (TT-103A, TT-103B, TT-103C) [deg C]
     Pairwise discrepancy timers evaluate channel deviations. If deviation persists > 5.0 [s],
     faulty channel is isolated and bumpless degradation operates: Triplex -> Duplex -> Simplex -> Safe Trip.

  7. 14-STAGE PACKML DETERMINISTIC FINITE STATE MACHINE (PACKML TR88.00.02):
       State 1:  CLEAN_IN_PLACE (CIP wash, caustic rinse, WFI final rinse, bottom drain evacuation)
       State 2:  STEAM_IN_PLACE (SIP 121.1 C pure steam sterilization, F0 equivalent lethality >= 30.0 min)
       State 3:  VACUUM_LEAK_RATE_TEST (Deep evacuation < 20 ubar, chamber isolation, 30 min pressure rise rate)
       State 4:  STERILE_VIAL_LOADING (Shelf position indexing, laminar flow hood interlock, +5.0 C chill)
       State 5:  FREEZING_THERMAL_SOAK (Controlled ramp to -45.0 C at 0.5 C/min, extended 4-hour thermal soak)
       State 6:  ICE_ANNEALING_STEP (Controlled warming to -15.0 C, 2-hour soak for Ostwald ripening, re-freeze to -45 C)
       State 7:  PRIMARY_DRYING_EVACUATION (Condenser pull-down < -75.0 C, chamber isolation open, vacuum < 80 ubar)
       State 8:  CONTROLLED_MICRO_BLEED_DRYING (Active MPC vacuum control at 100 ubar setpoint, shelf ramp to -10 C)
       State 9:  SUBLIMATION_ENDPOINT_VERIFICATION (Pirani/Capacitance convergence ratio < 1.05 and onset derivative)
       State 10: SECONDARY_DRYING_DESORPTION (Shelf ramp to +30.0 C at maximum condenser vacuum, moisture < 1.0 %)
       State 11: HYDRAULIC_SHELF_STOPPERING (Dry sterile N2 backfill to 850 mbar, hydraulic ram 80 bar stopper seating)
       State 12: STERILE_N2_CHAMBER_AERATION (Atmospheric backfill through 0.22 um PTFE filters to 1013 mbar)
       State 13: STERILE_VIAL_UNLOADING (Door inflatable seal deflation, automated vial transfer to isolator capper)
       State 14: SAFE_HOLD_CONDENSER_DEFROST (Condenser steam defrost, water drain, fail-safe holding state)

  8. ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT BIT-PACKED WORDS:
     Multi-tier alarm trips with deadband hysteresis on chamber vacuum overshoot, product collapse temperature,
     condenser refrigeration trip, silicone oil pump DP, sterile vent filter DP, and TMR discrepancy latching.
     Bit-packed words: dwStatusWord, dwPackML_StatusWord, dwAlarmWord1, dwAlarmWord2.
*)
VAR_INPUT
    (* === Instrumentation Bank 1: Chamber Absolute Vacuum Capacitance Manometers (2oo3 TMR MKS Baratron) === *)
    rBaratron_Pressure_Chamber_1_ubar   : REAL; (* Diaphragm Capacitance Manometer PT-101A [ubar] *)
    rBaratron_Pressure_Chamber_2_ubar   : REAL; (* Diaphragm Capacitance Manometer PT-101B [ubar] *)
    rBaratron_Pressure_Chamber_3_ubar   : REAL; (* Diaphragm Capacitance Manometer PT-101C [ubar] *)

    (* === Instrumentation Bank 2: Chamber Thermal Conductivity Vacuum Gauges (2oo3 TMR Pirani) === *)
    rPirani_Pressure_Chamber_1_ubar     : REAL; (* Thermal Conductivity Pirani Gauge PT-102A [ubar] *)
    rPirani_Pressure_Chamber_2_ubar     : REAL; (* Thermal Conductivity Pirani Gauge PT-102B [ubar] *)
    rPirani_Pressure_Chamber_3_ubar     : REAL; (* Thermal Conductivity Pirani Gauge PT-102C [ubar] *)

    (* === Instrumentation Bank 3: 4-Wire Pt100 Vial Product Frozen Core Temperature (2oo3 TMR Array) === *)
    rProduct_Temp_Core_1_degC           : REAL; (* Product Vial Core RTD Sensor TT-101A [deg C] *)
    rProduct_Temp_Core_2_degC           : REAL; (* Product Vial Core RTD Sensor TT-101B [deg C] *)
    rProduct_Temp_Core_3_degC           : REAL; (* Product Vial Core RTD Sensor TT-101C [deg C] *)

    (* === Instrumentation Bank 4: Shelf Silicone Thermal Oil Circulation Temperature (2oo3 TMR Array) === *)
    rShelf_Oil_Temp_Inlet_1_degC        : REAL; (* Silicone Thermal Oil Inlet RTD TT-102A [deg C] *)
    rShelf_Oil_Temp_Inlet_2_degC        : REAL; (* Silicone Thermal Oil Inlet RTD TT-102B [deg C] *)
    rShelf_Oil_Temp_Inlet_3_degC        : REAL; (* Silicone Thermal Oil Inlet RTD TT-102C [deg C] *)

    (* === Instrumentation Bank 5: Ice Condenser Coil Surface Temperature (2oo3 TMR Array) === *)
    rCondenser_Coil_Temp_1_degC         : REAL; (* Ice Condenser Refrigeration Surface RTD TT-103A [deg C] *)
    rCondenser_Coil_Temp_2_degC         : REAL; (* Ice Condenser Refrigeration Surface RTD TT-103B [deg C] *)
    rCondenser_Coil_Temp_3_degC         : REAL; (* Ice Condenser Refrigeration Surface RTD TT-103C [deg C] *)

    (* === Auxiliary Hydraulic, Thermal, and Process Metrology Transducers === *)
    rShelf_Oil_FlowRate_m3h             : REAL; (* Silicone Thermal Oil Total Circulation Flow Rate [m3/h] *)
    rShelf_Oil_DeltaPressure_bar        : REAL; (* Silicone Oil Pump Differential Pressure Head [bar] *)
    rHydraulic_Stoppering_Press_bar     : REAL; (* Shelf Stoppering Hydraulic Cylinder Line Pressure [bar] *)
    rNitrogen_Header_Pressure_bar       : REAL; (* Sterile Nitrogen Supply Header Gas Pressure [bar] *)
    rClean_Steam_Pressure_bar           : REAL; (* SIP High-Purity Clean Steam Supply Pressure [bar] *)
    rClean_Steam_Drain_Temp_degC        : REAL; (* SIP Chamber Bottom Drain Condensate RTD TT-104 [deg C] *)
    rVent_Filter_DeltaPressure_mbar     : REAL; (* Sterile 0.22 um PTFE Vent Filter Differential Pressure [mbar] *)
    rCooling_Water_Inlet_Temp_degC      : REAL; (* Refrigeration Condenser Cooling Water Inlet Temperature [deg C] *)
    rRoots_Blower_Inlet_Temp_degC       : REAL; (* High-Vacuum Roots Booster Blower Casing Temperature [deg C] *)

    (* === Discrete Operational Commands, Interlocks, and Task Timing === *)
    bEnable_Master_System               : BOOL; (* Master Automation System Enable Command [binary] *)
    bAuto_Mode_Select                   : BOOL; (* Automatic Recipe Sequence Execution Mode [binary] *)
    bReset_All_Alarms                   : BOOL; (* Master Alarm Acknowledge / Fault Reset Strobe [binary] *)
    bEmergency_Stop_OK                  : BOOL; (* Hardwired Safety Circuit / Dual E-Stop Healthy [binary] *)
    bDoor_Closed_Chamber                : BOOL; (* Chamber Front Loading Door Fully Closed Limit Switch [binary] *)
    bDoor_Seal_Inflatable_Press_OK      : BOOL; (* Chamber Inflatable Silicone Door Gasket Pressurized [binary] *)
    bVials_Loaded_Permissive            : BOOL; (* Automated Vial Array Loading Sequence Complete Permissive [binary] *)
    bOperator_Advance_Sequence          : BOOL; (* Manual Operator PackML Step Advance Strobe [binary] *)
    bPressure_Rise_Test_Enable          : BOOL; (* Enable Periodic Manometric Temperature Measurement / PRT [binary] *)
    rScanTime_s                         : REAL; (* Deterministic Task Execution Interval [0.001..1.000 s] *)
END_VAR
VAR_OUTPUT
    (* === Actuator Control Commands (Continuous Modulating Loops) === *)
    rValve_MicroBleed_N2_cmd_pct        : REAL; (* Proportional Sterile Nitrogen Micro-Bleed Dosing Valve [0.0..100.0 %] *)
    rHeater_Thyristor_Duty_pct          : REAL; (* Shelf Silicone Oil Electric Circulation Heater Duty [0.0..100.0 %] *)
    rCooling_Valve_Duty_pct             : REAL; (* Shelf Thermal Oil Cascade Cooling Expansion Valve Duty [0.0..100.0 %] *)
    rCondenser_ExpValve_Duty_pct        : REAL; (* Ice Condenser Cascade Refrigeration Expansion Duty [0.0..100.0 %] *)
    rHydraulic_Ram_Press_cmd_bar        : REAL; (* Hydraulic Stoppering Ram Pressure Setpoint Command [0.0..120.0 bar] *)

    (* === Discrete Actuator Control Outputs (Valves, Pumps, Turbomachinery) === *)
    bCommand_VacuumPump_Run             : BOOL; (* Primary Vacuum Backing Rotary Vane Pump Run Contactor [binary] *)
    bCommand_RootsBlower_Run            : BOOL; (* High-Vacuum Roots Mechanical Booster Blower Run Contactor [binary] *)
    bCommand_Chamber_IsolationValve     : BOOL; (* Main High-Vacuum Chamber-to-Condenser Butterfly Valve [binary] *)
    bCommand_Sterile_VentValve          : BOOL; (* Chamber Sterile Nitrogen Aeration Ingress Valve [binary] *)
    bCommand_Drain_Valve_Chamber        : BOOL; (* Chamber Bottom CIP/SIP Condensate Drain Valve [binary] *)
    bCommand_Condenser_Defrost_Steam    : BOOL; (* Condenser Hot Water / Clean Steam Defrost Solenoid [binary] *)
    bCommand_Shelf_Oil_Pump_Run         : BOOL; (* Silicone Thermal Oil Circulation Pump VFD Run Command [binary] *)

    (* === 2oo3 TMR Voted Metrology Feedback Transducers === *)
    rPressure_Baratron_Voted_ubar       : REAL; (* 2oo3 TMR Voted Chamber Vacuum Pressure (Capacitance) [ubar] *)
    rPressure_Pirani_Voted_ubar         : REAL; (* 2oo3 TMR Voted Chamber Vacuum Pressure (Thermal) [ubar] *)
    rRatio_Pirani_to_Baratron           : REAL; (* Sublimation Metrology Pirani/Baratron Pressure Ratio [dimensionless] *)
    rProduct_Temp_Core_Voted_degC       : REAL; (* 2oo3 TMR Voted Product Vial Core Temperature [deg C] *)
    rShelf_Oil_Temp_Inlet_Voted_degC    : REAL; (* 2oo3 TMR Voted Shelf Silicone Oil Inlet Temperature [deg C] *)
    rCondenser_Temp_Voted_degC          : REAL; (* 2oo3 TMR Voted Condenser Coil Surface Temperature [deg C] *)

    (* === First-Principles Cyber-Physical Model Estimates === *)
    rEstimated_SublimationRate_kgh      : REAL; (* Dynamic Batch Ice Sublimation Mass Flow Rate [kg/h] *)
    rEstimated_DryLayer_Thickness_mm    : REAL; (* Estimated Porous Cake Dry Layer Thickness [mm] *)
    rAccumulated_Condenser_Ice_kg       : REAL; (* Cumulative Ice Sublimation Condenser Mass Load [kg] *)
    rIntegrated_Sterilization_F0_min    : REAL; (* Accumulated Equivalent Thermal Lethality F0 Time [min] *)
    rEvaluated_LeakRate_mbarLs          : REAL; (* Vacuum Rise Leak Rate Acceptance Result [mbar*L/s] *)

    (* === Process Milestones, Critical Safety Alerts & Diagnostic Status === *)
    bSublimation_EndPoint_Reached       : BOOL; (* Sublimation Primary Drying End-Point Verified [binary] *)
    bCritical_Collapse_Risk_Active      : BOOL; (* Product Core Temperature Exceeds Collapse Margin [binary] *)
    nPackML_Current_State               : INT;  (* Active PackML TR88 Finite State Machine State Index [1..14] *)
    dwStatusWord                        : DWORD;(* 32-Bit Bit-Packed Subsystem Operational Status Word *)
    dwPackML_StatusWord                 : DWORD;(* 32-Bit Bit-Packed PackML State Word *)
    dwAlarmWord1                        : DWORD;(* 32-Bit Bit-Packed Primary Safety Trip & Interlock Word *)
    dwAlarmWord2                        : DWORD;(* 32-Bit Bit-Packed Process Warning & TMR Discrepancy Word *)
END_VAR
VAR
    (* === Deterministic One-Time Matrix Initialization Guard === *)
    bMatrices_Initialized               : BOOL := FALSE; (* State-space and MPC matrix initialization flag *)

    (* === Discrete 4x4 Cyber-Physical State-Space Matrices (Sampling Ts = 0.20 s) === *)
    (* State Vector: x1 = Delta_P_ch [ubar], x2 = Delta_T_shelf [deg C], x3 = Delta_T_ice [deg C], x4 = Delta_M_cond [kg] *)
    (* Input Vector: u1 = Micro-Bleed [%], u2 = Electric Heat [%], u3 = Oil Cool [%], u4 = Condenser Cool [%] *)
    A_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete System Transition Matrix *)
    B_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete Actuator Input Coupling Matrix *)
    C_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete Output Measurement Matrix *)
    D_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete Feedforward Matrix *)

    (* Internal State-Space Trajectory Vectors *)
    x_State_k                           : ARRAY[1..4] OF REAL;       (* Current Discrete State Vector at sample k *)
    x_State_k_plus_1                    : ARRAY[1..4] OF REAL;       (* Propagated State Vector at sample k+1 *)
    y_Output_k                          : ARRAY[1..4] OF REAL;       (* Computed Output Vector at sample k *)
    u_Actuator_k                        : ARRAY[1..4] OF REAL;       (* Applied Control Input Vector at sample k *)
    x_State_Residual                    : ARRAY[1..4] OF REAL;       (* Observer Estimation Innovation Residual *)

    (* === Receding-Horizon Model Predictive Control (MPC) Configuration (Horizon Np = 5) === *)
    Q_Weight                            : ARRAY[1..4, 1..4] OF REAL; (* State Deviation Penalty Matrix *)
    R_Weight                            : ARRAY[1..4, 1..4] OF REAL; (* Actuator Effort Penalty Matrix *)
    P_Weight                            : ARRAY[1..4, 1..4] OF REAL; (* Terminal State Penalty Matrix *)

    x_pred                              : ARRAY[0..5, 1..4] OF REAL; (* MPC Predicted State Trajectory *)
    u_pred                              : ARRAY[0..4, 1..4] OF REAL; (* MPC Optimized Control Input Trajectory *)
    x_ref                               : ARRAY[0..5, 1..4] OF REAL; (* MPC Reference State Trajectory *)
    lambda_costate                      : ARRAY[0..5, 1..4] OF REAL; (* Adjoint Backward Costate Recursion Vectors *)
    grad_u                              : ARRAY[0..4, 1..4] OF REAL; (* Projected Gradient Vector for Actuator Inputs *)

    rCost_Objective_Total               : REAL := 0.0;               (* Quadratic Optimization Cost J *)
    rStepSize_PGD                       : REAL := 0.045;             (* Projected Gradient Descent Learning Rate *)
    rSlewLimit_MicroBleed_pct           : REAL := 5.0;               (* Max Micro-Bleed Slew per Sample [pct/step] *)
    rSlewLimit_Heater_pct               : REAL := 2.5;               (* Max Shelf Electric Heater Slew [pct/step] *)
    rSlewLimit_Cooling_pct              : REAL := 2.5;               (* Max Shelf Cooling Expansion Slew [pct/step] *)
    rSlewLimit_Condenser_pct            : REAL := 4.0;               (* Max Condenser Refrigeration Slew [pct/step] *)

    (* === 2oo3 Triple Modular Redundancy (TMR) Architecture — Bank 1: Baratron Vacuum === *)
    rDelta_Baratron_12                  : REAL := 0.0; (* Discrepancy |PT-101A - PT-101B| [ubar] *)
    rDelta_Baratron_23                  : REAL := 0.0; (* Discrepancy |PT-101B - PT-101C| [ubar] *)
    rDelta_Baratron_31                  : REAL := 0.0; (* Discrepancy |PT-101C - PT-101A| [ubar] *)
    rTimer_Discrep_Baratron_12          : REAL := 0.0; (* Discrepancy Accumulator Timer PT-101A vs B [s] *)
    rTimer_Discrep_Baratron_23          : REAL := 0.0; (* Discrepancy Accumulator Timer PT-101B vs C [s] *)
    rTimer_Discrep_Baratron_31          : REAL := 0.0; (* Discrepancy Accumulator Timer PT-101C vs A [s] *)
    bSensorHealthy_Baratron_1           : BOOL := TRUE;(* PT-101A Sensor Valid Flag *)
    bSensorHealthy_Baratron_2           : BOOL := TRUE;(* PT-101B Sensor Valid Flag *)
    bSensorHealthy_Baratron_3           : BOOL := TRUE;(* PT-101C Sensor Valid Flag *)
    nDegradationState_Baratron          : INT := 3;    (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Fault Trip *)
    bDiscrepancy_Baratron_Latched       : BOOL := FALSE;

    (* === 2oo3 Triple Modular Redundancy (TMR) Architecture — Bank 2: Pirani Vacuum === *)
    rDelta_Pirani_12                    : REAL := 0.0; (* Discrepancy |PT-102A - PT-102B| [ubar] *)
    rDelta_Pirani_23                    : REAL := 0.0; (* Discrepancy |PT-102B - PT-102C| [ubar] *)
    rDelta_Pirani_31                    : REAL := 0.0; (* Discrepancy |PT-102C - PT-102A| [ubar] *)
    rTimer_Discrep_Pirani_12            : REAL := 0.0; (* Discrepancy Accumulator Timer PT-102A vs B [s] *)
    rTimer_Discrep_Pirani_23            : REAL := 0.0; (* Discrepancy Accumulator Timer PT-102B vs C [s] *)
    rTimer_Discrep_Pirani_31            : REAL := 0.0; (* Discrepancy Accumulator Timer PT-102C vs A [s] *)
    bSensorHealthy_Pirani_1             : BOOL := TRUE;(* PT-102A Sensor Valid Flag *)
    bSensorHealthy_Pirani_2             : BOOL := TRUE;(* PT-102B Sensor Valid Flag *)
    bSensorHealthy_Pirani_3             : BOOL := TRUE;(* PT-102C Sensor Valid Flag *)
    nDegradationState_Pirani            : INT := 3;    (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Fault Trip *)
    bDiscrepancy_Pirani_Latched         : BOOL := FALSE;

    (* === 2oo3 Triple Modular Redundancy (TMR) Architecture — Bank 3: Product Core RTD === *)
    rDelta_ProdTemp_12                  : REAL := 0.0; (* Discrepancy |TT-101A - TT-101B| [deg C] *)
    rDelta_ProdTemp_23                  : REAL := 0.0; (* Discrepancy |TT-101B - TT-101C| [deg C] *)
    rDelta_ProdTemp_31                  : REAL := 0.0; (* Discrepancy |TT-101C - TT-101A| [deg C] *)
    rTimer_Discrep_ProdTemp_12          : REAL := 0.0; (* Discrepancy Accumulator Timer TT-101A vs B [s] *)
    rTimer_Discrep_ProdTemp_23          : REAL := 0.0; (* Discrepancy Accumulator Timer TT-101B vs C [s] *)
    rTimer_Discrep_ProdTemp_31          : REAL := 0.0; (* Discrepancy Accumulator Timer TT-101C vs A [s] *)
    bSensorHealthy_ProdTemp_1           : BOOL := TRUE;(* TT-101A Sensor Valid Flag *)
    bSensorHealthy_ProdTemp_2           : BOOL := TRUE;(* TT-101B Sensor Valid Flag *)
    bSensorHealthy_ProdTemp_3           : BOOL := TRUE;(* TT-101C Sensor Valid Flag *)
    nDegradationState_ProdTemp          : INT := 3;    (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Fault Trip *)
    bDiscrepancy_ProdTemp_Latched       : BOOL := FALSE;

    (* === 2oo3 Triple Modular Redundancy (TMR) Architecture — Bank 4: Shelf Oil Temp === *)
    rDelta_ShelfTemp_12                 : REAL := 0.0; (* Discrepancy |TT-102A - TT-102B| [deg C] *)
    rDelta_ShelfTemp_23                 : REAL := 0.0; (* Discrepancy |TT-102B - TT-102C| [deg C] *)
    rDelta_ShelfTemp_31                 : REAL := 0.0; (* Discrepancy |TT-102C - TT-102A| [deg C] *)
    rTimer_Discrep_ShelfTemp_12         : REAL := 0.0; (* Discrepancy Accumulator Timer TT-102A vs B [s] *)
    rTimer_Discrep_ShelfTemp_23         : REAL := 0.0; (* Discrepancy Accumulator Timer TT-102B vs C [s] *)
    rTimer_Discrep_ShelfTemp_31         : REAL := 0.0; (* Discrepancy Accumulator Timer TT-102C vs A [s] *)
    bSensorHealthy_ShelfTemp_1          : BOOL := TRUE;(* TT-102A Sensor Valid Flag *)
    bSensorHealthy_ShelfTemp_2          : BOOL := TRUE;(* TT-102B Sensor Valid Flag *)
    bSensorHealthy_ShelfTemp_3          : BOOL := TRUE;(* TT-102C Sensor Valid Flag *)
    nDegradationState_ShelfTemp         : INT := 3;    (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Fault Trip *)
    bDiscrepancy_ShelfTemp_Latched      : BOOL := FALSE;

    (* === 2oo3 Triple Modular Redundancy (TMR) Architecture — Bank 5: Condenser Temp === *)
    rDelta_CondTemp_12                  : REAL := 0.0; (* Discrepancy |TT-103A - TT-103B| [deg C] *)
    rDelta_CondTemp_23                  : REAL := 0.0; (* Discrepancy |TT-103B - TT-103C| [deg C] *)
    rDelta_CondTemp_31                  : REAL := 0.0; (* Discrepancy |TT-103C - TT-103A| [deg C] *)
    rTimer_Discrep_CondTemp_12          : REAL := 0.0; (* Discrepancy Accumulator Timer TT-103A vs B [s] *)
    rTimer_Discrep_CondTemp_23          : REAL := 0.0; (* Discrepancy Accumulator Timer TT-103B vs C [s] *)
    rTimer_Discrep_CondTemp_31          : REAL := 0.0; (* Discrepancy Accumulator Timer TT-103C vs A [s] *)
    bSensorHealthy_CondTemp_1           : BOOL := TRUE;(* TT-103A Sensor Valid Flag *)
    bSensorHealthy_CondTemp_2           : BOOL := TRUE;(* TT-103B Sensor Valid Flag *)
    bSensorHealthy_CondTemp_3           : BOOL := TRUE;(* TT-103C Sensor Valid Flag *)
    nDegradationState_CondTemp          : INT := 3;    (* 3=Triplex, 2=Duplex, 1=Simplex, 0=Fault Trip *)
    bDiscrepancy_CondTemp_Latched       : BOOL := FALSE;

    (* === Savitzky-Golay 5-Point Smoothing Buffers (Noise Rejection) === *)
    rBuf_Baratron                       : ARRAY[1..5] OF REAL;
    rBuf_Pirani                         : ARRAY[1..5] OF REAL;
    rBuf_ProdTemp                       : ARRAY[1..5] OF REAL;
    rBuf_ShelfTemp                      : ARRAY[1..5] OF REAL;
    rBuf_CondTemp                       : ARRAY[1..5] OF REAL;
    rFiltered_Baratron_ubar             : REAL := 0.0;
    rFiltered_Pirani_ubar               : REAL := 0.0;
    rFiltered_ProdTemp_degC             : REAL := 0.0;
    rFiltered_ShelfTemp_degC            : REAL := 0.0;
    rFiltered_CondTemp_degC             : REAL := 0.0;

    (* === First-Principles Thermodynamic & Cake Transport Parameters === *)
    rBatch_Vial_Count                   : REAL := 100000.0;          (* Total Vials in Batch [count] *)
    rVial_Outer_Diameter_m              : REAL := 0.024;             (* DIN 10R Outer Diameter [m] *)
    rVial_Sublimation_Area_m2           : REAL := 0.00045239;        (* Single Vial Cross-Section [m2] *)
    rTotal_Batch_Area_m2                : REAL := 45.239;            (* Batch Total Sublimation Area [m2] *)
    rTotal_Initial_Ice_kg               : REAL := 300.0;             (* Total Batch Ice Mass [kg] *)
    rRemaining_Ice_kg                   : REAL := 300.0;             (* Remaining Un-sublimated Ice [kg] *)
    rCake_Total_Height_mm               : REAL := 12.0;              (* Total Cake Height [mm] *)
    rEnthalpy_Sublimation_Jkg           : REAL := 2.835E6;           (* Latent Heat of Sublimation [J/kg] *)
    rGas_Constant_Water_JkgK            : REAL := 461.5;             (* Water Vapor Specific Gas Constant [J/(kg*K)] *)
    rChamber_Internal_Volume_m3         : REAL := 12.5;              (* Chamber Net Free Volume [m3] *)
    rCritical_Collapse_Temp_degC        : REAL := -28.0;             (* Critical Product Collapse Threshold [deg C] *)
    rCollapse_Safety_Margin_degC        : REAL := 2.5;               (* Operational Collapse Margin [deg C] *)
    rSublimation_Front_Temp_degC        : REAL := -32.0;             (* Sublimation Interface Ice Temperature [deg C] *)
    rSat_Vapor_Pressure_ubar            : REAL := 0.0;               (* Ice Saturation Vapor Pressure [ubar] *)
    rCake_Resistance_Rp                 : REAL := 12000.0;           (* Dynamic Cake Resistance [ubar*s*m2/kg] *)
    rVial_Heat_Transfer_Kv              : REAL := 22.5;              (* Vial Heat Transfer Coeff [W/(m2*K)] *)
    rSublimation_MassFlow_kgs           : REAL := 0.0;               (* Sublimation Mass Flow [kg/s] *)
    rSublimation_MassFlow_kgh           : REAL := 0.0;               (* Sublimation Mass Flow [kg/h] *)

    (* === Sublimation End-Point & Metrology Tracking Variables === *)
    rPirani_Baratron_Ratio_Filtered     : REAL := 1.60;              (* Smoothed Pirani/Baratron Ratio *)
    rRatio_Derivative_dt                : REAL := 0.0;               (* d/dt(Ratio) Rate of Change [1/min] *)
    rRatio_Previous_Sample              : REAL := 1.60;              (* Prior Sample Ratio *)
    rTimer_Ratio_Below_Threshold        : REAL := 0.0;               (* Convergence Dwell Timer [s] *)
    rTimer_ProdTemp_Approach_Shelf      : REAL := 0.0;               (* Thermal Convergence Dwell Timer [s] *)
    bPirani_Convergence_Latched         : BOOL := FALSE;             (* End-Point Condition Met *)

    (* === Pressure Rise Test (PRT) / Manometric Temperature Measurement (MTM) === *)
    bPRT_Active                         : BOOL := FALSE;             (* PRT Sequence in Progress *)
    nPRT_State                          : INT := 0;                  (* PRT Step Index *)
    rTimer_PRT_Isolation                : REAL := 0.0;               (* Chamber Valve Isolation Timer [s] *)
    rPressure_PRT_Start_ubar            : REAL := 0.0;               (* Chamber Pressure at Isolation Start [ubar] *)
    rPressure_PRT_End_ubar              : REAL := 0.0;               (* Chamber Pressure after 30s Rise [ubar] *)
    rRiseRate_PRT_ubar_s                : REAL := 0.0;               (* Calculated Rise Rate [ubar/s] *)
    rCalculated_PRT_Ice_Temp_degC       : REAL := -50.0;             (* MTM Inferred Ice Temperature [deg C] *)

    (* === 14-Stage PackML Deterministic Finite State Machine Variables === *)
    nPackML_State                       : INT := 1;                  (* PackML TR88.00.02 State Index *)
    nPackML_SubState                    : INT := 0;                  (* Operational Sub-phase Index *)
    rState_Timer_s                      : REAL := 0.0;               (* PackML State Dwell Stopwatch [s] *)
    rRecipe_ShelfTemp_Target_degC       : REAL := 20.0;              (* Dynamic Shelf Temperature Target [deg C] *)
    rRecipe_ShelfTemp_RampRate_Cmin     : REAL := 0.50;              (* Shelf Ramp Rate [deg C / min] *)
    rRecipe_Vacuum_Target_ubar          : REAL := 100.0;             (* Target Vacuum Setpoint [ubar] *)
    rIntegrated_F0_Accumulator_s        : REAL := 0.0;               (* SIP Lethality Integration Seconds *)
    rLeakTest_Start_Pressure_ubar       : REAL := 0.0;               (* Leak Test Initial Vacuum [ubar] *)
    rLeakTest_End_Pressure_ubar         : REAL := 0.0;               (* Leak Test Final Vacuum [ubar] *)
    rLeakTest_Duration_Timer_s          : REAL := 0.0;               (* Leak Test Elapsed Time [s] *)

    (* === Slew-Rate Limiting and Physical Actuator Filter Registers === *)
    rActuator_N2_Bleed_Previous_pct     : REAL := 0.0;
    rActuator_Heater_Previous_pct       : REAL := 0.0;
    rActuator_Cooling_Previous_pct      : REAL := 0.0;
    rActuator_Condenser_Previous_pct    : REAL := 0.0;

    (* === ISA-18.2 Multi-Tier Alarms (Trip, Warning, Deadband Hysteresis) === *)
    (* Alarm 1: Chamber Vacuum Pressure Overshoot (Primary Drying) *)
    bAlarm_Pressure_HH_Trip             : BOOL := FALSE; (* Chamber Vacuum > 250 ubar Trip *)
    bAlarm_Pressure_H_Warn              : BOOL := FALSE; (* Chamber Vacuum > 180 ubar Warning *)
    bAlarm_Pressure_L_Warn              : BOOL := FALSE; (* Chamber Vacuum < 40 ubar Warning *)
    bAlarm_Pressure_LL_Trip             : BOOL := FALSE; (* Chamber Vacuum < 15 ubar Trip *)

    (* Alarm 2: Product Core Temperature Exceeds Critical Collapse Limit *)
    bAlarm_Collapse_HH_Trip             : BOOL := FALSE; (* Product Temp > -28.0 C Cake Melt Trip *)
    bAlarm_Collapse_H_Warn              : BOOL := FALSE; (* Product Temp > -30.5 C Margin Warning *)
    bAlarm_Collapse_L_Warn              : BOOL := FALSE; (* Product Temp < -48.0 C Low Warning *)
    bAlarm_Collapse_LL_Trip             : BOOL := FALSE; (* Product Temp < -55.0 C Extreme Trip *)

    (* Alarm 3: Shelf Silicone Oil Inlet Temperature *)
    bAlarm_ShelfTemp_HH_Trip            : BOOL := FALSE; (* Shelf Oil Temp > +55.0 C Trip *)
    bAlarm_ShelfTemp_H_Warn             : BOOL := FALSE; (* Shelf Oil Temp > +40.0 C Warning *)
    bAlarm_ShelfTemp_L_Warn             : BOOL := FALSE; (* Shelf Oil Temp < -50.0 C Warning *)
    bAlarm_ShelfTemp_LL_Trip            : BOOL := FALSE; (* Shelf Oil Temp < -58.0 C Trip *)

    (* Alarm 4: Ice Condenser Refrigeration Coil Temperature *)
    bAlarm_CondTemp_HH_Trip             : BOOL := FALSE; (* Condenser Temp > -55.0 C Loss of Condensing Trip *)
    bAlarm_CondTemp_H_Warn              : BOOL := FALSE; (* Condenser Temp > -65.0 C Condenser High Warning *)
    bAlarm_CondTemp_L_Warn              : BOOL := FALSE; (* Condenser Temp < -90.0 C Low Warning *)
    bAlarm_CondTemp_LL_Trip             : BOOL := FALSE; (* Condenser Temp < -95.0 C Deep Low Trip *)

    (* Alarm 5: Silicone Oil Circulation Pump Differential Pressure *)
    bAlarm_OilDP_HH_Trip                : BOOL := FALSE; (* Oil DP > 4.5 bar Filter Blockage Trip *)
    bAlarm_OilDP_H_Warn                 : BOOL := FALSE; (* Oil DP > 3.8 bar High DP Warning *)
    bAlarm_OilDP_L_Warn                 : BOOL := FALSE; (* Oil DP < 1.2 bar Low Flow Warning *)
    bAlarm_OilDP_LL_Trip                : BOOL := FALSE; (* Oil DP < 0.8 bar Cavitation Loss of Flow Trip *)

    (* Alarm 6: Vacuum Leak Rate Acceptance *)
    bAlarm_LeakRate_HH_Trip             : BOOL := FALSE; (* Leak Rate > 2.0 ubar/min Chamber Integrity Trip *)
    bAlarm_LeakRate_H_Warn              : BOOL := FALSE; (* Leak Rate > 1.0 ubar/min Leakage Warning *)

    (* Alarm 7: Hydraulic Stoppering Pressure *)
    bAlarm_Hydraulic_HH_Trip            : BOOL := FALSE; (* Hydraulic Ram > 110.0 bar Vial Crush Hazard Trip *)
    bAlarm_Hydraulic_H_Warn             : BOOL := FALSE; (* Hydraulic Ram > 95.0 bar Warning *)
    bAlarm_Hydraulic_L_Warn             : BOOL := FALSE; (* Hydraulic Ram < 65.0 bar Incomplete Stopper Warning *)
    bAlarm_Hydraulic_LL_Trip            : BOOL := FALSE; (* Hydraulic Ram < 50.0 bar Loss of Stoppering Trip *)

    (* Alarm 8: Sterile 0.22 um PTFE Vent Filter Differential Pressure *)
    bAlarm_VentFilterDP_HH_Trip         : BOOL := FALSE; (* Filter DP > 600 mbar Clog Trip *)
    bAlarm_VentFilterDP_H_Warn          : BOOL := FALSE; (* Filter DP > 450 mbar Warning *)

    (* Alarm 9: Clean Steam SIP Sterilization Temperature *)
    bAlarm_SIP_Temp_LL_Trip             : BOOL := FALSE; (* Drain Temp < 120.0 C Sterilization Invalidation Trip *)
    bAlarm_SIP_Temp_L_Warn              : BOOL := FALSE; (* Drain Temp < 121.1 C Low Sterilization Warning *)
    bAlarm_SIP_Temp_HH_Trip             : BOOL := FALSE; (* Drain Temp > 125.0 C Over-temperature Trip *)

    (* Alarm 10: Sterile Nitrogen Backfill Supply Header Pressure *)
    bAlarm_N2_Header_LL_Trip            : BOOL := FALSE; (* N2 Header < 2.2 bar Loss of Supply Trip *)
    bAlarm_N2_Header_L_Warn             : BOOL := FALSE; (* N2 Header < 3.0 bar Low Supply Warning *)
    bAlarm_N2_Header_HH_Trip            : BOOL := FALSE; (* N2 Header > 7.5 bar Overpressure Trip *)

    (* Alarm 11: 2oo3 Sensor Discrepancy Latches *)
    bAlarm_TMR_Baratron_Fault           : BOOL := FALSE; (* Baratron TMR 2oo3 Discrepancy Latch *)
    bAlarm_TMR_Pirani_Fault             : BOOL := FALSE; (* Pirani TMR 2oo3 Discrepancy Latch *)
    bAlarm_TMR_ProdTemp_Fault           : BOOL := FALSE; (* Product RTD TMR 2oo3 Discrepancy Latch *)
    bAlarm_TMR_ShelfTemp_Fault          : BOOL := FALSE; (* Shelf RTD TMR 2oo3 Discrepancy Latch *)
    bAlarm_TMR_CondTemp_Fault           : BOOL := FALSE; (* Condenser RTD TMR 2oo3 Discrepancy Latch *)

    (* Alarm 12: Emergency Stop & Inflatable Gasket Seal Safety *)
    bAlarm_EStop_Active_Trip            : BOOL := FALSE; (* Hardware E-Stop Tripped *)
    bAlarm_DoorSeal_Loss_Trip           : BOOL := FALSE; (* Inflatable Gasket Pressure Lost Under Vacuum *)

    (* Composite Trip Flag & Watchdog Stopwatch *)
    bMaster_Critical_Trip_Active        : BOOL := FALSE; (* Summary Master Safety Interlock Active *)
    rTotal_Cycle_Stopwatch_s            : REAL := 0.0;   (* Batch Run Cumulative Time [s] *)
    nLoop_Index_i                       : INT := 0;      (* General Loop Counter *)
    nLoop_Index_j                       : INT := 0;      (* General Loop Counter *)
    nLoop_Index_k                       : INT := 0;      (* General Loop Counter *)
END_VAR
"""

if __name__ == "__main__":
    s = get_header_io()
    print("Header IO length:", len(s))
