# -*- coding: utf-8 -*-
"""
Builder script for FB_Pharma_Lyophilization_SublimationChamberVacuum
Target character count: 80,000 to 105,000 characters
"""

import sys
import os

def build_code():
    parts = []

    # 1. Opening declaration & Cyber-Physical Specification Header
    header = """FUNCTION_BLOCK FB_Pharma_Lyophilization_SublimationChamberVacuum
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
 ====================================================================================================================
  Sector: Food, Beverage & Biopharmaceutical Processing (Sterile Injectables & Vaccine Manufacturing)
  System: Industrial Production-Scale Biopharmaceutical Freeze Dryer (Lyophilizer, 45.0 m2 Shelf Area)
  Module: Dynamic Sublimation Chamber Vacuum, Silicone Thermal Oil Cascade & Ratio End-Point Controller
  Target Controller: IEC 61131-3 Industrial Automation Platform (TwinCAT 3 / CoDeSys V3.5 / SIMATIC S7-1500)
  Compliance: ASME BPE-2019 / cGMP 21 CFR Part 11 / GAMP5 / ISA-88 Batch / PackML TR88.00.02 / ISA-18.2
  Metrology & Reliability: 2oo3 Triple Modular Redundancy (TMR) / Bumpless Degradation Architecture
 ====================================================================================================================
 
  1. CYBER-PHYSICAL PROCESS OVERVIEW & FIRST-PRINCIPLES THERMODYNAMICS:
     Lyophilization (freeze drying) of parenteral biopharmaceuticals and therapeutic proteins involves three
     consecutive physical transport phenomena governed by heat and mass transfer under vacuum:
       a) Freezing and Controlled Nucleation / Annealing: Solidification of bulk water into hexagonal ice Ih crystals
          at -45.0 [deg C], followed by thermal annealing at -15.0 [deg C] to induce Ostwald ripening and enlarge ice
          crystal grain diameter, reducing dry cake mass transfer resistance.
       b) Primary Drying (Ice Sublimation): Sublimation of crystalline ice directly to water vapor without passing
          through an intermediate liquid phase under vacuum (< 200.0 [ubar]). Heat is transferred from the circulating
          silicone thermal oil through the stainless steel hollow shelf (45.0 [m2] usable surface), the glass vial base,
          and the frozen product core via conduction, radiation, and low-pressure gas molecular conduction (Knudsen regime).
       c) Secondary Drying (Capillary & Monolayer Desorption): Removal of non-frozen bound water adsorbed to the amorphous
          matrix by diffusion and thermal desorption at elevated shelf temperatures (+25.0 to +35.0 [deg C]) under
          ultimate chamber vacuum (< 15.0 [ubar]) down to target residual moisture < 1.0 [%].
 
  2. MATHEMATICAL MODEL OF SUBLIMATION MASS & HEAT TRANSFER:
     a) Sublimation Mass Transfer Rate through Porous Cake Layer:
          dm/dt = A_batch * (P_sub(T_ice) - P_ch) / R_p(L_dry)   [kg/s]
          where:
            A_batch   = Effective total sublimation surface area = N_vials * (pi * D_vial^2 / 4) [m2]
            P_sub     = Saturation vapor pressure of ice at sublimation front [ubar]
            P_ch      = Absolute chamber total vacuum pressure [ubar]
            R_p       = Dynamic product cake mass transfer resistance [ubar * s * m2 / kg]
            L_dry     = Dry cake layer thickness [mm] = L_cake_total * (1.0 - m_ice(t) / m_ice_0)
            R_p(L_dry)= R_0 + (A_1 * L_dry) / (1.0 + A_2 * L_dry)
 
     b) Clausius-Clapeyron Saturation Vapor Pressure of Ice:
          P_sub(T_ice) = 1000.0 * 6.1115 * exp( (22.464 * T_ice) / (T_ice + 272.62) )   [ubar]
 
     c) Vial Heat Transfer Coefficient (K_v in Knudsen Regime):
          K_v(P_ch) = K_c + (K_p * P_ch) / (1.0 + alpha_kd * P_ch)   [W / (m2 * K)]
          where:
            K_c       = Direct glass-to-shelf contact conduction and thermal radiation = 10.5 [W / (m2 * K)]
            K_p       = Gas molecular conduction slope parameter = 0.185 [W / (m2 * K * ubar)]
            alpha_kd  = Knudsen accommodation factor = 0.0062 [1 / ubar]
 
     d) Interface Sublimation Energy Balance:
          Delta_H_sub * (dm/dt) = K_v * A_vial_base * (T_shelf - T_ice) - Q_loss
          where Delta_H_sub = 2.835e6 [J / kg] (enthalpy of sublimation for water ice).
 
     e) Product Cake Collapse Temperature Threshold (T_c):
          To prevent catastrophic product cake collapse, micro-collapse, eutectic meltback, or protein denaturation,
          the sublimation interface temperature T_ice MUST remain strictly below the critical collapse temperature:
          T_ice < T_collapse - Margin_Safety = -28.0 - 2.5 = -30.5 [deg C].
 
  3. DUAL-MANOMETRY METROLOGY (PIRANI VS. CAPACITANCE RATIO CONTROL):
     a) MKS Baratron Capacitance Manometer: Diaphragm mechanical deflection transducer measures absolute gas
        pressure P_baratron [ubar] independent of gas molecular weight, composition, or thermal conductivity.
     b) Thermal Conductivity Pirani Gauge: Heated platinum filament Wheatstone bridge measures thermal loss to gas.
        Water vapor (H2O) has a thermal conductivity approximately 1.60x higher than dry nitrogen (N2).
        Thus, during active primary drying when chamber atmosphere is 100% water vapor, P_pirani / P_baratron = 1.60.
     c) Sublimation End-Point Detection:
        As primary drying approaches completion and ice in the vials is exhausted, water vapor generation vanishes,
        and chamber gas composition transitions to 100% sterile nitrogen micro-bleed gas.
        The ratio R_pir_cap = P_pirani / P_baratron converges monotonically from ~1.60 down to <= 1.05.
        Simultaneously, the derivative d/dt(R_pir_cap) exhibits an inflection point, and product core RTDs
        cross the sharp sublimation offset inflection, converging toward shelf temperature T_shelf.
 
  4. 4x4 DISCRETE STATE-SPACE FORMULATION (Sampling Interval Ts = 0.20 [s]):
     Continuous-time linearized physical dynamics:
       dx/dt = A_c * x(t) + B_c * u(t)
       y(t)  = C_c * x(t) + D_c * u(t)
     Discretized via zero-order hold (ZOH) with sampling period Ts = 0.20 [s]:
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
     Optimization algorithm:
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
     the faulty channel is isolated and bumpless degradation operates: Triplex -> Duplex -> Simplex -> Safe Trip.
 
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
     Multi-tier alarm trips with 5-point hysteresis on chamber pressure, product collapse margin, oil delta-P,
     condenser high temperature, SIP cold spot, leak test threshold, and TMR discrepancy latching.
     Bit-packed words: dwStatusWord, dwPackML_StatusWord, dwAlarmWord1, dwAlarmWord2.
*)
"""
    parts.append(header)
    return "".join(parts)

if __name__ == "__main__":
    c = build_code()
    print("Header length:", len(c))
