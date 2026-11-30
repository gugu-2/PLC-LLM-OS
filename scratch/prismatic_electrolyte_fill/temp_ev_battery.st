FUNCTION_BLOCK FB_Automotive_EV_Battery_PrismaticElectrolyte_VacuumDegas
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


(*
========================================================================================================================
PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
========================================================================================================================
Rigorous fault-tolerant arbitration across 4 critical cyber-physical instrumentation triads:
  1. Triad 1: Chamber Absolute Vacuum Pressure Sensors (Pirani / Capacitance Diaphragm Manometers)
  2. Triad 2: Coriolis Mass Flow Rate Transmitters (High-Speed Oscillating U-Tube Pickups)
  3. Triad 3: In-Situ Ultrasonic Wetting Acoustic Transducers (Broadband Compression Wave Receivers)
  4. Triad 4: Analytical Tare / Gross Electronic Scales (Hermetic Stainless Shear-Beam Load Cells)

Architectural Voting Logic:
  - Full pairwise absolute discrepancy evaluation (|Ch1 - Ch2|, |Ch2 - Ch3|, |Ch3 - Ch1|)
  - Continuous persistence discrepancy integration with deterministic scan step (Delta_t = r_ScanDeltaSec * 1000.0 [ms])
  - Out-of-bounds physical range gating with transducer open/short circuit diagnostics
  - Triplex Mode: True median selection (S_median = S1 + S2 + S3 - MIN(S1, S2, S3) - MAX(S1, S2, S3))
  - Duplex Mode: Bumpless transition to arithmetic mean of healthy pair upon isolated channel divergence
  - Simplex Mode: Failsafe fallback to solitary surviving sensor with operator advisory alarm
  - Fail-Safe Lockout: Total sensor triad failure latching emergency stop and nitrogen chamber flood
========================================================================================================================
*)

(* ==================================================================================================================== *)
(* 1.1 TRIAD 1: 2oo3 TMR ARBITRATION - VACUUM CHAMBER ABSOLUTE PRESSURE TRANSMITTERS                                  *)
(* ==================================================================================================================== *)
(* Sensor Range Verification: Pirani / Capacitance Manometer Operational Span [0.0001 mbar to 1200.0 mbar] *)
IF r_VacPressure_Pirani_ChA < 0.0001 OR r_VacPressure_Pirani_ChA > 1200.0 THEN
    bVac01_Healthy := FALSE;
END_IF;

IF r_VacPressure_Pirani_ChB < 0.0001 OR r_VacPressure_Pirani_ChB > 1200.0 THEN
    bVac02_Healthy := FALSE;
END_IF;

IF r_VacPressure_Pirani_ChC < 0.0001 OR r_VacPressure_Pirani_ChC > 1200.0 THEN
    bVac03_Healthy := FALSE;
END_IF;

(* Pairwise Absolute Discrepancy Calculations *)
rDiff_Vac_12 := ABS(r_VacPressure_Pirani_ChA - r_VacPressure_Pirani_ChB);
rDiff_Vac_23 := ABS(r_VacPressure_Pirani_ChB - r_VacPressure_Pirani_ChC);
rDiff_Vac_31 := ABS(r_VacPressure_Pirani_ChC - r_VacPressure_Pirani_ChA);

(* Discrepancy Persistence Integration: Pair 1-2 *)
IF rDiff_Vac_12 > rTMR_DiscrepancyLimit_Vac THEN
    rTimer_Vac_Discrep_12_ms := rTimer_Vac_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Vac_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        (* Identify rogue channel via cross-comparison against Channel C *)
        IF rDiff_Vac_31 < rTMR_DiscrepancyLimit_Vac THEN
            bVac02_Healthy := FALSE; (* Ch2 differs from both Ch1 and Ch3 *)
        ELSIF rDiff_Vac_23 < rTMR_DiscrepancyLimit_Vac THEN
            bVac01_Healthy := FALSE; (* Ch1 differs from both Ch2 and Ch3 *)
        ELSE
            bVac01_Healthy := FALSE;
            bVac02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Vac_Discrep_12_ms > 0.0 THEN
        rTimer_Vac_Discrep_12_ms := rTimer_Vac_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Vac_Discrep_12_ms < 0.0 THEN
            rTimer_Vac_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Discrepancy Persistence Integration: Pair 2-3 *)
IF rDiff_Vac_23 > rTMR_DiscrepancyLimit_Vac THEN
    rTimer_Vac_Discrep_23_ms := rTimer_Vac_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Vac_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Vac_12 < rTMR_DiscrepancyLimit_Vac THEN
            bVac03_Healthy := FALSE; (* Ch3 differs from both Ch1 and Ch2 *)
        ELSIF rDiff_Vac_31 < rTMR_DiscrepancyLimit_Vac THEN
            bVac02_Healthy := FALSE; (* Ch2 differs from both Ch1 and Ch3 *)
        ELSE
            bVac02_Healthy := FALSE;
            bVac03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Vac_Discrep_23_ms > 0.0 THEN
        rTimer_Vac_Discrep_23_ms := rTimer_Vac_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Vac_Discrep_23_ms < 0.0 THEN
            rTimer_Vac_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Discrepancy Persistence Integration: Pair 3-1 *)
IF rDiff_Vac_31 > rTMR_DiscrepancyLimit_Vac THEN
    rTimer_Vac_Discrep_31_ms := rTimer_Vac_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Vac_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Vac_23 < rTMR_DiscrepancyLimit_Vac THEN
            bVac01_Healthy := FALSE; (* Ch1 differs from both Ch2 and Ch3 *)
        ELSIF rDiff_Vac_12 < rTMR_DiscrepancyLimit_Vac THEN
            bVac03_Healthy := FALSE; (* Ch3 differs from both Ch1 and Ch2 *)
        ELSE
            bVac03_Healthy := FALSE;
            bVac01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Vac_Discrep_31_ms > 0.0 THEN
        rTimer_Vac_Discrep_31_ms := rTimer_Vac_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Vac_Discrep_31_ms < 0.0 THEN
            rTimer_Vac_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Dynamic Mode Arbitration & Median Selection: Vacuum Suite *)
IF bVac01_Healthy AND bVac02_Healthy AND bVac03_Healthy THEN
    (* Triplex Mode: True Median Value Execution *)
    bVac_DegradedDuplex := FALSE;
    bVac_CriticalTrip := FALSE;
    IF (r_VacPressure_Pirani_ChA >= r_VacPressure_Pirani_ChB AND r_VacPressure_Pirani_ChA <= r_VacPressure_Pirani_ChC) OR
       (r_VacPressure_Pirani_ChA <= r_VacPressure_Pirani_ChB AND r_VacPressure_Pirani_ChA >= r_VacPressure_Pirani_ChC) THEN
        rVotedVacPressure_mbar := r_VacPressure_Pirani_ChA;
    ELSIF (r_VacPressure_Pirani_ChB >= r_VacPressure_Pirani_ChA AND r_VacPressure_Pirani_ChB <= r_VacPressure_Pirani_ChC) OR
          (r_VacPressure_Pirani_ChB <= r_VacPressure_Pirani_ChA AND r_VacPressure_Pirani_ChB >= r_VacPressure_Pirani_ChC) THEN
        rVotedVacPressure_mbar := r_VacPressure_Pirani_ChB;
    ELSE
        rVotedVacPressure_mbar := r_VacPressure_Pirani_ChC;
    END_IF;
ELSIF bVac01_Healthy AND bVac02_Healthy THEN
    (* Duplex Mode: Channels 1 and 2 Healthy *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := 0.50 * (r_VacPressure_Pirani_ChA + r_VacPressure_Pirani_ChB);
ELSIF bVac02_Healthy AND bVac03_Healthy THEN
    (* Duplex Mode: Channels 2 and 3 Healthy *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := 0.50 * (r_VacPressure_Pirani_ChB + r_VacPressure_Pirani_ChC);
ELSIF bVac03_Healthy AND bVac01_Healthy THEN
    (* Duplex Mode: Channels 3 and 1 Healthy *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := 0.50 * (r_VacPressure_Pirani_ChC + r_VacPressure_Pirani_ChA);
ELSIF bVac01_Healthy THEN
    (* Simplex Mode: Solitary Channel 1 *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := r_VacPressure_Pirani_ChA;
ELSIF bVac02_Healthy THEN
    (* Simplex Mode: Solitary Channel 2 *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := r_VacPressure_Pirani_ChB;
ELSIF bVac03_Healthy THEN
    (* Simplex Mode: Solitary Channel 3 *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := FALSE;
    rVotedVacPressure_mbar := r_VacPressure_Pirani_ChC;
ELSE
    (* Total Suite Failure: Lockout and Hold Last Valid *)
    bVac_DegradedDuplex := TRUE;
    bVac_CriticalTrip := TRUE;
END_IF;

r_VotedChamberPressure_mbar := rVotedVacPressure_mbar;

(* ==================================================================================================================== *)
(* 1.2 TRIAD 2: 2oo3 TMR ARBITRATION - CORIOLIS MASS FLOW RATE TRANSMITTERS                                            *)
(* ==================================================================================================================== *)
(* Range Verification: Coriolis Operational Span [-1.0 g/s to 150.0 g/s] *)
IF r_CoriolisMassFlow_ChA < -1.0 OR r_CoriolisMassFlow_ChA > 150.0 THEN
    bCor01_Healthy := FALSE;
END_IF;

IF r_CoriolisMassFlow_ChB < -1.0 OR r_CoriolisMassFlow_ChB > 150.0 THEN
    bCor02_Healthy := FALSE;
END_IF;

IF r_CoriolisMassFlow_ChC < -1.0 OR r_CoriolisMassFlow_ChC > 150.0 THEN
    bCor03_Healthy := FALSE;
END_IF;

(* Pairwise Flow Discrepancy Calculations *)
rDiff_Coriolis_12 := ABS(r_CoriolisMassFlow_ChA - r_CoriolisMassFlow_ChB);
rDiff_Coriolis_23 := ABS(r_CoriolisMassFlow_ChB - r_CoriolisMassFlow_ChC);
rDiff_Coriolis_31 := ABS(r_CoriolisMassFlow_ChC - r_CoriolisMassFlow_ChA);

(* Persistence Integration: Pair 1-2 *)
IF rDiff_Coriolis_12 > rTMR_DiscrepancyLimit_Cor THEN
    rTimer_Cor_Discrep_12_ms := rTimer_Cor_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Cor_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Coriolis_31 < rTMR_DiscrepancyLimit_Cor THEN
            bCor02_Healthy := FALSE;
        ELSIF rDiff_Coriolis_23 < rTMR_DiscrepancyLimit_Cor THEN
            bCor01_Healthy := FALSE;
        ELSE
            bCor01_Healthy := FALSE;
            bCor02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Cor_Discrep_12_ms > 0.0 THEN
        rTimer_Cor_Discrep_12_ms := rTimer_Cor_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Cor_Discrep_12_ms < 0.0 THEN
            rTimer_Cor_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 2-3 *)
IF rDiff_Coriolis_23 > rTMR_DiscrepancyLimit_Cor THEN
    rTimer_Cor_Discrep_23_ms := rTimer_Cor_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Cor_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Coriolis_12 < rTMR_DiscrepancyLimit_Cor THEN
            bCor03_Healthy := FALSE;
        ELSIF rDiff_Coriolis_31 < rTMR_DiscrepancyLimit_Cor THEN
            bCor02_Healthy := FALSE;
        ELSE
            bCor02_Healthy := FALSE;
            bCor03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Cor_Discrep_23_ms > 0.0 THEN
        rTimer_Cor_Discrep_23_ms := rTimer_Cor_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Cor_Discrep_23_ms < 0.0 THEN
            rTimer_Cor_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 3-1 *)
IF rDiff_Coriolis_31 > rTMR_DiscrepancyLimit_Cor THEN
    rTimer_Cor_Discrep_31_ms := rTimer_Cor_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Cor_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Coriolis_23 < rTMR_DiscrepancyLimit_Cor THEN
            bCor01_Healthy := FALSE;
        ELSIF rDiff_Coriolis_12 < rTMR_DiscrepancyLimit_Cor THEN
            bCor03_Healthy := FALSE;
        ELSE
            bCor03_Healthy := FALSE;
            bCor01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Cor_Discrep_31_ms > 0.0 THEN
        rTimer_Cor_Discrep_31_ms := rTimer_Cor_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Cor_Discrep_31_ms < 0.0 THEN
            rTimer_Cor_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Coriolis Suite Arbitration *)
IF bCor01_Healthy AND bCor02_Healthy AND bCor03_Healthy THEN
    bCor_DegradedDuplex := FALSE;
    bCor_CriticalTrip := FALSE;
    IF (r_CoriolisMassFlow_ChA >= r_CoriolisMassFlow_ChB AND r_CoriolisMassFlow_ChA <= r_CoriolisMassFlow_ChC) OR
       (r_CoriolisMassFlow_ChA <= r_CoriolisMassFlow_ChB AND r_CoriolisMassFlow_ChA >= r_CoriolisMassFlow_ChC) THEN
        rVotedFlowRate_gs := r_CoriolisMassFlow_ChA;
    ELSIF (r_CoriolisMassFlow_ChB >= r_CoriolisMassFlow_ChA AND r_CoriolisMassFlow_ChB <= r_CoriolisMassFlow_ChC) OR
          (r_CoriolisMassFlow_ChB <= r_CoriolisMassFlow_ChA AND r_CoriolisMassFlow_ChB >= r_CoriolisMassFlow_ChC) THEN
        rVotedFlowRate_gs := r_CoriolisMassFlow_ChB;
    ELSE
        rVotedFlowRate_gs := r_CoriolisMassFlow_ChC;
    END_IF;
ELSIF bCor01_Healthy AND bCor02_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := 0.50 * (r_CoriolisMassFlow_ChA + r_CoriolisMassFlow_ChB);
ELSIF bCor02_Healthy AND bCor03_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := 0.50 * (r_CoriolisMassFlow_ChB + r_CoriolisMassFlow_ChC);
ELSIF bCor03_Healthy AND bCor01_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := 0.50 * (r_CoriolisMassFlow_ChC + r_CoriolisMassFlow_ChA);
ELSIF bCor01_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := r_CoriolisMassFlow_ChA;
ELSIF bCor02_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := r_CoriolisMassFlow_ChB;
ELSIF bCor03_Healthy THEN
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := FALSE;
    rVotedFlowRate_gs := r_CoriolisMassFlow_ChC;
ELSE
    bCor_DegradedDuplex := TRUE;
    bCor_CriticalTrip := TRUE;
END_IF;

r_VotedCoriolisFlowRate_gs := rVotedFlowRate_gs;

(* ==================================================================================================================== *)
(* 1.3 TRIAD 3: 2oo3 TMR ARBITRATION - IN-SITU ULTRASONIC WETTING TRANSDUCERS                                           *)
(* ==================================================================================================================== *)
(* Range Verification: Transducer Receiver Signal Span [0.001 V to 5.000 V] *)
IF r_UltraAcousticVoltage_ChA < 0.001 OR r_UltraAcousticVoltage_ChA > 5.000 THEN
    bUS01_Healthy := FALSE;
END_IF;

IF r_UltraAcousticVoltage_ChB < 0.001 OR r_UltraAcousticVoltage_ChB > 5.000 THEN
    bUS02_Healthy := FALSE;
END_IF;

IF r_UltraAcousticVoltage_ChC < 0.001 OR r_UltraAcousticVoltage_ChC > 5.000 THEN
    bUS03_Healthy := FALSE;
END_IF;

(* Ultrasonic Pairwise Voltage Discrepancy Calculations *)
rDiff_Ultra_12 := ABS(r_UltraAcousticVoltage_ChA - r_UltraAcousticVoltage_ChB);
rDiff_Ultra_23 := ABS(r_UltraAcousticVoltage_ChB - r_UltraAcousticVoltage_ChC);
rDiff_Ultra_31 := ABS(r_UltraAcousticVoltage_ChC - r_UltraAcousticVoltage_ChA);

(* Persistence Integration: Pair 1-2 *)
IF rDiff_Ultra_12 > rTMR_DiscrepancyLimit_US THEN
    rTimer_US_Discrep_12_ms := rTimer_US_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_US_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Ultra_31 < rTMR_DiscrepancyLimit_US THEN
            bUS02_Healthy := FALSE;
        ELSIF rDiff_Ultra_23 < rTMR_DiscrepancyLimit_US THEN
            bUS01_Healthy := FALSE;
        ELSE
            bUS01_Healthy := FALSE;
            bUS02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_US_Discrep_12_ms > 0.0 THEN
        rTimer_US_Discrep_12_ms := rTimer_US_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_US_Discrep_12_ms < 0.0 THEN
            rTimer_US_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 2-3 *)
IF rDiff_Ultra_23 > rTMR_DiscrepancyLimit_US THEN
    rTimer_US_Discrep_23_ms := rTimer_US_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_US_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Ultra_12 < rTMR_DiscrepancyLimit_US THEN
            bUS03_Healthy := FALSE;
        ELSIF rDiff_Ultra_31 < rTMR_DiscrepancyLimit_US THEN
            bUS02_Healthy := FALSE;
        ELSE
            bUS02_Healthy := FALSE;
            bUS03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_US_Discrep_23_ms > 0.0 THEN
        rTimer_US_Discrep_23_ms := rTimer_US_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_US_Discrep_23_ms < 0.0 THEN
            rTimer_US_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 3-1 *)
IF rDiff_Ultra_31 > rTMR_DiscrepancyLimit_US THEN
    rTimer_US_Discrep_31_ms := rTimer_US_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_US_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Ultra_23 < rTMR_DiscrepancyLimit_US THEN
            bUS01_Healthy := FALSE;
        ELSIF rDiff_Ultra_12 < rTMR_DiscrepancyLimit_US THEN
            bUS03_Healthy := FALSE;
        ELSE
            bUS03_Healthy := FALSE;
            bUS01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_US_Discrep_31_ms > 0.0 THEN
        rTimer_US_Discrep_31_ms := rTimer_US_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_US_Discrep_31_ms < 0.0 THEN
            rTimer_US_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Ultrasonic Suite Arbitration *)
IF bUS01_Healthy AND bUS02_Healthy AND bUS03_Healthy THEN
    bUS_DegradedDuplex := FALSE;
    bUS_CriticalTrip := FALSE;
    IF (r_UltraAcousticVoltage_ChA >= r_UltraAcousticVoltage_ChB AND r_UltraAcousticVoltage_ChA <= r_UltraAcousticVoltage_ChC) OR
       (r_UltraAcousticVoltage_ChA <= r_UltraAcousticVoltage_ChB AND r_UltraAcousticVoltage_ChA >= r_UltraAcousticVoltage_ChC) THEN
        rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChA;
    ELSIF (r_UltraAcousticVoltage_ChB >= r_UltraAcousticVoltage_ChA AND r_UltraAcousticVoltage_ChB <= r_UltraAcousticVoltage_ChC) OR
          (r_UltraAcousticVoltage_ChB <= r_UltraAcousticVoltage_ChA AND r_UltraAcousticVoltage_ChB >= r_UltraAcousticVoltage_ChC) THEN
        rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChB;
    ELSE
        rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChC;
    END_IF;
ELSIF bUS01_Healthy AND bUS02_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := 0.50 * (r_UltraAcousticVoltage_ChA + r_UltraAcousticVoltage_ChB);
ELSIF bUS02_Healthy AND bUS03_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := 0.50 * (r_UltraAcousticVoltage_ChB + r_UltraAcousticVoltage_ChC);
ELSIF bUS03_Healthy AND bUS01_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := 0.50 * (r_UltraAcousticVoltage_ChC + r_UltraAcousticVoltage_ChA);
ELSIF bUS01_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChA;
ELSIF bUS02_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChB;
ELSIF bUS03_Healthy THEN
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := FALSE;
    rVotedAcousticVolts_V := r_UltraAcousticVoltage_ChC;
ELSE
    bUS_DegradedDuplex := TRUE;
    bUS_CriticalTrip := TRUE;
END_IF;

(* Convert Voted Acoustic Voltage to Physical Wetting Saturation Percentage [%] *)
IF rAcousticSaturatedPeak_V > rAcousticDryBaseline_V THEN
    rCalculatedWettingPct := ((rVotedAcousticVolts_V - rAcousticDryBaseline_V) / (rAcousticSaturatedPeak_V - rAcousticDryBaseline_V)) * 100.0;
    IF rCalculatedWettingPct < 0.0 THEN
        rCalculatedWettingPct := 0.0;
    ELSIF rCalculatedWettingPct > 100.0 THEN
        rCalculatedWettingPct := 100.0;
    END_IF;
ELSE
    rCalculatedWettingPct := 0.0;
END_IF;

r_VotedAcousticWetting_Pct := rCalculatedWettingPct;

(* ==================================================================================================================== *)
(* 1.4 TRIAD 4: 2oo3 TMR ARBITRATION - ANALYTICAL TARE / GROSS ELECTRONIC SCALES                                       *)
(* ==================================================================================================================== *)
(* Range Verification: Scale Measurement Span [500.0 g to 5000.0 g] *)
IF r_ScaleWeight_ChA < 500.0 OR r_ScaleWeight_ChA > 5000.0 THEN
    bScale01_Healthy := FALSE;
END_IF;

IF r_ScaleWeight_ChB < 500.0 OR r_ScaleWeight_ChB > 5000.0 THEN
    bScale02_Healthy := FALSE;
END_IF;

IF r_ScaleWeight_ChC < 500.0 OR r_ScaleWeight_ChC > 5000.0 THEN
    bScale03_Healthy := FALSE;
END_IF;

(* Scale Pairwise Weight Discrepancy Calculations *)
rDiff_Scale_12 := ABS(r_ScaleWeight_ChA - r_ScaleWeight_ChB);
rDiff_Scale_23 := ABS(r_ScaleWeight_ChB - r_ScaleWeight_ChC);
rDiff_Scale_31 := ABS(r_ScaleWeight_ChC - r_ScaleWeight_ChA);

(* Persistence Integration: Pair 1-2 *)
IF rDiff_Scale_12 > rTMR_DiscrepancyLimit_Scale THEN
    rTimer_Scale_Discrep_12_ms := rTimer_Scale_Discrep_12_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Scale_Discrep_12_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Scale_31 < rTMR_DiscrepancyLimit_Scale THEN
            bScale02_Healthy := FALSE;
        ELSIF rDiff_Scale_23 < rTMR_DiscrepancyLimit_Scale THEN
            bScale01_Healthy := FALSE;
        ELSE
            bScale01_Healthy := FALSE;
            bScale02_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Scale_Discrep_12_ms > 0.0 THEN
        rTimer_Scale_Discrep_12_ms := rTimer_Scale_Discrep_12_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Scale_Discrep_12_ms < 0.0 THEN
            rTimer_Scale_Discrep_12_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 2-3 *)
IF rDiff_Scale_23 > rTMR_DiscrepancyLimit_Scale THEN
    rTimer_Scale_Discrep_23_ms := rTimer_Scale_Discrep_23_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Scale_Discrep_23_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Scale_12 < rTMR_DiscrepancyLimit_Scale THEN
            bScale03_Healthy := FALSE;
        ELSIF rDiff_Scale_31 < rTMR_DiscrepancyLimit_Scale THEN
            bScale02_Healthy := FALSE;
        ELSE
            bScale02_Healthy := FALSE;
            bScale03_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Scale_Discrep_23_ms > 0.0 THEN
        rTimer_Scale_Discrep_23_ms := rTimer_Scale_Discrep_23_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Scale_Discrep_23_ms < 0.0 THEN
            rTimer_Scale_Discrep_23_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Persistence Integration: Pair 3-1 *)
IF rDiff_Scale_31 > rTMR_DiscrepancyLimit_Scale THEN
    rTimer_Scale_Discrep_31_ms := rTimer_Scale_Discrep_31_ms + (r_ScanDeltaSec * 1000.0);
    IF rTimer_Scale_Discrep_31_ms >= rTMR_DiscrepancyTripTime_ms THEN
        IF rDiff_Scale_23 < rTMR_DiscrepancyLimit_Scale THEN
            bScale01_Healthy := FALSE;
        ELSIF rDiff_Scale_12 < rTMR_DiscrepancyLimit_Scale THEN
            bScale03_Healthy := FALSE;
        ELSE
            bScale03_Healthy := FALSE;
            bScale01_Healthy := FALSE;
        END_IF;
    END_IF;
ELSE
    IF rTimer_Scale_Discrep_31_ms > 0.0 THEN
        rTimer_Scale_Discrep_31_ms := rTimer_Scale_Discrep_31_ms - (r_ScanDeltaSec * 2000.0);
        IF rTimer_Scale_Discrep_31_ms < 0.0 THEN
            rTimer_Scale_Discrep_31_ms := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Electronic Scale Suite Arbitration *)
IF bScale01_Healthy AND bScale02_Healthy AND bScale03_Healthy THEN
    bScale_DegradedDuplex := FALSE;
    bScale_CriticalTrip := FALSE;
    IF (r_ScaleWeight_ChA >= r_ScaleWeight_ChB AND r_ScaleWeight_ChA <= r_ScaleWeight_ChC) OR
       (r_ScaleWeight_ChA <= r_ScaleWeight_ChB AND r_ScaleWeight_ChA >= r_ScaleWeight_ChC) THEN
        rVotedScaleWeight_g := r_ScaleWeight_ChA;
    ELSIF (r_ScaleWeight_ChB >= r_ScaleWeight_ChA AND r_ScaleWeight_ChB <= r_ScaleWeight_ChC) OR
          (r_ScaleWeight_ChB <= r_ScaleWeight_ChA AND r_ScaleWeight_ChB >= r_ScaleWeight_ChC) THEN
        rVotedScaleWeight_g := r_ScaleWeight_ChB;
    ELSE
        rVotedScaleWeight_g := r_ScaleWeight_ChC;
    END_IF;
ELSIF bScale01_Healthy AND bScale02_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := 0.50 * (r_ScaleWeight_ChA + r_ScaleWeight_ChB);
ELSIF bScale02_Healthy AND bScale03_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := 0.50 * (r_ScaleWeight_ChB + r_ScaleWeight_ChC);
ELSIF bScale03_Healthy AND bScale01_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := 0.50 * (r_ScaleWeight_ChC + r_ScaleWeight_ChA);
ELSIF bScale01_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := r_ScaleWeight_ChA;
ELSIF bScale02_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := r_ScaleWeight_ChB;
ELSIF bScale03_Healthy THEN
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := FALSE;
    rVotedScaleWeight_g := r_ScaleWeight_ChC;
ELSE
    bScale_DegradedDuplex := TRUE;
    bScale_CriticalTrip := TRUE;
END_IF;

(* Compute Net Injected Electrolyte Mass from Scale Telemetry *)
IF rVotedScaleWeight_g > rCellDryTareWeight_g THEN
    r_VotedCellNetWeight_g := rVotedScaleWeight_g - rCellDryTareWeight_g;
ELSE
    r_VotedCellNetWeight_g := 0.0;
END_IF;


(*
========================================================================================================================
PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k])
========================================================================================================================
Cyber-Physical State Vector (8-Dimensional Discrete Space, Ts = 0.002 s):
  x_0 : P_vac       - Chamber Absolute Vacuum Pressure [mbar]
  x_1 : m_inj       - Cumulative Dosed Electrolyte Mass [g]
  x_2 : dm_inj      - Coriolis Instantaneous Mass Flow Rate [g/s]
  x_3 : theta_wet   - In-Situ Ultrasonic Acoustic Wetting Saturation Degree [%]
  x_4 : T_cell      - Prismatic Cell Internal Jelly-Roll Core Temperature [deg C]
  x_5 : P_N2        - Inert Nitrogen Positive Soak Pressure Envelope [mbar abs]
  x_6 : C_solv      - Glovebox Volatile Solvent Vapor Concentration (DMC/EMC) [ppm]
  x_7 : omega_spin  - Centrifugal Planetary Degassing Rotor Angular Velocity [RPM]

Control Input Vector (6-Dimensional Actuation Space):
  u_0 : u_vac       - Vacuum Throttle Valve Demand [0.0 to 100.0 %]
  u_1 : u_pump      - Coriolis Dosing Metering Pump Velocity Setpoint [0.0 to 50.0 g/s]
  u_2 : u_N2        - Positive Pressure Nitrogen Regulating Valve Demand [0.0 to 100.0 %]
  u_3 : u_purge     - Glovebox Recirculation & Exhaust Scrubber Purge Blower [0.0 to 100.0 %]
  u_4 : u_spin      - Centrifuge Rotor Servo Motor Electromagnetic Torque [0.0 to 25.0 Nm]
  u_5 : u_us        - Ultrasonic Transducer Piezo Excitation Pulse Power Level [0.0 to 100.0 %]

State-Space Dynamics:
  - Cold Initialization of Discrete System Matrices A (8x8), B (8x6), C (8x8), D (8x6), and Luenberger Gain L (8x8)
  - Explicit A-Priori State Propagation: x_pred = A * x_hat + B * u
  - Explicit Output Measurement Prediction: y_est = C * x_pred + D * u
  - Innovation Residual Calculation: innov = y_meas - y_est
  - A-Posteriori Luenberger Filter Innovation Correction: x_hat = x_pred + L * innov
  - First-Principles Auxiliary Hydromechanical & Knudsen Conductance Equations
========================================================================================================================
*)

(* ==================================================================================================== *)
(* 2.1 COLD-START STATE-SPACE PARAMETER MATRIX INITIALIZATION                                           *)
(* ==================================================================================================== *)
IF NOT bSystemColdInitDone THEN
    (* Discrete State Transition Matrix A (8x8) Coefficients - Ts = 0.002 s *)
    aA[0, 0] := 0.98520;
    aA[0, 1] := 0.00000;
    aA[0, 2] := 0.00000;
    aA[0, 3] := 0.00000;
    aA[0, 4] := 0.00015;
    aA[0, 5] := 0.00125;
    aA[0, 6] := 0.00045;
    aA[0, 7] := 0.00000;
    aA[1, 0] := 0.00000;
    aA[1, 1] := 1.00000;
    aA[1, 2] := 0.00200;
    aA[1, 3] := 0.00000;
    aA[1, 4] := 0.00000;
    aA[1, 5] := 0.00000;
    aA[1, 6] := 0.00000;
    aA[1, 7] := 0.00000;
    aA[2, 0] := 0.00000;
    aA[2, 1] := 0.00000;
    aA[2, 2] := 0.94180;
    aA[2, 3] := 0.00000;
    aA[2, 4] := -0.00025;
    aA[2, 5] := 0.00010;
    aA[2, 6] := 0.00000;
    aA[2, 7] := 0.00000;
    aA[3, 0] := 0.00035;
    aA[3, 1] := 0.00085;
    aA[3, 2] := 0.00042;
    aA[3, 3] := 0.99120;
    aA[3, 4] := 0.00120;
    aA[3, 5] := 0.00045;
    aA[3, 6] := 0.00000;
    aA[3, 7] := 0.00065;
    aA[4, 0] := 0.00005;
    aA[4, 1] := 0.00000;
    aA[4, 2] := 0.00420;
    aA[4, 3] := 0.00000;
    aA[4, 4] := 0.99820;
    aA[4, 5] := 0.00012;
    aA[4, 6] := 0.00000;
    aA[4, 7] := 0.00015;
    aA[5, 0] := 0.00080;
    aA[5, 1] := 0.00000;
    aA[5, 2] := 0.00000;
    aA[5, 3] := 0.00000;
    aA[5, 4] := 0.00008;
    aA[5, 5] := 0.98250;
    aA[5, 6] := 0.00000;
    aA[5, 7] := 0.00000;
    aA[6, 0] := 0.00025;
    aA[6, 1] := 0.00000;
    aA[6, 2] := 0.00850;
    aA[6, 3] := 0.00000;
    aA[6, 4] := 0.00035;
    aA[6, 5] := 0.00000;
    aA[6, 6] := 0.96540;
    aA[6, 7] := 0.00000;
    aA[7, 0] := 0.00000;
    aA[7, 1] := 0.00000;
    aA[7, 2] := 0.00000;
    aA[7, 3] := 0.00000;
    aA[7, 4] := 0.00000;
    aA[7, 5] := 0.00000;
    aA[7, 6] := 0.00000;
    aA[7, 7] := 0.99500;

    (* Control Input Coupling Matrix B (8x6) Coefficients *)
    aB[0, 0] := -0.45200;
    aB[0, 1] := 0.00000;
    aB[0, 2] := 0.00000;
    aB[0, 3] := 0.00000;
    aB[0, 4] := 0.00000;
    aB[0, 5] := 0.00000;
    aB[1, 0] := 0.00000;
    aB[1, 1] := 0.00200;
    aB[1, 2] := 0.00000;
    aB[1, 3] := 0.00000;
    aB[1, 4] := 0.00000;
    aB[1, 5] := 0.00000;
    aB[2, 0] := 0.00000;
    aB[2, 1] := 0.85250;
    aB[2, 2] := 0.00000;
    aB[2, 3] := 0.00000;
    aB[2, 4] := 0.00000;
    aB[2, 5] := 0.00000;
    aB[3, 0] := 0.00000;
    aB[3, 1] := 0.00150;
    aB[3, 2] := 0.00420;
    aB[3, 3] := 0.00000;
    aB[3, 4] := 0.00085;
    aB[3, 5] := 0.01520;
    aB[4, 0] := 0.00000;
    aB[4, 1] := 0.00280;
    aB[4, 2] := 0.00000;
    aB[4, 3] := -0.00250;
    aB[4, 4] := 0.00045;
    aB[4, 5] := 0.00180;
    aB[5, 0] := 0.00000;
    aB[5, 1] := 0.00000;
    aB[5, 2] := 0.65400;
    aB[5, 3] := 0.00000;
    aB[5, 4] := 0.00000;
    aB[5, 5] := 0.00000;
    aB[6, 0] := 0.00000;
    aB[6, 1] := 0.00520;
    aB[6, 2] := 0.00000;
    aB[6, 3] := -0.08500;
    aB[6, 4] := 0.00000;
    aB[6, 5] := 0.00000;
    aB[7, 0] := 0.00000;
    aB[7, 1] := 0.00000;
    aB[7, 2] := 0.00000;
    aB[7, 3] := 0.00000;
    aB[7, 4] := 4.25000;
    aB[7, 5] := 0.00000;

    (* State Output Observation Matrix C (8x8) Coefficients *)
    aC[0, 0] := 1.00000;
    aC[0, 1] := 0.00000;
    aC[0, 2] := 0.00000;
    aC[0, 3] := 0.00000;
    aC[0, 4] := 0.00000;
    aC[0, 5] := 0.00000;
    aC[0, 6] := 0.00000;
    aC[0, 7] := 0.00000;
    aC[1, 0] := 0.00000;
    aC[1, 1] := 1.00000;
    aC[1, 2] := 0.00000;
    aC[1, 3] := 0.00000;
    aC[1, 4] := 0.00000;
    aC[1, 5] := 0.00000;
    aC[1, 6] := 0.00000;
    aC[1, 7] := 0.00000;
    aC[2, 0] := 0.00000;
    aC[2, 1] := 0.00000;
    aC[2, 2] := 1.00000;
    aC[2, 3] := 0.00000;
    aC[2, 4] := 0.00000;
    aC[2, 5] := 0.00000;
    aC[2, 6] := 0.00000;
    aC[2, 7] := 0.00000;
    aC[3, 0] := 0.00000;
    aC[3, 1] := 0.00000;
    aC[3, 2] := 0.00000;
    aC[3, 3] := 1.00000;
    aC[3, 4] := 0.00000;
    aC[3, 5] := 0.00000;
    aC[3, 6] := 0.00000;
    aC[3, 7] := 0.00000;
    aC[4, 0] := 0.00000;
    aC[4, 1] := 0.00000;
    aC[4, 2] := 0.00000;
    aC[4, 3] := 0.00000;
    aC[4, 4] := 1.00000;
    aC[4, 5] := 0.00000;
    aC[4, 6] := 0.00000;
    aC[4, 7] := 0.00000;
    aC[5, 0] := 0.00000;
    aC[5, 1] := 0.00000;
    aC[5, 2] := 0.00000;
    aC[5, 3] := 0.00000;
    aC[5, 4] := 0.00000;
    aC[5, 5] := 1.00000;
    aC[5, 6] := 0.00000;
    aC[5, 7] := 0.00000;
    aC[6, 0] := 0.00000;
    aC[6, 1] := 0.00000;
    aC[6, 2] := 0.00000;
    aC[6, 3] := 0.00000;
    aC[6, 4] := 0.00000;
    aC[6, 5] := 0.00000;
    aC[6, 6] := 1.00000;
    aC[6, 7] := 0.00000;
    aC[7, 0] := 0.00000;
    aC[7, 1] := 0.00000;
    aC[7, 2] := 0.00000;
    aC[7, 3] := 0.00000;
    aC[7, 4] := 0.00000;
    aC[7, 5] := 0.00000;
    aC[7, 6] := 0.00000;
    aC[7, 7] := 1.00000;

    (* Direct Feedforward Transmission Matrix D (8x6) Coefficients *)
    aD[0, 0] := 0.00000;
    aD[0, 1] := 0.00000;
    aD[0, 2] := 0.00000;
    aD[0, 3] := 0.00000;
    aD[0, 4] := 0.00000;
    aD[0, 5] := 0.00000;
    aD[1, 0] := 0.00000;
    aD[1, 1] := 0.00000;
    aD[1, 2] := 0.00000;
    aD[1, 3] := 0.00000;
    aD[1, 4] := 0.00000;
    aD[1, 5] := 0.00000;
    aD[2, 0] := 0.00000;
    aD[2, 1] := 0.00000;
    aD[2, 2] := 0.00000;
    aD[2, 3] := 0.00000;
    aD[2, 4] := 0.00000;
    aD[2, 5] := 0.00000;
    aD[3, 0] := 0.00000;
    aD[3, 1] := 0.00000;
    aD[3, 2] := 0.00000;
    aD[3, 3] := 0.00000;
    aD[3, 4] := 0.00000;
    aD[3, 5] := 0.00000;
    aD[4, 0] := 0.00000;
    aD[4, 1] := 0.00000;
    aD[4, 2] := 0.00000;
    aD[4, 3] := 0.00000;
    aD[4, 4] := 0.00000;
    aD[4, 5] := 0.00000;
    aD[5, 0] := 0.00000;
    aD[5, 1] := 0.00000;
    aD[5, 2] := 0.00000;
    aD[5, 3] := 0.00000;
    aD[5, 4] := 0.00000;
    aD[5, 5] := 0.00000;
    aD[6, 0] := 0.00000;
    aD[6, 1] := 0.00000;
    aD[6, 2] := 0.00000;
    aD[6, 3] := 0.00000;
    aD[6, 4] := 0.00000;
    aD[6, 5] := 0.00000;
    aD[7, 0] := 0.00000;
    aD[7, 1] := 0.00000;
    aD[7, 2] := 0.00000;
    aD[7, 3] := 0.00000;
    aD[7, 4] := 0.00000;
    aD[7, 5] := 0.00000;

    (* Luenberger State Observer Feedback Gain Matrix L (8x8) Coefficients *)
    aL[0, 0] := 0.12500;
    aL[0, 1] := 0.00000;
    aL[0, 2] := 0.00000;
    aL[0, 3] := 0.00000;
    aL[0, 4] := 0.00000;
    aL[0, 5] := 0.00000;
    aL[0, 6] := 0.00000;
    aL[0, 7] := 0.00000;
    aL[1, 0] := 0.00000;
    aL[1, 1] := 0.25000;
    aL[1, 2] := 0.00000;
    aL[1, 3] := 0.00000;
    aL[1, 4] := 0.00000;
    aL[1, 5] := 0.00000;
    aL[1, 6] := 0.00000;
    aL[1, 7] := 0.00000;
    aL[2, 0] := 0.00000;
    aL[2, 1] := 0.00000;
    aL[2, 2] := 0.18500;
    aL[2, 3] := 0.00000;
    aL[2, 4] := 0.00000;
    aL[2, 5] := 0.00000;
    aL[2, 6] := 0.00000;
    aL[2, 7] := 0.00000;
    aL[3, 0] := 0.00000;
    aL[3, 1] := 0.00000;
    aL[3, 2] := 0.00000;
    aL[3, 3] := 0.14200;
    aL[3, 4] := 0.00000;
    aL[3, 5] := 0.00000;
    aL[3, 6] := 0.00000;
    aL[3, 7] := 0.00000;
    aL[4, 0] := 0.00000;
    aL[4, 1] := 0.00000;
    aL[4, 2] := 0.00000;
    aL[4, 3] := 0.00000;
    aL[4, 4] := 0.09500;
    aL[4, 5] := 0.00000;
    aL[4, 6] := 0.00000;
    aL[4, 7] := 0.00000;
    aL[5, 0] := 0.00000;
    aL[5, 1] := 0.00000;
    aL[5, 2] := 0.00000;
    aL[5, 3] := 0.00000;
    aL[5, 4] := 0.00000;
    aL[5, 5] := 0.11500;
    aL[5, 6] := 0.00000;
    aL[5, 7] := 0.00000;
    aL[6, 0] := 0.00000;
    aL[6, 1] := 0.00000;
    aL[6, 2] := 0.00000;
    aL[6, 3] := 0.00000;
    aL[6, 4] := 0.00000;
    aL[6, 5] := 0.00000;
    aL[6, 6] := 0.16500;
    aL[6, 7] := 0.00000;
    aL[7, 0] := 0.00000;
    aL[7, 1] := 0.00000;
    aL[7, 2] := 0.00000;
    aL[7, 3] := 0.00000;
    aL[7, 4] := 0.00000;
    aL[7, 5] := 0.00000;
    aL[7, 6] := 0.00000;
    aL[7, 7] := 0.08500;

    (* MPC State Cost Matrix Q (8x8) Diagonal Weights *)
    aQ[0, 0] := 2.50000;
    aQ[0, 1] := 0.00000;
    aQ[0, 2] := 0.00000;
    aQ[0, 3] := 0.00000;
    aQ[0, 4] := 0.00000;
    aQ[0, 5] := 0.00000;
    aQ[0, 6] := 0.00000;
    aQ[0, 7] := 0.00000;
    aQ[1, 0] := 0.00000;
    aQ[1, 1] := 15.00000;
    aQ[1, 2] := 0.00000;
    aQ[1, 3] := 0.00000;
    aQ[1, 4] := 0.00000;
    aQ[1, 5] := 0.00000;
    aQ[1, 6] := 0.00000;
    aQ[1, 7] := 0.00000;
    aQ[2, 0] := 0.00000;
    aQ[2, 1] := 0.00000;
    aQ[2, 2] := 1.20000;
    aQ[2, 3] := 0.00000;
    aQ[2, 4] := 0.00000;
    aQ[2, 5] := 0.00000;
    aQ[2, 6] := 0.00000;
    aQ[2, 7] := 0.00000;
    aQ[3, 0] := 0.00000;
    aQ[3, 1] := 0.00000;
    aQ[3, 2] := 0.00000;
    aQ[3, 3] := 8.50000;
    aQ[3, 4] := 0.00000;
    aQ[3, 5] := 0.00000;
    aQ[3, 6] := 0.00000;
    aQ[3, 7] := 0.00000;
    aQ[4, 0] := 0.00000;
    aQ[4, 1] := 0.00000;
    aQ[4, 2] := 0.00000;
    aQ[4, 3] := 0.00000;
    aQ[4, 4] := 1.00000;
    aQ[4, 5] := 0.00000;
    aQ[4, 6] := 0.00000;
    aQ[4, 7] := 0.00000;
    aQ[5, 0] := 0.00000;
    aQ[5, 1] := 0.00000;
    aQ[5, 2] := 0.00000;
    aQ[5, 3] := 0.00000;
    aQ[5, 4] := 0.00000;
    aQ[5, 5] := 0.85000;
    aQ[5, 6] := 0.00000;
    aQ[5, 7] := 0.00000;
    aQ[6, 0] := 0.00000;
    aQ[6, 1] := 0.00000;
    aQ[6, 2] := 0.00000;
    aQ[6, 3] := 0.00000;
    aQ[6, 4] := 0.00000;
    aQ[6, 5] := 0.00000;
    aQ[6, 6] := 2.00000;
    aQ[6, 7] := 0.00000;
    aQ[7, 0] := 0.00000;
    aQ[7, 1] := 0.00000;
    aQ[7, 2] := 0.00000;
    aQ[7, 3] := 0.00000;
    aQ[7, 4] := 0.00000;
    aQ[7, 5] := 0.00000;
    aQ[7, 6] := 0.00000;
    aQ[7, 7] := 0.50000;

    (* MPC Control Effort Cost Matrix R (6x6) Diagonal Weights *)
    aR[0, 0] := 0.08500;
    aR[0, 1] := 0.00000;
    aR[0, 2] := 0.00000;
    aR[0, 3] := 0.00000;
    aR[0, 4] := 0.00000;
    aR[0, 5] := 0.00000;
    aR[1, 0] := 0.00000;
    aR[1, 1] := 0.12000;
    aR[1, 2] := 0.00000;
    aR[1, 3] := 0.00000;
    aR[1, 4] := 0.00000;
    aR[1, 5] := 0.00000;
    aR[2, 0] := 0.00000;
    aR[2, 1] := 0.00000;
    aR[2, 2] := 0.07500;
    aR[2, 3] := 0.00000;
    aR[2, 4] := 0.00000;
    aR[2, 5] := 0.00000;
    aR[3, 0] := 0.00000;
    aR[3, 1] := 0.00000;
    aR[3, 2] := 0.00000;
    aR[3, 3] := 0.05000;
    aR[3, 4] := 0.00000;
    aR[3, 5] := 0.00000;
    aR[4, 0] := 0.00000;
    aR[4, 1] := 0.00000;
    aR[4, 2] := 0.00000;
    aR[4, 3] := 0.00000;
    aR[4, 4] := 0.04500;
    aR[4, 5] := 0.00000;
    aR[5, 0] := 0.00000;
    aR[5, 1] := 0.00000;
    aR[5, 2] := 0.00000;
    aR[5, 3] := 0.00000;
    aR[5, 4] := 0.00000;
    aR[5, 5] := 0.06000;

    (* MPC Actuator Slew Rate Energy Penalty Matrix S (6x6) Diagonal Weights *)
    aS[0, 0] := 0.25000;
    aS[0, 1] := 0.00000;
    aS[0, 2] := 0.00000;
    aS[0, 3] := 0.00000;
    aS[0, 4] := 0.00000;
    aS[0, 5] := 0.00000;
    aS[1, 0] := 0.00000;
    aS[1, 1] := 0.35000;
    aS[1, 2] := 0.00000;
    aS[1, 3] := 0.00000;
    aS[1, 4] := 0.00000;
    aS[1, 5] := 0.00000;
    aS[2, 0] := 0.00000;
    aS[2, 1] := 0.00000;
    aS[2, 2] := 0.20000;
    aS[2, 3] := 0.00000;
    aS[2, 4] := 0.00000;
    aS[2, 5] := 0.00000;
    aS[3, 0] := 0.00000;
    aS[3, 1] := 0.00000;
    aS[3, 2] := 0.00000;
    aS[3, 3] := 0.15000;
    aS[3, 4] := 0.00000;
    aS[3, 5] := 0.00000;
    aS[4, 0] := 0.00000;
    aS[4, 1] := 0.00000;
    aS[4, 2] := 0.00000;
    aS[4, 3] := 0.00000;
    aS[4, 4] := 0.18000;
    aS[4, 5] := 0.00000;
    aS[5, 0] := 0.00000;
    aS[5, 1] := 0.00000;
    aS[5, 2] := 0.00000;
    aS[5, 3] := 0.00000;
    aS[5, 4] := 0.00000;
    aS[5, 5] := 0.12000;

    (* MPC Terminal Cost Matrix P (8x8) Diagonal Weights (Riccati Solution) *)
    aP[0, 0] := 5.20000;
    aP[0, 1] := 0.00000;
    aP[0, 2] := 0.00000;
    aP[0, 3] := 0.00000;
    aP[0, 4] := 0.00000;
    aP[0, 5] := 0.00000;
    aP[0, 6] := 0.00000;
    aP[0, 7] := 0.00000;
    aP[1, 0] := 0.00000;
    aP[1, 1] := 32.50000;
    aP[1, 2] := 0.00000;
    aP[1, 3] := 0.00000;
    aP[1, 4] := 0.00000;
    aP[1, 5] := 0.00000;
    aP[1, 6] := 0.00000;
    aP[1, 7] := 0.00000;
    aP[2, 0] := 0.00000;
    aP[2, 1] := 0.00000;
    aP[2, 2] := 2.80000;
    aP[2, 3] := 0.00000;
    aP[2, 4] := 0.00000;
    aP[2, 5] := 0.00000;
    aP[2, 6] := 0.00000;
    aP[2, 7] := 0.00000;
    aP[3, 0] := 0.00000;
    aP[3, 1] := 0.00000;
    aP[3, 2] := 0.00000;
    aP[3, 3] := 18.40000;
    aP[3, 4] := 0.00000;
    aP[3, 5] := 0.00000;
    aP[3, 6] := 0.00000;
    aP[3, 7] := 0.00000;
    aP[4, 0] := 0.00000;
    aP[4, 1] := 0.00000;
    aP[4, 2] := 0.00000;
    aP[4, 3] := 0.00000;
    aP[4, 4] := 2.20000;
    aP[4, 5] := 0.00000;
    aP[4, 6] := 0.00000;
    aP[4, 7] := 0.00000;
    aP[5, 0] := 0.00000;
    aP[5, 1] := 0.00000;
    aP[5, 2] := 0.00000;
    aP[5, 3] := 0.00000;
    aP[5, 4] := 0.00000;
    aP[5, 5] := 1.80000;
    aP[5, 6] := 0.00000;
    aP[5, 7] := 0.00000;
    aP[6, 0] := 0.00000;
    aP[6, 1] := 0.00000;
    aP[6, 2] := 0.00000;
    aP[6, 3] := 0.00000;
    aP[6, 4] := 0.00000;
    aP[6, 5] := 0.00000;
    aP[6, 6] := 4.50000;
    aP[6, 7] := 0.00000;
    aP[7, 0] := 0.00000;
    aP[7, 1] := 0.00000;
    aP[7, 2] := 0.00000;
    aP[7, 3] := 0.00000;
    aP[7, 4] := 0.00000;
    aP[7, 5] := 0.00000;
    aP[7, 6] := 0.00000;
    aP[7, 7] := 1.10000;

    (* Actuator Physical Box Clamping Bounds & Slew Limits *)
    aU_min[0] := 0.0;
    aU_max[0] := 100.0;
    aDeltaU_max[0] := 5.0;
    aU_target[0] := 0.0;
    aU_prev[0] := 0.0;
    aU_min[1] := 0.0;
    aU_max[1] := 50.0;
    aDeltaU_max[1] := 2.5;
    aU_target[1] := 0.0;
    aU_prev[1] := 0.0;
    aU_min[2] := 0.0;
    aU_max[2] := 100.0;
    aDeltaU_max[2] := 5.0;
    aU_target[2] := 0.0;
    aU_prev[2] := 0.0;
    aU_min[3] := 0.0;
    aU_max[3] := 100.0;
    aDeltaU_max[3] := 5.0;
    aU_target[3] := 0.0;
    aU_prev[3] := 0.0;
    aU_min[4] := 0.0;
    aU_max[4] := 25.0;
    aDeltaU_max[4] := 1.5;
    aU_target[4] := 0.0;
    aU_prev[4] := 0.0;
    aU_min[5] := 0.0;
    aU_max[5] := 100.0;
    aDeltaU_max[5] := 10.0;
    aU_target[5] := 0.0;
    aU_prev[5] := 0.0;

    (* Initialize State Vectors to Standard Atmospheric Baseline *)
    aX_hat[0] := 1013.25;
    aX_pred[0] := 1013.25;
    aY_meas[0] := 1013.25;
    aY_est[0] := 1013.25;
    aInnovation[0] := 0.0;
    aX_hat[1] := 0.00;
    aX_pred[1] := 0.00;
    aY_meas[1] := 0.00;
    aY_est[1] := 0.00;
    aInnovation[1] := 0.0;
    aX_hat[2] := 0.00;
    aX_pred[2] := 0.00;
    aY_meas[2] := 0.00;
    aY_est[2] := 0.00;
    aInnovation[2] := 0.0;
    aX_hat[3] := 0.00;
    aX_pred[3] := 0.00;
    aY_meas[3] := 0.00;
    aY_est[3] := 0.00;
    aInnovation[3] := 0.0;
    aX_hat[4] := 21.50;
    aX_pred[4] := 21.50;
    aY_meas[4] := 21.50;
    aY_est[4] := 21.50;
    aInnovation[4] := 0.0;
    aX_hat[5] := 1013.25;
    aX_pred[5] := 1013.25;
    aY_meas[5] := 1013.25;
    aY_est[5] := 1013.25;
    aInnovation[5] := 0.0;
    aX_hat[6] := 2.50;
    aX_pred[6] := 2.50;
    aY_meas[6] := 2.50;
    aY_est[6] := 2.50;
    aInnovation[6] := 0.0;
    aX_hat[7] := 0.00;
    aX_pred[7] := 0.00;
    aY_meas[7] := 0.00;
    aY_est[7] := 0.00;
    aInnovation[7] := 0.0;

    bSystemColdInitDone := TRUE;
END_IF;

(* ==================================================================================================== *)
(* 2.2 POPULATE MEASUREMENT OBSERVATION VECTOR Y_MEAS FROM ARBITRATED SENSORS                           *)
(* ==================================================================================================== *)
aY_meas[0] := r_VotedChamberPressure_mbar;
aY_meas[1] := r_VotedCellNetWeight_g;
aY_meas[2] := r_VotedCoriolisFlowRate_gs;
aY_meas[3] := r_VotedAcousticWetting_Pct;
aY_meas[4] := r_CellCasingThermocouple_DegC;
aY_meas[5] := r_NitrogenSoakManifoldPress_bar * 1000.0;
aY_meas[6] := r_GloveboxSolventVapor_ppm;
aY_meas[7] := r_CentrifugeRotorActualSpeed_RPM;

(* ==================================================================================================== *)
(* 2.3 UNROLLED A-PRIORI STATE PROPAGATION: x_pred[k+1] = A * x_hat[k] + B * u[k-1]                    *)
(* ==================================================================================================== *)
aX_pred[0] := (aA[0, 0] * aX_hat[0]) + (aA[0, 1] * aX_hat[1]) + (aA[0, 2] * aX_hat[2]) + (aA[0, 3] * aX_hat[3]) + (aA[0, 4] * aX_hat[4]) + (aA[0, 5] * aX_hat[5]) + (aA[0, 6] * aX_hat[6]) + (aA[0, 7] * aX_hat[7]) + (aB[0, 0] * aU_prev[0]) + (aB[0, 1] * aU_prev[1]) + (aB[0, 2] * aU_prev[2]) + (aB[0, 3] * aU_prev[3]) + (aB[0, 4] * aU_prev[4]) + (aB[0, 5] * aU_prev[5]);
aX_pred[1] := (aA[1, 0] * aX_hat[0]) + (aA[1, 1] * aX_hat[1]) + (aA[1, 2] * aX_hat[2]) + (aA[1, 3] * aX_hat[3]) + (aA[1, 4] * aX_hat[4]) + (aA[1, 5] * aX_hat[5]) + (aA[1, 6] * aX_hat[6]) + (aA[1, 7] * aX_hat[7]) + (aB[1, 0] * aU_prev[0]) + (aB[1, 1] * aU_prev[1]) + (aB[1, 2] * aU_prev[2]) + (aB[1, 3] * aU_prev[3]) + (aB[1, 4] * aU_prev[4]) + (aB[1, 5] * aU_prev[5]);
aX_pred[2] := (aA[2, 0] * aX_hat[0]) + (aA[2, 1] * aX_hat[1]) + (aA[2, 2] * aX_hat[2]) + (aA[2, 3] * aX_hat[3]) + (aA[2, 4] * aX_hat[4]) + (aA[2, 5] * aX_hat[5]) + (aA[2, 6] * aX_hat[6]) + (aA[2, 7] * aX_hat[7]) + (aB[2, 0] * aU_prev[0]) + (aB[2, 1] * aU_prev[1]) + (aB[2, 2] * aU_prev[2]) + (aB[2, 3] * aU_prev[3]) + (aB[2, 4] * aU_prev[4]) + (aB[2, 5] * aU_prev[5]);
aX_pred[3] := (aA[3, 0] * aX_hat[0]) + (aA[3, 1] * aX_hat[1]) + (aA[3, 2] * aX_hat[2]) + (aA[3, 3] * aX_hat[3]) + (aA[3, 4] * aX_hat[4]) + (aA[3, 5] * aX_hat[5]) + (aA[3, 6] * aX_hat[6]) + (aA[3, 7] * aX_hat[7]) + (aB[3, 0] * aU_prev[0]) + (aB[3, 1] * aU_prev[1]) + (aB[3, 2] * aU_prev[2]) + (aB[3, 3] * aU_prev[3]) + (aB[3, 4] * aU_prev[4]) + (aB[3, 5] * aU_prev[5]);
aX_pred[4] := (aA[4, 0] * aX_hat[0]) + (aA[4, 1] * aX_hat[1]) + (aA[4, 2] * aX_hat[2]) + (aA[4, 3] * aX_hat[3]) + (aA[4, 4] * aX_hat[4]) + (aA[4, 5] * aX_hat[5]) + (aA[4, 6] * aX_hat[6]) + (aA[4, 7] * aX_hat[7]) + (aB[4, 0] * aU_prev[0]) + (aB[4, 1] * aU_prev[1]) + (aB[4, 2] * aU_prev[2]) + (aB[4, 3] * aU_prev[3]) + (aB[4, 4] * aU_prev[4]) + (aB[4, 5] * aU_prev[5]);
aX_pred[5] := (aA[5, 0] * aX_hat[0]) + (aA[5, 1] * aX_hat[1]) + (aA[5, 2] * aX_hat[2]) + (aA[5, 3] * aX_hat[3]) + (aA[5, 4] * aX_hat[4]) + (aA[5, 5] * aX_hat[5]) + (aA[5, 6] * aX_hat[6]) + (aA[5, 7] * aX_hat[7]) + (aB[5, 0] * aU_prev[0]) + (aB[5, 1] * aU_prev[1]) + (aB[5, 2] * aU_prev[2]) + (aB[5, 3] * aU_prev[3]) + (aB[5, 4] * aU_prev[4]) + (aB[5, 5] * aU_prev[5]);
aX_pred[6] := (aA[6, 0] * aX_hat[0]) + (aA[6, 1] * aX_hat[1]) + (aA[6, 2] * aX_hat[2]) + (aA[6, 3] * aX_hat[3]) + (aA[6, 4] * aX_hat[4]) + (aA[6, 5] * aX_hat[5]) + (aA[6, 6] * aX_hat[6]) + (aA[6, 7] * aX_hat[7]) + (aB[6, 0] * aU_prev[0]) + (aB[6, 1] * aU_prev[1]) + (aB[6, 2] * aU_prev[2]) + (aB[6, 3] * aU_prev[3]) + (aB[6, 4] * aU_prev[4]) + (aB[6, 5] * aU_prev[5]);
aX_pred[7] := (aA[7, 0] * aX_hat[0]) + (aA[7, 1] * aX_hat[1]) + (aA[7, 2] * aX_hat[2]) + (aA[7, 3] * aX_hat[3]) + (aA[7, 4] * aX_hat[4]) + (aA[7, 5] * aX_hat[5]) + (aA[7, 6] * aX_hat[6]) + (aA[7, 7] * aX_hat[7]) + (aB[7, 0] * aU_prev[0]) + (aB[7, 1] * aU_prev[1]) + (aB[7, 2] * aU_prev[2]) + (aB[7, 3] * aU_prev[3]) + (aB[7, 4] * aU_prev[4]) + (aB[7, 5] * aU_prev[5]);

(* ==================================================================================================== *)
(* 2.4 UNROLLED MODEL OUTPUT ESTIMATION & INNOVATION RESIDUAL CALCULATION                              *)
(* ==================================================================================================== *)
aY_est[0] := (aC[0, 0] * aX_pred[0]) + (aC[0, 1] * aX_pred[1]) + (aC[0, 2] * aX_pred[2]) + (aC[0, 3] * aX_pred[3]) + (aC[0, 4] * aX_pred[4]) + (aC[0, 5] * aX_pred[5]) + (aC[0, 6] * aX_pred[6]) + (aC[0, 7] * aX_pred[7]) + (aD[0, 0] * aU_prev[0]) + (aD[0, 1] * aU_prev[1]) + (aD[0, 2] * aU_prev[2]) + (aD[0, 3] * aU_prev[3]) + (aD[0, 4] * aU_prev[4]) + (aD[0, 5] * aU_prev[5]);
aInnovation[0] := aY_meas[0] - aY_est[0];
aY_est[1] := (aC[1, 0] * aX_pred[0]) + (aC[1, 1] * aX_pred[1]) + (aC[1, 2] * aX_pred[2]) + (aC[1, 3] * aX_pred[3]) + (aC[1, 4] * aX_pred[4]) + (aC[1, 5] * aX_pred[5]) + (aC[1, 6] * aX_pred[6]) + (aC[1, 7] * aX_pred[7]) + (aD[1, 0] * aU_prev[0]) + (aD[1, 1] * aU_prev[1]) + (aD[1, 2] * aU_prev[2]) + (aD[1, 3] * aU_prev[3]) + (aD[1, 4] * aU_prev[4]) + (aD[1, 5] * aU_prev[5]);
aInnovation[1] := aY_meas[1] - aY_est[1];
aY_est[2] := (aC[2, 0] * aX_pred[0]) + (aC[2, 1] * aX_pred[1]) + (aC[2, 2] * aX_pred[2]) + (aC[2, 3] * aX_pred[3]) + (aC[2, 4] * aX_pred[4]) + (aC[2, 5] * aX_pred[5]) + (aC[2, 6] * aX_pred[6]) + (aC[2, 7] * aX_pred[7]) + (aD[2, 0] * aU_prev[0]) + (aD[2, 1] * aU_prev[1]) + (aD[2, 2] * aU_prev[2]) + (aD[2, 3] * aU_prev[3]) + (aD[2, 4] * aU_prev[4]) + (aD[2, 5] * aU_prev[5]);
aInnovation[2] := aY_meas[2] - aY_est[2];
aY_est[3] := (aC[3, 0] * aX_pred[0]) + (aC[3, 1] * aX_pred[1]) + (aC[3, 2] * aX_pred[2]) + (aC[3, 3] * aX_pred[3]) + (aC[3, 4] * aX_pred[4]) + (aC[3, 5] * aX_pred[5]) + (aC[3, 6] * aX_pred[6]) + (aC[3, 7] * aX_pred[7]) + (aD[3, 0] * aU_prev[0]) + (aD[3, 1] * aU_prev[1]) + (aD[3, 2] * aU_prev[2]) + (aD[3, 3] * aU_prev[3]) + (aD[3, 4] * aU_prev[4]) + (aD[3, 5] * aU_prev[5]);
aInnovation[3] := aY_meas[3] - aY_est[3];
aY_est[4] := (aC[4, 0] * aX_pred[0]) + (aC[4, 1] * aX_pred[1]) + (aC[4, 2] * aX_pred[2]) + (aC[4, 3] * aX_pred[3]) + (aC[4, 4] * aX_pred[4]) + (aC[4, 5] * aX_pred[5]) + (aC[4, 6] * aX_pred[6]) + (aC[4, 7] * aX_pred[7]) + (aD[4, 0] * aU_prev[0]) + (aD[4, 1] * aU_prev[1]) + (aD[4, 2] * aU_prev[2]) + (aD[4, 3] * aU_prev[3]) + (aD[4, 4] * aU_prev[4]) + (aD[4, 5] * aU_prev[5]);
aInnovation[4] := aY_meas[4] - aY_est[4];
aY_est[5] := (aC[5, 0] * aX_pred[0]) + (aC[5, 1] * aX_pred[1]) + (aC[5, 2] * aX_pred[2]) + (aC[5, 3] * aX_pred[3]) + (aC[5, 4] * aX_pred[4]) + (aC[5, 5] * aX_pred[5]) + (aC[5, 6] * aX_pred[6]) + (aC[5, 7] * aX_pred[7]) + (aD[5, 0] * aU_prev[0]) + (aD[5, 1] * aU_prev[1]) + (aD[5, 2] * aU_prev[2]) + (aD[5, 3] * aU_prev[3]) + (aD[5, 4] * aU_prev[4]) + (aD[5, 5] * aU_prev[5]);
aInnovation[5] := aY_meas[5] - aY_est[5];
aY_est[6] := (aC[6, 0] * aX_pred[0]) + (aC[6, 1] * aX_pred[1]) + (aC[6, 2] * aX_pred[2]) + (aC[6, 3] * aX_pred[3]) + (aC[6, 4] * aX_pred[4]) + (aC[6, 5] * aX_pred[5]) + (aC[6, 6] * aX_pred[6]) + (aC[6, 7] * aX_pred[7]) + (aD[6, 0] * aU_prev[0]) + (aD[6, 1] * aU_prev[1]) + (aD[6, 2] * aU_prev[2]) + (aD[6, 3] * aU_prev[3]) + (aD[6, 4] * aU_prev[4]) + (aD[6, 5] * aU_prev[5]);
aInnovation[6] := aY_meas[6] - aY_est[6];
aY_est[7] := (aC[7, 0] * aX_pred[0]) + (aC[7, 1] * aX_pred[1]) + (aC[7, 2] * aX_pred[2]) + (aC[7, 3] * aX_pred[3]) + (aC[7, 4] * aX_pred[4]) + (aC[7, 5] * aX_pred[5]) + (aC[7, 6] * aX_pred[6]) + (aC[7, 7] * aX_pred[7]) + (aD[7, 0] * aU_prev[0]) + (aD[7, 1] * aU_prev[1]) + (aD[7, 2] * aU_prev[2]) + (aD[7, 3] * aU_prev[3]) + (aD[7, 4] * aU_prev[4]) + (aD[7, 5] * aU_prev[5]);
aInnovation[7] := aY_meas[7] - aY_est[7];

(* ==================================================================================================== *)
(* 2.5 A-POSTERIORI LUENBERGER STATE OBSERVER INNOVATION CORRECTION                                   *)
(* ==================================================================================================== *)
aX_hat[0] := aX_pred[0] + (aL[0, 0] * aInnovation[0]) + (aL[0, 1] * aInnovation[1]) + (aL[0, 2] * aInnovation[2]) + (aL[0, 3] * aInnovation[3]) + (aL[0, 4] * aInnovation[4]) + (aL[0, 5] * aInnovation[5]) + (aL[0, 6] * aInnovation[6]) + (aL[0, 7] * aInnovation[7]);
aX_hat[1] := aX_pred[1] + (aL[1, 0] * aInnovation[0]) + (aL[1, 1] * aInnovation[1]) + (aL[1, 2] * aInnovation[2]) + (aL[1, 3] * aInnovation[3]) + (aL[1, 4] * aInnovation[4]) + (aL[1, 5] * aInnovation[5]) + (aL[1, 6] * aInnovation[6]) + (aL[1, 7] * aInnovation[7]);
aX_hat[2] := aX_pred[2] + (aL[2, 0] * aInnovation[0]) + (aL[2, 1] * aInnovation[1]) + (aL[2, 2] * aInnovation[2]) + (aL[2, 3] * aInnovation[3]) + (aL[2, 4] * aInnovation[4]) + (aL[2, 5] * aInnovation[5]) + (aL[2, 6] * aInnovation[6]) + (aL[2, 7] * aInnovation[7]);
aX_hat[3] := aX_pred[3] + (aL[3, 0] * aInnovation[0]) + (aL[3, 1] * aInnovation[1]) + (aL[3, 2] * aInnovation[2]) + (aL[3, 3] * aInnovation[3]) + (aL[3, 4] * aInnovation[4]) + (aL[3, 5] * aInnovation[5]) + (aL[3, 6] * aInnovation[6]) + (aL[3, 7] * aInnovation[7]);
aX_hat[4] := aX_pred[4] + (aL[4, 0] * aInnovation[0]) + (aL[4, 1] * aInnovation[1]) + (aL[4, 2] * aInnovation[2]) + (aL[4, 3] * aInnovation[3]) + (aL[4, 4] * aInnovation[4]) + (aL[4, 5] * aInnovation[5]) + (aL[4, 6] * aInnovation[6]) + (aL[4, 7] * aInnovation[7]);
aX_hat[5] := aX_pred[5] + (aL[5, 0] * aInnovation[0]) + (aL[5, 1] * aInnovation[1]) + (aL[5, 2] * aInnovation[2]) + (aL[5, 3] * aInnovation[3]) + (aL[5, 4] * aInnovation[4]) + (aL[5, 5] * aInnovation[5]) + (aL[5, 6] * aInnovation[6]) + (aL[5, 7] * aInnovation[7]);
aX_hat[6] := aX_pred[6] + (aL[6, 0] * aInnovation[0]) + (aL[6, 1] * aInnovation[1]) + (aL[6, 2] * aInnovation[2]) + (aL[6, 3] * aInnovation[3]) + (aL[6, 4] * aInnovation[4]) + (aL[6, 5] * aInnovation[5]) + (aL[6, 6] * aInnovation[6]) + (aL[6, 7] * aInnovation[7]);
aX_hat[7] := aX_pred[7] + (aL[7, 0] * aInnovation[0]) + (aL[7, 1] * aInnovation[1]) + (aL[7, 2] * aInnovation[2]) + (aL[7, 3] * aInnovation[3]) + (aL[7, 4] * aInnovation[4]) + (aL[7, 5] * aInnovation[5]) + (aL[7, 6] * aInnovation[6]) + (aL[7, 7] * aInnovation[7]);

(* Physical Guard Clamping on Filtered State Estimates *)
IF aX_hat[0] < 0.0001 THEN aX_hat[0] := 0.0001; END_IF;
IF aX_hat[1] < 0.0 THEN aX_hat[1] := 0.0; END_IF;
IF aX_hat[2] < 0.0 THEN aX_hat[2] := 0.0; END_IF;
IF aX_hat[3] < 0.0 THEN aX_hat[3] := 0.0; ELSIF aX_hat[3] > 100.0 THEN aX_hat[3] := 100.0; END_IF;
IF aX_hat[5] < 0.0 THEN aX_hat[5] := 0.0; END_IF;
IF aX_hat[6] < 0.0 THEN aX_hat[6] := 0.0; END_IF;
IF aX_hat[7] < 0.0 THEN aX_hat[7] := 0.0; END_IF;

(* ==================================================================================================== *)
(* 2.6 CONTINUOUS MASS INTEGRATION & FIRST-PRINCIPLES VACUUM LEAK RATE EXTRACTION                       *)
(* ==================================================================================================== *)
(* Trapezoidal Numerical Integration of Coriolis Mass Flow: Mass [g] = Integral(flow * dt) *)
IF b_CellFillingActive AND r_VotedCoriolisFlowRate_gs > 0.001 THEN
    rCoriolisIntegratedMass_g := rCoriolisIntegratedMass_g + (r_VotedCoriolisFlowRate_gs * r_ScanDeltaSec);
END_IF;

(* Cumulative Injected Mass Arbitration: Fused Mass from Scale and Coriolis Totalizer *)
IF r_VotedCellNetWeight_g > 1.0 AND rCoriolisIntegratedMass_g > 1.0 THEN
    (* Cross-fused complimentary filter: 70% scale weight + 30% Coriolis flow integral *)
    r_CumulativeInjectedMass_g := (0.70 * r_VotedCellNetWeight_g) + (0.30 * rCoriolisIntegratedMass_g);
ELSIF r_VotedCellNetWeight_g > 1.0 THEN
    r_CumulativeInjectedMass_g := r_VotedCellNetWeight_g;
ELSE
    r_CumulativeInjectedMass_g := rCoriolisIntegratedMass_g;
END_IF;

(* Dynamic Vacuum Decay Leak Rate Calculation in Isolated Chamber Hold *)
IF n_PackMLStateIndex = 7 AND rVacDecayElapsedSec > 0.50 THEN
    rCalculatedDecay_mbar_min := ((r_VotedChamberPressure_mbar - rVacDecayInitialPress_mbar) / rVacDecayElapsedSec) * 60.0;
    IF rCalculatedDecay_mbar_min < 0.0 THEN
        rCalculatedDecay_mbar_min := 0.0;
    END_IF;
    r_VacuumDecayRate_mbar_min := rCalculatedDecay_mbar_min;
ELSE
    r_VacuumDecayRate_mbar_min := 0.0;
END_IF;


(*
========================================================================================================================
PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS
========================================================================================================================
Optimization Formulation:
  Receding prediction horizon N = 8 discrete steps (Prediction Window = 8 * 0.002 s = 16.0 ms).
  Cost Functional:
    J = Sum_{k=1..8} [ (x[k] - x_ref[k])^T * Q * (x[k] - x_ref[k]) ]
      + Sum_{k=0..7} [ (u[k] - u_target[k])^T * R * (u[k] - u_target[k]) + (u[k] - u[k-1])^T * S * (u[k] - u[k-1]) ]
      + (x[8] - x_ref[8])^T * P * (x[8] - x_ref[8])

Unrolled Projected Gradient Descent (PGD) Engine:
  - 2 Sequential High-Performance Unrolled Descent Iterations with Fixed Learning Rate Step alpha = 0.0075
  - Dynamic Warm-Start Control Trajectory Seeding from Prior Scan u[k-1]
  - Forward State Trajectory Rollout (Stages j = 1 to 8): x[j] = A * x[j-1] + B * u[j-1]
  - Terminal Adjoint Boundary Condition: lambda[8] = P * (x[8] - x_ref[8])
  - Backward Adjoint Costate Recurrence (Stages j = 7 down to 0): lambda[j] = A^T * lambda[j+1] + Q * (x[j+1] - x_ref[j+1])
  - Control Gradient Computation: grad_u[j] = B^T * lambda[j] + R * (u[j] - u_target) + S * (u[j] - u[j-1])
  - Two-Sided Actuator Dynamic Slew Rate Clamping: -Delta_u_max <= u[j] - u[j-1] <= Delta_u_max
  - Actuator Box Constraint Clamping: u_min <= u[j] <= u_max
  - Total Quadratic Objective Value Accumulation
========================================================================================================================
*)

(* ==================================================================================================== *)
(* 3.1 DYNAMIC RECIPE REFERENCE TRAJECTORY GENERATION ACROSS HORIZON N = 8                              *)
(* ==================================================================================================== *)
(* Seed Horizon Stage 0 State from Current Filtered State Estimate x_hat *)
aX_traj_0[0] := aX_hat[0];
aX_traj_0[1] := aX_hat[1];
aX_traj_0[2] := aX_hat[2];
aX_traj_0[3] := aX_hat[3];
aX_traj_0[4] := aX_hat[4];
aX_traj_0[5] := aX_hat[5];
aX_traj_0[6] := aX_hat[6];
aX_traj_0[7] := aX_hat[7];

(* Establish Reference Target Vectors x_ref[0..8] based on PackML Active Operational Mode *)
CASE n_PackMLStateIndex OF
    6: (* Chamber Roughing Vacuum Pull *)
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := 50.0; aX_ref_0[1] := 0.0; aX_ref_0[2] := 0.0; aX_ref_0[3] := 0.0;
            aX_ref_0[4] := 21.5; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 0.0; aX_ref_0[7] := 0.0;
        END_FOR;
    7: (* Deep Vacuum Evacuation Pull (< 0.80 mbar) *)
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := r_RecipeDeepVacuumTarget_mbar; aX_ref_0[1] := 0.0; aX_ref_0[2] := 0.0; aX_ref_0[3] := 0.0;
            aX_ref_0[4] := 21.5; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 0.0; aX_ref_0[7] := 0.0;
        END_FOR;
    8: (* Deep Vacuum Electrolyte Dosing Injection *)
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := 1.20; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 25.0; aX_ref_0[3] := 45.0;
            aX_ref_0[4] := 22.0; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 5.0; aX_ref_0[7] := 0.0;
        END_FOR;
    9: (* Positive Pressure Nitrogen Soak Pulsation *)
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := 1800.0; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 0.0; aX_ref_0[3] := 80.0;
            aX_ref_0[4] := 22.5; aX_ref_0[5] := r_RecipeN2SoakPressureTarget_mbar; aX_ref_0[6] := 2.0; aX_ref_0[7] := 0.0;
        END_FOR;
    10: (* In-Situ Ultrasonic Wetting Verification *)
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := 20.0; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 0.0; aX_ref_0[3] := r_RecipeWettingThreshold_Pct;
            aX_ref_0[4] := 22.0; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 1.0; aX_ref_0[7] := 0.0;
        END_FOR;
    11: (* Centrifugal Planetary Degassing Spin *)
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := 15.0; aX_ref_0[1] := r_RecipeTargetDoseMass_g; aX_ref_0[2] := 0.0; aX_ref_0[3] := 99.5;
            aX_ref_0[4] := 23.0; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 1.5; aX_ref_0[7] := r_RecipeCentrifugeTargetSpeed_RPM;
        END_FOR;
    ELSE
        FOR iStage := 0 TO 8 DO
            aX_ref_0[0] := 1013.25; aX_ref_0[1] := 0.0; aX_ref_0[2] := 0.0; aX_ref_0[3] := 0.0;
            aX_ref_0[4] := 21.5; aX_ref_0[5] := 1013.25; aX_ref_0[6] := 0.5; aX_ref_0[7] := 0.0;
        END_FOR;
END_CASE;

(* Reference Vector Stage 1 Replication *)
aX_ref_1[0] := aX_ref_0[0];
aX_ref_1[1] := aX_ref_0[1];
aX_ref_1[2] := aX_ref_0[2];
aX_ref_1[3] := aX_ref_0[3];
aX_ref_1[4] := aX_ref_0[4];
aX_ref_1[5] := aX_ref_0[5];
aX_ref_1[6] := aX_ref_0[6];
aX_ref_1[7] := aX_ref_0[7];
(* Reference Vector Stage 2 Replication *)
aX_ref_2[0] := aX_ref_0[0];
aX_ref_2[1] := aX_ref_0[1];
aX_ref_2[2] := aX_ref_0[2];
aX_ref_2[3] := aX_ref_0[3];
aX_ref_2[4] := aX_ref_0[4];
aX_ref_2[5] := aX_ref_0[5];
aX_ref_2[6] := aX_ref_0[6];
aX_ref_2[7] := aX_ref_0[7];
(* Reference Vector Stage 3 Replication *)
aX_ref_3[0] := aX_ref_0[0];
aX_ref_3[1] := aX_ref_0[1];
aX_ref_3[2] := aX_ref_0[2];
aX_ref_3[3] := aX_ref_0[3];
aX_ref_3[4] := aX_ref_0[4];
aX_ref_3[5] := aX_ref_0[5];
aX_ref_3[6] := aX_ref_0[6];
aX_ref_3[7] := aX_ref_0[7];
(* Reference Vector Stage 4 Replication *)
aX_ref_4[0] := aX_ref_0[0];
aX_ref_4[1] := aX_ref_0[1];
aX_ref_4[2] := aX_ref_0[2];
aX_ref_4[3] := aX_ref_0[3];
aX_ref_4[4] := aX_ref_0[4];
aX_ref_4[5] := aX_ref_0[5];
aX_ref_4[6] := aX_ref_0[6];
aX_ref_4[7] := aX_ref_0[7];
(* Reference Vector Stage 5 Replication *)
aX_ref_5[0] := aX_ref_0[0];
aX_ref_5[1] := aX_ref_0[1];
aX_ref_5[2] := aX_ref_0[2];
aX_ref_5[3] := aX_ref_0[3];
aX_ref_5[4] := aX_ref_0[4];
aX_ref_5[5] := aX_ref_0[5];
aX_ref_5[6] := aX_ref_0[6];
aX_ref_5[7] := aX_ref_0[7];
(* Reference Vector Stage 6 Replication *)
aX_ref_6[0] := aX_ref_0[0];
aX_ref_6[1] := aX_ref_0[1];
aX_ref_6[2] := aX_ref_0[2];
aX_ref_6[3] := aX_ref_0[3];
aX_ref_6[4] := aX_ref_0[4];
aX_ref_6[5] := aX_ref_0[5];
aX_ref_6[6] := aX_ref_0[6];
aX_ref_6[7] := aX_ref_0[7];
(* Reference Vector Stage 7 Replication *)
aX_ref_7[0] := aX_ref_0[0];
aX_ref_7[1] := aX_ref_0[1];
aX_ref_7[2] := aX_ref_0[2];
aX_ref_7[3] := aX_ref_0[3];
aX_ref_7[4] := aX_ref_0[4];
aX_ref_7[5] := aX_ref_0[5];
aX_ref_7[6] := aX_ref_0[6];
aX_ref_7[7] := aX_ref_0[7];
(* Reference Vector Stage 8 Replication *)
aX_ref_8[0] := aX_ref_0[0];
aX_ref_8[1] := aX_ref_0[1];
aX_ref_8[2] := aX_ref_0[2];
aX_ref_8[3] := aX_ref_0[3];
aX_ref_8[4] := aX_ref_0[4];
aX_ref_8[5] := aX_ref_0[5];
aX_ref_8[6] := aX_ref_0[6];
aX_ref_8[7] := aX_ref_0[7];

(* ==================================================================================================== *)
(* 3.2 WARM-START HORIZON CONTROL TRAJECTORY INITIALIZATION                                             *)
(* ==================================================================================================== *)
aU_traj_0[0] := aU_prev[0];
aU_traj_0[1] := aU_prev[1];
aU_traj_0[2] := aU_prev[2];
aU_traj_0[3] := aU_prev[3];
aU_traj_0[4] := aU_prev[4];
aU_traj_0[5] := aU_prev[5];
aU_traj_1[0] := aU_prev[0];
aU_traj_1[1] := aU_prev[1];
aU_traj_1[2] := aU_prev[2];
aU_traj_1[3] := aU_prev[3];
aU_traj_1[4] := aU_prev[4];
aU_traj_1[5] := aU_prev[5];
aU_traj_2[0] := aU_prev[0];
aU_traj_2[1] := aU_prev[1];
aU_traj_2[2] := aU_prev[2];
aU_traj_2[3] := aU_prev[3];
aU_traj_2[4] := aU_prev[4];
aU_traj_2[5] := aU_prev[5];
aU_traj_3[0] := aU_prev[0];
aU_traj_3[1] := aU_prev[1];
aU_traj_3[2] := aU_prev[2];
aU_traj_3[3] := aU_prev[3];
aU_traj_3[4] := aU_prev[4];
aU_traj_3[5] := aU_prev[5];
aU_traj_4[0] := aU_prev[0];
aU_traj_4[1] := aU_prev[1];
aU_traj_4[2] := aU_prev[2];
aU_traj_4[3] := aU_prev[3];
aU_traj_4[4] := aU_prev[4];
aU_traj_4[5] := aU_prev[5];
aU_traj_5[0] := aU_prev[0];
aU_traj_5[1] := aU_prev[1];
aU_traj_5[2] := aU_prev[2];
aU_traj_5[3] := aU_prev[3];
aU_traj_5[4] := aU_prev[4];
aU_traj_5[5] := aU_prev[5];
aU_traj_6[0] := aU_prev[0];
aU_traj_6[1] := aU_prev[1];
aU_traj_6[2] := aU_prev[2];
aU_traj_6[3] := aU_prev[3];
aU_traj_6[4] := aU_prev[4];
aU_traj_6[5] := aU_prev[5];
aU_traj_7[0] := aU_prev[0];
aU_traj_7[1] := aU_prev[1];
aU_traj_7[2] := aU_prev[2];
aU_traj_7[3] := aU_prev[3];
aU_traj_7[4] := aU_prev[4];
aU_traj_7[5] := aU_prev[5];

(* ---------------------------------------------------------------------------------------------------- *)
(* PROJECTED GRADIENT DESCENT ITERATION 1 OF 2                                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Iteration 1: Forward State Trajectory Rollout across Horizon Stages 1 to 8 *)
(* Stage 1 State Propagation from Stage 0 *)
aX_traj_1[0] := (aA[0, 0] * aX_traj_0[0]) + (aA[0, 1] * aX_traj_0[1]) + (aA[0, 2] * aX_traj_0[2]) + (aA[0, 3] * aX_traj_0[3]) + (aA[0, 4] * aX_traj_0[4]) + (aA[0, 5] * aX_traj_0[5]) + (aA[0, 6] * aX_traj_0[6]) + (aA[0, 7] * aX_traj_0[7]) + (aB[0, 0] * aU_traj_0[0]) + (aB[0, 1] * aU_traj_0[1]) + (aB[0, 2] * aU_traj_0[2]) + (aB[0, 3] * aU_traj_0[3]) + (aB[0, 4] * aU_traj_0[4]) + (aB[0, 5] * aU_traj_0[5]);
aX_traj_1[1] := (aA[1, 0] * aX_traj_0[0]) + (aA[1, 1] * aX_traj_0[1]) + (aA[1, 2] * aX_traj_0[2]) + (aA[1, 3] * aX_traj_0[3]) + (aA[1, 4] * aX_traj_0[4]) + (aA[1, 5] * aX_traj_0[5]) + (aA[1, 6] * aX_traj_0[6]) + (aA[1, 7] * aX_traj_0[7]) + (aB[1, 0] * aU_traj_0[0]) + (aB[1, 1] * aU_traj_0[1]) + (aB[1, 2] * aU_traj_0[2]) + (aB[1, 3] * aU_traj_0[3]) + (aB[1, 4] * aU_traj_0[4]) + (aB[1, 5] * aU_traj_0[5]);
aX_traj_1[2] := (aA[2, 0] * aX_traj_0[0]) + (aA[2, 1] * aX_traj_0[1]) + (aA[2, 2] * aX_traj_0[2]) + (aA[2, 3] * aX_traj_0[3]) + (aA[2, 4] * aX_traj_0[4]) + (aA[2, 5] * aX_traj_0[5]) + (aA[2, 6] * aX_traj_0[6]) + (aA[2, 7] * aX_traj_0[7]) + (aB[2, 0] * aU_traj_0[0]) + (aB[2, 1] * aU_traj_0[1]) + (aB[2, 2] * aU_traj_0[2]) + (aB[2, 3] * aU_traj_0[3]) + (aB[2, 4] * aU_traj_0[4]) + (aB[2, 5] * aU_traj_0[5]);
aX_traj_1[3] := (aA[3, 0] * aX_traj_0[0]) + (aA[3, 1] * aX_traj_0[1]) + (aA[3, 2] * aX_traj_0[2]) + (aA[3, 3] * aX_traj_0[3]) + (aA[3, 4] * aX_traj_0[4]) + (aA[3, 5] * aX_traj_0[5]) + (aA[3, 6] * aX_traj_0[6]) + (aA[3, 7] * aX_traj_0[7]) + (aB[3, 0] * aU_traj_0[0]) + (aB[3, 1] * aU_traj_0[1]) + (aB[3, 2] * aU_traj_0[2]) + (aB[3, 3] * aU_traj_0[3]) + (aB[3, 4] * aU_traj_0[4]) + (aB[3, 5] * aU_traj_0[5]);
aX_traj_1[4] := (aA[4, 0] * aX_traj_0[0]) + (aA[4, 1] * aX_traj_0[1]) + (aA[4, 2] * aX_traj_0[2]) + (aA[4, 3] * aX_traj_0[3]) + (aA[4, 4] * aX_traj_0[4]) + (aA[4, 5] * aX_traj_0[5]) + (aA[4, 6] * aX_traj_0[6]) + (aA[4, 7] * aX_traj_0[7]) + (aB[4, 0] * aU_traj_0[0]) + (aB[4, 1] * aU_traj_0[1]) + (aB[4, 2] * aU_traj_0[2]) + (aB[4, 3] * aU_traj_0[3]) + (aB[4, 4] * aU_traj_0[4]) + (aB[4, 5] * aU_traj_0[5]);
aX_traj_1[5] := (aA[5, 0] * aX_traj_0[0]) + (aA[5, 1] * aX_traj_0[1]) + (aA[5, 2] * aX_traj_0[2]) + (aA[5, 3] * aX_traj_0[3]) + (aA[5, 4] * aX_traj_0[4]) + (aA[5, 5] * aX_traj_0[5]) + (aA[5, 6] * aX_traj_0[6]) + (aA[5, 7] * aX_traj_0[7]) + (aB[5, 0] * aU_traj_0[0]) + (aB[5, 1] * aU_traj_0[1]) + (aB[5, 2] * aU_traj_0[2]) + (aB[5, 3] * aU_traj_0[3]) + (aB[5, 4] * aU_traj_0[4]) + (aB[5, 5] * aU_traj_0[5]);
aX_traj_1[6] := (aA[6, 0] * aX_traj_0[0]) + (aA[6, 1] * aX_traj_0[1]) + (aA[6, 2] * aX_traj_0[2]) + (aA[6, 3] * aX_traj_0[3]) + (aA[6, 4] * aX_traj_0[4]) + (aA[6, 5] * aX_traj_0[5]) + (aA[6, 6] * aX_traj_0[6]) + (aA[6, 7] * aX_traj_0[7]) + (aB[6, 0] * aU_traj_0[0]) + (aB[6, 1] * aU_traj_0[1]) + (aB[6, 2] * aU_traj_0[2]) + (aB[6, 3] * aU_traj_0[3]) + (aB[6, 4] * aU_traj_0[4]) + (aB[6, 5] * aU_traj_0[5]);
aX_traj_1[7] := (aA[7, 0] * aX_traj_0[0]) + (aA[7, 1] * aX_traj_0[1]) + (aA[7, 2] * aX_traj_0[2]) + (aA[7, 3] * aX_traj_0[3]) + (aA[7, 4] * aX_traj_0[4]) + (aA[7, 5] * aX_traj_0[5]) + (aA[7, 6] * aX_traj_0[6]) + (aA[7, 7] * aX_traj_0[7]) + (aB[7, 0] * aU_traj_0[0]) + (aB[7, 1] * aU_traj_0[1]) + (aB[7, 2] * aU_traj_0[2]) + (aB[7, 3] * aU_traj_0[3]) + (aB[7, 4] * aU_traj_0[4]) + (aB[7, 5] * aU_traj_0[5]);
(* Stage 2 State Propagation from Stage 1 *)
aX_traj_2[0] := (aA[0, 0] * aX_traj_1[0]) + (aA[0, 1] * aX_traj_1[1]) + (aA[0, 2] * aX_traj_1[2]) + (aA[0, 3] * aX_traj_1[3]) + (aA[0, 4] * aX_traj_1[4]) + (aA[0, 5] * aX_traj_1[5]) + (aA[0, 6] * aX_traj_1[6]) + (aA[0, 7] * aX_traj_1[7]) + (aB[0, 0] * aU_traj_1[0]) + (aB[0, 1] * aU_traj_1[1]) + (aB[0, 2] * aU_traj_1[2]) + (aB[0, 3] * aU_traj_1[3]) + (aB[0, 4] * aU_traj_1[4]) + (aB[0, 5] * aU_traj_1[5]);
aX_traj_2[1] := (aA[1, 0] * aX_traj_1[0]) + (aA[1, 1] * aX_traj_1[1]) + (aA[1, 2] * aX_traj_1[2]) + (aA[1, 3] * aX_traj_1[3]) + (aA[1, 4] * aX_traj_1[4]) + (aA[1, 5] * aX_traj_1[5]) + (aA[1, 6] * aX_traj_1[6]) + (aA[1, 7] * aX_traj_1[7]) + (aB[1, 0] * aU_traj_1[0]) + (aB[1, 1] * aU_traj_1[1]) + (aB[1, 2] * aU_traj_1[2]) + (aB[1, 3] * aU_traj_1[3]) + (aB[1, 4] * aU_traj_1[4]) + (aB[1, 5] * aU_traj_1[5]);
aX_traj_2[2] := (aA[2, 0] * aX_traj_1[0]) + (aA[2, 1] * aX_traj_1[1]) + (aA[2, 2] * aX_traj_1[2]) + (aA[2, 3] * aX_traj_1[3]) + (aA[2, 4] * aX_traj_1[4]) + (aA[2, 5] * aX_traj_1[5]) + (aA[2, 6] * aX_traj_1[6]) + (aA[2, 7] * aX_traj_1[7]) + (aB[2, 0] * aU_traj_1[0]) + (aB[2, 1] * aU_traj_1[1]) + (aB[2, 2] * aU_traj_1[2]) + (aB[2, 3] * aU_traj_1[3]) + (aB[2, 4] * aU_traj_1[4]) + (aB[2, 5] * aU_traj_1[5]);
aX_traj_2[3] := (aA[3, 0] * aX_traj_1[0]) + (aA[3, 1] * aX_traj_1[1]) + (aA[3, 2] * aX_traj_1[2]) + (aA[3, 3] * aX_traj_1[3]) + (aA[3, 4] * aX_traj_1[4]) + (aA[3, 5] * aX_traj_1[5]) + (aA[3, 6] * aX_traj_1[6]) + (aA[3, 7] * aX_traj_1[7]) + (aB[3, 0] * aU_traj_1[0]) + (aB[3, 1] * aU_traj_1[1]) + (aB[3, 2] * aU_traj_1[2]) + (aB[3, 3] * aU_traj_1[3]) + (aB[3, 4] * aU_traj_1[4]) + (aB[3, 5] * aU_traj_1[5]);
aX_traj_2[4] := (aA[4, 0] * aX_traj_1[0]) + (aA[4, 1] * aX_traj_1[1]) + (aA[4, 2] * aX_traj_1[2]) + (aA[4, 3] * aX_traj_1[3]) + (aA[4, 4] * aX_traj_1[4]) + (aA[4, 5] * aX_traj_1[5]) + (aA[4, 6] * aX_traj_1[6]) + (aA[4, 7] * aX_traj_1[7]) + (aB[4, 0] * aU_traj_1[0]) + (aB[4, 1] * aU_traj_1[1]) + (aB[4, 2] * aU_traj_1[2]) + (aB[4, 3] * aU_traj_1[3]) + (aB[4, 4] * aU_traj_1[4]) + (aB[4, 5] * aU_traj_1[5]);
aX_traj_2[5] := (aA[5, 0] * aX_traj_1[0]) + (aA[5, 1] * aX_traj_1[1]) + (aA[5, 2] * aX_traj_1[2]) + (aA[5, 3] * aX_traj_1[3]) + (aA[5, 4] * aX_traj_1[4]) + (aA[5, 5] * aX_traj_1[5]) + (aA[5, 6] * aX_traj_1[6]) + (aA[5, 7] * aX_traj_1[7]) + (aB[5, 0] * aU_traj_1[0]) + (aB[5, 1] * aU_traj_1[1]) + (aB[5, 2] * aU_traj_1[2]) + (aB[5, 3] * aU_traj_1[3]) + (aB[5, 4] * aU_traj_1[4]) + (aB[5, 5] * aU_traj_1[5]);
aX_traj_2[6] := (aA[6, 0] * aX_traj_1[0]) + (aA[6, 1] * aX_traj_1[1]) + (aA[6, 2] * aX_traj_1[2]) + (aA[6, 3] * aX_traj_1[3]) + (aA[6, 4] * aX_traj_1[4]) + (aA[6, 5] * aX_traj_1[5]) + (aA[6, 6] * aX_traj_1[6]) + (aA[6, 7] * aX_traj_1[7]) + (aB[6, 0] * aU_traj_1[0]) + (aB[6, 1] * aU_traj_1[1]) + (aB[6, 2] * aU_traj_1[2]) + (aB[6, 3] * aU_traj_1[3]) + (aB[6, 4] * aU_traj_1[4]) + (aB[6, 5] * aU_traj_1[5]);
aX_traj_2[7] := (aA[7, 0] * aX_traj_1[0]) + (aA[7, 1] * aX_traj_1[1]) + (aA[7, 2] * aX_traj_1[2]) + (aA[7, 3] * aX_traj_1[3]) + (aA[7, 4] * aX_traj_1[4]) + (aA[7, 5] * aX_traj_1[5]) + (aA[7, 6] * aX_traj_1[6]) + (aA[7, 7] * aX_traj_1[7]) + (aB[7, 0] * aU_traj_1[0]) + (aB[7, 1] * aU_traj_1[1]) + (aB[7, 2] * aU_traj_1[2]) + (aB[7, 3] * aU_traj_1[3]) + (aB[7, 4] * aU_traj_1[4]) + (aB[7, 5] * aU_traj_1[5]);
(* Stage 3 State Propagation from Stage 2 *)
aX_traj_3[0] := (aA[0, 0] * aX_traj_2[0]) + (aA[0, 1] * aX_traj_2[1]) + (aA[0, 2] * aX_traj_2[2]) + (aA[0, 3] * aX_traj_2[3]) + (aA[0, 4] * aX_traj_2[4]) + (aA[0, 5] * aX_traj_2[5]) + (aA[0, 6] * aX_traj_2[6]) + (aA[0, 7] * aX_traj_2[7]) + (aB[0, 0] * aU_traj_2[0]) + (aB[0, 1] * aU_traj_2[1]) + (aB[0, 2] * aU_traj_2[2]) + (aB[0, 3] * aU_traj_2[3]) + (aB[0, 4] * aU_traj_2[4]) + (aB[0, 5] * aU_traj_2[5]);
aX_traj_3[1] := (aA[1, 0] * aX_traj_2[0]) + (aA[1, 1] * aX_traj_2[1]) + (aA[1, 2] * aX_traj_2[2]) + (aA[1, 3] * aX_traj_2[3]) + (aA[1, 4] * aX_traj_2[4]) + (aA[1, 5] * aX_traj_2[5]) + (aA[1, 6] * aX_traj_2[6]) + (aA[1, 7] * aX_traj_2[7]) + (aB[1, 0] * aU_traj_2[0]) + (aB[1, 1] * aU_traj_2[1]) + (aB[1, 2] * aU_traj_2[2]) + (aB[1, 3] * aU_traj_2[3]) + (aB[1, 4] * aU_traj_2[4]) + (aB[1, 5] * aU_traj_2[5]);
aX_traj_3[2] := (aA[2, 0] * aX_traj_2[0]) + (aA[2, 1] * aX_traj_2[1]) + (aA[2, 2] * aX_traj_2[2]) + (aA[2, 3] * aX_traj_2[3]) + (aA[2, 4] * aX_traj_2[4]) + (aA[2, 5] * aX_traj_2[5]) + (aA[2, 6] * aX_traj_2[6]) + (aA[2, 7] * aX_traj_2[7]) + (aB[2, 0] * aU_traj_2[0]) + (aB[2, 1] * aU_traj_2[1]) + (aB[2, 2] * aU_traj_2[2]) + (aB[2, 3] * aU_traj_2[3]) + (aB[2, 4] * aU_traj_2[4]) + (aB[2, 5] * aU_traj_2[5]);
aX_traj_3[3] := (aA[3, 0] * aX_traj_2[0]) + (aA[3, 1] * aX_traj_2[1]) + (aA[3, 2] * aX_traj_2[2]) + (aA[3, 3] * aX_traj_2[3]) + (aA[3, 4] * aX_traj_2[4]) + (aA[3, 5] * aX_traj_2[5]) + (aA[3, 6] * aX_traj_2[6]) + (aA[3, 7] * aX_traj_2[7]) + (aB[3, 0] * aU_traj_2[0]) + (aB[3, 1] * aU_traj_2[1]) + (aB[3, 2] * aU_traj_2[2]) + (aB[3, 3] * aU_traj_2[3]) + (aB[3, 4] * aU_traj_2[4]) + (aB[3, 5] * aU_traj_2[5]);
aX_traj_3[4] := (aA[4, 0] * aX_traj_2[0]) + (aA[4, 1] * aX_traj_2[1]) + (aA[4, 2] * aX_traj_2[2]) + (aA[4, 3] * aX_traj_2[3]) + (aA[4, 4] * aX_traj_2[4]) + (aA[4, 5] * aX_traj_2[5]) + (aA[4, 6] * aX_traj_2[6]) + (aA[4, 7] * aX_traj_2[7]) + (aB[4, 0] * aU_traj_2[0]) + (aB[4, 1] * aU_traj_2[1]) + (aB[4, 2] * aU_traj_2[2]) + (aB[4, 3] * aU_traj_2[3]) + (aB[4, 4] * aU_traj_2[4]) + (aB[4, 5] * aU_traj_2[5]);
aX_traj_3[5] := (aA[5, 0] * aX_traj_2[0]) + (aA[5, 1] * aX_traj_2[1]) + (aA[5, 2] * aX_traj_2[2]) + (aA[5, 3] * aX_traj_2[3]) + (aA[5, 4] * aX_traj_2[4]) + (aA[5, 5] * aX_traj_2[5]) + (aA[5, 6] * aX_traj_2[6]) + (aA[5, 7] * aX_traj_2[7]) + (aB[5, 0] * aU_traj_2[0]) + (aB[5, 1] * aU_traj_2[1]) + (aB[5, 2] * aU_traj_2[2]) + (aB[5, 3] * aU_traj_2[3]) + (aB[5, 4] * aU_traj_2[4]) + (aB[5, 5] * aU_traj_2[5]);
aX_traj_3[6] := (aA[6, 0] * aX_traj_2[0]) + (aA[6, 1] * aX_traj_2[1]) + (aA[6, 2] * aX_traj_2[2]) + (aA[6, 3] * aX_traj_2[3]) + (aA[6, 4] * aX_traj_2[4]) + (aA[6, 5] * aX_traj_2[5]) + (aA[6, 6] * aX_traj_2[6]) + (aA[6, 7] * aX_traj_2[7]) + (aB[6, 0] * aU_traj_2[0]) + (aB[6, 1] * aU_traj_2[1]) + (aB[6, 2] * aU_traj_2[2]) + (aB[6, 3] * aU_traj_2[3]) + (aB[6, 4] * aU_traj_2[4]) + (aB[6, 5] * aU_traj_2[5]);
aX_traj_3[7] := (aA[7, 0] * aX_traj_2[0]) + (aA[7, 1] * aX_traj_2[1]) + (aA[7, 2] * aX_traj_2[2]) + (aA[7, 3] * aX_traj_2[3]) + (aA[7, 4] * aX_traj_2[4]) + (aA[7, 5] * aX_traj_2[5]) + (aA[7, 6] * aX_traj_2[6]) + (aA[7, 7] * aX_traj_2[7]) + (aB[7, 0] * aU_traj_2[0]) + (aB[7, 1] * aU_traj_2[1]) + (aB[7, 2] * aU_traj_2[2]) + (aB[7, 3] * aU_traj_2[3]) + (aB[7, 4] * aU_traj_2[4]) + (aB[7, 5] * aU_traj_2[5]);
(* Stage 4 State Propagation from Stage 3 *)
aX_traj_4[0] := (aA[0, 0] * aX_traj_3[0]) + (aA[0, 1] * aX_traj_3[1]) + (aA[0, 2] * aX_traj_3[2]) + (aA[0, 3] * aX_traj_3[3]) + (aA[0, 4] * aX_traj_3[4]) + (aA[0, 5] * aX_traj_3[5]) + (aA[0, 6] * aX_traj_3[6]) + (aA[0, 7] * aX_traj_3[7]) + (aB[0, 0] * aU_traj_3[0]) + (aB[0, 1] * aU_traj_3[1]) + (aB[0, 2] * aU_traj_3[2]) + (aB[0, 3] * aU_traj_3[3]) + (aB[0, 4] * aU_traj_3[4]) + (aB[0, 5] * aU_traj_3[5]);
aX_traj_4[1] := (aA[1, 0] * aX_traj_3[0]) + (aA[1, 1] * aX_traj_3[1]) + (aA[1, 2] * aX_traj_3[2]) + (aA[1, 3] * aX_traj_3[3]) + (aA[1, 4] * aX_traj_3[4]) + (aA[1, 5] * aX_traj_3[5]) + (aA[1, 6] * aX_traj_3[6]) + (aA[1, 7] * aX_traj_3[7]) + (aB[1, 0] * aU_traj_3[0]) + (aB[1, 1] * aU_traj_3[1]) + (aB[1, 2] * aU_traj_3[2]) + (aB[1, 3] * aU_traj_3[3]) + (aB[1, 4] * aU_traj_3[4]) + (aB[1, 5] * aU_traj_3[5]);
aX_traj_4[2] := (aA[2, 0] * aX_traj_3[0]) + (aA[2, 1] * aX_traj_3[1]) + (aA[2, 2] * aX_traj_3[2]) + (aA[2, 3] * aX_traj_3[3]) + (aA[2, 4] * aX_traj_3[4]) + (aA[2, 5] * aX_traj_3[5]) + (aA[2, 6] * aX_traj_3[6]) + (aA[2, 7] * aX_traj_3[7]) + (aB[2, 0] * aU_traj_3[0]) + (aB[2, 1] * aU_traj_3[1]) + (aB[2, 2] * aU_traj_3[2]) + (aB[2, 3] * aU_traj_3[3]) + (aB[2, 4] * aU_traj_3[4]) + (aB[2, 5] * aU_traj_3[5]);
aX_traj_4[3] := (aA[3, 0] * aX_traj_3[0]) + (aA[3, 1] * aX_traj_3[1]) + (aA[3, 2] * aX_traj_3[2]) + (aA[3, 3] * aX_traj_3[3]) + (aA[3, 4] * aX_traj_3[4]) + (aA[3, 5] * aX_traj_3[5]) + (aA[3, 6] * aX_traj_3[6]) + (aA[3, 7] * aX_traj_3[7]) + (aB[3, 0] * aU_traj_3[0]) + (aB[3, 1] * aU_traj_3[1]) + (aB[3, 2] * aU_traj_3[2]) + (aB[3, 3] * aU_traj_3[3]) + (aB[3, 4] * aU_traj_3[4]) + (aB[3, 5] * aU_traj_3[5]);
aX_traj_4[4] := (aA[4, 0] * aX_traj_3[0]) + (aA[4, 1] * aX_traj_3[1]) + (aA[4, 2] * aX_traj_3[2]) + (aA[4, 3] * aX_traj_3[3]) + (aA[4, 4] * aX_traj_3[4]) + (aA[4, 5] * aX_traj_3[5]) + (aA[4, 6] * aX_traj_3[6]) + (aA[4, 7] * aX_traj_3[7]) + (aB[4, 0] * aU_traj_3[0]) + (aB[4, 1] * aU_traj_3[1]) + (aB[4, 2] * aU_traj_3[2]) + (aB[4, 3] * aU_traj_3[3]) + (aB[4, 4] * aU_traj_3[4]) + (aB[4, 5] * aU_traj_3[5]);
aX_traj_4[5] := (aA[5, 0] * aX_traj_3[0]) + (aA[5, 1] * aX_traj_3[1]) + (aA[5, 2] * aX_traj_3[2]) + (aA[5, 3] * aX_traj_3[3]) + (aA[5, 4] * aX_traj_3[4]) + (aA[5, 5] * aX_traj_3[5]) + (aA[5, 6] * aX_traj_3[6]) + (aA[5, 7] * aX_traj_3[7]) + (aB[5, 0] * aU_traj_3[0]) + (aB[5, 1] * aU_traj_3[1]) + (aB[5, 2] * aU_traj_3[2]) + (aB[5, 3] * aU_traj_3[3]) + (aB[5, 4] * aU_traj_3[4]) + (aB[5, 5] * aU_traj_3[5]);
aX_traj_4[6] := (aA[6, 0] * aX_traj_3[0]) + (aA[6, 1] * aX_traj_3[1]) + (aA[6, 2] * aX_traj_3[2]) + (aA[6, 3] * aX_traj_3[3]) + (aA[6, 4] * aX_traj_3[4]) + (aA[6, 5] * aX_traj_3[5]) + (aA[6, 6] * aX_traj_3[6]) + (aA[6, 7] * aX_traj_3[7]) + (aB[6, 0] * aU_traj_3[0]) + (aB[6, 1] * aU_traj_3[1]) + (aB[6, 2] * aU_traj_3[2]) + (aB[6, 3] * aU_traj_3[3]) + (aB[6, 4] * aU_traj_3[4]) + (aB[6, 5] * aU_traj_3[5]);
aX_traj_4[7] := (aA[7, 0] * aX_traj_3[0]) + (aA[7, 1] * aX_traj_3[1]) + (aA[7, 2] * aX_traj_3[2]) + (aA[7, 3] * aX_traj_3[3]) + (aA[7, 4] * aX_traj_3[4]) + (aA[7, 5] * aX_traj_3[5]) + (aA[7, 6] * aX_traj_3[6]) + (aA[7, 7] * aX_traj_3[7]) + (aB[7, 0] * aU_traj_3[0]) + (aB[7, 1] * aU_traj_3[1]) + (aB[7, 2] * aU_traj_3[2]) + (aB[7, 3] * aU_traj_3[3]) + (aB[7, 4] * aU_traj_3[4]) + (aB[7, 5] * aU_traj_3[5]);
(* Stage 5 State Propagation from Stage 4 *)
aX_traj_5[0] := (aA[0, 0] * aX_traj_4[0]) + (aA[0, 1] * aX_traj_4[1]) + (aA[0, 2] * aX_traj_4[2]) + (aA[0, 3] * aX_traj_4[3]) + (aA[0, 4] * aX_traj_4[4]) + (aA[0, 5] * aX_traj_4[5]) + (aA[0, 6] * aX_traj_4[6]) + (aA[0, 7] * aX_traj_4[7]) + (aB[0, 0] * aU_traj_4[0]) + (aB[0, 1] * aU_traj_4[1]) + (aB[0, 2] * aU_traj_4[2]) + (aB[0, 3] * aU_traj_4[3]) + (aB[0, 4] * aU_traj_4[4]) + (aB[0, 5] * aU_traj_4[5]);
aX_traj_5[1] := (aA[1, 0] * aX_traj_4[0]) + (aA[1, 1] * aX_traj_4[1]) + (aA[1, 2] * aX_traj_4[2]) + (aA[1, 3] * aX_traj_4[3]) + (aA[1, 4] * aX_traj_4[4]) + (aA[1, 5] * aX_traj_4[5]) + (aA[1, 6] * aX_traj_4[6]) + (aA[1, 7] * aX_traj_4[7]) + (aB[1, 0] * aU_traj_4[0]) + (aB[1, 1] * aU_traj_4[1]) + (aB[1, 2] * aU_traj_4[2]) + (aB[1, 3] * aU_traj_4[3]) + (aB[1, 4] * aU_traj_4[4]) + (aB[1, 5] * aU_traj_4[5]);
aX_traj_5[2] := (aA[2, 0] * aX_traj_4[0]) + (aA[2, 1] * aX_traj_4[1]) + (aA[2, 2] * aX_traj_4[2]) + (aA[2, 3] * aX_traj_4[3]) + (aA[2, 4] * aX_traj_4[4]) + (aA[2, 5] * aX_traj_4[5]) + (aA[2, 6] * aX_traj_4[6]) + (aA[2, 7] * aX_traj_4[7]) + (aB[2, 0] * aU_traj_4[0]) + (aB[2, 1] * aU_traj_4[1]) + (aB[2, 2] * aU_traj_4[2]) + (aB[2, 3] * aU_traj_4[3]) + (aB[2, 4] * aU_traj_4[4]) + (aB[2, 5] * aU_traj_4[5]);
aX_traj_5[3] := (aA[3, 0] * aX_traj_4[0]) + (aA[3, 1] * aX_traj_4[1]) + (aA[3, 2] * aX_traj_4[2]) + (aA[3, 3] * aX_traj_4[3]) + (aA[3, 4] * aX_traj_4[4]) + (aA[3, 5] * aX_traj_4[5]) + (aA[3, 6] * aX_traj_4[6]) + (aA[3, 7] * aX_traj_4[7]) + (aB[3, 0] * aU_traj_4[0]) + (aB[3, 1] * aU_traj_4[1]) + (aB[3, 2] * aU_traj_4[2]) + (aB[3, 3] * aU_traj_4[3]) + (aB[3, 4] * aU_traj_4[4]) + (aB[3, 5] * aU_traj_4[5]);
aX_traj_5[4] := (aA[4, 0] * aX_traj_4[0]) + (aA[4, 1] * aX_traj_4[1]) + (aA[4, 2] * aX_traj_4[2]) + (aA[4, 3] * aX_traj_4[3]) + (aA[4, 4] * aX_traj_4[4]) + (aA[4, 5] * aX_traj_4[5]) + (aA[4, 6] * aX_traj_4[6]) + (aA[4, 7] * aX_traj_4[7]) + (aB[4, 0] * aU_traj_4[0]) + (aB[4, 1] * aU_traj_4[1]) + (aB[4, 2] * aU_traj_4[2]) + (aB[4, 3] * aU_traj_4[3]) + (aB[4, 4] * aU_traj_4[4]) + (aB[4, 5] * aU_traj_4[5]);
aX_traj_5[5] := (aA[5, 0] * aX_traj_4[0]) + (aA[5, 1] * aX_traj_4[1]) + (aA[5, 2] * aX_traj_4[2]) + (aA[5, 3] * aX_traj_4[3]) + (aA[5, 4] * aX_traj_4[4]) + (aA[5, 5] * aX_traj_4[5]) + (aA[5, 6] * aX_traj_4[6]) + (aA[5, 7] * aX_traj_4[7]) + (aB[5, 0] * aU_traj_4[0]) + (aB[5, 1] * aU_traj_4[1]) + (aB[5, 2] * aU_traj_4[2]) + (aB[5, 3] * aU_traj_4[3]) + (aB[5, 4] * aU_traj_4[4]) + (aB[5, 5] * aU_traj_4[5]);
aX_traj_5[6] := (aA[6, 0] * aX_traj_4[0]) + (aA[6, 1] * aX_traj_4[1]) + (aA[6, 2] * aX_traj_4[2]) + (aA[6, 3] * aX_traj_4[3]) + (aA[6, 4] * aX_traj_4[4]) + (aA[6, 5] * aX_traj_4[5]) + (aA[6, 6] * aX_traj_4[6]) + (aA[6, 7] * aX_traj_4[7]) + (aB[6, 0] * aU_traj_4[0]) + (aB[6, 1] * aU_traj_4[1]) + (aB[6, 2] * aU_traj_4[2]) + (aB[6, 3] * aU_traj_4[3]) + (aB[6, 4] * aU_traj_4[4]) + (aB[6, 5] * aU_traj_4[5]);
aX_traj_5[7] := (aA[7, 0] * aX_traj_4[0]) + (aA[7, 1] * aX_traj_4[1]) + (aA[7, 2] * aX_traj_4[2]) + (aA[7, 3] * aX_traj_4[3]) + (aA[7, 4] * aX_traj_4[4]) + (aA[7, 5] * aX_traj_4[5]) + (aA[7, 6] * aX_traj_4[6]) + (aA[7, 7] * aX_traj_4[7]) + (aB[7, 0] * aU_traj_4[0]) + (aB[7, 1] * aU_traj_4[1]) + (aB[7, 2] * aU_traj_4[2]) + (aB[7, 3] * aU_traj_4[3]) + (aB[7, 4] * aU_traj_4[4]) + (aB[7, 5] * aU_traj_4[5]);
(* Stage 6 State Propagation from Stage 5 *)
aX_traj_6[0] := (aA[0, 0] * aX_traj_5[0]) + (aA[0, 1] * aX_traj_5[1]) + (aA[0, 2] * aX_traj_5[2]) + (aA[0, 3] * aX_traj_5[3]) + (aA[0, 4] * aX_traj_5[4]) + (aA[0, 5] * aX_traj_5[5]) + (aA[0, 6] * aX_traj_5[6]) + (aA[0, 7] * aX_traj_5[7]) + (aB[0, 0] * aU_traj_5[0]) + (aB[0, 1] * aU_traj_5[1]) + (aB[0, 2] * aU_traj_5[2]) + (aB[0, 3] * aU_traj_5[3]) + (aB[0, 4] * aU_traj_5[4]) + (aB[0, 5] * aU_traj_5[5]);
aX_traj_6[1] := (aA[1, 0] * aX_traj_5[0]) + (aA[1, 1] * aX_traj_5[1]) + (aA[1, 2] * aX_traj_5[2]) + (aA[1, 3] * aX_traj_5[3]) + (aA[1, 4] * aX_traj_5[4]) + (aA[1, 5] * aX_traj_5[5]) + (aA[1, 6] * aX_traj_5[6]) + (aA[1, 7] * aX_traj_5[7]) + (aB[1, 0] * aU_traj_5[0]) + (aB[1, 1] * aU_traj_5[1]) + (aB[1, 2] * aU_traj_5[2]) + (aB[1, 3] * aU_traj_5[3]) + (aB[1, 4] * aU_traj_5[4]) + (aB[1, 5] * aU_traj_5[5]);
aX_traj_6[2] := (aA[2, 0] * aX_traj_5[0]) + (aA[2, 1] * aX_traj_5[1]) + (aA[2, 2] * aX_traj_5[2]) + (aA[2, 3] * aX_traj_5[3]) + (aA[2, 4] * aX_traj_5[4]) + (aA[2, 5] * aX_traj_5[5]) + (aA[2, 6] * aX_traj_5[6]) + (aA[2, 7] * aX_traj_5[7]) + (aB[2, 0] * aU_traj_5[0]) + (aB[2, 1] * aU_traj_5[1]) + (aB[2, 2] * aU_traj_5[2]) + (aB[2, 3] * aU_traj_5[3]) + (aB[2, 4] * aU_traj_5[4]) + (aB[2, 5] * aU_traj_5[5]);
aX_traj_6[3] := (aA[3, 0] * aX_traj_5[0]) + (aA[3, 1] * aX_traj_5[1]) + (aA[3, 2] * aX_traj_5[2]) + (aA[3, 3] * aX_traj_5[3]) + (aA[3, 4] * aX_traj_5[4]) + (aA[3, 5] * aX_traj_5[5]) + (aA[3, 6] * aX_traj_5[6]) + (aA[3, 7] * aX_traj_5[7]) + (aB[3, 0] * aU_traj_5[0]) + (aB[3, 1] * aU_traj_5[1]) + (aB[3, 2] * aU_traj_5[2]) + (aB[3, 3] * aU_traj_5[3]) + (aB[3, 4] * aU_traj_5[4]) + (aB[3, 5] * aU_traj_5[5]);
aX_traj_6[4] := (aA[4, 0] * aX_traj_5[0]) + (aA[4, 1] * aX_traj_5[1]) + (aA[4, 2] * aX_traj_5[2]) + (aA[4, 3] * aX_traj_5[3]) + (aA[4, 4] * aX_traj_5[4]) + (aA[4, 5] * aX_traj_5[5]) + (aA[4, 6] * aX_traj_5[6]) + (aA[4, 7] * aX_traj_5[7]) + (aB[4, 0] * aU_traj_5[0]) + (aB[4, 1] * aU_traj_5[1]) + (aB[4, 2] * aU_traj_5[2]) + (aB[4, 3] * aU_traj_5[3]) + (aB[4, 4] * aU_traj_5[4]) + (aB[4, 5] * aU_traj_5[5]);
aX_traj_6[5] := (aA[5, 0] * aX_traj_5[0]) + (aA[5, 1] * aX_traj_5[1]) + (aA[5, 2] * aX_traj_5[2]) + (aA[5, 3] * aX_traj_5[3]) + (aA[5, 4] * aX_traj_5[4]) + (aA[5, 5] * aX_traj_5[5]) + (aA[5, 6] * aX_traj_5[6]) + (aA[5, 7] * aX_traj_5[7]) + (aB[5, 0] * aU_traj_5[0]) + (aB[5, 1] * aU_traj_5[1]) + (aB[5, 2] * aU_traj_5[2]) + (aB[5, 3] * aU_traj_5[3]) + (aB[5, 4] * aU_traj_5[4]) + (aB[5, 5] * aU_traj_5[5]);
aX_traj_6[6] := (aA[6, 0] * aX_traj_5[0]) + (aA[6, 1] * aX_traj_5[1]) + (aA[6, 2] * aX_traj_5[2]) + (aA[6, 3] * aX_traj_5[3]) + (aA[6, 4] * aX_traj_5[4]) + (aA[6, 5] * aX_traj_5[5]) + (aA[6, 6] * aX_traj_5[6]) + (aA[6, 7] * aX_traj_5[7]) + (aB[6, 0] * aU_traj_5[0]) + (aB[6, 1] * aU_traj_5[1]) + (aB[6, 2] * aU_traj_5[2]) + (aB[6, 3] * aU_traj_5[3]) + (aB[6, 4] * aU_traj_5[4]) + (aB[6, 5] * aU_traj_5[5]);
aX_traj_6[7] := (aA[7, 0] * aX_traj_5[0]) + (aA[7, 1] * aX_traj_5[1]) + (aA[7, 2] * aX_traj_5[2]) + (aA[7, 3] * aX_traj_5[3]) + (aA[7, 4] * aX_traj_5[4]) + (aA[7, 5] * aX_traj_5[5]) + (aA[7, 6] * aX_traj_5[6]) + (aA[7, 7] * aX_traj_5[7]) + (aB[7, 0] * aU_traj_5[0]) + (aB[7, 1] * aU_traj_5[1]) + (aB[7, 2] * aU_traj_5[2]) + (aB[7, 3] * aU_traj_5[3]) + (aB[7, 4] * aU_traj_5[4]) + (aB[7, 5] * aU_traj_5[5]);
(* Stage 7 State Propagation from Stage 6 *)
aX_traj_7[0] := (aA[0, 0] * aX_traj_6[0]) + (aA[0, 1] * aX_traj_6[1]) + (aA[0, 2] * aX_traj_6[2]) + (aA[0, 3] * aX_traj_6[3]) + (aA[0, 4] * aX_traj_6[4]) + (aA[0, 5] * aX_traj_6[5]) + (aA[0, 6] * aX_traj_6[6]) + (aA[0, 7] * aX_traj_6[7]) + (aB[0, 0] * aU_traj_6[0]) + (aB[0, 1] * aU_traj_6[1]) + (aB[0, 2] * aU_traj_6[2]) + (aB[0, 3] * aU_traj_6[3]) + (aB[0, 4] * aU_traj_6[4]) + (aB[0, 5] * aU_traj_6[5]);
aX_traj_7[1] := (aA[1, 0] * aX_traj_6[0]) + (aA[1, 1] * aX_traj_6[1]) + (aA[1, 2] * aX_traj_6[2]) + (aA[1, 3] * aX_traj_6[3]) + (aA[1, 4] * aX_traj_6[4]) + (aA[1, 5] * aX_traj_6[5]) + (aA[1, 6] * aX_traj_6[6]) + (aA[1, 7] * aX_traj_6[7]) + (aB[1, 0] * aU_traj_6[0]) + (aB[1, 1] * aU_traj_6[1]) + (aB[1, 2] * aU_traj_6[2]) + (aB[1, 3] * aU_traj_6[3]) + (aB[1, 4] * aU_traj_6[4]) + (aB[1, 5] * aU_traj_6[5]);
aX_traj_7[2] := (aA[2, 0] * aX_traj_6[0]) + (aA[2, 1] * aX_traj_6[1]) + (aA[2, 2] * aX_traj_6[2]) + (aA[2, 3] * aX_traj_6[3]) + (aA[2, 4] * aX_traj_6[4]) + (aA[2, 5] * aX_traj_6[5]) + (aA[2, 6] * aX_traj_6[6]) + (aA[2, 7] * aX_traj_6[7]) + (aB[2, 0] * aU_traj_6[0]) + (aB[2, 1] * aU_traj_6[1]) + (aB[2, 2] * aU_traj_6[2]) + (aB[2, 3] * aU_traj_6[3]) + (aB[2, 4] * aU_traj_6[4]) + (aB[2, 5] * aU_traj_6[5]);
aX_traj_7[3] := (aA[3, 0] * aX_traj_6[0]) + (aA[3, 1] * aX_traj_6[1]) + (aA[3, 2] * aX_traj_6[2]) + (aA[3, 3] * aX_traj_6[3]) + (aA[3, 4] * aX_traj_6[4]) + (aA[3, 5] * aX_traj_6[5]) + (aA[3, 6] * aX_traj_6[6]) + (aA[3, 7] * aX_traj_6[7]) + (aB[3, 0] * aU_traj_6[0]) + (aB[3, 1] * aU_traj_6[1]) + (aB[3, 2] * aU_traj_6[2]) + (aB[3, 3] * aU_traj_6[3]) + (aB[3, 4] * aU_traj_6[4]) + (aB[3, 5] * aU_traj_6[5]);
aX_traj_7[4] := (aA[4, 0] * aX_traj_6[0]) + (aA[4, 1] * aX_traj_6[1]) + (aA[4, 2] * aX_traj_6[2]) + (aA[4, 3] * aX_traj_6[3]) + (aA[4, 4] * aX_traj_6[4]) + (aA[4, 5] * aX_traj_6[5]) + (aA[4, 6] * aX_traj_6[6]) + (aA[4, 7] * aX_traj_6[7]) + (aB[4, 0] * aU_traj_6[0]) + (aB[4, 1] * aU_traj_6[1]) + (aB[4, 2] * aU_traj_6[2]) + (aB[4, 3] * aU_traj_6[3]) + (aB[4, 4] * aU_traj_6[4]) + (aB[4, 5] * aU_traj_6[5]);
aX_traj_7[5] := (aA[5, 0] * aX_traj_6[0]) + (aA[5, 1] * aX_traj_6[1]) + (aA[5, 2] * aX_traj_6[2]) + (aA[5, 3] * aX_traj_6[3]) + (aA[5, 4] * aX_traj_6[4]) + (aA[5, 5] * aX_traj_6[5]) + (aA[5, 6] * aX_traj_6[6]) + (aA[5, 7] * aX_traj_6[7]) + (aB[5, 0] * aU_traj_6[0]) + (aB[5, 1] * aU_traj_6[1]) + (aB[5, 2] * aU_traj_6[2]) + (aB[5, 3] * aU_traj_6[3]) + (aB[5, 4] * aU_traj_6[4]) + (aB[5, 5] * aU_traj_6[5]);
aX_traj_7[6] := (aA[6, 0] * aX_traj_6[0]) + (aA[6, 1] * aX_traj_6[1]) + (aA[6, 2] * aX_traj_6[2]) + (aA[6, 3] * aX_traj_6[3]) + (aA[6, 4] * aX_traj_6[4]) + (aA[6, 5] * aX_traj_6[5]) + (aA[6, 6] * aX_traj_6[6]) + (aA[6, 7] * aX_traj_6[7]) + (aB[6, 0] * aU_traj_6[0]) + (aB[6, 1] * aU_traj_6[1]) + (aB[6, 2] * aU_traj_6[2]) + (aB[6, 3] * aU_traj_6[3]) + (aB[6, 4] * aU_traj_6[4]) + (aB[6, 5] * aU_traj_6[5]);
aX_traj_7[7] := (aA[7, 0] * aX_traj_6[0]) + (aA[7, 1] * aX_traj_6[1]) + (aA[7, 2] * aX_traj_6[2]) + (aA[7, 3] * aX_traj_6[3]) + (aA[7, 4] * aX_traj_6[4]) + (aA[7, 5] * aX_traj_6[5]) + (aA[7, 6] * aX_traj_6[6]) + (aA[7, 7] * aX_traj_6[7]) + (aB[7, 0] * aU_traj_6[0]) + (aB[7, 1] * aU_traj_6[1]) + (aB[7, 2] * aU_traj_6[2]) + (aB[7, 3] * aU_traj_6[3]) + (aB[7, 4] * aU_traj_6[4]) + (aB[7, 5] * aU_traj_6[5]);
(* Stage 8 State Propagation from Stage 7 *)
aX_traj_8[0] := (aA[0, 0] * aX_traj_7[0]) + (aA[0, 1] * aX_traj_7[1]) + (aA[0, 2] * aX_traj_7[2]) + (aA[0, 3] * aX_traj_7[3]) + (aA[0, 4] * aX_traj_7[4]) + (aA[0, 5] * aX_traj_7[5]) + (aA[0, 6] * aX_traj_7[6]) + (aA[0, 7] * aX_traj_7[7]) + (aB[0, 0] * aU_traj_7[0]) + (aB[0, 1] * aU_traj_7[1]) + (aB[0, 2] * aU_traj_7[2]) + (aB[0, 3] * aU_traj_7[3]) + (aB[0, 4] * aU_traj_7[4]) + (aB[0, 5] * aU_traj_7[5]);
aX_traj_8[1] := (aA[1, 0] * aX_traj_7[0]) + (aA[1, 1] * aX_traj_7[1]) + (aA[1, 2] * aX_traj_7[2]) + (aA[1, 3] * aX_traj_7[3]) + (aA[1, 4] * aX_traj_7[4]) + (aA[1, 5] * aX_traj_7[5]) + (aA[1, 6] * aX_traj_7[6]) + (aA[1, 7] * aX_traj_7[7]) + (aB[1, 0] * aU_traj_7[0]) + (aB[1, 1] * aU_traj_7[1]) + (aB[1, 2] * aU_traj_7[2]) + (aB[1, 3] * aU_traj_7[3]) + (aB[1, 4] * aU_traj_7[4]) + (aB[1, 5] * aU_traj_7[5]);
aX_traj_8[2] := (aA[2, 0] * aX_traj_7[0]) + (aA[2, 1] * aX_traj_7[1]) + (aA[2, 2] * aX_traj_7[2]) + (aA[2, 3] * aX_traj_7[3]) + (aA[2, 4] * aX_traj_7[4]) + (aA[2, 5] * aX_traj_7[5]) + (aA[2, 6] * aX_traj_7[6]) + (aA[2, 7] * aX_traj_7[7]) + (aB[2, 0] * aU_traj_7[0]) + (aB[2, 1] * aU_traj_7[1]) + (aB[2, 2] * aU_traj_7[2]) + (aB[2, 3] * aU_traj_7[3]) + (aB[2, 4] * aU_traj_7[4]) + (aB[2, 5] * aU_traj_7[5]);
aX_traj_8[3] := (aA[3, 0] * aX_traj_7[0]) + (aA[3, 1] * aX_traj_7[1]) + (aA[3, 2] * aX_traj_7[2]) + (aA[3, 3] * aX_traj_7[3]) + (aA[3, 4] * aX_traj_7[4]) + (aA[3, 5] * aX_traj_7[5]) + (aA[3, 6] * aX_traj_7[6]) + (aA[3, 7] * aX_traj_7[7]) + (aB[3, 0] * aU_traj_7[0]) + (aB[3, 1] * aU_traj_7[1]) + (aB[3, 2] * aU_traj_7[2]) + (aB[3, 3] * aU_traj_7[3]) + (aB[3, 4] * aU_traj_7[4]) + (aB[3, 5] * aU_traj_7[5]);
aX_traj_8[4] := (aA[4, 0] * aX_traj_7[0]) + (aA[4, 1] * aX_traj_7[1]) + (aA[4, 2] * aX_traj_7[2]) + (aA[4, 3] * aX_traj_7[3]) + (aA[4, 4] * aX_traj_7[4]) + (aA[4, 5] * aX_traj_7[5]) + (aA[4, 6] * aX_traj_7[6]) + (aA[4, 7] * aX_traj_7[7]) + (aB[4, 0] * aU_traj_7[0]) + (aB[4, 1] * aU_traj_7[1]) + (aB[4, 2] * aU_traj_7[2]) + (aB[4, 3] * aU_traj_7[3]) + (aB[4, 4] * aU_traj_7[4]) + (aB[4, 5] * aU_traj_7[5]);
aX_traj_8[5] := (aA[5, 0] * aX_traj_7[0]) + (aA[5, 1] * aX_traj_7[1]) + (aA[5, 2] * aX_traj_7[2]) + (aA[5, 3] * aX_traj_7[3]) + (aA[5, 4] * aX_traj_7[4]) + (aA[5, 5] * aX_traj_7[5]) + (aA[5, 6] * aX_traj_7[6]) + (aA[5, 7] * aX_traj_7[7]) + (aB[5, 0] * aU_traj_7[0]) + (aB[5, 1] * aU_traj_7[1]) + (aB[5, 2] * aU_traj_7[2]) + (aB[5, 3] * aU_traj_7[3]) + (aB[5, 4] * aU_traj_7[4]) + (aB[5, 5] * aU_traj_7[5]);
aX_traj_8[6] := (aA[6, 0] * aX_traj_7[0]) + (aA[6, 1] * aX_traj_7[1]) + (aA[6, 2] * aX_traj_7[2]) + (aA[6, 3] * aX_traj_7[3]) + (aA[6, 4] * aX_traj_7[4]) + (aA[6, 5] * aX_traj_7[5]) + (aA[6, 6] * aX_traj_7[6]) + (aA[6, 7] * aX_traj_7[7]) + (aB[6, 0] * aU_traj_7[0]) + (aB[6, 1] * aU_traj_7[1]) + (aB[6, 2] * aU_traj_7[2]) + (aB[6, 3] * aU_traj_7[3]) + (aB[6, 4] * aU_traj_7[4]) + (aB[6, 5] * aU_traj_7[5]);
aX_traj_8[7] := (aA[7, 0] * aX_traj_7[0]) + (aA[7, 1] * aX_traj_7[1]) + (aA[7, 2] * aX_traj_7[2]) + (aA[7, 3] * aX_traj_7[3]) + (aA[7, 4] * aX_traj_7[4]) + (aA[7, 5] * aX_traj_7[5]) + (aA[7, 6] * aX_traj_7[6]) + (aA[7, 7] * aX_traj_7[7]) + (aB[7, 0] * aU_traj_7[0]) + (aB[7, 1] * aU_traj_7[1]) + (aB[7, 2] * aU_traj_7[2]) + (aB[7, 3] * aU_traj_7[3]) + (aB[7, 4] * aU_traj_7[4]) + (aB[7, 5] * aU_traj_7[5]);

(* Iteration 1: Terminal Adjoint Costate Vector lambda_8 = aP * (aX_traj_8 - aX_ref_8) *)
aLambda_8[0] := (aP[0, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[0, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[0, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[0, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[0, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[0, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[0, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[0, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[1] := (aP[1, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[1, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[1, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[1, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[1, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[1, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[1, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[1, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[2] := (aP[2, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[2, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[2, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[2, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[2, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[2, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[2, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[2, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[3] := (aP[3, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[3, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[3, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[3, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[3, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[3, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[3, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[3, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[4] := (aP[4, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[4, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[4, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[4, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[4, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[4, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[4, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[4, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[5] := (aP[5, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[5, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[5, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[5, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[5, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[5, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[5, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[5, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[6] := (aP[6, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[6, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[6, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[6, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[6, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[6, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[6, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[6, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[7] := (aP[7, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[7, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[7, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[7, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[7, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[7, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[7, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[7, 7] * (aX_traj_8[7] - aX_ref_8[7]));

(* Iteration 1: Backward Adjoint Costate Recurrence across Stages 7 down to 0 *)
(* Adjoint Costate Vector Stage 7 from Stage 8 *)
aLambda_7[0] := (aA[0, 0] * aLambda_8[0]) + (aA[1, 0] * aLambda_8[1]) + (aA[2, 0] * aLambda_8[2]) + (aA[3, 0] * aLambda_8[3]) + (aA[4, 0] * aLambda_8[4]) + (aA[5, 0] * aLambda_8[5]) + (aA[6, 0] * aLambda_8[6]) + (aA[7, 0] * aLambda_8[7]) + (aQ[0, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[0, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[0, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[0, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[0, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[0, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[0, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[0, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[1] := (aA[0, 1] * aLambda_8[0]) + (aA[1, 1] * aLambda_8[1]) + (aA[2, 1] * aLambda_8[2]) + (aA[3, 1] * aLambda_8[3]) + (aA[4, 1] * aLambda_8[4]) + (aA[5, 1] * aLambda_8[5]) + (aA[6, 1] * aLambda_8[6]) + (aA[7, 1] * aLambda_8[7]) + (aQ[1, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[1, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[1, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[1, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[1, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[1, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[1, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[1, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[2] := (aA[0, 2] * aLambda_8[0]) + (aA[1, 2] * aLambda_8[1]) + (aA[2, 2] * aLambda_8[2]) + (aA[3, 2] * aLambda_8[3]) + (aA[4, 2] * aLambda_8[4]) + (aA[5, 2] * aLambda_8[5]) + (aA[6, 2] * aLambda_8[6]) + (aA[7, 2] * aLambda_8[7]) + (aQ[2, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[2, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[2, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[2, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[2, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[2, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[2, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[2, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[3] := (aA[0, 3] * aLambda_8[0]) + (aA[1, 3] * aLambda_8[1]) + (aA[2, 3] * aLambda_8[2]) + (aA[3, 3] * aLambda_8[3]) + (aA[4, 3] * aLambda_8[4]) + (aA[5, 3] * aLambda_8[5]) + (aA[6, 3] * aLambda_8[6]) + (aA[7, 3] * aLambda_8[7]) + (aQ[3, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[3, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[3, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[3, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[3, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[3, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[3, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[3, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[4] := (aA[0, 4] * aLambda_8[0]) + (aA[1, 4] * aLambda_8[1]) + (aA[2, 4] * aLambda_8[2]) + (aA[3, 4] * aLambda_8[3]) + (aA[4, 4] * aLambda_8[4]) + (aA[5, 4] * aLambda_8[5]) + (aA[6, 4] * aLambda_8[6]) + (aA[7, 4] * aLambda_8[7]) + (aQ[4, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[4, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[4, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[4, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[4, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[4, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[4, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[4, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[5] := (aA[0, 5] * aLambda_8[0]) + (aA[1, 5] * aLambda_8[1]) + (aA[2, 5] * aLambda_8[2]) + (aA[3, 5] * aLambda_8[3]) + (aA[4, 5] * aLambda_8[4]) + (aA[5, 5] * aLambda_8[5]) + (aA[6, 5] * aLambda_8[6]) + (aA[7, 5] * aLambda_8[7]) + (aQ[5, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[5, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[5, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[5, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[5, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[5, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[5, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[5, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[6] := (aA[0, 6] * aLambda_8[0]) + (aA[1, 6] * aLambda_8[1]) + (aA[2, 6] * aLambda_8[2]) + (aA[3, 6] * aLambda_8[3]) + (aA[4, 6] * aLambda_8[4]) + (aA[5, 6] * aLambda_8[5]) + (aA[6, 6] * aLambda_8[6]) + (aA[7, 6] * aLambda_8[7]) + (aQ[6, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[6, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[6, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[6, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[6, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[6, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[6, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[6, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[7] := (aA[0, 7] * aLambda_8[0]) + (aA[1, 7] * aLambda_8[1]) + (aA[2, 7] * aLambda_8[2]) + (aA[3, 7] * aLambda_8[3]) + (aA[4, 7] * aLambda_8[4]) + (aA[5, 7] * aLambda_8[5]) + (aA[6, 7] * aLambda_8[6]) + (aA[7, 7] * aLambda_8[7]) + (aQ[7, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[7, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[7, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[7, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[7, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[7, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[7, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[7, 7] * (aX_traj_8[7] - aX_ref_8[7]));
(* Adjoint Costate Vector Stage 6 from Stage 7 *)
aLambda_6[0] := (aA[0, 0] * aLambda_7[0]) + (aA[1, 0] * aLambda_7[1]) + (aA[2, 0] * aLambda_7[2]) + (aA[3, 0] * aLambda_7[3]) + (aA[4, 0] * aLambda_7[4]) + (aA[5, 0] * aLambda_7[5]) + (aA[6, 0] * aLambda_7[6]) + (aA[7, 0] * aLambda_7[7]) + (aQ[0, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[0, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[0, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[0, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[0, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[0, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[0, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[0, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[1] := (aA[0, 1] * aLambda_7[0]) + (aA[1, 1] * aLambda_7[1]) + (aA[2, 1] * aLambda_7[2]) + (aA[3, 1] * aLambda_7[3]) + (aA[4, 1] * aLambda_7[4]) + (aA[5, 1] * aLambda_7[5]) + (aA[6, 1] * aLambda_7[6]) + (aA[7, 1] * aLambda_7[7]) + (aQ[1, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[1, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[1, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[1, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[1, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[1, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[1, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[1, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[2] := (aA[0, 2] * aLambda_7[0]) + (aA[1, 2] * aLambda_7[1]) + (aA[2, 2] * aLambda_7[2]) + (aA[3, 2] * aLambda_7[3]) + (aA[4, 2] * aLambda_7[4]) + (aA[5, 2] * aLambda_7[5]) + (aA[6, 2] * aLambda_7[6]) + (aA[7, 2] * aLambda_7[7]) + (aQ[2, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[2, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[2, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[2, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[2, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[2, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[2, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[2, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[3] := (aA[0, 3] * aLambda_7[0]) + (aA[1, 3] * aLambda_7[1]) + (aA[2, 3] * aLambda_7[2]) + (aA[3, 3] * aLambda_7[3]) + (aA[4, 3] * aLambda_7[4]) + (aA[5, 3] * aLambda_7[5]) + (aA[6, 3] * aLambda_7[6]) + (aA[7, 3] * aLambda_7[7]) + (aQ[3, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[3, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[3, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[3, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[3, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[3, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[3, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[3, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[4] := (aA[0, 4] * aLambda_7[0]) + (aA[1, 4] * aLambda_7[1]) + (aA[2, 4] * aLambda_7[2]) + (aA[3, 4] * aLambda_7[3]) + (aA[4, 4] * aLambda_7[4]) + (aA[5, 4] * aLambda_7[5]) + (aA[6, 4] * aLambda_7[6]) + (aA[7, 4] * aLambda_7[7]) + (aQ[4, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[4, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[4, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[4, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[4, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[4, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[4, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[4, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[5] := (aA[0, 5] * aLambda_7[0]) + (aA[1, 5] * aLambda_7[1]) + (aA[2, 5] * aLambda_7[2]) + (aA[3, 5] * aLambda_7[3]) + (aA[4, 5] * aLambda_7[4]) + (aA[5, 5] * aLambda_7[5]) + (aA[6, 5] * aLambda_7[6]) + (aA[7, 5] * aLambda_7[7]) + (aQ[5, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[5, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[5, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[5, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[5, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[5, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[5, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[5, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[6] := (aA[0, 6] * aLambda_7[0]) + (aA[1, 6] * aLambda_7[1]) + (aA[2, 6] * aLambda_7[2]) + (aA[3, 6] * aLambda_7[3]) + (aA[4, 6] * aLambda_7[4]) + (aA[5, 6] * aLambda_7[5]) + (aA[6, 6] * aLambda_7[6]) + (aA[7, 6] * aLambda_7[7]) + (aQ[6, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[6, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[6, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[6, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[6, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[6, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[6, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[6, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[7] := (aA[0, 7] * aLambda_7[0]) + (aA[1, 7] * aLambda_7[1]) + (aA[2, 7] * aLambda_7[2]) + (aA[3, 7] * aLambda_7[3]) + (aA[4, 7] * aLambda_7[4]) + (aA[5, 7] * aLambda_7[5]) + (aA[6, 7] * aLambda_7[6]) + (aA[7, 7] * aLambda_7[7]) + (aQ[7, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[7, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[7, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[7, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[7, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[7, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[7, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[7, 7] * (aX_traj_7[7] - aX_ref_7[7]));
(* Adjoint Costate Vector Stage 5 from Stage 6 *)
aLambda_5[0] := (aA[0, 0] * aLambda_6[0]) + (aA[1, 0] * aLambda_6[1]) + (aA[2, 0] * aLambda_6[2]) + (aA[3, 0] * aLambda_6[3]) + (aA[4, 0] * aLambda_6[4]) + (aA[5, 0] * aLambda_6[5]) + (aA[6, 0] * aLambda_6[6]) + (aA[7, 0] * aLambda_6[7]) + (aQ[0, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[0, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[0, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[0, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[0, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[0, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[0, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[0, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[1] := (aA[0, 1] * aLambda_6[0]) + (aA[1, 1] * aLambda_6[1]) + (aA[2, 1] * aLambda_6[2]) + (aA[3, 1] * aLambda_6[3]) + (aA[4, 1] * aLambda_6[4]) + (aA[5, 1] * aLambda_6[5]) + (aA[6, 1] * aLambda_6[6]) + (aA[7, 1] * aLambda_6[7]) + (aQ[1, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[1, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[1, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[1, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[1, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[1, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[1, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[1, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[2] := (aA[0, 2] * aLambda_6[0]) + (aA[1, 2] * aLambda_6[1]) + (aA[2, 2] * aLambda_6[2]) + (aA[3, 2] * aLambda_6[3]) + (aA[4, 2] * aLambda_6[4]) + (aA[5, 2] * aLambda_6[5]) + (aA[6, 2] * aLambda_6[6]) + (aA[7, 2] * aLambda_6[7]) + (aQ[2, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[2, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[2, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[2, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[2, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[2, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[2, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[2, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[3] := (aA[0, 3] * aLambda_6[0]) + (aA[1, 3] * aLambda_6[1]) + (aA[2, 3] * aLambda_6[2]) + (aA[3, 3] * aLambda_6[3]) + (aA[4, 3] * aLambda_6[4]) + (aA[5, 3] * aLambda_6[5]) + (aA[6, 3] * aLambda_6[6]) + (aA[7, 3] * aLambda_6[7]) + (aQ[3, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[3, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[3, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[3, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[3, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[3, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[3, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[3, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[4] := (aA[0, 4] * aLambda_6[0]) + (aA[1, 4] * aLambda_6[1]) + (aA[2, 4] * aLambda_6[2]) + (aA[3, 4] * aLambda_6[3]) + (aA[4, 4] * aLambda_6[4]) + (aA[5, 4] * aLambda_6[5]) + (aA[6, 4] * aLambda_6[6]) + (aA[7, 4] * aLambda_6[7]) + (aQ[4, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[4, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[4, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[4, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[4, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[4, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[4, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[4, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[5] := (aA[0, 5] * aLambda_6[0]) + (aA[1, 5] * aLambda_6[1]) + (aA[2, 5] * aLambda_6[2]) + (aA[3, 5] * aLambda_6[3]) + (aA[4, 5] * aLambda_6[4]) + (aA[5, 5] * aLambda_6[5]) + (aA[6, 5] * aLambda_6[6]) + (aA[7, 5] * aLambda_6[7]) + (aQ[5, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[5, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[5, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[5, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[5, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[5, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[5, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[5, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[6] := (aA[0, 6] * aLambda_6[0]) + (aA[1, 6] * aLambda_6[1]) + (aA[2, 6] * aLambda_6[2]) + (aA[3, 6] * aLambda_6[3]) + (aA[4, 6] * aLambda_6[4]) + (aA[5, 6] * aLambda_6[5]) + (aA[6, 6] * aLambda_6[6]) + (aA[7, 6] * aLambda_6[7]) + (aQ[6, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[6, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[6, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[6, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[6, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[6, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[6, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[6, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[7] := (aA[0, 7] * aLambda_6[0]) + (aA[1, 7] * aLambda_6[1]) + (aA[2, 7] * aLambda_6[2]) + (aA[3, 7] * aLambda_6[3]) + (aA[4, 7] * aLambda_6[4]) + (aA[5, 7] * aLambda_6[5]) + (aA[6, 7] * aLambda_6[6]) + (aA[7, 7] * aLambda_6[7]) + (aQ[7, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[7, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[7, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[7, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[7, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[7, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[7, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[7, 7] * (aX_traj_6[7] - aX_ref_6[7]));
(* Adjoint Costate Vector Stage 4 from Stage 5 *)
aLambda_4[0] := (aA[0, 0] * aLambda_5[0]) + (aA[1, 0] * aLambda_5[1]) + (aA[2, 0] * aLambda_5[2]) + (aA[3, 0] * aLambda_5[3]) + (aA[4, 0] * aLambda_5[4]) + (aA[5, 0] * aLambda_5[5]) + (aA[6, 0] * aLambda_5[6]) + (aA[7, 0] * aLambda_5[7]) + (aQ[0, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[0, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[0, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[0, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[0, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[0, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[0, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[0, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[1] := (aA[0, 1] * aLambda_5[0]) + (aA[1, 1] * aLambda_5[1]) + (aA[2, 1] * aLambda_5[2]) + (aA[3, 1] * aLambda_5[3]) + (aA[4, 1] * aLambda_5[4]) + (aA[5, 1] * aLambda_5[5]) + (aA[6, 1] * aLambda_5[6]) + (aA[7, 1] * aLambda_5[7]) + (aQ[1, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[1, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[1, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[1, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[1, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[1, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[1, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[1, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[2] := (aA[0, 2] * aLambda_5[0]) + (aA[1, 2] * aLambda_5[1]) + (aA[2, 2] * aLambda_5[2]) + (aA[3, 2] * aLambda_5[3]) + (aA[4, 2] * aLambda_5[4]) + (aA[5, 2] * aLambda_5[5]) + (aA[6, 2] * aLambda_5[6]) + (aA[7, 2] * aLambda_5[7]) + (aQ[2, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[2, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[2, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[2, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[2, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[2, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[2, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[2, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[3] := (aA[0, 3] * aLambda_5[0]) + (aA[1, 3] * aLambda_5[1]) + (aA[2, 3] * aLambda_5[2]) + (aA[3, 3] * aLambda_5[3]) + (aA[4, 3] * aLambda_5[4]) + (aA[5, 3] * aLambda_5[5]) + (aA[6, 3] * aLambda_5[6]) + (aA[7, 3] * aLambda_5[7]) + (aQ[3, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[3, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[3, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[3, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[3, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[3, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[3, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[3, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[4] := (aA[0, 4] * aLambda_5[0]) + (aA[1, 4] * aLambda_5[1]) + (aA[2, 4] * aLambda_5[2]) + (aA[3, 4] * aLambda_5[3]) + (aA[4, 4] * aLambda_5[4]) + (aA[5, 4] * aLambda_5[5]) + (aA[6, 4] * aLambda_5[6]) + (aA[7, 4] * aLambda_5[7]) + (aQ[4, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[4, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[4, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[4, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[4, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[4, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[4, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[4, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[5] := (aA[0, 5] * aLambda_5[0]) + (aA[1, 5] * aLambda_5[1]) + (aA[2, 5] * aLambda_5[2]) + (aA[3, 5] * aLambda_5[3]) + (aA[4, 5] * aLambda_5[4]) + (aA[5, 5] * aLambda_5[5]) + (aA[6, 5] * aLambda_5[6]) + (aA[7, 5] * aLambda_5[7]) + (aQ[5, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[5, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[5, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[5, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[5, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[5, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[5, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[5, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[6] := (aA[0, 6] * aLambda_5[0]) + (aA[1, 6] * aLambda_5[1]) + (aA[2, 6] * aLambda_5[2]) + (aA[3, 6] * aLambda_5[3]) + (aA[4, 6] * aLambda_5[4]) + (aA[5, 6] * aLambda_5[5]) + (aA[6, 6] * aLambda_5[6]) + (aA[7, 6] * aLambda_5[7]) + (aQ[6, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[6, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[6, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[6, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[6, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[6, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[6, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[6, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[7] := (aA[0, 7] * aLambda_5[0]) + (aA[1, 7] * aLambda_5[1]) + (aA[2, 7] * aLambda_5[2]) + (aA[3, 7] * aLambda_5[3]) + (aA[4, 7] * aLambda_5[4]) + (aA[5, 7] * aLambda_5[5]) + (aA[6, 7] * aLambda_5[6]) + (aA[7, 7] * aLambda_5[7]) + (aQ[7, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[7, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[7, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[7, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[7, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[7, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[7, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[7, 7] * (aX_traj_5[7] - aX_ref_5[7]));
(* Adjoint Costate Vector Stage 3 from Stage 4 *)
aLambda_3[0] := (aA[0, 0] * aLambda_4[0]) + (aA[1, 0] * aLambda_4[1]) + (aA[2, 0] * aLambda_4[2]) + (aA[3, 0] * aLambda_4[3]) + (aA[4, 0] * aLambda_4[4]) + (aA[5, 0] * aLambda_4[5]) + (aA[6, 0] * aLambda_4[6]) + (aA[7, 0] * aLambda_4[7]) + (aQ[0, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[0, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[0, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[0, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[0, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[0, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[0, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[0, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[1] := (aA[0, 1] * aLambda_4[0]) + (aA[1, 1] * aLambda_4[1]) + (aA[2, 1] * aLambda_4[2]) + (aA[3, 1] * aLambda_4[3]) + (aA[4, 1] * aLambda_4[4]) + (aA[5, 1] * aLambda_4[5]) + (aA[6, 1] * aLambda_4[6]) + (aA[7, 1] * aLambda_4[7]) + (aQ[1, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[1, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[1, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[1, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[1, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[1, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[1, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[1, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[2] := (aA[0, 2] * aLambda_4[0]) + (aA[1, 2] * aLambda_4[1]) + (aA[2, 2] * aLambda_4[2]) + (aA[3, 2] * aLambda_4[3]) + (aA[4, 2] * aLambda_4[4]) + (aA[5, 2] * aLambda_4[5]) + (aA[6, 2] * aLambda_4[6]) + (aA[7, 2] * aLambda_4[7]) + (aQ[2, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[2, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[2, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[2, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[2, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[2, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[2, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[2, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[3] := (aA[0, 3] * aLambda_4[0]) + (aA[1, 3] * aLambda_4[1]) + (aA[2, 3] * aLambda_4[2]) + (aA[3, 3] * aLambda_4[3]) + (aA[4, 3] * aLambda_4[4]) + (aA[5, 3] * aLambda_4[5]) + (aA[6, 3] * aLambda_4[6]) + (aA[7, 3] * aLambda_4[7]) + (aQ[3, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[3, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[3, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[3, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[3, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[3, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[3, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[3, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[4] := (aA[0, 4] * aLambda_4[0]) + (aA[1, 4] * aLambda_4[1]) + (aA[2, 4] * aLambda_4[2]) + (aA[3, 4] * aLambda_4[3]) + (aA[4, 4] * aLambda_4[4]) + (aA[5, 4] * aLambda_4[5]) + (aA[6, 4] * aLambda_4[6]) + (aA[7, 4] * aLambda_4[7]) + (aQ[4, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[4, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[4, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[4, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[4, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[4, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[4, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[4, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[5] := (aA[0, 5] * aLambda_4[0]) + (aA[1, 5] * aLambda_4[1]) + (aA[2, 5] * aLambda_4[2]) + (aA[3, 5] * aLambda_4[3]) + (aA[4, 5] * aLambda_4[4]) + (aA[5, 5] * aLambda_4[5]) + (aA[6, 5] * aLambda_4[6]) + (aA[7, 5] * aLambda_4[7]) + (aQ[5, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[5, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[5, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[5, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[5, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[5, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[5, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[5, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[6] := (aA[0, 6] * aLambda_4[0]) + (aA[1, 6] * aLambda_4[1]) + (aA[2, 6] * aLambda_4[2]) + (aA[3, 6] * aLambda_4[3]) + (aA[4, 6] * aLambda_4[4]) + (aA[5, 6] * aLambda_4[5]) + (aA[6, 6] * aLambda_4[6]) + (aA[7, 6] * aLambda_4[7]) + (aQ[6, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[6, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[6, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[6, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[6, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[6, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[6, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[6, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[7] := (aA[0, 7] * aLambda_4[0]) + (aA[1, 7] * aLambda_4[1]) + (aA[2, 7] * aLambda_4[2]) + (aA[3, 7] * aLambda_4[3]) + (aA[4, 7] * aLambda_4[4]) + (aA[5, 7] * aLambda_4[5]) + (aA[6, 7] * aLambda_4[6]) + (aA[7, 7] * aLambda_4[7]) + (aQ[7, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[7, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[7, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[7, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[7, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[7, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[7, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[7, 7] * (aX_traj_4[7] - aX_ref_4[7]));
(* Adjoint Costate Vector Stage 2 from Stage 3 *)
aLambda_2[0] := (aA[0, 0] * aLambda_3[0]) + (aA[1, 0] * aLambda_3[1]) + (aA[2, 0] * aLambda_3[2]) + (aA[3, 0] * aLambda_3[3]) + (aA[4, 0] * aLambda_3[4]) + (aA[5, 0] * aLambda_3[5]) + (aA[6, 0] * aLambda_3[6]) + (aA[7, 0] * aLambda_3[7]) + (aQ[0, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[0, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[0, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[0, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[0, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[0, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[0, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[0, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[1] := (aA[0, 1] * aLambda_3[0]) + (aA[1, 1] * aLambda_3[1]) + (aA[2, 1] * aLambda_3[2]) + (aA[3, 1] * aLambda_3[3]) + (aA[4, 1] * aLambda_3[4]) + (aA[5, 1] * aLambda_3[5]) + (aA[6, 1] * aLambda_3[6]) + (aA[7, 1] * aLambda_3[7]) + (aQ[1, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[1, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[1, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[1, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[1, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[1, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[1, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[1, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[2] := (aA[0, 2] * aLambda_3[0]) + (aA[1, 2] * aLambda_3[1]) + (aA[2, 2] * aLambda_3[2]) + (aA[3, 2] * aLambda_3[3]) + (aA[4, 2] * aLambda_3[4]) + (aA[5, 2] * aLambda_3[5]) + (aA[6, 2] * aLambda_3[6]) + (aA[7, 2] * aLambda_3[7]) + (aQ[2, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[2, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[2, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[2, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[2, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[2, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[2, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[2, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[3] := (aA[0, 3] * aLambda_3[0]) + (aA[1, 3] * aLambda_3[1]) + (aA[2, 3] * aLambda_3[2]) + (aA[3, 3] * aLambda_3[3]) + (aA[4, 3] * aLambda_3[4]) + (aA[5, 3] * aLambda_3[5]) + (aA[6, 3] * aLambda_3[6]) + (aA[7, 3] * aLambda_3[7]) + (aQ[3, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[3, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[3, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[3, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[3, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[3, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[3, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[3, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[4] := (aA[0, 4] * aLambda_3[0]) + (aA[1, 4] * aLambda_3[1]) + (aA[2, 4] * aLambda_3[2]) + (aA[3, 4] * aLambda_3[3]) + (aA[4, 4] * aLambda_3[4]) + (aA[5, 4] * aLambda_3[5]) + (aA[6, 4] * aLambda_3[6]) + (aA[7, 4] * aLambda_3[7]) + (aQ[4, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[4, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[4, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[4, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[4, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[4, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[4, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[4, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[5] := (aA[0, 5] * aLambda_3[0]) + (aA[1, 5] * aLambda_3[1]) + (aA[2, 5] * aLambda_3[2]) + (aA[3, 5] * aLambda_3[3]) + (aA[4, 5] * aLambda_3[4]) + (aA[5, 5] * aLambda_3[5]) + (aA[6, 5] * aLambda_3[6]) + (aA[7, 5] * aLambda_3[7]) + (aQ[5, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[5, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[5, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[5, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[5, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[5, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[5, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[5, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[6] := (aA[0, 6] * aLambda_3[0]) + (aA[1, 6] * aLambda_3[1]) + (aA[2, 6] * aLambda_3[2]) + (aA[3, 6] * aLambda_3[3]) + (aA[4, 6] * aLambda_3[4]) + (aA[5, 6] * aLambda_3[5]) + (aA[6, 6] * aLambda_3[6]) + (aA[7, 6] * aLambda_3[7]) + (aQ[6, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[6, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[6, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[6, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[6, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[6, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[6, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[6, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[7] := (aA[0, 7] * aLambda_3[0]) + (aA[1, 7] * aLambda_3[1]) + (aA[2, 7] * aLambda_3[2]) + (aA[3, 7] * aLambda_3[3]) + (aA[4, 7] * aLambda_3[4]) + (aA[5, 7] * aLambda_3[5]) + (aA[6, 7] * aLambda_3[6]) + (aA[7, 7] * aLambda_3[7]) + (aQ[7, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[7, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[7, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[7, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[7, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[7, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[7, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[7, 7] * (aX_traj_3[7] - aX_ref_3[7]));
(* Adjoint Costate Vector Stage 1 from Stage 2 *)
aLambda_1[0] := (aA[0, 0] * aLambda_2[0]) + (aA[1, 0] * aLambda_2[1]) + (aA[2, 0] * aLambda_2[2]) + (aA[3, 0] * aLambda_2[3]) + (aA[4, 0] * aLambda_2[4]) + (aA[5, 0] * aLambda_2[5]) + (aA[6, 0] * aLambda_2[6]) + (aA[7, 0] * aLambda_2[7]) + (aQ[0, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[0, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[0, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[0, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[0, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[0, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[0, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[0, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[1] := (aA[0, 1] * aLambda_2[0]) + (aA[1, 1] * aLambda_2[1]) + (aA[2, 1] * aLambda_2[2]) + (aA[3, 1] * aLambda_2[3]) + (aA[4, 1] * aLambda_2[4]) + (aA[5, 1] * aLambda_2[5]) + (aA[6, 1] * aLambda_2[6]) + (aA[7, 1] * aLambda_2[7]) + (aQ[1, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[1, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[1, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[1, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[1, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[1, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[1, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[1, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[2] := (aA[0, 2] * aLambda_2[0]) + (aA[1, 2] * aLambda_2[1]) + (aA[2, 2] * aLambda_2[2]) + (aA[3, 2] * aLambda_2[3]) + (aA[4, 2] * aLambda_2[4]) + (aA[5, 2] * aLambda_2[5]) + (aA[6, 2] * aLambda_2[6]) + (aA[7, 2] * aLambda_2[7]) + (aQ[2, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[2, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[2, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[2, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[2, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[2, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[2, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[2, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[3] := (aA[0, 3] * aLambda_2[0]) + (aA[1, 3] * aLambda_2[1]) + (aA[2, 3] * aLambda_2[2]) + (aA[3, 3] * aLambda_2[3]) + (aA[4, 3] * aLambda_2[4]) + (aA[5, 3] * aLambda_2[5]) + (aA[6, 3] * aLambda_2[6]) + (aA[7, 3] * aLambda_2[7]) + (aQ[3, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[3, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[3, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[3, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[3, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[3, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[3, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[3, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[4] := (aA[0, 4] * aLambda_2[0]) + (aA[1, 4] * aLambda_2[1]) + (aA[2, 4] * aLambda_2[2]) + (aA[3, 4] * aLambda_2[3]) + (aA[4, 4] * aLambda_2[4]) + (aA[5, 4] * aLambda_2[5]) + (aA[6, 4] * aLambda_2[6]) + (aA[7, 4] * aLambda_2[7]) + (aQ[4, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[4, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[4, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[4, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[4, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[4, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[4, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[4, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[5] := (aA[0, 5] * aLambda_2[0]) + (aA[1, 5] * aLambda_2[1]) + (aA[2, 5] * aLambda_2[2]) + (aA[3, 5] * aLambda_2[3]) + (aA[4, 5] * aLambda_2[4]) + (aA[5, 5] * aLambda_2[5]) + (aA[6, 5] * aLambda_2[6]) + (aA[7, 5] * aLambda_2[7]) + (aQ[5, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[5, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[5, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[5, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[5, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[5, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[5, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[5, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[6] := (aA[0, 6] * aLambda_2[0]) + (aA[1, 6] * aLambda_2[1]) + (aA[2, 6] * aLambda_2[2]) + (aA[3, 6] * aLambda_2[3]) + (aA[4, 6] * aLambda_2[4]) + (aA[5, 6] * aLambda_2[5]) + (aA[6, 6] * aLambda_2[6]) + (aA[7, 6] * aLambda_2[7]) + (aQ[6, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[6, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[6, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[6, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[6, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[6, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[6, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[6, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[7] := (aA[0, 7] * aLambda_2[0]) + (aA[1, 7] * aLambda_2[1]) + (aA[2, 7] * aLambda_2[2]) + (aA[3, 7] * aLambda_2[3]) + (aA[4, 7] * aLambda_2[4]) + (aA[5, 7] * aLambda_2[5]) + (aA[6, 7] * aLambda_2[6]) + (aA[7, 7] * aLambda_2[7]) + (aQ[7, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[7, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[7, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[7, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[7, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[7, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[7, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[7, 7] * (aX_traj_2[7] - aX_ref_2[7]));
(* Adjoint Costate Vector Stage 0 from Stage 1 *)
aLambda_0[0] := (aA[0, 0] * aLambda_1[0]) + (aA[1, 0] * aLambda_1[1]) + (aA[2, 0] * aLambda_1[2]) + (aA[3, 0] * aLambda_1[3]) + (aA[4, 0] * aLambda_1[4]) + (aA[5, 0] * aLambda_1[5]) + (aA[6, 0] * aLambda_1[6]) + (aA[7, 0] * aLambda_1[7]) + (aQ[0, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[0, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[0, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[0, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[0, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[0, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[0, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[0, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[1] := (aA[0, 1] * aLambda_1[0]) + (aA[1, 1] * aLambda_1[1]) + (aA[2, 1] * aLambda_1[2]) + (aA[3, 1] * aLambda_1[3]) + (aA[4, 1] * aLambda_1[4]) + (aA[5, 1] * aLambda_1[5]) + (aA[6, 1] * aLambda_1[6]) + (aA[7, 1] * aLambda_1[7]) + (aQ[1, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[1, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[1, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[1, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[1, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[1, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[1, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[1, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[2] := (aA[0, 2] * aLambda_1[0]) + (aA[1, 2] * aLambda_1[1]) + (aA[2, 2] * aLambda_1[2]) + (aA[3, 2] * aLambda_1[3]) + (aA[4, 2] * aLambda_1[4]) + (aA[5, 2] * aLambda_1[5]) + (aA[6, 2] * aLambda_1[6]) + (aA[7, 2] * aLambda_1[7]) + (aQ[2, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[2, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[2, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[2, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[2, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[2, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[2, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[2, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[3] := (aA[0, 3] * aLambda_1[0]) + (aA[1, 3] * aLambda_1[1]) + (aA[2, 3] * aLambda_1[2]) + (aA[3, 3] * aLambda_1[3]) + (aA[4, 3] * aLambda_1[4]) + (aA[5, 3] * aLambda_1[5]) + (aA[6, 3] * aLambda_1[6]) + (aA[7, 3] * aLambda_1[7]) + (aQ[3, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[3, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[3, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[3, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[3, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[3, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[3, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[3, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[4] := (aA[0, 4] * aLambda_1[0]) + (aA[1, 4] * aLambda_1[1]) + (aA[2, 4] * aLambda_1[2]) + (aA[3, 4] * aLambda_1[3]) + (aA[4, 4] * aLambda_1[4]) + (aA[5, 4] * aLambda_1[5]) + (aA[6, 4] * aLambda_1[6]) + (aA[7, 4] * aLambda_1[7]) + (aQ[4, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[4, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[4, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[4, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[4, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[4, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[4, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[4, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[5] := (aA[0, 5] * aLambda_1[0]) + (aA[1, 5] * aLambda_1[1]) + (aA[2, 5] * aLambda_1[2]) + (aA[3, 5] * aLambda_1[3]) + (aA[4, 5] * aLambda_1[4]) + (aA[5, 5] * aLambda_1[5]) + (aA[6, 5] * aLambda_1[6]) + (aA[7, 5] * aLambda_1[7]) + (aQ[5, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[5, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[5, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[5, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[5, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[5, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[5, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[5, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[6] := (aA[0, 6] * aLambda_1[0]) + (aA[1, 6] * aLambda_1[1]) + (aA[2, 6] * aLambda_1[2]) + (aA[3, 6] * aLambda_1[3]) + (aA[4, 6] * aLambda_1[4]) + (aA[5, 6] * aLambda_1[5]) + (aA[6, 6] * aLambda_1[6]) + (aA[7, 6] * aLambda_1[7]) + (aQ[6, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[6, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[6, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[6, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[6, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[6, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[6, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[6, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[7] := (aA[0, 7] * aLambda_1[0]) + (aA[1, 7] * aLambda_1[1]) + (aA[2, 7] * aLambda_1[2]) + (aA[3, 7] * aLambda_1[3]) + (aA[4, 7] * aLambda_1[4]) + (aA[5, 7] * aLambda_1[5]) + (aA[6, 7] * aLambda_1[6]) + (aA[7, 7] * aLambda_1[7]) + (aQ[7, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[7, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[7, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[7, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[7, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[7, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[7, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[7, 7] * (aX_traj_1[7] - aX_ref_1[7]));

(* Iteration 1: Control Objective Gradient, Slew Projection & Box Clamping Stages 0 to 7 *)
(* Stage 0 Control Gradient & Actuator Updates *)
aGrad_0[0] := (aB[0, 0] * aLambda_0[0]) + (aB[1, 0] * aLambda_0[1]) + (aB[2, 0] * aLambda_0[2]) + (aB[3, 0] * aLambda_0[3]) + (aB[4, 0] * aLambda_0[4]) + (aB[5, 0] * aLambda_0[5]) + (aB[6, 0] * aLambda_0[6]) + (aB[7, 0] * aLambda_0[7]) + (aR[0, 0] * (aU_traj_0[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_0[0] - aU_prev[0]));
rTrialControl := aU_traj_0[0] - (rMPC_AlphaStep * aGrad_0[0]);
IF rTrialControl > (aU_prev[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_prev[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_prev[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_prev[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_0[0] := rTrialControl;
aGrad_0[1] := (aB[0, 1] * aLambda_0[0]) + (aB[1, 1] * aLambda_0[1]) + (aB[2, 1] * aLambda_0[2]) + (aB[3, 1] * aLambda_0[3]) + (aB[4, 1] * aLambda_0[4]) + (aB[5, 1] * aLambda_0[5]) + (aB[6, 1] * aLambda_0[6]) + (aB[7, 1] * aLambda_0[7]) + (aR[1, 1] * (aU_traj_0[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_0[1] - aU_prev[1]));
rTrialControl := aU_traj_0[1] - (rMPC_AlphaStep * aGrad_0[1]);
IF rTrialControl > (aU_prev[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_prev[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_prev[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_prev[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_0[1] := rTrialControl;
aGrad_0[2] := (aB[0, 2] * aLambda_0[0]) + (aB[1, 2] * aLambda_0[1]) + (aB[2, 2] * aLambda_0[2]) + (aB[3, 2] * aLambda_0[3]) + (aB[4, 2] * aLambda_0[4]) + (aB[5, 2] * aLambda_0[5]) + (aB[6, 2] * aLambda_0[6]) + (aB[7, 2] * aLambda_0[7]) + (aR[2, 2] * (aU_traj_0[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_0[2] - aU_prev[2]));
rTrialControl := aU_traj_0[2] - (rMPC_AlphaStep * aGrad_0[2]);
IF rTrialControl > (aU_prev[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_prev[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_prev[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_prev[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_0[2] := rTrialControl;
aGrad_0[3] := (aB[0, 3] * aLambda_0[0]) + (aB[1, 3] * aLambda_0[1]) + (aB[2, 3] * aLambda_0[2]) + (aB[3, 3] * aLambda_0[3]) + (aB[4, 3] * aLambda_0[4]) + (aB[5, 3] * aLambda_0[5]) + (aB[6, 3] * aLambda_0[6]) + (aB[7, 3] * aLambda_0[7]) + (aR[3, 3] * (aU_traj_0[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_0[3] - aU_prev[3]));
rTrialControl := aU_traj_0[3] - (rMPC_AlphaStep * aGrad_0[3]);
IF rTrialControl > (aU_prev[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_prev[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_prev[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_prev[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_0[3] := rTrialControl;
aGrad_0[4] := (aB[0, 4] * aLambda_0[0]) + (aB[1, 4] * aLambda_0[1]) + (aB[2, 4] * aLambda_0[2]) + (aB[3, 4] * aLambda_0[3]) + (aB[4, 4] * aLambda_0[4]) + (aB[5, 4] * aLambda_0[5]) + (aB[6, 4] * aLambda_0[6]) + (aB[7, 4] * aLambda_0[7]) + (aR[4, 4] * (aU_traj_0[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_0[4] - aU_prev[4]));
rTrialControl := aU_traj_0[4] - (rMPC_AlphaStep * aGrad_0[4]);
IF rTrialControl > (aU_prev[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_prev[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_prev[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_prev[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_0[4] := rTrialControl;
aGrad_0[5] := (aB[0, 5] * aLambda_0[0]) + (aB[1, 5] * aLambda_0[1]) + (aB[2, 5] * aLambda_0[2]) + (aB[3, 5] * aLambda_0[3]) + (aB[4, 5] * aLambda_0[4]) + (aB[5, 5] * aLambda_0[5]) + (aB[6, 5] * aLambda_0[6]) + (aB[7, 5] * aLambda_0[7]) + (aR[5, 5] * (aU_traj_0[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_0[5] - aU_prev[5]));
rTrialControl := aU_traj_0[5] - (rMPC_AlphaStep * aGrad_0[5]);
IF rTrialControl > (aU_prev[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_prev[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_prev[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_prev[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_0[5] := rTrialControl;
(* Stage 1 Control Gradient & Actuator Updates *)
aGrad_1[0] := (aB[0, 0] * aLambda_1[0]) + (aB[1, 0] * aLambda_1[1]) + (aB[2, 0] * aLambda_1[2]) + (aB[3, 0] * aLambda_1[3]) + (aB[4, 0] * aLambda_1[4]) + (aB[5, 0] * aLambda_1[5]) + (aB[6, 0] * aLambda_1[6]) + (aB[7, 0] * aLambda_1[7]) + (aR[0, 0] * (aU_traj_1[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_1[0] - aU_traj_0[0]));
rTrialControl := aU_traj_1[0] - (rMPC_AlphaStep * aGrad_1[0]);
IF rTrialControl > (aU_traj_0[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_0[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_0[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_0[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_1[0] := rTrialControl;
aGrad_1[1] := (aB[0, 1] * aLambda_1[0]) + (aB[1, 1] * aLambda_1[1]) + (aB[2, 1] * aLambda_1[2]) + (aB[3, 1] * aLambda_1[3]) + (aB[4, 1] * aLambda_1[4]) + (aB[5, 1] * aLambda_1[5]) + (aB[6, 1] * aLambda_1[6]) + (aB[7, 1] * aLambda_1[7]) + (aR[1, 1] * (aU_traj_1[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_1[1] - aU_traj_0[1]));
rTrialControl := aU_traj_1[1] - (rMPC_AlphaStep * aGrad_1[1]);
IF rTrialControl > (aU_traj_0[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_0[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_0[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_0[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_1[1] := rTrialControl;
aGrad_1[2] := (aB[0, 2] * aLambda_1[0]) + (aB[1, 2] * aLambda_1[1]) + (aB[2, 2] * aLambda_1[2]) + (aB[3, 2] * aLambda_1[3]) + (aB[4, 2] * aLambda_1[4]) + (aB[5, 2] * aLambda_1[5]) + (aB[6, 2] * aLambda_1[6]) + (aB[7, 2] * aLambda_1[7]) + (aR[2, 2] * (aU_traj_1[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_1[2] - aU_traj_0[2]));
rTrialControl := aU_traj_1[2] - (rMPC_AlphaStep * aGrad_1[2]);
IF rTrialControl > (aU_traj_0[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_0[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_0[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_0[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_1[2] := rTrialControl;
aGrad_1[3] := (aB[0, 3] * aLambda_1[0]) + (aB[1, 3] * aLambda_1[1]) + (aB[2, 3] * aLambda_1[2]) + (aB[3, 3] * aLambda_1[3]) + (aB[4, 3] * aLambda_1[4]) + (aB[5, 3] * aLambda_1[5]) + (aB[6, 3] * aLambda_1[6]) + (aB[7, 3] * aLambda_1[7]) + (aR[3, 3] * (aU_traj_1[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_1[3] - aU_traj_0[3]));
rTrialControl := aU_traj_1[3] - (rMPC_AlphaStep * aGrad_1[3]);
IF rTrialControl > (aU_traj_0[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_0[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_0[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_0[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_1[3] := rTrialControl;
aGrad_1[4] := (aB[0, 4] * aLambda_1[0]) + (aB[1, 4] * aLambda_1[1]) + (aB[2, 4] * aLambda_1[2]) + (aB[3, 4] * aLambda_1[3]) + (aB[4, 4] * aLambda_1[4]) + (aB[5, 4] * aLambda_1[5]) + (aB[6, 4] * aLambda_1[6]) + (aB[7, 4] * aLambda_1[7]) + (aR[4, 4] * (aU_traj_1[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_1[4] - aU_traj_0[4]));
rTrialControl := aU_traj_1[4] - (rMPC_AlphaStep * aGrad_1[4]);
IF rTrialControl > (aU_traj_0[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_0[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_0[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_0[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_1[4] := rTrialControl;
aGrad_1[5] := (aB[0, 5] * aLambda_1[0]) + (aB[1, 5] * aLambda_1[1]) + (aB[2, 5] * aLambda_1[2]) + (aB[3, 5] * aLambda_1[3]) + (aB[4, 5] * aLambda_1[4]) + (aB[5, 5] * aLambda_1[5]) + (aB[6, 5] * aLambda_1[6]) + (aB[7, 5] * aLambda_1[7]) + (aR[5, 5] * (aU_traj_1[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_1[5] - aU_traj_0[5]));
rTrialControl := aU_traj_1[5] - (rMPC_AlphaStep * aGrad_1[5]);
IF rTrialControl > (aU_traj_0[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_0[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_0[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_0[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_1[5] := rTrialControl;
(* Stage 2 Control Gradient & Actuator Updates *)
aGrad_2[0] := (aB[0, 0] * aLambda_2[0]) + (aB[1, 0] * aLambda_2[1]) + (aB[2, 0] * aLambda_2[2]) + (aB[3, 0] * aLambda_2[3]) + (aB[4, 0] * aLambda_2[4]) + (aB[5, 0] * aLambda_2[5]) + (aB[6, 0] * aLambda_2[6]) + (aB[7, 0] * aLambda_2[7]) + (aR[0, 0] * (aU_traj_2[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_2[0] - aU_traj_1[0]));
rTrialControl := aU_traj_2[0] - (rMPC_AlphaStep * aGrad_2[0]);
IF rTrialControl > (aU_traj_1[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_1[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_1[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_1[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_2[0] := rTrialControl;
aGrad_2[1] := (aB[0, 1] * aLambda_2[0]) + (aB[1, 1] * aLambda_2[1]) + (aB[2, 1] * aLambda_2[2]) + (aB[3, 1] * aLambda_2[3]) + (aB[4, 1] * aLambda_2[4]) + (aB[5, 1] * aLambda_2[5]) + (aB[6, 1] * aLambda_2[6]) + (aB[7, 1] * aLambda_2[7]) + (aR[1, 1] * (aU_traj_2[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_2[1] - aU_traj_1[1]));
rTrialControl := aU_traj_2[1] - (rMPC_AlphaStep * aGrad_2[1]);
IF rTrialControl > (aU_traj_1[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_1[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_1[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_1[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_2[1] := rTrialControl;
aGrad_2[2] := (aB[0, 2] * aLambda_2[0]) + (aB[1, 2] * aLambda_2[1]) + (aB[2, 2] * aLambda_2[2]) + (aB[3, 2] * aLambda_2[3]) + (aB[4, 2] * aLambda_2[4]) + (aB[5, 2] * aLambda_2[5]) + (aB[6, 2] * aLambda_2[6]) + (aB[7, 2] * aLambda_2[7]) + (aR[2, 2] * (aU_traj_2[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_2[2] - aU_traj_1[2]));
rTrialControl := aU_traj_2[2] - (rMPC_AlphaStep * aGrad_2[2]);
IF rTrialControl > (aU_traj_1[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_1[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_1[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_1[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_2[2] := rTrialControl;
aGrad_2[3] := (aB[0, 3] * aLambda_2[0]) + (aB[1, 3] * aLambda_2[1]) + (aB[2, 3] * aLambda_2[2]) + (aB[3, 3] * aLambda_2[3]) + (aB[4, 3] * aLambda_2[4]) + (aB[5, 3] * aLambda_2[5]) + (aB[6, 3] * aLambda_2[6]) + (aB[7, 3] * aLambda_2[7]) + (aR[3, 3] * (aU_traj_2[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_2[3] - aU_traj_1[3]));
rTrialControl := aU_traj_2[3] - (rMPC_AlphaStep * aGrad_2[3]);
IF rTrialControl > (aU_traj_1[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_1[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_1[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_1[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_2[3] := rTrialControl;
aGrad_2[4] := (aB[0, 4] * aLambda_2[0]) + (aB[1, 4] * aLambda_2[1]) + (aB[2, 4] * aLambda_2[2]) + (aB[3, 4] * aLambda_2[3]) + (aB[4, 4] * aLambda_2[4]) + (aB[5, 4] * aLambda_2[5]) + (aB[6, 4] * aLambda_2[6]) + (aB[7, 4] * aLambda_2[7]) + (aR[4, 4] * (aU_traj_2[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_2[4] - aU_traj_1[4]));
rTrialControl := aU_traj_2[4] - (rMPC_AlphaStep * aGrad_2[4]);
IF rTrialControl > (aU_traj_1[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_1[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_1[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_1[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_2[4] := rTrialControl;
aGrad_2[5] := (aB[0, 5] * aLambda_2[0]) + (aB[1, 5] * aLambda_2[1]) + (aB[2, 5] * aLambda_2[2]) + (aB[3, 5] * aLambda_2[3]) + (aB[4, 5] * aLambda_2[4]) + (aB[5, 5] * aLambda_2[5]) + (aB[6, 5] * aLambda_2[6]) + (aB[7, 5] * aLambda_2[7]) + (aR[5, 5] * (aU_traj_2[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_2[5] - aU_traj_1[5]));
rTrialControl := aU_traj_2[5] - (rMPC_AlphaStep * aGrad_2[5]);
IF rTrialControl > (aU_traj_1[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_1[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_1[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_1[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_2[5] := rTrialControl;
(* Stage 3 Control Gradient & Actuator Updates *)
aGrad_3[0] := (aB[0, 0] * aLambda_3[0]) + (aB[1, 0] * aLambda_3[1]) + (aB[2, 0] * aLambda_3[2]) + (aB[3, 0] * aLambda_3[3]) + (aB[4, 0] * aLambda_3[4]) + (aB[5, 0] * aLambda_3[5]) + (aB[6, 0] * aLambda_3[6]) + (aB[7, 0] * aLambda_3[7]) + (aR[0, 0] * (aU_traj_3[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_3[0] - aU_traj_2[0]));
rTrialControl := aU_traj_3[0] - (rMPC_AlphaStep * aGrad_3[0]);
IF rTrialControl > (aU_traj_2[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_2[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_2[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_2[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_3[0] := rTrialControl;
aGrad_3[1] := (aB[0, 1] * aLambda_3[0]) + (aB[1, 1] * aLambda_3[1]) + (aB[2, 1] * aLambda_3[2]) + (aB[3, 1] * aLambda_3[3]) + (aB[4, 1] * aLambda_3[4]) + (aB[5, 1] * aLambda_3[5]) + (aB[6, 1] * aLambda_3[6]) + (aB[7, 1] * aLambda_3[7]) + (aR[1, 1] * (aU_traj_3[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_3[1] - aU_traj_2[1]));
rTrialControl := aU_traj_3[1] - (rMPC_AlphaStep * aGrad_3[1]);
IF rTrialControl > (aU_traj_2[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_2[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_2[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_2[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_3[1] := rTrialControl;
aGrad_3[2] := (aB[0, 2] * aLambda_3[0]) + (aB[1, 2] * aLambda_3[1]) + (aB[2, 2] * aLambda_3[2]) + (aB[3, 2] * aLambda_3[3]) + (aB[4, 2] * aLambda_3[4]) + (aB[5, 2] * aLambda_3[5]) + (aB[6, 2] * aLambda_3[6]) + (aB[7, 2] * aLambda_3[7]) + (aR[2, 2] * (aU_traj_3[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_3[2] - aU_traj_2[2]));
rTrialControl := aU_traj_3[2] - (rMPC_AlphaStep * aGrad_3[2]);
IF rTrialControl > (aU_traj_2[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_2[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_2[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_2[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_3[2] := rTrialControl;
aGrad_3[3] := (aB[0, 3] * aLambda_3[0]) + (aB[1, 3] * aLambda_3[1]) + (aB[2, 3] * aLambda_3[2]) + (aB[3, 3] * aLambda_3[3]) + (aB[4, 3] * aLambda_3[4]) + (aB[5, 3] * aLambda_3[5]) + (aB[6, 3] * aLambda_3[6]) + (aB[7, 3] * aLambda_3[7]) + (aR[3, 3] * (aU_traj_3[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_3[3] - aU_traj_2[3]));
rTrialControl := aU_traj_3[3] - (rMPC_AlphaStep * aGrad_3[3]);
IF rTrialControl > (aU_traj_2[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_2[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_2[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_2[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_3[3] := rTrialControl;
aGrad_3[4] := (aB[0, 4] * aLambda_3[0]) + (aB[1, 4] * aLambda_3[1]) + (aB[2, 4] * aLambda_3[2]) + (aB[3, 4] * aLambda_3[3]) + (aB[4, 4] * aLambda_3[4]) + (aB[5, 4] * aLambda_3[5]) + (aB[6, 4] * aLambda_3[6]) + (aB[7, 4] * aLambda_3[7]) + (aR[4, 4] * (aU_traj_3[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_3[4] - aU_traj_2[4]));
rTrialControl := aU_traj_3[4] - (rMPC_AlphaStep * aGrad_3[4]);
IF rTrialControl > (aU_traj_2[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_2[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_2[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_2[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_3[4] := rTrialControl;
aGrad_3[5] := (aB[0, 5] * aLambda_3[0]) + (aB[1, 5] * aLambda_3[1]) + (aB[2, 5] * aLambda_3[2]) + (aB[3, 5] * aLambda_3[3]) + (aB[4, 5] * aLambda_3[4]) + (aB[5, 5] * aLambda_3[5]) + (aB[6, 5] * aLambda_3[6]) + (aB[7, 5] * aLambda_3[7]) + (aR[5, 5] * (aU_traj_3[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_3[5] - aU_traj_2[5]));
rTrialControl := aU_traj_3[5] - (rMPC_AlphaStep * aGrad_3[5]);
IF rTrialControl > (aU_traj_2[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_2[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_2[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_2[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_3[5] := rTrialControl;
(* Stage 4 Control Gradient & Actuator Updates *)
aGrad_4[0] := (aB[0, 0] * aLambda_4[0]) + (aB[1, 0] * aLambda_4[1]) + (aB[2, 0] * aLambda_4[2]) + (aB[3, 0] * aLambda_4[3]) + (aB[4, 0] * aLambda_4[4]) + (aB[5, 0] * aLambda_4[5]) + (aB[6, 0] * aLambda_4[6]) + (aB[7, 0] * aLambda_4[7]) + (aR[0, 0] * (aU_traj_4[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_4[0] - aU_traj_3[0]));
rTrialControl := aU_traj_4[0] - (rMPC_AlphaStep * aGrad_4[0]);
IF rTrialControl > (aU_traj_3[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_3[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_3[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_3[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_4[0] := rTrialControl;
aGrad_4[1] := (aB[0, 1] * aLambda_4[0]) + (aB[1, 1] * aLambda_4[1]) + (aB[2, 1] * aLambda_4[2]) + (aB[3, 1] * aLambda_4[3]) + (aB[4, 1] * aLambda_4[4]) + (aB[5, 1] * aLambda_4[5]) + (aB[6, 1] * aLambda_4[6]) + (aB[7, 1] * aLambda_4[7]) + (aR[1, 1] * (aU_traj_4[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_4[1] - aU_traj_3[1]));
rTrialControl := aU_traj_4[1] - (rMPC_AlphaStep * aGrad_4[1]);
IF rTrialControl > (aU_traj_3[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_3[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_3[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_3[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_4[1] := rTrialControl;
aGrad_4[2] := (aB[0, 2] * aLambda_4[0]) + (aB[1, 2] * aLambda_4[1]) + (aB[2, 2] * aLambda_4[2]) + (aB[3, 2] * aLambda_4[3]) + (aB[4, 2] * aLambda_4[4]) + (aB[5, 2] * aLambda_4[5]) + (aB[6, 2] * aLambda_4[6]) + (aB[7, 2] * aLambda_4[7]) + (aR[2, 2] * (aU_traj_4[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_4[2] - aU_traj_3[2]));
rTrialControl := aU_traj_4[2] - (rMPC_AlphaStep * aGrad_4[2]);
IF rTrialControl > (aU_traj_3[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_3[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_3[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_3[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_4[2] := rTrialControl;
aGrad_4[3] := (aB[0, 3] * aLambda_4[0]) + (aB[1, 3] * aLambda_4[1]) + (aB[2, 3] * aLambda_4[2]) + (aB[3, 3] * aLambda_4[3]) + (aB[4, 3] * aLambda_4[4]) + (aB[5, 3] * aLambda_4[5]) + (aB[6, 3] * aLambda_4[6]) + (aB[7, 3] * aLambda_4[7]) + (aR[3, 3] * (aU_traj_4[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_4[3] - aU_traj_3[3]));
rTrialControl := aU_traj_4[3] - (rMPC_AlphaStep * aGrad_4[3]);
IF rTrialControl > (aU_traj_3[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_3[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_3[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_3[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_4[3] := rTrialControl;
aGrad_4[4] := (aB[0, 4] * aLambda_4[0]) + (aB[1, 4] * aLambda_4[1]) + (aB[2, 4] * aLambda_4[2]) + (aB[3, 4] * aLambda_4[3]) + (aB[4, 4] * aLambda_4[4]) + (aB[5, 4] * aLambda_4[5]) + (aB[6, 4] * aLambda_4[6]) + (aB[7, 4] * aLambda_4[7]) + (aR[4, 4] * (aU_traj_4[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_4[4] - aU_traj_3[4]));
rTrialControl := aU_traj_4[4] - (rMPC_AlphaStep * aGrad_4[4]);
IF rTrialControl > (aU_traj_3[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_3[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_3[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_3[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_4[4] := rTrialControl;
aGrad_4[5] := (aB[0, 5] * aLambda_4[0]) + (aB[1, 5] * aLambda_4[1]) + (aB[2, 5] * aLambda_4[2]) + (aB[3, 5] * aLambda_4[3]) + (aB[4, 5] * aLambda_4[4]) + (aB[5, 5] * aLambda_4[5]) + (aB[6, 5] * aLambda_4[6]) + (aB[7, 5] * aLambda_4[7]) + (aR[5, 5] * (aU_traj_4[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_4[5] - aU_traj_3[5]));
rTrialControl := aU_traj_4[5] - (rMPC_AlphaStep * aGrad_4[5]);
IF rTrialControl > (aU_traj_3[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_3[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_3[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_3[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_4[5] := rTrialControl;
(* Stage 5 Control Gradient & Actuator Updates *)
aGrad_5[0] := (aB[0, 0] * aLambda_5[0]) + (aB[1, 0] * aLambda_5[1]) + (aB[2, 0] * aLambda_5[2]) + (aB[3, 0] * aLambda_5[3]) + (aB[4, 0] * aLambda_5[4]) + (aB[5, 0] * aLambda_5[5]) + (aB[6, 0] * aLambda_5[6]) + (aB[7, 0] * aLambda_5[7]) + (aR[0, 0] * (aU_traj_5[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_5[0] - aU_traj_4[0]));
rTrialControl := aU_traj_5[0] - (rMPC_AlphaStep * aGrad_5[0]);
IF rTrialControl > (aU_traj_4[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_4[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_4[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_4[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_5[0] := rTrialControl;
aGrad_5[1] := (aB[0, 1] * aLambda_5[0]) + (aB[1, 1] * aLambda_5[1]) + (aB[2, 1] * aLambda_5[2]) + (aB[3, 1] * aLambda_5[3]) + (aB[4, 1] * aLambda_5[4]) + (aB[5, 1] * aLambda_5[5]) + (aB[6, 1] * aLambda_5[6]) + (aB[7, 1] * aLambda_5[7]) + (aR[1, 1] * (aU_traj_5[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_5[1] - aU_traj_4[1]));
rTrialControl := aU_traj_5[1] - (rMPC_AlphaStep * aGrad_5[1]);
IF rTrialControl > (aU_traj_4[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_4[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_4[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_4[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_5[1] := rTrialControl;
aGrad_5[2] := (aB[0, 2] * aLambda_5[0]) + (aB[1, 2] * aLambda_5[1]) + (aB[2, 2] * aLambda_5[2]) + (aB[3, 2] * aLambda_5[3]) + (aB[4, 2] * aLambda_5[4]) + (aB[5, 2] * aLambda_5[5]) + (aB[6, 2] * aLambda_5[6]) + (aB[7, 2] * aLambda_5[7]) + (aR[2, 2] * (aU_traj_5[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_5[2] - aU_traj_4[2]));
rTrialControl := aU_traj_5[2] - (rMPC_AlphaStep * aGrad_5[2]);
IF rTrialControl > (aU_traj_4[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_4[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_4[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_4[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_5[2] := rTrialControl;
aGrad_5[3] := (aB[0, 3] * aLambda_5[0]) + (aB[1, 3] * aLambda_5[1]) + (aB[2, 3] * aLambda_5[2]) + (aB[3, 3] * aLambda_5[3]) + (aB[4, 3] * aLambda_5[4]) + (aB[5, 3] * aLambda_5[5]) + (aB[6, 3] * aLambda_5[6]) + (aB[7, 3] * aLambda_5[7]) + (aR[3, 3] * (aU_traj_5[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_5[3] - aU_traj_4[3]));
rTrialControl := aU_traj_5[3] - (rMPC_AlphaStep * aGrad_5[3]);
IF rTrialControl > (aU_traj_4[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_4[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_4[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_4[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_5[3] := rTrialControl;
aGrad_5[4] := (aB[0, 4] * aLambda_5[0]) + (aB[1, 4] * aLambda_5[1]) + (aB[2, 4] * aLambda_5[2]) + (aB[3, 4] * aLambda_5[3]) + (aB[4, 4] * aLambda_5[4]) + (aB[5, 4] * aLambda_5[5]) + (aB[6, 4] * aLambda_5[6]) + (aB[7, 4] * aLambda_5[7]) + (aR[4, 4] * (aU_traj_5[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_5[4] - aU_traj_4[4]));
rTrialControl := aU_traj_5[4] - (rMPC_AlphaStep * aGrad_5[4]);
IF rTrialControl > (aU_traj_4[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_4[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_4[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_4[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_5[4] := rTrialControl;
aGrad_5[5] := (aB[0, 5] * aLambda_5[0]) + (aB[1, 5] * aLambda_5[1]) + (aB[2, 5] * aLambda_5[2]) + (aB[3, 5] * aLambda_5[3]) + (aB[4, 5] * aLambda_5[4]) + (aB[5, 5] * aLambda_5[5]) + (aB[6, 5] * aLambda_5[6]) + (aB[7, 5] * aLambda_5[7]) + (aR[5, 5] * (aU_traj_5[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_5[5] - aU_traj_4[5]));
rTrialControl := aU_traj_5[5] - (rMPC_AlphaStep * aGrad_5[5]);
IF rTrialControl > (aU_traj_4[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_4[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_4[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_4[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_5[5] := rTrialControl;
(* Stage 6 Control Gradient & Actuator Updates *)
aGrad_6[0] := (aB[0, 0] * aLambda_6[0]) + (aB[1, 0] * aLambda_6[1]) + (aB[2, 0] * aLambda_6[2]) + (aB[3, 0] * aLambda_6[3]) + (aB[4, 0] * aLambda_6[4]) + (aB[5, 0] * aLambda_6[5]) + (aB[6, 0] * aLambda_6[6]) + (aB[7, 0] * aLambda_6[7]) + (aR[0, 0] * (aU_traj_6[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_6[0] - aU_traj_5[0]));
rTrialControl := aU_traj_6[0] - (rMPC_AlphaStep * aGrad_6[0]);
IF rTrialControl > (aU_traj_5[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_5[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_5[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_5[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_6[0] := rTrialControl;
aGrad_6[1] := (aB[0, 1] * aLambda_6[0]) + (aB[1, 1] * aLambda_6[1]) + (aB[2, 1] * aLambda_6[2]) + (aB[3, 1] * aLambda_6[3]) + (aB[4, 1] * aLambda_6[4]) + (aB[5, 1] * aLambda_6[5]) + (aB[6, 1] * aLambda_6[6]) + (aB[7, 1] * aLambda_6[7]) + (aR[1, 1] * (aU_traj_6[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_6[1] - aU_traj_5[1]));
rTrialControl := aU_traj_6[1] - (rMPC_AlphaStep * aGrad_6[1]);
IF rTrialControl > (aU_traj_5[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_5[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_5[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_5[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_6[1] := rTrialControl;
aGrad_6[2] := (aB[0, 2] * aLambda_6[0]) + (aB[1, 2] * aLambda_6[1]) + (aB[2, 2] * aLambda_6[2]) + (aB[3, 2] * aLambda_6[3]) + (aB[4, 2] * aLambda_6[4]) + (aB[5, 2] * aLambda_6[5]) + (aB[6, 2] * aLambda_6[6]) + (aB[7, 2] * aLambda_6[7]) + (aR[2, 2] * (aU_traj_6[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_6[2] - aU_traj_5[2]));
rTrialControl := aU_traj_6[2] - (rMPC_AlphaStep * aGrad_6[2]);
IF rTrialControl > (aU_traj_5[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_5[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_5[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_5[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_6[2] := rTrialControl;
aGrad_6[3] := (aB[0, 3] * aLambda_6[0]) + (aB[1, 3] * aLambda_6[1]) + (aB[2, 3] * aLambda_6[2]) + (aB[3, 3] * aLambda_6[3]) + (aB[4, 3] * aLambda_6[4]) + (aB[5, 3] * aLambda_6[5]) + (aB[6, 3] * aLambda_6[6]) + (aB[7, 3] * aLambda_6[7]) + (aR[3, 3] * (aU_traj_6[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_6[3] - aU_traj_5[3]));
rTrialControl := aU_traj_6[3] - (rMPC_AlphaStep * aGrad_6[3]);
IF rTrialControl > (aU_traj_5[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_5[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_5[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_5[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_6[3] := rTrialControl;
aGrad_6[4] := (aB[0, 4] * aLambda_6[0]) + (aB[1, 4] * aLambda_6[1]) + (aB[2, 4] * aLambda_6[2]) + (aB[3, 4] * aLambda_6[3]) + (aB[4, 4] * aLambda_6[4]) + (aB[5, 4] * aLambda_6[5]) + (aB[6, 4] * aLambda_6[6]) + (aB[7, 4] * aLambda_6[7]) + (aR[4, 4] * (aU_traj_6[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_6[4] - aU_traj_5[4]));
rTrialControl := aU_traj_6[4] - (rMPC_AlphaStep * aGrad_6[4]);
IF rTrialControl > (aU_traj_5[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_5[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_5[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_5[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_6[4] := rTrialControl;
aGrad_6[5] := (aB[0, 5] * aLambda_6[0]) + (aB[1, 5] * aLambda_6[1]) + (aB[2, 5] * aLambda_6[2]) + (aB[3, 5] * aLambda_6[3]) + (aB[4, 5] * aLambda_6[4]) + (aB[5, 5] * aLambda_6[5]) + (aB[6, 5] * aLambda_6[6]) + (aB[7, 5] * aLambda_6[7]) + (aR[5, 5] * (aU_traj_6[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_6[5] - aU_traj_5[5]));
rTrialControl := aU_traj_6[5] - (rMPC_AlphaStep * aGrad_6[5]);
IF rTrialControl > (aU_traj_5[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_5[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_5[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_5[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_6[5] := rTrialControl;
(* Stage 7 Control Gradient & Actuator Updates *)
aGrad_7[0] := (aB[0, 0] * aLambda_7[0]) + (aB[1, 0] * aLambda_7[1]) + (aB[2, 0] * aLambda_7[2]) + (aB[3, 0] * aLambda_7[3]) + (aB[4, 0] * aLambda_7[4]) + (aB[5, 0] * aLambda_7[5]) + (aB[6, 0] * aLambda_7[6]) + (aB[7, 0] * aLambda_7[7]) + (aR[0, 0] * (aU_traj_7[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_7[0] - aU_traj_6[0]));
rTrialControl := aU_traj_7[0] - (rMPC_AlphaStep * aGrad_7[0]);
IF rTrialControl > (aU_traj_6[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_6[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_6[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_6[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_7[0] := rTrialControl;
aGrad_7[1] := (aB[0, 1] * aLambda_7[0]) + (aB[1, 1] * aLambda_7[1]) + (aB[2, 1] * aLambda_7[2]) + (aB[3, 1] * aLambda_7[3]) + (aB[4, 1] * aLambda_7[4]) + (aB[5, 1] * aLambda_7[5]) + (aB[6, 1] * aLambda_7[6]) + (aB[7, 1] * aLambda_7[7]) + (aR[1, 1] * (aU_traj_7[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_7[1] - aU_traj_6[1]));
rTrialControl := aU_traj_7[1] - (rMPC_AlphaStep * aGrad_7[1]);
IF rTrialControl > (aU_traj_6[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_6[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_6[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_6[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_7[1] := rTrialControl;
aGrad_7[2] := (aB[0, 2] * aLambda_7[0]) + (aB[1, 2] * aLambda_7[1]) + (aB[2, 2] * aLambda_7[2]) + (aB[3, 2] * aLambda_7[3]) + (aB[4, 2] * aLambda_7[4]) + (aB[5, 2] * aLambda_7[5]) + (aB[6, 2] * aLambda_7[6]) + (aB[7, 2] * aLambda_7[7]) + (aR[2, 2] * (aU_traj_7[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_7[2] - aU_traj_6[2]));
rTrialControl := aU_traj_7[2] - (rMPC_AlphaStep * aGrad_7[2]);
IF rTrialControl > (aU_traj_6[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_6[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_6[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_6[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_7[2] := rTrialControl;
aGrad_7[3] := (aB[0, 3] * aLambda_7[0]) + (aB[1, 3] * aLambda_7[1]) + (aB[2, 3] * aLambda_7[2]) + (aB[3, 3] * aLambda_7[3]) + (aB[4, 3] * aLambda_7[4]) + (aB[5, 3] * aLambda_7[5]) + (aB[6, 3] * aLambda_7[6]) + (aB[7, 3] * aLambda_7[7]) + (aR[3, 3] * (aU_traj_7[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_7[3] - aU_traj_6[3]));
rTrialControl := aU_traj_7[3] - (rMPC_AlphaStep * aGrad_7[3]);
IF rTrialControl > (aU_traj_6[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_6[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_6[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_6[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_7[3] := rTrialControl;
aGrad_7[4] := (aB[0, 4] * aLambda_7[0]) + (aB[1, 4] * aLambda_7[1]) + (aB[2, 4] * aLambda_7[2]) + (aB[3, 4] * aLambda_7[3]) + (aB[4, 4] * aLambda_7[4]) + (aB[5, 4] * aLambda_7[5]) + (aB[6, 4] * aLambda_7[6]) + (aB[7, 4] * aLambda_7[7]) + (aR[4, 4] * (aU_traj_7[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_7[4] - aU_traj_6[4]));
rTrialControl := aU_traj_7[4] - (rMPC_AlphaStep * aGrad_7[4]);
IF rTrialControl > (aU_traj_6[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_6[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_6[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_6[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_7[4] := rTrialControl;
aGrad_7[5] := (aB[0, 5] * aLambda_7[0]) + (aB[1, 5] * aLambda_7[1]) + (aB[2, 5] * aLambda_7[2]) + (aB[3, 5] * aLambda_7[3]) + (aB[4, 5] * aLambda_7[4]) + (aB[5, 5] * aLambda_7[5]) + (aB[6, 5] * aLambda_7[6]) + (aB[7, 5] * aLambda_7[7]) + (aR[5, 5] * (aU_traj_7[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_7[5] - aU_traj_6[5]));
rTrialControl := aU_traj_7[5] - (rMPC_AlphaStep * aGrad_7[5]);
IF rTrialControl > (aU_traj_6[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_6[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_6[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_6[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_7[5] := rTrialControl;

(* ---------------------------------------------------------------------------------------------------- *)
(* PROJECTED GRADIENT DESCENT ITERATION 2 OF 2                                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Iteration 2: Forward State Trajectory Rollout across Horizon Stages 1 to 8 *)
(* Stage 1 State Propagation from Stage 0 *)
aX_traj_1[0] := (aA[0, 0] * aX_traj_0[0]) + (aA[0, 1] * aX_traj_0[1]) + (aA[0, 2] * aX_traj_0[2]) + (aA[0, 3] * aX_traj_0[3]) + (aA[0, 4] * aX_traj_0[4]) + (aA[0, 5] * aX_traj_0[5]) + (aA[0, 6] * aX_traj_0[6]) + (aA[0, 7] * aX_traj_0[7]) + (aB[0, 0] * aU_traj_0[0]) + (aB[0, 1] * aU_traj_0[1]) + (aB[0, 2] * aU_traj_0[2]) + (aB[0, 3] * aU_traj_0[3]) + (aB[0, 4] * aU_traj_0[4]) + (aB[0, 5] * aU_traj_0[5]);
aX_traj_1[1] := (aA[1, 0] * aX_traj_0[0]) + (aA[1, 1] * aX_traj_0[1]) + (aA[1, 2] * aX_traj_0[2]) + (aA[1, 3] * aX_traj_0[3]) + (aA[1, 4] * aX_traj_0[4]) + (aA[1, 5] * aX_traj_0[5]) + (aA[1, 6] * aX_traj_0[6]) + (aA[1, 7] * aX_traj_0[7]) + (aB[1, 0] * aU_traj_0[0]) + (aB[1, 1] * aU_traj_0[1]) + (aB[1, 2] * aU_traj_0[2]) + (aB[1, 3] * aU_traj_0[3]) + (aB[1, 4] * aU_traj_0[4]) + (aB[1, 5] * aU_traj_0[5]);
aX_traj_1[2] := (aA[2, 0] * aX_traj_0[0]) + (aA[2, 1] * aX_traj_0[1]) + (aA[2, 2] * aX_traj_0[2]) + (aA[2, 3] * aX_traj_0[3]) + (aA[2, 4] * aX_traj_0[4]) + (aA[2, 5] * aX_traj_0[5]) + (aA[2, 6] * aX_traj_0[6]) + (aA[2, 7] * aX_traj_0[7]) + (aB[2, 0] * aU_traj_0[0]) + (aB[2, 1] * aU_traj_0[1]) + (aB[2, 2] * aU_traj_0[2]) + (aB[2, 3] * aU_traj_0[3]) + (aB[2, 4] * aU_traj_0[4]) + (aB[2, 5] * aU_traj_0[5]);
aX_traj_1[3] := (aA[3, 0] * aX_traj_0[0]) + (aA[3, 1] * aX_traj_0[1]) + (aA[3, 2] * aX_traj_0[2]) + (aA[3, 3] * aX_traj_0[3]) + (aA[3, 4] * aX_traj_0[4]) + (aA[3, 5] * aX_traj_0[5]) + (aA[3, 6] * aX_traj_0[6]) + (aA[3, 7] * aX_traj_0[7]) + (aB[3, 0] * aU_traj_0[0]) + (aB[3, 1] * aU_traj_0[1]) + (aB[3, 2] * aU_traj_0[2]) + (aB[3, 3] * aU_traj_0[3]) + (aB[3, 4] * aU_traj_0[4]) + (aB[3, 5] * aU_traj_0[5]);
aX_traj_1[4] := (aA[4, 0] * aX_traj_0[0]) + (aA[4, 1] * aX_traj_0[1]) + (aA[4, 2] * aX_traj_0[2]) + (aA[4, 3] * aX_traj_0[3]) + (aA[4, 4] * aX_traj_0[4]) + (aA[4, 5] * aX_traj_0[5]) + (aA[4, 6] * aX_traj_0[6]) + (aA[4, 7] * aX_traj_0[7]) + (aB[4, 0] * aU_traj_0[0]) + (aB[4, 1] * aU_traj_0[1]) + (aB[4, 2] * aU_traj_0[2]) + (aB[4, 3] * aU_traj_0[3]) + (aB[4, 4] * aU_traj_0[4]) + (aB[4, 5] * aU_traj_0[5]);
aX_traj_1[5] := (aA[5, 0] * aX_traj_0[0]) + (aA[5, 1] * aX_traj_0[1]) + (aA[5, 2] * aX_traj_0[2]) + (aA[5, 3] * aX_traj_0[3]) + (aA[5, 4] * aX_traj_0[4]) + (aA[5, 5] * aX_traj_0[5]) + (aA[5, 6] * aX_traj_0[6]) + (aA[5, 7] * aX_traj_0[7]) + (aB[5, 0] * aU_traj_0[0]) + (aB[5, 1] * aU_traj_0[1]) + (aB[5, 2] * aU_traj_0[2]) + (aB[5, 3] * aU_traj_0[3]) + (aB[5, 4] * aU_traj_0[4]) + (aB[5, 5] * aU_traj_0[5]);
aX_traj_1[6] := (aA[6, 0] * aX_traj_0[0]) + (aA[6, 1] * aX_traj_0[1]) + (aA[6, 2] * aX_traj_0[2]) + (aA[6, 3] * aX_traj_0[3]) + (aA[6, 4] * aX_traj_0[4]) + (aA[6, 5] * aX_traj_0[5]) + (aA[6, 6] * aX_traj_0[6]) + (aA[6, 7] * aX_traj_0[7]) + (aB[6, 0] * aU_traj_0[0]) + (aB[6, 1] * aU_traj_0[1]) + (aB[6, 2] * aU_traj_0[2]) + (aB[6, 3] * aU_traj_0[3]) + (aB[6, 4] * aU_traj_0[4]) + (aB[6, 5] * aU_traj_0[5]);
aX_traj_1[7] := (aA[7, 0] * aX_traj_0[0]) + (aA[7, 1] * aX_traj_0[1]) + (aA[7, 2] * aX_traj_0[2]) + (aA[7, 3] * aX_traj_0[3]) + (aA[7, 4] * aX_traj_0[4]) + (aA[7, 5] * aX_traj_0[5]) + (aA[7, 6] * aX_traj_0[6]) + (aA[7, 7] * aX_traj_0[7]) + (aB[7, 0] * aU_traj_0[0]) + (aB[7, 1] * aU_traj_0[1]) + (aB[7, 2] * aU_traj_0[2]) + (aB[7, 3] * aU_traj_0[3]) + (aB[7, 4] * aU_traj_0[4]) + (aB[7, 5] * aU_traj_0[5]);
(* Stage 2 State Propagation from Stage 1 *)
aX_traj_2[0] := (aA[0, 0] * aX_traj_1[0]) + (aA[0, 1] * aX_traj_1[1]) + (aA[0, 2] * aX_traj_1[2]) + (aA[0, 3] * aX_traj_1[3]) + (aA[0, 4] * aX_traj_1[4]) + (aA[0, 5] * aX_traj_1[5]) + (aA[0, 6] * aX_traj_1[6]) + (aA[0, 7] * aX_traj_1[7]) + (aB[0, 0] * aU_traj_1[0]) + (aB[0, 1] * aU_traj_1[1]) + (aB[0, 2] * aU_traj_1[2]) + (aB[0, 3] * aU_traj_1[3]) + (aB[0, 4] * aU_traj_1[4]) + (aB[0, 5] * aU_traj_1[5]);
aX_traj_2[1] := (aA[1, 0] * aX_traj_1[0]) + (aA[1, 1] * aX_traj_1[1]) + (aA[1, 2] * aX_traj_1[2]) + (aA[1, 3] * aX_traj_1[3]) + (aA[1, 4] * aX_traj_1[4]) + (aA[1, 5] * aX_traj_1[5]) + (aA[1, 6] * aX_traj_1[6]) + (aA[1, 7] * aX_traj_1[7]) + (aB[1, 0] * aU_traj_1[0]) + (aB[1, 1] * aU_traj_1[1]) + (aB[1, 2] * aU_traj_1[2]) + (aB[1, 3] * aU_traj_1[3]) + (aB[1, 4] * aU_traj_1[4]) + (aB[1, 5] * aU_traj_1[5]);
aX_traj_2[2] := (aA[2, 0] * aX_traj_1[0]) + (aA[2, 1] * aX_traj_1[1]) + (aA[2, 2] * aX_traj_1[2]) + (aA[2, 3] * aX_traj_1[3]) + (aA[2, 4] * aX_traj_1[4]) + (aA[2, 5] * aX_traj_1[5]) + (aA[2, 6] * aX_traj_1[6]) + (aA[2, 7] * aX_traj_1[7]) + (aB[2, 0] * aU_traj_1[0]) + (aB[2, 1] * aU_traj_1[1]) + (aB[2, 2] * aU_traj_1[2]) + (aB[2, 3] * aU_traj_1[3]) + (aB[2, 4] * aU_traj_1[4]) + (aB[2, 5] * aU_traj_1[5]);
aX_traj_2[3] := (aA[3, 0] * aX_traj_1[0]) + (aA[3, 1] * aX_traj_1[1]) + (aA[3, 2] * aX_traj_1[2]) + (aA[3, 3] * aX_traj_1[3]) + (aA[3, 4] * aX_traj_1[4]) + (aA[3, 5] * aX_traj_1[5]) + (aA[3, 6] * aX_traj_1[6]) + (aA[3, 7] * aX_traj_1[7]) + (aB[3, 0] * aU_traj_1[0]) + (aB[3, 1] * aU_traj_1[1]) + (aB[3, 2] * aU_traj_1[2]) + (aB[3, 3] * aU_traj_1[3]) + (aB[3, 4] * aU_traj_1[4]) + (aB[3, 5] * aU_traj_1[5]);
aX_traj_2[4] := (aA[4, 0] * aX_traj_1[0]) + (aA[4, 1] * aX_traj_1[1]) + (aA[4, 2] * aX_traj_1[2]) + (aA[4, 3] * aX_traj_1[3]) + (aA[4, 4] * aX_traj_1[4]) + (aA[4, 5] * aX_traj_1[5]) + (aA[4, 6] * aX_traj_1[6]) + (aA[4, 7] * aX_traj_1[7]) + (aB[4, 0] * aU_traj_1[0]) + (aB[4, 1] * aU_traj_1[1]) + (aB[4, 2] * aU_traj_1[2]) + (aB[4, 3] * aU_traj_1[3]) + (aB[4, 4] * aU_traj_1[4]) + (aB[4, 5] * aU_traj_1[5]);
aX_traj_2[5] := (aA[5, 0] * aX_traj_1[0]) + (aA[5, 1] * aX_traj_1[1]) + (aA[5, 2] * aX_traj_1[2]) + (aA[5, 3] * aX_traj_1[3]) + (aA[5, 4] * aX_traj_1[4]) + (aA[5, 5] * aX_traj_1[5]) + (aA[5, 6] * aX_traj_1[6]) + (aA[5, 7] * aX_traj_1[7]) + (aB[5, 0] * aU_traj_1[0]) + (aB[5, 1] * aU_traj_1[1]) + (aB[5, 2] * aU_traj_1[2]) + (aB[5, 3] * aU_traj_1[3]) + (aB[5, 4] * aU_traj_1[4]) + (aB[5, 5] * aU_traj_1[5]);
aX_traj_2[6] := (aA[6, 0] * aX_traj_1[0]) + (aA[6, 1] * aX_traj_1[1]) + (aA[6, 2] * aX_traj_1[2]) + (aA[6, 3] * aX_traj_1[3]) + (aA[6, 4] * aX_traj_1[4]) + (aA[6, 5] * aX_traj_1[5]) + (aA[6, 6] * aX_traj_1[6]) + (aA[6, 7] * aX_traj_1[7]) + (aB[6, 0] * aU_traj_1[0]) + (aB[6, 1] * aU_traj_1[1]) + (aB[6, 2] * aU_traj_1[2]) + (aB[6, 3] * aU_traj_1[3]) + (aB[6, 4] * aU_traj_1[4]) + (aB[6, 5] * aU_traj_1[5]);
aX_traj_2[7] := (aA[7, 0] * aX_traj_1[0]) + (aA[7, 1] * aX_traj_1[1]) + (aA[7, 2] * aX_traj_1[2]) + (aA[7, 3] * aX_traj_1[3]) + (aA[7, 4] * aX_traj_1[4]) + (aA[7, 5] * aX_traj_1[5]) + (aA[7, 6] * aX_traj_1[6]) + (aA[7, 7] * aX_traj_1[7]) + (aB[7, 0] * aU_traj_1[0]) + (aB[7, 1] * aU_traj_1[1]) + (aB[7, 2] * aU_traj_1[2]) + (aB[7, 3] * aU_traj_1[3]) + (aB[7, 4] * aU_traj_1[4]) + (aB[7, 5] * aU_traj_1[5]);
(* Stage 3 State Propagation from Stage 2 *)
aX_traj_3[0] := (aA[0, 0] * aX_traj_2[0]) + (aA[0, 1] * aX_traj_2[1]) + (aA[0, 2] * aX_traj_2[2]) + (aA[0, 3] * aX_traj_2[3]) + (aA[0, 4] * aX_traj_2[4]) + (aA[0, 5] * aX_traj_2[5]) + (aA[0, 6] * aX_traj_2[6]) + (aA[0, 7] * aX_traj_2[7]) + (aB[0, 0] * aU_traj_2[0]) + (aB[0, 1] * aU_traj_2[1]) + (aB[0, 2] * aU_traj_2[2]) + (aB[0, 3] * aU_traj_2[3]) + (aB[0, 4] * aU_traj_2[4]) + (aB[0, 5] * aU_traj_2[5]);
aX_traj_3[1] := (aA[1, 0] * aX_traj_2[0]) + (aA[1, 1] * aX_traj_2[1]) + (aA[1, 2] * aX_traj_2[2]) + (aA[1, 3] * aX_traj_2[3]) + (aA[1, 4] * aX_traj_2[4]) + (aA[1, 5] * aX_traj_2[5]) + (aA[1, 6] * aX_traj_2[6]) + (aA[1, 7] * aX_traj_2[7]) + (aB[1, 0] * aU_traj_2[0]) + (aB[1, 1] * aU_traj_2[1]) + (aB[1, 2] * aU_traj_2[2]) + (aB[1, 3] * aU_traj_2[3]) + (aB[1, 4] * aU_traj_2[4]) + (aB[1, 5] * aU_traj_2[5]);
aX_traj_3[2] := (aA[2, 0] * aX_traj_2[0]) + (aA[2, 1] * aX_traj_2[1]) + (aA[2, 2] * aX_traj_2[2]) + (aA[2, 3] * aX_traj_2[3]) + (aA[2, 4] * aX_traj_2[4]) + (aA[2, 5] * aX_traj_2[5]) + (aA[2, 6] * aX_traj_2[6]) + (aA[2, 7] * aX_traj_2[7]) + (aB[2, 0] * aU_traj_2[0]) + (aB[2, 1] * aU_traj_2[1]) + (aB[2, 2] * aU_traj_2[2]) + (aB[2, 3] * aU_traj_2[3]) + (aB[2, 4] * aU_traj_2[4]) + (aB[2, 5] * aU_traj_2[5]);
aX_traj_3[3] := (aA[3, 0] * aX_traj_2[0]) + (aA[3, 1] * aX_traj_2[1]) + (aA[3, 2] * aX_traj_2[2]) + (aA[3, 3] * aX_traj_2[3]) + (aA[3, 4] * aX_traj_2[4]) + (aA[3, 5] * aX_traj_2[5]) + (aA[3, 6] * aX_traj_2[6]) + (aA[3, 7] * aX_traj_2[7]) + (aB[3, 0] * aU_traj_2[0]) + (aB[3, 1] * aU_traj_2[1]) + (aB[3, 2] * aU_traj_2[2]) + (aB[3, 3] * aU_traj_2[3]) + (aB[3, 4] * aU_traj_2[4]) + (aB[3, 5] * aU_traj_2[5]);
aX_traj_3[4] := (aA[4, 0] * aX_traj_2[0]) + (aA[4, 1] * aX_traj_2[1]) + (aA[4, 2] * aX_traj_2[2]) + (aA[4, 3] * aX_traj_2[3]) + (aA[4, 4] * aX_traj_2[4]) + (aA[4, 5] * aX_traj_2[5]) + (aA[4, 6] * aX_traj_2[6]) + (aA[4, 7] * aX_traj_2[7]) + (aB[4, 0] * aU_traj_2[0]) + (aB[4, 1] * aU_traj_2[1]) + (aB[4, 2] * aU_traj_2[2]) + (aB[4, 3] * aU_traj_2[3]) + (aB[4, 4] * aU_traj_2[4]) + (aB[4, 5] * aU_traj_2[5]);
aX_traj_3[5] := (aA[5, 0] * aX_traj_2[0]) + (aA[5, 1] * aX_traj_2[1]) + (aA[5, 2] * aX_traj_2[2]) + (aA[5, 3] * aX_traj_2[3]) + (aA[5, 4] * aX_traj_2[4]) + (aA[5, 5] * aX_traj_2[5]) + (aA[5, 6] * aX_traj_2[6]) + (aA[5, 7] * aX_traj_2[7]) + (aB[5, 0] * aU_traj_2[0]) + (aB[5, 1] * aU_traj_2[1]) + (aB[5, 2] * aU_traj_2[2]) + (aB[5, 3] * aU_traj_2[3]) + (aB[5, 4] * aU_traj_2[4]) + (aB[5, 5] * aU_traj_2[5]);
aX_traj_3[6] := (aA[6, 0] * aX_traj_2[0]) + (aA[6, 1] * aX_traj_2[1]) + (aA[6, 2] * aX_traj_2[2]) + (aA[6, 3] * aX_traj_2[3]) + (aA[6, 4] * aX_traj_2[4]) + (aA[6, 5] * aX_traj_2[5]) + (aA[6, 6] * aX_traj_2[6]) + (aA[6, 7] * aX_traj_2[7]) + (aB[6, 0] * aU_traj_2[0]) + (aB[6, 1] * aU_traj_2[1]) + (aB[6, 2] * aU_traj_2[2]) + (aB[6, 3] * aU_traj_2[3]) + (aB[6, 4] * aU_traj_2[4]) + (aB[6, 5] * aU_traj_2[5]);
aX_traj_3[7] := (aA[7, 0] * aX_traj_2[0]) + (aA[7, 1] * aX_traj_2[1]) + (aA[7, 2] * aX_traj_2[2]) + (aA[7, 3] * aX_traj_2[3]) + (aA[7, 4] * aX_traj_2[4]) + (aA[7, 5] * aX_traj_2[5]) + (aA[7, 6] * aX_traj_2[6]) + (aA[7, 7] * aX_traj_2[7]) + (aB[7, 0] * aU_traj_2[0]) + (aB[7, 1] * aU_traj_2[1]) + (aB[7, 2] * aU_traj_2[2]) + (aB[7, 3] * aU_traj_2[3]) + (aB[7, 4] * aU_traj_2[4]) + (aB[7, 5] * aU_traj_2[5]);
(* Stage 4 State Propagation from Stage 3 *)
aX_traj_4[0] := (aA[0, 0] * aX_traj_3[0]) + (aA[0, 1] * aX_traj_3[1]) + (aA[0, 2] * aX_traj_3[2]) + (aA[0, 3] * aX_traj_3[3]) + (aA[0, 4] * aX_traj_3[4]) + (aA[0, 5] * aX_traj_3[5]) + (aA[0, 6] * aX_traj_3[6]) + (aA[0, 7] * aX_traj_3[7]) + (aB[0, 0] * aU_traj_3[0]) + (aB[0, 1] * aU_traj_3[1]) + (aB[0, 2] * aU_traj_3[2]) + (aB[0, 3] * aU_traj_3[3]) + (aB[0, 4] * aU_traj_3[4]) + (aB[0, 5] * aU_traj_3[5]);
aX_traj_4[1] := (aA[1, 0] * aX_traj_3[0]) + (aA[1, 1] * aX_traj_3[1]) + (aA[1, 2] * aX_traj_3[2]) + (aA[1, 3] * aX_traj_3[3]) + (aA[1, 4] * aX_traj_3[4]) + (aA[1, 5] * aX_traj_3[5]) + (aA[1, 6] * aX_traj_3[6]) + (aA[1, 7] * aX_traj_3[7]) + (aB[1, 0] * aU_traj_3[0]) + (aB[1, 1] * aU_traj_3[1]) + (aB[1, 2] * aU_traj_3[2]) + (aB[1, 3] * aU_traj_3[3]) + (aB[1, 4] * aU_traj_3[4]) + (aB[1, 5] * aU_traj_3[5]);
aX_traj_4[2] := (aA[2, 0] * aX_traj_3[0]) + (aA[2, 1] * aX_traj_3[1]) + (aA[2, 2] * aX_traj_3[2]) + (aA[2, 3] * aX_traj_3[3]) + (aA[2, 4] * aX_traj_3[4]) + (aA[2, 5] * aX_traj_3[5]) + (aA[2, 6] * aX_traj_3[6]) + (aA[2, 7] * aX_traj_3[7]) + (aB[2, 0] * aU_traj_3[0]) + (aB[2, 1] * aU_traj_3[1]) + (aB[2, 2] * aU_traj_3[2]) + (aB[2, 3] * aU_traj_3[3]) + (aB[2, 4] * aU_traj_3[4]) + (aB[2, 5] * aU_traj_3[5]);
aX_traj_4[3] := (aA[3, 0] * aX_traj_3[0]) + (aA[3, 1] * aX_traj_3[1]) + (aA[3, 2] * aX_traj_3[2]) + (aA[3, 3] * aX_traj_3[3]) + (aA[3, 4] * aX_traj_3[4]) + (aA[3, 5] * aX_traj_3[5]) + (aA[3, 6] * aX_traj_3[6]) + (aA[3, 7] * aX_traj_3[7]) + (aB[3, 0] * aU_traj_3[0]) + (aB[3, 1] * aU_traj_3[1]) + (aB[3, 2] * aU_traj_3[2]) + (aB[3, 3] * aU_traj_3[3]) + (aB[3, 4] * aU_traj_3[4]) + (aB[3, 5] * aU_traj_3[5]);
aX_traj_4[4] := (aA[4, 0] * aX_traj_3[0]) + (aA[4, 1] * aX_traj_3[1]) + (aA[4, 2] * aX_traj_3[2]) + (aA[4, 3] * aX_traj_3[3]) + (aA[4, 4] * aX_traj_3[4]) + (aA[4, 5] * aX_traj_3[5]) + (aA[4, 6] * aX_traj_3[6]) + (aA[4, 7] * aX_traj_3[7]) + (aB[4, 0] * aU_traj_3[0]) + (aB[4, 1] * aU_traj_3[1]) + (aB[4, 2] * aU_traj_3[2]) + (aB[4, 3] * aU_traj_3[3]) + (aB[4, 4] * aU_traj_3[4]) + (aB[4, 5] * aU_traj_3[5]);
aX_traj_4[5] := (aA[5, 0] * aX_traj_3[0]) + (aA[5, 1] * aX_traj_3[1]) + (aA[5, 2] * aX_traj_3[2]) + (aA[5, 3] * aX_traj_3[3]) + (aA[5, 4] * aX_traj_3[4]) + (aA[5, 5] * aX_traj_3[5]) + (aA[5, 6] * aX_traj_3[6]) + (aA[5, 7] * aX_traj_3[7]) + (aB[5, 0] * aU_traj_3[0]) + (aB[5, 1] * aU_traj_3[1]) + (aB[5, 2] * aU_traj_3[2]) + (aB[5, 3] * aU_traj_3[3]) + (aB[5, 4] * aU_traj_3[4]) + (aB[5, 5] * aU_traj_3[5]);
aX_traj_4[6] := (aA[6, 0] * aX_traj_3[0]) + (aA[6, 1] * aX_traj_3[1]) + (aA[6, 2] * aX_traj_3[2]) + (aA[6, 3] * aX_traj_3[3]) + (aA[6, 4] * aX_traj_3[4]) + (aA[6, 5] * aX_traj_3[5]) + (aA[6, 6] * aX_traj_3[6]) + (aA[6, 7] * aX_traj_3[7]) + (aB[6, 0] * aU_traj_3[0]) + (aB[6, 1] * aU_traj_3[1]) + (aB[6, 2] * aU_traj_3[2]) + (aB[6, 3] * aU_traj_3[3]) + (aB[6, 4] * aU_traj_3[4]) + (aB[6, 5] * aU_traj_3[5]);
aX_traj_4[7] := (aA[7, 0] * aX_traj_3[0]) + (aA[7, 1] * aX_traj_3[1]) + (aA[7, 2] * aX_traj_3[2]) + (aA[7, 3] * aX_traj_3[3]) + (aA[7, 4] * aX_traj_3[4]) + (aA[7, 5] * aX_traj_3[5]) + (aA[7, 6] * aX_traj_3[6]) + (aA[7, 7] * aX_traj_3[7]) + (aB[7, 0] * aU_traj_3[0]) + (aB[7, 1] * aU_traj_3[1]) + (aB[7, 2] * aU_traj_3[2]) + (aB[7, 3] * aU_traj_3[3]) + (aB[7, 4] * aU_traj_3[4]) + (aB[7, 5] * aU_traj_3[5]);
(* Stage 5 State Propagation from Stage 4 *)
aX_traj_5[0] := (aA[0, 0] * aX_traj_4[0]) + (aA[0, 1] * aX_traj_4[1]) + (aA[0, 2] * aX_traj_4[2]) + (aA[0, 3] * aX_traj_4[3]) + (aA[0, 4] * aX_traj_4[4]) + (aA[0, 5] * aX_traj_4[5]) + (aA[0, 6] * aX_traj_4[6]) + (aA[0, 7] * aX_traj_4[7]) + (aB[0, 0] * aU_traj_4[0]) + (aB[0, 1] * aU_traj_4[1]) + (aB[0, 2] * aU_traj_4[2]) + (aB[0, 3] * aU_traj_4[3]) + (aB[0, 4] * aU_traj_4[4]) + (aB[0, 5] * aU_traj_4[5]);
aX_traj_5[1] := (aA[1, 0] * aX_traj_4[0]) + (aA[1, 1] * aX_traj_4[1]) + (aA[1, 2] * aX_traj_4[2]) + (aA[1, 3] * aX_traj_4[3]) + (aA[1, 4] * aX_traj_4[4]) + (aA[1, 5] * aX_traj_4[5]) + (aA[1, 6] * aX_traj_4[6]) + (aA[1, 7] * aX_traj_4[7]) + (aB[1, 0] * aU_traj_4[0]) + (aB[1, 1] * aU_traj_4[1]) + (aB[1, 2] * aU_traj_4[2]) + (aB[1, 3] * aU_traj_4[3]) + (aB[1, 4] * aU_traj_4[4]) + (aB[1, 5] * aU_traj_4[5]);
aX_traj_5[2] := (aA[2, 0] * aX_traj_4[0]) + (aA[2, 1] * aX_traj_4[1]) + (aA[2, 2] * aX_traj_4[2]) + (aA[2, 3] * aX_traj_4[3]) + (aA[2, 4] * aX_traj_4[4]) + (aA[2, 5] * aX_traj_4[5]) + (aA[2, 6] * aX_traj_4[6]) + (aA[2, 7] * aX_traj_4[7]) + (aB[2, 0] * aU_traj_4[0]) + (aB[2, 1] * aU_traj_4[1]) + (aB[2, 2] * aU_traj_4[2]) + (aB[2, 3] * aU_traj_4[3]) + (aB[2, 4] * aU_traj_4[4]) + (aB[2, 5] * aU_traj_4[5]);
aX_traj_5[3] := (aA[3, 0] * aX_traj_4[0]) + (aA[3, 1] * aX_traj_4[1]) + (aA[3, 2] * aX_traj_4[2]) + (aA[3, 3] * aX_traj_4[3]) + (aA[3, 4] * aX_traj_4[4]) + (aA[3, 5] * aX_traj_4[5]) + (aA[3, 6] * aX_traj_4[6]) + (aA[3, 7] * aX_traj_4[7]) + (aB[3, 0] * aU_traj_4[0]) + (aB[3, 1] * aU_traj_4[1]) + (aB[3, 2] * aU_traj_4[2]) + (aB[3, 3] * aU_traj_4[3]) + (aB[3, 4] * aU_traj_4[4]) + (aB[3, 5] * aU_traj_4[5]);
aX_traj_5[4] := (aA[4, 0] * aX_traj_4[0]) + (aA[4, 1] * aX_traj_4[1]) + (aA[4, 2] * aX_traj_4[2]) + (aA[4, 3] * aX_traj_4[3]) + (aA[4, 4] * aX_traj_4[4]) + (aA[4, 5] * aX_traj_4[5]) + (aA[4, 6] * aX_traj_4[6]) + (aA[4, 7] * aX_traj_4[7]) + (aB[4, 0] * aU_traj_4[0]) + (aB[4, 1] * aU_traj_4[1]) + (aB[4, 2] * aU_traj_4[2]) + (aB[4, 3] * aU_traj_4[3]) + (aB[4, 4] * aU_traj_4[4]) + (aB[4, 5] * aU_traj_4[5]);
aX_traj_5[5] := (aA[5, 0] * aX_traj_4[0]) + (aA[5, 1] * aX_traj_4[1]) + (aA[5, 2] * aX_traj_4[2]) + (aA[5, 3] * aX_traj_4[3]) + (aA[5, 4] * aX_traj_4[4]) + (aA[5, 5] * aX_traj_4[5]) + (aA[5, 6] * aX_traj_4[6]) + (aA[5, 7] * aX_traj_4[7]) + (aB[5, 0] * aU_traj_4[0]) + (aB[5, 1] * aU_traj_4[1]) + (aB[5, 2] * aU_traj_4[2]) + (aB[5, 3] * aU_traj_4[3]) + (aB[5, 4] * aU_traj_4[4]) + (aB[5, 5] * aU_traj_4[5]);
aX_traj_5[6] := (aA[6, 0] * aX_traj_4[0]) + (aA[6, 1] * aX_traj_4[1]) + (aA[6, 2] * aX_traj_4[2]) + (aA[6, 3] * aX_traj_4[3]) + (aA[6, 4] * aX_traj_4[4]) + (aA[6, 5] * aX_traj_4[5]) + (aA[6, 6] * aX_traj_4[6]) + (aA[6, 7] * aX_traj_4[7]) + (aB[6, 0] * aU_traj_4[0]) + (aB[6, 1] * aU_traj_4[1]) + (aB[6, 2] * aU_traj_4[2]) + (aB[6, 3] * aU_traj_4[3]) + (aB[6, 4] * aU_traj_4[4]) + (aB[6, 5] * aU_traj_4[5]);
aX_traj_5[7] := (aA[7, 0] * aX_traj_4[0]) + (aA[7, 1] * aX_traj_4[1]) + (aA[7, 2] * aX_traj_4[2]) + (aA[7, 3] * aX_traj_4[3]) + (aA[7, 4] * aX_traj_4[4]) + (aA[7, 5] * aX_traj_4[5]) + (aA[7, 6] * aX_traj_4[6]) + (aA[7, 7] * aX_traj_4[7]) + (aB[7, 0] * aU_traj_4[0]) + (aB[7, 1] * aU_traj_4[1]) + (aB[7, 2] * aU_traj_4[2]) + (aB[7, 3] * aU_traj_4[3]) + (aB[7, 4] * aU_traj_4[4]) + (aB[7, 5] * aU_traj_4[5]);
(* Stage 6 State Propagation from Stage 5 *)
aX_traj_6[0] := (aA[0, 0] * aX_traj_5[0]) + (aA[0, 1] * aX_traj_5[1]) + (aA[0, 2] * aX_traj_5[2]) + (aA[0, 3] * aX_traj_5[3]) + (aA[0, 4] * aX_traj_5[4]) + (aA[0, 5] * aX_traj_5[5]) + (aA[0, 6] * aX_traj_5[6]) + (aA[0, 7] * aX_traj_5[7]) + (aB[0, 0] * aU_traj_5[0]) + (aB[0, 1] * aU_traj_5[1]) + (aB[0, 2] * aU_traj_5[2]) + (aB[0, 3] * aU_traj_5[3]) + (aB[0, 4] * aU_traj_5[4]) + (aB[0, 5] * aU_traj_5[5]);
aX_traj_6[1] := (aA[1, 0] * aX_traj_5[0]) + (aA[1, 1] * aX_traj_5[1]) + (aA[1, 2] * aX_traj_5[2]) + (aA[1, 3] * aX_traj_5[3]) + (aA[1, 4] * aX_traj_5[4]) + (aA[1, 5] * aX_traj_5[5]) + (aA[1, 6] * aX_traj_5[6]) + (aA[1, 7] * aX_traj_5[7]) + (aB[1, 0] * aU_traj_5[0]) + (aB[1, 1] * aU_traj_5[1]) + (aB[1, 2] * aU_traj_5[2]) + (aB[1, 3] * aU_traj_5[3]) + (aB[1, 4] * aU_traj_5[4]) + (aB[1, 5] * aU_traj_5[5]);
aX_traj_6[2] := (aA[2, 0] * aX_traj_5[0]) + (aA[2, 1] * aX_traj_5[1]) + (aA[2, 2] * aX_traj_5[2]) + (aA[2, 3] * aX_traj_5[3]) + (aA[2, 4] * aX_traj_5[4]) + (aA[2, 5] * aX_traj_5[5]) + (aA[2, 6] * aX_traj_5[6]) + (aA[2, 7] * aX_traj_5[7]) + (aB[2, 0] * aU_traj_5[0]) + (aB[2, 1] * aU_traj_5[1]) + (aB[2, 2] * aU_traj_5[2]) + (aB[2, 3] * aU_traj_5[3]) + (aB[2, 4] * aU_traj_5[4]) + (aB[2, 5] * aU_traj_5[5]);
aX_traj_6[3] := (aA[3, 0] * aX_traj_5[0]) + (aA[3, 1] * aX_traj_5[1]) + (aA[3, 2] * aX_traj_5[2]) + (aA[3, 3] * aX_traj_5[3]) + (aA[3, 4] * aX_traj_5[4]) + (aA[3, 5] * aX_traj_5[5]) + (aA[3, 6] * aX_traj_5[6]) + (aA[3, 7] * aX_traj_5[7]) + (aB[3, 0] * aU_traj_5[0]) + (aB[3, 1] * aU_traj_5[1]) + (aB[3, 2] * aU_traj_5[2]) + (aB[3, 3] * aU_traj_5[3]) + (aB[3, 4] * aU_traj_5[4]) + (aB[3, 5] * aU_traj_5[5]);
aX_traj_6[4] := (aA[4, 0] * aX_traj_5[0]) + (aA[4, 1] * aX_traj_5[1]) + (aA[4, 2] * aX_traj_5[2]) + (aA[4, 3] * aX_traj_5[3]) + (aA[4, 4] * aX_traj_5[4]) + (aA[4, 5] * aX_traj_5[5]) + (aA[4, 6] * aX_traj_5[6]) + (aA[4, 7] * aX_traj_5[7]) + (aB[4, 0] * aU_traj_5[0]) + (aB[4, 1] * aU_traj_5[1]) + (aB[4, 2] * aU_traj_5[2]) + (aB[4, 3] * aU_traj_5[3]) + (aB[4, 4] * aU_traj_5[4]) + (aB[4, 5] * aU_traj_5[5]);
aX_traj_6[5] := (aA[5, 0] * aX_traj_5[0]) + (aA[5, 1] * aX_traj_5[1]) + (aA[5, 2] * aX_traj_5[2]) + (aA[5, 3] * aX_traj_5[3]) + (aA[5, 4] * aX_traj_5[4]) + (aA[5, 5] * aX_traj_5[5]) + (aA[5, 6] * aX_traj_5[6]) + (aA[5, 7] * aX_traj_5[7]) + (aB[5, 0] * aU_traj_5[0]) + (aB[5, 1] * aU_traj_5[1]) + (aB[5, 2] * aU_traj_5[2]) + (aB[5, 3] * aU_traj_5[3]) + (aB[5, 4] * aU_traj_5[4]) + (aB[5, 5] * aU_traj_5[5]);
aX_traj_6[6] := (aA[6, 0] * aX_traj_5[0]) + (aA[6, 1] * aX_traj_5[1]) + (aA[6, 2] * aX_traj_5[2]) + (aA[6, 3] * aX_traj_5[3]) + (aA[6, 4] * aX_traj_5[4]) + (aA[6, 5] * aX_traj_5[5]) + (aA[6, 6] * aX_traj_5[6]) + (aA[6, 7] * aX_traj_5[7]) + (aB[6, 0] * aU_traj_5[0]) + (aB[6, 1] * aU_traj_5[1]) + (aB[6, 2] * aU_traj_5[2]) + (aB[6, 3] * aU_traj_5[3]) + (aB[6, 4] * aU_traj_5[4]) + (aB[6, 5] * aU_traj_5[5]);
aX_traj_6[7] := (aA[7, 0] * aX_traj_5[0]) + (aA[7, 1] * aX_traj_5[1]) + (aA[7, 2] * aX_traj_5[2]) + (aA[7, 3] * aX_traj_5[3]) + (aA[7, 4] * aX_traj_5[4]) + (aA[7, 5] * aX_traj_5[5]) + (aA[7, 6] * aX_traj_5[6]) + (aA[7, 7] * aX_traj_5[7]) + (aB[7, 0] * aU_traj_5[0]) + (aB[7, 1] * aU_traj_5[1]) + (aB[7, 2] * aU_traj_5[2]) + (aB[7, 3] * aU_traj_5[3]) + (aB[7, 4] * aU_traj_5[4]) + (aB[7, 5] * aU_traj_5[5]);
(* Stage 7 State Propagation from Stage 6 *)
aX_traj_7[0] := (aA[0, 0] * aX_traj_6[0]) + (aA[0, 1] * aX_traj_6[1]) + (aA[0, 2] * aX_traj_6[2]) + (aA[0, 3] * aX_traj_6[3]) + (aA[0, 4] * aX_traj_6[4]) + (aA[0, 5] * aX_traj_6[5]) + (aA[0, 6] * aX_traj_6[6]) + (aA[0, 7] * aX_traj_6[7]) + (aB[0, 0] * aU_traj_6[0]) + (aB[0, 1] * aU_traj_6[1]) + (aB[0, 2] * aU_traj_6[2]) + (aB[0, 3] * aU_traj_6[3]) + (aB[0, 4] * aU_traj_6[4]) + (aB[0, 5] * aU_traj_6[5]);
aX_traj_7[1] := (aA[1, 0] * aX_traj_6[0]) + (aA[1, 1] * aX_traj_6[1]) + (aA[1, 2] * aX_traj_6[2]) + (aA[1, 3] * aX_traj_6[3]) + (aA[1, 4] * aX_traj_6[4]) + (aA[1, 5] * aX_traj_6[5]) + (aA[1, 6] * aX_traj_6[6]) + (aA[1, 7] * aX_traj_6[7]) + (aB[1, 0] * aU_traj_6[0]) + (aB[1, 1] * aU_traj_6[1]) + (aB[1, 2] * aU_traj_6[2]) + (aB[1, 3] * aU_traj_6[3]) + (aB[1, 4] * aU_traj_6[4]) + (aB[1, 5] * aU_traj_6[5]);
aX_traj_7[2] := (aA[2, 0] * aX_traj_6[0]) + (aA[2, 1] * aX_traj_6[1]) + (aA[2, 2] * aX_traj_6[2]) + (aA[2, 3] * aX_traj_6[3]) + (aA[2, 4] * aX_traj_6[4]) + (aA[2, 5] * aX_traj_6[5]) + (aA[2, 6] * aX_traj_6[6]) + (aA[2, 7] * aX_traj_6[7]) + (aB[2, 0] * aU_traj_6[0]) + (aB[2, 1] * aU_traj_6[1]) + (aB[2, 2] * aU_traj_6[2]) + (aB[2, 3] * aU_traj_6[3]) + (aB[2, 4] * aU_traj_6[4]) + (aB[2, 5] * aU_traj_6[5]);
aX_traj_7[3] := (aA[3, 0] * aX_traj_6[0]) + (aA[3, 1] * aX_traj_6[1]) + (aA[3, 2] * aX_traj_6[2]) + (aA[3, 3] * aX_traj_6[3]) + (aA[3, 4] * aX_traj_6[4]) + (aA[3, 5] * aX_traj_6[5]) + (aA[3, 6] * aX_traj_6[6]) + (aA[3, 7] * aX_traj_6[7]) + (aB[3, 0] * aU_traj_6[0]) + (aB[3, 1] * aU_traj_6[1]) + (aB[3, 2] * aU_traj_6[2]) + (aB[3, 3] * aU_traj_6[3]) + (aB[3, 4] * aU_traj_6[4]) + (aB[3, 5] * aU_traj_6[5]);
aX_traj_7[4] := (aA[4, 0] * aX_traj_6[0]) + (aA[4, 1] * aX_traj_6[1]) + (aA[4, 2] * aX_traj_6[2]) + (aA[4, 3] * aX_traj_6[3]) + (aA[4, 4] * aX_traj_6[4]) + (aA[4, 5] * aX_traj_6[5]) + (aA[4, 6] * aX_traj_6[6]) + (aA[4, 7] * aX_traj_6[7]) + (aB[4, 0] * aU_traj_6[0]) + (aB[4, 1] * aU_traj_6[1]) + (aB[4, 2] * aU_traj_6[2]) + (aB[4, 3] * aU_traj_6[3]) + (aB[4, 4] * aU_traj_6[4]) + (aB[4, 5] * aU_traj_6[5]);
aX_traj_7[5] := (aA[5, 0] * aX_traj_6[0]) + (aA[5, 1] * aX_traj_6[1]) + (aA[5, 2] * aX_traj_6[2]) + (aA[5, 3] * aX_traj_6[3]) + (aA[5, 4] * aX_traj_6[4]) + (aA[5, 5] * aX_traj_6[5]) + (aA[5, 6] * aX_traj_6[6]) + (aA[5, 7] * aX_traj_6[7]) + (aB[5, 0] * aU_traj_6[0]) + (aB[5, 1] * aU_traj_6[1]) + (aB[5, 2] * aU_traj_6[2]) + (aB[5, 3] * aU_traj_6[3]) + (aB[5, 4] * aU_traj_6[4]) + (aB[5, 5] * aU_traj_6[5]);
aX_traj_7[6] := (aA[6, 0] * aX_traj_6[0]) + (aA[6, 1] * aX_traj_6[1]) + (aA[6, 2] * aX_traj_6[2]) + (aA[6, 3] * aX_traj_6[3]) + (aA[6, 4] * aX_traj_6[4]) + (aA[6, 5] * aX_traj_6[5]) + (aA[6, 6] * aX_traj_6[6]) + (aA[6, 7] * aX_traj_6[7]) + (aB[6, 0] * aU_traj_6[0]) + (aB[6, 1] * aU_traj_6[1]) + (aB[6, 2] * aU_traj_6[2]) + (aB[6, 3] * aU_traj_6[3]) + (aB[6, 4] * aU_traj_6[4]) + (aB[6, 5] * aU_traj_6[5]);
aX_traj_7[7] := (aA[7, 0] * aX_traj_6[0]) + (aA[7, 1] * aX_traj_6[1]) + (aA[7, 2] * aX_traj_6[2]) + (aA[7, 3] * aX_traj_6[3]) + (aA[7, 4] * aX_traj_6[4]) + (aA[7, 5] * aX_traj_6[5]) + (aA[7, 6] * aX_traj_6[6]) + (aA[7, 7] * aX_traj_6[7]) + (aB[7, 0] * aU_traj_6[0]) + (aB[7, 1] * aU_traj_6[1]) + (aB[7, 2] * aU_traj_6[2]) + (aB[7, 3] * aU_traj_6[3]) + (aB[7, 4] * aU_traj_6[4]) + (aB[7, 5] * aU_traj_6[5]);
(* Stage 8 State Propagation from Stage 7 *)
aX_traj_8[0] := (aA[0, 0] * aX_traj_7[0]) + (aA[0, 1] * aX_traj_7[1]) + (aA[0, 2] * aX_traj_7[2]) + (aA[0, 3] * aX_traj_7[3]) + (aA[0, 4] * aX_traj_7[4]) + (aA[0, 5] * aX_traj_7[5]) + (aA[0, 6] * aX_traj_7[6]) + (aA[0, 7] * aX_traj_7[7]) + (aB[0, 0] * aU_traj_7[0]) + (aB[0, 1] * aU_traj_7[1]) + (aB[0, 2] * aU_traj_7[2]) + (aB[0, 3] * aU_traj_7[3]) + (aB[0, 4] * aU_traj_7[4]) + (aB[0, 5] * aU_traj_7[5]);
aX_traj_8[1] := (aA[1, 0] * aX_traj_7[0]) + (aA[1, 1] * aX_traj_7[1]) + (aA[1, 2] * aX_traj_7[2]) + (aA[1, 3] * aX_traj_7[3]) + (aA[1, 4] * aX_traj_7[4]) + (aA[1, 5] * aX_traj_7[5]) + (aA[1, 6] * aX_traj_7[6]) + (aA[1, 7] * aX_traj_7[7]) + (aB[1, 0] * aU_traj_7[0]) + (aB[1, 1] * aU_traj_7[1]) + (aB[1, 2] * aU_traj_7[2]) + (aB[1, 3] * aU_traj_7[3]) + (aB[1, 4] * aU_traj_7[4]) + (aB[1, 5] * aU_traj_7[5]);
aX_traj_8[2] := (aA[2, 0] * aX_traj_7[0]) + (aA[2, 1] * aX_traj_7[1]) + (aA[2, 2] * aX_traj_7[2]) + (aA[2, 3] * aX_traj_7[3]) + (aA[2, 4] * aX_traj_7[4]) + (aA[2, 5] * aX_traj_7[5]) + (aA[2, 6] * aX_traj_7[6]) + (aA[2, 7] * aX_traj_7[7]) + (aB[2, 0] * aU_traj_7[0]) + (aB[2, 1] * aU_traj_7[1]) + (aB[2, 2] * aU_traj_7[2]) + (aB[2, 3] * aU_traj_7[3]) + (aB[2, 4] * aU_traj_7[4]) + (aB[2, 5] * aU_traj_7[5]);
aX_traj_8[3] := (aA[3, 0] * aX_traj_7[0]) + (aA[3, 1] * aX_traj_7[1]) + (aA[3, 2] * aX_traj_7[2]) + (aA[3, 3] * aX_traj_7[3]) + (aA[3, 4] * aX_traj_7[4]) + (aA[3, 5] * aX_traj_7[5]) + (aA[3, 6] * aX_traj_7[6]) + (aA[3, 7] * aX_traj_7[7]) + (aB[3, 0] * aU_traj_7[0]) + (aB[3, 1] * aU_traj_7[1]) + (aB[3, 2] * aU_traj_7[2]) + (aB[3, 3] * aU_traj_7[3]) + (aB[3, 4] * aU_traj_7[4]) + (aB[3, 5] * aU_traj_7[5]);
aX_traj_8[4] := (aA[4, 0] * aX_traj_7[0]) + (aA[4, 1] * aX_traj_7[1]) + (aA[4, 2] * aX_traj_7[2]) + (aA[4, 3] * aX_traj_7[3]) + (aA[4, 4] * aX_traj_7[4]) + (aA[4, 5] * aX_traj_7[5]) + (aA[4, 6] * aX_traj_7[6]) + (aA[4, 7] * aX_traj_7[7]) + (aB[4, 0] * aU_traj_7[0]) + (aB[4, 1] * aU_traj_7[1]) + (aB[4, 2] * aU_traj_7[2]) + (aB[4, 3] * aU_traj_7[3]) + (aB[4, 4] * aU_traj_7[4]) + (aB[4, 5] * aU_traj_7[5]);
aX_traj_8[5] := (aA[5, 0] * aX_traj_7[0]) + (aA[5, 1] * aX_traj_7[1]) + (aA[5, 2] * aX_traj_7[2]) + (aA[5, 3] * aX_traj_7[3]) + (aA[5, 4] * aX_traj_7[4]) + (aA[5, 5] * aX_traj_7[5]) + (aA[5, 6] * aX_traj_7[6]) + (aA[5, 7] * aX_traj_7[7]) + (aB[5, 0] * aU_traj_7[0]) + (aB[5, 1] * aU_traj_7[1]) + (aB[5, 2] * aU_traj_7[2]) + (aB[5, 3] * aU_traj_7[3]) + (aB[5, 4] * aU_traj_7[4]) + (aB[5, 5] * aU_traj_7[5]);
aX_traj_8[6] := (aA[6, 0] * aX_traj_7[0]) + (aA[6, 1] * aX_traj_7[1]) + (aA[6, 2] * aX_traj_7[2]) + (aA[6, 3] * aX_traj_7[3]) + (aA[6, 4] * aX_traj_7[4]) + (aA[6, 5] * aX_traj_7[5]) + (aA[6, 6] * aX_traj_7[6]) + (aA[6, 7] * aX_traj_7[7]) + (aB[6, 0] * aU_traj_7[0]) + (aB[6, 1] * aU_traj_7[1]) + (aB[6, 2] * aU_traj_7[2]) + (aB[6, 3] * aU_traj_7[3]) + (aB[6, 4] * aU_traj_7[4]) + (aB[6, 5] * aU_traj_7[5]);
aX_traj_8[7] := (aA[7, 0] * aX_traj_7[0]) + (aA[7, 1] * aX_traj_7[1]) + (aA[7, 2] * aX_traj_7[2]) + (aA[7, 3] * aX_traj_7[3]) + (aA[7, 4] * aX_traj_7[4]) + (aA[7, 5] * aX_traj_7[5]) + (aA[7, 6] * aX_traj_7[6]) + (aA[7, 7] * aX_traj_7[7]) + (aB[7, 0] * aU_traj_7[0]) + (aB[7, 1] * aU_traj_7[1]) + (aB[7, 2] * aU_traj_7[2]) + (aB[7, 3] * aU_traj_7[3]) + (aB[7, 4] * aU_traj_7[4]) + (aB[7, 5] * aU_traj_7[5]);

(* Iteration 2: Terminal Adjoint Costate Vector lambda_8 = aP * (aX_traj_8 - aX_ref_8) *)
aLambda_8[0] := (aP[0, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[0, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[0, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[0, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[0, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[0, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[0, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[0, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[1] := (aP[1, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[1, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[1, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[1, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[1, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[1, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[1, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[1, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[2] := (aP[2, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[2, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[2, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[2, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[2, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[2, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[2, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[2, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[3] := (aP[3, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[3, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[3, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[3, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[3, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[3, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[3, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[3, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[4] := (aP[4, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[4, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[4, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[4, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[4, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[4, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[4, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[4, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[5] := (aP[5, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[5, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[5, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[5, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[5, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[5, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[5, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[5, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[6] := (aP[6, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[6, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[6, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[6, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[6, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[6, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[6, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[6, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_8[7] := (aP[7, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aP[7, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aP[7, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aP[7, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aP[7, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aP[7, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aP[7, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aP[7, 7] * (aX_traj_8[7] - aX_ref_8[7]));

(* Iteration 2: Backward Adjoint Costate Recurrence across Stages 7 down to 0 *)
(* Adjoint Costate Vector Stage 7 from Stage 8 *)
aLambda_7[0] := (aA[0, 0] * aLambda_8[0]) + (aA[1, 0] * aLambda_8[1]) + (aA[2, 0] * aLambda_8[2]) + (aA[3, 0] * aLambda_8[3]) + (aA[4, 0] * aLambda_8[4]) + (aA[5, 0] * aLambda_8[5]) + (aA[6, 0] * aLambda_8[6]) + (aA[7, 0] * aLambda_8[7]) + (aQ[0, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[0, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[0, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[0, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[0, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[0, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[0, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[0, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[1] := (aA[0, 1] * aLambda_8[0]) + (aA[1, 1] * aLambda_8[1]) + (aA[2, 1] * aLambda_8[2]) + (aA[3, 1] * aLambda_8[3]) + (aA[4, 1] * aLambda_8[4]) + (aA[5, 1] * aLambda_8[5]) + (aA[6, 1] * aLambda_8[6]) + (aA[7, 1] * aLambda_8[7]) + (aQ[1, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[1, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[1, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[1, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[1, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[1, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[1, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[1, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[2] := (aA[0, 2] * aLambda_8[0]) + (aA[1, 2] * aLambda_8[1]) + (aA[2, 2] * aLambda_8[2]) + (aA[3, 2] * aLambda_8[3]) + (aA[4, 2] * aLambda_8[4]) + (aA[5, 2] * aLambda_8[5]) + (aA[6, 2] * aLambda_8[6]) + (aA[7, 2] * aLambda_8[7]) + (aQ[2, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[2, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[2, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[2, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[2, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[2, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[2, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[2, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[3] := (aA[0, 3] * aLambda_8[0]) + (aA[1, 3] * aLambda_8[1]) + (aA[2, 3] * aLambda_8[2]) + (aA[3, 3] * aLambda_8[3]) + (aA[4, 3] * aLambda_8[4]) + (aA[5, 3] * aLambda_8[5]) + (aA[6, 3] * aLambda_8[6]) + (aA[7, 3] * aLambda_8[7]) + (aQ[3, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[3, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[3, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[3, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[3, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[3, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[3, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[3, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[4] := (aA[0, 4] * aLambda_8[0]) + (aA[1, 4] * aLambda_8[1]) + (aA[2, 4] * aLambda_8[2]) + (aA[3, 4] * aLambda_8[3]) + (aA[4, 4] * aLambda_8[4]) + (aA[5, 4] * aLambda_8[5]) + (aA[6, 4] * aLambda_8[6]) + (aA[7, 4] * aLambda_8[7]) + (aQ[4, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[4, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[4, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[4, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[4, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[4, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[4, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[4, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[5] := (aA[0, 5] * aLambda_8[0]) + (aA[1, 5] * aLambda_8[1]) + (aA[2, 5] * aLambda_8[2]) + (aA[3, 5] * aLambda_8[3]) + (aA[4, 5] * aLambda_8[4]) + (aA[5, 5] * aLambda_8[5]) + (aA[6, 5] * aLambda_8[6]) + (aA[7, 5] * aLambda_8[7]) + (aQ[5, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[5, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[5, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[5, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[5, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[5, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[5, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[5, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[6] := (aA[0, 6] * aLambda_8[0]) + (aA[1, 6] * aLambda_8[1]) + (aA[2, 6] * aLambda_8[2]) + (aA[3, 6] * aLambda_8[3]) + (aA[4, 6] * aLambda_8[4]) + (aA[5, 6] * aLambda_8[5]) + (aA[6, 6] * aLambda_8[6]) + (aA[7, 6] * aLambda_8[7]) + (aQ[6, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[6, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[6, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[6, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[6, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[6, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[6, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[6, 7] * (aX_traj_8[7] - aX_ref_8[7]));
aLambda_7[7] := (aA[0, 7] * aLambda_8[0]) + (aA[1, 7] * aLambda_8[1]) + (aA[2, 7] * aLambda_8[2]) + (aA[3, 7] * aLambda_8[3]) + (aA[4, 7] * aLambda_8[4]) + (aA[5, 7] * aLambda_8[5]) + (aA[6, 7] * aLambda_8[6]) + (aA[7, 7] * aLambda_8[7]) + (aQ[7, 0] * (aX_traj_8[0] - aX_ref_8[0])) + (aQ[7, 1] * (aX_traj_8[1] - aX_ref_8[1])) + (aQ[7, 2] * (aX_traj_8[2] - aX_ref_8[2])) + (aQ[7, 3] * (aX_traj_8[3] - aX_ref_8[3])) + (aQ[7, 4] * (aX_traj_8[4] - aX_ref_8[4])) + (aQ[7, 5] * (aX_traj_8[5] - aX_ref_8[5])) + (aQ[7, 6] * (aX_traj_8[6] - aX_ref_8[6])) + (aQ[7, 7] * (aX_traj_8[7] - aX_ref_8[7]));
(* Adjoint Costate Vector Stage 6 from Stage 7 *)
aLambda_6[0] := (aA[0, 0] * aLambda_7[0]) + (aA[1, 0] * aLambda_7[1]) + (aA[2, 0] * aLambda_7[2]) + (aA[3, 0] * aLambda_7[3]) + (aA[4, 0] * aLambda_7[4]) + (aA[5, 0] * aLambda_7[5]) + (aA[6, 0] * aLambda_7[6]) + (aA[7, 0] * aLambda_7[7]) + (aQ[0, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[0, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[0, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[0, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[0, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[0, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[0, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[0, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[1] := (aA[0, 1] * aLambda_7[0]) + (aA[1, 1] * aLambda_7[1]) + (aA[2, 1] * aLambda_7[2]) + (aA[3, 1] * aLambda_7[3]) + (aA[4, 1] * aLambda_7[4]) + (aA[5, 1] * aLambda_7[5]) + (aA[6, 1] * aLambda_7[6]) + (aA[7, 1] * aLambda_7[7]) + (aQ[1, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[1, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[1, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[1, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[1, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[1, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[1, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[1, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[2] := (aA[0, 2] * aLambda_7[0]) + (aA[1, 2] * aLambda_7[1]) + (aA[2, 2] * aLambda_7[2]) + (aA[3, 2] * aLambda_7[3]) + (aA[4, 2] * aLambda_7[4]) + (aA[5, 2] * aLambda_7[5]) + (aA[6, 2] * aLambda_7[6]) + (aA[7, 2] * aLambda_7[7]) + (aQ[2, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[2, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[2, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[2, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[2, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[2, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[2, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[2, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[3] := (aA[0, 3] * aLambda_7[0]) + (aA[1, 3] * aLambda_7[1]) + (aA[2, 3] * aLambda_7[2]) + (aA[3, 3] * aLambda_7[3]) + (aA[4, 3] * aLambda_7[4]) + (aA[5, 3] * aLambda_7[5]) + (aA[6, 3] * aLambda_7[6]) + (aA[7, 3] * aLambda_7[7]) + (aQ[3, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[3, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[3, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[3, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[3, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[3, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[3, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[3, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[4] := (aA[0, 4] * aLambda_7[0]) + (aA[1, 4] * aLambda_7[1]) + (aA[2, 4] * aLambda_7[2]) + (aA[3, 4] * aLambda_7[3]) + (aA[4, 4] * aLambda_7[4]) + (aA[5, 4] * aLambda_7[5]) + (aA[6, 4] * aLambda_7[6]) + (aA[7, 4] * aLambda_7[7]) + (aQ[4, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[4, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[4, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[4, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[4, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[4, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[4, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[4, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[5] := (aA[0, 5] * aLambda_7[0]) + (aA[1, 5] * aLambda_7[1]) + (aA[2, 5] * aLambda_7[2]) + (aA[3, 5] * aLambda_7[3]) + (aA[4, 5] * aLambda_7[4]) + (aA[5, 5] * aLambda_7[5]) + (aA[6, 5] * aLambda_7[6]) + (aA[7, 5] * aLambda_7[7]) + (aQ[5, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[5, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[5, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[5, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[5, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[5, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[5, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[5, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[6] := (aA[0, 6] * aLambda_7[0]) + (aA[1, 6] * aLambda_7[1]) + (aA[2, 6] * aLambda_7[2]) + (aA[3, 6] * aLambda_7[3]) + (aA[4, 6] * aLambda_7[4]) + (aA[5, 6] * aLambda_7[5]) + (aA[6, 6] * aLambda_7[6]) + (aA[7, 6] * aLambda_7[7]) + (aQ[6, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[6, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[6, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[6, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[6, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[6, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[6, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[6, 7] * (aX_traj_7[7] - aX_ref_7[7]));
aLambda_6[7] := (aA[0, 7] * aLambda_7[0]) + (aA[1, 7] * aLambda_7[1]) + (aA[2, 7] * aLambda_7[2]) + (aA[3, 7] * aLambda_7[3]) + (aA[4, 7] * aLambda_7[4]) + (aA[5, 7] * aLambda_7[5]) + (aA[6, 7] * aLambda_7[6]) + (aA[7, 7] * aLambda_7[7]) + (aQ[7, 0] * (aX_traj_7[0] - aX_ref_7[0])) + (aQ[7, 1] * (aX_traj_7[1] - aX_ref_7[1])) + (aQ[7, 2] * (aX_traj_7[2] - aX_ref_7[2])) + (aQ[7, 3] * (aX_traj_7[3] - aX_ref_7[3])) + (aQ[7, 4] * (aX_traj_7[4] - aX_ref_7[4])) + (aQ[7, 5] * (aX_traj_7[5] - aX_ref_7[5])) + (aQ[7, 6] * (aX_traj_7[6] - aX_ref_7[6])) + (aQ[7, 7] * (aX_traj_7[7] - aX_ref_7[7]));
(* Adjoint Costate Vector Stage 5 from Stage 6 *)
aLambda_5[0] := (aA[0, 0] * aLambda_6[0]) + (aA[1, 0] * aLambda_6[1]) + (aA[2, 0] * aLambda_6[2]) + (aA[3, 0] * aLambda_6[3]) + (aA[4, 0] * aLambda_6[4]) + (aA[5, 0] * aLambda_6[5]) + (aA[6, 0] * aLambda_6[6]) + (aA[7, 0] * aLambda_6[7]) + (aQ[0, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[0, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[0, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[0, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[0, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[0, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[0, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[0, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[1] := (aA[0, 1] * aLambda_6[0]) + (aA[1, 1] * aLambda_6[1]) + (aA[2, 1] * aLambda_6[2]) + (aA[3, 1] * aLambda_6[3]) + (aA[4, 1] * aLambda_6[4]) + (aA[5, 1] * aLambda_6[5]) + (aA[6, 1] * aLambda_6[6]) + (aA[7, 1] * aLambda_6[7]) + (aQ[1, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[1, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[1, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[1, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[1, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[1, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[1, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[1, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[2] := (aA[0, 2] * aLambda_6[0]) + (aA[1, 2] * aLambda_6[1]) + (aA[2, 2] * aLambda_6[2]) + (aA[3, 2] * aLambda_6[3]) + (aA[4, 2] * aLambda_6[4]) + (aA[5, 2] * aLambda_6[5]) + (aA[6, 2] * aLambda_6[6]) + (aA[7, 2] * aLambda_6[7]) + (aQ[2, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[2, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[2, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[2, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[2, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[2, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[2, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[2, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[3] := (aA[0, 3] * aLambda_6[0]) + (aA[1, 3] * aLambda_6[1]) + (aA[2, 3] * aLambda_6[2]) + (aA[3, 3] * aLambda_6[3]) + (aA[4, 3] * aLambda_6[4]) + (aA[5, 3] * aLambda_6[5]) + (aA[6, 3] * aLambda_6[6]) + (aA[7, 3] * aLambda_6[7]) + (aQ[3, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[3, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[3, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[3, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[3, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[3, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[3, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[3, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[4] := (aA[0, 4] * aLambda_6[0]) + (aA[1, 4] * aLambda_6[1]) + (aA[2, 4] * aLambda_6[2]) + (aA[3, 4] * aLambda_6[3]) + (aA[4, 4] * aLambda_6[4]) + (aA[5, 4] * aLambda_6[5]) + (aA[6, 4] * aLambda_6[6]) + (aA[7, 4] * aLambda_6[7]) + (aQ[4, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[4, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[4, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[4, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[4, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[4, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[4, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[4, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[5] := (aA[0, 5] * aLambda_6[0]) + (aA[1, 5] * aLambda_6[1]) + (aA[2, 5] * aLambda_6[2]) + (aA[3, 5] * aLambda_6[3]) + (aA[4, 5] * aLambda_6[4]) + (aA[5, 5] * aLambda_6[5]) + (aA[6, 5] * aLambda_6[6]) + (aA[7, 5] * aLambda_6[7]) + (aQ[5, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[5, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[5, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[5, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[5, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[5, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[5, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[5, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[6] := (aA[0, 6] * aLambda_6[0]) + (aA[1, 6] * aLambda_6[1]) + (aA[2, 6] * aLambda_6[2]) + (aA[3, 6] * aLambda_6[3]) + (aA[4, 6] * aLambda_6[4]) + (aA[5, 6] * aLambda_6[5]) + (aA[6, 6] * aLambda_6[6]) + (aA[7, 6] * aLambda_6[7]) + (aQ[6, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[6, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[6, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[6, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[6, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[6, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[6, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[6, 7] * (aX_traj_6[7] - aX_ref_6[7]));
aLambda_5[7] := (aA[0, 7] * aLambda_6[0]) + (aA[1, 7] * aLambda_6[1]) + (aA[2, 7] * aLambda_6[2]) + (aA[3, 7] * aLambda_6[3]) + (aA[4, 7] * aLambda_6[4]) + (aA[5, 7] * aLambda_6[5]) + (aA[6, 7] * aLambda_6[6]) + (aA[7, 7] * aLambda_6[7]) + (aQ[7, 0] * (aX_traj_6[0] - aX_ref_6[0])) + (aQ[7, 1] * (aX_traj_6[1] - aX_ref_6[1])) + (aQ[7, 2] * (aX_traj_6[2] - aX_ref_6[2])) + (aQ[7, 3] * (aX_traj_6[3] - aX_ref_6[3])) + (aQ[7, 4] * (aX_traj_6[4] - aX_ref_6[4])) + (aQ[7, 5] * (aX_traj_6[5] - aX_ref_6[5])) + (aQ[7, 6] * (aX_traj_6[6] - aX_ref_6[6])) + (aQ[7, 7] * (aX_traj_6[7] - aX_ref_6[7]));
(* Adjoint Costate Vector Stage 4 from Stage 5 *)
aLambda_4[0] := (aA[0, 0] * aLambda_5[0]) + (aA[1, 0] * aLambda_5[1]) + (aA[2, 0] * aLambda_5[2]) + (aA[3, 0] * aLambda_5[3]) + (aA[4, 0] * aLambda_5[4]) + (aA[5, 0] * aLambda_5[5]) + (aA[6, 0] * aLambda_5[6]) + (aA[7, 0] * aLambda_5[7]) + (aQ[0, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[0, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[0, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[0, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[0, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[0, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[0, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[0, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[1] := (aA[0, 1] * aLambda_5[0]) + (aA[1, 1] * aLambda_5[1]) + (aA[2, 1] * aLambda_5[2]) + (aA[3, 1] * aLambda_5[3]) + (aA[4, 1] * aLambda_5[4]) + (aA[5, 1] * aLambda_5[5]) + (aA[6, 1] * aLambda_5[6]) + (aA[7, 1] * aLambda_5[7]) + (aQ[1, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[1, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[1, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[1, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[1, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[1, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[1, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[1, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[2] := (aA[0, 2] * aLambda_5[0]) + (aA[1, 2] * aLambda_5[1]) + (aA[2, 2] * aLambda_5[2]) + (aA[3, 2] * aLambda_5[3]) + (aA[4, 2] * aLambda_5[4]) + (aA[5, 2] * aLambda_5[5]) + (aA[6, 2] * aLambda_5[6]) + (aA[7, 2] * aLambda_5[7]) + (aQ[2, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[2, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[2, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[2, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[2, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[2, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[2, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[2, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[3] := (aA[0, 3] * aLambda_5[0]) + (aA[1, 3] * aLambda_5[1]) + (aA[2, 3] * aLambda_5[2]) + (aA[3, 3] * aLambda_5[3]) + (aA[4, 3] * aLambda_5[4]) + (aA[5, 3] * aLambda_5[5]) + (aA[6, 3] * aLambda_5[6]) + (aA[7, 3] * aLambda_5[7]) + (aQ[3, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[3, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[3, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[3, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[3, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[3, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[3, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[3, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[4] := (aA[0, 4] * aLambda_5[0]) + (aA[1, 4] * aLambda_5[1]) + (aA[2, 4] * aLambda_5[2]) + (aA[3, 4] * aLambda_5[3]) + (aA[4, 4] * aLambda_5[4]) + (aA[5, 4] * aLambda_5[5]) + (aA[6, 4] * aLambda_5[6]) + (aA[7, 4] * aLambda_5[7]) + (aQ[4, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[4, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[4, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[4, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[4, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[4, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[4, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[4, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[5] := (aA[0, 5] * aLambda_5[0]) + (aA[1, 5] * aLambda_5[1]) + (aA[2, 5] * aLambda_5[2]) + (aA[3, 5] * aLambda_5[3]) + (aA[4, 5] * aLambda_5[4]) + (aA[5, 5] * aLambda_5[5]) + (aA[6, 5] * aLambda_5[6]) + (aA[7, 5] * aLambda_5[7]) + (aQ[5, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[5, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[5, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[5, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[5, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[5, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[5, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[5, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[6] := (aA[0, 6] * aLambda_5[0]) + (aA[1, 6] * aLambda_5[1]) + (aA[2, 6] * aLambda_5[2]) + (aA[3, 6] * aLambda_5[3]) + (aA[4, 6] * aLambda_5[4]) + (aA[5, 6] * aLambda_5[5]) + (aA[6, 6] * aLambda_5[6]) + (aA[7, 6] * aLambda_5[7]) + (aQ[6, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[6, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[6, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[6, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[6, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[6, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[6, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[6, 7] * (aX_traj_5[7] - aX_ref_5[7]));
aLambda_4[7] := (aA[0, 7] * aLambda_5[0]) + (aA[1, 7] * aLambda_5[1]) + (aA[2, 7] * aLambda_5[2]) + (aA[3, 7] * aLambda_5[3]) + (aA[4, 7] * aLambda_5[4]) + (aA[5, 7] * aLambda_5[5]) + (aA[6, 7] * aLambda_5[6]) + (aA[7, 7] * aLambda_5[7]) + (aQ[7, 0] * (aX_traj_5[0] - aX_ref_5[0])) + (aQ[7, 1] * (aX_traj_5[1] - aX_ref_5[1])) + (aQ[7, 2] * (aX_traj_5[2] - aX_ref_5[2])) + (aQ[7, 3] * (aX_traj_5[3] - aX_ref_5[3])) + (aQ[7, 4] * (aX_traj_5[4] - aX_ref_5[4])) + (aQ[7, 5] * (aX_traj_5[5] - aX_ref_5[5])) + (aQ[7, 6] * (aX_traj_5[6] - aX_ref_5[6])) + (aQ[7, 7] * (aX_traj_5[7] - aX_ref_5[7]));
(* Adjoint Costate Vector Stage 3 from Stage 4 *)
aLambda_3[0] := (aA[0, 0] * aLambda_4[0]) + (aA[1, 0] * aLambda_4[1]) + (aA[2, 0] * aLambda_4[2]) + (aA[3, 0] * aLambda_4[3]) + (aA[4, 0] * aLambda_4[4]) + (aA[5, 0] * aLambda_4[5]) + (aA[6, 0] * aLambda_4[6]) + (aA[7, 0] * aLambda_4[7]) + (aQ[0, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[0, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[0, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[0, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[0, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[0, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[0, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[0, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[1] := (aA[0, 1] * aLambda_4[0]) + (aA[1, 1] * aLambda_4[1]) + (aA[2, 1] * aLambda_4[2]) + (aA[3, 1] * aLambda_4[3]) + (aA[4, 1] * aLambda_4[4]) + (aA[5, 1] * aLambda_4[5]) + (aA[6, 1] * aLambda_4[6]) + (aA[7, 1] * aLambda_4[7]) + (aQ[1, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[1, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[1, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[1, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[1, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[1, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[1, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[1, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[2] := (aA[0, 2] * aLambda_4[0]) + (aA[1, 2] * aLambda_4[1]) + (aA[2, 2] * aLambda_4[2]) + (aA[3, 2] * aLambda_4[3]) + (aA[4, 2] * aLambda_4[4]) + (aA[5, 2] * aLambda_4[5]) + (aA[6, 2] * aLambda_4[6]) + (aA[7, 2] * aLambda_4[7]) + (aQ[2, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[2, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[2, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[2, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[2, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[2, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[2, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[2, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[3] := (aA[0, 3] * aLambda_4[0]) + (aA[1, 3] * aLambda_4[1]) + (aA[2, 3] * aLambda_4[2]) + (aA[3, 3] * aLambda_4[3]) + (aA[4, 3] * aLambda_4[4]) + (aA[5, 3] * aLambda_4[5]) + (aA[6, 3] * aLambda_4[6]) + (aA[7, 3] * aLambda_4[7]) + (aQ[3, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[3, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[3, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[3, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[3, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[3, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[3, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[3, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[4] := (aA[0, 4] * aLambda_4[0]) + (aA[1, 4] * aLambda_4[1]) + (aA[2, 4] * aLambda_4[2]) + (aA[3, 4] * aLambda_4[3]) + (aA[4, 4] * aLambda_4[4]) + (aA[5, 4] * aLambda_4[5]) + (aA[6, 4] * aLambda_4[6]) + (aA[7, 4] * aLambda_4[7]) + (aQ[4, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[4, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[4, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[4, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[4, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[4, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[4, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[4, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[5] := (aA[0, 5] * aLambda_4[0]) + (aA[1, 5] * aLambda_4[1]) + (aA[2, 5] * aLambda_4[2]) + (aA[3, 5] * aLambda_4[3]) + (aA[4, 5] * aLambda_4[4]) + (aA[5, 5] * aLambda_4[5]) + (aA[6, 5] * aLambda_4[6]) + (aA[7, 5] * aLambda_4[7]) + (aQ[5, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[5, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[5, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[5, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[5, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[5, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[5, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[5, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[6] := (aA[0, 6] * aLambda_4[0]) + (aA[1, 6] * aLambda_4[1]) + (aA[2, 6] * aLambda_4[2]) + (aA[3, 6] * aLambda_4[3]) + (aA[4, 6] * aLambda_4[4]) + (aA[5, 6] * aLambda_4[5]) + (aA[6, 6] * aLambda_4[6]) + (aA[7, 6] * aLambda_4[7]) + (aQ[6, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[6, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[6, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[6, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[6, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[6, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[6, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[6, 7] * (aX_traj_4[7] - aX_ref_4[7]));
aLambda_3[7] := (aA[0, 7] * aLambda_4[0]) + (aA[1, 7] * aLambda_4[1]) + (aA[2, 7] * aLambda_4[2]) + (aA[3, 7] * aLambda_4[3]) + (aA[4, 7] * aLambda_4[4]) + (aA[5, 7] * aLambda_4[5]) + (aA[6, 7] * aLambda_4[6]) + (aA[7, 7] * aLambda_4[7]) + (aQ[7, 0] * (aX_traj_4[0] - aX_ref_4[0])) + (aQ[7, 1] * (aX_traj_4[1] - aX_ref_4[1])) + (aQ[7, 2] * (aX_traj_4[2] - aX_ref_4[2])) + (aQ[7, 3] * (aX_traj_4[3] - aX_ref_4[3])) + (aQ[7, 4] * (aX_traj_4[4] - aX_ref_4[4])) + (aQ[7, 5] * (aX_traj_4[5] - aX_ref_4[5])) + (aQ[7, 6] * (aX_traj_4[6] - aX_ref_4[6])) + (aQ[7, 7] * (aX_traj_4[7] - aX_ref_4[7]));
(* Adjoint Costate Vector Stage 2 from Stage 3 *)
aLambda_2[0] := (aA[0, 0] * aLambda_3[0]) + (aA[1, 0] * aLambda_3[1]) + (aA[2, 0] * aLambda_3[2]) + (aA[3, 0] * aLambda_3[3]) + (aA[4, 0] * aLambda_3[4]) + (aA[5, 0] * aLambda_3[5]) + (aA[6, 0] * aLambda_3[6]) + (aA[7, 0] * aLambda_3[7]) + (aQ[0, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[0, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[0, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[0, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[0, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[0, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[0, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[0, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[1] := (aA[0, 1] * aLambda_3[0]) + (aA[1, 1] * aLambda_3[1]) + (aA[2, 1] * aLambda_3[2]) + (aA[3, 1] * aLambda_3[3]) + (aA[4, 1] * aLambda_3[4]) + (aA[5, 1] * aLambda_3[5]) + (aA[6, 1] * aLambda_3[6]) + (aA[7, 1] * aLambda_3[7]) + (aQ[1, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[1, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[1, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[1, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[1, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[1, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[1, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[1, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[2] := (aA[0, 2] * aLambda_3[0]) + (aA[1, 2] * aLambda_3[1]) + (aA[2, 2] * aLambda_3[2]) + (aA[3, 2] * aLambda_3[3]) + (aA[4, 2] * aLambda_3[4]) + (aA[5, 2] * aLambda_3[5]) + (aA[6, 2] * aLambda_3[6]) + (aA[7, 2] * aLambda_3[7]) + (aQ[2, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[2, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[2, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[2, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[2, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[2, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[2, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[2, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[3] := (aA[0, 3] * aLambda_3[0]) + (aA[1, 3] * aLambda_3[1]) + (aA[2, 3] * aLambda_3[2]) + (aA[3, 3] * aLambda_3[3]) + (aA[4, 3] * aLambda_3[4]) + (aA[5, 3] * aLambda_3[5]) + (aA[6, 3] * aLambda_3[6]) + (aA[7, 3] * aLambda_3[7]) + (aQ[3, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[3, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[3, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[3, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[3, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[3, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[3, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[3, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[4] := (aA[0, 4] * aLambda_3[0]) + (aA[1, 4] * aLambda_3[1]) + (aA[2, 4] * aLambda_3[2]) + (aA[3, 4] * aLambda_3[3]) + (aA[4, 4] * aLambda_3[4]) + (aA[5, 4] * aLambda_3[5]) + (aA[6, 4] * aLambda_3[6]) + (aA[7, 4] * aLambda_3[7]) + (aQ[4, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[4, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[4, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[4, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[4, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[4, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[4, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[4, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[5] := (aA[0, 5] * aLambda_3[0]) + (aA[1, 5] * aLambda_3[1]) + (aA[2, 5] * aLambda_3[2]) + (aA[3, 5] * aLambda_3[3]) + (aA[4, 5] * aLambda_3[4]) + (aA[5, 5] * aLambda_3[5]) + (aA[6, 5] * aLambda_3[6]) + (aA[7, 5] * aLambda_3[7]) + (aQ[5, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[5, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[5, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[5, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[5, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[5, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[5, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[5, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[6] := (aA[0, 6] * aLambda_3[0]) + (aA[1, 6] * aLambda_3[1]) + (aA[2, 6] * aLambda_3[2]) + (aA[3, 6] * aLambda_3[3]) + (aA[4, 6] * aLambda_3[4]) + (aA[5, 6] * aLambda_3[5]) + (aA[6, 6] * aLambda_3[6]) + (aA[7, 6] * aLambda_3[7]) + (aQ[6, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[6, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[6, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[6, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[6, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[6, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[6, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[6, 7] * (aX_traj_3[7] - aX_ref_3[7]));
aLambda_2[7] := (aA[0, 7] * aLambda_3[0]) + (aA[1, 7] * aLambda_3[1]) + (aA[2, 7] * aLambda_3[2]) + (aA[3, 7] * aLambda_3[3]) + (aA[4, 7] * aLambda_3[4]) + (aA[5, 7] * aLambda_3[5]) + (aA[6, 7] * aLambda_3[6]) + (aA[7, 7] * aLambda_3[7]) + (aQ[7, 0] * (aX_traj_3[0] - aX_ref_3[0])) + (aQ[7, 1] * (aX_traj_3[1] - aX_ref_3[1])) + (aQ[7, 2] * (aX_traj_3[2] - aX_ref_3[2])) + (aQ[7, 3] * (aX_traj_3[3] - aX_ref_3[3])) + (aQ[7, 4] * (aX_traj_3[4] - aX_ref_3[4])) + (aQ[7, 5] * (aX_traj_3[5] - aX_ref_3[5])) + (aQ[7, 6] * (aX_traj_3[6] - aX_ref_3[6])) + (aQ[7, 7] * (aX_traj_3[7] - aX_ref_3[7]));
(* Adjoint Costate Vector Stage 1 from Stage 2 *)
aLambda_1[0] := (aA[0, 0] * aLambda_2[0]) + (aA[1, 0] * aLambda_2[1]) + (aA[2, 0] * aLambda_2[2]) + (aA[3, 0] * aLambda_2[3]) + (aA[4, 0] * aLambda_2[4]) + (aA[5, 0] * aLambda_2[5]) + (aA[6, 0] * aLambda_2[6]) + (aA[7, 0] * aLambda_2[7]) + (aQ[0, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[0, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[0, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[0, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[0, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[0, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[0, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[0, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[1] := (aA[0, 1] * aLambda_2[0]) + (aA[1, 1] * aLambda_2[1]) + (aA[2, 1] * aLambda_2[2]) + (aA[3, 1] * aLambda_2[3]) + (aA[4, 1] * aLambda_2[4]) + (aA[5, 1] * aLambda_2[5]) + (aA[6, 1] * aLambda_2[6]) + (aA[7, 1] * aLambda_2[7]) + (aQ[1, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[1, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[1, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[1, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[1, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[1, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[1, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[1, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[2] := (aA[0, 2] * aLambda_2[0]) + (aA[1, 2] * aLambda_2[1]) + (aA[2, 2] * aLambda_2[2]) + (aA[3, 2] * aLambda_2[3]) + (aA[4, 2] * aLambda_2[4]) + (aA[5, 2] * aLambda_2[5]) + (aA[6, 2] * aLambda_2[6]) + (aA[7, 2] * aLambda_2[7]) + (aQ[2, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[2, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[2, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[2, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[2, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[2, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[2, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[2, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[3] := (aA[0, 3] * aLambda_2[0]) + (aA[1, 3] * aLambda_2[1]) + (aA[2, 3] * aLambda_2[2]) + (aA[3, 3] * aLambda_2[3]) + (aA[4, 3] * aLambda_2[4]) + (aA[5, 3] * aLambda_2[5]) + (aA[6, 3] * aLambda_2[6]) + (aA[7, 3] * aLambda_2[7]) + (aQ[3, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[3, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[3, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[3, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[3, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[3, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[3, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[3, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[4] := (aA[0, 4] * aLambda_2[0]) + (aA[1, 4] * aLambda_2[1]) + (aA[2, 4] * aLambda_2[2]) + (aA[3, 4] * aLambda_2[3]) + (aA[4, 4] * aLambda_2[4]) + (aA[5, 4] * aLambda_2[5]) + (aA[6, 4] * aLambda_2[6]) + (aA[7, 4] * aLambda_2[7]) + (aQ[4, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[4, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[4, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[4, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[4, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[4, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[4, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[4, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[5] := (aA[0, 5] * aLambda_2[0]) + (aA[1, 5] * aLambda_2[1]) + (aA[2, 5] * aLambda_2[2]) + (aA[3, 5] * aLambda_2[3]) + (aA[4, 5] * aLambda_2[4]) + (aA[5, 5] * aLambda_2[5]) + (aA[6, 5] * aLambda_2[6]) + (aA[7, 5] * aLambda_2[7]) + (aQ[5, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[5, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[5, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[5, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[5, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[5, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[5, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[5, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[6] := (aA[0, 6] * aLambda_2[0]) + (aA[1, 6] * aLambda_2[1]) + (aA[2, 6] * aLambda_2[2]) + (aA[3, 6] * aLambda_2[3]) + (aA[4, 6] * aLambda_2[4]) + (aA[5, 6] * aLambda_2[5]) + (aA[6, 6] * aLambda_2[6]) + (aA[7, 6] * aLambda_2[7]) + (aQ[6, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[6, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[6, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[6, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[6, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[6, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[6, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[6, 7] * (aX_traj_2[7] - aX_ref_2[7]));
aLambda_1[7] := (aA[0, 7] * aLambda_2[0]) + (aA[1, 7] * aLambda_2[1]) + (aA[2, 7] * aLambda_2[2]) + (aA[3, 7] * aLambda_2[3]) + (aA[4, 7] * aLambda_2[4]) + (aA[5, 7] * aLambda_2[5]) + (aA[6, 7] * aLambda_2[6]) + (aA[7, 7] * aLambda_2[7]) + (aQ[7, 0] * (aX_traj_2[0] - aX_ref_2[0])) + (aQ[7, 1] * (aX_traj_2[1] - aX_ref_2[1])) + (aQ[7, 2] * (aX_traj_2[2] - aX_ref_2[2])) + (aQ[7, 3] * (aX_traj_2[3] - aX_ref_2[3])) + (aQ[7, 4] * (aX_traj_2[4] - aX_ref_2[4])) + (aQ[7, 5] * (aX_traj_2[5] - aX_ref_2[5])) + (aQ[7, 6] * (aX_traj_2[6] - aX_ref_2[6])) + (aQ[7, 7] * (aX_traj_2[7] - aX_ref_2[7]));
(* Adjoint Costate Vector Stage 0 from Stage 1 *)
aLambda_0[0] := (aA[0, 0] * aLambda_1[0]) + (aA[1, 0] * aLambda_1[1]) + (aA[2, 0] * aLambda_1[2]) + (aA[3, 0] * aLambda_1[3]) + (aA[4, 0] * aLambda_1[4]) + (aA[5, 0] * aLambda_1[5]) + (aA[6, 0] * aLambda_1[6]) + (aA[7, 0] * aLambda_1[7]) + (aQ[0, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[0, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[0, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[0, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[0, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[0, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[0, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[0, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[1] := (aA[0, 1] * aLambda_1[0]) + (aA[1, 1] * aLambda_1[1]) + (aA[2, 1] * aLambda_1[2]) + (aA[3, 1] * aLambda_1[3]) + (aA[4, 1] * aLambda_1[4]) + (aA[5, 1] * aLambda_1[5]) + (aA[6, 1] * aLambda_1[6]) + (aA[7, 1] * aLambda_1[7]) + (aQ[1, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[1, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[1, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[1, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[1, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[1, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[1, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[1, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[2] := (aA[0, 2] * aLambda_1[0]) + (aA[1, 2] * aLambda_1[1]) + (aA[2, 2] * aLambda_1[2]) + (aA[3, 2] * aLambda_1[3]) + (aA[4, 2] * aLambda_1[4]) + (aA[5, 2] * aLambda_1[5]) + (aA[6, 2] * aLambda_1[6]) + (aA[7, 2] * aLambda_1[7]) + (aQ[2, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[2, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[2, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[2, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[2, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[2, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[2, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[2, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[3] := (aA[0, 3] * aLambda_1[0]) + (aA[1, 3] * aLambda_1[1]) + (aA[2, 3] * aLambda_1[2]) + (aA[3, 3] * aLambda_1[3]) + (aA[4, 3] * aLambda_1[4]) + (aA[5, 3] * aLambda_1[5]) + (aA[6, 3] * aLambda_1[6]) + (aA[7, 3] * aLambda_1[7]) + (aQ[3, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[3, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[3, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[3, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[3, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[3, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[3, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[3, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[4] := (aA[0, 4] * aLambda_1[0]) + (aA[1, 4] * aLambda_1[1]) + (aA[2, 4] * aLambda_1[2]) + (aA[3, 4] * aLambda_1[3]) + (aA[4, 4] * aLambda_1[4]) + (aA[5, 4] * aLambda_1[5]) + (aA[6, 4] * aLambda_1[6]) + (aA[7, 4] * aLambda_1[7]) + (aQ[4, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[4, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[4, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[4, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[4, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[4, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[4, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[4, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[5] := (aA[0, 5] * aLambda_1[0]) + (aA[1, 5] * aLambda_1[1]) + (aA[2, 5] * aLambda_1[2]) + (aA[3, 5] * aLambda_1[3]) + (aA[4, 5] * aLambda_1[4]) + (aA[5, 5] * aLambda_1[5]) + (aA[6, 5] * aLambda_1[6]) + (aA[7, 5] * aLambda_1[7]) + (aQ[5, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[5, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[5, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[5, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[5, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[5, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[5, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[5, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[6] := (aA[0, 6] * aLambda_1[0]) + (aA[1, 6] * aLambda_1[1]) + (aA[2, 6] * aLambda_1[2]) + (aA[3, 6] * aLambda_1[3]) + (aA[4, 6] * aLambda_1[4]) + (aA[5, 6] * aLambda_1[5]) + (aA[6, 6] * aLambda_1[6]) + (aA[7, 6] * aLambda_1[7]) + (aQ[6, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[6, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[6, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[6, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[6, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[6, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[6, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[6, 7] * (aX_traj_1[7] - aX_ref_1[7]));
aLambda_0[7] := (aA[0, 7] * aLambda_1[0]) + (aA[1, 7] * aLambda_1[1]) + (aA[2, 7] * aLambda_1[2]) + (aA[3, 7] * aLambda_1[3]) + (aA[4, 7] * aLambda_1[4]) + (aA[5, 7] * aLambda_1[5]) + (aA[6, 7] * aLambda_1[6]) + (aA[7, 7] * aLambda_1[7]) + (aQ[7, 0] * (aX_traj_1[0] - aX_ref_1[0])) + (aQ[7, 1] * (aX_traj_1[1] - aX_ref_1[1])) + (aQ[7, 2] * (aX_traj_1[2] - aX_ref_1[2])) + (aQ[7, 3] * (aX_traj_1[3] - aX_ref_1[3])) + (aQ[7, 4] * (aX_traj_1[4] - aX_ref_1[4])) + (aQ[7, 5] * (aX_traj_1[5] - aX_ref_1[5])) + (aQ[7, 6] * (aX_traj_1[6] - aX_ref_1[6])) + (aQ[7, 7] * (aX_traj_1[7] - aX_ref_1[7]));

(* Iteration 2: Control Objective Gradient, Slew Projection & Box Clamping Stages 0 to 7 *)
(* Stage 0 Control Gradient & Actuator Updates *)
aGrad_0[0] := (aB[0, 0] * aLambda_0[0]) + (aB[1, 0] * aLambda_0[1]) + (aB[2, 0] * aLambda_0[2]) + (aB[3, 0] * aLambda_0[3]) + (aB[4, 0] * aLambda_0[4]) + (aB[5, 0] * aLambda_0[5]) + (aB[6, 0] * aLambda_0[6]) + (aB[7, 0] * aLambda_0[7]) + (aR[0, 0] * (aU_traj_0[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_0[0] - aU_prev[0]));
rTrialControl := aU_traj_0[0] - (rMPC_AlphaStep * aGrad_0[0]);
IF rTrialControl > (aU_prev[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_prev[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_prev[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_prev[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_0[0] := rTrialControl;
aGrad_0[1] := (aB[0, 1] * aLambda_0[0]) + (aB[1, 1] * aLambda_0[1]) + (aB[2, 1] * aLambda_0[2]) + (aB[3, 1] * aLambda_0[3]) + (aB[4, 1] * aLambda_0[4]) + (aB[5, 1] * aLambda_0[5]) + (aB[6, 1] * aLambda_0[6]) + (aB[7, 1] * aLambda_0[7]) + (aR[1, 1] * (aU_traj_0[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_0[1] - aU_prev[1]));
rTrialControl := aU_traj_0[1] - (rMPC_AlphaStep * aGrad_0[1]);
IF rTrialControl > (aU_prev[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_prev[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_prev[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_prev[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_0[1] := rTrialControl;
aGrad_0[2] := (aB[0, 2] * aLambda_0[0]) + (aB[1, 2] * aLambda_0[1]) + (aB[2, 2] * aLambda_0[2]) + (aB[3, 2] * aLambda_0[3]) + (aB[4, 2] * aLambda_0[4]) + (aB[5, 2] * aLambda_0[5]) + (aB[6, 2] * aLambda_0[6]) + (aB[7, 2] * aLambda_0[7]) + (aR[2, 2] * (aU_traj_0[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_0[2] - aU_prev[2]));
rTrialControl := aU_traj_0[2] - (rMPC_AlphaStep * aGrad_0[2]);
IF rTrialControl > (aU_prev[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_prev[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_prev[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_prev[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_0[2] := rTrialControl;
aGrad_0[3] := (aB[0, 3] * aLambda_0[0]) + (aB[1, 3] * aLambda_0[1]) + (aB[2, 3] * aLambda_0[2]) + (aB[3, 3] * aLambda_0[3]) + (aB[4, 3] * aLambda_0[4]) + (aB[5, 3] * aLambda_0[5]) + (aB[6, 3] * aLambda_0[6]) + (aB[7, 3] * aLambda_0[7]) + (aR[3, 3] * (aU_traj_0[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_0[3] - aU_prev[3]));
rTrialControl := aU_traj_0[3] - (rMPC_AlphaStep * aGrad_0[3]);
IF rTrialControl > (aU_prev[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_prev[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_prev[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_prev[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_0[3] := rTrialControl;
aGrad_0[4] := (aB[0, 4] * aLambda_0[0]) + (aB[1, 4] * aLambda_0[1]) + (aB[2, 4] * aLambda_0[2]) + (aB[3, 4] * aLambda_0[3]) + (aB[4, 4] * aLambda_0[4]) + (aB[5, 4] * aLambda_0[5]) + (aB[6, 4] * aLambda_0[6]) + (aB[7, 4] * aLambda_0[7]) + (aR[4, 4] * (aU_traj_0[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_0[4] - aU_prev[4]));
rTrialControl := aU_traj_0[4] - (rMPC_AlphaStep * aGrad_0[4]);
IF rTrialControl > (aU_prev[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_prev[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_prev[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_prev[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_0[4] := rTrialControl;
aGrad_0[5] := (aB[0, 5] * aLambda_0[0]) + (aB[1, 5] * aLambda_0[1]) + (aB[2, 5] * aLambda_0[2]) + (aB[3, 5] * aLambda_0[3]) + (aB[4, 5] * aLambda_0[4]) + (aB[5, 5] * aLambda_0[5]) + (aB[6, 5] * aLambda_0[6]) + (aB[7, 5] * aLambda_0[7]) + (aR[5, 5] * (aU_traj_0[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_0[5] - aU_prev[5]));
rTrialControl := aU_traj_0[5] - (rMPC_AlphaStep * aGrad_0[5]);
IF rTrialControl > (aU_prev[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_prev[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_prev[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_prev[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_0[5] := rTrialControl;
(* Stage 1 Control Gradient & Actuator Updates *)
aGrad_1[0] := (aB[0, 0] * aLambda_1[0]) + (aB[1, 0] * aLambda_1[1]) + (aB[2, 0] * aLambda_1[2]) + (aB[3, 0] * aLambda_1[3]) + (aB[4, 0] * aLambda_1[4]) + (aB[5, 0] * aLambda_1[5]) + (aB[6, 0] * aLambda_1[6]) + (aB[7, 0] * aLambda_1[7]) + (aR[0, 0] * (aU_traj_1[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_1[0] - aU_traj_0[0]));
rTrialControl := aU_traj_1[0] - (rMPC_AlphaStep * aGrad_1[0]);
IF rTrialControl > (aU_traj_0[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_0[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_0[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_0[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_1[0] := rTrialControl;
aGrad_1[1] := (aB[0, 1] * aLambda_1[0]) + (aB[1, 1] * aLambda_1[1]) + (aB[2, 1] * aLambda_1[2]) + (aB[3, 1] * aLambda_1[3]) + (aB[4, 1] * aLambda_1[4]) + (aB[5, 1] * aLambda_1[5]) + (aB[6, 1] * aLambda_1[6]) + (aB[7, 1] * aLambda_1[7]) + (aR[1, 1] * (aU_traj_1[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_1[1] - aU_traj_0[1]));
rTrialControl := aU_traj_1[1] - (rMPC_AlphaStep * aGrad_1[1]);
IF rTrialControl > (aU_traj_0[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_0[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_0[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_0[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_1[1] := rTrialControl;
aGrad_1[2] := (aB[0, 2] * aLambda_1[0]) + (aB[1, 2] * aLambda_1[1]) + (aB[2, 2] * aLambda_1[2]) + (aB[3, 2] * aLambda_1[3]) + (aB[4, 2] * aLambda_1[4]) + (aB[5, 2] * aLambda_1[5]) + (aB[6, 2] * aLambda_1[6]) + (aB[7, 2] * aLambda_1[7]) + (aR[2, 2] * (aU_traj_1[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_1[2] - aU_traj_0[2]));
rTrialControl := aU_traj_1[2] - (rMPC_AlphaStep * aGrad_1[2]);
IF rTrialControl > (aU_traj_0[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_0[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_0[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_0[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_1[2] := rTrialControl;
aGrad_1[3] := (aB[0, 3] * aLambda_1[0]) + (aB[1, 3] * aLambda_1[1]) + (aB[2, 3] * aLambda_1[2]) + (aB[3, 3] * aLambda_1[3]) + (aB[4, 3] * aLambda_1[4]) + (aB[5, 3] * aLambda_1[5]) + (aB[6, 3] * aLambda_1[6]) + (aB[7, 3] * aLambda_1[7]) + (aR[3, 3] * (aU_traj_1[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_1[3] - aU_traj_0[3]));
rTrialControl := aU_traj_1[3] - (rMPC_AlphaStep * aGrad_1[3]);
IF rTrialControl > (aU_traj_0[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_0[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_0[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_0[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_1[3] := rTrialControl;
aGrad_1[4] := (aB[0, 4] * aLambda_1[0]) + (aB[1, 4] * aLambda_1[1]) + (aB[2, 4] * aLambda_1[2]) + (aB[3, 4] * aLambda_1[3]) + (aB[4, 4] * aLambda_1[4]) + (aB[5, 4] * aLambda_1[5]) + (aB[6, 4] * aLambda_1[6]) + (aB[7, 4] * aLambda_1[7]) + (aR[4, 4] * (aU_traj_1[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_1[4] - aU_traj_0[4]));
rTrialControl := aU_traj_1[4] - (rMPC_AlphaStep * aGrad_1[4]);
IF rTrialControl > (aU_traj_0[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_0[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_0[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_0[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_1[4] := rTrialControl;
aGrad_1[5] := (aB[0, 5] * aLambda_1[0]) + (aB[1, 5] * aLambda_1[1]) + (aB[2, 5] * aLambda_1[2]) + (aB[3, 5] * aLambda_1[3]) + (aB[4, 5] * aLambda_1[4]) + (aB[5, 5] * aLambda_1[5]) + (aB[6, 5] * aLambda_1[6]) + (aB[7, 5] * aLambda_1[7]) + (aR[5, 5] * (aU_traj_1[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_1[5] - aU_traj_0[5]));
rTrialControl := aU_traj_1[5] - (rMPC_AlphaStep * aGrad_1[5]);
IF rTrialControl > (aU_traj_0[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_0[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_0[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_0[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_1[5] := rTrialControl;
(* Stage 2 Control Gradient & Actuator Updates *)
aGrad_2[0] := (aB[0, 0] * aLambda_2[0]) + (aB[1, 0] * aLambda_2[1]) + (aB[2, 0] * aLambda_2[2]) + (aB[3, 0] * aLambda_2[3]) + (aB[4, 0] * aLambda_2[4]) + (aB[5, 0] * aLambda_2[5]) + (aB[6, 0] * aLambda_2[6]) + (aB[7, 0] * aLambda_2[7]) + (aR[0, 0] * (aU_traj_2[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_2[0] - aU_traj_1[0]));
rTrialControl := aU_traj_2[0] - (rMPC_AlphaStep * aGrad_2[0]);
IF rTrialControl > (aU_traj_1[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_1[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_1[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_1[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_2[0] := rTrialControl;
aGrad_2[1] := (aB[0, 1] * aLambda_2[0]) + (aB[1, 1] * aLambda_2[1]) + (aB[2, 1] * aLambda_2[2]) + (aB[3, 1] * aLambda_2[3]) + (aB[4, 1] * aLambda_2[4]) + (aB[5, 1] * aLambda_2[5]) + (aB[6, 1] * aLambda_2[6]) + (aB[7, 1] * aLambda_2[7]) + (aR[1, 1] * (aU_traj_2[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_2[1] - aU_traj_1[1]));
rTrialControl := aU_traj_2[1] - (rMPC_AlphaStep * aGrad_2[1]);
IF rTrialControl > (aU_traj_1[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_1[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_1[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_1[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_2[1] := rTrialControl;
aGrad_2[2] := (aB[0, 2] * aLambda_2[0]) + (aB[1, 2] * aLambda_2[1]) + (aB[2, 2] * aLambda_2[2]) + (aB[3, 2] * aLambda_2[3]) + (aB[4, 2] * aLambda_2[4]) + (aB[5, 2] * aLambda_2[5]) + (aB[6, 2] * aLambda_2[6]) + (aB[7, 2] * aLambda_2[7]) + (aR[2, 2] * (aU_traj_2[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_2[2] - aU_traj_1[2]));
rTrialControl := aU_traj_2[2] - (rMPC_AlphaStep * aGrad_2[2]);
IF rTrialControl > (aU_traj_1[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_1[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_1[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_1[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_2[2] := rTrialControl;
aGrad_2[3] := (aB[0, 3] * aLambda_2[0]) + (aB[1, 3] * aLambda_2[1]) + (aB[2, 3] * aLambda_2[2]) + (aB[3, 3] * aLambda_2[3]) + (aB[4, 3] * aLambda_2[4]) + (aB[5, 3] * aLambda_2[5]) + (aB[6, 3] * aLambda_2[6]) + (aB[7, 3] * aLambda_2[7]) + (aR[3, 3] * (aU_traj_2[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_2[3] - aU_traj_1[3]));
rTrialControl := aU_traj_2[3] - (rMPC_AlphaStep * aGrad_2[3]);
IF rTrialControl > (aU_traj_1[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_1[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_1[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_1[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_2[3] := rTrialControl;
aGrad_2[4] := (aB[0, 4] * aLambda_2[0]) + (aB[1, 4] * aLambda_2[1]) + (aB[2, 4] * aLambda_2[2]) + (aB[3, 4] * aLambda_2[3]) + (aB[4, 4] * aLambda_2[4]) + (aB[5, 4] * aLambda_2[5]) + (aB[6, 4] * aLambda_2[6]) + (aB[7, 4] * aLambda_2[7]) + (aR[4, 4] * (aU_traj_2[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_2[4] - aU_traj_1[4]));
rTrialControl := aU_traj_2[4] - (rMPC_AlphaStep * aGrad_2[4]);
IF rTrialControl > (aU_traj_1[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_1[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_1[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_1[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_2[4] := rTrialControl;
aGrad_2[5] := (aB[0, 5] * aLambda_2[0]) + (aB[1, 5] * aLambda_2[1]) + (aB[2, 5] * aLambda_2[2]) + (aB[3, 5] * aLambda_2[3]) + (aB[4, 5] * aLambda_2[4]) + (aB[5, 5] * aLambda_2[5]) + (aB[6, 5] * aLambda_2[6]) + (aB[7, 5] * aLambda_2[7]) + (aR[5, 5] * (aU_traj_2[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_2[5] - aU_traj_1[5]));
rTrialControl := aU_traj_2[5] - (rMPC_AlphaStep * aGrad_2[5]);
IF rTrialControl > (aU_traj_1[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_1[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_1[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_1[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_2[5] := rTrialControl;
(* Stage 3 Control Gradient & Actuator Updates *)
aGrad_3[0] := (aB[0, 0] * aLambda_3[0]) + (aB[1, 0] * aLambda_3[1]) + (aB[2, 0] * aLambda_3[2]) + (aB[3, 0] * aLambda_3[3]) + (aB[4, 0] * aLambda_3[4]) + (aB[5, 0] * aLambda_3[5]) + (aB[6, 0] * aLambda_3[6]) + (aB[7, 0] * aLambda_3[7]) + (aR[0, 0] * (aU_traj_3[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_3[0] - aU_traj_2[0]));
rTrialControl := aU_traj_3[0] - (rMPC_AlphaStep * aGrad_3[0]);
IF rTrialControl > (aU_traj_2[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_2[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_2[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_2[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_3[0] := rTrialControl;
aGrad_3[1] := (aB[0, 1] * aLambda_3[0]) + (aB[1, 1] * aLambda_3[1]) + (aB[2, 1] * aLambda_3[2]) + (aB[3, 1] * aLambda_3[3]) + (aB[4, 1] * aLambda_3[4]) + (aB[5, 1] * aLambda_3[5]) + (aB[6, 1] * aLambda_3[6]) + (aB[7, 1] * aLambda_3[7]) + (aR[1, 1] * (aU_traj_3[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_3[1] - aU_traj_2[1]));
rTrialControl := aU_traj_3[1] - (rMPC_AlphaStep * aGrad_3[1]);
IF rTrialControl > (aU_traj_2[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_2[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_2[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_2[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_3[1] := rTrialControl;
aGrad_3[2] := (aB[0, 2] * aLambda_3[0]) + (aB[1, 2] * aLambda_3[1]) + (aB[2, 2] * aLambda_3[2]) + (aB[3, 2] * aLambda_3[3]) + (aB[4, 2] * aLambda_3[4]) + (aB[5, 2] * aLambda_3[5]) + (aB[6, 2] * aLambda_3[6]) + (aB[7, 2] * aLambda_3[7]) + (aR[2, 2] * (aU_traj_3[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_3[2] - aU_traj_2[2]));
rTrialControl := aU_traj_3[2] - (rMPC_AlphaStep * aGrad_3[2]);
IF rTrialControl > (aU_traj_2[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_2[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_2[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_2[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_3[2] := rTrialControl;
aGrad_3[3] := (aB[0, 3] * aLambda_3[0]) + (aB[1, 3] * aLambda_3[1]) + (aB[2, 3] * aLambda_3[2]) + (aB[3, 3] * aLambda_3[3]) + (aB[4, 3] * aLambda_3[4]) + (aB[5, 3] * aLambda_3[5]) + (aB[6, 3] * aLambda_3[6]) + (aB[7, 3] * aLambda_3[7]) + (aR[3, 3] * (aU_traj_3[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_3[3] - aU_traj_2[3]));
rTrialControl := aU_traj_3[3] - (rMPC_AlphaStep * aGrad_3[3]);
IF rTrialControl > (aU_traj_2[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_2[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_2[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_2[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_3[3] := rTrialControl;
aGrad_3[4] := (aB[0, 4] * aLambda_3[0]) + (aB[1, 4] * aLambda_3[1]) + (aB[2, 4] * aLambda_3[2]) + (aB[3, 4] * aLambda_3[3]) + (aB[4, 4] * aLambda_3[4]) + (aB[5, 4] * aLambda_3[5]) + (aB[6, 4] * aLambda_3[6]) + (aB[7, 4] * aLambda_3[7]) + (aR[4, 4] * (aU_traj_3[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_3[4] - aU_traj_2[4]));
rTrialControl := aU_traj_3[4] - (rMPC_AlphaStep * aGrad_3[4]);
IF rTrialControl > (aU_traj_2[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_2[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_2[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_2[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_3[4] := rTrialControl;
aGrad_3[5] := (aB[0, 5] * aLambda_3[0]) + (aB[1, 5] * aLambda_3[1]) + (aB[2, 5] * aLambda_3[2]) + (aB[3, 5] * aLambda_3[3]) + (aB[4, 5] * aLambda_3[4]) + (aB[5, 5] * aLambda_3[5]) + (aB[6, 5] * aLambda_3[6]) + (aB[7, 5] * aLambda_3[7]) + (aR[5, 5] * (aU_traj_3[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_3[5] - aU_traj_2[5]));
rTrialControl := aU_traj_3[5] - (rMPC_AlphaStep * aGrad_3[5]);
IF rTrialControl > (aU_traj_2[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_2[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_2[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_2[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_3[5] := rTrialControl;
(* Stage 4 Control Gradient & Actuator Updates *)
aGrad_4[0] := (aB[0, 0] * aLambda_4[0]) + (aB[1, 0] * aLambda_4[1]) + (aB[2, 0] * aLambda_4[2]) + (aB[3, 0] * aLambda_4[3]) + (aB[4, 0] * aLambda_4[4]) + (aB[5, 0] * aLambda_4[5]) + (aB[6, 0] * aLambda_4[6]) + (aB[7, 0] * aLambda_4[7]) + (aR[0, 0] * (aU_traj_4[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_4[0] - aU_traj_3[0]));
rTrialControl := aU_traj_4[0] - (rMPC_AlphaStep * aGrad_4[0]);
IF rTrialControl > (aU_traj_3[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_3[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_3[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_3[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_4[0] := rTrialControl;
aGrad_4[1] := (aB[0, 1] * aLambda_4[0]) + (aB[1, 1] * aLambda_4[1]) + (aB[2, 1] * aLambda_4[2]) + (aB[3, 1] * aLambda_4[3]) + (aB[4, 1] * aLambda_4[4]) + (aB[5, 1] * aLambda_4[5]) + (aB[6, 1] * aLambda_4[6]) + (aB[7, 1] * aLambda_4[7]) + (aR[1, 1] * (aU_traj_4[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_4[1] - aU_traj_3[1]));
rTrialControl := aU_traj_4[1] - (rMPC_AlphaStep * aGrad_4[1]);
IF rTrialControl > (aU_traj_3[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_3[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_3[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_3[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_4[1] := rTrialControl;
aGrad_4[2] := (aB[0, 2] * aLambda_4[0]) + (aB[1, 2] * aLambda_4[1]) + (aB[2, 2] * aLambda_4[2]) + (aB[3, 2] * aLambda_4[3]) + (aB[4, 2] * aLambda_4[4]) + (aB[5, 2] * aLambda_4[5]) + (aB[6, 2] * aLambda_4[6]) + (aB[7, 2] * aLambda_4[7]) + (aR[2, 2] * (aU_traj_4[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_4[2] - aU_traj_3[2]));
rTrialControl := aU_traj_4[2] - (rMPC_AlphaStep * aGrad_4[2]);
IF rTrialControl > (aU_traj_3[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_3[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_3[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_3[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_4[2] := rTrialControl;
aGrad_4[3] := (aB[0, 3] * aLambda_4[0]) + (aB[1, 3] * aLambda_4[1]) + (aB[2, 3] * aLambda_4[2]) + (aB[3, 3] * aLambda_4[3]) + (aB[4, 3] * aLambda_4[4]) + (aB[5, 3] * aLambda_4[5]) + (aB[6, 3] * aLambda_4[6]) + (aB[7, 3] * aLambda_4[7]) + (aR[3, 3] * (aU_traj_4[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_4[3] - aU_traj_3[3]));
rTrialControl := aU_traj_4[3] - (rMPC_AlphaStep * aGrad_4[3]);
IF rTrialControl > (aU_traj_3[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_3[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_3[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_3[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_4[3] := rTrialControl;
aGrad_4[4] := (aB[0, 4] * aLambda_4[0]) + (aB[1, 4] * aLambda_4[1]) + (aB[2, 4] * aLambda_4[2]) + (aB[3, 4] * aLambda_4[3]) + (aB[4, 4] * aLambda_4[4]) + (aB[5, 4] * aLambda_4[5]) + (aB[6, 4] * aLambda_4[6]) + (aB[7, 4] * aLambda_4[7]) + (aR[4, 4] * (aU_traj_4[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_4[4] - aU_traj_3[4]));
rTrialControl := aU_traj_4[4] - (rMPC_AlphaStep * aGrad_4[4]);
IF rTrialControl > (aU_traj_3[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_3[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_3[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_3[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_4[4] := rTrialControl;
aGrad_4[5] := (aB[0, 5] * aLambda_4[0]) + (aB[1, 5] * aLambda_4[1]) + (aB[2, 5] * aLambda_4[2]) + (aB[3, 5] * aLambda_4[3]) + (aB[4, 5] * aLambda_4[4]) + (aB[5, 5] * aLambda_4[5]) + (aB[6, 5] * aLambda_4[6]) + (aB[7, 5] * aLambda_4[7]) + (aR[5, 5] * (aU_traj_4[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_4[5] - aU_traj_3[5]));
rTrialControl := aU_traj_4[5] - (rMPC_AlphaStep * aGrad_4[5]);
IF rTrialControl > (aU_traj_3[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_3[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_3[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_3[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_4[5] := rTrialControl;
(* Stage 5 Control Gradient & Actuator Updates *)
aGrad_5[0] := (aB[0, 0] * aLambda_5[0]) + (aB[1, 0] * aLambda_5[1]) + (aB[2, 0] * aLambda_5[2]) + (aB[3, 0] * aLambda_5[3]) + (aB[4, 0] * aLambda_5[4]) + (aB[5, 0] * aLambda_5[5]) + (aB[6, 0] * aLambda_5[6]) + (aB[7, 0] * aLambda_5[7]) + (aR[0, 0] * (aU_traj_5[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_5[0] - aU_traj_4[0]));
rTrialControl := aU_traj_5[0] - (rMPC_AlphaStep * aGrad_5[0]);
IF rTrialControl > (aU_traj_4[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_4[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_4[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_4[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_5[0] := rTrialControl;
aGrad_5[1] := (aB[0, 1] * aLambda_5[0]) + (aB[1, 1] * aLambda_5[1]) + (aB[2, 1] * aLambda_5[2]) + (aB[3, 1] * aLambda_5[3]) + (aB[4, 1] * aLambda_5[4]) + (aB[5, 1] * aLambda_5[5]) + (aB[6, 1] * aLambda_5[6]) + (aB[7, 1] * aLambda_5[7]) + (aR[1, 1] * (aU_traj_5[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_5[1] - aU_traj_4[1]));
rTrialControl := aU_traj_5[1] - (rMPC_AlphaStep * aGrad_5[1]);
IF rTrialControl > (aU_traj_4[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_4[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_4[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_4[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_5[1] := rTrialControl;
aGrad_5[2] := (aB[0, 2] * aLambda_5[0]) + (aB[1, 2] * aLambda_5[1]) + (aB[2, 2] * aLambda_5[2]) + (aB[3, 2] * aLambda_5[3]) + (aB[4, 2] * aLambda_5[4]) + (aB[5, 2] * aLambda_5[5]) + (aB[6, 2] * aLambda_5[6]) + (aB[7, 2] * aLambda_5[7]) + (aR[2, 2] * (aU_traj_5[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_5[2] - aU_traj_4[2]));
rTrialControl := aU_traj_5[2] - (rMPC_AlphaStep * aGrad_5[2]);
IF rTrialControl > (aU_traj_4[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_4[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_4[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_4[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_5[2] := rTrialControl;
aGrad_5[3] := (aB[0, 3] * aLambda_5[0]) + (aB[1, 3] * aLambda_5[1]) + (aB[2, 3] * aLambda_5[2]) + (aB[3, 3] * aLambda_5[3]) + (aB[4, 3] * aLambda_5[4]) + (aB[5, 3] * aLambda_5[5]) + (aB[6, 3] * aLambda_5[6]) + (aB[7, 3] * aLambda_5[7]) + (aR[3, 3] * (aU_traj_5[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_5[3] - aU_traj_4[3]));
rTrialControl := aU_traj_5[3] - (rMPC_AlphaStep * aGrad_5[3]);
IF rTrialControl > (aU_traj_4[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_4[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_4[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_4[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_5[3] := rTrialControl;
aGrad_5[4] := (aB[0, 4] * aLambda_5[0]) + (aB[1, 4] * aLambda_5[1]) + (aB[2, 4] * aLambda_5[2]) + (aB[3, 4] * aLambda_5[3]) + (aB[4, 4] * aLambda_5[4]) + (aB[5, 4] * aLambda_5[5]) + (aB[6, 4] * aLambda_5[6]) + (aB[7, 4] * aLambda_5[7]) + (aR[4, 4] * (aU_traj_5[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_5[4] - aU_traj_4[4]));
rTrialControl := aU_traj_5[4] - (rMPC_AlphaStep * aGrad_5[4]);
IF rTrialControl > (aU_traj_4[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_4[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_4[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_4[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_5[4] := rTrialControl;
aGrad_5[5] := (aB[0, 5] * aLambda_5[0]) + (aB[1, 5] * aLambda_5[1]) + (aB[2, 5] * aLambda_5[2]) + (aB[3, 5] * aLambda_5[3]) + (aB[4, 5] * aLambda_5[4]) + (aB[5, 5] * aLambda_5[5]) + (aB[6, 5] * aLambda_5[6]) + (aB[7, 5] * aLambda_5[7]) + (aR[5, 5] * (aU_traj_5[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_5[5] - aU_traj_4[5]));
rTrialControl := aU_traj_5[5] - (rMPC_AlphaStep * aGrad_5[5]);
IF rTrialControl > (aU_traj_4[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_4[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_4[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_4[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_5[5] := rTrialControl;
(* Stage 6 Control Gradient & Actuator Updates *)
aGrad_6[0] := (aB[0, 0] * aLambda_6[0]) + (aB[1, 0] * aLambda_6[1]) + (aB[2, 0] * aLambda_6[2]) + (aB[3, 0] * aLambda_6[3]) + (aB[4, 0] * aLambda_6[4]) + (aB[5, 0] * aLambda_6[5]) + (aB[6, 0] * aLambda_6[6]) + (aB[7, 0] * aLambda_6[7]) + (aR[0, 0] * (aU_traj_6[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_6[0] - aU_traj_5[0]));
rTrialControl := aU_traj_6[0] - (rMPC_AlphaStep * aGrad_6[0]);
IF rTrialControl > (aU_traj_5[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_5[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_5[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_5[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_6[0] := rTrialControl;
aGrad_6[1] := (aB[0, 1] * aLambda_6[0]) + (aB[1, 1] * aLambda_6[1]) + (aB[2, 1] * aLambda_6[2]) + (aB[3, 1] * aLambda_6[3]) + (aB[4, 1] * aLambda_6[4]) + (aB[5, 1] * aLambda_6[5]) + (aB[6, 1] * aLambda_6[6]) + (aB[7, 1] * aLambda_6[7]) + (aR[1, 1] * (aU_traj_6[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_6[1] - aU_traj_5[1]));
rTrialControl := aU_traj_6[1] - (rMPC_AlphaStep * aGrad_6[1]);
IF rTrialControl > (aU_traj_5[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_5[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_5[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_5[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_6[1] := rTrialControl;
aGrad_6[2] := (aB[0, 2] * aLambda_6[0]) + (aB[1, 2] * aLambda_6[1]) + (aB[2, 2] * aLambda_6[2]) + (aB[3, 2] * aLambda_6[3]) + (aB[4, 2] * aLambda_6[4]) + (aB[5, 2] * aLambda_6[5]) + (aB[6, 2] * aLambda_6[6]) + (aB[7, 2] * aLambda_6[7]) + (aR[2, 2] * (aU_traj_6[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_6[2] - aU_traj_5[2]));
rTrialControl := aU_traj_6[2] - (rMPC_AlphaStep * aGrad_6[2]);
IF rTrialControl > (aU_traj_5[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_5[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_5[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_5[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_6[2] := rTrialControl;
aGrad_6[3] := (aB[0, 3] * aLambda_6[0]) + (aB[1, 3] * aLambda_6[1]) + (aB[2, 3] * aLambda_6[2]) + (aB[3, 3] * aLambda_6[3]) + (aB[4, 3] * aLambda_6[4]) + (aB[5, 3] * aLambda_6[5]) + (aB[6, 3] * aLambda_6[6]) + (aB[7, 3] * aLambda_6[7]) + (aR[3, 3] * (aU_traj_6[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_6[3] - aU_traj_5[3]));
rTrialControl := aU_traj_6[3] - (rMPC_AlphaStep * aGrad_6[3]);
IF rTrialControl > (aU_traj_5[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_5[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_5[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_5[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_6[3] := rTrialControl;
aGrad_6[4] := (aB[0, 4] * aLambda_6[0]) + (aB[1, 4] * aLambda_6[1]) + (aB[2, 4] * aLambda_6[2]) + (aB[3, 4] * aLambda_6[3]) + (aB[4, 4] * aLambda_6[4]) + (aB[5, 4] * aLambda_6[5]) + (aB[6, 4] * aLambda_6[6]) + (aB[7, 4] * aLambda_6[7]) + (aR[4, 4] * (aU_traj_6[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_6[4] - aU_traj_5[4]));
rTrialControl := aU_traj_6[4] - (rMPC_AlphaStep * aGrad_6[4]);
IF rTrialControl > (aU_traj_5[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_5[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_5[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_5[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_6[4] := rTrialControl;
aGrad_6[5] := (aB[0, 5] * aLambda_6[0]) + (aB[1, 5] * aLambda_6[1]) + (aB[2, 5] * aLambda_6[2]) + (aB[3, 5] * aLambda_6[3]) + (aB[4, 5] * aLambda_6[4]) + (aB[5, 5] * aLambda_6[5]) + (aB[6, 5] * aLambda_6[6]) + (aB[7, 5] * aLambda_6[7]) + (aR[5, 5] * (aU_traj_6[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_6[5] - aU_traj_5[5]));
rTrialControl := aU_traj_6[5] - (rMPC_AlphaStep * aGrad_6[5]);
IF rTrialControl > (aU_traj_5[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_5[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_5[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_5[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_6[5] := rTrialControl;
(* Stage 7 Control Gradient & Actuator Updates *)
aGrad_7[0] := (aB[0, 0] * aLambda_7[0]) + (aB[1, 0] * aLambda_7[1]) + (aB[2, 0] * aLambda_7[2]) + (aB[3, 0] * aLambda_7[3]) + (aB[4, 0] * aLambda_7[4]) + (aB[5, 0] * aLambda_7[5]) + (aB[6, 0] * aLambda_7[6]) + (aB[7, 0] * aLambda_7[7]) + (aR[0, 0] * (aU_traj_7[0] - aU_target[0])) + (aS[0, 0] * (aU_traj_7[0] - aU_traj_6[0]));
rTrialControl := aU_traj_7[0] - (rMPC_AlphaStep * aGrad_7[0]);
IF rTrialControl > (aU_traj_6[0] + aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_6[0] + aDeltaU_max[0];
ELSIF rTrialControl < (aU_traj_6[0] - aDeltaU_max[0]) THEN
    rTrialControl := aU_traj_6[0] - aDeltaU_max[0];
END_IF;
IF rTrialControl > aU_max[0] THEN
    rTrialControl := aU_max[0];
ELSIF rTrialControl < aU_min[0] THEN
    rTrialControl := aU_min[0];
END_IF;
aU_traj_7[0] := rTrialControl;
aGrad_7[1] := (aB[0, 1] * aLambda_7[0]) + (aB[1, 1] * aLambda_7[1]) + (aB[2, 1] * aLambda_7[2]) + (aB[3, 1] * aLambda_7[3]) + (aB[4, 1] * aLambda_7[4]) + (aB[5, 1] * aLambda_7[5]) + (aB[6, 1] * aLambda_7[6]) + (aB[7, 1] * aLambda_7[7]) + (aR[1, 1] * (aU_traj_7[1] - aU_target[1])) + (aS[1, 1] * (aU_traj_7[1] - aU_traj_6[1]));
rTrialControl := aU_traj_7[1] - (rMPC_AlphaStep * aGrad_7[1]);
IF rTrialControl > (aU_traj_6[1] + aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_6[1] + aDeltaU_max[1];
ELSIF rTrialControl < (aU_traj_6[1] - aDeltaU_max[1]) THEN
    rTrialControl := aU_traj_6[1] - aDeltaU_max[1];
END_IF;
IF rTrialControl > aU_max[1] THEN
    rTrialControl := aU_max[1];
ELSIF rTrialControl < aU_min[1] THEN
    rTrialControl := aU_min[1];
END_IF;
aU_traj_7[1] := rTrialControl;
aGrad_7[2] := (aB[0, 2] * aLambda_7[0]) + (aB[1, 2] * aLambda_7[1]) + (aB[2, 2] * aLambda_7[2]) + (aB[3, 2] * aLambda_7[3]) + (aB[4, 2] * aLambda_7[4]) + (aB[5, 2] * aLambda_7[5]) + (aB[6, 2] * aLambda_7[6]) + (aB[7, 2] * aLambda_7[7]) + (aR[2, 2] * (aU_traj_7[2] - aU_target[2])) + (aS[2, 2] * (aU_traj_7[2] - aU_traj_6[2]));
rTrialControl := aU_traj_7[2] - (rMPC_AlphaStep * aGrad_7[2]);
IF rTrialControl > (aU_traj_6[2] + aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_6[2] + aDeltaU_max[2];
ELSIF rTrialControl < (aU_traj_6[2] - aDeltaU_max[2]) THEN
    rTrialControl := aU_traj_6[2] - aDeltaU_max[2];
END_IF;
IF rTrialControl > aU_max[2] THEN
    rTrialControl := aU_max[2];
ELSIF rTrialControl < aU_min[2] THEN
    rTrialControl := aU_min[2];
END_IF;
aU_traj_7[2] := rTrialControl;
aGrad_7[3] := (aB[0, 3] * aLambda_7[0]) + (aB[1, 3] * aLambda_7[1]) + (aB[2, 3] * aLambda_7[2]) + (aB[3, 3] * aLambda_7[3]) + (aB[4, 3] * aLambda_7[4]) + (aB[5, 3] * aLambda_7[5]) + (aB[6, 3] * aLambda_7[6]) + (aB[7, 3] * aLambda_7[7]) + (aR[3, 3] * (aU_traj_7[3] - aU_target[3])) + (aS[3, 3] * (aU_traj_7[3] - aU_traj_6[3]));
rTrialControl := aU_traj_7[3] - (rMPC_AlphaStep * aGrad_7[3]);
IF rTrialControl > (aU_traj_6[3] + aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_6[3] + aDeltaU_max[3];
ELSIF rTrialControl < (aU_traj_6[3] - aDeltaU_max[3]) THEN
    rTrialControl := aU_traj_6[3] - aDeltaU_max[3];
END_IF;
IF rTrialControl > aU_max[3] THEN
    rTrialControl := aU_max[3];
ELSIF rTrialControl < aU_min[3] THEN
    rTrialControl := aU_min[3];
END_IF;
aU_traj_7[3] := rTrialControl;
aGrad_7[4] := (aB[0, 4] * aLambda_7[0]) + (aB[1, 4] * aLambda_7[1]) + (aB[2, 4] * aLambda_7[2]) + (aB[3, 4] * aLambda_7[3]) + (aB[4, 4] * aLambda_7[4]) + (aB[5, 4] * aLambda_7[5]) + (aB[6, 4] * aLambda_7[6]) + (aB[7, 4] * aLambda_7[7]) + (aR[4, 4] * (aU_traj_7[4] - aU_target[4])) + (aS[4, 4] * (aU_traj_7[4] - aU_traj_6[4]));
rTrialControl := aU_traj_7[4] - (rMPC_AlphaStep * aGrad_7[4]);
IF rTrialControl > (aU_traj_6[4] + aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_6[4] + aDeltaU_max[4];
ELSIF rTrialControl < (aU_traj_6[4] - aDeltaU_max[4]) THEN
    rTrialControl := aU_traj_6[4] - aDeltaU_max[4];
END_IF;
IF rTrialControl > aU_max[4] THEN
    rTrialControl := aU_max[4];
ELSIF rTrialControl < aU_min[4] THEN
    rTrialControl := aU_min[4];
END_IF;
aU_traj_7[4] := rTrialControl;
aGrad_7[5] := (aB[0, 5] * aLambda_7[0]) + (aB[1, 5] * aLambda_7[1]) + (aB[2, 5] * aLambda_7[2]) + (aB[3, 5] * aLambda_7[3]) + (aB[4, 5] * aLambda_7[4]) + (aB[5, 5] * aLambda_7[5]) + (aB[6, 5] * aLambda_7[6]) + (aB[7, 5] * aLambda_7[7]) + (aR[5, 5] * (aU_traj_7[5] - aU_target[5])) + (aS[5, 5] * (aU_traj_7[5] - aU_traj_6[5]));
rTrialControl := aU_traj_7[5] - (rMPC_AlphaStep * aGrad_7[5]);
IF rTrialControl > (aU_traj_6[5] + aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_6[5] + aDeltaU_max[5];
ELSIF rTrialControl < (aU_traj_6[5] - aDeltaU_max[5]) THEN
    rTrialControl := aU_traj_6[5] - aDeltaU_max[5];
END_IF;
IF rTrialControl > aU_max[5] THEN
    rTrialControl := aU_max[5];
ELSIF rTrialControl < aU_min[5] THEN
    rTrialControl := aU_min[5];
END_IF;
aU_traj_7[5] := rTrialControl;

(* ==================================================================================================== *)
(* 3.3 TOTAL QUADRATIC OBJECTIVE VALUE EVALUATION OVER PREDICTION HORIZON                               *)
(* ==================================================================================================== *)
rMPC_TotalCost := 0.0;
(* Stage 1 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_1[0] - aX_ref_1[0]) * (aX_traj_1[0] - aX_ref_1[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_1[1] - aX_ref_1[1]) * (aX_traj_1[1] - aX_ref_1[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_1[2] - aX_ref_1[2]) * (aX_traj_1[2] - aX_ref_1[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_1[3] - aX_ref_1[3]) * (aX_traj_1[3] - aX_ref_1[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_1[4] - aX_ref_1[4]) * (aX_traj_1[4] - aX_ref_1[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_1[5] - aX_ref_1[5]) * (aX_traj_1[5] - aX_ref_1[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_1[6] - aX_ref_1[6]) * (aX_traj_1[6] - aX_ref_1[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_1[7] - aX_ref_1[7]) * (aX_traj_1[7] - aX_ref_1[7]));
(* Stage 2 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_2[0] - aX_ref_2[0]) * (aX_traj_2[0] - aX_ref_2[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_2[1] - aX_ref_2[1]) * (aX_traj_2[1] - aX_ref_2[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_2[2] - aX_ref_2[2]) * (aX_traj_2[2] - aX_ref_2[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_2[3] - aX_ref_2[3]) * (aX_traj_2[3] - aX_ref_2[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_2[4] - aX_ref_2[4]) * (aX_traj_2[4] - aX_ref_2[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_2[5] - aX_ref_2[5]) * (aX_traj_2[5] - aX_ref_2[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_2[6] - aX_ref_2[6]) * (aX_traj_2[6] - aX_ref_2[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_2[7] - aX_ref_2[7]) * (aX_traj_2[7] - aX_ref_2[7]));
(* Stage 3 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_3[0] - aX_ref_3[0]) * (aX_traj_3[0] - aX_ref_3[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_3[1] - aX_ref_3[1]) * (aX_traj_3[1] - aX_ref_3[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_3[2] - aX_ref_3[2]) * (aX_traj_3[2] - aX_ref_3[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_3[3] - aX_ref_3[3]) * (aX_traj_3[3] - aX_ref_3[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_3[4] - aX_ref_3[4]) * (aX_traj_3[4] - aX_ref_3[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_3[5] - aX_ref_3[5]) * (aX_traj_3[5] - aX_ref_3[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_3[6] - aX_ref_3[6]) * (aX_traj_3[6] - aX_ref_3[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_3[7] - aX_ref_3[7]) * (aX_traj_3[7] - aX_ref_3[7]));
(* Stage 4 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_4[0] - aX_ref_4[0]) * (aX_traj_4[0] - aX_ref_4[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_4[1] - aX_ref_4[1]) * (aX_traj_4[1] - aX_ref_4[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_4[2] - aX_ref_4[2]) * (aX_traj_4[2] - aX_ref_4[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_4[3] - aX_ref_4[3]) * (aX_traj_4[3] - aX_ref_4[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_4[4] - aX_ref_4[4]) * (aX_traj_4[4] - aX_ref_4[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_4[5] - aX_ref_4[5]) * (aX_traj_4[5] - aX_ref_4[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_4[6] - aX_ref_4[6]) * (aX_traj_4[6] - aX_ref_4[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_4[7] - aX_ref_4[7]) * (aX_traj_4[7] - aX_ref_4[7]));
(* Stage 5 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_5[0] - aX_ref_5[0]) * (aX_traj_5[0] - aX_ref_5[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_5[1] - aX_ref_5[1]) * (aX_traj_5[1] - aX_ref_5[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_5[2] - aX_ref_5[2]) * (aX_traj_5[2] - aX_ref_5[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_5[3] - aX_ref_5[3]) * (aX_traj_5[3] - aX_ref_5[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_5[4] - aX_ref_5[4]) * (aX_traj_5[4] - aX_ref_5[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_5[5] - aX_ref_5[5]) * (aX_traj_5[5] - aX_ref_5[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_5[6] - aX_ref_5[6]) * (aX_traj_5[6] - aX_ref_5[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_5[7] - aX_ref_5[7]) * (aX_traj_5[7] - aX_ref_5[7]));
(* Stage 6 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_6[0] - aX_ref_6[0]) * (aX_traj_6[0] - aX_ref_6[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_6[1] - aX_ref_6[1]) * (aX_traj_6[1] - aX_ref_6[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_6[2] - aX_ref_6[2]) * (aX_traj_6[2] - aX_ref_6[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_6[3] - aX_ref_6[3]) * (aX_traj_6[3] - aX_ref_6[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_6[4] - aX_ref_6[4]) * (aX_traj_6[4] - aX_ref_6[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_6[5] - aX_ref_6[5]) * (aX_traj_6[5] - aX_ref_6[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_6[6] - aX_ref_6[6]) * (aX_traj_6[6] - aX_ref_6[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_6[7] - aX_ref_6[7]) * (aX_traj_6[7] - aX_ref_6[7]));
(* Stage 7 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_7[0] - aX_ref_7[0]) * (aX_traj_7[0] - aX_ref_7[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_7[1] - aX_ref_7[1]) * (aX_traj_7[1] - aX_ref_7[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_7[2] - aX_ref_7[2]) * (aX_traj_7[2] - aX_ref_7[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_7[3] - aX_ref_7[3]) * (aX_traj_7[3] - aX_ref_7[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_7[4] - aX_ref_7[4]) * (aX_traj_7[4] - aX_ref_7[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_7[5] - aX_ref_7[5]) * (aX_traj_7[5] - aX_ref_7[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_7[6] - aX_ref_7[6]) * (aX_traj_7[6] - aX_ref_7[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_7[7] - aX_ref_7[7]) * (aX_traj_7[7] - aX_ref_7[7]));
(* Stage 8 State Deviation Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aQ[0, 0] * (aX_traj_8[0] - aX_ref_8[0]) * (aX_traj_8[0] - aX_ref_8[0]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[1, 1] * (aX_traj_8[1] - aX_ref_8[1]) * (aX_traj_8[1] - aX_ref_8[1]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[2, 2] * (aX_traj_8[2] - aX_ref_8[2]) * (aX_traj_8[2] - aX_ref_8[2]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[3, 3] * (aX_traj_8[3] - aX_ref_8[3]) * (aX_traj_8[3] - aX_ref_8[3]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[4, 4] * (aX_traj_8[4] - aX_ref_8[4]) * (aX_traj_8[4] - aX_ref_8[4]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[5, 5] * (aX_traj_8[5] - aX_ref_8[5]) * (aX_traj_8[5] - aX_ref_8[5]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[6, 6] * (aX_traj_8[6] - aX_ref_8[6]) * (aX_traj_8[6] - aX_ref_8[6]));
rMPC_TotalCost := rMPC_TotalCost + (aQ[7, 7] * (aX_traj_8[7] - aX_ref_8[7]) * (aX_traj_8[7] - aX_ref_8[7]));
(* Stage 0 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_0[0] - aU_target[0]) * (aU_traj_0[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_0[0] - aU_prev[0]) * (aU_traj_0[0] - aU_prev[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_0[1] - aU_target[1]) * (aU_traj_0[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_0[1] - aU_prev[1]) * (aU_traj_0[1] - aU_prev[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_0[2] - aU_target[2]) * (aU_traj_0[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_0[2] - aU_prev[2]) * (aU_traj_0[2] - aU_prev[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_0[3] - aU_target[3]) * (aU_traj_0[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_0[3] - aU_prev[3]) * (aU_traj_0[3] - aU_prev[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_0[4] - aU_target[4]) * (aU_traj_0[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_0[4] - aU_prev[4]) * (aU_traj_0[4] - aU_prev[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_0[5] - aU_target[5]) * (aU_traj_0[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_0[5] - aU_prev[5]) * (aU_traj_0[5] - aU_prev[5]));
(* Stage 1 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_1[0] - aU_target[0]) * (aU_traj_1[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_1[0] - aU_traj_0[0]) * (aU_traj_1[0] - aU_traj_0[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_1[1] - aU_target[1]) * (aU_traj_1[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_1[1] - aU_traj_0[1]) * (aU_traj_1[1] - aU_traj_0[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_1[2] - aU_target[2]) * (aU_traj_1[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_1[2] - aU_traj_0[2]) * (aU_traj_1[2] - aU_traj_0[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_1[3] - aU_target[3]) * (aU_traj_1[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_1[3] - aU_traj_0[3]) * (aU_traj_1[3] - aU_traj_0[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_1[4] - aU_target[4]) * (aU_traj_1[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_1[4] - aU_traj_0[4]) * (aU_traj_1[4] - aU_traj_0[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_1[5] - aU_target[5]) * (aU_traj_1[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_1[5] - aU_traj_0[5]) * (aU_traj_1[5] - aU_traj_0[5]));
(* Stage 2 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_2[0] - aU_target[0]) * (aU_traj_2[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_2[0] - aU_traj_1[0]) * (aU_traj_2[0] - aU_traj_1[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_2[1] - aU_target[1]) * (aU_traj_2[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_2[1] - aU_traj_1[1]) * (aU_traj_2[1] - aU_traj_1[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_2[2] - aU_target[2]) * (aU_traj_2[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_2[2] - aU_traj_1[2]) * (aU_traj_2[2] - aU_traj_1[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_2[3] - aU_target[3]) * (aU_traj_2[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_2[3] - aU_traj_1[3]) * (aU_traj_2[3] - aU_traj_1[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_2[4] - aU_target[4]) * (aU_traj_2[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_2[4] - aU_traj_1[4]) * (aU_traj_2[4] - aU_traj_1[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_2[5] - aU_target[5]) * (aU_traj_2[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_2[5] - aU_traj_1[5]) * (aU_traj_2[5] - aU_traj_1[5]));
(* Stage 3 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_3[0] - aU_target[0]) * (aU_traj_3[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_3[0] - aU_traj_2[0]) * (aU_traj_3[0] - aU_traj_2[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_3[1] - aU_target[1]) * (aU_traj_3[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_3[1] - aU_traj_2[1]) * (aU_traj_3[1] - aU_traj_2[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_3[2] - aU_target[2]) * (aU_traj_3[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_3[2] - aU_traj_2[2]) * (aU_traj_3[2] - aU_traj_2[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_3[3] - aU_target[3]) * (aU_traj_3[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_3[3] - aU_traj_2[3]) * (aU_traj_3[3] - aU_traj_2[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_3[4] - aU_target[4]) * (aU_traj_3[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_3[4] - aU_traj_2[4]) * (aU_traj_3[4] - aU_traj_2[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_3[5] - aU_target[5]) * (aU_traj_3[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_3[5] - aU_traj_2[5]) * (aU_traj_3[5] - aU_traj_2[5]));
(* Stage 4 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_4[0] - aU_target[0]) * (aU_traj_4[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_4[0] - aU_traj_3[0]) * (aU_traj_4[0] - aU_traj_3[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_4[1] - aU_target[1]) * (aU_traj_4[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_4[1] - aU_traj_3[1]) * (aU_traj_4[1] - aU_traj_3[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_4[2] - aU_target[2]) * (aU_traj_4[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_4[2] - aU_traj_3[2]) * (aU_traj_4[2] - aU_traj_3[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_4[3] - aU_target[3]) * (aU_traj_4[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_4[3] - aU_traj_3[3]) * (aU_traj_4[3] - aU_traj_3[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_4[4] - aU_target[4]) * (aU_traj_4[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_4[4] - aU_traj_3[4]) * (aU_traj_4[4] - aU_traj_3[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_4[5] - aU_target[5]) * (aU_traj_4[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_4[5] - aU_traj_3[5]) * (aU_traj_4[5] - aU_traj_3[5]));
(* Stage 5 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_5[0] - aU_target[0]) * (aU_traj_5[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_5[0] - aU_traj_4[0]) * (aU_traj_5[0] - aU_traj_4[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_5[1] - aU_target[1]) * (aU_traj_5[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_5[1] - aU_traj_4[1]) * (aU_traj_5[1] - aU_traj_4[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_5[2] - aU_target[2]) * (aU_traj_5[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_5[2] - aU_traj_4[2]) * (aU_traj_5[2] - aU_traj_4[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_5[3] - aU_target[3]) * (aU_traj_5[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_5[3] - aU_traj_4[3]) * (aU_traj_5[3] - aU_traj_4[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_5[4] - aU_target[4]) * (aU_traj_5[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_5[4] - aU_traj_4[4]) * (aU_traj_5[4] - aU_traj_4[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_5[5] - aU_target[5]) * (aU_traj_5[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_5[5] - aU_traj_4[5]) * (aU_traj_5[5] - aU_traj_4[5]));
(* Stage 6 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_6[0] - aU_target[0]) * (aU_traj_6[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_6[0] - aU_traj_5[0]) * (aU_traj_6[0] - aU_traj_5[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_6[1] - aU_target[1]) * (aU_traj_6[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_6[1] - aU_traj_5[1]) * (aU_traj_6[1] - aU_traj_5[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_6[2] - aU_target[2]) * (aU_traj_6[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_6[2] - aU_traj_5[2]) * (aU_traj_6[2] - aU_traj_5[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_6[3] - aU_target[3]) * (aU_traj_6[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_6[3] - aU_traj_5[3]) * (aU_traj_6[3] - aU_traj_5[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_6[4] - aU_target[4]) * (aU_traj_6[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_6[4] - aU_traj_5[4]) * (aU_traj_6[4] - aU_traj_5[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_6[5] - aU_target[5]) * (aU_traj_6[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_6[5] - aU_traj_5[5]) * (aU_traj_6[5] - aU_traj_5[5]));
(* Stage 7 Actuator Effort Cost Accumulation *)
rMPC_TotalCost := rMPC_TotalCost + (aR[0, 0] * (aU_traj_7[0] - aU_target[0]) * (aU_traj_7[0] - aU_target[0]));
rMPC_TotalCost := rMPC_TotalCost + (aS[0, 0] * (aU_traj_7[0] - aU_traj_6[0]) * (aU_traj_7[0] - aU_traj_6[0]));
rMPC_TotalCost := rMPC_TotalCost + (aR[1, 1] * (aU_traj_7[1] - aU_target[1]) * (aU_traj_7[1] - aU_target[1]));
rMPC_TotalCost := rMPC_TotalCost + (aS[1, 1] * (aU_traj_7[1] - aU_traj_6[1]) * (aU_traj_7[1] - aU_traj_6[1]));
rMPC_TotalCost := rMPC_TotalCost + (aR[2, 2] * (aU_traj_7[2] - aU_target[2]) * (aU_traj_7[2] - aU_target[2]));
rMPC_TotalCost := rMPC_TotalCost + (aS[2, 2] * (aU_traj_7[2] - aU_traj_6[2]) * (aU_traj_7[2] - aU_traj_6[2]));
rMPC_TotalCost := rMPC_TotalCost + (aR[3, 3] * (aU_traj_7[3] - aU_target[3]) * (aU_traj_7[3] - aU_target[3]));
rMPC_TotalCost := rMPC_TotalCost + (aS[3, 3] * (aU_traj_7[3] - aU_traj_6[3]) * (aU_traj_7[3] - aU_traj_6[3]));
rMPC_TotalCost := rMPC_TotalCost + (aR[4, 4] * (aU_traj_7[4] - aU_target[4]) * (aU_traj_7[4] - aU_target[4]));
rMPC_TotalCost := rMPC_TotalCost + (aS[4, 4] * (aU_traj_7[4] - aU_traj_6[4]) * (aU_traj_7[4] - aU_traj_6[4]));
rMPC_TotalCost := rMPC_TotalCost + (aR[5, 5] * (aU_traj_7[5] - aU_target[5]) * (aU_traj_7[5] - aU_target[5]));
rMPC_TotalCost := rMPC_TotalCost + (aS[5, 5] * (aU_traj_7[5] - aU_traj_6[5]) * (aU_traj_7[5] - aU_traj_6[5]));
(* Terminal Horizon Stage 8 Cost *)
rMPC_TotalCost := rMPC_TotalCost + (aP[0, 0] * (aX_traj_8[0] - aX_ref_8[0]) * (aX_traj_8[0] - aX_ref_8[0]));
rMPC_TotalCost := rMPC_TotalCost + (aP[1, 1] * (aX_traj_8[1] - aX_ref_8[1]) * (aX_traj_8[1] - aX_ref_8[1]));
rMPC_TotalCost := rMPC_TotalCost + (aP[2, 2] * (aX_traj_8[2] - aX_ref_8[2]) * (aX_traj_8[2] - aX_ref_8[2]));
rMPC_TotalCost := rMPC_TotalCost + (aP[3, 3] * (aX_traj_8[3] - aX_ref_8[3]) * (aX_traj_8[3] - aX_ref_8[3]));
rMPC_TotalCost := rMPC_TotalCost + (aP[4, 4] * (aX_traj_8[4] - aX_ref_8[4]) * (aX_traj_8[4] - aX_ref_8[4]));
rMPC_TotalCost := rMPC_TotalCost + (aP[5, 5] * (aX_traj_8[5] - aX_ref_8[5]) * (aX_traj_8[5] - aX_ref_8[5]));
rMPC_TotalCost := rMPC_TotalCost + (aP[6, 6] * (aX_traj_8[6] - aX_ref_8[6]) * (aX_traj_8[6] - aX_ref_8[6]));
rMPC_TotalCost := rMPC_TotalCost + (aP[7, 7] * (aX_traj_8[7] - aX_ref_8[7]) * (aX_traj_8[7] - aX_ref_8[7]));

(* ==================================================================================================== *)
(* 3.4 EXTRACT STAGE 0 OPTIMAL ACTUATOR DEMANDS & UPDATE MEMORY u_prev                                  *)
(* ==================================================================================================== *)
r_VacuumThrottleValveCommand_Pct := aU_traj_0[0];
r_DosingPumpSpeedCommand_gs := aU_traj_0[1];
r_N2SoakValveCommand_Pct := aU_traj_0[2];
r_GloveboxPurgeBlowerCommand_Pct := aU_traj_0[3];
r_CentrifugeSpeedDemand_RPM := aU_traj_0[4] * 18.0; (* Torque setpoint scaled to speed target demand *)
r_UltraPulsePowerCommand_Pct := aU_traj_0[5];
aU_prev[0] := aU_traj_0[0];
aU_prev[1] := aU_traj_0[1];
aU_prev[2] := aU_traj_0[2];
aU_prev[3] := aU_traj_0[3];
aU_prev[4] := aU_traj_0[4];
aU_prev[5] := aU_traj_0[5];

(*
========================================================================================================================
PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE
========================================================================================================================
State Repertoire:
  State 1  : CLEARING                    - Glovebox purge, chamber N2 vent, analytical tare scale zero verification
  State 2  : STOPPED                     - Station halted, actuators de-energized, waiting for operator reset
  State 3  : STARTING                    - Vacuum pumps spool up, utility permissives check, line preconditioning
  State 4  : IDLE                        - Station waiting for infeed cell pallet and barcode scan verification
  State 5  : CELL_INFEED_TARE            - Pallet clamping, dry cell tare weighing, acoustic baseline acquisition
  State 6  : CHAMBER_SEAL_EVAC_ROUGH     - Chamber seal clamp engagement, roughing vacuum evacuation to 50 mbar
  State 7  : DEEP_VACUUM_PULL            - Roots high-vacuum booster pull to < 0.80 mbar, vacuum decay leak test
  State 8  : VACUUM_ELECTROLYTE_INJECT   - Coriolis mass flow servo injection under deep vacuum (target 450.0 g)
  State 9  : PRESSURE_PULSE_N2_SOAK      - Multi-cycle positive pressure N2 soak (+1.8 bar) & vacuum pulsation
  State 10 : ULTRASONIC_WETTING_DWELL    - Acoustic in-situ saturation verification (target >= 98.5% wetting)
  State 11 : CENTRIFUGAL_DEGAS_SPIN      - Planetary centrifuge acceleration to 450 RPM under vacuum to expel bubbles
  State 12 : CHAMBER_VENT_GROSS_WEIGH    - Atmospheric N2 backfill, chamber unseal, post-fill gross weighing & QA gate
  State 13 : RUBBER_BALL_PLUG_SEAL       - Electric servo press rubber ball plug insertion with F-s signature check
  State 14 : CELL_OUTFEED_PASS           - Statistical process control (SPC) update, pallet declamp, transfer outfeed
  State 15 : HOLDING / HELD / UNHOLDING  - Controlled pause on temporary process deviation
  State 16 : SUSPENDED / SUSPENDING      - Downstream line blockage pause with inert nitrogen blanket
  State 17 : ABORTING / ABORTED          - Emergency safety shutdown, nitrogen flood, hazardous exhaust scrub
========================================================================================================================
*)

(* Master State Dwell Timing Integration *)
IF nFSM_ActiveState = nFSM_PriorState THEN
    rFSM_StateDwellTimer_s := rFSM_StateDwellTimer_s + r_ScanDeltaSec;
    bStateFirstScan := FALSE;
ELSE
    rFSM_StateDwellTimer_s := 0.0;
    bStateFirstScan := TRUE;
    nFSM_PriorState := nFSM_ActiveState;
END_IF;

n_PackMLStateIndex := nFSM_ActiveState;

(* Master PackML State Machine Implementation *)
CASE nFSM_ActiveState OF

    (* ============================================================================================================ *)
    (* STATE 1: CLEARING                                                                                            *)
    (* ============================================================================================================ *)
    1:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rClearingTimer_s := 0.0;
            b_StationReadyForInfeed := FALSE;
            b_CellFillingActive := FALSE;
            b_CellFillingCycleComplete := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := TRUE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_N2PulsationSoakValveOpen := FALSE;
            b_AcousticTransducersClampExtend := FALSE;
            b_BallPlugFeederColletAdvance := FALSE;
        END_IF;

        rClearingTimer_s := rClearingTimer_s + r_ScanDeltaSec;
        r_GloveboxPurgeBlowerCommand_Pct := 35.0;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        (* Sub-step sequence for clearing verification *)
        CASE n_SubSequenceStepIndex OF
            10: (* Vent vacuum chamber to atmospheric pressure *)
                b_ChamberN2VentValveOpen := TRUE;
                IF r_VotedChamberPressure_mbar >= 980.0 OR rClearingTimer_s >= 2.50 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Verify zero baseline on electronic scale tare fixture *)
                IF ABS(r_VotedScaleWeight_g - 2150.00) <= 5.00 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Clearing complete, transition to Stopped *)
                IF rClearingTimer_s >= 4.0 THEN
                    b_ChamberN2VentValveOpen := FALSE;
                    nFSM_ActiveState := 2; (* STOPPED *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 2: STOPPED                                                                                             *)
    (* ============================================================================================================ *)
    2:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 0;
            b_StationReadyForInfeed := FALSE;
            b_CellFillingActive := FALSE;
            b_CellFillingCycleComplete := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_N2PulsationSoakValveOpen := FALSE;
        END_IF;

        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_GloveboxPurgeBlowerCommand_Pct := 15.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        (* Transition out of Stopped on Master Enable and System Reset *)
        IF b_SystemEnable AND (b_MasterAlarmReset OR b_AutoModeActive) AND b_EmergencyStopDualChSafe AND b_SafetyEnclosureDoorsLocked THEN
            nFSM_ActiveState := 3; (* STARTING *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 3: STARTING                                                                                            *)
    (* ============================================================================================================ *)
    3:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rStartingTimer_s := 0.0;
        END_IF;

        rStartingTimer_s := rStartingTimer_s + r_ScanDeltaSec;
        r_GloveboxPurgeBlowerCommand_Pct := 25.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Check utility supply line permissives *)
                IF b_DryElectrolyteSupplyPressOk AND b_LiquidElectrolyteLevelOk AND
                   b_InertNitrogenSupplyPressOk AND b_InstrumentAirSupplyPressOk AND
                   b_VacuumPumpsRunningHealthy AND b_ExhaustScrubberAirflowOk AND
                   b_ChillerRecirculationFlowOk THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Verify glovebox inert atmosphere: O2 < 1.0 ppm and DewPoint < -60 C *)
                IF r_GloveboxOxygenContent_ppm <= 1.00 AND r_GloveboxDewPoint_DegC <= -60.0 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Pre-condition vacuum throttle and metering pump homing *)
                IF rStartingTimer_s >= 3.0 THEN
                    nFSM_ActiveState := 4; (* IDLE *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 4: IDLE                                                                                                *)
    (* ============================================================================================================ *)
    4:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 0;
            b_StationReadyForInfeed := TRUE;
            b_CellFillingActive := FALSE;
            b_CellFillingCycleComplete := FALSE;
            b_CellQualityPassed_QG := FALSE;
            b_CellQualityRejected_NG := FALSE;
            b_PalletClampDeclampCommand := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := FALSE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_N2PulsationSoakValveOpen := FALSE;
            b_AcousticTransducersClampExtend := FALSE;
            b_BallPlugFeederColletAdvance := FALSE;
        END_IF;

        b_StationReadyForInfeed := TRUE;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_GloveboxPurgeBlowerCommand_Pct := 20.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        (* Transition on infeed pallet arrival and valid barcode scan *)
        IF b_AutoModeActive AND b_CellInfeedFixturePresent AND b_CellBarcodeScannedOk AND b_SafetyEnclosureDoorsLocked THEN
            b_StationReadyForInfeed := FALSE;
            nFSM_ActiveState := 5; (* CELL_INFEED_TARE *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 5: CELL_INFEED_TARE                                                                                    *)
    (* ============================================================================================================ *)
    5:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rInfeedTareDwell_s := 0.0;
            b_PalletClampDeclampCommand := TRUE;
            b_AcousticTransducersClampExtend := TRUE;
            rCoriolisIntegratedMass_g := 0.0;
            r_CumulativeInjectedMass_g := 0.0;
            rN2PulseCycleCount := 0;
            bBallSealForceValid := FALSE;
        END_IF;

        rInfeedTareDwell_s := rInfeedTareDwell_s + r_ScanDeltaSec;

        CASE n_SubSequenceStepIndex OF
            10: (* Pallet clamping dwell *)
                IF rInfeedTareDwell_s >= 0.80 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Settle and acquire analytical tare dry cell weight *)
                rCellDryTareWeight_g := rVotedScaleWeight_g;
                IF rInfeedTareDwell_s >= 1.60 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Acquire dry acoustic voltage baseline from ultrasonic receivers *)
                rAcousticDryBaseline_V := rVotedAcousticVolts_V;
                IF rInfeedTareDwell_s >= 2.20 THEN
                    nFSM_ActiveState := 6; (* CHAMBER_SEAL_EVAC_ROUGH *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 6: CHAMBER_SEAL_EVAC_ROUGH                                                                             *)
    (* ============================================================================================================ *)
    6:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rRoughingVacTimer_s := 0.0;
            b_ChamberRoughingVacuumValveOpen := TRUE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := FALSE;
        END_IF;

        rRoughingVacTimer_s := rRoughingVacTimer_s + r_ScanDeltaSec;
        r_VacuumThrottleValveCommand_Pct := 100.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;

        (* Check transition to deep vacuum upon reaching roughing setpoint 50 mbar *)
        IF r_VotedChamberPressure_mbar <= 50.0 THEN
            b_ChamberRoughingVacuumValveOpen := FALSE;
            nFSM_ActiveState := 7; (* DEEP_VACUUM_PULL *)
        ELSIF rRoughingVacTimer_s >= 25.0 THEN
            (* Roughing evacuation timeout trip *)
            bAlarm_DeepVacTimeout_HH := TRUE;
            nFSM_ActiveState := 17; (* ABORTING *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 7: DEEP_VACUUM_PULL                                                                                    *)
    (* ============================================================================================================ *)
    7:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rDeepVacTimer_s := 0.0;
            rVacDecayHoldTimer_s := 0.0;
            rVacDecayElapsedSec := 0.0;
            b_ChamberDeepVacuumRootsValveOpen := TRUE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
        END_IF;

        rDeepVacTimer_s := rDeepVacTimer_s + r_ScanDeltaSec;
        r_VacuumThrottleValveCommand_Pct := 100.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Deep evacuation pull down to < 0.80 mbar *)
                IF r_VotedChamberPressure_mbar <= r_RecipeDeepVacuumTarget_mbar THEN
                    (* Close vacuum valves for leak rate verification hold *)
                    b_ChamberDeepVacuumRootsValveOpen := FALSE;
                    r_VacuumThrottleValveCommand_Pct := 0.0;
                    rVacDecayInitialPress_mbar := r_VotedChamberPressure_mbar;
                    rVacDecayElapsedSec := 0.0;
                    n_SubSequenceStepIndex := 20;
                ELSIF rDeepVacTimer_s >= 40.0 THEN
                    bAlarm_DeepVacTimeout_HH := TRUE;
                    nFSM_ActiveState := 17; (* ABORTING *)
                END_IF;
            20: (* 5-Second Vacuum Decay Leak Rate Verification Hold *)
                rVacDecayHoldTimer_s := rVacDecayHoldTimer_s + r_ScanDeltaSec;
                rVacDecayElapsedSec := rVacDecayHoldTimer_s;
                IF rVacDecayHoldTimer_s >= 5.0 THEN
                    IF r_VacuumDecayRate_mbar_min <= 0.080 THEN
                        (* Leak test passed, proceed to vacuum electrolyte injection *)
                        nFSM_ActiveState := 8; (* VACUUM_ELECTROLYTE_INJECT *)
                    ELSE
                        (* Severe chamber or cell can seal leak *)
                        bAlarm_VacDecayLeak_HH := TRUE;
                        nFSM_ActiveState := 17; (* ABORTING *)
                    END_IF;
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 8: VACUUM_ELECTROLYTE_INJECT                                                                           *)
    (* ============================================================================================================ *)
    8:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rDosingExecutionTimer_s := 0.0;
            b_CellFillingActive := TRUE;
            b_ElectrolyteInjectionNozzleExtend := TRUE;
            b_ElectrolyteShutoffNeedleValveOpen := TRUE;
            rCoriolisIntegratedMass_g := 0.0;
        END_IF;

        rDosingExecutionTimer_s := rDosingExecutionTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 30.0; (* Gentle acoustic vibration assisting pore degassing during fill *)

        CASE n_SubSequenceStepIndex OF
            10: (* Fast primary bulk dosing ramp (Target: 30.0 g/s until 90% dose) *)
                r_DosingPumpSpeedCommand_gs := 32.0;
                IF r_CumulativeInjectedMass_g >= (r_RecipeTargetDoseMass_g * 0.90) THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Precision deceleration trickle dosing (Target: 6.0 g/s) *)
                r_DosingPumpSpeedCommand_gs := 6.5;
                IF r_CumulativeInjectedMass_g >= (r_RecipeTargetDoseMass_g - 0.25) THEN
                    (* Final micro-cutoff *)
                    r_DosingPumpSpeedCommand_gs := 0.0;
                    b_ElectrolyteShutoffNeedleValveOpen := FALSE;
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Snuff-back nozzle drip protection and nozzle retraction *)
                IF rDosingExecutionTimer_s >= (rDosingExecutionTimer_s + 0.50) OR r_CumulativeInjectedMass_g >= r_RecipeTargetDoseMass_g THEN
                    b_ElectrolyteInjectionNozzleExtend := FALSE;
                    b_CellFillingActive := FALSE;
                    nFSM_ActiveState := 9; (* PRESSURE_PULSE_N2_SOAK *)
                END_IF;
        END_CASE;

        (* Failsafe dosing timeout guard (max 35 s) *)
        IF rDosingExecutionTimer_s >= 35.0 THEN
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_CellFillingActive := FALSE;
            nFSM_ActiveState := 9; (* PRESSURE_PULSE_N2_SOAK *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 9: PRESSURE_PULSE_N2_SOAK                                                                              *)
    (* ============================================================================================================ *)
    9:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rN2SoakPulseTimer_s := 0.0;
            rN2PulseCycleCount := 0;
            b_N2PulsationSoakValveOpen := TRUE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
        END_IF;

        rN2SoakPulseTimer_s := rN2SoakPulseTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 60.0; (* Higher acoustic power assisting capillary imbibition *)

        CASE n_SubSequenceStepIndex OF
            10: (* Pressurize chamber with dry N2 up to 1800 mbar abs (+0.8 bar gauge) *)
                b_N2PulsationSoakValveOpen := TRUE;
                b_ChamberRoughingVacuumValveOpen := FALSE;
                r_VacuumThrottleValveCommand_Pct := 0.0;
                IF r_VotedChamberPressure_mbar >= 1750.0 OR rN2SoakPulseTimer_s >= 2.50 THEN
                    b_N2PulsationSoakValveOpen := FALSE;
                    rN2SoakPulseTimer_s := 0.0;
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Positive Pressure Soak Dwell Window (Capillary penetration) *)
                IF rN2SoakPulseTimer_s >= 3.0 THEN
                    rN2SoakPulseTimer_s := 0.0;
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Evacuate back to 20 mbar to expand and release trapped pore micro-bubbles *)
                b_ChamberRoughingVacuumValveOpen := TRUE;
                r_VacuumThrottleValveCommand_Pct := 100.0;
                IF r_VotedChamberPressure_mbar <= 25.0 OR rN2SoakPulseTimer_s >= 3.0 THEN
                    b_ChamberRoughingVacuumValveOpen := FALSE;
                    r_VacuumThrottleValveCommand_Pct := 0.0;
                    rN2PulseCycleCount := rN2PulseCycleCount + 1;
                    rN2SoakPulseTimer_s := 0.0;
                    IF rN2PulseCycleCount >= 3 THEN
                        (* Completed 3 N2 soak / vacuum pulsation cycles *)
                        nFSM_ActiveState := 10; (* ULTRASONIC_WETTING_DWELL *)
                    ELSE
                        (* Repeat next soak pulse cycle *)
                        n_SubSequenceStepIndex := 10;
                    END_IF;
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 10: ULTRASONIC_WETTING_DWELL                                                                           *)
    (* ============================================================================================================ *)
    10:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rUltrasonicWettingTimer_s := 0.0;
        END_IF;

        rUltrasonicWettingTimer_s := rUltrasonicWettingTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 80.0; (* Full acoustic interrogation power *)

        (* Evaluate in-situ acoustic wetting percentage *)
        IF r_VotedAcousticWetting_Pct >= r_RecipeWettingThreshold_Pct THEN
            (* Core electrode stack fully saturated *)
            bAlarm_WettingIncomplete_H := FALSE;
            nFSM_ActiveState := 11; (* CENTRIFUGAL_DEGAS_SPIN *)
        ELSIF rUltrasonicWettingTimer_s >= 12.0 THEN
            IF r_VotedAcousticWetting_Pct < 90.0 THEN
                (* Incomplete wetting timeout trip *)
                bAlarm_WettingTimeout_HH := TRUE;
                nFSM_ActiveState := 17; (* ABORTING *)
            ELSE
                (* Marginally acceptable wetting warning, proceed with spin *)
                bAlarm_WettingIncomplete_H := TRUE;
                nFSM_ActiveState := 11; (* CENTRIFUGAL_DEGAS_SPIN *)
            END_IF;
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 11: CENTRIFUGAL_DEGAS_SPIN                                                                             *)
    (* ============================================================================================================ *)
    11:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rCentrifugeSpinTimer_s := 0.0;
            b_AcousticTransducersClampExtend := FALSE; (* Retract transducers to clear centrifuge rotor clearance *)
        END_IF;

        rCentrifugeSpinTimer_s := rCentrifugeSpinTimer_s + r_ScanDeltaSec;
        r_UltraPulsePowerCommand_Pct := 0.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Transducer retraction dwell *)
                IF rCentrifugeSpinTimer_s >= 0.80 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Accelerate planetary centrifuge rotor to 450 RPM *)
                r_CentrifugeSpeedDemand_RPM := r_RecipeCentrifugeTargetSpeed_RPM;
                IF r_CentrifugeRotorActualSpeed_RPM >= (r_RecipeCentrifugeTargetSpeed_RPM - 15.0) OR rCentrifugeSpinTimer_s >= 3.0 THEN
                    rCentrifugeSpinTimer_s := 0.0;
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Steady centrifugal bubble migration dwell under vacuum *)
                r_CentrifugeSpeedDemand_RPM := r_RecipeCentrifugeTargetSpeed_RPM;
                IF rCentrifugeSpinTimer_s >= 5.50 THEN
                    n_SubSequenceStepIndex := 40;
                END_IF;
            40: (* Decelerate rotor to 0 RPM *)
                r_CentrifugeSpeedDemand_RPM := 0.0;
                IF r_CentrifugeRotorActualSpeed_RPM <= 5.0 THEN
                    nFSM_ActiveState := 12; (* CHAMBER_VENT_GROSS_WEIGH *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 12: CHAMBER_VENT_GROSS_WEIGH                                                                           *)
    (* ============================================================================================================ *)
    12:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rChamberVentTimer_s := 0.0;
            b_ChamberN2VentValveOpen := TRUE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
        END_IF;

        rChamberVentTimer_s := rChamberVentTimer_s + r_ScanDeltaSec;
        r_CentrifugeSpeedDemand_RPM := 0.0;

        CASE n_SubSequenceStepIndex OF
            10: (* Atmospheric backfill with dry N2 *)
                b_ChamberN2VentValveOpen := TRUE;
                IF r_VotedChamberPressure_mbar >= 980.0 OR rChamberVentTimer_s >= 2.50 THEN
                    b_ChamberN2VentValveOpen := FALSE;
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Acquire filled wet gross weight from analytical scale *)
                rCellGrossFilledWeight_g := rVotedScaleWeight_g;
                IF rChamberVentTimer_s >= 4.0 THEN
                    (* Calculate net injected mass *)
                    IF rCellGrossFilledWeight_g > rCellDryTareWeight_g THEN
                        r_VotedCellNetWeight_g := rCellGrossFilledWeight_g - rCellDryTareWeight_g;
                    ELSE
                        r_VotedCellNetWeight_g := 0.0;
                    END_IF;

                    (* Quality Gate Evaluation: Net Dosing Mass Tolerance Check *)
                    IF ABS(r_VotedCellNetWeight_g - r_RecipeTargetDoseMass_g) <= r_RecipeDoseTolerance_g THEN
                        b_CellQualityPassed_QG := TRUE;
                        b_CellQualityRejected_NG := FALSE;
                        nFSM_ActiveState := 13; (* RUBBER_BALL_PLUG_SEAL *)
                    ELSE
                        (* Out-of-tolerance net dosing mass *)
                        b_CellQualityPassed_QG := FALSE;
                        b_CellQualityRejected_NG := TRUE;
                        (* Skip ball plug press on defective cell to prevent wasted sealing and permit electrolyte recovery *)
                        nFSM_ActiveState := 14; (* CELL_OUTFEED_PASS *)
                    END_IF;
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 13: RUBBER_BALL_PLUG_SEAL                                                                              *)
    (* ============================================================================================================ *)
    13:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rBallSealPressTimer_s := 0.0;
            rBallSealPressPeakForce_N := 0.0;
            bBallSealForceValid := FALSE;
            b_BallPlugFeederColletAdvance := TRUE;
        END_IF;

        rBallSealPressTimer_s := rBallSealPressTimer_s + r_ScanDeltaSec;

        CASE n_SubSequenceStepIndex OF
            10: (* Feed and index rubber seal ball over injection port *)
                IF rBallSealPressTimer_s >= 0.80 THEN
                    n_SubSequenceStepIndex := 20;
                END_IF;
            20: (* Servo press downward stroke driving ball plug into aluminum port bore *)
                r_BallSealPressVelocityDemand_mms := 22.0;
                r_BallSealPressForceLimit_N := 350.0;
                IF r_BallSealPressActualForce_N > rBallSealPressPeakForce_N THEN
                    rBallSealPressPeakForce_N := r_BallSealPressActualForce_N;
                END_IF;

                (* Verify completion at bottom dead center stroke position (s = 6.20 mm) *)
                IF r_BallSealPressActualPos_mm >= 6.10 OR rBallSealPressTimer_s >= 2.50 THEN
                    n_SubSequenceStepIndex := 30;
                END_IF;
            30: (* Verify insertion force-displacement curve envelope *)
                IF rBallSealPressPeakForce_N >= 150.0 AND rBallSealPressPeakForce_N <= 350.0 THEN
                    bBallSealForceValid := TRUE;
                    bAlarm_BallSealForce_HH := FALSE;
                    bAlarm_BallSealForce_LL := FALSE;
                ELSIF rBallSealPressPeakForce_N > 350.0 THEN
                    bBallSealForceValid := FALSE;
                    bAlarm_BallSealForce_HH := TRUE; (* Over-force: Port deformation risk *)
                ELSE
                    bBallSealForceValid := FALSE;
                    bAlarm_BallSealForce_LL := TRUE; (* Under-force: Loose ball seal *)
                END_IF;

                (* Retract servo press vertical ram *)
                r_BallSealPressVelocityDemand_mms := -35.0;
                b_BallPlugFeederColletAdvance := FALSE;
                IF r_BallSealPressActualPos_mm <= 0.20 OR rBallSealPressTimer_s >= 4.0 THEN
                    r_BallSealPressVelocityDemand_mms := 0.0;
                    IF NOT bBallSealForceValid THEN
                        b_CellQualityPassed_QG := FALSE;
                        b_CellQualityRejected_NG := TRUE;
                    END_IF;
                    nFSM_ActiveState := 14; (* CELL_OUTFEED_PASS *)
                END_IF;
        END_CASE;

    (* ============================================================================================================ *)
    (* STATE 14: CELL_OUTFEED_PASS                                                                                  *)
    (* ============================================================================================================ *)
    14:
        IF bStateFirstScan THEN
            n_SubSequenceStepIndex := 10;
            rOutfeedPassTimer_s := 0.0;
            b_CellFillingCycleComplete := TRUE;
            b_PalletClampDeclampCommand := FALSE; (* Release pallet clamp *)
            n_TotalCellsProcessedCount := n_TotalCellsProcessedCount + 1;
            IF b_CellQualityRejected_NG THEN
                n_TotalCellsRejectedCount := n_TotalCellsRejectedCount + 1;
            END_IF;
        END_IF;

        rOutfeedPassTimer_s := rOutfeedPassTimer_s + r_ScanDeltaSec;

        (* Transfer cell pallet downstream *)
        IF rOutfeedPassTimer_s >= 2.50 THEN
            b_CellFillingCycleComplete := FALSE;
            nFSM_ActiveState := 4; (* IDLE: Ready for next prismatic cell *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 15: HOLDING / HELD / UNHOLDING                                                                         *)
    (* ============================================================================================================ *)
    15:
        (* Controlled temporary process hold on non-critical process advisory *)
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        b_ElectrolyteShutoffNeedleValveOpen := FALSE;
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;

        IF b_MasterAlarmReset AND b_SystemEnable THEN
            nFSM_ActiveState := 4; (* Return to IDLE *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 16: SUSPENDED / SUSPENDING / UNSUSPENDING                                                              *)
    (* ============================================================================================================ *)
    16:
        (* Downstream buffer full pause: maintain cells under positive dry nitrogen atmosphere *)
        b_ElectrolyteShutoffNeedleValveOpen := FALSE;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_CentrifugeSpeedDemand_RPM := 0.0;

        IF b_SystemEnable AND b_AutoModeActive THEN
            nFSM_ActiveState := 4; (* Return to IDLE *)
        END_IF;

    (* ============================================================================================================ *)
    (* STATE 17: ABORTING / ABORTED                                                                                 *)
    (* ============================================================================================================ *)
    17:
        IF bStateFirstScan THEN
            rAbortingSequenceTimer_s := 0.0;
            b_StationEmergencyTripActive := TRUE;
            b_CellFillingActive := FALSE;
            b_ElectrolyteShutoffNeedleValveOpen := FALSE;
            b_ElectrolyteInjectionNozzleExtend := FALSE;
            b_ChamberRoughingVacuumValveOpen := FALSE;
            b_ChamberDeepVacuumRootsValveOpen := FALSE;
            b_ChamberN2VentValveOpen := TRUE; (* Immediate dry N2 flood *)
            b_N2PulsationSoakValveOpen := FALSE;
            b_AcousticTransducersClampExtend := FALSE;
            b_BallPlugFeederColletAdvance := FALSE;
        END_IF;

        rAbortingSequenceTimer_s := rAbortingSequenceTimer_s + r_ScanDeltaSec;
        r_VacuumThrottleValveCommand_Pct := 0.0;
        r_DosingPumpSpeedCommand_gs := 0.0;
        r_N2SoakValveCommand_Pct := 0.0;
        r_GloveboxPurgeBlowerCommand_Pct := 100.0; (* Full scrub emergency ventilation *)
        r_CentrifugeSpeedDemand_RPM := 0.0;
        r_UltraPulsePowerCommand_Pct := 0.0;
        r_BallSealPressVelocityDemand_mms := -40.0; (* Retract press ram *)

        (* Manual operator reset required to exit Aborted state *)
        IF b_MasterAlarmReset AND b_EmergencyStopDualChSafe AND b_SafetyEnclosureDoorsLocked THEN
            b_StationEmergencyTripActive := FALSE;
            bAlarm_DeepVacTimeout_HH := FALSE;
            bAlarm_VacDecayLeak_HH := FALSE;
            bAlarm_WettingTimeout_HH := FALSE;
            bAlarm_BallSealForce_HH := FALSE;
            bAlarm_BallSealForce_LL := FALSE;
            nFSM_ActiveState := 1; (* CLEARING *)
        END_IF;

END_CASE;


(*
========================================================================================================================
PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
========================================================================================================================
Rigorous Process Alarm Management Architecture:
  - Multi-tier severity escalation: Critical Trip (High-High HH, Low-Low LL) and Advisory Warning (High H, Low L)
  - Hysteresis deadband suppression preventing alarm chatter on boundary oscillations
  - Dynamic persistence debounce filtering integrating execution scan periods
  - Comprehensive instrumentation coverage: dosing mass accuracy, vacuum decay leakage rate, acoustic wetting
    saturation, plug press insertion force envelope, glovebox hazardous atmosphere (trace O2, moisture, VOC vapor),
    centrifuge dynamic vibration, and electrolyte supply manifold temperature
========================================================================================================================
*)

(* ==================================================================================================================== *)
(* 5.1 DOSING MASS ACCURACY & OVERFILL / UNDERFILL PROCESS ALARMS                                                      *)
(* ==================================================================================================================== *)
(* High-High Critical Overfill Trip: Mass > Target + 1.00 g *)
IF r_CumulativeInjectedMass_g > (r_RecipeTargetDoseMass_g + 1.00) THEN
    bAlarm_DoseMass_HH := TRUE;
ELSIF r_CumulativeInjectedMass_g < ((r_RecipeTargetDoseMass_g + 1.00) - rDeadband_DoseMass_g) THEN
    bAlarm_DoseMass_HH := FALSE;
END_IF;

(* High Warning Advisory: Mass > Target + 0.30 g *)
IF r_CumulativeInjectedMass_g > (r_RecipeTargetDoseMass_g + 0.30) THEN
    bAlarm_DoseMass_H := TRUE;
ELSIF r_CumulativeInjectedMass_g < ((r_RecipeTargetDoseMass_g + 0.30) - rDeadband_DoseMass_g) THEN
    bAlarm_DoseMass_H := FALSE;
END_IF;

(* Low Warning Advisory: Mass < Target - 0.30 g (Evaluated only after dosing concludes) *)
IF (n_PackMLStateIndex >= 9) AND (r_CumulativeInjectedMass_g < (r_RecipeTargetDoseMass_g - 0.30)) THEN
    bAlarm_DoseMass_L := TRUE;
ELSIF r_CumulativeInjectedMass_g > ((r_RecipeTargetDoseMass_g - 0.30) + rDeadband_DoseMass_g) THEN
    bAlarm_DoseMass_L := FALSE;
END_IF;

(* Low-Low Critical Underfill Trip: Mass < Target - 1.00 g (Evaluated after dosing concludes) *)
IF (n_PackMLStateIndex >= 9) AND (r_CumulativeInjectedMass_g < (r_RecipeTargetDoseMass_g - 1.00)) THEN
    bAlarm_DoseMass_LL := TRUE;
ELSIF r_CumulativeInjectedMass_g > ((r_RecipeTargetDoseMass_g - 1.00) + rDeadband_DoseMass_g) THEN
    bAlarm_DoseMass_LL := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* 5.2 VACUUM DECAY LEAK RATE & EVACUATION PROCESS ALARMS                                                              *)
(* ==================================================================================================================== *)
(* High-High Vacuum Decay Leak Rate Trip: Leak > 0.20 mbar/min *)
IF (n_PackMLStateIndex = 7) AND (r_VacuumDecayRate_mbar_min > 0.20) THEN
    bAlarm_VacDecayLeak_HH := TRUE;
ELSIF r_VacuumDecayRate_mbar_min < (0.20 - rDeadband_VacLeak_mbar) THEN
    bAlarm_VacDecayLeak_HH := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* 5.3 IN-SITU ULTRASONIC WETTING SATURATION PROCESS ALARMS                                                             *)
(* ==================================================================================================================== *)
(* Wetting Low Warning Advisory: Wetting Saturation < 95.0% during evaluation *)
IF (n_PackMLStateIndex = 10) AND (r_VotedAcousticWetting_Pct < 95.00) THEN
    bAlarm_WettingIncomplete_H := TRUE;
ELSIF r_VotedAcousticWetting_Pct > (95.00 + rDeadband_Wetting_Pct) THEN
    bAlarm_WettingIncomplete_H := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* 5.4 ELECTRIC SERVO PRESS RUBBER BALL PLUG INSERTION FORCE ALARMS                                                    *)
(* ==================================================================================================================== *)
(* High-High Peak Insertion Force Trip: Force > 380.0 N (Risk of top cover port deformation) *)
IF rBallSealPressPeakForce_N > 380.0 THEN
    bAlarm_BallSealForce_HH := TRUE;
ELSIF rBallSealPressPeakForce_N < (380.0 - rDeadband_PressForce_N) THEN
    bAlarm_BallSealForce_HH := FALSE;
END_IF;

(* Low-Low Peak Insertion Force Trip: Force < 120.0 N (Loose ball or missing seal plug) *)
IF (n_PackMLStateIndex = 13) AND (rBallSealPressTimer_s >= 3.50) AND (rBallSealPressPeakForce_N < 120.0) THEN
    bAlarm_BallSealForce_LL := TRUE;
ELSIF rBallSealPressPeakForce_N > (120.0 + rDeadband_PressForce_N) THEN
    bAlarm_BallSealForce_LL := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* 5.5 GLOVEBOX HAZARDOUS ATMOSPHERE & PURGE PROCESS ALARMS                                                             *)
(* ==================================================================================================================== *)
(* Glovebox Oxygen High-High Critical Trip: [O2] > 2.00 ppm *)
IF r_GloveboxOxygenContent_ppm > 2.00 THEN
    bAlarm_GloveboxO2_HH := TRUE;
ELSIF r_GloveboxOxygenContent_ppm < (2.00 - rDeadband_O2_ppm) THEN
    bAlarm_GloveboxO2_HH := FALSE;
END_IF;

(* Glovebox Oxygen High Warning Advisory: [O2] > 1.00 ppm *)
IF r_GloveboxOxygenContent_ppm > 1.00 THEN
    bAlarm_GloveboxO2_H := TRUE;
ELSIF r_GloveboxOxygenContent_ppm < (1.00 - rDeadband_O2_ppm) THEN
    bAlarm_GloveboxO2_H := FALSE;
END_IF;

(* Glovebox Trace Moisture Dew-Point High-High Trip: DewPoint > -50.0 C *)
IF r_GloveboxDewPoint_DegC > -50.0 THEN
    bAlarm_GloveboxMoisture_HH := TRUE;
ELSIF r_GloveboxDewPoint_DegC < (-50.0 - rDeadband_DewPoint_C) THEN
    bAlarm_GloveboxMoisture_HH := FALSE;
END_IF;

(* Glovebox Trace Moisture Dew-Point High Warning: DewPoint > -60.0 C *)
IF r_GloveboxDewPoint_DegC > -60.0 THEN
    bAlarm_GloveboxMoisture_H := TRUE;
ELSIF r_GloveboxDewPoint_DegC < (-60.0 - rDeadband_DewPoint_C) THEN
    bAlarm_GloveboxMoisture_H := FALSE;
END_IF;

(* Glovebox Volatile Solvent Vapor High-High Explosion Risk Trip: VOC > 50.0 ppm *)
IF r_GloveboxSolventVapor_ppm > 50.0 THEN
    bAlarm_GloveboxSolvent_HH := TRUE;
ELSIF r_GloveboxSolventVapor_ppm < (50.0 - rDeadband_Solvent_ppm) THEN
    bAlarm_GloveboxSolvent_HH := FALSE;
END_IF;

(* Glovebox Volatile Solvent Vapor High Advisory: VOC > 20.0 ppm *)
IF r_GloveboxSolventVapor_ppm > 20.0 THEN
    bAlarm_GloveboxSolvent_H := TRUE;
ELSIF r_GloveboxSolventVapor_ppm < (20.0 - rDeadband_Solvent_ppm) THEN
    bAlarm_GloveboxSolvent_H := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* 5.6 CENTRIFUGAL DEGASSING & THERMAL TEMPERATURE PROCESS ALARMS                                                       *)
(* ==================================================================================================================== *)
(* Centrifuge Rotor Vibration RMS High-High Trip: Vibration > 1.50 mm/s *)
IF r_CentrifugeVibrationRMS_mms > 1.50 THEN
    bAlarm_CentrifugeVib_HH := TRUE;
ELSIF r_CentrifugeVibrationRMS_mms < 1.00 THEN
    bAlarm_CentrifugeVib_HH := FALSE;
END_IF;

(* Electrolyte Supply Temperature High Warning Advisory: Temp > 22.0 C *)
IF r_ElectrolyteSupplyTemp_DegC > 22.0 THEN
    bAlarm_ElectrolyteTemp_H := TRUE;
ELSIF r_ElectrolyteSupplyTemp_DegC < 21.0 THEN
    bAlarm_ElectrolyteTemp_H := FALSE;
END_IF;

(* Electrolyte Supply Temperature Low Warning Advisory: Temp < 15.0 C *)
IF r_ElectrolyteSupplyTemp_DegC < 15.0 THEN
    bAlarm_ElectrolyteTemp_L := TRUE;
ELSIF r_ElectrolyteSupplyTemp_DegC > 16.0 THEN
    bAlarm_ElectrolyteTemp_L := FALSE;
END_IF;

(*
========================================================================================================================
PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS
========================================================================================================================
Safety Architecture Specification:
  - Designated Category 4 Architecture: Dual-Channel Structure with Comprehensive Diagnostic Cross-Monitoring (DCavg >= 99%)
  - Systematic Capability SC 3 / Performance Level e (PL e) compliant with ISO 13849-1:2023
  - Cross-channel discrepancy timer monitoring (t_discrep <= 50.0 ms) detecting contact welding, open-circuit,
    or ground faults across dual-channel safety loops
  - Dual-Channel Functional Safety Chains:
      1. Emergency Stop Pushbutton Circuit (Channel A & Channel B)
      2. Glovebox Enclosure Safety Gate & Magnetic Interlock Lock Switches (Channel A & Channel B)
      3. Vacuum Chamber Overpressure Rupture Burst Disc Sensor
      4. Glovebox Hazardous Solvent Exhaust Scrubber Emergency Isolation Damper
========================================================================================================================
*)

(* ==================================================================================================================== *)
(* 6.1 DUAL-CHANNEL EMERGENCY STOP PUSHBUTTON MONITORING (CAT 4 / PL e)                                                 *)
(* ==================================================================================================================== *)
(* Detect cross-channel discrepancy between E-Stop contact A and contact B *)
IF bSafety_EStopHealthy_ChA <> bSafety_EStopHealthy_ChB THEN
    rSafety_EStopDiscrepTimer_ms := rSafety_EStopDiscrepTimer_ms + (r_ScanDeltaSec * 1000.0);
    IF rSafety_EStopDiscrepTimer_ms >= 50.0 THEN
        (* Latched hardware discrepancy fault *)
        bSafety_EStopLatched := TRUE;
    END_IF;
ELSE
    rSafety_EStopDiscrepTimer_ms := 0.0;
END_IF;

(* Direct E-Stop Actuation Detection (Normally Closed Contacts Opened) *)
IF (NOT bSafety_EStopHealthy_ChA) OR (NOT bSafety_EStopHealthy_ChB) OR (NOT b_EmergencyStopDualChSafe) THEN
    bSafety_EStopLatched := TRUE;
END_IF;

(* Operator Reset of Latched E-Stop Circuit *)
IF bSafety_EStopLatched AND b_MasterAlarmReset AND bSafety_EStopHealthy_ChA AND bSafety_EStopHealthy_ChB AND b_EmergencyStopDualChSafe THEN
    bSafety_EStopLatched := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* 6.2 DUAL-CHANNEL GLOVEBOX SAFETY ENCLOSURE DOORS & GUARD LOCK INTERLOCK                                              *)
(* ==================================================================================================================== *)
(* Cross-channel discrepancy evaluation across door interlock contacts A and B *)
IF bSafety_DoorInterlock_ChA <> bSafety_DoorInterlock_ChB THEN
    rSafety_DoorDiscrepTimer_ms := rSafety_DoorDiscrepTimer_ms + (r_ScanDeltaSec * 1000.0);
    IF rSafety_DoorDiscrepTimer_ms >= 100.0 THEN
        bSafety_HardwareChainHealthy := FALSE;
    END_IF;
ELSE
    rSafety_DoorDiscrepTimer_ms := 0.0;
END_IF;

(* Guard Lock Solenoid Permissive: Guard may only unlock if station is idle/stopped, chamber vented, and centrifuge at standstill *)
IF (n_PackMLStateIndex = 2 OR n_PackMLStateIndex = 4) AND
   (r_VotedChamberPressure_mbar >= 980.0) AND
   (r_CentrifugeRotorActualSpeed_RPM <= 2.0) THEN
    bSafety_DoorGuardUnlocked := TRUE;
ELSE
    bSafety_DoorGuardUnlocked := FALSE;
END_IF;

(* Door open during active cycle triggers immediate emergency trip *)
IF (NOT bSafety_DoorInterlock_ChA OR NOT bSafety_DoorInterlock_ChB OR NOT b_SafetyEnclosureDoorsLocked) AND (n_PackMLStateIndex >= 5 AND n_PackMLStateIndex <= 13) THEN
    b_StationEmergencyTripActive := TRUE;
    nFSM_ActiveState := 17; (* ABORTING *)
END_IF;

(* ==================================================================================================================== *)
(* 6.3 CHAMBER OVERPRESSURE BURST DISC & HAZARDOUS SOLVENT EMERGENCY TRIP                                               *)
(* ==================================================================================================================== *)
(* Burst Disc Rupture Detection: Normally Closed membrane sensor broken *)
IF NOT bSafety_BurstDiscHealthy THEN
    bSafety_HardwareChainHealthy := FALSE;
    b_StationEmergencyTripActive := TRUE;
    nFSM_ActiveState := 17; (* ABORTING *)
END_IF;

(* Hazardous VOC Solvent Vapor Release Trip: Solvent > 50 ppm triggers emergency carbon scrubber dump *)
IF bAlarm_GloveboxSolvent_HH THEN
    b_HazardousSolventEmergencyDumpOpen := TRUE;
    bSafety_ExhaustDamperTrip := TRUE;
    nFSM_ActiveState := 17; (* ABORTING *)
ELSE
    b_HazardousSolventEmergencyDumpOpen := FALSE;
    bSafety_ExhaustDamperTrip := FALSE;
END_IF;

(* Master Category 4 Hardware Safety Chain Diagnostic Consolidation *)
IF (NOT bSafety_EStopLatched) AND bSafety_EStopHealthy_ChA AND bSafety_EStopHealthy_ChB AND
   bSafety_DoorInterlock_ChA AND bSafety_DoorInterlock_ChB AND bSafety_BurstDiscHealthy AND
   (rSafety_EStopDiscrepTimer_ms < 50.0) AND (rSafety_DoorDiscrepTimer_ms < 100.0) THEN
    bSafety_HardwareChainHealthy := TRUE;
ELSE
    bSafety_HardwareChainHealthy := FALSE;
END_IF;


(*
========================================================================================================================
PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-CELL SPC C_pk BUFFERS
========================================================================================================================
Statistical Process Control & Diagnostic Architecture:
  - Circular Rolling Quality Buffer tracking the last 50 processed prismatic cells net dosing mass
  - In-line evaluation of Sample Mean mu, Sample Variance s^2, and Standard Deviation sigma via unrolled
    Newton-Raphson iterative square root approximation
  - Real-time potential capability index C_p = (USL - LSL) / (6 * sigma) and minimum capability index C_pk
  - 32-Bit Bit-Packed Standard Telemetry Words for SCADA / MES / IIoT Gateway integration:
      * dw_StationStatusWord1 : Discrete station states, actuator positions & PackML status
      * dw_StationStatusWord2 : 2oo3 TMR sensor health states, degradation modes & quality gates
      * dw_ProcessAlarmWord1  : ISA-18.2 Process Alarms (dosing mass, vacuum leak, wetting saturation, seal press)
      * dw_ProcessAlarmWord2  : Environmental & Machine Alarms (glovebox O2/H2O/VOC, vibration, temperature)
      * dw_SafetyStatusWord   : ISO 13849-1 Category 4 Safety Circuit status and cross-channel discrepancies
  - Final Actuator Output Marshalling, Command Clamping & Slew Rate Saturation Bounds
========================================================================================================================
*)

(* ==================================================================================================================== *)
(* 7.1 STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-CELL SAMPLE BUFFER CALCULATION                                      *)
(* ==================================================================================================================== *)
(* On conclusion of cell filling cycle in State 14 (first scan edge), record net dosing mass into circular buffer *)
IF (n_PackMLStateIndex = 14) AND bStateFirstScan THEN
    aSPC_DoseHistory_g[nSPC_BufferPointer] := r_VotedCellNetWeight_g;
    nSPC_BufferPointer := nSPC_BufferPointer + 1;
    IF nSPC_BufferPointer >= 50 THEN
        nSPC_BufferPointer := 0;
    END_IF;

    IF nSPC_PopulationCount < 50 THEN
        nSPC_PopulationCount := nSPC_PopulationCount + 1;
    END_IF;
END_IF;

(* Continuous Rolling Mean mu and Variance Evaluation across Populated Samples *)
IF nSPC_PopulationCount >= 5 THEN
    rSPC_SumDoseWeights := 0.0;
    FOR iSPC := 0 TO 49 DO
        IF iSPC < nSPC_PopulationCount THEN
            rSPC_SumDoseWeights := rSPC_SumDoseWeights + aSPC_DoseHistory_g[iSPC];
        END_IF;
    END_FOR;

    r_SPC_RollingMeanDoseMass_g := rSPC_SumDoseWeights / INT_TO_REAL(nSPC_PopulationCount);

    (* Calculate Sum of Squared Deviations: Sum( (x_i - mu)^2 ) *)
    rSPC_SumSquaredDeviations := 0.0;
    FOR iSPC := 0 TO 49 DO
        IF iSPC < nSPC_PopulationCount THEN
            rScratch_1 := aSPC_DoseHistory_g[iSPC] - r_SPC_RollingMeanDoseMass_g;
            rSPC_SumSquaredDeviations := rSPC_SumSquaredDeviations + (rScratch_1 * rScratch_1);
        END_IF;
    END_FOR;

    (* Sample Variance s^2 = SumSquaredDeviations / (N - 1) *)
    rSPC_SampleVariance := rSPC_SumSquaredDeviations / INT_TO_REAL(nSPC_PopulationCount - 1);
    IF rSPC_SampleVariance < 0.00001 THEN
        rSPC_SampleVariance := 0.00001;
    END_IF;

    (* Newton-Raphson Iterative Square Root Approximation for Standard Deviation sigma: x_{n+1} = 0.5 * (x_n + S / x_n) *)
    rSqrtGuess := 0.050;
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    rSqrtGuess := 0.50 * (rSqrtGuess + (rSPC_SampleVariance / rSqrtGuess));
    r_SPC_RollingStdDevDoseMass_g := rSqrtGuess;

    (* Compute Potential Process Capability Index C_p = (USL - LSL) / (6 * sigma) *)
    IF r_SPC_RollingStdDevDoseMass_g > 0.0005 THEN
        r_SPC_ProcessCapability_Cp := (rSPC_UpperSpecLimit_g - rSPC_LowerSpecLimit_g) / (6.0 * r_SPC_RollingStdDevDoseMass_g);

        (* Compute Minimum Capability Index C_pk = min((USL - mu) / (3*s), (mu - LSL) / (3*s)) *)
        rScratch_2 := (rSPC_UpperSpecLimit_g - r_SPC_RollingMeanDoseMass_g) / (3.0 * r_SPC_RollingStdDevDoseMass_g);
        rScratch_3 := (r_SPC_RollingMeanDoseMass_g - rSPC_LowerSpecLimit_g) / (3.0 * r_SPC_RollingStdDevDoseMass_g);

        IF rScratch_2 < rScratch_3 THEN
            r_SPC_ProcessCapability_Cpk := rScratch_2;
        ELSE
            r_SPC_ProcessCapability_Cpk := rScratch_3;
        END_IF;
    ELSE
        r_SPC_ProcessCapability_Cp := 2.00;
        r_SPC_ProcessCapability_Cpk := 2.00;
    END_IF;
END_IF;

(* ==================================================================================================================== *)
(* 7.2 32-BIT BIT-PACKED INDUSTRIAL DIAGNOSTIC & TELEMETRY REGISTERS                                                    *)
(* ==================================================================================================================== *)
(* Construct dw_StationStatusWord1: Operational States, Valve Solenoids & PackML Index *)
dw_StationStatusWord1 := 16#00000000;
IF b_StationReadyForInfeed             THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000001; END_IF;
IF b_CellFillingActive                THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000002; END_IF;
IF b_CellFillingCycleComplete         THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000004; END_IF;
IF b_CellQualityPassed_QG             THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000008; END_IF;
IF b_CellQualityRejected_NG           THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000010; END_IF;
IF b_StationEmergencyTripActive       THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000020; END_IF;
IF b_ChamberRoughingVacuumValveOpen   THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000040; END_IF;
IF b_ChamberDeepVacuumRootsValveOpen  THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000080; END_IF;
IF b_ChamberN2VentValveOpen           THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000100; END_IF;
IF b_ElectrolyteInjectionNozzleExtend THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000200; END_IF;
IF b_ElectrolyteShutoffNeedleValveOpen THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000400; END_IF;
IF b_N2PulsationSoakValveOpen         THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00000800; END_IF;
IF b_AcousticTransducersClampExtend   THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00001000; END_IF;
IF b_BallPlugFeederColletAdvance      THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00002000; END_IF;
IF b_PalletClampDeclampCommand        THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00004000; END_IF;
IF b_HazardousSolventEmergencyDumpOpen THEN dw_StationStatusWord1 := dw_StationStatusWord1 OR 16#00008000; END_IF;
(* PackML State Index packed into upper 16 bits *)
dw_StationStatusWord1 := dw_StationStatusWord1 OR SHL(INT_TO_DWORD(n_PackMLStateIndex AND 16#00FF), 16);
dw_StationStatusWord1 := dw_StationStatusWord1 OR SHL(INT_TO_DWORD(n_SubSequenceStepIndex AND 16#00FF), 24);

(* Construct dw_StationStatusWord2: 2oo3 TMR Sensor Suite Health Flags & Modes *)
dw_StationStatusWord2 := 16#00000000;
IF bVac01_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000001; END_IF;
IF bVac02_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000002; END_IF;
IF bVac03_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000004; END_IF;
IF bVac_DegradedDuplex  THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000008; END_IF;
IF bVac_CriticalTrip    THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000010; END_IF;

IF bCor01_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000020; END_IF;
IF bCor02_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000040; END_IF;
IF bCor03_Healthy       THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000080; END_IF;
IF bCor_DegradedDuplex  THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000100; END_IF;
IF bCor_CriticalTrip    THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000200; END_IF;

IF bUS01_Healthy        THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000400; END_IF;
IF bUS02_Healthy        THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00000800; END_IF;
IF bUS03_Healthy        THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00001000; END_IF;
IF bUS_DegradedDuplex   THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00002000; END_IF;
IF bUS_CriticalTrip     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00004000; END_IF;

IF bScale01_Healthy     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00008000; END_IF;
IF bScale02_Healthy     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00010000; END_IF;
IF bScale03_Healthy     THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00020000; END_IF;
IF bScale_DegradedDuplex THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00040000; END_IF;
IF bScale_CriticalTrip   THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00080000; END_IF;
IF bBallSealForceValid  THEN dw_StationStatusWord2 := dw_StationStatusWord2 OR 16#00100000; END_IF;

(* Construct dw_ProcessAlarmWord1: ANSI/ISA-18.2 Process Trips & Warnings *)
dw_ProcessAlarmWord1 := 16#00000000;
IF bAlarm_DoseMass_HH          THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_DoseMass_H           THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_DoseMass_L           THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_DoseMass_LL          THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_VacDecayLeak_HH      THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_DeepVacTimeout_HH    THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_WettingIncomplete_H  THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000040; END_IF;
IF bAlarm_WettingTimeout_HH    THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000080; END_IF;
IF bAlarm_BallSealForce_HH     THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000100; END_IF;
IF bAlarm_BallSealForce_LL     THEN dw_ProcessAlarmWord1 := dw_ProcessAlarmWord1 OR 16#00000200; END_IF;

(* Construct dw_ProcessAlarmWord2: Glovebox Atmosphere, Chiller & Vibration Trips *)
dw_ProcessAlarmWord2 := 16#00000000;
IF bAlarm_GloveboxO2_HH        THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_GloveboxO2_H         THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_GloveboxMoisture_HH  THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_GloveboxMoisture_H   THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000008; END_IF;
IF bAlarm_GloveboxSolvent_HH   THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000010; END_IF;
IF bAlarm_GloveboxSolvent_H    THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000020; END_IF;
IF bAlarm_CentrifugeVib_HH     THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000040; END_IF;
IF bAlarm_ElectrolyteTemp_H    THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000080; END_IF;
IF bAlarm_ElectrolyteTemp_L    THEN dw_ProcessAlarmWord2 := dw_ProcessAlarmWord2 OR 16#00000100; END_IF;

(* Construct dw_SafetyStatusWord: ISO 13849-1 Category 4 Safety Diagnostics *)
dw_SafetyStatusWord := 16#00000000;
IF bSafety_EStopHealthy_ChA    THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000001; END_IF;
IF bSafety_EStopHealthy_ChB    THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000002; END_IF;
IF bSafety_EStopLatched        THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000004; END_IF;
IF bSafety_DoorInterlock_ChA   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000008; END_IF;
IF bSafety_DoorInterlock_ChB   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000010; END_IF;
IF bSafety_DoorGuardUnlocked   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000020; END_IF;
IF bSafety_BurstDiscHealthy    THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000040; END_IF;
IF bSafety_ExhaustDamperTrip   THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000080; END_IF;
IF bSafety_HardwareChainHealthy THEN dw_SafetyStatusWord := dw_SafetyStatusWord OR 16#00000100; END_IF;

(* ==================================================================================================================== *)
(* 7.3 FINAL ACTUATOR COMMAND MARSHALLING, PHYSICAL BOUND CLAMPING & SAFETY INTERLOCKING                                 *)
(* ==================================================================================================================== *)
(* Clamp Proportional Vacuum Throttle Valve Demand [0.0% to 100.0%] *)
IF r_VacuumThrottleValveCommand_Pct < 0.0 THEN
    r_VacuumThrottleValveCommand_Pct := 0.0;
ELSIF r_VacuumThrottleValveCommand_Pct > 100.0 THEN
    r_VacuumThrottleValveCommand_Pct := 100.0;
END_IF;

(* Clamp Metering Dosing Pump Velocity Demand [0.0 g/s to 50.0 g/s] *)
IF (NOT b_CellFillingActive) OR (NOT bSafety_HardwareChainHealthy) THEN
    r_DosingPumpSpeedCommand_gs := 0.0;
ELSE
    IF r_DosingPumpSpeedCommand_gs < 0.0 THEN
        r_DosingPumpSpeedCommand_gs := 0.0;
    ELSIF r_DosingPumpSpeedCommand_gs > 50.0 THEN
        r_DosingPumpSpeedCommand_gs := 50.0;
    END_IF;
END_IF;

(* Clamp Positive Pressure Nitrogen Soak Valve Demand [0.0% to 100.0%] *)
IF r_N2SoakValveCommand_Pct < 0.0 THEN
    r_N2SoakValveCommand_Pct := 0.0;
ELSIF r_N2SoakValveCommand_Pct > 100.0 THEN
    r_N2SoakValveCommand_Pct := 100.0;
END_IF;

(* Clamp Glovebox Purge Blower Speed Demand [10.0% to 100.0%] *)
IF r_GloveboxPurgeBlowerCommand_Pct < 10.0 THEN
    r_GloveboxPurgeBlowerCommand_Pct := 10.0;
ELSIF r_GloveboxPurgeBlowerCommand_Pct > 100.0 THEN
    r_GloveboxPurgeBlowerCommand_Pct := 100.0;
END_IF;

(* Clamp Centrifugal Degasser Rotor Velocity Demand [0.0 RPM to 600.0 RPM] *)
IF (n_PackMLStateIndex <> 11) OR (NOT bSafety_HardwareChainHealthy) THEN
    r_CentrifugeSpeedDemand_RPM := 0.0;
ELSE
    IF r_CentrifugeSpeedDemand_RPM < 0.0 THEN
        r_CentrifugeSpeedDemand_RPM := 0.0;
    ELSIF r_CentrifugeSpeedDemand_RPM > 600.0 THEN
        r_CentrifugeSpeedDemand_RPM := 600.0;
    END_IF;
END_IF;

(* Clamp Ultrasonic Pulse Generator Power Demand [0.0% to 100.0%] *)
IF r_UltraPulsePowerCommand_Pct < 0.0 THEN
    r_UltraPulsePowerCommand_Pct := 0.0;
ELSIF r_UltraPulsePowerCommand_Pct > 100.0 THEN
    r_UltraPulsePowerCommand_Pct := 100.0;
END_IF;

(* Total Processed Cell Count lower 16 bits packed into bits 16..31 of dw_StationStatusWord2 *)
dw_StationStatusWord2 := dw_StationStatusWord2 OR SHL(DINT_TO_DWORD(n_TotalCellsProcessedCount AND 16#0000FFFF), 16);

END_FUNCTION_BLOCK
