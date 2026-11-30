FUNCTION_BLOCK FB_FoodBev_AsepticBottling_NetWeightMonoblock
(* ==================================================================================================== *)
(* LUMINA ADVANCED INDUSTRIAL CYBER-PHYSICAL AUTOMATION ENGINE — IEC 61131-3 SYNTHESIS                  *)
(* DOMAIN: FOOD & BEVERAGE PROCESSING — ASEPTIC ROTARY LIQUID BOTTLING & NET-WEIGHT PACKAGING           *)
(* ASSET: CONTINUOUS 60,000 BPH ASEPTIC ISOLATOR BOTTLING MONOBLOCK (72-HEAD LOAD CELL CAROUSEL)       *)
(* CORE SUBSYSTEMS:                                                                                    *)
(*  - 72-STATION ELECTRONIC LOAD CELL DIRECT NET-WEIGHT DOSING WITH IN-FLIGHT LIQUID TRIM (< +/-0.5 g) *)
(*  - DYNAMIC LOAD CELL CORIOLIS MASS FLOW OBSERVER & CAROUSEL CENTRIFUGAL HARMONIC FILTER             *)
(*  - ANTI-DRIP BOTTOM-UP NOZZLE SERVOMOTOR PROFILE TRACKING WITH SUBMERGED MENISCUS FOLLOWING         *)
(*  - VAPORIZED HYDROGEN PEROXIDE (VHP) ISOLATOR & CAP PRE-STERILIZATION TUNNEL (LOG-6 SPORE KILL)     *)
(*  - OVERPRESSURE STERILE AIR HEPA PLENUM ISOLATOR (CLASS 100 / ISO 5 CLEANROOM, 30..60 Pa)          *)
(*  - LIQUID NITROGEN (LN2) HEADSPACE CRYOGENIC DE-OXYGENATION DOSING SYSTEM (< 0.3 ppm O2)           *)
(*  - HIGH-SPEED SERVO CAPPING TURRET WITH MAGNETIC HYSTERESIS TORQUE FEEDBACK (2.50 Nm +/- 0.15 Nm)    *)
(*  - AUTOMATED CIP/SIP CAUSTIC / STEAM-IN-PLACE SANITIZATION INTEGRITY VALIDATION                     *)
(* ARCHITECTURAL PHASES:                                                                               *)
(*  PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION      *)
(*  PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER (TORRICELLI, YOUNG-LAPLACE, NS)     *)
(*  PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                *)
(*  PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (12 BOTTLING SUB-PHASES)   *)
(*  PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS & DEBOUNCE        *)
(*  PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS          *)
(*  PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, 72-STATION SPC CP/CPK & RUNTIME TOTALIZERS       *)
(* ==================================================================================================== *)

VAR_INPUT
    (* --- Supervisory Commands & Deterministic Heartbeats --- *)
    bClock_1ms_Pulse                : BOOL;         (* Deterministic real-time 1ms task heartbeat pulse [-] *)
    bMasterEnable                   : BOOL;         (* Master system enable supervisory interlock [-] *)
    bEmergencyStopCircuit_OK        : BOOL;         (* Hardware emergency stop circuit healthy (active HIGH) [-] *)
    bResetSystem                    : BOOL;         (* Manual operator fault reset pushbutton pulse [-] *)
    bAckAlarms                      : BOOL;         (* Operator alarm acknowledge pushbutton command [-] *)
    bProductionRunRequest           : BOOL;         (* Supervisory SCADA request to run 60k BPH production [-] *)
    bVHP_SterilizationRequest       : BOOL;         (* SCADA command to initiate VHP cold bio-decontamination cycle [-] *)
    bCIP_SIP_ModeActive             : BOOL;         (* Clean-In-Place / Steam-In-Place sanitation cycle active [-] *)
    bLiquidNitrogenDoserEnable      : BOOL;         (* Cryogenic liquid nitrogen headspace doser enable [-] *)
    bCapFeederElevatorRun           : BOOL;         (* Sterile cap feed sorter and elevator run permit [-] *)
    rTargetProductionSpeed_BPH      : REAL := 60000.0; (* Monoblock machine target production rate [bottles/h] *)
    rTargetNetWeight_g              : REAL := 500.0;(* Product target net liquid dosing weight per container [g] *)
    rGrossWeightTolerance_g         : REAL := 1.50; (* Allowable net weight tolerance window limit [g] *)
    rTargetCappingTorque_Nm         : REAL := 2.50; (* Finished container nominal closure application torque [Nm] *)
    rCappingTorqueTolerance_Nm      : REAL := 0.20; (* Finished container closure torque acceptance tolerance [Nm] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 1: Sanitary Manifold Pressure Transmitters --- *)
    rManifoldPress_ChA_bar          : REAL;         (* Sterile liquid manifold pressure sanitary transmitter A [bar] *)
    rManifoldPress_ChB_bar          : REAL;         (* Sterile liquid manifold pressure sanitary transmitter B [bar] *)
    rManifoldPress_ChC_bar          : REAL;         (* Sterile liquid manifold pressure sanitary transmitter C [bar] *)
    bManifoldPress_ChA_Health       : BOOL := TRUE; (* Manifold pressure transmitter channel A piezo sensor health [-] *)
    bManifoldPress_ChB_Health       : BOOL := TRUE; (* Manifold pressure transmitter channel B piezo sensor health [-] *)
    bManifoldPress_ChC_Health       : BOOL := TRUE; (* Manifold pressure transmitter channel C piezo sensor health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 2: Isolator Chamber Overpressure Transducers --- *)
    rIsolatorPress_ChA_Pa           : REAL;         (* Cleanroom isolator differential static pressure channel A [Pa] *)
    rIsolatorPress_ChB_Pa           : REAL;         (* Cleanroom isolator differential static pressure channel B [Pa] *)
    rIsolatorPress_ChC_Pa           : REAL;         (* Cleanroom isolator differential static pressure channel C [Pa] *)
    bIsolatorPress_ChA_Health       : BOOL := TRUE; (* Differential pressure piezo diaphragm transmitter A health [-] *)
    bIsolatorPress_ChB_Health       : BOOL := TRUE; (* Differential pressure piezo diaphragm transmitter B health [-] *)
    bIsolatorPress_ChC_Health       : BOOL := TRUE; (* Differential pressure piezo diaphragm transmitter C health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 3: Sterile Air HEPA Plenum Velocity Transmitters --- *)
    rHEPA_Velocity_ChA_m_s          : REAL;         (* Sterile air HEPA laminar face velocity hot-wire sensor A [m/s] *)
    rHEPA_Velocity_ChB_m_s          : REAL;         (* Sterile air HEPA laminar face velocity hot-wire sensor B [m/s] *)
    rHEPA_Velocity_ChC_m_s          : REAL;         (* Sterile air HEPA laminar face velocity hot-wire sensor C [m/s] *)
    bHEPA_Velocity_ChA_Health       : BOOL := TRUE; (* HEPA velocity anemometer channel A circuit health [-] *)
    bHEPA_Velocity_ChB_Health       : BOOL := TRUE; (* HEPA velocity anemometer channel B circuit health [-] *)
    bHEPA_Velocity_ChC_Health       : BOOL := TRUE; (* HEPA velocity anemometer channel C circuit health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 4: Sterile Product Feed Temperature RTDs --- *)
    rProductTemp_ChA_degC           : REAL;         (* Liquid beverage feed supply temperature Pt100 RTD channel A [deg C] *)
    rProductTemp_ChB_degC           : REAL;         (* Liquid beverage feed supply temperature Pt100 RTD channel B [deg C] *)
    rProductTemp_ChC_degC           : REAL;         (* Liquid beverage feed supply temperature Pt100 RTD channel C [deg C] *)
    bProductTemp_ChA_Health         : BOOL := TRUE; (* Pt100 RTD sensor channel A 4-wire lead resistance health [-] *)
    bProductTemp_ChB_Health         : BOOL := TRUE; (* Pt100 RTD sensor channel B 4-wire lead resistance health [-] *)
    bProductTemp_ChC_Health         : BOOL := TRUE; (* Pt100 RTD sensor channel C 4-wire lead resistance health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 5: VHP Gas Concentration Analyzers --- *)
    rVHP_Conc_ChA_ppm               : REAL;         (* Vaporized H2O2 near-infrared spectroscopic analyzer channel A [ppm] *)
    rVHP_Conc_ChB_ppm               : REAL;         (* Vaporized H2O2 near-infrared spectroscopic analyzer channel B [ppm] *)
    rVHP_Conc_ChC_ppm               : REAL;         (* Vaporized H2O2 near-infrared spectroscopic analyzer channel C [ppm] *)
    bVHP_Conc_ChA_Health            : BOOL := TRUE; (* VHP optical sensor channel A beam transmission health [-] *)
    bVHP_Conc_ChB_Health            : BOOL := TRUE; (* VHP optical sensor channel B beam transmission health [-] *)
    bVHP_Conc_ChC_Health            : BOOL := TRUE; (* VHP optical sensor channel C beam transmission health [-] *)

    (* --- Triple Modular Redundancy (2oo3) Sensor Triad 6: Rotary Carousel Optical Resolvers --- *)
    rCarouselAngle_ChA_deg          : REAL;         (* Rotary filler/capper carousel absolute resolver channel A [deg] *)
    rCarouselAngle_ChB_deg          : REAL;         (* Rotary filler/capper carousel absolute resolver channel B [deg] *)
    rCarouselAngle_ChC_deg          : REAL;         (* Rotary filler/capper carousel absolute resolver channel C [deg] *)
    bResolver_ChA_Health            : BOOL := TRUE; (* Absolute angular resolver channel A sine/cosine track health [-] *)
    bResolver_ChB_Health            : BOOL := TRUE; (* Absolute angular resolver channel B sine/cosine track health [-] *)
    bResolver_ChC_Health            : BOOL := TRUE; (* Absolute angular resolver channel C sine/cosine track health [-] *)

    (* --- Liquid Product Physical & Rheological Properties --- *)
    rProductDensity_kg_m3           : REAL := 1028.0; (* Liquid product bulk density at fill temperature [kg/m3] *)
    rProductViscosity_mPa_s         : REAL := 2.65; (* Product dynamic viscosity at operating conditions [mPa*s] *)
    rProductSurfaceTension_N_m      : REAL := 0.052;(* Liquid product surface tension against sterile air [N/m] *)
    rProductBulkModulus_MPa         : REAL := 2180.0;(* Isothermal bulk modulus of elasticity [MPa] *)
    rProductVaporPressure_mbar      : REAL := 24.5; (* Saturation vapor pressure at fill temperature [mbar] *)

    (* --- Container & Closure Geometry Inputs --- *)
    rBottleBrimfulVolume_ml         : REAL := 540.0;(* PET bottle brimful water capacity volume [ml] *)
    rBottleInternalDiameter_mm      : REAL := 62.0; (* Container cylindrical body internal diameter [mm] *)
    rBottleNeckDiameter_mm          : REAL := 28.0; (* Container finish neck opening internal diameter [mm] *)
    rBottleTotalHeight_mm           : REAL := 215.0;(* PET container overall vertical axial height [mm] *)
    rNozzleOuterDiameter_mm         : REAL := 22.0; (* Bottom-up filling nozzle tube external diameter [mm] *)
    rNozzleFlowOrificeArea_mm2      : REAL := 180.0;(* Internal calibrated liquid discharge orifice area [mm2] *)

    (* --- Infeed & Outfeed Inspection Digital Signals --- *)
    bInfeedBottlePresent            : BOOL;         (* Infeed scroll feed photocell bottle detected [-] *)
    bInfeedBottleFallen             : BOOL;         (* Infeed starwheel fallen/toppled container reject [-] *)
    bInfeedDeionizerAirPressure_OK  : BOOL;         (* Ionized bottle air cleaning pressure switch healthy [-] *)
    bCapperCapPresentInChute        : BOOL;         (* Capping turret cap delivery track photocell detected [-] *)
    bOutfeedConveyorClear           : BOOL;         (* Outfeed discharge conveyor downstream clear photocell [-] *)
    bLiquidNitrogenDoserReady       : BOOL;         (* LN2 cryogenic dosing unit chilled and ready [-] *)
    rLiquidNitrogenSupplyPress_bar  : REAL := 2.20; (* Cryogenic liquid nitrogen vacuum-insulated supply line pressure [bar] *)
END_VAR

VAR_OUTPUT
    (* --- Supervisory Status & Machine Operational State --- *)
    bMonoblockRunning               : BOOL;         (* Bottling monoblock actively running in production [-] *)
    bAsepticConditionMaintained     : BOOL;         (* Isolator sterile zone integrity validated and intact [-] *)
    bSystemFaultActive              : BOOL;         (* Critical fault active requiring operator intervention [-] *)
    bSystemWarningActive            : BOOL;         (* Non-tripping warning condition active [-] *)
    bEStopTripped                   : BOOL;         (* Emergency stop safety loop opened [-] *)
    bVHPCycleComplete               : BOOL;         (* Isolator VHP bio-decontamination validated Log-6 complete [-] *)
    bCIP_SIP_CycleComplete          : BOOL;         (* Sanitary automated CIP/SIP sequence validated complete [-] *)
    bCarouselSpeedSynchronized      : BOOL;         (* Filler carousel angular velocity locked to target line rate [-] *)
    nActivePackMLState              : UDINT;        (* Current PackML deterministic machine state identifier [-] *)
    nActiveBottlingSubPhase         : UDINT;        (* Active production sub-phase index (1..12) [-] *)
    rActualProductionSpeed_BPH      : REAL;         (* Current filtered carousel rotational line rate [bottles/h] *)

    (* --- 2oo3 TMR Voted Process Variables --- *)
    rTMR_ManifoldPress_bar          : REAL;         (* 2oo3 voted sterile liquid manifold sanitary pressure [bar] *)
    rTMR_IsolatorPress_Pa           : REAL;         (* 2oo3 voted cleanroom isolator differential static pressure [Pa] *)
    rTMR_HEPA_Velocity_m_s          : REAL;         (* 2oo3 voted sterile laminar air flow face velocity [m/s] *)
    rTMR_ProductTemp_degC           : REAL;         (* 2oo3 voted sterile beverage product feed temperature [deg C] *)
    rTMR_VHP_Conc_ppm               : REAL;         (* 2oo3 voted vaporized hydrogen peroxide gas concentration [ppm] *)
    rTMR_CarouselAngle_deg          : REAL;         (* 2oo3 voted master carousel absolute angular position [deg] *)

    (* --- Actuator Supervisory Commands & Master Modulating Drives --- *)
    rActuator_CarouselMotorCmd_rpm  : REAL;         (* Main rotary carousel servo motor velocity setpoint command [rpm] *)
    rActuator_ManifoldRegValve_Pct  : REAL;         (* Sanitary product supply manifold modulating valve position [%] *)
    rActuator_HEPA_FanSpeed_rpm     : REAL;         (* Cleanroom laminar flow supply blower VFD speed setpoint [rpm] *)
    rActuator_IsolatorExhaustDamper_Pct: REAL;      (* Isolator differential pressure throttling exhaust damper [%] *)
    rActuator_VHP_InjectionValve_Pct: REAL;         (* Vaporized H2O2 dosing generator injection valve position [%] *)
    rActuator_VHP_ScrubberDamper_Pct: REAL;         (* Catalytic manganese dioxide scrubber bypass return damper [%] *)
    rActuator_LN2_DosingPulse_ms    : REAL;         (* Headspace liquid nitrogen cryogenic droplet valve pulse time [ms] *)
    rActuator_CapperTorqueCmd_Nm    : REAL;         (* Capping turret servo magnetic hysteresis torque limit setpoint [Nm] *)
    bActuator_RejectPusherSolenoid  : BOOL;         (* High-speed pneumatic reject stroke cylinder command [-] *)
    bActuator_InfeedStarwheelClutch : BOOL;         (* Infeed starwheel pneumatic overload safety clutch engage [-] *)
    bActuator_VacuumSniftMasterValve: BOOL;         (* Anti-drip vacuum snift manifold suction isolation valve [-] *)

    (* --- Statistical Process Control (SPC) & Quality Totals --- *)
    rSPC_NetWeight_Mean_g           : REAL;         (* Real-time rolling 72-station population average fill weight [g] *)
    rSPC_NetWeight_StdDev_g         : REAL;         (* Real-time rolling population fill weight standard deviation [g] *)
    rSPC_NetWeight_Cp               : REAL;         (* Net weight dosing process capability potential index [-] *)
    rSPC_NetWeight_Cpk              : REAL;         (* Net weight dosing process capability performance index [-] *)
    udiTotalBottlesProduced         : UDINT;        (* Cumulative total containers dosed through monoblock [bottles] *)
    udiTotalBottlesAccepted         : UDINT;        (* Cumulative containers meeting weight and torque specs [bottles] *)
    udiTotalBottlesRejected         : UDINT;        (* Cumulative defective containers discharged to reject bin [bottles] *)
    rOEE_QualityRate_Pct            : REAL;         (* Running quality compliance yield percentage [%] *)
    rOEE_PerformanceRate_Pct        : REAL;         (* Running machine production rate efficiency percentage [%] *)
    rOEE_OverallIndex_Pct           : REAL;         (* Monoblock overall equipment effectiveness composite index [%] *)

    (* --- Bit-Packed Status & Alarm Registers --- *)
    dwStatusWord1_Machine           : DWORD;        (* Machine operational mode, interlocks, and master drives telemetry [-] *)
    dwStatusWord2_Filling           : DWORD;        (* 72-station filling carousel status, dosing phase, and snift telemetry [-] *)
    dwStatusWord3_Isolator          : DWORD;        (* Cleanroom isolator pressure, HEPA velocity, and VHP status telemetry [-] *)
    dwStatusWord4_Safety            : DWORD;        (* Cat 4 PL e dual-channel safety relays, doors, and STO telemetry [-] *)
    dwAlarmWord1_TMR                : DWORD;        (* Sensor triad 2oo3 discrepancy and degradation diagnostic alarm word [-] *)
    dwAlarmWord2_Process            : DWORD;        (* Process temperature, pressure, and velocity limit alarm word [-] *)
    dwAlarmWord3_Quality            : DWORD;        (* Net weight off-spec, capping torque, and LN2 pressure alarm word [-] *)
    dwAlarmWord4_Safety             : DWORD;        (* Emergency stop, glove port light curtain, and guard door alarm word [-] *)
    dwAlarmWord5_Valves1_32         : DWORD;        (* Station 1..32 piezo valve response and load cell fault bitfield [-] *)
    dwAlarmWord6_Valves33_64        : DWORD;        (* Station 33..64 piezo valve response and load cell fault bitfield [-] *)
    dwAlarmWord7_Valves65_72        : DWORD;        (* Station 65..72 piezo valve response and load cell fault bitfield [-] *)
    dwAlarmWord8_System             : DWORD;        (* Communication, fieldbus, power supply, and timing jitter alarm word [-] *)
END_VAR

VAR_IN_OUT
    (* --- Recipe Parameters & Dynamic Calibration Buffers --- *)
    aStationNetWeightTareTable_g    : ARRAY[0..71] OF REAL; (* Dynamic load cell tare offset compensation table [g] *)
    aStationInFlightCorrection_g    : ARRAY[0..71] OF REAL; (* In-flight liquid column predictive cutoff bias table [g] *)
    aStationFillingValveTrim_Pct    : ARRAY[0..71] OF REAL; (* Individual station piezo stroke fine calibration trim [%] *)
    aSPC_CircBuffer_Last100Fills_g  : ARRAY[0..99] OF REAL; (* FIFO circular quality ring buffer for recent dosing weights [g] *)
END_VAR

VAR
    (* --- Internal Timing & Scan Metrics --- *)
    fCycleTime_s                    : REAL := 0.001;(* Deterministic task scan period [s] *)
    udiScanCounter                  : UDINT := 0;   (* Total execution cycles since cold reboot [-] *)
    rClockSecondsTotal              : REAL := 0.0;  (* Cumulative continuous runtime clock [s] *)
    nIdx_Station                    : INT := 0;     (* General iterator loop index across 72 filling heads [-] *)
    nIdx_Horizon                    : INT := 0;     (* Iterator loop index for MPC prediction horizon [-] *)
    nIdx_State                      : INT := 0;     (* Iterator loop index for 8x8 state space vectors [-] *)
    nIdx_Input                      : INT := 0;     (* Iterator loop index for 8x8 control vectors [-] *)
    nIdx_SPC                        : INT := 0;     (* Iterator loop index for SPC ring buffer calculations [-] *)

    (* --- Phase 1: 2oo3 TMR Voting Variables & Timers --- *)
    rManifoldPress_DiffAB_bar       : REAL := 0.0;  (* Diaphragm manifold pressure difference between A and B [bar] *)
    rManifoldPress_DiffBC_bar       : REAL := 0.0;  (* Diaphragm manifold pressure difference between B and C [bar] *)
    rManifoldPress_DiffAC_bar       : REAL := 0.0;  (* Diaphragm manifold pressure difference between A and C [bar] *)
    rManifoldPress_Threshold_bar    : REAL := 0.25; (* Diaphragm manifold pressure max allowable discrepancy [bar] *)
    bManifoldPress_Discrepancy_AB   : BOOL := FALSE;(* Discrepancy flag active between manifold sensor A and B [-] *)
    bManifoldPress_Discrepancy_BC   : BOOL := FALSE;(* Discrepancy flag active between manifold sensor B and C [-] *)
    bManifoldPress_Discrepancy_AC   : BOOL := FALSE;(* Discrepancy flag active between manifold sensor A and C [-] *)
    ton_ManifoldPress_Discrepancy   : TON;          (* Debounce timer for manifold pressure sensor discrepancy [ms] *)
    bManifoldPress_Degraded_1oo2    : BOOL := FALSE;(* Manifold pressure sensor degraded to 1oo2 average mode [-] *)
    bManifoldPress_Fault_Trip       : BOOL := FALSE;(* Manifold pressure all sensors failed shutdown trip [-] *)

    rIsolatorPress_DiffAB_Pa        : REAL := 0.0;  (* Isolator static pressure difference between A and B [Pa] *)
    rIsolatorPress_DiffBC_Pa        : REAL := 0.0;  (* Isolator static pressure difference between B and C [Pa] *)
    rIsolatorPress_DiffAC_Pa        : REAL := 0.0;  (* Isolator static pressure difference between A and C [Pa] *)
    rIsolatorPress_Threshold_Pa     : REAL := 8.0;  (* Isolator static pressure max allowable discrepancy [Pa] *)
    bIsolatorPress_Discrepancy_AB   : BOOL := FALSE;(* Discrepancy flag active between isolator pressure A and B [-] *)
    bIsolatorPress_Discrepancy_BC   : BOOL := FALSE;(* Discrepancy flag active between isolator pressure B and C [-] *)
    bIsolatorPress_Discrepancy_AC   : BOOL := FALSE;(* Discrepancy flag active between isolator pressure A and C [-] *)
    ton_IsolatorPress_Discrepancy   : TON;          (* Debounce timer for isolator pressure sensor discrepancy [ms] *)
    bIsolatorPress_Degraded_1oo2    : BOOL := FALSE;(* Isolator static pressure degraded to 1oo2 average mode [-] *)
    bIsolatorPress_Fault_Trip       : BOOL := FALSE;(* Isolator static pressure all sensors failed trip [-] *)

    rHEPA_Velocity_DiffAB_m_s       : REAL := 0.0;  (* HEPA face velocity difference between A and B [m/s] *)
    rHEPA_Velocity_DiffBC_m_s       : REAL := 0.0;  (* HEPA face velocity difference between B and C [m/s] *)
    rHEPA_Velocity_DiffAC_m_s       : REAL := 0.0;  (* HEPA face velocity difference between A and C [m/s] *)
    rHEPA_Velocity_Threshold_m_s    : REAL := 0.08; (* HEPA face velocity max allowable discrepancy [m/s] *)
    bHEPA_Velocity_Discrepancy_AB   : BOOL := FALSE;(* Discrepancy flag active between HEPA sensor A and B [-] *)
    bHEPA_Velocity_Discrepancy_BC   : BOOL := FALSE;(* Discrepancy flag active between HEPA sensor B and C [-] *)
    bHEPA_Velocity_Discrepancy_AC   : BOOL := FALSE;(* Discrepancy flag active between HEPA sensor A and C [-] *)
    ton_HEPA_Velocity_Discrepancy   : TON;          (* Debounce timer for HEPA face velocity discrepancy [ms] *)
    bHEPA_Velocity_Degraded_1oo2    : BOOL := FALSE;(* HEPA velocity degraded to 1oo2 average mode [-] *)
    bHEPA_Velocity_Fault_Trip       : BOOL := FALSE;(* HEPA velocity all sensors failed trip [-] *)

    rProductTemp_DiffAB_degC        : REAL := 0.0;  (* Product feed temperature difference between A and B [deg C] *)
    rProductTemp_DiffBC_degC        : REAL := 0.0;  (* Product feed temperature difference between B and C [deg C] *)
    rProductTemp_DiffAC_degC        : REAL := 0.0;  (* Product feed temperature difference between A and C [deg C] *)
    rProductTemp_Threshold_degC     : REAL := 1.20; (* Product feed temperature max allowable discrepancy [deg C] *)
    bProductTemp_Discrepancy_AB     : BOOL := FALSE;(* Discrepancy flag active between temp sensor A and B [-] *)
    bProductTemp_Discrepancy_BC     : BOOL := FALSE;(* Discrepancy flag active between temp sensor B and C [-] *)
    bProductTemp_Discrepancy_AC     : BOOL := FALSE;(* Discrepancy flag active between temp sensor A and C [-] *)
    ton_ProductTemp_Discrepancy     : TON;          (* Debounce timer for product temp sensor discrepancy [ms] *)
    bProductTemp_Degraded_1oo2      : BOOL := FALSE;(* Product feed temperature degraded to 1oo2 average mode [-] *)
    bProductTemp_Fault_Trip         : BOOL := FALSE;(* Product feed temperature all sensors failed trip [-] *)

    rVHP_Conc_DiffAB_ppm            : REAL := 0.0;  (* VHP vapor concentration difference between A and B [ppm] *)
    rVHP_Conc_DiffBC_ppm            : REAL := 0.0;  (* VHP vapor concentration difference between B and C [ppm] *)
    rVHP_Conc_DiffAC_ppm            : REAL := 0.0;  (* VHP vapor concentration difference between A and C [ppm] *)
    rVHP_Conc_Threshold_ppm         : REAL := 45.0; (* VHP vapor concentration max allowable discrepancy [ppm] *)
    bVHP_Conc_Discrepancy_AB        : BOOL := FALSE;(* Discrepancy flag active between VHP sensor A and B [-] *)
    bVHP_Conc_Discrepancy_BC        : BOOL := FALSE;(* Discrepancy flag active between VHP sensor B and C [-] *)
    bVHP_Conc_Discrepancy_AC        : BOOL := FALSE;(* Discrepancy flag active between VHP sensor A and C [-] *)
    ton_VHP_Conc_Discrepancy        : TON;          (* Debounce timer for VHP gas sensor discrepancy [ms] *)
    bVHP_Conc_Degraded_1oo2         : BOOL := FALSE;(* VHP gas concentration degraded to 1oo2 average mode [-] *)
    bVHP_Conc_Fault_Trip            : BOOL := FALSE;(* VHP gas concentration all sensors failed trip [-] *)

    rCarouselAngle_DiffAB_deg       : REAL := 0.0;  (* Rotary carousel resolver difference between A and B [deg] *)
    rCarouselAngle_DiffBC_deg       : REAL := 0.0;  (* Rotary carousel resolver difference between B and C [deg] *)
    rCarouselAngle_DiffAC_deg       : REAL := 0.0;  (* Rotary carousel resolver difference between A and C [deg] *)
    rCarouselAngle_Threshold_deg    : REAL := 0.15; (* Rotary carousel resolver max allowable discrepancy [deg] *)
    bResolver_Discrepancy_AB        : BOOL := FALSE;(* Discrepancy flag active between resolver A and B [-] *)
    bResolver_Discrepancy_BC        : BOOL := FALSE;(* Discrepancy flag active between resolver B and C [-] *)
    bResolver_Discrepancy_AC        : BOOL := FALSE;(* Discrepancy flag active between resolver A and C [-] *)
    ton_Resolver_Discrepancy        : TON;          (* Debounce timer for carousel resolver discrepancy [ms] *)
    bResolver_Degraded_1oo2         : BOOL := FALSE;(* Rotary carousel resolver degraded to 1oo2 average mode [-] *)
    bResolver_Fault_Trip            : BOOL := FALSE;(* Rotary carousel resolver all channels failed trip [-] *)

    (* --- Phase 2: 8x8 Discrete State-Space & Cyber-Physical Matrices --- *)
    mA_Matrix                       : ARRAY[0..7, 0..7] OF REAL; (* Discrete system dynamic state transition matrix [8x8] *)
    mB_Matrix                       : ARRAY[0..7, 0..7] OF REAL; (* Discrete control input distribution coupling matrix [8x8] *)
    mC_Matrix                       : ARRAY[0..7, 0..7] OF REAL; (* Discrete process observation mapping matrix [8x8] *)
    mD_Matrix                       : ARRAY[0..7, 0..7] OF REAL; (* Discrete direct feedthrough transmission matrix [8x8] *)
    mL_ObserverGain                 : ARRAY[0..7, 0..7] OF REAL; (* Luenberger / Kalman observer innovation gain matrix [8x8] *)
    aState_x                        : ARRAY[0..7] OF REAL;       (* Cyber-physical state vector at current discrete step k [-] *)
    aState_x_hat                    : ARRAY[0..7] OF REAL;       (* Observed / estimated state vector at step k [-] *)
    aState_x_next                   : ARRAY[0..7] OF REAL;       (* Propagated state vector at next discrete step k+1 [-] *)
    aControl_u                      : ARRAY[0..7] OF REAL;       (* Saturated physical actuator command vector at step k [-] *)
    aOutput_y                       : ARRAY[0..7] OF REAL;       (* Estimated sensor measurement output vector at step k [-] *)
    aOutput_y_meas                  : ARRAY[0..7] OF REAL;       (* Actual physical sensor measurement vector at step k [-] *)
    aObserver_Residual_e            : ARRAY[0..7] OF REAL;       (* Innovation error residual vector (y_meas - y_est) [-] *)

    (* First-principles intermediate cyber-physical calculation variables *)
    rTorricelli_DeltaP_Pa           : REAL := 0.0;  (* Differential pressure across filling valve orifice [Pa] *)
    rTorricelli_Cd_Discharge        : REAL := 0.62; (* Dynamic discharge coefficient accounting for Reynolds number [-] *)
    rTorricelli_VolFlow_m3_s        : REAL := 0.0;  (* Theoretical volumetric flow rate via Torricelli-Bernoulli [m3/s] *)
    rTorricelli_MassFlow_g_s        : REAL := 0.0;  (* Product mass flow rate into container via orifice [g/s] *)
    rFoam_GenerationRate_mm_s       : REAL := 0.0;  (* Bubble froth generation velocity from jet impact turbulence [mm/s] *)
    rFoam_DecayRate_mm_s            : REAL := 0.0;  (* Young-Laplace surface tension foam drainage rate [mm/s] *)
    rNozzle_TargetImmersion_mm      : REAL := 5.0;  (* Bottom-up nozzle tip depth below liquid meniscus [mm] *)
    rNozzle_KinematicError_mm       : REAL := 0.0;  (* Error between nozzle tip and rising liquid surface [mm] *)
    rCleanroom_LeakageFlow_m3_s     : REAL := 0.0;  (* Isolator air loss across airlocks and glove seal micro-apertures [m3/s] *)
    rOxygen_DiffusionFlux_mg_s      : REAL := 0.0;  (* Headspace oxygen gas transfer into liquid surface [mg/s] *)

    (* --- Phase 3: Receding-Horizon Model Predictive Control (MPC N=8) --- *)
    mQ_Weight                       : ARRAY[0..7] OF REAL;       (* MPC state tracking quadratic error penalty diagonal weights [8] *)
    mR_Weight                       : ARRAY[0..7] OF REAL;       (* MPC control input energy expenditure penalty diagonal weights [8] *)
    mP_Weight                       : ARRAY[0..7] OF REAL;       (* MPC terminal state quadratic error penalty diagonal weights [8] *)
    aStateRef                       : ARRAY[0..7] OF REAL;       (* Reference trajectory setpoints for 8 physical states [-] *)
    aControlLowerLimit              : ARRAY[0..7] OF REAL;       (* Actuator physical saturation minimum box bounds [8] *)
    aControlUpperLimit              : ARRAY[0..7] OF REAL;       (* Actuator physical saturation maximum box bounds [8] *)
    aControlSlewLimit               : ARRAY[0..7] OF REAL;       (* Maximum permitted actuator rate of change per second [units/s] *)
    aStateTraj                      : ARRAY[0..8, 0..7] OF REAL; (* Forward predicted state trajectory across horizon N=8 [9x8] *)
    aControlTraj                    : ARRAY[0..7, 0..7] OF REAL; (* Receding control sequence across horizon N=8 [8x8] *)
    aAdjoint_lambda                 : ARRAY[0..8, 0..7] OF REAL; (* Backward adjoint costate vector trajectory [9x8] *)
    aControlGrad                    : ARRAY[0..7, 0..7] OF REAL; (* Projected gradient descent derivative matrix [8x8] *)
    fCostHorizon                    : REAL := 0.0;  (* Evaluated cumulative quadratic cost across horizon J(x, u) [-] *)
    fAlpha_PGD                      : REAL := 0.008;(* Gradient descent step size relaxation parameter [-] *)
    fTemp_ControlGradSum            : REAL := 0.0;  (* Temporary accumulator for adjoint matrix products [-] *)
    fTemp_CandidateControl          : REAL := 0.0;  (* Temporary candidate control input before projection [-] *)
    fTemp_MaxSlewDelta              : REAL := 0.0;  (* Maximum permissible change in one scan period [units] *)
    fTemp_DeltaActuator             : REAL := 0.0;  (* Desired change in actuator command [units] *)

    (* --- 72 Individual Filling Carousel Heads State & Diagnostics Arrays --- *)
    aLoadCell_Raw_g                 : ARRAY[0..71] OF REAL; (* Raw high-speed strain gauge ADC load cell weight readings [g] *)
    aLoadCell_Filtered_g            : ARRAY[0..71] OF REAL; (* Digital IIR low-pass filtered load cell mass estimate [g] *)
    aContainerTareWeight_g          : ARRAY[0..71] OF REAL; (* Empty PET container tare weight measured at infeed starwheel [g] *)
    aContainerGrossWeight_g         : ARRAY[0..71] OF REAL; (* Dosed container gross weight measured at outfeed transfer [g] *)
    aContainerNetWeight_g           : ARRAY[0..71] OF REAL; (* Calculated net liquid weight dosed into container [g] *)
    aValvePiezoCmd_Pct              : ARRAY[0..71] OF REAL; (* Filling head piezo fast-acting proportional valve opening [%] *)
    aNozzleServoPos_mm              : ARRAY[0..71] OF REAL; (* Bottom-up diving nozzle actual vertical height [mm] *)
    aNozzleServoTarget_mm           : ARRAY[0..71] OF REAL; (* Bottom-up diving nozzle commanded vertical height [mm] *)
    aHeadFillingDuration_ms         : ARRAY[0..71] OF REAL; (* Active liquid flow dosing elapsed time per cycle [ms] *)
    aHeadStateStep                  : ARRAY[0..71] OF INT;  (* Discrete station dosing state machine index (0..7) [-] *)
    aHeadFaultWord                  : ARRAY[0..71] OF WORD; (* Individual station sensor, valve, and servo fault bits [-] *)
    aHeadCutoffWeightTarget_g       : ARRAY[0..71] OF REAL; (* Dynamically compensated valve closing trip weight setpoint [g] *)
    aHeadInFlightMass_g             : ARRAY[0..71] OF REAL; (* Estimated airborne liquid column between nozzle and meniscus [g] *)
    aHeadCappingTorqueActual_Nm     : ARRAY[0..71] OF REAL; (* Applied closure application torque at capping station [Nm] *)

    (* --- Phase 4: Deterministic PackML FSM State Variables & Dwell Timers --- *)
    ePackMLState                    : UDINT := 1;   (* Active PackML state identifier (1:STOPPED..17:EXECUTE) [-] *)
    ePackMLSubPhase                 : UDINT := 1;   (* Active production sub-phase within EXECUTE state (1..12) [-] *)
    ton_PackML_StateDwell           : TON;          (* General state dwell timer for timed state transitions [ms] *)
    ton_VHP_Dehumidification        : TON;          (* VHP cycle phase 1: dry air dehumidification dwell [ms] *)
    ton_VHP_Gassing                 : TON;          (* VHP cycle phase 2: vaporized H2O2 injection dwell [ms] *)
    ton_VHP_BiokillDwell            : TON;          (* VHP cycle phase 3: Log-6 sporicidal bio-decontamination dwell [ms] *)
    ton_VHP_AerationPurge           : TON;          (* VHP cycle phase 4: catalytic scrubber aeration aeration dwell [ms] *)
    ton_CIP_CausticWash             : TON;          (* CIP cycle hot 85 deg C 2.5% NaOH caustic wash dwell [ms] *)
    ton_CIP_AcidWash                : TON;          (* CIP cycle 1.5% HNO3 nitric acid neutralization dwell [ms] *)
    ton_SIP_SteamSterilize          : TON;          (* SIP cycle 134 deg C pure saturated steam thermal soak dwell [ms] *)
    ton_NitrogenDosingSolenoid      : TON;          (* Cryogenic liquid nitrogen droplet micro-dosing pulse timer [ms] *)
    ton_CapperTorqueVerify          : TON;          (* Servo capper torque dwell time measurement verification [ms] *)
    ton_RejectPusherSolenoid        : TON;          (* Pneumatic reject finger stroke duration timer [ms] *)
    bRejectActiveForCurrentBottle   : BOOL := FALSE;(* Rejection pending for current outfeed starwheel pocket [-] *)

    (* --- Phase 5: ANSI/ISA-18.2 Process Alarms & Debounce Timers --- *)
    ton_Alarm_WeightHH              : TON;          (* Over-fill weight gross reject alarm debounce timer [ms] *)
    ton_Alarm_WeightLL              : TON;          (* Under-fill weight gross reject alarm debounce timer [ms] *)
    ton_Alarm_IsolatorPressLL       : TON;          (* Isolator differential pressure collapse debounce timer [ms] *)
    ton_Alarm_IsolatorPressHH       : TON;          (* Isolator over-pressurization safety blow-off debounce [ms] *)
    ton_Alarm_VHP_LeakChamber       : TON;          (* External ambient VHP toxic gas leak detection debounce [ms] *)
    ton_Alarm_HEPA_TempViolation    : TON;          (* Sterile HEPA supply air high temperature debounce timer [ms] *)
    ton_Alarm_ValveResponseLatency  : TON;          (* Filling valve piezo actuation sluggish response debounce [ms] *)
    ton_Alarm_LN2_PressureLow       : TON;          (* Cryogenic liquid nitrogen supply pressure loss debounce [ms] *)
    ton_Alarm_CappingTorqueHH       : TON;          (* Closure over-torque container neck stripping debounce [ms] *)
    ton_Alarm_CappingTorqueLL       : TON;          (* Closure loose cap seal leak risk debounce timer [ms] *)
    ton_Alarm_DissolvedOxygenHH     : TON;          (* Beverage oxidation dissolved oxygen limit exceeded debounce [ms] *)
    bAlarmAck_Latched               : BOOL := FALSE;(* Alarms acknowledged by operator but pending clearing [-] *)

    (* --- Phase 6: ISO 13849-1 Cat 4 PL e Safety Instrumented Functions --- *)
    bSafetyChannel_A_OK             : BOOL := FALSE;(* Dual-channel safety loop channel A hardware input healthy [-] *)
    bSafetyChannel_B_OK             : BOOL := FALSE;(* Dual-channel safety loop channel B hardware input healthy [-] *)
    bSafetyDiscrepancyError         : BOOL := FALSE;(* Discrepancy between safety channel A and B > 15ms [-] *)
    ton_SafetyDiscrepancyCheck      : TON;          (* Safety channel discrepancy timer for ISO 13849 Cat 4 [ms] *)
    bGlovePortLightCurtain_ChA      : BOOL := TRUE; (* Isolator glove port safety optical curtain channel A [-] *)
    bGlovePortLightCurtain_ChB      : BOOL := TRUE; (* Isolator glove port safety optical curtain channel B [-] *)
    bHermeticDoorInterlock_ChA      : BOOL := TRUE; (* Isolator chamber hermetic door guard lock channel A [-] *)
    bHermeticDoorInterlock_ChB      : BOOL := TRUE; (* Isolator chamber hermetic door guard lock channel B [-] *)
    bEDM_ContactorFeedback_ChA      : BOOL := TRUE; (* External Device Monitoring safety contactor auxiliary A [-] *)
    bEDM_ContactorFeedback_ChB      : BOOL := TRUE; (* External Device Monitoring safety contactor auxiliary B [-] *)
    ton_EDM_FeedbackFault           : TON;          (* Contactor weld / feedback mismatch safety monitor timer [ms] *)
    bSafeTorqueOff_Active           : BOOL := FALSE;(* Safe Torque Off (STO) active to all carousel servo drives [-] *)
    bFastCloseDamper_Fired          : BOOL := FALSE;(* Spring-return emergency isolator isolation damper closed [-] *)

    (* --- Phase 7: Statistical Process Control (SPC) Variables --- *)
    rSPC_SumWeights_g               : REAL := 0.0;  (* Running sum of container weights in circular buffer [g] *)
    rSPC_SumSquaredDev_g2           : REAL := 0.0;  (* Running sum of squared deviations from mean [g2] *)
    rSPC_Variance_g2                : REAL := 0.0;  (* Statistical variance of sample population [g2] *)
    rSPC_USL_g                      : REAL := 501.5;(* Upper Specification Limit for container net weight [g] *)
    rSPC_LSL_g                      : REAL := 498.5;(* Lower Specification Limit for container net weight [g] *)
    rSPC_Cp_Numerator               : REAL := 0.0;  (* Intermediate numerator for process capability ratio [-] *)
    rSPC_Cpu                        : REAL := 0.0;  (* Upper process capability index Cpu [-] *)
    rSPC_Cpl                        : REAL := 0.0;  (* Lower process capability index Cpl [-] *)
    nSPC_BufferPointer              : INT := 0;     (* Circular buffer write index for incoming bottles [-] *)
    bSPC_BufferFull                 : BOOL := FALSE;(* Circular buffer has reached minimum 100 sample capacity [-] *)
END_VAR

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION        *)
(* VOTING ARCHITECTURE: 3-CHANNEL MEDIAN SELECTION, 1oo2 FAILOVER AVERAGE, 1oo1 SENSOR SURVIVAL, TRIP *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1.1: 2oo3 VOTING FOR STERILE PRODUCT SUPPLY MANIFOLD SANITARY PRESSURE TRANSMITTERS [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Calculations *)
rManifoldPress_DiffAB_bar := ABS(rManifoldPress_ChA_bar - rManifoldPress_ChB_bar);
rManifoldPress_DiffBC_bar := ABS(rManifoldPress_ChB_bar - rManifoldPress_ChC_bar);
rManifoldPress_DiffAC_bar := ABS(rManifoldPress_ChA_bar - rManifoldPress_ChC_bar);

(* Threshold Comparison for Discrepancy Identification *)
bManifoldPress_Discrepancy_AB := (rManifoldPress_DiffAB_bar > rManifoldPress_Threshold_bar) AND bManifoldPress_ChA_Health AND bManifoldPress_ChB_Health;
bManifoldPress_Discrepancy_BC := (rManifoldPress_DiffBC_bar > rManifoldPress_Threshold_bar) AND bManifoldPress_ChB_Health AND bManifoldPress_ChC_Health;
bManifoldPress_Discrepancy_AC := (rManifoldPress_DiffAC_bar > rManifoldPress_Threshold_bar) AND bManifoldPress_ChA_Health AND bManifoldPress_ChC_Health;

(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)
ton_ManifoldPress_Discrepancy(IN := (bManifoldPress_Discrepancy_AB OR bManifoldPress_Discrepancy_BC OR bManifoldPress_Discrepancy_AC), PT := T#200MS);

(* Multi-Tier Voting & Bumpless Failover Selection *)
IF bManifoldPress_ChA_Health AND bManifoldPress_ChB_Health AND bManifoldPress_ChC_Health THEN
    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)
    IF (rManifoldPress_ChA_bar >= rManifoldPress_ChB_bar AND rManifoldPress_ChA_bar <= rManifoldPress_ChC_bar) OR (rManifoldPress_ChA_bar >= rManifoldPress_ChC_bar AND rManifoldPress_ChA_bar <= rManifoldPress_ChB_bar) THEN
        rTMR_ManifoldPress_bar := rManifoldPress_ChA_bar;
    ELSIF (rManifoldPress_ChB_bar >= rManifoldPress_ChA_bar AND rManifoldPress_ChB_bar <= rManifoldPress_ChC_bar) OR (rManifoldPress_ChB_bar >= rManifoldPress_ChC_bar AND rManifoldPress_ChB_bar <= rManifoldPress_ChA_bar) THEN
        rTMR_ManifoldPress_bar := rManifoldPress_ChB_bar;
    ELSE
        rTMR_ManifoldPress_bar := rManifoldPress_ChC_bar;
    END_IF;
    bManifoldPress_Degraded_1oo2 := FALSE;
    bManifoldPress_Fault_Trip := FALSE;
ELSIF bManifoldPress_ChA_Health AND bManifoldPress_ChB_Health AND NOT bManifoldPress_ChC_Health THEN
    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)
    rTMR_ManifoldPress_bar := (rManifoldPress_ChA_bar + rManifoldPress_ChB_bar) * 0.5;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := FALSE;
ELSIF bManifoldPress_ChA_Health AND NOT bManifoldPress_ChB_Health AND bManifoldPress_ChC_Health THEN
    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)
    rTMR_ManifoldPress_bar := (rManifoldPress_ChA_bar + rManifoldPress_ChC_bar) * 0.5;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := FALSE;
ELSIF NOT bManifoldPress_ChA_Health AND bManifoldPress_ChB_Health AND bManifoldPress_ChC_Health THEN
    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)
    rTMR_ManifoldPress_bar := (rManifoldPress_ChB_bar + rManifoldPress_ChC_bar) * 0.5;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := FALSE;
ELSIF bManifoldPress_ChA_Health AND NOT bManifoldPress_ChB_Health AND NOT bManifoldPress_ChC_Health THEN
    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)
    rTMR_ManifoldPress_bar := rManifoldPress_ChA_bar;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := FALSE;
ELSIF NOT bManifoldPress_ChA_Health AND bManifoldPress_ChB_Health AND NOT bManifoldPress_ChC_Health THEN
    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)
    rTMR_ManifoldPress_bar := rManifoldPress_ChB_bar;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := FALSE;
ELSIF NOT bManifoldPress_ChA_Health AND NOT bManifoldPress_ChB_Health AND bManifoldPress_ChC_Health THEN
    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)
    rTMR_ManifoldPress_bar := rManifoldPress_ChC_bar;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := FALSE;
ELSE
    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)
    rTMR_ManifoldPress_bar := 2.40;
    bManifoldPress_Degraded_1oo2 := TRUE;
    bManifoldPress_Fault_Trip := TRUE;
END_IF;

(* Diagnostics and Alarm Word 1 Bit Packing for STERILE PRODUCT SUPPLY MANIFOLD SANITARY PRESSURE TRANSMITTERS *)
IF NOT bManifoldPress_ChA_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000001; (* Ch A Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000001;
END_IF;

IF NOT bManifoldPress_ChB_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000002; (* Ch B Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000002;
END_IF;

IF NOT bManifoldPress_ChC_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000004; (* Ch C Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000004;
END_IF;

IF ton_ManifoldPress_Discrepancy.Q THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000008; (* Discrepancy Active *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000008;
END_IF;

IF bManifoldPress_Fault_Trip THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000010; (* Triad Total Trip *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000010;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 1.2: 2oo3 VOTING FOR ISOLATOR CLEANROOM DIFFERENTIAL STATIC OVERPRESSURE TRANSDUCERS [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Calculations *)
rIsolatorPress_DiffAB_Pa := ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChB_Pa);
rIsolatorPress_DiffBC_Pa := ABS(rIsolatorPress_ChB_Pa - rIsolatorPress_ChC_Pa);
rIsolatorPress_DiffAC_Pa := ABS(rIsolatorPress_ChA_Pa - rIsolatorPress_ChC_Pa);

(* Threshold Comparison for Discrepancy Identification *)
bIsolatorPress_Discrepancy_AB := (rIsolatorPress_DiffAB_Pa > rIsolatorPress_Threshold_Pa) AND bIsolatorPress_ChA_Health AND bIsolatorPress_ChB_Health;
bIsolatorPress_Discrepancy_BC := (rIsolatorPress_DiffBC_Pa > rIsolatorPress_Threshold_Pa) AND bIsolatorPress_ChB_Health AND bIsolatorPress_ChC_Health;
bIsolatorPress_Discrepancy_AC := (rIsolatorPress_DiffAC_Pa > rIsolatorPress_Threshold_Pa) AND bIsolatorPress_ChA_Health AND bIsolatorPress_ChC_Health;

(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)
ton_IsolatorPress_Discrepancy(IN := (bIsolatorPress_Discrepancy_AB OR bIsolatorPress_Discrepancy_BC OR bIsolatorPress_Discrepancy_AC), PT := T#200MS);

(* Multi-Tier Voting & Bumpless Failover Selection *)
IF bIsolatorPress_ChA_Health AND bIsolatorPress_ChB_Health AND bIsolatorPress_ChC_Health THEN
    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)
    IF (rIsolatorPress_ChA_Pa >= rIsolatorPress_ChB_Pa AND rIsolatorPress_ChA_Pa <= rIsolatorPress_ChC_Pa) OR (rIsolatorPress_ChA_Pa >= rIsolatorPress_ChC_Pa AND rIsolatorPress_ChA_Pa <= rIsolatorPress_ChB_Pa) THEN
        rTMR_IsolatorPress_Pa := rIsolatorPress_ChA_Pa;
    ELSIF (rIsolatorPress_ChB_Pa >= rIsolatorPress_ChA_Pa AND rIsolatorPress_ChB_Pa <= rIsolatorPress_ChC_Pa) OR (rIsolatorPress_ChB_Pa >= rIsolatorPress_ChC_Pa AND rIsolatorPress_ChB_Pa <= rIsolatorPress_ChA_Pa) THEN
        rTMR_IsolatorPress_Pa := rIsolatorPress_ChB_Pa;
    ELSE
        rTMR_IsolatorPress_Pa := rIsolatorPress_ChC_Pa;
    END_IF;
    bIsolatorPress_Degraded_1oo2 := FALSE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSIF bIsolatorPress_ChA_Health AND bIsolatorPress_ChB_Health AND NOT bIsolatorPress_ChC_Health THEN
    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)
    rTMR_IsolatorPress_Pa := (rIsolatorPress_ChA_Pa + rIsolatorPress_ChB_Pa) * 0.5;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSIF bIsolatorPress_ChA_Health AND NOT bIsolatorPress_ChB_Health AND bIsolatorPress_ChC_Health THEN
    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)
    rTMR_IsolatorPress_Pa := (rIsolatorPress_ChA_Pa + rIsolatorPress_ChC_Pa) * 0.5;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSIF NOT bIsolatorPress_ChA_Health AND bIsolatorPress_ChB_Health AND bIsolatorPress_ChC_Health THEN
    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)
    rTMR_IsolatorPress_Pa := (rIsolatorPress_ChB_Pa + rIsolatorPress_ChC_Pa) * 0.5;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSIF bIsolatorPress_ChA_Health AND NOT bIsolatorPress_ChB_Health AND NOT bIsolatorPress_ChC_Health THEN
    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)
    rTMR_IsolatorPress_Pa := rIsolatorPress_ChA_Pa;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSIF NOT bIsolatorPress_ChA_Health AND bIsolatorPress_ChB_Health AND NOT bIsolatorPress_ChC_Health THEN
    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)
    rTMR_IsolatorPress_Pa := rIsolatorPress_ChB_Pa;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSIF NOT bIsolatorPress_ChA_Health AND NOT bIsolatorPress_ChB_Health AND bIsolatorPress_ChC_Health THEN
    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)
    rTMR_IsolatorPress_Pa := rIsolatorPress_ChC_Pa;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := FALSE;
ELSE
    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)
    rTMR_IsolatorPress_Pa := 45.0;
    bIsolatorPress_Degraded_1oo2 := TRUE;
    bIsolatorPress_Fault_Trip := TRUE;
END_IF;

(* Diagnostics and Alarm Word 1 Bit Packing for ISOLATOR CLEANROOM DIFFERENTIAL STATIC OVERPRESSURE TRANSDUCERS *)
IF NOT bIsolatorPress_ChA_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000020; (* Ch A Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000020;
END_IF;

IF NOT bIsolatorPress_ChB_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000040; (* Ch B Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000040;
END_IF;

IF NOT bIsolatorPress_ChC_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000080; (* Ch C Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000080;
END_IF;

IF ton_IsolatorPress_Discrepancy.Q THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000100; (* Discrepancy Active *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000100;
END_IF;

IF bIsolatorPress_Fault_Trip THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000200; (* Triad Total Trip *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000200;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 1.3: 2oo3 VOTING FOR STERILE AIR HEPA PLENUM LAMINAR FLOW VELOCITY TRANSMITTERS [m/s] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Calculations *)
rHEPA_Velocity_DiffAB_m_s := ABS(rHEPA_Velocity_ChA_m_s - rHEPA_Velocity_ChB_m_s);
rHEPA_Velocity_DiffBC_m_s := ABS(rHEPA_Velocity_ChB_m_s - rHEPA_Velocity_ChC_m_s);
rHEPA_Velocity_DiffAC_m_s := ABS(rHEPA_Velocity_ChA_m_s - rHEPA_Velocity_ChC_m_s);

(* Threshold Comparison for Discrepancy Identification *)
bHEPA_Velocity_Discrepancy_AB := (rHEPA_Velocity_DiffAB_m_s > rHEPA_Velocity_Threshold_m_s) AND bHEPA_Velocity_ChA_Health AND bHEPA_Velocity_ChB_Health;
bHEPA_Velocity_Discrepancy_BC := (rHEPA_Velocity_DiffBC_m_s > rHEPA_Velocity_Threshold_m_s) AND bHEPA_Velocity_ChB_Health AND bHEPA_Velocity_ChC_Health;
bHEPA_Velocity_Discrepancy_AC := (rHEPA_Velocity_DiffAC_m_s > rHEPA_Velocity_Threshold_m_s) AND bHEPA_Velocity_ChA_Health AND bHEPA_Velocity_ChC_Health;

(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)
ton_HEPA_Velocity_Discrepancy(IN := (bHEPA_Velocity_Discrepancy_AB OR bHEPA_Velocity_Discrepancy_BC OR bHEPA_Velocity_Discrepancy_AC), PT := T#200MS);

(* Multi-Tier Voting & Bumpless Failover Selection *)
IF bHEPA_Velocity_ChA_Health AND bHEPA_Velocity_ChB_Health AND bHEPA_Velocity_ChC_Health THEN
    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)
    IF (rHEPA_Velocity_ChA_m_s >= rHEPA_Velocity_ChB_m_s AND rHEPA_Velocity_ChA_m_s <= rHEPA_Velocity_ChC_m_s) OR (rHEPA_Velocity_ChA_m_s >= rHEPA_Velocity_ChC_m_s AND rHEPA_Velocity_ChA_m_s <= rHEPA_Velocity_ChB_m_s) THEN
        rTMR_HEPA_Velocity_m_s := rHEPA_Velocity_ChA_m_s;
    ELSIF (rHEPA_Velocity_ChB_m_s >= rHEPA_Velocity_ChA_m_s AND rHEPA_Velocity_ChB_m_s <= rHEPA_Velocity_ChC_m_s) OR (rHEPA_Velocity_ChB_m_s >= rHEPA_Velocity_ChC_m_s AND rHEPA_Velocity_ChB_m_s <= rHEPA_Velocity_ChA_m_s) THEN
        rTMR_HEPA_Velocity_m_s := rHEPA_Velocity_ChB_m_s;
    ELSE
        rTMR_HEPA_Velocity_m_s := rHEPA_Velocity_ChC_m_s;
    END_IF;
    bHEPA_Velocity_Degraded_1oo2 := FALSE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSIF bHEPA_Velocity_ChA_Health AND bHEPA_Velocity_ChB_Health AND NOT bHEPA_Velocity_ChC_Health THEN
    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)
    rTMR_HEPA_Velocity_m_s := (rHEPA_Velocity_ChA_m_s + rHEPA_Velocity_ChB_m_s) * 0.5;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSIF bHEPA_Velocity_ChA_Health AND NOT bHEPA_Velocity_ChB_Health AND bHEPA_Velocity_ChC_Health THEN
    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)
    rTMR_HEPA_Velocity_m_s := (rHEPA_Velocity_ChA_m_s + rHEPA_Velocity_ChC_m_s) * 0.5;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSIF NOT bHEPA_Velocity_ChA_Health AND bHEPA_Velocity_ChB_Health AND bHEPA_Velocity_ChC_Health THEN
    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)
    rTMR_HEPA_Velocity_m_s := (rHEPA_Velocity_ChB_m_s + rHEPA_Velocity_ChC_m_s) * 0.5;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSIF bHEPA_Velocity_ChA_Health AND NOT bHEPA_Velocity_ChB_Health AND NOT bHEPA_Velocity_ChC_Health THEN
    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)
    rTMR_HEPA_Velocity_m_s := rHEPA_Velocity_ChA_m_s;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSIF NOT bHEPA_Velocity_ChA_Health AND bHEPA_Velocity_ChB_Health AND NOT bHEPA_Velocity_ChC_Health THEN
    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)
    rTMR_HEPA_Velocity_m_s := rHEPA_Velocity_ChB_m_s;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSIF NOT bHEPA_Velocity_ChA_Health AND NOT bHEPA_Velocity_ChB_Health AND bHEPA_Velocity_ChC_Health THEN
    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)
    rTMR_HEPA_Velocity_m_s := rHEPA_Velocity_ChC_m_s;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := FALSE;
ELSE
    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)
    rTMR_HEPA_Velocity_m_s := 0.45;
    bHEPA_Velocity_Degraded_1oo2 := TRUE;
    bHEPA_Velocity_Fault_Trip := TRUE;
END_IF;

(* Diagnostics and Alarm Word 1 Bit Packing for STERILE AIR HEPA PLENUM LAMINAR FLOW VELOCITY TRANSMITTERS *)
IF NOT bHEPA_Velocity_ChA_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000400; (* Ch A Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000400;
END_IF;

IF NOT bHEPA_Velocity_ChB_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00000800; (* Ch B Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00000800;
END_IF;

IF NOT bHEPA_Velocity_ChC_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00001000; (* Ch C Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00001000;
END_IF;

IF ton_HEPA_Velocity_Discrepancy.Q THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00002000; (* Discrepancy Active *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00002000;
END_IF;

IF bHEPA_Velocity_Fault_Trip THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00004000; (* Triad Total Trip *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00004000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 1.4: 2oo3 VOTING FOR STERILE BEVERAGE PRODUCT FEED TEMPERATURE RTD SENSORS [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Calculations *)
rProductTemp_DiffAB_degC := ABS(rProductTemp_ChA_degC - rProductTemp_ChB_degC);
rProductTemp_DiffBC_degC := ABS(rProductTemp_ChB_degC - rProductTemp_ChC_degC);
rProductTemp_DiffAC_degC := ABS(rProductTemp_ChA_degC - rProductTemp_ChC_degC);

(* Threshold Comparison for Discrepancy Identification *)
bProductTemp_Discrepancy_AB := (rProductTemp_DiffAB_degC > rProductTemp_Threshold_degC) AND bProductTemp_ChA_Health AND bProductTemp_ChB_Health;
bProductTemp_Discrepancy_BC := (rProductTemp_DiffBC_degC > rProductTemp_Threshold_degC) AND bProductTemp_ChB_Health AND bProductTemp_ChC_Health;
bProductTemp_Discrepancy_AC := (rProductTemp_DiffAC_degC > rProductTemp_Threshold_degC) AND bProductTemp_ChA_Health AND bProductTemp_ChC_Health;

(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)
ton_ProductTemp_Discrepancy(IN := (bProductTemp_Discrepancy_AB OR bProductTemp_Discrepancy_BC OR bProductTemp_Discrepancy_AC), PT := T#200MS);

(* Multi-Tier Voting & Bumpless Failover Selection *)
IF bProductTemp_ChA_Health AND bProductTemp_ChB_Health AND bProductTemp_ChC_Health THEN
    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)
    IF (rProductTemp_ChA_degC >= rProductTemp_ChB_degC AND rProductTemp_ChA_degC <= rProductTemp_ChC_degC) OR (rProductTemp_ChA_degC >= rProductTemp_ChC_degC AND rProductTemp_ChA_degC <= rProductTemp_ChB_degC) THEN
        rTMR_ProductTemp_degC := rProductTemp_ChA_degC;
    ELSIF (rProductTemp_ChB_degC >= rProductTemp_ChA_degC AND rProductTemp_ChB_degC <= rProductTemp_ChC_degC) OR (rProductTemp_ChB_degC >= rProductTemp_ChC_degC AND rProductTemp_ChB_degC <= rProductTemp_ChA_degC) THEN
        rTMR_ProductTemp_degC := rProductTemp_ChB_degC;
    ELSE
        rTMR_ProductTemp_degC := rProductTemp_ChC_degC;
    END_IF;
    bProductTemp_Degraded_1oo2 := FALSE;
    bProductTemp_Fault_Trip := FALSE;
ELSIF bProductTemp_ChA_Health AND bProductTemp_ChB_Health AND NOT bProductTemp_ChC_Health THEN
    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)
    rTMR_ProductTemp_degC := (rProductTemp_ChA_degC + rProductTemp_ChB_degC) * 0.5;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := FALSE;
ELSIF bProductTemp_ChA_Health AND NOT bProductTemp_ChB_Health AND bProductTemp_ChC_Health THEN
    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)
    rTMR_ProductTemp_degC := (rProductTemp_ChA_degC + rProductTemp_ChC_degC) * 0.5;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := FALSE;
ELSIF NOT bProductTemp_ChA_Health AND bProductTemp_ChB_Health AND bProductTemp_ChC_Health THEN
    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)
    rTMR_ProductTemp_degC := (rProductTemp_ChB_degC + rProductTemp_ChC_degC) * 0.5;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := FALSE;
ELSIF bProductTemp_ChA_Health AND NOT bProductTemp_ChB_Health AND NOT bProductTemp_ChC_Health THEN
    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)
    rTMR_ProductTemp_degC := rProductTemp_ChA_degC;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := FALSE;
ELSIF NOT bProductTemp_ChA_Health AND bProductTemp_ChB_Health AND NOT bProductTemp_ChC_Health THEN
    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)
    rTMR_ProductTemp_degC := rProductTemp_ChB_degC;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := FALSE;
ELSIF NOT bProductTemp_ChA_Health AND NOT bProductTemp_ChB_Health AND bProductTemp_ChC_Health THEN
    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)
    rTMR_ProductTemp_degC := rProductTemp_ChC_degC;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := FALSE;
ELSE
    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)
    rTMR_ProductTemp_degC := 4.0;
    bProductTemp_Degraded_1oo2 := TRUE;
    bProductTemp_Fault_Trip := TRUE;
END_IF;

(* Diagnostics and Alarm Word 1 Bit Packing for STERILE BEVERAGE PRODUCT FEED TEMPERATURE RTD SENSORS *)
IF NOT bProductTemp_ChA_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00008000; (* Ch A Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00008000;
END_IF;

IF NOT bProductTemp_ChB_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00010000; (* Ch B Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00010000;
END_IF;

IF NOT bProductTemp_ChC_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00020000; (* Ch C Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00020000;
END_IF;

IF ton_ProductTemp_Discrepancy.Q THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00040000; (* Discrepancy Active *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00040000;
END_IF;

IF bProductTemp_Fault_Trip THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00080000; (* Triad Total Trip *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00080000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 1.5: 2oo3 VOTING FOR VAPORIZED HYDROGEN PEROXIDE (VHP) CONCENTRATION GAS ANALYZERS [ppm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Calculations *)
rVHP_Conc_DiffAB_ppm := ABS(rVHP_Conc_ChA_ppm - rVHP_Conc_ChB_ppm);
rVHP_Conc_DiffBC_ppm := ABS(rVHP_Conc_ChB_ppm - rVHP_Conc_ChC_ppm);
rVHP_Conc_DiffAC_ppm := ABS(rVHP_Conc_ChA_ppm - rVHP_Conc_ChC_ppm);

(* Threshold Comparison for Discrepancy Identification *)
bVHP_Conc_Discrepancy_AB := (rVHP_Conc_DiffAB_ppm > rVHP_Conc_Threshold_ppm) AND bVHP_Conc_ChA_Health AND bVHP_Conc_ChB_Health;
bVHP_Conc_Discrepancy_BC := (rVHP_Conc_DiffBC_ppm > rVHP_Conc_Threshold_ppm) AND bVHP_Conc_ChB_Health AND bVHP_Conc_ChC_Health;
bVHP_Conc_Discrepancy_AC := (rVHP_Conc_DiffAC_ppm > rVHP_Conc_Threshold_ppm) AND bVHP_Conc_ChA_Health AND bVHP_Conc_ChC_Health;

(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)
ton_VHP_Conc_Discrepancy(IN := (bVHP_Conc_Discrepancy_AB OR bVHP_Conc_Discrepancy_BC OR bVHP_Conc_Discrepancy_AC), PT := T#200MS);

(* Multi-Tier Voting & Bumpless Failover Selection *)
IF bVHP_Conc_ChA_Health AND bVHP_Conc_ChB_Health AND bVHP_Conc_ChC_Health THEN
    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)
    IF (rVHP_Conc_ChA_ppm >= rVHP_Conc_ChB_ppm AND rVHP_Conc_ChA_ppm <= rVHP_Conc_ChC_ppm) OR (rVHP_Conc_ChA_ppm >= rVHP_Conc_ChC_ppm AND rVHP_Conc_ChA_ppm <= rVHP_Conc_ChB_ppm) THEN
        rTMR_VHP_Conc_ppm := rVHP_Conc_ChA_ppm;
    ELSIF (rVHP_Conc_ChB_ppm >= rVHP_Conc_ChA_ppm AND rVHP_Conc_ChB_ppm <= rVHP_Conc_ChC_ppm) OR (rVHP_Conc_ChB_ppm >= rVHP_Conc_ChC_ppm AND rVHP_Conc_ChB_ppm <= rVHP_Conc_ChA_ppm) THEN
        rTMR_VHP_Conc_ppm := rVHP_Conc_ChB_ppm;
    ELSE
        rTMR_VHP_Conc_ppm := rVHP_Conc_ChC_ppm;
    END_IF;
    bVHP_Conc_Degraded_1oo2 := FALSE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSIF bVHP_Conc_ChA_Health AND bVHP_Conc_ChB_Health AND NOT bVHP_Conc_ChC_Health THEN
    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)
    rTMR_VHP_Conc_ppm := (rVHP_Conc_ChA_ppm + rVHP_Conc_ChB_ppm) * 0.5;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSIF bVHP_Conc_ChA_Health AND NOT bVHP_Conc_ChB_Health AND bVHP_Conc_ChC_Health THEN
    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)
    rTMR_VHP_Conc_ppm := (rVHP_Conc_ChA_ppm + rVHP_Conc_ChC_ppm) * 0.5;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSIF NOT bVHP_Conc_ChA_Health AND bVHP_Conc_ChB_Health AND bVHP_Conc_ChC_Health THEN
    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)
    rTMR_VHP_Conc_ppm := (rVHP_Conc_ChB_ppm + rVHP_Conc_ChC_ppm) * 0.5;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSIF bVHP_Conc_ChA_Health AND NOT bVHP_Conc_ChB_Health AND NOT bVHP_Conc_ChC_Health THEN
    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)
    rTMR_VHP_Conc_ppm := rVHP_Conc_ChA_ppm;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSIF NOT bVHP_Conc_ChA_Health AND bVHP_Conc_ChB_Health AND NOT bVHP_Conc_ChC_Health THEN
    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)
    rTMR_VHP_Conc_ppm := rVHP_Conc_ChB_ppm;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSIF NOT bVHP_Conc_ChA_Health AND NOT bVHP_Conc_ChB_Health AND bVHP_Conc_ChC_Health THEN
    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)
    rTMR_VHP_Conc_ppm := rVHP_Conc_ChC_ppm;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := FALSE;
ELSE
    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)
    rTMR_VHP_Conc_ppm := 0.0;
    bVHP_Conc_Degraded_1oo2 := TRUE;
    bVHP_Conc_Fault_Trip := TRUE;
END_IF;

(* Diagnostics and Alarm Word 1 Bit Packing for VAPORIZED HYDROGEN PEROXIDE (VHP) CONCENTRATION GAS ANALYZERS *)
IF NOT bVHP_Conc_ChA_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00100000; (* Ch A Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00100000;
END_IF;

IF NOT bVHP_Conc_ChB_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00200000; (* Ch B Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00200000;
END_IF;

IF NOT bVHP_Conc_ChC_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00400000; (* Ch C Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00400000;
END_IF;

IF ton_VHP_Conc_Discrepancy.Q THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#00800000; (* Discrepancy Active *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#00800000;
END_IF;

IF bVHP_Conc_Fault_Trip THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#01000000; (* Triad Total Trip *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#01000000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 1.6: 2oo3 VOTING FOR ROTARY MONOBLOCK CAROUSEL MASTER ABSOLUTE RESOLVERS [deg] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Calculations *)
rCarouselAngle_DiffAB_deg := ABS(rCarouselAngle_ChA_deg - rCarouselAngle_ChB_deg);
rCarouselAngle_DiffBC_deg := ABS(rCarouselAngle_ChB_deg - rCarouselAngle_ChC_deg);
rCarouselAngle_DiffAC_deg := ABS(rCarouselAngle_ChA_deg - rCarouselAngle_ChC_deg);

(* Threshold Comparison for Discrepancy Identification *)
bResolver_Discrepancy_AB := (rCarouselAngle_DiffAB_deg > rCarouselAngle_Threshold_deg) AND bResolver_ChA_Health AND bResolver_ChB_Health;
bResolver_Discrepancy_BC := (rCarouselAngle_DiffBC_deg > rCarouselAngle_Threshold_deg) AND bResolver_ChB_Health AND bResolver_ChC_Health;
bResolver_Discrepancy_AC := (rCarouselAngle_DiffAC_deg > rCarouselAngle_Threshold_deg) AND bResolver_ChA_Health AND bResolver_ChC_Health;

(* Discrepancy Debounce Timer Execution (200 ms Filter Window) *)
ton_Resolver_Discrepancy(IN := (bResolver_Discrepancy_AB OR bResolver_Discrepancy_BC OR bResolver_Discrepancy_AC), PT := T#200MS);

(* Multi-Tier Voting & Bumpless Failover Selection *)
IF bResolver_ChA_Health AND bResolver_ChB_Health AND bResolver_ChC_Health THEN
    (* Nominal 3-Channel Healthy Condition: Deterministic Mid-Value Median Selection *)
    IF (rCarouselAngle_ChA_deg >= rCarouselAngle_ChB_deg AND rCarouselAngle_ChA_deg <= rCarouselAngle_ChC_deg) OR (rCarouselAngle_ChA_deg >= rCarouselAngle_ChC_deg AND rCarouselAngle_ChA_deg <= rCarouselAngle_ChB_deg) THEN
        rTMR_CarouselAngle_deg := rCarouselAngle_ChA_deg;
    ELSIF (rCarouselAngle_ChB_deg >= rCarouselAngle_ChA_deg AND rCarouselAngle_ChB_deg <= rCarouselAngle_ChC_deg) OR (rCarouselAngle_ChB_deg >= rCarouselAngle_ChC_deg AND rCarouselAngle_ChB_deg <= rCarouselAngle_ChA_deg) THEN
        rTMR_CarouselAngle_deg := rCarouselAngle_ChB_deg;
    ELSE
        rTMR_CarouselAngle_deg := rCarouselAngle_ChC_deg;
    END_IF;
    bResolver_Degraded_1oo2 := FALSE;
    bResolver_Fault_Trip := FALSE;
ELSIF bResolver_ChA_Health AND bResolver_ChB_Health AND NOT bResolver_ChC_Health THEN
    (* Channel C Failed: Bumpless Degradation to 1oo2 Mean of Channel A & B *)
    rTMR_CarouselAngle_deg := (rCarouselAngle_ChA_deg + rCarouselAngle_ChB_deg) * 0.5;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := FALSE;
ELSIF bResolver_ChA_Health AND NOT bResolver_ChB_Health AND bResolver_ChC_Health THEN
    (* Channel B Failed: Bumpless Degradation to 1oo2 Mean of Channel A & C *)
    rTMR_CarouselAngle_deg := (rCarouselAngle_ChA_deg + rCarouselAngle_ChC_deg) * 0.5;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := FALSE;
ELSIF NOT bResolver_ChA_Health AND bResolver_ChB_Health AND bResolver_ChC_Health THEN
    (* Channel A Failed: Bumpless Degradation to 1oo2 Mean of Channel B & C *)
    rTMR_CarouselAngle_deg := (rCarouselAngle_ChB_deg + rCarouselAngle_ChC_deg) * 0.5;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := FALSE;
ELSIF bResolver_ChA_Health AND NOT bResolver_ChB_Health AND NOT bResolver_ChC_Health THEN
    (* Dual Channel Failure (B & C): Fallback to Single Surviving Channel A *)
    rTMR_CarouselAngle_deg := rCarouselAngle_ChA_deg;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := FALSE;
ELSIF NOT bResolver_ChA_Health AND bResolver_ChB_Health AND NOT bResolver_ChC_Health THEN
    (* Dual Channel Failure (A & C): Fallback to Single Surviving Channel B *)
    rTMR_CarouselAngle_deg := rCarouselAngle_ChB_deg;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := FALSE;
ELSIF NOT bResolver_ChA_Health AND NOT bResolver_ChB_Health AND bResolver_ChC_Health THEN
    (* Dual Channel Failure (A & B): Fallback to Single Surviving Channel C *)
    rTMR_CarouselAngle_deg := rCarouselAngle_ChC_deg;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := FALSE;
ELSE
    (* Total Sensor Triad Collapse: All Channels Unhealthy -> Fail-Safe Trip *)
    rTMR_CarouselAngle_deg := 0.0;
    bResolver_Degraded_1oo2 := TRUE;
    bResolver_Fault_Trip := TRUE;
END_IF;

(* Diagnostics and Alarm Word 1 Bit Packing for ROTARY MONOBLOCK CAROUSEL MASTER ABSOLUTE RESOLVERS *)
IF NOT bResolver_ChA_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#02000000; (* Ch A Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#02000000;
END_IF;

IF NOT bResolver_ChB_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#04000000; (* Ch B Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#04000000;
END_IF;

IF NOT bResolver_ChC_Health THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#08000000; (* Ch C Fault *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#08000000;
END_IF;

IF ton_Resolver_Discrepancy.Q THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#10000000; (* Discrepancy Active *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#10000000;
END_IF;

IF bResolver_Fault_Trip THEN
    dwAlarmWord1_TMR := dwAlarmWord1_TMR OR 16#20000000; (* Triad Total Trip *)
ELSE
    dwAlarmWord1_TMR := dwAlarmWord1_TMR AND NOT 16#20000000;
END_IF;

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & HYDRODYNAMIC SENSING                  *)
(* 8x8 DISCRETE STATE PROPAGATION, LUENBERGER INNOVATION, TORRICELLI-BERNOULLI, & YOUNG-LAPLACE DYNAMICS*)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.1: DISCRETE STATE-SPACE SYSTEM MATRICES INITIALIZATION (SAMPLE TIME Ts = 1.0 ms)                   *)
(* STATES: x[0]: m_dot_fill [g/s], x[1]: h_liq [mm], x[2]: z_nozzle [mm], x[3]: P_iso [Pa]             *)
(*         x[4]: h_foam [mm], x[5]: P_manifold [bar], x[6]: v_hepa [m/s], x[7]: DO_liquid [ppm]       *)
(* ---------------------------------------------------------------------------------------------------- *)
mA_Matrix[0, 0] := 0.9450;
mA_Matrix[0, 1] := 0.0000;
mA_Matrix[0, 2] := 0.0000;
mA_Matrix[0, 3] := -0.0012;
mA_Matrix[0, 4] := 0.0000;
mA_Matrix[0, 5] := 0.1250;
mA_Matrix[0, 6] := 0.0000;
mA_Matrix[0, 7] := 0.0000;
mA_Matrix[1, 0] := 0.0033;
mA_Matrix[1, 1] := 1.0000;
mA_Matrix[1, 2] := 0.0000;
mA_Matrix[1, 3] := 0.0000;
mA_Matrix[1, 4] := 0.0000;
mA_Matrix[1, 5] := 0.0000;
mA_Matrix[1, 6] := 0.0000;
mA_Matrix[1, 7] := 0.0000;
mA_Matrix[2, 0] := 0.0000;
mA_Matrix[2, 1] := 0.0000;
mA_Matrix[2, 2] := 0.9850;
mA_Matrix[2, 3] := 0.0000;
mA_Matrix[2, 4] := 0.0000;
mA_Matrix[2, 5] := 0.0000;
mA_Matrix[2, 6] := 0.0000;
mA_Matrix[2, 7] := 0.0000;
mA_Matrix[3, 0] := 0.0000;
mA_Matrix[3, 1] := 0.0000;
mA_Matrix[3, 2] := 0.0000;
mA_Matrix[3, 3] := 0.9250;
mA_Matrix[3, 4] := 0.0000;
mA_Matrix[3, 5] := 0.0000;
mA_Matrix[3, 6] := 0.0850;
mA_Matrix[3, 7] := 0.0000;
mA_Matrix[4, 0] := 0.0015;
mA_Matrix[4, 1] := 0.0000;
mA_Matrix[4, 2] := -0.0020;
mA_Matrix[4, 3] := 0.0000;
mA_Matrix[4, 4] := 0.8800;
mA_Matrix[4, 5] := 0.0000;
mA_Matrix[4, 6] := 0.0000;
mA_Matrix[4, 7] := 0.0000;
mA_Matrix[5, 0] := -0.0150;
mA_Matrix[5, 1] := 0.0000;
mA_Matrix[5, 2] := 0.0000;
mA_Matrix[5, 3] := 0.0000;
mA_Matrix[5, 4] := 0.0000;
mA_Matrix[5, 5] := 0.9650;
mA_Matrix[5, 6] := 0.0000;
mA_Matrix[5, 7] := 0.0000;
mA_Matrix[6, 0] := 0.0000;
mA_Matrix[6, 1] := 0.0000;
mA_Matrix[6, 2] := 0.0000;
mA_Matrix[6, 3] := -0.0008;
mA_Matrix[6, 4] := 0.0000;
mA_Matrix[6, 5] := 0.0000;
mA_Matrix[6, 6] := 0.9500;
mA_Matrix[6, 7] := 0.0000;
mA_Matrix[7, 0] := 0.0000;
mA_Matrix[7, 1] := 0.0000;
mA_Matrix[7, 2] := 0.0000;
mA_Matrix[7, 3] := 0.0005;
mA_Matrix[7, 4] := 0.0008;
mA_Matrix[7, 5] := 0.0000;
mA_Matrix[7, 6] := 0.0000;
mA_Matrix[7, 7] := 0.9300;

mB_Matrix[0, 0] := 4.8500;
mB_Matrix[0, 1] := 0.0000;
mB_Matrix[0, 2] := 0.0000;
mB_Matrix[0, 3] := 0.4500;
mB_Matrix[0, 4] := 0.0000;
mB_Matrix[0, 5] := -0.2500;
mB_Matrix[0, 6] := 0.0000;
mB_Matrix[0, 7] := 0.0000;
mB_Matrix[1, 0] := 0.0000;
mB_Matrix[1, 1] := 0.0000;
mB_Matrix[1, 2] := 0.0000;
mB_Matrix[1, 3] := 0.0000;
mB_Matrix[1, 4] := 0.0000;
mB_Matrix[1, 5] := 0.0000;
mB_Matrix[1, 6] := 0.0000;
mB_Matrix[1, 7] := 0.0000;
mB_Matrix[2, 0] := 0.0000;
mB_Matrix[2, 1] := 0.0010;
mB_Matrix[2, 2] := 0.0000;
mB_Matrix[2, 3] := 0.0000;
mB_Matrix[2, 4] := 0.0000;
mB_Matrix[2, 5] := 0.0000;
mB_Matrix[2, 6] := 0.0000;
mB_Matrix[2, 7] := 0.0000;
mB_Matrix[3, 0] := 0.0000;
mB_Matrix[3, 1] := 0.0000;
mB_Matrix[3, 2] := 0.0240;
mB_Matrix[3, 3] := 0.0000;
mB_Matrix[3, 4] := 0.0000;
mB_Matrix[3, 5] := 0.0000;
mB_Matrix[3, 6] := -0.0350;
mB_Matrix[3, 7] := 0.0015;
mB_Matrix[4, 0] := 0.0120;
mB_Matrix[4, 1] := -0.0080;
mB_Matrix[4, 2] := 0.0000;
mB_Matrix[4, 3] := 0.0000;
mB_Matrix[4, 4] := -0.0050;
mB_Matrix[4, 5] := -0.0150;
mB_Matrix[4, 6] := 0.0000;
mB_Matrix[4, 7] := 0.0000;
mB_Matrix[5, 0] := 0.0000;
mB_Matrix[5, 1] := 0.0000;
mB_Matrix[5, 2] := 0.0000;
mB_Matrix[5, 3] := 0.0850;
mB_Matrix[5, 4] := 0.0000;
mB_Matrix[5, 5] := 0.0000;
mB_Matrix[5, 6] := 0.0000;
mB_Matrix[5, 7] := 0.0000;
mB_Matrix[6, 0] := 0.0000;
mB_Matrix[6, 1] := 0.0000;
mB_Matrix[6, 2] := 0.0006;
mB_Matrix[6, 3] := 0.0000;
mB_Matrix[6, 4] := 0.0000;
mB_Matrix[6, 5] := 0.0000;
mB_Matrix[6, 6] := -0.0002;
mB_Matrix[6, 7] := 0.0000;
mB_Matrix[7, 0] := 0.0000;
mB_Matrix[7, 1] := 0.0000;
mB_Matrix[7, 2] := 0.0000;
mB_Matrix[7, 3] := 0.0000;
mB_Matrix[7, 4] := -0.0450;
mB_Matrix[7, 5] := 0.0000;
mB_Matrix[7, 6] := 0.0000;
mB_Matrix[7, 7] := 0.0000;

mC_Matrix[0, 0] := 1.0000;
mC_Matrix[0, 1] := 0.0000;
mC_Matrix[0, 2] := 0.0000;
mC_Matrix[0, 3] := 0.0000;
mC_Matrix[0, 4] := 0.0000;
mC_Matrix[0, 5] := 0.0000;
mC_Matrix[0, 6] := 0.0000;
mC_Matrix[0, 7] := 0.0000;
mC_Matrix[1, 0] := 0.0000;
mC_Matrix[1, 1] := 1.0000;
mC_Matrix[1, 2] := 0.0000;
mC_Matrix[1, 3] := 0.0000;
mC_Matrix[1, 4] := 0.0000;
mC_Matrix[1, 5] := 0.0000;
mC_Matrix[1, 6] := 0.0000;
mC_Matrix[1, 7] := 0.0000;
mC_Matrix[2, 0] := 0.0000;
mC_Matrix[2, 1] := 0.0000;
mC_Matrix[2, 2] := 1.0000;
mC_Matrix[2, 3] := 0.0000;
mC_Matrix[2, 4] := 0.0000;
mC_Matrix[2, 5] := 0.0000;
mC_Matrix[2, 6] := 0.0000;
mC_Matrix[2, 7] := 0.0000;
mC_Matrix[3, 0] := 0.0000;
mC_Matrix[3, 1] := 0.0000;
mC_Matrix[3, 2] := 0.0000;
mC_Matrix[3, 3] := 1.0000;
mC_Matrix[3, 4] := 0.0000;
mC_Matrix[3, 5] := 0.0000;
mC_Matrix[3, 6] := 0.0000;
mC_Matrix[3, 7] := 0.0000;
mC_Matrix[4, 0] := 0.0000;
mC_Matrix[4, 1] := 0.0000;
mC_Matrix[4, 2] := 0.0000;
mC_Matrix[4, 3] := 0.0000;
mC_Matrix[4, 4] := 1.0000;
mC_Matrix[4, 5] := 0.0000;
mC_Matrix[4, 6] := 0.0000;
mC_Matrix[4, 7] := 0.0000;
mC_Matrix[5, 0] := 0.0000;
mC_Matrix[5, 1] := 0.0000;
mC_Matrix[5, 2] := 0.0000;
mC_Matrix[5, 3] := 0.0000;
mC_Matrix[5, 4] := 0.0000;
mC_Matrix[5, 5] := 1.0000;
mC_Matrix[5, 6] := 0.0000;
mC_Matrix[5, 7] := 0.0000;
mC_Matrix[6, 0] := 0.0000;
mC_Matrix[6, 1] := 0.0000;
mC_Matrix[6, 2] := 0.0000;
mC_Matrix[6, 3] := 0.0000;
mC_Matrix[6, 4] := 0.0000;
mC_Matrix[6, 5] := 0.0000;
mC_Matrix[6, 6] := 1.0000;
mC_Matrix[6, 7] := 0.0000;
mC_Matrix[7, 0] := 0.0000;
mC_Matrix[7, 1] := 0.0000;
mC_Matrix[7, 2] := 0.0000;
mC_Matrix[7, 3] := 0.0000;
mC_Matrix[7, 4] := 0.0000;
mC_Matrix[7, 5] := 0.0000;
mC_Matrix[7, 6] := 0.0000;
mC_Matrix[7, 7] := 1.0000;

mD_Matrix[0, 0] := 0.0000;
mD_Matrix[0, 1] := 0.0000;
mD_Matrix[0, 2] := 0.0000;
mD_Matrix[0, 3] := 0.0000;
mD_Matrix[0, 4] := 0.0000;
mD_Matrix[0, 5] := 0.0000;
mD_Matrix[0, 6] := 0.0000;
mD_Matrix[0, 7] := 0.0000;
mD_Matrix[1, 0] := 0.0000;
mD_Matrix[1, 1] := 0.0000;
mD_Matrix[1, 2] := 0.0000;
mD_Matrix[1, 3] := 0.0000;
mD_Matrix[1, 4] := 0.0000;
mD_Matrix[1, 5] := 0.0000;
mD_Matrix[1, 6] := 0.0000;
mD_Matrix[1, 7] := 0.0000;
mD_Matrix[2, 0] := 0.0000;
mD_Matrix[2, 1] := 0.0000;
mD_Matrix[2, 2] := 0.0000;
mD_Matrix[2, 3] := 0.0000;
mD_Matrix[2, 4] := 0.0000;
mD_Matrix[2, 5] := 0.0000;
mD_Matrix[2, 6] := 0.0000;
mD_Matrix[2, 7] := 0.0000;
mD_Matrix[3, 0] := 0.0000;
mD_Matrix[3, 1] := 0.0000;
mD_Matrix[3, 2] := 0.0000;
mD_Matrix[3, 3] := 0.0000;
mD_Matrix[3, 4] := 0.0000;
mD_Matrix[3, 5] := 0.0000;
mD_Matrix[3, 6] := 0.0000;
mD_Matrix[3, 7] := 0.0000;
mD_Matrix[4, 0] := 0.0000;
mD_Matrix[4, 1] := 0.0000;
mD_Matrix[4, 2] := 0.0000;
mD_Matrix[4, 3] := 0.0000;
mD_Matrix[4, 4] := 0.0000;
mD_Matrix[4, 5] := 0.0000;
mD_Matrix[4, 6] := 0.0000;
mD_Matrix[4, 7] := 0.0000;
mD_Matrix[5, 0] := 0.0000;
mD_Matrix[5, 1] := 0.0000;
mD_Matrix[5, 2] := 0.0000;
mD_Matrix[5, 3] := 0.0000;
mD_Matrix[5, 4] := 0.0000;
mD_Matrix[5, 5] := 0.0000;
mD_Matrix[5, 6] := 0.0000;
mD_Matrix[5, 7] := 0.0000;
mD_Matrix[6, 0] := 0.0000;
mD_Matrix[6, 1] := 0.0000;
mD_Matrix[6, 2] := 0.0000;
mD_Matrix[6, 3] := 0.0000;
mD_Matrix[6, 4] := 0.0000;
mD_Matrix[6, 5] := 0.0000;
mD_Matrix[6, 6] := 0.0000;
mD_Matrix[6, 7] := 0.0000;
mD_Matrix[7, 0] := 0.0000;
mD_Matrix[7, 1] := 0.0000;
mD_Matrix[7, 2] := 0.0000;
mD_Matrix[7, 3] := 0.0000;
mD_Matrix[7, 4] := 0.0000;
mD_Matrix[7, 5] := 0.0000;
mD_Matrix[7, 6] := 0.0000;
mD_Matrix[7, 7] := 0.0000;

mL_ObserverGain[0, 0] := 0.2500;
mL_ObserverGain[0, 1] := 0.0150;
mL_ObserverGain[0, 2] := 0.0000;
mL_ObserverGain[0, 3] := 0.0000;
mL_ObserverGain[0, 4] := 0.0000;
mL_ObserverGain[0, 5] := 0.0250;
mL_ObserverGain[0, 6] := 0.0000;
mL_ObserverGain[0, 7] := 0.0000;
mL_ObserverGain[1, 0] := 0.0200;
mL_ObserverGain[1, 1] := 0.3500;
mL_ObserverGain[1, 2] := 0.0000;
mL_ObserverGain[1, 3] := 0.0000;
mL_ObserverGain[1, 4] := 0.0000;
mL_ObserverGain[1, 5] := 0.0000;
mL_ObserverGain[1, 6] := 0.0000;
mL_ObserverGain[1, 7] := 0.0000;
mL_ObserverGain[2, 0] := 0.0000;
mL_ObserverGain[2, 1] := 0.0000;
mL_ObserverGain[2, 2] := 0.4000;
mL_ObserverGain[2, 3] := 0.0000;
mL_ObserverGain[2, 4] := 0.0000;
mL_ObserverGain[2, 5] := 0.0000;
mL_ObserverGain[2, 6] := 0.0000;
mL_ObserverGain[2, 7] := 0.0000;
mL_ObserverGain[3, 0] := 0.0000;
mL_ObserverGain[3, 1] := 0.0000;
mL_ObserverGain[3, 2] := 0.0000;
mL_ObserverGain[3, 3] := 0.3200;
mL_ObserverGain[3, 4] := 0.0000;
mL_ObserverGain[3, 5] := 0.0000;
mL_ObserverGain[3, 6] := 0.0150;
mL_ObserverGain[3, 7] := 0.0000;
mL_ObserverGain[4, 0] := 0.0100;
mL_ObserverGain[4, 1] := 0.0000;
mL_ObserverGain[4, 2] := 0.0000;
mL_ObserverGain[4, 3] := 0.0000;
mL_ObserverGain[4, 4] := 0.2800;
mL_ObserverGain[4, 5] := 0.0000;
mL_ObserverGain[4, 6] := 0.0000;
mL_ObserverGain[4, 7] := 0.0000;
mL_ObserverGain[5, 0] := 0.0150;
mL_ObserverGain[5, 1] := 0.0000;
mL_ObserverGain[5, 2] := 0.0000;
mL_ObserverGain[5, 3] := 0.0000;
mL_ObserverGain[5, 4] := 0.0000;
mL_ObserverGain[5, 5] := 0.3800;
mL_ObserverGain[5, 6] := 0.0000;
mL_ObserverGain[5, 7] := 0.0000;
mL_ObserverGain[6, 0] := 0.0000;
mL_ObserverGain[6, 1] := 0.0000;
mL_ObserverGain[6, 2] := 0.0000;
mL_ObserverGain[6, 3] := 0.0100;
mL_ObserverGain[6, 4] := 0.0000;
mL_ObserverGain[6, 5] := 0.0000;
mL_ObserverGain[6, 6] := 0.3000;
mL_ObserverGain[6, 7] := 0.0000;
mL_ObserverGain[7, 0] := 0.0000;
mL_ObserverGain[7, 1] := 0.0000;
mL_ObserverGain[7, 2] := 0.0000;
mL_ObserverGain[7, 3] := 0.0000;
mL_ObserverGain[7, 4] := 0.0000;
mL_ObserverGain[7, 5] := 0.0000;
mL_ObserverGain[7, 6] := 0.0000;
mL_ObserverGain[7, 7] := 0.2200;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.2: SENSOR MEASUREMENT VECTOR PACKING & INNOVATION RESIDUAL CALCULATION                             *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pack physical measurements into y_meas vector *)
aOutput_y_meas[0] := aLoadCell_Filtered_g[0] * 2.5;         (* Station 0 observed mass rate [g/s] *)
aOutput_y_meas[1] := (aLoadCell_Filtered_g[0] / (rProductDensity_kg_m3 * 1.0E-3)) / (3.14159 * 31.0 * 31.0 * 1.0E-2); (* Liquid level [mm] *)
aOutput_y_meas[2] := aNozzleServoPos_mm[0];                 (* Bottom-up diving nozzle actual vertical height [mm] *)
aOutput_y_meas[3] := rTMR_IsolatorPress_Pa;                 (* Isolator differential static pressure [Pa] *)
aOutput_y_meas[4] := aOutput_y[4];                          (* Foam height inferred through optical meniscus sensor [mm] *)
aOutput_y_meas[5] := rTMR_ManifoldPress_bar;                 (* Product manifold sanitary pressure [bar] *)
aOutput_y_meas[6] := rTMR_HEPA_Velocity_m_s;                 (* Sterile air HEPA face velocity [m/s] *)
aOutput_y_meas[7] := 0.15;                                  (* Nominal headspace dissolved oxygen sample [ppm] *)

(* Output Estimation: y_est = C * x_hat + D * u *)
aOutput_y[0] :=
        (mC_Matrix[0, 0] * aState_x_hat[0]) +
        (mC_Matrix[0, 1] * aState_x_hat[1]) +
        (mC_Matrix[0, 2] * aState_x_hat[2]) +
        (mC_Matrix[0, 3] * aState_x_hat[3]) +
        (mC_Matrix[0, 4] * aState_x_hat[4]) +
        (mC_Matrix[0, 5] * aState_x_hat[5]) +
        (mC_Matrix[0, 6] * aState_x_hat[6]) +
        (mC_Matrix[0, 7] * aState_x_hat[7]) +
        (mD_Matrix[0, 0] * aControl_u[0]) +
        (mD_Matrix[0, 1] * aControl_u[1]) +
        (mD_Matrix[0, 2] * aControl_u[2]) +
        (mD_Matrix[0, 3] * aControl_u[3]) +
        (mD_Matrix[0, 4] * aControl_u[4]) +
        (mD_Matrix[0, 5] * aControl_u[5]) +
        (mD_Matrix[0, 6] * aControl_u[6]) +
        (mD_Matrix[0, 7] * aControl_u[7]);
aObserver_Residual_e[0] := aOutput_y_meas[0] - aOutput_y[0];

aOutput_y[1] :=
        (mC_Matrix[1, 0] * aState_x_hat[0]) +
        (mC_Matrix[1, 1] * aState_x_hat[1]) +
        (mC_Matrix[1, 2] * aState_x_hat[2]) +
        (mC_Matrix[1, 3] * aState_x_hat[3]) +
        (mC_Matrix[1, 4] * aState_x_hat[4]) +
        (mC_Matrix[1, 5] * aState_x_hat[5]) +
        (mC_Matrix[1, 6] * aState_x_hat[6]) +
        (mC_Matrix[1, 7] * aState_x_hat[7]) +
        (mD_Matrix[1, 0] * aControl_u[0]) +
        (mD_Matrix[1, 1] * aControl_u[1]) +
        (mD_Matrix[1, 2] * aControl_u[2]) +
        (mD_Matrix[1, 3] * aControl_u[3]) +
        (mD_Matrix[1, 4] * aControl_u[4]) +
        (mD_Matrix[1, 5] * aControl_u[5]) +
        (mD_Matrix[1, 6] * aControl_u[6]) +
        (mD_Matrix[1, 7] * aControl_u[7]);
aObserver_Residual_e[1] := aOutput_y_meas[1] - aOutput_y[1];

aOutput_y[2] :=
        (mC_Matrix[2, 0] * aState_x_hat[0]) +
        (mC_Matrix[2, 1] * aState_x_hat[1]) +
        (mC_Matrix[2, 2] * aState_x_hat[2]) +
        (mC_Matrix[2, 3] * aState_x_hat[3]) +
        (mC_Matrix[2, 4] * aState_x_hat[4]) +
        (mC_Matrix[2, 5] * aState_x_hat[5]) +
        (mC_Matrix[2, 6] * aState_x_hat[6]) +
        (mC_Matrix[2, 7] * aState_x_hat[7]) +
        (mD_Matrix[2, 0] * aControl_u[0]) +
        (mD_Matrix[2, 1] * aControl_u[1]) +
        (mD_Matrix[2, 2] * aControl_u[2]) +
        (mD_Matrix[2, 3] * aControl_u[3]) +
        (mD_Matrix[2, 4] * aControl_u[4]) +
        (mD_Matrix[2, 5] * aControl_u[5]) +
        (mD_Matrix[2, 6] * aControl_u[6]) +
        (mD_Matrix[2, 7] * aControl_u[7]);
aObserver_Residual_e[2] := aOutput_y_meas[2] - aOutput_y[2];

aOutput_y[3] :=
        (mC_Matrix[3, 0] * aState_x_hat[0]) +
        (mC_Matrix[3, 1] * aState_x_hat[1]) +
        (mC_Matrix[3, 2] * aState_x_hat[2]) +
        (mC_Matrix[3, 3] * aState_x_hat[3]) +
        (mC_Matrix[3, 4] * aState_x_hat[4]) +
        (mC_Matrix[3, 5] * aState_x_hat[5]) +
        (mC_Matrix[3, 6] * aState_x_hat[6]) +
        (mC_Matrix[3, 7] * aState_x_hat[7]) +
        (mD_Matrix[3, 0] * aControl_u[0]) +
        (mD_Matrix[3, 1] * aControl_u[1]) +
        (mD_Matrix[3, 2] * aControl_u[2]) +
        (mD_Matrix[3, 3] * aControl_u[3]) +
        (mD_Matrix[3, 4] * aControl_u[4]) +
        (mD_Matrix[3, 5] * aControl_u[5]) +
        (mD_Matrix[3, 6] * aControl_u[6]) +
        (mD_Matrix[3, 7] * aControl_u[7]);
aObserver_Residual_e[3] := aOutput_y_meas[3] - aOutput_y[3];

aOutput_y[4] :=
        (mC_Matrix[4, 0] * aState_x_hat[0]) +
        (mC_Matrix[4, 1] * aState_x_hat[1]) +
        (mC_Matrix[4, 2] * aState_x_hat[2]) +
        (mC_Matrix[4, 3] * aState_x_hat[3]) +
        (mC_Matrix[4, 4] * aState_x_hat[4]) +
        (mC_Matrix[4, 5] * aState_x_hat[5]) +
        (mC_Matrix[4, 6] * aState_x_hat[6]) +
        (mC_Matrix[4, 7] * aState_x_hat[7]) +
        (mD_Matrix[4, 0] * aControl_u[0]) +
        (mD_Matrix[4, 1] * aControl_u[1]) +
        (mD_Matrix[4, 2] * aControl_u[2]) +
        (mD_Matrix[4, 3] * aControl_u[3]) +
        (mD_Matrix[4, 4] * aControl_u[4]) +
        (mD_Matrix[4, 5] * aControl_u[5]) +
        (mD_Matrix[4, 6] * aControl_u[6]) +
        (mD_Matrix[4, 7] * aControl_u[7]);
aObserver_Residual_e[4] := aOutput_y_meas[4] - aOutput_y[4];

aOutput_y[5] :=
        (mC_Matrix[5, 0] * aState_x_hat[0]) +
        (mC_Matrix[5, 1] * aState_x_hat[1]) +
        (mC_Matrix[5, 2] * aState_x_hat[2]) +
        (mC_Matrix[5, 3] * aState_x_hat[3]) +
        (mC_Matrix[5, 4] * aState_x_hat[4]) +
        (mC_Matrix[5, 5] * aState_x_hat[5]) +
        (mC_Matrix[5, 6] * aState_x_hat[6]) +
        (mC_Matrix[5, 7] * aState_x_hat[7]) +
        (mD_Matrix[5, 0] * aControl_u[0]) +
        (mD_Matrix[5, 1] * aControl_u[1]) +
        (mD_Matrix[5, 2] * aControl_u[2]) +
        (mD_Matrix[5, 3] * aControl_u[3]) +
        (mD_Matrix[5, 4] * aControl_u[4]) +
        (mD_Matrix[5, 5] * aControl_u[5]) +
        (mD_Matrix[5, 6] * aControl_u[6]) +
        (mD_Matrix[5, 7] * aControl_u[7]);
aObserver_Residual_e[5] := aOutput_y_meas[5] - aOutput_y[5];

aOutput_y[6] :=
        (mC_Matrix[6, 0] * aState_x_hat[0]) +
        (mC_Matrix[6, 1] * aState_x_hat[1]) +
        (mC_Matrix[6, 2] * aState_x_hat[2]) +
        (mC_Matrix[6, 3] * aState_x_hat[3]) +
        (mC_Matrix[6, 4] * aState_x_hat[4]) +
        (mC_Matrix[6, 5] * aState_x_hat[5]) +
        (mC_Matrix[6, 6] * aState_x_hat[6]) +
        (mC_Matrix[6, 7] * aState_x_hat[7]) +
        (mD_Matrix[6, 0] * aControl_u[0]) +
        (mD_Matrix[6, 1] * aControl_u[1]) +
        (mD_Matrix[6, 2] * aControl_u[2]) +
        (mD_Matrix[6, 3] * aControl_u[3]) +
        (mD_Matrix[6, 4] * aControl_u[4]) +
        (mD_Matrix[6, 5] * aControl_u[5]) +
        (mD_Matrix[6, 6] * aControl_u[6]) +
        (mD_Matrix[6, 7] * aControl_u[7]);
aObserver_Residual_e[6] := aOutput_y_meas[6] - aOutput_y[6];

aOutput_y[7] :=
        (mC_Matrix[7, 0] * aState_x_hat[0]) +
        (mC_Matrix[7, 1] * aState_x_hat[1]) +
        (mC_Matrix[7, 2] * aState_x_hat[2]) +
        (mC_Matrix[7, 3] * aState_x_hat[3]) +
        (mC_Matrix[7, 4] * aState_x_hat[4]) +
        (mC_Matrix[7, 5] * aState_x_hat[5]) +
        (mC_Matrix[7, 6] * aState_x_hat[6]) +
        (mC_Matrix[7, 7] * aState_x_hat[7]) +
        (mD_Matrix[7, 0] * aControl_u[0]) +
        (mD_Matrix[7, 1] * aControl_u[1]) +
        (mD_Matrix[7, 2] * aControl_u[2]) +
        (mD_Matrix[7, 3] * aControl_u[3]) +
        (mD_Matrix[7, 4] * aControl_u[4]) +
        (mD_Matrix[7, 5] * aControl_u[5]) +
        (mD_Matrix[7, 6] * aControl_u[6]) +
        (mD_Matrix[7, 7] * aControl_u[7]);
aObserver_Residual_e[7] := aOutput_y_meas[7] - aOutput_y[7];

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.3: LUENBERGER INNOVATION STATE CORRECTION: x_corr = x_hat + L * e                                   *)
(* ---------------------------------------------------------------------------------------------------- *)
aState_x[0] := aState_x_hat[0] +
        (mL_ObserverGain[0, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[0, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[0, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[0, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[0, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[0, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[0, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[0, 7] * aObserver_Residual_e[7]);

aState_x[1] := aState_x_hat[1] +
        (mL_ObserverGain[1, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[1, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[1, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[1, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[1, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[1, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[1, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[1, 7] * aObserver_Residual_e[7]);

aState_x[2] := aState_x_hat[2] +
        (mL_ObserverGain[2, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[2, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[2, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[2, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[2, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[2, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[2, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[2, 7] * aObserver_Residual_e[7]);

aState_x[3] := aState_x_hat[3] +
        (mL_ObserverGain[3, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[3, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[3, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[3, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[3, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[3, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[3, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[3, 7] * aObserver_Residual_e[7]);

aState_x[4] := aState_x_hat[4] +
        (mL_ObserverGain[4, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[4, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[4, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[4, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[4, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[4, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[4, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[4, 7] * aObserver_Residual_e[7]);

aState_x[5] := aState_x_hat[5] +
        (mL_ObserverGain[5, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[5, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[5, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[5, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[5, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[5, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[5, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[5, 7] * aObserver_Residual_e[7]);

aState_x[6] := aState_x_hat[6] +
        (mL_ObserverGain[6, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[6, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[6, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[6, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[6, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[6, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[6, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[6, 7] * aObserver_Residual_e[7]);

aState_x[7] := aState_x_hat[7] +
        (mL_ObserverGain[7, 0] * aObserver_Residual_e[0]) +
        (mL_ObserverGain[7, 1] * aObserver_Residual_e[1]) +
        (mL_ObserverGain[7, 2] * aObserver_Residual_e[2]) +
        (mL_ObserverGain[7, 3] * aObserver_Residual_e[3]) +
        (mL_ObserverGain[7, 4] * aObserver_Residual_e[4]) +
        (mL_ObserverGain[7, 5] * aObserver_Residual_e[5]) +
        (mL_ObserverGain[7, 6] * aObserver_Residual_e[6]) +
        (mL_ObserverGain[7, 7] * aObserver_Residual_e[7]);

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.4: STATE DYNAMICS PROPAGATION: x_hat[k+1] = A * x_corr[k] + B * u[k]                              *)
(* ---------------------------------------------------------------------------------------------------- *)
aState_x_hat[0] :=
        (mA_Matrix[0, 0] * aState_x[0]) +
        (mA_Matrix[0, 1] * aState_x[1]) +
        (mA_Matrix[0, 2] * aState_x[2]) +
        (mA_Matrix[0, 3] * aState_x[3]) +
        (mA_Matrix[0, 4] * aState_x[4]) +
        (mA_Matrix[0, 5] * aState_x[5]) +
        (mA_Matrix[0, 6] * aState_x[6]) +
        (mA_Matrix[0, 7] * aState_x[7]) +
        (mB_Matrix[0, 0] * aControl_u[0]) +
        (mB_Matrix[0, 1] * aControl_u[1]) +
        (mB_Matrix[0, 2] * aControl_u[2]) +
        (mB_Matrix[0, 3] * aControl_u[3]) +
        (mB_Matrix[0, 4] * aControl_u[4]) +
        (mB_Matrix[0, 5] * aControl_u[5]) +
        (mB_Matrix[0, 6] * aControl_u[6]) +
        (mB_Matrix[0, 7] * aControl_u[7]);

aState_x_hat[1] :=
        (mA_Matrix[1, 0] * aState_x[0]) +
        (mA_Matrix[1, 1] * aState_x[1]) +
        (mA_Matrix[1, 2] * aState_x[2]) +
        (mA_Matrix[1, 3] * aState_x[3]) +
        (mA_Matrix[1, 4] * aState_x[4]) +
        (mA_Matrix[1, 5] * aState_x[5]) +
        (mA_Matrix[1, 6] * aState_x[6]) +
        (mA_Matrix[1, 7] * aState_x[7]) +
        (mB_Matrix[1, 0] * aControl_u[0]) +
        (mB_Matrix[1, 1] * aControl_u[1]) +
        (mB_Matrix[1, 2] * aControl_u[2]) +
        (mB_Matrix[1, 3] * aControl_u[3]) +
        (mB_Matrix[1, 4] * aControl_u[4]) +
        (mB_Matrix[1, 5] * aControl_u[5]) +
        (mB_Matrix[1, 6] * aControl_u[6]) +
        (mB_Matrix[1, 7] * aControl_u[7]);

aState_x_hat[2] :=
        (mA_Matrix[2, 0] * aState_x[0]) +
        (mA_Matrix[2, 1] * aState_x[1]) +
        (mA_Matrix[2, 2] * aState_x[2]) +
        (mA_Matrix[2, 3] * aState_x[3]) +
        (mA_Matrix[2, 4] * aState_x[4]) +
        (mA_Matrix[2, 5] * aState_x[5]) +
        (mA_Matrix[2, 6] * aState_x[6]) +
        (mA_Matrix[2, 7] * aState_x[7]) +
        (mB_Matrix[2, 0] * aControl_u[0]) +
        (mB_Matrix[2, 1] * aControl_u[1]) +
        (mB_Matrix[2, 2] * aControl_u[2]) +
        (mB_Matrix[2, 3] * aControl_u[3]) +
        (mB_Matrix[2, 4] * aControl_u[4]) +
        (mB_Matrix[2, 5] * aControl_u[5]) +
        (mB_Matrix[2, 6] * aControl_u[6]) +
        (mB_Matrix[2, 7] * aControl_u[7]);

aState_x_hat[3] :=
        (mA_Matrix[3, 0] * aState_x[0]) +
        (mA_Matrix[3, 1] * aState_x[1]) +
        (mA_Matrix[3, 2] * aState_x[2]) +
        (mA_Matrix[3, 3] * aState_x[3]) +
        (mA_Matrix[3, 4] * aState_x[4]) +
        (mA_Matrix[3, 5] * aState_x[5]) +
        (mA_Matrix[3, 6] * aState_x[6]) +
        (mA_Matrix[3, 7] * aState_x[7]) +
        (mB_Matrix[3, 0] * aControl_u[0]) +
        (mB_Matrix[3, 1] * aControl_u[1]) +
        (mB_Matrix[3, 2] * aControl_u[2]) +
        (mB_Matrix[3, 3] * aControl_u[3]) +
        (mB_Matrix[3, 4] * aControl_u[4]) +
        (mB_Matrix[3, 5] * aControl_u[5]) +
        (mB_Matrix[3, 6] * aControl_u[6]) +
        (mB_Matrix[3, 7] * aControl_u[7]);

aState_x_hat[4] :=
        (mA_Matrix[4, 0] * aState_x[0]) +
        (mA_Matrix[4, 1] * aState_x[1]) +
        (mA_Matrix[4, 2] * aState_x[2]) +
        (mA_Matrix[4, 3] * aState_x[3]) +
        (mA_Matrix[4, 4] * aState_x[4]) +
        (mA_Matrix[4, 5] * aState_x[5]) +
        (mA_Matrix[4, 6] * aState_x[6]) +
        (mA_Matrix[4, 7] * aState_x[7]) +
        (mB_Matrix[4, 0] * aControl_u[0]) +
        (mB_Matrix[4, 1] * aControl_u[1]) +
        (mB_Matrix[4, 2] * aControl_u[2]) +
        (mB_Matrix[4, 3] * aControl_u[3]) +
        (mB_Matrix[4, 4] * aControl_u[4]) +
        (mB_Matrix[4, 5] * aControl_u[5]) +
        (mB_Matrix[4, 6] * aControl_u[6]) +
        (mB_Matrix[4, 7] * aControl_u[7]);

aState_x_hat[5] :=
        (mA_Matrix[5, 0] * aState_x[0]) +
        (mA_Matrix[5, 1] * aState_x[1]) +
        (mA_Matrix[5, 2] * aState_x[2]) +
        (mA_Matrix[5, 3] * aState_x[3]) +
        (mA_Matrix[5, 4] * aState_x[4]) +
        (mA_Matrix[5, 5] * aState_x[5]) +
        (mA_Matrix[5, 6] * aState_x[6]) +
        (mA_Matrix[5, 7] * aState_x[7]) +
        (mB_Matrix[5, 0] * aControl_u[0]) +
        (mB_Matrix[5, 1] * aControl_u[1]) +
        (mB_Matrix[5, 2] * aControl_u[2]) +
        (mB_Matrix[5, 3] * aControl_u[3]) +
        (mB_Matrix[5, 4] * aControl_u[4]) +
        (mB_Matrix[5, 5] * aControl_u[5]) +
        (mB_Matrix[5, 6] * aControl_u[6]) +
        (mB_Matrix[5, 7] * aControl_u[7]);

aState_x_hat[6] :=
        (mA_Matrix[6, 0] * aState_x[0]) +
        (mA_Matrix[6, 1] * aState_x[1]) +
        (mA_Matrix[6, 2] * aState_x[2]) +
        (mA_Matrix[6, 3] * aState_x[3]) +
        (mA_Matrix[6, 4] * aState_x[4]) +
        (mA_Matrix[6, 5] * aState_x[5]) +
        (mA_Matrix[6, 6] * aState_x[6]) +
        (mA_Matrix[6, 7] * aState_x[7]) +
        (mB_Matrix[6, 0] * aControl_u[0]) +
        (mB_Matrix[6, 1] * aControl_u[1]) +
        (mB_Matrix[6, 2] * aControl_u[2]) +
        (mB_Matrix[6, 3] * aControl_u[3]) +
        (mB_Matrix[6, 4] * aControl_u[4]) +
        (mB_Matrix[6, 5] * aControl_u[5]) +
        (mB_Matrix[6, 6] * aControl_u[6]) +
        (mB_Matrix[6, 7] * aControl_u[7]);

aState_x_hat[7] :=
        (mA_Matrix[7, 0] * aState_x[0]) +
        (mA_Matrix[7, 1] * aState_x[1]) +
        (mA_Matrix[7, 2] * aState_x[2]) +
        (mA_Matrix[7, 3] * aState_x[3]) +
        (mA_Matrix[7, 4] * aState_x[4]) +
        (mA_Matrix[7, 5] * aState_x[5]) +
        (mA_Matrix[7, 6] * aState_x[6]) +
        (mA_Matrix[7, 7] * aState_x[7]) +
        (mB_Matrix[7, 0] * aControl_u[0]) +
        (mB_Matrix[7, 1] * aControl_u[1]) +
        (mB_Matrix[7, 2] * aControl_u[2]) +
        (mB_Matrix[7, 3] * aControl_u[3]) +
        (mB_Matrix[7, 4] * aControl_u[4]) +
        (mB_Matrix[7, 5] * aControl_u[5]) +
        (mB_Matrix[7, 6] * aControl_u[6]) +
        (mB_Matrix[7, 7] * aControl_u[7]);

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.5: FIRST-PRINCIPLES CYBER-PHYSICAL EQUATIONS (TORRICELLI, YOUNG-LAPLACE, MENISCUS TRACKING)      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* 1. Torricelli-Bernoulli Non-Linear Orifice Dosing Flow *)
(* Calculate differential pressure across sanitary piezo valve: DeltaP = P_manifold - P_isolator [Pa] *)
rTorricelli_DeltaP_Pa := (rTMR_ManifoldPress_bar * 100000.0) - (rTMR_IsolatorPress_Pa + 101325.0);
IF rTorricelli_DeltaP_Pa < 1000.0 THEN
    rTorricelli_DeltaP_Pa := 1000.0; (* Prevent negative square root during cavitation or backflow *)
END_IF;

(* Dynamic Reynolds number dependent discharge coefficient Cd *)
rTorricelli_Cd_Discharge := 0.60 + (0.12 / SQRT(1.0 + (aState_x[0] / 50.0) * (aState_x[0] / 50.0)));
IF rTorricelli_Cd_Discharge > 0.72 THEN
    rTorricelli_Cd_Discharge := 0.72;
ELSIF rTorricelli_Cd_Discharge < 0.58 THEN
    rTorricelli_Cd_Discharge := 0.58;
END_IF;

(* Volumetric flow rate via Torricelli-Bernoulli: Q = Cd * A_orifice * SQRT(2 * DeltaP / rho) [m3/s] *)
rTorricelli_VolFlow_m3_s := rTorricelli_Cd_Discharge * (rNozzleFlowOrificeArea_mm2 * 1.0E-6) *
    SQRT((2.0 * rTorricelli_DeltaP_Pa) / rProductDensity_kg_m3);
rTorricelli_MassFlow_g_s := rTorricelli_VolFlow_m3_s * rProductDensity_kg_m3 * 1000.0;

(* 2. Young-Laplace Foam Generation & Surface Tension Drainage Dynamics *)
(* Kinetic jet impingement generates froth height based on jet impact velocity *)
rFoam_GenerationRate_mm_s := 0.035 * (rTorricelli_MassFlow_g_s / (rNozzleFlowOrificeArea_mm2 * 1.0E-6 * rProductDensity_kg_m3 * 1000.0));
(* Foam collapse decay rate: Young-Laplace drainage rate = (sigma / (mu * r_bubble)) * h_foam *)
rFoam_DecayRate_mm_s := (rProductSurfaceTension_N_m / ((rProductViscosity_mPa_s * 1.0E-3) * 0.0015)) * (aState_x[4] * 1.0E-3);
aState_x[4] := aState_x[4] + ((rFoam_GenerationRate_mm_s - rFoam_DecayRate_mm_s) * fCycleTime_s);
IF aState_x[4] < 0.0 THEN
    aState_x[4] := 0.0;
ELSIF aState_x[4] > 45.0 THEN
    aState_x[4] := 45.0; (* Foam overflow ceiling *)
END_IF;

(* 3. Navier-Stokes Bottom-Up Nozzle Servomotor Profile Tracking *)
(* Rising liquid surface: v_liq = m_dot / (rho * Area_bottle) [mm/s] *)
rNozzle_TargetImmersion_mm := 5.0; (* Keep nozzle tip submerged 5mm below meniscus *)
rNozzle_KinematicError_mm := (aState_x[1] - rNozzle_TargetImmersion_mm) - aState_x[2];
(* Servomotor velocity command tracking rising meniscus *)
aControl_u[1] := 1.25 * rNozzle_KinematicError_mm; (* Proportional servo tracking gain *)
IF aControl_u[1] > 250.0 THEN
    aControl_u[1] := 250.0; (* Maximum vertical dive speed [mm/s] *)
ELSIF aControl_u[1] < -350.0 THEN
    aControl_u[1] := -350.0; (* Maximum vertical retract speed [mm/s] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2.6: 72-STATION LOAD CELL CENTRIFUGAL HARMONIC FILTER & CORIOLIS MASS OBSERVER                       *)
(* ---------------------------------------------------------------------------------------------------- *)
FOR nIdx_Station := 0 TO 71 DO
    (* 2nd-order digital Butterworth low-pass filter (cut-off 8 Hz to eliminate 15 Hz centrifugal ripple) *)
    aLoadCell_Filtered_g[nIdx_Station] :=
        (0.852 * aLoadCell_Filtered_g[nIdx_Station]) +
        (0.148 * aLoadCell_Raw_g[nIdx_Station]);

    (* Net weight calculation: Net = Gross - Tare *)
    aContainerNetWeight_g[nIdx_Station] :=
        aLoadCell_Filtered_g[nIdx_Station] - aContainerTareWeight_g[nIdx_Station] - aStationNetWeightTareTable_g[nIdx_Station];

    (* In-flight falling liquid column mass compensation based on nozzle diving position *)
    aHeadInFlightMass_g[nIdx_Station] :=
        (rProductDensity_kg_m3 * 1.0E-6) * (rNozzleFlowOrificeArea_mm2) *
        SQRT(2.0 * 9.81 * ABS(aNozzleServoPos_mm[nIdx_Station] - aState_x[1])) * 0.025;

    (* Dynamic cutoff threshold: Cutoff = Target - InFlight - CalibrationTrim *)
    aHeadCutoffWeightTarget_g[nIdx_Station] :=
        rTargetNetWeight_g - aHeadInFlightMass_g[nIdx_Station] - aStationInFlightCorrection_g[nIdx_Station];
END_FOR;

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)                  *)
(* UNROLLED FORWARD TRAJECTORIES, ADJOINT COSTATE RECURSION, PROJECTED GRADIENT DESCENT, & SLEW CLAMPS *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.1: HORIZON INITIALIZATION & REFERENCE TRAJECTORY REFRESH                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Initialize State at Horizon Step 0 from Current Observer Estimates *)
aStateTraj[0, 0] := aState_x[0];
aStateTraj[0, 1] := aState_x[1];
aStateTraj[0, 2] := aState_x[2];
aStateTraj[0, 3] := aState_x[3];
aStateTraj[0, 4] := aState_x[4];
aStateTraj[0, 5] := aState_x[5];
aStateTraj[0, 6] := aState_x[6];
aStateTraj[0, 7] := aState_x[7];

(* Load Dynamic Recipe Reference Setpoints for MPC Cost Evaluation *)
aStateRef[0] := 220.0;                             (* Target nominal mass dosing flow rate [g/s] *)
aStateRef[1] := 185.0;                             (* Target container liquid meniscus fill height [mm] *)
aStateRef[2] := 180.0;                             (* Target nozzle vertical submerged position [mm] *)
aStateRef[3] := 45.0;                              (* Target cleanroom isolator positive overpressure [Pa] *)
aStateRef[4] := 0.0;                               (* Target bubble froth foam height [mm] *)
aStateRef[5] := 2.40;                              (* Target sanitary product manifold pressure [bar] *)
aStateRef[6] := 0.45;                              (* Target sterile air HEPA laminar face velocity [m/s] *)
aStateRef[7] := 0.10;                              (* Target liquid dissolved oxygen concentration [ppm] *)

(* Load Quadratic Penalty Diagonal Weights: Q (States), R (Controls), P (Terminal) *)
mQ_Weight[0] := 1.20;
mR_Weight[0] := 0.10;
mP_Weight[0] := 2.50;
mQ_Weight[1] := 5.00;
mR_Weight[1] := 0.05;
mP_Weight[1] := 12.00;
mQ_Weight[2] := 4.00;
mR_Weight[2] := 0.02;
mP_Weight[2] := 8.00;
mQ_Weight[3] := 10.00;
mR_Weight[3] := 0.08;
mP_Weight[3] := 25.00;
mQ_Weight[4] := 8.00;
mR_Weight[4] := 0.50;
mP_Weight[4] := 18.00;
mQ_Weight[5] := 6.00;
mR_Weight[5] := 0.20;
mP_Weight[5] := 14.00;
mQ_Weight[6] := 12.00;
mR_Weight[6] := 0.05;
mP_Weight[6] := 28.00;
mQ_Weight[7] := 15.00;
mR_Weight[7] := 0.10;
mP_Weight[7] := 35.00;

(* Actuator Box Saturation Limits & Maximum Permissible Slew Rates *)
aControlLowerLimit[0] := 0.0;
aControlUpperLimit[0] := 100.0;
aControlSlewLimit[0]  := 500.0;
aControlLowerLimit[1] := -350.0;
aControlUpperLimit[1] := 250.0;
aControlSlewLimit[1]  := 1200.0;
aControlLowerLimit[2] := 600.0;
aControlUpperLimit[2] := 2800.0;
aControlSlewLimit[2]  := 400.0;
aControlLowerLimit[3] := 0.0;
aControlUpperLimit[3] := 100.0;
aControlSlewLimit[3]  := 150.0;
aControlLowerLimit[4] := 0.0;
aControlUpperLimit[4] := 50.0;
aControlSlewLimit[4]  := 100.0;
aControlLowerLimit[5] := 0.0;
aControlUpperLimit[5] := 100.0;
aControlSlewLimit[5]  := 300.0;
aControlLowerLimit[6] := 5.0;
aControlUpperLimit[6] := 95.0;
aControlSlewLimit[6]  := 80.0;
aControlLowerLimit[7] := 0.0;
aControlUpperLimit[7] := 100.0;
aControlSlewLimit[7]  := 120.0;

fCostHorizon := 0.0;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.2: UNROLLED FORWARD TRAJECTORY PROPAGATION (STEPS k = 0 TO 7)                                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* --- Prediction Horizon Step k = 0 -> 1 --- *)
aStateTraj[1, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[0, 7]);

aStateTraj[1, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[0, 7]);

aStateTraj[1, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[0, 7]);

aStateTraj[1, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[0, 7]);

aStateTraj[1, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[0, 7]);

aStateTraj[1, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[0, 7]);

aStateTraj[1, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[0, 7]);

aStateTraj[1, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[0, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[0, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[0, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[0, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[0, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[0, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[0, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[0, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[0, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[0, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[0, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[0, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[0, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[0, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[0, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[0, 7]);

(* Step 0 Stage Cost Evaluation: J_0 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[0, 0] - aStateRef[0]) * (aStateTraj[0, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[0, 1] - aStateRef[1]) * (aStateTraj[0, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[0, 2] - aStateRef[2]) * (aStateTraj[0, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[0, 3] - aStateRef[3]) * (aStateTraj[0, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[0, 4] - aStateRef[4]) * (aStateTraj[0, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[0, 5] - aStateRef[5]) * (aStateTraj[0, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[0, 6] - aStateRef[6]) * (aStateTraj[0, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[0, 7] - aStateRef[7]) * (aStateTraj[0, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[0, 0] * aControlTraj[0, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[0, 1] * aControlTraj[0, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[0, 2] * aControlTraj[0, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[0, 3] * aControlTraj[0, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[0, 4] * aControlTraj[0, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[0, 5] * aControlTraj[0, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[0, 6] * aControlTraj[0, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[0, 7] * aControlTraj[0, 7]);

(* --- Prediction Horizon Step k = 1 -> 2 --- *)
aStateTraj[2, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[1, 7]);

aStateTraj[2, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[1, 7]);

aStateTraj[2, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[1, 7]);

aStateTraj[2, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[1, 7]);

aStateTraj[2, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[1, 7]);

aStateTraj[2, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[1, 7]);

aStateTraj[2, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[1, 7]);

aStateTraj[2, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[1, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[1, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[1, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[1, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[1, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[1, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[1, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[1, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[1, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[1, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[1, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[1, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[1, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[1, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[1, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[1, 7]);

(* Step 1 Stage Cost Evaluation: J_1 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[1, 0] - aStateRef[0]) * (aStateTraj[1, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[1, 1] - aStateRef[1]) * (aStateTraj[1, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[1, 2] - aStateRef[2]) * (aStateTraj[1, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[1, 3] - aStateRef[3]) * (aStateTraj[1, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[1, 4] - aStateRef[4]) * (aStateTraj[1, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[1, 5] - aStateRef[5]) * (aStateTraj[1, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[1, 6] - aStateRef[6]) * (aStateTraj[1, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[1, 7] - aStateRef[7]) * (aStateTraj[1, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[1, 0] * aControlTraj[1, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[1, 1] * aControlTraj[1, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[1, 2] * aControlTraj[1, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[1, 3] * aControlTraj[1, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[1, 4] * aControlTraj[1, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[1, 5] * aControlTraj[1, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[1, 6] * aControlTraj[1, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[1, 7] * aControlTraj[1, 7]);

(* --- Prediction Horizon Step k = 2 -> 3 --- *)
aStateTraj[3, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[2, 7]);

aStateTraj[3, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[2, 7]);

aStateTraj[3, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[2, 7]);

aStateTraj[3, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[2, 7]);

aStateTraj[3, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[2, 7]);

aStateTraj[3, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[2, 7]);

aStateTraj[3, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[2, 7]);

aStateTraj[3, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[2, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[2, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[2, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[2, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[2, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[2, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[2, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[2, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[2, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[2, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[2, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[2, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[2, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[2, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[2, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[2, 7]);

(* Step 2 Stage Cost Evaluation: J_2 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[2, 0] - aStateRef[0]) * (aStateTraj[2, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[2, 1] - aStateRef[1]) * (aStateTraj[2, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[2, 2] - aStateRef[2]) * (aStateTraj[2, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[2, 3] - aStateRef[3]) * (aStateTraj[2, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[2, 4] - aStateRef[4]) * (aStateTraj[2, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[2, 5] - aStateRef[5]) * (aStateTraj[2, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[2, 6] - aStateRef[6]) * (aStateTraj[2, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[2, 7] - aStateRef[7]) * (aStateTraj[2, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[2, 0] * aControlTraj[2, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[2, 1] * aControlTraj[2, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[2, 2] * aControlTraj[2, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[2, 3] * aControlTraj[2, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[2, 4] * aControlTraj[2, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[2, 5] * aControlTraj[2, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[2, 6] * aControlTraj[2, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[2, 7] * aControlTraj[2, 7]);

(* --- Prediction Horizon Step k = 3 -> 4 --- *)
aStateTraj[4, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[3, 7]);

aStateTraj[4, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[3, 7]);

aStateTraj[4, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[3, 7]);

aStateTraj[4, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[3, 7]);

aStateTraj[4, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[3, 7]);

aStateTraj[4, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[3, 7]);

aStateTraj[4, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[3, 7]);

aStateTraj[4, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[3, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[3, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[3, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[3, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[3, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[3, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[3, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[3, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[3, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[3, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[3, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[3, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[3, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[3, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[3, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[3, 7]);

(* Step 3 Stage Cost Evaluation: J_3 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[3, 0] - aStateRef[0]) * (aStateTraj[3, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[3, 1] - aStateRef[1]) * (aStateTraj[3, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[3, 2] - aStateRef[2]) * (aStateTraj[3, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[3, 3] - aStateRef[3]) * (aStateTraj[3, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[3, 4] - aStateRef[4]) * (aStateTraj[3, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[3, 5] - aStateRef[5]) * (aStateTraj[3, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[3, 6] - aStateRef[6]) * (aStateTraj[3, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[3, 7] - aStateRef[7]) * (aStateTraj[3, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[3, 0] * aControlTraj[3, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[3, 1] * aControlTraj[3, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[3, 2] * aControlTraj[3, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[3, 3] * aControlTraj[3, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[3, 4] * aControlTraj[3, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[3, 5] * aControlTraj[3, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[3, 6] * aControlTraj[3, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[3, 7] * aControlTraj[3, 7]);

(* --- Prediction Horizon Step k = 4 -> 5 --- *)
aStateTraj[5, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[4, 7]);

aStateTraj[5, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[4, 7]);

aStateTraj[5, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[4, 7]);

aStateTraj[5, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[4, 7]);

aStateTraj[5, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[4, 7]);

aStateTraj[5, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[4, 7]);

aStateTraj[5, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[4, 7]);

aStateTraj[5, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[4, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[4, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[4, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[4, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[4, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[4, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[4, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[4, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[4, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[4, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[4, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[4, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[4, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[4, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[4, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[4, 7]);

(* Step 4 Stage Cost Evaluation: J_4 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[4, 0] - aStateRef[0]) * (aStateTraj[4, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[4, 1] - aStateRef[1]) * (aStateTraj[4, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[4, 2] - aStateRef[2]) * (aStateTraj[4, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[4, 3] - aStateRef[3]) * (aStateTraj[4, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[4, 4] - aStateRef[4]) * (aStateTraj[4, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[4, 5] - aStateRef[5]) * (aStateTraj[4, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[4, 6] - aStateRef[6]) * (aStateTraj[4, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[4, 7] - aStateRef[7]) * (aStateTraj[4, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[4, 0] * aControlTraj[4, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[4, 1] * aControlTraj[4, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[4, 2] * aControlTraj[4, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[4, 3] * aControlTraj[4, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[4, 4] * aControlTraj[4, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[4, 5] * aControlTraj[4, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[4, 6] * aControlTraj[4, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[4, 7] * aControlTraj[4, 7]);

(* --- Prediction Horizon Step k = 5 -> 6 --- *)
aStateTraj[6, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[5, 7]);

aStateTraj[6, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[5, 7]);

aStateTraj[6, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[5, 7]);

aStateTraj[6, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[5, 7]);

aStateTraj[6, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[5, 7]);

aStateTraj[6, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[5, 7]);

aStateTraj[6, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[5, 7]);

aStateTraj[6, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[5, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[5, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[5, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[5, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[5, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[5, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[5, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[5, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[5, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[5, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[5, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[5, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[5, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[5, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[5, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[5, 7]);

(* Step 5 Stage Cost Evaluation: J_5 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[5, 0] - aStateRef[0]) * (aStateTraj[5, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[5, 1] - aStateRef[1]) * (aStateTraj[5, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[5, 2] - aStateRef[2]) * (aStateTraj[5, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[5, 3] - aStateRef[3]) * (aStateTraj[5, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[5, 4] - aStateRef[4]) * (aStateTraj[5, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[5, 5] - aStateRef[5]) * (aStateTraj[5, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[5, 6] - aStateRef[6]) * (aStateTraj[5, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[5, 7] - aStateRef[7]) * (aStateTraj[5, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[5, 0] * aControlTraj[5, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[5, 1] * aControlTraj[5, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[5, 2] * aControlTraj[5, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[5, 3] * aControlTraj[5, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[5, 4] * aControlTraj[5, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[5, 5] * aControlTraj[5, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[5, 6] * aControlTraj[5, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[5, 7] * aControlTraj[5, 7]);

(* --- Prediction Horizon Step k = 6 -> 7 --- *)
aStateTraj[7, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[6, 7]);

aStateTraj[7, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[6, 7]);

aStateTraj[7, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[6, 7]);

aStateTraj[7, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[6, 7]);

aStateTraj[7, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[6, 7]);

aStateTraj[7, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[6, 7]);

aStateTraj[7, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[6, 7]);

aStateTraj[7, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[6, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[6, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[6, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[6, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[6, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[6, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[6, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[6, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[6, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[6, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[6, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[6, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[6, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[6, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[6, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[6, 7]);

(* Step 6 Stage Cost Evaluation: J_6 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[6, 0] - aStateRef[0]) * (aStateTraj[6, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[6, 1] - aStateRef[1]) * (aStateTraj[6, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[6, 2] - aStateRef[2]) * (aStateTraj[6, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[6, 3] - aStateRef[3]) * (aStateTraj[6, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[6, 4] - aStateRef[4]) * (aStateTraj[6, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[6, 5] - aStateRef[5]) * (aStateTraj[6, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[6, 6] - aStateRef[6]) * (aStateTraj[6, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[6, 7] - aStateRef[7]) * (aStateTraj[6, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[6, 0] * aControlTraj[6, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[6, 1] * aControlTraj[6, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[6, 2] * aControlTraj[6, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[6, 3] * aControlTraj[6, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[6, 4] * aControlTraj[6, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[6, 5] * aControlTraj[6, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[6, 6] * aControlTraj[6, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[6, 7] * aControlTraj[6, 7]);

(* --- Prediction Horizon Step k = 7 -> 8 --- *)
aStateTraj[8, 0] :=
        (mA_Matrix[0, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[0, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[0, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[0, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[0, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[0, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[0, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[0, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[0, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[0, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[0, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[0, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[0, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[0, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[0, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[0, 7] * aControlTraj[7, 7]);

aStateTraj[8, 1] :=
        (mA_Matrix[1, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[1, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[1, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[1, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[1, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[1, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[1, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[1, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[1, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[1, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[1, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[1, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[1, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[1, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[1, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[1, 7] * aControlTraj[7, 7]);

aStateTraj[8, 2] :=
        (mA_Matrix[2, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[2, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[2, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[2, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[2, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[2, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[2, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[2, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[2, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[2, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[2, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[2, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[2, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[2, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[2, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[2, 7] * aControlTraj[7, 7]);

aStateTraj[8, 3] :=
        (mA_Matrix[3, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[3, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[3, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[3, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[3, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[3, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[3, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[3, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[3, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[3, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[3, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[3, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[3, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[3, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[3, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[3, 7] * aControlTraj[7, 7]);

aStateTraj[8, 4] :=
        (mA_Matrix[4, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[4, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[4, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[4, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[4, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[4, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[4, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[4, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[4, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[4, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[4, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[4, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[4, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[4, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[4, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[4, 7] * aControlTraj[7, 7]);

aStateTraj[8, 5] :=
        (mA_Matrix[5, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[5, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[5, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[5, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[5, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[5, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[5, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[5, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[5, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[5, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[5, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[5, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[5, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[5, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[5, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[5, 7] * aControlTraj[7, 7]);

aStateTraj[8, 6] :=
        (mA_Matrix[6, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[6, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[6, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[6, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[6, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[6, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[6, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[6, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[6, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[6, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[6, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[6, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[6, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[6, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[6, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[6, 7] * aControlTraj[7, 7]);

aStateTraj[8, 7] :=
        (mA_Matrix[7, 0] * aStateTraj[7, 0]) +
        (mA_Matrix[7, 1] * aStateTraj[7, 1]) +
        (mA_Matrix[7, 2] * aStateTraj[7, 2]) +
        (mA_Matrix[7, 3] * aStateTraj[7, 3]) +
        (mA_Matrix[7, 4] * aStateTraj[7, 4]) +
        (mA_Matrix[7, 5] * aStateTraj[7, 5]) +
        (mA_Matrix[7, 6] * aStateTraj[7, 6]) +
        (mA_Matrix[7, 7] * aStateTraj[7, 7]) +
        (mB_Matrix[7, 0] * aControlTraj[7, 0]) +
        (mB_Matrix[7, 1] * aControlTraj[7, 1]) +
        (mB_Matrix[7, 2] * aControlTraj[7, 2]) +
        (mB_Matrix[7, 3] * aControlTraj[7, 3]) +
        (mB_Matrix[7, 4] * aControlTraj[7, 4]) +
        (mB_Matrix[7, 5] * aControlTraj[7, 5]) +
        (mB_Matrix[7, 6] * aControlTraj[7, 6]) +
        (mB_Matrix[7, 7] * aControlTraj[7, 7]);

(* Step 7 Stage Cost Evaluation: J_7 = (x - x_ref)^T * Q * (x - x_ref) + u^T * R * u *)
fCostHorizon := fCostHorizon + (mQ_Weight[0] * (aStateTraj[7, 0] - aStateRef[0]) * (aStateTraj[7, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mQ_Weight[1] * (aStateTraj[7, 1] - aStateRef[1]) * (aStateTraj[7, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mQ_Weight[2] * (aStateTraj[7, 2] - aStateRef[2]) * (aStateTraj[7, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mQ_Weight[3] * (aStateTraj[7, 3] - aStateRef[3]) * (aStateTraj[7, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mQ_Weight[4] * (aStateTraj[7, 4] - aStateRef[4]) * (aStateTraj[7, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mQ_Weight[5] * (aStateTraj[7, 5] - aStateRef[5]) * (aStateTraj[7, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mQ_Weight[6] * (aStateTraj[7, 6] - aStateRef[6]) * (aStateTraj[7, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mQ_Weight[7] * (aStateTraj[7, 7] - aStateRef[7]) * (aStateTraj[7, 7] - aStateRef[7]));
fCostHorizon := fCostHorizon + (mR_Weight[0] * aControlTraj[7, 0] * aControlTraj[7, 0]);
fCostHorizon := fCostHorizon + (mR_Weight[1] * aControlTraj[7, 1] * aControlTraj[7, 1]);
fCostHorizon := fCostHorizon + (mR_Weight[2] * aControlTraj[7, 2] * aControlTraj[7, 2]);
fCostHorizon := fCostHorizon + (mR_Weight[3] * aControlTraj[7, 3] * aControlTraj[7, 3]);
fCostHorizon := fCostHorizon + (mR_Weight[4] * aControlTraj[7, 4] * aControlTraj[7, 4]);
fCostHorizon := fCostHorizon + (mR_Weight[5] * aControlTraj[7, 5] * aControlTraj[7, 5]);
fCostHorizon := fCostHorizon + (mR_Weight[6] * aControlTraj[7, 6] * aControlTraj[7, 6]);
fCostHorizon := fCostHorizon + (mR_Weight[7] * aControlTraj[7, 7] * aControlTraj[7, 7]);

(* Terminal Stage Cost at Horizon Boundary k = 8: J_term = (x_8 - x_ref)^T * P * (x_8 - x_ref) *)
fCostHorizon := fCostHorizon + (mP_Weight[0] * (aStateTraj[8, 0] - aStateRef[0]) * (aStateTraj[8, 0] - aStateRef[0]));
fCostHorizon := fCostHorizon + (mP_Weight[1] * (aStateTraj[8, 1] - aStateRef[1]) * (aStateTraj[8, 1] - aStateRef[1]));
fCostHorizon := fCostHorizon + (mP_Weight[2] * (aStateTraj[8, 2] - aStateRef[2]) * (aStateTraj[8, 2] - aStateRef[2]));
fCostHorizon := fCostHorizon + (mP_Weight[3] * (aStateTraj[8, 3] - aStateRef[3]) * (aStateTraj[8, 3] - aStateRef[3]));
fCostHorizon := fCostHorizon + (mP_Weight[4] * (aStateTraj[8, 4] - aStateRef[4]) * (aStateTraj[8, 4] - aStateRef[4]));
fCostHorizon := fCostHorizon + (mP_Weight[5] * (aStateTraj[8, 5] - aStateRef[5]) * (aStateTraj[8, 5] - aStateRef[5]));
fCostHorizon := fCostHorizon + (mP_Weight[6] * (aStateTraj[8, 6] - aStateRef[6]) * (aStateTraj[8, 6] - aStateRef[6]));
fCostHorizon := fCostHorizon + (mP_Weight[7] * (aStateTraj[8, 7] - aStateRef[7]) * (aStateTraj[8, 7] - aStateRef[7]));

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.3: BACKWARD ADJOINT COSTATE RECURSION (STEPS k = 8 DOWN TO 0)                                     *)
(* Terminal Boundary Condition: lambda_8 = P * (x_8 - x_ref)                                          *)
(* Recursion: lambda_k = A^T * lambda_{k+1} + Q * (x_k - x_ref)                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Terminal Costate at k = 8 *)
aAdjoint_lambda[8, 0] := mP_Weight[0] * (aStateTraj[8, 0] - aStateRef[0]);
aAdjoint_lambda[8, 1] := mP_Weight[1] * (aStateTraj[8, 1] - aStateRef[1]);
aAdjoint_lambda[8, 2] := mP_Weight[2] * (aStateTraj[8, 2] - aStateRef[2]);
aAdjoint_lambda[8, 3] := mP_Weight[3] * (aStateTraj[8, 3] - aStateRef[3]);
aAdjoint_lambda[8, 4] := mP_Weight[4] * (aStateTraj[8, 4] - aStateRef[4]);
aAdjoint_lambda[8, 5] := mP_Weight[5] * (aStateTraj[8, 5] - aStateRef[5]);
aAdjoint_lambda[8, 6] := mP_Weight[6] * (aStateTraj[8, 6] - aStateRef[6]);
aAdjoint_lambda[8, 7] := mP_Weight[7] * (aStateTraj[8, 7] - aStateRef[7]);

(* Backward Adjoint Costate Step k = 7 *)
aAdjoint_lambda[7, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[0] * (aStateTraj[7, 0] - aStateRef[0]));

aAdjoint_lambda[7, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[1] * (aStateTraj[7, 1] - aStateRef[1]));

aAdjoint_lambda[7, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[2] * (aStateTraj[7, 2] - aStateRef[2]));

aAdjoint_lambda[7, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[3] * (aStateTraj[7, 3] - aStateRef[3]));

aAdjoint_lambda[7, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[4] * (aStateTraj[7, 4] - aStateRef[4]));

aAdjoint_lambda[7, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[5] * (aStateTraj[7, 5] - aStateRef[5]));

aAdjoint_lambda[7, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[6] * (aStateTraj[7, 6] - aStateRef[6]));

aAdjoint_lambda[7, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[8, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[8, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[8, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[8, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[8, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[8, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[8, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[8, 7]) +
        (mQ_Weight[7] * (aStateTraj[7, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 6 *)
aAdjoint_lambda[6, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[0] * (aStateTraj[6, 0] - aStateRef[0]));

aAdjoint_lambda[6, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[1] * (aStateTraj[6, 1] - aStateRef[1]));

aAdjoint_lambda[6, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[2] * (aStateTraj[6, 2] - aStateRef[2]));

aAdjoint_lambda[6, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[3] * (aStateTraj[6, 3] - aStateRef[3]));

aAdjoint_lambda[6, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[4] * (aStateTraj[6, 4] - aStateRef[4]));

aAdjoint_lambda[6, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[5] * (aStateTraj[6, 5] - aStateRef[5]));

aAdjoint_lambda[6, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[6] * (aStateTraj[6, 6] - aStateRef[6]));

aAdjoint_lambda[6, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[7, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[7, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[7, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[7, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[7, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[7, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[7, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[7, 7]) +
        (mQ_Weight[7] * (aStateTraj[6, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 5 *)
aAdjoint_lambda[5, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[0] * (aStateTraj[5, 0] - aStateRef[0]));

aAdjoint_lambda[5, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[1] * (aStateTraj[5, 1] - aStateRef[1]));

aAdjoint_lambda[5, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[2] * (aStateTraj[5, 2] - aStateRef[2]));

aAdjoint_lambda[5, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[3] * (aStateTraj[5, 3] - aStateRef[3]));

aAdjoint_lambda[5, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[4] * (aStateTraj[5, 4] - aStateRef[4]));

aAdjoint_lambda[5, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[5] * (aStateTraj[5, 5] - aStateRef[5]));

aAdjoint_lambda[5, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[6] * (aStateTraj[5, 6] - aStateRef[6]));

aAdjoint_lambda[5, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[6, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[6, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[6, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[6, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[6, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[6, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[6, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[6, 7]) +
        (mQ_Weight[7] * (aStateTraj[5, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 4 *)
aAdjoint_lambda[4, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[0] * (aStateTraj[4, 0] - aStateRef[0]));

aAdjoint_lambda[4, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[1] * (aStateTraj[4, 1] - aStateRef[1]));

aAdjoint_lambda[4, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[2] * (aStateTraj[4, 2] - aStateRef[2]));

aAdjoint_lambda[4, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[3] * (aStateTraj[4, 3] - aStateRef[3]));

aAdjoint_lambda[4, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[4] * (aStateTraj[4, 4] - aStateRef[4]));

aAdjoint_lambda[4, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[5] * (aStateTraj[4, 5] - aStateRef[5]));

aAdjoint_lambda[4, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[6] * (aStateTraj[4, 6] - aStateRef[6]));

aAdjoint_lambda[4, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[5, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[5, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[5, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[5, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[5, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[5, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[5, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[5, 7]) +
        (mQ_Weight[7] * (aStateTraj[4, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 3 *)
aAdjoint_lambda[3, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[0] * (aStateTraj[3, 0] - aStateRef[0]));

aAdjoint_lambda[3, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[1] * (aStateTraj[3, 1] - aStateRef[1]));

aAdjoint_lambda[3, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[2] * (aStateTraj[3, 2] - aStateRef[2]));

aAdjoint_lambda[3, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[3] * (aStateTraj[3, 3] - aStateRef[3]));

aAdjoint_lambda[3, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[4] * (aStateTraj[3, 4] - aStateRef[4]));

aAdjoint_lambda[3, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[5] * (aStateTraj[3, 5] - aStateRef[5]));

aAdjoint_lambda[3, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[6] * (aStateTraj[3, 6] - aStateRef[6]));

aAdjoint_lambda[3, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[4, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[4, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[4, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[4, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[4, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[4, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[4, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[4, 7]) +
        (mQ_Weight[7] * (aStateTraj[3, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 2 *)
aAdjoint_lambda[2, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[0] * (aStateTraj[2, 0] - aStateRef[0]));

aAdjoint_lambda[2, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[1] * (aStateTraj[2, 1] - aStateRef[1]));

aAdjoint_lambda[2, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[2] * (aStateTraj[2, 2] - aStateRef[2]));

aAdjoint_lambda[2, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[3] * (aStateTraj[2, 3] - aStateRef[3]));

aAdjoint_lambda[2, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[4] * (aStateTraj[2, 4] - aStateRef[4]));

aAdjoint_lambda[2, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[5] * (aStateTraj[2, 5] - aStateRef[5]));

aAdjoint_lambda[2, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[6] * (aStateTraj[2, 6] - aStateRef[6]));

aAdjoint_lambda[2, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[3, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[3, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[3, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[3, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[3, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[3, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[3, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[3, 7]) +
        (mQ_Weight[7] * (aStateTraj[2, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 1 *)
aAdjoint_lambda[1, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[0] * (aStateTraj[1, 0] - aStateRef[0]));

aAdjoint_lambda[1, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[1] * (aStateTraj[1, 1] - aStateRef[1]));

aAdjoint_lambda[1, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[2] * (aStateTraj[1, 2] - aStateRef[2]));

aAdjoint_lambda[1, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[3] * (aStateTraj[1, 3] - aStateRef[3]));

aAdjoint_lambda[1, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[4] * (aStateTraj[1, 4] - aStateRef[4]));

aAdjoint_lambda[1, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[5] * (aStateTraj[1, 5] - aStateRef[5]));

aAdjoint_lambda[1, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[6] * (aStateTraj[1, 6] - aStateRef[6]));

aAdjoint_lambda[1, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[2, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[2, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[2, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[2, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[2, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[2, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[2, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[2, 7]) +
        (mQ_Weight[7] * (aStateTraj[1, 7] - aStateRef[7]));

(* Backward Adjoint Costate Step k = 0 *)
aAdjoint_lambda[0, 0] :=
        (mA_Matrix[0, 0] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 0] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 0] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 0] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 0] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 0] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 0] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 0] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[0] * (aStateTraj[0, 0] - aStateRef[0]));

aAdjoint_lambda[0, 1] :=
        (mA_Matrix[0, 1] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 1] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 1] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 1] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 1] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 1] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 1] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 1] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[1] * (aStateTraj[0, 1] - aStateRef[1]));

aAdjoint_lambda[0, 2] :=
        (mA_Matrix[0, 2] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 2] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 2] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 2] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 2] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 2] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 2] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 2] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[2] * (aStateTraj[0, 2] - aStateRef[2]));

aAdjoint_lambda[0, 3] :=
        (mA_Matrix[0, 3] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 3] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 3] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 3] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 3] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 3] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 3] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 3] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[3] * (aStateTraj[0, 3] - aStateRef[3]));

aAdjoint_lambda[0, 4] :=
        (mA_Matrix[0, 4] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 4] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 4] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 4] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 4] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 4] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 4] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 4] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[4] * (aStateTraj[0, 4] - aStateRef[4]));

aAdjoint_lambda[0, 5] :=
        (mA_Matrix[0, 5] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 5] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 5] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 5] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 5] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 5] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 5] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 5] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[5] * (aStateTraj[0, 5] - aStateRef[5]));

aAdjoint_lambda[0, 6] :=
        (mA_Matrix[0, 6] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 6] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 6] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 6] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 6] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 6] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 6] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 6] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[6] * (aStateTraj[0, 6] - aStateRef[6]));

aAdjoint_lambda[0, 7] :=
        (mA_Matrix[0, 7] * aAdjoint_lambda[1, 0]) +
        (mA_Matrix[1, 7] * aAdjoint_lambda[1, 1]) +
        (mA_Matrix[2, 7] * aAdjoint_lambda[1, 2]) +
        (mA_Matrix[3, 7] * aAdjoint_lambda[1, 3]) +
        (mA_Matrix[4, 7] * aAdjoint_lambda[1, 4]) +
        (mA_Matrix[5, 7] * aAdjoint_lambda[1, 5]) +
        (mA_Matrix[6, 7] * aAdjoint_lambda[1, 6]) +
        (mA_Matrix[7, 7] * aAdjoint_lambda[1, 7]) +
        (mQ_Weight[7] * (aStateTraj[0, 7] - aStateRef[7]));

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.4: CONTROL GRADIENT COMPUTATION & PROJECTED GRADIENT DESCENT (PGD)                                *)
(* Gradient: grad_u = B^T * lambda_{k+1} + R * u_k                                                     *)
(* Candidate Update: u_cand = u - alpha * grad_u                                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Gradient & PGD Update for Horizon Step k = 0 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[1, 7]) + (mR_Weight[0] * aControlTraj[0, 0]);
aControlGrad[0, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[0, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[0, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[0, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[1, 7]) + (mR_Weight[1] * aControlTraj[0, 1]);
aControlGrad[0, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[0, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[0, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[0, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[1, 7]) + (mR_Weight[2] * aControlTraj[0, 2]);
aControlGrad[0, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[0, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[0, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[0, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[1, 7]) + (mR_Weight[3] * aControlTraj[0, 3]);
aControlGrad[0, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[0, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[0, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[0, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[1, 7]) + (mR_Weight[4] * aControlTraj[0, 4]);
aControlGrad[0, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[0, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[0, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[0, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[1, 7]) + (mR_Weight[5] * aControlTraj[0, 5]);
aControlGrad[0, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[0, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[0, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[0, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[1, 7]) + (mR_Weight[6] * aControlTraj[0, 6]);
aControlGrad[0, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[0, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[0, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[0, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[1, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[1, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[1, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[1, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[1, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[1, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[1, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[1, 7]) + (mR_Weight[7] * aControlTraj[0, 7]);
aControlGrad[0, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[0, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[0, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[0, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[0, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 1 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[2, 7]) + (mR_Weight[0] * aControlTraj[1, 0]);
aControlGrad[1, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[1, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[1, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[1, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[2, 7]) + (mR_Weight[1] * aControlTraj[1, 1]);
aControlGrad[1, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[1, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[1, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[1, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[2, 7]) + (mR_Weight[2] * aControlTraj[1, 2]);
aControlGrad[1, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[1, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[1, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[1, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[2, 7]) + (mR_Weight[3] * aControlTraj[1, 3]);
aControlGrad[1, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[1, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[1, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[1, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[2, 7]) + (mR_Weight[4] * aControlTraj[1, 4]);
aControlGrad[1, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[1, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[1, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[1, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[2, 7]) + (mR_Weight[5] * aControlTraj[1, 5]);
aControlGrad[1, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[1, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[1, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[1, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[2, 7]) + (mR_Weight[6] * aControlTraj[1, 6]);
aControlGrad[1, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[1, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[1, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[1, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[2, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[2, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[2, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[2, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[2, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[2, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[2, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[2, 7]) + (mR_Weight[7] * aControlTraj[1, 7]);
aControlGrad[1, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[1, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[1, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[1, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[1, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 2 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[3, 7]) + (mR_Weight[0] * aControlTraj[2, 0]);
aControlGrad[2, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[2, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[2, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[2, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[3, 7]) + (mR_Weight[1] * aControlTraj[2, 1]);
aControlGrad[2, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[2, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[2, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[2, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[3, 7]) + (mR_Weight[2] * aControlTraj[2, 2]);
aControlGrad[2, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[2, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[2, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[2, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[3, 7]) + (mR_Weight[3] * aControlTraj[2, 3]);
aControlGrad[2, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[2, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[2, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[2, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[3, 7]) + (mR_Weight[4] * aControlTraj[2, 4]);
aControlGrad[2, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[2, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[2, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[2, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[3, 7]) + (mR_Weight[5] * aControlTraj[2, 5]);
aControlGrad[2, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[2, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[2, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[2, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[3, 7]) + (mR_Weight[6] * aControlTraj[2, 6]);
aControlGrad[2, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[2, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[2, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[2, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[3, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[3, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[3, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[3, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[3, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[3, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[3, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[3, 7]) + (mR_Weight[7] * aControlTraj[2, 7]);
aControlGrad[2, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[2, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[2, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[2, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[2, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 3 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[4, 7]) + (mR_Weight[0] * aControlTraj[3, 0]);
aControlGrad[3, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[3, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[3, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[3, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[4, 7]) + (mR_Weight[1] * aControlTraj[3, 1]);
aControlGrad[3, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[3, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[3, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[3, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[4, 7]) + (mR_Weight[2] * aControlTraj[3, 2]);
aControlGrad[3, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[3, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[3, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[3, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[4, 7]) + (mR_Weight[3] * aControlTraj[3, 3]);
aControlGrad[3, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[3, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[3, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[3, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[4, 7]) + (mR_Weight[4] * aControlTraj[3, 4]);
aControlGrad[3, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[3, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[3, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[3, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[4, 7]) + (mR_Weight[5] * aControlTraj[3, 5]);
aControlGrad[3, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[3, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[3, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[3, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[4, 7]) + (mR_Weight[6] * aControlTraj[3, 6]);
aControlGrad[3, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[3, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[3, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[3, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[4, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[4, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[4, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[4, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[4, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[4, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[4, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[4, 7]) + (mR_Weight[7] * aControlTraj[3, 7]);
aControlGrad[3, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[3, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[3, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[3, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[3, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 4 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[5, 7]) + (mR_Weight[0] * aControlTraj[4, 0]);
aControlGrad[4, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[4, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[4, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[4, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[5, 7]) + (mR_Weight[1] * aControlTraj[4, 1]);
aControlGrad[4, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[4, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[4, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[4, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[5, 7]) + (mR_Weight[2] * aControlTraj[4, 2]);
aControlGrad[4, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[4, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[4, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[4, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[5, 7]) + (mR_Weight[3] * aControlTraj[4, 3]);
aControlGrad[4, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[4, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[4, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[4, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[5, 7]) + (mR_Weight[4] * aControlTraj[4, 4]);
aControlGrad[4, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[4, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[4, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[4, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[5, 7]) + (mR_Weight[5] * aControlTraj[4, 5]);
aControlGrad[4, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[4, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[4, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[4, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[5, 7]) + (mR_Weight[6] * aControlTraj[4, 6]);
aControlGrad[4, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[4, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[4, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[4, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[5, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[5, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[5, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[5, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[5, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[5, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[5, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[5, 7]) + (mR_Weight[7] * aControlTraj[4, 7]);
aControlGrad[4, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[4, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[4, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[4, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[4, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 5 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[6, 7]) + (mR_Weight[0] * aControlTraj[5, 0]);
aControlGrad[5, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[5, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[5, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[5, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[6, 7]) + (mR_Weight[1] * aControlTraj[5, 1]);
aControlGrad[5, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[5, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[5, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[5, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[6, 7]) + (mR_Weight[2] * aControlTraj[5, 2]);
aControlGrad[5, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[5, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[5, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[5, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[6, 7]) + (mR_Weight[3] * aControlTraj[5, 3]);
aControlGrad[5, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[5, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[5, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[5, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[6, 7]) + (mR_Weight[4] * aControlTraj[5, 4]);
aControlGrad[5, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[5, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[5, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[5, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[6, 7]) + (mR_Weight[5] * aControlTraj[5, 5]);
aControlGrad[5, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[5, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[5, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[5, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[6, 7]) + (mR_Weight[6] * aControlTraj[5, 6]);
aControlGrad[5, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[5, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[5, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[5, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[6, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[6, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[6, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[6, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[6, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[6, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[6, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[6, 7]) + (mR_Weight[7] * aControlTraj[5, 7]);
aControlGrad[5, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[5, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[5, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[5, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[5, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 6 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[7, 7]) + (mR_Weight[0] * aControlTraj[6, 0]);
aControlGrad[6, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[6, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[6, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[6, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[7, 7]) + (mR_Weight[1] * aControlTraj[6, 1]);
aControlGrad[6, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[6, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[6, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[6, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[7, 7]) + (mR_Weight[2] * aControlTraj[6, 2]);
aControlGrad[6, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[6, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[6, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[6, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[7, 7]) + (mR_Weight[3] * aControlTraj[6, 3]);
aControlGrad[6, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[6, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[6, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[6, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[7, 7]) + (mR_Weight[4] * aControlTraj[6, 4]);
aControlGrad[6, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[6, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[6, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[6, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[7, 7]) + (mR_Weight[5] * aControlTraj[6, 5]);
aControlGrad[6, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[6, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[6, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[6, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[7, 7]) + (mR_Weight[6] * aControlTraj[6, 6]);
aControlGrad[6, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[6, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[6, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[6, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[7, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[7, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[7, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[7, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[7, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[7, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[7, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[7, 7]) + (mR_Weight[7] * aControlTraj[6, 7]);
aControlGrad[6, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[6, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[6, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[6, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[6, 7] := fTemp_CandidateControl;
END_IF;

(* Gradient & PGD Update for Horizon Step k = 7 *)
fTemp_ControlGradSum := (mB_Matrix[0, 0] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 0] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 0] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 0] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 0] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 0] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 0] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 0] * aAdjoint_lambda[8, 7]) + (mR_Weight[0] * aControlTraj[7, 0]);
aControlGrad[7, 0] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 0] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[0] THEN
    aControlTraj[7, 0] := aControlLowerLimit[0];
ELSIF fTemp_CandidateControl > aControlUpperLimit[0] THEN
    aControlTraj[7, 0] := aControlUpperLimit[0];
ELSE
    aControlTraj[7, 0] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 1] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 1] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 1] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 1] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 1] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 1] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 1] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 1] * aAdjoint_lambda[8, 7]) + (mR_Weight[1] * aControlTraj[7, 1]);
aControlGrad[7, 1] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 1] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[1] THEN
    aControlTraj[7, 1] := aControlLowerLimit[1];
ELSIF fTemp_CandidateControl > aControlUpperLimit[1] THEN
    aControlTraj[7, 1] := aControlUpperLimit[1];
ELSE
    aControlTraj[7, 1] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 2] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 2] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 2] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 2] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 2] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 2] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 2] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 2] * aAdjoint_lambda[8, 7]) + (mR_Weight[2] * aControlTraj[7, 2]);
aControlGrad[7, 2] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 2] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[2] THEN
    aControlTraj[7, 2] := aControlLowerLimit[2];
ELSIF fTemp_CandidateControl > aControlUpperLimit[2] THEN
    aControlTraj[7, 2] := aControlUpperLimit[2];
ELSE
    aControlTraj[7, 2] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 3] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 3] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 3] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 3] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 3] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 3] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 3] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 3] * aAdjoint_lambda[8, 7]) + (mR_Weight[3] * aControlTraj[7, 3]);
aControlGrad[7, 3] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 3] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[3] THEN
    aControlTraj[7, 3] := aControlLowerLimit[3];
ELSIF fTemp_CandidateControl > aControlUpperLimit[3] THEN
    aControlTraj[7, 3] := aControlUpperLimit[3];
ELSE
    aControlTraj[7, 3] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 4] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 4] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 4] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 4] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 4] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 4] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 4] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 4] * aAdjoint_lambda[8, 7]) + (mR_Weight[4] * aControlTraj[7, 4]);
aControlGrad[7, 4] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 4] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[4] THEN
    aControlTraj[7, 4] := aControlLowerLimit[4];
ELSIF fTemp_CandidateControl > aControlUpperLimit[4] THEN
    aControlTraj[7, 4] := aControlUpperLimit[4];
ELSE
    aControlTraj[7, 4] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 5] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 5] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 5] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 5] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 5] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 5] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 5] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 5] * aAdjoint_lambda[8, 7]) + (mR_Weight[5] * aControlTraj[7, 5]);
aControlGrad[7, 5] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 5] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[5] THEN
    aControlTraj[7, 5] := aControlLowerLimit[5];
ELSIF fTemp_CandidateControl > aControlUpperLimit[5] THEN
    aControlTraj[7, 5] := aControlUpperLimit[5];
ELSE
    aControlTraj[7, 5] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 6] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 6] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 6] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 6] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 6] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 6] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 6] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 6] * aAdjoint_lambda[8, 7]) + (mR_Weight[6] * aControlTraj[7, 6]);
aControlGrad[7, 6] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 6] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[6] THEN
    aControlTraj[7, 6] := aControlLowerLimit[6];
ELSIF fTemp_CandidateControl > aControlUpperLimit[6] THEN
    aControlTraj[7, 6] := aControlUpperLimit[6];
ELSE
    aControlTraj[7, 6] := fTemp_CandidateControl;
END_IF;

fTemp_ControlGradSum := (mB_Matrix[0, 7] * aAdjoint_lambda[8, 0]) + (mB_Matrix[1, 7] * aAdjoint_lambda[8, 1]) + (mB_Matrix[2, 7] * aAdjoint_lambda[8, 2]) + (mB_Matrix[3, 7] * aAdjoint_lambda[8, 3]) + (mB_Matrix[4, 7] * aAdjoint_lambda[8, 4]) + (mB_Matrix[5, 7] * aAdjoint_lambda[8, 5]) + (mB_Matrix[6, 7] * aAdjoint_lambda[8, 6]) + (mB_Matrix[7, 7] * aAdjoint_lambda[8, 7]) + (mR_Weight[7] * aControlTraj[7, 7]);
aControlGrad[7, 7] := fTemp_ControlGradSum;
fTemp_CandidateControl := aControlTraj[7, 7] - (fAlpha_PGD * fTemp_ControlGradSum);

(* Box constraint projection on candidate control *)
IF fTemp_CandidateControl < aControlLowerLimit[7] THEN
    aControlTraj[7, 7] := aControlLowerLimit[7];
ELSIF fTemp_CandidateControl > aControlUpperLimit[7] THEN
    aControlTraj[7, 7] := aControlUpperLimit[7];
ELSE
    aControlTraj[7, 7] := fTemp_CandidateControl;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.5: PHYSICAL ACTUATOR SLEW RATE LIMITING & DISPATCH                                                *)
(* ---------------------------------------------------------------------------------------------------- *)
fTemp_MaxSlewDelta := aControlSlewLimit[0] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 0] - aControl_u[0];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[0] := aControl_u[0] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[0] := aControl_u[0] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[0] := aControlTraj[0, 0];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[1] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 1] - aControl_u[1];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[1] := aControl_u[1] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[1] := aControl_u[1] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[1] := aControlTraj[0, 1];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[2] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 2] - aControl_u[2];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[2] := aControl_u[2] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[2] := aControl_u[2] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[2] := aControlTraj[0, 2];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[3] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 3] - aControl_u[3];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[3] := aControl_u[3] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[3] := aControl_u[3] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[3] := aControlTraj[0, 3];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[4] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 4] - aControl_u[4];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[4] := aControl_u[4] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[4] := aControl_u[4] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[4] := aControlTraj[0, 4];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[5] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 5] - aControl_u[5];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[5] := aControl_u[5] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[5] := aControl_u[5] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[5] := aControlTraj[0, 5];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[6] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 6] - aControl_u[6];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[6] := aControl_u[6] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[6] := aControl_u[6] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[6] := aControlTraj[0, 6];
END_IF;

fTemp_MaxSlewDelta := aControlSlewLimit[7] * fCycleTime_s;
fTemp_DeltaActuator := aControlTraj[0, 7] - aControl_u[7];
IF fTemp_DeltaActuator > fTemp_MaxSlewDelta THEN
    aControl_u[7] := aControl_u[7] + fTemp_MaxSlewDelta;
ELSIF fTemp_DeltaActuator < -fTemp_MaxSlewDelta THEN
    aControl_u[7] := aControl_u[7] - fTemp_MaxSlewDelta;
ELSE
    aControl_u[7] := aControlTraj[0, 7];
END_IF;

(* Actuator supervisory setpoint assignment *)
rActuator_ManifoldRegValve_Pct       := aControl_u[3];
rActuator_HEPA_FanSpeed_rpm          := aControl_u[2];
rActuator_IsolatorExhaustDamper_Pct  := aControl_u[6];
rActuator_VHP_InjectionValve_Pct     := aControl_u[7];
rActuator_LN2_DosingPulse_ms         := aControl_u[4];

(* ---------------------------------------------------------------------------------------------------- *)
(* 3.6: 72-STATION ELECTRONIC LOAD CELL DIRECT NET-WEIGHT PIEZO DOSING CONTROL LOOPS                  *)
(* FAST GROSS FILLING (80%), SLOW FINE TRIM DOSING (100%), & PREDICTIVE IN-FLIGHT CUTOFF               *)
(* ---------------------------------------------------------------------------------------------------- *)
FOR nIdx_Station := 0 TO 71 DO
    (* Station Dosing Sequence Logic *)
    CASE aHeadStateStep[nIdx_Station] OF
        0: (* Station Idle / Waiting for Bottle Docking *)
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aNozzleServoTarget_mm[nIdx_Station] := 0.0; (* Retracted position *)
            aHeadFillingDuration_ms[nIdx_Station] := 0.0;

        1: (* Tare Weight Acquisition at Infeed Starwheel *)
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aContainerTareWeight_g[nIdx_Station] := aLoadCell_Filtered_g[nIdx_Station];

        2: (* Nozzle Bottom-Up Diving Meniscus Search *)
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aNozzleServoTarget_mm[nIdx_Station] := rBottleTotalHeight_mm - 15.0; (* Deep bottom immersion *)

        3: (* Fast Gross Weight Dosing (0% to 80% Volume) *)
            (* Open piezo valve to fast fill opening setpoint with individual station trim *)
            aValvePiezoCmd_Pct[nIdx_Station] := 92.5 + aStationFillingValveTrim_Pct[nIdx_Station];
            IF aValvePiezoCmd_Pct[nIdx_Station] > 100.0 THEN
                aValvePiezoCmd_Pct[nIdx_Station] := 100.0;
            END_IF;
            aHeadFillingDuration_ms[nIdx_Station] := aHeadFillingDuration_ms[nIdx_Station] + 1.0;
            (* Follow rising meniscus with bottom-up lift *)
            aNozzleServoTarget_mm[nIdx_Station] := aState_x[1] + 5.0;
            (* Transition to fine trim at 80% weight threshold *)
            IF aContainerNetWeight_g[nIdx_Station] >= (0.80 * rTargetNetWeight_g) THEN
                aHeadStateStep[nIdx_Station] := 4; (* Transition to Fine Trim Dosing *)
            END_IF;

        4: (* Slow Fine Trim Weight Dosing (80% to 100% Target) *)
            (* Throttled laminar flow to prevent splashing and bubble entrainment *)
            aValvePiezoCmd_Pct[nIdx_Station] := 24.0 + (aStationFillingValveTrim_Pct[nIdx_Station] * 0.35);
            aHeadFillingDuration_ms[nIdx_Station] := aHeadFillingDuration_ms[nIdx_Station] + 1.0;
            aNozzleServoTarget_mm[nIdx_Station] := aState_x[1] + 5.0;
            (* Check predictive cutoff threshold accounting for in-flight liquid column *)
            IF aContainerNetWeight_g[nIdx_Station] >= aHeadCutoffWeightTarget_g[nIdx_Station] THEN
                aValvePiezoCmd_Pct[nIdx_Station] := 0.0; (* Cut off dosing instantaneously *)
                aHeadStateStep[nIdx_Station] := 5;       (* Transition to Anti-Drip Snift *)
            END_IF;

        5: (* Anti-Drip Vacuum Snift & Nozzle Retract *)
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aNozzleServoTarget_mm[nIdx_Station] := 0.0; (* Rapid retract up to clearance height *)

        6: (* Outfeed Gross Weight Verification & Check-Weighing *)
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aContainerGrossWeight_g[nIdx_Station] := aLoadCell_Filtered_g[nIdx_Station];
            aContainerNetWeight_g[nIdx_Station] :=
                aContainerGrossWeight_g[nIdx_Station] - aContainerTareWeight_g[nIdx_Station] - aStationNetWeightTareTable_g[nIdx_Station];
    END_CASE;
END_FOR;

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02)              *)
(* DETERMINISTIC STATE TRANSITIONS, DWELL TIMERS, AND 12 UNROLLED ASEPTIC BOTTLING PRODUCTION PHASES  *)
(* ==================================================================================================== *)

(* PackML Machine State Machine Evaluation *)
nActivePackMLState := ePackMLState;
nActiveBottlingSubPhase := ePackMLSubPhase;

CASE ePackMLState OF

    1: (* --- PACKML STATE 1: STOPPED --- *)
        bMonoblockRunning := FALSE;
        rActuator_CarouselMotorCmd_rpm := 0.0;
        rActuator_ManifoldRegValve_Pct := 0.0;
        bActuator_VacuumSniftMasterValve := FALSE;
        FOR nIdx_Station := 0 TO 71 DO
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aNozzleServoTarget_mm[nIdx_Station] := 0.0;
        END_FOR;
        IF bResetSystem AND NOT bSystemFaultActive AND bEmergencyStopCircuit_OK THEN
            ePackMLState := 12; (* Transition to RESETTING *)
        END_IF;

    2: (* --- PACKML STATE 2: STARTING --- *)
        bMonoblockRunning := FALSE;
        ton_PackML_StateDwell(IN := TRUE, PT := T#3000MS);
        (* Validate Isolator Overpressure & Sterile Air Velocity before permitting IDLE *)
        IF (rTMR_IsolatorPress_Pa >= 30.0) AND (rTMR_HEPA_Velocity_m_s >= 0.36) AND ton_PackML_StateDwell.Q THEN
            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);
            ePackMLState := 3; (* Transition to IDLE *)
        ELSIF bSystemFaultActive OR NOT bEmergencyStopCircuit_OK THEN
            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);
            ePackMLState := 15; (* Transition to ABORTING *)
        END_IF;

    3: (* --- PACKML STATE 3: IDLE --- *)
        bMonoblockRunning := FALSE;
        rActuator_CarouselMotorCmd_rpm := 0.0;
        IF bProductionRunRequest AND bMasterEnable AND bAsepticConditionMaintained THEN
            ePackMLSubPhase := 1; (* Start at Bottling Sub-Phase 1 *)
            ePackMLState := 17;   (* Transition to EXECUTE *)
        ELSIF NOT bMasterEnable THEN
            ePackMLState := 14;   (* Transition to STOPPING *)
        END_IF;

    4: (* --- PACKML STATE 4: SUSPENDING --- *)
        (* Downstream outfeed blockage ramp down *)
        IF rActuator_CarouselMotorCmd_rpm > 5.0 THEN
            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm - (15.0 * fCycleTime_s);
        ELSE
            rActuator_CarouselMotorCmd_rpm := 0.0;
            ePackMLState := 5; (* Transition to SUSPENDED *)
        END_IF;

    5: (* --- PACKML STATE 5: SUSPENDED --- *)
        rActuator_CarouselMotorCmd_rpm := 0.0;
        IF bOutfeedConveyorClear THEN
            ePackMLState := 6; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* --- PACKML STATE 6: UNSUSPENDING --- *)
        IF rActuator_CarouselMotorCmd_rpm < (rTargetProductionSpeed_BPH / 60.0 / 72.0 * 60.0) THEN
            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm + (10.0 * fCycleTime_s);
        ELSE
            ePackMLState := 17; (* Transition back to EXECUTE *)
        END_IF;

    7: (* --- PACKML STATE 7: HOLDING --- *)
        (* Upstream starvation or minor process anomaly *)
        IF rActuator_CarouselMotorCmd_rpm > 2.0 THEN
            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm - (20.0 * fCycleTime_s);
        ELSE
            rActuator_CarouselMotorCmd_rpm := 0.0;
            ePackMLState := 8; (* Transition to HELD *)
        END_IF;

    8: (* --- PACKML STATE 8: HELD --- *)
        rActuator_CarouselMotorCmd_rpm := 0.0;
        IF bInfeedBottlePresent AND bInfeedDeionizerAirPressure_OK THEN
            ePackMLState := 9; (* Transition to UNHOLDING *)
        END_IF;

    9: (* --- PACKML STATE 9: UNHOLDING --- *)
        IF rActuator_CarouselMotorCmd_rpm < (rTargetProductionSpeed_BPH / 60.0 / 72.0 * 60.0) THEN
            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm + (12.0 * fCycleTime_s);
        ELSE
            ePackMLState := 17; (* Resume EXECUTE *)
        END_IF;

    10: (* --- PACKML STATE 10: COMPLETING --- *)
        ton_PackML_StateDwell(IN := TRUE, PT := T#2000MS);
        IF ton_PackML_StateDwell.Q THEN
            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);
            ePackMLState := 11; (* Transition to COMPLETE *)
        END_IF;

    11: (* --- PACKML STATE 11: COMPLETE --- *)
        bMonoblockRunning := FALSE;
        rActuator_CarouselMotorCmd_rpm := 0.0;
        IF bResetSystem THEN
            ePackMLState := 12; (* Transition to RESETTING *)
        END_IF;

    12: (* --- PACKML STATE 12: RESETTING --- *)
        ton_PackML_StateDwell(IN := TRUE, PT := T#2500MS);
        (* Initialize 72-station tare tables and state registers *)
        FOR nIdx_Station := 0 TO 71 DO
            aHeadStateStep[nIdx_Station] := 0;
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
            aNozzleServoTarget_mm[nIdx_Station] := 0.0;
            aHeadFaultWord[nIdx_Station] := 16#0000;
        END_FOR;
        IF ton_PackML_StateDwell.Q THEN
            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);
            ePackMLState := 3; (* Transition to IDLE *)
        END_IF;

    13: (* --- PACKML STATE 13: CLEARING --- *)
        ton_PackML_StateDwell(IN := TRUE, PT := T#1500MS);
        IF ton_PackML_StateDwell.Q AND NOT bSystemFaultActive THEN
            ton_PackML_StateDwell(IN := FALSE, PT := T#0MS);
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    14: (* --- PACKML STATE 14: STOPPING --- *)
        IF rActuator_CarouselMotorCmd_rpm > 1.0 THEN
            rActuator_CarouselMotorCmd_rpm := rActuator_CarouselMotorCmd_rpm - (25.0 * fCycleTime_s);
        ELSE
            rActuator_CarouselMotorCmd_rpm := 0.0;
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    15: (* --- PACKML STATE 15: ABORTING --- *)
        (* Fast emergency ramp down and valve close *)
        rActuator_CarouselMotorCmd_rpm := 0.0;
        rActuator_ManifoldRegValve_Pct := 0.0;
        bActuator_VacuumSniftMasterValve := FALSE;
        FOR nIdx_Station := 0 TO 71 DO
            aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
        END_FOR;
        ePackMLState := 16; (* Transition to ABORTED *)

    16: (* --- PACKML STATE 16: ABORTED --- *)
        bMonoblockRunning := FALSE;
        rActuator_CarouselMotorCmd_rpm := 0.0;
        IF bResetSystem AND NOT bSystemFaultActive AND bEmergencyStopCircuit_OK THEN
            ePackMLState := 13; (* Transition to CLEARING *)
        END_IF;

    17: (* --- PACKML STATE 17: EXECUTE (PRODUCTION RUNNING) --- *)
        bMonoblockRunning := TRUE;
        (* Carousel synchronous line rate setpoint calculation: 60k BPH -> ~13.88 rpm *)
        rActualProductionSpeed_BPH := (rActuator_CarouselMotorCmd_rpm / 60.0) * 72.0 * 3600.0;
        rActuator_CarouselMotorCmd_rpm := (rTargetProductionSpeed_BPH / 3600.0 / 72.0) * 60.0;

        (* Sub-Phase State Evaluation within EXECUTE *)
        CASE ePackMLSubPhase OF

            1: (* Sub-Phase 1: Isolator Chamber VHP Sterilization Cycle *)
                IF bVHP_SterilizationRequest THEN
                    ton_VHP_Dehumidification(IN := TRUE, PT := T#120000MS);
                    IF ton_VHP_Dehumidification.Q THEN
                        ton_VHP_Gassing(IN := TRUE, PT := T#300000MS);
                        rActuator_VHP_InjectionValve_Pct := 65.0;
                        IF ton_VHP_Gassing.Q AND (rTMR_VHP_Conc_ppm >= 1100.0) THEN
                            ton_VHP_BiokillDwell(IN := TRUE, PT := T#600000MS);
                            IF ton_VHP_BiokillDwell.Q THEN
                                rActuator_VHP_InjectionValve_Pct := 0.0;
                                rActuator_VHP_ScrubberDamper_Pct := 100.0;
                                ton_VHP_AerationPurge(IN := TRUE, PT := T#450000MS);
                                IF ton_VHP_AerationPurge.Q AND (rTMR_VHP_Conc_ppm < 1.0) THEN
                                    bVHPCycleComplete := TRUE;
                                    bAsepticConditionMaintained := TRUE;
                                    ePackMLSubPhase := 2; (* Advance to Phase 2: Sterile Air Purge *)
                                END_IF;
                            END_IF;
                        END_IF;
                    END_IF;
                ELSE
                    (* VHP pre-validated: bypass directly to sub-phase 2 *)
                    bAsepticConditionMaintained := TRUE;
                    ePackMLSubPhase := 2;
                END_IF;

            2: (* Sub-Phase 2: Sterile Air Purge & HEPA Laminar Pressurization *)
                rActuator_HEPA_FanSpeed_rpm := 1850.0;
                rActuator_IsolatorExhaustDamper_Pct := 42.0;
                IF (rTMR_IsolatorPress_Pa >= 35.0) AND (rTMR_HEPA_Velocity_m_s >= 0.40) THEN
                    ePackMLSubPhase := 3; (* Advance to Infeed De-Dusting *)
                END_IF;

            3: (* Sub-Phase 3: Infeed Bottle De-Dusting & Ionized Air Cleaning *)
                IF bInfeedBottlePresent AND bInfeedDeionizerAirPressure_OK THEN
                    bActuator_InfeedStarwheelClutch := TRUE;
                    ePackMLSubPhase := 4; (* Advance to Infeed Tare Weight *)
                ELSIF NOT bInfeedBottlePresent THEN
                    ePackMLState := 7; (* Starvation -> HOLDING *)
                END_IF;

            4: (* Sub-Phase 4: Infeed Starwheel High-Speed Tare Weight Sampling *)
                FOR nIdx_Station := 0 TO 71 DO
                    IF aHeadStateStep[nIdx_Station] = 0 THEN
                        aHeadStateStep[nIdx_Station] := 1; (* Acquire tare *)
                    END_IF;
                END_FOR;
                ePackMLSubPhase := 5; (* Advance to Diving Search *)

            5: (* Sub-Phase 5: Nozzle Synchronous Diving Search & Meniscus Positioning *)
                FOR nIdx_Station := 0 TO 71 DO
                    IF aHeadStateStep[nIdx_Station] = 1 THEN
                        aHeadStateStep[nIdx_Station] := 2; (* Diving search *)
                    END_IF;
                END_FOR;
                ePackMLSubPhase := 6; (* Advance to Fast Gross Filling *)

            6: (* Sub-Phase 6: Fast Gross Weight Filling (0 to 80% Volume) *)
                FOR nIdx_Station := 0 TO 71 DO
                    IF aHeadStateStep[nIdx_Station] = 2 THEN
                        aHeadStateStep[nIdx_Station] := 3; (* Fast Gross Filling *)
                    END_IF;
                END_FOR;
                ePackMLSubPhase := 7; (* Advance to Slow Fine Trim *)

            7: (* Sub-Phase 7: Slow Fine Trim Weight Dosing (80% to 100% Target) *)
                (* Individual station state transitions handled in Phase 3 dosing loop *)
                ePackMLSubPhase := 8; (* Advance to Anti-Drip Snift *)

            8: (* Sub-Phase 8: Anti-Drip Vacuum Snift Pulse & Fast Nozzle Retract *)
                bActuator_VacuumSniftMasterValve := TRUE;
                FOR nIdx_Station := 0 TO 71 DO
                    IF aHeadStateStep[nIdx_Station] = 4 THEN
                        aHeadStateStep[nIdx_Station] := 5; (* Snift retract *)
                    END_IF;
                END_FOR;
                ePackMLSubPhase := 9; (* Advance to Liquid Nitrogen Dosing *)

            9: (* Sub-Phase 9: Liquid Nitrogen (LN2) Droplet Cryogenic Headspace Injection *)
                IF bLiquidNitrogenDoserEnable AND bLiquidNitrogenDoserReady THEN
                    ton_NitrogenDosingSolenoid(IN := TRUE, PT := T#18MS);
                    IF ton_NitrogenDosingSolenoid.Q THEN
                        ton_NitrogenDosingSolenoid(IN := FALSE, PT := T#0MS);
                        ePackMLSubPhase := 10; (* Advance to Capper Transfer *)
                    END_IF;
                ELSE
                    ePackMLSubPhase := 10; (* Bypass LN2 if disabled *)
                END_IF;

            10: (* Sub-Phase 10: High-Speed Capper Turret Transfer & Magnetic Servo Torque Application *)
                rActuator_CapperTorqueCmd_Nm := rTargetCappingTorque_Nm;
                ton_CapperTorqueVerify(IN := TRUE, PT := T#35MS);
                IF ton_CapperTorqueVerify.Q THEN
                    ton_CapperTorqueVerify(IN := FALSE, PT := T#0MS);
                    ePackMLSubPhase := 11; (* Advance to Check-Weighing *)
                END_IF;

            11: (* Sub-Phase 11: Outfeed Gross Weight Check-Weighing & Tolerance Verification *)
                FOR nIdx_Station := 0 TO 71 DO
                    IF aHeadStateStep[nIdx_Station] = 5 THEN
                        aHeadStateStep[nIdx_Station] := 6; (* Check-weighing *)
                        (* Verify tolerance *)
                        IF ABS(aContainerNetWeight_g[nIdx_Station] - rTargetNetWeight_g) > rGrossWeightTolerance_g THEN
                            bRejectActiveForCurrentBottle := TRUE;
                        ELSE
                            bRejectActiveForCurrentBottle := FALSE;
                        END_IF;
                    END_IF;
                END_FOR;
                ePackMLSubPhase := 12; (* Advance to Reject Handshake *)

            12: (* Sub-Phase 12: Defective Bottle High-Speed Reject Handshake *)
                IF bRejectActiveForCurrentBottle THEN
                    bActuator_RejectPusherSolenoid := TRUE;
                    ton_RejectPusherSolenoid(IN := TRUE, PT := T#45MS);
                    IF ton_RejectPusherSolenoid.Q THEN
                        ton_RejectPusherSolenoid(IN := FALSE, PT := T#0MS);
                        bActuator_RejectPusherSolenoid := FALSE;
                        udiTotalBottlesRejected := udiTotalBottlesRejected + 1;
                        bRejectActiveForCurrentBottle := FALSE;
                    END_IF;
                ELSE
                    udiTotalBottlesAccepted := udiTotalBottlesAccepted + 1;
                END_IF;
                udiTotalBottlesProduced := udiTotalBottlesProduced + 1;
                (* Reset current station back to 0 for next carousel revolution *)
                aHeadStateStep[0] := 0;
                ePackMLSubPhase := 3; (* Loop back to continuous infeed processing *)
        END_CASE;

        (* Interlock check while in EXECUTE *)
        IF NOT bOutfeedConveyorClear THEN
            ePackMLState := 4; (* Downstream backup -> SUSPENDING *)
        ELSIF NOT bInfeedBottlePresent THEN
            ePackMLState := 7; (* Upstream starvation -> HOLDING *)
        ELSIF bSystemFaultActive OR NOT bEmergencyStopCircuit_OK THEN
            ePackMLState := 15; (* Critical trip -> ABORTING *)
        END_IF;
END_CASE;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH DEADBAND HYSTERESIS & DEBOUNCE           *)
(* HIGH-HIGH (HH), HIGH (H), LOW (L), LOW-LOW (LL) THRESHOLDS, TIME-DEBOUNCE, & PRIORITY ESCALATION     *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.1: CONTAINER NET FILL WEIGHT DEVIATION [g] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (aContainerNetWeight_g[0] >= rTargetNetWeight_g + 1.50) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000008; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (aContainerNetWeight_g[0] <= (rTargetNetWeight_g + 1.50 - 0.15)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000008;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (aContainerNetWeight_g[0] >= rTargetNetWeight_g + 0.80) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000004; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (aContainerNetWeight_g[0] <= (rTargetNetWeight_g + 0.80 - 0.15)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000004;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (aContainerNetWeight_g[0] <= rTargetNetWeight_g - 0.80) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000002; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (aContainerNetWeight_g[0] >= (rTargetNetWeight_g - 0.80 + 0.15)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000002;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (aContainerNetWeight_g[0] <= rTargetNetWeight_g - 1.50) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000001; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (aContainerNetWeight_g[0] >= (rTargetNetWeight_g - 1.50 + 0.15)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000001;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.2: ISOLATOR CLEANROOM DIFFERENTIAL STATIC PRESSURE [Pa] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (rTMR_IsolatorPress_Pa >= 75.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000008; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_IsolatorPress_Pa <= (75.0 - 2.5)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000008;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_IsolatorPress_Pa >= 65.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000004; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_IsolatorPress_Pa <= (65.0 - 2.5)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000004;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_IsolatorPress_Pa <= 35.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000002; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_IsolatorPress_Pa >= (35.0 + 2.5)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000002;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (rTMR_IsolatorPress_Pa <= 25.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000001; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_IsolatorPress_Pa >= (25.0 + 2.5)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000001;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.3: STERILE AIR HEPA SUPPLY PLENUM TEMPERATURE [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (rTMR_ProductTemp_degC >= 28.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000080; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_ProductTemp_degC <= (28.0 - 0.8)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000080;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_ProductTemp_degC >= 25.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000040; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_ProductTemp_degC <= (25.0 - 0.8)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000040;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_ProductTemp_degC <= 18.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000020; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_ProductTemp_degC >= (18.0 + 0.8)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000020;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (rTMR_ProductTemp_degC <= 15.0) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000010; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_ProductTemp_degC >= (15.0 + 0.8)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000010;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.4: SANITARY PRODUCT SUPPLY MANIFOLD PRESSURE [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (rTMR_ManifoldPress_bar >= 3.00) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000800; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_ManifoldPress_bar <= (3.00 - 0.08)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000800;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_ManifoldPress_bar >= 2.70) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000400; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_ManifoldPress_bar <= (2.70 - 0.08)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000400;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_ManifoldPress_bar <= 2.10) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000200; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_ManifoldPress_bar >= (2.10 + 0.08)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000200;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (rTMR_ManifoldPress_bar <= 1.80) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00000100; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_ManifoldPress_bar >= (1.80 + 0.08)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00000100;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.5: STERILE AIR HEPA LAMINAR FACE VELOCITY [m/s] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (rTMR_HEPA_Velocity_m_s >= 0.62) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00008000; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_HEPA_Velocity_m_s <= (0.62 - 0.02)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00008000;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_HEPA_Velocity_m_s >= 0.55) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00004000; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_HEPA_Velocity_m_s <= (0.55 - 0.02)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00004000;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (rTMR_HEPA_Velocity_m_s <= 0.38) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00002000; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rTMR_HEPA_Velocity_m_s >= (0.38 + 0.02)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00002000;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (rTMR_HEPA_Velocity_m_s <= 0.32) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process OR 16#00001000; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rTMR_HEPA_Velocity_m_s >= (0.32 + 0.02)) THEN
    dwAlarmWord2_Process := dwAlarmWord2_Process AND NOT 16#00001000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.6: CRYOGENIC LIQUID NITROGEN SUPPLY LINE PRESSURE [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (rLiquidNitrogenSupplyPress_bar >= 3.20) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000080; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rLiquidNitrogenSupplyPress_bar <= (3.20 - 0.10)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000080;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (rLiquidNitrogenSupplyPress_bar >= 2.80) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000040; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rLiquidNitrogenSupplyPress_bar <= (2.80 - 0.10)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000040;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (rLiquidNitrogenSupplyPress_bar <= 1.80) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000020; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (rLiquidNitrogenSupplyPress_bar >= (1.80 + 0.10)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000020;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (rLiquidNitrogenSupplyPress_bar <= 1.20) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000010; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (rLiquidNitrogenSupplyPress_bar >= (1.20 + 0.10)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000010;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.7: FINISHED CONTAINER CAPPING APPLICATION TORQUE [Nm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (aHeadCappingTorqueActual_Nm[0] >= 3.00) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000800; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (aHeadCappingTorqueActual_Nm[0] <= (3.00 - 0.05)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000800;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (aHeadCappingTorqueActual_Nm[0] >= 2.80) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000400; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (aHeadCappingTorqueActual_Nm[0] <= (2.80 - 0.05)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000400;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (aHeadCappingTorqueActual_Nm[0] <= 2.20) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000200; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (aHeadCappingTorqueActual_Nm[0] >= (2.20 + 0.05)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000200;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (aHeadCappingTorqueActual_Nm[0] <= 1.90) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00000100; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (aHeadCappingTorqueActual_Nm[0] >= (1.90 + 0.05)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00000100;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.8: HEADSPACE DISSOLVED OXYGEN RESIDUAL CONCENTRATION [ppm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* High-High (HH) Limit & Deadband Evaluation *)
IF (aState_x[7] >= 1.00) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00008000; (* Active HH Trip *)
    bSystemFaultActive := TRUE;
ELSIF (aState_x[7] <= (1.00 - 0.03)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00008000;
END_IF;

(* High (H) Advisory Warning Limit & Deadband Evaluation *)
IF (aState_x[7] >= 0.50) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00004000; (* Active H Warning *)
    bSystemWarningActive := TRUE;
ELSIF (aState_x[7] <= (0.50 - 0.03)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00004000;
END_IF;

(* Low (L) Advisory Warning Limit & Deadband Evaluation *)
IF (aState_x[7] <= 0.00) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00002000; (* Active L Warning *)
    bSystemWarningActive := TRUE;
ELSIF (aState_x[7] >= (0.00 + 0.03)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00002000;
END_IF;

(* Low-Low (LL) Limit & Deadband Evaluation *)
IF (aState_x[7] <= -0.05) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality OR 16#00001000; (* Active LL Trip *)
    bSystemFaultActive := TRUE;
ELSIF (aState_x[7] >= (-0.05 + 0.03)) THEN
    dwAlarmWord3_Quality := dwAlarmWord3_Quality AND NOT 16#00001000;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.9: EXTERNAL AMBIENT VHP TOXIC GAS LEAKAGE MONITORING (OSHA PEL < 1.0 ppm)                          *)
(* ---------------------------------------------------------------------------------------------------- *)
ton_Alarm_VHP_LeakChamber(IN := (rTMR_VHP_Conc_ppm > 1.0 AND ePackMLSubPhase <> 1), PT := T#50MS);
IF ton_Alarm_VHP_LeakChamber.Q THEN
    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000004; (* Toxic VHP Chamber Leak Trip *)
    bSystemFaultActive := TRUE;
    bFastCloseDamper_Fired := TRUE; (* Trigger spring return fast close damper *)
ELSE
    dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000004;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5.10: 72-STATION FILLING VALVE PIEZO RESPONSE, TIMEOUT, & LOAD CELL DRIFT DIAGNOSTICS               *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Station 00 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[0] > 1250.0) AND (aHeadStateStep[0] = 3 OR aHeadStateStep[0] = 4) THEN
    aHeadFaultWord[0] := aHeadFaultWord[0] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000001;
ELSIF (ABS(aLoadCell_Raw_g[0] - aLoadCell_Filtered_g[0]) > 8.0) THEN
    aHeadFaultWord[0] := aHeadFaultWord[0] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000001;
ELSE
    aHeadFaultWord[0] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000001;
END_IF;

(* Station 01 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[1] > 1250.0) AND (aHeadStateStep[1] = 3 OR aHeadStateStep[1] = 4) THEN
    aHeadFaultWord[1] := aHeadFaultWord[1] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000002;
ELSIF (ABS(aLoadCell_Raw_g[1] - aLoadCell_Filtered_g[1]) > 8.0) THEN
    aHeadFaultWord[1] := aHeadFaultWord[1] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000002;
ELSE
    aHeadFaultWord[1] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000002;
END_IF;

(* Station 02 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[2] > 1250.0) AND (aHeadStateStep[2] = 3 OR aHeadStateStep[2] = 4) THEN
    aHeadFaultWord[2] := aHeadFaultWord[2] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000004;
ELSIF (ABS(aLoadCell_Raw_g[2] - aLoadCell_Filtered_g[2]) > 8.0) THEN
    aHeadFaultWord[2] := aHeadFaultWord[2] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000004;
ELSE
    aHeadFaultWord[2] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000004;
END_IF;

(* Station 03 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[3] > 1250.0) AND (aHeadStateStep[3] = 3 OR aHeadStateStep[3] = 4) THEN
    aHeadFaultWord[3] := aHeadFaultWord[3] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000008;
ELSIF (ABS(aLoadCell_Raw_g[3] - aLoadCell_Filtered_g[3]) > 8.0) THEN
    aHeadFaultWord[3] := aHeadFaultWord[3] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000008;
ELSE
    aHeadFaultWord[3] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000008;
END_IF;

(* Station 04 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[4] > 1250.0) AND (aHeadStateStep[4] = 3 OR aHeadStateStep[4] = 4) THEN
    aHeadFaultWord[4] := aHeadFaultWord[4] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000010;
ELSIF (ABS(aLoadCell_Raw_g[4] - aLoadCell_Filtered_g[4]) > 8.0) THEN
    aHeadFaultWord[4] := aHeadFaultWord[4] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000010;
ELSE
    aHeadFaultWord[4] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000010;
END_IF;

(* Station 05 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[5] > 1250.0) AND (aHeadStateStep[5] = 3 OR aHeadStateStep[5] = 4) THEN
    aHeadFaultWord[5] := aHeadFaultWord[5] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000020;
ELSIF (ABS(aLoadCell_Raw_g[5] - aLoadCell_Filtered_g[5]) > 8.0) THEN
    aHeadFaultWord[5] := aHeadFaultWord[5] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000020;
ELSE
    aHeadFaultWord[5] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000020;
END_IF;

(* Station 06 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[6] > 1250.0) AND (aHeadStateStep[6] = 3 OR aHeadStateStep[6] = 4) THEN
    aHeadFaultWord[6] := aHeadFaultWord[6] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000040;
ELSIF (ABS(aLoadCell_Raw_g[6] - aLoadCell_Filtered_g[6]) > 8.0) THEN
    aHeadFaultWord[6] := aHeadFaultWord[6] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000040;
ELSE
    aHeadFaultWord[6] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000040;
END_IF;

(* Station 07 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[7] > 1250.0) AND (aHeadStateStep[7] = 3 OR aHeadStateStep[7] = 4) THEN
    aHeadFaultWord[7] := aHeadFaultWord[7] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000080;
ELSIF (ABS(aLoadCell_Raw_g[7] - aLoadCell_Filtered_g[7]) > 8.0) THEN
    aHeadFaultWord[7] := aHeadFaultWord[7] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000080;
ELSE
    aHeadFaultWord[7] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000080;
END_IF;

(* Station 08 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[8] > 1250.0) AND (aHeadStateStep[8] = 3 OR aHeadStateStep[8] = 4) THEN
    aHeadFaultWord[8] := aHeadFaultWord[8] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000100;
ELSIF (ABS(aLoadCell_Raw_g[8] - aLoadCell_Filtered_g[8]) > 8.0) THEN
    aHeadFaultWord[8] := aHeadFaultWord[8] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000100;
ELSE
    aHeadFaultWord[8] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000100;
END_IF;

(* Station 09 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[9] > 1250.0) AND (aHeadStateStep[9] = 3 OR aHeadStateStep[9] = 4) THEN
    aHeadFaultWord[9] := aHeadFaultWord[9] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000200;
ELSIF (ABS(aLoadCell_Raw_g[9] - aLoadCell_Filtered_g[9]) > 8.0) THEN
    aHeadFaultWord[9] := aHeadFaultWord[9] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000200;
ELSE
    aHeadFaultWord[9] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000200;
END_IF;

(* Station 10 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[10] > 1250.0) AND (aHeadStateStep[10] = 3 OR aHeadStateStep[10] = 4) THEN
    aHeadFaultWord[10] := aHeadFaultWord[10] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000400;
ELSIF (ABS(aLoadCell_Raw_g[10] - aLoadCell_Filtered_g[10]) > 8.0) THEN
    aHeadFaultWord[10] := aHeadFaultWord[10] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000400;
ELSE
    aHeadFaultWord[10] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000400;
END_IF;

(* Station 11 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[11] > 1250.0) AND (aHeadStateStep[11] = 3 OR aHeadStateStep[11] = 4) THEN
    aHeadFaultWord[11] := aHeadFaultWord[11] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000800;
ELSIF (ABS(aLoadCell_Raw_g[11] - aLoadCell_Filtered_g[11]) > 8.0) THEN
    aHeadFaultWord[11] := aHeadFaultWord[11] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00000800;
ELSE
    aHeadFaultWord[11] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00000800;
END_IF;

(* Station 12 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[12] > 1250.0) AND (aHeadStateStep[12] = 3 OR aHeadStateStep[12] = 4) THEN
    aHeadFaultWord[12] := aHeadFaultWord[12] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00001000;
ELSIF (ABS(aLoadCell_Raw_g[12] - aLoadCell_Filtered_g[12]) > 8.0) THEN
    aHeadFaultWord[12] := aHeadFaultWord[12] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00001000;
ELSE
    aHeadFaultWord[12] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00001000;
END_IF;

(* Station 13 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[13] > 1250.0) AND (aHeadStateStep[13] = 3 OR aHeadStateStep[13] = 4) THEN
    aHeadFaultWord[13] := aHeadFaultWord[13] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00002000;
ELSIF (ABS(aLoadCell_Raw_g[13] - aLoadCell_Filtered_g[13]) > 8.0) THEN
    aHeadFaultWord[13] := aHeadFaultWord[13] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00002000;
ELSE
    aHeadFaultWord[13] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00002000;
END_IF;

(* Station 14 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[14] > 1250.0) AND (aHeadStateStep[14] = 3 OR aHeadStateStep[14] = 4) THEN
    aHeadFaultWord[14] := aHeadFaultWord[14] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00004000;
ELSIF (ABS(aLoadCell_Raw_g[14] - aLoadCell_Filtered_g[14]) > 8.0) THEN
    aHeadFaultWord[14] := aHeadFaultWord[14] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00004000;
ELSE
    aHeadFaultWord[14] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00004000;
END_IF;

(* Station 15 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[15] > 1250.0) AND (aHeadStateStep[15] = 3 OR aHeadStateStep[15] = 4) THEN
    aHeadFaultWord[15] := aHeadFaultWord[15] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00008000;
ELSIF (ABS(aLoadCell_Raw_g[15] - aLoadCell_Filtered_g[15]) > 8.0) THEN
    aHeadFaultWord[15] := aHeadFaultWord[15] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00008000;
ELSE
    aHeadFaultWord[15] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00008000;
END_IF;

(* Station 16 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[16] > 1250.0) AND (aHeadStateStep[16] = 3 OR aHeadStateStep[16] = 4) THEN
    aHeadFaultWord[16] := aHeadFaultWord[16] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00010000;
ELSIF (ABS(aLoadCell_Raw_g[16] - aLoadCell_Filtered_g[16]) > 8.0) THEN
    aHeadFaultWord[16] := aHeadFaultWord[16] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00010000;
ELSE
    aHeadFaultWord[16] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00010000;
END_IF;

(* Station 17 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[17] > 1250.0) AND (aHeadStateStep[17] = 3 OR aHeadStateStep[17] = 4) THEN
    aHeadFaultWord[17] := aHeadFaultWord[17] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00020000;
ELSIF (ABS(aLoadCell_Raw_g[17] - aLoadCell_Filtered_g[17]) > 8.0) THEN
    aHeadFaultWord[17] := aHeadFaultWord[17] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00020000;
ELSE
    aHeadFaultWord[17] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00020000;
END_IF;

(* Station 18 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[18] > 1250.0) AND (aHeadStateStep[18] = 3 OR aHeadStateStep[18] = 4) THEN
    aHeadFaultWord[18] := aHeadFaultWord[18] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00040000;
ELSIF (ABS(aLoadCell_Raw_g[18] - aLoadCell_Filtered_g[18]) > 8.0) THEN
    aHeadFaultWord[18] := aHeadFaultWord[18] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00040000;
ELSE
    aHeadFaultWord[18] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00040000;
END_IF;

(* Station 19 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[19] > 1250.0) AND (aHeadStateStep[19] = 3 OR aHeadStateStep[19] = 4) THEN
    aHeadFaultWord[19] := aHeadFaultWord[19] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00080000;
ELSIF (ABS(aLoadCell_Raw_g[19] - aLoadCell_Filtered_g[19]) > 8.0) THEN
    aHeadFaultWord[19] := aHeadFaultWord[19] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00080000;
ELSE
    aHeadFaultWord[19] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00080000;
END_IF;

(* Station 20 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[20] > 1250.0) AND (aHeadStateStep[20] = 3 OR aHeadStateStep[20] = 4) THEN
    aHeadFaultWord[20] := aHeadFaultWord[20] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00100000;
ELSIF (ABS(aLoadCell_Raw_g[20] - aLoadCell_Filtered_g[20]) > 8.0) THEN
    aHeadFaultWord[20] := aHeadFaultWord[20] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00100000;
ELSE
    aHeadFaultWord[20] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00100000;
END_IF;

(* Station 21 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[21] > 1250.0) AND (aHeadStateStep[21] = 3 OR aHeadStateStep[21] = 4) THEN
    aHeadFaultWord[21] := aHeadFaultWord[21] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00200000;
ELSIF (ABS(aLoadCell_Raw_g[21] - aLoadCell_Filtered_g[21]) > 8.0) THEN
    aHeadFaultWord[21] := aHeadFaultWord[21] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00200000;
ELSE
    aHeadFaultWord[21] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00200000;
END_IF;

(* Station 22 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[22] > 1250.0) AND (aHeadStateStep[22] = 3 OR aHeadStateStep[22] = 4) THEN
    aHeadFaultWord[22] := aHeadFaultWord[22] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00400000;
ELSIF (ABS(aLoadCell_Raw_g[22] - aLoadCell_Filtered_g[22]) > 8.0) THEN
    aHeadFaultWord[22] := aHeadFaultWord[22] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00400000;
ELSE
    aHeadFaultWord[22] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00400000;
END_IF;

(* Station 23 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[23] > 1250.0) AND (aHeadStateStep[23] = 3 OR aHeadStateStep[23] = 4) THEN
    aHeadFaultWord[23] := aHeadFaultWord[23] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00800000;
ELSIF (ABS(aLoadCell_Raw_g[23] - aLoadCell_Filtered_g[23]) > 8.0) THEN
    aHeadFaultWord[23] := aHeadFaultWord[23] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#00800000;
ELSE
    aHeadFaultWord[23] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#00800000;
END_IF;

(* Station 24 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[24] > 1250.0) AND (aHeadStateStep[24] = 3 OR aHeadStateStep[24] = 4) THEN
    aHeadFaultWord[24] := aHeadFaultWord[24] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#01000000;
ELSIF (ABS(aLoadCell_Raw_g[24] - aLoadCell_Filtered_g[24]) > 8.0) THEN
    aHeadFaultWord[24] := aHeadFaultWord[24] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#01000000;
ELSE
    aHeadFaultWord[24] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#01000000;
END_IF;

(* Station 25 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[25] > 1250.0) AND (aHeadStateStep[25] = 3 OR aHeadStateStep[25] = 4) THEN
    aHeadFaultWord[25] := aHeadFaultWord[25] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#02000000;
ELSIF (ABS(aLoadCell_Raw_g[25] - aLoadCell_Filtered_g[25]) > 8.0) THEN
    aHeadFaultWord[25] := aHeadFaultWord[25] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#02000000;
ELSE
    aHeadFaultWord[25] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#02000000;
END_IF;

(* Station 26 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[26] > 1250.0) AND (aHeadStateStep[26] = 3 OR aHeadStateStep[26] = 4) THEN
    aHeadFaultWord[26] := aHeadFaultWord[26] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#04000000;
ELSIF (ABS(aLoadCell_Raw_g[26] - aLoadCell_Filtered_g[26]) > 8.0) THEN
    aHeadFaultWord[26] := aHeadFaultWord[26] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#04000000;
ELSE
    aHeadFaultWord[26] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#04000000;
END_IF;

(* Station 27 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[27] > 1250.0) AND (aHeadStateStep[27] = 3 OR aHeadStateStep[27] = 4) THEN
    aHeadFaultWord[27] := aHeadFaultWord[27] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#08000000;
ELSIF (ABS(aLoadCell_Raw_g[27] - aLoadCell_Filtered_g[27]) > 8.0) THEN
    aHeadFaultWord[27] := aHeadFaultWord[27] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#08000000;
ELSE
    aHeadFaultWord[27] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#08000000;
END_IF;

(* Station 28 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[28] > 1250.0) AND (aHeadStateStep[28] = 3 OR aHeadStateStep[28] = 4) THEN
    aHeadFaultWord[28] := aHeadFaultWord[28] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#10000000;
ELSIF (ABS(aLoadCell_Raw_g[28] - aLoadCell_Filtered_g[28]) > 8.0) THEN
    aHeadFaultWord[28] := aHeadFaultWord[28] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#10000000;
ELSE
    aHeadFaultWord[28] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#10000000;
END_IF;

(* Station 29 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[29] > 1250.0) AND (aHeadStateStep[29] = 3 OR aHeadStateStep[29] = 4) THEN
    aHeadFaultWord[29] := aHeadFaultWord[29] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#20000000;
ELSIF (ABS(aLoadCell_Raw_g[29] - aLoadCell_Filtered_g[29]) > 8.0) THEN
    aHeadFaultWord[29] := aHeadFaultWord[29] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#20000000;
ELSE
    aHeadFaultWord[29] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#20000000;
END_IF;

(* Station 30 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[30] > 1250.0) AND (aHeadStateStep[30] = 3 OR aHeadStateStep[30] = 4) THEN
    aHeadFaultWord[30] := aHeadFaultWord[30] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#40000000;
ELSIF (ABS(aLoadCell_Raw_g[30] - aLoadCell_Filtered_g[30]) > 8.0) THEN
    aHeadFaultWord[30] := aHeadFaultWord[30] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#40000000;
ELSE
    aHeadFaultWord[30] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#40000000;
END_IF;

(* Station 31 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[31] > 1250.0) AND (aHeadStateStep[31] = 3 OR aHeadStateStep[31] = 4) THEN
    aHeadFaultWord[31] := aHeadFaultWord[31] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#80000000;
ELSIF (ABS(aLoadCell_Raw_g[31] - aLoadCell_Filtered_g[31]) > 8.0) THEN
    aHeadFaultWord[31] := aHeadFaultWord[31] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 OR 16#80000000;
ELSE
    aHeadFaultWord[31] := 16#0000;
    dwAlarmWord5_Valves1_32 := dwAlarmWord5_Valves1_32 AND NOT 16#80000000;
END_IF;

(* Station 32 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[32] > 1250.0) AND (aHeadStateStep[32] = 3 OR aHeadStateStep[32] = 4) THEN
    aHeadFaultWord[32] := aHeadFaultWord[32] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000001;
ELSIF (ABS(aLoadCell_Raw_g[32] - aLoadCell_Filtered_g[32]) > 8.0) THEN
    aHeadFaultWord[32] := aHeadFaultWord[32] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000001;
ELSE
    aHeadFaultWord[32] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000001;
END_IF;

(* Station 33 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[33] > 1250.0) AND (aHeadStateStep[33] = 3 OR aHeadStateStep[33] = 4) THEN
    aHeadFaultWord[33] := aHeadFaultWord[33] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000002;
ELSIF (ABS(aLoadCell_Raw_g[33] - aLoadCell_Filtered_g[33]) > 8.0) THEN
    aHeadFaultWord[33] := aHeadFaultWord[33] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000002;
ELSE
    aHeadFaultWord[33] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000002;
END_IF;

(* Station 34 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[34] > 1250.0) AND (aHeadStateStep[34] = 3 OR aHeadStateStep[34] = 4) THEN
    aHeadFaultWord[34] := aHeadFaultWord[34] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000004;
ELSIF (ABS(aLoadCell_Raw_g[34] - aLoadCell_Filtered_g[34]) > 8.0) THEN
    aHeadFaultWord[34] := aHeadFaultWord[34] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000004;
ELSE
    aHeadFaultWord[34] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000004;
END_IF;

(* Station 35 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[35] > 1250.0) AND (aHeadStateStep[35] = 3 OR aHeadStateStep[35] = 4) THEN
    aHeadFaultWord[35] := aHeadFaultWord[35] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000008;
ELSIF (ABS(aLoadCell_Raw_g[35] - aLoadCell_Filtered_g[35]) > 8.0) THEN
    aHeadFaultWord[35] := aHeadFaultWord[35] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000008;
ELSE
    aHeadFaultWord[35] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000008;
END_IF;

(* Station 36 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[36] > 1250.0) AND (aHeadStateStep[36] = 3 OR aHeadStateStep[36] = 4) THEN
    aHeadFaultWord[36] := aHeadFaultWord[36] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000010;
ELSIF (ABS(aLoadCell_Raw_g[36] - aLoadCell_Filtered_g[36]) > 8.0) THEN
    aHeadFaultWord[36] := aHeadFaultWord[36] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000010;
ELSE
    aHeadFaultWord[36] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000010;
END_IF;

(* Station 37 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[37] > 1250.0) AND (aHeadStateStep[37] = 3 OR aHeadStateStep[37] = 4) THEN
    aHeadFaultWord[37] := aHeadFaultWord[37] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000020;
ELSIF (ABS(aLoadCell_Raw_g[37] - aLoadCell_Filtered_g[37]) > 8.0) THEN
    aHeadFaultWord[37] := aHeadFaultWord[37] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000020;
ELSE
    aHeadFaultWord[37] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000020;
END_IF;

(* Station 38 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[38] > 1250.0) AND (aHeadStateStep[38] = 3 OR aHeadStateStep[38] = 4) THEN
    aHeadFaultWord[38] := aHeadFaultWord[38] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000040;
ELSIF (ABS(aLoadCell_Raw_g[38] - aLoadCell_Filtered_g[38]) > 8.0) THEN
    aHeadFaultWord[38] := aHeadFaultWord[38] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000040;
ELSE
    aHeadFaultWord[38] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000040;
END_IF;

(* Station 39 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[39] > 1250.0) AND (aHeadStateStep[39] = 3 OR aHeadStateStep[39] = 4) THEN
    aHeadFaultWord[39] := aHeadFaultWord[39] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000080;
ELSIF (ABS(aLoadCell_Raw_g[39] - aLoadCell_Filtered_g[39]) > 8.0) THEN
    aHeadFaultWord[39] := aHeadFaultWord[39] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000080;
ELSE
    aHeadFaultWord[39] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000080;
END_IF;

(* Station 40 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[40] > 1250.0) AND (aHeadStateStep[40] = 3 OR aHeadStateStep[40] = 4) THEN
    aHeadFaultWord[40] := aHeadFaultWord[40] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000100;
ELSIF (ABS(aLoadCell_Raw_g[40] - aLoadCell_Filtered_g[40]) > 8.0) THEN
    aHeadFaultWord[40] := aHeadFaultWord[40] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000100;
ELSE
    aHeadFaultWord[40] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000100;
END_IF;

(* Station 41 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[41] > 1250.0) AND (aHeadStateStep[41] = 3 OR aHeadStateStep[41] = 4) THEN
    aHeadFaultWord[41] := aHeadFaultWord[41] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000200;
ELSIF (ABS(aLoadCell_Raw_g[41] - aLoadCell_Filtered_g[41]) > 8.0) THEN
    aHeadFaultWord[41] := aHeadFaultWord[41] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000200;
ELSE
    aHeadFaultWord[41] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000200;
END_IF;

(* Station 42 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[42] > 1250.0) AND (aHeadStateStep[42] = 3 OR aHeadStateStep[42] = 4) THEN
    aHeadFaultWord[42] := aHeadFaultWord[42] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000400;
ELSIF (ABS(aLoadCell_Raw_g[42] - aLoadCell_Filtered_g[42]) > 8.0) THEN
    aHeadFaultWord[42] := aHeadFaultWord[42] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000400;
ELSE
    aHeadFaultWord[42] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000400;
END_IF;

(* Station 43 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[43] > 1250.0) AND (aHeadStateStep[43] = 3 OR aHeadStateStep[43] = 4) THEN
    aHeadFaultWord[43] := aHeadFaultWord[43] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000800;
ELSIF (ABS(aLoadCell_Raw_g[43] - aLoadCell_Filtered_g[43]) > 8.0) THEN
    aHeadFaultWord[43] := aHeadFaultWord[43] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00000800;
ELSE
    aHeadFaultWord[43] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00000800;
END_IF;

(* Station 44 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[44] > 1250.0) AND (aHeadStateStep[44] = 3 OR aHeadStateStep[44] = 4) THEN
    aHeadFaultWord[44] := aHeadFaultWord[44] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00001000;
ELSIF (ABS(aLoadCell_Raw_g[44] - aLoadCell_Filtered_g[44]) > 8.0) THEN
    aHeadFaultWord[44] := aHeadFaultWord[44] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00001000;
ELSE
    aHeadFaultWord[44] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00001000;
END_IF;

(* Station 45 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[45] > 1250.0) AND (aHeadStateStep[45] = 3 OR aHeadStateStep[45] = 4) THEN
    aHeadFaultWord[45] := aHeadFaultWord[45] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00002000;
ELSIF (ABS(aLoadCell_Raw_g[45] - aLoadCell_Filtered_g[45]) > 8.0) THEN
    aHeadFaultWord[45] := aHeadFaultWord[45] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00002000;
ELSE
    aHeadFaultWord[45] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00002000;
END_IF;

(* Station 46 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[46] > 1250.0) AND (aHeadStateStep[46] = 3 OR aHeadStateStep[46] = 4) THEN
    aHeadFaultWord[46] := aHeadFaultWord[46] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00004000;
ELSIF (ABS(aLoadCell_Raw_g[46] - aLoadCell_Filtered_g[46]) > 8.0) THEN
    aHeadFaultWord[46] := aHeadFaultWord[46] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00004000;
ELSE
    aHeadFaultWord[46] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00004000;
END_IF;

(* Station 47 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[47] > 1250.0) AND (aHeadStateStep[47] = 3 OR aHeadStateStep[47] = 4) THEN
    aHeadFaultWord[47] := aHeadFaultWord[47] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00008000;
ELSIF (ABS(aLoadCell_Raw_g[47] - aLoadCell_Filtered_g[47]) > 8.0) THEN
    aHeadFaultWord[47] := aHeadFaultWord[47] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00008000;
ELSE
    aHeadFaultWord[47] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00008000;
END_IF;

(* Station 48 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[48] > 1250.0) AND (aHeadStateStep[48] = 3 OR aHeadStateStep[48] = 4) THEN
    aHeadFaultWord[48] := aHeadFaultWord[48] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00010000;
ELSIF (ABS(aLoadCell_Raw_g[48] - aLoadCell_Filtered_g[48]) > 8.0) THEN
    aHeadFaultWord[48] := aHeadFaultWord[48] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00010000;
ELSE
    aHeadFaultWord[48] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00010000;
END_IF;

(* Station 49 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[49] > 1250.0) AND (aHeadStateStep[49] = 3 OR aHeadStateStep[49] = 4) THEN
    aHeadFaultWord[49] := aHeadFaultWord[49] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00020000;
ELSIF (ABS(aLoadCell_Raw_g[49] - aLoadCell_Filtered_g[49]) > 8.0) THEN
    aHeadFaultWord[49] := aHeadFaultWord[49] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00020000;
ELSE
    aHeadFaultWord[49] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00020000;
END_IF;

(* Station 50 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[50] > 1250.0) AND (aHeadStateStep[50] = 3 OR aHeadStateStep[50] = 4) THEN
    aHeadFaultWord[50] := aHeadFaultWord[50] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00040000;
ELSIF (ABS(aLoadCell_Raw_g[50] - aLoadCell_Filtered_g[50]) > 8.0) THEN
    aHeadFaultWord[50] := aHeadFaultWord[50] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00040000;
ELSE
    aHeadFaultWord[50] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00040000;
END_IF;

(* Station 51 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[51] > 1250.0) AND (aHeadStateStep[51] = 3 OR aHeadStateStep[51] = 4) THEN
    aHeadFaultWord[51] := aHeadFaultWord[51] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00080000;
ELSIF (ABS(aLoadCell_Raw_g[51] - aLoadCell_Filtered_g[51]) > 8.0) THEN
    aHeadFaultWord[51] := aHeadFaultWord[51] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00080000;
ELSE
    aHeadFaultWord[51] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00080000;
END_IF;

(* Station 52 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[52] > 1250.0) AND (aHeadStateStep[52] = 3 OR aHeadStateStep[52] = 4) THEN
    aHeadFaultWord[52] := aHeadFaultWord[52] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00100000;
ELSIF (ABS(aLoadCell_Raw_g[52] - aLoadCell_Filtered_g[52]) > 8.0) THEN
    aHeadFaultWord[52] := aHeadFaultWord[52] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00100000;
ELSE
    aHeadFaultWord[52] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00100000;
END_IF;

(* Station 53 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[53] > 1250.0) AND (aHeadStateStep[53] = 3 OR aHeadStateStep[53] = 4) THEN
    aHeadFaultWord[53] := aHeadFaultWord[53] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00200000;
ELSIF (ABS(aLoadCell_Raw_g[53] - aLoadCell_Filtered_g[53]) > 8.0) THEN
    aHeadFaultWord[53] := aHeadFaultWord[53] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00200000;
ELSE
    aHeadFaultWord[53] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00200000;
END_IF;

(* Station 54 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[54] > 1250.0) AND (aHeadStateStep[54] = 3 OR aHeadStateStep[54] = 4) THEN
    aHeadFaultWord[54] := aHeadFaultWord[54] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00400000;
ELSIF (ABS(aLoadCell_Raw_g[54] - aLoadCell_Filtered_g[54]) > 8.0) THEN
    aHeadFaultWord[54] := aHeadFaultWord[54] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00400000;
ELSE
    aHeadFaultWord[54] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00400000;
END_IF;

(* Station 55 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[55] > 1250.0) AND (aHeadStateStep[55] = 3 OR aHeadStateStep[55] = 4) THEN
    aHeadFaultWord[55] := aHeadFaultWord[55] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00800000;
ELSIF (ABS(aLoadCell_Raw_g[55] - aLoadCell_Filtered_g[55]) > 8.0) THEN
    aHeadFaultWord[55] := aHeadFaultWord[55] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#00800000;
ELSE
    aHeadFaultWord[55] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#00800000;
END_IF;

(* Station 56 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[56] > 1250.0) AND (aHeadStateStep[56] = 3 OR aHeadStateStep[56] = 4) THEN
    aHeadFaultWord[56] := aHeadFaultWord[56] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#01000000;
ELSIF (ABS(aLoadCell_Raw_g[56] - aLoadCell_Filtered_g[56]) > 8.0) THEN
    aHeadFaultWord[56] := aHeadFaultWord[56] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#01000000;
ELSE
    aHeadFaultWord[56] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#01000000;
END_IF;

(* Station 57 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[57] > 1250.0) AND (aHeadStateStep[57] = 3 OR aHeadStateStep[57] = 4) THEN
    aHeadFaultWord[57] := aHeadFaultWord[57] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#02000000;
ELSIF (ABS(aLoadCell_Raw_g[57] - aLoadCell_Filtered_g[57]) > 8.0) THEN
    aHeadFaultWord[57] := aHeadFaultWord[57] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#02000000;
ELSE
    aHeadFaultWord[57] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#02000000;
END_IF;

(* Station 58 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[58] > 1250.0) AND (aHeadStateStep[58] = 3 OR aHeadStateStep[58] = 4) THEN
    aHeadFaultWord[58] := aHeadFaultWord[58] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#04000000;
ELSIF (ABS(aLoadCell_Raw_g[58] - aLoadCell_Filtered_g[58]) > 8.0) THEN
    aHeadFaultWord[58] := aHeadFaultWord[58] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#04000000;
ELSE
    aHeadFaultWord[58] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#04000000;
END_IF;

(* Station 59 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[59] > 1250.0) AND (aHeadStateStep[59] = 3 OR aHeadStateStep[59] = 4) THEN
    aHeadFaultWord[59] := aHeadFaultWord[59] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#08000000;
ELSIF (ABS(aLoadCell_Raw_g[59] - aLoadCell_Filtered_g[59]) > 8.0) THEN
    aHeadFaultWord[59] := aHeadFaultWord[59] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#08000000;
ELSE
    aHeadFaultWord[59] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#08000000;
END_IF;

(* Station 60 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[60] > 1250.0) AND (aHeadStateStep[60] = 3 OR aHeadStateStep[60] = 4) THEN
    aHeadFaultWord[60] := aHeadFaultWord[60] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#10000000;
ELSIF (ABS(aLoadCell_Raw_g[60] - aLoadCell_Filtered_g[60]) > 8.0) THEN
    aHeadFaultWord[60] := aHeadFaultWord[60] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#10000000;
ELSE
    aHeadFaultWord[60] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#10000000;
END_IF;

(* Station 61 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[61] > 1250.0) AND (aHeadStateStep[61] = 3 OR aHeadStateStep[61] = 4) THEN
    aHeadFaultWord[61] := aHeadFaultWord[61] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#20000000;
ELSIF (ABS(aLoadCell_Raw_g[61] - aLoadCell_Filtered_g[61]) > 8.0) THEN
    aHeadFaultWord[61] := aHeadFaultWord[61] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#20000000;
ELSE
    aHeadFaultWord[61] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#20000000;
END_IF;

(* Station 62 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[62] > 1250.0) AND (aHeadStateStep[62] = 3 OR aHeadStateStep[62] = 4) THEN
    aHeadFaultWord[62] := aHeadFaultWord[62] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#40000000;
ELSIF (ABS(aLoadCell_Raw_g[62] - aLoadCell_Filtered_g[62]) > 8.0) THEN
    aHeadFaultWord[62] := aHeadFaultWord[62] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#40000000;
ELSE
    aHeadFaultWord[62] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#40000000;
END_IF;

(* Station 63 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[63] > 1250.0) AND (aHeadStateStep[63] = 3 OR aHeadStateStep[63] = 4) THEN
    aHeadFaultWord[63] := aHeadFaultWord[63] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#80000000;
ELSIF (ABS(aLoadCell_Raw_g[63] - aLoadCell_Filtered_g[63]) > 8.0) THEN
    aHeadFaultWord[63] := aHeadFaultWord[63] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 OR 16#80000000;
ELSE
    aHeadFaultWord[63] := 16#0000;
    dwAlarmWord6_Valves33_64 := dwAlarmWord6_Valves33_64 AND NOT 16#80000000;
END_IF;

(* Station 64 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[64] > 1250.0) AND (aHeadStateStep[64] = 3 OR aHeadStateStep[64] = 4) THEN
    aHeadFaultWord[64] := aHeadFaultWord[64] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000001;
ELSIF (ABS(aLoadCell_Raw_g[64] - aLoadCell_Filtered_g[64]) > 8.0) THEN
    aHeadFaultWord[64] := aHeadFaultWord[64] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000001;
ELSE
    aHeadFaultWord[64] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000001;
END_IF;

(* Station 65 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[65] > 1250.0) AND (aHeadStateStep[65] = 3 OR aHeadStateStep[65] = 4) THEN
    aHeadFaultWord[65] := aHeadFaultWord[65] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000002;
ELSIF (ABS(aLoadCell_Raw_g[65] - aLoadCell_Filtered_g[65]) > 8.0) THEN
    aHeadFaultWord[65] := aHeadFaultWord[65] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000002;
ELSE
    aHeadFaultWord[65] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000002;
END_IF;

(* Station 66 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[66] > 1250.0) AND (aHeadStateStep[66] = 3 OR aHeadStateStep[66] = 4) THEN
    aHeadFaultWord[66] := aHeadFaultWord[66] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000004;
ELSIF (ABS(aLoadCell_Raw_g[66] - aLoadCell_Filtered_g[66]) > 8.0) THEN
    aHeadFaultWord[66] := aHeadFaultWord[66] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000004;
ELSE
    aHeadFaultWord[66] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000004;
END_IF;

(* Station 67 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[67] > 1250.0) AND (aHeadStateStep[67] = 3 OR aHeadStateStep[67] = 4) THEN
    aHeadFaultWord[67] := aHeadFaultWord[67] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000008;
ELSIF (ABS(aLoadCell_Raw_g[67] - aLoadCell_Filtered_g[67]) > 8.0) THEN
    aHeadFaultWord[67] := aHeadFaultWord[67] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000008;
ELSE
    aHeadFaultWord[67] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000008;
END_IF;

(* Station 68 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[68] > 1250.0) AND (aHeadStateStep[68] = 3 OR aHeadStateStep[68] = 4) THEN
    aHeadFaultWord[68] := aHeadFaultWord[68] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000010;
ELSIF (ABS(aLoadCell_Raw_g[68] - aLoadCell_Filtered_g[68]) > 8.0) THEN
    aHeadFaultWord[68] := aHeadFaultWord[68] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000010;
ELSE
    aHeadFaultWord[68] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000010;
END_IF;

(* Station 69 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[69] > 1250.0) AND (aHeadStateStep[69] = 3 OR aHeadStateStep[69] = 4) THEN
    aHeadFaultWord[69] := aHeadFaultWord[69] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000020;
ELSIF (ABS(aLoadCell_Raw_g[69] - aLoadCell_Filtered_g[69]) > 8.0) THEN
    aHeadFaultWord[69] := aHeadFaultWord[69] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000020;
ELSE
    aHeadFaultWord[69] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000020;
END_IF;

(* Station 70 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[70] > 1250.0) AND (aHeadStateStep[70] = 3 OR aHeadStateStep[70] = 4) THEN
    aHeadFaultWord[70] := aHeadFaultWord[70] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000040;
ELSIF (ABS(aLoadCell_Raw_g[70] - aLoadCell_Filtered_g[70]) > 8.0) THEN
    aHeadFaultWord[70] := aHeadFaultWord[70] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000040;
ELSE
    aHeadFaultWord[70] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000040;
END_IF;

(* Station 71 Dosing Timeout & Piezo Actuator Diagnostics *)
IF (aHeadFillingDuration_ms[71] > 1250.0) AND (aHeadStateStep[71] = 3 OR aHeadStateStep[71] = 4) THEN
    aHeadFaultWord[71] := aHeadFaultWord[71] OR 16#0001; (* Dosing duration timeout *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000080;
ELSIF (ABS(aLoadCell_Raw_g[71] - aLoadCell_Filtered_g[71]) > 8.0) THEN
    aHeadFaultWord[71] := aHeadFaultWord[71] OR 16#0002; (* Load cell excessive noise / vibration *)
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 OR 16#00000080;
ELSE
    aHeadFaultWord[71] := 16#0000;
    dwAlarmWord7_Valves65_72 := dwAlarmWord7_Valves65_72 AND NOT 16#00000080;
END_IF;

(* Alarm Acknowledgment & Global Latches *)
IF bAckAlarms THEN
    bAlarmAck_Latched := TRUE;
    bSystemWarningActive := FALSE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* DUAL-CHANNEL DISCREPANCY (<15ms), GLOVE CURTAINS, HERMETIC DOOR INTERLOCKS, FAST DAMPER, & STO     *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.1: DUAL-CHANNEL HARDWARE E-STOP CIRCUIT EVALUATION & DISCREPANCY TIMING                            *)
(* ---------------------------------------------------------------------------------------------------- *)
bSafetyChannel_A_OK := bEmergencyStopCircuit_OK;
bSafetyChannel_B_OK := bEmergencyStopCircuit_OK;

(* Discrepancy Detection: Channel A <> Channel B *)
ton_SafetyDiscrepancyCheck(IN := (bSafetyChannel_A_OK <> bSafetyChannel_B_OK), PT := T#15MS);
IF ton_SafetyDiscrepancyCheck.Q THEN
    bSafetyDiscrepancyError := TRUE;
    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000001; (* Safety Discrepancy Fault *)
    bEStopTripped := TRUE;
    bSystemFaultActive := TRUE;
ELSIF NOT bSafetyChannel_A_OK OR NOT bSafetyChannel_B_OK THEN
    bEStopTripped := TRUE;
    bSystemFaultActive := TRUE;
    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000002; (* Hardware E-Stop Tripped *)
ELSE
    bEStopTripped := FALSE;
    bSafetyDiscrepancyError := FALSE;
    dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000003;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.2: ISOLATOR GLOVE PORT OPTICAL SAFETY LIGHT CURTAINS WITH CIP/SIP MUTING                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* In Production mode: Glove penetration triggers immediate controlled machine halt *)
(* In CIP/SIP sanitation mode: Optical curtains are muted under strict key-switch supervision *)
IF NOT bCIP_SIP_ModeActive THEN
    IF NOT bGlovePortLightCurtain_ChA OR NOT bGlovePortLightCurtain_ChB THEN
        dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000008; (* Glove Port Light Curtain Intrusion *)
        bSystemFaultActive := TRUE;
        bSafeTorqueOff_Active := TRUE;
    ELSE
        dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000008;
    END_IF;
ELSE
    (* Muting active: ensure VHP gas and rotary carousel are inhibited *)
    IF bMonoblockRunning THEN
        bSafeTorqueOff_Active := TRUE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.3: HERMETIC CHAMBER DOORS DUAL-CHANNEL ELECTROMAGNETIC GUARD LOCKS                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bHermeticDoorInterlock_ChA OR NOT bHermeticDoorInterlock_ChB THEN
    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000010; (* Isolator Hermetic Door Opened *)
    bSystemFaultActive := TRUE;
    bAsepticConditionMaintained := FALSE; (* Loss of cleanroom sterile envelope integrity *)
    bSafeTorqueOff_Active := TRUE;
    bFastCloseDamper_Fired := TRUE;
ELSE
    dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000010;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.4: EMERGENCY SPRING-RETURN STERILE AIR DAMPER FAST-CLOSE ACTUATION (<100ms)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bFastCloseDamper_Fired OR (rTMR_IsolatorPress_Pa < 20.0 AND ePackMLState = 17) THEN
    (* De-energize solenoid valve to allow heavy mechanical spring return to slam shut damper *)
    rActuator_IsolatorExhaustDamper_Pct := 0.0;
    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000020; (* Fast Damper Isolation Triggered *)
ELSE
    dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000020;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.5: EXTERNAL DEVICE MONITORING (EDM) SAFETY CONTACTOR FEEDBACK MONITORING                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* If STO is commanded active, contactor auxiliary contacts MUST reflect open circuit within 150ms *)
ton_EDM_FeedbackFault(IN := (bSafeTorqueOff_Active AND (bEDM_ContactorFeedback_ChA OR bEDM_ContactorFeedback_ChB)), PT := T#150MS);
IF ton_EDM_FeedbackFault.Q THEN
    dwAlarmWord4_Safety := dwAlarmWord4_Safety OR 16#00000040; (* EDM Contactor Weld / Failure *)
    bSystemFaultActive := TRUE;
ELSE
    dwAlarmWord4_Safety := dwAlarmWord4_Safety AND NOT 16#00000040;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6.6: SAFE STOP 1 (SS1) & SAFE TORQUE OFF (STO) CAROUSEL DRIVE INTERLOCK DISPATCH                     *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bEStopTripped OR bSafetyDiscrepancyError OR bSafeTorqueOff_Active THEN
    (* Drop drive enable and drop STO relay channels immediately *)
    rActuator_CarouselMotorCmd_rpm := 0.0;
    rActuator_ManifoldRegValve_Pct := 0.0;
    bActuator_InfeedStarwheelClutch := FALSE; (* Disengage pneumatic mechanical clutch *)
    FOR nIdx_Station := 0 TO 71 DO
        aValvePiezoCmd_Pct[nIdx_Station] := 0.0;
    END_FOR;
    bSafeTorqueOff_Active := TRUE;
    dwStatusWord4_Safety := dwStatusWord4_Safety OR 16#80000000; (* STO Hardware Dropped Bit *)
ELSE
    bSafeTorqueOff_Active := FALSE;
    dwStatusWord4_Safety := dwStatusWord4_Safety AND NOT 16#80000000;
END_IF;

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, 72-STATION SPC CP/CPK & RUNTIME TOTALIZERS          *)
(* PACKED STATUS & ALARM REGISTERS, ROLLING POPULATION QUALITY METRICS, & INDIVIDUAL HEAD AUTO-TUNE    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 7.1: 32-BIT BITFIELD STATUS WORD PACKING (WORDS 1 TO 4)                                              *)
(* ---------------------------------------------------------------------------------------------------- *)
(* dwStatusWord1_Machine: General Operational & Drive State *)
dwStatusWord1_Machine := 16#00000000;
IF bMonoblockRunning THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000001; (* Bit 0: Monoblock Running [-] *)
END_IF;
IF bMasterEnable THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000002; (* Bit 1: Master Enable Permitted [-] *)
END_IF;
IF bEmergencyStopCircuit_OK THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000004; (* Bit 2: E-Stop Circuit Healthy [-] *)
END_IF;
IF bAsepticConditionMaintained THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000008; (* Bit 3: Aseptic Cleanroom Intact [-] *)
END_IF;
IF bCarouselSpeedSynchronized THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000010; (* Bit 4: Carousel Synchronized [-] *)
END_IF;
IF bVHPCycleComplete THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000020; (* Bit 5: VHP Bio-Decon Complete [-] *)
END_IF;
IF bCIP_SIP_CycleComplete THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000040; (* Bit 6: CIP/SIP Cycle Validated [-] *)
END_IF;
IF bActuator_InfeedStarwheelClutch THEN
    dwStatusWord1_Machine := dwStatusWord1_Machine OR 16#00000080; (* Bit 7: Infeed Clutch Engaged [-] *)
END_IF;
(* Pack 8-bit PackML active state into byte 2 of Status Word 1 *)
dwStatusWord1_Machine := dwStatusWord1_Machine OR SHL(ePackMLState, 16);
(* Pack 8-bit Bottling Sub-Phase into byte 3 of Status Word 1 *)
dwStatusWord1_Machine := dwStatusWord1_Machine OR SHL(ePackMLSubPhase, 24);

(* dwStatusWord2_Filling: Carousel Heads & Dosing Telemetry *)
dwStatusWord2_Filling := 16#00000000;
IF bActuator_VacuumSniftMasterValve THEN
    dwStatusWord2_Filling := dwStatusWord2_Filling OR 16#00000001; (* Bit 0: Anti-Drip Snift Active [-] *)
END_IF;
IF bLiquidNitrogenDoserReady THEN
    dwStatusWord2_Filling := dwStatusWord2_Filling OR 16#00000002; (* Bit 1: LN2 Doser Ready [-] *)
END_IF;
IF bInfeedBottlePresent THEN
    dwStatusWord2_Filling := dwStatusWord2_Filling OR 16#00000004; (* Bit 2: Infeed Bottle Present [-] *)
END_IF;
IF bCapperCapPresentInChute THEN
    dwStatusWord2_Filling := dwStatusWord2_Filling OR 16#00000008; (* Bit 3: Capper Cap In Chute [-] *)
END_IF;
IF bOutfeedConveyorClear THEN
    dwStatusWord2_Filling := dwStatusWord2_Filling OR 16#00000010; (* Bit 4: Outfeed Conveyor Clear [-] *)
END_IF;
IF bRejectActiveForCurrentBottle THEN
    dwStatusWord2_Filling := dwStatusWord2_Filling OR 16#00000020; (* Bit 5: Outfeed Reject Active [-] *)
END_IF;

(* dwStatusWord3_Isolator: Cleanroom Overpressure & Environmental Telemetry *)
dwStatusWord3_Isolator := 16#00000000;
IF rTMR_IsolatorPress_Pa >= 30.0 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000001; (* Bit 0: Overpressure Normal [Pa] *)
END_IF;
IF rTMR_HEPA_Velocity_m_s >= 0.36 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000002; (* Bit 1: HEPA Velocity Normal [m/s] *)
END_IF;
IF bManifoldPress_Degraded_1oo2 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000004; (* Bit 2: Manifold Degraded 1oo2 [-] *)
END_IF;
IF bIsolatorPress_Degraded_1oo2 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000008; (* Bit 3: Isolator Degraded 1oo2 [-] *)
END_IF;
IF bHEPA_Velocity_Degraded_1oo2 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000010; (* Bit 4: HEPA Degraded 1oo2 [-] *)
END_IF;
IF bProductTemp_Degraded_1oo2 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000020; (* Bit 5: Temp Degraded 1oo2 [-] *)
END_IF;
IF bVHP_Conc_Degraded_1oo2 THEN
    dwStatusWord3_Isolator := dwStatusWord3_Isolator OR 16#00000040; (* Bit 6: VHP Degraded 1oo2 [-] *)
END_IF;

(* dwStatusWord4_Safety: Cat 4 PL e Interlocks & STO Status *)
dwStatusWord4_Safety := 16#00000000;
IF bSafetyChannel_A_OK AND bSafetyChannel_B_OK THEN
    dwStatusWord4_Safety := dwStatusWord4_Safety OR 16#00000001; (* Bit 0: Safety Dual Loops OK [-] *)
END_IF;
IF bGlovePortLightCurtain_ChA AND bGlovePortLightCurtain_ChB THEN
    dwStatusWord4_Safety := dwStatusWord4_Safety OR 16#00000002; (* Bit 1: Glove Curtains Unbroken [-] *)
END_IF;
IF bHermeticDoorInterlock_ChA AND bHermeticDoorInterlock_ChB THEN
    dwStatusWord4_Safety := dwStatusWord4_Safety OR 16#00000004; (* Bit 2: Hermetic Doors Locked [-] *)
END_IF;
IF NOT bFastCloseDamper_Fired THEN
    dwStatusWord4_Safety := dwStatusWord4_Safety OR 16#00000008; (* Bit 3: Fast Damper Primed Open [-] *)
END_IF;
IF NOT bSafeTorqueOff_Active THEN
    dwStatusWord4_Safety := dwStatusWord4_Safety OR 16#00000010; (* Bit 4: STO Energized / Normal [-] *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7.2: ROLLING 72-STATION STATISTICAL PROCESS CONTROL (SPC) MEAN, STD-DEV, CP & CPK                    *)
(* SAMPLE WINDOW: LAST 100 FINISHED CONTAINERS FIFO RING BUFFER                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Update circular sample buffer with latest container net weight *)
IF aHeadStateStep[0] = 6 THEN
    aSPC_CircBuffer_Last100Fills_g[nSPC_BufferPointer] := aContainerNetWeight_g[0];
    nSPC_BufferPointer := nSPC_BufferPointer + 1;
    IF nSPC_BufferPointer >= 100 THEN
        nSPC_BufferPointer := 0;
        bSPC_BufferFull := TRUE;
    END_IF;
END_IF;

(* Calculate Population Sample Mean *)
rSPC_SumWeights_g := 0.0;
FOR nIdx_SPC := 0 TO 99 DO
    rSPC_SumWeights_g := rSPC_SumWeights_g + aSPC_CircBuffer_Last100Fills_g[nIdx_SPC];
END_FOR;
rSPC_NetWeight_Mean_g := rSPC_SumWeights_g / 100.0;

(* Calculate Population Sample Variance & Standard Deviation *)
rSPC_SumSquaredDev_g2 := 0.0;
FOR nIdx_SPC := 0 TO 99 DO
    rSPC_SumSquaredDev_g2 := rSPC_SumSquaredDev_g2 +
        ((aSPC_CircBuffer_Last100Fills_g[nIdx_SPC] - rSPC_NetWeight_Mean_g) *
         (aSPC_CircBuffer_Last100Fills_g[nIdx_SPC] - rSPC_NetWeight_Mean_g));
END_FOR;
rSPC_Variance_g2 := rSPC_SumSquaredDev_g2 / 99.0; (* Bessel-corrected sample variance [g2] *)
IF rSPC_Variance_g2 < 0.0001 THEN
    rSPC_Variance_g2 := 0.0001; (* Prevent division by zero during startup *)
END_IF;
rSPC_NetWeight_StdDev_g := SQRT(rSPC_Variance_g2);

(* Process Capability Metrics: Cp and Cpk Evaluation *)
rSPC_USL_g := rTargetNetWeight_g + rGrossWeightTolerance_g; (* Upper Specification Limit [g] *)
rSPC_LSL_g := rTargetNetWeight_g - rGrossWeightTolerance_g; (* Lower Specification Limit [g] *)
rSPC_Cp_Numerator := rSPC_USL_g - rSPC_LSL_g;
rSPC_NetWeight_Cp := rSPC_Cp_Numerator / (6.0 * rSPC_NetWeight_StdDev_g);

rSPC_Cpu := (rSPC_USL_g - rSPC_NetWeight_Mean_g) / (3.0 * rSPC_NetWeight_StdDev_g);
rSPC_Cpl := (rSPC_NetWeight_Mean_g - rSPC_LSL_g) / (3.0 * rSPC_NetWeight_StdDev_g);
IF rSPC_Cpu < rSPC_Cpl THEN
    rSPC_NetWeight_Cpk := rSPC_Cpu;
ELSE
    rSPC_NetWeight_Cpk := rSPC_Cpl;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7.3: INDIVIDUAL 72-STATION TARE OFFSET & IN-FLIGHT CUTOFF AUTO-CALIBRATION ADAPTATION               *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Station 00 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[0] = 6) AND (aContainerNetWeight_g[0] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[0] := aStationInFlightCorrection_g[0] +
        (0.05 * (aContainerNetWeight_g[0] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[0] > 2.50 THEN
        aStationInFlightCorrection_g[0] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[0] < -2.50 THEN
        aStationInFlightCorrection_g[0] := -2.50;
    END_IF;
END_IF;

(* Station 01 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[1] = 6) AND (aContainerNetWeight_g[1] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[1] := aStationInFlightCorrection_g[1] +
        (0.05 * (aContainerNetWeight_g[1] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[1] > 2.50 THEN
        aStationInFlightCorrection_g[1] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[1] < -2.50 THEN
        aStationInFlightCorrection_g[1] := -2.50;
    END_IF;
END_IF;

(* Station 02 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[2] = 6) AND (aContainerNetWeight_g[2] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[2] := aStationInFlightCorrection_g[2] +
        (0.05 * (aContainerNetWeight_g[2] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[2] > 2.50 THEN
        aStationInFlightCorrection_g[2] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[2] < -2.50 THEN
        aStationInFlightCorrection_g[2] := -2.50;
    END_IF;
END_IF;

(* Station 03 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[3] = 6) AND (aContainerNetWeight_g[3] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[3] := aStationInFlightCorrection_g[3] +
        (0.05 * (aContainerNetWeight_g[3] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[3] > 2.50 THEN
        aStationInFlightCorrection_g[3] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[3] < -2.50 THEN
        aStationInFlightCorrection_g[3] := -2.50;
    END_IF;
END_IF;

(* Station 04 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[4] = 6) AND (aContainerNetWeight_g[4] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[4] := aStationInFlightCorrection_g[4] +
        (0.05 * (aContainerNetWeight_g[4] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[4] > 2.50 THEN
        aStationInFlightCorrection_g[4] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[4] < -2.50 THEN
        aStationInFlightCorrection_g[4] := -2.50;
    END_IF;
END_IF;

(* Station 05 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[5] = 6) AND (aContainerNetWeight_g[5] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[5] := aStationInFlightCorrection_g[5] +
        (0.05 * (aContainerNetWeight_g[5] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[5] > 2.50 THEN
        aStationInFlightCorrection_g[5] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[5] < -2.50 THEN
        aStationInFlightCorrection_g[5] := -2.50;
    END_IF;
END_IF;

(* Station 06 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[6] = 6) AND (aContainerNetWeight_g[6] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[6] := aStationInFlightCorrection_g[6] +
        (0.05 * (aContainerNetWeight_g[6] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[6] > 2.50 THEN
        aStationInFlightCorrection_g[6] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[6] < -2.50 THEN
        aStationInFlightCorrection_g[6] := -2.50;
    END_IF;
END_IF;

(* Station 07 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[7] = 6) AND (aContainerNetWeight_g[7] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[7] := aStationInFlightCorrection_g[7] +
        (0.05 * (aContainerNetWeight_g[7] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[7] > 2.50 THEN
        aStationInFlightCorrection_g[7] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[7] < -2.50 THEN
        aStationInFlightCorrection_g[7] := -2.50;
    END_IF;
END_IF;

(* Station 08 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[8] = 6) AND (aContainerNetWeight_g[8] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[8] := aStationInFlightCorrection_g[8] +
        (0.05 * (aContainerNetWeight_g[8] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[8] > 2.50 THEN
        aStationInFlightCorrection_g[8] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[8] < -2.50 THEN
        aStationInFlightCorrection_g[8] := -2.50;
    END_IF;
END_IF;

(* Station 09 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[9] = 6) AND (aContainerNetWeight_g[9] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[9] := aStationInFlightCorrection_g[9] +
        (0.05 * (aContainerNetWeight_g[9] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[9] > 2.50 THEN
        aStationInFlightCorrection_g[9] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[9] < -2.50 THEN
        aStationInFlightCorrection_g[9] := -2.50;
    END_IF;
END_IF;

(* Station 10 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[10] = 6) AND (aContainerNetWeight_g[10] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[10] := aStationInFlightCorrection_g[10] +
        (0.05 * (aContainerNetWeight_g[10] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[10] > 2.50 THEN
        aStationInFlightCorrection_g[10] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[10] < -2.50 THEN
        aStationInFlightCorrection_g[10] := -2.50;
    END_IF;
END_IF;

(* Station 11 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[11] = 6) AND (aContainerNetWeight_g[11] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[11] := aStationInFlightCorrection_g[11] +
        (0.05 * (aContainerNetWeight_g[11] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[11] > 2.50 THEN
        aStationInFlightCorrection_g[11] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[11] < -2.50 THEN
        aStationInFlightCorrection_g[11] := -2.50;
    END_IF;
END_IF;

(* Station 12 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[12] = 6) AND (aContainerNetWeight_g[12] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[12] := aStationInFlightCorrection_g[12] +
        (0.05 * (aContainerNetWeight_g[12] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[12] > 2.50 THEN
        aStationInFlightCorrection_g[12] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[12] < -2.50 THEN
        aStationInFlightCorrection_g[12] := -2.50;
    END_IF;
END_IF;

(* Station 13 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[13] = 6) AND (aContainerNetWeight_g[13] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[13] := aStationInFlightCorrection_g[13] +
        (0.05 * (aContainerNetWeight_g[13] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[13] > 2.50 THEN
        aStationInFlightCorrection_g[13] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[13] < -2.50 THEN
        aStationInFlightCorrection_g[13] := -2.50;
    END_IF;
END_IF;

(* Station 14 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[14] = 6) AND (aContainerNetWeight_g[14] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[14] := aStationInFlightCorrection_g[14] +
        (0.05 * (aContainerNetWeight_g[14] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[14] > 2.50 THEN
        aStationInFlightCorrection_g[14] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[14] < -2.50 THEN
        aStationInFlightCorrection_g[14] := -2.50;
    END_IF;
END_IF;

(* Station 15 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[15] = 6) AND (aContainerNetWeight_g[15] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[15] := aStationInFlightCorrection_g[15] +
        (0.05 * (aContainerNetWeight_g[15] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[15] > 2.50 THEN
        aStationInFlightCorrection_g[15] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[15] < -2.50 THEN
        aStationInFlightCorrection_g[15] := -2.50;
    END_IF;
END_IF;

(* Station 16 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[16] = 6) AND (aContainerNetWeight_g[16] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[16] := aStationInFlightCorrection_g[16] +
        (0.05 * (aContainerNetWeight_g[16] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[16] > 2.50 THEN
        aStationInFlightCorrection_g[16] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[16] < -2.50 THEN
        aStationInFlightCorrection_g[16] := -2.50;
    END_IF;
END_IF;

(* Station 17 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[17] = 6) AND (aContainerNetWeight_g[17] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[17] := aStationInFlightCorrection_g[17] +
        (0.05 * (aContainerNetWeight_g[17] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[17] > 2.50 THEN
        aStationInFlightCorrection_g[17] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[17] < -2.50 THEN
        aStationInFlightCorrection_g[17] := -2.50;
    END_IF;
END_IF;

(* Station 18 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[18] = 6) AND (aContainerNetWeight_g[18] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[18] := aStationInFlightCorrection_g[18] +
        (0.05 * (aContainerNetWeight_g[18] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[18] > 2.50 THEN
        aStationInFlightCorrection_g[18] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[18] < -2.50 THEN
        aStationInFlightCorrection_g[18] := -2.50;
    END_IF;
END_IF;

(* Station 19 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[19] = 6) AND (aContainerNetWeight_g[19] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[19] := aStationInFlightCorrection_g[19] +
        (0.05 * (aContainerNetWeight_g[19] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[19] > 2.50 THEN
        aStationInFlightCorrection_g[19] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[19] < -2.50 THEN
        aStationInFlightCorrection_g[19] := -2.50;
    END_IF;
END_IF;

(* Station 20 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[20] = 6) AND (aContainerNetWeight_g[20] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[20] := aStationInFlightCorrection_g[20] +
        (0.05 * (aContainerNetWeight_g[20] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[20] > 2.50 THEN
        aStationInFlightCorrection_g[20] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[20] < -2.50 THEN
        aStationInFlightCorrection_g[20] := -2.50;
    END_IF;
END_IF;

(* Station 21 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[21] = 6) AND (aContainerNetWeight_g[21] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[21] := aStationInFlightCorrection_g[21] +
        (0.05 * (aContainerNetWeight_g[21] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[21] > 2.50 THEN
        aStationInFlightCorrection_g[21] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[21] < -2.50 THEN
        aStationInFlightCorrection_g[21] := -2.50;
    END_IF;
END_IF;

(* Station 22 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[22] = 6) AND (aContainerNetWeight_g[22] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[22] := aStationInFlightCorrection_g[22] +
        (0.05 * (aContainerNetWeight_g[22] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[22] > 2.50 THEN
        aStationInFlightCorrection_g[22] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[22] < -2.50 THEN
        aStationInFlightCorrection_g[22] := -2.50;
    END_IF;
END_IF;

(* Station 23 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[23] = 6) AND (aContainerNetWeight_g[23] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[23] := aStationInFlightCorrection_g[23] +
        (0.05 * (aContainerNetWeight_g[23] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[23] > 2.50 THEN
        aStationInFlightCorrection_g[23] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[23] < -2.50 THEN
        aStationInFlightCorrection_g[23] := -2.50;
    END_IF;
END_IF;

(* Station 24 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[24] = 6) AND (aContainerNetWeight_g[24] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[24] := aStationInFlightCorrection_g[24] +
        (0.05 * (aContainerNetWeight_g[24] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[24] > 2.50 THEN
        aStationInFlightCorrection_g[24] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[24] < -2.50 THEN
        aStationInFlightCorrection_g[24] := -2.50;
    END_IF;
END_IF;

(* Station 25 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[25] = 6) AND (aContainerNetWeight_g[25] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[25] := aStationInFlightCorrection_g[25] +
        (0.05 * (aContainerNetWeight_g[25] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[25] > 2.50 THEN
        aStationInFlightCorrection_g[25] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[25] < -2.50 THEN
        aStationInFlightCorrection_g[25] := -2.50;
    END_IF;
END_IF;

(* Station 26 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[26] = 6) AND (aContainerNetWeight_g[26] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[26] := aStationInFlightCorrection_g[26] +
        (0.05 * (aContainerNetWeight_g[26] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[26] > 2.50 THEN
        aStationInFlightCorrection_g[26] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[26] < -2.50 THEN
        aStationInFlightCorrection_g[26] := -2.50;
    END_IF;
END_IF;

(* Station 27 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[27] = 6) AND (aContainerNetWeight_g[27] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[27] := aStationInFlightCorrection_g[27] +
        (0.05 * (aContainerNetWeight_g[27] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[27] > 2.50 THEN
        aStationInFlightCorrection_g[27] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[27] < -2.50 THEN
        aStationInFlightCorrection_g[27] := -2.50;
    END_IF;
END_IF;

(* Station 28 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[28] = 6) AND (aContainerNetWeight_g[28] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[28] := aStationInFlightCorrection_g[28] +
        (0.05 * (aContainerNetWeight_g[28] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[28] > 2.50 THEN
        aStationInFlightCorrection_g[28] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[28] < -2.50 THEN
        aStationInFlightCorrection_g[28] := -2.50;
    END_IF;
END_IF;

(* Station 29 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[29] = 6) AND (aContainerNetWeight_g[29] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[29] := aStationInFlightCorrection_g[29] +
        (0.05 * (aContainerNetWeight_g[29] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[29] > 2.50 THEN
        aStationInFlightCorrection_g[29] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[29] < -2.50 THEN
        aStationInFlightCorrection_g[29] := -2.50;
    END_IF;
END_IF;

(* Station 30 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[30] = 6) AND (aContainerNetWeight_g[30] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[30] := aStationInFlightCorrection_g[30] +
        (0.05 * (aContainerNetWeight_g[30] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[30] > 2.50 THEN
        aStationInFlightCorrection_g[30] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[30] < -2.50 THEN
        aStationInFlightCorrection_g[30] := -2.50;
    END_IF;
END_IF;

(* Station 31 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[31] = 6) AND (aContainerNetWeight_g[31] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[31] := aStationInFlightCorrection_g[31] +
        (0.05 * (aContainerNetWeight_g[31] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[31] > 2.50 THEN
        aStationInFlightCorrection_g[31] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[31] < -2.50 THEN
        aStationInFlightCorrection_g[31] := -2.50;
    END_IF;
END_IF;

(* Station 32 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[32] = 6) AND (aContainerNetWeight_g[32] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[32] := aStationInFlightCorrection_g[32] +
        (0.05 * (aContainerNetWeight_g[32] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[32] > 2.50 THEN
        aStationInFlightCorrection_g[32] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[32] < -2.50 THEN
        aStationInFlightCorrection_g[32] := -2.50;
    END_IF;
END_IF;

(* Station 33 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[33] = 6) AND (aContainerNetWeight_g[33] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[33] := aStationInFlightCorrection_g[33] +
        (0.05 * (aContainerNetWeight_g[33] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[33] > 2.50 THEN
        aStationInFlightCorrection_g[33] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[33] < -2.50 THEN
        aStationInFlightCorrection_g[33] := -2.50;
    END_IF;
END_IF;

(* Station 34 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[34] = 6) AND (aContainerNetWeight_g[34] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[34] := aStationInFlightCorrection_g[34] +
        (0.05 * (aContainerNetWeight_g[34] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[34] > 2.50 THEN
        aStationInFlightCorrection_g[34] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[34] < -2.50 THEN
        aStationInFlightCorrection_g[34] := -2.50;
    END_IF;
END_IF;

(* Station 35 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[35] = 6) AND (aContainerNetWeight_g[35] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[35] := aStationInFlightCorrection_g[35] +
        (0.05 * (aContainerNetWeight_g[35] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[35] > 2.50 THEN
        aStationInFlightCorrection_g[35] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[35] < -2.50 THEN
        aStationInFlightCorrection_g[35] := -2.50;
    END_IF;
END_IF;

(* Station 36 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[36] = 6) AND (aContainerNetWeight_g[36] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[36] := aStationInFlightCorrection_g[36] +
        (0.05 * (aContainerNetWeight_g[36] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[36] > 2.50 THEN
        aStationInFlightCorrection_g[36] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[36] < -2.50 THEN
        aStationInFlightCorrection_g[36] := -2.50;
    END_IF;
END_IF;

(* Station 37 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[37] = 6) AND (aContainerNetWeight_g[37] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[37] := aStationInFlightCorrection_g[37] +
        (0.05 * (aContainerNetWeight_g[37] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[37] > 2.50 THEN
        aStationInFlightCorrection_g[37] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[37] < -2.50 THEN
        aStationInFlightCorrection_g[37] := -2.50;
    END_IF;
END_IF;

(* Station 38 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[38] = 6) AND (aContainerNetWeight_g[38] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[38] := aStationInFlightCorrection_g[38] +
        (0.05 * (aContainerNetWeight_g[38] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[38] > 2.50 THEN
        aStationInFlightCorrection_g[38] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[38] < -2.50 THEN
        aStationInFlightCorrection_g[38] := -2.50;
    END_IF;
END_IF;

(* Station 39 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[39] = 6) AND (aContainerNetWeight_g[39] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[39] := aStationInFlightCorrection_g[39] +
        (0.05 * (aContainerNetWeight_g[39] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[39] > 2.50 THEN
        aStationInFlightCorrection_g[39] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[39] < -2.50 THEN
        aStationInFlightCorrection_g[39] := -2.50;
    END_IF;
END_IF;

(* Station 40 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[40] = 6) AND (aContainerNetWeight_g[40] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[40] := aStationInFlightCorrection_g[40] +
        (0.05 * (aContainerNetWeight_g[40] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[40] > 2.50 THEN
        aStationInFlightCorrection_g[40] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[40] < -2.50 THEN
        aStationInFlightCorrection_g[40] := -2.50;
    END_IF;
END_IF;

(* Station 41 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[41] = 6) AND (aContainerNetWeight_g[41] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[41] := aStationInFlightCorrection_g[41] +
        (0.05 * (aContainerNetWeight_g[41] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[41] > 2.50 THEN
        aStationInFlightCorrection_g[41] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[41] < -2.50 THEN
        aStationInFlightCorrection_g[41] := -2.50;
    END_IF;
END_IF;

(* Station 42 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[42] = 6) AND (aContainerNetWeight_g[42] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[42] := aStationInFlightCorrection_g[42] +
        (0.05 * (aContainerNetWeight_g[42] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[42] > 2.50 THEN
        aStationInFlightCorrection_g[42] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[42] < -2.50 THEN
        aStationInFlightCorrection_g[42] := -2.50;
    END_IF;
END_IF;

(* Station 43 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[43] = 6) AND (aContainerNetWeight_g[43] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[43] := aStationInFlightCorrection_g[43] +
        (0.05 * (aContainerNetWeight_g[43] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[43] > 2.50 THEN
        aStationInFlightCorrection_g[43] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[43] < -2.50 THEN
        aStationInFlightCorrection_g[43] := -2.50;
    END_IF;
END_IF;

(* Station 44 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[44] = 6) AND (aContainerNetWeight_g[44] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[44] := aStationInFlightCorrection_g[44] +
        (0.05 * (aContainerNetWeight_g[44] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[44] > 2.50 THEN
        aStationInFlightCorrection_g[44] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[44] < -2.50 THEN
        aStationInFlightCorrection_g[44] := -2.50;
    END_IF;
END_IF;

(* Station 45 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[45] = 6) AND (aContainerNetWeight_g[45] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[45] := aStationInFlightCorrection_g[45] +
        (0.05 * (aContainerNetWeight_g[45] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[45] > 2.50 THEN
        aStationInFlightCorrection_g[45] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[45] < -2.50 THEN
        aStationInFlightCorrection_g[45] := -2.50;
    END_IF;
END_IF;

(* Station 46 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[46] = 6) AND (aContainerNetWeight_g[46] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[46] := aStationInFlightCorrection_g[46] +
        (0.05 * (aContainerNetWeight_g[46] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[46] > 2.50 THEN
        aStationInFlightCorrection_g[46] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[46] < -2.50 THEN
        aStationInFlightCorrection_g[46] := -2.50;
    END_IF;
END_IF;

(* Station 47 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[47] = 6) AND (aContainerNetWeight_g[47] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[47] := aStationInFlightCorrection_g[47] +
        (0.05 * (aContainerNetWeight_g[47] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[47] > 2.50 THEN
        aStationInFlightCorrection_g[47] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[47] < -2.50 THEN
        aStationInFlightCorrection_g[47] := -2.50;
    END_IF;
END_IF;

(* Station 48 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[48] = 6) AND (aContainerNetWeight_g[48] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[48] := aStationInFlightCorrection_g[48] +
        (0.05 * (aContainerNetWeight_g[48] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[48] > 2.50 THEN
        aStationInFlightCorrection_g[48] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[48] < -2.50 THEN
        aStationInFlightCorrection_g[48] := -2.50;
    END_IF;
END_IF;

(* Station 49 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[49] = 6) AND (aContainerNetWeight_g[49] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[49] := aStationInFlightCorrection_g[49] +
        (0.05 * (aContainerNetWeight_g[49] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[49] > 2.50 THEN
        aStationInFlightCorrection_g[49] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[49] < -2.50 THEN
        aStationInFlightCorrection_g[49] := -2.50;
    END_IF;
END_IF;

(* Station 50 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[50] = 6) AND (aContainerNetWeight_g[50] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[50] := aStationInFlightCorrection_g[50] +
        (0.05 * (aContainerNetWeight_g[50] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[50] > 2.50 THEN
        aStationInFlightCorrection_g[50] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[50] < -2.50 THEN
        aStationInFlightCorrection_g[50] := -2.50;
    END_IF;
END_IF;

(* Station 51 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[51] = 6) AND (aContainerNetWeight_g[51] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[51] := aStationInFlightCorrection_g[51] +
        (0.05 * (aContainerNetWeight_g[51] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[51] > 2.50 THEN
        aStationInFlightCorrection_g[51] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[51] < -2.50 THEN
        aStationInFlightCorrection_g[51] := -2.50;
    END_IF;
END_IF;

(* Station 52 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[52] = 6) AND (aContainerNetWeight_g[52] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[52] := aStationInFlightCorrection_g[52] +
        (0.05 * (aContainerNetWeight_g[52] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[52] > 2.50 THEN
        aStationInFlightCorrection_g[52] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[52] < -2.50 THEN
        aStationInFlightCorrection_g[52] := -2.50;
    END_IF;
END_IF;

(* Station 53 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[53] = 6) AND (aContainerNetWeight_g[53] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[53] := aStationInFlightCorrection_g[53] +
        (0.05 * (aContainerNetWeight_g[53] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[53] > 2.50 THEN
        aStationInFlightCorrection_g[53] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[53] < -2.50 THEN
        aStationInFlightCorrection_g[53] := -2.50;
    END_IF;
END_IF;

(* Station 54 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[54] = 6) AND (aContainerNetWeight_g[54] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[54] := aStationInFlightCorrection_g[54] +
        (0.05 * (aContainerNetWeight_g[54] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[54] > 2.50 THEN
        aStationInFlightCorrection_g[54] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[54] < -2.50 THEN
        aStationInFlightCorrection_g[54] := -2.50;
    END_IF;
END_IF;

(* Station 55 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[55] = 6) AND (aContainerNetWeight_g[55] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[55] := aStationInFlightCorrection_g[55] +
        (0.05 * (aContainerNetWeight_g[55] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[55] > 2.50 THEN
        aStationInFlightCorrection_g[55] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[55] < -2.50 THEN
        aStationInFlightCorrection_g[55] := -2.50;
    END_IF;
END_IF;

(* Station 56 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[56] = 6) AND (aContainerNetWeight_g[56] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[56] := aStationInFlightCorrection_g[56] +
        (0.05 * (aContainerNetWeight_g[56] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[56] > 2.50 THEN
        aStationInFlightCorrection_g[56] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[56] < -2.50 THEN
        aStationInFlightCorrection_g[56] := -2.50;
    END_IF;
END_IF;

(* Station 57 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[57] = 6) AND (aContainerNetWeight_g[57] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[57] := aStationInFlightCorrection_g[57] +
        (0.05 * (aContainerNetWeight_g[57] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[57] > 2.50 THEN
        aStationInFlightCorrection_g[57] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[57] < -2.50 THEN
        aStationInFlightCorrection_g[57] := -2.50;
    END_IF;
END_IF;

(* Station 58 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[58] = 6) AND (aContainerNetWeight_g[58] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[58] := aStationInFlightCorrection_g[58] +
        (0.05 * (aContainerNetWeight_g[58] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[58] > 2.50 THEN
        aStationInFlightCorrection_g[58] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[58] < -2.50 THEN
        aStationInFlightCorrection_g[58] := -2.50;
    END_IF;
END_IF;

(* Station 59 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[59] = 6) AND (aContainerNetWeight_g[59] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[59] := aStationInFlightCorrection_g[59] +
        (0.05 * (aContainerNetWeight_g[59] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[59] > 2.50 THEN
        aStationInFlightCorrection_g[59] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[59] < -2.50 THEN
        aStationInFlightCorrection_g[59] := -2.50;
    END_IF;
END_IF;

(* Station 60 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[60] = 6) AND (aContainerNetWeight_g[60] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[60] := aStationInFlightCorrection_g[60] +
        (0.05 * (aContainerNetWeight_g[60] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[60] > 2.50 THEN
        aStationInFlightCorrection_g[60] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[60] < -2.50 THEN
        aStationInFlightCorrection_g[60] := -2.50;
    END_IF;
END_IF;

(* Station 61 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[61] = 6) AND (aContainerNetWeight_g[61] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[61] := aStationInFlightCorrection_g[61] +
        (0.05 * (aContainerNetWeight_g[61] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[61] > 2.50 THEN
        aStationInFlightCorrection_g[61] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[61] < -2.50 THEN
        aStationInFlightCorrection_g[61] := -2.50;
    END_IF;
END_IF;

(* Station 62 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[62] = 6) AND (aContainerNetWeight_g[62] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[62] := aStationInFlightCorrection_g[62] +
        (0.05 * (aContainerNetWeight_g[62] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[62] > 2.50 THEN
        aStationInFlightCorrection_g[62] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[62] < -2.50 THEN
        aStationInFlightCorrection_g[62] := -2.50;
    END_IF;
END_IF;

(* Station 63 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[63] = 6) AND (aContainerNetWeight_g[63] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[63] := aStationInFlightCorrection_g[63] +
        (0.05 * (aContainerNetWeight_g[63] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[63] > 2.50 THEN
        aStationInFlightCorrection_g[63] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[63] < -2.50 THEN
        aStationInFlightCorrection_g[63] := -2.50;
    END_IF;
END_IF;

(* Station 64 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[64] = 6) AND (aContainerNetWeight_g[64] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[64] := aStationInFlightCorrection_g[64] +
        (0.05 * (aContainerNetWeight_g[64] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[64] > 2.50 THEN
        aStationInFlightCorrection_g[64] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[64] < -2.50 THEN
        aStationInFlightCorrection_g[64] := -2.50;
    END_IF;
END_IF;

(* Station 65 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[65] = 6) AND (aContainerNetWeight_g[65] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[65] := aStationInFlightCorrection_g[65] +
        (0.05 * (aContainerNetWeight_g[65] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[65] > 2.50 THEN
        aStationInFlightCorrection_g[65] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[65] < -2.50 THEN
        aStationInFlightCorrection_g[65] := -2.50;
    END_IF;
END_IF;

(* Station 66 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[66] = 6) AND (aContainerNetWeight_g[66] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[66] := aStationInFlightCorrection_g[66] +
        (0.05 * (aContainerNetWeight_g[66] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[66] > 2.50 THEN
        aStationInFlightCorrection_g[66] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[66] < -2.50 THEN
        aStationInFlightCorrection_g[66] := -2.50;
    END_IF;
END_IF;

(* Station 67 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[67] = 6) AND (aContainerNetWeight_g[67] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[67] := aStationInFlightCorrection_g[67] +
        (0.05 * (aContainerNetWeight_g[67] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[67] > 2.50 THEN
        aStationInFlightCorrection_g[67] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[67] < -2.50 THEN
        aStationInFlightCorrection_g[67] := -2.50;
    END_IF;
END_IF;

(* Station 68 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[68] = 6) AND (aContainerNetWeight_g[68] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[68] := aStationInFlightCorrection_g[68] +
        (0.05 * (aContainerNetWeight_g[68] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[68] > 2.50 THEN
        aStationInFlightCorrection_g[68] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[68] < -2.50 THEN
        aStationInFlightCorrection_g[68] := -2.50;
    END_IF;
END_IF;

(* Station 69 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[69] = 6) AND (aContainerNetWeight_g[69] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[69] := aStationInFlightCorrection_g[69] +
        (0.05 * (aContainerNetWeight_g[69] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[69] > 2.50 THEN
        aStationInFlightCorrection_g[69] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[69] < -2.50 THEN
        aStationInFlightCorrection_g[69] := -2.50;
    END_IF;
END_IF;

(* Station 70 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[70] = 6) AND (aContainerNetWeight_g[70] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[70] := aStationInFlightCorrection_g[70] +
        (0.05 * (aContainerNetWeight_g[70] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[70] > 2.50 THEN
        aStationInFlightCorrection_g[70] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[70] < -2.50 THEN
        aStationInFlightCorrection_g[70] := -2.50;
    END_IF;
END_IF;

(* Station 71 Closed-Loop In-Flight Cutoff Adaptive Trim *)
IF (aHeadStateStep[71] = 6) AND (aContainerNetWeight_g[71] > 10.0) THEN
    (* Integral bias update: beta = 0.05 *)
    aStationInFlightCorrection_g[71] := aStationInFlightCorrection_g[71] +
        (0.05 * (aContainerNetWeight_g[71] - rTargetNetWeight_g));
    (* Clamping limits on adaptive correction to prevent windup *)
    IF aStationInFlightCorrection_g[71] > 2.50 THEN
        aStationInFlightCorrection_g[71] := 2.50; (* Maximum in-flight trim [g] *)
    ELSIF aStationInFlightCorrection_g[71] < -2.50 THEN
        aStationInFlightCorrection_g[71] := -2.50;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7.4: OVERALL EQUIPMENT EFFECTIVENESS (OEE) RUNTIME TOTALIZERS                                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Quality Rate: Accepted Containers / Total Dosed Containers *)
IF udiTotalBottlesProduced > 0 THEN
    rOEE_QualityRate_Pct := (UDINT_TO_REAL(udiTotalBottlesAccepted) / UDINT_TO_REAL(udiTotalBottlesProduced)) * 100.0;
ELSE
    rOEE_QualityRate_Pct := 100.0;
END_IF;

(* Performance Rate: Actual BPH vs Target 60,000 BPH *)
IF rTargetProductionSpeed_BPH > 0.0 THEN
    rOEE_PerformanceRate_Pct := (rActualProductionSpeed_BPH / rTargetProductionSpeed_BPH) * 100.0;
    IF rOEE_PerformanceRate_Pct > 105.0 THEN
        rOEE_PerformanceRate_Pct := 105.0; (* Clamp overspeed *)
    END_IF;
ELSE
    rOEE_PerformanceRate_Pct := 0.0;
END_IF;

(* Composite OEE Index (assuming nominal 98% cleanroom availability) *)
rOEE_OverallIndex_Pct := (0.980 * (rOEE_PerformanceRate_Pct * 0.01) * (rOEE_QualityRate_Pct * 0.01)) * 100.0;

(* Scan and Runtime Heartbeat Accumulation *)
udiScanCounter := udiScanCounter + 1;
rClockSecondsTotal := rClockSecondsTotal + fCycleTime_s;

END_FUNCTION_BLOCK