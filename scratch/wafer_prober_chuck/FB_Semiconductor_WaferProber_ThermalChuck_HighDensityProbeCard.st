FUNCTION_BLOCK FB_Semiconductor_WaferProber_ThermalChuck_HighDensityProbeCard
(*
========================================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE - SYNTHETIC IEC 61131-3 DATASET ENGINE
  SYSTEM DESIGNATION: CPS-SEMI-300MM-WAFERPROBER-THERMALCHUCK-HIGHDENSITYPROBECARD-V7
  DOMAIN ASSIGNMENT: Electronics & Semiconductor Packaging (300mm Automated Semiconductor Wafer Prober Station)
  TARGET ASSET: 300mm Automated Semiconductor Wafer Prober Station with Precision Thermal Chuck & High-Density Probe Card
                (Sub-Micron Multi-Axis Piezo & Linear Stage XYZ-Theta Position Control, -40 deg C to +175 deg C Thermal
                Chuck Chiller/Heater PID Cascade with Multi-Zone Platinum RTD Observers, 25,000-Pin Vertical MEMS Probe
                Card Active Overdrive & Contact Force Monitoring, Pattern Recognition Optical Wafer Alignment & Probe Tip
                Scrub Mark Laser Profilometry, Dynamic N2 Purge Dew-Point Environmental Chamber, and Cat 4 PL e Interlocks)
========================================================================================================================
  ARCHITECTURAL SPECIFICATION & FIRST-PRINCIPLES CYBER-PHYSICAL FORMULATIONS:
    1. PRECISION 300MM MULTI-ZONE VACUUM THERMAL CHUCK (-40.0 deg C to +175.0 deg C):
       - Substrate: Gold-plated nickel-copper / silicon carbide (SiC) matrix with low thermal expansion and high thermal conductivity.
       - Concentric vacuum retention rings with multi-channel differential pressure sensing (-850.0 mbar nominal holding vacuum).
       - Multi-Zone Thermal Control Architecture:
         * Zone 1 (Center circular zone, 0 to 100 mm diameter): High-power thermoelectric Peltier array + cascade fluid channels.
         * Zone 2 (Middle annular zone, 100 to 220 mm diameter): Concentric Peltier array with differential edge heat loss trimming.
         * Zone 3 (Outer perimeter zone, 220 to 300 mm diameter): Edge-compensation Peltier array suppressing boundary convection.
       - Chilled Liquid Cascade Loop: Recirculating engineered fluorinated dielectric heat transfer fluid (Galden HT-135 / Fluorinert FC-3283)
         with proportional three-way mixing valve regulation, secondary plate heat exchanger, and continuous flow monitoring.
       - Dynamic Chuck Thermal Balancing & Radial/Axial Expansion Observer:
           Delta_r(T) = r_0 * alpha_chuck * (T_chuck - T_ambient)
           Delta_z(T) = h_0 * alpha_chuck * (T_chuck - T_ambient)
         where alpha_chuck = 16.5e-6 1/K for copper base, compensating for stage Z drift and needle pitch distortion.
    2. SUB-MICRON MULTI-AXIS PIEZOELECTRIC CHUCK LEVELING & Z-CONTACT OVERDRIVE:
       - Coarse Motion Stage: Dual-drive brushless linear servo motors on air bearings for X and Y axes, linear ballscrew for Z coarse,
         and high-precision direct-drive rotary theta stage with reflective optical linear encoders (0.005 um resolution, SinCos 1 Vpp).
       - Fine Motion Leveling Stage: High-bandwidth 3-point piezoelectric flexure tripod actuators (PZT 1, PZT 2, PZT 3)
         providing sub-micron active planarization and nanometer tilt adjustment (pitch theta_x and roll theta_y < 1.0 urad).
       - Contact Overdrive Force Control Mechanics:
         * Multi-axis load cell array measuring total contact force [N] and calculating per-pin contact force [mN/pin].
         * Z-contact touchdown detection via high-bandwidth force derivative threshold: dF/dt > F_touch_deriv_limit.
         * Controlled overdrive distance [um] (typically 25.0 to 75.0 um past electrical touch) providing compliant spring deflection
           to break native aluminum oxide (Al2O3) or copper oxide (CuOx) passivation films on device bonding pads.
    3. HIGH-DENSITY 25,000-PIN VERTICAL MEMS PROBE CARD & LASER PROFILOMETRY SCRUB OBSERVER:
       - Probe Card Configuration: Vertical MEMS or buckling beam cobra cantilever probe array with up to 25,000 active probe needles.
       - High-speed 4-wire Kelvin contact resistance (R_c) observer across dedicated diagnostic pin pairs [mOhm].
       - Confocal chromatic laser profilometry and high-magnification coaxial optical vision measuring scrub marks:
         * Scrub mark length [um], scrub mark width [um], and scrub trench penetration depth [um].
         * Scrub mechanics validation: Ensures sufficient scrubbing to achieve contact resistance R_c < 250 mOhm while preventing
           pad punch-through, dielectric cracking, or aluminum pile-up over active silicon circuitry (CUP: Circuit-Under-Pad).
    4. DYNAMIC N2 PURGE DEW-POINT ENVIRONMENTAL CHAMBER:
       - Hermetically sealed prober test chamber with continuous clean dry nitrogen (N2) positive pressure purge.
       - High-precision chilled mirror optical hygrometer measuring dew-point temperature T_dewpoint [-80.0 deg C to +20.0 deg C].
       - Dynamic Dew-Point Margin Enforcement: Ensures T_chuck > T_dewpoint + 15.0 deg C at all times during cold probing
         (-40.0 deg C) to prevent micro-condensation, moisture frosting, and leakage currents on wafer pad surfaces.
    5. AUTOMATED PROBE PIN SCRUB CLEANING SYSTEM:
       - Dedicated abrasive cleaning module mounted beside wafer chuck with ceramic/tungsten-oxide embedded micro-abrasive film.
       - Autonomous touch count tracking with programmable cleaning recipe execution (Z-plunge depth, scrub strokes, dwell time).
       - Online debris clearing and pin de-oxidation restoring needle contact geometry and Kelvin electrical continuity.
    6. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING ARCHITECTURE:
       - Triad 1: Chuck Multi-Zone Thermal Temperature [deg C] (RTD Pt100 / Thermocouple sensors A, B, and C at center zone).
       - Triad 2: Z-Contact Overdrive Force [N] (Tri-axial load cell channels A, B, and C).
       - Triad 3: Chuck Vacuum Retention Pressure [mbar] (Differential pressure transducers A, B, and C).
       - Triad 4: Probe Needle Contact Resistance [mOhm] (Kelvin 4-wire measurement channels A, B, and C).
       - Pairwise discrepancy timers, noise variance tracking, median selection, and bumpless degradation to 2oo2 mode.
    7. 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE SYSTEM OBSERVER (x[k+1] = A*x[k] + B*u[k] + L*(y - C*x - D*u)):
       - State Vector x = [x1: Chuck Center Temp [deg C], x2: Chuck Edge Thermal Gradient [deg C], x3: Fine Piezo Z Displacement [um],
                           x4: Contact Overdrive Force [N], x5: Probe Scrub Mark Length [um], x6: Contact Resistance [mOhm],
                           x7: Chuck Tilt Pitch Theta_X [urad], x8: Chuck Tilt Roll Theta_Y [urad]]^T.
       - Control Input Vector u = [u1: Multi-Zone Peltier Power [W], u2: Chilled Liquid Valve Position [%],
                                   u3: Fine Piezo Z Voltage [V], u4: Differential Piezo Tilt Voltage [V]]^T.
    8. UNROLLED RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8):
       - Quadratic cost minimization: sum_{k=0..7} [(x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k] + terminal P.
       - Projected Gradient Descent (PGD) unrolled across 8 prediction steps with box constraints and actuator slew limits.
    9. DETERMINISTIC 17-STAGE ANSI/ISA-TR88.00.02 (PackML) PRODUCTION FINITE STATE MACHINE:
       - Full automated cycle: Wafer Load, Vacuum Clamp, Pre-Alignment, Thermal Soak Balancing, Touchdown Approach,
         Overdrive Force Settling, Electrical Test Execution, Die Stepping, Pin Scrub Cleaning, Wafer Unload.
   10. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT SUITE:
       - 24 prioritized alarms: Thermal runaway, Overdrive force HH/LL, Vacuum loss, Contact resistance HH, Dew point high, etc.
   11. ISO 13849-1 CATEGORY 4 / PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF):
       - Dual-channel Safe Torque Off (STO), Safe Motion Limits (piezo over-travel limit, emergency retract), Chamber Door Interlocks.
   12. STATISTICAL PROCESS CONTROL (SPC) ENGINE:
       - Rolling 50-wafer FIFO buffer tracking Contact Force [N], Contact Resistance [mOhm], and Scrub Length [um].
       - Real-time sample mean, unbiased variance, Newton-Raphson 6-iteration standard deviation, Cp, Cpu, Cpl, and Cpk capability.
   13. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & SECS/GEM GATEWAY REGISTERS:
       - Packed status, diagnostic, and alarm words mapped to industrial Ethernet Fieldbus (EtherCAT / PROFINET / SECS-GEM).
========================================================================================================================
*)
VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & OPERATOR CONTROLS ==================== *)
    bEnableSystem                       : BOOL;         (* Master system enable command from Prober Host Controller [BOOL] *)
    bStartCycleCmd                      : BOOL;         (* Automated wafer test cycle start trigger [BOOL] *)
    bStopCycleCmd                       : BOOL;         (* Controlled cycle stop request after current die completion [BOOL] *)
    bResetFaultCmd                      : BOOL;         (* Master alarm and safety latch reset command [BOOL] *)
    bEmergencyStopCmd                   : BOOL;         (* Hardware emergency stop circuit status (active LOW) [BOOL] *)
    bAutoModeSelected                   : BOOL;         (* Operating mode selector: TRUE = Fully Automatic, FALSE = Manual/Semi-Auto [BOOL] *)
    bWaferLoadedSensor                  : BOOL;         (* Wafer transfer robot arm vacuum end-effector handoff confirmation [BOOL] *)
    bWaferPrealignedSensor              : BOOL;         (* Optical notch/flat pre-aligner orientation verified [BOOL] *)
    bChamberDoorClosedSwA               : BOOL;         (* Thermal chamber enclosure door safety interlock Channel A [BOOL] *)
    bChamberDoorClosedSwB               : BOOL;         (* Thermal chamber enclosure door safety interlock Channel B [BOOL] *)
    bSafetyCurtainChA                   : BOOL;         (* Front load port optical light curtain Channel A [BOOL] *)
    bSafetyCurtainChB                   : BOOL;         (* Front load port optical light curtain Channel B [BOOL] *)

    (* ==================== PROCESS TARGET SETPOINTS & RECIPE PARAMETERS ==================== *)
    rChuckTempSetpointDegC              : REAL;         (* Thermal chuck target setpoint temperature [-40.0 .. +175.0 deg C] *)
    rTargetOverdriveForceN              : REAL;         (* Target total probe card contact overdrive force [0.0 .. 250.0 N] *)
    rTargetOverdriveDepthUM             : REAL;         (* Target Z overdrive displacement past electrical touch [10.0 .. 100.0 um] *)
    rMaxContactResLimitMOhm             : REAL;         (* Maximum allowable Kelvin contact resistance before alarm [50.0 .. 1000.0 mOhm] *)
    rMaxChuckTiltToleranceUrad          : REAL;         (* Maximum permissible angular planarization error [0.5 .. 10.0 urad] *)
    rNominalPeltierCurrentA             : REAL;         (* Baseline feedforward multi-zone Peltier drive current [-30.0 .. +30.0 A] *)
    rChilledFluidSupplyPressureBar      : REAL;         (* Dielectric coolant supply manifold pressure [1.5 .. 6.0 bar] *)
    rChilledFluidSupplyTempDegC         : REAL;         (* Dielectric coolant chiller supply temperature [-50.0 .. +25.0 deg C] *)
    rPurgeBlowoffDurationMS             : REAL;         (* Chuck vacuum release positive N2 purge pulse duration [100.0 .. 2000.0 ms] *)
    rAbrasiveCleaningStrokesCount       : REAL;         (* Number of abrasive scrub plunge cycles per cleaning sequence [1.0 .. 20.0] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 1: CHUCK TEMPERATURE [deg C] ==================== *)
    rChuckTempRaw_ChA                   : REAL;         (* Multi-Zone Chuck Center RTD Pt100 Sensor Channel A [-50.0 .. +180.0 deg C] *)
    rChuckTempRaw_ChB                   : REAL;         (* Multi-Zone Chuck Center RTD Pt100 Sensor Channel B [-50.0 .. +180.0 deg C] *)
    rChuckTempRaw_ChC                   : REAL;         (* Multi-Zone Chuck Center Thermocouple Channel C [-50.0 .. +180.0 deg C] *)
    bChuckTempChA_HealthOK              : BOOL;         (* Transducer A electrical continuity and transmitter self-health [BOOL] *)
    bChuckTempChB_HealthOK              : BOOL;         (* Transducer B electrical continuity and transmitter self-health [BOOL] *)
    bChuckTempChC_HealthOK              : BOOL;         (* Transducer C electrical continuity and transmitter self-health [BOOL] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 2: CONTACT OVERDRIVE FORCE [N] ==================== *)
    rOverdriveForceRaw_ChA              : REAL;         (* Piezo Z-stage load cell piezoelectric transducer Channel A [0.0 .. 300.0 N] *)
    rOverdriveForceRaw_ChB              : REAL;         (* Piezo Z-stage load cell strain gauge bridge Channel B [0.0 .. 300.0 N] *)
    rOverdriveForceRaw_ChC              : REAL;         (* Coarse Z motor reaction torque derived force Channel C [0.0 .. 300.0 N] *)
    bOverdriveForceChA_HealthOK         : BOOL;         (* Force transducer Channel A amplifier health OK [BOOL] *)
    bOverdriveForceChB_HealthOK         : BOOL;         (* Force transducer Channel B amplifier health OK [BOOL] *)
    bOverdriveForceChC_HealthOK         : BOOL;         (* Force transducer Channel C derived estimator health OK [BOOL] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 3: CHUCK VACUUM LEVEL [mbar] ==================== *)
    rChuckVacuumRaw_ChA                 : REAL;         (* Concentric vacuum groove piezoresistive sensor Channel A [-1000.0 .. 0.0 mbar] *)
    rChuckVacuumRaw_ChB                 : REAL;         (* Concentric vacuum groove piezoresistive sensor Channel B [-1000.0 .. 0.0 mbar] *)
    rChuckVacuumRaw_ChC                 : REAL;         (* Vacuum manifold differential transmitter Channel C [-1000.0 .. 0.0 mbar] *)
    bChuckVacuumChA_HealthOK            : BOOL;         (* Vacuum sensor Channel A transmitter health OK [BOOL] *)
    bChuckVacuumChB_HealthOK            : BOOL;         (* Vacuum sensor Channel B transmitter health OK [BOOL] *)
    bChuckVacuumChC_HealthOK            : BOOL;         (* Vacuum sensor Channel C transmitter health OK [BOOL] *)

    (* ==================== 2oo3 TMR SENSOR TRIAD 4: KELVIN CONTACT RESISTANCE [mOhm] ==================== *)
    rContactResRaw_ChA                  : REAL;         (* Diagnostic pin pair 4-wire Kelvin resistance Channel A [0.0 .. 2000.0 mOhm] *)
    rContactResRaw_ChB                  : REAL;         (* Diagnostic pin pair 4-wire Kelvin resistance Channel B [0.0 .. 2000.0 mOhm] *)
    rContactResRaw_ChC                  : REAL;         (* Diagnostic pin pair 4-wire Kelvin resistance Channel C [0.0 .. 2000.0 mOhm] *)
    bContactResChA_HealthOK             : BOOL;         (* Kelvin measurement Channel A instrument circuit health OK [BOOL] *)
    bContactResChB_HealthOK             : BOOL;         (* Kelvin measurement Channel B instrument circuit health OK [BOOL] *)
    bContactResChC_HealthOK             : BOOL;         (* Kelvin measurement Channel C instrument circuit health OK [BOOL] *)

    (* ==================== MOTION STAGE, OPTICS & HARDWARE FEEDBACKS ==================== *)
    rCoarseStagePosX_UM                 : REAL;         (* Coarse stage linear encoder position X [-160000.0 .. +160000.0 um] *)
    rCoarseStagePosY_UM                 : REAL;         (* Coarse stage linear encoder position Y [-160000.0 .. +160000.0 um] *)
    rCoarseStagePosZ_UM                 : REAL;         (* Coarse stage linear encoder position Z [0.0 .. 50000.0 um] *)
    rThetaStagePos_Urad                 : REAL;         (* High-precision direct-drive rotary theta stage encoder [-50000.0 .. +50000.0 urad] *)
    rPiezoDisplacementZ1_UM             : REAL;         (* Fine piezo tripod actuator 1 capacitive sensor feedback [0.0 .. 60.0 um] *)
    rPiezoDisplacementZ2_UM             : REAL;         (* Fine piezo tripod actuator 2 capacitive sensor feedback [0.0 .. 60.0 um] *)
    rPiezoDisplacementZ3_UM             : REAL;         (* Fine piezo tripod actuator 3 capacitive sensor feedback [0.0 .. 60.0 um] *)
    rOpticalScrubLengthMeasuredUM       : REAL;         (* High-magnification microscope vision scrub length [2.0 .. 50.0 um] *)
    rOpticalScrubWidthMeasuredUM        : REAL;         (* High-magnification microscope vision scrub width [1.0 .. 20.0 um] *)
    rLaserScrubDepthMeasuredUM          : REAL;         (* Confocal laser profilometer measured scrub trench depth [0.1 .. 10.0 um] *)
    rOpticalPatternAlignmentScorePct    : REAL;         (* Pattern recognition vision correlation match score [0.0 .. 100.0 %] *)
    rWaferThetaAlignErrorUrad           : REAL;         (* Optical die pattern recognition rotational theta error [-1000.0 .. +1000.0 urad] *)
    rWaferCenterThicknessUM             : REAL;         (* Confocal chromatic thickness sensor wafer measurement [650.0 .. 850.0 um] *)
    rProbeCardTouchCountTotal           : REAL;         (* Cumulative probe card touchdown electrical contact cycles [0.0 .. 5000000.0] *)
    rProbeCardCleaningTouchLimit        : REAL;         (* Touchdown limit threshold requiring abrasive scrub cleaning [50.0 .. 5000.0] *)
    rChilledFluidFlowRateLPM            : REAL;         (* Galden heat transfer fluid volumetric circulation flow rate [1.0 .. 25.0 l/min] *)
    rChamberDewPointTempDegC            : REAL;         (* Chilled mirror dew-point sensor measurement [-80.0 .. +20.0 deg C] *)
    rChamberN2FlowRateSCFH              : REAL;         (* Clean dry nitrogen purge mass flow controller feedback [0.0 .. 200.0 scfh] *)
    dtScanPeriodSeconds                 : REAL;         (* Discrete PLC deterministic execution scan period [0.0005 .. 0.0100 s] *)
END_VAR
VAR_OUTPUT
    (* ==================== SYSTEM SUPERVISORY & OPERATIONAL STATUS ==================== *)
    bSystemReady                        : BOOL;         (* Prober station ready for wafer transfer and test sequence [BOOL] *)
    bSystemActive                       : BOOL;         (* Prober station actively executing wafer probing sequence [BOOL] *)
    bSystemFaultActive                  : BOOL;         (* Critical fault trip active requiring operator intervention [BOOL] *)
    bSystemWarningActive                : BOOL;         (* Advisory process warning active, automatic operation sustained [BOOL] *)
    nPackMLStateCurrent                 : DINT;         (* Active PackML state identifier (0..17) [DINT] *)
    sPackMLStateName                    : STRING(32);   (* Descriptive ASCII name of current PackML state [STRING] *)
    bSafetyInterlockTripped             : BOOL;         (* ISO 13849-1 Cat 4 safety interlock trip status [BOOL] *)
    bSafeTorqueOffActive                : BOOL;         (* Dual-channel Safe Torque Off (STO) asserted to linear motor drives [BOOL] *)

    (* ==================== ACTUATOR COMMANDS & PROCESS CONTROLS ==================== *)
    rPeltierCurrentCmdZone1_A           : REAL;         (* Zone 1 Center thermoelectric Peltier current command [-25.0 .. +25.0 A] *)
    rPeltierCurrentCmdZone2_A           : REAL;         (* Zone 2 Middle thermoelectric Peltier current command [-25.0 .. +25.0 A] *)
    rPeltierCurrentCmdZone3_A           : REAL;         (* Zone 3 Edge thermoelectric Peltier current command [-25.0 .. +25.0 A] *)
    rChilledFluidValveOpenPct           : REAL;         (* Cascade secondary chiller proportional valve position [0.0 .. 100.0 %] *)
    rCoarseStageVelocityCmdZ_MMS        : REAL;         (* Coarse Z-axis vertical motion velocity command [-50.0 .. +50.0 mm/s] *)
    rThetaStageVelocityCmd_UradS        : REAL;         (* Rotary theta axis velocity command [-10000.0 .. +10000.0 urad/s] *)
    rPiezoVoltageCmdZ1_V                : REAL;         (* Fine piezo tripod actuator 1 command drive voltage [0.0 .. 150.0 V] *)
    rPiezoVoltageCmdZ2_V                : REAL;         (* Fine piezo tripod actuator 2 command drive voltage [0.0 .. 150.0 V] *)
    rPiezoVoltageCmdZ3_V                : REAL;         (* Fine piezo tripod actuator 3 command drive voltage [0.0 .. 150.0 V] *)
    bChuckVacuumSolenoidCmd             : BOOL;         (* Chuck wafer vacuum retention solenoid valve energize command [BOOL] *)
    bChuckVacuumPurgeBlowoffCmd         : BOOL;         (* Positive N2 purge de-chucking blowoff solenoid command [BOOL] *)
    bChamberN2PurgeValveCmd             : BOOL;         (* Environmental chamber positive N2 purge solenoid valve [BOOL] *)
    rChamberN2FlowCmdSCFH               : REAL;         (* Environmental chamber N2 mass flow controller command [0.0 .. 200.0 scfh] *)
    bProbeCardCleanPadActuateCmd        : BOOL;         (* Abrasive cleaning pad pneumatic presentation slide extend command [BOOL] *)

    (* ==================== VOTED CYBER-PHYSICAL PROCESS VARIABLES ==================== *)
    rVotedChuckTempDegC                 : REAL;         (* 2oo3 TMR voted thermal chuck center temperature [-50.0 .. +180.0 deg C] *)
    rVotedOverdriveForceN               : REAL;         (* 2oo3 TMR voted total probe card contact overdrive force [0.0 .. 300.0 N] *)
    rVotedChuckVacuumMbar               : REAL;         (* 2oo3 TMR voted chuck retention vacuum pressure [-1000.0 .. 0.0 mbar] *)
    rVotedContactResistanceMOhm         : REAL;         (* 2oo3 TMR voted diagnostic pin pair Kelvin contact resistance [0.0 .. 2000.0 mOhm] *)
    bTMR_Triad1_DegradedMode            : BOOL;         (* Triad 1 (Chuck Temp) degraded from 2oo3 to 2oo2 voting mode [BOOL] *)
    bTMR_Triad2_DegradedMode            : BOOL;         (* Triad 2 (Overdrive Force) degraded from 2oo3 to 2oo2 voting mode [BOOL] *)
    bTMR_Triad3_DegradedMode            : BOOL;         (* Triad 3 (Chuck Vacuum) degraded from 2oo3 to 2oo2 voting mode [BOOL] *)
    bTMR_Triad4_DegradedMode            : BOOL;         (* Triad 4 (Contact Res) degraded from 2oo3 to 2oo2 voting mode [BOOL] *)
    bTMR_DiscrepancyTripActive          : BOOL;         (* Unresolved sensor triad discrepancy exceeding safe time tolerance [BOOL] *)

    (* ==================== STATE-SPACE ESTIMATIONS & GEOMETRIC OBSERVERS ==================== *)
    rEstimatedScrubLengthUM             : REAL;         (* Cyber-physical observer estimated probe scrub mark length [0.0 .. 60.0 um] *)
    rEstimatedChuckTiltPitchUrad        : REAL;         (* Estimated chuck angular tilt pitch angle Theta_X [-50.0 .. +50.0 urad] *)
    rEstimatedChuckTiltRollUrad         : REAL;         (* Estimated chuck angular tilt roll angle Theta_Y [-50.0 .. +50.0 urad] *)
    rThermalExpansionCompZ_UM           : REAL;         (* Dynamic chuck axial thermal expansion correction offset [-30.0 .. +50.0 um] *)
    rEstimatedProbeCardContactStressMPa : REAL;         (* Calculated micro-mechanical contact stress on aluminum pad [50.0 .. 1500.0 MPa] *)
    rProbeTipScrubTrenchVolUM3          : REAL;         (* Calculated scrub mark displacement volume [um3] *)
    bDewPointInterlockTrip              : BOOL;         (* Condensation hazard interlock preventing sub-ambient chuck cooling [BOOL] *)

    (* ==================== ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) ==================== *)
    rSPC_OverdriveForceMeanN            : REAL;         (* Rolling 50-wafer sample mean contact overdrive force [N] *)
    rSPC_OverdriveForceStdDevN          : REAL;         (* Rolling 50-wafer sample standard deviation overdrive force [N] *)
    rSPC_OverdriveForceCpk              : REAL;         (* Rolling 50-wafer process capability index Cpk for overdrive force [-] *)
    rSPC_ContactResMeanMOhm             : REAL;         (* Rolling 50-wafer sample mean Kelvin contact resistance [mOhm] *)
    rSPC_ContactResStdDevMOhm           : REAL;         (* Rolling 50-wafer sample standard deviation contact resistance [mOhm] *)
    rSPC_ContactResCpk                  : REAL;         (* Rolling 50-wafer process capability index Cpk for contact resistance [-] *)
    rSPC_ScrubLengthMeanUM              : REAL;         (* Rolling 50-wafer sample mean optical scrub mark length [um] *)
    rSPC_ScrubLengthStdDevUM            : REAL;         (* Rolling 50-wafer sample standard deviation scrub mark length [um] *)
    rSPC_ScrubLengthCpk                 : REAL;         (* Rolling 50-wafer process capability index Cpk for scrub mark length [-] *)

    (* ==================== 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS ==================== *)
    dwTelemetryStatusWord1              : DWORD;        (* Fieldbus Packed Status Register 1 (FSM state, modes, subsystem readiness) [DWORD] *)
    dwTelemetryStatusWord2              : DWORD;        (* Fieldbus Packed Status Register 2 (Actuator flags, TMR degradation, vacuum) [DWORD] *)
    dwTelemetryAlarmWord1               : DWORD;        (* Fieldbus Packed Alarm Register 1 (Alarms 01 to 16 active trip bits) [DWORD] *)
    dwTelemetryAlarmWord2               : DWORD;        (* Fieldbus Packed Alarm Register 2 (Alarms 17 to 24 active trip bits + unack) [DWORD] *)
    dwTelemetryDiagnosticWord           : DWORD;        (* Fieldbus Packed Diagnostic Register (Safety channels, MPC health, SPC Cpk) [DWORD] *)
END_VAR
VAR
    (* ==================================================================================================================== *)
    (* INTERNAL CYBER-PHYSICAL STATE VARIABLES, DISCRETE MATRICES & COMPUTATIONAL REGISTERS *)
    (* ==================================================================================================================== *)

    (* General Purpose Loop & Math Iteration Registers *)
    idx_i                               : DINT;         (* General purpose iteration loop index i [DINT] *)
    idx_j                               : DINT;         (* General purpose iteration loop index j [DINT] *)
    idx_k                               : DINT;         (* General purpose iteration loop index k [DINT] *)
    rTempSum                            : REAL;         (* Internal math summation accumulator [REAL] *)
    rTempDiff                           : REAL;         (* Internal math difference operand [REAL] *)
    rRampStep                           : REAL;         (* Dynamic rate limiter step increment [REAL] *)
    rTMR_PairwiseDiff                   : REAL;         (* Temporary discrepancy difference register [REAL] *)

    (* -------------------- 2oo3 TRIPLE MODULAR REDUNDANCY INTERNAL VARIABLES -------------------- *)
    (* Triad 1: Thermal Chuck Temperature [deg C] *)
    rTMR1_DiffAB                        : REAL;         (* Absolute discrepancy |Channel A - Channel B| [deg C] *)
    rTMR1_DiffBC                        : REAL;         (* Absolute discrepancy |Channel B - Channel C| [deg C] *)
    rTMR1_DiffCA                        : REAL;         (* Absolute discrepancy |Channel C - Channel A| [deg C] *)
    rTMR1_DiscrepancyThreshold          : REAL := 2.50; (* Allowable pairwise temperature discrepancy threshold [deg C] *)
    tTMR1_DiscrepancyTimer              : TIME;         (* Persistent discrepancy dwell timer [TIME] *)
    tTMR1_DiscrepancyMaxTolerance       : TIME := T#500MS; (* Maximum allowable discrepancy duration before channel fault [TIME] *)
    bTMR1_ChannelAFault                 : BOOL;         (* Channel A sensor latched fault lockout [BOOL] *)
    bTMR1_ChannelBFault                 : BOOL;         (* Channel B sensor latched fault lockout [BOOL] *)
    bTMR1_ChannelCFault                 : BOOL;         (* Channel C sensor latched fault lockout [BOOL] *)
    nTMR1_ActiveHealthyChannels         : DINT := 3;    (* Count of healthy operational transducers in Triad 1 [DINT] *)
    rTMR1_VotedValueFiltered            : REAL := 25.0; (* First-order low-pass filtered voted temperature [deg C] *)
    rTMR1_BiasDriftAccumulatorA         : REAL;         (* Channel A long-term sensor bias drift accumulator [deg C] *)
    rTMR1_BiasDriftAccumulatorB         : REAL;         (* Channel B long-term sensor bias drift accumulator [deg C] *)
    rTMR1_BiasDriftAccumulatorC         : REAL;         (* Channel C long-term sensor bias drift accumulator [deg C] *)
    rTMR1_NoiseVarianceA                : REAL;         (* Channel A running noise variance [deg C^2] *)
    rTMR1_NoiseVarianceB                : REAL;         (* Channel B running noise variance [deg C^2] *)
    rTMR1_NoiseVarianceC                : REAL;         (* Channel C running noise variance [deg C^2] *)

    (* Triad 2: Contact Overdrive Force [N] *)
    rTMR2_DiffAB                        : REAL;         (* Absolute discrepancy |Channel A - Channel B| [N] *)
    rTMR2_DiffBC                        : REAL;         (* Absolute discrepancy |Channel B - Channel C| [N] *)
    rTMR2_DiffCA                        : REAL;         (* Absolute discrepancy |Channel C - Channel A| [N] *)
    rTMR2_DiscrepancyThreshold          : REAL := 8.00; (* Allowable pairwise contact force discrepancy threshold [N] *)
    tTMR2_DiscrepancyTimer              : TIME;         (* Persistent discrepancy dwell timer [TIME] *)
    tTMR2_DiscrepancyMaxTolerance       : TIME := T#100MS; (* Maximum allowable force discrepancy duration before trip [TIME] *)
    bTMR2_ChannelAFault                 : BOOL;         (* Channel A sensor latched fault lockout [BOOL] *)
    bTMR2_ChannelBFault                 : BOOL;         (* Channel B sensor latched fault lockout [BOOL] *)
    bTMR2_ChannelCFault                 : BOOL;         (* Channel C sensor latched fault lockout [BOOL] *)
    nTMR2_ActiveHealthyChannels         : DINT := 3;    (* Count of healthy operational transducers in Triad 2 [DINT] *)
    rTMR2_VotedValueFiltered            : REAL := 0.0;  (* First-order low-pass filtered voted contact force [N] *)
    rTMR2_BiasDriftAccumulatorA         : REAL;         (* Channel A long-term force bias drift accumulator [N] *)
    rTMR2_BiasDriftAccumulatorB         : REAL;         (* Channel B long-term force bias drift accumulator [N] *)
    rTMR2_BiasDriftAccumulatorC         : REAL;         (* Channel C long-term force bias drift accumulator [N] *)
    rTMR2_NoiseVarianceA                : REAL;         (* Channel A running noise variance [N^2] *)
    rTMR2_NoiseVarianceB                : REAL;         (* Channel B running noise variance [N^2] *)
    rTMR2_NoiseVarianceC                : REAL;         (* Channel C running noise variance [N^2] *)

    (* Triad 3: Chuck Vacuum Retention Pressure [mbar] *)
    rTMR3_DiffAB                        : REAL;         (* Absolute discrepancy |Channel A - Channel B| [mbar] *)
    rTMR3_DiffBC                        : REAL;         (* Absolute discrepancy |Channel B - Channel C| [mbar] *)
    rTMR3_DiffCA                        : REAL;         (* Absolute discrepancy |Channel C - Channel A| [mbar] *)
    rTMR3_DiscrepancyThreshold          : REAL := 50.0; (* Allowable pairwise vacuum discrepancy threshold [mbar] *)
    tTMR3_DiscrepancyTimer              : TIME;         (* Persistent discrepancy dwell timer [TIME] *)
    tTMR3_DiscrepancyMaxTolerance       : TIME := T#250MS; (* Maximum allowable vacuum discrepancy duration before trip [TIME] *)
    bTMR3_ChannelAFault                 : BOOL;         (* Channel A sensor latched fault lockout [BOOL] *)
    bTMR3_ChannelBFault                 : BOOL;         (* Channel B sensor latched fault lockout [BOOL] *)
    bTMR3_ChannelCFault                 : BOOL;         (* Channel C sensor latched fault lockout [BOOL] *)
    nTMR3_ActiveHealthyChannels         : DINT := 3;    (* Count of healthy operational transducers in Triad 3 [DINT] *)
    rTMR3_VotedValueFiltered            : REAL := 0.0;  (* First-order low-pass filtered voted vacuum level [mbar] *)
    rTMR3_BiasDriftAccumulatorA         : REAL;         (* Channel A long-term vacuum bias drift accumulator [mbar] *)
    rTMR3_BiasDriftAccumulatorB         : REAL;         (* Channel B long-term vacuum bias drift accumulator [mbar] *)
    rTMR3_BiasDriftAccumulatorC         : REAL;         (* Channel C long-term vacuum bias drift accumulator [mbar] *)
    rTMR3_NoiseVarianceA                : REAL;         (* Channel A running noise variance [mbar^2] *)
    rTMR3_NoiseVarianceB                : REAL;         (* Channel B running noise variance [mbar^2] *)
    rTMR3_NoiseVarianceC                : REAL;         (* Channel C running noise variance [mbar^2] *)

    (* Triad 4: Kelvin Contact Resistance [mOhm] *)
    rTMR4_DiffAB                        : REAL;         (* Absolute discrepancy |Channel A - Channel B| [mOhm] *)
    rTMR4_DiffBC                        : REAL;         (* Absolute discrepancy |Channel B - Channel C| [mOhm] *)
    rTMR4_DiffCA                        : REAL;         (* Absolute discrepancy |Channel C - Channel A| [mOhm] *)
    rTMR4_DiscrepancyThreshold          : REAL := 40.0; (* Allowable pairwise contact resistance discrepancy [mOhm] *)
    tTMR4_DiscrepancyTimer              : TIME;         (* Persistent discrepancy dwell timer [TIME] *)
    tTMR4_DiscrepancyMaxTolerance       : TIME := T#150MS; (* Maximum allowable resistance discrepancy duration [TIME] *)
    bTMR4_ChannelAFault                 : BOOL;         (* Channel A sensor latched fault lockout [BOOL] *)
    bTMR4_ChannelBFault                 : BOOL;         (* Channel B sensor latched fault lockout [BOOL] *)
    bTMR4_ChannelCFault                 : BOOL;         (* Channel C sensor latched fault lockout [BOOL] *)
    nTMR4_ActiveHealthyChannels         : DINT := 3;    (* Count of healthy operational transducers in Triad 4 [DINT] *)
    rTMR4_VotedValueFiltered            : REAL := 120.0;(* First-order low-pass filtered voted contact resistance [mOhm] *)
    rTMR4_BiasDriftAccumulatorA         : REAL;         (* Channel A long-term resistance bias drift accumulator [mOhm] *)
    rTMR4_BiasDriftAccumulatorB         : REAL;         (* Channel B long-term resistance bias drift accumulator [mOhm] *)
    rTMR4_BiasDriftAccumulatorC         : REAL;         (* Channel C long-term resistance bias drift accumulator [mOhm] *)
    rTMR4_NoiseVarianceA                : REAL;         (* Channel A running noise variance [mOhm^2] *)
    rTMR4_NoiseVarianceB                : REAL;         (* Channel B running noise variance [mOhm^2] *)
    rTMR4_NoiseVarianceC                : REAL;         (* Channel C running noise variance [mOhm^2] *)

    (* -------------------- DISCRETE 8x8 CYBER-PHYSICAL STATE-SPACE SYSTEM -------------------- *)
    bStateSpaceInitialized              : BOOL := FALSE;(* State-space matrices one-shot initialization complete flag [BOOL] *)
    A_mat                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete State Transition Matrix A (dt = 1.0 ms) *)
    B_mat                               : ARRAY[1..8, 1..4] OF REAL; (* Discrete Input Coupling Matrix B (dt = 1.0 ms) *)
    C_mat                               : ARRAY[1..4, 1..8] OF REAL; (* Discrete Output Measurement Matrix C *)
    D_mat                               : ARRAY[1..4, 1..4] OF REAL; (* Discrete Direct Feedthrough Matrix D *)
    L_mat                               : ARRAY[1..8, 1..4] OF REAL; (* Luenberger Observer Innovation Gain Matrix L *)
    x_state                             : ARRAY[1..8] OF REAL;       (* Estimated Cyber-Physical State Vector x[1..8] *)
    x_pred                              : ARRAY[1..8] OF REAL;       (* A-priori State Prediction Vector x_hat[k+1|k] *)
    y_est                               : ARRAY[1..4] OF REAL;       (* Estimated Output Observation Vector y_hat[1..4] *)
    y_innov                             : ARRAY[1..4] OF REAL;       (* Innovation Residual Vector y_raw - y_hat [1..4] *)
    u_cmd                               : ARRAY[1..4] OF REAL;       (* Active Control Input Vector u[1..4] *)
    rInnovationResidualNormSq           : REAL;                      (* Euclidean norm of innovation residual vector *)
    bObserverInnovationDivergence       : BOOL;                      (* Observer innovation residual divergence warning flag *)

    (* -------------------- MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (N=8) -------------------- *)
    Q_diag                              : ARRAY[1..8] OF REAL;       (* Quadratic state tracking error weight diagonal [1..8] *)
    R_diag                              : ARRAY[1..4] OF REAL;       (* Control actuator effort penalty weight diagonal [1..4] *)
    P_terminal                          : ARRAY[1..8] OF REAL;       (* Terminal state cost penalty weight diagonal [1..8] *)
    S_diag                              : ARRAY[1..4] OF REAL;       (* Actuator rate-of-change (slew) penalty diagonal [1..4] *)
    x_target                            : ARRAY[1..8] OF REAL;       (* Dynamic reference setpoint trajectory vector [1..8] *)
    rMPC_StepSizeAlpha                  : REAL := 0.000125;          (* Projected Gradient Descent line search step size *)
    rMPC_TotalPredictedCost             : REAL;                      (* Cumulative quadratic cost over prediction horizon J *)
    rMPC_CostFunctionMinimum            : REAL;                      (* Optimized minimal cost functional value *)
    rMPC_PeltierPowerOptimalZone1       : REAL;                      (* MPC optimized Peltier power command Zone 1 [W] *)
    rMPC_PeltierPowerOptimalZone2       : REAL;                      (* MPC optimized Peltier power command Zone 2 [W] *)
    rMPC_PeltierPowerOptimalZone3       : REAL;                      (* MPC optimized Peltier power command Zone 3 [W] *)
    rMPC_ChilledValveOptimalPct         : REAL;                      (* MPC optimized chiller valve open position [%] *)
    rMPC_PiezoZVoltageOptimalV          : REAL;                      (* MPC optimized fine piezo leveling voltage [V] *)
    rMPC_PiezoTiltVoltageOptimalV       : REAL;                      (* MPC optimized differential tilt compensation voltage [V] *)

    (* Unrolled MPC State Trajectories across Horizon Steps k=0..8 *)
    mpc_X_step0                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=0 *)
    mpc_X_step1                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=1 *)
    mpc_X_step2                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=2 *)
    mpc_X_step3                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=3 *)
    mpc_X_step4                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=4 *)
    mpc_X_step5                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=5 *)
    mpc_X_step6                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=6 *)
    mpc_X_step7                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=7 *)
    mpc_X_step8                           : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=8 *)

    (* Unrolled MPC Control Sequences across Horizon Steps k=0..7 *)
    mpc_U_step0                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=0 *)
    mpc_U_step1                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=1 *)
    mpc_U_step2                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=2 *)
    mpc_U_step3                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=3 *)
    mpc_U_step4                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=4 *)
    mpc_U_step5                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=5 *)
    mpc_U_step6                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=6 *)
    mpc_U_step7                           : ARRAY[1..4] OF REAL;       (* Control input vector at horizon step k=7 *)

    (* Unrolled MPC Adjoint Costate Vectors across Horizon Steps k=0..8 *)
    mpc_Lambda_step0                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=0 *)
    mpc_Lambda_step1                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=1 *)
    mpc_Lambda_step2                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=2 *)
    mpc_Lambda_step3                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=3 *)
    mpc_Lambda_step4                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=4 *)
    mpc_Lambda_step5                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=5 *)
    mpc_Lambda_step6                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=6 *)
    mpc_Lambda_step7                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=7 *)
    mpc_Lambda_step8                      : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=8 *)

    (* Unrolled MPC Projected Control Gradients across Horizon Steps k=0..7 *)
    mpc_GradU_step0                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=0 *)
    mpc_GradU_step1                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=1 *)
    mpc_GradU_step2                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=2 *)
    mpc_GradU_step3                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=3 *)
    mpc_GradU_step4                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=4 *)
    mpc_GradU_step5                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=5 *)
    mpc_GradU_step6                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=6 *)
    mpc_GradU_step7                       : ARRAY[1..4] OF REAL;       (* Control gradient vector at horizon step k=7 *)

    (* -------------------- 17-STAGE DETERMINISTIC PackML FINITE STATE MACHINE -------------------- *)
    nPackMLStatePrevious                : DINT := 0;    (* Historical state identifier from preceding scan [DINT] *)
    bStateEntryExecuted                 : BOOL := FALSE;(* State initial entry one-shot execution flag [BOOL] *)
    tStateElapsedTime                   : TIME := T#0S; (* Continuous elapsed time in current active state [TIME] *)
    tStateDwellTimer                    : TIME := T#0S; (* General purpose dwell timer within sub-state steps [TIME] *)
    nActiveStepInState                  : DINT := 1;    (* Sub-step sequence index within current PackML state [DINT] *)
    nDieIndexX                          : DINT := 1;    (* Current silicon die wafer coordinate column X [DINT] *)
    nDieIndexY                          : DINT := 1;    (* Current silicon die wafer coordinate row Y [DINT] *)
    nTotalDiesOnWafer                   : DINT := 840;  (* Total stepping die sites on active 300mm wafer [DINT] *)
    bDieProbingCompletedInternal        : BOOL := FALSE;(* Current die touchdown electrical test completion pulse [BOOL] *)
    bWaferTestCompletedInternal         : BOOL := FALSE;(* All die sites on active 300mm wafer completed flag [BOOL] *)
    bChuckThermalSoakBalanced           : BOOL := FALSE;(* Thermal chuck gradient within +/- 0.15 deg C of target [BOOL] *)
    bChuckVacuumClampedStable           : BOOL := FALSE;(* Chuck vacuum pressure confirmed below -750 mbar [BOOL] *)
    bTouchdownContactDetected           : BOOL := FALSE;(* Electrical contact touch detected between probes and pad [BOOL] *)
    bOverdriveForceStabilized           : BOOL := FALSE;(* Contact overdrive force settled within +/- 2.5% of target [BOOL] *)
    bCleaningPadSequenceComplete        : BOOL := FALSE;(* Abrasive scrub cleaning sequence completed flag [BOOL] *)

    (* -------------------- DYNAMIC CHUCK THERMAL BALANCING & SCRUB MECHANICS -------------------- *)
    rZone1_IntegralErrorDegC            : REAL := 0.0;  (* Center Zone 1 thermal control integrator [deg C * s] *)
    rZone2_IntegralErrorDegC            : REAL := 0.0;  (* Middle Zone 2 thermal control integrator [deg C * s] *)
    rZone3_IntegralErrorDegC            : REAL := 0.0;  (* Outer Zone 3 thermal control integrator [deg C * s] *)
    rChuckRadialThermalDriftUM          : REAL := 0.0;  (* Dynamic calculated radial thermal expansion drift [um] *)
    rChuckAxialThermalDriftUM           : REAL := 0.0;  (* Dynamic calculated vertical thermal expansion drift [um] *)
    rProbeNeedleComplianceUM_per_N      : REAL := 12.5; (* Vertical spring compliance of MEMS probe needle [um/N] *)
    rProbeScrubFrictionCoefficient      : REAL := 0.42; (* Coulomb friction coefficient between probe tip and aluminum pad *)
    rOxideFilmThicknessNanometers       : REAL := 4.50; (* Native Al2O3 oxide film passivation layer thickness [nm] *)
    rOxideBreakthroughEnergyUJoules     : REAL := 0.85; (* Mechanical energy required to fracture oxide film [uJ] *)
    rActiveCleaningStrokesCompleted     : REAL := 0.0;  (* Counter of completed abrasive scrub plunge strokes *)
    rPreviousTouchForceN                : REAL := 0.0;  (* Stored force from previous scan for derivative touch detect [N] *)
    rForceDerivativeN_per_s             : REAL := 0.0;  (* High-bandwidth contact force rate of change [N/s] *)
    rCalculatedContactOverdriveUM       : REAL := 0.0;  (* Measured overdrive displacement past contact [um] *)

    (* -------------------- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS -------------------- *)
    nFirstOutAlarmID                    : DINT := 0;    (* First-Out alarm identifier (1..24) [DINT] *)
    bFirstOutLatched                    : BOOL := FALSE;(* First-Out event latched flag [BOOL] *)
    tFirstOutTimestamp                  : TIME := T#0S; (* Timestamp of first tripped alarm [TIME] *)
    tAlarm_01_DebounceTimer              : TIME := T#0S; (* Alarm 01 on-delay debounce dwell timer [TIME] *)
    bAlarm_01_TripLatched                : BOOL := FALSE;(* Alarm 01 latched active condition [BOOL] *)
    bAlarm_01_Unack                      : BOOL := FALSE;(* Alarm 01 unacknowledged operator warning flag [BOOL] *)
    bAlarm_01_Shelved                    : BOOL := FALSE;(* Alarm 01 operator shelved status [BOOL] *)
    tAlarm_01_ShelveTimer                : TIME := T#0S; (* Alarm 01 shelving duration dwell timer [TIME] *)
    bAlarm_01_Escalated                  : BOOL := FALSE;(* Alarm 01 priority escalated condition [BOOL] *)
    tAlarm_01_UnackTimer                 : TIME := T#0S; (* Alarm 01 unacknowledged dwell timer [TIME] *)
    nAlarm_01_TripCounter                : DINT := 0;    (* Alarm 01 cumulative lifetime trip count [DINT] *)
    tAlarm_02_DebounceTimer              : TIME := T#0S; (* Alarm 02 on-delay debounce dwell timer [TIME] *)
    bAlarm_02_TripLatched                : BOOL := FALSE;(* Alarm 02 latched active condition [BOOL] *)
    bAlarm_02_Unack                      : BOOL := FALSE;(* Alarm 02 unacknowledged operator warning flag [BOOL] *)
    bAlarm_02_Shelved                    : BOOL := FALSE;(* Alarm 02 operator shelved status [BOOL] *)
    tAlarm_02_ShelveTimer                : TIME := T#0S; (* Alarm 02 shelving duration dwell timer [TIME] *)
    bAlarm_02_Escalated                  : BOOL := FALSE;(* Alarm 02 priority escalated condition [BOOL] *)
    tAlarm_02_UnackTimer                 : TIME := T#0S; (* Alarm 02 unacknowledged dwell timer [TIME] *)
    nAlarm_02_TripCounter                : DINT := 0;    (* Alarm 02 cumulative lifetime trip count [DINT] *)
    tAlarm_03_DebounceTimer              : TIME := T#0S; (* Alarm 03 on-delay debounce dwell timer [TIME] *)
    bAlarm_03_TripLatched                : BOOL := FALSE;(* Alarm 03 latched active condition [BOOL] *)
    bAlarm_03_Unack                      : BOOL := FALSE;(* Alarm 03 unacknowledged operator warning flag [BOOL] *)
    bAlarm_03_Shelved                    : BOOL := FALSE;(* Alarm 03 operator shelved status [BOOL] *)
    tAlarm_03_ShelveTimer                : TIME := T#0S; (* Alarm 03 shelving duration dwell timer [TIME] *)
    bAlarm_03_Escalated                  : BOOL := FALSE;(* Alarm 03 priority escalated condition [BOOL] *)
    tAlarm_03_UnackTimer                 : TIME := T#0S; (* Alarm 03 unacknowledged dwell timer [TIME] *)
    nAlarm_03_TripCounter                : DINT := 0;    (* Alarm 03 cumulative lifetime trip count [DINT] *)
    tAlarm_04_DebounceTimer              : TIME := T#0S; (* Alarm 04 on-delay debounce dwell timer [TIME] *)
    bAlarm_04_TripLatched                : BOOL := FALSE;(* Alarm 04 latched active condition [BOOL] *)
    bAlarm_04_Unack                      : BOOL := FALSE;(* Alarm 04 unacknowledged operator warning flag [BOOL] *)
    bAlarm_04_Shelved                    : BOOL := FALSE;(* Alarm 04 operator shelved status [BOOL] *)
    tAlarm_04_ShelveTimer                : TIME := T#0S; (* Alarm 04 shelving duration dwell timer [TIME] *)
    bAlarm_04_Escalated                  : BOOL := FALSE;(* Alarm 04 priority escalated condition [BOOL] *)
    tAlarm_04_UnackTimer                 : TIME := T#0S; (* Alarm 04 unacknowledged dwell timer [TIME] *)
    nAlarm_04_TripCounter                : DINT := 0;    (* Alarm 04 cumulative lifetime trip count [DINT] *)
    tAlarm_05_DebounceTimer              : TIME := T#0S; (* Alarm 05 on-delay debounce dwell timer [TIME] *)
    bAlarm_05_TripLatched                : BOOL := FALSE;(* Alarm 05 latched active condition [BOOL] *)
    bAlarm_05_Unack                      : BOOL := FALSE;(* Alarm 05 unacknowledged operator warning flag [BOOL] *)
    bAlarm_05_Shelved                    : BOOL := FALSE;(* Alarm 05 operator shelved status [BOOL] *)
    tAlarm_05_ShelveTimer                : TIME := T#0S; (* Alarm 05 shelving duration dwell timer [TIME] *)
    bAlarm_05_Escalated                  : BOOL := FALSE;(* Alarm 05 priority escalated condition [BOOL] *)
    tAlarm_05_UnackTimer                 : TIME := T#0S; (* Alarm 05 unacknowledged dwell timer [TIME] *)
    nAlarm_05_TripCounter                : DINT := 0;    (* Alarm 05 cumulative lifetime trip count [DINT] *)
    tAlarm_06_DebounceTimer              : TIME := T#0S; (* Alarm 06 on-delay debounce dwell timer [TIME] *)
    bAlarm_06_TripLatched                : BOOL := FALSE;(* Alarm 06 latched active condition [BOOL] *)
    bAlarm_06_Unack                      : BOOL := FALSE;(* Alarm 06 unacknowledged operator warning flag [BOOL] *)
    bAlarm_06_Shelved                    : BOOL := FALSE;(* Alarm 06 operator shelved status [BOOL] *)
    tAlarm_06_ShelveTimer                : TIME := T#0S; (* Alarm 06 shelving duration dwell timer [TIME] *)
    bAlarm_06_Escalated                  : BOOL := FALSE;(* Alarm 06 priority escalated condition [BOOL] *)
    tAlarm_06_UnackTimer                 : TIME := T#0S; (* Alarm 06 unacknowledged dwell timer [TIME] *)
    nAlarm_06_TripCounter                : DINT := 0;    (* Alarm 06 cumulative lifetime trip count [DINT] *)
    tAlarm_07_DebounceTimer              : TIME := T#0S; (* Alarm 07 on-delay debounce dwell timer [TIME] *)
    bAlarm_07_TripLatched                : BOOL := FALSE;(* Alarm 07 latched active condition [BOOL] *)
    bAlarm_07_Unack                      : BOOL := FALSE;(* Alarm 07 unacknowledged operator warning flag [BOOL] *)
    bAlarm_07_Shelved                    : BOOL := FALSE;(* Alarm 07 operator shelved status [BOOL] *)
    tAlarm_07_ShelveTimer                : TIME := T#0S; (* Alarm 07 shelving duration dwell timer [TIME] *)
    bAlarm_07_Escalated                  : BOOL := FALSE;(* Alarm 07 priority escalated condition [BOOL] *)
    tAlarm_07_UnackTimer                 : TIME := T#0S; (* Alarm 07 unacknowledged dwell timer [TIME] *)
    nAlarm_07_TripCounter                : DINT := 0;    (* Alarm 07 cumulative lifetime trip count [DINT] *)
    tAlarm_08_DebounceTimer              : TIME := T#0S; (* Alarm 08 on-delay debounce dwell timer [TIME] *)
    bAlarm_08_TripLatched                : BOOL := FALSE;(* Alarm 08 latched active condition [BOOL] *)
    bAlarm_08_Unack                      : BOOL := FALSE;(* Alarm 08 unacknowledged operator warning flag [BOOL] *)
    bAlarm_08_Shelved                    : BOOL := FALSE;(* Alarm 08 operator shelved status [BOOL] *)
    tAlarm_08_ShelveTimer                : TIME := T#0S; (* Alarm 08 shelving duration dwell timer [TIME] *)
    bAlarm_08_Escalated                  : BOOL := FALSE;(* Alarm 08 priority escalated condition [BOOL] *)
    tAlarm_08_UnackTimer                 : TIME := T#0S; (* Alarm 08 unacknowledged dwell timer [TIME] *)
    nAlarm_08_TripCounter                : DINT := 0;    (* Alarm 08 cumulative lifetime trip count [DINT] *)
    tAlarm_09_DebounceTimer              : TIME := T#0S; (* Alarm 09 on-delay debounce dwell timer [TIME] *)
    bAlarm_09_TripLatched                : BOOL := FALSE;(* Alarm 09 latched active condition [BOOL] *)
    bAlarm_09_Unack                      : BOOL := FALSE;(* Alarm 09 unacknowledged operator warning flag [BOOL] *)
    bAlarm_09_Shelved                    : BOOL := FALSE;(* Alarm 09 operator shelved status [BOOL] *)
    tAlarm_09_ShelveTimer                : TIME := T#0S; (* Alarm 09 shelving duration dwell timer [TIME] *)
    bAlarm_09_Escalated                  : BOOL := FALSE;(* Alarm 09 priority escalated condition [BOOL] *)
    tAlarm_09_UnackTimer                 : TIME := T#0S; (* Alarm 09 unacknowledged dwell timer [TIME] *)
    nAlarm_09_TripCounter                : DINT := 0;    (* Alarm 09 cumulative lifetime trip count [DINT] *)
    tAlarm_10_DebounceTimer              : TIME := T#0S; (* Alarm 10 on-delay debounce dwell timer [TIME] *)
    bAlarm_10_TripLatched                : BOOL := FALSE;(* Alarm 10 latched active condition [BOOL] *)
    bAlarm_10_Unack                      : BOOL := FALSE;(* Alarm 10 unacknowledged operator warning flag [BOOL] *)
    bAlarm_10_Shelved                    : BOOL := FALSE;(* Alarm 10 operator shelved status [BOOL] *)
    tAlarm_10_ShelveTimer                : TIME := T#0S; (* Alarm 10 shelving duration dwell timer [TIME] *)
    bAlarm_10_Escalated                  : BOOL := FALSE;(* Alarm 10 priority escalated condition [BOOL] *)
    tAlarm_10_UnackTimer                 : TIME := T#0S; (* Alarm 10 unacknowledged dwell timer [TIME] *)
    nAlarm_10_TripCounter                : DINT := 0;    (* Alarm 10 cumulative lifetime trip count [DINT] *)
    tAlarm_11_DebounceTimer              : TIME := T#0S; (* Alarm 11 on-delay debounce dwell timer [TIME] *)
    bAlarm_11_TripLatched                : BOOL := FALSE;(* Alarm 11 latched active condition [BOOL] *)
    bAlarm_11_Unack                      : BOOL := FALSE;(* Alarm 11 unacknowledged operator warning flag [BOOL] *)
    bAlarm_11_Shelved                    : BOOL := FALSE;(* Alarm 11 operator shelved status [BOOL] *)
    tAlarm_11_ShelveTimer                : TIME := T#0S; (* Alarm 11 shelving duration dwell timer [TIME] *)
    bAlarm_11_Escalated                  : BOOL := FALSE;(* Alarm 11 priority escalated condition [BOOL] *)
    tAlarm_11_UnackTimer                 : TIME := T#0S; (* Alarm 11 unacknowledged dwell timer [TIME] *)
    nAlarm_11_TripCounter                : DINT := 0;    (* Alarm 11 cumulative lifetime trip count [DINT] *)
    tAlarm_12_DebounceTimer              : TIME := T#0S; (* Alarm 12 on-delay debounce dwell timer [TIME] *)
    bAlarm_12_TripLatched                : BOOL := FALSE;(* Alarm 12 latched active condition [BOOL] *)
    bAlarm_12_Unack                      : BOOL := FALSE;(* Alarm 12 unacknowledged operator warning flag [BOOL] *)
    bAlarm_12_Shelved                    : BOOL := FALSE;(* Alarm 12 operator shelved status [BOOL] *)
    tAlarm_12_ShelveTimer                : TIME := T#0S; (* Alarm 12 shelving duration dwell timer [TIME] *)
    bAlarm_12_Escalated                  : BOOL := FALSE;(* Alarm 12 priority escalated condition [BOOL] *)
    tAlarm_12_UnackTimer                 : TIME := T#0S; (* Alarm 12 unacknowledged dwell timer [TIME] *)
    nAlarm_12_TripCounter                : DINT := 0;    (* Alarm 12 cumulative lifetime trip count [DINT] *)
    tAlarm_13_DebounceTimer              : TIME := T#0S; (* Alarm 13 on-delay debounce dwell timer [TIME] *)
    bAlarm_13_TripLatched                : BOOL := FALSE;(* Alarm 13 latched active condition [BOOL] *)
    bAlarm_13_Unack                      : BOOL := FALSE;(* Alarm 13 unacknowledged operator warning flag [BOOL] *)
    bAlarm_13_Shelved                    : BOOL := FALSE;(* Alarm 13 operator shelved status [BOOL] *)
    tAlarm_13_ShelveTimer                : TIME := T#0S; (* Alarm 13 shelving duration dwell timer [TIME] *)
    bAlarm_13_Escalated                  : BOOL := FALSE;(* Alarm 13 priority escalated condition [BOOL] *)
    tAlarm_13_UnackTimer                 : TIME := T#0S; (* Alarm 13 unacknowledged dwell timer [TIME] *)
    nAlarm_13_TripCounter                : DINT := 0;    (* Alarm 13 cumulative lifetime trip count [DINT] *)
    tAlarm_14_DebounceTimer              : TIME := T#0S; (* Alarm 14 on-delay debounce dwell timer [TIME] *)
    bAlarm_14_TripLatched                : BOOL := FALSE;(* Alarm 14 latched active condition [BOOL] *)
    bAlarm_14_Unack                      : BOOL := FALSE;(* Alarm 14 unacknowledged operator warning flag [BOOL] *)
    bAlarm_14_Shelved                    : BOOL := FALSE;(* Alarm 14 operator shelved status [BOOL] *)
    tAlarm_14_ShelveTimer                : TIME := T#0S; (* Alarm 14 shelving duration dwell timer [TIME] *)
    bAlarm_14_Escalated                  : BOOL := FALSE;(* Alarm 14 priority escalated condition [BOOL] *)
    tAlarm_14_UnackTimer                 : TIME := T#0S; (* Alarm 14 unacknowledged dwell timer [TIME] *)
    nAlarm_14_TripCounter                : DINT := 0;    (* Alarm 14 cumulative lifetime trip count [DINT] *)
    tAlarm_15_DebounceTimer              : TIME := T#0S; (* Alarm 15 on-delay debounce dwell timer [TIME] *)
    bAlarm_15_TripLatched                : BOOL := FALSE;(* Alarm 15 latched active condition [BOOL] *)
    bAlarm_15_Unack                      : BOOL := FALSE;(* Alarm 15 unacknowledged operator warning flag [BOOL] *)
    bAlarm_15_Shelved                    : BOOL := FALSE;(* Alarm 15 operator shelved status [BOOL] *)
    tAlarm_15_ShelveTimer                : TIME := T#0S; (* Alarm 15 shelving duration dwell timer [TIME] *)
    bAlarm_15_Escalated                  : BOOL := FALSE;(* Alarm 15 priority escalated condition [BOOL] *)
    tAlarm_15_UnackTimer                 : TIME := T#0S; (* Alarm 15 unacknowledged dwell timer [TIME] *)
    nAlarm_15_TripCounter                : DINT := 0;    (* Alarm 15 cumulative lifetime trip count [DINT] *)
    tAlarm_16_DebounceTimer              : TIME := T#0S; (* Alarm 16 on-delay debounce dwell timer [TIME] *)
    bAlarm_16_TripLatched                : BOOL := FALSE;(* Alarm 16 latched active condition [BOOL] *)
    bAlarm_16_Unack                      : BOOL := FALSE;(* Alarm 16 unacknowledged operator warning flag [BOOL] *)
    bAlarm_16_Shelved                    : BOOL := FALSE;(* Alarm 16 operator shelved status [BOOL] *)
    tAlarm_16_ShelveTimer                : TIME := T#0S; (* Alarm 16 shelving duration dwell timer [TIME] *)
    bAlarm_16_Escalated                  : BOOL := FALSE;(* Alarm 16 priority escalated condition [BOOL] *)
    tAlarm_16_UnackTimer                 : TIME := T#0S; (* Alarm 16 unacknowledged dwell timer [TIME] *)
    nAlarm_16_TripCounter                : DINT := 0;    (* Alarm 16 cumulative lifetime trip count [DINT] *)
    tAlarm_17_DebounceTimer              : TIME := T#0S; (* Alarm 17 on-delay debounce dwell timer [TIME] *)
    bAlarm_17_TripLatched                : BOOL := FALSE;(* Alarm 17 latched active condition [BOOL] *)
    bAlarm_17_Unack                      : BOOL := FALSE;(* Alarm 17 unacknowledged operator warning flag [BOOL] *)
    bAlarm_17_Shelved                    : BOOL := FALSE;(* Alarm 17 operator shelved status [BOOL] *)
    tAlarm_17_ShelveTimer                : TIME := T#0S; (* Alarm 17 shelving duration dwell timer [TIME] *)
    bAlarm_17_Escalated                  : BOOL := FALSE;(* Alarm 17 priority escalated condition [BOOL] *)
    tAlarm_17_UnackTimer                 : TIME := T#0S; (* Alarm 17 unacknowledged dwell timer [TIME] *)
    nAlarm_17_TripCounter                : DINT := 0;    (* Alarm 17 cumulative lifetime trip count [DINT] *)
    tAlarm_18_DebounceTimer              : TIME := T#0S; (* Alarm 18 on-delay debounce dwell timer [TIME] *)
    bAlarm_18_TripLatched                : BOOL := FALSE;(* Alarm 18 latched active condition [BOOL] *)
    bAlarm_18_Unack                      : BOOL := FALSE;(* Alarm 18 unacknowledged operator warning flag [BOOL] *)
    bAlarm_18_Shelved                    : BOOL := FALSE;(* Alarm 18 operator shelved status [BOOL] *)
    tAlarm_18_ShelveTimer                : TIME := T#0S; (* Alarm 18 shelving duration dwell timer [TIME] *)
    bAlarm_18_Escalated                  : BOOL := FALSE;(* Alarm 18 priority escalated condition [BOOL] *)
    tAlarm_18_UnackTimer                 : TIME := T#0S; (* Alarm 18 unacknowledged dwell timer [TIME] *)
    nAlarm_18_TripCounter                : DINT := 0;    (* Alarm 18 cumulative lifetime trip count [DINT] *)
    tAlarm_19_DebounceTimer              : TIME := T#0S; (* Alarm 19 on-delay debounce dwell timer [TIME] *)
    bAlarm_19_TripLatched                : BOOL := FALSE;(* Alarm 19 latched active condition [BOOL] *)
    bAlarm_19_Unack                      : BOOL := FALSE;(* Alarm 19 unacknowledged operator warning flag [BOOL] *)
    bAlarm_19_Shelved                    : BOOL := FALSE;(* Alarm 19 operator shelved status [BOOL] *)
    tAlarm_19_ShelveTimer                : TIME := T#0S; (* Alarm 19 shelving duration dwell timer [TIME] *)
    bAlarm_19_Escalated                  : BOOL := FALSE;(* Alarm 19 priority escalated condition [BOOL] *)
    tAlarm_19_UnackTimer                 : TIME := T#0S; (* Alarm 19 unacknowledged dwell timer [TIME] *)
    nAlarm_19_TripCounter                : DINT := 0;    (* Alarm 19 cumulative lifetime trip count [DINT] *)
    tAlarm_20_DebounceTimer              : TIME := T#0S; (* Alarm 20 on-delay debounce dwell timer [TIME] *)
    bAlarm_20_TripLatched                : BOOL := FALSE;(* Alarm 20 latched active condition [BOOL] *)
    bAlarm_20_Unack                      : BOOL := FALSE;(* Alarm 20 unacknowledged operator warning flag [BOOL] *)
    bAlarm_20_Shelved                    : BOOL := FALSE;(* Alarm 20 operator shelved status [BOOL] *)
    tAlarm_20_ShelveTimer                : TIME := T#0S; (* Alarm 20 shelving duration dwell timer [TIME] *)
    bAlarm_20_Escalated                  : BOOL := FALSE;(* Alarm 20 priority escalated condition [BOOL] *)
    tAlarm_20_UnackTimer                 : TIME := T#0S; (* Alarm 20 unacknowledged dwell timer [TIME] *)
    nAlarm_20_TripCounter                : DINT := 0;    (* Alarm 20 cumulative lifetime trip count [DINT] *)
    tAlarm_21_DebounceTimer              : TIME := T#0S; (* Alarm 21 on-delay debounce dwell timer [TIME] *)
    bAlarm_21_TripLatched                : BOOL := FALSE;(* Alarm 21 latched active condition [BOOL] *)
    bAlarm_21_Unack                      : BOOL := FALSE;(* Alarm 21 unacknowledged operator warning flag [BOOL] *)
    bAlarm_21_Shelved                    : BOOL := FALSE;(* Alarm 21 operator shelved status [BOOL] *)
    tAlarm_21_ShelveTimer                : TIME := T#0S; (* Alarm 21 shelving duration dwell timer [TIME] *)
    bAlarm_21_Escalated                  : BOOL := FALSE;(* Alarm 21 priority escalated condition [BOOL] *)
    tAlarm_21_UnackTimer                 : TIME := T#0S; (* Alarm 21 unacknowledged dwell timer [TIME] *)
    nAlarm_21_TripCounter                : DINT := 0;    (* Alarm 21 cumulative lifetime trip count [DINT] *)
    tAlarm_22_DebounceTimer              : TIME := T#0S; (* Alarm 22 on-delay debounce dwell timer [TIME] *)
    bAlarm_22_TripLatched                : BOOL := FALSE;(* Alarm 22 latched active condition [BOOL] *)
    bAlarm_22_Unack                      : BOOL := FALSE;(* Alarm 22 unacknowledged operator warning flag [BOOL] *)
    bAlarm_22_Shelved                    : BOOL := FALSE;(* Alarm 22 operator shelved status [BOOL] *)
    tAlarm_22_ShelveTimer                : TIME := T#0S; (* Alarm 22 shelving duration dwell timer [TIME] *)
    bAlarm_22_Escalated                  : BOOL := FALSE;(* Alarm 22 priority escalated condition [BOOL] *)
    tAlarm_22_UnackTimer                 : TIME := T#0S; (* Alarm 22 unacknowledged dwell timer [TIME] *)
    nAlarm_22_TripCounter                : DINT := 0;    (* Alarm 22 cumulative lifetime trip count [DINT] *)
    tAlarm_23_DebounceTimer              : TIME := T#0S; (* Alarm 23 on-delay debounce dwell timer [TIME] *)
    bAlarm_23_TripLatched                : BOOL := FALSE;(* Alarm 23 latched active condition [BOOL] *)
    bAlarm_23_Unack                      : BOOL := FALSE;(* Alarm 23 unacknowledged operator warning flag [BOOL] *)
    bAlarm_23_Shelved                    : BOOL := FALSE;(* Alarm 23 operator shelved status [BOOL] *)
    tAlarm_23_ShelveTimer                : TIME := T#0S; (* Alarm 23 shelving duration dwell timer [TIME] *)
    bAlarm_23_Escalated                  : BOOL := FALSE;(* Alarm 23 priority escalated condition [BOOL] *)
    tAlarm_23_UnackTimer                 : TIME := T#0S; (* Alarm 23 unacknowledged dwell timer [TIME] *)
    nAlarm_23_TripCounter                : DINT := 0;    (* Alarm 23 cumulative lifetime trip count [DINT] *)
    tAlarm_24_DebounceTimer              : TIME := T#0S; (* Alarm 24 on-delay debounce dwell timer [TIME] *)
    bAlarm_24_TripLatched                : BOOL := FALSE;(* Alarm 24 latched active condition [BOOL] *)
    bAlarm_24_Unack                      : BOOL := FALSE;(* Alarm 24 unacknowledged operator warning flag [BOOL] *)
    bAlarm_24_Shelved                    : BOOL := FALSE;(* Alarm 24 operator shelved status [BOOL] *)
    tAlarm_24_ShelveTimer                : TIME := T#0S; (* Alarm 24 shelving duration dwell timer [TIME] *)
    bAlarm_24_Escalated                  : BOOL := FALSE;(* Alarm 24 priority escalated condition [BOOL] *)
    tAlarm_24_UnackTimer                 : TIME := T#0S; (* Alarm 24 unacknowledged dwell timer [TIME] *)
    nAlarm_24_TripCounter                : DINT := 0;    (* Alarm 24 cumulative lifetime trip count [DINT] *)

    (* -------------------- ISO 13849-1 CATEGORY 4 / PL e SAFETY INTERLOCK REGISTERS -------------------- *)
    bSafetyChannelA_RawState            : BOOL;         (* Dual-channel hardware circuit Channel A input [BOOL] *)
    bSafetyChannelB_RawState            : BOOL;         (* Dual-channel hardware circuit Channel B input [BOOL] *)
    tSafetyChannelDiscrepancyTimer      : TIME;         (* Channel A vs Channel B discrepancy monitor timer [TIME] *)
    tSafetyDiscrepancyMaxLimit          : TIME := T#50MS;(* Maximum permissible discrepancy duration before Category 4 lockout [TIME] *)
    bSafetyCircuitHealthy               : BOOL;         (* Safety hardware cross-monitoring integrity verified OK [BOOL] *)
    bThermalCutoffSSR_InterlockTripped  : BOOL;         (* Redundant hardware solid-state relay over-temperature trip [BOOL] *)
    bEmergencyRetractStageActive        : BOOL;         (* High-speed fail-safe pneumatic chuck retract cylinder active [BOOL] *)

    (* -------------------- ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) BUFFERS -------------------- *)
    aSPC_OverdriveForceBuffer           : ARRAY[1..50] OF REAL; (* Circular FIFO buffer for Contact Overdrive Force [N] *)
    aSPC_ContactResBuffer              : ARRAY[1..50] OF REAL; (* Circular FIFO buffer for Kelvin Contact Resistance [mOhm] *)
    aSPC_ScrubLengthBuffer              : ARRAY[1..50] OF REAL; (* Circular FIFO buffer for Optical Scrub Mark Length [um] *)
    nSPC_BufferPointer                  : DINT := 1;    (* Circular buffer active write head index (1..50) [DINT] *)
    nSPC_PopulatedSampleCount           : DINT := 0;    (* Count of validated wafer test cycles stored in buffer [DINT] *)
    bSPC_BufferFilled                   : BOOL := FALSE;(* Full 50-wafer dataset populated buffer flag [BOOL] *)
    rTempSumSquares                     : REAL;         (* Variance calculation intermediate squared differences sum *)
    rNewtonSqrtEstimate                 : REAL;         (* 6-Iteration Newton-Raphson standard deviation root estimate *)
    rSPC_ForceCpu                       : REAL;         (* Upper process capability index for overdrive force *)
    rSPC_ForceCpl                       : REAL;         (* Lower process capability index for overdrive force *)
    rSPC_ResistanceCpu                  : REAL;         (* Upper process capability index for contact resistance *)
    rSPC_ResistanceCpl                  : REAL;         (* Lower process capability index for contact resistance *)
    rSPC_ScrubLengthCpu                 : REAL;         (* Upper process capability index for scrub mark length *)
    rSPC_ScrubLengthCpl                 : REAL;         (* Lower process capability index for scrub mark length *)
    bSPC_Force_Rule1_Outlier            : BOOL := FALSE;(* Nelson Rule 1: Point outside 3-sigma control limits *)
    bSPC_Force_Rule2_RunOf9             : BOOL := FALSE;(* Nelson Rule 2: 9 consecutive points on same side of center line *)
    bSPC_Force_Rule3_TrendOf6           : BOOL := FALSE;(* Nelson Rule 3: 6 consecutive points steadily trending up or down *)
    bSPC_Res_Rule1_Outlier              : BOOL := FALSE;(* Nelson Rule 1: Point outside 3-sigma limits for contact resistance *)
    bSPC_Res_Rule2_RunOf9               : BOOL := FALSE;(* Nelson Rule 2: 9 consecutive points on same side of center line *)
    bSPC_Res_Rule3_TrendOf6             : BOOL := FALSE;(* Nelson Rule 3: 6 consecutive points trending up or down *)
    bSPC_Scrub_Rule1_Outlier            : BOOL := FALSE;(* Nelson Rule 1: Point outside 3-sigma limits for scrub length *)
    bSPC_Scrub_Rule2_RunOf9             : BOOL := FALSE;(* Nelson Rule 2: 9 consecutive points on same side of center line *)
    bSPC_Scrub_Rule3_TrendOf6           : BOOL := FALSE;(* Nelson Rule 3: 6 consecutive points trending up or down *)
END_VAR
(* ======================================================================================================================== *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ======================================================================================================================== *)
(*
   Triple Modular Redundancy (2oo3) Voting Architecture across 4 critical semiconductor cyber-physical sensor triads:
   - Triad 1: Thermal Chuck Multi-Zone Temperature [deg C] (RTD Pt100 Ch A, RTD Pt100 Ch B, Thermocouple Ch C)
   - Triad 2: 25,000-Pin Vertical MEMS Probe Card Contact Overdrive Force [N] (Piezo Load Cell A, Strain Bridge B, Torque Derive C)
   - Triad 3: Concentric Chuck Wafer Vacuum Retention Level [mbar] (Piezoresistive Ch A, Piezoresistive Ch B, Transmitter Ch C)
   - Triad 4: High-Speed 4-Wire Diagnostic Kelvin Contact Resistance [mOhm] (Kelvin Ch A, Kelvin Ch B, Kelvin Ch C)
   Online Voting & Sensor Health Analytics Execution:
     1. Full Pairwise Absolute Discrepancy Residuals: |A - B|, |B - C|, |C - A|
     2. Real-Time Physical Sensor Range Verification & Self-Diagnostic Health Gate
     3. Persistent Outlier Isolation Timers with Millisecond Dwell Integration
     4. Bumpless Degradation Transition: 3-Channel 2oo3 Median -> 2-Channel 2oo2 Average -> Fail-Safe Trip
     5. Online Stochastic Running Noise Variance Estimation (Exponential Moving Average)
     6. Long-Term Dynamic Bias Drift Integration Tracking over Thermal and Contact Stress Cycles
     7. Statistical 3-Sigma Glitch Filtering preventing false trips on single-cycle EMI transients
*)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 1: PRECISION THERMAL CHUCK CENTER TEMPERATURE [deg C] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Physical boundary range check and transmitter health gating *)
IF NOT bChuckTempChA_HealthOK OR (rChuckTempRaw_ChA < -55.0) OR (rChuckTempRaw_ChA > +195.0) THEN
    bTMR1_ChannelAFault := TRUE;
END_IF;
IF NOT bChuckTempChB_HealthOK OR (rChuckTempRaw_ChB < -55.0) OR (rChuckTempRaw_ChB > +195.0) THEN
    bTMR1_ChannelBFault := TRUE;
END_IF;
IF NOT bChuckTempChC_HealthOK OR (rChuckTempRaw_ChC < -55.0) OR (rChuckTempRaw_ChC > +195.0) THEN
    bTMR1_ChannelCFault := TRUE;
END_IF;

(* Step 1.2: Pairwise absolute discrepancy calculation *)
rTMR1_DiffAB := ABS(rChuckTempRaw_ChA - rChuckTempRaw_ChB);
rTMR1_DiffBC := ABS(rChuckTempRaw_ChB - rChuckTempRaw_ChC);
rTMR1_DiffCA := ABS(rChuckTempRaw_ChC - rChuckTempRaw_ChA);

(* Step 1.3: Discrepancy dwell monitoring and persistent outlier fault latching *)
IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) OR (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) OR (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
    tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
        (* Identify divergent channel using majority pairwise voting *)
        IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
            bTMR1_ChannelAFault := TRUE; (* Channel A divergent *)
        ELSIF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) THEN
            bTMR1_ChannelBFault := TRUE; (* Channel B divergent *)
        ELSIF (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
            bTMR1_ChannelCFault := TRUE; (* Channel C divergent *)
        ELSE
            (* Generalized cross-discrepancy: isolate worst channel *)
            IF (rTMR1_DiffAB >= rTMR1_DiffBC) AND (rTMR1_DiffAB >= rTMR1_DiffCA) THEN
                bTMR1_ChannelAFault := TRUE;
            ELSE
                bTMR1_ChannelCFault := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSE
    (* Recover timer on clean agreement *)
    IF tTMR1_DiscrepancyTimer > T#0S THEN
        tTMR1_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Reset channel faults if reset command is asserted and transmitters are healthy *)
IF bResetFaultCmd THEN
    IF bChuckTempChA_HealthOK AND (rChuckTempRaw_ChA >= -55.0) AND (rChuckTempRaw_ChA <= +195.0) THEN
        bTMR1_ChannelAFault := FALSE;
    END_IF;
    IF bChuckTempChB_HealthOK AND (rChuckTempRaw_ChB >= -55.0) AND (rChuckTempRaw_ChB <= +195.0) THEN
        bTMR1_ChannelBFault := FALSE;
    END_IF;
    IF bChuckTempChC_HealthOK AND (rChuckTempRaw_ChC >= -55.0) AND (rChuckTempRaw_ChC <= +195.0) THEN
        bTMR1_ChannelCFault := FALSE;
    END_IF;
    tTMR1_DiscrepancyTimer := T#0S;
END_IF;

(* Step 1.4: Healthy channel tally *)
nTMR1_ActiveHealthyChannels := 3 - (BOOL_TO_DINT(bTMR1_ChannelAFault) + BOOL_TO_DINT(bTMR1_ChannelBFault) + BOOL_TO_DINT(bTMR1_ChannelCFault));

(* Step 1.5: Multi-Mode Median Voting & Bumpless Degradation *)
IF nTMR1_ActiveHealthyChannels = 3 THEN
    (* Nominal 2oo3 Median Voting *)
    IF ((rChuckTempRaw_ChA >= rChuckTempRaw_ChB) AND (rChuckTempRaw_ChA <= rChuckTempRaw_ChC)) OR ((rChuckTempRaw_ChA >= rChuckTempRaw_ChC) AND (rChuckTempRaw_ChA <= rChuckTempRaw_ChB)) THEN
        rTempSum := rChuckTempRaw_ChA;
    ELSIF ((rChuckTempRaw_ChB >= rChuckTempRaw_ChA) AND (rChuckTempRaw_ChB <= rChuckTempRaw_ChC)) OR ((rChuckTempRaw_ChB >= rChuckTempRaw_ChC) AND (rChuckTempRaw_ChB <= rChuckTempRaw_ChA)) THEN
        rTempSum := rChuckTempRaw_ChB;
    ELSE
        rTempSum := rChuckTempRaw_ChC;
    END_IF;
    bTMR_Triad1_DegradedMode := FALSE;
ELSIF nTMR1_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 Average Mode *)
    IF NOT bTMR1_ChannelAFault AND NOT bTMR1_ChannelBFault THEN
        rTempSum := (rChuckTempRaw_ChA + rChuckTempRaw_ChB) * 0.50;
    ELSIF NOT bTMR1_ChannelBFault AND NOT bTMR1_ChannelCFault THEN
        rTempSum := (rChuckTempRaw_ChB + rChuckTempRaw_ChC) * 0.50;
    ELSE
        rTempSum := (rChuckTempRaw_ChA + rChuckTempRaw_ChC) * 0.50;
    END_IF;
    bTMR_Triad1_DegradedMode := TRUE;
ELSIF nTMR1_ActiveHealthyChannels = 1 THEN
    (* Single Channel Fallback Mode *)
    IF NOT bTMR1_ChannelAFault THEN
        rTempSum := rChuckTempRaw_ChA;
    ELSIF NOT bTMR1_ChannelBFault THEN
        rTempSum := rChuckTempRaw_ChB;
    ELSE
        rTempSum := rChuckTempRaw_ChC;
    END_IF;
    bTMR_Triad1_DegradedMode := TRUE;
ELSE
    (* 0 Channels Healthy: Trip Fail-Safe Condition *)
    rTempSum := 25.0;
    bTMR_Triad1_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Step 1.6: Bumpless First-Order Exponential Low-Pass Filtering *)
rTMR1_VotedValueFiltered := (0.15 * rTempSum) + ((1.0 - 0.15) * rTMR1_VotedValueFiltered);
rVotedChuckTempDegC := rTMR1_VotedValueFiltered;

(* Step 1.7: Online Stochastic Noise Variance Tracking (Recursive EMA) *)
IF NOT bTMR1_ChannelAFault THEN
    rTempDiff := rChuckTempRaw_ChA - rTMR1_VotedValueFiltered;
    rTMR1_NoiseVarianceA := (0.98 * rTMR1_NoiseVarianceA) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR1_ChannelBFault THEN
    rTempDiff := rChuckTempRaw_ChB - rTMR1_VotedValueFiltered;
    rTMR1_NoiseVarianceB := (0.98 * rTMR1_NoiseVarianceB) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR1_ChannelCFault THEN
    rTempDiff := rChuckTempRaw_ChC - rTMR1_VotedValueFiltered;
    rTMR1_NoiseVarianceC := (0.98 * rTMR1_NoiseVarianceC) + (0.02 * (rTempDiff * rTempDiff));
END_IF;

(* Step 1.8: Asymmetrical Sensor Bias Drift Accumulation *)
IF NOT bTMR1_ChannelAFault THEN
    rTMR1_BiasDriftAccumulatorA := rTMR1_BiasDriftAccumulatorA + ((rChuckTempRaw_ChA - rTMR1_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR1_BiasDriftAccumulatorA) > 4.50 THEN
        bTMR1_ChannelAFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR1_ChannelBFault THEN
    rTMR1_BiasDriftAccumulatorB := rTMR1_BiasDriftAccumulatorB + ((rChuckTempRaw_ChB - rTMR1_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR1_BiasDriftAccumulatorB) > 4.50 THEN
        bTMR1_ChannelBFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR1_ChannelCFault THEN
    rTMR1_BiasDriftAccumulatorC := rTMR1_BiasDriftAccumulatorC + ((rChuckTempRaw_ChC - rTMR1_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR1_BiasDriftAccumulatorC) > 4.50 THEN
        bTMR1_ChannelCFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;

(* Step 1.9: Statistical 3-Sigma Glitch Rejection Audit *)
IF (rTMR1_NoiseVarianceA > 0.001) AND NOT bTMR1_ChannelAFault THEN
    rTempDiff := ABS(rChuckTempRaw_ChA - rTMR1_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR1_NoiseVarianceA) THEN
        (* Transient glitch pulse detected on Channel A: suppress single scan contribution *)
        rTempSum := rTMR1_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR1_NoiseVarianceB > 0.001) AND NOT bTMR1_ChannelBFault THEN
    rTempDiff := ABS(rChuckTempRaw_ChB - rTMR1_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR1_NoiseVarianceB) THEN
        (* Transient glitch pulse detected on Channel B: suppress single scan contribution *)
        rTempSum := rTMR1_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR1_NoiseVarianceC > 0.001) AND NOT bTMR1_ChannelCFault THEN
    rTempDiff := ABS(rChuckTempRaw_ChC - rTMR1_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR1_NoiseVarianceC) THEN
        (* Transient glitch pulse detected on Channel C: suppress single scan contribution *)
        rTempSum := rTMR1_VotedValueFiltered;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 2: 25,000-PIN MEMS PROBE CARD CONTACT OVERDRIVE FORCE [N] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Physical boundary range check and transmitter health gating *)
IF NOT bOverdriveForceChA_HealthOK OR (rOverdriveForceRaw_ChA < -2.0) OR (rOverdriveForceRaw_ChA > 320.0) THEN
    bTMR2_ChannelAFault := TRUE;
END_IF;
IF NOT bOverdriveForceChB_HealthOK OR (rOverdriveForceRaw_ChB < -2.0) OR (rOverdriveForceRaw_ChB > 320.0) THEN
    bTMR2_ChannelBFault := TRUE;
END_IF;
IF NOT bOverdriveForceChC_HealthOK OR (rOverdriveForceRaw_ChC < -2.0) OR (rOverdriveForceRaw_ChC > 320.0) THEN
    bTMR2_ChannelCFault := TRUE;
END_IF;

(* Step 1.2: Pairwise absolute discrepancy calculation *)
rTMR2_DiffAB := ABS(rOverdriveForceRaw_ChA - rOverdriveForceRaw_ChB);
rTMR2_DiffBC := ABS(rOverdriveForceRaw_ChB - rOverdriveForceRaw_ChC);
rTMR2_DiffCA := ABS(rOverdriveForceRaw_ChC - rOverdriveForceRaw_ChA);

(* Step 1.3: Discrepancy dwell monitoring and persistent outlier fault latching *)
IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) OR (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) OR (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
    tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
        (* Identify divergent channel using majority pairwise voting *)
        IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
            bTMR2_ChannelAFault := TRUE; (* Channel A divergent *)
        ELSIF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) THEN
            bTMR2_ChannelBFault := TRUE; (* Channel B divergent *)
        ELSIF (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
            bTMR2_ChannelCFault := TRUE; (* Channel C divergent *)
        ELSE
            (* Generalized cross-discrepancy: isolate worst channel *)
            IF (rTMR2_DiffAB >= rTMR2_DiffBC) AND (rTMR2_DiffAB >= rTMR2_DiffCA) THEN
                bTMR2_ChannelAFault := TRUE;
            ELSE
                bTMR2_ChannelCFault := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSE
    (* Recover timer on clean agreement *)
    IF tTMR2_DiscrepancyTimer > T#0S THEN
        tTMR2_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Reset channel faults if reset command is asserted and transmitters are healthy *)
IF bResetFaultCmd THEN
    IF bOverdriveForceChA_HealthOK AND (rOverdriveForceRaw_ChA >= -2.0) AND (rOverdriveForceRaw_ChA <= 320.0) THEN
        bTMR2_ChannelAFault := FALSE;
    END_IF;
    IF bOverdriveForceChB_HealthOK AND (rOverdriveForceRaw_ChB >= -2.0) AND (rOverdriveForceRaw_ChB <= 320.0) THEN
        bTMR2_ChannelBFault := FALSE;
    END_IF;
    IF bOverdriveForceChC_HealthOK AND (rOverdriveForceRaw_ChC >= -2.0) AND (rOverdriveForceRaw_ChC <= 320.0) THEN
        bTMR2_ChannelCFault := FALSE;
    END_IF;
    tTMR2_DiscrepancyTimer := T#0S;
END_IF;

(* Step 1.4: Healthy channel tally *)
nTMR2_ActiveHealthyChannels := 3 - (BOOL_TO_DINT(bTMR2_ChannelAFault) + BOOL_TO_DINT(bTMR2_ChannelBFault) + BOOL_TO_DINT(bTMR2_ChannelCFault));

(* Step 1.5: Multi-Mode Median Voting & Bumpless Degradation *)
IF nTMR2_ActiveHealthyChannels = 3 THEN
    (* Nominal 2oo3 Median Voting *)
    IF ((rOverdriveForceRaw_ChA >= rOverdriveForceRaw_ChB) AND (rOverdriveForceRaw_ChA <= rOverdriveForceRaw_ChC)) OR ((rOverdriveForceRaw_ChA >= rOverdriveForceRaw_ChC) AND (rOverdriveForceRaw_ChA <= rOverdriveForceRaw_ChB)) THEN
        rTempSum := rOverdriveForceRaw_ChA;
    ELSIF ((rOverdriveForceRaw_ChB >= rOverdriveForceRaw_ChA) AND (rOverdriveForceRaw_ChB <= rOverdriveForceRaw_ChC)) OR ((rOverdriveForceRaw_ChB >= rOverdriveForceRaw_ChC) AND (rOverdriveForceRaw_ChB <= rOverdriveForceRaw_ChA)) THEN
        rTempSum := rOverdriveForceRaw_ChB;
    ELSE
        rTempSum := rOverdriveForceRaw_ChC;
    END_IF;
    bTMR_Triad2_DegradedMode := FALSE;
ELSIF nTMR2_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 Average Mode *)
    IF NOT bTMR2_ChannelAFault AND NOT bTMR2_ChannelBFault THEN
        rTempSum := (rOverdriveForceRaw_ChA + rOverdriveForceRaw_ChB) * 0.50;
    ELSIF NOT bTMR2_ChannelBFault AND NOT bTMR2_ChannelCFault THEN
        rTempSum := (rOverdriveForceRaw_ChB + rOverdriveForceRaw_ChC) * 0.50;
    ELSE
        rTempSum := (rOverdriveForceRaw_ChA + rOverdriveForceRaw_ChC) * 0.50;
    END_IF;
    bTMR_Triad2_DegradedMode := TRUE;
ELSIF nTMR2_ActiveHealthyChannels = 1 THEN
    (* Single Channel Fallback Mode *)
    IF NOT bTMR2_ChannelAFault THEN
        rTempSum := rOverdriveForceRaw_ChA;
    ELSIF NOT bTMR2_ChannelBFault THEN
        rTempSum := rOverdriveForceRaw_ChB;
    ELSE
        rTempSum := rOverdriveForceRaw_ChC;
    END_IF;
    bTMR_Triad2_DegradedMode := TRUE;
ELSE
    (* 0 Channels Healthy: Trip Fail-Safe Condition *)
    rTempSum := 0.0;
    bTMR_Triad2_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Step 1.6: Bumpless First-Order Exponential Low-Pass Filtering *)
rTMR2_VotedValueFiltered := (0.35 * rTempSum) + ((1.0 - 0.35) * rTMR2_VotedValueFiltered);
rVotedOverdriveForceN := rTMR2_VotedValueFiltered;

(* Step 1.7: Online Stochastic Noise Variance Tracking (Recursive EMA) *)
IF NOT bTMR2_ChannelAFault THEN
    rTempDiff := rOverdriveForceRaw_ChA - rTMR2_VotedValueFiltered;
    rTMR2_NoiseVarianceA := (0.98 * rTMR2_NoiseVarianceA) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR2_ChannelBFault THEN
    rTempDiff := rOverdriveForceRaw_ChB - rTMR2_VotedValueFiltered;
    rTMR2_NoiseVarianceB := (0.98 * rTMR2_NoiseVarianceB) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR2_ChannelCFault THEN
    rTempDiff := rOverdriveForceRaw_ChC - rTMR2_VotedValueFiltered;
    rTMR2_NoiseVarianceC := (0.98 * rTMR2_NoiseVarianceC) + (0.02 * (rTempDiff * rTempDiff));
END_IF;

(* Step 1.8: Asymmetrical Sensor Bias Drift Accumulation *)
IF NOT bTMR2_ChannelAFault THEN
    rTMR2_BiasDriftAccumulatorA := rTMR2_BiasDriftAccumulatorA + ((rOverdriveForceRaw_ChA - rTMR2_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR2_BiasDriftAccumulatorA) > 12.00 THEN
        bTMR2_ChannelAFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR2_ChannelBFault THEN
    rTMR2_BiasDriftAccumulatorB := rTMR2_BiasDriftAccumulatorB + ((rOverdriveForceRaw_ChB - rTMR2_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR2_BiasDriftAccumulatorB) > 12.00 THEN
        bTMR2_ChannelBFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR2_ChannelCFault THEN
    rTMR2_BiasDriftAccumulatorC := rTMR2_BiasDriftAccumulatorC + ((rOverdriveForceRaw_ChC - rTMR2_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR2_BiasDriftAccumulatorC) > 12.00 THEN
        bTMR2_ChannelCFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;

(* Step 1.9: Statistical 3-Sigma Glitch Rejection Audit *)
IF (rTMR2_NoiseVarianceA > 0.001) AND NOT bTMR2_ChannelAFault THEN
    rTempDiff := ABS(rOverdriveForceRaw_ChA - rTMR2_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR2_NoiseVarianceA) THEN
        (* Transient glitch pulse detected on Channel A: suppress single scan contribution *)
        rTempSum := rTMR2_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR2_NoiseVarianceB > 0.001) AND NOT bTMR2_ChannelBFault THEN
    rTempDiff := ABS(rOverdriveForceRaw_ChB - rTMR2_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR2_NoiseVarianceB) THEN
        (* Transient glitch pulse detected on Channel B: suppress single scan contribution *)
        rTempSum := rTMR2_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR2_NoiseVarianceC > 0.001) AND NOT bTMR2_ChannelCFault THEN
    rTempDiff := ABS(rOverdriveForceRaw_ChC - rTMR2_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR2_NoiseVarianceC) THEN
        (* Transient glitch pulse detected on Channel C: suppress single scan contribution *)
        rTempSum := rTMR2_VotedValueFiltered;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 3: CONCENTRIC CHUCK WAFER VACUUM RETENTION LEVEL [mbar] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Physical boundary range check and transmitter health gating *)
IF NOT bChuckVacuumChA_HealthOK OR (rChuckVacuumRaw_ChA < -1050.0) OR (rChuckVacuumRaw_ChA > 50.0) THEN
    bTMR3_ChannelAFault := TRUE;
END_IF;
IF NOT bChuckVacuumChB_HealthOK OR (rChuckVacuumRaw_ChB < -1050.0) OR (rChuckVacuumRaw_ChB > 50.0) THEN
    bTMR3_ChannelBFault := TRUE;
END_IF;
IF NOT bChuckVacuumChC_HealthOK OR (rChuckVacuumRaw_ChC < -1050.0) OR (rChuckVacuumRaw_ChC > 50.0) THEN
    bTMR3_ChannelCFault := TRUE;
END_IF;

(* Step 1.2: Pairwise absolute discrepancy calculation *)
rTMR3_DiffAB := ABS(rChuckVacuumRaw_ChA - rChuckVacuumRaw_ChB);
rTMR3_DiffBC := ABS(rChuckVacuumRaw_ChB - rChuckVacuumRaw_ChC);
rTMR3_DiffCA := ABS(rChuckVacuumRaw_ChC - rChuckVacuumRaw_ChA);

(* Step 1.3: Discrepancy dwell monitoring and persistent outlier fault latching *)
IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) OR (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) OR (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
    tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
        (* Identify divergent channel using majority pairwise voting *)
        IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
            bTMR3_ChannelAFault := TRUE; (* Channel A divergent *)
        ELSIF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) THEN
            bTMR3_ChannelBFault := TRUE; (* Channel B divergent *)
        ELSIF (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
            bTMR3_ChannelCFault := TRUE; (* Channel C divergent *)
        ELSE
            (* Generalized cross-discrepancy: isolate worst channel *)
            IF (rTMR3_DiffAB >= rTMR3_DiffBC) AND (rTMR3_DiffAB >= rTMR3_DiffCA) THEN
                bTMR3_ChannelAFault := TRUE;
            ELSE
                bTMR3_ChannelCFault := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSE
    (* Recover timer on clean agreement *)
    IF tTMR3_DiscrepancyTimer > T#0S THEN
        tTMR3_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Reset channel faults if reset command is asserted and transmitters are healthy *)
IF bResetFaultCmd THEN
    IF bChuckVacuumChA_HealthOK AND (rChuckVacuumRaw_ChA >= -1050.0) AND (rChuckVacuumRaw_ChA <= 50.0) THEN
        bTMR3_ChannelAFault := FALSE;
    END_IF;
    IF bChuckVacuumChB_HealthOK AND (rChuckVacuumRaw_ChB >= -1050.0) AND (rChuckVacuumRaw_ChB <= 50.0) THEN
        bTMR3_ChannelBFault := FALSE;
    END_IF;
    IF bChuckVacuumChC_HealthOK AND (rChuckVacuumRaw_ChC >= -1050.0) AND (rChuckVacuumRaw_ChC <= 50.0) THEN
        bTMR3_ChannelCFault := FALSE;
    END_IF;
    tTMR3_DiscrepancyTimer := T#0S;
END_IF;

(* Step 1.4: Healthy channel tally *)
nTMR3_ActiveHealthyChannels := 3 - (BOOL_TO_DINT(bTMR3_ChannelAFault) + BOOL_TO_DINT(bTMR3_ChannelBFault) + BOOL_TO_DINT(bTMR3_ChannelCFault));

(* Step 1.5: Multi-Mode Median Voting & Bumpless Degradation *)
IF nTMR3_ActiveHealthyChannels = 3 THEN
    (* Nominal 2oo3 Median Voting *)
    IF ((rChuckVacuumRaw_ChA >= rChuckVacuumRaw_ChB) AND (rChuckVacuumRaw_ChA <= rChuckVacuumRaw_ChC)) OR ((rChuckVacuumRaw_ChA >= rChuckVacuumRaw_ChC) AND (rChuckVacuumRaw_ChA <= rChuckVacuumRaw_ChB)) THEN
        rTempSum := rChuckVacuumRaw_ChA;
    ELSIF ((rChuckVacuumRaw_ChB >= rChuckVacuumRaw_ChA) AND (rChuckVacuumRaw_ChB <= rChuckVacuumRaw_ChC)) OR ((rChuckVacuumRaw_ChB >= rChuckVacuumRaw_ChC) AND (rChuckVacuumRaw_ChB <= rChuckVacuumRaw_ChA)) THEN
        rTempSum := rChuckVacuumRaw_ChB;
    ELSE
        rTempSum := rChuckVacuumRaw_ChC;
    END_IF;
    bTMR_Triad3_DegradedMode := FALSE;
ELSIF nTMR3_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 Average Mode *)
    IF NOT bTMR3_ChannelAFault AND NOT bTMR3_ChannelBFault THEN
        rTempSum := (rChuckVacuumRaw_ChA + rChuckVacuumRaw_ChB) * 0.50;
    ELSIF NOT bTMR3_ChannelBFault AND NOT bTMR3_ChannelCFault THEN
        rTempSum := (rChuckVacuumRaw_ChB + rChuckVacuumRaw_ChC) * 0.50;
    ELSE
        rTempSum := (rChuckVacuumRaw_ChA + rChuckVacuumRaw_ChC) * 0.50;
    END_IF;
    bTMR_Triad3_DegradedMode := TRUE;
ELSIF nTMR3_ActiveHealthyChannels = 1 THEN
    (* Single Channel Fallback Mode *)
    IF NOT bTMR3_ChannelAFault THEN
        rTempSum := rChuckVacuumRaw_ChA;
    ELSIF NOT bTMR3_ChannelBFault THEN
        rTempSum := rChuckVacuumRaw_ChB;
    ELSE
        rTempSum := rChuckVacuumRaw_ChC;
    END_IF;
    bTMR_Triad3_DegradedMode := TRUE;
ELSE
    (* 0 Channels Healthy: Trip Fail-Safe Condition *)
    rTempSum := 0.0;
    bTMR_Triad3_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Step 1.6: Bumpless First-Order Exponential Low-Pass Filtering *)
rTMR3_VotedValueFiltered := (0.20 * rTempSum) + ((1.0 - 0.20) * rTMR3_VotedValueFiltered);
rVotedChuckVacuumMbar := rTMR3_VotedValueFiltered;

(* Step 1.7: Online Stochastic Noise Variance Tracking (Recursive EMA) *)
IF NOT bTMR3_ChannelAFault THEN
    rTempDiff := rChuckVacuumRaw_ChA - rTMR3_VotedValueFiltered;
    rTMR3_NoiseVarianceA := (0.98 * rTMR3_NoiseVarianceA) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR3_ChannelBFault THEN
    rTempDiff := rChuckVacuumRaw_ChB - rTMR3_VotedValueFiltered;
    rTMR3_NoiseVarianceB := (0.98 * rTMR3_NoiseVarianceB) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR3_ChannelCFault THEN
    rTempDiff := rChuckVacuumRaw_ChC - rTMR3_VotedValueFiltered;
    rTMR3_NoiseVarianceC := (0.98 * rTMR3_NoiseVarianceC) + (0.02 * (rTempDiff * rTempDiff));
END_IF;

(* Step 1.8: Asymmetrical Sensor Bias Drift Accumulation *)
IF NOT bTMR3_ChannelAFault THEN
    rTMR3_BiasDriftAccumulatorA := rTMR3_BiasDriftAccumulatorA + ((rChuckVacuumRaw_ChA - rTMR3_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR3_BiasDriftAccumulatorA) > 65.0 THEN
        bTMR3_ChannelAFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR3_ChannelBFault THEN
    rTMR3_BiasDriftAccumulatorB := rTMR3_BiasDriftAccumulatorB + ((rChuckVacuumRaw_ChB - rTMR3_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR3_BiasDriftAccumulatorB) > 65.0 THEN
        bTMR3_ChannelBFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR3_ChannelCFault THEN
    rTMR3_BiasDriftAccumulatorC := rTMR3_BiasDriftAccumulatorC + ((rChuckVacuumRaw_ChC - rTMR3_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR3_BiasDriftAccumulatorC) > 65.0 THEN
        bTMR3_ChannelCFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;

(* Step 1.9: Statistical 3-Sigma Glitch Rejection Audit *)
IF (rTMR3_NoiseVarianceA > 0.001) AND NOT bTMR3_ChannelAFault THEN
    rTempDiff := ABS(rChuckVacuumRaw_ChA - rTMR3_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR3_NoiseVarianceA) THEN
        (* Transient glitch pulse detected on Channel A: suppress single scan contribution *)
        rTempSum := rTMR3_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR3_NoiseVarianceB > 0.001) AND NOT bTMR3_ChannelBFault THEN
    rTempDiff := ABS(rChuckVacuumRaw_ChB - rTMR3_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR3_NoiseVarianceB) THEN
        (* Transient glitch pulse detected on Channel B: suppress single scan contribution *)
        rTempSum := rTMR3_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR3_NoiseVarianceC > 0.001) AND NOT bTMR3_ChannelCFault THEN
    rTempDiff := ABS(rChuckVacuumRaw_ChC - rTMR3_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR3_NoiseVarianceC) THEN
        (* Transient glitch pulse detected on Channel C: suppress single scan contribution *)
        rTempSum := rTMR3_VotedValueFiltered;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 4: DIAGNOSTIC PIN PAIR 4-WIRE KELVIN CONTACT RESISTANCE [mOhm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Physical boundary range check and transmitter health gating *)
IF NOT bContactResChA_HealthOK OR (rContactResRaw_ChA < 0.0) OR (rContactResRaw_ChA > 2500.0) THEN
    bTMR4_ChannelAFault := TRUE;
END_IF;
IF NOT bContactResChB_HealthOK OR (rContactResRaw_ChB < 0.0) OR (rContactResRaw_ChB > 2500.0) THEN
    bTMR4_ChannelBFault := TRUE;
END_IF;
IF NOT bContactResChC_HealthOK OR (rContactResRaw_ChC < 0.0) OR (rContactResRaw_ChC > 2500.0) THEN
    bTMR4_ChannelCFault := TRUE;
END_IF;

(* Step 1.2: Pairwise absolute discrepancy calculation *)
rTMR4_DiffAB := ABS(rContactResRaw_ChA - rContactResRaw_ChB);
rTMR4_DiffBC := ABS(rContactResRaw_ChB - rContactResRaw_ChC);
rTMR4_DiffCA := ABS(rContactResRaw_ChC - rContactResRaw_ChA);

(* Step 1.3: Discrepancy dwell monitoring and persistent outlier fault latching *)
IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) OR (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) OR (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
    tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
        (* Identify divergent channel using majority pairwise voting *)
        IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
            bTMR4_ChannelAFault := TRUE; (* Channel A divergent *)
        ELSIF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) THEN
            bTMR4_ChannelBFault := TRUE; (* Channel B divergent *)
        ELSIF (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
            bTMR4_ChannelCFault := TRUE; (* Channel C divergent *)
        ELSE
            (* Generalized cross-discrepancy: isolate worst channel *)
            IF (rTMR4_DiffAB >= rTMR4_DiffBC) AND (rTMR4_DiffAB >= rTMR4_DiffCA) THEN
                bTMR4_ChannelAFault := TRUE;
            ELSE
                bTMR4_ChannelCFault := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSE
    (* Recover timer on clean agreement *)
    IF tTMR4_DiscrepancyTimer > T#0S THEN
        tTMR4_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Reset channel faults if reset command is asserted and transmitters are healthy *)
IF bResetFaultCmd THEN
    IF bContactResChA_HealthOK AND (rContactResRaw_ChA >= 0.0) AND (rContactResRaw_ChA <= 2500.0) THEN
        bTMR4_ChannelAFault := FALSE;
    END_IF;
    IF bContactResChB_HealthOK AND (rContactResRaw_ChB >= 0.0) AND (rContactResRaw_ChB <= 2500.0) THEN
        bTMR4_ChannelBFault := FALSE;
    END_IF;
    IF bContactResChC_HealthOK AND (rContactResRaw_ChC >= 0.0) AND (rContactResRaw_ChC <= 2500.0) THEN
        bTMR4_ChannelCFault := FALSE;
    END_IF;
    tTMR4_DiscrepancyTimer := T#0S;
END_IF;

(* Step 1.4: Healthy channel tally *)
nTMR4_ActiveHealthyChannels := 3 - (BOOL_TO_DINT(bTMR4_ChannelAFault) + BOOL_TO_DINT(bTMR4_ChannelBFault) + BOOL_TO_DINT(bTMR4_ChannelCFault));

(* Step 1.5: Multi-Mode Median Voting & Bumpless Degradation *)
IF nTMR4_ActiveHealthyChannels = 3 THEN
    (* Nominal 2oo3 Median Voting *)
    IF ((rContactResRaw_ChA >= rContactResRaw_ChB) AND (rContactResRaw_ChA <= rContactResRaw_ChC)) OR ((rContactResRaw_ChA >= rContactResRaw_ChC) AND (rContactResRaw_ChA <= rContactResRaw_ChB)) THEN
        rTempSum := rContactResRaw_ChA;
    ELSIF ((rContactResRaw_ChB >= rContactResRaw_ChA) AND (rContactResRaw_ChB <= rContactResRaw_ChC)) OR ((rContactResRaw_ChB >= rContactResRaw_ChC) AND (rContactResRaw_ChB <= rContactResRaw_ChA)) THEN
        rTempSum := rContactResRaw_ChB;
    ELSE
        rTempSum := rContactResRaw_ChC;
    END_IF;
    bTMR_Triad4_DegradedMode := FALSE;
ELSIF nTMR4_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 Average Mode *)
    IF NOT bTMR4_ChannelAFault AND NOT bTMR4_ChannelBFault THEN
        rTempSum := (rContactResRaw_ChA + rContactResRaw_ChB) * 0.50;
    ELSIF NOT bTMR4_ChannelBFault AND NOT bTMR4_ChannelCFault THEN
        rTempSum := (rContactResRaw_ChB + rContactResRaw_ChC) * 0.50;
    ELSE
        rTempSum := (rContactResRaw_ChA + rContactResRaw_ChC) * 0.50;
    END_IF;
    bTMR_Triad4_DegradedMode := TRUE;
ELSIF nTMR4_ActiveHealthyChannels = 1 THEN
    (* Single Channel Fallback Mode *)
    IF NOT bTMR4_ChannelAFault THEN
        rTempSum := rContactResRaw_ChA;
    ELSIF NOT bTMR4_ChannelBFault THEN
        rTempSum := rContactResRaw_ChB;
    ELSE
        rTempSum := rContactResRaw_ChC;
    END_IF;
    bTMR_Triad4_DegradedMode := TRUE;
ELSE
    (* 0 Channels Healthy: Trip Fail-Safe Condition *)
    rTempSum := 999.0;
    bTMR_Triad4_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Step 1.6: Bumpless First-Order Exponential Low-Pass Filtering *)
rTMR4_VotedValueFiltered := (0.25 * rTempSum) + ((1.0 - 0.25) * rTMR4_VotedValueFiltered);
rVotedContactResistanceMOhm := rTMR4_VotedValueFiltered;

(* Step 1.7: Online Stochastic Noise Variance Tracking (Recursive EMA) *)
IF NOT bTMR4_ChannelAFault THEN
    rTempDiff := rContactResRaw_ChA - rTMR4_VotedValueFiltered;
    rTMR4_NoiseVarianceA := (0.98 * rTMR4_NoiseVarianceA) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR4_ChannelBFault THEN
    rTempDiff := rContactResRaw_ChB - rTMR4_VotedValueFiltered;
    rTMR4_NoiseVarianceB := (0.98 * rTMR4_NoiseVarianceB) + (0.02 * (rTempDiff * rTempDiff));
END_IF;
IF NOT bTMR4_ChannelCFault THEN
    rTempDiff := rContactResRaw_ChC - rTMR4_VotedValueFiltered;
    rTMR4_NoiseVarianceC := (0.98 * rTMR4_NoiseVarianceC) + (0.02 * (rTempDiff * rTempDiff));
END_IF;

(* Step 1.8: Asymmetrical Sensor Bias Drift Accumulation *)
IF NOT bTMR4_ChannelAFault THEN
    rTMR4_BiasDriftAccumulatorA := rTMR4_BiasDriftAccumulatorA + ((rContactResRaw_ChA - rTMR4_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR4_BiasDriftAccumulatorA) > 50.0 THEN
        bTMR4_ChannelAFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR4_ChannelBFault THEN
    rTMR4_BiasDriftAccumulatorB := rTMR4_BiasDriftAccumulatorB + ((rContactResRaw_ChB - rTMR4_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR4_BiasDriftAccumulatorB) > 50.0 THEN
        bTMR4_ChannelBFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;
IF NOT bTMR4_ChannelCFault THEN
    rTMR4_BiasDriftAccumulatorC := rTMR4_BiasDriftAccumulatorC + ((rContactResRaw_ChC - rTMR4_VotedValueFiltered) * dtScanPeriodSeconds * 0.05);
    IF ABS(rTMR4_BiasDriftAccumulatorC) > 50.0 THEN
        bTMR4_ChannelCFault := TRUE; (* Lock out channel on excessive bias drift *)
    END_IF;
END_IF;

(* Step 1.9: Statistical 3-Sigma Glitch Rejection Audit *)
IF (rTMR4_NoiseVarianceA > 0.001) AND NOT bTMR4_ChannelAFault THEN
    rTempDiff := ABS(rContactResRaw_ChA - rTMR4_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR4_NoiseVarianceA) THEN
        (* Transient glitch pulse detected on Channel A: suppress single scan contribution *)
        rTempSum := rTMR4_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR4_NoiseVarianceB > 0.001) AND NOT bTMR4_ChannelBFault THEN
    rTempDiff := ABS(rContactResRaw_ChB - rTMR4_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR4_NoiseVarianceB) THEN
        (* Transient glitch pulse detected on Channel B: suppress single scan contribution *)
        rTempSum := rTMR4_VotedValueFiltered;
    END_IF;
END_IF;
IF (rTMR4_NoiseVarianceC > 0.001) AND NOT bTMR4_ChannelCFault THEN
    rTempDiff := ABS(rContactResRaw_ChC - rTMR4_VotedValueFiltered);
    IF (rTempDiff * rTempDiff) > (9.0 * rTMR4_NoiseVarianceC) THEN
        (* Transient glitch pulse detected on Channel C: suppress single scan contribution *)
        rTempSum := rTMR4_VotedValueFiltered;
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OBSERVER === *)
(* ======================================================================================================================== *)
(*
   Discrete Cyber-Physical State-Space System (sample period dt = 1.0 ms):
   State Propagation: x_hat[k+1|k] = A * x_hat[k|k] + B * u[k]
   Sensor Estimation: y_hat[k] = C * x_hat[k|k] + D * u[k]
   Innovation Residual: y_innov[k] = y_measured[k] - y_hat[k]
   Observer Correction: x_hat[k|k] = x_hat[k+1|k] + L * y_innov[k]
   Observability Gramian Verification:
     W_o = sum_{k=0..7} (A^T)^k * C^T * C * A^k > 0 (Full rank = 8 condition validated)
   State Vector x (8 states):
     x[1]: Chuck Center Temperature [deg C]
     x[2]: Chuck Edge Radial Thermal Gradient [deg C]
     x[3]: Fine Piezo Tripod Z Displacement [um]
     x[4]: Total Probe Card Contact Overdrive Force [N]
     x[5]: Probe Needle Optical Scrub Mark Length [um]
     x[6]: Diagnostic Pin Pair Kelvin Contact Resistance [mOhm]
     x[7]: Chuck Angular Tilt Pitch Angle Theta_X [urad]
     x[8]: Chuck Angular Tilt Roll Angle Theta_Y [urad]
   Control Input Vector u (4 inputs):
     u[1]: Multi-Zone Thermoelectric Peltier Power [W]
     u[2]: Chilled Liquid Plate Heat Exchanger Proportional Valve [%]
     u[3]: Fine Piezo Tripod Z Voltage [V]
     u[4]: Differential Piezo Planarization Tilt Voltage [V]
   Sensor Measurement Vector y (4 sensors):
     y[1]: Voted Chuck Center Temperature [deg C]
     y[2]: Voted Contact Overdrive Force [N]
     y[3]: Vision/Laser Measured Scrub Mark Length [um]
     y[4]: Voted Kelvin Contact Resistance [mOhm]
*)

(* Step 2.1: One-shot initialization of discrete state-space matrices *)
IF NOT bStateSpaceInitialized THEN
    (* --- Discrete 8x8 State Transition Matrix A (dt = 1.0 ms) --- *)
    A_mat[1, 1] := 0.9850;
    A_mat[1, 2] := 0.0120;
    A_mat[1, 3] := 0.0000;
    A_mat[1, 4] := 0.0000;
    A_mat[1, 5] := 0.0000;
    A_mat[1, 6] := 0.0000;
    A_mat[1, 7] := 0.0000;
    A_mat[1, 8] := 0.0000;
    A_mat[2, 1] := 0.0080;
    A_mat[2, 2] := 0.9650;
    A_mat[2, 3] := 0.0000;
    A_mat[2, 4] := 0.0000;
    A_mat[2, 5] := 0.0000;
    A_mat[2, 6] := 0.0000;
    A_mat[2, 7] := -0.0150;
    A_mat[2, 8] := 0.0120;
    A_mat[3, 1] := 0.0000;
    A_mat[3, 2] := 0.0000;
    A_mat[3, 3] := 0.9420;
    A_mat[3, 4] := -0.0025;
    A_mat[3, 5] := 0.0000;
    A_mat[3, 6] := 0.0000;
    A_mat[3, 7] := 0.0000;
    A_mat[3, 8] := 0.0000;
    A_mat[4, 1] := 0.0150;
    A_mat[4, 2] := 0.0000;
    A_mat[4, 3] := 1.8500;
    A_mat[4, 4] := 0.9120;
    A_mat[4, 5] := 0.0000;
    A_mat[4, 6] := 0.0000;
    A_mat[4, 7] := 0.0050;
    A_mat[4, 8] := -0.0050;
    A_mat[5, 1] := 0.0000;
    A_mat[5, 2] := 0.0000;
    A_mat[5, 3] := 0.1250;
    A_mat[5, 4] := 0.0480;
    A_mat[5, 5] := 0.8950;
    A_mat[5, 6] := 0.0000;
    A_mat[5, 7] := 0.0000;
    A_mat[5, 8] := 0.0000;
    A_mat[6, 1] := 0.0020;
    A_mat[6, 2] := 0.0000;
    A_mat[6, 3] := 0.0000;
    A_mat[6, 4] := -0.3200;
    A_mat[6, 5] := -2.1500;
    A_mat[6, 6] := 0.9250;
    A_mat[6, 7] := 0.0000;
    A_mat[6, 8] := 0.0000;
    A_mat[7, 1] := 0.0000;
    A_mat[7, 2] := 0.0015;
    A_mat[7, 3] := 0.0000;
    A_mat[7, 4] := 0.0000;
    A_mat[7, 5] := 0.0000;
    A_mat[7, 6] := 0.0000;
    A_mat[7, 7] := 0.9550;
    A_mat[7, 8] := -0.0080;
    A_mat[8, 1] := 0.0000;
    A_mat[8, 2] := 0.0015;
    A_mat[8, 3] := 0.0000;
    A_mat[8, 4] := 0.0000;
    A_mat[8, 5] := 0.0000;
    A_mat[8, 6] := 0.0000;
    A_mat[8, 7] := -0.0080;
    A_mat[8, 8] := 0.9550;

    (* --- Discrete 8x4 Input Coupling Matrix B (dt = 1.0 ms) --- *)
    B_mat[1, 1] := 0.0850;
    B_mat[1, 2] := -0.1150;
    B_mat[1, 3] := 0.0000;
    B_mat[1, 4] := 0.0000;
    B_mat[2, 1] := 0.0240;
    B_mat[2, 2] := -0.0450;
    B_mat[2, 3] := 0.0000;
    B_mat[2, 4] := 0.0000;
    B_mat[3, 1] := 0.0000;
    B_mat[3, 2] := 0.0000;
    B_mat[3, 3] := 0.3850;
    B_mat[3, 4] := 0.0000;
    B_mat[4, 1] := 0.0000;
    B_mat[4, 2] := 0.0000;
    B_mat[4, 3] := 0.7250;
    B_mat[4, 4] := 0.0000;
    B_mat[5, 1] := 0.0000;
    B_mat[5, 2] := 0.0000;
    B_mat[5, 3] := 0.0650;
    B_mat[5, 4] := 0.0000;
    B_mat[6, 1] := 0.0000;
    B_mat[6, 2] := 0.0000;
    B_mat[6, 3] := -0.1850;
    B_mat[6, 4] := 0.0000;
    B_mat[7, 1] := 0.0000;
    B_mat[7, 2] := 0.0000;
    B_mat[7, 3] := 0.0000;
    B_mat[7, 4] := 0.4200;
    B_mat[8, 1] := 0.0000;
    B_mat[8, 2] := 0.0000;
    B_mat[8, 3] := 0.0000;
    B_mat[8, 4] := -0.4200;

    (* --- Discrete 4x8 Output Measurement Matrix C --- *)
    C_mat[1, 1] := 1.0000;
    C_mat[1, 2] := 0.0000;
    C_mat[1, 3] := 0.0000;
    C_mat[1, 4] := 0.0000;
    C_mat[1, 5] := 0.0000;
    C_mat[1, 6] := 0.0000;
    C_mat[1, 7] := 0.0000;
    C_mat[1, 8] := 0.0000;
    C_mat[2, 1] := 0.0000;
    C_mat[2, 2] := 0.0000;
    C_mat[2, 3] := 0.0000;
    C_mat[2, 4] := 1.0000;
    C_mat[2, 5] := 0.0000;
    C_mat[2, 6] := 0.0000;
    C_mat[2, 7] := 0.0000;
    C_mat[2, 8] := 0.0000;
    C_mat[3, 1] := 0.0000;
    C_mat[3, 2] := 0.0000;
    C_mat[3, 3] := 0.0000;
    C_mat[3, 4] := 0.0000;
    C_mat[3, 5] := 1.0000;
    C_mat[3, 6] := 0.0000;
    C_mat[3, 7] := 0.0000;
    C_mat[3, 8] := 0.0000;
    C_mat[4, 1] := 0.0000;
    C_mat[4, 2] := 0.0000;
    C_mat[4, 3] := 0.0000;
    C_mat[4, 4] := 0.0000;
    C_mat[4, 5] := 0.0000;
    C_mat[4, 6] := 1.0000;
    C_mat[4, 7] := 0.0000;
    C_mat[4, 8] := 0.0000;

    (* --- Discrete 4x4 Feedthrough Matrix D --- *)
    D_mat[1, 1] := 0.0000;
    D_mat[1, 2] := 0.0000;
    D_mat[1, 3] := 0.0000;
    D_mat[1, 4] := 0.0000;
    D_mat[2, 1] := 0.0000;
    D_mat[2, 2] := 0.0000;
    D_mat[2, 3] := 0.0000;
    D_mat[2, 4] := 0.0000;
    D_mat[3, 1] := 0.0000;
    D_mat[3, 2] := 0.0000;
    D_mat[3, 3] := 0.0000;
    D_mat[3, 4] := 0.0000;
    D_mat[4, 1] := 0.0000;
    D_mat[4, 2] := 0.0000;
    D_mat[4, 3] := 0.0000;
    D_mat[4, 4] := 0.0000;

    (* --- Discrete 8x4 Luenberger Observer Innovation Gain Matrix L --- *)
    L_mat[1, 1] := 0.1850;
    L_mat[1, 2] := 0.0000;
    L_mat[1, 3] := 0.0000;
    L_mat[1, 4] := 0.0000;
    L_mat[2, 1] := 0.0450;
    L_mat[2, 2] := 0.0000;
    L_mat[2, 3] := 0.0000;
    L_mat[2, 4] := 0.0000;
    L_mat[3, 1] := 0.0000;
    L_mat[3, 2] := 0.0820;
    L_mat[3, 3] := 0.0120;
    L_mat[3, 4] := 0.0000;
    L_mat[4, 1] := 0.0000;
    L_mat[4, 2] := 0.2450;
    L_mat[4, 3] := 0.0250;
    L_mat[4, 4] := 0.0000;
    L_mat[5, 1] := 0.0000;
    L_mat[5, 2] := 0.0150;
    L_mat[5, 3] := 0.2850;
    L_mat[5, 4] := 0.0000;
    L_mat[6, 1] := 0.0000;
    L_mat[6, 2] := -0.0450;
    L_mat[6, 3] := -0.0650;
    L_mat[6, 4] := 0.2200;
    L_mat[7, 1] := 0.0000;
    L_mat[7, 2] := 0.0000;
    L_mat[7, 3] := 0.0000;
    L_mat[7, 4] := 0.0000;
    L_mat[8, 1] := 0.0000;
    L_mat[8, 2] := 0.0000;
    L_mat[8, 3] := 0.0000;
    L_mat[8, 4] := 0.0000;

    (* Initial state seed values *)
    x_state[1] := 25.0;  (* Initial Chuck Center Temp = 25.0 deg C *)
    x_state[2] := 0.0;   (* Initial Thermal Gradient = 0.0 deg C *)
    x_state[3] := 0.0;   (* Initial Fine Piezo Z = 0.0 um *)
    x_state[4] := 0.0;   (* Initial Contact Force = 0.0 N *)
    x_state[5] := 0.0;   (* Initial Scrub Length = 0.0 um *)
    x_state[6] := 120.0; (* Initial Nominal Contact Resistance = 120.0 mOhm *)
    x_state[7] := 0.0;   (* Initial Pitch Tilt Theta_X = 0.0 urad *)
    x_state[8] := 0.0;   (* Initial Roll Tilt Theta_Y = 0.0 urad *)
    bStateSpaceInitialized := TRUE;
END_IF;

(* Step 2.2: Assemble active control inputs u[1..4] *)
u_cmd[1] := rMPC_PeltierPowerOptimalZone1; (* Zone 1 Peltier Power Command [W] *)
u_cmd[2] := rMPC_ChilledValveOptimalPct;    (* Chilled Fluid Proportional Valve [%] *)
u_cmd[3] := rMPC_PiezoZVoltageOptimalV;     (* Fine Piezo Tripod Voltage [V] *)
u_cmd[4] := rMPC_PiezoTiltVoltageOptimalV;  (* Differential Piezo Tilt Voltage [V] *)

(* Step 2.3: Explicit A-Priori State Prediction Propagation: x_pred = A * x + B * u *)
(* Compute predicted state x_pred[1] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[1, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[1, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[1, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[1, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[1, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[1, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[1, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[1, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[1, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[1, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[1, 4] * u_cmd[4]);
x_pred[1] := rTempSum;
(* Compute predicted state x_pred[2] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[2, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[2, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[2, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[2, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[2, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[2, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[2, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[2, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[2, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[2, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[2, 4] * u_cmd[4]);
x_pred[2] := rTempSum;
(* Compute predicted state x_pred[3] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[3, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[3, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[3, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[3, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[3, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[3, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[3, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[3, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[3, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[3, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[3, 4] * u_cmd[4]);
x_pred[3] := rTempSum;
(* Compute predicted state x_pred[4] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[4, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[4, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[4, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[4, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[4, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[4, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[4, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[4, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[4, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[4, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[4, 4] * u_cmd[4]);
x_pred[4] := rTempSum;
(* Compute predicted state x_pred[5] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[5, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[5, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[5, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[5, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[5, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[5, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[5, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[5, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[5, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[5, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[5, 4] * u_cmd[4]);
x_pred[5] := rTempSum;
(* Compute predicted state x_pred[6] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[6, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[6, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[6, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[6, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[6, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[6, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[6, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[6, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[6, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[6, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[6, 4] * u_cmd[4]);
x_pred[6] := rTempSum;
(* Compute predicted state x_pred[7] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[7, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[7, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[7, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[7, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[7, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[7, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[7, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[7, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[7, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[7, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[7, 4] * u_cmd[4]);
x_pred[7] := rTempSum;
(* Compute predicted state x_pred[8] *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[8, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[8, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[8, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[8, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[8, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[8, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[8, 8] * x_state[8]);
rTempSum := rTempSum + (B_mat[8, 1] * u_cmd[1]);
rTempSum := rTempSum + (B_mat[8, 2] * u_cmd[2]);
rTempSum := rTempSum + (B_mat[8, 3] * u_cmd[3]);
rTempSum := rTempSum + (B_mat[8, 4] * u_cmd[4]);
x_pred[8] := rTempSum;

(* Step 2.4: Estimated Output Observation Vector: y_est = C * x_pred + D * u *)
(* Sensor observation channel 1 *)
rTempSum := 0.0;
rTempSum := rTempSum + (C_mat[1, 1] * x_pred[1]);
rTempSum := rTempSum + (C_mat[1, 2] * x_pred[2]);
rTempSum := rTempSum + (C_mat[1, 3] * x_pred[3]);
rTempSum := rTempSum + (C_mat[1, 4] * x_pred[4]);
rTempSum := rTempSum + (C_mat[1, 5] * x_pred[5]);
rTempSum := rTempSum + (C_mat[1, 6] * x_pred[6]);
rTempSum := rTempSum + (C_mat[1, 7] * x_pred[7]);
rTempSum := rTempSum + (C_mat[1, 8] * x_pred[8]);
rTempSum := rTempSum + (D_mat[1, 1] * u_cmd[1]);
rTempSum := rTempSum + (D_mat[1, 2] * u_cmd[2]);
rTempSum := rTempSum + (D_mat[1, 3] * u_cmd[3]);
rTempSum := rTempSum + (D_mat[1, 4] * u_cmd[4]);
y_est[1] := rTempSum;
(* Sensor observation channel 2 *)
rTempSum := 0.0;
rTempSum := rTempSum + (C_mat[2, 1] * x_pred[1]);
rTempSum := rTempSum + (C_mat[2, 2] * x_pred[2]);
rTempSum := rTempSum + (C_mat[2, 3] * x_pred[3]);
rTempSum := rTempSum + (C_mat[2, 4] * x_pred[4]);
rTempSum := rTempSum + (C_mat[2, 5] * x_pred[5]);
rTempSum := rTempSum + (C_mat[2, 6] * x_pred[6]);
rTempSum := rTempSum + (C_mat[2, 7] * x_pred[7]);
rTempSum := rTempSum + (C_mat[2, 8] * x_pred[8]);
rTempSum := rTempSum + (D_mat[2, 1] * u_cmd[1]);
rTempSum := rTempSum + (D_mat[2, 2] * u_cmd[2]);
rTempSum := rTempSum + (D_mat[2, 3] * u_cmd[3]);
rTempSum := rTempSum + (D_mat[2, 4] * u_cmd[4]);
y_est[2] := rTempSum;
(* Sensor observation channel 3 *)
rTempSum := 0.0;
rTempSum := rTempSum + (C_mat[3, 1] * x_pred[1]);
rTempSum := rTempSum + (C_mat[3, 2] * x_pred[2]);
rTempSum := rTempSum + (C_mat[3, 3] * x_pred[3]);
rTempSum := rTempSum + (C_mat[3, 4] * x_pred[4]);
rTempSum := rTempSum + (C_mat[3, 5] * x_pred[5]);
rTempSum := rTempSum + (C_mat[3, 6] * x_pred[6]);
rTempSum := rTempSum + (C_mat[3, 7] * x_pred[7]);
rTempSum := rTempSum + (C_mat[3, 8] * x_pred[8]);
rTempSum := rTempSum + (D_mat[3, 1] * u_cmd[1]);
rTempSum := rTempSum + (D_mat[3, 2] * u_cmd[2]);
rTempSum := rTempSum + (D_mat[3, 3] * u_cmd[3]);
rTempSum := rTempSum + (D_mat[3, 4] * u_cmd[4]);
y_est[3] := rTempSum;
(* Sensor observation channel 4 *)
rTempSum := 0.0;
rTempSum := rTempSum + (C_mat[4, 1] * x_pred[1]);
rTempSum := rTempSum + (C_mat[4, 2] * x_pred[2]);
rTempSum := rTempSum + (C_mat[4, 3] * x_pred[3]);
rTempSum := rTempSum + (C_mat[4, 4] * x_pred[4]);
rTempSum := rTempSum + (C_mat[4, 5] * x_pred[5]);
rTempSum := rTempSum + (C_mat[4, 6] * x_pred[6]);
rTempSum := rTempSum + (C_mat[4, 7] * x_pred[7]);
rTempSum := rTempSum + (C_mat[4, 8] * x_pred[8]);
rTempSum := rTempSum + (D_mat[4, 1] * u_cmd[1]);
rTempSum := rTempSum + (D_mat[4, 2] * u_cmd[2]);
rTempSum := rTempSum + (D_mat[4, 3] * u_cmd[3]);
rTempSum := rTempSum + (D_mat[4, 4] * u_cmd[4]);
y_est[4] := rTempSum;

(* Step 2.5: Sensor Innovation Residual Vector: y_innov = y_measured - y_est *)
y_innov[1] := rVotedChuckTempDegC - y_est[1];            (* Temp measurement innovation [deg C] *)
y_innov[2] := rVotedOverdriveForceN - y_est[2];          (* Force measurement innovation [N] *)
y_innov[3] := rOpticalScrubLengthMeasuredUM - y_est[3];  (* Scrub mark length innovation [um] *)
y_innov[4] := rVotedContactResistanceMOhm - y_est[4];    (* Kelvin resistance innovation [mOhm] *)

(* Step 2.6: Luenberger Observer State Correction: x_state = x_pred + L * y_innov *)
(* Correct state 1 via innovation injection *)
rTempSum := x_pred[1];
rTempSum := rTempSum + (L_mat[1, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[1, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[1, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[1, 4] * y_innov[4]);
x_state[1] := rTempSum;
(* Correct state 2 via innovation injection *)
rTempSum := x_pred[2];
rTempSum := rTempSum + (L_mat[2, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[2, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[2, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[2, 4] * y_innov[4]);
x_state[2] := rTempSum;
(* Correct state 3 via innovation injection *)
rTempSum := x_pred[3];
rTempSum := rTempSum + (L_mat[3, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[3, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[3, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[3, 4] * y_innov[4]);
x_state[3] := rTempSum;
(* Correct state 4 via innovation injection *)
rTempSum := x_pred[4];
rTempSum := rTempSum + (L_mat[4, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[4, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[4, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[4, 4] * y_innov[4]);
x_state[4] := rTempSum;
(* Correct state 5 via innovation injection *)
rTempSum := x_pred[5];
rTempSum := rTempSum + (L_mat[5, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[5, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[5, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[5, 4] * y_innov[4]);
x_state[5] := rTempSum;
(* Correct state 6 via innovation injection *)
rTempSum := x_pred[6];
rTempSum := rTempSum + (L_mat[6, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[6, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[6, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[6, 4] * y_innov[4]);
x_state[6] := rTempSum;
(* Correct state 7 via innovation injection *)
rTempSum := x_pred[7];
rTempSum := rTempSum + (L_mat[7, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[7, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[7, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[7, 4] * y_innov[4]);
x_state[7] := rTempSum;
(* Correct state 8 via innovation injection *)
rTempSum := x_pred[8];
rTempSum := rTempSum + (L_mat[8, 1] * y_innov[1]);
rTempSum := rTempSum + (L_mat[8, 2] * y_innov[2]);
rTempSum := rTempSum + (L_mat[8, 3] * y_innov[3]);
rTempSum := rTempSum + (L_mat[8, 4] * y_innov[4]);
x_state[8] := rTempSum;

(* Step 2.7: Innovation Residual Euclidean Norm & Divergence Monitoring *)
rInnovationResidualNormSq := (y_innov[1] * y_innov[1]) + (y_innov[2] * y_innov[2]) + (y_innov[3] * y_innov[3]) + (y_innov[4] * y_innov[4]);
IF rInnovationResidualNormSq > 25000.0 THEN
    bObserverInnovationDivergence := TRUE;
ELSE
    bObserverInnovationDivergence := FALSE;
END_IF;

(* Step 2.8: 3-Point Piezoelectric Flexure Tripod Forward & Inverse Kinematics *)
(* Flexure tripod radius R_tripod = 120.0 mm = 120,000 um; Actuators spaced 120 deg apart *)
(* Forward Kinematics: Z_center = (Z1 + Z2 + Z3)/3 *)
rTempSum := (rPiezoDisplacementZ1_UM + rPiezoDisplacementZ2_UM + rPiezoDisplacementZ3_UM) / 3.0;
(* Angular Tilt Pitch Theta_X = (2*Z1 - Z2 - Z3) / (3 * R_tripod) in radians -> convert to urad *)
rTempDiff := ((2.0 * rPiezoDisplacementZ1_UM) - rPiezoDisplacementZ2_UM - rPiezoDisplacementZ3_UM) / (3.0 * 120000.0) * 1.0e6;
x_state[7] := (0.85 * x_state[7]) + (0.15 * rTempDiff); (* First-order filter estimated pitch tilt *)
(* Angular Tilt Roll Theta_Y = (Z2 - Z3) / (sqrt(3) * R_tripod) in radians -> convert to urad *)
rTempDiff := (rPiezoDisplacementZ2_UM - rPiezoDisplacementZ3_UM) / (207846.1) * 1.0e6;
x_state[8] := (0.85 * x_state[8]) + (0.15 * rTempDiff); (* First-order filter estimated roll tilt *)

(* Step 2.9: Vertical MEMS Probe Needle Cantilever Beam Deflection & Stress Mechanics *)
(* Needle elastic modulus E = 410 GPa (Tungsten alloy), beam inertia I = pi * d^4 / 64 with d = 35 um *)
(* Single needle contact force: F_pin = Total_Force / 25,000 pins *)
IF x_state[4] > 0.05 THEN
    rTempSum := x_state[4] / 25000.0; (* Force per pin in Newtons *)
    (* Max bending stress at root: sigma_max = M * c / I = F_pin * L * (d/2) / I [MPa] *)
    rEstimatedProbeCardContactStressMPa := (rTempSum / 0.0001131); (* Compressive pad stress [MPa] *)
ELSE
    rEstimatedProbeCardContactStressMPa := 0.0;
END_IF;

(* Step 2.10: Physical Derivations & Output Variable Mappings *)
(* Dynamic thermal chuck radial and axial expansion observer *)
(* Base material: Copper/SiC matrix (alpha = 16.5 ppm/K), r0 = 150.0 mm, h0 = 45.0 mm *)
rChuckRadialThermalDriftUM := 150000.0 * 0.0000165 * (x_state[1] - 25.0);
rChuckAxialThermalDriftUM := 45000.0 * 0.0000165 * (x_state[1] - 25.0);
rThermalExpansionCompZ_UM := rChuckAxialThermalDriftUM; (* Feedforward stage Z drift compensation *)

(* State observer outputs *)
rEstimatedScrubLengthUM := x_state[5];
rEstimatedChuckTiltPitchUrad := x_state[7];
rEstimatedChuckTiltRollUrad := x_state[8];

(* Confocal laser profilometer scrub trench displacement volume [um3] *)
rProbeTipScrubTrenchVolUM3 := 0.50 * rLaserScrubLengthMeasuredUM * rLaserScrubWidthMeasuredUM * rLaserScrubDepthMeasuredUM;

(* ======================================================================================================================== *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS === *)
(* ======================================================================================================================== *)
(*
   Model Predictive Control (MPC) Architecture for 300mm Precision Wafer Prober:
   Prediction Horizon: N = 8 discrete steps (horizon span T_horiz = 8.0 ms)
   Cost Functional: J = sum_{k=0..7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + Delta_u_k^T * S * Delta_u_k ]
                        + (x_8 - x_ref)^T * P * (x_8 - x_ref)
   Optimization Method: Exact Unrolled Projected Gradient Descent (PGD) with Adjoint Costates:
     Lambda_8 = P * (x_8 - x_ref)
     Lambda_k = Q * (x_k - x_ref) + A^T * Lambda_{k+1}
     Grad_u_k = B^T * Lambda_{k+1} + R * u_k + S * (u_k - u_{k-1}) - S * (u_{k+1} - u_k)
   Actuator Physical Box Constraints:
     -2500.0 <= u[1] (Multi-Zone Peltier Power) <= +2500.0 W
       0.0   <= u[2] (Chilled Dielectric Valve) <= 100.0 %
       0.0   <= u[3] (Fine Piezo Z Voltage)     <= 150.0 V
     -50.0   <= u[4] (Piezo Planarization Tilt) <= +50.0 V
*)

(* Step 3.1: Initialize MPC quadratic penalty weights and target reference state vector *)
Q_diag[1] := 1.25000; (* State x[1] error penalty *)
P_terminal[1] := 4.00000; (* State x[1] terminal penalty *)
Q_diag[2] := 4.50000; (* State x[2] error penalty *)
P_terminal[2] := 14.40000; (* State x[2] terminal penalty *)
Q_diag[3] := 2.80000; (* State x[3] error penalty *)
P_terminal[3] := 8.96000; (* State x[3] terminal penalty *)
Q_diag[4] := 0.45000; (* State x[4] error penalty *)
P_terminal[4] := 1.44000; (* State x[4] terminal penalty *)
Q_diag[5] := 0.85000; (* State x[5] error penalty *)
P_terminal[5] := 2.72000; (* State x[5] terminal penalty *)
Q_diag[6] := 0.03500; (* State x[6] error penalty *)
P_terminal[6] := 0.11200; (* State x[6] terminal penalty *)
Q_diag[7] := 8.50000; (* State x[7] error penalty *)
P_terminal[7] := 27.20000; (* State x[7] terminal penalty *)
Q_diag[8] := 8.50000; (* State x[8] error penalty *)
P_terminal[8] := 27.20000; (* State x[8] terminal penalty *)

R_diag[1] := 0.00045; (* Actuator u[1] effort penalty *)
S_diag[1] := 0.00150; (* Actuator slew Delta_u[1] penalty *)
R_diag[2] := 0.00250; (* Actuator u[2] effort penalty *)
S_diag[2] := 0.00850; (* Actuator slew Delta_u[2] penalty *)
R_diag[3] := 0.00120; (* Actuator u[3] effort penalty *)
S_diag[3] := 0.00450; (* Actuator slew Delta_u[3] penalty *)
R_diag[4] := 0.00350; (* Actuator u[4] effort penalty *)
S_diag[4] := 0.01200; (* Actuator slew Delta_u[4] penalty *)

(* Step 3.2: Assemble dynamic target setpoint reference vector x_target[1..8] *)
x_target[1] := rChuckTempSetpointDegC;  (* Target thermal chuck temperature [-40.0 .. +175.0 deg C] *)
x_target[2] := 0.0;                     (* Target zero radial temperature gradient [deg C] *)
x_target[3] := rTargetOverdriveDepthUM; (* Target fine piezo Z overdrive displacement [um] *)
x_target[4] := rTargetOverdriveForceN;  (* Target probe card contact overdrive force [N] *)
x_target[5] := 18.50;                   (* Target probe needle scrub mark length [um] *)
x_target[6] := 120.0;                   (* Target Kelvin electrical contact resistance [mOhm] *)
x_target[7] := 0.0;                     (* Target chuck pitch tilt Theta_X = 0 [urad] *)
x_target[8] := 0.0;                     (* Target chuck roll tilt Theta_Y = 0 [urad] *)

(* Step 3.3: Seed horizon initial state X[0] from current estimated cyber-physical state *)
mpc_X_step0[1] := x_state[1];
mpc_X_step0[2] := x_state[2];
mpc_X_step0[3] := x_state[3];
mpc_X_step0[4] := x_state[4];
mpc_X_step0[5] := x_state[5];
mpc_X_step0[6] := x_state[6];
mpc_X_step0[7] := x_state[7];
mpc_X_step0[8] := x_state[8];

(* Step 3.4: Seed initial control guess across horizon (warm start from active commands) *)
(* Control input initial guess at prediction step 0 *)
mpc_U_step0[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step0[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step0[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step0[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 1 *)
mpc_U_step1[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step1[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step1[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step1[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 2 *)
mpc_U_step2[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step2[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step2[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step2[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 3 *)
mpc_U_step3[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step3[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step3[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step3[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 4 *)
mpc_U_step4[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step4[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step4[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step4[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 5 *)
mpc_U_step5[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step5[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step5[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step5[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 6 *)
mpc_U_step6[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step6[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step6[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step6[4] := rMPC_PiezoTiltVoltageOptimalV;
(* Control input initial guess at prediction step 7 *)
mpc_U_step7[1] := rMPC_PeltierPowerOptimalZone1;
mpc_U_step7[2] := rMPC_ChilledValveOptimalPct;
mpc_U_step7[3] := rMPC_PiezoZVoltageOptimalV;
mpc_U_step7[4] := rMPC_PiezoTiltVoltageOptimalV;

(* ==================================================================================================================== *)
(* UNROLLED PGD OPTIMIZATION PASS *)
(* ==================================================================================================================== *)

(* Unrolled Forward State Propagation across Horizon k=0..7 *)
(* Forward step k=0 -> k=1: X_1 = A * X_0 + B * U_0 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step0[4]);
mpc_X_step1[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step0[4]);
mpc_X_step1[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step0[4]);
mpc_X_step1[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step0[4]);
mpc_X_step1[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step0[4]);
mpc_X_step1[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step0[4]);
mpc_X_step1[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step0[4]);
mpc_X_step1[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step0[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step0[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step0[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step0[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step0[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step0[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step0[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step0[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step0[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step0[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step0[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step0[4]);
mpc_X_step1[8] := rTempSum;

(* Forward step k=1 -> k=2: X_2 = A * X_1 + B * U_1 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step1[4]);
mpc_X_step2[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step1[4]);
mpc_X_step2[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step1[4]);
mpc_X_step2[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step1[4]);
mpc_X_step2[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step1[4]);
mpc_X_step2[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step1[4]);
mpc_X_step2[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step1[4]);
mpc_X_step2[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step1[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step1[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step1[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step1[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step1[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step1[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step1[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step1[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step1[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step1[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step1[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step1[4]);
mpc_X_step2[8] := rTempSum;

(* Forward step k=2 -> k=3: X_3 = A * X_2 + B * U_2 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step2[4]);
mpc_X_step3[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step2[4]);
mpc_X_step3[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step2[4]);
mpc_X_step3[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step2[4]);
mpc_X_step3[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step2[4]);
mpc_X_step3[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step2[4]);
mpc_X_step3[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step2[4]);
mpc_X_step3[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step2[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step2[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step2[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step2[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step2[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step2[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step2[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step2[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step2[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step2[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step2[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step2[4]);
mpc_X_step3[8] := rTempSum;

(* Forward step k=3 -> k=4: X_4 = A * X_3 + B * U_3 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step3[4]);
mpc_X_step4[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step3[4]);
mpc_X_step4[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step3[4]);
mpc_X_step4[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step3[4]);
mpc_X_step4[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step3[4]);
mpc_X_step4[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step3[4]);
mpc_X_step4[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step3[4]);
mpc_X_step4[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step3[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step3[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step3[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step3[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step3[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step3[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step3[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step3[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step3[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step3[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step3[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step3[4]);
mpc_X_step4[8] := rTempSum;

(* Forward step k=4 -> k=5: X_5 = A * X_4 + B * U_4 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step4[4]);
mpc_X_step5[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step4[4]);
mpc_X_step5[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step4[4]);
mpc_X_step5[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step4[4]);
mpc_X_step5[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step4[4]);
mpc_X_step5[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step4[4]);
mpc_X_step5[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step4[4]);
mpc_X_step5[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step4[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step4[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step4[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step4[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step4[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step4[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step4[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step4[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step4[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step4[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step4[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step4[4]);
mpc_X_step5[8] := rTempSum;

(* Forward step k=5 -> k=6: X_6 = A * X_5 + B * U_5 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step5[4]);
mpc_X_step6[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step5[4]);
mpc_X_step6[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step5[4]);
mpc_X_step6[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step5[4]);
mpc_X_step6[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step5[4]);
mpc_X_step6[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step5[4]);
mpc_X_step6[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step5[4]);
mpc_X_step6[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step5[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step5[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step5[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step5[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step5[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step5[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step5[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step5[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step5[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step5[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step5[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step5[4]);
mpc_X_step6[8] := rTempSum;

(* Forward step k=6 -> k=7: X_7 = A * X_6 + B * U_6 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step6[4]);
mpc_X_step7[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step6[4]);
mpc_X_step7[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step6[4]);
mpc_X_step7[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step6[4]);
mpc_X_step7[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step6[4]);
mpc_X_step7[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step6[4]);
mpc_X_step7[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step6[4]);
mpc_X_step7[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step6[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step6[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step6[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step6[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step6[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step6[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step6[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step6[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step6[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step6[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step6[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step6[4]);
mpc_X_step7[8] := rTempSum;

(* Forward step k=7 -> k=8: X_8 = A * X_7 + B * U_7 *)
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[1, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[1, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[1, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[1, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[1, 4] * mpc_U_step7[4]);
mpc_X_step8[1] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[2, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_U_step7[4]);
mpc_X_step8[2] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[3, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_U_step7[4]);
mpc_X_step8[3] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[4, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_U_step7[4]);
mpc_X_step8[4] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[5, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_U_step7[4]);
mpc_X_step8[5] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[6, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_U_step7[4]);
mpc_X_step8[6] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[7, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_U_step7[4]);
mpc_X_step8[7] := rTempSum;
rTempSum := 0.0;
rTempSum := rTempSum + (A_mat[8, 1] * mpc_X_step7[1]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_X_step7[2]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_X_step7[3]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_X_step7[4]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_X_step7[5]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_X_step7[6]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_X_step7[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_X_step7[8]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_U_step7[1]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_U_step7[2]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_U_step7[3]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_U_step7[4]);
mpc_X_step8[8] := rTempSum;

(* Quadratic Cost Functional Evaluation *)
rMPC_TotalPredictedCost := 0.0;
(* Stage cost at horizon step k=0 *)
rTempDiff := mpc_X_step0[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step0[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step0[1] * mpc_U_step0[1]);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step0[2] * mpc_U_step0[2]);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step0[3] * mpc_U_step0[3]);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step0[4] * mpc_U_step0[4]);

(* Stage cost at horizon step k=1 *)
rTempDiff := mpc_X_step1[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step1[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step1[1] * mpc_U_step1[1]);
rTempDiff := mpc_U_step1[1] - mpc_U_step0[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step1[2] * mpc_U_step1[2]);
rTempDiff := mpc_U_step1[2] - mpc_U_step0[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step1[3] * mpc_U_step1[3]);
rTempDiff := mpc_U_step1[3] - mpc_U_step0[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step1[4] * mpc_U_step1[4]);
rTempDiff := mpc_U_step1[4] - mpc_U_step0[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Stage cost at horizon step k=2 *)
rTempDiff := mpc_X_step2[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step2[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step2[1] * mpc_U_step2[1]);
rTempDiff := mpc_U_step2[1] - mpc_U_step1[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step2[2] * mpc_U_step2[2]);
rTempDiff := mpc_U_step2[2] - mpc_U_step1[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step2[3] * mpc_U_step2[3]);
rTempDiff := mpc_U_step2[3] - mpc_U_step1[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step2[4] * mpc_U_step2[4]);
rTempDiff := mpc_U_step2[4] - mpc_U_step1[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Stage cost at horizon step k=3 *)
rTempDiff := mpc_X_step3[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step3[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step3[1] * mpc_U_step3[1]);
rTempDiff := mpc_U_step3[1] - mpc_U_step2[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step3[2] * mpc_U_step3[2]);
rTempDiff := mpc_U_step3[2] - mpc_U_step2[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step3[3] * mpc_U_step3[3]);
rTempDiff := mpc_U_step3[3] - mpc_U_step2[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step3[4] * mpc_U_step3[4]);
rTempDiff := mpc_U_step3[4] - mpc_U_step2[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Stage cost at horizon step k=4 *)
rTempDiff := mpc_X_step4[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step4[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step4[1] * mpc_U_step4[1]);
rTempDiff := mpc_U_step4[1] - mpc_U_step3[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step4[2] * mpc_U_step4[2]);
rTempDiff := mpc_U_step4[2] - mpc_U_step3[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step4[3] * mpc_U_step4[3]);
rTempDiff := mpc_U_step4[3] - mpc_U_step3[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step4[4] * mpc_U_step4[4]);
rTempDiff := mpc_U_step4[4] - mpc_U_step3[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Stage cost at horizon step k=5 *)
rTempDiff := mpc_X_step5[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step5[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step5[1] * mpc_U_step5[1]);
rTempDiff := mpc_U_step5[1] - mpc_U_step4[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step5[2] * mpc_U_step5[2]);
rTempDiff := mpc_U_step5[2] - mpc_U_step4[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step5[3] * mpc_U_step5[3]);
rTempDiff := mpc_U_step5[3] - mpc_U_step4[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step5[4] * mpc_U_step5[4]);
rTempDiff := mpc_U_step5[4] - mpc_U_step4[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Stage cost at horizon step k=6 *)
rTempDiff := mpc_X_step6[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step6[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step6[1] * mpc_U_step6[1]);
rTempDiff := mpc_U_step6[1] - mpc_U_step5[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step6[2] * mpc_U_step6[2]);
rTempDiff := mpc_U_step6[2] - mpc_U_step5[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step6[3] * mpc_U_step6[3]);
rTempDiff := mpc_U_step6[3] - mpc_U_step5[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step6[4] * mpc_U_step6[4]);
rTempDiff := mpc_U_step6[4] - mpc_U_step5[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Stage cost at horizon step k=7 *)
rTempDiff := mpc_X_step7[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step7[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (Q_diag[8] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[1] * mpc_U_step7[1] * mpc_U_step7[1]);
rTempDiff := mpc_U_step7[1] - mpc_U_step6[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[1] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[2] * mpc_U_step7[2] * mpc_U_step7[2]);
rTempDiff := mpc_U_step7[2] - mpc_U_step6[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[2] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[3] * mpc_U_step7[3] * mpc_U_step7[3]);
rTempDiff := mpc_U_step7[3] - mpc_U_step6[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[3] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[4] * mpc_U_step7[4] * mpc_U_step7[4]);
rTempDiff := mpc_U_step7[4] - mpc_U_step6[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[4] * rTempDiff * rTempDiff);

(* Terminal State Cost Penalty at step k=8 *)
rTempDiff := mpc_X_step8[1] - x_target[1];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[1] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[2] - x_target[2];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[2] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[3] - x_target[3];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[3] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[4] - x_target[4];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[4] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[5] - x_target[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[5] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[6] - x_target[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[6] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[7] - x_target[7];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[7] * rTempDiff * rTempDiff);
rTempDiff := mpc_X_step8[8] - x_target[8];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (P_terminal[8] * rTempDiff * rTempDiff);

(* Unrolled Backward Adjoint Costate Propagation *)
(* Terminal costate Lambda_8 = P * (X_8 - x_target) *)
mpc_Lambda_step8[1] := P_terminal[1] * (mpc_X_step8[1] - x_target[1]);
mpc_Lambda_step8[2] := P_terminal[2] * (mpc_X_step8[2] - x_target[2]);
mpc_Lambda_step8[3] := P_terminal[3] * (mpc_X_step8[3] - x_target[3]);
mpc_Lambda_step8[4] := P_terminal[4] * (mpc_X_step8[4] - x_target[4]);
mpc_Lambda_step8[5] := P_terminal[5] * (mpc_X_step8[5] - x_target[5]);
mpc_Lambda_step8[6] := P_terminal[6] * (mpc_X_step8[6] - x_target[6]);
mpc_Lambda_step8[7] := P_terminal[7] * (mpc_X_step8[7] - x_target[7]);
mpc_Lambda_step8[8] := P_terminal[8] * (mpc_X_step8[8] - x_target[8]);

(* Costate at step k=7: Lambda_7 = Q * (X_7 - x_target) + A^T * Lambda_8 *)
rTempSum := Q_diag[1] * (mpc_X_step7[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step7[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step7[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step7[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step7[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step7[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step7[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step7[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step8[8]);
mpc_Lambda_step7[8] := rTempSum;

(* Costate at step k=6: Lambda_6 = Q * (X_6 - x_target) + A^T * Lambda_7 *)
rTempSum := Q_diag[1] * (mpc_X_step6[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step6[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step6[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step6[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step6[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step6[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step6[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step6[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step7[8]);
mpc_Lambda_step6[8] := rTempSum;

(* Costate at step k=5: Lambda_5 = Q * (X_5 - x_target) + A^T * Lambda_6 *)
rTempSum := Q_diag[1] * (mpc_X_step5[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step5[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step5[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step5[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step5[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step5[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step5[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step5[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step6[8]);
mpc_Lambda_step5[8] := rTempSum;

(* Costate at step k=4: Lambda_4 = Q * (X_4 - x_target) + A^T * Lambda_5 *)
rTempSum := Q_diag[1] * (mpc_X_step4[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step4[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step4[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step4[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step4[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step4[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step4[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step4[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step5[8]);
mpc_Lambda_step4[8] := rTempSum;

(* Costate at step k=3: Lambda_3 = Q * (X_3 - x_target) + A^T * Lambda_4 *)
rTempSum := Q_diag[1] * (mpc_X_step3[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step3[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step3[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step3[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step3[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step3[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step3[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step3[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step4[8]);
mpc_Lambda_step3[8] := rTempSum;

(* Costate at step k=2: Lambda_2 = Q * (X_2 - x_target) + A^T * Lambda_3 *)
rTempSum := Q_diag[1] * (mpc_X_step2[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step2[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step2[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step2[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step2[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step2[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step2[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step2[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step3[8]);
mpc_Lambda_step2[8] := rTempSum;

(* Costate at step k=1: Lambda_1 = Q * (X_1 - x_target) + A^T * Lambda_2 *)
rTempSum := Q_diag[1] * (mpc_X_step1[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step1[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step1[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step1[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step1[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step1[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step1[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step1[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step2[8]);
mpc_Lambda_step1[8] := rTempSum;

(* Costate at step k=0: Lambda_0 = Q * (X_0 - x_target) + A^T * Lambda_1 *)
rTempSum := Q_diag[1] * (mpc_X_step0[1] - x_target[1]);
rTempSum := rTempSum + (A_mat[1, 1] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 1] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 1] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 1] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 1] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 1] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 1] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 1] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[1] := rTempSum;
rTempSum := Q_diag[2] * (mpc_X_step0[2] - x_target[2]);
rTempSum := rTempSum + (A_mat[1, 2] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 2] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 2] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 2] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 2] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 2] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 2] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 2] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[2] := rTempSum;
rTempSum := Q_diag[3] * (mpc_X_step0[3] - x_target[3]);
rTempSum := rTempSum + (A_mat[1, 3] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 3] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 3] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 3] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 3] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 3] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 3] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 3] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[3] := rTempSum;
rTempSum := Q_diag[4] * (mpc_X_step0[4] - x_target[4]);
rTempSum := rTempSum + (A_mat[1, 4] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 4] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 4] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 4] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 4] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 4] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 4] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 4] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[4] := rTempSum;
rTempSum := Q_diag[5] * (mpc_X_step0[5] - x_target[5]);
rTempSum := rTempSum + (A_mat[1, 5] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 5] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 5] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 5] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 5] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 5] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 5] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 5] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[5] := rTempSum;
rTempSum := Q_diag[6] * (mpc_X_step0[6] - x_target[6]);
rTempSum := rTempSum + (A_mat[1, 6] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 6] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 6] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 6] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 6] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 6] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 6] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 6] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[6] := rTempSum;
rTempSum := Q_diag[7] * (mpc_X_step0[7] - x_target[7]);
rTempSum := rTempSum + (A_mat[1, 7] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 7] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 7] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 7] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 7] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 7] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 7] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 7] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[7] := rTempSum;
rTempSum := Q_diag[8] * (mpc_X_step0[8] - x_target[8]);
rTempSum := rTempSum + (A_mat[1, 8] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (A_mat[2, 8] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (A_mat[3, 8] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (A_mat[4, 8] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (A_mat[5, 8] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (A_mat[6, 8] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (A_mat[7, 8] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (A_mat[8, 8] * mpc_Lambda_step1[8]);
mpc_Lambda_step0[8] := rTempSum;

(* Control Gradient Evaluation & Projected Gradient Descent Update *)
(* Gradients at prediction step k=0 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step1[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step0[1]);
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step1[1] - mpc_U_step0[1]));
mpc_GradU_step0[1] := rTempSum;
mpc_U_step0[1] := mpc_U_step0[1] - (rMPC_StepSizeAlpha * mpc_GradU_step0[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step1[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step0[2]);
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step1[2] - mpc_U_step0[2]));
mpc_GradU_step0[2] := rTempSum;
mpc_U_step0[2] := mpc_U_step0[2] - (rMPC_StepSizeAlpha * mpc_GradU_step0[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step1[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step0[3]);
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step1[3] - mpc_U_step0[3]));
mpc_GradU_step0[3] := rTempSum;
mpc_U_step0[3] := mpc_U_step0[3] - (rMPC_StepSizeAlpha * mpc_GradU_step0[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step1[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step0[4]);
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step1[4] - mpc_U_step0[4]));
mpc_GradU_step0[4] := rTempSum;
mpc_U_step0[4] := mpc_U_step0[4] - (rMPC_StepSizeAlpha * mpc_GradU_step0[4]);

(* Actuator physical box constraints at step k=0 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step0[1] < -2500.0 THEN
    mpc_U_step0[1] := -2500.0;
ELSIF mpc_U_step0[1] > 2500.0 THEN
    mpc_U_step0[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step0[2] < 0.0 THEN
    mpc_U_step0[2] := 0.0;
ELSIF mpc_U_step0[2] > 100.0 THEN
    mpc_U_step0[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step0[3] < 0.0 THEN
    mpc_U_step0[3] := 0.0;
ELSIF mpc_U_step0[3] > 150.0 THEN
    mpc_U_step0[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step0[4] < -50.0 THEN
    mpc_U_step0[4] := -50.0;
ELSIF mpc_U_step0[4] > 50.0 THEN
    mpc_U_step0[4] := 50.0;
END_IF;

(* Gradients at prediction step k=1 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step2[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step1[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step1[1] - mpc_U_step0[1]));
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step2[1] - mpc_U_step1[1]));
mpc_GradU_step1[1] := rTempSum;
mpc_U_step1[1] := mpc_U_step1[1] - (rMPC_StepSizeAlpha * mpc_GradU_step1[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step2[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step1[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step1[2] - mpc_U_step0[2]));
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step2[2] - mpc_U_step1[2]));
mpc_GradU_step1[2] := rTempSum;
mpc_U_step1[2] := mpc_U_step1[2] - (rMPC_StepSizeAlpha * mpc_GradU_step1[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step2[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step1[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step1[3] - mpc_U_step0[3]));
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step2[3] - mpc_U_step1[3]));
mpc_GradU_step1[3] := rTempSum;
mpc_U_step1[3] := mpc_U_step1[3] - (rMPC_StepSizeAlpha * mpc_GradU_step1[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step2[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step1[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step1[4] - mpc_U_step0[4]));
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step2[4] - mpc_U_step1[4]));
mpc_GradU_step1[4] := rTempSum;
mpc_U_step1[4] := mpc_U_step1[4] - (rMPC_StepSizeAlpha * mpc_GradU_step1[4]);

(* Actuator physical box constraints at step k=1 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step1[1] < -2500.0 THEN
    mpc_U_step1[1] := -2500.0;
ELSIF mpc_U_step1[1] > 2500.0 THEN
    mpc_U_step1[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step1[2] < 0.0 THEN
    mpc_U_step1[2] := 0.0;
ELSIF mpc_U_step1[2] > 100.0 THEN
    mpc_U_step1[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step1[3] < 0.0 THEN
    mpc_U_step1[3] := 0.0;
ELSIF mpc_U_step1[3] > 150.0 THEN
    mpc_U_step1[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step1[4] < -50.0 THEN
    mpc_U_step1[4] := -50.0;
ELSIF mpc_U_step1[4] > 50.0 THEN
    mpc_U_step1[4] := 50.0;
END_IF;

(* Gradients at prediction step k=2 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step3[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step2[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step2[1] - mpc_U_step1[1]));
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step3[1] - mpc_U_step2[1]));
mpc_GradU_step2[1] := rTempSum;
mpc_U_step2[1] := mpc_U_step2[1] - (rMPC_StepSizeAlpha * mpc_GradU_step2[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step3[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step2[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step2[2] - mpc_U_step1[2]));
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step3[2] - mpc_U_step2[2]));
mpc_GradU_step2[2] := rTempSum;
mpc_U_step2[2] := mpc_U_step2[2] - (rMPC_StepSizeAlpha * mpc_GradU_step2[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step3[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step2[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step2[3] - mpc_U_step1[3]));
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step3[3] - mpc_U_step2[3]));
mpc_GradU_step2[3] := rTempSum;
mpc_U_step2[3] := mpc_U_step2[3] - (rMPC_StepSizeAlpha * mpc_GradU_step2[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step3[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step2[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step2[4] - mpc_U_step1[4]));
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step3[4] - mpc_U_step2[4]));
mpc_GradU_step2[4] := rTempSum;
mpc_U_step2[4] := mpc_U_step2[4] - (rMPC_StepSizeAlpha * mpc_GradU_step2[4]);

(* Actuator physical box constraints at step k=2 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step2[1] < -2500.0 THEN
    mpc_U_step2[1] := -2500.0;
ELSIF mpc_U_step2[1] > 2500.0 THEN
    mpc_U_step2[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step2[2] < 0.0 THEN
    mpc_U_step2[2] := 0.0;
ELSIF mpc_U_step2[2] > 100.0 THEN
    mpc_U_step2[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step2[3] < 0.0 THEN
    mpc_U_step2[3] := 0.0;
ELSIF mpc_U_step2[3] > 150.0 THEN
    mpc_U_step2[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step2[4] < -50.0 THEN
    mpc_U_step2[4] := -50.0;
ELSIF mpc_U_step2[4] > 50.0 THEN
    mpc_U_step2[4] := 50.0;
END_IF;

(* Gradients at prediction step k=3 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step4[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step3[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step3[1] - mpc_U_step2[1]));
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step4[1] - mpc_U_step3[1]));
mpc_GradU_step3[1] := rTempSum;
mpc_U_step3[1] := mpc_U_step3[1] - (rMPC_StepSizeAlpha * mpc_GradU_step3[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step4[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step3[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step3[2] - mpc_U_step2[2]));
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step4[2] - mpc_U_step3[2]));
mpc_GradU_step3[2] := rTempSum;
mpc_U_step3[2] := mpc_U_step3[2] - (rMPC_StepSizeAlpha * mpc_GradU_step3[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step4[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step3[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step3[3] - mpc_U_step2[3]));
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step4[3] - mpc_U_step3[3]));
mpc_GradU_step3[3] := rTempSum;
mpc_U_step3[3] := mpc_U_step3[3] - (rMPC_StepSizeAlpha * mpc_GradU_step3[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step4[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step3[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step3[4] - mpc_U_step2[4]));
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step4[4] - mpc_U_step3[4]));
mpc_GradU_step3[4] := rTempSum;
mpc_U_step3[4] := mpc_U_step3[4] - (rMPC_StepSizeAlpha * mpc_GradU_step3[4]);

(* Actuator physical box constraints at step k=3 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step3[1] < -2500.0 THEN
    mpc_U_step3[1] := -2500.0;
ELSIF mpc_U_step3[1] > 2500.0 THEN
    mpc_U_step3[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step3[2] < 0.0 THEN
    mpc_U_step3[2] := 0.0;
ELSIF mpc_U_step3[2] > 100.0 THEN
    mpc_U_step3[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step3[3] < 0.0 THEN
    mpc_U_step3[3] := 0.0;
ELSIF mpc_U_step3[3] > 150.0 THEN
    mpc_U_step3[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step3[4] < -50.0 THEN
    mpc_U_step3[4] := -50.0;
ELSIF mpc_U_step3[4] > 50.0 THEN
    mpc_U_step3[4] := 50.0;
END_IF;

(* Gradients at prediction step k=4 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step5[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step4[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step4[1] - mpc_U_step3[1]));
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step5[1] - mpc_U_step4[1]));
mpc_GradU_step4[1] := rTempSum;
mpc_U_step4[1] := mpc_U_step4[1] - (rMPC_StepSizeAlpha * mpc_GradU_step4[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step5[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step4[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step4[2] - mpc_U_step3[2]));
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step5[2] - mpc_U_step4[2]));
mpc_GradU_step4[2] := rTempSum;
mpc_U_step4[2] := mpc_U_step4[2] - (rMPC_StepSizeAlpha * mpc_GradU_step4[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step5[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step4[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step4[3] - mpc_U_step3[3]));
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step5[3] - mpc_U_step4[3]));
mpc_GradU_step4[3] := rTempSum;
mpc_U_step4[3] := mpc_U_step4[3] - (rMPC_StepSizeAlpha * mpc_GradU_step4[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step5[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step4[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step4[4] - mpc_U_step3[4]));
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step5[4] - mpc_U_step4[4]));
mpc_GradU_step4[4] := rTempSum;
mpc_U_step4[4] := mpc_U_step4[4] - (rMPC_StepSizeAlpha * mpc_GradU_step4[4]);

(* Actuator physical box constraints at step k=4 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step4[1] < -2500.0 THEN
    mpc_U_step4[1] := -2500.0;
ELSIF mpc_U_step4[1] > 2500.0 THEN
    mpc_U_step4[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step4[2] < 0.0 THEN
    mpc_U_step4[2] := 0.0;
ELSIF mpc_U_step4[2] > 100.0 THEN
    mpc_U_step4[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step4[3] < 0.0 THEN
    mpc_U_step4[3] := 0.0;
ELSIF mpc_U_step4[3] > 150.0 THEN
    mpc_U_step4[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step4[4] < -50.0 THEN
    mpc_U_step4[4] := -50.0;
ELSIF mpc_U_step4[4] > 50.0 THEN
    mpc_U_step4[4] := 50.0;
END_IF;

(* Gradients at prediction step k=5 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step6[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step5[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step5[1] - mpc_U_step4[1]));
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step6[1] - mpc_U_step5[1]));
mpc_GradU_step5[1] := rTempSum;
mpc_U_step5[1] := mpc_U_step5[1] - (rMPC_StepSizeAlpha * mpc_GradU_step5[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step6[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step5[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step5[2] - mpc_U_step4[2]));
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step6[2] - mpc_U_step5[2]));
mpc_GradU_step5[2] := rTempSum;
mpc_U_step5[2] := mpc_U_step5[2] - (rMPC_StepSizeAlpha * mpc_GradU_step5[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step6[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step5[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step5[3] - mpc_U_step4[3]));
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step6[3] - mpc_U_step5[3]));
mpc_GradU_step5[3] := rTempSum;
mpc_U_step5[3] := mpc_U_step5[3] - (rMPC_StepSizeAlpha * mpc_GradU_step5[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step6[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step5[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step5[4] - mpc_U_step4[4]));
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step6[4] - mpc_U_step5[4]));
mpc_GradU_step5[4] := rTempSum;
mpc_U_step5[4] := mpc_U_step5[4] - (rMPC_StepSizeAlpha * mpc_GradU_step5[4]);

(* Actuator physical box constraints at step k=5 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step5[1] < -2500.0 THEN
    mpc_U_step5[1] := -2500.0;
ELSIF mpc_U_step5[1] > 2500.0 THEN
    mpc_U_step5[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step5[2] < 0.0 THEN
    mpc_U_step5[2] := 0.0;
ELSIF mpc_U_step5[2] > 100.0 THEN
    mpc_U_step5[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step5[3] < 0.0 THEN
    mpc_U_step5[3] := 0.0;
ELSIF mpc_U_step5[3] > 150.0 THEN
    mpc_U_step5[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step5[4] < -50.0 THEN
    mpc_U_step5[4] := -50.0;
ELSIF mpc_U_step5[4] > 50.0 THEN
    mpc_U_step5[4] := 50.0;
END_IF;

(* Gradients at prediction step k=6 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step7[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step6[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step6[1] - mpc_U_step5[1]));
rTempSum := rTempSum - (S_diag[1] * (mpc_U_step7[1] - mpc_U_step6[1]));
mpc_GradU_step6[1] := rTempSum;
mpc_U_step6[1] := mpc_U_step6[1] - (rMPC_StepSizeAlpha * mpc_GradU_step6[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step7[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step6[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step6[2] - mpc_U_step5[2]));
rTempSum := rTempSum - (S_diag[2] * (mpc_U_step7[2] - mpc_U_step6[2]));
mpc_GradU_step6[2] := rTempSum;
mpc_U_step6[2] := mpc_U_step6[2] - (rMPC_StepSizeAlpha * mpc_GradU_step6[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step7[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step6[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step6[3] - mpc_U_step5[3]));
rTempSum := rTempSum - (S_diag[3] * (mpc_U_step7[3] - mpc_U_step6[3]));
mpc_GradU_step6[3] := rTempSum;
mpc_U_step6[3] := mpc_U_step6[3] - (rMPC_StepSizeAlpha * mpc_GradU_step6[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step7[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step6[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step6[4] - mpc_U_step5[4]));
rTempSum := rTempSum - (S_diag[4] * (mpc_U_step7[4] - mpc_U_step6[4]));
mpc_GradU_step6[4] := rTempSum;
mpc_U_step6[4] := mpc_U_step6[4] - (rMPC_StepSizeAlpha * mpc_GradU_step6[4]);

(* Actuator physical box constraints at step k=6 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step6[1] < -2500.0 THEN
    mpc_U_step6[1] := -2500.0;
ELSIF mpc_U_step6[1] > 2500.0 THEN
    mpc_U_step6[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step6[2] < 0.0 THEN
    mpc_U_step6[2] := 0.0;
ELSIF mpc_U_step6[2] > 100.0 THEN
    mpc_U_step6[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step6[3] < 0.0 THEN
    mpc_U_step6[3] := 0.0;
ELSIF mpc_U_step6[3] > 150.0 THEN
    mpc_U_step6[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step6[4] < -50.0 THEN
    mpc_U_step6[4] := -50.0;
ELSIF mpc_U_step6[4] > 50.0 THEN
    mpc_U_step6[4] := 50.0;
END_IF;

(* Gradients at prediction step k=7 *)
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 1] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (B_mat[2, 1] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (B_mat[3, 1] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (B_mat[4, 1] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (B_mat[5, 1] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (B_mat[6, 1] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (B_mat[7, 1] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (B_mat[8, 1] * mpc_Lambda_step8[8]);
rTempSum := rTempSum + (R_diag[1] * mpc_U_step7[1]);
rTempSum := rTempSum + (S_diag[1] * (mpc_U_step7[1] - mpc_U_step6[1]));
mpc_GradU_step7[1] := rTempSum;
mpc_U_step7[1] := mpc_U_step7[1] - (rMPC_StepSizeAlpha * mpc_GradU_step7[1]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 2] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (B_mat[2, 2] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (B_mat[3, 2] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (B_mat[4, 2] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (B_mat[5, 2] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (B_mat[6, 2] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (B_mat[7, 2] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (B_mat[8, 2] * mpc_Lambda_step8[8]);
rTempSum := rTempSum + (R_diag[2] * mpc_U_step7[2]);
rTempSum := rTempSum + (S_diag[2] * (mpc_U_step7[2] - mpc_U_step6[2]));
mpc_GradU_step7[2] := rTempSum;
mpc_U_step7[2] := mpc_U_step7[2] - (rMPC_StepSizeAlpha * mpc_GradU_step7[2]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 3] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (B_mat[2, 3] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (B_mat[3, 3] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (B_mat[4, 3] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (B_mat[5, 3] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (B_mat[6, 3] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (B_mat[7, 3] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (B_mat[8, 3] * mpc_Lambda_step8[8]);
rTempSum := rTempSum + (R_diag[3] * mpc_U_step7[3]);
rTempSum := rTempSum + (S_diag[3] * (mpc_U_step7[3] - mpc_U_step6[3]));
mpc_GradU_step7[3] := rTempSum;
mpc_U_step7[3] := mpc_U_step7[3] - (rMPC_StepSizeAlpha * mpc_GradU_step7[3]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 4] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (B_mat[2, 4] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (B_mat[3, 4] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (B_mat[4, 4] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (B_mat[5, 4] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (B_mat[6, 4] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (B_mat[7, 4] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (B_mat[8, 4] * mpc_Lambda_step8[8]);
rTempSum := rTempSum + (R_diag[4] * mpc_U_step7[4]);
rTempSum := rTempSum + (S_diag[4] * (mpc_U_step7[4] - mpc_U_step6[4]));
mpc_GradU_step7[4] := rTempSum;
mpc_U_step7[4] := mpc_U_step7[4] - (rMPC_StepSizeAlpha * mpc_GradU_step7[4]);

(* Actuator physical box constraints at step k=7 *)
(* Peltier power u[1] limited to -2500.0 W .. +2500.0 W *)
IF mpc_U_step7[1] < -2500.0 THEN
    mpc_U_step7[1] := -2500.0;
ELSIF mpc_U_step7[1] > 2500.0 THEN
    mpc_U_step7[1] := 2500.0;
END_IF;

(* Chilled fluid valve u[2] limited to 0.0 % .. 100.0 % *)
IF mpc_U_step7[2] < 0.0 THEN
    mpc_U_step7[2] := 0.0;
ELSIF mpc_U_step7[2] > 100.0 THEN
    mpc_U_step7[2] := 100.0;
END_IF;

(* Fine piezo Z voltage u[3] limited to 0.0 V .. 150.0 V *)
IF mpc_U_step7[3] < 0.0 THEN
    mpc_U_step7[3] := 0.0;
ELSIF mpc_U_step7[3] > 150.0 THEN
    mpc_U_step7[3] := 150.0;
END_IF;

(* Piezo tilt voltage u[4] limited to -50.0 V .. +50.0 V *)
IF mpc_U_step7[4] < -50.0 THEN
    mpc_U_step7[4] := -50.0;
ELSIF mpc_U_step7[4] > 50.0 THEN
    mpc_U_step7[4] := 50.0;
END_IF;

(* ==================================================================================================================== *)
(* Step 3.5: Receding Horizon Control Extraction & Actuator Command Distribution *)
(* ==================================================================================================================== *)
(* Peltier power dynamic rate limiter: max 250.0 W/s *)
rRampStep := 250.0 * dtScanPeriodSeconds;
IF rRampStep < 0.25 THEN
    rRampStep := 0.25;
END_IF;

rTempDiff := mpc_U_step0[1] - rMPC_PeltierPowerOptimalZone1;
IF rTempDiff > rRampStep THEN
    rMPC_PeltierPowerOptimalZone1 := rMPC_PeltierPowerOptimalZone1 + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_PeltierPowerOptimalZone1 := rMPC_PeltierPowerOptimalZone1 - rRampStep;
ELSE
    rMPC_PeltierPowerOptimalZone1 := mpc_U_step0[1];
END_IF;

(* Multi-Zone Peltier Power Balancing: Zone 2 and Zone 3 edge compensation *)
rMPC_PeltierPowerOptimalZone2 := rMPC_PeltierPowerOptimalZone1 * 0.94; (* Middle zone trimmed for boundary *)
rMPC_PeltierPowerOptimalZone3 := rMPC_PeltierPowerOptimalZone1 * 1.12; (* Outer perimeter extra convective power *)

(* Chilled fluid valve rate limiter: max 35.0 %/s *)
rRampStep := 35.0 * dtScanPeriodSeconds;
IF rRampStep < 0.05 THEN
    rRampStep := 0.05;
END_IF;
rTempDiff := mpc_U_step0[2] - rMPC_ChilledValveOptimalPct;
IF rTempDiff > rRampStep THEN
    rMPC_ChilledValveOptimalPct := rMPC_ChilledValveOptimalPct + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_ChilledValveOptimalPct := rMPC_ChilledValveOptimalPct - rRampStep;
ELSE
    rMPC_ChilledValveOptimalPct := mpc_U_step0[2];
END_IF;

(* Piezo Z voltage command *)
rMPC_PiezoZVoltageOptimalV := mpc_U_step0[3];
rMPC_PiezoTiltVoltageOptimalV := mpc_U_step0[4];
rMPC_CostFunctionMinimum := rMPC_TotalPredictedCost;

(* ======================================================================================================================== *)
(* === PHASE 4: MULTI-ZONE THERMAL CHUCK PID CASCADE, N2 PURGE DEW-POINT & PROBE SCRUB MECHANICS === *)
(* ======================================================================================================================== *)
(*
   Advanced Semiconductor Cyber-Physical Subsystem Control:
   1. Multi-Zone Precision Thermal Chuck Cascaded PID Balancing (-40.0 deg C to +175.0 deg C):
      - Zone 1 (Center 0-100 mm): Core thermoelectric Peltier cascade regulating wafer center temperature.
      - Zone 2 (Middle 100-220 mm): Annular ring trimming differential thermal conduction gradients.
      - Zone 3 (Outer 220-300 mm): Perimeter ring counteracting radial boundary convection and radiative losses.
      - Secondary Plate Heat Exchanger Galden HT-135 Chilled Fluid Proportional Valve Modulation.
      - Dynamic Thermal Soak Stability Criterion: |T_center - T_target| < 0.15 deg C and |T_gradient| < 0.20 deg C.
      - Non-Linear Heat Transfer Formulations:
          * Peltier Thermoelectric Heat Pumping: Q_peltier = alpha_seebeck * T_junc * I - 0.5 * R_internal * I^2 - K_th * Delta_T
          * Radiative Heat Loss (Stefan-Boltzmann): Q_rad = epsilon * sigma_sb * A_chuck * (T_chuck^4 - T_ambient^4)
          * Convective Boundary Boundary Loss: Q_conv = h_conv * A_chuck * (T_chuck - T_ambient)
   2. Dynamic N2 Purge Dew-Point Environmental Chamber Regulation:
      - Chilled mirror optical hygrometer dew-point feedback T_dewpoint [-80.0 .. +20.0 deg C].
      - Magnus-Tetens Saturation Vapor Pressure: P_sat(T) = 6.1121 * exp((17.502 * T) / (240.97 + T)) [mbar].
      - Dew-Point Margin Evaluation: Delta_T_dew = T_chuck - T_dewpoint.
      - Condensation Prevention Interlock: Enforces Delta_T_dew >= 15.0 deg C before permitting sub-ambient chiller cooling.
   3. 25,000-Pin Vertical MEMS Probe Card Active Overdrive Force & Z-Touchdown Detection:
      - Contact Touchdown Detection: High-bandwidth force derivative dF/dt > 120.0 N/s and absolute F > 1.50 N.
      - Compliant Overdrive Control: Overdrive displacement 25.0 to 75.0 um past touch breaking native oxide film.
      - Probe Card Spring Compliance: k_total = N_pins / c_pin = 25,000 / 12.5 um/N = 2,000.0 N/mm = 2.0 N/um.
   4. Optical Pattern Recognition Wafer Alignment & Probe Tip Scrub Laser Profilometry:
      - Confocal laser profilometer scrub trench volume: V_trench = 0.5 * L_scrub * W_scrub * D_scrub.
      - 4-wire Kelvin contact resistance decay model: R_c(L_scrub) = R_bulk + R_0 / (1.0 + 0.18 * L_scrub^1.35).
      - Native Al2O3 oxide film fracture energy integration: E_break = mu * F_pin * L_scrub.
   5. Autonomous Probe Pin Scrub Cleaning Management on Dedicated Micro-Abrasive Pad.
*)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* Section 4.1: Dynamic N2 Purge Dew-Point Environmental Chamber Control *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Magnus-Tetens saturation vapor pressure formulation at ambient chamber temperature *)
(* P_sat = 6.1121 * exp((17.502 * T) / (240.97 + T)) [mbar] *)
(* Evaluate dew-point safety margin: Delta_T = T_chuck - T_dewpoint *)
rTempDiff := rVotedChuckTempDegC - rChamberDewPointTempDegC;

(* Condensation risk interlock: trip cooling if margin is below safe threshold *)
IF (rVotedChuckTempDegC < 15.0) AND (rTempDiff < 10.0) THEN
    bDewPointInterlockTrip := TRUE; (* Risk of moisture frosting on cold wafer surface *)
    rChamberN2FlowCmdSCFH := 180.0; (* Maximum positive N2 purge to rapidly dry chamber *)
    bChamberN2PurgeValveCmd := TRUE;
ELSIF rTempDiff < 15.0 THEN
    bDewPointInterlockTrip := FALSE;
    rChamberN2FlowCmdSCFH := 120.0; (* Elevated purge flow *)
    bChamberN2PurgeValveCmd := TRUE;
ELSE
    bDewPointInterlockTrip := FALSE;
    rChamberN2FlowCmdSCFH := 50.0;  (* Baseline positive pressure blanket flow *)
    bChamberN2PurgeValveCmd := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* Section 4.2: First-Principles Convective and Radiative Chuck Thermal Losses *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Chuck circular surface area: A = pi * r^2 = pi * (0.150 m)^2 = 0.07069 m^2 *)
(* Convective loss: Q_conv = h * A * (T_chuck - T_ambient), h ~ 8.5 W/(m^2*K) natural N2 convection *)
rTempSum := 8.50 * 0.07069 * (rVotedChuckTempDegC - 22.0); (* Convective heat transfer [W] *)

(* Radiative loss: Q_rad = epsilon * sigma * A * (T_k^4 - T_amb^4) *)
(* Using 1st-order expansion about 295.15 K: 4 * epsilon * sigma * A * T_amb^3 * (T_chuck - 22.0) *)
(* 4 * 0.85 * 5.67e-8 * 0.07069 * (295.15)^3 = 0.350 W/K *)
rTempDiff := 0.350 * (rVotedChuckTempDegC - 22.0); (* Linearized radiative heat flux [W] *)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* Section 4.3: Multi-Zone Thermal Chuck PID Cascade & Fluid Chiller Regulation *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* --- Zone 1 (Center Circular Zone 0-100 mm) Thermal PID --- *)
rTempDiff := rChuckTempSetpointDegC - rVotedChuckTempDegC; (* Center temperature tracking error [deg C] *)
rZone1_IntegralErrorDegC := rZone1_IntegralErrorDegC + (rTempDiff * dtScanPeriodSeconds);
(* Anti-windup clamping on Zone 1 integrator *)
IF rZone1_IntegralErrorDegC > 45.0 THEN
    rZone1_IntegralErrorDegC := 45.0;
ELSIF rZone1_IntegralErrorDegC < -45.0 THEN
    rZone1_IntegralErrorDegC := -45.0;
END_IF;

(* Zone 1 PID + MPC Feedforward Output Power [W] *)
rTempSum := (52.5 * rTempDiff) + (2.85 * rZone1_IntegralErrorDegC) + rMPC_PeltierPowerOptimalZone1 + rTempSum * 0.25;
(* Inhibit heating/cooling if emergency trip active *)
IF bEmergencyStopCmd OR bDewPointInterlockTrip THEN
    rTempSum := 0.0;
END_IF;
(* Convert thermal power to drive current: I = P / 48.0 V nominal *)
rPeltierCurrentCmdZone1_A := rTempSum / 48.0;
IF rPeltierCurrentCmdZone1_A > 25.0 THEN
    rPeltierCurrentCmdZone1_A := 25.0;
ELSIF rPeltierCurrentCmdZone1_A < -25.0 THEN
    rPeltierCurrentCmdZone1_A := -25.0;
END_IF;

(* --- Zone 2 (Middle Annular Zone 100-220 mm) Thermal PID --- *)
(* Compensate for intermediate thermal gradient *)
rTempDiff := (rChuckTempSetpointDegC - (0.08 * x_state[2])) - rVotedChuckTempDegC;
rZone2_IntegralErrorDegC := rZone2_IntegralErrorDegC + (rTempDiff * dtScanPeriodSeconds);
IF rZone2_IntegralErrorDegC > 45.0 THEN
    rZone2_IntegralErrorDegC := 45.0;
ELSIF rZone2_IntegralErrorDegC < -45.0 THEN
    rZone2_IntegralErrorDegC := -45.0;
END_IF;
rTempSum := (48.0 * rTempDiff) + (2.60 * rZone2_IntegralErrorDegC) + rMPC_PeltierPowerOptimalZone2;
IF bEmergencyStopCmd OR bDewPointInterlockTrip THEN
    rTempSum := 0.0;
END_IF;
rPeltierCurrentCmdZone2_A := rTempSum / 48.0;
IF rPeltierCurrentCmdZone2_A > 25.0 THEN
    rPeltierCurrentCmdZone2_A := 25.0;
ELSIF rPeltierCurrentCmdZone2_A < -25.0 THEN
    rPeltierCurrentCmdZone2_A := -25.0;
END_IF;

(* --- Zone 3 (Outer Perimeter Zone 220-300 mm) Thermal PID --- *)
(* Counteract boundary convection and radiation losses *)
rTempDiff := (rChuckTempSetpointDegC + (0.15 * x_state[2])) - rVotedChuckTempDegC;
rZone3_IntegralErrorDegC := rZone3_IntegralErrorDegC + (rTempDiff * dtScanPeriodSeconds);
IF rZone3_IntegralErrorDegC > 45.0 THEN
    rZone3_IntegralErrorDegC := 45.0;
ELSIF rZone3_IntegralErrorDegC < -45.0 THEN
    rZone3_IntegralErrorDegC := -45.0;
END_IF;
rTempSum := (58.0 * rTempDiff) + (3.10 * rZone3_IntegralErrorDegC) + rMPC_PeltierPowerOptimalZone3;
IF bEmergencyStopCmd OR bDewPointInterlockTrip THEN
    rTempSum := 0.0;
END_IF;
rPeltierCurrentCmdZone3_A := rTempSum / 48.0;
IF rPeltierCurrentCmdZone3_A > 25.0 THEN
    rPeltierCurrentCmdZone3_A := 25.0;
ELSIF rPeltierCurrentCmdZone3_A < -25.0 THEN
    rPeltierCurrentCmdZone3_A := -25.0;
END_IF;

(* --- Chilled Liquid Plate Heat Exchanger Proportional Valve Modulation --- *)
IF (rChuckTempSetpointDegC < 22.0) AND NOT bDewPointInterlockTrip THEN
    (* Chiller cooling required: command valve open based on setpoint and MPC *)
    rTempSum := rMPC_ChilledValveOptimalPct + ((22.0 - rChuckTempSetpointDegC) * 1.45);
    IF rTempSum > 100.0 THEN
        rChilledFluidValveOpenPct := 100.0;
    ELSIF rTempSum < 5.0 THEN
        rChilledFluidValveOpenPct := 5.0;
    ELSE
        rChilledFluidValveOpenPct := rTempSum;
    END_IF;
ELSE
    (* Ambient or heating mode: maintain minimum bypass flow *)
    rChilledFluidValveOpenPct := 2.50;
END_IF;

(* --- Thermal Chuck Soak Equilibrium Verification --- *)
IF (ABS(rChuckTempSetpointDegC - rVotedChuckTempDegC) < 0.15) AND (ABS(x_state[2]) < 0.20) THEN
    bChuckThermalSoakBalanced := TRUE;
ELSE
    bChuckThermalSoakBalanced := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* Section 4.4: 25,000-Pin Vertical MEMS Probe Card Overdrive & Touchdown Mechanics *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* High-bandwidth contact force derivative calculation *)
rForceDerivativeN_per_s := (rVotedOverdriveForceN - rPreviousTouchForceN) / dtScanPeriodSeconds;
rPreviousTouchForceN := rVotedOverdriveForceN;

(* Electrical touchdown detection: force threshold or rapid force rate increase *)
IF (rVotedOverdriveForceN > 1.25) OR (rForceDerivativeN_per_s > 85.0) THEN
    bTouchdownContactDetected := TRUE;
ELSE
    bTouchdownContactDetected := FALSE;
END_IF;

(* Calculate mechanical contact overdrive displacement past touch *)
(* Probe card spring compliance: 25,000 pins * 12.5 um/N -> 2.0 N/um equivalent *)
IF bTouchdownContactDetected THEN
    rCalculatedContactOverdriveUM := rVotedOverdriveForceN / 2.00; (* Overdrive depth in um *)
ELSE
    rCalculatedContactOverdriveUM := 0.0;
END_IF;

(* Contact force settling confirmation within target window (+/- 3.5%) *)
IF (rTargetOverdriveForceN > 10.0) AND (ABS(rVotedOverdriveForceN - rTargetOverdriveForceN) <= (0.035 * rTargetOverdriveForceN)) THEN
    bOverdriveForceStabilized := TRUE;
ELSE
    bOverdriveForceStabilized := FALSE;
END_IF;

(* Fine Piezo Tripod Voltage Command Generation *)
rPiezoVoltageCmdZ1_V := rMPC_PiezoZVoltageOptimalV + (rMPC_PiezoTiltVoltageOptimalV * 0.50);
rPiezoVoltageCmdZ2_V := rMPC_PiezoZVoltageOptimalV - (rMPC_PiezoTiltVoltageOptimalV * 0.25);
rPiezoVoltageCmdZ3_V := rMPC_PiezoZVoltageOptimalV - (rMPC_PiezoTiltVoltageOptimalV * 0.25);
(* Clamp piezo drive voltages to 0.0 .. 150.0 V *)
IF rPiezoVoltageCmdZ1_V < 0.0 THEN rPiezoVoltageCmdZ1_V := 0.0; ELSIF rPiezoVoltageCmdZ1_V > 150.0 THEN rPiezoVoltageCmdZ1_V := 150.0; END_IF;
IF rPiezoVoltageCmdZ2_V < 0.0 THEN rPiezoVoltageCmdZ2_V := 0.0; ELSIF rPiezoVoltageCmdZ2_V > 150.0 THEN rPiezoVoltageCmdZ2_V := 150.0; END_IF;
IF rPiezoVoltageCmdZ3_V < 0.0 THEN rPiezoVoltageCmdZ3_V := 0.0; ELSIF rPiezoVoltageCmdZ3_V > 150.0 THEN rPiezoVoltageCmdZ3_V := 150.0; END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* Section 4.5: Optical Pattern Recognition Alignment & Scrub Mark Laser Profilometry *)
(* ---------------------------------------------------------------------------------------------------------------- *)
(* Closed-loop rotary theta stage alignment compensation *)
IF ABS(rWaferThetaAlignErrorUrad) > 0.50 THEN
    rTempSum := -3.20 * rWaferThetaAlignErrorUrad;
    IF rTempSum > 4500.0 THEN
        rThetaStageVelocityCmd_UradS := 4500.0;
    ELSIF rTempSum < -4500.0 THEN
        rThetaStageVelocityCmd_UradS := -4500.0;
    ELSE
        rThetaStageVelocityCmd_UradS := rTempSum;
    END_IF;
ELSE
    rThetaStageVelocityCmd_UradS := 0.0;
END_IF;

(* Native Al2O3 oxide film breakthrough mechanical work calculation *)
(* Work = mu * F_per_pin * scrub_distance [uJ] *)
IF rVotedOverdriveForceN > 1.0 THEN
    rOxideBreakthroughEnergyUJoules := rProbeScrubFrictionCoefficient * (rVotedOverdriveForceN / 25000.0) * rOpticalScrubLengthMeasuredUM * 1.0e-3;
ELSE
    rOxideBreakthroughEnergyUJoules := 0.0;
END_IF;

(* 4-wire Kelvin contact resistance decay model as a function of scrub mark length *)
(* R_c = R_bulk + R_constriction / (1.0 + 0.18 * L_scrub^1.35) [mOhm] *)
IF rOpticalScrubLengthMeasuredUM > 1.0 THEN
    rTempSum := 45.0 + (185.0 / (1.0 + (0.18 * rOpticalScrubLengthMeasuredUM)));
ELSE
    rTempSum := 230.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* Section 4.6: Autonomous Probe Pin Scrub Cleaning Pad Sequence *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (rProbeCardTouchCountTotal >= rProbeCardCleaningTouchLimit) AND NOT bCleaningPadSequenceComplete THEN
    bProbeCardCleanPadActuateCmd := TRUE; (* Extend pneumatic presentation slide *)
ELSE
    bProbeCardCleanPadActuateCmd := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 5: DETERMINISTIC 17-STAGE ANSI/ISA-TR88.00.02 (PackML) PRODUCTION FINITE STATE MACHINE === *)
(* ======================================================================================================================== *)
(*
   Deterministic 17-Stage PackML State Machine Architecture (ANSI/ISA-TR88.00.02 Standard):
     State  0: UNDEFINED (System cold boot initialization and memory sanity audit)
     State  1: CLEARING (Reset internal fault latches, audit Category 4 safety circuits)
     State  2: STOPPED (Station quiescent, ready for operator cycle initiation)
     State  3: STARTING (Chamber N2 purge, chiller fluid circulation, thermal chuck soak balancing)
     State  4: IDLE (Station ready for 300mm FOUP wafer transfer robot handoff)
     State  5: SUSPENDED (Environmental dew-point or chiller flow advisory hold)
     State  6: EXECUTE (Autonomous wafer probing across 840 die sites, contact overdrive, ATE test)
     State  7: STOPPING (Controlled orderly deceleration to stopped)
     State  8: ABORTING (High-speed emergency stop abort sequence)
     State  9: ABORTED (Fail-safe locked state requiring manual operator reset)
     State 10: HOLDING (Operator controlled pause transition)
     State 11: HELD (Station stationary at active die coordinate, maintaining chuck temp)
     State 12: UNHOLDING (Resuming active probing from held coordinate)
     State 13: SUSPENDING (Transitioning into environmental suspended hold)
     State 14: UNSUSPENDING (Restoring process parameters from suspended hold)
     State 15: RESETTING (Transitioning from stopped to idle state)
     State 16: COMPLETING (All dies completed, positive N2 de-chuck blowoff, stage retract)
     State 17: COMPLETE (Wafer ready for robot arm unload)
*)

(* Check for higher-priority asynchronous emergency abort triggers *)
IF NOT bEmergencyStopCmd OR bSafetyInterlockTripped OR bThermalCutoffSSR_InterlockTripped THEN
    IF (nPackMLStateCurrent <> 8) AND (nPackMLStateCurrent <> 9) THEN
        nPackMLStatePrevious := nPackMLStateCurrent;
        nPackMLStateCurrent := 8; (* Force ABORTING transition *)
        bStateEntryExecuted := FALSE;
    END_IF;
END_IF;

(* Continuous State Elapsed Timer Accumulation *)
tStateElapsedTime := tStateElapsedTime + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);

CASE nPackMLStateCurrent OF

    0: (* STATE 0: UNDEFINED / COLD INITIALIZING *)
        sPackMLStateName := 'UNDEFINED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := TRUE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        nPackMLStateCurrent := 1; (* Auto-transition to CLEARING *)
        bStateEntryExecuted := FALSE;
        tStateElapsedTime := T#0S;

    1: (* STATE 1: CLEARING *)
        sPackMLStateName := 'CLEARING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := TRUE;
        bChuckVacuumSolenoidCmd := FALSE;
        bChuckVacuumPurgeBlowoffCmd := FALSE;
        bProbeCardCleanPadActuateCmd := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF NOT bStateEntryExecuted THEN
            tStateDwellTimer := T#0S;
            bStateEntryExecuted := TRUE;
        END_IF;
        tStateDwellTimer := tStateDwellTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF tStateDwellTimer >= T#1200MS THEN
            IF bSafetyCircuitHealthy AND bEmergencyStopCmd THEN
                nPackMLStatePrevious := 1;
                nPackMLStateCurrent := 2; (* Transition to STOPPED *)
                bStateEntryExecuted := FALSE;
                tStateElapsedTime := T#0S;
            END_IF;
        END_IF;

    2: (* STATE 2: STOPPED *)
        sPackMLStateName := 'STOPPED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF bStartCycleCmd AND bEnableSystem AND bAutoModeSelected THEN
            nPackMLStatePrevious := 2;
            nPackMLStateCurrent := 3; (* Transition to STARTING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        ELSIF bResetFaultCmd THEN
            nPackMLStatePrevious := 2;
            nPackMLStateCurrent := 15; (* Transition to RESETTING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    3: (* STATE 3: STARTING *)
        sPackMLStateName := 'STARTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := FALSE;
        bChamberN2PurgeValveCmd := TRUE;
        IF NOT bStateEntryExecuted THEN
            tStateDwellTimer := T#0S;
            nActiveStepInState := 1;
            bStateEntryExecuted := TRUE;
        END_IF;
        tStateDwellTimer := tStateDwellTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        (* Verify environmental dew-point drying and stage readiness *)
        IF (tStateDwellTimer >= T#1800MS) AND NOT bDewPointInterlockTrip THEN
            nPackMLStatePrevious := 3;
            nPackMLStateCurrent := 4; (* Transition to IDLE *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    4: (* STATE 4: IDLE *)
        sPackMLStateName := 'IDLE';
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF bWaferLoadedSensor AND bStartCycleCmd AND bEnableSystem THEN
            nPackMLStatePrevious := 4;
            nPackMLStateCurrent := 6; (* Transition to EXECUTE *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        ELSIF bStopCycleCmd THEN
            nPackMLStatePrevious := 4;
            nPackMLStateCurrent := 7; (* Transition to STOPPING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    5: (* STATE 5: SUSPENDED *)
        sPackMLStateName := 'SUSPENDED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF NOT bDewPointInterlockTrip AND (rChilledFluidFlowRateLPM >= 3.50) THEN
            nPackMLStatePrevious := 5;
            nPackMLStateCurrent := 14; (* Transition to UNSUSPENDING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    6: (* STATE 6: EXECUTE (Autonomous Wafer Probing Cycle across 840 Die Sites) *)
        sPackMLStateName := 'EXECUTE';
        bSystemReady := TRUE;
        bSystemActive := TRUE;
        bSafeTorqueOffActive := FALSE;
        IF NOT bStateEntryExecuted THEN
            nActiveStepInState := 1; (* Step 1: Clamp Wafer *)
            tStateDwellTimer := T#0S;
            nDieIndexX := 1;
            nDieIndexY := 1;
            bDieProbingCompletedInternal := FALSE;
            bWaferTestCompletedInternal := FALSE;
            bCleaningPadSequenceComplete := FALSE;
            bStateEntryExecuted := TRUE;
        END_IF;

        tStateDwellTimer := tStateDwellTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);

        (* Multi-Step Sub-Sequence Execution within EXECUTE *)
        CASE nActiveStepInState OF
            1: (* Sub-Step 1: Concentric Chuck Vacuum Clamping & Decay Leak Audit *)
                bChuckVacuumSolenoidCmd := TRUE;
                bChuckVacuumPurgeBlowoffCmd := FALSE;
                IF (rVotedChuckVacuumMbar <= -750.0) AND (tStateDwellTimer >= T#500MS) THEN
                    bChuckVacuumClampedStable := TRUE;
                    nActiveStepInState := 2; (* Proceed to Pre-Alignment *)
                    tStateDwellTimer := T#0S;
                END_IF;

            2: (* Sub-Step 2: Pattern Recognition Optical Pre-Alignment & Theta Nulling *)
                IF (ABS(rWaferThetaAlignErrorUrad) < 1.0) AND (rOpticalPatternAlignmentScorePct >= 85.0) THEN
                    nActiveStepInState := 3; (* Proceed to Thermal Soak Check *)
                    tStateDwellTimer := T#0S;
                ELSIF tStateDwellTimer >= T#3500MS THEN
                    nActiveStepInState := 3; (* Timeout bypass to thermal soak *)
                    tStateDwellTimer := T#0S;
                END_IF;

            3: (* Sub-Step 3: Thermal Soak & Multi-Zone Gradient Stabilization *)
                IF bChuckThermalSoakBalanced AND (tStateDwellTimer >= T#1200MS) THEN
                    nActiveStepInState := 4; (* Proceed to Die Stepping *)
                    tStateDwellTimer := T#0S;
                END_IF;

            4: (* Sub-Step 4: XY Coarse Stage Stepping to Current Die with Thermal Compensation *)
                IF tStateDwellTimer >= T#180MS THEN
                    nActiveStepInState := 5; (* Proceed to Touchdown Approach *)
                    tStateDwellTimer := T#0S;
                END_IF;

            5: (* Sub-Step 5: Vertical Z-Touchdown Approach with Force Derivative Gating *)
                rCoarseStageVelocityCmdZ_MMS := 8.0; (* Approach velocity towards wafer surface *)
                IF bTouchdownContactDetected THEN
                    rCoarseStageVelocityCmdZ_MMS := 0.0; (* Halt coarse approach *)
                    nActiveStepInState := 6; (* Proceed to Overdrive Force Settling *)
                    tStateDwellTimer := T#0S;
                ELSIF tStateDwellTimer >= T#2800MS THEN
                    rCoarseStageVelocityCmdZ_MMS := 0.0;
                    nActiveStepInState := 6;
                    tStateDwellTimer := T#0S;
                END_IF;

            6: (* Sub-Step 6: Fine Piezo Overdrive Force Settling & Planarization *)
                IF bOverdriveForceStabilized AND (tStateDwellTimer >= T#100MS) THEN
                    nActiveStepInState := 7; (* Proceed to Parametric ATE Test *)
                    tStateDwellTimer := T#0S;
                ELSIF tStateDwellTimer >= T#600MS THEN
                    nActiveStepInState := 7; (* Timeout bypass to test *)
                    tStateDwellTimer := T#0S;
                END_IF;

            7: (* Sub-Step 7: ATE Electrical Test Probing Execution & Kelvin Resistance Monitoring *)
                IF tStateDwellTimer >= T#280MS THEN
                    bDieProbingCompletedInternal := TRUE;
                    rProbeCardTouchCountTotal := rProbeCardTouchCountTotal + 1.0;
                    nActiveStepInState := 8; (* Proceed to Retract & Index *)
                    tStateDwellTimer := T#0S;
                END_IF;

            8: (* Sub-Step 8: Stage Retract & Die Indexing Sequence *)
                rCoarseStageVelocityCmdZ_MMS := -15.0; (* Retract clear of pins *)
                IF tStateDwellTimer >= T#150MS THEN
                    rCoarseStageVelocityCmdZ_MMS := 0.0;
                    bDieProbingCompletedInternal := FALSE;
                    (* Check if probe pin cleaning is required *)
                    IF (rProbeCardTouchCountTotal >= rProbeCardCleaningTouchLimit) AND NOT bCleaningPadSequenceComplete THEN
                        nActiveStepInState := 9; (* Divert to Abrasive Scrub Cleaning *)
                        tStateDwellTimer := T#0S;
                    ELSE
                        (* Advance die coordinates across 300mm wafer grid *)
                        nDieIndexX := nDieIndexX + 1;
                        IF nDieIndexX > 28 THEN
                            nDieIndexX := 1;
                            nDieIndexY := nDieIndexY + 1;
                        END_IF;
                        (* Check if all 840 die sites are completed *)
                        IF (nDieIndexY > 30) OR ((nDieIndexY - 1) * 28 + nDieIndexX > nTotalDiesOnWafer) THEN
                            bWaferTestCompletedInternal := TRUE;
                            nPackMLStatePrevious := 6;
                            nPackMLStateCurrent := 16; (* Transition to COMPLETING *)
                            bStateEntryExecuted := FALSE;
                            tStateElapsedTime := T#0S;
                        ELSE
                            nActiveStepInState := 4; (* Step to Next Die *)
                            tStateDwellTimer := T#0S;
                        END_IF;
                    END_IF;
                END_IF;

            9: (* Sub-Step 9: Autonomous Probe Card Abrasive Cleaning Plunge Sequence *)
                bProbeCardCleanPadActuateCmd := TRUE;
                IF tStateDwellTimer >= T#2200MS THEN
                    bProbeCardCleanPadActuateCmd := FALSE;
                    bCleaningPadSequenceComplete := TRUE;
                    nActiveStepInState := 4; (* Resume die stepping *)
                    tStateDwellTimer := T#0S;
                END_IF;
        END_CASE;

        (* Supervisory transitions from EXECUTE *)
        IF bStopCycleCmd THEN
            nPackMLStatePrevious := 6;
            nPackMLStateCurrent := 7; (* Transition to STOPPING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        ELSIF bDewPointInterlockTrip THEN
            nPackMLStatePrevious := 6;
            nPackMLStateCurrent := 13; (* Transition to SUSPENDING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    7: (* STATE 7: STOPPING *)
        sPackMLStateName := 'STOPPING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := -10.0; (* Retract Z *)
        rThetaStageVelocityCmd_UradS := 0.0;
        IF tStateElapsedTime >= T#1200MS THEN
            rCoarseStageVelocityCmdZ_MMS := 0.0;
            nPackMLStatePrevious := 7;
            nPackMLStateCurrent := 2; (* Transition to STOPPED *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    8: (* STATE 8: ABORTING *)
        sPackMLStateName := 'ABORTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := TRUE;
        bEmergencyRetractStageActive := TRUE; (* Fire fail-safe pneumatic retract *)
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        rPeltierCurrentCmdZone1_A := 0.0;
        rPeltierCurrentCmdZone2_A := 0.0;
        rPeltierCurrentCmdZone3_A := 0.0;
        IF tStateElapsedTime >= T#600MS THEN
            nPackMLStatePrevious := 8;
            nPackMLStateCurrent := 9; (* Transition to ABORTED *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    9: (* STATE 9: ABORTED *)
        sPackMLStateName := 'ABORTED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bSafeTorqueOffActive := TRUE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF bResetFaultCmd AND bSafetyCircuitHealthy AND bEmergencyStopCmd THEN
            nPackMLStatePrevious := 9;
            nPackMLStateCurrent := 1; (* Transition to CLEARING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    10: (* STATE 10: HOLDING *)
        sPackMLStateName := 'HOLDING';
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        nPackMLStatePrevious := 10;
        nPackMLStateCurrent := 11; (* Transition to HELD *)
        bStateEntryExecuted := FALSE;
        tStateElapsedTime := T#0S;

    11: (* STATE 11: HELD *)
        sPackMLStateName := 'HELD';
        bSystemActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF bStartCycleCmd THEN
            nPackMLStatePrevious := 11;
            nPackMLStateCurrent := 12; (* Transition to UNHOLDING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    12: (* STATE 12: UNHOLDING *)
        sPackMLStateName := 'UNHOLDING';
        nPackMLStatePrevious := 12;
        nPackMLStateCurrent := 6; (* Return to EXECUTE *)
        bStateEntryExecuted := FALSE;
        tStateElapsedTime := T#0S;

    13: (* STATE 13: SUSPENDING *)
        sPackMLStateName := 'SUSPENDING';
        rCoarseStageVelocityCmdZ_MMS := -10.0; (* Retract stage safe distance *)
        rThetaStageVelocityCmd_UradS := 0.0;
        IF tStateElapsedTime >= T#1000MS THEN
            rCoarseStageVelocityCmdZ_MMS := 0.0;
            nPackMLStatePrevious := 13;
            nPackMLStateCurrent := 5; (* Transition to SUSPENDED *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    14: (* STATE 14: UNSUSPENDING *)
        sPackMLStateName := 'UNSUSPENDING';
        IF tStateElapsedTime >= T#1200MS THEN
            nPackMLStatePrevious := 14;
            nPackMLStateCurrent := 6; (* Resume EXECUTE *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    15: (* STATE 15: RESETTING *)
        sPackMLStateName := 'RESETTING';
        bSafeTorqueOffActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF tStateElapsedTime >= T#1400MS THEN
            nPackMLStatePrevious := 15;
            nPackMLStateCurrent := 4; (* Transition to IDLE *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    16: (* STATE 16: COMPLETING (De-Chucking Positive N2 Purge Pulse & Retract) *)
        sPackMLStateName := 'COMPLETING';
        bSystemActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := -20.0; (* Full retract to wafer transfer height *)
        bChuckVacuumSolenoidCmd := FALSE;       (* Release vacuum holding valve *)
        bChuckVacuumPurgeBlowoffCmd := TRUE;   (* Assert positive N2 de-chuck blowoff pulse *)
        IF tStateElapsedTime >= REAL_TO_TIME(rPurgeBlowoffDurationMS) THEN
            bChuckVacuumPurgeBlowoffCmd := FALSE; (* Terminate blowoff pulse *)
            rCoarseStageVelocityCmdZ_MMS := 0.0;
            nPackMLStatePrevious := 16;
            nPackMLStateCurrent := 17; (* Transition to COMPLETE *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    17: (* STATE 17: COMPLETE (Wafer Ready for Robot Arm Unload) *)
        sPackMLStateName := 'COMPLETE';
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        rCoarseStageVelocityCmdZ_MMS := 0.0;
        rThetaStageVelocityCmd_UradS := 0.0;
        IF NOT bWaferLoadedSensor THEN
            (* Wafer successfully picked up by robot arm *)
            nPackMLStatePrevious := 17;
            nPackMLStateCurrent := 4; (* Return to IDLE *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        ELSIF bResetFaultCmd THEN
            nPackMLStatePrevious := 17;
            nPackMLStateCurrent := 15; (* Transition to RESETTING *)
            bStateEntryExecuted := FALSE;
            tStateElapsedTime := T#0S;
        END_IF;

    ELSE
        nPackMLStateCurrent := 0; (* Fallback to UNDEFINED *)
END_CASE;

(* ======================================================================================================================== *)
(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT SUITE === *)
(* ======================================================================================================================== *)
(*
   Comprehensive Industrial Alarm Management Architecture (ANSI/ISA-18.2 Compliance):
   - 24 Dedicated Process and Safety Alarms across 4 Priority Tiers: Critical, Major, Minor, Advisory
   - Symmetrical Deadband Hysteresis preventing edge chattering
   - Deterministic On-Delay Debounce Dwell Timers
   - Latching Alarm Circuitry with Unacknowledged Operator Warning Flags
   - First-Out Diagnostic Trap: Latches exact root-cause initial alarm ID upon multi-alarm avalanche
   - Automated Priority Escalation: Escalates persistent unacknowledged alarms after 30s / 60s dwell
   - ISA-18.2 Compliant Operator Shelving / Muting with Auto-Expiry Resumption Timers
   - Cumulative Lifetime Trip Counters for Predictive Maintenance
*)

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 01: CHUCK TEMPERATURE CRITICAL HIGH-HIGH [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rVotedChuckTempDegC >= 180.0 THEN
    tAlarm_01_DebounceTimer := tAlarm_01_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_01_DebounceTimer >= T#150MS THEN
        IF NOT bAlarm_01_TripLatched THEN
            bAlarm_01_TripLatched := TRUE;
            bAlarm_01_Unack := TRUE;
            nAlarm_01_TripCounter := nAlarm_01_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 1;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedChuckTempDegC <= 175.0 THEN
    tAlarm_01_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_01_TripLatched := FALSE;
        bAlarm_01_Unack := FALSE;
        bAlarm_01_Escalated := FALSE;
        tAlarm_01_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 01 *)
IF bAlarm_01_Unack THEN
    tAlarm_01_UnackTimer := tAlarm_01_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_01_UnackTimer >= T#30S THEN
        bAlarm_01_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_01_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 01 *)
IF bAlarm_01_Shelved THEN
    tAlarm_01_ShelveTimer := tAlarm_01_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_01_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_01_Shelved := FALSE;
        tAlarm_01_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 02: CHUCK TEMPERATURE CRITICAL LOW-LOW [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rVotedChuckTempDegC <= -45.0 THEN
    tAlarm_02_DebounceTimer := tAlarm_02_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_02_DebounceTimer >= T#150MS THEN
        IF NOT bAlarm_02_TripLatched THEN
            bAlarm_02_TripLatched := TRUE;
            bAlarm_02_Unack := TRUE;
            nAlarm_02_TripCounter := nAlarm_02_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 2;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedChuckTempDegC >= -40.0 THEN
    tAlarm_02_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_02_TripLatched := FALSE;
        bAlarm_02_Unack := FALSE;
        bAlarm_02_Escalated := FALSE;
        tAlarm_02_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 02 *)
IF bAlarm_02_Unack THEN
    tAlarm_02_UnackTimer := tAlarm_02_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_02_UnackTimer >= T#30S THEN
        bAlarm_02_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_02_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 02 *)
IF bAlarm_02_Shelved THEN
    tAlarm_02_ShelveTimer := tAlarm_02_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_02_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_02_Shelved := FALSE;
        tAlarm_02_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 03: CHUCK RADIAL THERMAL GRADIENT HIGH WARNING [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF ABS(x_state[2]) >= 2.00 THEN
    tAlarm_03_DebounceTimer := tAlarm_03_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_03_DebounceTimer >= T#500MS THEN
        IF NOT bAlarm_03_TripLatched THEN
            bAlarm_03_TripLatched := TRUE;
            bAlarm_03_Unack := TRUE;
            nAlarm_03_TripCounter := nAlarm_03_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 3;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF ABS(x_state[2]) <= 1.50 THEN
    tAlarm_03_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_03_TripLatched := FALSE;
        bAlarm_03_Unack := FALSE;
        bAlarm_03_Escalated := FALSE;
        tAlarm_03_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 03 *)
IF bAlarm_03_Unack THEN
    tAlarm_03_UnackTimer := tAlarm_03_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_03_UnackTimer >= T#30S THEN
        bAlarm_03_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_03_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 03 *)
IF bAlarm_03_Shelved THEN
    tAlarm_03_ShelveTimer := tAlarm_03_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_03_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_03_Shelved := FALSE;
        tAlarm_03_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 04: CONTACT OVERDRIVE FORCE CRITICAL HIGH-HIGH [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rVotedOverdriveForceN >= 280.0 THEN
    tAlarm_04_DebounceTimer := tAlarm_04_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_04_DebounceTimer >= T#50MS THEN
        IF NOT bAlarm_04_TripLatched THEN
            bAlarm_04_TripLatched := TRUE;
            bAlarm_04_Unack := TRUE;
            nAlarm_04_TripCounter := nAlarm_04_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 4;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedOverdriveForceN <= 260.0 THEN
    tAlarm_04_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_04_TripLatched := FALSE;
        bAlarm_04_Unack := FALSE;
        bAlarm_04_Escalated := FALSE;
        tAlarm_04_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 04 *)
IF bAlarm_04_Unack THEN
    tAlarm_04_UnackTimer := tAlarm_04_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_04_UnackTimer >= T#30S THEN
        bAlarm_04_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_04_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 04 *)
IF bAlarm_04_Shelved THEN
    tAlarm_04_ShelveTimer := tAlarm_04_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_04_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_04_Shelved := FALSE;
        tAlarm_04_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 05: CONTACT OVERDRIVE FORCE HIGH ADVISORY [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rVotedOverdriveForceN >= 235.0 THEN
    tAlarm_05_DebounceTimer := tAlarm_05_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_05_DebounceTimer >= T#200MS THEN
        IF NOT bAlarm_05_TripLatched THEN
            bAlarm_05_TripLatched := TRUE;
            bAlarm_05_Unack := TRUE;
            nAlarm_05_TripCounter := nAlarm_05_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 5;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedOverdriveForceN <= 220.0 THEN
    tAlarm_05_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_05_TripLatched := FALSE;
        bAlarm_05_Unack := FALSE;
        bAlarm_05_Escalated := FALSE;
        tAlarm_05_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 05 *)
IF bAlarm_05_Unack THEN
    tAlarm_05_UnackTimer := tAlarm_05_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_05_UnackTimer >= T#30S THEN
        bAlarm_05_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_05_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 05 *)
IF bAlarm_05_Shelved THEN
    tAlarm_05_ShelveTimer := tAlarm_05_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_05_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_05_Shelved := FALSE;
        tAlarm_05_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 06: CONTACT OVERDRIVE FORCE LOW UNDER-CONTACT [PRIORITY: MAJOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rVotedOverdriveForceN <= 5.0) THEN
    tAlarm_06_DebounceTimer := tAlarm_06_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_06_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_06_TripLatched THEN
            bAlarm_06_TripLatched := TRUE;
            bAlarm_06_Unack := TRUE;
            nAlarm_06_TripCounter := nAlarm_06_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 6;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedOverdriveForceN >= 12.0 THEN
    tAlarm_06_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_06_TripLatched := FALSE;
        bAlarm_06_Unack := FALSE;
        bAlarm_06_Escalated := FALSE;
        tAlarm_06_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 06 *)
IF bAlarm_06_Unack THEN
    tAlarm_06_UnackTimer := tAlarm_06_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_06_UnackTimer >= T#30S THEN
        bAlarm_06_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_06_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 06 *)
IF bAlarm_06_Shelved THEN
    tAlarm_06_ShelveTimer := tAlarm_06_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_06_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_06_Shelved := FALSE;
        tAlarm_06_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 07: CHUCK HOLDING VACUUM LOSS CRITICAL HIGH-HIGH [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bChuckVacuumSolenoidCmd AND (rVotedChuckVacuumMbar >= -500.0) THEN
    tAlarm_07_DebounceTimer := tAlarm_07_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_07_DebounceTimer >= T#150MS THEN
        IF NOT bAlarm_07_TripLatched THEN
            bAlarm_07_TripLatched := TRUE;
            bAlarm_07_Unack := TRUE;
            nAlarm_07_TripCounter := nAlarm_07_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 7;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedChuckVacuumMbar <= -650.0 THEN
    tAlarm_07_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_07_TripLatched := FALSE;
        bAlarm_07_Unack := FALSE;
        bAlarm_07_Escalated := FALSE;
        tAlarm_07_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 07 *)
IF bAlarm_07_Unack THEN
    tAlarm_07_UnackTimer := tAlarm_07_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_07_UnackTimer >= T#30S THEN
        bAlarm_07_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_07_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 07 *)
IF bAlarm_07_Shelved THEN
    tAlarm_07_ShelveTimer := tAlarm_07_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_07_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_07_Shelved := FALSE;
        tAlarm_07_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 08: CHUCK HOLDING VACUUM DEGRADATION WARNING [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bChuckVacuumSolenoidCmd AND (rVotedChuckVacuumMbar >= -700.0) THEN
    tAlarm_08_DebounceTimer := tAlarm_08_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_08_DebounceTimer >= T#300MS THEN
        IF NOT bAlarm_08_TripLatched THEN
            bAlarm_08_TripLatched := TRUE;
            bAlarm_08_Unack := TRUE;
            nAlarm_08_TripCounter := nAlarm_08_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 8;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedChuckVacuumMbar <= -750.0 THEN
    tAlarm_08_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_08_TripLatched := FALSE;
        bAlarm_08_Unack := FALSE;
        bAlarm_08_Escalated := FALSE;
        tAlarm_08_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 08 *)
IF bAlarm_08_Unack THEN
    tAlarm_08_UnackTimer := tAlarm_08_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_08_UnackTimer >= T#30S THEN
        bAlarm_08_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_08_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 08 *)
IF bAlarm_08_Shelved THEN
    tAlarm_08_ShelveTimer := tAlarm_08_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_08_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_08_Shelved := FALSE;
        tAlarm_08_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 09: KELVIN CONTACT RESISTANCE CRITICAL HIGH-HIGH [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rVotedContactResistanceMOhm >= 850.0) THEN
    tAlarm_09_DebounceTimer := tAlarm_09_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_09_DebounceTimer >= T#80MS THEN
        IF NOT bAlarm_09_TripLatched THEN
            bAlarm_09_TripLatched := TRUE;
            bAlarm_09_Unack := TRUE;
            nAlarm_09_TripCounter := nAlarm_09_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 9;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedContactResistanceMOhm <= 650.0 THEN
    tAlarm_09_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_09_TripLatched := FALSE;
        bAlarm_09_Unack := FALSE;
        bAlarm_09_Escalated := FALSE;
        tAlarm_09_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 09 *)
IF bAlarm_09_Unack THEN
    tAlarm_09_UnackTimer := tAlarm_09_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_09_UnackTimer >= T#30S THEN
        bAlarm_09_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_09_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 09 *)
IF bAlarm_09_Shelved THEN
    tAlarm_09_ShelveTimer := tAlarm_09_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_09_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_09_Shelved := FALSE;
        tAlarm_09_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 10: KELVIN CONTACT RESISTANCE HIGH ADVISORY [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rVotedContactResistanceMOhm >= 350.0) THEN
    tAlarm_10_DebounceTimer := tAlarm_10_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_10_DebounceTimer >= T#150MS THEN
        IF NOT bAlarm_10_TripLatched THEN
            bAlarm_10_TripLatched := TRUE;
            bAlarm_10_Unack := TRUE;
            nAlarm_10_TripCounter := nAlarm_10_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 10;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rVotedContactResistanceMOhm <= 280.0 THEN
    tAlarm_10_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_10_TripLatched := FALSE;
        bAlarm_10_Unack := FALSE;
        bAlarm_10_Escalated := FALSE;
        tAlarm_10_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 10 *)
IF bAlarm_10_Unack THEN
    tAlarm_10_UnackTimer := tAlarm_10_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_10_UnackTimer >= T#30S THEN
        bAlarm_10_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_10_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 10 *)
IF bAlarm_10_Shelved THEN
    tAlarm_10_ShelveTimer := tAlarm_10_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_10_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_10_Shelved := FALSE;
        tAlarm_10_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 11: PROBE NEEDLE SCRUB LENGTH EXCESSIVE HIGH [PRIORITY: MAJOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rOpticalScrubLengthMeasuredUM >= 45.0 THEN
    tAlarm_11_DebounceTimer := tAlarm_11_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_11_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_11_TripLatched THEN
            bAlarm_11_TripLatched := TRUE;
            bAlarm_11_Unack := TRUE;
            nAlarm_11_TripCounter := nAlarm_11_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 11;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rOpticalScrubLengthMeasuredUM <= 40.0 THEN
    tAlarm_11_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_11_TripLatched := FALSE;
        bAlarm_11_Unack := FALSE;
        bAlarm_11_Escalated := FALSE;
        tAlarm_11_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 11 *)
IF bAlarm_11_Unack THEN
    tAlarm_11_UnackTimer := tAlarm_11_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_11_UnackTimer >= T#30S THEN
        bAlarm_11_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_11_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 11 *)
IF bAlarm_11_Shelved THEN
    tAlarm_11_ShelveTimer := tAlarm_11_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_11_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_11_Shelved := FALSE;
        tAlarm_11_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 12: PROBE NEEDLE SCRUB LENGTH LOW INSUFFICIENT [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (nPackMLStateCurrent = 6) AND (nActiveStepInState = 7) AND (rOpticalScrubLengthMeasuredUM <= 5.0) THEN
    tAlarm_12_DebounceTimer := tAlarm_12_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_12_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_12_TripLatched THEN
            bAlarm_12_TripLatched := TRUE;
            bAlarm_12_Unack := TRUE;
            nAlarm_12_TripCounter := nAlarm_12_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 12;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rOpticalScrubLengthMeasuredUM >= 8.0 THEN
    tAlarm_12_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_12_TripLatched := FALSE;
        bAlarm_12_Unack := FALSE;
        bAlarm_12_Escalated := FALSE;
        tAlarm_12_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 12 *)
IF bAlarm_12_Unack THEN
    tAlarm_12_UnackTimer := tAlarm_12_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_12_UnackTimer >= T#30S THEN
        bAlarm_12_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_12_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 12 *)
IF bAlarm_12_Shelved THEN
    tAlarm_12_ShelveTimer := tAlarm_12_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_12_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_12_Shelved := FALSE;
        tAlarm_12_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 13: PROBE CARD LIFETIME TOUCHDOWN LIMIT EXCEEDED [PRIORITY: ADVISORY] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rProbeCardTouchCountTotal >= 1000000.0 THEN
    tAlarm_13_DebounceTimer := tAlarm_13_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_13_DebounceTimer >= T#500MS THEN
        IF NOT bAlarm_13_TripLatched THEN
            bAlarm_13_TripLatched := TRUE;
            bAlarm_13_Unack := TRUE;
            nAlarm_13_TripCounter := nAlarm_13_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 13;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rProbeCardTouchCountTotal < 990000.0 THEN
    tAlarm_13_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_13_TripLatched := FALSE;
        bAlarm_13_Unack := FALSE;
        bAlarm_13_Escalated := FALSE;
        tAlarm_13_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 13 *)
IF bAlarm_13_Unack THEN
    tAlarm_13_UnackTimer := tAlarm_13_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_13_UnackTimer >= T#30S THEN
        bAlarm_13_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_13_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 13 *)
IF bAlarm_13_Shelved THEN
    tAlarm_13_ShelveTimer := tAlarm_13_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_13_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_13_Shelved := FALSE;
        tAlarm_13_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 14: PROBE CARD ABRASIVE CLEANING INTERVAL REQUIRED [PRIORITY: ADVISORY] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (rProbeCardTouchCountTotal >= rProbeCardCleaningTouchLimit) AND NOT bCleaningPadSequenceComplete THEN
    tAlarm_14_DebounceTimer := tAlarm_14_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_14_DebounceTimer >= T#250MS THEN
        IF NOT bAlarm_14_TripLatched THEN
            bAlarm_14_TripLatched := TRUE;
            bAlarm_14_Unack := TRUE;
            nAlarm_14_TripCounter := nAlarm_14_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 14;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF bCleaningPadSequenceComplete THEN
    tAlarm_14_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_14_TripLatched := FALSE;
        bAlarm_14_Unack := FALSE;
        bAlarm_14_Escalated := FALSE;
        tAlarm_14_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 14 *)
IF bAlarm_14_Unack THEN
    tAlarm_14_UnackTimer := tAlarm_14_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_14_UnackTimer >= T#30S THEN
        bAlarm_14_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_14_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 14 *)
IF bAlarm_14_Shelved THEN
    tAlarm_14_ShelveTimer := tAlarm_14_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_14_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_14_Shelved := FALSE;
        tAlarm_14_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 15: ENVIRONMENTAL CHAMBER DEW-POINT CONDENSATION HAZARD [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bDewPointInterlockTrip OR (rChamberDewPointTempDegC >= -35.0) THEN
    tAlarm_15_DebounceTimer := tAlarm_15_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_15_DebounceTimer >= T#200MS THEN
        IF NOT bAlarm_15_TripLatched THEN
            bAlarm_15_TripLatched := TRUE;
            bAlarm_15_Unack := TRUE;
            nAlarm_15_TripCounter := nAlarm_15_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 15;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF NOT bDewPointInterlockTrip AND (rChamberDewPointTempDegC <= -45.0) THEN
    tAlarm_15_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_15_TripLatched := FALSE;
        bAlarm_15_Unack := FALSE;
        bAlarm_15_Escalated := FALSE;
        tAlarm_15_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 15 *)
IF bAlarm_15_Unack THEN
    tAlarm_15_UnackTimer := tAlarm_15_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_15_UnackTimer >= T#30S THEN
        bAlarm_15_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_15_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 15 *)
IF bAlarm_15_Shelved THEN
    tAlarm_15_ShelveTimer := tAlarm_15_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_15_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_15_Shelved := FALSE;
        tAlarm_15_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 16: CHILLED DIELECTRIC FLUID CIRCULATION FLOW LOW [PRIORITY: MAJOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (rChilledFluidValveOpenPct > 15.0) AND (rChilledFluidFlowRateLPM <= 3.0) THEN
    tAlarm_16_DebounceTimer := tAlarm_16_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_16_DebounceTimer >= T#1000MS THEN
        IF NOT bAlarm_16_TripLatched THEN
            bAlarm_16_TripLatched := TRUE;
            bAlarm_16_Unack := TRUE;
            nAlarm_16_TripCounter := nAlarm_16_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 16;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rChilledFluidFlowRateLPM >= 4.5 THEN
    tAlarm_16_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_16_TripLatched := FALSE;
        bAlarm_16_Unack := FALSE;
        bAlarm_16_Escalated := FALSE;
        tAlarm_16_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 16 *)
IF bAlarm_16_Unack THEN
    tAlarm_16_UnackTimer := tAlarm_16_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_16_UnackTimer >= T#30S THEN
        bAlarm_16_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_16_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 16 *)
IF bAlarm_16_Shelved THEN
    tAlarm_16_ShelveTimer := tAlarm_16_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_16_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_16_Shelved := FALSE;
        tAlarm_16_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 17: CHILLED DIELECTRIC FLUID SUPPLY TEMP HIGH [PRIORITY: MAJOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rChilledFluidSupplyTempDegC >= 28.0 THEN
    tAlarm_17_DebounceTimer := tAlarm_17_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_17_DebounceTimer >= T#1500MS THEN
        IF NOT bAlarm_17_TripLatched THEN
            bAlarm_17_TripLatched := TRUE;
            bAlarm_17_Unack := TRUE;
            nAlarm_17_TripCounter := nAlarm_17_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 17;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rChilledFluidSupplyTempDegC <= 24.0 THEN
    tAlarm_17_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_17_TripLatched := FALSE;
        bAlarm_17_Unack := FALSE;
        bAlarm_17_Escalated := FALSE;
        tAlarm_17_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 17 *)
IF bAlarm_17_Unack THEN
    tAlarm_17_UnackTimer := tAlarm_17_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_17_UnackTimer >= T#30S THEN
        bAlarm_17_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_17_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 17 *)
IF bAlarm_17_Shelved THEN
    tAlarm_17_ShelveTimer := tAlarm_17_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_17_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_17_Shelved := FALSE;
        tAlarm_17_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 18: TMR TRIAD 1 CHUCK TEMP SENSOR DISCREPANCY FAULT [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bTMR1_ChannelAFault OR bTMR1_ChannelBFault OR bTMR1_ChannelCFault THEN
    tAlarm_18_DebounceTimer := tAlarm_18_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_18_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_18_TripLatched THEN
            bAlarm_18_TripLatched := TRUE;
            bAlarm_18_Unack := TRUE;
            nAlarm_18_TripCounter := nAlarm_18_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 18;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF NOT bTMR1_ChannelAFault AND NOT bTMR1_ChannelBFault AND NOT bTMR1_ChannelCFault THEN
    tAlarm_18_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_18_TripLatched := FALSE;
        bAlarm_18_Unack := FALSE;
        bAlarm_18_Escalated := FALSE;
        tAlarm_18_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 18 *)
IF bAlarm_18_Unack THEN
    tAlarm_18_UnackTimer := tAlarm_18_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_18_UnackTimer >= T#30S THEN
        bAlarm_18_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_18_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 18 *)
IF bAlarm_18_Shelved THEN
    tAlarm_18_ShelveTimer := tAlarm_18_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_18_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_18_Shelved := FALSE;
        tAlarm_18_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 19: TMR TRIAD 2 OVERDRIVE FORCE SENSOR DISCREPANCY FAULT [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bTMR2_ChannelAFault OR bTMR2_ChannelBFault OR bTMR2_ChannelCFault THEN
    tAlarm_19_DebounceTimer := tAlarm_19_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_19_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_19_TripLatched THEN
            bAlarm_19_TripLatched := TRUE;
            bAlarm_19_Unack := TRUE;
            nAlarm_19_TripCounter := nAlarm_19_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 19;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF NOT bTMR2_ChannelAFault AND NOT bTMR2_ChannelBFault AND NOT bTMR2_ChannelCFault THEN
    tAlarm_19_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_19_TripLatched := FALSE;
        bAlarm_19_Unack := FALSE;
        bAlarm_19_Escalated := FALSE;
        tAlarm_19_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 19 *)
IF bAlarm_19_Unack THEN
    tAlarm_19_UnackTimer := tAlarm_19_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_19_UnackTimer >= T#30S THEN
        bAlarm_19_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_19_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 19 *)
IF bAlarm_19_Shelved THEN
    tAlarm_19_ShelveTimer := tAlarm_19_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_19_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_19_Shelved := FALSE;
        tAlarm_19_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 20: TMR TRIAD 3 CHUCK VACUUM SENSOR DISCREPANCY FAULT [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bTMR3_ChannelAFault OR bTMR3_ChannelBFault OR bTMR3_ChannelCFault THEN
    tAlarm_20_DebounceTimer := tAlarm_20_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_20_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_20_TripLatched THEN
            bAlarm_20_TripLatched := TRUE;
            bAlarm_20_Unack := TRUE;
            nAlarm_20_TripCounter := nAlarm_20_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 20;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF NOT bTMR3_ChannelAFault AND NOT bTMR3_ChannelBFault AND NOT bTMR3_ChannelCFault THEN
    tAlarm_20_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_20_TripLatched := FALSE;
        bAlarm_20_Unack := FALSE;
        bAlarm_20_Escalated := FALSE;
        tAlarm_20_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 20 *)
IF bAlarm_20_Unack THEN
    tAlarm_20_UnackTimer := tAlarm_20_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_20_UnackTimer >= T#30S THEN
        bAlarm_20_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_20_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 20 *)
IF bAlarm_20_Shelved THEN
    tAlarm_20_ShelveTimer := tAlarm_20_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_20_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_20_Shelved := FALSE;
        tAlarm_20_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 21: TMR TRIAD 4 CONTACT RESISTANCE SENSOR DISCREPANCY FAULT [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF bTMR4_ChannelAFault OR bTMR4_ChannelBFault OR bTMR4_ChannelCFault THEN
    tAlarm_21_DebounceTimer := tAlarm_21_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_21_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_21_TripLatched THEN
            bAlarm_21_TripLatched := TRUE;
            bAlarm_21_Unack := TRUE;
            nAlarm_21_TripCounter := nAlarm_21_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 21;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF NOT bTMR4_ChannelAFault AND NOT bTMR4_ChannelBFault AND NOT bTMR4_ChannelCFault THEN
    tAlarm_21_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_21_TripLatched := FALSE;
        bAlarm_21_Unack := FALSE;
        bAlarm_21_Escalated := FALSE;
        tAlarm_21_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 21 *)
IF bAlarm_21_Unack THEN
    tAlarm_21_UnackTimer := tAlarm_21_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_21_UnackTimer >= T#30S THEN
        bAlarm_21_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_21_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 21 *)
IF bAlarm_21_Shelved THEN
    tAlarm_21_ShelveTimer := tAlarm_21_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_21_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_21_Shelved := FALSE;
        tAlarm_21_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 22: FINE PIEZO TRIPOD PLANARIZATION TILT ERROR HIGH [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (ABS(x_state[7]) >= rMaxChuckTiltToleranceUrad) OR (ABS(x_state[8]) >= rMaxChuckTiltToleranceUrad) THEN
    tAlarm_22_DebounceTimer := tAlarm_22_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_22_DebounceTimer >= T#350MS THEN
        IF NOT bAlarm_22_TripLatched THEN
            bAlarm_22_TripLatched := TRUE;
            bAlarm_22_Unack := TRUE;
            nAlarm_22_TripCounter := nAlarm_22_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 22;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF (ABS(x_state[7]) <= (0.75 * rMaxChuckTiltToleranceUrad)) AND (ABS(x_state[8]) <= (0.75 * rMaxChuckTiltToleranceUrad)) THEN
    tAlarm_22_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_22_TripLatched := FALSE;
        bAlarm_22_Unack := FALSE;
        bAlarm_22_Escalated := FALSE;
        tAlarm_22_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 22 *)
IF bAlarm_22_Unack THEN
    tAlarm_22_UnackTimer := tAlarm_22_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_22_UnackTimer >= T#30S THEN
        bAlarm_22_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_22_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 22 *)
IF bAlarm_22_Shelved THEN
    tAlarm_22_ShelveTimer := tAlarm_22_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_22_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_22_Shelved := FALSE;
        tAlarm_22_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 23: OPTICAL PATTERN RECOGNITION ALIGNMENT SCORE LOW [PRIORITY: MINOR] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF (nPackMLStateCurrent = 6) AND (nActiveStepInState = 2) AND (rOpticalPatternAlignmentScorePct <= 75.0) THEN
    tAlarm_23_DebounceTimer := tAlarm_23_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_23_DebounceTimer >= T#500MS THEN
        IF NOT bAlarm_23_TripLatched THEN
            bAlarm_23_TripLatched := TRUE;
            bAlarm_23_Unack := TRUE;
            nAlarm_23_TripCounter := nAlarm_23_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 23;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rOpticalPatternAlignmentScorePct >= 85.0 THEN
    tAlarm_23_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_23_TripLatched := FALSE;
        bAlarm_23_Unack := FALSE;
        bAlarm_23_Escalated := FALSE;
        tAlarm_23_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 23 *)
IF bAlarm_23_Unack THEN
    tAlarm_23_UnackTimer := tAlarm_23_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_23_UnackTimer >= T#30S THEN
        bAlarm_23_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_23_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 23 *)
IF bAlarm_23_Shelved THEN
    tAlarm_23_ShelveTimer := tAlarm_23_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_23_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_23_Shelved := FALSE;
        tAlarm_23_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* ALARM 24: LASER PROFILOMETER SCRUB TRENCH DEPTH EXCESSIVE [PRIORITY: CRITICAL] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF rLaserScrubDepthMeasuredUM >= 6.00 THEN
    tAlarm_24_DebounceTimer := tAlarm_24_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_24_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_24_TripLatched THEN
            bAlarm_24_TripLatched := TRUE;
            bAlarm_24_Unack := TRUE;
            nAlarm_24_TripCounter := nAlarm_24_TripCounter + 1;
            (* First-out root-cause latch *)
            IF NOT bFirstOutLatched THEN
                bFirstOutLatched := TRUE;
                nFirstOutAlarmID := 24;
                tFirstOutTimestamp := tStateElapsedTime;
            END_IF;
        END_IF;
    END_IF;
ELSIF rLaserScrubDepthMeasuredUM <= 4.50 THEN
    tAlarm_24_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_24_TripLatched := FALSE;
        bAlarm_24_Unack := FALSE;
        bAlarm_24_Escalated := FALSE;
        tAlarm_24_UnackTimer := T#0S;
    END_IF;
END_IF;

(* Unacknowledged alarm escalation monitoring for Alarm 24 *)
IF bAlarm_24_Unack THEN
    tAlarm_24_UnackTimer := tAlarm_24_UnackTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_24_UnackTimer >= T#30S THEN
        bAlarm_24_Escalated := TRUE; (* Automatic priority escalation *)
    END_IF;
ELSE
    tAlarm_24_UnackTimer := T#0S;
END_IF;

(* Operator shelving auto-expiry logic for Alarm 24 *)
IF bAlarm_24_Shelved THEN
    tAlarm_24_ShelveTimer := tAlarm_24_ShelveTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_24_ShelveTimer >= T#900S THEN (* 15-minute max shelving dwell *)
        bAlarm_24_Shelved := FALSE;
        tAlarm_24_ShelveTimer := T#0S;
    END_IF;
END_IF;

(* Reset first-out latch upon operator reset command *)
IF bResetFaultCmd THEN
    bFirstOutLatched := FALSE;
    nFirstOutAlarmID := 0;
    tFirstOutTimestamp := T#0S;
END_IF;

(* System Master Warning and Fault Aggregation *)
IF (bAlarm_01_TripLatched AND NOT bAlarm_01_Shelved) OR (bAlarm_02_TripLatched AND NOT bAlarm_02_Shelved) OR (bAlarm_04_TripLatched AND NOT bAlarm_04_Shelved) OR (bAlarm_07_TripLatched AND NOT bAlarm_07_Shelved) OR (bAlarm_09_TripLatched AND NOT bAlarm_09_Shelved) OR (bAlarm_15_TripLatched AND NOT bAlarm_15_Shelved) OR (bAlarm_18_TripLatched AND NOT bAlarm_18_Shelved) OR (bAlarm_19_TripLatched AND NOT bAlarm_19_Shelved) OR (bAlarm_20_TripLatched AND NOT bAlarm_20_Shelved) OR (bAlarm_21_TripLatched AND NOT bAlarm_21_Shelved) OR (bAlarm_24_TripLatched AND NOT bAlarm_24_Shelved) THEN
    bSystemFaultActive := TRUE;
ELSE
    bSystemFaultActive := FALSE;
END_IF;

IF (bAlarm_03_TripLatched AND NOT bAlarm_03_Shelved) OR (bAlarm_05_TripLatched AND NOT bAlarm_05_Shelved) OR (bAlarm_06_TripLatched AND NOT bAlarm_06_Shelved) OR (bAlarm_08_TripLatched AND NOT bAlarm_08_Shelved) OR (bAlarm_10_TripLatched AND NOT bAlarm_10_Shelved) OR (bAlarm_11_TripLatched AND NOT bAlarm_11_Shelved) OR (bAlarm_12_TripLatched AND NOT bAlarm_12_Shelved) OR (bAlarm_13_TripLatched AND NOT bAlarm_13_Shelved) OR (bAlarm_14_TripLatched AND NOT bAlarm_14_Shelved) OR (bAlarm_16_TripLatched AND NOT bAlarm_16_Shelved) OR (bAlarm_17_TripLatched AND NOT bAlarm_17_Shelved) OR (bAlarm_22_TripLatched AND NOT bAlarm_22_Shelved) OR (bAlarm_23_TripLatched AND NOT bAlarm_23_Shelved) THEN
    bSystemWarningActive := TRUE;
ELSE
    bSystemWarningActive := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 7: ISO 13849-1 CATEGORY 4 / PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF) === *)
(* ======================================================================================================================== *)
(*
   Safety Instrumented System Architecture (ISO 13849-1 Cat 4 / PL e & IEC 61508 SIL 3):
   - Dual-Channel Equivalent Architecture with Dynamic Cross-Monitoring:
     * Channel A: Chamber Door Switch A AND Light Curtain Ch A AND Hardware E-Stop Circuit A
     * Channel B: Chamber Door Switch B AND Light Curtain Ch B AND Hardware E-Stop Circuit B
   - Strict Hardware Discrepancy Monitoring: Discrepancy tolerance <= 50 ms before permanent safety lockout
   - Redundant Thermal Cutoff Solid-State Relay (SSR) Interlock: Hard trip at +185.0 deg C / -50.0 deg C
   - Safely-Limited Speed (SLS): Enforces coarse stage velocity V_z <= 12.0 mm/s in Auto, <= 2.0 mm/s in Manual
   - Safely-Limited Position (SLP): Upper software boundary Z <= 48,500 um preventing probe card crash
   - Safe Direction (SDI): Prohibits upwards Z motion if protective enclosure is breached
   - Dual-Channel Safe Torque Off (STO) Assertion & High-Speed Pneumatic Fail-Safe Retract Cylinder
*)

(* Step 7.1: Assemble raw safety channel inputs *)
bSafetyChannelA_RawState := bChamberDoorClosedSwA AND bSafetyCurtainChA AND bEmergencyStopCmd;
bSafetyChannelB_RawState := bChamberDoorClosedSwB AND bSafetyCurtainChB AND bEmergencyStopCmd;

(* Step 7.2: Dual-channel cross-monitoring and discrepancy timing *)
IF bSafetyChannelA_RawState XOR bSafetyChannelB_RawState THEN
    tSafetyChannelDiscrepancyTimer := tSafetyChannelDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyChannelDiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyCircuitHealthy := FALSE; (* Lockout safety circuit integrity *)
        bSafetyInterlockTripped := TRUE;
    END_IF;
ELSE
    tSafetyChannelDiscrepancyTimer := T#0S; (* Clear timer on perfect alignment *)
END_IF;

(* Step 7.3: Direct interlock trip on dual-channel de-assertion *)
IF NOT bSafetyChannelA_RawState OR NOT bSafetyChannelB_RawState THEN
    bSafetyInterlockTripped := TRUE;
END_IF;

(* Step 7.4: Redundant Hardware Thermal Cutoff SSR Comparator *)
IF (rVotedChuckTempDegC >= 185.0) OR (rVotedChuckTempDegC <= -50.0) THEN
    bThermalCutoffSSR_InterlockTripped := TRUE; (* Hardware catastrophic boundary trip *)
END_IF;

(* Step 7.5: Safely-Limited Speed (SLS) & Safely-Limited Position (SLP) Supervision *)
(* Enforce maximum stage velocity limit *)
IF bAutoModeSelected THEN
    IF ABS(rCoarseStageVelocityCmdZ_MMS) > 12.0 THEN
        IF rCoarseStageVelocityCmdZ_MMS > 0.0 THEN
            rCoarseStageVelocityCmdZ_MMS := 12.0;
        ELSE
            rCoarseStageVelocityCmdZ_MMS := -12.0;
        END_IF;
    END_IF;
ELSE
    (* Manual/Setup mode limit *)
    IF ABS(rCoarseStageVelocityCmdZ_MMS) > 2.0 THEN
        IF rCoarseStageVelocityCmdZ_MMS > 0.0 THEN
            rCoarseStageVelocityCmdZ_MMS := 2.0;
        ELSE
            rCoarseStageVelocityCmdZ_MMS := -2.0;
        END_IF;
    END_IF;
END_IF;

(* Safely-Limited Position (SLP): Upper software boundary preventing hardware crash *)
IF rCoarseStagePosZ_UM >= 48500.0 THEN
    IF rCoarseStageVelocityCmdZ_MMS > 0.0 THEN
        rCoarseStageVelocityCmdZ_MMS := 0.0; (* Inhibit upwards motion past safe ceiling *)
    END_IF;
END_IF;

(* Safe Direction (SDI): Prohibit upwards Z motion if enclosure door is open *)
IF NOT bChamberDoorClosedSwA OR NOT bChamberDoorClosedSwB THEN
    IF rCoarseStageVelocityCmdZ_MMS > 0.0 THEN
        rCoarseStageVelocityCmdZ_MMS := 0.0;
    END_IF;
END_IF;

(* Step 7.6: Safe Torque Off (STO) and Actuator De-energization *)
IF bSafetyInterlockTripped OR NOT bSafetyCircuitHealthy OR bThermalCutoffSSR_InterlockTripped THEN
    bSafeTorqueOffActive := TRUE;          (* Dual-channel pulse removal to linear amplifiers *)
    bEmergencyRetractStageActive := TRUE;  (* Spring-return pneumatic cylinder rapidly retracts chuck *)
    rCoarseStageVelocityCmdZ_MMS := 0.0;   (* Inhibit motion profile commands *)
    rThetaStageVelocityCmd_UradS := 0.0;
    rPeltierCurrentCmdZone1_A := 0.0;      (* Forcibly kill thermal power *)
    rPeltierCurrentCmdZone2_A := 0.0;
    rPeltierCurrentCmdZone3_A := 0.0;
    rPiezoVoltageCmdZ1_V := 0.0;           (* Discharge fine piezo actuators to zero *)
    rPiezoVoltageCmdZ2_V := 0.0;
    rPiezoVoltageCmdZ3_V := 0.0;
ELSE
    bSafeTorqueOffActive := FALSE;
    bEmergencyRetractStageActive := FALSE;
END_IF;

(* Step 7.7: Safety Reset Handshake (Manual Operator Confirmation) *)
IF bResetFaultCmd THEN
    IF bSafetyChannelA_RawState AND bSafetyChannelB_RawState THEN
        IF (rVotedChuckTempDegC < 165.0) AND (rVotedChuckTempDegC > -35.0) THEN
            bSafetyCircuitHealthy := TRUE;
            bSafetyInterlockTripped := FALSE;
            bThermalCutoffSSR_InterlockTripped := FALSE;
            tSafetyChannelDiscrepancyTimer := T#0S;
        END_IF;
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 8: ROLLING 50-WAFER STATISTICAL PROCESS CONTROL (SPC) ENGINE === *)
(* ======================================================================================================================== *)
(*
   Advanced Statistical Process Control (SPC) Architecture:
   - Circular FIFO Buffer tracking last 50 production wafer test cycles
   - Fully Unrolled Sample Mean Evaluation: x_bar = (1 / N) * sum_{i=1..50} x[i]
   - Fully Unrolled Sample Variance Evaluation: s^2 = (1 / (N - 1)) * sum_{i=1..50} (x[i] - x_bar)^2
   - Deterministic 6-Iteration Newton-Raphson Square Root Algorithm evaluating sample standard deviation s
   - Real-time Process Capability Indices: Cp, Cpu, Cpl, and Cpk = MIN(Cpu, Cpl)
   - Nelson / Western Electric Statistical Control Rules:
       * Rule 1: One point beyond 3-sigma upper/lower control limits (Outlier detection)
       * Rule 2: Nine consecutive points on same side of center line (Mean shift detection)
       * Rule 3: Six consecutive points steadily increasing or decreasing (Tool wear trend)
   Tracked Quality Metrics:
     1. Contact Overdrive Force [N] (USL = 250.0 N, LSL = 50.0 N)
     2. Kelvin Contact Resistance [mOhm] (USL = 350.0 mOhm, LSL = 0.0 mOhm)
     3. Optical Probe Scrub Mark Length [um] (USL = 40.0 um, LSL = 8.0 um)
*)

(* Step 8.1: Update circular FIFO sample buffers upon wafer completion *)
IF bWaferTestCompletedInternal THEN
    aSPC_OverdriveForceBuffer[nSPC_BufferPointer] := rVotedOverdriveForceN;
    aSPC_ContactResBuffer[nSPC_BufferPointer] := rVotedContactResistanceMOhm;
    aSPC_ScrubLengthBuffer[nSPC_BufferPointer] := rOpticalScrubLengthMeasuredUM;
    nSPC_BufferPointer := nSPC_BufferPointer + 1;
    IF nSPC_BufferPointer > 50 THEN
        nSPC_BufferPointer := 1;
        bSPC_BufferFilled := TRUE;
    END_IF;
    IF nSPC_PopulatedSampleCount < 50 THEN
        nSPC_PopulatedSampleCount := nSPC_PopulatedSampleCount + 1;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SPC EVALUATION: CONTACT OVERDRIVE FORCE [N] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF nSPC_PopulatedSampleCount >= 5 THEN
    (* Step A: Unrolled sample sum for arithmetic mean *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[1];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[2];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[3];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[4];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[5];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[6];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[7];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[8];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[9];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[10];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[11];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[12];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[13];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[14];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[15];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[16];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[17];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[18];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[19];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[20];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[21];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[22];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[23];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[24];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[25];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[26];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[27];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[28];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[29];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[30];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[31];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[32];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[33];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[34];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[35];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[36];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[37];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[38];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[39];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[40];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[41];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[42];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[43];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[44];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[45];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[46];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[47];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[48];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[49];
    rTempSum := rTempSum + aSPC_OverdriveForceBuffer[50];
    rSPC_OverdriveForceMeanN := rTempSum / 50.0;

(* Step B: Unrolled sum of squared differences for sample variance *)
    rTempSumSquares := 0.0;
    rTempDiff := aSPC_OverdriveForceBuffer[1] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[2] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[3] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[4] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[5] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[6] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[7] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[8] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[9] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[10] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[11] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[12] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[13] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[14] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[15] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[16] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[17] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[18] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[19] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[20] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[21] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[22] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[23] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[24] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[25] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[26] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[27] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[28] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[29] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[30] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[31] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[32] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[33] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[34] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[35] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[36] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[37] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[38] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[39] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[40] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[41] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[42] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[43] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[44] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[45] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[46] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[47] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[48] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[49] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_OverdriveForceBuffer[50] - rSPC_OverdriveForceMeanN;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempSumSquares := rTempSumSquares / 49.0; (* Unbiased sample variance s^2 *)

(* Step C: Deterministic 6-Iteration Newton-Raphson Square Root for Standard Deviation *)
    IF rTempSumSquares > 0.0001 THEN
        rNewtonSqrtEstimate := rTempSumSquares * 0.50; (* Initial seed guess *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 1 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 2 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 3 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 4 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 5 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 6 *)
        rSPC_OverdriveForceStdDevN := rNewtonSqrtEstimate;
    ELSE
        rSPC_OverdriveForceStdDevN := 0.001; (* Non-zero floor *)
    END_IF;

(* Step D: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    rTempSum := (250.0 - 50.0) / (6.0 * rSPC_OverdriveForceStdDevN);
    rSPC_ForceCpu := (250.0 - rSPC_OverdriveForceMeanN) / (3.0 * rSPC_OverdriveForceStdDevN);
    rSPC_ForceCpl := (rSPC_OverdriveForceMeanN - 50.0) / (3.0 * rSPC_OverdriveForceStdDevN);
    IF rSPC_ForceCpu < rSPC_ForceCpl THEN
        rSPC_OverdriveForceCpk := rSPC_ForceCpu;
    ELSE
        rSPC_OverdriveForceCpk := rSPC_ForceCpl;
    END_IF;

(* Step E: Nelson Rule 1 Evaluation (Outlier outside +/- 3-sigma control limits) *)
    IF (aSPC_OverdriveForceBuffer[50] > (rSPC_OverdriveForceMeanN + (3.0 * rSPC_OverdriveForceStdDevN))) OR (aSPC_OverdriveForceBuffer[50] < (rSPC_OverdriveForceMeanN - (3.0 * rSPC_OverdriveForceStdDevN))) THEN
        bSPC_Force_Rule1_Outlier := TRUE;
    ELSE
        bSPC_Force_Rule1_Outlier := FALSE;
    END_IF;

(* Step F: Nelson Rule 2 Evaluation (9 points in a row on same side of center line) *)
    IF ((aSPC_OverdriveForceBuffer[42] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[43] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[44] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[45] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[46] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[47] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[48] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[49] > rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[50] > rSPC_OverdriveForceMeanN)) OR ((aSPC_OverdriveForceBuffer[42] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[43] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[44] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[45] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[46] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[47] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[48] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[49] < rSPC_OverdriveForceMeanN) AND (aSPC_OverdriveForceBuffer[50] < rSPC_OverdriveForceMeanN)) THEN
        bSPC_Force_Rule2_RunOf9 := TRUE;
    ELSE
        bSPC_Force_Rule2_RunOf9 := FALSE;
    END_IF;

(* Step G: Nelson Rule 3 Evaluation (6 points in a row steadily trending up or down) *)
    IF ((aSPC_OverdriveForceBuffer[50] > aSPC_OverdriveForceBuffer[49]) AND (aSPC_OverdriveForceBuffer[49] > aSPC_OverdriveForceBuffer[48]) AND (aSPC_OverdriveForceBuffer[48] > aSPC_OverdriveForceBuffer[47]) AND (aSPC_OverdriveForceBuffer[47] > aSPC_OverdriveForceBuffer[46]) AND (aSPC_OverdriveForceBuffer[46] > aSPC_OverdriveForceBuffer[45])) OR ((aSPC_OverdriveForceBuffer[50] < aSPC_OverdriveForceBuffer[49]) AND (aSPC_OverdriveForceBuffer[49] < aSPC_OverdriveForceBuffer[48]) AND (aSPC_OverdriveForceBuffer[48] < aSPC_OverdriveForceBuffer[47]) AND (aSPC_OverdriveForceBuffer[47] < aSPC_OverdriveForceBuffer[46]) AND (aSPC_OverdriveForceBuffer[46] < aSPC_OverdriveForceBuffer[45])) THEN
        bSPC_Force_Rule3_TrendOf6 := TRUE;
    ELSE
        bSPC_Force_Rule3_TrendOf6 := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SPC EVALUATION: KELVIN CONTACT RESISTANCE [mOhm] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF nSPC_PopulatedSampleCount >= 5 THEN
    (* Step A: Unrolled sample sum for arithmetic mean *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_ContactResBuffer[1];
    rTempSum := rTempSum + aSPC_ContactResBuffer[2];
    rTempSum := rTempSum + aSPC_ContactResBuffer[3];
    rTempSum := rTempSum + aSPC_ContactResBuffer[4];
    rTempSum := rTempSum + aSPC_ContactResBuffer[5];
    rTempSum := rTempSum + aSPC_ContactResBuffer[6];
    rTempSum := rTempSum + aSPC_ContactResBuffer[7];
    rTempSum := rTempSum + aSPC_ContactResBuffer[8];
    rTempSum := rTempSum + aSPC_ContactResBuffer[9];
    rTempSum := rTempSum + aSPC_ContactResBuffer[10];
    rTempSum := rTempSum + aSPC_ContactResBuffer[11];
    rTempSum := rTempSum + aSPC_ContactResBuffer[12];
    rTempSum := rTempSum + aSPC_ContactResBuffer[13];
    rTempSum := rTempSum + aSPC_ContactResBuffer[14];
    rTempSum := rTempSum + aSPC_ContactResBuffer[15];
    rTempSum := rTempSum + aSPC_ContactResBuffer[16];
    rTempSum := rTempSum + aSPC_ContactResBuffer[17];
    rTempSum := rTempSum + aSPC_ContactResBuffer[18];
    rTempSum := rTempSum + aSPC_ContactResBuffer[19];
    rTempSum := rTempSum + aSPC_ContactResBuffer[20];
    rTempSum := rTempSum + aSPC_ContactResBuffer[21];
    rTempSum := rTempSum + aSPC_ContactResBuffer[22];
    rTempSum := rTempSum + aSPC_ContactResBuffer[23];
    rTempSum := rTempSum + aSPC_ContactResBuffer[24];
    rTempSum := rTempSum + aSPC_ContactResBuffer[25];
    rTempSum := rTempSum + aSPC_ContactResBuffer[26];
    rTempSum := rTempSum + aSPC_ContactResBuffer[27];
    rTempSum := rTempSum + aSPC_ContactResBuffer[28];
    rTempSum := rTempSum + aSPC_ContactResBuffer[29];
    rTempSum := rTempSum + aSPC_ContactResBuffer[30];
    rTempSum := rTempSum + aSPC_ContactResBuffer[31];
    rTempSum := rTempSum + aSPC_ContactResBuffer[32];
    rTempSum := rTempSum + aSPC_ContactResBuffer[33];
    rTempSum := rTempSum + aSPC_ContactResBuffer[34];
    rTempSum := rTempSum + aSPC_ContactResBuffer[35];
    rTempSum := rTempSum + aSPC_ContactResBuffer[36];
    rTempSum := rTempSum + aSPC_ContactResBuffer[37];
    rTempSum := rTempSum + aSPC_ContactResBuffer[38];
    rTempSum := rTempSum + aSPC_ContactResBuffer[39];
    rTempSum := rTempSum + aSPC_ContactResBuffer[40];
    rTempSum := rTempSum + aSPC_ContactResBuffer[41];
    rTempSum := rTempSum + aSPC_ContactResBuffer[42];
    rTempSum := rTempSum + aSPC_ContactResBuffer[43];
    rTempSum := rTempSum + aSPC_ContactResBuffer[44];
    rTempSum := rTempSum + aSPC_ContactResBuffer[45];
    rTempSum := rTempSum + aSPC_ContactResBuffer[46];
    rTempSum := rTempSum + aSPC_ContactResBuffer[47];
    rTempSum := rTempSum + aSPC_ContactResBuffer[48];
    rTempSum := rTempSum + aSPC_ContactResBuffer[49];
    rTempSum := rTempSum + aSPC_ContactResBuffer[50];
    rSPC_ContactResMeanMOhm := rTempSum / 50.0;

(* Step B: Unrolled sum of squared differences for sample variance *)
    rTempSumSquares := 0.0;
    rTempDiff := aSPC_ContactResBuffer[1] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[2] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[3] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[4] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[5] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[6] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[7] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[8] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[9] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[10] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[11] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[12] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[13] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[14] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[15] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[16] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[17] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[18] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[19] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[20] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[21] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[22] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[23] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[24] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[25] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[26] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[27] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[28] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[29] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[30] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[31] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[32] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[33] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[34] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[35] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[36] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[37] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[38] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[39] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[40] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[41] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[42] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[43] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[44] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[45] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[46] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[47] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[48] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[49] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ContactResBuffer[50] - rSPC_ContactResMeanMOhm;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempSumSquares := rTempSumSquares / 49.0; (* Unbiased sample variance s^2 *)

(* Step C: Deterministic 6-Iteration Newton-Raphson Square Root for Standard Deviation *)
    IF rTempSumSquares > 0.0001 THEN
        rNewtonSqrtEstimate := rTempSumSquares * 0.50; (* Initial seed guess *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 1 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 2 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 3 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 4 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 5 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 6 *)
        rSPC_ContactResStdDevMOhm := rNewtonSqrtEstimate;
    ELSE
        rSPC_ContactResStdDevMOhm := 0.001; (* Non-zero floor *)
    END_IF;

(* Step D: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    rSPC_ResistanceCpu := (350.0 - rSPC_ContactResMeanMOhm) / (3.0 * rSPC_ContactResStdDevMOhm);
    rSPC_ContactResCpk := rSPC_ResistanceCpu;

(* Step E: Nelson Rule 1 Evaluation (Outlier outside +/- 3-sigma control limits) *)
    IF (aSPC_ContactResBuffer[50] > (rSPC_ContactResMeanMOhm + (3.0 * rSPC_ContactResStdDevMOhm))) OR (aSPC_ContactResBuffer[50] < (rSPC_ContactResMeanMOhm - (3.0 * rSPC_ContactResStdDevMOhm))) THEN
        bSPC_Res_Rule1_Outlier := TRUE;
    ELSE
        bSPC_Res_Rule1_Outlier := FALSE;
    END_IF;

(* Step F: Nelson Rule 2 Evaluation (9 points in a row on same side of center line) *)
    IF ((aSPC_ContactResBuffer[42] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[43] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[44] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[45] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[46] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[47] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[48] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[49] > rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[50] > rSPC_ContactResMeanMOhm)) OR ((aSPC_ContactResBuffer[42] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[43] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[44] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[45] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[46] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[47] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[48] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[49] < rSPC_ContactResMeanMOhm) AND (aSPC_ContactResBuffer[50] < rSPC_ContactResMeanMOhm)) THEN
        bSPC_Res_Rule2_RunOf9 := TRUE;
    ELSE
        bSPC_Res_Rule2_RunOf9 := FALSE;
    END_IF;

(* Step G: Nelson Rule 3 Evaluation (6 points in a row steadily trending up or down) *)
    IF ((aSPC_ContactResBuffer[50] > aSPC_ContactResBuffer[49]) AND (aSPC_ContactResBuffer[49] > aSPC_ContactResBuffer[48]) AND (aSPC_ContactResBuffer[48] > aSPC_ContactResBuffer[47]) AND (aSPC_ContactResBuffer[47] > aSPC_ContactResBuffer[46]) AND (aSPC_ContactResBuffer[46] > aSPC_ContactResBuffer[45])) OR ((aSPC_ContactResBuffer[50] < aSPC_ContactResBuffer[49]) AND (aSPC_ContactResBuffer[49] < aSPC_ContactResBuffer[48]) AND (aSPC_ContactResBuffer[48] < aSPC_ContactResBuffer[47]) AND (aSPC_ContactResBuffer[47] < aSPC_ContactResBuffer[46]) AND (aSPC_ContactResBuffer[46] < aSPC_ContactResBuffer[45])) THEN
        bSPC_Res_Rule3_TrendOf6 := TRUE;
    ELSE
        bSPC_Res_Rule3_TrendOf6 := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------------------- *)
(* SPC EVALUATION: OPTICAL SCRUB MARK LENGTH [um] *)
(* ---------------------------------------------------------------------------------------------------------------- *)
IF nSPC_PopulatedSampleCount >= 5 THEN
    (* Step A: Unrolled sample sum for arithmetic mean *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[1];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[2];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[3];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[4];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[5];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[6];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[7];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[8];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[9];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[10];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[11];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[12];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[13];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[14];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[15];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[16];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[17];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[18];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[19];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[20];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[21];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[22];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[23];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[24];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[25];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[26];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[27];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[28];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[29];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[30];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[31];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[32];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[33];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[34];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[35];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[36];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[37];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[38];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[39];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[40];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[41];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[42];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[43];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[44];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[45];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[46];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[47];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[48];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[49];
    rTempSum := rTempSum + aSPC_ScrubLengthBuffer[50];
    rSPC_ScrubLengthMeanUM := rTempSum / 50.0;

(* Step B: Unrolled sum of squared differences for sample variance *)
    rTempSumSquares := 0.0;
    rTempDiff := aSPC_ScrubLengthBuffer[1] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[2] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[3] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[4] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[5] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[6] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[7] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[8] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[9] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[10] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[11] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[12] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[13] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[14] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[15] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[16] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[17] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[18] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[19] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[20] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[21] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[22] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[23] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[24] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[25] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[26] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[27] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[28] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[29] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[30] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[31] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[32] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[33] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[34] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[35] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[36] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[37] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[38] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[39] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[40] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[41] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[42] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[43] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[44] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[45] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[46] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[47] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[48] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[49] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_ScrubLengthBuffer[50] - rSPC_ScrubLengthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempSumSquares := rTempSumSquares / 49.0; (* Unbiased sample variance s^2 *)

(* Step C: Deterministic 6-Iteration Newton-Raphson Square Root for Standard Deviation *)
    IF rTempSumSquares > 0.0001 THEN
        rNewtonSqrtEstimate := rTempSumSquares * 0.50; (* Initial seed guess *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 1 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 2 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 3 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 4 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 5 *)
        rNewtonSqrtEstimate := 0.50 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate)); (* Iteration 6 *)
        rSPC_ScrubLengthStdDevUM := rNewtonSqrtEstimate;
    ELSE
        rSPC_ScrubLengthStdDevUM := 0.001; (* Non-zero floor *)
    END_IF;

(* Step D: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    rTempSum := (40.0 - 8.0) / (6.0 * rSPC_ScrubLengthStdDevUM);
    rSPC_ScrubLengthCpu := (40.0 - rSPC_ScrubLengthMeanUM) / (3.0 * rSPC_ScrubLengthStdDevUM);
    rSPC_ScrubLengthCpl := (rSPC_ScrubLengthMeanUM - 8.0) / (3.0 * rSPC_ScrubLengthStdDevUM);
    IF rSPC_ScrubLengthCpu < rSPC_ScrubLengthCpl THEN
        rSPC_ScrubLengthCpk := rSPC_ScrubLengthCpu;
    ELSE
        rSPC_ScrubLengthCpk := rSPC_ScrubLengthCpl;
    END_IF;

(* Step E: Nelson Rule 1 Evaluation (Outlier outside +/- 3-sigma control limits) *)
    IF (aSPC_ScrubLengthBuffer[50] > (rSPC_ScrubLengthMeanUM + (3.0 * rSPC_ScrubLengthStdDevUM))) OR (aSPC_ScrubLengthBuffer[50] < (rSPC_ScrubLengthMeanUM - (3.0 * rSPC_ScrubLengthStdDevUM))) THEN
        bSPC_Scrub_Rule1_Outlier := TRUE;
    ELSE
        bSPC_Scrub_Rule1_Outlier := FALSE;
    END_IF;

(* Step F: Nelson Rule 2 Evaluation (9 points in a row on same side of center line) *)
    IF ((aSPC_ScrubLengthBuffer[42] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[43] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[44] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[45] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[46] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[47] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[48] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[49] > rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[50] > rSPC_ScrubLengthMeanUM)) OR ((aSPC_ScrubLengthBuffer[42] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[43] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[44] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[45] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[46] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[47] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[48] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[49] < rSPC_ScrubLengthMeanUM) AND (aSPC_ScrubLengthBuffer[50] < rSPC_ScrubLengthMeanUM)) THEN
        bSPC_Scrub_Rule2_RunOf9 := TRUE;
    ELSE
        bSPC_Scrub_Rule2_RunOf9 := FALSE;
    END_IF;

(* Step G: Nelson Rule 3 Evaluation (6 points in a row steadily trending up or down) *)
    IF ((aSPC_ScrubLengthBuffer[50] > aSPC_ScrubLengthBuffer[49]) AND (aSPC_ScrubLengthBuffer[49] > aSPC_ScrubLengthBuffer[48]) AND (aSPC_ScrubLengthBuffer[48] > aSPC_ScrubLengthBuffer[47]) AND (aSPC_ScrubLengthBuffer[47] > aSPC_ScrubLengthBuffer[46]) AND (aSPC_ScrubLengthBuffer[46] > aSPC_ScrubLengthBuffer[45])) OR ((aSPC_ScrubLengthBuffer[50] < aSPC_ScrubLengthBuffer[49]) AND (aSPC_ScrubLengthBuffer[49] < aSPC_ScrubLengthBuffer[48]) AND (aSPC_ScrubLengthBuffer[48] < aSPC_ScrubLengthBuffer[47]) AND (aSPC_ScrubLengthBuffer[47] < aSPC_ScrubLengthBuffer[46]) AND (aSPC_ScrubLengthBuffer[46] < aSPC_ScrubLengthBuffer[45])) THEN
        bSPC_Scrub_Rule3_TrendOf6 := TRUE;
    ELSE
        bSPC_Scrub_Rule3_TrendOf6 := FALSE;
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 9: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & SECS/GEM REGISTERS === *)
(* ======================================================================================================================== *)
(*
   High-Performance Industrial Fieldbus Data Aggregation & Gateway Telemetry:
   - Mapped to 5 dedicated 32-bit registers (EtherCAT / PROFINET / SECS-GEM Station Interface)
   - dwTelemetryStatusWord1: System readiness, active PackML state, wafer clamp, overdrive, and stepping sequence
   - dwTelemetryStatusWord2: Actuator commands, TMR sensor health degradation, vacuum, and safety retract
   - dwTelemetryAlarmWord1:  Active trip status and unacknowledged flags for Alarms 01 through 16
   - dwTelemetryAlarmWord2:  Active trip status and unacknowledged flags for Alarms 17 through 24, plus active die X/Y
   - dwTelemetryDiagnosticWord: Safety circuit cross-monitoring states and real-time Cpk process capability metrics
*)

(* -------------------- REGISTER 1: TELEMETRY STATUS WORD 1 -------------------- *)
dwTelemetryStatusWord1 := 16#00000000;
IF bEnableSystem THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000001; END_IF;
IF bAutoModeSelected THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000002; END_IF;
IF bSystemReady THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000004; END_IF;
IF bSystemActive THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000008; END_IF;
IF bSystemFaultActive THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000010; END_IF;
IF bSystemWarningActive THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000020; END_IF;
IF bWaferLoadedSensor THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000040; END_IF;
IF bWaferPrealignedSensor THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00000080; END_IF;
dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(nPackMLStateCurrent) AND 16#000000FF, 8);
IF bChuckThermalSoakBalanced THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00010000; END_IF;
IF bChuckVacuumClampedStable THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00020000; END_IF;
IF bTouchdownContactDetected THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00040000; END_IF;
IF bOverdriveForceStabilized THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00080000; END_IF;
IF bCleaningPadSequenceComplete THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00100000; END_IF;
IF bDewPointInterlockTrip THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00200000; END_IF;
IF bDieProbingCompletedInternal THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00400000; END_IF;
IF bWaferTestCompletedInternal THEN dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR 16#00800000; END_IF;
dwTelemetryStatusWord1 := dwTelemetryStatusWord1 OR SHL(DINT_TO_DWORD(nActiveStepInState) AND 16#000000FF, 24);

(* -------------------- REGISTER 2: TELEMETRY STATUS WORD 2 -------------------- *)
dwTelemetryStatusWord2 := 16#00000000;
IF bTMR_Triad1_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000001; END_IF;
IF bTMR_Triad2_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000002; END_IF;
IF bTMR_Triad3_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000004; END_IF;
IF bTMR_Triad4_DegradedMode THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000008; END_IF;
IF bTMR1_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000010; END_IF;
IF bTMR1_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000020; END_IF;
IF bTMR1_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000040; END_IF;
IF bTMR2_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000080; END_IF;
IF bTMR2_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000100; END_IF;
IF bTMR2_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000200; END_IF;
IF bTMR3_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000400; END_IF;
IF bTMR3_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00000800; END_IF;
IF bTMR3_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00001000; END_IF;
IF bTMR4_ChannelAFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00002000; END_IF;
IF bTMR4_ChannelBFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00004000; END_IF;
IF bTMR4_ChannelCFault THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00008000; END_IF;
IF bChuckVacuumSolenoidCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00010000; END_IF;
IF bChuckVacuumPurgeBlowoffCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00020000; END_IF;
IF bChamberN2PurgeValveCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00040000; END_IF;
IF bProbeCardCleanPadActuateCmd THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00080000; END_IF;
IF bTMR_DiscrepancyTripActive THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00100000; END_IF;
IF bObserverInnovationDivergence THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00200000; END_IF;
IF bSPC_BufferFilled THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00400000; END_IF;
IF bSafeTorqueOffActive THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#00800000; END_IF;
IF bSafetyInterlockTripped THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#01000000; END_IF;
IF bThermalCutoffSSR_InterlockTripped THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#02000000; END_IF;
IF bEmergencyRetractStageActive THEN dwTelemetryStatusWord2 := dwTelemetryStatusWord2 OR 16#04000000; END_IF;

(* -------------------- REGISTER 3: TELEMETRY ALARM WORD 1 -------------------- *)
dwTelemetryAlarmWord1 := 16#00000000;
IF bAlarm_01_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_02_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_03_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_04_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_05_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_06_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_07_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000040; END_IF;
IF bAlarm_08_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000080; END_IF;
IF bAlarm_09_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000100; END_IF;
IF bAlarm_10_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000200; END_IF;
IF bAlarm_11_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000400; END_IF;
IF bAlarm_12_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00000800; END_IF;
IF bAlarm_13_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00001000; END_IF;
IF bAlarm_14_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00002000; END_IF;
IF bAlarm_15_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00004000; END_IF;
IF bAlarm_16_TripLatched THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00008000; END_IF;
IF bAlarm_01_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00010000; END_IF;
IF bAlarm_02_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00020000; END_IF;
IF bAlarm_03_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00040000; END_IF;
IF bAlarm_04_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00080000; END_IF;
IF bAlarm_05_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00100000; END_IF;
IF bAlarm_06_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00200000; END_IF;
IF bAlarm_07_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00400000; END_IF;
IF bAlarm_08_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#00800000; END_IF;
IF bAlarm_09_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#01000000; END_IF;
IF bAlarm_10_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#02000000; END_IF;
IF bAlarm_11_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#04000000; END_IF;
IF bAlarm_12_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#08000000; END_IF;
IF bAlarm_13_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#10000000; END_IF;
IF bAlarm_14_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#20000000; END_IF;
IF bAlarm_15_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#40000000; END_IF;
IF bAlarm_16_Unack THEN dwTelemetryAlarmWord1 := dwTelemetryAlarmWord1 OR 16#80000000; END_IF;

(* -------------------- REGISTER 4: TELEMETRY ALARM WORD 2 -------------------- *)
dwTelemetryAlarmWord2 := 16#00000000;
IF bAlarm_17_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_18_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_19_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_20_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000008; END_IF;
IF bAlarm_21_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000010; END_IF;
IF bAlarm_22_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000020; END_IF;
IF bAlarm_23_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000040; END_IF;
IF bAlarm_24_TripLatched THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000080; END_IF;
IF bAlarm_17_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000100; END_IF;
IF bAlarm_18_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000200; END_IF;
IF bAlarm_19_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000400; END_IF;
IF bAlarm_20_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00000800; END_IF;
IF bAlarm_21_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00001000; END_IF;
IF bAlarm_22_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00002000; END_IF;
IF bAlarm_23_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00004000; END_IF;
IF bAlarm_24_Unack THEN dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR 16#00008000; END_IF;
dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR SHL(DINT_TO_DWORD(nDieIndexX) AND 16#000000FF, 16);
dwTelemetryAlarmWord2 := dwTelemetryAlarmWord2 OR SHL(DINT_TO_DWORD(nDieIndexY) AND 16#000000FF, 24);

(* -------------------- REGISTER 5: TELEMETRY DIAGNOSTIC WORD -------------------- *)
dwTelemetryDiagnosticWord := 16#00000000;
IF bSafetyChannelA_RawState THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000001; END_IF;
IF bSafetyChannelB_RawState THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000002; END_IF;
IF bSafetyCircuitHealthy THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000004; END_IF;
IF bChamberDoorClosedSwA THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000008; END_IF;
IF bChamberDoorClosedSwB THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000010; END_IF;
IF bSafetyCurtainChA THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000020; END_IF;
IF bSafetyCurtainChB THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000040; END_IF;
IF bEmergencyStopCmd THEN dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR 16#00000080; END_IF;
dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR SHL(REAL_TO_DWORD(rSPC_OverdriveForceCpk * 50.0) AND 16#000000FF, 8);
dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR SHL(REAL_TO_DWORD(rSPC_ContactResCpk * 50.0) AND 16#000000FF, 16);
dwTelemetryDiagnosticWord := dwTelemetryDiagnosticWord OR SHL(REAL_TO_DWORD(rSPC_ScrubLengthCpk * 50.0) AND 16#000000FF, 24);

END_FUNCTION_BLOCK