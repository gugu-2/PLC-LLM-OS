# scratch/prismatic_electrolyte_fill/part1_header_and_declarations.py
# -*- coding: utf-8 -*-
"""
Part 1: Architectural Specification Header, VAR_INPUT, VAR_OUTPUT, and VAR Internal Declarations
Target: FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
"""

def get_part1():
    header = """FUNCTION_BLOCK FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - HIGH-PRECISION INDUSTRIAL SYNTHETIC DATASET ARCHITECTURE
PERSONA: PRINCIPAL AUTOMATION FELLOW & CYBER-PHYSICAL SYSTEMS CHAIR (V7 MAX-PERSONA, 75+ YEARS DOMAIN BENCHMARK)
SECTOR: AUTOMOTIVE & ELECTRIC VEHICLE BATTERY MANUFACTURING (TIER-1 GIGAFACTORY AUTOMATION)
ASSET: HIGH-SPEED EV BATTERY PRISMATIC CELL ELECTROLYTE MULTI-STAGE VACUUM INJECTION & CENTRIFUGAL DEGASSING STATION
STANDARDS COMPLIANCE & RIGOROUS INDUSTRIAL BENCHMARKS:
  - IEC 61131-3 (Deterministic Industrial Structured Text 3rd Edition)
  - ANSI/ISA-18.2-2016 (Management of Alarm Systems for the Process Industries)
  - ISO 13849-1:2023 (Safety of Machinery - Safety-Related Parts of Control Systems, Category 4, Performance Level e)
  - IEC 61508 / IEC 62061 (Functional Safety of Electrical/Electronic/Programmable Electronic Safety-Related Systems, SIL 3)
  - SEMI S2 / NFPA 79 / UL 508A (Environmental, Electrical, and Inert Glovebox Atmosphere Enclosure Safety)
  - OMAC PackML (Packaging Machinery Language) PackTags State Machine Specification
========================================================================================================================
CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & AEROTHERMODYNAMIC DERIVATION:

1. PROCESS CONTEXT & CELL METROLOGY:
   Prismatic lithium-ion battery cells (100 Ah to 280 Ah, lithium iron phosphate LFP or high-nickel NCM chemistry)
   utilize tightly wound or z-stacked electrode assemblies encased in hermetic deep-drawn aluminum cans (typically
   height 207 mm, width 173 mm, thickness 72 mm). The jelly-roll / electrode-stack comprises micro-porous polymer
   separators (12 to 16 um thickness, porosity 40-50%) sandwiched between dense calendered cathode films (LiFePO4 or
   LiNiMnCoO2 on aluminum foil) and graphite/silicon-graphite anode films on copper foil.
   The total interstitial void volume within the dry cell core is precisely 415.0 to 485.0 mL, requiring exactly
   450.0 g (+/- 0.20 g at 3-sigma, C_pk >= 1.67) of highly corrosive, moisture-sensitive, volatile non-aqueous liquid
   electrolyte (composed of ethylene carbonate EC, dimethyl carbonate DMC, ethyl methyl carbonate EMC, 1.2 M LiPF6
   conducting salt, and functional SEI-forming additives such as vinylene carbonate VC and fluoroethylene carbonate FEC).

2. VACUUM EVACUATION & DARCY CAPILLARY FORCED WETTING HYDRODYNAMICS:
   Effective wetting of sub-micron pore structures is kinetically restricted by ambient air entrapment and high interfacial
   liquid surface tension. The station executes a multi-stage deep vacuum evacuation:
     - Stage 1 (Chamber Roughing): Multi-vane dry screw vacuum pump pulls the hermetic chamber down to P_rough = 50.0 mbar.
     - Stage 2 (Deep Evacuation): Roots blower booster stage pulls absolute pressure down to P_deep < 0.80 mbar abs.
     - Stage 3 (Vacuum Decay Rate Leak Testing): Isolated hold window evaluating dP/dt <= 0.05 mbar/min to verify cell can
       and injection nozzle seal integrity prior to introducing hazardous electrolyte.
   Electrolyte injection is performed directly under deep vacuum (P_inj ~ 1.0 mbar). Liquid penetration into the
   compacted electrode porous network obeys the Lucas-Washburn and Darcy flow equations for capillary media:
     dh_cap / dt = (r_pore * gamma_LV * cos(theta_contact)) / (4 * eta_electrolyte * h_cap) + (K_perm / (mu * phi)) * (Delta_P / L)
   To accelerate capillary imbibition, the station executes alternating positive pressure inert Nitrogen (N2) soak dwell
   pulses (P_N2 = 1800.0 mbar abs / +0.80 bar gauge) and vacuum relaxation cycles (P_soak_vac = 20.0 mbar abs).

3. IN-SITU ULTRASONIC ACOUSTIC WETTING DEGREE OBSERVER:
   Four piezo-ceramic ultrasonic immersion/contact transducers (f_us = 40.0 kHz to 100.0 kHz) are pneumatically clamped
   against the broad side faces of the prismatic cell aluminum casing. Acoustic transmission through dry porous electrode
   stacks undergoes severe acoustic impedance mismatch attenuation across gas-solid interfaces:
     Z_solid ~ 3.5e6 Rayl,  Z_gas ~ 415 Rayl,  Z_liquid ~ 1.4e6 Rayl
   As liquid electrolyte progressively displaces gaseous voids inside separator and graphite pores, the transmitted acoustic
   compression wave amplitude A_us(t) and speed of sound c_eff(t) exhibit monotonic growth:
     theta_wet(t) = ((A_actual(t) - A_dry) / (A_sat - A_dry)) * 100.0 [%]
   Continuous real-time acoustic time-of-flight (ToF) and envelope Hilbert-transform peak tracking provide an in-situ
   observer of cell internal saturation, eliminating post-process formation dry spots and lithium plating risks.

4. HIGH-SPEED CENTRIFUGAL PLANETARY DEGASSING SPIN KINEMATICS:
   Residual microscopic gas bubbles (Ar, N2, volatile DMC vapor) adhered to tortuous pore mouths impede ionic conduction.
   Following positive pressure N2 soak, the cell fixture is dynamically accelerated by a high-torque synchronous servo drive
   inside a vacuum housing to rotational speed omega_spin = 450.0 RPM (centrifugal acceleration a_c = omega^2 * r_arm ~ 25.0 g).
   Under centrifugal buoyancy force:
     F_buoyancy = (4/3) * pi * r_bubble^3 * (rho_electrolyte - rho_gas) * omega^2 * r_cell
   micro-bubbles rapidly migrate inward toward the electrolyte liquid meniscus and are expelled into the chamber vacuum
   exhaust, achieving zero internal micro-voids prior to cell port sealing.

5. AUTOMATED RUBBER BALL / SEAL PLUG SERVO INSERTION PRESS:
   Following gross weighing verification, a high-precision electric servo press drives a hardened EPDM rubber seal ball or
   stainless steel check ball into the aluminum top cover electrolyte injection port (bore diameter D_port = 3.50 mm).
   The press controller monitors continuous force-displacement trajectory:
     F_press(s) = K_elastic * s + F_friction(s)
   Verification windows enforce strict peak force bounds (150.0 N <= F_peak <= 350.0 N at stroke s_final = 6.20 mm).

6. GLOVEBOX HAZARDOUS ATMOSPHERE & INERT GAS PURGE CONTROL:
   The entire filling and degassing module is enclosed within an airtight stainless steel glovebox operating under a positive
   dry nitrogen envelope (+2.5 mbar gauge rel. to room). Continuous electrochemical zirconium oxide trace oxygen analyzers
   and capacitive thin-film polymer dew-point transmitters maintain ultra-pure inert conditions:
     [H2O] < 0.50 ppm_v,  [O2] < 1.00 ppm_v,  [Solvent VOC] < 15.0 ppm_v
   Emergency high-flow N2 purge dampers and solvent vapor exhaust carbon scrubbers activate upon detecting volatile vapor release.

7. 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE FORMULATION (Ts = 0.002 s):
   State Vector x in R^8:
     x_1 : Chamber Absolute Vacuum Pressure P_vac [mbar]
     x_2 : Dosed Electrolyte Injected Cumulative Mass m_inj [g]
     x_3 : Instantaneous Coriolis Electrolyte Mass Flow Rate dm_inj/dt [g/s]
     x_4 : Ultrasonic Acoustic In-Situ Wetting Saturation Degree theta_wet [%]
     x_5 : Cell Core Internal Jelly-Roll Temperature T_cell [deg C]
     x_6 : Nitrogen (N2) Soak Positive Pressure Envelope P_N2 [mbar abs]
     x_7 : Glovebox Volatile Solvent Vapor Concentration C_solv [ppm]
     x_8 : Centrifugal Degassing Rotor Angular Velocity omega_spin [RPM]

   Control Input Vector u in R^6:
     u_1 : Chamber Vacuum Proportional Throttle Valve Demand u_vac [%]
     u_2 : Coriolis Injection Positive Displacement Servo Pump Flow Demand u_pump [g/s]
     u_3 : Positive Nitrogen Soak Pressure Regulating Valve Demand u_N2 [%]
     u_4 : Glovebox Inert Gas Circulation & Scrubber Purge Damper Demand u_purge [%]
     u_5 : Centrifugal Degassing Spin Servo Drive Torque Setpoint u_spin [Nm]
     u_6 : Ultrasonic Transducer Piezo Excitation Pulse Power Level u_us [%]

8. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD (N = 8):
   Quadratic objective functional penalizing tracking error against dynamic recipes, actuator expenditure, and slew rates:
     J = Sum_{k=1..8} [(x_k - x_ref_k)^T * Q * (x_k - x_ref_k)]
       + Sum_{k=0..7} [(u_k - u_target_k)^T * R * (u_k - u_target_k) + (u_k - u_{k-1})^T * S * (u_k - u_{k-1})]
       + (x_8 - x_ref_8)^T * P * (x_8 - x_ref_8)
   The finite-horizon constrained quadratic program is solved in real-time using fully unrolled Projected Gradient Descent (PGD)
   with backward adjoint costate recursion (lambda_k = A^T * lambda_{k+1} + Q * e_k), control gradient calculation
   (grad_u = B^T * lambda_k + R * u + S * delta_u), and strict box/slew limit projections.
========================================================================================================================
*)
VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & MASTER PERMISSIVES ==================== *)
    b_SystemEnable                     : BOOL := FALSE;       (* Master cyber-physical supervisory enable permissive [-] *)
    b_AutoModeActive                   : BOOL := FALSE;       (* Station in automatic line cycle mode [-] *)
    b_MasterAlarmReset                 : BOOL := FALSE;       (* Operator latched process and safety alarm reset push-button [-] *)
    b_EmergencyStopDualChSafe          : BOOL := TRUE;        (* Dual-channel hardware E-stop relay circuit healthy [SIL-3/PL-e] *)
    b_SafetyEnclosureDoorsLocked       : BOOL := TRUE;        (* Glovebox & vacuum chamber safety interlock doors closed & locked [-] *)
    b_CellInfeedFixturePresent         : BOOL := FALSE;       (* Optical sensor: Prismatic battery cell pallet indexed at station [-] *)
    b_CellBarcodeScannedOk             : BOOL := FALSE;       (* 2D DataMatrix laser scanner verified cell serial identification [-] *)
    b_DryElectrolyteSupplyPressOk      : BOOL := TRUE;        (* Pressurized electrolyte day-tank blanket pressure normal (2.5 bar) [-] *)
    b_LiquidElectrolyteLevelOk         : BOOL := TRUE;        (* Continuous ultrasonic day-tank level transmitter permissive [-] *)
    b_InertNitrogenSupplyPressOk       : BOOL := TRUE;        (* High-purity N2 manifold supply pressure normal (> 6.0 bar) [-] *)
    b_InstrumentAirSupplyPressOk       : BOOL := TRUE;        (* Pneumatic valve pilot air supply header normal (> 6.2 bar) [-] *)
    b_VacuumPumpsRunningHealthy        : BOOL := TRUE;        (* Multi-stage dry screw roughing and Roots booster pumps operational [-] *)
    b_ExhaustScrubberAirflowOk         : BOOL := TRUE;        (* Hazardous organic solvent vapor exhaust scrubber differential pressure normal [-] *)
    b_ChillerRecirculationFlowOk       : BOOL := TRUE;        (* Electrolyte supply heat exchanger chilled glycol coolant flow normal [-] *)

    (* ==================== CHANNEL 1: 2oo3 TMR VACUUM CHAMBER ABSOLUTE PRESSURE SENSORS ==================== *)
    r_VacPressure_Pirani_ChA           : REAL := 1013.25;     (* Capacitance diaphragm / Pirani gauge Channel A [mbar] *)
    r_VacPressure_Pirani_ChB           : REAL := 1013.25;     (* Capacitance diaphragm / Pirani gauge Channel B [mbar] *)
    r_VacPressure_Pirani_ChC           : REAL := 1013.25;     (* Capacitance diaphragm / Pirani gauge Channel C [mbar] *)

    (* ==================== CHANNEL 2: 2oo3 TMR CORIOLIS MASS FLOW RATE TRANSMITTERS ==================== *)
    r_CoriolisMassFlow_ChA             : REAL := 0.0;         (* High-precision Coriolis mass flow meter Channel A [g/s] *)
    r_CoriolisMassFlow_ChB             : REAL := 0.0;         (* High-precision Coriolis mass flow meter Channel B [g/s] *)
    r_CoriolisMassFlow_ChC             : REAL := 0.0;         (* High-precision Coriolis mass flow meter Channel C [g/s] *)

    (* ==================== CHANNEL 3: 2oo3 TMR ULTRASONIC WETTING ACOUSTIC RECEIVER TRANSDUCERS ==================== *)
    r_UltraAcousticVoltage_ChA         : REAL := 0.050;       (* Piezoelectric acoustic receiver demodulated peak voltage Ch A [V] *)
    r_UltraAcousticVoltage_ChB         : REAL := 0.050;       (* Piezoelectric acoustic receiver demodulated peak voltage Ch B [V] *)
    r_UltraAcousticVoltage_ChC         : REAL := 0.050;       (* Piezoelectric acoustic receiver demodulated peak voltage Ch C [V] *)

    (* ==================== CHANNEL 4: 2oo3 TMR HIGH-PRECISION ELECTRONIC LOAD CELL SCALES ==================== *)
    r_ScaleWeight_ChA                  : REAL := 2150.00;     (* Analytical strain-gauge scale tare/gross weight Ch A [g] *)
    r_ScaleWeight_ChB                  : REAL := 2150.00;     (* Analytical strain-gauge scale tare/gross weight Ch B [g] *)
    r_ScaleWeight_ChC                  : REAL := 2150.00;     (* Analytical strain-gauge scale tare/gross weight Ch C [g] *)

    (* ==================== GLOVEBOX ENVIRONMENTAL & PROCESS TEMPERATURE TELEMETRY ==================== *)
    r_GloveboxOxygenContent_ppm        : REAL := 0.42;        (* Electrochemical ZrO2 trace oxygen sensor concentration [ppm] *)
    r_GloveboxDewPoint_DegC            : REAL := -65.4;       (* Capacitive thin-film trace moisture dew-point temperature [deg C] *)
    r_GloveboxSolventVapor_ppm         : REAL := 3.20;        (* Photoionization detector (PID) volatile organic solvent gas [ppm] *)
    r_GloveboxPressureDiff_mbar        : REAL := 2.50;        (* Glovebox internal differential overpressure rel. to ambient [mbar] *)
    r_ElectrolyteSupplyTemp_DegC       : REAL := 18.20;       (* Infeed electrolyte supply pipeline RTD temperature [deg C] *)
    r_CellCasingThermocouple_DegC      : REAL := 21.50;       (* Prismatic cell outer aluminum skin contact thermocouple [deg C] *)
    r_NitrogenSoakManifoldPress_bar    : REAL := 1.80;        (* High-pressure N2 soak pulsation manifold pressure [bar] *)

    (* ==================== SERVO PRESS, CENTRIFUGE & VALVE ACTUATOR ENCODER TELEMETRY ==================== *)
    r_BallSealPressActualPos_mm        : REAL := 0.0;         (* Servo press vertical ram linear optical glass scale position [mm] *)
    r_BallSealPressActualForce_N       : REAL := 0.0;         (* Servo press integrated piezoelectric load cell compression force [N] *)
    r_CentrifugeRotorActualSpeed_RPM   : REAL := 0.0;         (* Centrifugal degassing planetary rotor brushless resolver speed [RPM] *)
    r_CentrifugeVibrationRMS_mms       : REAL := 0.12;        (* Rotor bearing housing piezoelectric accelerometer RMS velocity [mm/s] *)
    r_VacuumThrottleValvePosFeedback   : REAL := 0.0;         (* Vacuum butterfly proportional throttle valve servo feedback [%] *)
    r_DosingPumpServoSpeedFeedback     : REAL := 0.0;         (* Positive displacement eccentric screw pump servo velocity [RPM] *)

    (* ==================== PROCESS RECIPE TARGET SETPOINTS & EXECUTION INTERVAL ==================== *)
    r_RecipeTargetDoseMass_g           : REAL := 450.00;      (* Net target liquid electrolyte recipe mass to be injected [g] *)
    r_RecipeDoseTolerance_g            : REAL := 0.20;        (* Maximum permissible 3-sigma dosing mass deviation window [+/- g] *)
    r_RecipeDeepVacuumTarget_mbar      : REAL := 0.80;        (* Target absolute deep vacuum prior to injection initiation [mbar] *)
    r_RecipeN2SoakPressureTarget_mbar  : REAL := 1800.00;     (* Target positive pressure N2 soak envelope [mbar abs] *)
    r_RecipeCentrifugeTargetSpeed_RPM  : REAL := 450.00;      (* Target centrifugal planetary bubble separation rotor speed [RPM] *)
    r_RecipeWettingThreshold_Pct       : REAL := 98.50;       (* Target ultrasonic acoustic wetting saturation threshold [%] *)
    r_ScanDeltaSec                     : REAL := 0.002;       (* Deterministic real-time PLC task scan execution period [s] *)
END_VAR
VAR_OUTPUT
    (* ==================== MASTER AUTOMATION & PACKML STATE REGISTERS ==================== *)
    b_StationReadyForInfeed            : BOOL := FALSE;       (* Station in Idle state ready to receive next prismatic cell pallet [-] *)
    b_CellFillingActive                : BOOL := FALSE;       (* Station actively executing vacuum injection and wetting cycle [-] *)
    b_CellFillingCycleComplete         : BOOL := FALSE;       (* Station successfully concluded dosing, soaking, degas & plug seal [-] *)
    b_CellQualityPassed_QG             : BOOL := FALSE;       (* Quality Gate passed: dosing mass and wetting within strict tolerances [-] *)
    b_CellQualityRejected_NG           : BOOL := FALSE;       (* Quality Gate failed: out-of-spec dosing mass, leak, or seal fault [-] *)
    b_StationEmergencyTripActive       : BOOL := FALSE;       (* Station tripped into safety locked state via E-stop or safety breach [-] *)
    n_PackMLStateIndex                 : INT := 1;            (* Deterministic 17-stage PackML finite state machine index [INT] *)
    n_SubSequenceStepIndex             : INT := 0;            (* Internal micro-step sequencer stage counter within active state [INT] *)

    (* ==================== ARBITRATED 2oo3 TMR SENSOR TELEMETRY ==================== *)
    r_VotedChamberPressure_mbar        : REAL := 1013.25;     (* Arbitrated 2oo3 chamber absolute vacuum pressure [mbar] *)
    r_VotedCoriolisFlowRate_gs         : REAL := 0.0;         (* Arbitrated 2oo3 electrolyte mass flow rate [g/s] *)
    r_VotedAcousticWetting_Pct         : REAL := 0.0;         (* Arbitrated 2oo3 ultrasonic acoustic in-situ wetting degree [%] *)
    r_VotedCellNetWeight_g             : REAL := 0.0;         (* Arbitrated 2oo3 scale net injected electrolyte mass [g] *)
    r_CumulativeInjectedMass_g         : REAL := 0.0;         (* Integrated mass from Coriolis flow and analytical scale fusion [g] *)
    r_VacuumDecayRate_mbar_min         : REAL := 0.0;         (* Calculated chamber and cell can vacuum decay leak rate [mbar/min] *)

    (* ==================== ACTUATOR COMMAND SETPOINTS & DRIVES ==================== *)
    r_VacuumThrottleValveCommand_Pct   : REAL := 0.0;         (* Proportional vacuum throttle control valve demand [0.0..100.0 %] *)
    r_DosingPumpSpeedCommand_gs        : REAL := 0.0;         (* Coriolis servo metering pump mass flow velocity demand [g/s] *)
    r_N2SoakValveCommand_Pct           : REAL := 0.0;         (* Proportional N2 positive pressure soak modulating valve [0.0..100.0 %] *)
    r_GloveboxPurgeBlowerCommand_Pct   : REAL := 0.0;         (* Glovebox inert gas recirculation and scrubber blower speed [0.0..100.0 %] *)
    r_CentrifugeSpeedDemand_RPM        : REAL := 0.0;         (* Planetary centrifugal degassing rotor servo speed demand [RPM] *)
    r_UltraPulsePowerCommand_Pct       : REAL := 0.0;         (* Ultrasonic piezo generator acoustic excitation power level [0.0..100.0 %] *)
    r_BallSealPressVelocityDemand_mms  : REAL := 0.0;         (* Servo press vertical ball insertion ram velocity demand [mm/s] *)
    r_BallSealPressForceLimit_N        : REAL := 350.0;       (* Servo press dynamic force clamping threshold [N] *)

    (* ==================== DIGITAL SOLENOID & VALVE DISCRETE SIGNALS ==================== *)
    b_ChamberRoughingVacuumValveOpen   : BOOL := FALSE;       (* Solenoid pilot: Chamber roughing line isolation gate valve [-] *)
    b_ChamberDeepVacuumRootsValveOpen  : BOOL := FALSE;       (* Solenoid pilot: Chamber high-vacuum Roots booster line gate valve [-] *)
    b_ChamberN2VentValveOpen           : BOOL := FALSE;       (* Solenoid pilot: Chamber N2 atmospheric backfill & vent valve [-] *)
    b_ElectrolyteInjectionNozzleExtend : BOOL := FALSE;       (* Pneumatic actuator: Electrolyte filling needle vacuum clamp extend [-] *)
    b_ElectrolyteShutoffNeedleValveOpen: BOOL := FALSE;       (* Fast piezo-pneumatic micro-droplet shutoff needle valve [-] *)
    b_N2PulsationSoakValveOpen         : BOOL := FALSE;       (* High-frequency solenoid: N2 positive pressure pulse injection [-] *)
    b_AcousticTransducersClampExtend   : BOOL := FALSE;       (* Pneumatic cylinders: Ultrasonic contact transducers press against can [-] *)
    b_BallPlugFeederColletAdvance      : BOOL := FALSE;       (* Pneumatic slide: Precision rubber seal ball feeder escapement [-] *)
    b_PalletClampDeclampCommand        : BOOL := FALSE;       (* Pneumatic toggle: Infeed cell pallet locating clamp/declamp [-] *)
    b_HazardousSolventEmergencyDumpOpen: BOOL := FALSE;       (* Safety spring-return: Glovebox emergency purge to carbon scrubber [-] *)

    (* ==================== STATISTICAL PROCESS CONTROL (SPC) 50-CELL QUALITY BUFFER ==================== *)
    r_SPC_RollingMeanDoseMass_g        : REAL := 450.00;      (* Rolling 50-cell sample arithmetic mean dosing mass [g] *)
    r_SPC_RollingStdDevDoseMass_g      : REAL := 0.050;       (* Rolling 50-cell sample standard deviation sigma [g] *)
    r_SPC_ProcessCapability_Cp         : REAL := 1.85;        (* Potential process capability index Cp = (USL - LSL) / (6 * sigma) [-] *)
    r_SPC_ProcessCapability_Cpk        : REAL := 1.78;        (* Minimum capability index Cpk = min((USL - mu)/(3s), (mu - LSL)/(3s)) [-] *)
    n_TotalCellsProcessedCount         : DINT := 0;           (* Lifetime total prismatic cells processed counter [-] *)
    n_TotalCellsRejectedCount          : DINT := 0;           (* Total cells rejected at quality gate counter [-] *)

    (* ==================== 32-BIT BIT-PACKED INDUSTRIAL DIAGNOSTIC & TELEMETRY REGISTERS ==================== *)
    dw_StationStatusWord1              : DWORD := 16#00000000; (* 32-bit packed status: ready, auto, vacuum, inject, soak, degas, seal [-] *)
    dw_StationStatusWord2              : DWORD := 16#00000000; (* 32-bit packed status: PackML state, TMR health flags, SPC tolerance [-] *)
    dw_ProcessAlarmWord1               : DWORD := 16#00000000; (* 32-bit packed ISA-18.2 process alarms: HH, H, L, LL dosing, vacuum [-] *)
    dw_ProcessAlarmWord2               : DWORD := 16#00000000; (* 32-bit packed equipment alarms: glovebox O2/H2O, chiller, centrifuge [-] *)
    dw_SafetyStatusWord                : DWORD := 16#00000000; (* 32-bit packed ISO 13849-1 Cat 4 PL-e safety interlock status words [-] *)
END_VAR
VAR
    (* ============================================================================================================ *)
    (* INTERNAL CYBER-PHYSICAL STATE-SPACE SYSTEM MATRICES (8x8 DYNAMICS, 8x6 INPUT COUPLING)                       *)
    (* ============================================================================================================ *)
    (* State Vector: x = [P_vac (mbar), m_inj (g), dm_inj (g/s), theta_wet (%), T_cell (C), P_N2 (mbar), C_solv (ppm), omega (RPM)] *)
    (* Input Vector: u = [u_vac (%), u_pump (g/s), u_N2 (%), u_purge (%), u_spin (Nm), u_us (%)]                     *)
    
    aA : ARRAY[0..7, 0..7] OF REAL; (* Discrete State Transition Matrix A (8x8) *)
    aB : ARRAY[0..7, 0..5] OF REAL; (* Control Input Coupling Matrix B (8x6) *)
    aC : ARRAY[0..7, 0..7] OF REAL; (* State Output Observation Matrix C (8x8) *)
    aD : ARRAY[0..7, 0..5] OF REAL; (* Direct Feedforward Transmission Matrix D (8x6) *)
    aL : ARRAY[0..7, 0..7] OF REAL; (* Luenberger State Observer Feedback Gain Matrix L (8x8) *)
    
    (* Current Estimated and Measured Cyber-Physical State Vectors *)
    aX_hat        : ARRAY[0..7] OF REAL; (* Current A-Posteriori Filtered State Estimates x_hat[k] *)
    aX_pred       : ARRAY[0..7] OF REAL; (* One-Step-Ahead A-Priori Predicted State Vector x_pred[k+1] *)
    aY_meas       : ARRAY[0..7] OF REAL; (* Current Sensor Measured Output Observation Vector y_meas[k] *)
    aY_est        : ARRAY[0..7] OF REAL; (* Estimated Model Output Vector y_est[k] = C * x_hat + D * u *)
    aInnovation   : ARRAY[0..7] OF REAL; (* Measurement Residual Innovation Vector y_meas - y_est *)
    
    (* Receding-Horizon Model Predictive Control (MPC) Cost Weighting Matrices *)
    aQ            : ARRAY[0..7, 0..7] OF REAL; (* State Deviation Tracking Penalty Matrix Q (8x8 Diagonal) *)
    aR            : ARRAY[0..5, 0..5] OF REAL; (* Actuator Effort Cost Matrix R (6x6 Diagonal) *)
    aS            : ARRAY[0..5, 0..5] OF REAL; (* Actuator Slew Rate Energy Penalty Matrix S (6x6 Diagonal) *)
    aP            : ARRAY[0..7, 0..7] OF REAL; (* Terminal Cost Riccati Bound Matrix P (8x8 Diagonal) *)
    
    (* MPC Horizon Prediction Trajectory Vectors (Horizon N = 8) *)
    aX_traj_0     : ARRAY[0..7] OF REAL; (* State Trajectory Step 0 (Initial Condition x[k]) *)
    aX_traj_1     : ARRAY[0..7] OF REAL; (* State Trajectory Step 1 *)
    aX_traj_2     : ARRAY[0..7] OF REAL; (* State Trajectory Step 2 *)
    aX_traj_3     : ARRAY[0..7] OF REAL; (* State Trajectory Step 3 *)
    aX_traj_4     : ARRAY[0..7] OF REAL; (* State Trajectory Step 4 *)
    aX_traj_5     : ARRAY[0..7] OF REAL; (* State Trajectory Step 5 *)
    aX_traj_6     : ARRAY[0..7] OF REAL; (* State Trajectory Step 6 *)
    aX_traj_7     : ARRAY[0..7] OF REAL; (* State Trajectory Step 7 *)
    aX_traj_8     : ARRAY[0..7] OF REAL; (* State Trajectory Step 8 (Terminal State) *)
    
    (* Reference State Target Vectors across Horizon N = 8 *)
    aX_ref_0      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 0 *)
    aX_ref_1      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 1 *)
    aX_ref_2      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 2 *)
    aX_ref_3      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 3 *)
    aX_ref_4      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 4 *)
    aX_ref_5      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 5 *)
    aX_ref_6      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 6 *)
    aX_ref_7      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 7 *)
    aX_ref_8      : ARRAY[0..7] OF REAL; (* Desired Target State Trajectory Step 8 (Terminal) *)
    
    (* Control Input Vectors across Horizon N = 8 (u_0 to u_7) *)
    aU_traj_0     : ARRAY[0..5] OF REAL; (* Active Control Vector Stage 0 (Output Command u[k]) *)
    aU_traj_1     : ARRAY[0..5] OF REAL; (* Control Vector Stage 1 *)
    aU_traj_2     : ARRAY[0..5] OF REAL; (* Control Vector Stage 2 *)
    aU_traj_3     : ARRAY[0..5] OF REAL; (* Control Vector Stage 3 *)
    aU_traj_4     : ARRAY[0..5] OF REAL; (* Control Vector Stage 4 *)
    aU_traj_5     : ARRAY[0..5] OF REAL; (* Control Vector Stage 5 *)
    aU_traj_6     : ARRAY[0..5] OF REAL; (* Control Vector Stage 6 *)
    aU_traj_7     : ARRAY[0..5] OF REAL; (* Control Vector Stage 7 *)
    
    aU_prev       : ARRAY[0..5] OF REAL; (* Control Vector Implemented at Prior Cyclic Scan u[k-1] *)
    aU_target     : ARRAY[0..5] OF REAL; (* Nominal Steady-State Target Operating Control Demands *)
    
    (* Backward Adjoint Costate Vectors lambda_k across Horizon N = 8 *)
    aLambda_0     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 0 *)
    aLambda_1     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 1 *)
    aLambda_2     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 2 *)
    aLambda_3     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 3 *)
    aLambda_4     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 4 *)
    aLambda_5     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 5 *)
    aLambda_6     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 6 *)
    aLambda_7     : ARRAY[0..7] OF REAL; (* Costate Vector Stage 7 *)
    aLambda_8     : ARRAY[0..7] OF REAL; (* Terminal Costate Vector Stage 8 = P * (x_8 - x_ref_8) *)
    
    (* Control Objective Gradient Vectors grad_J_u across Horizon N = 8 *)
    aGrad_0       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 0 *)
    aGrad_1       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 1 *)
    aGrad_2       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 2 *)
    aGrad_3       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 3 *)
    aGrad_4       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 4 *)
    aGrad_5       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 5 *)
    aGrad_6       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 6 *)
    aGrad_7       : ARRAY[0..5] OF REAL; (* Control Gradient at Horizon Step 7 *)
    
    (* Physical Actuation Boundaries & Dynamic Rate Slew Limiters *)
    aU_min        : ARRAY[0..5] OF REAL; (* Lower Box Actuation Clamping Boundaries *)
    aU_max        : ARRAY[0..5] OF REAL; (* Upper Box Actuation Clamping Boundaries *)
    aDeltaU_max   : ARRAY[0..5] OF REAL; (* Maximum Dynamic Slew Rate per 2.0 ms PLC Execution Cycle *)
    rMPC_AlphaStep: REAL := 0.0075;      (* Projected Gradient Descent Learning Rate Step Size *)
    rMPC_TotalCost: REAL := 0.0;         (* Total Evaluated Horizon Quadratic Objective Functional Value J *)
    
    (* ============================================================================================================ *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) DISCREPANCY & HEALTH MONITORING STRUCTURES                              *)
    (* ============================================================================================================ *)
    (* Triad 1: Vacuum Chamber Pirani / Capacitance Manometer Pressure Transmitters *)
    rDiff_Vac_12             : REAL := 0.0;      (* Absolute Discrepancy VAC-1 vs VAC-2 [mbar] *)
    rDiff_Vac_23             : REAL := 0.0;      (* Absolute Discrepancy VAC-2 vs VAC-3 [mbar] *)
    rDiff_Vac_31             : REAL := 0.0;      (* Absolute Discrepancy VAC-3 vs VAC-1 [mbar] *)
    rTimer_Vac_Discrep_12_ms : REAL := 0.0;      (* Persistence Integrator VAC-1 vs VAC-2 [ms] *)
    rTimer_Vac_Discrep_23_ms : REAL := 0.0;      (* Persistence Integrator VAC-2 vs VAC-3 [ms] *)
    rTimer_Vac_Discrep_31_ms : REAL := 0.0;      (* Persistence Integrator VAC-3 vs VAC-1 [ms] *)
    bVac01_Healthy           : BOOL := TRUE;     (* Vacuum Pressure Transmitter Channel 1 Health Status [-] *)
    bVac02_Healthy           : BOOL := TRUE;     (* Vacuum Pressure Transmitter Channel 2 Health Status [-] *)
    bVac03_Healthy           : BOOL := TRUE;     (* Vacuum Pressure Transmitter Channel 3 Health Status [-] *)
    bVac_DegradedDuplex      : BOOL := FALSE;    (* Vacuum Suite Operating in Degraded Duplex Mode [-] *)
    bVac_CriticalTrip        : BOOL := FALSE;    (* Vacuum Suite Total Channel Lockout Alarm [-] *)
    rVotedVacPressure_mbar   : REAL := 1013.25;  (* Arbitrated Chamber Vacuum Pressure [mbar] *)
    
    (* Triad 2: Coriolis Mass Flow Rate Transmitters *)
    rDiff_Coriolis_12        : REAL := 0.0;      (* Absolute Discrepancy COR-1 vs COR-2 [g/s] *)
    rDiff_Coriolis_23        : REAL := 0.0;      (* Absolute Discrepancy COR-2 vs COR-3 [g/s] *)
    rDiff_Coriolis_31        : REAL := 0.0;      (* Absolute Discrepancy COR-3 vs COR-1 [g/s] *)
    rTimer_Cor_Discrep_12_ms : REAL := 0.0;      (* Persistence Integrator COR-1 vs COR-2 [ms] *)
    rTimer_Cor_Discrep_23_ms : REAL := 0.0;      (* Persistence Integrator COR-2 vs COR-3 [ms] *)
    rTimer_Cor_Discrep_31_ms : REAL := 0.0;      (* Persistence Integrator COR-3 vs COR-1 [ms] *)
    bCor01_Healthy           : BOOL := TRUE;     (* Coriolis Flow Transmitter Channel 1 Health Status [-] *)
    bCor02_Healthy           : BOOL := TRUE;     (* Coriolis Flow Transmitter Channel 2 Health Status [-] *)
    bCor03_Healthy           : BOOL := TRUE;     (* Coriolis Flow Transmitter Channel 3 Health Status [-] *)
    bCor_DegradedDuplex      : BOOL := FALSE;    (* Coriolis Suite Operating in Degraded Duplex Mode [-] *)
    bCor_CriticalTrip        : BOOL := FALSE;    (* Coriolis Suite Total Channel Lockout Alarm [-] *)
    rVotedFlowRate_gs        : REAL := 0.0;      (* Arbitrated Coriolis Electrolyte Flow Rate [g/s] *)
    
    (* Triad 3: In-Situ Ultrasonic Wetting Transducers *)
    rDiff_Ultra_12           : REAL := 0.0;      (* Absolute Discrepancy US-1 vs US-2 [V] *)
    rDiff_Ultra_23           : REAL := 0.0;      (* Absolute Discrepancy US-2 vs US-3 [V] *)
    rDiff_Ultra_31           : REAL := 0.0;      (* Absolute Discrepancy US-3 vs US-1 [V] *)
    rTimer_US_Discrep_12_ms  : REAL := 0.0;      (* Persistence Integrator US-1 vs US-2 [ms] *)
    rTimer_US_Discrep_23_ms  : REAL := 0.0;      (* Persistence Integrator US-2 vs US-3 [ms] *)
    rTimer_US_Discrep_31_ms  : REAL := 0.0;      (* Persistence Integrator US-3 vs US-1 [ms] *)
    bUS01_Healthy            : BOOL := TRUE;     (* Ultrasonic Wetting Sensor Channel 1 Health Status [-] *)
    bUS02_Healthy            : BOOL := TRUE;     (* Ultrasonic Wetting Sensor Channel 2 Health Status [-] *)
    bUS03_Healthy            : BOOL := TRUE;     (* Ultrasonic Wetting Sensor Channel 3 Health Status [-] *)
    bUS_DegradedDuplex       : BOOL := FALSE;    (* Ultrasonic Suite Operating in Degraded Duplex Mode [-] *)
    bUS_CriticalTrip         : BOOL := FALSE;    (* Ultrasonic Suite Total Channel Lockout Alarm [-] *)
    rVotedAcousticVolts_V    : REAL := 0.050;    (* Arbitrated Ultrasonic Wetting Receiver Voltage [V] *)
    
    (* Triad 4: Analytical Tare / Gross Electronic Scales *)
    rDiff_Scale_12           : REAL := 0.0;      (* Absolute Discrepancy SCALE-1 vs SCALE-2 [g] *)
    rDiff_Scale_23           : REAL := 0.0;      (* Absolute Discrepancy SCALE-2 vs SCALE-3 [g] *)
    rDiff_Scale_31           : REAL := 0.0;      (* Absolute Discrepancy SCALE-3 vs SCALE-1 [g] *)
    rTimer_Scale_Discrep_12_ms: REAL := 0.0;     (* Persistence Integrator SCALE-1 vs SCALE-2 [ms] *)
    rTimer_Scale_Discrep_23_ms: REAL := 0.0;     (* Persistence Integrator SCALE-2 vs SCALE-3 [ms] *)
    rTimer_Scale_Discrep_31_ms: REAL := 0.0;     (* Persistence Integrator SCALE-3 vs SCALE-1 [ms] *)
    bScale01_Healthy         : BOOL := TRUE;     (* Load Cell Electronic Scale Channel 1 Health Status [-] *)
    bScale02_Healthy         : BOOL := TRUE;     (* Load Cell Electronic Scale Channel 2 Health Status [-] *)
    bScale03_Healthy         : BOOL := TRUE;     (* Load Cell Electronic Scale Channel 3 Health Status [-] *)
    bScale_DegradedDuplex    : BOOL := FALSE;    (* Scale Suite Operating in Degraded Duplex Mode [-] *)
    bScale_CriticalTrip      : BOOL := FALSE;    (* Scale Suite Total Channel Lockout Alarm [-] *)
    rVotedScaleWeight_g      : REAL := 2150.00;  (* Arbitrated Electronic Scale Gross Weight [g] *)
    
    (* Multi-Sensor Discrepancy Configuration Tolerances *)
    rTMR_DiscrepancyLimit_Vac   : REAL := 1.50;  (* Permissible Vacuum Chamber Sensor Deviation [mbar] *)
    rTMR_DiscrepancyLimit_Cor   : REAL := 0.40;  (* Permissible Coriolis Flow Sensor Deviation [g/s] *)
    rTMR_DiscrepancyLimit_US    : REAL := 0.080; (* Permissible Ultrasonic Receiver Voltage Deviation [V] *)
    rTMR_DiscrepancyLimit_Scale : REAL := 0.15;  (* Permissible Analytical Scale Deviation [g] *)
    rTMR_DiscrepancyTripTime_ms : REAL := 250.0; (* Sustained Persistence Discrepancy Window [ms] *)
    
    (* ============================================================================================================ *)
    (* FIRST-PRINCIPLES CYBER-PHYSICAL INTERMEDIATE VARIABLES & OBSERVERS                                           *)
    (* ============================================================================================================ *)
    rCellDryTareWeight_g        : REAL := 2150.00; (* Stored Cell Dry Casing Tare Weight prior to injection [g] *)
    rCellGrossFilledWeight_g    : REAL := 2600.00; (* Stored Cell Wet Gross Weight after injection cycle [g] *)
    rCoriolisIntegratedMass_g   : REAL := 0.0;     (* Trapezoidal Integrated Mass from Coriolis Flowmeter [g] *)
    rAcousticDryBaseline_V      : REAL := 0.045;   (* Calibrated Dry Acoustic Voltage Baseline (0% Wetting) [V] *)
    rAcousticSaturatedPeak_V    : REAL := 2.450;   (* Calibrated Fully Saturated Acoustic Peak Voltage (100% Wetting) [V] *)
    rCalculatedWettingPct       : REAL := 0.0;     (* Calculated In-Situ Wetting Saturation Percentage [%] *)
    rVacDecayInitialPress_mbar  : REAL := 0.80;    (* Chamber Pressure at Inception of Vacuum Hold Leak Test [mbar] *)
    rVacDecayElapsedSec         : REAL := 0.0;     (* Elapsed Duration of Vacuum Decay Leak Hold [s] *)
    rCalculatedDecay_mbar_min   : REAL := 0.0;     (* Extrapolated Vacuum Decay Leak Rate [mbar/min] *)
    rN2PulseCycleCount          : INT := 0;        (* Completed N2 Soak / Vacuum Pulse Alternation Counter [-] *)
    rBallSealPressPeakForce_N   : REAL := 0.0;     (* Peak Measured Compression Force during Ball Insertion [N] *)
    bBallSealForceValid         : BOOL := FALSE;   (* Flag: Press insertion force within acceptable envelope [-] *)
    
    (* ============================================================================================================ *)
    (* DETERMINISTIC PACKML FINITE STATE MACHINE (17-STAGE LIFECYCLE REPERTOIRE)                                    *)
    (* ============================================================================================================ *)
    nFSM_ActiveState            : INT := 1;        (* PackML Active Production State Index (1 to 17) [INT] *)
    nFSM_PriorState             : INT := 0;        (* Prior State Index for State Transition Tracking [INT] *)
    rFSM_StateDwellTimer_s      : REAL := 0.0;     (* Continuous Elapsed Dwell Time in Current State [s] *)
    bStateFirstScan             : BOOL := TRUE;    (* One-Shot Rising Edge Strobe on Entering New State [-] *)
    rClearingTimer_s            : REAL := 0.0;     (* Glovebox and chamber purging dwell timer [s] *)
    rStartingTimer_s            : REAL := 0.0;     (* Vacuum pump and manifold pressure stabilization dwell [s] *)
    rInfeedTareDwell_s          : REAL := 0.0;     (* Pallet indexing and dry tare scale stabilization dwell [s] *)
    rRoughingVacTimer_s         : REAL := 0.0;     (* Chamber roughing evacuation timeout integrator [s] *)
    rDeepVacTimer_s             : REAL := 0.0;     (* Deep vacuum Roots pull timeout integrator [s] *)
    rVacDecayHoldTimer_s        : REAL := 0.0;     (* Chamber leak rate isolation hold dwell [s] *)
    rDosingExecutionTimer_s     : REAL := 0.0;     (* Electrolyte injection metering execution timer [s] *)
    rN2SoakPulseTimer_s         : REAL := 0.0;     (* N2 positive pressure soak pulsation dwell [s] *)
    rUltrasonicWettingTimer_s   : REAL := 0.0;     (* Acoustic saturation verification dwell integrator [s] *)
    rCentrifugeSpinTimer_s      : REAL := 0.0;     (* Centrifugal degassing planetary spin dwell [s] *)
    rChamberVentTimer_s         : REAL := 0.0;     (* N2 atmospheric backfill chamber venting dwell [s] *)
    rBallSealPressTimer_s       : REAL := 0.0;     (* Electric servo press ball plug insertion stroke dwell [s] *)
    rOutfeedPassTimer_s         : REAL := 0.0;     (* Cell pallet release and outfeed transfer dwell [s] *)
    rAbortingSequenceTimer_s    : REAL := 0.0;     (* Emergency abort isolation and N2 blanketing dwell [s] *)
    
    (* ============================================================================================================ *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS, DEADBANDS & ESCALATION REGISTERS                                    *)
    (* ============================================================================================================ *)
    (* Dosing Mass Quality Matrix *)
    bAlarm_DoseMass_HH          : BOOL := FALSE;   (* Dosing Mass High-High Critical Overfill Trip (> +1.00 g) [-] *)
    bAlarm_DoseMass_H           : BOOL := FALSE;   (* Dosing Mass High Warning Advisory (> +0.30 g) [-] *)
    bAlarm_DoseMass_L           : BOOL := FALSE;   (* Dosing Mass Low Warning Advisory (< -0.30 g) [-] *)
    bAlarm_DoseMass_LL          : BOOL := FALSE;   (* Dosing Mass Low-Low Critical Underfill Trip (< -1.00 g) [-] *)
    rDeadband_DoseMass_g        : REAL := 0.050;   (* Dosing Mass Alarm Hysteresis Deadband [g] *)
    
    (* Vacuum Evacuation & Leak Integrity Alarms *)
    bAlarm_VacDecayLeak_HH      : BOOL := FALSE;   (* Chamber / Cell Can Vacuum Decay Rate High-High Trip (> 0.20 mbar/min) [-] *)
    bAlarm_DeepVacTimeout_HH    : BOOL := FALSE;   (* Deep Vacuum Evacuation Pull Timeout Trip (> 45.0 s to reach 0.8 mbar) [-] *)
    rDeadband_VacLeak_mbar      : REAL := 0.020;   (* Vacuum Decay Rate Hysteresis Deadband [mbar/min] *)
    
    (* In-Situ Ultrasonic Wetting Saturation Alarms *)
    bAlarm_WettingIncomplete_H  : BOOL := FALSE;   (* Acoustic Wetting Saturation Low Warning Advisory (< 95.0%) [-] *)
    bAlarm_WettingTimeout_HH    : BOOL := FALSE;   (* Acoustic Wetting Saturation Low-Low Critical Trip (< 90.0% at timeout) [-] *)
    rDeadband_Wetting_Pct       : REAL := 1.00;    (* Acoustic Wetting Saturation Hysteresis Deadband [%] *)
    
    (* Electric Servo Press Ball Plug Insertion Alarms *)
    bAlarm_BallSealForce_HH     : BOOL := FALSE;   (* Press Force High-High Critical Port Fracture Trip (> 380.0 N) [-] *)
    bAlarm_BallSealForce_LL     : BOOL := FALSE;   (* Press Force Low-Low Loose / Missing Ball Trip (< 120.0 N) [-] *)
    rDeadband_PressForce_N      : REAL := 15.0;    (* Servo Press Insertion Force Hysteresis Deadband [N] *)
    
    (* Glovebox Hazardous Atmosphere & Safety Alarms *)
    bAlarm_GloveboxO2_HH        : BOOL := FALSE;   (* Glovebox Oxygen High-High Critical Oxidation Trip (> 2.0 ppm) [-] *)
    bAlarm_GloveboxO2_H         : BOOL := FALSE;   (* Glovebox Oxygen High Warning Advisory (> 1.0 ppm) [-] *)
    bAlarm_GloveboxMoisture_HH  : BOOL := FALSE;   (* Glovebox Dew-Point High-High Moisture Ingress Trip (> -50.0 C / > 1.0 ppm) [-] *)
    bAlarm_GloveboxMoisture_H   : BOOL := FALSE;   (* Glovebox Dew-Point High Warning Advisory (> -60.0 C) [-] *)
    bAlarm_GloveboxSolvent_HH   : BOOL := FALSE;   (* Glovebox Volatile Solvent Vapor High-High Explosion Risk (> 50.0 ppm) [-] *)
    bAlarm_GloveboxSolvent_H    : BOOL := FALSE;   (* Glovebox Volatile Solvent Vapor High Advisory (> 20.0 ppm) [-] *)
    rDeadband_O2_ppm            : REAL := 0.10;    (* Glovebox Oxygen Hysteresis Deadband [ppm] *)
    rDeadband_DewPoint_C        : REAL := 2.00;    (* Glovebox Dew-Point Hysteresis Deadband [deg C] *)
    rDeadband_Solvent_ppm       : REAL := 3.00;    (* Glovebox Solvent Vapor Hysteresis Deadband [ppm] *)
    
    (* Centrifugal Degassing & Thermal Alarms *)
    bAlarm_CentrifugeVib_HH     : BOOL := FALSE;   (* Rotor Vibration RMS High-High Severe Imbalance Trip (> 1.50 mm/s) [-] *)
    bAlarm_ElectrolyteTemp_H    : BOOL := FALSE;   (* Electrolyte Supply Temperature High Warning (> 22.0 C) [-] *)
    bAlarm_ElectrolyteTemp_L    : BOOL := FALSE;   (* Electrolyte Supply Temperature Low Warning (< 15.0 C) [-] *)
    
    (* ============================================================================================================ *)
    (* ISO 13849-1 CATEGORY 4 PERFORMANCE LEVEL e SAFETY INTERLOCK REGISTERS                                         *)
    (* ============================================================================================================ *)
    bSafety_EStopHealthy_ChA    : BOOL := TRUE;    (* E-Stop Pushbutton Dual-Channel Contact A [NC] *)
    bSafety_EStopHealthy_ChB    : BOOL := TRUE;    (* E-Stop Pushbutton Dual-Channel Contact B [NC] *)
    rSafety_EStopDiscrepTimer_ms: REAL := 0.0;     (* E-Stop Cross-Channel Discrepancy Integrator [ms] *)
    bSafety_EStopLatched        : BOOL := FALSE;   (* Latched E-Stop Safety Shutdown State [-] *)
    
    bSafety_DoorInterlock_ChA   : BOOL := TRUE;    (* Glovebox Safety Enclosure Switch Contact A [NC] *)
    bSafety_DoorInterlock_ChB   : BOOL := TRUE;    (* Glovebox Safety Enclosure Switch Contact B [NC] *)
    rSafety_DoorDiscrepTimer_ms : REAL := 0.0;     (* Safety Gate Cross-Channel Discrepancy Integrator [ms] *)
    bSafety_DoorGuardUnlocked   : BOOL := FALSE;   (* Guard Lock Solenoid Release Permissive [-] *)
    
    bSafety_BurstDiscHealthy    : BOOL := TRUE;    (* Chamber Overpressure Burst Disc Rupture Sensor [NC] *)
    bSafety_ExhaustDamperTrip   : BOOL := FALSE;   (* Glovebox Emergency Scrubber Isolation Damper Actuated [-] *)
    bSafety_HardwareChainHealthy: BOOL := TRUE;    (* Master Category 4 Safety Summary Diagnostic Status [-] *)
    
    (* ============================================================================================================ *)
    (* STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-CELL QUALITY CIRCULAR BUFFER                                    *)
    (* ============================================================================================================ *)
    aSPC_DoseHistory_g          : ARRAY[0..49] OF REAL; (* Circular array buffer recording last 50 cells net dosing weights [g] *)
    nSPC_BufferPointer          : INT := 0;             (* Current circular buffer insertion write head index (0 to 49) [-] *)
    nSPC_PopulationCount        : INT := 0;             (* Active populated samples counter in rolling buffer (0 to 50) [-] *)
    rSPC_SumDoseWeights         : REAL := 0.0;          (* Arithmetic sum of active samples in rolling window [g] *)
    rSPC_SumSquaredDeviations   : REAL := 0.0;          (* Sum of squared deviations for variance calculation [g^2] *)
    rSPC_SampleVariance         : REAL := 0.0;          (* Calculated sample variance s^2 = Sum(x - mu)^2 / (N - 1) [g^2] *)
    rSPC_UpperSpecLimit_g       : REAL := 450.20;       (* Upper Specification Limit (USL) = Target + 0.20 g [g] *)
    rSPC_LowerSpecLimit_g       : REAL := 449.80;       (* Lower Specification Limit (LSL) = Target - 0.20 g [g] *)
    
    (* ============================================================================================================ *)
    (* DETERMINISTIC SYSTEM INITIALIZATION, SCRATCH REGISTERS & COMPILATION INTERMEDIATES                           *)
    (* ============================================================================================================ *)
    bSystemColdInitDone         : BOOL := FALSE;   (* Power-On Cold-Start State-Space Initialization Flag [-] *)
    iIter                       : INT := 0;        (* MPC Unrolled Projected Gradient Descent Iteration Counter [-] *)
    iStage                      : INT := 0;        (* Prediction Horizon Stage Index Traverser [-] *)
    iRow                        : INT := 0;        (* Matrix Row Traverser Index [-] *)
    iCol                        : INT := 0;        (* Matrix Column Traverser Index [-] *)
    iSPC                        : INT := 0;        (* SPC Buffer Traversal Loop Counter [-] *)
    rScratch_1                  : REAL := 0.0;     (* Scratch Computation Register 1 *)
    rScratch_2                  : REAL := 0.0;     (* Scratch Computation Register 2 *)
    rScratch_3                  : REAL := 0.0;     (* Scratch Computation Register 3 *)
    rScratch_4                  : REAL := 0.0;     (* Scratch Computation Register 4 *)
    rTrialControl               : REAL := 0.0;     (* Intermediate Bounded Trial Actuation Register *)
    rDeltaControl               : REAL := 0.0;     (* Dynamic Slew Rate Deviation Check Register *)
    rSqrtGuess                  : REAL := 0.050;   (* Newton-Raphson Iterative Square Root Estimation Register *)
END_VAR
"""
    return header

if __name__ == '__main__':
    p1 = get_part1()
    print(f"Part 1 character length: {len(p1)}")
