# c:\Users\majip\Downloads\LLM REASEARCH\scratch\build_plastics_cast_film.py
# Lumina Elite Synthetic Data Architect (V7 Max-Persona)
# Domain: Plastics & Polymers Processing / 5-Layer Barrier Cast Film Line with 64-Zone Die Bolt Control
# Target: FB_Plastics_CastFilm_MultiZoneDieThermalBoltProfile

import os
import sys
import json
import uuid
import re

def get_header():
    return """FUNCTION_BLOCK FB_Plastics_CastFilm_MultiZoneDieThermalBoltProfile
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & INDUSTRIAL BENCHMARK
 ====================================================================================================================
  System: 5-Layer High-Barrier Cast Film Co-Extrusion Line with 64-Zone Thermal Expansion Die Bolt Dynamic Caliper Profile Control
  Domain: Plastics & Polymer Processing / Ultra-High Precision Packaging Film Manufacturing
  Co-Extrusion Architecture: 5-Layer Structure: Layer A (Outer Sealant mLLDPE), Layer B (Tie Resin Maleic Anhydride),
                             Layer C (EVOH High-Barrier Gas Core), Layer D (Tie Resin Maleic Anhydride), Layer E (Substrate PP/PA)
  Author: Lumina Synthetic Data Architect (V7 Max-Persona: 75+ Years Principal Automation Fellow & Cyber-Physical Chair)
  Standard: IEC 61131-3 3rd Edition / OMAC PackML Unit-Machine Integration / ISA-18.2 Alarm Management
  Safety & Metrology: 2oo3 Triple Modular Redundancy (TMR) Sensor Voting with Bumpless Degradation Architecture
 ====================================================================================================================
  MATHEMATICAL FORMULATIONS & FIRST-PRINCIPLES CYBER-PHYSICAL MODELS:

  1. 5-LAYER CO-EXTRUSION RHEOLOGY & COAT-HANGER DIE FLUID DYNAMICS:
     Non-Newtonian shear-thinning polymer melt behavior described by modified Carreau-Yasuda / Ostwald-de Waele power law:
       eta_i(gamma_dot, T_i) = eta_0,i * exp(-b_i * (T_i - T_0,i)) * [1.0 + (lambda_i * gamma_dot)^a_i]^((n_i - 1.0) / a_i)
     where:
       gamma_dot = Apparent wall shear rate in coat-hanger die lip channel [1/s]
       n_i = Power-law flow pseudoplasticity index: n_LLDPE = 0.42, n_EVOH = 0.36, n_Tie = 0.40, n_PP = 0.38 [-]
       b_i = Temperature sensitivity coefficient: b_i in [0.015 .. 0.028] [1/deg C]
     Coat-hanger die manifold flow distribution preserves uniform residence time across web width W_die = 2600.0 [mm]:
       Q_total = sum_{i=A..E} (rho_i(T_i) * V_dot_i) = W_die * integral_{-H_gap/2}^{+H_gap/2} v_z(y) dy [kg/h]
     Interfacial stability criterion: Viscosity ratio at feedblock exit interface must be bounded:
       0.75 <= eta_Core(gamma_dot_w) / eta_Tie(gamma_dot_w) <= 1.30 to suppress interfacial zigzag / wave instability.

  2. 64-ZONE THERMAL EXPANSION DIE BOLT TRANSIENT THERMO-MECHANICS:
     Each of the 64 thermal die bolts consists of a high-tensile steel shank with an embedded 150.0 [W] cartridge heater
     and coaxial cooling air purge. Active length L_bolt = 160.0 [mm], thermal expansion coefficient alpha = 12.0e-6 [1/deg C].
     Thermal dynamic balance of bolt cartridge i (i in 1..64):
       C_th * d(T_bolt,i)/dt = P_heater,i(t) - (T_bolt,i(t) - T_die_body) / R_th,conduct - h_conv * A_surf * (T_bolt,i(t) - T_ambient)
     Bolt linear thermal elongation:
       Delta_L_bolt,i = alpha * L_bolt * (T_bolt,i - T_ref) [um]
     Flexible die lip deflection model via beam-on-elastic-foundation mechanics:
       Delta_g_i = -kappa_lip * Delta_L_bolt,i + sum_{j != i} gamma_{i,j} * Delta_L_bolt,j [um]
     where:
       kappa_lip = Direct lip push compliance = 0.885 [um / um elongation]
       Increasing bolt heater power -> Bolt heats and expands -> Lip pushed inward -> Die gap narrows -> Local film thins!
       Decreasing bolt heater power -> Bolt cools and contracts -> Lip springs outward -> Die gap widens -> Local film thickens!

  3. CROSS-DIRECTION (CD) SPATIAL COUPLING & INVERTED MEXICAN-HAT RESPONSE KERNEL:
     Local deflection of the flexible die lip creates structural bending moments and Poisson contraction in adjacent zones.
     The steady-state Cross-Direction response mapping bolt heater zone i to film thickness measurement lane j:
       G(j, i) = G_0 * exp(-((j - i)^2) / (2.0 * sigma_main^2)) - G_sub * exp(-((j - i)^2) / (2.0 * sigma_sub^2))
     where:
       G_0 = Peak negative thickness attenuation gain = -0.320 [um / % power]
       sigma_main = Primary bending zone influence width = 1.35 [bolt pitch units]
       G_sub = Adjacent zone rebound gain = +0.075 [um / % power]
       sigma_sub = Rebound bending inflection width = 3.20 [bolt pitch units]

  4. MELT CURTAIN EXTENSIONAL FLOW, DRAW RESONANCE & HYDRODYNAMIC PINNING:
     Melt curtain extruded from die lip at exit velocity V_0 = Q_vol / (W_die * H_gap) [m/s].
     Chill roll master surface speed V_chill = 3.50 .. 8.50 [m/s] (210 .. 510 [m/min]).
     Melt Draw Ratio:
       D_R = V_chill / V_0 [-] (Nominal D_R = 25.0 .. 42.0)
     Melt curtain edge neck-in lateral contraction:
       Delta_W_neck = W_die * [1.0 - (1.0 / sqrt(D_R))] * exp(-xi_visc / L_air_gap) [mm]
     Hydrodynamic chill roll pinning stability:
       Pinning force F_pin = C_air * P_knife^1.85 + C_vac * Delta_P_vac [N/m]
       Prevents air entrapment between molten polymer web and mirror-finish chrome chill roll at high speed.
       Draw resonance damping criterion: Weissenberg number Wi = lambda * (V_chill - V_0) / L_air_gap <= Wi_crit (0.75).

  5. 4x4 DISCRETE STATE-SPACE CYBER-PHYSICAL MODEL:
     Continuous dynamics: dx/dt = A_c * x(t) + B_c * u(t), y(t) = C_c * x(t) + D_c * u(t)
     Discretized with ZOH at sampling interval Ts = 0.050 [s] (50.0 [ms] deterministic cycle):
       x[k+1] = A_d * x[k] + B_d * u[k]
       y[k]   = C_d * x[k] + D_d * u[k]
     State vector x = [x1, x2, x3, x4]^T:
       x1: Melt curtain edge neck-in distance deviation [mm]
       x2: Chill roll pinning air knife pressure deviation [mbar]
       x3: Central film thickness deviation [um]
       x4: Die lip average temperature deviation [deg C]
     Control vector u = [u1, u2, u3, u4]^T:
       u1: Chill roll line master speed trim command [m/s]
       u2: Pinning air knife blower VFD frequency command [Hz]
       u3: Co-extruder master melt pump / screw RPM bias [%]
       u4: Global thermal die bolt average heater power bias [%]
     Full-state Luenberger observer with innovation gain matrix L_d:
       x_hat[k+1] = A_d * x_hat[k] + B_d * u[k] + L_d * (y_meas[k] - C_d * x_hat[k])

  6. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT:
     Quadratic cost functional over prediction horizon Np = 5 and control horizon Nc = 3:
       J = sum_{j=1..Np} (x_{k+j}^T * Q * x_{k+j}) + sum_{j=0..Nc-1} (u_{k+j}^T * R * u_{k+j} + Delta_u_{k+j}^T * S * Delta_u_{k+j}) + x_{k+Np}^T * P * x_{k+Np}
     Solved via Projected Gradient Descent (PGD) with backward adjoint costate recursion:
       lambda_{k+Np} = P * x_{k+Np}
       lambda_{k+j}  = Q * x_{k+j} + A_d^T * lambda_{k+j+1}
       grad_u_{k+j}  = R * u_{k+j} + B_d^T * lambda_{k+j+1} + 2*S*(u_{k+j} - u_{k+j-1})
     Projected with thermal expansion bolt heater power slew limits:
       |Delta_u_bolt,i| <= 1.50 [%/cycle], u_min = 0.0 [%], u_max = 100.0 [%].

  7. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING:
     Three critical redundant trios:
       A) 3x Radiometric / Beta-Ray Web Scanning Gauges [um]
       B) 3x Co-Extrusion Die Inlet Melt Pressure Transducers [bar]
       C) 3x Chill Roll Surface Optical Pyrometers [deg C]
     Pairwise discrepancy monitoring (|A-B|, |B-C|, |C-A| > threshold) with 250..500 [ms] discrepancy timers.
     Bumpless degradation hierarchy: Triplex (Median) -> Duplex (Average of healthy pair) -> Simplex (Healthy channel) -> Safe Failover Trip.

  8. ISA-18.2 MULTI-TIERED ALARM HIERARCHY & 14-STAGE PACKML FSM:
     14 deterministic operational states from Die Preheating Soak to 64-Zone CD Closed-Loop Control and Turret Changeover.
     Multi-tier alarm trips (HH, H, L, LL) with deadband hysteresis on pressure, thickness, roll temperature, and heater burnout.
 ====================================================================================================================
*)
"""

def get_var_input():
    return """VAR_INPUT
    (* Master Execution & Safety Supervisory Interlocks *)
    bExecute                            : BOOL;     (* Master function block cyclic execution trigger [binary] *)
    bReset                              : BOOL;     (* Master alarm and safety latch acknowledge reset command [binary] *)
    bAutoMode                           : BOOL;     (* Automatic inline closed-loop film production mode request [binary] *)
    bEmergencyStop                      : BOOL;     (* Emergency Stop dual-channel safety relay healthy interlock [binary] *)
    bAckAlarm                           : BOOL;     (* Supervisory HMI operator alarm acknowledgment push button [binary] *)
    bPurgeRequest                       : BOOL;     (* Operator manual die lip scrape and purge cycle request [binary] *)
    bRollChangeTrigger                  : BOOL;     (* Rewinder turret automatic roll changeover indexing trigger [binary] *)

    (* Line Kinematics & Web Handling Velocity Feedback *)
    rMasterLineSpeed_mps                : REAL;     (* Co-extrusion line master reference velocity command [m/s] *)
    rChillRollEncoder_mps               : REAL;     (* Primary cast chill roll high-resolution optical encoder feedback [m/s] *)
    rSecondaryChillRoll_mps             : REAL;     (* Secondary water-cooled conditioning roll optical encoder feedback [m/s] *)
    rWinderTensionFeedback_N            : REAL;     (* Continuous cast film loadcell tension feedback at dancer roll [N] *)
    rWinderTensionSetpoint_N            : REAL;     (* Recipe web winding tension target setpoint [N] *)
    rWebEdgeGuidePos_mm                 : REAL;     (* Ultrasonic web edge alignment sensor lateral displacement [mm] *)

    (* 5-Layer Co-Extruder Adapter Melt Temperatures & Throughput Feedback *)
    rExtruderA_MeltTemp_degC            : REAL;     (* Extruder A (Skin Outer mLLDPE) adapter melt thermocouple [deg C] *)
    rExtruderB_MeltTemp_degC            : REAL;     (* Extruder B (Tie Resin 1) adapter melt thermocouple [deg C] *)
    rExtruderC_MeltTemp_degC            : REAL;     (* Extruder C (Core EVOH Barrier) adapter melt thermocouple [deg C] *)
    rExtruderD_MeltTemp_degC            : REAL;     (* Extruder D (Tie Resin 2) adapter melt thermocouple [deg C] *)
    rExtruderE_MeltTemp_degC            : REAL;     (* Extruder E (Skin Inner PP/PA) adapter melt thermocouple [deg C] *)
    rExtruderScrewSpeed_RPM             : REAL;     (* Co-extrusion master gear pump / main extruder screw speed [RPM] *)
    rMeltPumpDischargePress_bar         : REAL;     (* Precision gear pump discharge manifold melt pressure [bar] *)

    (* 2oo3 TMR Die Inlet Melt Pressure Transducers *)
    rMeltPressure_DieInlet_A_bar        : REAL;     (* Die inlet melt pressure transducer Channel A [bar] *)
    rMeltPressure_DieInlet_B_bar        : REAL;     (* Die inlet melt pressure transducer Channel B [bar] *)
    rMeltPressure_DieInlet_C_bar        : REAL;     (* Die inlet melt pressure transducer Channel C [bar] *)

    (* 2oo3 TMR Radiometric Scanning Beta-Gauge Thickness Transducers *)
    rBetaGauge_Thickness_A_um           : REAL;     (* High-speed beta transmission caliper gauge Channel A [um] *)
    rBetaGauge_Thickness_B_um           : REAL;     (* High-speed beta transmission caliper gauge Channel B [um] *)
    rBetaGauge_Thickness_C_um           : REAL;     (* High-speed beta transmission caliper gauge Channel C [um] *)
    rBetaGauge_TraversePos_mm           : REAL;     (* Beta scanner carriage linear optical encoder traverse position [mm] *)
    bBetaGauge_Online                   : BOOL;     (* Beta transmission scanner online and scanning active flag [binary] *)

    (* 2oo3 TMR Chill Roll Surface Optical Infrared Pyrometers *)
    rChillRoll_SurfaceTemp_A_degC       : REAL;     (* Chill roll mirror surface infrared pyrometer Channel A [deg C] *)
    rChillRoll_SurfaceTemp_B_degC       : REAL;     (* Chill roll mirror surface infrared pyrometer Channel B [deg C] *)
    rChillRoll_SurfaceTemp_C_degC       : REAL;     (* Chill roll mirror surface infrared pyrometer Channel C [deg C] *)

    (* Chill Roll Pinning, Vacuum Box & Cooling Auxiliary Feedback *)
    rAirKnife_Pressure_mbar             : REAL;     (* Dual-chamber pinning air knife dynamic chamber pressure [mbar] *)
    rVacuumBox_Pressure_mbar            : REAL;     (* Melt curtain under-die vacuum box stabilization differential [mbar] *)
    rDieBody_AvgTemp_degC               : REAL;     (* Die body internal zone heating thermocouples average [deg C] *)
    rChillRollCoolantFlow_lpm           : REAL;     (* Primary chill roll internal spiral cooling jacket water flow [l/min] *)
    rChillRollCoolantTempIn_degC        : REAL;     (* Primary chill roll water supply inlet temperature [deg C] *)

    (* Product Packaging Recipe Targets & Caliper Control Parameters *)
    rTargetFilmThickness_um             : REAL;     (* Nominal target total multi-layer barrier film thickness [um] *)
    rTargetFilmWidth_mm                 : REAL;     (* Finished trimmed packaging barrier film net web width [mm] *)
    rDieBoltPowerMasterBias_pct         : REAL;     (* Global nominal baseline power bias for 64 thermal expansion bolts [%] *)
    rCD_GainMultiplier                  : REAL;     (* Operator supervisory tuning gain multiplier for CD profile loop [-] *)
END_VAR
"""

def get_var_output():
    return """VAR_OUTPUT
    (* Actuator Closed-Loop Speed, Pressure & Heat Control Outputs *)
    rChillRollSpeed_Cmd_mps             : REAL;     (* Chill roll master variable frequency drive velocity setpoint [m/s] *)
    rAirKnifeBlower_Cmd_Hz              : REAL;     (* Pinning air knife high-pressure blower inverter frequency command [Hz] *)
    rVacuumBlower_Cmd_Hz                : REAL;     (* Vacuum stabilization box exhaust blower inverter frequency command [Hz] *)
    rExtruderMasterRPM_Cmd              : REAL;     (* Co-extrusion master gear pump / main extruder screw speed command [RPM] *)
    rWinderTension_Cmd_N                : REAL;     (* Rewinder center-surface dancer loadcell tension command [N] *)
    rChillRollValve_Cmd_pct             : REAL;     (* Primary chill roll cooling water modulating control valve position [%] *)

    (* Metrology & Process State Estimation Outputs *)
    rVoted_MeltPressure_bar             : REAL;     (* 2oo3 TMR voted die inlet polymer melt pressure [bar] *)
    rVoted_FilmThickness_um             : REAL;     (* 2oo3 TMR voted central barrier film caliper thickness [um] *)
    rVoted_ChillRollTemp_degC           : REAL;     (* 2oo3 TMR voted chill roll surface skin temperature [deg C] *)
    rEstimated_NeckIn_mm                : REAL;     (* State-space observer estimated melt curtain neck-in distance [mm] *)
    rEstimated_AirKnifePress_mbar       : REAL;     (* State-space observer estimated pinning air knife pressure [mbar] *)
    rEstimated_CaliperDev_um            : REAL;     (* State-space observer estimated central thickness deviation [um] *)
    rEstimated_DieLipTempDev_degC       : REAL;     (* State-space observer estimated die lip average temperature deviation [deg C] *)

    (* Cross-Direction (CD) Caliper Uniformity Metrics *)
    rProfile_2Sigma_pct                 : REAL;     (* 64-zone cross-direction thickness profile 2-sigma variation percentage [%] *)
    rMaxThicknessDev_um                 : REAL;     (* Peak-to-peak cross-direction thickness profile deviation [um] *)
    rMeltDrawRatio                      : REAL;     (* Extruded polymer melt curtain calculated draw ratio [-] *)
    rPinningStabilityIndex              : REAL;     (* Hydrodynamic chill roll air pinning adhesion stability index [0.0..1.0] *)

    (* 64-Zone Thermal Expansion Die Bolt Summary Outputs *)
    rAvgBoltPower_pct                   : REAL;     (* Mean power applied across all 64 thermal expansion die bolt heaters [%] *)
    rMaxBoltPower_pct                   : REAL;     (* Maximum heater power command among 64 thermal expansion die bolts [%] *)
    rMinBoltPower_pct                   : REAL;     (* Minimum heater power command among 64 thermal expansion die bolts [%] *)
    nActiveBoltsCount                   : INT;      (* Count of healthy thermal expansion die bolts active in closed-loop [1..64] *)

    (* Deterministic State Machine & Safety Status Registers *)
    nPackML_State                       : INT;      (* PackML deterministic production finite state machine current state [enum] *)
    dwStatusWord                        : DWORD;    (* Bit-packed operational status register [bits 0..31] *)
    dwAlarmWord1                        : DWORD;    (* Bit-packed ISA-18.2 process alarms register [bits 0..31] *)
    dwAlarmWord2                        : DWORD;    (* Bit-packed hardware diagnostic and sensor TMR alarms register [bits 0..31] *)
    bProfileInTolerance                 : BOOL;     (* 64-zone CD profile inside tight commercial tolerance band [binary] *)
    bEmergencyTripActive                : BOOL;     (* Master emergency overpressure or thermal trip latched [binary] *)
    bRollChangePermissive               : BOOL;     (* Rewinder turret automatic roll changeover permissive flag [binary] *)
END_VAR
"""

def get_var_internal():
    return """VAR
    (* Execution Cycle & System Status Flags *)
    bInitialized                        : BOOL := FALSE;    (* One-time deterministic matrix initialization latch [binary] *)
    rTs_sec                             : REAL := 0.050;    (* Discrete PLC sampling period interval [s] *)
    i                                   : INT;              (* Primary general-purpose loop index counter [-] *)
    j                                   : INT;              (* Secondary general-purpose loop index counter [-] *)
    k                                   : INT;              (* Tertiary general-purpose loop index counter [-] *)
    m                                   : INT;              (* Matrix column iterator index counter [-] *)
    n                                   : INT;              (* Horizon stage iterator index counter [-] *)

    (* 4x4 Discrete Cyber-Physical State-Space Matrices *)
    adA                                 : ARRAY[1..4, 1..4] OF REAL;    (* Discrete system transition matrix A_d [dimless] *)
    adB                                 : ARRAY[1..4, 1..4] OF REAL;    (* Discrete control input matrix B_d [phys/unit] *)
    adC                                 : ARRAY[1..4, 1..4] OF REAL;    (* Discrete measurement mapping matrix C_d [phys/unit] *)
    adD                                 : ARRAY[1..4, 1..4] OF REAL;    (* Discrete direct feedthrough matrix D_d [phys/unit] *)
    adL                                 : ARRAY[1..4, 1..4] OF REAL;    (* Luenberger full-state observer gain matrix L_d [gain] *)

    (* State, Observer & Control Vectors *)
    adX                                 : ARRAY[1..4] OF REAL;          (* State vector x = [neck_in, air_p, caliper, lip_t]^T *)
    adX_hat                             : ARRAY[1..4] OF REAL;          (* Observer state estimate vector x_hat *)
    adX_pred_step                       : ARRAY[1..4] OF REAL;          (* One-step forward state propagation vector *)
    adU                                 : ARRAY[1..4] OF REAL;          (* Control vector u = [v_chill, air_hz, extr_rpm, heat_pct]^T *)
    adU_prev                            : ARRAY[1..4] OF REAL;          (* Previous execution cycle control vector *)
    adY_meas                            : ARRAY[1..4] OF REAL;          (* Sensor measurement output vector y_meas *)
    adY_est                             : ARRAY[1..4] OF REAL;          (* Observer estimated output vector y_est *)
    adInnov                             : ARRAY[1..4] OF REAL;          (* Measurement residual innovation vector *)

    (* Receding-Horizon MPC Optimization Matrices & Trajectories (Np=5, Nc=3) *)
    adQ                                 : ARRAY[1..4, 1..4] OF REAL;    (* Quadratic state tracking error penalty matrix Q *)
    adR                                 : ARRAY[1..4, 1..4] OF REAL;    (* Quadratic control actuation effort penalty matrix R *)
    adS                                 : ARRAY[1..4, 1..4] OF REAL;    (* Quadratic control slew rate delta-u penalty matrix S *)
    adP                                 : ARRAY[1..4, 1..4] OF REAL;    (* Terminal state cost penalty matrix P *)
    adX_traj                            : ARRAY[0..5, 1..4] OF REAL;    (* Receding-horizon predicted state trajectory *)
    adU_traj                            : ARRAY[0..4, 1..4] OF REAL;    (* Receding-horizon candidate control sequence *)
    adLambda                            : ARRAY[0..5, 1..4] OF REAL;    (* Backward adjoint costate recursion vectors *)
    adGradU                             : ARRAY[0..4, 1..4] OF REAL;    (* Projected gradient descent cost gradients *)
    rMPC_Cost                           : REAL := 0.0;                  (* Evaluated MPC total scalar cost functional [-] *)
    rPGD_StepSize                       : REAL := 0.038;                (* Projected gradient descent step size alpha [-] *)

    (* 64-Zone Thermal Expansion Die Bolt Arrays *)
    arBoltPower_Cmd                     : ARRAY[1..64] OF REAL;         (* Thermal die bolt heater power commands [0.0..100.0 %] *)
    arBoltPower_Prev                    : ARRAY[1..64] OF REAL;         (* Previous execution cycle bolt power commands [%] *)
    arBoltPower_Target                  : ARRAY[1..64] OF REAL;         (* Unconstrained target heater power commands [%] *)
    arBoltTemp_Est                      : ARRAY[1..64] OF REAL;         (* Estimated bolt shank cartridge temperatures [deg C] *)
    arLaneThickness_Raw                 : ARRAY[1..64] OF REAL;         (* Raw radiometric thickness mapped to 64 zones [um] *)
    arLaneThickness_Filt                : ARRAY[1..64] OF REAL;         (* Savitzky-Golay 5-point smoothed thickness profile [um] *)
    arLaneThickness_Err                 : ARRAY[1..64] OF REAL;         (* Caliper thickness deviation error from target [um] *)
    arBoltIntegralErr                   : ARRAY[1..64] OF REAL;         (* Zone discrete error integral accumulator [um*s] *)
    arBoltResistance_Ohm                : ARRAY[1..64] OF REAL;         (* Modeled cartridge electrical resistance [Ohm] *)
    arBoltCurrent_A                     : ARRAY[1..64] OF REAL;         (* Modeled cartridge heater draw current [A] *)
    abBoltHeaterHealthy                 : ARRAY[1..64] OF BOOL;         (* Thermal bolt heater element healthy status [binary] *)
    abBoltHeaterBurnout                 : ARRAY[1..64] OF BOOL;         (* Thermal bolt heater open-circuit burnout flag [binary] *)
    arCD_DecouplingKernel               : ARRAY[-2..2] OF REAL;         (* Inverted Mexican-hat spatial CD convolution kernel *)
    arCD_InfluenceMatrix                : ARRAY[1..64, 1..5] OF REAL;   (* 64-zone band-diagonal spatial response matrix *)

    (* 2oo3 TMR Voting Structures - Radiometric Beta Thickness Gauges *)
    rBetaDiscThresh_um                  : REAL := 0.85;                 (* Beta gauge inter-channel discrepancy threshold [um] *)
    rBetaDiscTimerAB_sec                : REAL := 0.0;                  (* Pair A-B discrepancy continuous persistence timer [s] *)
    rBetaDiscTimerBC_sec                : REAL := 0.0;                  (* Pair B-C discrepancy continuous persistence timer [s] *)
    rBetaDiscTimerCA_sec                : REAL := 0.0;                  (* Pair C-A discrepancy continuous persistence timer [s] *)
    bBetaDiscrepancyAB                  : BOOL := FALSE;                (* Pair A-B discrepancy fault active flag [binary] *)
    bBetaDiscrepancyBC                  : BOOL := FALSE;                (* Pair B-C discrepancy fault active flag [binary] *)
    bBetaDiscrepancyCA                  : BOOL := FALSE;                (* Pair C-A discrepancy fault active flag [binary] *)
    bBetaChA_Healthy                    : BOOL := TRUE;                 (* Beta gauge Channel A operational health status [binary] *)
    bBetaChB_Healthy                    : BOOL := TRUE;                 (* Beta gauge Channel B operational health status [binary] *)
    bBetaChC_Healthy                    : BOOL := TRUE;                 (* Beta gauge Channel C operational health status [binary] *)
    nBetaDegradeMode                    : INT := 3;                     (* TMR voting state: 3=Triplex, 2=Duplex, 1=Simplex, 0=Fail *)

    (* 2oo3 TMR Voting Structures - Co-Extrusion Die Melt Pressure *)
    rMeltDiscThresh_bar                 : REAL := 15.0;                 (* Melt pressure inter-channel discrepancy limit [bar] *)
    rMeltDiscTimerAB_sec                : REAL := 0.0;                  (* Pair A-B melt discrepancy persistence timer [s] *)
    rMeltDiscTimerBC_sec                : REAL := 0.0;                  (* Pair B-C melt discrepancy persistence timer [s] *)
    rMeltDiscTimerCA_sec                : REAL := 0.0;                  (* Pair C-A melt discrepancy persistence timer [s] *)
    bMeltDiscrepancyAB                  : BOOL := FALSE;                (* Pair A-B melt discrepancy fault active flag [binary] *)
    bMeltDiscrepancyBC                  : BOOL := FALSE;                (* Pair B-C melt discrepancy fault active flag [binary] *)
    bMeltDiscrepancyCA                  : BOOL := FALSE;                (* Pair C-A melt discrepancy fault active flag [binary] *)
    bMeltChA_Healthy                    : BOOL := TRUE;                 (* Melt pressure Channel A operational health [binary] *)
    bMeltChB_Healthy                    : BOOL := TRUE;                 (* Melt pressure Channel B operational health [binary] *)
    bMeltChC_Healthy                    : BOOL := TRUE;                 (* Melt pressure Channel C operational health [binary] *)
    nMeltDegradeMode                    : INT := 3;                     (* TMR voting state: 3=Triplex, 2=Duplex, 1=Simplex, 0=Fail *)

    (* 2oo3 TMR Voting Structures - Chill Roll Surface Pyrometers *)
    rChillDiscThresh_degC               : REAL := 2.5;                  (* Pyrometer inter-channel discrepancy threshold [deg C] *)
    rChillDiscTimerAB_sec               : REAL := 0.0;                  (* Pair A-B pyrometer discrepancy persistence timer [s] *)
    rChillDiscTimerBC_sec               : REAL := 0.0;                  (* Pair B-C pyrometer discrepancy persistence timer [s] *)
    rChillDiscTimerCA_sec               : REAL := 0.0;                  (* Pair C-A pyrometer discrepancy persistence timer [s] *)
    bChillDiscrepancyAB                 : BOOL := FALSE;                (* Pair A-B pyrometer discrepancy fault active [binary] *)
    bChillDiscrepancyBC                 : BOOL := FALSE;                (* Pair B-C pyrometer discrepancy fault active [binary] *)
    bChillDiscrepancyCA                 : BOOL := FALSE;                (* Pair C-A pyrometer discrepancy fault active [binary] *)
    bChillChA_Healthy                   : BOOL := TRUE;                 (* Pyrometer Channel A operational health status [binary] *)
    bChillChB_Healthy                   : BOOL := TRUE;                 (* Pyrometer Channel B operational health status [binary] *)
    bChillChC_Healthy                   : BOOL := TRUE;                 (* Pyrometer Channel C operational health status [binary] *)
    nChillDegradeMode                   : INT := 3;                     (* TMR voting state: 3=Triplex, 2=Duplex, 1=Simplex, 0=Fail *)

    (* PackML Production Finite State Machine Variables *)
    nState                              : INT := 0;                     (* Current active PackML deterministic state [enum] *)
    nPreviousState                      : INT := 0;                     (* Previous PackML state for transition detection [enum] *)
    rStateDwell_sec                     : REAL := 0.0;                  (* Continuous dwell timer in current PackML state [s] *)
    rPreheatSoakTimer_sec               : REAL := 0.0;                  (* Die body thermal soaking elapsed dwell timer [s] *)
    rExtruderSyncTimer_sec              : REAL := 0.0;                  (* Co-extruder RPM speed synchronization timer [s] *)
    rCurtainDwellTimer_sec              : REAL := 0.0;                  (* Melt curtain initial drop and stabilization dwell [s] *)
    rThreadingDwellTimer_sec            : REAL := 0.0;                  (* Chill roll web threading manual assist dwell timer [s] *)
    rGaugeCalibTimer_sec                : REAL := 0.0;                  (* Beta transmission scanner air standardization timer [s] *)
    rTurretChangeTimer_sec              : REAL := 0.0;                  (* Rewinder turret automatic index and knife cut timer [s] *)
    rPurgeCycleTimer_sec                : REAL := 0.0;                  (* Manual die lip scraping and high-rate purge timer [s] *)
    bPreheatDone                        : BOOL := FALSE;                (* Die body preheating soak phase complete flag [binary] *)
    bExtrudersSynced                    : BOOL := FALSE;                (* 5-layer co-extruder speed synchronization ready [binary] *)
    bThreadingComplete                  : BOOL := FALSE;                (* Web threaded past chill roll into dancer winder [binary] *)
    bPinningEstablished                 : BOOL := FALSE;                (* Vacuum box pinning seal established on chill roll [binary] *)
    bAirKnifeActive                     : BOOL := FALSE;                (* High-velocity laminar pinning air knife running [binary] *)
    bGaugeCalibrated                    : BOOL := FALSE;                (* Beta transmission scanner calibrated and online [binary] *)
    bCD_HomingDone                      : BOOL := FALSE;                (* 64-zone CD baseline thermal profile initialized [binary] *)

    (* ISA-18.2 Process Alarm Limits & Deadband Hysteresis Registers *)
    rMeltPress_HH_Thresh                : REAL := 320.0;                (* Die inlet melt pressure High-High emergency trip [bar] *)
    rMeltPress_H_Thresh                 : REAL := 290.0;                (* Die inlet melt pressure High warning alarm [bar] *)
    rMeltPress_L_Thresh                 : REAL := 80.0;                 (* Die inlet melt pressure Low warning alarm [bar] *)
    rMeltPress_LL_Thresh                : REAL := 40.0;                 (* Die inlet melt pressure Low-Low cavitation trip [bar] *)
    rMeltPress_Deadband                 : REAL := 5.0;                  (* Die inlet melt pressure alarm deadband hysteresis [bar] *)
    bMeltPress_HH                       : BOOL := FALSE;                (* Melt pressure High-High alarm bit [binary] *)
    bMeltPress_H                        : BOOL := FALSE;                (* Melt pressure High alarm bit [binary] *)
    bMeltPress_L                        : BOOL := FALSE;                (* Melt pressure Low alarm bit [binary] *)
    bMeltPress_LL                       : BOOL := FALSE;                (* Melt pressure Low-Low alarm bit [binary] *)

    rThickDev_HH_Thresh                 : REAL := 15.0;                 (* Central thickness error High-High trip threshold [um] *)
    rThickDev_H_Thresh                  : REAL := 7.0;                  (* Central thickness error High warning threshold [um] *)
    rThickDev_L_Thresh                  : REAL := -7.0;                 (* Central thickness error Low warning threshold [um] *)
    rThickDev_LL_Thresh                 : REAL := -15.0;                (* Central thickness error Low-Low trip threshold [um] *)
    rThickDev_Deadband                  : REAL := 0.8;                  (* Thickness error alarm deadband hysteresis [um] *)
    bThickDev_HH                        : BOOL := FALSE;                (* Film thickness deviation High-High alarm bit [binary] *)
    bThickDev_H                         : BOOL := FALSE;                (* Film thickness deviation High alarm bit [binary] *)
    bThickDev_L                         : BOOL := FALSE;                (* Film thickness deviation Low alarm bit [binary] *)
    bThickDev_LL                        : BOOL := FALSE;                (* Film thickness deviation Low-Low alarm bit [binary] *)

    rChillTemp_HH_Thresh                : REAL := 45.0;                 (* Chill roll temperature High-High trip limit [deg C] *)
    rChillTemp_H_Thresh                 : REAL := 35.0;                 (* Chill roll temperature High warning limit [deg C] *)
    rChillTemp_L_Thresh                 : REAL := 15.0;                 (* Chill roll temperature Low warning limit [deg C] *)
    rChillTemp_LL_Thresh                : REAL := 10.0;                 (* Chill roll temperature Low-Low condensation trip [deg C] *)
    rChillTemp_Deadband                 : REAL := 1.0;                  (* Chill roll surface temperature deadband [deg C] *)
    bChillTemp_HH                       : BOOL := FALSE;                (* Chill roll temperature High-High alarm bit [binary] *)
    bChillTemp_H                        : BOOL := FALSE;                (* Chill roll temperature High alarm bit [binary] *)
    bChillTemp_L                        : BOOL := FALSE;                (* Chill roll temperature Low alarm bit [binary] *)
    bChillTemp_LL                       : BOOL := FALSE;                (* Chill roll temperature Low-Low alarm bit [binary] *)

    rNeckIn_HH_Thresh                   : REAL := 65.0;                 (* Melt curtain neck-in High-High wander trip limit [mm] *)
    rNeckIn_H_Thresh                    : REAL := 45.0;                 (* Melt curtain neck-in High warning limit [mm] *)
    rNeckIn_L_Thresh                    : REAL := -10.0;                (* Melt curtain neck-in Low warning limit [mm] *)
    rNeckIn_LL_Thresh                   : REAL := -20.0;                (* Melt curtain neck-in Low-Low trip limit [mm] *)
    rNeckIn_Deadband                    : REAL := 2.0;                  (* Melt curtain neck-in alarm deadband [mm] *)
    bNeckIn_HH                          : BOOL := FALSE;                (* Melt neck-in High-High alarm bit [binary] *)
    bNeckIn_H                           : BOOL := FALSE;                (* Melt neck-in High alarm bit [binary] *)
    bNeckIn_L                           : BOOL := FALSE;                (* Melt neck-in Low alarm bit [binary] *)
    bNeckIn_LL                          : BOOL := FALSE;                (* Melt neck-in Low-Low alarm bit [binary] *)

    rAirKnife_HH_Thresh                 : REAL := 125.0;                (* Pinning air knife pressure High-High limit [mbar] *)
    rAirKnife_H_Thresh                  : REAL := 95.0;                 (* Pinning air knife pressure High warning limit [mbar] *)
    rAirKnife_L_Thresh                  : REAL := 25.0;                 (* Pinning air knife pressure Low warning limit [mbar] *)
    rAirKnife_LL_Thresh                 : REAL := 12.0;                 (* Pinning air knife pressure Low-Low trip limit [mbar] *)
    rAirKnife_Deadband                  : REAL := 2.5;                  (* Pinning air knife pressure deadband [mbar] *)
    bAirKnife_HH                        : BOOL := FALSE;                (* Pinning air knife pressure High-High alarm bit [binary] *)
    bAirKnife_H                         : BOOL := FALSE;                (* Pinning air knife pressure High alarm bit [binary] *)
    bAirKnife_L                         : BOOL := FALSE;                (* Pinning air knife pressure Low alarm bit [binary] *)
    bAirKnife_LL                        : BOOL := FALSE;                (* Pinning air knife pressure Low-Low alarm bit [binary] *)
    bAnyBoltBurnoutAlarm                : BOOL := FALSE;                (* Consolidated thermal die bolt heater burnout flag [binary] *)

    (* Intermediate Working & Statistical Variables *)
    rDiffAB                             : REAL := 0.0;                  (* Pair A-B absolute difference temporary register *)
    rDiffBC                             : REAL := 0.0;                  (* Pair B-C absolute difference temporary register *)
    rDiffCA                             : REAL := 0.0;                  (* Pair C-A absolute difference temporary register *)
    rSum                                : REAL := 0.0;                  (* General summation temporary accumulator *)
    rSumSq                              : REAL := 0.0;                  (* Sum of squares temporary accumulator for variance *)
    rMean                               : REAL := 0.0;                  (* Mean value temporary evaluation register *)
    rVariance                           : REAL := 0.0;                  (* Variance evaluation temporary register *)
    rStdDev                             : REAL := 0.0;                  (* Standard deviation temporary register *)
    rMaxVal                             : REAL := 0.0;                  (* Maximum value search temporary register *)
    rMinVal                             : REAL := 0.0;                  (* Minimum value search temporary register *)
    rDeltaU                             : REAL := 0.0;                  (* Slew rate difference temporary register *)
    rMaxSlew                            : REAL := 1.50;                 (* Maximum permissible bolt power slew rate [%/cycle] *)
    rDecoupledErr                       : REAL := 0.0;                  (* Spatially convolved thickness error per zone [um] *)
    nActiveCount                        : INT := 0;                     (* Active operational bolt count temporary register *)
    rBoltThermalLag                     : REAL := 0.045;                (* Thermal bolt temperature time constant fraction *)
    rBoltThResistance                   : REAL := 0.65;                 (* Thermal resistance from cartridge to lip [deg C/%] *)
    rDrawResonanceMetric                : REAL := 0.0;                  (* Extensional melt draw resonance metric [-] *)
    rApparentShearRate                  : REAL := 0.0;                  (* Apparent wall shear rate at die exit [1/s] *)
    rViscosityCore                      : REAL := 0.0;                  (* Apparent melt viscosity of EVOH barrier core [Pa*s] *)
    rViscosityTie                       : REAL := 0.0;                  (* Apparent melt viscosity of tie resin layer [Pa*s] *)
    rViscosityRatio                     : REAL := 0.0;                  (* Interfacial viscosity ratio Core/Tie [-] *)
    rDieGap_mm                          : REAL := 0.800;                (* Nominal baseline mechanical die lip gap [mm] *)
    rDieWidth_mm                        : REAL := 2600.0;               (* Mechanical die lip total transverse width [mm] *)
    rDieExitSpeed_mps                   : REAL := 0.150;                (* Extruded polymer melt exit speed at lip [m/s] *)
    rNeckInShrinkageRatio               : REAL := 0.850;                (* Melt curtain transverse shrinkage factor [-] *)
    nTraverseLaneIndex                  : INT := 32;                    (* Gauge scanner instantaneous mapped lane [1..64] *)
END_VAR
"""

print("Internal variables block defined successfully")
