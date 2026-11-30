# header.py
def get_header():
    return """FUNCTION_BLOCK FB_Plastics_PETPreform_96CavityHotRunnerBalancing
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
 ====================================================================================================================
  System: 96-Cavity High-Speed PET Bottle Preform Injection Molding Machine with 96-Zone Hot Runner Dynamic
          Thermal Balancing, Cavity Pressure V/P Transfer Switchover, and 3-Stage Robot Take-Out Chilled Plate
  Domain: Plastics & Polymers Processing / Beverage Packaging & Preform Manufacturing
  Author: Lumina Synthetic Data Architect (V7 Max-Persona: 75+ Years Principal Automation Fellow & CPS Chair)
  Standards: IEC 61131-3 3rd Edition / OMAC PackML TR88.00.02-2022 / ISO 13849-1 (PL e, Cat 4) / ISA-18.2 Alarm Mgmt
  Metrology & Reliability: EUROMAP 67 / EUROMAP 73 / 2oo3 Triple Modular Redundancy (TMR) / Bumpless Degradation
 ====================================================================================================================

  1. FIRST-PRINCIPLES CYBER-PHYSICAL MELT RHEOLOGY & CROSS-WLF VISCOSITY MECHANICS:
     The high-speed injection of Polyethylene Terephthalate (PET, typical Intrinsic Viscosity IV = 0.76 to 0.84 [dl/g])
     into a 96-cavity tool operating at 5.5 to 7.5 [s] total cycle time demands rigorous modeling of non-Newtonian,
     shear-thinning, and pressure-dependent melt flow behavior.
     
     The steady-state shear viscosity eta(T, gamma_dot, P) is governed by the 7-parameter Cross-WLF model:
       eta(T, gamma_dot, P) = eta_0(T, P) / (1.0 + (eta_0(T, P) * gamma_dot / tau_star)^(1.0 - n))
     where the zero-shear viscosity eta_0(T, P) follows the Williams-Landel-Ferry (WLF) temperature and pressure shifts:
       eta_0(T, P) = D_1 * EXP(-A_1 * (T - T_star(P)) / (A_2 + (T - T_star(P))))
       T_star(P)   = D_2 + D_3 * P
       A_2(P)      = A_2_0 + D_3 * P
     Here:
       T          = Local melt temperature in hot runner manifold channel or nozzle tip [deg C]
       P          = Hydrostatic melt pressure [bar]
       gamma_dot  = Apparent shear rate in hot runner nozzle gate orifice [1/s]
       tau_star   = Critical shear stress at the onset of shear thinning [Pa] (~ 3.5e4 [Pa])
       n          = Power-law pseudoplastic index [dimensionless] (~ 0.28 to 0.35 for PET)
       D_1        = Zero-shear viscosity reference coefficient (~ 1.2e12 [Pa.s])
       D_2        = Glass transition reference temperature T_g at atmospheric pressure (~ 343.15 [K] / 70.0 [deg C])
       D_3        = Pressure dependence coefficient of glass transition (~ 2.8e-7 [K/Pa])
       A_1, A_2   = Universal WLF free-volume kinetic expansion parameters

     The dynamic pressure drop Delta_P across each of the 96 hot runner nozzle tips and valve gates:
       Delta_P_nozzle = (2.0 * L_orifice / R_orifice) * tau_wall
     with wall shear stress:
       tau_wall = eta(T, gamma_dot_wall, P) * gamma_dot_wall
       gamma_dot_wall = ((3.0 * n + 1.0) / (4.0 * n)) * (4.0 * Q_cavity / (PI * R_orifice^3))
     where:
       Q_cavity   = Volumetric melt flow rate per cavity [cm3/s]
       L_orifice  = Hot runner gate land length [mm] (~ 1.2 [mm])
       R_orifice  = Hot runner gate orifice radius [mm] (~ 0.85 [mm])

  2. 96-ZONE HOT RUNNER MANIFOLD THERMAL BALANCING & CROSS-COUPLING DECOUPLING:
     The hot runner tooling architecture comprises:
       - 1 Main Sprue Bushing Heater Zone (Zone 0)
       - 4 Bridge Distribution Manifold Blocks (Zones 97..100)
       - 16 Sub-Manifold Runner Blocks (Zones 101..116), each feeding 6 nozzle tips
       - 96 Individual Valve-Gate / Thermal-Gate Nozzle Tips (Zones 1..96)
     
     Due to intense heat conduction through the high-strength tool steel (AISI H13 / 1.2344, k = 28.5 [W/(m.K)]),
     neighboring nozzle tips exhibit severe thermal cross-talk. The coupled thermodynamic energy balance for Zone i is:
       C_th_i * d/dt(T_i(t)) = P_elec_i(t) - K_loss_mold * (T_i(t) - T_mold)
                              - SUM_j ( K_cond_ij * (T_i(t) - T_j(t)) )
                              - rho_melt * c_p_melt * Q_i(t) * (T_i(t) - T_manifold)
     where:
       C_th_i       = Lumped thermal capacitance of nozzle tip body [J/K] (~ 42.0 [J/K])
       P_elec_i     = Electrical Joule heating power input [W] (PWM duty cycle * 230 [V] RMS rating)
       K_loss_mold  = Parasitic conductive heat loss to water-cooled mold cavity plate [W/K] (~ 0.85 [W/K])
       K_cond_ij    = Cross-coupling conductive thermal admittance between adjacent tips [W/K] (~ 0.32 [W/K])
       rho_melt     = Molten PET density at 285 [deg C] (~ 1.18 [g/cm3] / 1180 [kg/m3])
       c_p_melt     = Specific heat capacity of molten PET (~ 2050 [J/(kg.K)])
       Q_i(t)       = Volumetric flow rate through nozzle i during injection phase [m3/s]

     Dynamic thermal balancing is achieved through feedforward decoupling control combined with gain-scheduled
     proportional-integral-derivative (PID) regulation with derivative filter and anti-windup clamping.
     A specialized moisture bake-out soft-start phase (soak at 100 [deg C] with phase-angle/PWM duty limit <= 15.0 [%])
     vaporizes hygroscopic moisture absorbed by the magnesium oxide (MgO) heater insulation before applying full line voltage.

  3. CAVITY PRESSURE SWITCH-OVER (V/P TRANSFER) CYBER-PHYSICAL DYNAMICS:
     High-speed PET preform molding transitions from volumetric filling to hydrostatic packing at 98.0 [%] cavity fill.
     The V/P transfer is triggered dynamically when 2oo3 voted mold cavity pressure hits the threshold (e.g. 380.0 [bar]).
     Failure to switch within 2 to 5 [ms] induces mold flash (if late) or preform short-shot / knit-line weakness (if early).
     Upon switchover, the closed-loop hydraulic control transfers bumplessly from injection piston velocity regulation
     to hydraulic head packing pressure regulation:
       P_hydr_hold(t) = P_pack_target * EXP(-t / tau_hold_decay) + P_hold_steady

  4. 3-STAGE ROBOT COOLING PLATE (EOAT) THERMODYNAMIC HEAT REMOVAL:
     Preforms with thick wall sections (2.8 to 4.2 [mm]) cannot fully cool inside the mold without inflating cycle times.
     A 3-Stage End-Of-Arm-Tooling (EOAT) take-out robot cooling plate carries 3 * 96 = 288 calibrated water-cooled sleeves.
     Preforms reside in the calibration sleeves for three consecutive molding cycles:
       - Stage 1 (Cycle N): Vacuum suction retention, intense external skin quenching from 285 [deg C] to 125 [deg C].
       - Stage 2 (Cycle N+1): Core-to-skin thermal equalization and water-jacket cooling down to 88 [deg C].
       - Stage 3 (Cycle N+2): Final sub-Tg stabilization below 65 [deg C], followed by positive pressure blow-off ejection.
     
     The 1D radial transient heat conduction in cylindrical preform coordinates:
       rho * c_p * dT/dt = (1 / r) * d/dr (k * r * dT/dr)
     with boundary conditions:
       - Outside skin (r = R_out): -k * dT/dr = h_contact * (T_skin - T_water_tube)
       - Inside bore (r = R_in):   -k * dT/dr = h_air * (T_bore - T_ambient)

  5. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:
     - 3 Piezoelectric Cavity Pressure Transducers in representative cavities (Cavity #01, #48, #96) [bar]
     - 3 Piezoresistive Hydraulic Injection Cylinder Head Pressure Transducers [bar]
     - 3 Mold Clamp Toggle Strain Sensors (0..5000 [kN])
     Pairwise discrepancy timers detect drifting or open-circuit sensors. Bumpless degradation transitions:
       Triplex (3 Healthy -> Median Vote)
       Duplex  (1 Failed -> Average Vote of 2 Healthy)
       Simplex (2 Failed -> Single Surviving Sensor with High-Priority Alarm)
       Safe Trip (3 Failed -> Immediate Mold Protection Safe Stop)
 ====================================================================================================================
*)
"""
