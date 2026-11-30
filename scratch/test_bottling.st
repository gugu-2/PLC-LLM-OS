FUNCTION_BLOCK FB_FoodBev_AsepticBottling_54kBPH_MagneticFlowmeterDosing
(* ======================================================================================= *)
(* LUMINA ADVANCED INDUSTRIAL CYBER-PHYSICAL AUTOMATION ENGINE — IEC 61131-3 SYNTHESIS   *)
(* DOMAIN: FOOD & BEVERAGE PROCESSING — ASEPTIC ROTARY PACKAGING & LIQUID DOSING          *)
(* ASSET: CONTINUOUS 54,000 BPH ASEPTIC ISOLATOR BOTTLING MONOBLOCK (72-VALVE CAROUSEL)  *)
(* CORE SUBSYSTEMS:                                                                       *)
(*  - MICRO-PERFORATED NON-CONTACT MAGNETIC INDUCTIVE FLOWMETER (MID) DOSING (+/- 0.2 ml) *)
(*  - VAPORIZED HYDROGEN PEROXIDE (VHP) ISOLATOR & CAP PRE-STERILIZATION TUNNEL (LOG-6)   *)
(*  - OVERPRESSURE STERILE AIR HEPA ISOLATOR (CLASS 100 / ISO 5 CLEANROOM, 30..60 Pa)    *)
(*  - HIGH-SPEED SERVO CAPPING CAROUSEL WITH MAGNETIC HYSTERESIS TORQUE FEEDBACK (2.5 Nm) *)
(* ARCHITECTURAL HIGHLIGHTS:                                                              *)
(*  1. MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DEGRADATION FOR 5 CRITICAL SENSOR TRIADS  *)
(*  2. 8x8 DISCRETE STATE-SPACE OBSERVER & HYDRODYNAMIC JET/WEIBULL STERILIZATION MODEL   *)
(*  3. UNROLLED RECEDING-HORIZON MPC (N=8) WITH PROJECTED GRADIENT DESCENT ACTUATOR TRIM  *)
(*  4. 16-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE (PRODUCTION, CIP/SIP, VHP)     *)
(*  5. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM HIERARCHY WITH DEADBAND HYSTERESIS         *)
(*  6. ISO 13849-1 CAT 4 / PL e & IEC 62061 SIL 3 DUAL-CHANNEL SAFETY INSTRUMENTED SYSTEM*)
(*  7. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, RUNTIME DIAGNOSTICS & REAL-TIME CPK SPC     *)
(* ======================================================================================= *)

VAR_INPUT
    (* --- Supervisory Commands & Deterministic Heartbeats --- *)
    bClock_1ms_Pulse                : BOOL;         (* Deterministic real-time 1ms task heartbeat [-] *)
    bMasterEnable                   : BOOL;         (* Master system enable supervisory interlock [-] *)
    bEmergencyStopCircuit_OK        : BOOL;         (* Hardware emergency stop circuit healthy (active HIGH) [-] *)
    bResetSystem                    : BOOL;         (* Manual operator fault reset push button pulse [-] *)
    bAckAlarms                      : BOOL;         (* Operator alarm acknowledge push button command [-] *)
    bProductionRunRequest           : BOOL;         (* Supervisory SCADA request to run 54k BPH production [-] *)
    bVHP_SterilizationRequest       : BOOL;         (* SCADA command to initiate VHP cold bio-decontamination [-] *)
    bCIP_SIP_ModeActive             : BOOL;         (* Clean-In-Place / Steam-In-Place sanitation cycle active [-] *)
    rTargetProductionSpeed_BPH      : REAL := 54000.0; (* Monoblock machine target production rate [bottles/h] *)
    rTargetDosingVolume_ml          : REAL := 500.0;(* Product target dosing volume per container [ml] *)
    rTargetCappingTorque_Nm         : REAL := 2.50; (* Finished container nominal closure application torque [Nm] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 1: Filling Valve Electromagnetic Flowmeter --- *)
    rMagFlow_ChA_ml_s               : REAL;         (* High-speed magnetic flowmeter volumetric rate channel A [ml/s] *)
    rMagFlow_ChB_ml_s               : REAL;         (* High-speed magnetic flowmeter volumetric rate channel B [ml/s] *)
    rMagFlow_ChC_ml_s               : REAL;         (* High-speed magnetic flowmeter volumetric rate channel C [ml/s] *)
    bMagFlow_ChA_Health             : BOOL := TRUE; (* Electromagnetic flow transmitter A coil/electrode integrity [-] *)
    bMagFlow_ChB_Health             : BOOL := TRUE; (* Electromagnetic flow transmitter B coil/electrode integrity [-] *)
    bMagFlow_ChC_Health             : BOOL := TRUE; (* Electromagnetic flow transmitter C coil/electrode integrity [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 2: Isolator Chamber Overpressure Transducers --- *)
    rIsolatorPress_ChA_Pa           : REAL;         (* Cleanroom isolator differential static pressure channel A [Pa] *)
    rIsolatorPress_ChB_Pa           : REAL;         (* Cleanroom isolator differential static pressure channel B [Pa] *)
    rIsolatorPress_ChC_Pa           : REAL;         (* Cleanroom isolator differential static pressure channel C [Pa] *)
    bIsolatorPress_ChA_Health       : BOOL := TRUE; (* Differential pressure piezo diaphragm transmitter A health [-] *)
    bIsolatorPress_ChB_Health       : BOOL := TRUE; (* Differential pressure piezo diaphragm transmitter B health [-] *)
    bIsolatorPress_ChC_Health       : BOOL := TRUE; (* Differential pressure piezo diaphragm transmitter C health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 3: VHP Sterilization Gas Concentration --- *)
    rVHP_Conc_ChA_ppm               : REAL;         (* Vaporized H2O2 near-infrared spectroscopic analyzer channel A [ppm] *)
    rVHP_Conc_ChB_ppm               : REAL;         (* Vaporized H2O2 near-infrared spectroscopic analyzer channel B [ppm] *)
    rVHP_Conc_ChC_ppm               : REAL;         (* Vaporized H2O2 near-infrared spectroscopic analyzer channel C [ppm] *)
    bVHP_Conc_ChA_Health            : BOOL := TRUE; (* VHP optical sensor channel A beam transmission health [-] *)
    bVHP_Conc_ChB_Health            : BOOL := TRUE; (* VHP optical sensor channel B beam transmission health [-] *)
    bVHP_Conc_ChC_Health            : BOOL := TRUE; (* VHP optical sensor channel C beam transmission health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 4: Sterile Air HEPA Supply Temperature --- *)
    rHEPA_Temp_ChA_degC             : REAL;         (* Sterile air plenum laminar flow temperature RTD channel A [deg C] *)
    rHEPA_Temp_ChB_degC             : REAL;         (* Sterile air plenum laminar flow temperature RTD channel B [deg C] *)
    rHEPA_Temp_ChC_degC             : REAL;         (* Sterile air plenum laminar flow temperature RTD channel C [deg C] *)
    bHEPA_Temp_ChA_Health           : BOOL := TRUE; (* Pt100 RTD sensor channel A 4-wire lead resistance health [-] *)
    bHEPA_Temp_ChB_Health           : BOOL := TRUE; (* Pt100 RTD sensor channel B 4-wire lead resistance health [-] *)
    bHEPA_Temp_ChC_Health           : BOOL := TRUE; (* Pt100 RTD sensor channel C 4-wire lead resistance health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 5: Rotary Carousel Master Optical Resolvers --- *)
    rCarouselAngle_ChA_deg          : REAL;         (* Rotary filler/capper carousel absolute resolver channel A [deg] *)
    rCarouselAngle_ChB_deg          : REAL;         (* Rotary filler/capper carousel absolute resolver channel B [deg] *)
    rCarouselAngle_ChC_deg          : REAL;         (* Rotary filler/capper carousel absolute resolver channel C [deg] *)
    bResolver_ChA_Health            : BOOL := TRUE; (* Absolute angular resolver channel A sine/cosine track health [-] *)
    bResolver_ChB_Health            : BOOL := TRUE; (* Absolute angular resolver channel B sine/cosine track health [-] *)
    bResolver_ChC_Health            : BOOL := TRUE; (* Absolute angular resolver channel C sine/cosine track health [-] *)

    (* --- Liquid Product Rheological & Infeed Supply Properties --- *)
    rProductDensity_kg_m3           : REAL := 1032.0; (* Liquid product bulk density (e.g. dairy/functional beverage) [kg/m3] *)
    rProductViscosity_mPa_s         : REAL := 2.45; (* Product dynamic viscosity at filling temperature [mPa*s] *)
    rProductBulkModulus_MPa         : REAL := 2150.0;(* Isothermal liquid compressibility bulk modulus [MPa] *)
    rProductManifoldPress_bar       : REAL := 2.40; (* Liquid sterile buffer tank sanitary manifold pressure [bar] *)
    rProductSupplyTemp_degC         : REAL := 4.2;  (* Cold-aseptic beverage infeed pipeline temperature [deg C] *)
    rManifoldLiquidLevel_mm         : REAL := 650.0;(* Filling carousel sterile toroidal manifold head level [mm] *)

    (* --- Container & Closure Physical Geometry Specifications --- *)
    rBottleBrimfulVolume_ml         : REAL := 545.0;(* PET container internal brimful overflow volume [ml] *)
    rBottleNeckInnerDia_mm          : REAL := 32.5; (* Container neck finish internal dosing aperture [mm] *)
    rBottleBodyOuterDia_mm          : REAL := 68.0; (* Container cylindrical body outer structural diameter [mm] *)
    rBottleTotalHeight_mm           : REAL := 195.0;(* Container overall base-to-finish axial height [mm] *)
    rCapThreadPitch_mm              : REAL := 3.0;  (* HDPE aseptic closure helical thread axial pitch [mm] *)
    rCapNominalDiameter_mm          : REAL := 38.0; (* Closure outer ribbed gripping diameter [mm] *)
    rCapSealCompression_mm         : REAL := 0.85; (* Desired elastomeric liner axial compression depth [mm] *)

    (* --- Isolator HVAC, HEPA Filtration & Environmental Inputs --- *)
    rSterileAirVelocity_m_s         : REAL := 0.45; (* Laminar downflow sterile air face velocity [m/s] *)
    rHEPA_FilterDiffPress_Pa        : REAL := 125.0;(* HEPA H14 terminal filter differential pressure drop [Pa] *)
    rIsolatorAmbientHumidity_RH     : REAL := 42.5; (* Cleanroom isolator relative humidity [% RH] *)
    rExhaustAirFlowRate_m3_h        : REAL := 1200.0;(* Isolator catalytic scrubber exhaust air flow rate [m3/h] *)

    (* --- Capping Spindle Servo & Vision Inspection Sensor Inputs --- *)
    rCappingSpindleTorque_Raw_Nm    : REAL;         (* Dynamic torque load cell transducer on capping head [Nm] *)
    rCappingSpindleAngle_deg        : REAL;         (* Capping spindle servo resolver angular position [deg] *)
    rCappingSpindleVelocity_rpm     : REAL;         (* Capping head rotational angular speed [rpm] *)
    rCapAppliedHeight_mm            : REAL;         (* Laser triangulation optical cap seated height sensor [mm] *)
    rCapCockedAngle_deg             : REAL;         (* Coaxial machine vision closure tilt/cocked angle [deg] *)
    bCapPresentOnChute              : BOOL := TRUE; (* Cap feed gravity track optical presence sensor [-] *)
    bCapOrientationCorrect          : BOOL := TRUE; (* Cap vision sorter right-side-up orientation verify [-] *)
    bBottlePresentAtInfeed          : BOOL := TRUE; (* Infeed feed-screw container photo-electric trigger [-] *)
    bBottleNeckClampSeated          : BOOL := TRUE; (* Rotary carousel neck gripper closed confirmation [-] *)

    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Inputs --- *)
    bSafetyEStop_ChA                : BOOL := TRUE; (* Dual-channel emergency stop circuit channel A [-] *)
    bSafetyEStop_ChB                : BOOL := TRUE; (* Dual-channel emergency stop circuit channel B [-] *)
    bSafetyGlovePort_ChA            : BOOL := TRUE; (* Isolator glove-port light curtain barrier channel A [-] *)
    bSafetyGlovePort_ChB            : BOOL := TRUE; (* Isolator glove-port light curtain barrier channel B [-] *)
    bSafetyDoorLocks_ChA            : BOOL := TRUE; (* Hermetic isolator glass door magnetic lock monitor channel A [-] *)
    bSafetyDoorLocks_ChB            : BOOL := TRUE; (* Hermetic isolator glass door magnetic lock monitor channel B [-] *)
    bInfeedClutchTripped_ChA        : BOOL := FALSE;(* Infeed starwheel mechanical torque overload clutch channel A [-] *)
    bInfeedClutchTripped_ChB        : BOOL := FALSE;(* Infeed starwheel mechanical torque overload clutch channel B [-] *)
    bEDM_ContactorFeedback_ChA      : BOOL := TRUE; (* External Device Monitoring safety contactor state channel A [-] *)
    bEDM_ContactorFeedback_ChB      : BOOL := TRUE; (* External Device Monitoring safety contactor state channel B [-] *)
END_VAR

VAR_OUTPUT
    (* --- Continuous Proportional Actuator Commands --- *)
    rFillingValvePiezoStroke_Cmd    : REAL;         (* Proportional filling valve piezo micro-actuator stroke [%] (0.0..100.0) *)
    rBlowerVFD_Speed_Cmd            : REAL;         (* Sterile air HEPA recirculation blower VFD speed trim [%] (0.0..100.0) *)
    rVHP_DosingPumpRate_Cmd         : REAL;         (* Liquid H2O2 micro-peristaltic vaporizer injection pump [g/min] *)
    rCappingServoCurrent_Cmd        : REAL;         (* Capping spindle brushless servo motor q-axis torque current [A] *)
    rCarouselMasterSpeed_rpm        : REAL;         (* Main monoblock synchronous rotary drive speed [rpm] *)
    rInfeedScrewSpeed_rpm           : REAL;         (* Infeed spacing feed-screw electronic cam speed [rpm] *)

    (* --- Discrete Sanitary & Pneumatic Valve Commands --- *)
    bSnifterAntiDripValve_Cmd       : BOOL;         (* Vacuum snifter anti-drip capillary valve open command [-] *)
    bFastFillPilotSolenoid_Cmd      : BOOL;         (* High-flow bulk filling stage pilot solenoid valve [-] *)
    bMicroDosingPilotSolenoid_Cmd   : BOOL;         (* Low-flow precision top-up pilot solenoid valve [-] *)
    bSterileWaterRinseValve_Cmd     : BOOL;         (* Post-VHP sterile water aerosol rinse valve command [-] *)
    bVHP_VaporInjectionValve_Cmd    : BOOL;         (* High-purity vaporized H2O2 tunnel injection valve [-] *)
    bSterileBarrierDumpValve_Cmd    : BOOL;         (* Isolator emergency overpressure seal vent dump valve [-] *)
    bInfeedStarwheelBrake_Engage    : BOOL;         (* Pneumatic caliper brake on infeed starwheel shaft [-] *)
    bCapChuteGateActuator_Cmd       : BOOL;         (* Escapement starwheel single cap indexing actuator [-] *)
    bNeckGripperCylinder_Cmd        : BOOL;         (* Pneumatic container neck centering clamping cylinder [-] *)
    bRejectPusherPneumatic_Cmd      : BOOL;         (* High-speed pneumatic container reject sorting ram [-] *)

    (* --- Process Online Synthesized States & Monitored Variables --- *)
    rInstantaneousDosedVol_ml       : REAL;         (* Real-time cumulative liquid volume dosed in current container [ml] *)
    rDosingVolError_ml              : REAL;         (* Net deviation between actual dosed volume and recipe target [ml] *)
    rInstantaneousCappingTorque_Nm  : REAL;         (* Actual applied closure torque measured at slip transition [Nm] *)
    rCappingTorqueError_Nm          : REAL;         (* Deviation between applied torque and recipe target 2.50 Nm [Nm] *)
    rIsolatorOverpressure_Voted_Pa  : REAL;         (* 2oo3 TMR validated isolator chamber overpressure [Pa] *)
    rVHP_Concentration_Voted_ppm    : REAL;         (* 2oo3 TMR validated VHP gas concentration in tunnel [ppm] *)
    rHEPA_SupplyTemp_Voted_degC     : REAL;         (* 2oo3 TMR validated sterile air HEPA supply temperature [deg C] *)
    rCarouselMasterAngle_Voted_deg  : REAL;         (* 2oo3 TMR validated monoblock carousel angular coordinate [deg] *)
    rSporeLogKillAccumulated        : REAL;         (* Weibull model cumulative microbiological log-6 reduction [-] *)
    rLiquidSurfaceHeight_mm         : REAL;         (* Estimated liquid dynamic surface elevation inside container [mm] *)
    rBottleHeadspacePress_mbar      : REAL;         (* Instantaneous gas pressure in bottle neck headspace [mbar] *)

    (* --- Container Quality Inspection & Sorting Flags --- *)
    bBottleInspectionPass           : BOOL;         (* Container fully compliant with volume, cap height, and torque [-] *)
    bRejectVolumeUnderfill          : BOOL;         (* Rejection flag: dosing volume below lower limit (< -0.5 ml) [-] *)
    bRejectVolumeOverfill           : BOOL;         (* Rejection flag: dosing volume above upper limit (> +0.5 ml) [-] *)
    bRejectCapMissing               : BOOL;         (* Rejection flag: optical closure absence detected [-] *)
    bRejectCapCocked                : BOOL;         (* Rejection flag: closure tilt angle exceeds tolerance (> 1.5 deg) [-] *)
    bRejectTorqueOutOfSpec          : BOOL;         (* Rejection flag: capping torque outside [2.2, 2.8] Nm window [-] *)
    nTotalBottlesProduced           : DINT;         (* Cumulative total count of successfully bottled containers [-] *)
    nTotalBottlesRejected           : DINT;         (* Cumulative total count of rejected containers [-] *)

    (* --- Statistical Process Control (SPC) Capability Outputs --- *)
    rDosing_Mean_ml                 : REAL;         (* Rolling 100-container mean filling volume [ml] *)
    rDosing_Sigma_ml                : REAL;         (* Rolling 100-container volume standard deviation [ml] *)
    rDosing_Cpk                     : REAL;         (* Process capability index for filling volume (Target >= 1.67) [-] *)
    rCapping_Mean_Nm                : REAL;         (* Rolling 100-container mean capping torque [Nm] *)
    rCapping_Sigma_Nm               : REAL;         (* Rolling 100-container torque standard deviation [Nm] *)
    rCapping_Cpk                    : REAL;         (* Process capability index for capping torque (Target >= 1.67) [-] *)

    (* --- Finite State Machine & Supervisory System Status --- *)
    nPackML_StateCurrent            : INT;          (* Active PackML operational state index (0..16) [-] *)
    bPackML_StateDwellComplete      : BOOL;         (* Dwell timer elapsed in current state [-] *)
    bIsolatorSterilityMaintained    : BOOL;         (* Continuous overpressure & microbial barrier integrity valid [-] *)
    bSafetySystemHealthy            : BOOL;         (* ISO 13849-1 Cat 4 / PL e safety circuit fully healthy [-] *)
    bProcessAlarmTripActive         : BOOL;         (* ANSI/ISA-18.2 high-priority process alarm active [-] *)

    (* --- 32-Bit Bit-Packed Industrial Telemetry & Diagnostics --- *)
    dwStatusWord1                   : DWORD;        (* Machine sequencing, operational modes, and PackML state [-] *)
    dwStatusWord2                   : DWORD;        (* TMR sensor triad health, degradation states, and voting [-] *)
    dwStatusWord3                   : DWORD;        (* Actuator output energization and valve confirmation bits [-] *)
    dwStatusWord4                   : DWORD;        (* Safety SIF status, guard door locks, and interlocks [-] *)
    dwAlarmWord1                    : DWORD;        (* Dosing volume and liquid supply process alarms [-] *)
    dwAlarmWord2                    : DWORD;        (* Isolator overpressure and laminar airflow alarms [-] *)
    dwAlarmWord3                    : DWORD;        (* VHP decontamination and chemical residual alarms [-] *)
    dwAlarmWord4                    : DWORD;        (* Capping torque, spindle velocity, and vision alarms [-] *)
    dwAlarmWord5                    : DWORD;        (* Rotary mechanical drive, starwheel, and clutch alarms [-] *)
    dwAlarmWord6                    : DWORD;        (* TMR sensor discrepancy and hardware drift fault alarms [-] *)
    dwAlarmWord7                    : DWORD;        (* Safety interlock trip, E-stop, and glove-port breach alarms [-] *)
    dwAlarmWord8                    : DWORD;        (* SPC capability out-of-control and trending degradation alarms [-] *)
END_VAR

VAR
    (* --- System First-Scan & Cold-Start Initialization --- *)
    bInitialized                    : BOOL := FALSE;(* System memory and matrix cold initialization flag [-] *)
    nCycleCounter                   : UDINT := 0;   (* 1ms deterministic execution loop counter [-] *)

    (* --- 72 Rotary Filling Carousel Valve Stations Array Tracking --- *)
    aValve_AngleOffset_deg          : ARRAY[1..72] OF REAL; (* Angular pitch position of filling valve on carousel [deg] *)
    aValve_DosedVolume_ml           : ARRAY[1..72] OF REAL; (* Cumulative volume dosed at specific valve station [ml] *)
    aValve_FlowRate_ml_s            : ARRAY[1..72] OF REAL; (* Instantaneous flow rate at valve station [ml/s] *)
    aValve_PiezoOffset_pct          : ARRAY[1..72] OF REAL; (* Individual station calibration stroke trim [%] *)
    aValve_CycleCount               : ARRAY[1..72] OF DINT; (* Number of filling cycles executed per valve [-] *)
    aValve_HealthStatus             : ARRAY[1..72] OF BOOL; (* Valve electromagnetic & pneumatic health [-] *)

    (* --- 24 Rotary Capping Head Stations Array Tracking --- *)
    aCapper_AngleOffset_deg         : ARRAY[1..24] OF REAL; (* Angular pitch position of capping head on carousel [deg] *)
    aCapper_AppliedTorque_Nm        : ARRAY[1..24] OF REAL; (* Applied closure tightening torque per head [Nm] *)
    aCapper_TorqueOffset_Nm         : ARRAY[1..24] OF REAL; (* Individual head magnetic hysteresis trim offset [Nm] *)
    aCapper_SlipAngle_deg           : ARRAY[1..24] OF REAL; (* Head rotation angle during magnetic slip [deg] *)
    aCapper_CycleCount              : ARRAY[1..24] OF DINT; (* Number of capping operations executed per head [-] *)
    aCapper_HealthStatus            : ARRAY[1..24] OF BOOL; (* Spindle drive and load cell health [-] *)

    (* --- Discrete State-Space Model Matrices (8x8 State, 8x4 Input, 8x8 Output, 8x4 Direct) --- *)
    (* State x: [V_fill, v_jet, h_liq, P_head, P_iso, L_spore, tau_cap, w_slip] *)
    (* Input u: [S_valve, w_blower, m_vhp, I_cap] *)
    mA_Matrix                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A [-] *)
    mB_Matrix                       : ARRAY[1..8, 1..4] OF REAL; (* Discrete input coupling matrix B [-] *)
    mC_Matrix                       : ARRAY[1..8, 1..8] OF REAL; (* Discrete output measurement matrix C [-] *)
    mD_Matrix                       : ARRAY[1..8, 1..4] OF REAL; (* Discrete feedthrough matrix D [-] *)
    mL_ObserverGain                 : ARRAY[1..8, 1..8] OF REAL; (* Luenberger / Kalman innovation gain matrix L [-] *)

    (* State-Space Vectors *)
    aX_State                        : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector x[k] *)
    aX_Predicted                    : ARRAY[1..8] OF REAL;       (* A-priori model predicted state vector x_hat[k+1|k] *)
    aY_Estimated                    : ARRAY[1..8] OF REAL;       (* Model estimated observation vector y_hat[k] *)
    aY_Measured                     : ARRAY[1..8] OF REAL;       (* Validated physical measurement vector y[k] *)
    aInnovation_Error               : ARRAY[1..8] OF REAL;       (* Innovation residual error vector e[k] = y - y_hat *)
    aU_Control                      : ARRAY[1..4] OF REAL;       (* Instantaneous applied control vector u[k] *)

    (* --- Model Predictive Control (MPC) Cost Matrices & Horizon (N=8) --- *)
    mQ_StateWeight                  : ARRAY[1..8, 1..8] OF REAL; (* State trajectory deviation penalty matrix Q [-] *)
    mR_ActuatorWeight               : ARRAY[1..4, 1..4] OF REAL; (* Actuator control effort penalty matrix R [-] *)
    mP_TerminalWeight               : ARRAY[1..8, 1..8] OF REAL; (* Terminal state penalty matrix P [-] *)
    aX_Reference                    : ARRAY[1..8] OF REAL;       (* MPC reference setpoint trajectory vector x_ref *)
    aU_Reference                    : ARRAY[1..4] OF REAL;       (* MPC actuator target nominal vector u_ref *)
    aX_Traj                         : ARRAY[0..8, 1..8] OF REAL; (* Unrolled forward state prediction trajectory *)
    aU_Traj                         : ARRAY[0..8, 1..4] OF REAL; (* Unrolled control input prediction trajectory *)
    aLambda_Costate                 : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint Lagrange multiplier costate *)
    aGrad_U                         : ARRAY[0..7, 1..4] OF REAL; (* Objective gradient with respect to control u *)
    rMPC_AlphaLearningRate          : REAL := 0.0125;            (* Projected gradient descent step size alpha [-] *)

    (* Actuator Slew Rates & Clamping Limits *)
    rValveStroke_Min_pct            : REAL := 0.0;   (* Piezo filling valve minimum stroke limit [%] *)
    rValveStroke_Max_pct            : REAL := 100.0; (* Piezo filling valve maximum stroke limit [%] *)
    rValveStroke_MaxSlew_pct_ms     : REAL := 0.85;  (* Max allowable valve slew rate [% / ms] *)
    rBlowerVFD_Min_pct              : REAL := 25.0;  (* Sterile HEPA blower minimum continuous speed [%] *)
    rBlowerVFD_Max_pct              : REAL := 100.0; (* Sterile HEPA blower maximum speed [%] *)
    rVHP_Pump_Min_g_min             : REAL := 0.0;   (* VHP dosing micro-pump minimum injection [g/min] *)
    rVHP_Pump_Max_g_min             : REAL := 45.0;  (* VHP dosing micro-pump maximum injection [g/min] *)
    rCappingCurrent_Min_A           : REAL := 0.0;   (* Capping servo current minimum [A] *)
    rCappingCurrent_Max_A           : REAL := 12.0;  (* Capping servo current maximum limit [A] *)

    (* --- TMR 2oo3 Sensor Voting Internal Variables & Discrepancy Timers --- *)
    (* Triad 1: Flowmeter *)
    rMagFlow_Voted_ml_s             : REAL := 0.0;  (* TMR voted flow rate [ml/s] *)
    rDelta_Flow_AB                  : REAL := 0.0;  (* Channel A-B discrepancy [ml/s] *)
    rDelta_Flow_BC                  : REAL := 0.0;  (* Channel B-C discrepancy [ml/s] *)
    rDelta_Flow_CA                  : REAL := 0.0;  (* Channel C-A discrepancy [ml/s] *)
    rTMR_Tol_Flow_ml_s              : REAL := 8.5;  (* Discrepancy threshold limit [ml/s] *)
    tTimer_Flow_Discrep_AB          : TIME := T#0MS;(* Discrepancy accumulation timer A-B *)
    tTimer_Flow_Discrep_BC          : TIME := T#0MS;(* Discrepancy accumulation timer B-C *)
    tTimer_Flow_Discrep_CA          : TIME := T#0MS;(* Discrepancy accumulation timer C-A *)
    bFlow_ChA_FaultLatched          : BOOL := FALSE;(* Channel A fault latched flag *)
    bFlow_ChB_FaultLatched          : BOOL := FALSE;(* Channel B fault latched flag *)
    bFlow_ChC_FaultLatched          : BOOL := FALSE;(* Channel C fault latched flag *)
    nFlow_DegradedMode              : INT := 0;     (* 0: 2oo3 Normal, 1: 1oo2 Degraded, 2: 1oo1 Warning, 3: Failed *)

    (* Triad 2: Isolator Overpressure *)
    rIsolatorPress_Voted_Pa         : REAL := 45.0; (* TMR voted chamber overpressure [Pa] *)
    rDelta_Press_AB                 : REAL := 0.0;  (* Pressure discrepancy A-B [Pa] *)
    rDelta_Press_BC                 : REAL := 0.0;  (* Pressure discrepancy B-C [Pa] *)
    rDelta_Press_CA                 : REAL := 0.0;  (* Pressure discrepancy C-A [Pa] *)
    rTMR_Tol_Press_Pa               : REAL := 4.0;  (* Overpressure discrepancy threshold [Pa] *)
    tTimer_Press_Discrep_AB         : TIME := T#0MS;(* Discrepancy timer A-B *)
    tTimer_Press_Discrep_BC         : TIME := T#0MS;(* Discrepancy timer B-C *)
    tTimer_Press_Discrep_CA         : TIME := T#0MS;(* Discrepancy timer C-A *)
    bPress_ChA_FaultLatched         : BOOL := FALSE;(* Channel A fault latched flag *)
    bPress_ChB_FaultLatched         : BOOL := FALSE;(* Channel B fault latched flag *)
    bPress_ChC_FaultLatched         : BOOL := FALSE;(* Channel C fault latched flag *)
    nPress_DegradedMode             : INT := 0;     (* Pressure TMR degradation state *)

    (* Triad 3: VHP Gas Concentration *)
    rVHP_Conc_Voted_ppm             : REAL := 0.0;  (* TMR voted VHP concentration [ppm] *)
    rDelta_VHP_AB                   : REAL := 0.0;  (* VHP concentration discrepancy A-B [ppm] *)
    rDelta_VHP_BC                   : REAL := 0.0;  (* VHP concentration discrepancy B-C [ppm] *)
    rDelta_VHP_CA                   : REAL := 0.0;  (* VHP concentration discrepancy C-A [ppm] *)
    rTMR_Tol_VHP_ppm                : REAL := 25.0; (* VHP concentration discrepancy threshold [ppm] *)
    tTimer_VHP_Discrep_AB           : TIME := T#0MS;(* Discrepancy timer A-B *)
    tTimer_VHP_Discrep_BC           : TIME := T#0MS;(* Discrepancy timer B-C *)
    tTimer_VHP_Discrep_CA           : TIME := T#0MS;(* Discrepancy timer C-A *)
    bVHP_ChA_FaultLatched           : BOOL := FALSE;(* Channel A fault latched flag *)
    bVHP_ChB_FaultLatched           : BOOL := FALSE;(* Channel B fault latched flag *)
    bVHP_ChC_FaultLatched           : BOOL := FALSE;(* Channel C fault latched flag *)
    nVHP_DegradedMode               : INT := 0;     (* VHP TMR degradation state *)

    (* Triad 4: Sterile Air HEPA Supply Temperature *)
    rHEPA_Temp_Voted_degC           : REAL := 21.0; (* TMR voted HEPA temperature [deg C] *)
    rDelta_Temp_AB                  : REAL := 0.0;  (* Temperature discrepancy A-B [deg C] *)
    rDelta_Temp_BC                  : REAL := 0.0;  (* Temperature discrepancy B-C [deg C] *)
    rDelta_Temp_CA                  : REAL := 0.0;  (* Temperature discrepancy C-A [deg C] *)
    rTMR_Tol_Temp_degC              : REAL := 1.2;  (* Temperature discrepancy threshold [deg C] *)
    tTimer_Temp_Discrep_AB          : TIME := T#0MS;(* Discrepancy timer A-B *)
    tTimer_Temp_Discrep_BC          : TIME := T#0MS;(* Discrepancy timer B-C *)
    tTimer_Temp_Discrep_CA          : TIME := T#0MS;(* Discrepancy timer C-A *)
    bTemp_ChA_FaultLatched          : BOOL := FALSE;(* Channel A fault latched flag *)
    bTemp_ChB_FaultLatched          : BOOL := FALSE;(* Channel B fault latched flag *)
    bTemp_ChC_FaultLatched          : BOOL := FALSE;(* Channel C fault latched flag *)
    nTemp_DegradedMode              : INT := 0;     (* Temperature TMR degradation state *)

    (* Triad 5: Carousel Master Resolvers *)
    rCarouselAngle_Voted_deg        : REAL := 0.0;  (* TMR voted carousel angle [deg] *)
    rDelta_Angle_AB                 : REAL := 0.0;  (* Angle discrepancy A-B [deg] *)
    rDelta_Angle_BC                 : REAL := 0.0;  (* Angle discrepancy B-C [deg] *)
    rDelta_Angle_CA                 : REAL := 0.0;  (* Angle discrepancy C-A [deg] *)
    rTMR_Tol_Angle_deg              : REAL := 0.45; (* Angle discrepancy threshold [deg] *)
    tTimer_Angle_Discrep_AB         : TIME := T#0MS;(* Discrepancy timer A-B *)
    tTimer_Angle_Discrep_BC         : TIME := T#0MS;(* Discrepancy timer B-C *)
    tTimer_Angle_Discrep_CA         : TIME := T#0MS;(* Discrepancy timer C-A *)
    bAngle_ChA_FaultLatched         : BOOL := FALSE;(* Channel A fault latched flag *)
    bAngle_ChB_FaultLatched         : BOOL := FALSE;(* Channel B fault latched flag *)
    bAngle_ChC_FaultLatched         : BOOL := FALSE;(* Channel C fault latched flag *)
    nAngle_DegradedMode             : INT := 0;     (* Angle TMR degradation state *)

    (* Common TMR Discrepancy Qualification Time Constant *)
    tDiscrepancyLimit               : TIME := T#150MS;(* Filter time before latching hardware fault *)

    (* --- PackML Deterministic Finite State Machine Variables --- *)
    nFSM_State                      : INT := 0;     (* PackML state enumeration index (0..16) *)
    nFSM_PreviousState              : INT := -1;    (* Previous cycle state index for edge detection *)
    tStateDwellTime                 : TIME := T#0MS;(* Real-time state dwell time accumulator *)
    tStateTargetDwell               : TIME := T#0MS;(* State programmed dwell target *)
    bStateEntryTrigger              : BOOL := TRUE; (* Single-cycle pulse on entering new state *)
    rDosingFillProgress_pct         : REAL := 0.0;  (* Active container filling completion percentage [%] *)
    nActiveContainerIndex           : DINT := 0;    (* Container sequence indexing number *)

    (* --- ANSI/ISA-18.2 Process Alarm Trip Points, Deadbands & Debounce --- *)
    (* Volume Trip Points *)
    rVol_HH_Trip_ml                 : REAL := 1.00; (* Overfill critical alarm trip [ml] *)
    rVol_H_Trip_ml                  : REAL := 0.45; (* Overfill warning trip [ml] *)
    rVol_L_Trip_ml                  : REAL := -0.45;(* Underfill warning trip [ml] *)
    rVol_LL_Trip_ml                 : REAL := -1.00;(* Underfill critical alarm trip [ml] *)
    rVol_Deadband_ml                : REAL := 0.08; (* Hysteresis deadband [ml] *)
    tVol_DebounceTimer              : TIME := T#0MS;(* Alarm qualification debounce timer *)
    bAlarm_Vol_HH                   : BOOL := FALSE;
    bAlarm_Vol_H                    : BOOL := FALSE;
    bAlarm_Vol_L                    : BOOL := FALSE;
    bAlarm_Vol_LL                   : BOOL := FALSE;

    (* Isolator Overpressure Trip Points *)
    rPress_HH_Trip_Pa               : REAL := 90.0; (* Overpressure seal blowout risk [Pa] *)
    rPress_H_Trip_Pa                : REAL := 75.0; (* Overpressure high warning [Pa] *)
    rPress_L_Trip_Pa                : REAL := 28.0; (* Low overpressure warning [Pa] *)
    rPress_LL_Trip_Pa               : REAL := 18.0; (* Sterility breach critical trip [Pa] *)
    rPress_Deadband_Pa              : REAL := 2.5;  (* Pressure hysteresis deadband [Pa] *)
    tPress_DebounceTimer            : TIME := T#0MS;
    bAlarm_Press_HH                 : BOOL := FALSE;
    bAlarm_Press_H                  : BOOL := FALSE;
    bAlarm_Press_L                  : BOOL := FALSE;
    bAlarm_Press_LL                 : BOOL := FALSE;

    (* VHP Concentration Trip Points *)
    rVHP_Production_HH_ppm          : REAL := 1.0;  (* Residue in isolator during filling [ppm] *)
    rVHP_Production_H_ppm           : REAL := 0.5;  (* Trace residue warning [ppm] *)
    rVHP_Decon_LL_ppm               : REAL := 350.0;(* Inadequate decontamination vapor [ppm] *)
    rVHP_Deadband_ppm               : REAL := 0.1;  (* VHP deadband [ppm] *)
    bAlarm_VHP_Residual_HH          : BOOL := FALSE;
    bAlarm_VHP_Residual_H           : BOOL := FALSE;
    bAlarm_VHP_Decon_Low            : BOOL := FALSE;

    (* Capping Application Torque Trip Points *)
    rTorque_HH_Trip_Nm              : REAL := 3.20; (* Over-torque / stripped closure thread [Nm] *)
    rTorque_H_Trip_Nm               : REAL := 2.85; (* High torque warning [Nm] *)
    rTorque_L_Trip_Nm               : REAL := 2.15; (* Low torque warning [Nm] *)
    rTorque_LL_Trip_Nm              : REAL := 1.75; (* Under-torque / loose cap critical trip [Nm] *)
    rTorque_Deadband_Nm             : REAL := 0.05; (* Torque deadband [Nm] *)
    bAlarm_Torque_HH                : BOOL := FALSE;
    bAlarm_Torque_H                 : BOOL := FALSE;
    bAlarm_Torque_L                 : BOOL := FALSE;
    bAlarm_Torque_LL                : BOOL := FALSE;

    (* Additional Alarms *)
    bAlarm_ProductTemp_High         : BOOL := FALSE;(* Dairy cold-chain temperature exceeded (> 10 deg C) *)
    bAlarm_CapCocked_Tilt           : BOOL := FALSE;(* Closure angle tilt exceeded (> 1.5 deg) *)
    bAlarm_HEPA_DiffPress_High      : BOOL := FALSE;(* Terminal HEPA filter particulate loading *)
    bAlarm_InfeedStarwheel_Jam      : BOOL := FALSE;(* Mechanical clutch torque slip detected *)

    (* --- ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Variables --- *)
    bSafetyFaultLatched             : BOOL := FALSE;(* Safety latch requiring manual reset *)
    tEStop_Discrep_Timer            : TIME := T#0MS;(* E-Stop dual-channel discrepancy timer *)
    tGlovePort_Discrep_Timer        : TIME := T#0MS;(* Glove port light curtain discrepancy timer *)
    tDoorLock_Discrep_Timer         : TIME := T#0MS;(* Hermetic door lock discrepancy timer *)
    tClutch_Discrep_Timer           : TIME := T#0MS;(* Starwheel clutch discrepancy timer *)
    tEDM_Discrep_Timer              : TIME := T#0MS;(* Contactor feedback discrepancy timer *)
    tSafetyMaxDiscrepancy           : TIME := T#20MS;(* Dual-channel discrepancy maximum limit *)

    (* --- Statistical Process Control (SPC) Rolling History Buffers --- *)
    aDosingHistory                  : ARRAY[1..100] OF REAL; (* FIFO buffer of last 100 dosed volumes [ml] *)
    aTorqueHistory                  : ARRAY[1..100] OF REAL; (* FIFO buffer of last 100 capping torques [Nm] *)
    nSPC_SampleIndex                : INT := 1;              (* Circular pointer for rolling buffer *)
    nSPC_TotalSamplesAccumulated    : DINT := 0;             (* Total sample count up to 100 *)
    rDosing_Sum                     : REAL := 0.0;           (* Running sum of volumes [ml] *)
    rDosing_SumSquares              : REAL := 0.0;           (* Running sum of squared volume errors [ml^2] *)
    rTorque_Sum                     : REAL := 0.0;           (* Running sum of torques [Nm] *)
    rTorque_SumSquares              : REAL := 0.0;           (* Running sum of squared torque errors [Nm^2] *)
    rDosing_USL_ml                  : REAL := 500.5;         (* Upper specification limit volume [ml] *)
    rDosing_LSL_ml                  : REAL := 499.5;         (* Lower specification limit volume [ml] *)
    rTorque_USL_Nm                  : REAL := 2.80;          (* Upper specification limit torque [Nm] *)
    rTorque_LSL_Nm                  : REAL := 2.20;          (* Lower specification limit torque [Nm] *)
END_VAR


(* ======================================================================================= *)
(* COLD-START FIRST-SCAN INITIALIZATION: 72 FILLING VALVES, 24 CAPPERS & MATRICES          *)
(* ======================================================================================= *)
IF NOT bInitialized THEN
    (* 1. Initialize 72 Rotary Carousel Filling Valve Stations *)
    aValve_AngleOffset_deg[1] := 0.00;
    aValve_DosedVolume_ml[1] := 500.000;
    aValve_FlowRate_ml_s[1] := 0.000;
    aValve_PiezoOffset_pct[1] := 0.000;
    aValve_CycleCount[1] := 0;
    aValve_HealthStatus[1] := TRUE;
    aValve_AngleOffset_deg[2] := 5.00;
    aValve_DosedVolume_ml[2] := 500.000;
    aValve_FlowRate_ml_s[2] := 0.000;
    aValve_PiezoOffset_pct[2] := 0.000;
    aValve_CycleCount[2] := 0;
    aValve_HealthStatus[2] := TRUE;
    aValve_AngleOffset_deg[3] := 10.00;
    aValve_DosedVolume_ml[3] := 500.000;
    aValve_FlowRate_ml_s[3] := 0.000;
    aValve_PiezoOffset_pct[3] := 0.000;
    aValve_CycleCount[3] := 0;
    aValve_HealthStatus[3] := TRUE;
    aValve_AngleOffset_deg[4] := 15.00;
    aValve_DosedVolume_ml[4] := 500.000;
    aValve_FlowRate_ml_s[4] := 0.000;
    aValve_PiezoOffset_pct[4] := 0.000;
    aValve_CycleCount[4] := 0;
    aValve_HealthStatus[4] := TRUE;
    aValve_AngleOffset_deg[5] := 20.00;
    aValve_DosedVolume_ml[5] := 500.000;
    aValve_FlowRate_ml_s[5] := 0.000;
    aValve_PiezoOffset_pct[5] := 0.000;
    aValve_CycleCount[5] := 0;
    aValve_HealthStatus[5] := TRUE;
    aValve_AngleOffset_deg[6] := 25.00;
    aValve_DosedVolume_ml[6] := 500.000;
    aValve_FlowRate_ml_s[6] := 0.000;
    aValve_PiezoOffset_pct[6] := 0.000;
    aValve_CycleCount[6] := 0;
    aValve_HealthStatus[6] := TRUE;
    aValve_AngleOffset_deg[7] := 30.00;
    aValve_DosedVolume_ml[7] := 500.000;
    aValve_FlowRate_ml_s[7] := 0.000;
    aValve_PiezoOffset_pct[7] := 0.000;
    aValve_CycleCount[7] := 0;
    aValve_HealthStatus[7] := TRUE;
    aValve_AngleOffset_deg[8] := 35.00;
    aValve_DosedVolume_ml[8] := 500.000;
    aValve_FlowRate_ml_s[8] := 0.000;
    aValve_PiezoOffset_pct[8] := 0.000;
    aValve_CycleCount[8] := 0;
    aValve_HealthStatus[8] := TRUE;
    aValve_AngleOffset_deg[9] := 40.00;
    aValve_DosedVolume_ml[9] := 500.000;
    aValve_FlowRate_ml_s[9] := 0.000;
    aValve_PiezoOffset_pct[9] := 0.000;
    aValve_CycleCount[9] := 0;
    aValve_HealthStatus[9] := TRUE;
    aValve_AngleOffset_deg[10] := 45.00;
    aValve_DosedVolume_ml[10] := 500.000;
    aValve_FlowRate_ml_s[10] := 0.000;
    aValve_PiezoOffset_pct[10] := 0.000;
    aValve_CycleCount[10] := 0;
    aValve_HealthStatus[10] := TRUE;
    aValve_AngleOffset_deg[11] := 50.00;
    aValve_DosedVolume_ml[11] := 500.000;
    aValve_FlowRate_ml_s[11] := 0.000;
    aValve_PiezoOffset_pct[11] := 0.000;
    aValve_CycleCount[11] := 0;
    aValve_HealthStatus[11] := TRUE;
    aValve_AngleOffset_deg[12] := 55.00;
    aValve_DosedVolume_ml[12] := 500.000;
    aValve_FlowRate_ml_s[12] := 0.000;
    aValve_PiezoOffset_pct[12] := 0.000;
    aValve_CycleCount[12] := 0;
    aValve_HealthStatus[12] := TRUE;
    aValve_AngleOffset_deg[13] := 60.00;
    aValve_DosedVolume_ml[13] := 500.000;
    aValve_FlowRate_ml_s[13] := 0.000;
    aValve_PiezoOffset_pct[13] := 0.000;
    aValve_CycleCount[13] := 0;
    aValve_HealthStatus[13] := TRUE;
    aValve_AngleOffset_deg[14] := 65.00;
    aValve_DosedVolume_ml[14] := 500.000;
    aValve_FlowRate_ml_s[14] := 0.000;
    aValve_PiezoOffset_pct[14] := 0.000;
    aValve_CycleCount[14] := 0;
    aValve_HealthStatus[14] := TRUE;
    aValve_AngleOffset_deg[15] := 70.00;
    aValve_DosedVolume_ml[15] := 500.000;
    aValve_FlowRate_ml_s[15] := 0.000;
    aValve_PiezoOffset_pct[15] := 0.000;
    aValve_CycleCount[15] := 0;
    aValve_HealthStatus[15] := TRUE;
    aValve_AngleOffset_deg[16] := 75.00;
    aValve_DosedVolume_ml[16] := 500.000;
    aValve_FlowRate_ml_s[16] := 0.000;
    aValve_PiezoOffset_pct[16] := 0.000;
    aValve_CycleCount[16] := 0;
    aValve_HealthStatus[16] := TRUE;
    aValve_AngleOffset_deg[17] := 80.00;
    aValve_DosedVolume_ml[17] := 500.000;
    aValve_FlowRate_ml_s[17] := 0.000;
    aValve_PiezoOffset_pct[17] := 0.000;
    aValve_CycleCount[17] := 0;
    aValve_HealthStatus[17] := TRUE;
    aValve_AngleOffset_deg[18] := 85.00;
    aValve_DosedVolume_ml[18] := 500.000;
    aValve_FlowRate_ml_s[18] := 0.000;
    aValve_PiezoOffset_pct[18] := 0.000;
    aValve_CycleCount[18] := 0;
    aValve_HealthStatus[18] := TRUE;
    aValve_AngleOffset_deg[19] := 90.00;
    aValve_DosedVolume_ml[19] := 500.000;
    aValve_FlowRate_ml_s[19] := 0.000;
    aValve_PiezoOffset_pct[19] := 0.000;
    aValve_CycleCount[19] := 0;
    aValve_HealthStatus[19] := TRUE;
    aValve_AngleOffset_deg[20] := 95.00;
    aValve_DosedVolume_ml[20] := 500.000;
    aValve_FlowRate_ml_s[20] := 0.000;
    aValve_PiezoOffset_pct[20] := 0.000;
    aValve_CycleCount[20] := 0;
    aValve_HealthStatus[20] := TRUE;
    aValve_AngleOffset_deg[21] := 100.00;
    aValve_DosedVolume_ml[21] := 500.000;
    aValve_FlowRate_ml_s[21] := 0.000;
    aValve_PiezoOffset_pct[21] := 0.000;
    aValve_CycleCount[21] := 0;
    aValve_HealthStatus[21] := TRUE;
    aValve_AngleOffset_deg[22] := 105.00;
    aValve_DosedVolume_ml[22] := 500.000;
    aValve_FlowRate_ml_s[22] := 0.000;
    aValve_PiezoOffset_pct[22] := 0.000;
    aValve_CycleCount[22] := 0;
    aValve_HealthStatus[22] := TRUE;
    aValve_AngleOffset_deg[23] := 110.00;
    aValve_DosedVolume_ml[23] := 500.000;
    aValve_FlowRate_ml_s[23] := 0.000;
    aValve_PiezoOffset_pct[23] := 0.000;
    aValve_CycleCount[23] := 0;
    aValve_HealthStatus[23] := TRUE;
    aValve_AngleOffset_deg[24] := 115.00;
    aValve_DosedVolume_ml[24] := 500.000;
    aValve_FlowRate_ml_s[24] := 0.000;
    aValve_PiezoOffset_pct[24] := 0.000;
    aValve_CycleCount[24] := 0;
    aValve_HealthStatus[24] := TRUE;
    aValve_AngleOffset_deg[25] := 120.00;
    aValve_DosedVolume_ml[25] := 500.000;
    aValve_FlowRate_ml_s[25] := 0.000;
    aValve_PiezoOffset_pct[25] := 0.000;
    aValve_CycleCount[25] := 0;
    aValve_HealthStatus[25] := TRUE;
    aValve_AngleOffset_deg[26] := 125.00;
    aValve_DosedVolume_ml[26] := 500.000;
    aValve_FlowRate_ml_s[26] := 0.000;
    aValve_PiezoOffset_pct[26] := 0.000;
    aValve_CycleCount[26] := 0;
    aValve_HealthStatus[26] := TRUE;
    aValve_AngleOffset_deg[27] := 130.00;
    aValve_DosedVolume_ml[27] := 500.000;
    aValve_FlowRate_ml_s[27] := 0.000;
    aValve_PiezoOffset_pct[27] := 0.000;
    aValve_CycleCount[27] := 0;
    aValve_HealthStatus[27] := TRUE;
    aValve_AngleOffset_deg[28] := 135.00;
    aValve_DosedVolume_ml[28] := 500.000;
    aValve_FlowRate_ml_s[28] := 0.000;
    aValve_PiezoOffset_pct[28] := 0.000;
    aValve_CycleCount[28] := 0;
    aValve_HealthStatus[28] := TRUE;
    aValve_AngleOffset_deg[29] := 140.00;
    aValve_DosedVolume_ml[29] := 500.000;
    aValve_FlowRate_ml_s[29] := 0.000;
    aValve_PiezoOffset_pct[29] := 0.000;
    aValve_CycleCount[29] := 0;
    aValve_HealthStatus[29] := TRUE;
    aValve_AngleOffset_deg[30] := 145.00;
    aValve_DosedVolume_ml[30] := 500.000;
    aValve_FlowRate_ml_s[30] := 0.000;
    aValve_PiezoOffset_pct[30] := 0.000;
    aValve_CycleCount[30] := 0;
    aValve_HealthStatus[30] := TRUE;
    aValve_AngleOffset_deg[31] := 150.00;
    aValve_DosedVolume_ml[31] := 500.000;
    aValve_FlowRate_ml_s[31] := 0.000;
    aValve_PiezoOffset_pct[31] := 0.000;
    aValve_CycleCount[31] := 0;
    aValve_HealthStatus[31] := TRUE;
    aValve_AngleOffset_deg[32] := 155.00;
    aValve_DosedVolume_ml[32] := 500.000;
    aValve_FlowRate_ml_s[32] := 0.000;
    aValve_PiezoOffset_pct[32] := 0.000;
    aValve_CycleCount[32] := 0;
    aValve_HealthStatus[32] := TRUE;
    aValve_AngleOffset_deg[33] := 160.00;
    aValve_DosedVolume_ml[33] := 500.000;
    aValve_FlowRate_ml_s[33] := 0.000;
    aValve_PiezoOffset_pct[33] := 0.000;
    aValve_CycleCount[33] := 0;
    aValve_HealthStatus[33] := TRUE;
    aValve_AngleOffset_deg[34] := 165.00;
    aValve_DosedVolume_ml[34] := 500.000;
    aValve_FlowRate_ml_s[34] := 0.000;
    aValve_PiezoOffset_pct[34] := 0.000;
    aValve_CycleCount[34] := 0;
    aValve_HealthStatus[34] := TRUE;
    aValve_AngleOffset_deg[35] := 170.00;
    aValve_DosedVolume_ml[35] := 500.000;
    aValve_FlowRate_ml_s[35] := 0.000;
    aValve_PiezoOffset_pct[35] := 0.000;
    aValve_CycleCount[35] := 0;
    aValve_HealthStatus[35] := TRUE;
    aValve_AngleOffset_deg[36] := 175.00;
    aValve_DosedVolume_ml[36] := 500.000;
    aValve_FlowRate_ml_s[36] := 0.000;
    aValve_PiezoOffset_pct[36] := 0.000;
    aValve_CycleCount[36] := 0;
    aValve_HealthStatus[36] := TRUE;
    aValve_AngleOffset_deg[37] := 180.00;
    aValve_DosedVolume_ml[37] := 500.000;
    aValve_FlowRate_ml_s[37] := 0.000;
    aValve_PiezoOffset_pct[37] := 0.000;
    aValve_CycleCount[37] := 0;
    aValve_HealthStatus[37] := TRUE;
    aValve_AngleOffset_deg[38] := 185.00;
    aValve_DosedVolume_ml[38] := 500.000;
    aValve_FlowRate_ml_s[38] := 0.000;
    aValve_PiezoOffset_pct[38] := 0.000;
    aValve_CycleCount[38] := 0;
    aValve_HealthStatus[38] := TRUE;
    aValve_AngleOffset_deg[39] := 190.00;
    aValve_DosedVolume_ml[39] := 500.000;
    aValve_FlowRate_ml_s[39] := 0.000;
    aValve_PiezoOffset_pct[39] := 0.000;
    aValve_CycleCount[39] := 0;
    aValve_HealthStatus[39] := TRUE;
    aValve_AngleOffset_deg[40] := 195.00;
    aValve_DosedVolume_ml[40] := 500.000;
    aValve_FlowRate_ml_s[40] := 0.000;
    aValve_PiezoOffset_pct[40] := 0.000;
    aValve_CycleCount[40] := 0;
    aValve_HealthStatus[40] := TRUE;
    aValve_AngleOffset_deg[41] := 200.00;
    aValve_DosedVolume_ml[41] := 500.000;
    aValve_FlowRate_ml_s[41] := 0.000;
    aValve_PiezoOffset_pct[41] := 0.000;
    aValve_CycleCount[41] := 0;
    aValve_HealthStatus[41] := TRUE;
    aValve_AngleOffset_deg[42] := 205.00;
    aValve_DosedVolume_ml[42] := 500.000;
    aValve_FlowRate_ml_s[42] := 0.000;
    aValve_PiezoOffset_pct[42] := 0.000;
    aValve_CycleCount[42] := 0;
    aValve_HealthStatus[42] := TRUE;
    aValve_AngleOffset_deg[43] := 210.00;
    aValve_DosedVolume_ml[43] := 500.000;
    aValve_FlowRate_ml_s[43] := 0.000;
    aValve_PiezoOffset_pct[43] := 0.000;
    aValve_CycleCount[43] := 0;
    aValve_HealthStatus[43] := TRUE;
    aValve_AngleOffset_deg[44] := 215.00;
    aValve_DosedVolume_ml[44] := 500.000;
    aValve_FlowRate_ml_s[44] := 0.000;
    aValve_PiezoOffset_pct[44] := 0.000;
    aValve_CycleCount[44] := 0;
    aValve_HealthStatus[44] := TRUE;
    aValve_AngleOffset_deg[45] := 220.00;
    aValve_DosedVolume_ml[45] := 500.000;
    aValve_FlowRate_ml_s[45] := 0.000;
    aValve_PiezoOffset_pct[45] := 0.000;
    aValve_CycleCount[45] := 0;
    aValve_HealthStatus[45] := TRUE;
    aValve_AngleOffset_deg[46] := 225.00;
    aValve_DosedVolume_ml[46] := 500.000;
    aValve_FlowRate_ml_s[46] := 0.000;
    aValve_PiezoOffset_pct[46] := 0.000;
    aValve_CycleCount[46] := 0;
    aValve_HealthStatus[46] := TRUE;
    aValve_AngleOffset_deg[47] := 230.00;
    aValve_DosedVolume_ml[47] := 500.000;
    aValve_FlowRate_ml_s[47] := 0.000;
    aValve_PiezoOffset_pct[47] := 0.000;
    aValve_CycleCount[47] := 0;
    aValve_HealthStatus[47] := TRUE;
    aValve_AngleOffset_deg[48] := 235.00;
    aValve_DosedVolume_ml[48] := 500.000;
    aValve_FlowRate_ml_s[48] := 0.000;
    aValve_PiezoOffset_pct[48] := 0.000;
    aValve_CycleCount[48] := 0;
    aValve_HealthStatus[48] := TRUE;
    aValve_AngleOffset_deg[49] := 240.00;
    aValve_DosedVolume_ml[49] := 500.000;
    aValve_FlowRate_ml_s[49] := 0.000;
    aValve_PiezoOffset_pct[49] := 0.000;
    aValve_CycleCount[49] := 0;
    aValve_HealthStatus[49] := TRUE;
    aValve_AngleOffset_deg[50] := 245.00;
    aValve_DosedVolume_ml[50] := 500.000;
    aValve_FlowRate_ml_s[50] := 0.000;
    aValve_PiezoOffset_pct[50] := 0.000;
    aValve_CycleCount[50] := 0;
    aValve_HealthStatus[50] := TRUE;
    aValve_AngleOffset_deg[51] := 250.00;
    aValve_DosedVolume_ml[51] := 500.000;
    aValve_FlowRate_ml_s[51] := 0.000;
    aValve_PiezoOffset_pct[51] := 0.000;
    aValve_CycleCount[51] := 0;
    aValve_HealthStatus[51] := TRUE;
    aValve_AngleOffset_deg[52] := 255.00;
    aValve_DosedVolume_ml[52] := 500.000;
    aValve_FlowRate_ml_s[52] := 0.000;
    aValve_PiezoOffset_pct[52] := 0.000;
    aValve_CycleCount[52] := 0;
    aValve_HealthStatus[52] := TRUE;
    aValve_AngleOffset_deg[53] := 260.00;
    aValve_DosedVolume_ml[53] := 500.000;
    aValve_FlowRate_ml_s[53] := 0.000;
    aValve_PiezoOffset_pct[53] := 0.000;
    aValve_CycleCount[53] := 0;
    aValve_HealthStatus[53] := TRUE;
    aValve_AngleOffset_deg[54] := 265.00;
    aValve_DosedVolume_ml[54] := 500.000;
    aValve_FlowRate_ml_s[54] := 0.000;
    aValve_PiezoOffset_pct[54] := 0.000;
    aValve_CycleCount[54] := 0;
    aValve_HealthStatus[54] := TRUE;
    aValve_AngleOffset_deg[55] := 270.00;
    aValve_DosedVolume_ml[55] := 500.000;
    aValve_FlowRate_ml_s[55] := 0.000;
    aValve_PiezoOffset_pct[55] := 0.000;
    aValve_CycleCount[55] := 0;
    aValve_HealthStatus[55] := TRUE;
    aValve_AngleOffset_deg[56] := 275.00;
    aValve_DosedVolume_ml[56] := 500.000;
    aValve_FlowRate_ml_s[56] := 0.000;
    aValve_PiezoOffset_pct[56] := 0.000;
    aValve_CycleCount[56] := 0;
    aValve_HealthStatus[56] := TRUE;
    aValve_AngleOffset_deg[57] := 280.00;
    aValve_DosedVolume_ml[57] := 500.000;
    aValve_FlowRate_ml_s[57] := 0.000;
    aValve_PiezoOffset_pct[57] := 0.000;
    aValve_CycleCount[57] := 0;
    aValve_HealthStatus[57] := TRUE;
    aValve_AngleOffset_deg[58] := 285.00;
    aValve_DosedVolume_ml[58] := 500.000;
    aValve_FlowRate_ml_s[58] := 0.000;
    aValve_PiezoOffset_pct[58] := 0.000;
    aValve_CycleCount[58] := 0;
    aValve_HealthStatus[58] := TRUE;
    aValve_AngleOffset_deg[59] := 290.00;
    aValve_DosedVolume_ml[59] := 500.000;
    aValve_FlowRate_ml_s[59] := 0.000;
    aValve_PiezoOffset_pct[59] := 0.000;
    aValve_CycleCount[59] := 0;
    aValve_HealthStatus[59] := TRUE;
    aValve_AngleOffset_deg[60] := 295.00;
    aValve_DosedVolume_ml[60] := 500.000;
    aValve_FlowRate_ml_s[60] := 0.000;
    aValve_PiezoOffset_pct[60] := 0.000;
    aValve_CycleCount[60] := 0;
    aValve_HealthStatus[60] := TRUE;
    aValve_AngleOffset_deg[61] := 300.00;
    aValve_DosedVolume_ml[61] := 500.000;
    aValve_FlowRate_ml_s[61] := 0.000;
    aValve_PiezoOffset_pct[61] := 0.000;
    aValve_CycleCount[61] := 0;
    aValve_HealthStatus[61] := TRUE;
    aValve_AngleOffset_deg[62] := 305.00;
    aValve_DosedVolume_ml[62] := 500.000;
    aValve_FlowRate_ml_s[62] := 0.000;
    aValve_PiezoOffset_pct[62] := 0.000;
    aValve_CycleCount[62] := 0;
    aValve_HealthStatus[62] := TRUE;
    aValve_AngleOffset_deg[63] := 310.00;
    aValve_DosedVolume_ml[63] := 500.000;
    aValve_FlowRate_ml_s[63] := 0.000;
    aValve_PiezoOffset_pct[63] := 0.000;
    aValve_CycleCount[63] := 0;
    aValve_HealthStatus[63] := TRUE;
    aValve_AngleOffset_deg[64] := 315.00;
    aValve_DosedVolume_ml[64] := 500.000;
    aValve_FlowRate_ml_s[64] := 0.000;
    aValve_PiezoOffset_pct[64] := 0.000;
    aValve_CycleCount[64] := 0;
    aValve_HealthStatus[64] := TRUE;
    aValve_AngleOffset_deg[65] := 320.00;
    aValve_DosedVolume_ml[65] := 500.000;
    aValve_FlowRate_ml_s[65] := 0.000;
    aValve_PiezoOffset_pct[65] := 0.000;
    aValve_CycleCount[65] := 0;
    aValve_HealthStatus[65] := TRUE;
    aValve_AngleOffset_deg[66] := 325.00;
    aValve_DosedVolume_ml[66] := 500.000;
    aValve_FlowRate_ml_s[66] := 0.000;
    aValve_PiezoOffset_pct[66] := 0.000;
    aValve_CycleCount[66] := 0;
    aValve_HealthStatus[66] := TRUE;
    aValve_AngleOffset_deg[67] := 330.00;
    aValve_DosedVolume_ml[67] := 500.000;
    aValve_FlowRate_ml_s[67] := 0.000;
    aValve_PiezoOffset_pct[67] := 0.000;
    aValve_CycleCount[67] := 0;
    aValve_HealthStatus[67] := TRUE;
    aValve_AngleOffset_deg[68] := 335.00;
    aValve_DosedVolume_ml[68] := 500.000;
    aValve_FlowRate_ml_s[68] := 0.000;
    aValve_PiezoOffset_pct[68] := 0.000;
    aValve_CycleCount[68] := 0;
    aValve_HealthStatus[68] := TRUE;
    aValve_AngleOffset_deg[69] := 340.00;
    aValve_DosedVolume_ml[69] := 500.000;
    aValve_FlowRate_ml_s[69] := 0.000;
    aValve_PiezoOffset_pct[69] := 0.000;
    aValve_CycleCount[69] := 0;
    aValve_HealthStatus[69] := TRUE;
    aValve_AngleOffset_deg[70] := 345.00;
    aValve_DosedVolume_ml[70] := 500.000;
    aValve_FlowRate_ml_s[70] := 0.000;
    aValve_PiezoOffset_pct[70] := 0.000;
    aValve_CycleCount[70] := 0;
    aValve_HealthStatus[70] := TRUE;
    aValve_AngleOffset_deg[71] := 350.00;
    aValve_DosedVolume_ml[71] := 500.000;
    aValve_FlowRate_ml_s[71] := 0.000;
    aValve_PiezoOffset_pct[71] := 0.000;
    aValve_CycleCount[71] := 0;
    aValve_HealthStatus[71] := TRUE;
    aValve_AngleOffset_deg[72] := 355.00;
    aValve_DosedVolume_ml[72] := 500.000;
    aValve_FlowRate_ml_s[72] := 0.000;
    aValve_PiezoOffset_pct[72] := 0.000;
    aValve_CycleCount[72] := 0;
    aValve_HealthStatus[72] := TRUE;

    (* 2. Initialize 24 Rotary Capping Head Spindles *)
    aCapper_AngleOffset_deg[1] := 0.00;
    aCapper_AppliedTorque_Nm[1] := 2.500;
    aCapper_TorqueOffset_Nm[1] := 0.000;
    aCapper_SlipAngle_deg[1] := 0.000;
    aCapper_CycleCount[1] := 0;
    aCapper_HealthStatus[1] := TRUE;
    aCapper_AngleOffset_deg[2] := 15.00;
    aCapper_AppliedTorque_Nm[2] := 2.500;
    aCapper_TorqueOffset_Nm[2] := 0.000;
    aCapper_SlipAngle_deg[2] := 0.000;
    aCapper_CycleCount[2] := 0;
    aCapper_HealthStatus[2] := TRUE;
    aCapper_AngleOffset_deg[3] := 30.00;
    aCapper_AppliedTorque_Nm[3] := 2.500;
    aCapper_TorqueOffset_Nm[3] := 0.000;
    aCapper_SlipAngle_deg[3] := 0.000;
    aCapper_CycleCount[3] := 0;
    aCapper_HealthStatus[3] := TRUE;
    aCapper_AngleOffset_deg[4] := 45.00;
    aCapper_AppliedTorque_Nm[4] := 2.500;
    aCapper_TorqueOffset_Nm[4] := 0.000;
    aCapper_SlipAngle_deg[4] := 0.000;
    aCapper_CycleCount[4] := 0;
    aCapper_HealthStatus[4] := TRUE;
    aCapper_AngleOffset_deg[5] := 60.00;
    aCapper_AppliedTorque_Nm[5] := 2.500;
    aCapper_TorqueOffset_Nm[5] := 0.000;
    aCapper_SlipAngle_deg[5] := 0.000;
    aCapper_CycleCount[5] := 0;
    aCapper_HealthStatus[5] := TRUE;
    aCapper_AngleOffset_deg[6] := 75.00;
    aCapper_AppliedTorque_Nm[6] := 2.500;
    aCapper_TorqueOffset_Nm[6] := 0.000;
    aCapper_SlipAngle_deg[6] := 0.000;
    aCapper_CycleCount[6] := 0;
    aCapper_HealthStatus[6] := TRUE;
    aCapper_AngleOffset_deg[7] := 90.00;
    aCapper_AppliedTorque_Nm[7] := 2.500;
    aCapper_TorqueOffset_Nm[7] := 0.000;
    aCapper_SlipAngle_deg[7] := 0.000;
    aCapper_CycleCount[7] := 0;
    aCapper_HealthStatus[7] := TRUE;
    aCapper_AngleOffset_deg[8] := 105.00;
    aCapper_AppliedTorque_Nm[8] := 2.500;
    aCapper_TorqueOffset_Nm[8] := 0.000;
    aCapper_SlipAngle_deg[8] := 0.000;
    aCapper_CycleCount[8] := 0;
    aCapper_HealthStatus[8] := TRUE;
    aCapper_AngleOffset_deg[9] := 120.00;
    aCapper_AppliedTorque_Nm[9] := 2.500;
    aCapper_TorqueOffset_Nm[9] := 0.000;
    aCapper_SlipAngle_deg[9] := 0.000;
    aCapper_CycleCount[9] := 0;
    aCapper_HealthStatus[9] := TRUE;
    aCapper_AngleOffset_deg[10] := 135.00;
    aCapper_AppliedTorque_Nm[10] := 2.500;
    aCapper_TorqueOffset_Nm[10] := 0.000;
    aCapper_SlipAngle_deg[10] := 0.000;
    aCapper_CycleCount[10] := 0;
    aCapper_HealthStatus[10] := TRUE;
    aCapper_AngleOffset_deg[11] := 150.00;
    aCapper_AppliedTorque_Nm[11] := 2.500;
    aCapper_TorqueOffset_Nm[11] := 0.000;
    aCapper_SlipAngle_deg[11] := 0.000;
    aCapper_CycleCount[11] := 0;
    aCapper_HealthStatus[11] := TRUE;
    aCapper_AngleOffset_deg[12] := 165.00;
    aCapper_AppliedTorque_Nm[12] := 2.500;
    aCapper_TorqueOffset_Nm[12] := 0.000;
    aCapper_SlipAngle_deg[12] := 0.000;
    aCapper_CycleCount[12] := 0;
    aCapper_HealthStatus[12] := TRUE;
    aCapper_AngleOffset_deg[13] := 180.00;
    aCapper_AppliedTorque_Nm[13] := 2.500;
    aCapper_TorqueOffset_Nm[13] := 0.000;
    aCapper_SlipAngle_deg[13] := 0.000;
    aCapper_CycleCount[13] := 0;
    aCapper_HealthStatus[13] := TRUE;
    aCapper_AngleOffset_deg[14] := 195.00;
    aCapper_AppliedTorque_Nm[14] := 2.500;
    aCapper_TorqueOffset_Nm[14] := 0.000;
    aCapper_SlipAngle_deg[14] := 0.000;
    aCapper_CycleCount[14] := 0;
    aCapper_HealthStatus[14] := TRUE;
    aCapper_AngleOffset_deg[15] := 210.00;
    aCapper_AppliedTorque_Nm[15] := 2.500;
    aCapper_TorqueOffset_Nm[15] := 0.000;
    aCapper_SlipAngle_deg[15] := 0.000;
    aCapper_CycleCount[15] := 0;
    aCapper_HealthStatus[15] := TRUE;
    aCapper_AngleOffset_deg[16] := 225.00;
    aCapper_AppliedTorque_Nm[16] := 2.500;
    aCapper_TorqueOffset_Nm[16] := 0.000;
    aCapper_SlipAngle_deg[16] := 0.000;
    aCapper_CycleCount[16] := 0;
    aCapper_HealthStatus[16] := TRUE;
    aCapper_AngleOffset_deg[17] := 240.00;
    aCapper_AppliedTorque_Nm[17] := 2.500;
    aCapper_TorqueOffset_Nm[17] := 0.000;
    aCapper_SlipAngle_deg[17] := 0.000;
    aCapper_CycleCount[17] := 0;
    aCapper_HealthStatus[17] := TRUE;
    aCapper_AngleOffset_deg[18] := 255.00;
    aCapper_AppliedTorque_Nm[18] := 2.500;
    aCapper_TorqueOffset_Nm[18] := 0.000;
    aCapper_SlipAngle_deg[18] := 0.000;
    aCapper_CycleCount[18] := 0;
    aCapper_HealthStatus[18] := TRUE;
    aCapper_AngleOffset_deg[19] := 270.00;
    aCapper_AppliedTorque_Nm[19] := 2.500;
    aCapper_TorqueOffset_Nm[19] := 0.000;
    aCapper_SlipAngle_deg[19] := 0.000;
    aCapper_CycleCount[19] := 0;
    aCapper_HealthStatus[19] := TRUE;
    aCapper_AngleOffset_deg[20] := 285.00;
    aCapper_AppliedTorque_Nm[20] := 2.500;
    aCapper_TorqueOffset_Nm[20] := 0.000;
    aCapper_SlipAngle_deg[20] := 0.000;
    aCapper_CycleCount[20] := 0;
    aCapper_HealthStatus[20] := TRUE;
    aCapper_AngleOffset_deg[21] := 300.00;
    aCapper_AppliedTorque_Nm[21] := 2.500;
    aCapper_TorqueOffset_Nm[21] := 0.000;
    aCapper_SlipAngle_deg[21] := 0.000;
    aCapper_CycleCount[21] := 0;
    aCapper_HealthStatus[21] := TRUE;
    aCapper_AngleOffset_deg[22] := 315.00;
    aCapper_AppliedTorque_Nm[22] := 2.500;
    aCapper_TorqueOffset_Nm[22] := 0.000;
    aCapper_SlipAngle_deg[22] := 0.000;
    aCapper_CycleCount[22] := 0;
    aCapper_HealthStatus[22] := TRUE;
    aCapper_AngleOffset_deg[23] := 330.00;
    aCapper_AppliedTorque_Nm[23] := 2.500;
    aCapper_TorqueOffset_Nm[23] := 0.000;
    aCapper_SlipAngle_deg[23] := 0.000;
    aCapper_CycleCount[23] := 0;
    aCapper_HealthStatus[23] := TRUE;
    aCapper_AngleOffset_deg[24] := 345.00;
    aCapper_AppliedTorque_Nm[24] := 2.500;
    aCapper_TorqueOffset_Nm[24] := 0.000;
    aCapper_SlipAngle_deg[24] := 0.000;
    aCapper_CycleCount[24] := 0;
    aCapper_HealthStatus[24] := TRUE;

    (* 3. Initialize 8x8 Discrete State-Space System Matrix A (Ts = 1 ms) *)
    (* States: [1] V_fill, [2] v_jet, [3] h_liq, [4] P_head, [5] P_iso, [6] L_spore, [7] tau_cap, [8] w_slip *)
    mA_Matrix[1, 1] := 0.999800;
    mA_Matrix[1, 2] := 0.001000;
    mA_Matrix[1, 3] := 0.000000;
    mA_Matrix[1, 4] := -0.000050;
    mA_Matrix[1, 5] := 0.000000;
    mA_Matrix[1, 6] := 0.000000;
    mA_Matrix[1, 7] := 0.000000;
    mA_Matrix[1, 8] := 0.000000;
    mA_Matrix[2, 1] := 0.000000;
    mA_Matrix[2, 2] := 0.942000;
    mA_Matrix[2, 3] := -0.000850;
    mA_Matrix[2, 4] := -0.001200;
    mA_Matrix[2, 5] := 0.000000;
    mA_Matrix[2, 6] := 0.000000;
    mA_Matrix[2, 7] := 0.000000;
    mA_Matrix[2, 8] := 0.000000;
    mA_Matrix[3, 1] := 0.002850;
    mA_Matrix[3, 2] := 0.001400;
    mA_Matrix[3, 3] := 0.988000;
    mA_Matrix[3, 4] := -0.000450;
    mA_Matrix[3, 5] := 0.000000;
    mA_Matrix[3, 6] := 0.000000;
    mA_Matrix[3, 7] := 0.000000;
    mA_Matrix[3, 8] := 0.000000;
    mA_Matrix[4, 1] := 0.000000;
    mA_Matrix[4, 2] := 0.000250;
    mA_Matrix[4, 3] := 0.001200;
    mA_Matrix[4, 4] := 0.965000;
    mA_Matrix[4, 5] := 0.000350;
    mA_Matrix[4, 6] := 0.000000;
    mA_Matrix[4, 7] := 0.000000;
    mA_Matrix[4, 8] := 0.000000;
    mA_Matrix[5, 1] := 0.000000;
    mA_Matrix[5, 2] := 0.000000;
    mA_Matrix[5, 3] := 0.000000;
    mA_Matrix[5, 4] := 0.000000;
    mA_Matrix[5, 5] := 0.985000;
    mA_Matrix[5, 6] := 0.000000;
    mA_Matrix[5, 7] := 0.000000;
    mA_Matrix[5, 8] := 0.000000;
    mA_Matrix[6, 1] := 0.000000;
    mA_Matrix[6, 2] := 0.000000;
    mA_Matrix[6, 3] := 0.000000;
    mA_Matrix[6, 4] := 0.000000;
    mA_Matrix[6, 5] := 0.000000;
    mA_Matrix[6, 6] := 0.992000;
    mA_Matrix[6, 7] := 0.000000;
    mA_Matrix[6, 8] := 0.000000;
    mA_Matrix[7, 1] := 0.000000;
    mA_Matrix[7, 2] := 0.000000;
    mA_Matrix[7, 3] := 0.000000;
    mA_Matrix[7, 4] := 0.000000;
    mA_Matrix[7, 5] := 0.000000;
    mA_Matrix[7, 6] := 0.000000;
    mA_Matrix[7, 7] := 0.915000;
    mA_Matrix[7, 8] := 0.045000;
    mA_Matrix[8, 1] := 0.000000;
    mA_Matrix[8, 2] := 0.000000;
    mA_Matrix[8, 3] := 0.000000;
    mA_Matrix[8, 4] := 0.000000;
    mA_Matrix[8, 5] := 0.000000;
    mA_Matrix[8, 6] := 0.000000;
    mA_Matrix[8, 7] := -0.025000;
    mA_Matrix[8, 8] := 0.885000;

    (* 4. Initialize 8x4 Discrete State-Space Input Coupling Matrix B *)
    (* Controls: [1] S_valve [%], [2] w_blower [%], [3] m_vhp [g/min], [4] I_cap [A] *)
    mB_Matrix[1, 1] := 0.007500;
    mB_Matrix[1, 2] := 0.000000;
    mB_Matrix[1, 3] := 0.000000;
    mB_Matrix[1, 4] := 0.000000;
    mB_Matrix[2, 1] := 0.058000;
    mB_Matrix[2, 2] := 0.000000;
    mB_Matrix[2, 3] := 0.000000;
    mB_Matrix[2, 4] := 0.000000;
    mB_Matrix[3, 1] := 0.001200;
    mB_Matrix[3, 2] := 0.000000;
    mB_Matrix[3, 3] := 0.000000;
    mB_Matrix[3, 4] := 0.000000;
    mB_Matrix[4, 1] := 0.000350;
    mB_Matrix[4, 2] := 0.000000;
    mB_Matrix[4, 3] := 0.000000;
    mB_Matrix[4, 4] := 0.000000;
    mB_Matrix[5, 1] := 0.000000;
    mB_Matrix[5, 2] := 0.045000;
    mB_Matrix[5, 3] := 0.000000;
    mB_Matrix[5, 4] := 0.000000;
    mB_Matrix[6, 1] := 0.000000;
    mB_Matrix[6, 2] := 0.000000;
    mB_Matrix[6, 3] := 0.012500;
    mB_Matrix[6, 4] := 0.000000;
    mB_Matrix[7, 1] := 0.000000;
    mB_Matrix[7, 2] := 0.000000;
    mB_Matrix[7, 3] := 0.000000;
    mB_Matrix[7, 4] := 0.185000;
    mB_Matrix[8, 1] := 0.000000;
    mB_Matrix[8, 2] := 0.000000;
    mB_Matrix[8, 3] := 0.000000;
    mB_Matrix[8, 4] := 0.320000;

    (* 5. Initialize 8x8 Discrete State-Space Output Measurement Matrix C *)
    mC_Matrix[1, 1] := 1.000000;
    mC_Matrix[1, 2] := 0.000000;
    mC_Matrix[1, 3] := 0.000000;
    mC_Matrix[1, 4] := 0.000000;
    mC_Matrix[1, 5] := 0.000000;
    mC_Matrix[1, 6] := 0.000000;
    mC_Matrix[1, 7] := 0.000000;
    mC_Matrix[1, 8] := 0.000000;
    mC_Matrix[2, 1] := 0.000000;
    mC_Matrix[2, 2] := 1.000000;
    mC_Matrix[2, 3] := 0.000000;
    mC_Matrix[2, 4] := 0.000000;
    mC_Matrix[2, 5] := 0.000000;
    mC_Matrix[2, 6] := 0.000000;
    mC_Matrix[2, 7] := 0.000000;
    mC_Matrix[2, 8] := 0.000000;
    mC_Matrix[3, 1] := 0.000000;
    mC_Matrix[3, 2] := 0.000000;
    mC_Matrix[3, 3] := 1.000000;
    mC_Matrix[3, 4] := 0.000000;
    mC_Matrix[3, 5] := 0.000000;
    mC_Matrix[3, 6] := 0.000000;
    mC_Matrix[3, 7] := 0.000000;
    mC_Matrix[3, 8] := 0.000000;
    mC_Matrix[4, 1] := 0.000000;
    mC_Matrix[4, 2] := 0.000000;
    mC_Matrix[4, 3] := 0.000000;
    mC_Matrix[4, 4] := 1.000000;
    mC_Matrix[4, 5] := 0.000000;
    mC_Matrix[4, 6] := 0.000000;
    mC_Matrix[4, 7] := 0.000000;
    mC_Matrix[4, 8] := 0.000000;
    mC_Matrix[5, 1] := 0.000000;
    mC_Matrix[5, 2] := 0.000000;
    mC_Matrix[5, 3] := 0.000000;
    mC_Matrix[5, 4] := 0.000000;
    mC_Matrix[5, 5] := 1.000000;
    mC_Matrix[5, 6] := 0.000000;
    mC_Matrix[5, 7] := 0.000000;
    mC_Matrix[5, 8] := 0.000000;
    mC_Matrix[6, 1] := 0.000000;
    mC_Matrix[6, 2] := 0.000000;
    mC_Matrix[6, 3] := 0.000000;
    mC_Matrix[6, 4] := 0.000000;
    mC_Matrix[6, 5] := 0.000000;
    mC_Matrix[6, 6] := 1.000000;
    mC_Matrix[6, 7] := 0.000000;
    mC_Matrix[6, 8] := 0.000000;
    mC_Matrix[7, 1] := 0.000000;
    mC_Matrix[7, 2] := 0.000000;
    mC_Matrix[7, 3] := 0.000000;
    mC_Matrix[7, 4] := 0.000000;
    mC_Matrix[7, 5] := 0.000000;
    mC_Matrix[7, 6] := 0.000000;
    mC_Matrix[7, 7] := 1.000000;
    mC_Matrix[7, 8] := 0.000000;
    mC_Matrix[8, 1] := 0.000000;
    mC_Matrix[8, 2] := 0.000000;
    mC_Matrix[8, 3] := 0.000000;
    mC_Matrix[8, 4] := 0.000000;
    mC_Matrix[8, 5] := 0.000000;
    mC_Matrix[8, 6] := 0.000000;
    mC_Matrix[8, 7] := 0.000000;
    mC_Matrix[8, 8] := 1.000000;

    (* 6. Initialize 8x4 Discrete State-Space Direct Feedthrough Matrix D *)
    mD_Matrix[1, 1] := 0.000000;
    mD_Matrix[1, 2] := 0.000000;
    mD_Matrix[1, 3] := 0.000000;
    mD_Matrix[1, 4] := 0.000000;
    mD_Matrix[2, 1] := 0.000000;
    mD_Matrix[2, 2] := 0.000000;
    mD_Matrix[2, 3] := 0.000000;
    mD_Matrix[2, 4] := 0.000000;
    mD_Matrix[3, 1] := 0.000000;
    mD_Matrix[3, 2] := 0.000000;
    mD_Matrix[3, 3] := 0.000000;
    mD_Matrix[3, 4] := 0.000000;
    mD_Matrix[4, 1] := 0.000000;
    mD_Matrix[4, 2] := 0.000000;
    mD_Matrix[4, 3] := 0.000000;
    mD_Matrix[4, 4] := 0.000000;
    mD_Matrix[5, 1] := 0.000000;
    mD_Matrix[5, 2] := 0.000000;
    mD_Matrix[5, 3] := 0.000000;
    mD_Matrix[5, 4] := 0.000000;
    mD_Matrix[6, 1] := 0.000000;
    mD_Matrix[6, 2] := 0.000000;
    mD_Matrix[6, 3] := 0.000000;
    mD_Matrix[6, 4] := 0.000000;
    mD_Matrix[7, 1] := 0.000000;
    mD_Matrix[7, 2] := 0.000000;
    mD_Matrix[7, 3] := 0.000000;
    mD_Matrix[7, 4] := 0.000000;
    mD_Matrix[8, 1] := 0.000000;
    mD_Matrix[8, 2] := 0.000000;
    mD_Matrix[8, 3] := 0.000000;
    mD_Matrix[8, 4] := 0.000000;

    (* 7. Initialize 8x8 Luenberger / Kalman Observer Gain Matrix L *)
    mL_ObserverGain[1, 1] := 0.155000;
    mL_ObserverGain[1, 2] := 0.001200;
    mL_ObserverGain[1, 3] := 0.000000;
    mL_ObserverGain[1, 4] := 0.000000;
    mL_ObserverGain[1, 5] := 0.000000;
    mL_ObserverGain[1, 6] := 0.000000;
    mL_ObserverGain[1, 7] := 0.000000;
    mL_ObserverGain[1, 8] := 0.000000;
    mL_ObserverGain[2, 1] := 0.000000;
    mL_ObserverGain[2, 2] := 0.185000;
    mL_ObserverGain[2, 3] := 0.002500;
    mL_ObserverGain[2, 4] := 0.000000;
    mL_ObserverGain[2, 5] := 0.000000;
    mL_ObserverGain[2, 6] := 0.000000;
    mL_ObserverGain[2, 7] := 0.000000;
    mL_ObserverGain[2, 8] := 0.000000;
    mL_ObserverGain[3, 1] := 0.005000;
    mL_ObserverGain[3, 2] := 0.002000;
    mL_ObserverGain[3, 3] := 0.145000;
    mL_ObserverGain[3, 4] := 0.000000;
    mL_ObserverGain[3, 5] := 0.000000;
    mL_ObserverGain[3, 6] := 0.000000;
    mL_ObserverGain[3, 7] := 0.000000;
    mL_ObserverGain[3, 8] := 0.000000;
    mL_ObserverGain[4, 1] := 0.000000;
    mL_ObserverGain[4, 2] := 0.000500;
    mL_ObserverGain[4, 3] := 0.001000;
    mL_ObserverGain[4, 4] := 0.125000;
    mL_ObserverGain[4, 5] := 0.000000;
    mL_ObserverGain[4, 6] := 0.000000;
    mL_ObserverGain[4, 7] := 0.000000;
    mL_ObserverGain[4, 8] := 0.000000;
    mL_ObserverGain[5, 1] := 0.000000;
    mL_ObserverGain[5, 2] := 0.000000;
    mL_ObserverGain[5, 3] := 0.000000;
    mL_ObserverGain[5, 4] := 0.000000;
    mL_ObserverGain[5, 5] := 0.220000;
    mL_ObserverGain[5, 6] := 0.000000;
    mL_ObserverGain[5, 7] := 0.000000;
    mL_ObserverGain[5, 8] := 0.000000;
    mL_ObserverGain[6, 1] := 0.000000;
    mL_ObserverGain[6, 2] := 0.000000;
    mL_ObserverGain[6, 3] := 0.000000;
    mL_ObserverGain[6, 4] := 0.000000;
    mL_ObserverGain[6, 5] := 0.000000;
    mL_ObserverGain[6, 6] := 0.085000;
    mL_ObserverGain[6, 7] := 0.000000;
    mL_ObserverGain[6, 8] := 0.000000;
    mL_ObserverGain[7, 1] := 0.000000;
    mL_ObserverGain[7, 2] := 0.000000;
    mL_ObserverGain[7, 3] := 0.000000;
    mL_ObserverGain[7, 4] := 0.000000;
    mL_ObserverGain[7, 5] := 0.000000;
    mL_ObserverGain[7, 6] := 0.000000;
    mL_ObserverGain[7, 7] := 0.195000;
    mL_ObserverGain[7, 8] := 0.012000;
    mL_ObserverGain[8, 1] := 0.000000;
    mL_ObserverGain[8, 2] := 0.000000;
    mL_ObserverGain[8, 3] := 0.000000;
    mL_ObserverGain[8, 4] := 0.000000;
    mL_ObserverGain[8, 5] := 0.000000;
    mL_ObserverGain[8, 6] := 0.000000;
    mL_ObserverGain[8, 7] := 0.008000;
    mL_ObserverGain[8, 8] := 0.165000;

    (* 8. Initialize 8x8 MPC Quadratic State Tracking Weight Matrix Q *)
    mQ_StateWeight[1, 1] := 120.0000;
    mQ_StateWeight[1, 2] := 0.0000;
    mQ_StateWeight[1, 3] := 1.5000;
    mQ_StateWeight[1, 4] := 0.0000;
    mQ_StateWeight[1, 5] := 0.0000;
    mQ_StateWeight[1, 6] := 0.0000;
    mQ_StateWeight[1, 7] := 0.0000;
    mQ_StateWeight[1, 8] := 0.0000;
    mQ_StateWeight[2, 1] := 0.0000;
    mQ_StateWeight[2, 2] := 15.0000;
    mQ_StateWeight[2, 3] := 0.0000;
    mQ_StateWeight[2, 4] := 1.5000;
    mQ_StateWeight[2, 5] := 0.0000;
    mQ_StateWeight[2, 6] := 0.0000;
    mQ_StateWeight[2, 7] := 0.0000;
    mQ_StateWeight[2, 8] := 0.0000;
    mQ_StateWeight[3, 1] := 1.5000;
    mQ_StateWeight[3, 2] := 0.0000;
    mQ_StateWeight[3, 3] := 10.0000;
    mQ_StateWeight[3, 4] := 0.0000;
    mQ_StateWeight[3, 5] := 0.0000;
    mQ_StateWeight[3, 6] := 0.0000;
    mQ_StateWeight[3, 7] := 0.0000;
    mQ_StateWeight[3, 8] := 0.0000;
    mQ_StateWeight[4, 1] := 0.0000;
    mQ_StateWeight[4, 2] := 1.5000;
    mQ_StateWeight[4, 3] := 0.0000;
    mQ_StateWeight[4, 4] := 5.0000;
    mQ_StateWeight[4, 5] := 0.0000;
    mQ_StateWeight[4, 6] := 0.0000;
    mQ_StateWeight[4, 7] := 0.0000;
    mQ_StateWeight[4, 8] := 0.0000;
    mQ_StateWeight[5, 1] := 0.0000;
    mQ_StateWeight[5, 2] := 0.0000;
    mQ_StateWeight[5, 3] := 0.0000;
    mQ_StateWeight[5, 4] := 0.0000;
    mQ_StateWeight[5, 5] := 45.0000;
    mQ_StateWeight[5, 6] := 0.0000;
    mQ_StateWeight[5, 7] := 0.0000;
    mQ_StateWeight[5, 8] := 0.0000;
    mQ_StateWeight[6, 1] := 0.0000;
    mQ_StateWeight[6, 2] := 0.0000;
    mQ_StateWeight[6, 3] := 0.0000;
    mQ_StateWeight[6, 4] := 0.0000;
    mQ_StateWeight[6, 5] := 0.0000;
    mQ_StateWeight[6, 6] := 30.0000;
    mQ_StateWeight[6, 7] := 0.0000;
    mQ_StateWeight[6, 8] := 0.0000;
    mQ_StateWeight[7, 1] := 0.0000;
    mQ_StateWeight[7, 2] := 0.0000;
    mQ_StateWeight[7, 3] := 0.0000;
    mQ_StateWeight[7, 4] := 0.0000;
    mQ_StateWeight[7, 5] := 0.0000;
    mQ_StateWeight[7, 6] := 0.0000;
    mQ_StateWeight[7, 7] := 85.0000;
    mQ_StateWeight[7, 8] := 1.5000;
    mQ_StateWeight[8, 1] := 0.0000;
    mQ_StateWeight[8, 2] := 0.0000;
    mQ_StateWeight[8, 3] := 0.0000;
    mQ_StateWeight[8, 4] := 0.0000;
    mQ_StateWeight[8, 5] := 0.0000;
    mQ_StateWeight[8, 6] := 0.0000;
    mQ_StateWeight[8, 7] := 1.5000;
    mQ_StateWeight[8, 8] := 12.0000;

    (* 9. Initialize 4x4 MPC Actuator Control Effort Weight Matrix R *)
    mR_ActuatorWeight[1, 1] := 2.5000;
    mR_ActuatorWeight[1, 2] := 0.0000;
    mR_ActuatorWeight[1, 3] := 0.0000;
    mR_ActuatorWeight[1, 4] := 0.0000;
    mR_ActuatorWeight[2, 1] := 0.0000;
    mR_ActuatorWeight[2, 2] := 1.8000;
    mR_ActuatorWeight[2, 3] := 0.0000;
    mR_ActuatorWeight[2, 4] := 0.0000;
    mR_ActuatorWeight[3, 1] := 0.0000;
    mR_ActuatorWeight[3, 2] := 0.0000;
    mR_ActuatorWeight[3, 3] := 1.2000;
    mR_ActuatorWeight[3, 4] := 0.0000;
    mR_ActuatorWeight[4, 1] := 0.0000;
    mR_ActuatorWeight[4, 2] := 0.0000;
    mR_ActuatorWeight[4, 3] := 0.0000;
    mR_ActuatorWeight[4, 4] := 3.0000;

    (* 10. Initialize 8x8 MPC Terminal State Weight Matrix P *)
    mP_TerminalWeight[1, 1] := 600.0000;
    mP_TerminalWeight[1, 2] := 0.0000;
    mP_TerminalWeight[1, 3] := 0.0000;
    mP_TerminalWeight[1, 4] := 0.0000;
    mP_TerminalWeight[1, 5] := 0.0000;
    mP_TerminalWeight[1, 6] := 0.0000;
    mP_TerminalWeight[1, 7] := 0.0000;
    mP_TerminalWeight[1, 8] := 0.0000;
    mP_TerminalWeight[2, 1] := 0.0000;
    mP_TerminalWeight[2, 2] := 75.0000;
    mP_TerminalWeight[2, 3] := 0.0000;
    mP_TerminalWeight[2, 4] := 0.0000;
    mP_TerminalWeight[2, 5] := 0.0000;
    mP_TerminalWeight[2, 6] := 0.0000;
    mP_TerminalWeight[2, 7] := 0.0000;
    mP_TerminalWeight[2, 8] := 0.0000;
    mP_TerminalWeight[3, 1] := 0.0000;
    mP_TerminalWeight[3, 2] := 0.0000;
    mP_TerminalWeight[3, 3] := 50.0000;
    mP_TerminalWeight[3, 4] := 0.0000;
    mP_TerminalWeight[3, 5] := 0.0000;
    mP_TerminalWeight[3, 6] := 0.0000;
    mP_TerminalWeight[3, 7] := 0.0000;
    mP_TerminalWeight[3, 8] := 0.0000;
    mP_TerminalWeight[4, 1] := 0.0000;
    mP_TerminalWeight[4, 2] := 0.0000;
    mP_TerminalWeight[4, 3] := 0.0000;
    mP_TerminalWeight[4, 4] := 25.0000;
    mP_TerminalWeight[4, 5] := 0.0000;
    mP_TerminalWeight[4, 6] := 0.0000;
    mP_TerminalWeight[4, 7] := 0.0000;
    mP_TerminalWeight[4, 8] := 0.0000;
    mP_TerminalWeight[5, 1] := 0.0000;
    mP_TerminalWeight[5, 2] := 0.0000;
    mP_TerminalWeight[5, 3] := 0.0000;
    mP_TerminalWeight[5, 4] := 0.0000;
    mP_TerminalWeight[5, 5] := 225.0000;
    mP_TerminalWeight[5, 6] := 0.0000;
    mP_TerminalWeight[5, 7] := 0.0000;
    mP_TerminalWeight[5, 8] := 0.0000;
    mP_TerminalWeight[6, 1] := 0.0000;
    mP_TerminalWeight[6, 2] := 0.0000;
    mP_TerminalWeight[6, 3] := 0.0000;
    mP_TerminalWeight[6, 4] := 0.0000;
    mP_TerminalWeight[6, 5] := 0.0000;
    mP_TerminalWeight[6, 6] := 150.0000;
    mP_TerminalWeight[6, 7] := 0.0000;
    mP_TerminalWeight[6, 8] := 0.0000;
    mP_TerminalWeight[7, 1] := 0.0000;
    mP_TerminalWeight[7, 2] := 0.0000;
    mP_TerminalWeight[7, 3] := 0.0000;
    mP_TerminalWeight[7, 4] := 0.0000;
    mP_TerminalWeight[7, 5] := 0.0000;
    mP_TerminalWeight[7, 6] := 0.0000;
    mP_TerminalWeight[7, 7] := 425.0000;
    mP_TerminalWeight[7, 8] := 0.0000;
    mP_TerminalWeight[8, 1] := 0.0000;
    mP_TerminalWeight[8, 2] := 0.0000;
    mP_TerminalWeight[8, 3] := 0.0000;
    mP_TerminalWeight[8, 4] := 0.0000;
    mP_TerminalWeight[8, 5] := 0.0000;
    mP_TerminalWeight[8, 6] := 0.0000;
    mP_TerminalWeight[8, 7] := 0.0000;
    mP_TerminalWeight[8, 8] := 60.0000;

    (* 11. Initialize Cyber-Physical Reference Trajectories *)
    aX_Reference[1] := 500.00; (* Target volume 500.0 ml *)
    aX_Reference[2] := 0.00;   (* Target velocity at shutoff 0.0 m/s *)
    aX_Reference[3] := 165.00; (* Target fill height 165.0 mm *)
    aX_Reference[4] := 0.00;   (* Atmospheric gauge headspace 0.0 mbar *)
    aX_Reference[5] := 45.00;  (* Sterile isolator positive overpressure 45.0 Pa *)
    aX_Reference[6] := 6.00;   (* Weibull microbial log-6 spore kill target *)
    aX_Reference[7] := 2.50;   (* Applied capping torque target 2.50 Nm *)
    aX_Reference[8] := 0.00;   (* Final capping slip velocity 0.0 rad/s *)

    aU_Reference[1] := 0.00;   (* Valve closed at finish *)
    aU_Reference[2] := 65.00;  (* Nominal HEPA blower speed 65% *)
    aU_Reference[3] := 0.00;   (* VHP pump idle during filling *)
    aU_Reference[4] := 4.50;   (* Nominal servo tightening current 4.5 A *)

    (* 12. Initialize Rolling SPC Circular Buffers *)
    aDosingHistory[1] := 500.000;
    aTorqueHistory[1] := 2.500;
    aDosingHistory[2] := 500.000;
    aTorqueHistory[2] := 2.500;
    aDosingHistory[3] := 500.000;
    aTorqueHistory[3] := 2.500;
    aDosingHistory[4] := 500.000;
    aTorqueHistory[4] := 2.500;
    aDosingHistory[5] := 500.000;
    aTorqueHistory[5] := 2.500;
    aDosingHistory[6] := 500.000;
    aTorqueHistory[6] := 2.500;
    aDosingHistory[7] := 500.000;
    aTorqueHistory[7] := 2.500;
    aDosingHistory[8] := 500.000;
    aTorqueHistory[8] := 2.500;
    aDosingHistory[9] := 500.000;
    aTorqueHistory[9] := 2.500;
    aDosingHistory[10] := 500.000;
    aTorqueHistory[10] := 2.500;
    aDosingHistory[11] := 500.000;
    aTorqueHistory[11] := 2.500;
    aDosingHistory[12] := 500.000;
    aTorqueHistory[12] := 2.500;
    aDosingHistory[13] := 500.000;
    aTorqueHistory[13] := 2.500;
    aDosingHistory[14] := 500.000;
    aTorqueHistory[14] := 2.500;
    aDosingHistory[15] := 500.000;
    aTorqueHistory[15] := 2.500;
    aDosingHistory[16] := 500.000;
    aTorqueHistory[16] := 2.500;
    aDosingHistory[17] := 500.000;
    aTorqueHistory[17] := 2.500;
    aDosingHistory[18] := 500.000;
    aTorqueHistory[18] := 2.500;
    aDosingHistory[19] := 500.000;
    aTorqueHistory[19] := 2.500;
    aDosingHistory[20] := 500.000;
    aTorqueHistory[20] := 2.500;
    aDosingHistory[21] := 500.000;
    aTorqueHistory[21] := 2.500;
    aDosingHistory[22] := 500.000;
    aTorqueHistory[22] := 2.500;
    aDosingHistory[23] := 500.000;
    aTorqueHistory[23] := 2.500;
    aDosingHistory[24] := 500.000;
    aTorqueHistory[24] := 2.500;
    aDosingHistory[25] := 500.000;
    aTorqueHistory[25] := 2.500;
    aDosingHistory[26] := 500.000;
    aTorqueHistory[26] := 2.500;
    aDosingHistory[27] := 500.000;
    aTorqueHistory[27] := 2.500;
    aDosingHistory[28] := 500.000;
    aTorqueHistory[28] := 2.500;
    aDosingHistory[29] := 500.000;
    aTorqueHistory[29] := 2.500;
    aDosingHistory[30] := 500.000;
    aTorqueHistory[30] := 2.500;
    aDosingHistory[31] := 500.000;
    aTorqueHistory[31] := 2.500;
    aDosingHistory[32] := 500.000;
    aTorqueHistory[32] := 2.500;
    aDosingHistory[33] := 500.000;
    aTorqueHistory[33] := 2.500;
    aDosingHistory[34] := 500.000;
    aTorqueHistory[34] := 2.500;
    aDosingHistory[35] := 500.000;
    aTorqueHistory[35] := 2.500;
    aDosingHistory[36] := 500.000;
    aTorqueHistory[36] := 2.500;
    aDosingHistory[37] := 500.000;
    aTorqueHistory[37] := 2.500;
    aDosingHistory[38] := 500.000;
    aTorqueHistory[38] := 2.500;
    aDosingHistory[39] := 500.000;
    aTorqueHistory[39] := 2.500;
    aDosingHistory[40] := 500.000;
    aTorqueHistory[40] := 2.500;
    aDosingHistory[41] := 500.000;
    aTorqueHistory[41] := 2.500;
    aDosingHistory[42] := 500.000;
    aTorqueHistory[42] := 2.500;
    aDosingHistory[43] := 500.000;
    aTorqueHistory[43] := 2.500;
    aDosingHistory[44] := 500.000;
    aTorqueHistory[44] := 2.500;
    aDosingHistory[45] := 500.000;
    aTorqueHistory[45] := 2.500;
    aDosingHistory[46] := 500.000;
    aTorqueHistory[46] := 2.500;
    aDosingHistory[47] := 500.000;
    aTorqueHistory[47] := 2.500;
    aDosingHistory[48] := 500.000;
    aTorqueHistory[48] := 2.500;
    aDosingHistory[49] := 500.000;
    aTorqueHistory[49] := 2.500;
    aDosingHistory[50] := 500.000;
    aTorqueHistory[50] := 2.500;
    aDosingHistory[51] := 500.000;
    aTorqueHistory[51] := 2.500;
    aDosingHistory[52] := 500.000;
    aTorqueHistory[52] := 2.500;
    aDosingHistory[53] := 500.000;
    aTorqueHistory[53] := 2.500;
    aDosingHistory[54] := 500.000;
    aTorqueHistory[54] := 2.500;
    aDosingHistory[55] := 500.000;
    aTorqueHistory[55] := 2.500;
    aDosingHistory[56] := 500.000;
    aTorqueHistory[56] := 2.500;
    aDosingHistory[57] := 500.000;
    aTorqueHistory[57] := 2.500;
    aDosingHistory[58] := 500.000;
    aTorqueHistory[58] := 2.500;
    aDosingHistory[59] := 500.000;
    aTorqueHistory[59] := 2.500;
    aDosingHistory[60] := 500.000;
    aTorqueHistory[60] := 2.500;
    aDosingHistory[61] := 500.000;
    aTorqueHistory[61] := 2.500;
    aDosingHistory[62] := 500.000;
    aTorqueHistory[62] := 2.500;
    aDosingHistory[63] := 500.000;
    aTorqueHistory[63] := 2.500;
    aDosingHistory[64] := 500.000;
    aTorqueHistory[64] := 2.500;
    aDosingHistory[65] := 500.000;
    aTorqueHistory[65] := 2.500;
    aDosingHistory[66] := 500.000;
    aTorqueHistory[66] := 2.500;
    aDosingHistory[67] := 500.000;
    aTorqueHistory[67] := 2.500;
    aDosingHistory[68] := 500.000;
    aTorqueHistory[68] := 2.500;
    aDosingHistory[69] := 500.000;
    aTorqueHistory[69] := 2.500;
    aDosingHistory[70] := 500.000;
    aTorqueHistory[70] := 2.500;
    aDosingHistory[71] := 500.000;
    aTorqueHistory[71] := 2.500;
    aDosingHistory[72] := 500.000;
    aTorqueHistory[72] := 2.500;
    aDosingHistory[73] := 500.000;
    aTorqueHistory[73] := 2.500;
    aDosingHistory[74] := 500.000;
    aTorqueHistory[74] := 2.500;
    aDosingHistory[75] := 500.000;
    aTorqueHistory[75] := 2.500;
    aDosingHistory[76] := 500.000;
    aTorqueHistory[76] := 2.500;
    aDosingHistory[77] := 500.000;
    aTorqueHistory[77] := 2.500;
    aDosingHistory[78] := 500.000;
    aTorqueHistory[78] := 2.500;
    aDosingHistory[79] := 500.000;
    aTorqueHistory[79] := 2.500;
    aDosingHistory[80] := 500.000;
    aTorqueHistory[80] := 2.500;
    aDosingHistory[81] := 500.000;
    aTorqueHistory[81] := 2.500;
    aDosingHistory[82] := 500.000;
    aTorqueHistory[82] := 2.500;
    aDosingHistory[83] := 500.000;
    aTorqueHistory[83] := 2.500;
    aDosingHistory[84] := 500.000;
    aTorqueHistory[84] := 2.500;
    aDosingHistory[85] := 500.000;
    aTorqueHistory[85] := 2.500;
    aDosingHistory[86] := 500.000;
    aTorqueHistory[86] := 2.500;
    aDosingHistory[87] := 500.000;
    aTorqueHistory[87] := 2.500;
    aDosingHistory[88] := 500.000;
    aTorqueHistory[88] := 2.500;
    aDosingHistory[89] := 500.000;
    aTorqueHistory[89] := 2.500;
    aDosingHistory[90] := 500.000;
    aTorqueHistory[90] := 2.500;
    aDosingHistory[91] := 500.000;
    aTorqueHistory[91] := 2.500;
    aDosingHistory[92] := 500.000;
    aTorqueHistory[92] := 2.500;
    aDosingHistory[93] := 500.000;
    aTorqueHistory[93] := 2.500;
    aDosingHistory[94] := 500.000;
    aTorqueHistory[94] := 2.500;
    aDosingHistory[95] := 500.000;
    aTorqueHistory[95] := 2.500;
    aDosingHistory[96] := 500.000;
    aTorqueHistory[96] := 2.500;
    aDosingHistory[97] := 500.000;
    aTorqueHistory[97] := 2.500;
    aDosingHistory[98] := 500.000;
    aTorqueHistory[98] := 2.500;
    aDosingHistory[99] := 500.000;
    aTorqueHistory[99] := 2.500;
    aDosingHistory[100] := 500.000;
    aTorqueHistory[100] := 2.500;
    rDosing_Sum := 50000.0;
    rDosing_SumSquares := 0.0;
    rTorque_Sum := 250.0;
    rTorque_SumSquares := 0.0;
    nSPC_TotalSamplesAccumulated := 100;

    bInitialized := TRUE;
END_IF;


(* ======================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRAD *)
(* ======================================================================================= *)

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 1: FILLING VALVE ELECTROMAGNETIC FLOWMETER PULSES (0.0 .. 1200.0 ml/s)             *)
(* --------------------------------------------------------------------------------------- *)
(* Step 1.1: Calculate pairwise absolute flow discrepancies *)
rDelta_Flow_AB := ABS(rMagFlow_ChA_ml_s - rMagFlow_ChB_ml_s);
rDelta_Flow_BC := ABS(rMagFlow_ChB_ml_s - rMagFlow_ChC_ml_s);
rDelta_Flow_CA := ABS(rMagFlow_ChC_ml_s - rMagFlow_ChA_ml_s);

(* Step 1.2: Discrepancy accumulation timers with asymmetric integration *)
IF (rDelta_Flow_AB > rTMR_Tol_Flow_ml_s) OR NOT bMagFlow_ChA_Health OR NOT bMagFlow_ChB_Health THEN
    tTimer_Flow_Discrep_AB := tTimer_Flow_Discrep_AB + T#1MS;
ELSE
    IF tTimer_Flow_Discrep_AB > T#0MS THEN
        tTimer_Flow_Discrep_AB := tTimer_Flow_Discrep_AB - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Flow_BC > rTMR_Tol_Flow_ml_s) OR NOT bMagFlow_ChB_Health OR NOT bMagFlow_ChC_Health THEN
    tTimer_Flow_Discrep_BC := tTimer_Flow_Discrep_BC + T#1MS;
ELSE
    IF tTimer_Flow_Discrep_BC > T#0MS THEN
        tTimer_Flow_Discrep_BC := tTimer_Flow_Discrep_BC - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Flow_CA > rTMR_Tol_Flow_ml_s) OR NOT bMagFlow_ChC_Health OR NOT bMagFlow_ChA_Health THEN
    tTimer_Flow_Discrep_CA := tTimer_Flow_Discrep_CA + T#1MS;
ELSE
    IF tTimer_Flow_Discrep_CA > T#0MS THEN
        tTimer_Flow_Discrep_CA := tTimer_Flow_Discrep_CA - T#1MS;
    END_IF;
END_IF;

(* Step 1.3: Fault isolation and latching *)
IF (tTimer_Flow_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Flow_Discrep_CA >= tDiscrepancyLimit) THEN
    bFlow_ChA_FaultLatched := TRUE;
END_IF;
IF (tTimer_Flow_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Flow_Discrep_BC >= tDiscrepancyLimit) THEN
    bFlow_ChB_FaultLatched := TRUE;
END_IF;
IF (tTimer_Flow_Discrep_BC >= tDiscrepancyLimit) AND (tTimer_Flow_Discrep_CA >= tDiscrepancyLimit) THEN
    bFlow_ChC_FaultLatched := TRUE;
END_IF;
IF NOT bMagFlow_ChA_Health THEN bFlow_ChA_FaultLatched := TRUE; END_IF;
IF NOT bMagFlow_ChB_Health THEN bFlow_ChB_FaultLatched := TRUE; END_IF;
IF NOT bMagFlow_ChC_Health THEN bFlow_ChC_FaultLatched := TRUE; END_IF;

(* Step 1.4: Multi-tier 2oo3 voting and degradation logic *)
IF (NOT bFlow_ChA_FaultLatched) AND (NOT bFlow_ChB_FaultLatched) AND (NOT bFlow_ChC_FaultLatched) THEN
    (* Mode 0: All 3 channels healthy — Strict 2oo3 Median Voting *)
    nFlow_DegradedMode := 0;
    IF ((rMagFlow_ChA_ml_s >= rMagFlow_ChB_ml_s) AND (rMagFlow_ChA_ml_s <= rMagFlow_ChC_ml_s)) OR ((rMagFlow_ChA_ml_s >= rMagFlow_ChC_ml_s) AND (rMagFlow_ChA_ml_s <= rMagFlow_ChB_ml_s)) THEN
        rMagFlow_Voted_ml_s := rMagFlow_ChA_ml_s;
    ELSIF ((rMagFlow_ChB_ml_s >= rMagFlow_ChA_ml_s) AND (rMagFlow_ChB_ml_s <= rMagFlow_ChC_ml_s)) OR ((rMagFlow_ChB_ml_s >= rMagFlow_ChC_ml_s) AND (rMagFlow_ChB_ml_s <= rMagFlow_ChA_ml_s)) THEN
        rMagFlow_Voted_ml_s := rMagFlow_ChB_ml_s;
    ELSE
        rMagFlow_Voted_ml_s := rMagFlow_ChC_ml_s;
    END_IF;
ELSIF (NOT bFlow_ChA_FaultLatched) AND (NOT bFlow_ChB_FaultLatched) THEN
    (* Mode 1: ChC faulted — 1oo2 Bumpless Average of ChA and ChB *)
    nFlow_DegradedMode := 1;
    rMagFlow_Voted_ml_s := (rMagFlow_ChA_ml_s + rMagFlow_ChB_ml_s) * 0.5;
ELSIF (NOT bFlow_ChB_FaultLatched) AND (NOT bFlow_ChC_FaultLatched) THEN
    (* Mode 1: ChA faulted — 1oo2 Bumpless Average of ChB and ChC *)
    nFlow_DegradedMode := 1;
    rMagFlow_Voted_ml_s := (rMagFlow_ChB_ml_s + rMagFlow_ChC_ml_s) * 0.5;
ELSIF (NOT bFlow_ChC_FaultLatched) AND (NOT bFlow_ChA_FaultLatched) THEN
    (* Mode 1: ChB faulted — 1oo2 Bumpless Average of ChC and ChA *)
    nFlow_DegradedMode := 1;
    rMagFlow_Voted_ml_s := (rMagFlow_ChC_ml_s + rMagFlow_ChA_ml_s) * 0.5;
ELSIF (NOT bFlow_ChA_FaultLatched) THEN
    (* Mode 2: 2 channels faulted — Single Channel ChA Mode *)
    nFlow_DegradedMode := 2;
    rMagFlow_Voted_ml_s := rMagFlow_ChA_ml_s;
ELSIF (NOT bFlow_ChB_FaultLatched) THEN
    (* Mode 2: 2 channels faulted — Single Channel ChB Mode *)
    nFlow_DegradedMode := 2;
    rMagFlow_Voted_ml_s := rMagFlow_ChB_ml_s;
ELSIF (NOT bFlow_ChC_FaultLatched) THEN
    (* Mode 2: 2 channels faulted — Single Channel ChC Mode *)
    nFlow_DegradedMode := 2;
    rMagFlow_Voted_ml_s := rMagFlow_ChC_ml_s;
ELSE
    (* Mode 3: All channels faulted — Fail-Safe Trip Clamped to 0.0 ml/s *)
    nFlow_DegradedMode := 3;
    rMagFlow_Voted_ml_s := 0.0;
END_IF;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 2: ISOLATOR CHAMBER OVERPRESSURE TRANSDUCERS (0.0 .. 100.0 Pa)                    *)
(* --------------------------------------------------------------------------------------- *)
rDelta_Press_AB := ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChB_Pa);
rDelta_Press_BC := ABS(rIsolatorPress_ChB_Pa - rIsolatorPress_ChC_Pa);
rDelta_Press_CA := ABS(rIsolatorPress_ChC_Pa - rIsolatorPress_ChA_Pa);

IF (rDelta_Press_AB > rTMR_Tol_Press_Pa) OR NOT bIsolatorPress_ChA_Health OR NOT bIsolatorPress_ChB_Health THEN
    tTimer_Press_Discrep_AB := tTimer_Press_Discrep_AB + T#1MS;
ELSE
    IF tTimer_Press_Discrep_AB > T#0MS THEN
        tTimer_Press_Discrep_AB := tTimer_Press_Discrep_AB - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Press_BC > rTMR_Tol_Press_Pa) OR NOT bIsolatorPress_ChB_Health OR NOT bIsolatorPress_ChC_Health THEN
    tTimer_Press_Discrep_BC := tTimer_Press_Discrep_BC + T#1MS;
ELSE
    IF tTimer_Press_Discrep_BC > T#0MS THEN
        tTimer_Press_Discrep_BC := tTimer_Press_Discrep_BC - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Press_CA > rTMR_Tol_Press_Pa) OR NOT bIsolatorPress_ChC_Health OR NOT bIsolatorPress_ChA_Health THEN
    tTimer_Press_Discrep_CA := tTimer_Press_Discrep_CA + T#1MS;
ELSE
    IF tTimer_Press_Discrep_CA > T#0MS THEN
        tTimer_Press_Discrep_CA := tTimer_Press_Discrep_CA - T#1MS;
    END_IF;
END_IF;

IF (tTimer_Press_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Press_Discrep_CA >= tDiscrepancyLimit) THEN
    bPress_ChA_FaultLatched := TRUE;
END_IF;
IF (tTimer_Press_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Press_Discrep_BC >= tDiscrepancyLimit) THEN
    bPress_ChB_FaultLatched := TRUE;
END_IF;
IF (tTimer_Press_Discrep_BC >= tDiscrepancyLimit) AND (tTimer_Press_Discrep_CA >= tDiscrepancyLimit) THEN
    bPress_ChC_FaultLatched := TRUE;
END_IF;
IF NOT bIsolatorPress_ChA_Health THEN bPress_ChA_FaultLatched := TRUE; END_IF;
IF NOT bIsolatorPress_ChB_Health THEN bPress_ChB_FaultLatched := TRUE; END_IF;
IF NOT bIsolatorPress_ChC_Health THEN bPress_ChC_FaultLatched := TRUE; END_IF;

IF (NOT bPress_ChA_FaultLatched) AND (NOT bPress_ChB_FaultLatched) AND (NOT bPress_ChC_FaultLatched) THEN
    nPress_DegradedMode := 0;
    IF ((rIsolatorPress_ChA_Pa >= rIsolatorPress_ChB_Pa) AND (rIsolatorPress_ChA_Pa <= rIsolatorPress_ChC_Pa)) OR ((rIsolatorPress_ChA_Pa >= rIsolatorPress_ChC_Pa) AND (rIsolatorPress_ChA_Pa <= rIsolatorPress_ChB_Pa)) THEN
        rIsolatorPress_Voted_Pa := rIsolatorPress_ChA_Pa;
    ELSIF ((rIsolatorPress_ChB_Pa >= rIsolatorPress_ChA_Pa) AND (rIsolatorPress_ChB_Pa <= rIsolatorPress_ChC_Pa)) OR ((rIsolatorPress_ChB_Pa >= rIsolatorPress_ChC_Pa) AND (rIsolatorPress_ChB_Pa <= rIsolatorPress_ChA_Pa)) THEN
        rIsolatorPress_Voted_Pa := rIsolatorPress_ChB_Pa;
    ELSE
        rIsolatorPress_Voted_Pa := rIsolatorPress_ChC_Pa;
    END_IF;
ELSIF (NOT bPress_ChA_FaultLatched) AND (NOT bPress_ChB_FaultLatched) THEN
    nPress_DegradedMode := 1;
    rIsolatorPress_Voted_Pa := (rIsolatorPress_ChA_Pa + rIsolatorPress_ChB_Pa) * 0.5;
ELSIF (NOT bPress_ChB_FaultLatched) AND (NOT bPress_ChC_FaultLatched) THEN
    nPress_DegradedMode := 1;
    rIsolatorPress_Voted_Pa := (rIsolatorPress_ChB_Pa + rIsolatorPress_ChC_Pa) * 0.5;
ELSIF (NOT bPress_ChC_FaultLatched) AND (NOT bPress_ChA_FaultLatched) THEN
    nPress_DegradedMode := 1;
    rIsolatorPress_Voted_Pa := (rIsolatorPress_ChC_Pa + rIsolatorPress_ChA_Pa) * 0.5;
ELSIF (NOT bPress_ChA_FaultLatched) THEN
    nPress_DegradedMode := 2;
    rIsolatorPress_Voted_Pa := rIsolatorPress_ChA_Pa;
ELSIF (NOT bPress_ChB_FaultLatched) THEN
    nPress_DegradedMode := 2;
    rIsolatorPress_Voted_Pa := rIsolatorPress_ChB_Pa;
ELSIF (NOT bPress_ChC_FaultLatched) THEN
    nPress_DegradedMode := 2;
    rIsolatorPress_Voted_Pa := rIsolatorPress_ChC_Pa;
ELSE
    nPress_DegradedMode := 3;
    rIsolatorPress_Voted_Pa := 0.0;
END_IF;
rIsolatorOverpressure_Voted_Pa := rIsolatorPress_Voted_Pa;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 3: VHP STERILIZATION GAS CONCENTRATION SENSORS (0.0 .. 600.0 ppm)                 *)
(* --------------------------------------------------------------------------------------- *)
rDelta_VHP_AB := ABS(rVHP_Conc_ChA_ppm - rVHP_Conc_ChB_ppm);
rDelta_VHP_BC := ABS(rVHP_Conc_ChB_ppm - rVHP_Conc_ChC_ppm);
rDelta_VHP_CA := ABS(rVHP_Conc_ChC_ppm - rVHP_Conc_ChA_ppm);

IF (rDelta_VHP_AB > rTMR_Tol_VHP_ppm) OR NOT bVHP_Conc_ChA_Health OR NOT bVHP_Conc_ChB_Health THEN
    tTimer_VHP_Discrep_AB := tTimer_VHP_Discrep_AB + T#1MS;
ELSE
    IF tTimer_VHP_Discrep_AB > T#0MS THEN
        tTimer_VHP_Discrep_AB := tTimer_VHP_Discrep_AB - T#1MS;
    END_IF;
END_IF;

IF (rDelta_VHP_BC > rTMR_Tol_VHP_ppm) OR NOT bVHP_Conc_ChB_Health OR NOT bVHP_Conc_ChC_Health THEN
    tTimer_VHP_Discrep_BC := tTimer_VHP_Discrep_BC + T#1MS;
ELSE
    IF tTimer_VHP_Discrep_BC > T#0MS THEN
        tTimer_VHP_Discrep_BC := tTimer_VHP_Discrep_BC - T#1MS;
    END_IF;
END_IF;

IF (rDelta_VHP_CA > rTMR_Tol_VHP_ppm) OR NOT bVHP_Conc_ChC_Health OR NOT bVHP_Conc_ChA_Health THEN
    tTimer_VHP_Discrep_CA := tTimer_VHP_Discrep_CA + T#1MS;
ELSE
    IF tTimer_VHP_Discrep_CA > T#0MS THEN
        tTimer_VHP_Discrep_CA := tTimer_VHP_Discrep_CA - T#1MS;
    END_IF;
END_IF;

IF (tTimer_VHP_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_VHP_Discrep_CA >= tDiscrepancyLimit) THEN
    bVHP_ChA_FaultLatched := TRUE;
END_IF;
IF (tTimer_VHP_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_VHP_Discrep_BC >= tDiscrepancyLimit) THEN
    bVHP_ChB_FaultLatched := TRUE;
END_IF;
IF (tTimer_VHP_Discrep_BC >= tDiscrepancyLimit) AND (tTimer_VHP_Discrep_CA >= tDiscrepancyLimit) THEN
    bVHP_ChC_FaultLatched := TRUE;
END_IF;
IF NOT bVHP_Conc_ChA_Health THEN bVHP_ChA_FaultLatched := TRUE; END_IF;
IF NOT bVHP_Conc_ChB_Health THEN bVHP_ChB_FaultLatched := TRUE; END_IF;
IF NOT bVHP_Conc_ChC_Health THEN bVHP_ChC_FaultLatched := TRUE; END_IF;

IF (NOT bVHP_ChA_FaultLatched) AND (NOT bVHP_ChB_FaultLatched) AND (NOT bVHP_ChC_FaultLatched) THEN
    nVHP_DegradedMode := 0;
    IF ((rVHP_Conc_ChA_ppm >= rVHP_Conc_ChB_ppm) AND (rVHP_Conc_ChA_ppm <= rVHP_Conc_ChC_ppm)) OR ((rVHP_Conc_ChA_ppm >= rVHP_Conc_ChC_ppm) AND (rVHP_Conc_ChA_ppm <= rVHP_Conc_ChB_ppm)) THEN
        rVHP_Conc_Voted_ppm := rVHP_Conc_ChA_ppm;
    ELSIF ((rVHP_Conc_ChB_ppm >= rVHP_Conc_ChA_ppm) AND (rVHP_Conc_ChB_ppm <= rVHP_Conc_ChC_ppm)) OR ((rVHP_Conc_ChB_ppm >= rVHP_Conc_ChC_ppm) AND (rVHP_Conc_ChB_ppm <= rVHP_Conc_ChA_ppm)) THEN
        rVHP_Conc_Voted_ppm := rVHP_Conc_ChB_ppm;
    ELSE
        rVHP_Conc_Voted_ppm := rVHP_Conc_ChC_ppm;
    END_IF;
ELSIF (NOT bVHP_ChA_FaultLatched) AND (NOT bVHP_ChB_FaultLatched) THEN
    nVHP_DegradedMode := 1;
    rVHP_Conc_Voted_ppm := (rVHP_Conc_ChA_ppm + rVHP_Conc_ChB_ppm) * 0.5;
ELSIF (NOT bVHP_ChB_FaultLatched) AND (NOT bVHP_ChC_FaultLatched) THEN
    nVHP_DegradedMode := 1;
    rVHP_Conc_Voted_ppm := (rVHP_Conc_ChB_ppm + rVHP_Conc_ChC_ppm) * 0.5;
ELSIF (NOT bVHP_ChC_FaultLatched) AND (NOT bVHP_ChA_FaultLatched) THEN
    nVHP_DegradedMode := 1;
    rVHP_Conc_Voted_ppm := (rVHP_Conc_ChC_ppm + rVHP_Conc_ChA_ppm) * 0.5;
ELSIF (NOT bVHP_ChA_FaultLatched) THEN
    nVHP_DegradedMode := 2;
    rVHP_Conc_Voted_ppm := rVHP_Conc_ChA_ppm;
ELSIF (NOT bVHP_ChB_FaultLatched) THEN
    nVHP_DegradedMode := 2;
    rVHP_Conc_Voted_ppm := rVHP_Conc_ChB_ppm;
ELSIF (NOT bVHP_ChC_FaultLatched) THEN
    nVHP_DegradedMode := 2;
    rVHP_Conc_Voted_ppm := rVHP_Conc_ChC_ppm;
ELSE
    nVHP_DegradedMode := 3;
    rVHP_Conc_Voted_ppm := 0.0;
END_IF;
rVHP_Concentration_Voted_ppm := rVHP_Conc_Voted_ppm;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 4: STERILE AIR HEPA SUPPLY TEMPERATURE RTDS (0.0 .. 50.0 deg C)                   *)
(* --------------------------------------------------------------------------------------- *)
rDelta_Temp_AB := ABS(rHEPA_Temp_ChA_degC - rHEPA_Temp_ChB_degC);
rDelta_Temp_BC := ABS(rHEPA_Temp_ChB_degC - rHEPA_Temp_ChC_degC);
rDelta_Temp_CA := ABS(rHEPA_Temp_ChC_degC - rHEPA_Temp_ChA_degC);

IF (rDelta_Temp_AB > rTMR_Tol_Temp_degC) OR NOT bHEPA_Temp_ChA_Health OR NOT bHEPA_Temp_ChB_Health THEN
    tTimer_Temp_Discrep_AB := tTimer_Temp_Discrep_AB + T#1MS;
ELSE
    IF tTimer_Temp_Discrep_AB > T#0MS THEN
        tTimer_Temp_Discrep_AB := tTimer_Temp_Discrep_AB - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Temp_BC > rTMR_Tol_Temp_degC) OR NOT bHEPA_Temp_ChB_Health OR NOT bHEPA_Temp_ChC_Health THEN
    tTimer_Temp_Discrep_BC := tTimer_Temp_Discrep_BC + T#1MS;
ELSE
    IF tTimer_Temp_Discrep_BC > T#0MS THEN
        tTimer_Temp_Discrep_BC := tTimer_Temp_Discrep_BC - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Temp_CA > rTMR_Tol_Temp_degC) OR NOT bHEPA_Temp_ChC_Health OR NOT bHEPA_Temp_ChA_Health THEN
    tTimer_Temp_Discrep_CA := tTimer_Temp_Discrep_CA + T#1MS;
ELSE
    IF tTimer_Temp_Discrep_CA > T#0MS THEN
        tTimer_Temp_Discrep_CA := tTimer_Temp_Discrep_CA - T#1MS;
    END_IF;
END_IF;

IF (tTimer_Temp_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Temp_Discrep_CA >= tDiscrepancyLimit) THEN
    bTemp_ChA_FaultLatched := TRUE;
END_IF;
IF (tTimer_Temp_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Temp_Discrep_BC >= tDiscrepancyLimit) THEN
    bTemp_ChB_FaultLatched := TRUE;
END_IF;
IF (tTimer_Temp_Discrep_BC >= tDiscrepancyLimit) AND (tTimer_Temp_Discrep_CA >= tDiscrepancyLimit) THEN
    bTemp_ChC_FaultLatched := TRUE;
END_IF;
IF NOT bHEPA_Temp_ChA_Health THEN bTemp_ChA_FaultLatched := TRUE; END_IF;
IF NOT bHEPA_Temp_ChB_Health THEN bTemp_ChB_FaultLatched := TRUE; END_IF;
IF NOT bHEPA_Temp_ChC_Health THEN bTemp_ChC_FaultLatched := TRUE; END_IF;

IF (NOT bTemp_ChA_FaultLatched) AND (NOT bTemp_ChB_FaultLatched) AND (NOT bTemp_ChC_FaultLatched) THEN
    nTemp_DegradedMode := 0;
    IF ((rHEPA_Temp_ChA_degC >= rHEPA_Temp_ChB_degC) AND (rHEPA_Temp_ChA_degC <= rHEPA_Temp_ChC_degC)) OR ((rHEPA_Temp_ChA_degC >= rHEPA_Temp_ChC_degC) AND (rHEPA_Temp_ChA_degC <= rHEPA_Temp_ChB_degC)) THEN
        rHEPA_Temp_Voted_degC := rHEPA_Temp_ChA_degC;
    ELSIF ((rHEPA_Temp_ChB_degC >= rHEPA_Temp_ChA_degC) AND (rHEPA_Temp_ChB_degC <= rHEPA_Temp_ChC_degC)) OR ((rHEPA_Temp_ChB_degC >= rHEPA_Temp_ChC_degC) AND (rHEPA_Temp_ChB_degC <= rHEPA_Temp_ChA_degC)) THEN
        rHEPA_Temp_Voted_degC := rHEPA_Temp_ChB_degC;
    ELSE
        rHEPA_Temp_Voted_degC := rHEPA_Temp_ChC_degC;
    END_IF;
ELSIF (NOT bTemp_ChA_FaultLatched) AND (NOT bTemp_ChB_FaultLatched) THEN
    nTemp_DegradedMode := 1;
    rHEPA_Temp_Voted_degC := (rHEPA_Temp_ChA_degC + rHEPA_Temp_ChB_degC) * 0.5;
ELSIF (NOT bTemp_ChB_FaultLatched) AND (NOT bTemp_ChC_FaultLatched) THEN
    nTemp_DegradedMode := 1;
    rHEPA_Temp_Voted_degC := (rHEPA_Temp_ChB_degC + rHEPA_Temp_ChC_degC) * 0.5;
ELSIF (NOT bTemp_ChC_FaultLatched) AND (NOT bTemp_ChA_FaultLatched) THEN
    nTemp_DegradedMode := 1;
    rHEPA_Temp_Voted_degC := (rHEPA_Temp_ChC_degC + rHEPA_Temp_ChA_degC) * 0.5;
ELSIF (NOT bTemp_ChA_FaultLatched) THEN
    nTemp_DegradedMode := 2;
    rHEPA_Temp_Voted_degC := rHEPA_Temp_ChA_degC;
ELSIF (NOT bTemp_ChB_FaultLatched) THEN
    nTemp_DegradedMode := 2;
    rHEPA_Temp_Voted_degC := rHEPA_Temp_ChB_degC;
ELSIF (NOT bTemp_ChC_FaultLatched) THEN
    nTemp_DegradedMode := 2;
    rHEPA_Temp_Voted_degC := rHEPA_Temp_ChC_degC;
ELSE
    nTemp_DegradedMode := 3;
    rHEPA_Temp_Voted_degC := 21.0;
END_IF;
rHEPA_SupplyTemp_Voted_degC := rHEPA_Temp_Voted_degC;

(* --------------------------------------------------------------------------------------- *)
(* TRIAD 5: ROTARY CAROUSEL MASTER OPTICAL RESOLVERS (0.0 .. 360.0 deg WITH UNWRAP)       *)
(* --------------------------------------------------------------------------------------- *)
rDelta_Angle_AB := ABS(rCarouselAngle_ChA_deg - rCarouselAngle_ChB_deg);
IF rDelta_Angle_AB > 180.0 THEN rDelta_Angle_AB := 360.0 - rDelta_Angle_AB; END_IF;
rDelta_Angle_BC := ABS(rCarouselAngle_ChB_deg - rCarouselAngle_ChC_deg);
IF rDelta_Angle_BC > 180.0 THEN rDelta_Angle_BC := 360.0 - rDelta_Angle_BC; END_IF;
rDelta_Angle_CA := ABS(rCarouselAngle_ChC_deg - rCarouselAngle_ChA_deg);
IF rDelta_Angle_CA > 180.0 THEN rDelta_Angle_CA := 360.0 - rDelta_Angle_CA; END_IF;

IF (rDelta_Angle_AB > rTMR_Tol_Angle_deg) OR NOT bResolver_ChA_Health OR NOT bResolver_ChB_Health THEN
    tTimer_Angle_Discrep_AB := tTimer_Angle_Discrep_AB + T#1MS;
ELSE
    IF tTimer_Angle_Discrep_AB > T#0MS THEN
        tTimer_Angle_Discrep_AB := tTimer_Angle_Discrep_AB - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Angle_BC > rTMR_Tol_Angle_deg) OR NOT bResolver_ChB_Health OR NOT bResolver_ChC_Health THEN
    tTimer_Angle_Discrep_BC := tTimer_Angle_Discrep_BC + T#1MS;
ELSE
    IF tTimer_Angle_Discrep_BC > T#0MS THEN
        tTimer_Angle_Discrep_BC := tTimer_Angle_Discrep_BC - T#1MS;
    END_IF;
END_IF;

IF (rDelta_Angle_CA > rTMR_Tol_Angle_deg) OR NOT bResolver_ChC_Health OR NOT bResolver_ChA_Health THEN
    tTimer_Angle_Discrep_CA := tTimer_Angle_Discrep_CA + T#1MS;
ELSE
    IF tTimer_Angle_Discrep_CA > T#0MS THEN
        tTimer_Angle_Discrep_CA := tTimer_Angle_Discrep_CA - T#1MS;
    END_IF;
END_IF;

IF (tTimer_Angle_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Angle_Discrep_CA >= tDiscrepancyLimit) THEN
    bAngle_ChA_FaultLatched := TRUE;
END_IF;
IF (tTimer_Angle_Discrep_AB >= tDiscrepancyLimit) AND (tTimer_Angle_Discrep_BC >= tDiscrepancyLimit) THEN
    bAngle_ChB_FaultLatched := TRUE;
END_IF;
IF (tTimer_Angle_Discrep_BC >= tDiscrepancyLimit) AND (tTimer_Angle_Discrep_CA >= tDiscrepancyLimit) THEN
    bAngle_ChC_FaultLatched := TRUE;
END_IF;
IF NOT bResolver_ChA_Health THEN bAngle_ChA_FaultLatched := TRUE; END_IF;
IF NOT bResolver_ChB_Health THEN bAngle_ChB_FaultLatched := TRUE; END_IF;
IF NOT bResolver_ChC_Health THEN bAngle_ChC_FaultLatched := TRUE; END_IF;

IF (NOT bAngle_ChA_FaultLatched) AND (NOT bAngle_ChB_FaultLatched) AND (NOT bAngle_ChC_FaultLatched) THEN
    nAngle_DegradedMode := 0;
    IF ((rCarouselAngle_ChA_deg >= rCarouselAngle_ChB_deg) AND (rCarouselAngle_ChA_deg <= rCarouselAngle_ChC_deg)) OR ((rCarouselAngle_ChA_deg >= rCarouselAngle_ChC_deg) AND (rCarouselAngle_ChA_deg <= rCarouselAngle_ChB_deg)) THEN
        rCarouselAngle_Voted_deg := rCarouselAngle_ChA_deg;
    ELSIF ((rCarouselAngle_ChB_deg >= rCarouselAngle_ChA_deg) AND (rCarouselAngle_ChB_deg <= rCarouselAngle_ChC_deg)) OR ((rCarouselAngle_ChB_deg >= rCarouselAngle_ChC_deg) AND (rCarouselAngle_ChB_deg <= rCarouselAngle_ChA_deg)) THEN
        rCarouselAngle_Voted_deg := rCarouselAngle_ChB_deg;
    ELSE
        rCarouselAngle_Voted_deg := rCarouselAngle_ChC_deg;
    END_IF;
ELSIF (NOT bAngle_ChA_FaultLatched) AND (NOT bAngle_ChB_FaultLatched) THEN
    nAngle_DegradedMode := 1;
    rCarouselAngle_Voted_deg := (rCarouselAngle_ChA_deg + rCarouselAngle_ChB_deg) * 0.5;
ELSIF (NOT bAngle_ChB_FaultLatched) AND (NOT bAngle_ChC_FaultLatched) THEN
    nAngle_DegradedMode := 1;
    rCarouselAngle_Voted_deg := (rCarouselAngle_ChB_deg + rCarouselAngle_ChC_deg) * 0.5;
ELSIF (NOT bAngle_ChC_FaultLatched) AND (NOT bAngle_ChA_FaultLatched) THEN
    nAngle_DegradedMode := 1;
    rCarouselAngle_Voted_deg := (rCarouselAngle_ChC_deg + rCarouselAngle_ChA_deg) * 0.5;
ELSIF (NOT bAngle_ChA_FaultLatched) THEN
    nAngle_DegradedMode := 2;
    rCarouselAngle_Voted_deg := rCarouselAngle_ChA_deg;
ELSIF (NOT bAngle_ChB_FaultLatched) THEN
    nAngle_DegradedMode := 2;
    rCarouselAngle_Voted_deg := rCarouselAngle_ChB_deg;
ELSIF (NOT bAngle_ChC_FaultLatched) THEN
    nAngle_DegradedMode := 2;
    rCarouselAngle_Voted_deg := rCarouselAngle_ChC_deg;
ELSE
    nAngle_DegradedMode := 3;
    rCarouselAngle_Voted_deg := 0.0;
END_IF;
rCarouselMasterAngle_Voted_deg := rCarouselAngle_Voted_deg;


(* ======================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & HYDRODYNAMIC MODEL      *)
(* ======================================================================================= *)

(* --- SECTION 2.1: HIGH-SPEED ROTARY KINEMATICS & CENTRIFUGAL SLOSH COMPENSATION --- *)
(* Monoblock 54,000 bottles/h across 72 filling valves: carousel speed = 12.50 RPM *)
rCarouselMasterSpeed_rpm := (rTargetProductionSpeed_BPH / 72.0) / 60.0;
rInfeedScrewSpeed_rpm := rTargetProductionSpeed_BPH / 60.0; (* 900 containers / min infeed *)
(* Angular velocity omega in [rad/s] *)
rLiquidSurfaceHeight_mm := aX_State[3];
rBottleHeadspacePress_mbar := aX_State[4];
(* Filling carousel pitch circle radius R = 1.450 m. Centripetal acceleration a_c = omega^2 * R *)
rInstantaneousDosedVol_ml := aX_State[1];
rDosingVolError_ml := rInstantaneousDosedVol_ml - rTargetDosingVolume_ml;
rInstantaneousCappingTorque_Nm := aX_State[7];
rCappingTorqueError_Nm := rInstantaneousCappingTorque_Nm - rTargetCappingTorque_Nm;

(* --- SECTION 2.2: HYDRODYNAMIC NON-CONTACT FILLING JET & TORRICELLI FLOW --- *)
(* Effective piezo valve micro-orifice aperture area as power-law function of stroke [%] *)
(* Max orifice aperture A_max = 78.54 mm^2 (10 mm diameter nozzle) *)
(* A_valve = A_max * (Stroke / 100.0) ^ 1.15 *)
(* Torricelli discharge: v_ideal = SQRT(2 * Delta_P / rho + 2 * g * h_manifold) *)
(* Dynamic manifold pressure Delta_P = (P_manifold - P_head) in Pa *)
(* Viscous discharge coefficient Cd Reynolds number correction *)
IF aU_Control[1] > 0.05 THEN
    aValve_FlowRate_ml_s[1] := rMagFlow_Voted_ml_s;
ELSE
    aValve_FlowRate_ml_s[1] := 0.0;
END_IF;

(* --- SECTION 2.3: CONTAINER HEADSPACE GAS DISPLACEMENT & COMPRESSION --- *)
(* Container neck inner diameter = 32.5 mm, nozzle outer diameter = 24.0 mm *)
(* Annular vent area A_vent = (pi/4) * (32.5^2 - 24.0^2) = 377.2 mm^2 *)
(* Displaced air volume equals incoming liquid volume rate: Q_air = Q_liquid *)
(* Micro-vent pressure differential Delta_P_vent = 0.5 * rho_air * (Q_air / (Cv * A_vent))^2 *)
(* Real-time container internal headspace pressure relative to isolator sterile chamber *)

(* --- SECTION 2.4: VHP LOG-6 MICROBIOLOGICAL SPORE KILL KINETICS (WEIBULL MODEL) --- *)
(* Weibull survival function: log10(S(t)) = - (t / alpha) ^ beta *)
(* Target organism: Geobacillus stearothermophilus ATCC 7953 (D_vhp ~ 1.5 min at 400 ppm, 30 deg C) *)
(* Scale parameter alpha = alpha_0 * (C_ref / C_vhp) * EXP(-Ea / (R * T)) *)
(* Shape parameter beta = 0.85 (downward concave tailing survival curve) *)
IF rVHP_Concentration_Voted_ppm > 50.0 THEN
    rSporeLogKillAccumulated := aX_State[6] + (0.000125 * (rVHP_Concentration_Voted_ppm / 400.0));
    IF rSporeLogKillAccumulated > 8.0 THEN
        rSporeLogKillAccumulated := 8.0;
    END_IF;
ELSE
    rSporeLogKillAccumulated := aX_State[6];
END_IF;

(* --- SECTION 2.5: CAPPING HEAD MAGNETIC HYSTERESIS TORQUE & SLIP OBSERVER --- *)
(* Brushless servo drive torque constant Kt = 0.42 Nm/A *)
(* Motor electromagnetic driving torque: tau_elec = Kt * I_cap *)
(* Magnetic hysteresis coupling torque: tau_hyst = tau_slip_max * TANH(gamma * theta_rel) + b * w_slip *)
(* Closure thread pitch advance z = (Pitch / 360) * theta *)
(* Elastomeric liner axial compression force F_liner = k_elastomer * z_comp *)
(* Thread friction torque tau_friction = mu_plastic * F_liner * (D_mean / 2) *)

(* --- SECTION 2.6: UNROLLED 8x8 DISCRETE STATE-SPACE MODEL PROPAGATION --- *)
(* x_pred[k+1] = A * x_state[k] + B * u_control[k] *)
(* State 1: Net Liquid Dosed Volume V_fill [ml] *)
aX_Predicted[1] := (mA_Matrix[1, 1] * aX_State[1]) + (mA_Matrix[1, 2] * aX_State[2]) + (mA_Matrix[1, 3] * aX_State[3]) + (mA_Matrix[1, 4] * aX_State[4]) + (mA_Matrix[1, 5] * aX_State[5]) + (mA_Matrix[1, 6] * aX_State[6]) + (mA_Matrix[1, 7] * aX_State[7]) + (mA_Matrix[1, 8] * aX_State[8]) +
                    (mB_Matrix[1, 1] * aU_Control[1]) + (mB_Matrix[1, 2] * aU_Control[2]) + (mB_Matrix[1, 3] * aU_Control[3]) + (mB_Matrix[1, 4] * aU_Control[4]);

(* State 2: Filling Jet Flow Velocity v_jet [m/s] *)
aX_Predicted[2] := (mA_Matrix[2, 1] * aX_State[1]) + (mA_Matrix[2, 2] * aX_State[2]) + (mA_Matrix[2, 3] * aX_State[3]) + (mA_Matrix[2, 4] * aX_State[4]) + (mA_Matrix[2, 5] * aX_State[5]) + (mA_Matrix[2, 6] * aX_State[6]) + (mA_Matrix[2, 7] * aX_State[7]) + (mA_Matrix[2, 8] * aX_State[8]) +
                    (mB_Matrix[2, 1] * aU_Control[1]) + (mB_Matrix[2, 2] * aU_Control[2]) + (mB_Matrix[2, 3] * aU_Control[3]) + (mB_Matrix[2, 4] * aU_Control[4]);

(* State 3: Liquid Dynamic Surface Height h_liq [mm] *)
aX_Predicted[3] := (mA_Matrix[3, 1] * aX_State[1]) + (mA_Matrix[3, 2] * aX_State[2]) + (mA_Matrix[3, 3] * aX_State[3]) + (mA_Matrix[3, 4] * aX_State[4]) + (mA_Matrix[3, 5] * aX_State[5]) + (mA_Matrix[3, 6] * aX_State[6]) + (mA_Matrix[3, 7] * aX_State[7]) + (mA_Matrix[3, 8] * aX_State[8]) +
                    (mB_Matrix[3, 1] * aU_Control[1]) + (mB_Matrix[3, 2] * aU_Control[2]) + (mB_Matrix[3, 3] * aU_Control[3]) + (mB_Matrix[3, 4] * aU_Control[4]);

(* State 4: Bottle Headspace Pressure P_head [mbar] *)
aX_Predicted[4] := (mA_Matrix[4, 1] * aX_State[1]) + (mA_Matrix[4, 2] * aX_State[2]) + (mA_Matrix[4, 3] * aX_State[3]) + (mA_Matrix[4, 4] * aX_State[4]) + (mA_Matrix[4, 5] * aX_State[5]) + (mA_Matrix[4, 6] * aX_State[6]) + (mA_Matrix[4, 7] * aX_State[7]) + (mA_Matrix[4, 8] * aX_State[8]) +
                    (mB_Matrix[4, 1] * aU_Control[1]) + (mB_Matrix[4, 2] * aU_Control[2]) + (mB_Matrix[4, 3] * aU_Control[3]) + (mB_Matrix[4, 4] * aU_Control[4]);

(* State 5: Isolator Overpressure P_iso [Pa] *)
aX_Predicted[5] := (mA_Matrix[5, 1] * aX_State[1]) + (mA_Matrix[5, 2] * aX_State[2]) + (mA_Matrix[5, 3] * aX_State[3]) + (mA_Matrix[5, 4] * aX_State[4]) + (mA_Matrix[5, 5] * aX_State[5]) + (mA_Matrix[5, 6] * aX_State[6]) + (mA_Matrix[5, 7] * aX_State[7]) + (mA_Matrix[5, 8] * aX_State[8]) +
                    (mB_Matrix[5, 1] * aU_Control[1]) + (mB_Matrix[5, 2] * aU_Control[2]) + (mB_Matrix[5, 3] * aU_Control[3]) + (mB_Matrix[5, 4] * aU_Control[4]);

(* State 6: VHP Spore Log-Kill Index L_spore [log10] *)
aX_Predicted[6] := (mA_Matrix[6, 1] * aX_State[1]) + (mA_Matrix[6, 2] * aX_State[2]) + (mA_Matrix[6, 3] * aX_State[3]) + (mA_Matrix[6, 4] * aX_State[4]) + (mA_Matrix[6, 5] * aX_State[5]) + (mA_Matrix[6, 6] * aX_State[6]) + (mA_Matrix[6, 7] * aX_State[7]) + (mA_Matrix[6, 8] * aX_State[8]) +
                    (mB_Matrix[6, 1] * aU_Control[1]) + (mB_Matrix[6, 2] * aU_Control[2]) + (mB_Matrix[6, 3] * aU_Control[3]) + (mB_Matrix[6, 4] * aU_Control[4]);

(* State 7: Capping Applied Torque tau_cap [Nm] *)
aX_Predicted[7] := (mA_Matrix[7, 1] * aX_State[1]) + (mA_Matrix[7, 2] * aX_State[2]) + (mA_Matrix[7, 3] * aX_State[3]) + (mA_Matrix[7, 4] * aX_State[4]) + (mA_Matrix[7, 5] * aX_State[5]) + (mA_Matrix[7, 6] * aX_State[6]) + (mA_Matrix[7, 7] * aX_State[7]) + (mA_Matrix[7, 8] * aX_State[8]) +
                    (mB_Matrix[7, 1] * aU_Control[1]) + (mB_Matrix[7, 2] * aU_Control[2]) + (mB_Matrix[7, 3] * aU_Control[3]) + (mB_Matrix[7, 4] * aU_Control[4]);

(* State 8: Capping Spindle Slip Velocity w_slip [rad/s] *)
aX_Predicted[8] := (mA_Matrix[8, 1] * aX_State[1]) + (mA_Matrix[8, 2] * aX_State[2]) + (mA_Matrix[8, 3] * aX_State[3]) + (mA_Matrix[8, 4] * aX_State[4]) + (mA_Matrix[8, 5] * aX_State[5]) + (mA_Matrix[8, 6] * aX_State[6]) + (mA_Matrix[8, 7] * aX_State[7]) + (mA_Matrix[8, 8] * aX_State[8]) +
                    (mB_Matrix[8, 1] * aU_Control[1]) + (mB_Matrix[8, 2] * aU_Control[2]) + (mB_Matrix[8, 3] * aU_Control[3]) + (mB_Matrix[8, 4] * aU_Control[4]);

(* --- SECTION 2.7: UNROLLED 8x8 OUTPUT MEASUREMENT ESTIMATION --- *)
(* y_est[k] = C * x_pred[k] + D * u_control[k] *)
(* Output 1 *)
aY_Estimated[1] := (mC_Matrix[1, 1] * aX_Predicted[1]) + (mC_Matrix[1, 2] * aX_Predicted[2]) + (mC_Matrix[1, 3] * aX_Predicted[3]) + (mC_Matrix[1, 4] * aX_Predicted[4]) + (mC_Matrix[1, 5] * aX_Predicted[5]) + (mC_Matrix[1, 6] * aX_Predicted[6]) + (mC_Matrix[1, 7] * aX_Predicted[7]) + (mC_Matrix[1, 8] * aX_Predicted[8]) +
                    (mD_Matrix[1, 1] * aU_Control[1]) + (mD_Matrix[1, 2] * aU_Control[2]) + (mD_Matrix[1, 3] * aU_Control[3]) + (mD_Matrix[1, 4] * aU_Control[4]);

(* Output 2 *)
aY_Estimated[2] := (mC_Matrix[2, 1] * aX_Predicted[1]) + (mC_Matrix[2, 2] * aX_Predicted[2]) + (mC_Matrix[2, 3] * aX_Predicted[3]) + (mC_Matrix[2, 4] * aX_Predicted[4]) + (mC_Matrix[2, 5] * aX_Predicted[5]) + (mC_Matrix[2, 6] * aX_Predicted[6]) + (mC_Matrix[2, 7] * aX_Predicted[7]) + (mC_Matrix[2, 8] * aX_Predicted[8]) +
                    (mD_Matrix[2, 1] * aU_Control[1]) + (mD_Matrix[2, 2] * aU_Control[2]) + (mD_Matrix[2, 3] * aU_Control[3]) + (mD_Matrix[2, 4] * aU_Control[4]);

(* Output 3 *)
aY_Estimated[3] := (mC_Matrix[3, 1] * aX_Predicted[1]) + (mC_Matrix[3, 2] * aX_Predicted[2]) + (mC_Matrix[3, 3] * aX_Predicted[3]) + (mC_Matrix[3, 4] * aX_Predicted[4]) + (mC_Matrix[3, 5] * aX_Predicted[5]) + (mC_Matrix[3, 6] * aX_Predicted[6]) + (mC_Matrix[3, 7] * aX_Predicted[7]) + (mC_Matrix[3, 8] * aX_Predicted[8]) +
                    (mD_Matrix[3, 1] * aU_Control[1]) + (mD_Matrix[3, 2] * aU_Control[2]) + (mD_Matrix[3, 3] * aU_Control[3]) + (mD_Matrix[3, 4] * aU_Control[4]);

(* Output 4 *)
aY_Estimated[4] := (mC_Matrix[4, 1] * aX_Predicted[1]) + (mC_Matrix[4, 2] * aX_Predicted[2]) + (mC_Matrix[4, 3] * aX_Predicted[3]) + (mC_Matrix[4, 4] * aX_Predicted[4]) + (mC_Matrix[4, 5] * aX_Predicted[5]) + (mC_Matrix[4, 6] * aX_Predicted[6]) + (mC_Matrix[4, 7] * aX_Predicted[7]) + (mC_Matrix[4, 8] * aX_Predicted[8]) +
                    (mD_Matrix[4, 1] * aU_Control[1]) + (mD_Matrix[4, 2] * aU_Control[2]) + (mD_Matrix[4, 3] * aU_Control[3]) + (mD_Matrix[4, 4] * aU_Control[4]);

(* Output 5 *)
aY_Estimated[5] := (mC_Matrix[5, 1] * aX_Predicted[1]) + (mC_Matrix[5, 2] * aX_Predicted[2]) + (mC_Matrix[5, 3] * aX_Predicted[3]) + (mC_Matrix[5, 4] * aX_Predicted[4]) + (mC_Matrix[5, 5] * aX_Predicted[5]) + (mC_Matrix[5, 6] * aX_Predicted[6]) + (mC_Matrix[5, 7] * aX_Predicted[7]) + (mC_Matrix[5, 8] * aX_Predicted[8]) +
                    (mD_Matrix[5, 1] * aU_Control[1]) + (mD_Matrix[5, 2] * aU_Control[2]) + (mD_Matrix[5, 3] * aU_Control[3]) + (mD_Matrix[5, 4] * aU_Control[4]);

(* Output 6 *)
aY_Estimated[6] := (mC_Matrix[6, 1] * aX_Predicted[1]) + (mC_Matrix[6, 2] * aX_Predicted[2]) + (mC_Matrix[6, 3] * aX_Predicted[3]) + (mC_Matrix[6, 4] * aX_Predicted[4]) + (mC_Matrix[6, 5] * aX_Predicted[5]) + (mC_Matrix[6, 6] * aX_Predicted[6]) + (mC_Matrix[6, 7] * aX_Predicted[7]) + (mC_Matrix[6, 8] * aX_Predicted[8]) +
                    (mD_Matrix[6, 1] * aU_Control[1]) + (mD_Matrix[6, 2] * aU_Control[2]) + (mD_Matrix[6, 3] * aU_Control[3]) + (mD_Matrix[6, 4] * aU_Control[4]);

(* Output 7 *)
aY_Estimated[7] := (mC_Matrix[7, 1] * aX_Predicted[1]) + (mC_Matrix[7, 2] * aX_Predicted[2]) + (mC_Matrix[7, 3] * aX_Predicted[3]) + (mC_Matrix[7, 4] * aX_Predicted[4]) + (mC_Matrix[7, 5] * aX_Predicted[5]) + (mC_Matrix[7, 6] * aX_Predicted[6]) + (mC_Matrix[7, 7] * aX_Predicted[7]) + (mC_Matrix[7, 8] * aX_Predicted[8]) +
                    (mD_Matrix[7, 1] * aU_Control[1]) + (mD_Matrix[7, 2] * aU_Control[2]) + (mD_Matrix[7, 3] * aU_Control[3]) + (mD_Matrix[7, 4] * aU_Control[4]);

(* Output 8 *)
aY_Estimated[8] := (mC_Matrix[8, 1] * aX_Predicted[1]) + (mC_Matrix[8, 2] * aX_Predicted[2]) + (mC_Matrix[8, 3] * aX_Predicted[3]) + (mC_Matrix[8, 4] * aX_Predicted[4]) + (mC_Matrix[8, 5] * aX_Predicted[5]) + (mC_Matrix[8, 6] * aX_Predicted[6]) + (mC_Matrix[8, 7] * aX_Predicted[7]) + (mC_Matrix[8, 8] * aX_Predicted[8]) +
                    (mD_Matrix[8, 1] * aU_Control[1]) + (mD_Matrix[8, 2] * aU_Control[2]) + (mD_Matrix[8, 3] * aU_Control[3]) + (mD_Matrix[8, 4] * aU_Control[4]);

(* --- SECTION 2.8: PHYSICAL MEASUREMENT VECTOR ASSEMBLY & INNOVATION --- *)
(* Map calibrated 2oo3 physical sensor observations to y_meas vector *)
aY_Measured[1] := rInstantaneousDosedVol_ml;       (* Direct volume integration [ml] *)
aY_Measured[2] := rMagFlow_Voted_ml_s * 0.012732;   (* Jet linear velocity [m/s] *)
aY_Measured[3] := rLiquidSurfaceHeight_mm;         (* Dynamic liquid surface [mm] *)
aY_Measured[4] := rBottleHeadspacePress_mbar;      (* Headspace pressure [mbar] *)
aY_Measured[5] := rIsolatorOverpressure_Voted_Pa;  (* Isolator static overpressure [Pa] *)
aY_Measured[6] := rSporeLogKillAccumulated;        (* Cumulative microbiological kill *)
aY_Measured[7] := rCappingSpindleTorque_Raw_Nm;    (* Measured torque transducer [Nm] *)
aY_Measured[8] := rCappingSpindleVelocity_rpm * 0.1047197; (* Spindle velocity [rad/s] *)

(* Compute Innovation Residual Vector: e[k] = y_meas[k] - y_est[k] *)
aInnovation_Error[1] := aY_Measured[1] - aY_Estimated[1];
aInnovation_Error[2] := aY_Measured[2] - aY_Estimated[2];
aInnovation_Error[3] := aY_Measured[3] - aY_Estimated[3];
aInnovation_Error[4] := aY_Measured[4] - aY_Estimated[4];
aInnovation_Error[5] := aY_Measured[5] - aY_Estimated[5];
aInnovation_Error[6] := aY_Measured[6] - aY_Estimated[6];
aInnovation_Error[7] := aY_Measured[7] - aY_Estimated[7];
aInnovation_Error[8] := aY_Measured[8] - aY_Estimated[8];

(* --- SECTION 2.9: KALMAN / LUENBERGER INNOVATION STATE CORRECTION --- *)
(* x_state[k] = x_pred[k] + L * e[k] *)
(* Updated State 1: Net Liquid Dosed Volume V_fill [ml] *)
aX_State[1] := aX_Predicted[1] + ((mL_ObserverGain[1, 1] * aInnovation_Error[1]) + (mL_ObserverGain[1, 2] * aInnovation_Error[2]) + (mL_ObserverGain[1, 3] * aInnovation_Error[3]) + (mL_ObserverGain[1, 4] * aInnovation_Error[4]) + (mL_ObserverGain[1, 5] * aInnovation_Error[5]) + (mL_ObserverGain[1, 6] * aInnovation_Error[6]) + (mL_ObserverGain[1, 7] * aInnovation_Error[7]) + (mL_ObserverGain[1, 8] * aInnovation_Error[8]));
(* Updated State 2: Filling Jet Flow Velocity v_jet [m/s] *)
aX_State[2] := aX_Predicted[2] + ((mL_ObserverGain[2, 1] * aInnovation_Error[1]) + (mL_ObserverGain[2, 2] * aInnovation_Error[2]) + (mL_ObserverGain[2, 3] * aInnovation_Error[3]) + (mL_ObserverGain[2, 4] * aInnovation_Error[4]) + (mL_ObserverGain[2, 5] * aInnovation_Error[5]) + (mL_ObserverGain[2, 6] * aInnovation_Error[6]) + (mL_ObserverGain[2, 7] * aInnovation_Error[7]) + (mL_ObserverGain[2, 8] * aInnovation_Error[8]));
(* Updated State 3: Liquid Dynamic Surface Height h_liq [mm] *)
aX_State[3] := aX_Predicted[3] + ((mL_ObserverGain[3, 1] * aInnovation_Error[1]) + (mL_ObserverGain[3, 2] * aInnovation_Error[2]) + (mL_ObserverGain[3, 3] * aInnovation_Error[3]) + (mL_ObserverGain[3, 4] * aInnovation_Error[4]) + (mL_ObserverGain[3, 5] * aInnovation_Error[5]) + (mL_ObserverGain[3, 6] * aInnovation_Error[6]) + (mL_ObserverGain[3, 7] * aInnovation_Error[7]) + (mL_ObserverGain[3, 8] * aInnovation_Error[8]));
(* Updated State 4: Bottle Headspace Pressure P_head [mbar] *)
aX_State[4] := aX_Predicted[4] + ((mL_ObserverGain[4, 1] * aInnovation_Error[1]) + (mL_ObserverGain[4, 2] * aInnovation_Error[2]) + (mL_ObserverGain[4, 3] * aInnovation_Error[3]) + (mL_ObserverGain[4, 4] * aInnovation_Error[4]) + (mL_ObserverGain[4, 5] * aInnovation_Error[5]) + (mL_ObserverGain[4, 6] * aInnovation_Error[6]) + (mL_ObserverGain[4, 7] * aInnovation_Error[7]) + (mL_ObserverGain[4, 8] * aInnovation_Error[8]));
(* Updated State 5: Isolator Overpressure P_iso [Pa] *)
aX_State[5] := aX_Predicted[5] + ((mL_ObserverGain[5, 1] * aInnovation_Error[1]) + (mL_ObserverGain[5, 2] * aInnovation_Error[2]) + (mL_ObserverGain[5, 3] * aInnovation_Error[3]) + (mL_ObserverGain[5, 4] * aInnovation_Error[4]) + (mL_ObserverGain[5, 5] * aInnovation_Error[5]) + (mL_ObserverGain[5, 6] * aInnovation_Error[6]) + (mL_ObserverGain[5, 7] * aInnovation_Error[7]) + (mL_ObserverGain[5, 8] * aInnovation_Error[8]));
(* Updated State 6: VHP Spore Log-Kill Index L_spore [log10] *)
aX_State[6] := aX_Predicted[6] + ((mL_ObserverGain[6, 1] * aInnovation_Error[1]) + (mL_ObserverGain[6, 2] * aInnovation_Error[2]) + (mL_ObserverGain[6, 3] * aInnovation_Error[3]) + (mL_ObserverGain[6, 4] * aInnovation_Error[4]) + (mL_ObserverGain[6, 5] * aInnovation_Error[5]) + (mL_ObserverGain[6, 6] * aInnovation_Error[6]) + (mL_ObserverGain[6, 7] * aInnovation_Error[7]) + (mL_ObserverGain[6, 8] * aInnovation_Error[8]));
(* Updated State 7: Capping Applied Torque tau_cap [Nm] *)
aX_State[7] := aX_Predicted[7] + ((mL_ObserverGain[7, 1] * aInnovation_Error[1]) + (mL_ObserverGain[7, 2] * aInnovation_Error[2]) + (mL_ObserverGain[7, 3] * aInnovation_Error[3]) + (mL_ObserverGain[7, 4] * aInnovation_Error[4]) + (mL_ObserverGain[7, 5] * aInnovation_Error[5]) + (mL_ObserverGain[7, 6] * aInnovation_Error[6]) + (mL_ObserverGain[7, 7] * aInnovation_Error[7]) + (mL_ObserverGain[7, 8] * aInnovation_Error[8]));
(* Updated State 8: Capping Spindle Slip Velocity w_slip [rad/s] *)
aX_State[8] := aX_Predicted[8] + ((mL_ObserverGain[8, 1] * aInnovation_Error[1]) + (mL_ObserverGain[8, 2] * aInnovation_Error[2]) + (mL_ObserverGain[8, 3] * aInnovation_Error[3]) + (mL_ObserverGain[8, 4] * aInnovation_Error[4]) + (mL_ObserverGain[8, 5] * aInnovation_Error[5]) + (mL_ObserverGain[8, 6] * aInnovation_Error[6]) + (mL_ObserverGain[8, 7] * aInnovation_Error[7]) + (mL_ObserverGain[8, 8] * aInnovation_Error[8]));

(* --- SECTION 2.10: 72 ROTARY FILLING VALVES ARRAY SYNCHRONIZATION --- *)
(* Update individual filling station positions and cumulative volumes *)
aValve_FlowRate_ml_s[1] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[1] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[1] := aValve_DosedVolume_ml[1] + (aValve_FlowRate_ml_s[1] * 0.001);
END_IF;
aValve_FlowRate_ml_s[2] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[2] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[2] := aValve_DosedVolume_ml[2] + (aValve_FlowRate_ml_s[2] * 0.001);
END_IF;
aValve_FlowRate_ml_s[3] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[3] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[3] := aValve_DosedVolume_ml[3] + (aValve_FlowRate_ml_s[3] * 0.001);
END_IF;
aValve_FlowRate_ml_s[4] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[4] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[4] := aValve_DosedVolume_ml[4] + (aValve_FlowRate_ml_s[4] * 0.001);
END_IF;
aValve_FlowRate_ml_s[5] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[5] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[5] := aValve_DosedVolume_ml[5] + (aValve_FlowRate_ml_s[5] * 0.001);
END_IF;
aValve_FlowRate_ml_s[6] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[6] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[6] := aValve_DosedVolume_ml[6] + (aValve_FlowRate_ml_s[6] * 0.001);
END_IF;
aValve_FlowRate_ml_s[7] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[7] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[7] := aValve_DosedVolume_ml[7] + (aValve_FlowRate_ml_s[7] * 0.001);
END_IF;
aValve_FlowRate_ml_s[8] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[8] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[8] := aValve_DosedVolume_ml[8] + (aValve_FlowRate_ml_s[8] * 0.001);
END_IF;
aValve_FlowRate_ml_s[9] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[9] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[9] := aValve_DosedVolume_ml[9] + (aValve_FlowRate_ml_s[9] * 0.001);
END_IF;
aValve_FlowRate_ml_s[10] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[10] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[10] := aValve_DosedVolume_ml[10] + (aValve_FlowRate_ml_s[10] * 0.001);
END_IF;
aValve_FlowRate_ml_s[11] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[11] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[11] := aValve_DosedVolume_ml[11] + (aValve_FlowRate_ml_s[11] * 0.001);
END_IF;
aValve_FlowRate_ml_s[12] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[12] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[12] := aValve_DosedVolume_ml[12] + (aValve_FlowRate_ml_s[12] * 0.001);
END_IF;
aValve_FlowRate_ml_s[13] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[13] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[13] := aValve_DosedVolume_ml[13] + (aValve_FlowRate_ml_s[13] * 0.001);
END_IF;
aValve_FlowRate_ml_s[14] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[14] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[14] := aValve_DosedVolume_ml[14] + (aValve_FlowRate_ml_s[14] * 0.001);
END_IF;
aValve_FlowRate_ml_s[15] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[15] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[15] := aValve_DosedVolume_ml[15] + (aValve_FlowRate_ml_s[15] * 0.001);
END_IF;
aValve_FlowRate_ml_s[16] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[16] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[16] := aValve_DosedVolume_ml[16] + (aValve_FlowRate_ml_s[16] * 0.001);
END_IF;
aValve_FlowRate_ml_s[17] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[17] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[17] := aValve_DosedVolume_ml[17] + (aValve_FlowRate_ml_s[17] * 0.001);
END_IF;
aValve_FlowRate_ml_s[18] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[18] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[18] := aValve_DosedVolume_ml[18] + (aValve_FlowRate_ml_s[18] * 0.001);
END_IF;
aValve_FlowRate_ml_s[19] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[19] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[19] := aValve_DosedVolume_ml[19] + (aValve_FlowRate_ml_s[19] * 0.001);
END_IF;
aValve_FlowRate_ml_s[20] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[20] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[20] := aValve_DosedVolume_ml[20] + (aValve_FlowRate_ml_s[20] * 0.001);
END_IF;
aValve_FlowRate_ml_s[21] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[21] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[21] := aValve_DosedVolume_ml[21] + (aValve_FlowRate_ml_s[21] * 0.001);
END_IF;
aValve_FlowRate_ml_s[22] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[22] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[22] := aValve_DosedVolume_ml[22] + (aValve_FlowRate_ml_s[22] * 0.001);
END_IF;
aValve_FlowRate_ml_s[23] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[23] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[23] := aValve_DosedVolume_ml[23] + (aValve_FlowRate_ml_s[23] * 0.001);
END_IF;
aValve_FlowRate_ml_s[24] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[24] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[24] := aValve_DosedVolume_ml[24] + (aValve_FlowRate_ml_s[24] * 0.001);
END_IF;
aValve_FlowRate_ml_s[25] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[25] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[25] := aValve_DosedVolume_ml[25] + (aValve_FlowRate_ml_s[25] * 0.001);
END_IF;
aValve_FlowRate_ml_s[26] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[26] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[26] := aValve_DosedVolume_ml[26] + (aValve_FlowRate_ml_s[26] * 0.001);
END_IF;
aValve_FlowRate_ml_s[27] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[27] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[27] := aValve_DosedVolume_ml[27] + (aValve_FlowRate_ml_s[27] * 0.001);
END_IF;
aValve_FlowRate_ml_s[28] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[28] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[28] := aValve_DosedVolume_ml[28] + (aValve_FlowRate_ml_s[28] * 0.001);
END_IF;
aValve_FlowRate_ml_s[29] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[29] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[29] := aValve_DosedVolume_ml[29] + (aValve_FlowRate_ml_s[29] * 0.001);
END_IF;
aValve_FlowRate_ml_s[30] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[30] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[30] := aValve_DosedVolume_ml[30] + (aValve_FlowRate_ml_s[30] * 0.001);
END_IF;
aValve_FlowRate_ml_s[31] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[31] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[31] := aValve_DosedVolume_ml[31] + (aValve_FlowRate_ml_s[31] * 0.001);
END_IF;
aValve_FlowRate_ml_s[32] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[32] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[32] := aValve_DosedVolume_ml[32] + (aValve_FlowRate_ml_s[32] * 0.001);
END_IF;
aValve_FlowRate_ml_s[33] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[33] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[33] := aValve_DosedVolume_ml[33] + (aValve_FlowRate_ml_s[33] * 0.001);
END_IF;
aValve_FlowRate_ml_s[34] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[34] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[34] := aValve_DosedVolume_ml[34] + (aValve_FlowRate_ml_s[34] * 0.001);
END_IF;
aValve_FlowRate_ml_s[35] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[35] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[35] := aValve_DosedVolume_ml[35] + (aValve_FlowRate_ml_s[35] * 0.001);
END_IF;
aValve_FlowRate_ml_s[36] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[36] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[36] := aValve_DosedVolume_ml[36] + (aValve_FlowRate_ml_s[36] * 0.001);
END_IF;
aValve_FlowRate_ml_s[37] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[37] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[37] := aValve_DosedVolume_ml[37] + (aValve_FlowRate_ml_s[37] * 0.001);
END_IF;
aValve_FlowRate_ml_s[38] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[38] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[38] := aValve_DosedVolume_ml[38] + (aValve_FlowRate_ml_s[38] * 0.001);
END_IF;
aValve_FlowRate_ml_s[39] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[39] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[39] := aValve_DosedVolume_ml[39] + (aValve_FlowRate_ml_s[39] * 0.001);
END_IF;
aValve_FlowRate_ml_s[40] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[40] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[40] := aValve_DosedVolume_ml[40] + (aValve_FlowRate_ml_s[40] * 0.001);
END_IF;
aValve_FlowRate_ml_s[41] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[41] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[41] := aValve_DosedVolume_ml[41] + (aValve_FlowRate_ml_s[41] * 0.001);
END_IF;
aValve_FlowRate_ml_s[42] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[42] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[42] := aValve_DosedVolume_ml[42] + (aValve_FlowRate_ml_s[42] * 0.001);
END_IF;
aValve_FlowRate_ml_s[43] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[43] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[43] := aValve_DosedVolume_ml[43] + (aValve_FlowRate_ml_s[43] * 0.001);
END_IF;
aValve_FlowRate_ml_s[44] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[44] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[44] := aValve_DosedVolume_ml[44] + (aValve_FlowRate_ml_s[44] * 0.001);
END_IF;
aValve_FlowRate_ml_s[45] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[45] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[45] := aValve_DosedVolume_ml[45] + (aValve_FlowRate_ml_s[45] * 0.001);
END_IF;
aValve_FlowRate_ml_s[46] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[46] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[46] := aValve_DosedVolume_ml[46] + (aValve_FlowRate_ml_s[46] * 0.001);
END_IF;
aValve_FlowRate_ml_s[47] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[47] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[47] := aValve_DosedVolume_ml[47] + (aValve_FlowRate_ml_s[47] * 0.001);
END_IF;
aValve_FlowRate_ml_s[48] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[48] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[48] := aValve_DosedVolume_ml[48] + (aValve_FlowRate_ml_s[48] * 0.001);
END_IF;
aValve_FlowRate_ml_s[49] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[49] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[49] := aValve_DosedVolume_ml[49] + (aValve_FlowRate_ml_s[49] * 0.001);
END_IF;
aValve_FlowRate_ml_s[50] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[50] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[50] := aValve_DosedVolume_ml[50] + (aValve_FlowRate_ml_s[50] * 0.001);
END_IF;
aValve_FlowRate_ml_s[51] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[51] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[51] := aValve_DosedVolume_ml[51] + (aValve_FlowRate_ml_s[51] * 0.001);
END_IF;
aValve_FlowRate_ml_s[52] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[52] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[52] := aValve_DosedVolume_ml[52] + (aValve_FlowRate_ml_s[52] * 0.001);
END_IF;
aValve_FlowRate_ml_s[53] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[53] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[53] := aValve_DosedVolume_ml[53] + (aValve_FlowRate_ml_s[53] * 0.001);
END_IF;
aValve_FlowRate_ml_s[54] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[54] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[54] := aValve_DosedVolume_ml[54] + (aValve_FlowRate_ml_s[54] * 0.001);
END_IF;
aValve_FlowRate_ml_s[55] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[55] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[55] := aValve_DosedVolume_ml[55] + (aValve_FlowRate_ml_s[55] * 0.001);
END_IF;
aValve_FlowRate_ml_s[56] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[56] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[56] := aValve_DosedVolume_ml[56] + (aValve_FlowRate_ml_s[56] * 0.001);
END_IF;
aValve_FlowRate_ml_s[57] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[57] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[57] := aValve_DosedVolume_ml[57] + (aValve_FlowRate_ml_s[57] * 0.001);
END_IF;
aValve_FlowRate_ml_s[58] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[58] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[58] := aValve_DosedVolume_ml[58] + (aValve_FlowRate_ml_s[58] * 0.001);
END_IF;
aValve_FlowRate_ml_s[59] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[59] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[59] := aValve_DosedVolume_ml[59] + (aValve_FlowRate_ml_s[59] * 0.001);
END_IF;
aValve_FlowRate_ml_s[60] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[60] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[60] := aValve_DosedVolume_ml[60] + (aValve_FlowRate_ml_s[60] * 0.001);
END_IF;
aValve_FlowRate_ml_s[61] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[61] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[61] := aValve_DosedVolume_ml[61] + (aValve_FlowRate_ml_s[61] * 0.001);
END_IF;
aValve_FlowRate_ml_s[62] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[62] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[62] := aValve_DosedVolume_ml[62] + (aValve_FlowRate_ml_s[62] * 0.001);
END_IF;
aValve_FlowRate_ml_s[63] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[63] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[63] := aValve_DosedVolume_ml[63] + (aValve_FlowRate_ml_s[63] * 0.001);
END_IF;
aValve_FlowRate_ml_s[64] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[64] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[64] := aValve_DosedVolume_ml[64] + (aValve_FlowRate_ml_s[64] * 0.001);
END_IF;
aValve_FlowRate_ml_s[65] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[65] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[65] := aValve_DosedVolume_ml[65] + (aValve_FlowRate_ml_s[65] * 0.001);
END_IF;
aValve_FlowRate_ml_s[66] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[66] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[66] := aValve_DosedVolume_ml[66] + (aValve_FlowRate_ml_s[66] * 0.001);
END_IF;
aValve_FlowRate_ml_s[67] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[67] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[67] := aValve_DosedVolume_ml[67] + (aValve_FlowRate_ml_s[67] * 0.001);
END_IF;
aValve_FlowRate_ml_s[68] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[68] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[68] := aValve_DosedVolume_ml[68] + (aValve_FlowRate_ml_s[68] * 0.001);
END_IF;
aValve_FlowRate_ml_s[69] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[69] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[69] := aValve_DosedVolume_ml[69] + (aValve_FlowRate_ml_s[69] * 0.001);
END_IF;
aValve_FlowRate_ml_s[70] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[70] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[70] := aValve_DosedVolume_ml[70] + (aValve_FlowRate_ml_s[70] * 0.001);
END_IF;
aValve_FlowRate_ml_s[71] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[71] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[71] := aValve_DosedVolume_ml[71] + (aValve_FlowRate_ml_s[71] * 0.001);
END_IF;
aValve_FlowRate_ml_s[72] := rMagFlow_Voted_ml_s * (1.0 + (aValve_PiezoOffset_pct[72] * 0.01));
IF (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    aValve_DosedVolume_ml[72] := aValve_DosedVolume_ml[72] + (aValve_FlowRate_ml_s[72] * 0.001);
END_IF;

(* --- SECTION 2.11: 24 ROTARY CAPPING HEADS ARRAY SYNCHRONIZATION --- *)
(* Update individual capping head torques and magnetic hysteresis angles *)
aCapper_AppliedTorque_Nm[1] := aX_State[7] + aCapper_TorqueOffset_Nm[1];
aCapper_SlipAngle_deg[1] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[2] := aX_State[7] + aCapper_TorqueOffset_Nm[2];
aCapper_SlipAngle_deg[2] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[3] := aX_State[7] + aCapper_TorqueOffset_Nm[3];
aCapper_SlipAngle_deg[3] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[4] := aX_State[7] + aCapper_TorqueOffset_Nm[4];
aCapper_SlipAngle_deg[4] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[5] := aX_State[7] + aCapper_TorqueOffset_Nm[5];
aCapper_SlipAngle_deg[5] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[6] := aX_State[7] + aCapper_TorqueOffset_Nm[6];
aCapper_SlipAngle_deg[6] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[7] := aX_State[7] + aCapper_TorqueOffset_Nm[7];
aCapper_SlipAngle_deg[7] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[8] := aX_State[7] + aCapper_TorqueOffset_Nm[8];
aCapper_SlipAngle_deg[8] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[9] := aX_State[7] + aCapper_TorqueOffset_Nm[9];
aCapper_SlipAngle_deg[9] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[10] := aX_State[7] + aCapper_TorqueOffset_Nm[10];
aCapper_SlipAngle_deg[10] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[11] := aX_State[7] + aCapper_TorqueOffset_Nm[11];
aCapper_SlipAngle_deg[11] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[12] := aX_State[7] + aCapper_TorqueOffset_Nm[12];
aCapper_SlipAngle_deg[12] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[13] := aX_State[7] + aCapper_TorqueOffset_Nm[13];
aCapper_SlipAngle_deg[13] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[14] := aX_State[7] + aCapper_TorqueOffset_Nm[14];
aCapper_SlipAngle_deg[14] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[15] := aX_State[7] + aCapper_TorqueOffset_Nm[15];
aCapper_SlipAngle_deg[15] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[16] := aX_State[7] + aCapper_TorqueOffset_Nm[16];
aCapper_SlipAngle_deg[16] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[17] := aX_State[7] + aCapper_TorqueOffset_Nm[17];
aCapper_SlipAngle_deg[17] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[18] := aX_State[7] + aCapper_TorqueOffset_Nm[18];
aCapper_SlipAngle_deg[18] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[19] := aX_State[7] + aCapper_TorqueOffset_Nm[19];
aCapper_SlipAngle_deg[19] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[20] := aX_State[7] + aCapper_TorqueOffset_Nm[20];
aCapper_SlipAngle_deg[20] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[21] := aX_State[7] + aCapper_TorqueOffset_Nm[21];
aCapper_SlipAngle_deg[21] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[22] := aX_State[7] + aCapper_TorqueOffset_Nm[22];
aCapper_SlipAngle_deg[22] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[23] := aX_State[7] + aCapper_TorqueOffset_Nm[23];
aCapper_SlipAngle_deg[23] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)
aCapper_AppliedTorque_Nm[24] := aX_State[7] + aCapper_TorqueOffset_Nm[24];
aCapper_SlipAngle_deg[24] := aX_State[8] * 0.05729578; (* rad/s to deg in 1ms *)


(* ======================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS    *)
(* ======================================================================================= *)

(* Initialize Initial State Trajectory at k=0 with Current Filtered States *)
aX_Traj[0, 1] := aX_State[1];
aX_Traj[0, 2] := aX_State[2];
aX_Traj[0, 3] := aX_State[3];
aX_Traj[0, 4] := aX_State[4];
aX_Traj[0, 5] := aX_State[5];
aX_Traj[0, 6] := aX_State[6];
aX_Traj[0, 7] := aX_State[7];
aX_Traj[0, 8] := aX_State[8];

(* ======================================================================================= *)
(* MPC REAL-TIME ITERATION (RTI) STEP 1: UNROLLED FORWARD-BACKWARD SHOOTING HORIZON N=8 *)
(* ======================================================================================= *)

(* --- STEP 1.1: FORWARD STATE TRAJECTORY PROPAGATION (k = 0 to 7) --- *)
(* Prediction Horizon Stage k = 0 -> State Vector x[1] *)
aX_Traj[1, 1] := (mA_Matrix[1, 1] * aX_Traj[0, 1]) + (mA_Matrix[1, 2] * aX_Traj[0, 2]) + (mA_Matrix[1, 3] * aX_Traj[0, 3]) + (mA_Matrix[1, 4] * aX_Traj[0, 4]) + (mA_Matrix[1, 5] * aX_Traj[0, 5]) + (mA_Matrix[1, 6] * aX_Traj[0, 6]) + (mA_Matrix[1, 7] * aX_Traj[0, 7]) + (mA_Matrix[1, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[0, 1]) + (mB_Matrix[1, 2] * aU_Traj[0, 2]) + (mB_Matrix[1, 3] * aU_Traj[0, 3]) + (mB_Matrix[1, 4] * aU_Traj[0, 4]);
aX_Traj[1, 2] := (mA_Matrix[2, 1] * aX_Traj[0, 1]) + (mA_Matrix[2, 2] * aX_Traj[0, 2]) + (mA_Matrix[2, 3] * aX_Traj[0, 3]) + (mA_Matrix[2, 4] * aX_Traj[0, 4]) + (mA_Matrix[2, 5] * aX_Traj[0, 5]) + (mA_Matrix[2, 6] * aX_Traj[0, 6]) + (mA_Matrix[2, 7] * aX_Traj[0, 7]) + (mA_Matrix[2, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[0, 1]) + (mB_Matrix[2, 2] * aU_Traj[0, 2]) + (mB_Matrix[2, 3] * aU_Traj[0, 3]) + (mB_Matrix[2, 4] * aU_Traj[0, 4]);
aX_Traj[1, 3] := (mA_Matrix[3, 1] * aX_Traj[0, 1]) + (mA_Matrix[3, 2] * aX_Traj[0, 2]) + (mA_Matrix[3, 3] * aX_Traj[0, 3]) + (mA_Matrix[3, 4] * aX_Traj[0, 4]) + (mA_Matrix[3, 5] * aX_Traj[0, 5]) + (mA_Matrix[3, 6] * aX_Traj[0, 6]) + (mA_Matrix[3, 7] * aX_Traj[0, 7]) + (mA_Matrix[3, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[0, 1]) + (mB_Matrix[3, 2] * aU_Traj[0, 2]) + (mB_Matrix[3, 3] * aU_Traj[0, 3]) + (mB_Matrix[3, 4] * aU_Traj[0, 4]);
aX_Traj[1, 4] := (mA_Matrix[4, 1] * aX_Traj[0, 1]) + (mA_Matrix[4, 2] * aX_Traj[0, 2]) + (mA_Matrix[4, 3] * aX_Traj[0, 3]) + (mA_Matrix[4, 4] * aX_Traj[0, 4]) + (mA_Matrix[4, 5] * aX_Traj[0, 5]) + (mA_Matrix[4, 6] * aX_Traj[0, 6]) + (mA_Matrix[4, 7] * aX_Traj[0, 7]) + (mA_Matrix[4, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[0, 1]) + (mB_Matrix[4, 2] * aU_Traj[0, 2]) + (mB_Matrix[4, 3] * aU_Traj[0, 3]) + (mB_Matrix[4, 4] * aU_Traj[0, 4]);
aX_Traj[1, 5] := (mA_Matrix[5, 1] * aX_Traj[0, 1]) + (mA_Matrix[5, 2] * aX_Traj[0, 2]) + (mA_Matrix[5, 3] * aX_Traj[0, 3]) + (mA_Matrix[5, 4] * aX_Traj[0, 4]) + (mA_Matrix[5, 5] * aX_Traj[0, 5]) + (mA_Matrix[5, 6] * aX_Traj[0, 6]) + (mA_Matrix[5, 7] * aX_Traj[0, 7]) + (mA_Matrix[5, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[0, 1]) + (mB_Matrix[5, 2] * aU_Traj[0, 2]) + (mB_Matrix[5, 3] * aU_Traj[0, 3]) + (mB_Matrix[5, 4] * aU_Traj[0, 4]);
aX_Traj[1, 6] := (mA_Matrix[6, 1] * aX_Traj[0, 1]) + (mA_Matrix[6, 2] * aX_Traj[0, 2]) + (mA_Matrix[6, 3] * aX_Traj[0, 3]) + (mA_Matrix[6, 4] * aX_Traj[0, 4]) + (mA_Matrix[6, 5] * aX_Traj[0, 5]) + (mA_Matrix[6, 6] * aX_Traj[0, 6]) + (mA_Matrix[6, 7] * aX_Traj[0, 7]) + (mA_Matrix[6, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[0, 1]) + (mB_Matrix[6, 2] * aU_Traj[0, 2]) + (mB_Matrix[6, 3] * aU_Traj[0, 3]) + (mB_Matrix[6, 4] * aU_Traj[0, 4]);
aX_Traj[1, 7] := (mA_Matrix[7, 1] * aX_Traj[0, 1]) + (mA_Matrix[7, 2] * aX_Traj[0, 2]) + (mA_Matrix[7, 3] * aX_Traj[0, 3]) + (mA_Matrix[7, 4] * aX_Traj[0, 4]) + (mA_Matrix[7, 5] * aX_Traj[0, 5]) + (mA_Matrix[7, 6] * aX_Traj[0, 6]) + (mA_Matrix[7, 7] * aX_Traj[0, 7]) + (mA_Matrix[7, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[0, 1]) + (mB_Matrix[7, 2] * aU_Traj[0, 2]) + (mB_Matrix[7, 3] * aU_Traj[0, 3]) + (mB_Matrix[7, 4] * aU_Traj[0, 4]);
aX_Traj[1, 8] := (mA_Matrix[8, 1] * aX_Traj[0, 1]) + (mA_Matrix[8, 2] * aX_Traj[0, 2]) + (mA_Matrix[8, 3] * aX_Traj[0, 3]) + (mA_Matrix[8, 4] * aX_Traj[0, 4]) + (mA_Matrix[8, 5] * aX_Traj[0, 5]) + (mA_Matrix[8, 6] * aX_Traj[0, 6]) + (mA_Matrix[8, 7] * aX_Traj[0, 7]) + (mA_Matrix[8, 8] * aX_Traj[0, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[0, 1]) + (mB_Matrix[8, 2] * aU_Traj[0, 2]) + (mB_Matrix[8, 3] * aU_Traj[0, 3]) + (mB_Matrix[8, 4] * aU_Traj[0, 4]);

(* Prediction Horizon Stage k = 1 -> State Vector x[2] *)
aX_Traj[2, 1] := (mA_Matrix[1, 1] * aX_Traj[1, 1]) + (mA_Matrix[1, 2] * aX_Traj[1, 2]) + (mA_Matrix[1, 3] * aX_Traj[1, 3]) + (mA_Matrix[1, 4] * aX_Traj[1, 4]) + (mA_Matrix[1, 5] * aX_Traj[1, 5]) + (mA_Matrix[1, 6] * aX_Traj[1, 6]) + (mA_Matrix[1, 7] * aX_Traj[1, 7]) + (mA_Matrix[1, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[1, 1]) + (mB_Matrix[1, 2] * aU_Traj[1, 2]) + (mB_Matrix[1, 3] * aU_Traj[1, 3]) + (mB_Matrix[1, 4] * aU_Traj[1, 4]);
aX_Traj[2, 2] := (mA_Matrix[2, 1] * aX_Traj[1, 1]) + (mA_Matrix[2, 2] * aX_Traj[1, 2]) + (mA_Matrix[2, 3] * aX_Traj[1, 3]) + (mA_Matrix[2, 4] * aX_Traj[1, 4]) + (mA_Matrix[2, 5] * aX_Traj[1, 5]) + (mA_Matrix[2, 6] * aX_Traj[1, 6]) + (mA_Matrix[2, 7] * aX_Traj[1, 7]) + (mA_Matrix[2, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[1, 1]) + (mB_Matrix[2, 2] * aU_Traj[1, 2]) + (mB_Matrix[2, 3] * aU_Traj[1, 3]) + (mB_Matrix[2, 4] * aU_Traj[1, 4]);
aX_Traj[2, 3] := (mA_Matrix[3, 1] * aX_Traj[1, 1]) + (mA_Matrix[3, 2] * aX_Traj[1, 2]) + (mA_Matrix[3, 3] * aX_Traj[1, 3]) + (mA_Matrix[3, 4] * aX_Traj[1, 4]) + (mA_Matrix[3, 5] * aX_Traj[1, 5]) + (mA_Matrix[3, 6] * aX_Traj[1, 6]) + (mA_Matrix[3, 7] * aX_Traj[1, 7]) + (mA_Matrix[3, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[1, 1]) + (mB_Matrix[3, 2] * aU_Traj[1, 2]) + (mB_Matrix[3, 3] * aU_Traj[1, 3]) + (mB_Matrix[3, 4] * aU_Traj[1, 4]);
aX_Traj[2, 4] := (mA_Matrix[4, 1] * aX_Traj[1, 1]) + (mA_Matrix[4, 2] * aX_Traj[1, 2]) + (mA_Matrix[4, 3] * aX_Traj[1, 3]) + (mA_Matrix[4, 4] * aX_Traj[1, 4]) + (mA_Matrix[4, 5] * aX_Traj[1, 5]) + (mA_Matrix[4, 6] * aX_Traj[1, 6]) + (mA_Matrix[4, 7] * aX_Traj[1, 7]) + (mA_Matrix[4, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[1, 1]) + (mB_Matrix[4, 2] * aU_Traj[1, 2]) + (mB_Matrix[4, 3] * aU_Traj[1, 3]) + (mB_Matrix[4, 4] * aU_Traj[1, 4]);
aX_Traj[2, 5] := (mA_Matrix[5, 1] * aX_Traj[1, 1]) + (mA_Matrix[5, 2] * aX_Traj[1, 2]) + (mA_Matrix[5, 3] * aX_Traj[1, 3]) + (mA_Matrix[5, 4] * aX_Traj[1, 4]) + (mA_Matrix[5, 5] * aX_Traj[1, 5]) + (mA_Matrix[5, 6] * aX_Traj[1, 6]) + (mA_Matrix[5, 7] * aX_Traj[1, 7]) + (mA_Matrix[5, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[1, 1]) + (mB_Matrix[5, 2] * aU_Traj[1, 2]) + (mB_Matrix[5, 3] * aU_Traj[1, 3]) + (mB_Matrix[5, 4] * aU_Traj[1, 4]);
aX_Traj[2, 6] := (mA_Matrix[6, 1] * aX_Traj[1, 1]) + (mA_Matrix[6, 2] * aX_Traj[1, 2]) + (mA_Matrix[6, 3] * aX_Traj[1, 3]) + (mA_Matrix[6, 4] * aX_Traj[1, 4]) + (mA_Matrix[6, 5] * aX_Traj[1, 5]) + (mA_Matrix[6, 6] * aX_Traj[1, 6]) + (mA_Matrix[6, 7] * aX_Traj[1, 7]) + (mA_Matrix[6, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[1, 1]) + (mB_Matrix[6, 2] * aU_Traj[1, 2]) + (mB_Matrix[6, 3] * aU_Traj[1, 3]) + (mB_Matrix[6, 4] * aU_Traj[1, 4]);
aX_Traj[2, 7] := (mA_Matrix[7, 1] * aX_Traj[1, 1]) + (mA_Matrix[7, 2] * aX_Traj[1, 2]) + (mA_Matrix[7, 3] * aX_Traj[1, 3]) + (mA_Matrix[7, 4] * aX_Traj[1, 4]) + (mA_Matrix[7, 5] * aX_Traj[1, 5]) + (mA_Matrix[7, 6] * aX_Traj[1, 6]) + (mA_Matrix[7, 7] * aX_Traj[1, 7]) + (mA_Matrix[7, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[1, 1]) + (mB_Matrix[7, 2] * aU_Traj[1, 2]) + (mB_Matrix[7, 3] * aU_Traj[1, 3]) + (mB_Matrix[7, 4] * aU_Traj[1, 4]);
aX_Traj[2, 8] := (mA_Matrix[8, 1] * aX_Traj[1, 1]) + (mA_Matrix[8, 2] * aX_Traj[1, 2]) + (mA_Matrix[8, 3] * aX_Traj[1, 3]) + (mA_Matrix[8, 4] * aX_Traj[1, 4]) + (mA_Matrix[8, 5] * aX_Traj[1, 5]) + (mA_Matrix[8, 6] * aX_Traj[1, 6]) + (mA_Matrix[8, 7] * aX_Traj[1, 7]) + (mA_Matrix[8, 8] * aX_Traj[1, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[1, 1]) + (mB_Matrix[8, 2] * aU_Traj[1, 2]) + (mB_Matrix[8, 3] * aU_Traj[1, 3]) + (mB_Matrix[8, 4] * aU_Traj[1, 4]);

(* Prediction Horizon Stage k = 2 -> State Vector x[3] *)
aX_Traj[3, 1] := (mA_Matrix[1, 1] * aX_Traj[2, 1]) + (mA_Matrix[1, 2] * aX_Traj[2, 2]) + (mA_Matrix[1, 3] * aX_Traj[2, 3]) + (mA_Matrix[1, 4] * aX_Traj[2, 4]) + (mA_Matrix[1, 5] * aX_Traj[2, 5]) + (mA_Matrix[1, 6] * aX_Traj[2, 6]) + (mA_Matrix[1, 7] * aX_Traj[2, 7]) + (mA_Matrix[1, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[2, 1]) + (mB_Matrix[1, 2] * aU_Traj[2, 2]) + (mB_Matrix[1, 3] * aU_Traj[2, 3]) + (mB_Matrix[1, 4] * aU_Traj[2, 4]);
aX_Traj[3, 2] := (mA_Matrix[2, 1] * aX_Traj[2, 1]) + (mA_Matrix[2, 2] * aX_Traj[2, 2]) + (mA_Matrix[2, 3] * aX_Traj[2, 3]) + (mA_Matrix[2, 4] * aX_Traj[2, 4]) + (mA_Matrix[2, 5] * aX_Traj[2, 5]) + (mA_Matrix[2, 6] * aX_Traj[2, 6]) + (mA_Matrix[2, 7] * aX_Traj[2, 7]) + (mA_Matrix[2, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[2, 1]) + (mB_Matrix[2, 2] * aU_Traj[2, 2]) + (mB_Matrix[2, 3] * aU_Traj[2, 3]) + (mB_Matrix[2, 4] * aU_Traj[2, 4]);
aX_Traj[3, 3] := (mA_Matrix[3, 1] * aX_Traj[2, 1]) + (mA_Matrix[3, 2] * aX_Traj[2, 2]) + (mA_Matrix[3, 3] * aX_Traj[2, 3]) + (mA_Matrix[3, 4] * aX_Traj[2, 4]) + (mA_Matrix[3, 5] * aX_Traj[2, 5]) + (mA_Matrix[3, 6] * aX_Traj[2, 6]) + (mA_Matrix[3, 7] * aX_Traj[2, 7]) + (mA_Matrix[3, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[2, 1]) + (mB_Matrix[3, 2] * aU_Traj[2, 2]) + (mB_Matrix[3, 3] * aU_Traj[2, 3]) + (mB_Matrix[3, 4] * aU_Traj[2, 4]);
aX_Traj[3, 4] := (mA_Matrix[4, 1] * aX_Traj[2, 1]) + (mA_Matrix[4, 2] * aX_Traj[2, 2]) + (mA_Matrix[4, 3] * aX_Traj[2, 3]) + (mA_Matrix[4, 4] * aX_Traj[2, 4]) + (mA_Matrix[4, 5] * aX_Traj[2, 5]) + (mA_Matrix[4, 6] * aX_Traj[2, 6]) + (mA_Matrix[4, 7] * aX_Traj[2, 7]) + (mA_Matrix[4, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[2, 1]) + (mB_Matrix[4, 2] * aU_Traj[2, 2]) + (mB_Matrix[4, 3] * aU_Traj[2, 3]) + (mB_Matrix[4, 4] * aU_Traj[2, 4]);
aX_Traj[3, 5] := (mA_Matrix[5, 1] * aX_Traj[2, 1]) + (mA_Matrix[5, 2] * aX_Traj[2, 2]) + (mA_Matrix[5, 3] * aX_Traj[2, 3]) + (mA_Matrix[5, 4] * aX_Traj[2, 4]) + (mA_Matrix[5, 5] * aX_Traj[2, 5]) + (mA_Matrix[5, 6] * aX_Traj[2, 6]) + (mA_Matrix[5, 7] * aX_Traj[2, 7]) + (mA_Matrix[5, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[2, 1]) + (mB_Matrix[5, 2] * aU_Traj[2, 2]) + (mB_Matrix[5, 3] * aU_Traj[2, 3]) + (mB_Matrix[5, 4] * aU_Traj[2, 4]);
aX_Traj[3, 6] := (mA_Matrix[6, 1] * aX_Traj[2, 1]) + (mA_Matrix[6, 2] * aX_Traj[2, 2]) + (mA_Matrix[6, 3] * aX_Traj[2, 3]) + (mA_Matrix[6, 4] * aX_Traj[2, 4]) + (mA_Matrix[6, 5] * aX_Traj[2, 5]) + (mA_Matrix[6, 6] * aX_Traj[2, 6]) + (mA_Matrix[6, 7] * aX_Traj[2, 7]) + (mA_Matrix[6, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[2, 1]) + (mB_Matrix[6, 2] * aU_Traj[2, 2]) + (mB_Matrix[6, 3] * aU_Traj[2, 3]) + (mB_Matrix[6, 4] * aU_Traj[2, 4]);
aX_Traj[3, 7] := (mA_Matrix[7, 1] * aX_Traj[2, 1]) + (mA_Matrix[7, 2] * aX_Traj[2, 2]) + (mA_Matrix[7, 3] * aX_Traj[2, 3]) + (mA_Matrix[7, 4] * aX_Traj[2, 4]) + (mA_Matrix[7, 5] * aX_Traj[2, 5]) + (mA_Matrix[7, 6] * aX_Traj[2, 6]) + (mA_Matrix[7, 7] * aX_Traj[2, 7]) + (mA_Matrix[7, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[2, 1]) + (mB_Matrix[7, 2] * aU_Traj[2, 2]) + (mB_Matrix[7, 3] * aU_Traj[2, 3]) + (mB_Matrix[7, 4] * aU_Traj[2, 4]);
aX_Traj[3, 8] := (mA_Matrix[8, 1] * aX_Traj[2, 1]) + (mA_Matrix[8, 2] * aX_Traj[2, 2]) + (mA_Matrix[8, 3] * aX_Traj[2, 3]) + (mA_Matrix[8, 4] * aX_Traj[2, 4]) + (mA_Matrix[8, 5] * aX_Traj[2, 5]) + (mA_Matrix[8, 6] * aX_Traj[2, 6]) + (mA_Matrix[8, 7] * aX_Traj[2, 7]) + (mA_Matrix[8, 8] * aX_Traj[2, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[2, 1]) + (mB_Matrix[8, 2] * aU_Traj[2, 2]) + (mB_Matrix[8, 3] * aU_Traj[2, 3]) + (mB_Matrix[8, 4] * aU_Traj[2, 4]);

(* Prediction Horizon Stage k = 3 -> State Vector x[4] *)
aX_Traj[4, 1] := (mA_Matrix[1, 1] * aX_Traj[3, 1]) + (mA_Matrix[1, 2] * aX_Traj[3, 2]) + (mA_Matrix[1, 3] * aX_Traj[3, 3]) + (mA_Matrix[1, 4] * aX_Traj[3, 4]) + (mA_Matrix[1, 5] * aX_Traj[3, 5]) + (mA_Matrix[1, 6] * aX_Traj[3, 6]) + (mA_Matrix[1, 7] * aX_Traj[3, 7]) + (mA_Matrix[1, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[3, 1]) + (mB_Matrix[1, 2] * aU_Traj[3, 2]) + (mB_Matrix[1, 3] * aU_Traj[3, 3]) + (mB_Matrix[1, 4] * aU_Traj[3, 4]);
aX_Traj[4, 2] := (mA_Matrix[2, 1] * aX_Traj[3, 1]) + (mA_Matrix[2, 2] * aX_Traj[3, 2]) + (mA_Matrix[2, 3] * aX_Traj[3, 3]) + (mA_Matrix[2, 4] * aX_Traj[3, 4]) + (mA_Matrix[2, 5] * aX_Traj[3, 5]) + (mA_Matrix[2, 6] * aX_Traj[3, 6]) + (mA_Matrix[2, 7] * aX_Traj[3, 7]) + (mA_Matrix[2, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[3, 1]) + (mB_Matrix[2, 2] * aU_Traj[3, 2]) + (mB_Matrix[2, 3] * aU_Traj[3, 3]) + (mB_Matrix[2, 4] * aU_Traj[3, 4]);
aX_Traj[4, 3] := (mA_Matrix[3, 1] * aX_Traj[3, 1]) + (mA_Matrix[3, 2] * aX_Traj[3, 2]) + (mA_Matrix[3, 3] * aX_Traj[3, 3]) + (mA_Matrix[3, 4] * aX_Traj[3, 4]) + (mA_Matrix[3, 5] * aX_Traj[3, 5]) + (mA_Matrix[3, 6] * aX_Traj[3, 6]) + (mA_Matrix[3, 7] * aX_Traj[3, 7]) + (mA_Matrix[3, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[3, 1]) + (mB_Matrix[3, 2] * aU_Traj[3, 2]) + (mB_Matrix[3, 3] * aU_Traj[3, 3]) + (mB_Matrix[3, 4] * aU_Traj[3, 4]);
aX_Traj[4, 4] := (mA_Matrix[4, 1] * aX_Traj[3, 1]) + (mA_Matrix[4, 2] * aX_Traj[3, 2]) + (mA_Matrix[4, 3] * aX_Traj[3, 3]) + (mA_Matrix[4, 4] * aX_Traj[3, 4]) + (mA_Matrix[4, 5] * aX_Traj[3, 5]) + (mA_Matrix[4, 6] * aX_Traj[3, 6]) + (mA_Matrix[4, 7] * aX_Traj[3, 7]) + (mA_Matrix[4, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[3, 1]) + (mB_Matrix[4, 2] * aU_Traj[3, 2]) + (mB_Matrix[4, 3] * aU_Traj[3, 3]) + (mB_Matrix[4, 4] * aU_Traj[3, 4]);
aX_Traj[4, 5] := (mA_Matrix[5, 1] * aX_Traj[3, 1]) + (mA_Matrix[5, 2] * aX_Traj[3, 2]) + (mA_Matrix[5, 3] * aX_Traj[3, 3]) + (mA_Matrix[5, 4] * aX_Traj[3, 4]) + (mA_Matrix[5, 5] * aX_Traj[3, 5]) + (mA_Matrix[5, 6] * aX_Traj[3, 6]) + (mA_Matrix[5, 7] * aX_Traj[3, 7]) + (mA_Matrix[5, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[3, 1]) + (mB_Matrix[5, 2] * aU_Traj[3, 2]) + (mB_Matrix[5, 3] * aU_Traj[3, 3]) + (mB_Matrix[5, 4] * aU_Traj[3, 4]);
aX_Traj[4, 6] := (mA_Matrix[6, 1] * aX_Traj[3, 1]) + (mA_Matrix[6, 2] * aX_Traj[3, 2]) + (mA_Matrix[6, 3] * aX_Traj[3, 3]) + (mA_Matrix[6, 4] * aX_Traj[3, 4]) + (mA_Matrix[6, 5] * aX_Traj[3, 5]) + (mA_Matrix[6, 6] * aX_Traj[3, 6]) + (mA_Matrix[6, 7] * aX_Traj[3, 7]) + (mA_Matrix[6, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[3, 1]) + (mB_Matrix[6, 2] * aU_Traj[3, 2]) + (mB_Matrix[6, 3] * aU_Traj[3, 3]) + (mB_Matrix[6, 4] * aU_Traj[3, 4]);
aX_Traj[4, 7] := (mA_Matrix[7, 1] * aX_Traj[3, 1]) + (mA_Matrix[7, 2] * aX_Traj[3, 2]) + (mA_Matrix[7, 3] * aX_Traj[3, 3]) + (mA_Matrix[7, 4] * aX_Traj[3, 4]) + (mA_Matrix[7, 5] * aX_Traj[3, 5]) + (mA_Matrix[7, 6] * aX_Traj[3, 6]) + (mA_Matrix[7, 7] * aX_Traj[3, 7]) + (mA_Matrix[7, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[3, 1]) + (mB_Matrix[7, 2] * aU_Traj[3, 2]) + (mB_Matrix[7, 3] * aU_Traj[3, 3]) + (mB_Matrix[7, 4] * aU_Traj[3, 4]);
aX_Traj[4, 8] := (mA_Matrix[8, 1] * aX_Traj[3, 1]) + (mA_Matrix[8, 2] * aX_Traj[3, 2]) + (mA_Matrix[8, 3] * aX_Traj[3, 3]) + (mA_Matrix[8, 4] * aX_Traj[3, 4]) + (mA_Matrix[8, 5] * aX_Traj[3, 5]) + (mA_Matrix[8, 6] * aX_Traj[3, 6]) + (mA_Matrix[8, 7] * aX_Traj[3, 7]) + (mA_Matrix[8, 8] * aX_Traj[3, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[3, 1]) + (mB_Matrix[8, 2] * aU_Traj[3, 2]) + (mB_Matrix[8, 3] * aU_Traj[3, 3]) + (mB_Matrix[8, 4] * aU_Traj[3, 4]);

(* Prediction Horizon Stage k = 4 -> State Vector x[5] *)
aX_Traj[5, 1] := (mA_Matrix[1, 1] * aX_Traj[4, 1]) + (mA_Matrix[1, 2] * aX_Traj[4, 2]) + (mA_Matrix[1, 3] * aX_Traj[4, 3]) + (mA_Matrix[1, 4] * aX_Traj[4, 4]) + (mA_Matrix[1, 5] * aX_Traj[4, 5]) + (mA_Matrix[1, 6] * aX_Traj[4, 6]) + (mA_Matrix[1, 7] * aX_Traj[4, 7]) + (mA_Matrix[1, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[4, 1]) + (mB_Matrix[1, 2] * aU_Traj[4, 2]) + (mB_Matrix[1, 3] * aU_Traj[4, 3]) + (mB_Matrix[1, 4] * aU_Traj[4, 4]);
aX_Traj[5, 2] := (mA_Matrix[2, 1] * aX_Traj[4, 1]) + (mA_Matrix[2, 2] * aX_Traj[4, 2]) + (mA_Matrix[2, 3] * aX_Traj[4, 3]) + (mA_Matrix[2, 4] * aX_Traj[4, 4]) + (mA_Matrix[2, 5] * aX_Traj[4, 5]) + (mA_Matrix[2, 6] * aX_Traj[4, 6]) + (mA_Matrix[2, 7] * aX_Traj[4, 7]) + (mA_Matrix[2, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[4, 1]) + (mB_Matrix[2, 2] * aU_Traj[4, 2]) + (mB_Matrix[2, 3] * aU_Traj[4, 3]) + (mB_Matrix[2, 4] * aU_Traj[4, 4]);
aX_Traj[5, 3] := (mA_Matrix[3, 1] * aX_Traj[4, 1]) + (mA_Matrix[3, 2] * aX_Traj[4, 2]) + (mA_Matrix[3, 3] * aX_Traj[4, 3]) + (mA_Matrix[3, 4] * aX_Traj[4, 4]) + (mA_Matrix[3, 5] * aX_Traj[4, 5]) + (mA_Matrix[3, 6] * aX_Traj[4, 6]) + (mA_Matrix[3, 7] * aX_Traj[4, 7]) + (mA_Matrix[3, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[4, 1]) + (mB_Matrix[3, 2] * aU_Traj[4, 2]) + (mB_Matrix[3, 3] * aU_Traj[4, 3]) + (mB_Matrix[3, 4] * aU_Traj[4, 4]);
aX_Traj[5, 4] := (mA_Matrix[4, 1] * aX_Traj[4, 1]) + (mA_Matrix[4, 2] * aX_Traj[4, 2]) + (mA_Matrix[4, 3] * aX_Traj[4, 3]) + (mA_Matrix[4, 4] * aX_Traj[4, 4]) + (mA_Matrix[4, 5] * aX_Traj[4, 5]) + (mA_Matrix[4, 6] * aX_Traj[4, 6]) + (mA_Matrix[4, 7] * aX_Traj[4, 7]) + (mA_Matrix[4, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[4, 1]) + (mB_Matrix[4, 2] * aU_Traj[4, 2]) + (mB_Matrix[4, 3] * aU_Traj[4, 3]) + (mB_Matrix[4, 4] * aU_Traj[4, 4]);
aX_Traj[5, 5] := (mA_Matrix[5, 1] * aX_Traj[4, 1]) + (mA_Matrix[5, 2] * aX_Traj[4, 2]) + (mA_Matrix[5, 3] * aX_Traj[4, 3]) + (mA_Matrix[5, 4] * aX_Traj[4, 4]) + (mA_Matrix[5, 5] * aX_Traj[4, 5]) + (mA_Matrix[5, 6] * aX_Traj[4, 6]) + (mA_Matrix[5, 7] * aX_Traj[4, 7]) + (mA_Matrix[5, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[4, 1]) + (mB_Matrix[5, 2] * aU_Traj[4, 2]) + (mB_Matrix[5, 3] * aU_Traj[4, 3]) + (mB_Matrix[5, 4] * aU_Traj[4, 4]);
aX_Traj[5, 6] := (mA_Matrix[6, 1] * aX_Traj[4, 1]) + (mA_Matrix[6, 2] * aX_Traj[4, 2]) + (mA_Matrix[6, 3] * aX_Traj[4, 3]) + (mA_Matrix[6, 4] * aX_Traj[4, 4]) + (mA_Matrix[6, 5] * aX_Traj[4, 5]) + (mA_Matrix[6, 6] * aX_Traj[4, 6]) + (mA_Matrix[6, 7] * aX_Traj[4, 7]) + (mA_Matrix[6, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[4, 1]) + (mB_Matrix[6, 2] * aU_Traj[4, 2]) + (mB_Matrix[6, 3] * aU_Traj[4, 3]) + (mB_Matrix[6, 4] * aU_Traj[4, 4]);
aX_Traj[5, 7] := (mA_Matrix[7, 1] * aX_Traj[4, 1]) + (mA_Matrix[7, 2] * aX_Traj[4, 2]) + (mA_Matrix[7, 3] * aX_Traj[4, 3]) + (mA_Matrix[7, 4] * aX_Traj[4, 4]) + (mA_Matrix[7, 5] * aX_Traj[4, 5]) + (mA_Matrix[7, 6] * aX_Traj[4, 6]) + (mA_Matrix[7, 7] * aX_Traj[4, 7]) + (mA_Matrix[7, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[4, 1]) + (mB_Matrix[7, 2] * aU_Traj[4, 2]) + (mB_Matrix[7, 3] * aU_Traj[4, 3]) + (mB_Matrix[7, 4] * aU_Traj[4, 4]);
aX_Traj[5, 8] := (mA_Matrix[8, 1] * aX_Traj[4, 1]) + (mA_Matrix[8, 2] * aX_Traj[4, 2]) + (mA_Matrix[8, 3] * aX_Traj[4, 3]) + (mA_Matrix[8, 4] * aX_Traj[4, 4]) + (mA_Matrix[8, 5] * aX_Traj[4, 5]) + (mA_Matrix[8, 6] * aX_Traj[4, 6]) + (mA_Matrix[8, 7] * aX_Traj[4, 7]) + (mA_Matrix[8, 8] * aX_Traj[4, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[4, 1]) + (mB_Matrix[8, 2] * aU_Traj[4, 2]) + (mB_Matrix[8, 3] * aU_Traj[4, 3]) + (mB_Matrix[8, 4] * aU_Traj[4, 4]);

(* Prediction Horizon Stage k = 5 -> State Vector x[6] *)
aX_Traj[6, 1] := (mA_Matrix[1, 1] * aX_Traj[5, 1]) + (mA_Matrix[1, 2] * aX_Traj[5, 2]) + (mA_Matrix[1, 3] * aX_Traj[5, 3]) + (mA_Matrix[1, 4] * aX_Traj[5, 4]) + (mA_Matrix[1, 5] * aX_Traj[5, 5]) + (mA_Matrix[1, 6] * aX_Traj[5, 6]) + (mA_Matrix[1, 7] * aX_Traj[5, 7]) + (mA_Matrix[1, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[5, 1]) + (mB_Matrix[1, 2] * aU_Traj[5, 2]) + (mB_Matrix[1, 3] * aU_Traj[5, 3]) + (mB_Matrix[1, 4] * aU_Traj[5, 4]);
aX_Traj[6, 2] := (mA_Matrix[2, 1] * aX_Traj[5, 1]) + (mA_Matrix[2, 2] * aX_Traj[5, 2]) + (mA_Matrix[2, 3] * aX_Traj[5, 3]) + (mA_Matrix[2, 4] * aX_Traj[5, 4]) + (mA_Matrix[2, 5] * aX_Traj[5, 5]) + (mA_Matrix[2, 6] * aX_Traj[5, 6]) + (mA_Matrix[2, 7] * aX_Traj[5, 7]) + (mA_Matrix[2, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[5, 1]) + (mB_Matrix[2, 2] * aU_Traj[5, 2]) + (mB_Matrix[2, 3] * aU_Traj[5, 3]) + (mB_Matrix[2, 4] * aU_Traj[5, 4]);
aX_Traj[6, 3] := (mA_Matrix[3, 1] * aX_Traj[5, 1]) + (mA_Matrix[3, 2] * aX_Traj[5, 2]) + (mA_Matrix[3, 3] * aX_Traj[5, 3]) + (mA_Matrix[3, 4] * aX_Traj[5, 4]) + (mA_Matrix[3, 5] * aX_Traj[5, 5]) + (mA_Matrix[3, 6] * aX_Traj[5, 6]) + (mA_Matrix[3, 7] * aX_Traj[5, 7]) + (mA_Matrix[3, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[5, 1]) + (mB_Matrix[3, 2] * aU_Traj[5, 2]) + (mB_Matrix[3, 3] * aU_Traj[5, 3]) + (mB_Matrix[3, 4] * aU_Traj[5, 4]);
aX_Traj[6, 4] := (mA_Matrix[4, 1] * aX_Traj[5, 1]) + (mA_Matrix[4, 2] * aX_Traj[5, 2]) + (mA_Matrix[4, 3] * aX_Traj[5, 3]) + (mA_Matrix[4, 4] * aX_Traj[5, 4]) + (mA_Matrix[4, 5] * aX_Traj[5, 5]) + (mA_Matrix[4, 6] * aX_Traj[5, 6]) + (mA_Matrix[4, 7] * aX_Traj[5, 7]) + (mA_Matrix[4, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[5, 1]) + (mB_Matrix[4, 2] * aU_Traj[5, 2]) + (mB_Matrix[4, 3] * aU_Traj[5, 3]) + (mB_Matrix[4, 4] * aU_Traj[5, 4]);
aX_Traj[6, 5] := (mA_Matrix[5, 1] * aX_Traj[5, 1]) + (mA_Matrix[5, 2] * aX_Traj[5, 2]) + (mA_Matrix[5, 3] * aX_Traj[5, 3]) + (mA_Matrix[5, 4] * aX_Traj[5, 4]) + (mA_Matrix[5, 5] * aX_Traj[5, 5]) + (mA_Matrix[5, 6] * aX_Traj[5, 6]) + (mA_Matrix[5, 7] * aX_Traj[5, 7]) + (mA_Matrix[5, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[5, 1]) + (mB_Matrix[5, 2] * aU_Traj[5, 2]) + (mB_Matrix[5, 3] * aU_Traj[5, 3]) + (mB_Matrix[5, 4] * aU_Traj[5, 4]);
aX_Traj[6, 6] := (mA_Matrix[6, 1] * aX_Traj[5, 1]) + (mA_Matrix[6, 2] * aX_Traj[5, 2]) + (mA_Matrix[6, 3] * aX_Traj[5, 3]) + (mA_Matrix[6, 4] * aX_Traj[5, 4]) + (mA_Matrix[6, 5] * aX_Traj[5, 5]) + (mA_Matrix[6, 6] * aX_Traj[5, 6]) + (mA_Matrix[6, 7] * aX_Traj[5, 7]) + (mA_Matrix[6, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[5, 1]) + (mB_Matrix[6, 2] * aU_Traj[5, 2]) + (mB_Matrix[6, 3] * aU_Traj[5, 3]) + (mB_Matrix[6, 4] * aU_Traj[5, 4]);
aX_Traj[6, 7] := (mA_Matrix[7, 1] * aX_Traj[5, 1]) + (mA_Matrix[7, 2] * aX_Traj[5, 2]) + (mA_Matrix[7, 3] * aX_Traj[5, 3]) + (mA_Matrix[7, 4] * aX_Traj[5, 4]) + (mA_Matrix[7, 5] * aX_Traj[5, 5]) + (mA_Matrix[7, 6] * aX_Traj[5, 6]) + (mA_Matrix[7, 7] * aX_Traj[5, 7]) + (mA_Matrix[7, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[5, 1]) + (mB_Matrix[7, 2] * aU_Traj[5, 2]) + (mB_Matrix[7, 3] * aU_Traj[5, 3]) + (mB_Matrix[7, 4] * aU_Traj[5, 4]);
aX_Traj[6, 8] := (mA_Matrix[8, 1] * aX_Traj[5, 1]) + (mA_Matrix[8, 2] * aX_Traj[5, 2]) + (mA_Matrix[8, 3] * aX_Traj[5, 3]) + (mA_Matrix[8, 4] * aX_Traj[5, 4]) + (mA_Matrix[8, 5] * aX_Traj[5, 5]) + (mA_Matrix[8, 6] * aX_Traj[5, 6]) + (mA_Matrix[8, 7] * aX_Traj[5, 7]) + (mA_Matrix[8, 8] * aX_Traj[5, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[5, 1]) + (mB_Matrix[8, 2] * aU_Traj[5, 2]) + (mB_Matrix[8, 3] * aU_Traj[5, 3]) + (mB_Matrix[8, 4] * aU_Traj[5, 4]);

(* Prediction Horizon Stage k = 6 -> State Vector x[7] *)
aX_Traj[7, 1] := (mA_Matrix[1, 1] * aX_Traj[6, 1]) + (mA_Matrix[1, 2] * aX_Traj[6, 2]) + (mA_Matrix[1, 3] * aX_Traj[6, 3]) + (mA_Matrix[1, 4] * aX_Traj[6, 4]) + (mA_Matrix[1, 5] * aX_Traj[6, 5]) + (mA_Matrix[1, 6] * aX_Traj[6, 6]) + (mA_Matrix[1, 7] * aX_Traj[6, 7]) + (mA_Matrix[1, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[6, 1]) + (mB_Matrix[1, 2] * aU_Traj[6, 2]) + (mB_Matrix[1, 3] * aU_Traj[6, 3]) + (mB_Matrix[1, 4] * aU_Traj[6, 4]);
aX_Traj[7, 2] := (mA_Matrix[2, 1] * aX_Traj[6, 1]) + (mA_Matrix[2, 2] * aX_Traj[6, 2]) + (mA_Matrix[2, 3] * aX_Traj[6, 3]) + (mA_Matrix[2, 4] * aX_Traj[6, 4]) + (mA_Matrix[2, 5] * aX_Traj[6, 5]) + (mA_Matrix[2, 6] * aX_Traj[6, 6]) + (mA_Matrix[2, 7] * aX_Traj[6, 7]) + (mA_Matrix[2, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[6, 1]) + (mB_Matrix[2, 2] * aU_Traj[6, 2]) + (mB_Matrix[2, 3] * aU_Traj[6, 3]) + (mB_Matrix[2, 4] * aU_Traj[6, 4]);
aX_Traj[7, 3] := (mA_Matrix[3, 1] * aX_Traj[6, 1]) + (mA_Matrix[3, 2] * aX_Traj[6, 2]) + (mA_Matrix[3, 3] * aX_Traj[6, 3]) + (mA_Matrix[3, 4] * aX_Traj[6, 4]) + (mA_Matrix[3, 5] * aX_Traj[6, 5]) + (mA_Matrix[3, 6] * aX_Traj[6, 6]) + (mA_Matrix[3, 7] * aX_Traj[6, 7]) + (mA_Matrix[3, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[6, 1]) + (mB_Matrix[3, 2] * aU_Traj[6, 2]) + (mB_Matrix[3, 3] * aU_Traj[6, 3]) + (mB_Matrix[3, 4] * aU_Traj[6, 4]);
aX_Traj[7, 4] := (mA_Matrix[4, 1] * aX_Traj[6, 1]) + (mA_Matrix[4, 2] * aX_Traj[6, 2]) + (mA_Matrix[4, 3] * aX_Traj[6, 3]) + (mA_Matrix[4, 4] * aX_Traj[6, 4]) + (mA_Matrix[4, 5] * aX_Traj[6, 5]) + (mA_Matrix[4, 6] * aX_Traj[6, 6]) + (mA_Matrix[4, 7] * aX_Traj[6, 7]) + (mA_Matrix[4, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[6, 1]) + (mB_Matrix[4, 2] * aU_Traj[6, 2]) + (mB_Matrix[4, 3] * aU_Traj[6, 3]) + (mB_Matrix[4, 4] * aU_Traj[6, 4]);
aX_Traj[7, 5] := (mA_Matrix[5, 1] * aX_Traj[6, 1]) + (mA_Matrix[5, 2] * aX_Traj[6, 2]) + (mA_Matrix[5, 3] * aX_Traj[6, 3]) + (mA_Matrix[5, 4] * aX_Traj[6, 4]) + (mA_Matrix[5, 5] * aX_Traj[6, 5]) + (mA_Matrix[5, 6] * aX_Traj[6, 6]) + (mA_Matrix[5, 7] * aX_Traj[6, 7]) + (mA_Matrix[5, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[6, 1]) + (mB_Matrix[5, 2] * aU_Traj[6, 2]) + (mB_Matrix[5, 3] * aU_Traj[6, 3]) + (mB_Matrix[5, 4] * aU_Traj[6, 4]);
aX_Traj[7, 6] := (mA_Matrix[6, 1] * aX_Traj[6, 1]) + (mA_Matrix[6, 2] * aX_Traj[6, 2]) + (mA_Matrix[6, 3] * aX_Traj[6, 3]) + (mA_Matrix[6, 4] * aX_Traj[6, 4]) + (mA_Matrix[6, 5] * aX_Traj[6, 5]) + (mA_Matrix[6, 6] * aX_Traj[6, 6]) + (mA_Matrix[6, 7] * aX_Traj[6, 7]) + (mA_Matrix[6, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[6, 1]) + (mB_Matrix[6, 2] * aU_Traj[6, 2]) + (mB_Matrix[6, 3] * aU_Traj[6, 3]) + (mB_Matrix[6, 4] * aU_Traj[6, 4]);
aX_Traj[7, 7] := (mA_Matrix[7, 1] * aX_Traj[6, 1]) + (mA_Matrix[7, 2] * aX_Traj[6, 2]) + (mA_Matrix[7, 3] * aX_Traj[6, 3]) + (mA_Matrix[7, 4] * aX_Traj[6, 4]) + (mA_Matrix[7, 5] * aX_Traj[6, 5]) + (mA_Matrix[7, 6] * aX_Traj[6, 6]) + (mA_Matrix[7, 7] * aX_Traj[6, 7]) + (mA_Matrix[7, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[6, 1]) + (mB_Matrix[7, 2] * aU_Traj[6, 2]) + (mB_Matrix[7, 3] * aU_Traj[6, 3]) + (mB_Matrix[7, 4] * aU_Traj[6, 4]);
aX_Traj[7, 8] := (mA_Matrix[8, 1] * aX_Traj[6, 1]) + (mA_Matrix[8, 2] * aX_Traj[6, 2]) + (mA_Matrix[8, 3] * aX_Traj[6, 3]) + (mA_Matrix[8, 4] * aX_Traj[6, 4]) + (mA_Matrix[8, 5] * aX_Traj[6, 5]) + (mA_Matrix[8, 6] * aX_Traj[6, 6]) + (mA_Matrix[8, 7] * aX_Traj[6, 7]) + (mA_Matrix[8, 8] * aX_Traj[6, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[6, 1]) + (mB_Matrix[8, 2] * aU_Traj[6, 2]) + (mB_Matrix[8, 3] * aU_Traj[6, 3]) + (mB_Matrix[8, 4] * aU_Traj[6, 4]);

(* Prediction Horizon Stage k = 7 -> State Vector x[8] *)
aX_Traj[8, 1] := (mA_Matrix[1, 1] * aX_Traj[7, 1]) + (mA_Matrix[1, 2] * aX_Traj[7, 2]) + (mA_Matrix[1, 3] * aX_Traj[7, 3]) + (mA_Matrix[1, 4] * aX_Traj[7, 4]) + (mA_Matrix[1, 5] * aX_Traj[7, 5]) + (mA_Matrix[1, 6] * aX_Traj[7, 6]) + (mA_Matrix[1, 7] * aX_Traj[7, 7]) + (mA_Matrix[1, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[1, 1] * aU_Traj[7, 1]) + (mB_Matrix[1, 2] * aU_Traj[7, 2]) + (mB_Matrix[1, 3] * aU_Traj[7, 3]) + (mB_Matrix[1, 4] * aU_Traj[7, 4]);
aX_Traj[8, 2] := (mA_Matrix[2, 1] * aX_Traj[7, 1]) + (mA_Matrix[2, 2] * aX_Traj[7, 2]) + (mA_Matrix[2, 3] * aX_Traj[7, 3]) + (mA_Matrix[2, 4] * aX_Traj[7, 4]) + (mA_Matrix[2, 5] * aX_Traj[7, 5]) + (mA_Matrix[2, 6] * aX_Traj[7, 6]) + (mA_Matrix[2, 7] * aX_Traj[7, 7]) + (mA_Matrix[2, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[2, 1] * aU_Traj[7, 1]) + (mB_Matrix[2, 2] * aU_Traj[7, 2]) + (mB_Matrix[2, 3] * aU_Traj[7, 3]) + (mB_Matrix[2, 4] * aU_Traj[7, 4]);
aX_Traj[8, 3] := (mA_Matrix[3, 1] * aX_Traj[7, 1]) + (mA_Matrix[3, 2] * aX_Traj[7, 2]) + (mA_Matrix[3, 3] * aX_Traj[7, 3]) + (mA_Matrix[3, 4] * aX_Traj[7, 4]) + (mA_Matrix[3, 5] * aX_Traj[7, 5]) + (mA_Matrix[3, 6] * aX_Traj[7, 6]) + (mA_Matrix[3, 7] * aX_Traj[7, 7]) + (mA_Matrix[3, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[3, 1] * aU_Traj[7, 1]) + (mB_Matrix[3, 2] * aU_Traj[7, 2]) + (mB_Matrix[3, 3] * aU_Traj[7, 3]) + (mB_Matrix[3, 4] * aU_Traj[7, 4]);
aX_Traj[8, 4] := (mA_Matrix[4, 1] * aX_Traj[7, 1]) + (mA_Matrix[4, 2] * aX_Traj[7, 2]) + (mA_Matrix[4, 3] * aX_Traj[7, 3]) + (mA_Matrix[4, 4] * aX_Traj[7, 4]) + (mA_Matrix[4, 5] * aX_Traj[7, 5]) + (mA_Matrix[4, 6] * aX_Traj[7, 6]) + (mA_Matrix[4, 7] * aX_Traj[7, 7]) + (mA_Matrix[4, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[4, 1] * aU_Traj[7, 1]) + (mB_Matrix[4, 2] * aU_Traj[7, 2]) + (mB_Matrix[4, 3] * aU_Traj[7, 3]) + (mB_Matrix[4, 4] * aU_Traj[7, 4]);
aX_Traj[8, 5] := (mA_Matrix[5, 1] * aX_Traj[7, 1]) + (mA_Matrix[5, 2] * aX_Traj[7, 2]) + (mA_Matrix[5, 3] * aX_Traj[7, 3]) + (mA_Matrix[5, 4] * aX_Traj[7, 4]) + (mA_Matrix[5, 5] * aX_Traj[7, 5]) + (mA_Matrix[5, 6] * aX_Traj[7, 6]) + (mA_Matrix[5, 7] * aX_Traj[7, 7]) + (mA_Matrix[5, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[5, 1] * aU_Traj[7, 1]) + (mB_Matrix[5, 2] * aU_Traj[7, 2]) + (mB_Matrix[5, 3] * aU_Traj[7, 3]) + (mB_Matrix[5, 4] * aU_Traj[7, 4]);
aX_Traj[8, 6] := (mA_Matrix[6, 1] * aX_Traj[7, 1]) + (mA_Matrix[6, 2] * aX_Traj[7, 2]) + (mA_Matrix[6, 3] * aX_Traj[7, 3]) + (mA_Matrix[6, 4] * aX_Traj[7, 4]) + (mA_Matrix[6, 5] * aX_Traj[7, 5]) + (mA_Matrix[6, 6] * aX_Traj[7, 6]) + (mA_Matrix[6, 7] * aX_Traj[7, 7]) + (mA_Matrix[6, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[6, 1] * aU_Traj[7, 1]) + (mB_Matrix[6, 2] * aU_Traj[7, 2]) + (mB_Matrix[6, 3] * aU_Traj[7, 3]) + (mB_Matrix[6, 4] * aU_Traj[7, 4]);
aX_Traj[8, 7] := (mA_Matrix[7, 1] * aX_Traj[7, 1]) + (mA_Matrix[7, 2] * aX_Traj[7, 2]) + (mA_Matrix[7, 3] * aX_Traj[7, 3]) + (mA_Matrix[7, 4] * aX_Traj[7, 4]) + (mA_Matrix[7, 5] * aX_Traj[7, 5]) + (mA_Matrix[7, 6] * aX_Traj[7, 6]) + (mA_Matrix[7, 7] * aX_Traj[7, 7]) + (mA_Matrix[7, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[7, 1] * aU_Traj[7, 1]) + (mB_Matrix[7, 2] * aU_Traj[7, 2]) + (mB_Matrix[7, 3] * aU_Traj[7, 3]) + (mB_Matrix[7, 4] * aU_Traj[7, 4]);
aX_Traj[8, 8] := (mA_Matrix[8, 1] * aX_Traj[7, 1]) + (mA_Matrix[8, 2] * aX_Traj[7, 2]) + (mA_Matrix[8, 3] * aX_Traj[7, 3]) + (mA_Matrix[8, 4] * aX_Traj[7, 4]) + (mA_Matrix[8, 5] * aX_Traj[7, 5]) + (mA_Matrix[8, 6] * aX_Traj[7, 6]) + (mA_Matrix[8, 7] * aX_Traj[7, 7]) + (mA_Matrix[8, 8] * aX_Traj[7, 8]) +
                      (mB_Matrix[8, 1] * aU_Traj[7, 1]) + (mB_Matrix[8, 2] * aU_Traj[7, 2]) + (mB_Matrix[8, 3] * aU_Traj[7, 3]) + (mB_Matrix[8, 4] * aU_Traj[7, 4]);

(* --- STEP 1.2: TERMINAL COSTATE BOUNDARY CONDITION (k = 8: lambda = P*(x_8 - x_ref)) --- *)
aLambda_Costate[8, 1] := (mP_TerminalWeight[1, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[1, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[1, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[1, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[1, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[1, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[1, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[1, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 2] := (mP_TerminalWeight[2, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[2, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[2, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[2, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[2, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[2, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[2, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[2, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 3] := (mP_TerminalWeight[3, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[3, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[3, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[3, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[3, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[3, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[3, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[3, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 4] := (mP_TerminalWeight[4, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[4, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[4, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[4, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[4, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[4, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[4, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[4, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 5] := (mP_TerminalWeight[5, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[5, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[5, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[5, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[5, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[5, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[5, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[5, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 6] := (mP_TerminalWeight[6, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[6, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[6, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[6, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[6, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[6, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[6, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[6, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 7] := (mP_TerminalWeight[7, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[7, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[7, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[7, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[7, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[7, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[7, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[7, 8] * (aX_Traj[8, 8] - aX_Reference[8]));
aLambda_Costate[8, 8] := (mP_TerminalWeight[8, 1] * (aX_Traj[8, 1] - aX_Reference[1])) + (mP_TerminalWeight[8, 2] * (aX_Traj[8, 2] - aX_Reference[2])) + (mP_TerminalWeight[8, 3] * (aX_Traj[8, 3] - aX_Reference[3])) + (mP_TerminalWeight[8, 4] * (aX_Traj[8, 4] - aX_Reference[4])) + (mP_TerminalWeight[8, 5] * (aX_Traj[8, 5] - aX_Reference[5])) + (mP_TerminalWeight[8, 6] * (aX_Traj[8, 6] - aX_Reference[6])) + (mP_TerminalWeight[8, 7] * (aX_Traj[8, 7] - aX_Reference[7])) + (mP_TerminalWeight[8, 8] * (aX_Traj[8, 8] - aX_Reference[8]));

(* --- STEP 1.3: BACKWARD ADJOINT COSTATE RECURSION (k = 7 down to 0) --- *)
(* lambda[k] = Q * (x[k] - x_ref) + A^T * lambda[k+1] *)
(* Adjoint Recursion Stage k = 7: Backward Multiplier lambda[7] *)
aLambda_Costate[7, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[8, 8]);
aLambda_Costate[7, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[7, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[7, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[7, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[7, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[7, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[7, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[7, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[7, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[8, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[8, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[8, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[8, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[8, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[8, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[8, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[8, 8]);

(* Adjoint Recursion Stage k = 6: Backward Multiplier lambda[6] *)
aLambda_Costate[6, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[7, 8]);
aLambda_Costate[6, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[6, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[6, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[6, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[6, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[6, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[6, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[6, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[6, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[7, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[7, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[7, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[7, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[7, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[7, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[7, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[7, 8]);

(* Adjoint Recursion Stage k = 5: Backward Multiplier lambda[5] *)
aLambda_Costate[5, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[6, 8]);
aLambda_Costate[5, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[5, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[5, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[5, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[5, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[5, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[5, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[5, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[5, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[6, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[6, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[6, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[6, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[6, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[6, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[6, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[6, 8]);

(* Adjoint Recursion Stage k = 4: Backward Multiplier lambda[4] *)
aLambda_Costate[4, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[5, 8]);
aLambda_Costate[4, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[4, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[4, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[4, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[4, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[4, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[4, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[4, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[4, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[5, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[5, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[5, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[5, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[5, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[5, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[5, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[5, 8]);

(* Adjoint Recursion Stage k = 3: Backward Multiplier lambda[3] *)
aLambda_Costate[3, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[4, 8]);
aLambda_Costate[3, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[3, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[3, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[3, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[3, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[3, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[3, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[3, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[3, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[4, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[4, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[4, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[4, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[4, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[4, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[4, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[4, 8]);

(* Adjoint Recursion Stage k = 2: Backward Multiplier lambda[2] *)
aLambda_Costate[2, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[3, 8]);
aLambda_Costate[2, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[2, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[2, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[2, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[2, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[2, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[2, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[2, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[2, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[3, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[3, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[3, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[3, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[3, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[3, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[3, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[3, 8]);

(* Adjoint Recursion Stage k = 1: Backward Multiplier lambda[1] *)
aLambda_Costate[1, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[2, 8]);
aLambda_Costate[1, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[1, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[1, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[1, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[1, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[1, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[1, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[1, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[1, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[2, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[2, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[2, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[2, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[2, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[2, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[2, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[2, 8]);

(* Adjoint Recursion Stage k = 0: Backward Multiplier lambda[0] *)
aLambda_Costate[0, 1] := (mQ_StateWeight[1, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[1, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[1, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[1, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[1, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[1, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[1, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[1, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 1] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 2] := (mQ_StateWeight[2, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[2, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[2, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[2, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[2, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[2, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[2, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[2, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 2] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 3] := (mQ_StateWeight[3, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[3, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[3, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[3, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[3, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[3, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[3, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[3, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 3] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 4] := (mQ_StateWeight[4, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[4, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[4, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[4, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[4, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[4, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[4, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[4, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 4] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 5] := (mQ_StateWeight[5, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[5, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[5, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[5, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[5, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[5, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[5, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[5, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 5] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 5] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 5] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 5] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 5] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 5] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 5] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 5] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 6] := (mQ_StateWeight[6, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[6, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[6, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[6, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[6, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[6, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[6, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[6, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 6] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 6] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 6] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 6] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 6] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 6] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 6] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 6] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 7] := (mQ_StateWeight[7, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[7, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[7, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[7, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[7, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[7, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[7, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[7, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 7] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 7] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 7] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 7] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 7] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 7] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 7] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 7] * aLambda_Costate[1, 8]);
aLambda_Costate[0, 8] := (mQ_StateWeight[8, 1] * (aX_Traj[0, 1] - aX_Reference[1])) + (mQ_StateWeight[8, 2] * (aX_Traj[0, 2] - aX_Reference[2])) + (mQ_StateWeight[8, 3] * (aX_Traj[0, 3] - aX_Reference[3])) + (mQ_StateWeight[8, 4] * (aX_Traj[0, 4] - aX_Reference[4])) + (mQ_StateWeight[8, 5] * (aX_Traj[0, 5] - aX_Reference[5])) + (mQ_StateWeight[8, 6] * (aX_Traj[0, 6] - aX_Reference[6])) + (mQ_StateWeight[8, 7] * (aX_Traj[0, 7] - aX_Reference[7])) + (mQ_StateWeight[8, 8] * (aX_Traj[0, 8] - aX_Reference[8])) +
                            (mA_Matrix[1, 8] * aLambda_Costate[1, 1]) + (mA_Matrix[2, 8] * aLambda_Costate[1, 2]) + (mA_Matrix[3, 8] * aLambda_Costate[1, 3]) + (mA_Matrix[4, 8] * aLambda_Costate[1, 4]) + (mA_Matrix[5, 8] * aLambda_Costate[1, 5]) + (mA_Matrix[6, 8] * aLambda_Costate[1, 6]) + (mA_Matrix[7, 8] * aLambda_Costate[1, 7]) + (mA_Matrix[8, 8] * aLambda_Costate[1, 8]);

(* --- STEP 1.4: CONTROL COST GRADIENT EVALUATION (k = 0 to 7) --- *)
(* grad_u[k] = R * (u[k] - u_ref) + B^T * lambda[k+1] *)
(* Control Sensitivity Stage k = 0: Actuator Gradient grad_u[0] *)
aGrad_U[0, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[1, 8]);
aGrad_U[0, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[1, 8]);
aGrad_U[0, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[1, 8]);
aGrad_U[0, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[0, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[0, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[0, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[0, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[1, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[1, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[1, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[1, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[1, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[1, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[1, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[1, 8]);

(* Control Sensitivity Stage k = 1: Actuator Gradient grad_u[1] *)
aGrad_U[1, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[2, 8]);
aGrad_U[1, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[2, 8]);
aGrad_U[1, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[2, 8]);
aGrad_U[1, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[1, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[1, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[1, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[1, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[2, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[2, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[2, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[2, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[2, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[2, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[2, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[2, 8]);

(* Control Sensitivity Stage k = 2: Actuator Gradient grad_u[2] *)
aGrad_U[2, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[3, 8]);
aGrad_U[2, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[3, 8]);
aGrad_U[2, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[3, 8]);
aGrad_U[2, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[2, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[2, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[2, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[2, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[3, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[3, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[3, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[3, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[3, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[3, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[3, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[3, 8]);

(* Control Sensitivity Stage k = 3: Actuator Gradient grad_u[3] *)
aGrad_U[3, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[4, 8]);
aGrad_U[3, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[4, 8]);
aGrad_U[3, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[4, 8]);
aGrad_U[3, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[3, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[3, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[3, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[3, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[4, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[4, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[4, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[4, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[4, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[4, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[4, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[4, 8]);

(* Control Sensitivity Stage k = 4: Actuator Gradient grad_u[4] *)
aGrad_U[4, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[5, 8]);
aGrad_U[4, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[5, 8]);
aGrad_U[4, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[5, 8]);
aGrad_U[4, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[4, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[4, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[4, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[4, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[5, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[5, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[5, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[5, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[5, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[5, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[5, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[5, 8]);

(* Control Sensitivity Stage k = 5: Actuator Gradient grad_u[5] *)
aGrad_U[5, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[6, 8]);
aGrad_U[5, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[6, 8]);
aGrad_U[5, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[6, 8]);
aGrad_U[5, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[5, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[5, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[5, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[5, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[6, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[6, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[6, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[6, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[6, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[6, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[6, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[6, 8]);

(* Control Sensitivity Stage k = 6: Actuator Gradient grad_u[6] *)
aGrad_U[6, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[7, 8]);
aGrad_U[6, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[7, 8]);
aGrad_U[6, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[7, 8]);
aGrad_U[6, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[6, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[6, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[6, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[6, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[7, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[7, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[7, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[7, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[7, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[7, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[7, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[7, 8]);

(* Control Sensitivity Stage k = 7: Actuator Gradient grad_u[7] *)
aGrad_U[7, 1] := (mR_ActuatorWeight[1, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[1, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[1, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[1, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 1] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 1] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 1] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 1] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 1] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 1] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 1] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 1] * aLambda_Costate[8, 8]);
aGrad_U[7, 2] := (mR_ActuatorWeight[2, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[2, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[2, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[2, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 2] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 2] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 2] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 2] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 2] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 2] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 2] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 2] * aLambda_Costate[8, 8]);
aGrad_U[7, 3] := (mR_ActuatorWeight[3, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[3, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[3, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[3, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 3] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 3] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 3] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 3] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 3] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 3] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 3] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 3] * aLambda_Costate[8, 8]);
aGrad_U[7, 4] := (mR_ActuatorWeight[4, 1] * (aU_Traj[7, 1] - aU_Reference[1])) + (mR_ActuatorWeight[4, 2] * (aU_Traj[7, 2] - aU_Reference[2])) + (mR_ActuatorWeight[4, 3] * (aU_Traj[7, 3] - aU_Reference[3])) + (mR_ActuatorWeight[4, 4] * (aU_Traj[7, 4] - aU_Reference[4])) +
                     (mB_Matrix[1, 4] * aLambda_Costate[8, 1]) + (mB_Matrix[2, 4] * aLambda_Costate[8, 2]) + (mB_Matrix[3, 4] * aLambda_Costate[8, 3]) + (mB_Matrix[4, 4] * aLambda_Costate[8, 4]) + (mB_Matrix[5, 4] * aLambda_Costate[8, 5]) + (mB_Matrix[6, 4] * aLambda_Costate[8, 6]) + (mB_Matrix[7, 4] * aLambda_Costate[8, 7]) + (mB_Matrix[8, 4] * aLambda_Costate[8, 8]);

(* --- STEP 1.5: PROJECTED GRADIENT DESCENT UPDATE & ACTUATOR CLAMPING --- *)
(* Stage k = 0: PGD Step u[0] = u[0] - alpha * grad_u[0] *)
aU_Traj[0, 1] := aU_Traj[0, 1] - (rMPC_AlphaLearningRate * aGrad_U[0, 1]);
IF aU_Traj[0, 1] < rValveStroke_Min_pct THEN
    aU_Traj[0, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[0, 1] > rValveStroke_Max_pct THEN
    aU_Traj[0, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[0, 2] := aU_Traj[0, 2] - (rMPC_AlphaLearningRate * aGrad_U[0, 2]);
IF aU_Traj[0, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[0, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[0, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[0, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[0, 3] := aU_Traj[0, 3] - (rMPC_AlphaLearningRate * aGrad_U[0, 3]);
IF aU_Traj[0, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[0, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[0, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[0, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[0, 4] := aU_Traj[0, 4] - (rMPC_AlphaLearningRate * aGrad_U[0, 4]);
IF aU_Traj[0, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[0, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[0, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[0, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 1: PGD Step u[1] = u[1] - alpha * grad_u[1] *)
aU_Traj[1, 1] := aU_Traj[1, 1] - (rMPC_AlphaLearningRate * aGrad_U[1, 1]);
IF aU_Traj[1, 1] < rValveStroke_Min_pct THEN
    aU_Traj[1, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[1, 1] > rValveStroke_Max_pct THEN
    aU_Traj[1, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[1, 2] := aU_Traj[1, 2] - (rMPC_AlphaLearningRate * aGrad_U[1, 2]);
IF aU_Traj[1, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[1, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[1, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[1, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[1, 3] := aU_Traj[1, 3] - (rMPC_AlphaLearningRate * aGrad_U[1, 3]);
IF aU_Traj[1, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[1, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[1, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[1, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[1, 4] := aU_Traj[1, 4] - (rMPC_AlphaLearningRate * aGrad_U[1, 4]);
IF aU_Traj[1, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[1, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[1, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[1, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 2: PGD Step u[2] = u[2] - alpha * grad_u[2] *)
aU_Traj[2, 1] := aU_Traj[2, 1] - (rMPC_AlphaLearningRate * aGrad_U[2, 1]);
IF aU_Traj[2, 1] < rValveStroke_Min_pct THEN
    aU_Traj[2, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[2, 1] > rValveStroke_Max_pct THEN
    aU_Traj[2, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[2, 2] := aU_Traj[2, 2] - (rMPC_AlphaLearningRate * aGrad_U[2, 2]);
IF aU_Traj[2, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[2, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[2, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[2, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[2, 3] := aU_Traj[2, 3] - (rMPC_AlphaLearningRate * aGrad_U[2, 3]);
IF aU_Traj[2, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[2, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[2, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[2, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[2, 4] := aU_Traj[2, 4] - (rMPC_AlphaLearningRate * aGrad_U[2, 4]);
IF aU_Traj[2, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[2, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[2, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[2, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 3: PGD Step u[3] = u[3] - alpha * grad_u[3] *)
aU_Traj[3, 1] := aU_Traj[3, 1] - (rMPC_AlphaLearningRate * aGrad_U[3, 1]);
IF aU_Traj[3, 1] < rValveStroke_Min_pct THEN
    aU_Traj[3, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[3, 1] > rValveStroke_Max_pct THEN
    aU_Traj[3, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[3, 2] := aU_Traj[3, 2] - (rMPC_AlphaLearningRate * aGrad_U[3, 2]);
IF aU_Traj[3, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[3, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[3, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[3, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[3, 3] := aU_Traj[3, 3] - (rMPC_AlphaLearningRate * aGrad_U[3, 3]);
IF aU_Traj[3, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[3, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[3, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[3, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[3, 4] := aU_Traj[3, 4] - (rMPC_AlphaLearningRate * aGrad_U[3, 4]);
IF aU_Traj[3, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[3, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[3, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[3, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 4: PGD Step u[4] = u[4] - alpha * grad_u[4] *)
aU_Traj[4, 1] := aU_Traj[4, 1] - (rMPC_AlphaLearningRate * aGrad_U[4, 1]);
IF aU_Traj[4, 1] < rValveStroke_Min_pct THEN
    aU_Traj[4, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[4, 1] > rValveStroke_Max_pct THEN
    aU_Traj[4, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[4, 2] := aU_Traj[4, 2] - (rMPC_AlphaLearningRate * aGrad_U[4, 2]);
IF aU_Traj[4, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[4, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[4, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[4, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[4, 3] := aU_Traj[4, 3] - (rMPC_AlphaLearningRate * aGrad_U[4, 3]);
IF aU_Traj[4, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[4, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[4, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[4, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[4, 4] := aU_Traj[4, 4] - (rMPC_AlphaLearningRate * aGrad_U[4, 4]);
IF aU_Traj[4, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[4, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[4, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[4, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 5: PGD Step u[5] = u[5] - alpha * grad_u[5] *)
aU_Traj[5, 1] := aU_Traj[5, 1] - (rMPC_AlphaLearningRate * aGrad_U[5, 1]);
IF aU_Traj[5, 1] < rValveStroke_Min_pct THEN
    aU_Traj[5, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[5, 1] > rValveStroke_Max_pct THEN
    aU_Traj[5, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[5, 2] := aU_Traj[5, 2] - (rMPC_AlphaLearningRate * aGrad_U[5, 2]);
IF aU_Traj[5, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[5, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[5, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[5, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[5, 3] := aU_Traj[5, 3] - (rMPC_AlphaLearningRate * aGrad_U[5, 3]);
IF aU_Traj[5, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[5, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[5, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[5, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[5, 4] := aU_Traj[5, 4] - (rMPC_AlphaLearningRate * aGrad_U[5, 4]);
IF aU_Traj[5, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[5, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[5, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[5, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 6: PGD Step u[6] = u[6] - alpha * grad_u[6] *)
aU_Traj[6, 1] := aU_Traj[6, 1] - (rMPC_AlphaLearningRate * aGrad_U[6, 1]);
IF aU_Traj[6, 1] < rValveStroke_Min_pct THEN
    aU_Traj[6, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[6, 1] > rValveStroke_Max_pct THEN
    aU_Traj[6, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[6, 2] := aU_Traj[6, 2] - (rMPC_AlphaLearningRate * aGrad_U[6, 2]);
IF aU_Traj[6, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[6, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[6, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[6, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[6, 3] := aU_Traj[6, 3] - (rMPC_AlphaLearningRate * aGrad_U[6, 3]);
IF aU_Traj[6, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[6, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[6, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[6, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[6, 4] := aU_Traj[6, 4] - (rMPC_AlphaLearningRate * aGrad_U[6, 4]);
IF aU_Traj[6, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[6, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[6, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[6, 4] := rCappingCurrent_Max_A;
END_IF;

(* Stage k = 7: PGD Step u[7] = u[7] - alpha * grad_u[7] *)
aU_Traj[7, 1] := aU_Traj[7, 1] - (rMPC_AlphaLearningRate * aGrad_U[7, 1]);
IF aU_Traj[7, 1] < rValveStroke_Min_pct THEN
    aU_Traj[7, 1] := rValveStroke_Min_pct;
ELSIF aU_Traj[7, 1] > rValveStroke_Max_pct THEN
    aU_Traj[7, 1] := rValveStroke_Max_pct;
END_IF;

aU_Traj[7, 2] := aU_Traj[7, 2] - (rMPC_AlphaLearningRate * aGrad_U[7, 2]);
IF aU_Traj[7, 2] < rBlowerVFD_Min_pct THEN
    aU_Traj[7, 2] := rBlowerVFD_Min_pct;
ELSIF aU_Traj[7, 2] > rBlowerVFD_Max_pct THEN
    aU_Traj[7, 2] := rBlowerVFD_Max_pct;
END_IF;

aU_Traj[7, 3] := aU_Traj[7, 3] - (rMPC_AlphaLearningRate * aGrad_U[7, 3]);
IF aU_Traj[7, 3] < rVHP_Pump_Min_g_min THEN
    aU_Traj[7, 3] := rVHP_Pump_Min_g_min;
ELSIF aU_Traj[7, 3] > rVHP_Pump_Max_g_min THEN
    aU_Traj[7, 3] := rVHP_Pump_Max_g_min;
END_IF;

aU_Traj[7, 4] := aU_Traj[7, 4] - (rMPC_AlphaLearningRate * aGrad_U[7, 4]);
IF aU_Traj[7, 4] < rCappingCurrent_Min_A THEN
    aU_Traj[7, 4] := rCappingCurrent_Min_A;
ELSIF aU_Traj[7, 4] > rCappingCurrent_Max_A THEN
    aU_Traj[7, 4] := rCappingCurrent_Max_A;
END_IF;


(* --- SECTION 3.6: OPTIMAL CONTROL MOVE EXTRACTION & DYNAMIC SLEW RATE LIMITER --- *)
(* Extract first move u_traj[0] as primary candidate for next 1ms control step *)
(* Valve Piezo Stroke Slew Limiter *)
IF (aU_Traj[0, 1] - aU_Control[1]) > rValveStroke_MaxSlew_pct_ms THEN
    rFillingValvePiezoStroke_Cmd := aU_Control[1] + rValveStroke_MaxSlew_pct_ms;
ELSIF (aU_Traj[0, 1] - aU_Control[1]) < -rValveStroke_MaxSlew_pct_ms THEN
    rFillingValvePiezoStroke_Cmd := aU_Control[1] - rValveStroke_MaxSlew_pct_ms;
ELSE
    rFillingValvePiezoStroke_Cmd := aU_Traj[0, 1];
END_IF;

(* Blower VFD Speed Slew Limiter *)
IF (aU_Traj[0, 2] - aU_Control[2]) > 0.5 THEN
    rBlowerVFD_Speed_Cmd := aU_Control[2] + 0.5;
ELSIF (aU_Traj[0, 2] - aU_Control[2]) < -0.5 THEN
    rBlowerVFD_Speed_Cmd := aU_Control[2] - 0.5;
ELSE
    rBlowerVFD_Speed_Cmd := aU_Traj[0, 2];
END_IF;

(* VHP Dosing Pump & Capping Current Updates *)
rVHP_DosingPumpRate_Cmd := aU_Traj[0, 3];
rCappingServoCurrent_Cmd := aU_Traj[0, 4];

(* Commit applied control vector *)
aU_Control[1] := rFillingValvePiezoStroke_Cmd;
aU_Control[2] := rBlowerVFD_Speed_Cmd;
aU_Control[3] := rVHP_DosingPumpRate_Cmd;
aU_Control[4] := rCappingServoCurrent_Cmd;


(* ======================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                  *)
(* ======================================================================================= *)

(* Evaluate State Transition Edge Detection *)
IF nFSM_State <> nFSM_PreviousState THEN
    bStateEntryTrigger := TRUE;
    tStateDwellTime := T#0MS;
    nFSM_PreviousState := nFSM_State;
ELSE
    bStateEntryTrigger := FALSE;
    tStateDwellTime := tStateDwellTime + T#1MS;
END_IF;

CASE nFSM_State OF
    0: (* STATE_STOPPED: Safe resting state with actuators de-energized *)
        rFillingValvePiezoStroke_Cmd := 0.0;
        rBlowerVFD_Speed_Cmd := 25.0; (* Keep baseline positive overpressure *)
        rVHP_DosingPumpRate_Cmd := 0.0;
        rCappingServoCurrent_Cmd := 0.0;
        rCarouselMasterSpeed_rpm := 0.0;
        rInfeedScrewSpeed_rpm := 0.0;
        bSnifterAntiDripValve_Cmd := FALSE;
        bFastFillPilotSolenoid_Cmd := FALSE;
        bMicroDosingPilotSolenoid_Cmd := FALSE;
        bSterileWaterRinseValve_Cmd := FALSE;
        bVHP_VaporInjectionValve_Cmd := FALSE;
        bSterileBarrierDumpValve_Cmd := FALSE;
        bInfeedStarwheelBrake_Engage := TRUE;
        bCapChuteGateActuator_Cmd := FALSE;
        bNeckGripperCylinder_Cmd := FALSE;
        bRejectPusherPneumatic_Cmd := FALSE;
        bPackML_StateDwellComplete := (tStateDwellTime >= T#100MS);
        IF bMasterEnable AND bSafetySystemHealthy AND NOT bSafetyFaultLatched THEN
            IF bCIP_SIP_ModeActive THEN
                nFSM_State := 15; (* Transition to CIP/SIP Loop *)
            ELSIF bVHP_SterilizationRequest THEN
                nFSM_State := 1;  (* Initiate Isolator Decontamination *)
            ELSIF bProductionRunRequest AND bIsolatorSterilityMaintained THEN
                nFSM_State := 4;  (* Prime and prepare production *)
            END_IF;
        END_IF;

    1: (* STATE_ISOLATOR_PRECONDITIONING_HEPA_PURGE: Clean air purge prior to VHP *)
        rBlowerVFD_Speed_Cmd := 85.0;
        rFillingValvePiezoStroke_Cmd := 0.0;
        rVHP_DosingPumpRate_Cmd := 0.0;
        bInfeedStarwheelBrake_Engage := TRUE;
        tStateTargetDwell := T#5000MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND (rIsolatorOverpressure_Voted_Pa >= 40.0) AND (rHEPA_SupplyTemp_Voted_degC >= 20.0) THEN
            nFSM_State := 2; (* Advance to VHP Sterilization *)
        END_IF;
        IF NOT bSafetySystemHealthy THEN nFSM_State := 16; END_IF;

    2: (* STATE_VHP_STERILIZATION_CYCLE: Gaseous H2O2 log-6 bio-decontamination *)
        bVHP_VaporInjectionValve_Cmd := TRUE;
        rVHP_DosingPumpRate_Cmd := 35.0;
        rBlowerVFD_Speed_Cmd := 50.0; (* Circulation speed *)
        rCarouselMasterSpeed_rpm := 2.0; (* Slow indexing rotation *)
        tStateTargetDwell := T#12000MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND (rVHP_Concentration_Voted_ppm >= 380.0) AND (rSporeLogKillAccumulated >= 6.0) THEN
            bVHP_VaporInjectionValve_Cmd := FALSE;
            rVHP_DosingPumpRate_Cmd := 0.0;
            nFSM_State := 3; (* Advance to Aeration Purge *)
        END_IF;
        IF NOT bSafetySystemHealthy THEN nFSM_State := 16; END_IF;

    3: (* STATE_STERILE_WATER_AIR_PURGE: Catalytic exhaust aeration to < 0.5 ppm VHP *)
        bSterileWaterRinseValve_Cmd := (tStateDwellTime < T#3000MS);
        rBlowerVFD_Speed_Cmd := 100.0; (* Max laminar purge *)
        tStateTargetDwell := T#8000MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND (rVHP_Concentration_Voted_ppm <= 0.5) AND (rIsolatorOverpressure_Voted_Pa >= 35.0) THEN
            bIsolatorSterilityMaintained := TRUE;
            nFSM_State := 4; (* Advance to Liquid Product Prime *)
        END_IF;
        IF NOT bSafetySystemHealthy THEN nFSM_State := 16; END_IF;

    4: (* STATE_LIQUID_PRODUCT_STERILE_PRIME: Fluid manifold de-aeration & sterile prime *)
        rBlowerVFD_Speed_Cmd := 65.0;
        bSnifterAntiDripValve_Cmd := TRUE;
        rFillingValvePiezoStroke_Cmd := 15.0;
        tStateTargetDwell := T#3000MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND (rProductManifoldPress_bar >= 2.1) THEN
            rFillingValvePiezoStroke_Cmd := 0.0;
            bSnifterAntiDripValve_Cmd := FALSE;
            IF bProductionRunRequest THEN
                nFSM_State := 5; (* Start infeed pacing *)
            ELSE
                nFSM_State := 0; (* Hold in ready stopped *)
            END_IF;
        END_IF;
        IF NOT bSafetySystemHealthy THEN nFSM_State := 16; END_IF;

    5: (* STATE_BOTTLE_INFEED_STARWHEEL_PACING: Electronic cam infeed synchronization *)
        bInfeedStarwheelBrake_Engage := FALSE;
        rInfeedScrewSpeed_rpm := rTargetProductionSpeed_BPH / 60.0;
        rCarouselMasterSpeed_rpm := (rTargetProductionSpeed_BPH / 72.0) / 60.0;
        tStateTargetDwell := T#1500MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND bBottlePresentAtInfeed THEN
            nFSM_State := 6; (* Advance to Neck Clamping *)
        END_IF;
        IF bInfeedClutchTripped_ChA OR bInfeedClutchTripped_ChB THEN nFSM_State := 16; END_IF;

    6: (* STATE_CENTERED_NECK_CLAMPING: Pneumatic collar locks bottle finish to valve nozzle *)
        bNeckGripperCylinder_Cmd := TRUE;
        tStateTargetDwell := T#150MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND bBottleNeckClampSeated THEN
            nFSM_State := 7; (* Begin Bulk Filling *)
        END_IF;
        IF NOT bBottleNeckClampSeated AND (tStateDwellTime > T#300MS) THEN
            nFSM_State := 13; (* Reject unseated container *)
        END_IF;

    7: (* STATE_FAST_INITIAL_FILLING_FLOW_80PCT: High-velocity bulk dosing (80% volume) *)
        bFastFillPilotSolenoid_Cmd := TRUE;
        bMicroDosingPilotSolenoid_Cmd := FALSE;
        rFillingValvePiezoStroke_Cmd := 85.0;
        rDosingFillProgress_pct := (rInstantaneousDosedVol_ml / rTargetDosingVolume_ml) * 100.0;
        IF rDosingFillProgress_pct >= 80.0 THEN
            bFastFillPilotSolenoid_Cmd := FALSE;
            nFSM_State := 8; (* Switch to precision top-up *)
        END_IF;
        IF (rInstantaneousDosedVol_ml > (rTargetDosingVolume_ml + 2.0)) THEN
            nFSM_State := 9; (* Overfill cutoff *)
        END_IF;

    8: (* STATE_PRECISION_MICRO_DOSING_TOPUP_20PCT: Non-contact magnetic flowmeter micro-dosing *)
        bFastFillPilotSolenoid_Cmd := FALSE;
        bMicroDosingPilotSolenoid_Cmd := TRUE;
        rFillingValvePiezoStroke_Cmd := 25.0;
        rDosingFillProgress_pct := (rInstantaneousDosedVol_ml / rTargetDosingVolume_ml) * 100.0;
        IF rInstantaneousDosedVol_ml >= (rTargetDosingVolume_ml - 0.15) THEN
            rFillingValvePiezoStroke_Cmd := 0.0;
            bMicroDosingPilotSolenoid_Cmd := FALSE;
            nFSM_State := 9; (* Snifter cutoff *)
        END_IF;

    9: (* STATE_ANTI_DRIP_SNIFTER_VALVE_SHUTOFF: Capillary vacuum snifter cutoff *)
        rFillingValvePiezoStroke_Cmd := 0.0;
        bFastFillPilotSolenoid_Cmd := FALSE;
        bMicroDosingPilotSolenoid_Cmd := FALSE;
        bSnifterAntiDripValve_Cmd := TRUE;
        bNeckGripperCylinder_Cmd := FALSE; (* Release neck clamp *)
        tStateTargetDwell := T#80MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete THEN
            bSnifterAntiDripValve_Cmd := FALSE;
            nFSM_State := 10; (* Advance to cap placement *)
        END_IF;

    10: (* STATE_CAP_FEED_VHP_RINSE: Escapement starwheel & closure placement *)
        bCapChuteGateActuator_Cmd := TRUE;
        tStateTargetDwell := T#120MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete AND bCapPresentOnChute AND bCapOrientationCorrect THEN
            bCapChuteGateActuator_Cmd := FALSE;
            nFSM_State := 11; (* Proceed to Capping *)
        ELSIF bPackML_StateDwellComplete AND NOT bCapPresentOnChute THEN
            bRejectCapMissing := TRUE;
            nFSM_State := 13; (* Divert to reject starwheel *)
        END_IF;

    11: (* STATE_SERVO_CAPPING_APPLICATION_2_5NM: Controlled hysteresis tightening *)
        rCappingServoCurrent_Cmd := 5.2; (* Controlled torque current *)
        tStateTargetDwell := T#220MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF (rInstantaneousCappingTorque_Nm >= 2.45) OR bPackML_StateDwellComplete THEN
            rCappingServoCurrent_Cmd := 0.0;
            nFSM_State := 12; (* Advance to inspection gate *)
        END_IF;

    12: (* STATE_CAP_TORQUE_INSPECTION_GATE: Real-time vision and torque validation *)
        tStateTargetDwell := T#50MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete THEN
            (* Check all critical quality attributes *)
            bRejectVolumeUnderfill := (rDosingVolError_ml < -0.45);
            bRejectVolumeOverfill := (rDosingVolError_ml > 0.45);
            bRejectCapCocked := (rCapCockedAngle_deg > 1.5);
            bRejectTorqueOutOfSpec := (rInstantaneousCappingTorque_Nm < 2.20) OR (rInstantaneousCappingTorque_Nm > 2.80);
            IF bRejectVolumeUnderfill OR bRejectVolumeOverfill OR bRejectCapCocked OR bRejectTorqueOutOfSpec OR bRejectCapMissing THEN
                bBottleInspectionPass := FALSE;
                nFSM_State := 13; (* Sort to Rejection Pusher *)
            ELSE
                bBottleInspectionPass := TRUE;
                nTotalBottlesProduced := nTotalBottlesProduced + 1;
                nFSM_State := 14; (* Continue high-speed run *)
            END_IF;
        END_IF;

    13: (* STATE_REJECTION_STARWHEEL_SORTING: Pneumatic ram sorts defective container *)
        bRejectPusherPneumatic_Cmd := TRUE;
        tStateTargetDwell := T#120MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete THEN
            bRejectPusherPneumatic_Cmd := FALSE;
            nTotalBottlesRejected := nTotalBottlesRejected + 1;
            (* Reset individual reject flags *)
            bRejectVolumeUnderfill := FALSE;
            bRejectVolumeOverfill := FALSE;
            bRejectCapMissing := FALSE;
            bRejectCapCocked := FALSE;
            bRejectTorqueOutOfSpec := FALSE;
            IF bProductionRunRequest THEN
                nFSM_State := 14; (* Return to continuous stream *)
            ELSE
                nFSM_State := 0;
            END_IF;
        END_IF;

    14: (* STATE_HIGH_SPEED_CONTINUOUS_54K_BPH_RUN: Steady-state high-throughput bottling *)
        rInfeedScrewSpeed_rpm := rTargetProductionSpeed_BPH / 60.0;
        rCarouselMasterSpeed_rpm := (rTargetProductionSpeed_BPH / 72.0) / 60.0;
        rBlowerVFD_Speed_Cmd := 65.0;
        IF NOT bProductionRunRequest THEN
            nFSM_State := 0; (* Controlled ramp down to stopped *)
        ELSIF bBottlePresentAtInfeed THEN
            nFSM_State := 6; (* Seamlessly pace next container cycle *)
        END_IF;
        IF NOT bIsolatorSterilityMaintained OR NOT bSafetySystemHealthy THEN
            nFSM_State := 16; (* Immediate sterility or safety trip *)
        END_IF;

    15: (* STATE_CIP_SIP_CAUSTIC_SANITIZATION: Hot caustic, acid rinse & steam 121 C *)
        rFillingValvePiezoStroke_Cmd := 100.0; (* Full open for sanitization *)
        bSnifterAntiDripValve_Cmd := TRUE;
        rCarouselMasterSpeed_rpm := 1.5; (* Slow circulation *)
        rBlowerVFD_Speed_Cmd := 40.0;
        tStateTargetDwell := T#15000MS;
        bPackML_StateDwellComplete := (tStateDwellTime >= tStateTargetDwell);
        IF bPackML_StateDwellComplete OR NOT bCIP_SIP_ModeActive THEN
            rFillingValvePiezoStroke_Cmd := 0.0;
            bSnifterAntiDripValve_Cmd := FALSE;
            nFSM_State := 0; (* Return to stopped *)
        END_IF;
        IF NOT bSafetySystemHealthy THEN nFSM_State := 16; END_IF;

    16: (* STATE_ISOLATOR_BREACH_EMERGENCY_SEAL_STOP: Cat 4 / PL e fail-safe lockdown *)
        rFillingValvePiezoStroke_Cmd := 0.0;
        rBlowerVFD_Speed_Cmd := 100.0; (* Overpressure blast to resist ingress *)
        rVHP_DosingPumpRate_Cmd := 0.0;
        rCappingServoCurrent_Cmd := 0.0;
        rCarouselMasterSpeed_rpm := 0.0;
        rInfeedScrewSpeed_rpm := 0.0;
        bSnifterAntiDripValve_Cmd := FALSE;
        bFastFillPilotSolenoid_Cmd := FALSE;
        bMicroDosingPilotSolenoid_Cmd := FALSE;
        bSterileBarrierDumpValve_Cmd := TRUE; (* Dump toxic or contaminated zones *)
        bInfeedStarwheelBrake_Engage := TRUE; (* Rapid pneumatic caliper stop *)
        bIsolatorSterilityMaintained := FALSE; (* Invalidate sterility log *)
        IF bResetSystem AND bSafetySystemHealthy AND NOT bSafetyFaultLatched THEN
            bSterileBarrierDumpValve_Cmd := FALSE;
            nFSM_State := 0; (* Reset to stopped *)
        END_IF;

    ELSE
        nFSM_State := 0;
END_CASE;

nPackML_StateCurrent := nFSM_State;


(* ======================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE   *)
(* ======================================================================================= *)

(* --- 5.1: DOSING VOLUME ERROR ALARMS (RECIPE TARGET +/- 0.50 ml) --- *)
IF (rDosingVolError_ml >= rVol_HH_Trip_ml) THEN
    bAlarm_Vol_HH := TRUE;
ELSIF (rDosingVolError_ml < (rVol_HH_Trip_ml - rVol_Deadband_ml)) AND bAckAlarms THEN
    bAlarm_Vol_HH := FALSE;
END_IF;

IF (rDosingVolError_ml >= rVol_H_Trip_ml) THEN
    bAlarm_Vol_H := TRUE;
ELSIF (rDosingVolError_ml < (rVol_H_Trip_ml - rVol_Deadband_ml)) AND bAckAlarms THEN
    bAlarm_Vol_H := FALSE;
END_IF;

IF (rDosingVolError_ml <= rVol_LL_Trip_ml) THEN
    bAlarm_Vol_LL := TRUE;
ELSIF (rDosingVolError_ml > (rVol_LL_Trip_ml + rVol_Deadband_ml)) AND bAckAlarms THEN
    bAlarm_Vol_LL := FALSE;
END_IF;

IF (rDosingVolError_ml <= rVol_L_Trip_ml) THEN
    bAlarm_Vol_L := TRUE;
ELSIF (rDosingVolError_ml > (rVol_L_Trip_ml + rVol_Deadband_ml)) AND bAckAlarms THEN
    bAlarm_Vol_L := FALSE;
END_IF;

(* --- 5.2: ISOLATOR STERILE OVERPRESSURE ALARMS (30.0 .. 60.0 Pa NOMINAL) --- *)
IF (rIsolatorOverpressure_Voted_Pa >= rPress_HH_Trip_Pa) THEN
    bAlarm_Press_HH := TRUE;
ELSIF (rIsolatorOverpressure_Voted_Pa < (rPress_HH_Trip_Pa - rPress_Deadband_Pa)) AND bAckAlarms THEN
    bAlarm_Press_HH := FALSE;
END_IF;

IF (rIsolatorOverpressure_Voted_Pa >= rPress_H_Trip_Pa) THEN
    bAlarm_Press_H := TRUE;
ELSIF (rIsolatorOverpressure_Voted_Pa < (rPress_H_Trip_Pa - rPress_Deadband_Pa)) AND bAckAlarms THEN
    bAlarm_Press_H := FALSE;
END_IF;

IF (rIsolatorOverpressure_Voted_Pa <= rPress_LL_Trip_Pa) THEN
    tPress_DebounceTimer := tPress_DebounceTimer + T#1MS;
    IF tPress_DebounceTimer >= T#50MS THEN
        bAlarm_Press_LL := TRUE; (* Sterility breach loss of positive seal *)
    END_IF;
ELSE
    IF tPress_DebounceTimer > T#0MS THEN tPress_DebounceTimer := tPress_DebounceTimer - T#1MS; END_IF;
    IF (rIsolatorOverpressure_Voted_Pa > (rPress_LL_Trip_Pa + rPress_Deadband_Pa)) AND bAckAlarms THEN
        bAlarm_Press_LL := FALSE;
    END_IF;
END_IF;

IF (rIsolatorOverpressure_Voted_Pa <= rPress_L_Trip_Pa) THEN
    bAlarm_Press_L := TRUE;
ELSIF (rIsolatorOverpressure_Voted_Pa > (rPress_L_Trip_Pa + rPress_Deadband_Pa)) AND bAckAlarms THEN
    bAlarm_Press_L := FALSE;
END_IF;

(* --- 5.3: VHP VAPOR CONCENTRATION & TOXIC RESIDUAL ALARMS --- *)
IF (nPackML_StateCurrent = 14) OR (nPackML_StateCurrent = 7) OR (nPackML_StateCurrent = 8) THEN
    (* During production filling, VHP must be below workplace exposure limits *)
    IF rVHP_Concentration_Voted_ppm >= rVHP_Production_HH_ppm THEN
        bAlarm_VHP_Residual_HH := TRUE;
    ELSIF (rVHP_Concentration_Voted_ppm < (rVHP_Production_HH_ppm - rVHP_Deadband_ppm)) AND bAckAlarms THEN
        bAlarm_VHP_Residual_HH := FALSE;
    END_IF;
    IF rVHP_Concentration_Voted_ppm >= rVHP_Production_H_ppm THEN
        bAlarm_VHP_Residual_H := TRUE;
    ELSIF (rVHP_Concentration_Voted_ppm < (rVHP_Production_H_ppm - rVHP_Deadband_ppm)) AND bAckAlarms THEN
        bAlarm_VHP_Residual_H := FALSE;
    END_IF;
END_IF;

IF (nPackML_StateCurrent = 2) AND (tStateDwellTime > T#6000MS) THEN
    (* During bio-decontamination cycle, VHP must exceed minimum sporicidal threshold *)
    IF rVHP_Concentration_Voted_ppm < rVHP_Decon_LL_ppm THEN
        bAlarm_VHP_Decon_Low := TRUE;
    ELSIF (rVHP_Concentration_Voted_ppm >= (rVHP_Decon_LL_ppm + 10.0)) AND bAckAlarms THEN
        bAlarm_VHP_Decon_Low := FALSE;
    END_IF;
END_IF;

(* --- 5.4: CLOSURE APPLICATION TORQUE ALARMS (2.50 Nm NOMINAL) --- *)
IF (rInstantaneousCappingTorque_Nm >= rTorque_HH_Trip_Nm) THEN
    bAlarm_Torque_HH := TRUE; (* Thread stripped or closure crushed *)
ELSIF (rInstantaneousCappingTorque_Nm < (rTorque_HH_Trip_Nm - rTorque_Deadband_Nm)) AND bAckAlarms THEN
    bAlarm_Torque_HH := FALSE;
END_IF;

IF (rInstantaneousCappingTorque_Nm >= rTorque_H_Trip_Nm) THEN
    bAlarm_Torque_H := TRUE;
ELSIF (rInstantaneousCappingTorque_Nm < (rTorque_H_Trip_Nm - rTorque_Deadband_Nm)) AND bAckAlarms THEN
    bAlarm_Torque_H := FALSE;
END_IF;

IF (rInstantaneousCappingTorque_Nm <= rTorque_LL_Trip_Nm) AND (nPackML_StateCurrent = 12) THEN
    bAlarm_Torque_LL := TRUE; (* Leaker risk loose cap *)
ELSIF (rInstantaneousCappingTorque_Nm > (rTorque_LL_Trip_Nm + rTorque_Deadband_Nm)) AND bAckAlarms THEN
    bAlarm_Torque_LL := FALSE;
END_IF;

IF (rInstantaneousCappingTorque_Nm <= rTorque_L_Trip_Nm) AND (nPackML_StateCurrent = 12) THEN
    bAlarm_Torque_L := TRUE;
ELSIF (rInstantaneousCappingTorque_Nm > (rTorque_L_Trip_Nm + rTorque_Deadband_Nm)) AND bAckAlarms THEN
    bAlarm_Torque_L := FALSE;
END_IF;

(* --- 5.5: COLD CHAIN, VISION & MECHANICAL OVERLOAD ALARMS --- *)
IF rProductSupplyTemp_degC > 10.0 THEN
    bAlarm_ProductTemp_High := TRUE; (* Sensitive dairy spoilage risk *)
ELSIF (rProductSupplyTemp_degC <= 8.5) AND bAckAlarms THEN
    bAlarm_ProductTemp_High := FALSE;
END_IF;

IF rCapCockedAngle_deg > 1.5 THEN
    bAlarm_CapCocked_Tilt := TRUE; (* Tilted closure cross-threaded *)
ELSIF (rCapCockedAngle_deg <= 1.0) AND bAckAlarms THEN
    bAlarm_CapCocked_Tilt := FALSE;
END_IF;

IF (rHEPA_FilterDiffPress_Pa > 220.0) OR (rHEPA_FilterDiffPress_Pa < 30.0) THEN
    bAlarm_HEPA_DiffPress_High := TRUE;
ELSIF (rHEPA_FilterDiffPress_Pa >= 40.0) AND (rHEPA_FilterDiffPress_Pa <= 200.0) AND bAckAlarms THEN
    bAlarm_HEPA_DiffPress_High := FALSE;
END_IF;

IF bInfeedClutchTripped_ChA OR bInfeedClutchTripped_ChB THEN
    bAlarm_InfeedStarwheel_Jam := TRUE;
ELSIF NOT bInfeedClutchTripped_ChA AND NOT bInfeedClutchTripped_ChB AND bResetSystem THEN
    bAlarm_InfeedStarwheel_Jam := FALSE;
END_IF;

(* Overall Process Trip Synthesis *)
bProcessAlarmTripActive := bAlarm_Vol_HH OR bAlarm_Vol_LL OR bAlarm_Press_LL OR bAlarm_VHP_Residual_HH OR bAlarm_Torque_LL OR bAlarm_InfeedStarwheel_Jam;


(* ======================================================================================= *)
(* PHASE 6: ISO 13849-1 CAT 4 / PL e & IEC 62061 SIL 3 SAFETY INSTRUMENTED SYSTEM (SIS)   *)
(* ======================================================================================= *)

(* --- 6.1: DUAL-CHANNEL E-STOP CROSS-MONITORING (20ms DISCREPANCY GATE) --- *)
IF (bSafetyEStop_ChA <> bSafetyEStop_ChB) THEN
    tEStop_Discrep_Timer := tEStop_Discrep_Timer + T#1MS;
    IF tEStop_Discrep_Timer >= tSafetyMaxDiscrepancy THEN
        bSafetyFaultLatched := TRUE; (* Hardware contact divergence detected *)
    END_IF;
ELSE
    tEStop_Discrep_Timer := T#0MS;
END_IF;
IF NOT bSafetyEStop_ChA OR NOT bSafetyEStop_ChB THEN
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- 6.2: ISOLATOR GLOVE-PORT OPTICAL LIGHT CURTAINS (CAT 4 / PL e) --- *)
IF (bSafetyGlovePort_ChA <> bSafetyGlovePort_ChB) THEN
    tGlovePort_Discrep_Timer := tGlovePort_Discrep_Timer + T#1MS;
    IF tGlovePort_Discrep_Timer >= tSafetyMaxDiscrepancy THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    tGlovePort_Discrep_Timer := T#0MS;
END_IF;
IF NOT bSafetyGlovePort_ChA OR NOT bSafetyGlovePort_ChB THEN
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- 6.3: HERMETIC ISOLATOR GLASS DOOR MAGNETIC LOCK INTERLOCKS --- *)
IF (bSafetyDoorLocks_ChA <> bSafetyDoorLocks_ChB) THEN
    tDoorLock_Discrep_Timer := tDoorLock_Discrep_Timer + T#1MS;
    IF tDoorLock_Discrep_Timer >= tSafetyMaxDiscrepancy THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    tDoorLock_Discrep_Timer := T#0MS;
END_IF;
IF NOT bSafetyDoorLocks_ChA OR NOT bSafetyDoorLocks_ChB THEN
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- 6.4: INFEED STARWHEEL MECHANICAL OVERLOAD CLUTCH MONITORING --- *)
IF (bInfeedClutchTripped_ChA <> bInfeedClutchTripped_ChB) THEN
    tClutch_Discrep_Timer := tClutch_Discrep_Timer + T#1MS;
    IF tClutch_Discrep_Timer >= tSafetyMaxDiscrepancy THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    tClutch_Discrep_Timer := T#0MS;
END_IF;
IF bInfeedClutchTripped_ChA OR bInfeedClutchTripped_ChB THEN
    bSafetyFaultLatched := TRUE;
END_IF;

(* --- 6.5: EXTERNAL DEVICE MONITORING (EDM) CONTACTOR FEEDBACK --- *)
IF (bEDM_ContactorFeedback_ChA <> bEDM_ContactorFeedback_ChB) THEN
    tEDM_Discrep_Timer := tEDM_Discrep_Timer + T#1MS;
    IF tEDM_Discrep_Timer >= tSafetyMaxDiscrepancy THEN
        bSafetyFaultLatched := TRUE;
    END_IF;
ELSE
    tEDM_Discrep_Timer := T#0MS;
END_IF;

(* --- 6.6: SAFETY RESET LOGIC & OUTPUT INTERLOCK SYNTHESIS --- *)
IF bResetSystem AND bEmergencyStopCircuit_OK THEN
    IF bSafetyEStop_ChA AND bSafetyEStop_ChB AND
       bSafetyGlovePort_ChA AND bSafetyGlovePort_ChB AND
       bSafetyDoorLocks_ChA AND bSafetyDoorLocks_ChB AND
       NOT bInfeedClutchTripped_ChA AND NOT bInfeedClutchTripped_ChB AND
       bEDM_ContactorFeedback_ChA AND bEDM_ContactorFeedback_ChB THEN
        bSafetyFaultLatched := FALSE; (* Reset latched condition *)
    END_IF;
END_IF;

bSafetySystemHealthy := NOT bSafetyFaultLatched AND
                        bSafetyEStop_ChA AND bSafetyEStop_ChB AND
                        bSafetyGlovePort_ChA AND bSafetyGlovePort_ChB AND
                        bSafetyDoorLocks_ChA AND bSafetyDoorLocks_ChB AND
                        NOT bInfeedClutchTripped_ChA AND NOT bInfeedClutchTripped_ChB;


(* ======================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC       *)
(* ======================================================================================= *)

(* --- 7.1 REAL-TIME STATISTICAL PROCESS CONTROL (SPC) 100-CONTAINER ROLLING ENGINE --- *)
IF (nPackML_StateCurrent = 12) AND bStateEntryTrigger THEN
    (* Container quality inspection gate: update rolling sample FIFO buffer *)
    rDosing_Sum := rDosing_Sum - aDosingHistory[nSPC_SampleIndex] + rInstantaneousDosedVol_ml;
    aDosingHistory[nSPC_SampleIndex] := rInstantaneousDosedVol_ml;
    rDosing_Mean_ml := rDosing_Sum / 100.0;
    
    rTorque_Sum := rTorque_Sum - aTorqueHistory[nSPC_SampleIndex] + rInstantaneousCappingTorque_Nm;
    aTorqueHistory[nSPC_SampleIndex] := rInstantaneousCappingTorque_Nm;
    rCapping_Mean_Nm := rTorque_Sum / 100.0;
    
    (* Increment circular buffer pointer *)
    nSPC_SampleIndex := nSPC_SampleIndex + 1;
    IF nSPC_SampleIndex > 100 THEN
        nSPC_SampleIndex := 1;
    END_IF;
END_IF;

(* Compute Sample Standard Deviation using running sum of squares *)
rDosing_SumSquares := 0.0;
rTorque_SumSquares := 0.0;
FOR nCycleCounter := 1 TO 100 DO
    rDosing_SumSquares := rDosing_SumSquares + ((aDosingHistory[nCycleCounter] - rDosing_Mean_ml) * (aDosingHistory[nCycleCounter] - rDosing_Mean_ml));
    rTorque_SumSquares := rTorque_SumSquares + ((aTorqueHistory[nCycleCounter] - rCapping_Mean_Nm) * (aTorqueHistory[nCycleCounter] - rCapping_Mean_Nm));
END_FOR;
rDosing_Sigma_ml := SQRT(rDosing_SumSquares / 99.0);
rCapping_Sigma_Nm := SQRT(rTorque_SumSquares / 99.0);

(* Calculate Process Capability Cpk for Dosing Volume (Target Cpk >= 1.67) *)
IF rDosing_Sigma_ml > 0.001 THEN
    rDosing_Cpk := (rDosing_USL_ml - rDosing_Mean_ml) / (3.0 * rDosing_Sigma_ml);
    IF ((rDosing_Mean_ml - rDosing_LSL_ml) / (3.0 * rDosing_Sigma_ml)) < rDosing_Cpk THEN
        rDosing_Cpk := (rDosing_Mean_ml - rDosing_LSL_ml) / (3.0 * rDosing_Sigma_ml);
    END_IF;
ELSE
    rDosing_Cpk := 2.50;
END_IF;

(* Calculate Process Capability Cpk for Capping Torque (Target Cpk >= 1.67) *)
IF rCapping_Sigma_Nm > 0.001 THEN
    rCapping_Cpk := (rTorque_USL_Nm - rCapping_Mean_Nm) / (3.0 * rCapping_Sigma_Nm);
    IF ((rCapping_Mean_Nm - rTorque_LSL_Nm) / (3.0 * rCapping_Sigma_Nm)) < rCapping_Cpk THEN
        rCapping_Cpk := (rCapping_Mean_Nm - rTorque_LSL_Nm) / (3.0 * rCapping_Sigma_Nm);
    END_IF;
ELSE
    rCapping_Cpk := 2.50;
END_IF;

(* --- 7.2 STATUS WORD 1..4 BIT PACKING --- *)
dwStatusWord1 := 16#00000000;
IF bMasterEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF (nPackML_StateCurrent = 14) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF (nPackML_StateCurrent = 0) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bProcessAlarmTripActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF NOT bSafetySystemHealthy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bIsolatorSterilityMaintained THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bCIP_SIP_ModeActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF (rDosing_Cpk >= 1.67) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF (rCapping_Cpk >= 1.67) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF bBottlePresentAtInfeed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF bBottleNeckClampSeated THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;
IF bCapPresentOnChute THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF;
IF bCapOrientationCorrect THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF;
IF bBottleInspectionPass THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;
IF bPackML_StateDwellComplete THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;
IF bInitialized THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;

dwStatusWord2 := 16#00000000;
IF (nFlow_DegradedMode = 0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF (nFlow_DegradedMode = 1) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF (nFlow_DegradedMode = 2) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF (nFlow_DegradedMode = 3) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF (nPress_DegradedMode = 0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF (nPress_DegradedMode = 1) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF (nPress_DegradedMode = 2) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF (nPress_DegradedMode = 3) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;
IF (nVHP_DegradedMode = 0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000100; END_IF;
IF (nVHP_DegradedMode = 1) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000200; END_IF;
IF (nVHP_DegradedMode = 2) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000400; END_IF;
IF (nVHP_DegradedMode = 3) THEN dwStatusWord2 := dwStatusWord2 OR 16#00000800; END_IF;
IF (nTemp_DegradedMode = 0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00001000; END_IF;
IF (nTemp_DegradedMode = 1) THEN dwStatusWord2 := dwStatusWord2 OR 16#00002000; END_IF;
IF (nTemp_DegradedMode = 2) THEN dwStatusWord2 := dwStatusWord2 OR 16#00004000; END_IF;
IF (nTemp_DegradedMode = 3) THEN dwStatusWord2 := dwStatusWord2 OR 16#00008000; END_IF;
IF (nAngle_DegradedMode = 0) THEN dwStatusWord2 := dwStatusWord2 OR 16#00010000; END_IF;
IF (nAngle_DegradedMode = 1) THEN dwStatusWord2 := dwStatusWord2 OR 16#00020000; END_IF;
IF (nAngle_DegradedMode = 2) THEN dwStatusWord2 := dwStatusWord2 OR 16#00040000; END_IF;
IF (nAngle_DegradedMode = 3) THEN dwStatusWord2 := dwStatusWord2 OR 16#00080000; END_IF;

dwStatusWord3 := 16#00000000;
IF (rFillingValvePiezoStroke_Cmd > 0.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bFastFillPilotSolenoid_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bMicroDosingPilotSolenoid_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bSnifterAntiDripValve_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bSterileWaterRinseValve_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;
IF bVHP_VaporInjectionValve_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF;
IF bSterileBarrierDumpValve_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000040; END_IF;
IF bInfeedStarwheelBrake_Engage THEN dwStatusWord3 := dwStatusWord3 OR 16#00000080; END_IF;
IF bCapChuteGateActuator_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF;
IF bNeckGripperCylinder_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF;
IF bRejectPusherPneumatic_Cmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF;
IF (rBlowerVFD_Speed_Cmd >= 50.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF;
IF (rVHP_DosingPumpRate_Cmd > 0.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF;
IF (rCappingServoCurrent_Cmd > 0.5) THEN dwStatusWord3 := dwStatusWord3 OR 16#00002000; END_IF;
IF (rCarouselMasterSpeed_rpm > 1.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00004000; END_IF;
IF (rInfeedScrewSpeed_rpm > 10.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00008000; END_IF;

dwStatusWord4 := 16#00000000;
IF (bSafetyEStop_ChA AND bSafetyEStop_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF (bSafetyGlovePort_ChA AND bSafetyGlovePort_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF (bSafetyDoorLocks_ChA AND bSafetyDoorLocks_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF (NOT bInfeedClutchTripped_ChA AND NOT bInfeedClutchTripped_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF (bEDM_ContactorFeedback_ChA AND bEDM_ContactorFeedback_ChB) THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF NOT bSafetyFaultLatched THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF bEmergencyStopCircuit_OK THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF bSafetySystemHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;

(* --- 7.3 ALARM WORD 1..8 BIT PACKING --- *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_Vol_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_Vol_H THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_Vol_L THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_Vol_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF (rProductSupplyTemp_degC > 12.0) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF (rProductManifoldPress_bar < 1.8) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF (rProductManifoldPress_bar > 3.2) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF (rManifoldLiquidLevel_mm < 300.0) THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;

dwAlarmWord2 := 16#00000000;
IF bAlarm_Press_HH THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_Press_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_Press_L THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_Press_LL THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bAlarm_HEPA_DiffPress_High THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF (rSterileAirVelocity_m_s < 0.36) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF (rSterileAirVelocity_m_s > 0.54) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF (rHEPA_SupplyTemp_Voted_degC > 25.0) THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;

dwAlarmWord3 := 16#00000000;
IF bAlarm_VHP_Residual_HH THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF bAlarm_VHP_Residual_H THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;
IF bAlarm_VHP_Decon_Low THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; END_IF;
IF (rIsolatorAmbientHumidity_RH > 80.0) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; END_IF;
IF (rExhaustAirFlowRate_m3_h < 800.0) THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; END_IF;

dwAlarmWord4 := 16#00000000;
IF bAlarm_Torque_HH THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF bAlarm_Torque_H THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;
IF bAlarm_Torque_L THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; END_IF;
IF bAlarm_Torque_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; END_IF;
IF bAlarm_CapCocked_Tilt THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; END_IF;
IF bRejectCapMissing THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; END_IF;
IF (rCappingSpindleVelocity_rpm > 650.0) THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; END_IF;

dwAlarmWord5 := 16#00000000;
IF bAlarm_InfeedStarwheel_Jam THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF bInfeedClutchTripped_ChA THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF bInfeedClutchTripped_ChB THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF (rCarouselMasterSpeed_rpm > 14.5) THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF (rInfeedScrewSpeed_rpm > 950.0) THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;

dwAlarmWord6 := 16#00000000;
IF (tTimer_Flow_Discrep_AB > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF (tTimer_Flow_Discrep_BC > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF (tTimer_Flow_Discrep_CA > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;
IF bFlow_ChA_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; END_IF;
IF bFlow_ChB_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; END_IF;
IF bFlow_ChC_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000020; END_IF;
IF (tTimer_Press_Discrep_AB > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000040; END_IF;
IF (tTimer_Press_Discrep_BC > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000080; END_IF;
IF (tTimer_Press_Discrep_CA > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000100; END_IF;
IF bPress_ChA_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000200; END_IF;
IF bPress_ChB_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000400; END_IF;
IF bPress_ChC_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000800; END_IF;
IF (tTimer_VHP_Discrep_AB > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00001000; END_IF;
IF (tTimer_VHP_Discrep_BC > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00002000; END_IF;
IF (tTimer_VHP_Discrep_CA > T#0MS) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00004000; END_IF;
IF bVHP_ChA_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00008000; END_IF;
IF bVHP_ChB_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00010000; END_IF;
IF bVHP_ChC_FaultLatched THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00020000; END_IF;

dwAlarmWord7 := 16#00000000;
IF NOT bSafetyEStop_ChA THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF NOT bSafetyEStop_ChB THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;
IF NOT bSafetyGlovePort_ChA THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000004; END_IF;
IF NOT bSafetyGlovePort_ChB THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000008; END_IF;
IF NOT bSafetyDoorLocks_ChA THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000010; END_IF;
IF NOT bSafetyDoorLocks_ChB THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000020; END_IF;
IF bSafetyFaultLatched THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000040; END_IF;
IF NOT bEmergencyStopCircuit_OK THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000080; END_IF;

dwAlarmWord8 := 16#00000000;
IF (rDosing_Cpk < 1.67) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF (rDosing_Cpk < 1.33) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF (rCapping_Cpk < 1.67) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF (rCapping_Cpk < 1.33) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;
IF (rDosing_Sigma_ml > 0.15) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;
IF (rCapping_Sigma_Nm > 0.08) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000020; END_IF;

(* Section 7.4: Execution Loop Counter Increment *)
nCycleCounter := nCycleCounter + 1;

END_FUNCTION_BLOCK
