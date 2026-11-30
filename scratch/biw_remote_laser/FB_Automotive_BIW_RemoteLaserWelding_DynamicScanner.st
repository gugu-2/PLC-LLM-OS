FUNCTION_BLOCK FB_Automotive_BIW_RemoteLaserWelding_DynamicScanner
(*
========================================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE - SYNTHETIC IEC 61131-3 DATASET ENGINE
  SYSTEM DESIGNATION: CPS-AUTO-BIW-RLW-DYN3DSCAN-8KWFIBER-OCT-WOBBLE-V7
  DOMAIN ASSIGNMENT: Automotive & Commercial Vehicles: Robotic Remote Laser Welding with 3D Dynamic Galvanometer Scanner
  TARGET ASSET: Robotic Remote Laser Welding Cell with 3D Dynamic Galvanometer Scanner Optics
                (8 kW Fiber Laser, Real-Time High-Speed Vision Seam Tracking, Coaxial Optical Coherence Tomography
                (OCT) Weld Pool Penetration Observer, Dynamic Wobble Trajectory Generation, Pneumatic Body-in-White
                Fixture Clamping, and ISO 13849-1 Cat 4 PL e Safety Enclosure)
========================================================================================================================
  ARCHITECTURAL SPECIFICATION & FIRST-PRINCIPLES CYBER-PHYSICAL FORMULATIONS:
    1. HIGH-POWER CONTINUOUS-WAVE FIBER LASER SOURCE (8.0 kW MAX CONTINUOUS OPTICAL POWER):
       - Laser emission wavelength: lambda = 1070 nm +/- 10 nm, beam parameter product (BPP) = 2.0 mm*mrad.
       - Fast power modulation capability: 0.0 kW to 8.0 kW with step response time < 100 us.
       - Active back-reflection optical sensor monitoring with rapid optical interlock trip (< 10 us).
       - Coaxial photodiode triad measuring laser power: Triad Channel A (coaxial beam splitter photodiode),
         Triad Channel B (external integrating sphere calorimeter), Triad Channel C (power supply monitor).
       - Closed-loop laser power regulation compensating for fiber delivery transmission loss and thermal blooming.
    2. 3D DYNAMIC HIGH-SPEED GALVANOMETER SCANNER HEAD:
       - Two low-inertia high-torque moving-magnet galvanometer rotary motors (X-Galvo and Y-Galvo) driving
         dielectric-coated fused silica mirrors for rapid transverse and longitudinal beam positioning.
       - High-speed linear moving-coil collimator dynamic z-shifter focusing telescope maintaining constant beam
         waist diameter (w_0 = 120 um) over a 3D hemispherical working volume of 500 mm x 500 mm x 200 mm.
       - Galvanometer motor second-order electro-mechanical dynamics:
           J_m * d^2(theta)/dt^2 + D_m * d(theta)/dt + K_m * theta = K_t * I_coil
         where J_m is mirror rotor inertia [kg*m^2], D_m is viscous damping [N*m*s/rad], K_m is flexure stiffness,
         K_t is motor torque constant [N*m/A], and I_coil is drive current [A].
       - Active optical thermal drift compensation for galvanometer mirrors and protective cover slide
         accounting for thermal lens focal length shift: 1/f_th = (dn/dT * P_abs) / (2 * pi * K_th * w_p^2).
    3. REAL-TIME COAXIAL OPTICAL COHERENCE TOMOGRAPHY (OCT) WELD POOL PENETRATION OBSERVER:
       - Spectral-domain low-coherence interferometry operating at superluminescent diode wavelength lambda_oct = 840 nm.
       - Broadband light source coherence length l_c = 12 um, axial depth range = 10.0 mm, acquisition rate = 70 kHz.
       - Coaxially integrated into scanner optical beam path via dichroic mirrors, tracking keyhole vapor cavity bottom.
       - Real-time keyhole vapor cavity depth measurement: Z_oct = c / (2 * n_eff) * Delta_tau_delay.
       - High-speed detection of lack-of-fusion (penetration depth too shallow) and weld blowout / burn-through
         (keyhole exceeding lower sheet metal boundary).
    4. DYNAMIC MULTI-AXIS BEAM WOBBLE TRAJECTORY GENERATION:
       - Programmable high-frequency beam oscillation superimposed on linear seam tracking trajectory.
       - Selectable wobble geometries: Circular, Elliptical, Figure-8 (Lemniscate of Gerono), Transverse Harmonic.
       - Real-time trigonometric evaluation via unrolled 7th-order Taylor series expansions for microsecond execution:
           sin(phi) = phi - phi^3 / 6 + phi^5 / 120 - phi^7 / 5040
           cos(phi) = 1 - phi^2 / 2 + phi^4 / 24 - phi^6 / 720
       - Gap-bridging dynamic modulation: adjusts wobble amplitude dynamically based on vision-measured joint gap width
         to homogenize melt pool temperature, bridge gaps up to 0.50 mm without filler wire, and suppress hot cracking.
    5. ZINC VAPOR DEGASSING MECHANICS IN GALVANIZED STEEL BIW WELDING:
       - Vapor pressure of zinc (P_vap_Zn ~ 1.0 bar at T_boil_Zn = 906 deg C) significantly exceeds melting point of steel
         (T_melt_Fe = 1538 deg C), causing violent explosive spatter unless an intentional degassing vent gap (0.10 to 0.20 mm)
         is enforced by the fixture clamping tooling or dynamic elongated keyhole wobble degassing channels.
    6. PNEUMATIC BIW FIXTURE CLAMPING SYSTEM:
       - Redundant pneumatic toggle clamps with continuous line pressure sensing (nominal 6.0 bar [4.5 - 7.5 bar]).
       - Dual inductive proximity switches per clamp cylinder (fully clamped vs fully retracted).
       - High-precision LVDT sheet metal deflection sensors verifying gap clearance for zinc vapor degassing vents.
    7. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING ARCHITECTURE:
       - Triad 1: Fiber Laser Optical Power Sensors (Coaxial Photodiode, Integrating Sphere Calorimeter, DC Current Power).
       - Triad 2: Galvo Mirror Substrate Temperature Sensors (X-Galvo Thermistor, Y-Galvo Thermistor, Collimator Temp).
       - Triad 3: Coaxial OCT Keyhole Depth Measurement Triad (Interferometric Peak 1, Secondary Peak 2, Radiance Photodiode).
       - Triad 4: Fixture Pneumatic Clamping Pressure Transducers (Manifold Transducers A, B, and C).
       - Configurable discrepancy time thresholds and bumpless degradation from 3-channel normal to 2oo2 degraded mode.
    8. 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE SYSTEM OBSERVER (x[k+1] = A*x[k] + B*u[k]):
       - State Vector x = [x1: Keyhole Depth [um], x2: Melt Pool Surface Temp [deg C], x3: Galvo X Position [um],
                           x4: Galvo Y Position [um], x5: Dynamic Z-Focus Position [um], x6: Zinc Plume Pressure [bar],
                           x7: Bead Crown Width [um], x8: Optical Mirror Thermal Deflection [um]]^T.
       - Control Input Vector u = [u1: Laser Power Setpoint [kW], u2: Galvo X Torque [N*m], u3: Galvo Y Torque [N*m],
                                   u4: Dynamic Z Focus Motor Velocity [mm/s]]^T.
    9. UNROLLED RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8):
       - Quadratic cost minimization: sum_{k=0..7} [(x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k] + terminal P.
       - Projected Gradient Descent (PGD) unrolled across 8 prediction steps with box constraints and actuator slew limits.
   10. DETERMINISTIC 17-STAGE ANSI/ISA-TR88.00.02 (PackML) PRODUCTION FINITE STATE MACHINE:
       - Complete cycle orchestration: Stopped, Starting, Idle, Suspended, Suspending, Unsuspending, Execute, Stopping,
         Aborting, Aborted, Holding, Held, Unholding, Completing, Complete, Resetting, Clearing.
   11. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT SUITE:
       - 24 prioritized alarms with High-High (HH), High (H), Low (L), Low-Low (LL) thresholds, deadband hysteresis,
         debounce delay timers, priority escalation, and latching reset controls.
   12. ISO 13849-1 CATEGORY 4 / PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF):
       - Dual-channel cross-monitored interlocks for safety enclosure gates, laser optical wall sensors, light curtains,
         mechanical laser safety shutter position switches, and pneumatic dump valves with < 50 ms discrepancy trip.
   13. STATISTICAL PROCESS CONTROL (SPC) ENGINE:
       - Rolling 50-batch FIFO buffer tracking keyhole penetration depth [um], bead width [um], and energy dose [J/mm].
       - Real-time sample mean, sample variance, standard deviation, and capability metrics: Cp, Cpu, Cpl, and Cpk.
   14. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & DIAGNOSTICS REGISTERS:
       - Packed status, diagnostic, and alarm words mapped to industrial Ethernet Fieldbus (PROFINET / EtherCAT).
========================================================================================================================
*)
VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & OPERATOR CONTROLS ==================== *)
    bEnableSystem                       : BOOL;         (* Master system enable command from Line PLC [BOOL] *)
    bStartCycleCmd                      : BOOL;         (* Station cycle start pushbutton / supervisory trigger [BOOL] *)
    bStopCycleCmd                       : BOOL;         (* Controlled cycle stop command (finishes current seam) [BOOL] *)
    bEmergencyStopCmd                   : BOOL;         (* Emergency Stop command from HMI or safety bus [BOOL] *)
    bResetFaultCmd                      : BOOL;         (* Station master fault reset and alarm acknowledge [BOOL] *)
    bHoldCmd                            : BOOL;         (* Supervisory process hold command [BOOL] *)
    bUnholdCmd                          : BOOL;         (* Supervisory process unhold command [BOOL] *)
    bSuspendCmd                         : BOOL;         (* Starvation or downstream backpressure suspend command [BOOL] *)
    bUnsuspendCmd                       : BOOL;         (* Station resume from suspended state [BOOL] *)
    bManualModeSelect                   : BOOL;         (* Manual maintenance mode select [BOOL] *)
    bDryRunModeSelect                   : BOOL;         (* Dry-run test mode without laser emission [BOOL] *)
    bBypassSafetyInterlocks             : BOOL;         (* Maintenance authorized safety bypass with key switch [BOOL] *)
    bPurgeGasCmd                        : BOOL;         (* Manual crossjet and shielding gas purge command [BOOL] *)
    bTeachTrajectoryMode                : BOOL;         (* Scanner trajectory teach / calibration mode [BOOL] *)
    bCalibrationRoutineCmd              : BOOL;         (* Optical power calorimeter calibration routine trigger [BOOL] *)
    nRecipeID                           : DINT;         (* Active BIW welding recipe ID index (1..64) [DINT] *)
    nSeamTotalCount                     : DINT;         (* Total programmed weld seams for current BIW assembly [DINT] *)
    nActiveSeamIndex                    : DINT;         (* Current executing weld seam index (1..nSeamTotalCount) [DINT] *)
    tCycleTimeoutPreset                 : TIME;         (* Maximum permissible total station cycle time [ms] *)
    tGasPreFlowTime                     : TIME;         (* Shielding gas pre-flow dwell before laser ignition [ms] *)
    tGasPostFlowTime                    : TIME;         (* Shielding gas post-flow dwell after laser shutoff [ms] *)
    tShutterTransitionTimeout           : TIME;         (* Laser safety shutter mechanical motion timeout [ms] *)
    
    (* ==================== FIBER LASER SOURCE STATUS & SIGNALS ==================== *)
    bLaserPowerSupplyReady              : BOOL;         (* Fiber laser main high-voltage DC power supply ready [BOOL] *)
    bLaserDiodeModulesEnabled           : BOOL;         (* Fiber laser pump diode modules energized [BOOL] *)
    bLaserShutterOpenedFeedbackChA      : BOOL;         (* Mechanical laser safety shutter open feedback Channel A [BOOL] *)
    bLaserShutterOpenedFeedbackChB      : BOOL;         (* Mechanical laser safety shutter open feedback Channel B [BOOL] *)
    bLaserShutterClosedFeedbackChA     : BOOL;         (* Mechanical laser safety shutter closed feedback Channel A [BOOL] *)
    bLaserShutterClosedFeedbackChB     : BOOL;         (* Mechanical laser safety shutter closed feedback Channel B [BOOL] *)
    bLaserActiveFiberInterlockChA       : BOOL;         (* Process fiber continuity active interlock Channel A [BOOL] *)
    bLaserActiveFiberInterlockChB       : BOOL;         (* Process fiber continuity active interlock Channel B [BOOL] *)
    rLaserNominalPowerTarget            : REAL;         (* Programmed laser power setpoint target [kW] *)
    rLaserPowerRampRate                 : REAL;         (* Laser power up/down ramp slew rate [kW/s] *)
    rLaserPowerFeedforwardOffset        : REAL;         (* Dynamic feedforward offset for laser power [kW] *)
    rLaserBackReflectionRaw             : REAL;         (* Coaxial back-reflection photodetector reading [W] *)
    rLaserDiodeCurrentSupply            : REAL;         (* Total pump diode drive current [A] *)
    rLaserDiodeVoltageSupply            : REAL;         (* Main DC rail voltage across laser modules [V] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 1: LASER OPTICAL POWER ==================== *)
    rLaserPowerRaw_ChannelA             : REAL;         (* Coaxial optical photodiode laser power sensor [kW] *)
    rLaserPowerRaw_ChannelB             : REAL;         (* External integrating sphere calorimeter sensor [kW] *)
    rLaserPowerRaw_ChannelC             : REAL;         (* Internal laser power supply current-derived power [kW] *)
    bLaserPowerChA_HealthOK             : BOOL;         (* Laser power sensor Channel A hardware OK [BOOL] *)
    bLaserPowerChB_HealthOK             : BOOL;         (* Laser power sensor Channel B hardware OK [BOOL] *)
    bLaserPowerChC_HealthOK             : BOOL;         (* Laser power sensor Channel C hardware OK [BOOL] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 2: SCANNER TEMPERATURES ==================== *)
    rScannerMirrorTempRaw_ChannelA      : REAL;         (* Galvanometer X-mirror substrate thermistor temperature [deg C] *)
    rScannerMirrorTempRaw_ChannelB      : REAL;         (* Galvanometer Y-mirror substrate thermistor temperature [deg C] *)
    rScannerMirrorTempRaw_ChannelC      : REAL;         (* Dynamic collimator focus telescope housing temp [deg C] *)
    bScannerTempChA_HealthOK            : BOOL;         (* Scanner temperature sensor Channel A hardware OK [BOOL] *)
    bScannerTempChB_HealthOK            : BOOL;         (* Scanner temperature sensor Channel B hardware OK [BOOL] *)
    bScannerTempChC_HealthOK            : BOOL;         (* Scanner temperature sensor Channel C hardware OK [BOOL] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 3: COAXIAL OCT KEYHOLE DEPTH ==================== *)
    rOCTKeyholeDepthRaw_ChannelA        : REAL;         (* Spectral domain OCT primary interferometric peak depth [um] *)
    rOCTKeyholeDepthRaw_ChannelB        : REAL;         (* Spectral domain OCT secondary correlation peak depth [um] *)
    rOCTKeyholeDepthRaw_ChannelC        : REAL;         (* Coaxial radiance pyrometric derived keyhole depth [um] *)
    bOCTSensorChA_HealthOK              : BOOL;         (* OCT sensor Channel A spectrometer signal health OK [BOOL] *)
    bOCTSensorChB_HealthOK              : BOOL;         (* OCT sensor Channel B spectrometer signal health OK [BOOL] *)
    bOCTSensorChC_HealthOK              : BOOL;         (* OCT sensor Channel C spectrometer signal health OK [BOOL] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 4: FIXTURE CLAMPING PRESSURE ==================== *)
    rFixturePressureRaw_ChannelA        : REAL;         (* Pneumatic clamping manifold pressure transducer A [bar] *)
    rFixturePressureRaw_ChannelB        : REAL;         (* Pneumatic clamping manifold pressure transducer B [bar] *)
    rFixturePressureRaw_ChannelC        : REAL;         (* Pneumatic clamping manifold pressure transducer C [bar] *)
    bFixturePressureChA_HealthOK        : BOOL;         (* Pneumatic transducer A 4-20mA loop health OK [BOOL] *)
    bFixturePressureChB_HealthOK        : BOOL;         (* Pneumatic transducer B 4-20mA loop health OK [BOOL] *)
    bFixturePressureChC_HealthOK        : BOOL;         (* Pneumatic transducer C 4-20mA loop health OK [BOOL] *)
    
    (* ==================== REAL-TIME SEAM TRACKING & MACHINE VISION ==================== *)
    bSeamTrackingVisionReady            : BOOL;         (* High-speed laser seam tracking sensor online [BOOL] *)
    bSeamTrackingLocked                 : BOOL;         (* Vision system optical seam lock confirmed [BOOL] *)
    rSeamLateralOffsetX                 : REAL;         (* Real-time seam lateral tracking position error dx [um] *)
    rSeamVerticalOffsetY                : REAL;         (* Real-time seam normal height tracking error dy [um] *)
    rSeamGapWidthMeasured               : REAL;         (* Real-time joint gap width measured by vision [um] *)
    rSeamMismatchHeight                 : REAL;         (* Measured sheet metal edge mismatch / step height [um] *)
    rSeamTangentAngleRad                : REAL;         (* Local weld seam tangent angle relative to scan field [rad] *)
    rRobotFlangeVelocityActual          : REAL;         (* Tool center point forward velocity of industrial robot [mm/s] *)
    
    (* ==================== GALVO SCANNER HEAD SERVO FEEDBACK ==================== *)
    rGalvoXPosActual                    : REAL;         (* High-resolution optical encoder galvo X mirror angle [mrad] *)
    rGalvoYPosActual                    : REAL;         (* High-resolution optical encoder galvo Y mirror angle [mrad] *)
    rGalvoZPosActual                    : REAL;         (* Dynamic collimator linear focus encoder position [um] *)
    rGalvoXCurrentFeedback              : REAL;         (* Galvanometer motor X coil current feedback [A] *)
    rGalvoYCurrentFeedback              : REAL;         (* Galvanometer motor Y coil current feedback [A] *)
    rGalvoZCurrentFeedback              : REAL;         (* Dynamic focus linear motor drive current [A] *)
    bGalvoXServoReady                   : BOOL;         (* Galvanometer X servo driver power stage healthy [BOOL] *)
    bGalvoYServoReady                   : BOOL;         (* Galvanometer Y servo driver power stage healthy [BOOL] *)
    bGalvoZServoReady                   : BOOL;         (* Dynamic focus Z servo driver healthy [BOOL] *)
    
    (* ==================== DYNAMIC WOBBLE TRAJECTORY PARAMETERS ==================== *)
    nWobblePatternMode                  : DINT;         (* Wobble geometry mode: 0=Off, 1=Circle, 2=Ellipse, 3=Fig8, 4=Transverse [DINT] *)
    rWobbleFrequencyTarget              : REAL;         (* Beam oscillation wobble frequency [Hz] *)
    rWobbleAmplitudeLongitudinal        : REAL;         (* Longitudinal oscillation amplitude along weld seam [um] *)
    rWobbleAmplitudeTransverse          : REAL;         (* Transverse oscillation amplitude across weld seam [um] *)
    rWobbleRotationAngleRad             : REAL;         (* Coordinate rotation angle for wobble ellipse [rad] *)
    rWobbleGapGainFactor                : REAL;         (* Dynamic amplitude scaling gain per um of seam gap [um/um] *)
    
    (* ==================== CHILLER & OPTICS COOLING AUXILIARY ==================== *)
    rChillerCoolantTempSupply           : REAL;         (* Laser and scanner optics coolant supply temperature [deg C] *)
    rChillerCoolantTempReturn           : REAL;         (* Laser cavity cooling water return temperature [deg C] *)
    rChillerCoolantFlowRate             : REAL;         (* Primary deionized cooling water loop volumetric flow [l/min] *)
    rChillerCoolantPressure             : REAL;         (* Coolant delivery line gauge pressure [bar] *)
    rCrossjetShieldingGasPressure       : REAL;         (* High-velocity air knife crossjet supply pressure [bar] *)
    rShieldingGasFlowRate               : REAL;         (* Coaxial protective shielding gas volumetric flow [l/min] *)
    rProtectiveWindowCleanliness        : REAL;         (* Diffused laser scatter monitor for window contamination [%] *)
    
    (* ==================== BIW FIXTURE CLAMPING SENSORS ==================== *)
    bFixtureAllClampsClosedChA          : BOOL;         (* Safety circuit Channel A: all toggle clamps closed [BOOL] *)
    bFixtureAllClampsClosedChB          : BOOL;         (* Safety circuit Channel B: all toggle clamps closed [BOOL] *)
    bFixturePartPresentSensor1          : BOOL;         (* Inductive part nest seat sensor 1 (inner panel) [BOOL] *)
    bFixturePartPresentSensor2          : BOOL;         (* Inductive part nest seat sensor 2 (outer panel) [BOOL] *)
    rFixtureDegassingVentGapLVDT        : REAL;         (* LVDT measuring enforced zinc degassing vent gap [um] *)
    
    (* ==================== ISO 13849-1 CAT 4 / PL e SAFETY INTERLOCKS ==================== *)
    bSafetyGateClosedInterlockChA       : BOOL;         (* Laser enclosure perimeter safety gate interlock Channel A [BOOL] *)
    bSafetyGateClosedInterlockChB       : BOOL;         (* Laser enclosure perimeter safety gate interlock Channel B [BOOL] *)
    bSafetyLightCurtainClearChA         : BOOL;         (* Enclosure part load/unload optical safety curtain Channel A [BOOL] *)
    bSafetyLightCurtainClearChB         : BOOL;         (* Enclosure part load/unload optical safety curtain Channel B [BOOL] *)
    bLaserActiveGuardWallHealthyChA     : BOOL;         (* Enclosure active laser-detecting wall sensor Channel A [BOOL] *)
    bLaserActiveGuardWallHealthyChB     : BOOL;         (* Enclosure active laser-detecting wall sensor Channel B [BOOL] *)
    bSafetyPneumaticDumpValveFeedbackChA: BOOL;         (* Pneumatic safety dump valve spool position Channel A [BOOL] *)
    bSafetyPneumaticDumpValveFeedbackChB: BOOL;         (* Pneumatic safety dump valve spool position Channel B [BOOL] *)
    bSafetyContactorFeedbackChA         : BOOL;         (* Master safety power contactor auxiliary contact Channel A [BOOL] *)
    bSafetyContactorFeedbackChB         : BOOL;         (* Master safety power contactor auxiliary contact Channel B [BOOL] *)
    bSafetyManualResetPushbutton        : BOOL;         (* Physical safety relay reset momentary pushbutton [BOOL] *)
END_VAR
VAR_OUTPUT
    (* ==================== SYSTEM STATUS & PACKML FINITE STATE MACHINE ==================== *)
    bSystemReady                        : BOOL;         (* Remote laser welding cell ready for automatic cycle [BOOL] *)
    bSystemActive                       : BOOL;         (* Remote laser welding cell currently processing seam [BOOL] *)
    bSystemFaultActive                  : BOOL;         (* Master station fault active, safety or process trip [BOOL] *)
    bSystemWarningActive                : BOOL;         (* Non-tripping process warning active [BOOL] *)
    nPackMLStateCurrent                 : DINT;         (* Active PackML state index (0..17) [DINT] *)
    sPackMLStateName                    : STRING(32);   (* Textual description of active PackML state [STRING] *)
    nActiveStepInState                  : DINT;         (* Sub-sequence step index within current PackML state [DINT] *)
    tStateElapsedTime                   : TIME;         (* Time elapsed in active PackML state [ms] *)
    bCycleCompleteSignal                : BOOL;         (* All programmed seams completed successfully [BOOL] *)
    rTotalCycleTimeActual               : REAL;         (* Measured total elapsed cycle time for BIW assembly [s] *)
    
    (* ==================== FIBER LASER SOURCE COMMAND OUTPUTS ==================== *)
    bLaserEmissionEnableCmd             : BOOL;         (* Fiber laser optical emission gate enable command [BOOL] *)
    bLaserAimingBeamEnableCmd           : BOOL;         (* Visible red (650 nm) pilot aiming diode enable [BOOL] *)
    bLaserSafetyShutterOpenCmd          : BOOL;         (* Dual-channel motorized safety shutter open command [BOOL] *)
    bLaserModulationGatePulse           : BOOL;         (* Fast hardware emission pulse modulation gate [BOOL] *)
    rLaserPowerAnalogCommand            : REAL;         (* Fiber laser output power setpoint command [kW] *)
    rLaserPowerAnalogVoltageCmd         : REAL;         (* Analog voltage to laser power supply [0.0..10.0 V] [V] *)
    rLaserEnergyTotalAccumulated        : REAL;         (* Total optical energy delivered during current seam [kJ] *)
    
    (* ==================== 3D GALVANOMETER SCANNER DRIVE COMMANDS ==================== *)
    bGalvoDrivePowerEnable              : BOOL;         (* Power stage enable for galvanometer servo amplifiers [BOOL] *)
    rGalvoXPositionCommand              : REAL;         (* Scanner mirror X angular position command [mrad] *)
    rGalvoYPositionCommand              : REAL;         (* Scanner mirror Y angular position command [mrad] *)
    rGalvoZFocusPositionCommand         : REAL;         (* Dynamic collimator Z-axis linear focus command [um] *)
    rGalvoXVelocityCommand              : REAL;         (* Commanded angular velocity for mirror X [mrad/s] *)
    rGalvoYVelocityCommand              : REAL;         (* Commanded angular velocity for mirror Y [mrad/s] *)
    rGalvoZVelocityCommand              : REAL;         (* Commanded linear velocity for dynamic focus [mm/s] *)
    nGalvoXCommandRawCounts             : DINT;         (* 16-bit integer drive command for X-axis galvo [-32768..32767] [counts] *)
    nGalvoYCommandRawCounts             : DINT;         (* 16-bit integer drive command for Y-axis galvo [-32768..32767] [counts] *)
    
    (* ==================== 2oo3 TMR VOTED PROCESS SENSOR VALUES ==================== *)
    rVotedLaserPowerKW                  : REAL;         (* 2oo3 TMR voted actual laser optical power [kW] *)
    rVotedScannerMirrorTempDegC         : REAL;         (* 2oo3 TMR voted scanner optics temperature [deg C] *)
    rVotedOCTKeyholeDepthUM             : REAL;         (* 2oo3 TMR voted coaxial keyhole vapor depth [um] *)
    rVotedFixturePressureBar            : REAL;         (* 2oo3 TMR voted pneumatic clamping manifold pressure [bar] *)
    bTMR_Triad1_DegradedMode            : BOOL;         (* Triad 1 (Laser Power) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_Triad2_DegradedMode            : BOOL;         (* Triad 2 (Scanner Temp) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_Triad3_DegradedMode            : BOOL;         (* Triad 3 (OCT Depth) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_Triad4_DegradedMode            : BOOL;         (* Triad 4 (Fixture Press) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_DiscrepancyTripActive          : BOOL;         (* Sensor discrepancy exceeded allowable window, trip [BOOL] *)
    
    (* ==================== CYBER-PHYSICAL STATE ESTIMATES & MPC SIGNALS ==================== *)
    rEstimatedKeyholeDepthUM            : REAL;         (* State x1: Cyber-physical estimated keyhole depth [um] *)
    rEstimatedMeltPoolTempDegC          : REAL;         (* State x2: Cyber-physical estimated melt pool temp [deg C] *)
    rEstimatedGalvoXPosUM               : REAL;         (* State x3: State-space estimated galvo X spot pos [um] *)
    rEstimatedGalvoYPosUM               : REAL;         (* State x4: State-space estimated galvo Y spot pos [um] *)
    rEstimatedZFocusPosUM               : REAL;         (* State x5: State-space dynamic beam waist pos [um] *)
    rEstimatedZincPlumePressureBar      : REAL;         (* State x6: Estimated zinc vapor cavity pressure [bar] *)
    rEstimatedBeadCrownWidthUM          : REAL;         (* State x7: Estimated solidified weld bead width [um] *)
    rEstimatedThermalDeflectionUM       : REAL;         (* State x8: Estimated optic thermal lens shift [um] *)
    rMPC_LaserPowerOptimalKW            : REAL;         (* MPC receding horizon computed optimal power [kW] *)
    rMPC_GalvoTorqueOptimalX            : REAL;         (* MPC optimal drive torque for X galvo [N*m] *)
    rMPC_GalvoTorqueOptimalY            : REAL;         (* MPC optimal drive torque for Y galvo [N*m] *)
    rMPC_CostFunctionMinimum            : REAL;         (* Quadratic optimization cost function value [J] *)
    
    (* ==================== DYNAMIC WOBBLE & SEAM SYNTHESIS STATUS ==================== *)
    bWobbleGeneratorActive              : BOOL;         (* Dynamic beam oscillation currently modulating [BOOL] *)
    rWobbleActualFreqHz                 : REAL;         (* Actual oscillating frequency of wobble beam [Hz] *)
    rWobbleInstantOffsetUM_X            : REAL;         (* Instantaneous superimposed wobble deflection X [um] *)
    rWobbleInstantOffsetUM_Y            : REAL;         (* Instantaneous superimposed wobble deflection Y [um] *)
    rEffectiveLinearHeatInput           : REAL;         (* Computed weld linear heat input H = P / V_weld [J/mm] *)
    
    (* ==================== FIXTURE & AUXILIARY ACTUATOR CONTROLS ==================== *)
    bFixtureClampSolenoidEnergized      : BOOL;         (* Main pneumatic clamping solenoid valve command [BOOL] *)
    bFixtureUnclampSolenoidEnergized    : BOOL;         (* Main pneumatic unclamping solenoid valve command [BOOL] *)
    bCrossjetAirKnifeSolenoidCmd        : BOOL;         (* High-pressure crossjet air knife solenoid command [BOOL] *)
    bShieldingGasSupplySolenoidCmd      : BOOL;         (* Shielding gas flow control solenoid command [BOOL] *)
    bChillerCoolantLoopBoosterPumpCmd   : BOOL;         (* Auxiliary chiller loop booster pump run command [BOOL] *)
    bFumeExtractionDuctDamperCmd        : BOOL;         (* Zinc vapor fume extraction duct damper command [BOOL] *)
    
    (* ==================== STATISTICAL PROCESS CONTROL (SPC) METRICS ==================== *)
    rSPC_KeyholeDepthMeanUM             : REAL;         (* 50-batch rolling sample mean keyhole depth [um] *)
    rSPC_KeyholeDepthStdDevUM           : REAL;         (* 50-batch rolling sample standard deviation depth [um] *)
    rSPC_KeyholeDepthCp                 : REAL;         (* Process capability index Cp for penetration depth [-] *)
    rSPC_KeyholeDepthCpk                : REAL;         (* Process capability index Cpk for penetration depth [-] *)
    rSPC_BeadWidthMeanUM                : REAL;         (* 50-batch rolling sample mean weld bead width [um] *)
    rSPC_BeadWidthCpk                   : REAL;         (* Process capability index Cpk for weld bead width [-] *)
    bSPC_ProcessCapabilityAlert         : BOOL;         (* Process capability alert (Cpk < 1.33) [BOOL] *)
    bSPC_WesternElectricViolation       : BOOL;         (* Statistical process control rule violation detected [BOOL] *)
    
    (* ==================== ISO 13849-1 CAT 4 / PL e SAFETY STATUS ==================== *)
    bSafetySystemHealthy                : BOOL;         (* Safety category 4 PL e dual-channel system healthy [BOOL] *)
    bSafetyTorqueOff_STO_Active         : BOOL;         (* Safe Torque Off commanded to scanner drives [BOOL] *)
    bLaserSafetyInterlockTripped        : BOOL;         (* Hardware safety circuit de-energized, laser disabled [BOOL] *)
    bSafetyDiscrepancyError             : BOOL;         (* Dual-channel input discrepancy timeout exceeded [BOOL] *)
    
    (* ==================== BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS ==================== *)
    dwStatusRegister1                   : DWORD;        (* 32-bit packed system operational status word 1 [DWORD] *)
    dwStatusRegister2                   : DWORD;        (* 32-bit packed subsystem status word 2 [DWORD] *)
    dwAlarmRegister1                    : DWORD;        (* 32-bit packed alarm status word 1 (Alarms 1..16) [DWORD] *)
    dwAlarmRegister2                    : DWORD;        (* 32-bit packed alarm status word 2 (Alarms 17..24) [DWORD] *)
    dwDiagnosticSafetyRegister          : DWORD;        (* 32-bit packed safety diagnostic register [DWORD] *)
END_VAR
VAR
    (* ==================== SYSTEM TIME & EXECUTION CADENCE VARIABLES ==================== *)
    dtScanPeriodSeconds                 : REAL := 0.001; (* Base PLC scan cycle time dt = 1.0 ms [s] *)
    nCycleLoopCounter                   : DINT := 0;    (* Master deterministic scan loop execution counter [-] *)
    tCurrentSystemTime                  : TIME := T#0S; (* Continuous system time accumulator [ms] *)
    
    (* ==================== 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE MATRICES ==================== *)
    (* State Vector x: [1:KeyholeDepth, 2:MeltTemp, 3:GalvoX, 4:GalvoY, 5:FocusZ, 6:ZincPress, 7:BeadWidth, 8:OpticThShift] *)
    A_mat                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix 8x8 *)
    B_mat                               : ARRAY[1..8, 1..4] OF REAL; (* Input coupling matrix 8x4 *)
    C_mat                               : ARRAY[1..4, 1..8] OF REAL; (* Output observation matrix 4x8 *)
    D_mat                               : ARRAY[1..4, 1..4] OF REAL; (* Feedthrough direct transmission matrix 4x4 *)
    L_obs                               : ARRAY[1..8, 1..4] OF REAL; (* Luenberger / Kalman observer gain matrix 8x4 *)
    x_state                             : ARRAY[1..8] OF REAL;       (* Current estimated cyber-physical state vector *)
    x_state_next                        : ARRAY[1..8] OF REAL;       (* Next step propagated state vector *)
    y_obs_actual                        : ARRAY[1..4] OF REAL;       (* Measured output vector from voted sensors *)
    y_obs_estimated                     : ARRAY[1..4] OF REAL;       (* Model-predicted output vector *)
    u_input                             : ARRAY[1..4] OF REAL;       (* Control input vector [u1:P_laser, u2:Tau_x, u3:Tau_y, u4:V_z] *)
    bStateSpaceInitialized              : BOOL := FALSE;             (* State-space matrices initialized flag *)
    
    (* ==================== RECEDING-HORIZON MPC MATRICES & UNROLLED HORIZON N=8 ==================== *)
    Q_diag                              : ARRAY[1..8] OF REAL;       (* State error quadratic penalty diagonal weights *)
    R_diag                              : ARRAY[1..4] OF REAL;       (* Control effort quadratic penalty diagonal weights *)
    S_diag                              : ARRAY[1..4] OF REAL;       (* Actuator slew rate penalty diagonal weights *)
    P_terminal                          : ARRAY[1..8] OF REAL;       (* Terminal cost quadratic penalty diagonal weights *)
    x_target                            : ARRAY[1..8] OF REAL;       (* Target setpoint reference state vector *)
    (* Prediction horizon state trajectories X[0..8, 1..8] *)
    mpc_X_step0                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=0 *)
    mpc_X_step1                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=1 *)
    mpc_X_step2                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=2 *)
    mpc_X_step3                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=3 *)
    mpc_X_step4                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=4 *)
    mpc_X_step5                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=5 *)
    mpc_X_step6                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=6 *)
    mpc_X_step7                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=7 *)
    mpc_X_step8                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=8 *)
    (* Prediction horizon control trajectories U[0..7, 1..4] *)
    mpc_U_step0                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=0 *)
    mpc_GradU_step0                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=0 *)
    mpc_U_step1                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=1 *)
    mpc_GradU_step1                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=1 *)
    mpc_U_step2                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=2 *)
    mpc_GradU_step2                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=2 *)
    mpc_U_step3                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=3 *)
    mpc_GradU_step3                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=3 *)
    mpc_U_step4                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=4 *)
    mpc_GradU_step4                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=4 *)
    mpc_U_step5                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=5 *)
    mpc_GradU_step5                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=5 *)
    mpc_U_step6                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=6 *)
    mpc_GradU_step6                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=6 *)
    mpc_U_step7                        : ARRAY[1..4] OF REAL;       (* Commanded control vector at horizon step k=7 *)
    mpc_GradU_step7                    : ARRAY[1..4] OF REAL;       (* Cost gradient vector at horizon step k=7 *)
    (* Adjoint costate / lagrange multiplier trajectories Lambda[0..8, 1..8] *)
    mpc_Lambda_step0                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=0 *)
    mpc_Lambda_step1                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=1 *)
    mpc_Lambda_step2                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=2 *)
    mpc_Lambda_step3                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=3 *)
    mpc_Lambda_step4                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=4 *)
    mpc_Lambda_step5                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=5 *)
    mpc_Lambda_step6                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=6 *)
    mpc_Lambda_step7                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=7 *)
    mpc_Lambda_step8                   : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=8 *)
    rMPC_StepSizeAlpha                  : REAL := 0.015;             (* Projected gradient descent step size alpha *)
    rMPC_TotalPredictedCost             : REAL := 0.0;               (* Accumulated quadratic cost across horizon *)
    
    (* ==================== 2oo3 TMR VOTING DATA STRUCTURES (4 TRIADS) ==================== *)
    (* Triad 1: Fiber Laser Optical Power [kW] *)
    rTMR1_DiffAB                        : REAL := 0.0;               (* Discrepancy absolute difference |A - B| [kW] *)
    rTMR1_DiffBC                        : REAL := 0.0;               (* Discrepancy absolute difference |B - C| [kW] *)
    rTMR1_DiffCA                        : REAL := 0.0;               (* Discrepancy absolute difference |C - A| [kW] *)
    rTMR1_DiscrepancyThreshold          : REAL := 0.40;              (* Maximum allowable discrepancy between channels [kW] *)
    tTMR1_DiscrepancyTimer              : TIME := T#0S;              (* Discrepancy persistence dwell timer [ms] *)
    tTMR1_DiscrepancyMaxTolerance       : TIME := T#50MS;            (* Maximum allowable discrepancy duration [ms] *)
    bTMR1_ChannelAFault                 : BOOL := FALSE;             (* Channel A persistent deviation fault [BOOL] *)
    bTMR1_ChannelBFault                 : BOOL := FALSE;             (* Channel B persistent deviation fault [BOOL] *)
    bTMR1_ChannelCFault                 : BOOL := FALSE;             (* Channel C persistent deviation fault [BOOL] *)
    nTMR1_ActiveHealthyChannels         : DINT := 3;                 (* Count of healthy online channels (1..3) *)
    rTMR1_VotedValueFiltered            : REAL := 0.0;               (* Bumpless low-pass filtered voted power [kW] *)
    
    (* Triad 2: Galvo Mirror Temperature [deg C] *)
    rTMR2_DiffAB                        : REAL := 0.0;               (* Discrepancy absolute difference |A - B| [deg C] *)
    rTMR2_DiffBC                        : REAL := 0.0;               (* Discrepancy absolute difference |B - C| [deg C] *)
    rTMR2_DiffCA                        : REAL := 0.0;               (* Discrepancy absolute difference |C - A| [deg C] *)
    rTMR2_DiscrepancyThreshold          : REAL := 5.0;               (* Maximum allowable discrepancy threshold [deg C] *)
    tTMR2_DiscrepancyTimer              : TIME := T#0S;              (* Discrepancy persistence dwell timer [ms] *)
    tTMR2_DiscrepancyMaxTolerance       : TIME := T#200MS;           (* Maximum allowable discrepancy duration [ms] *)
    bTMR2_ChannelAFault                 : BOOL := FALSE;             (* Channel A persistent deviation fault [BOOL] *)
    bTMR2_ChannelBFault                 : BOOL := FALSE;             (* Channel B persistent deviation fault [BOOL] *)
    bTMR2_ChannelCFault                 : BOOL := FALSE;             (* Channel C persistent deviation fault [BOOL] *)
    nTMR2_ActiveHealthyChannels         : DINT := 3;                 (* Count of healthy online channels (1..3) *)
    rTMR2_VotedValueFiltered            : REAL := 25.0;              (* Bumpless low-pass filtered voted temp [deg C] *)
    
    (* Triad 3: Coaxial OCT Keyhole Depth [um] *)
    rTMR3_DiffAB                        : REAL := 0.0;               (* Discrepancy absolute difference |A - B| [um] *)
    rTMR3_DiffBC                        : REAL := 0.0;               (* Discrepancy absolute difference |B - C| [um] *)
    rTMR3_DiffCA                        : REAL := 0.0;               (* Discrepancy absolute difference |C - A| [um] *)
    rTMR3_DiscrepancyThreshold          : REAL := 150.0;             (* Maximum allowable discrepancy threshold [um] *)
    tTMR3_DiscrepancyTimer              : TIME := T#0S;              (* Discrepancy persistence dwell timer [ms] *)
    tTMR3_DiscrepancyMaxTolerance       : TIME := T#30MS;            (* Maximum allowable discrepancy duration [ms] *)
    bTMR3_ChannelAFault                 : BOOL := FALSE;             (* Channel A persistent deviation fault [BOOL] *)
    bTMR3_ChannelBFault                 : BOOL := FALSE;             (* Channel B persistent deviation fault [BOOL] *)
    bTMR3_ChannelCFault                 : BOOL := FALSE;             (* Channel C persistent deviation fault [BOOL] *)
    nTMR3_ActiveHealthyChannels         : DINT := 3;                 (* Count of healthy online channels (1..3) *)
    rTMR3_VotedValueFiltered            : REAL := 0.0;               (* Bumpless low-pass filtered voted depth [um] *)
    
    (* Triad 4: Fixture Pneumatic Clamping Pressure [bar] *)
    rTMR4_DiffAB                        : REAL := 0.0;               (* Discrepancy absolute difference |A - B| [bar] *)
    rTMR4_DiffBC                        : REAL := 0.0;               (* Discrepancy absolute difference |B - C| [bar] *)
    rTMR4_DiffCA                        : REAL := 0.0;               (* Discrepancy absolute difference |C - A| [bar] *)
    rTMR4_DiscrepancyThreshold          : REAL := 0.50;              (* Maximum allowable discrepancy threshold [bar] *)
    tTMR4_DiscrepancyTimer              : TIME := T#0S;              (* Discrepancy persistence dwell timer [ms] *)
    tTMR4_DiscrepancyMaxTolerance       : TIME := T#100MS;           (* Maximum allowable discrepancy duration [ms] *)
    bTMR4_ChannelAFault                 : BOOL := FALSE;             (* Channel A persistent deviation fault [BOOL] *)
    bTMR4_ChannelBFault                 : BOOL := FALSE;             (* Channel B persistent deviation fault [BOOL] *)
    bTMR4_ChannelCFault                 : BOOL := FALSE;             (* Channel C persistent deviation fault [BOOL] *)
    nTMR4_ActiveHealthyChannels         : DINT := 3;                 (* Count of healthy online channels (1..3) *)
    rTMR4_VotedValueFiltered            : REAL := 6.0;               (* Bumpless low-pass filtered voted pressure [bar] *)
    
    (* ==================== DYNAMIC WOBBLE GENERATOR INTERNAL REGISTERS ==================== *)
    rWobblePhaseAngleRad                : REAL := 0.0;               (* Instantaneous wobble phase accumulator [rad] *)
    rWobbleSinVal                       : REAL := 0.0;               (* Evaluated sine component via Taylor expansion *)
    rWobbleCosVal                       : REAL := 1.0;               (* Evaluated cosine component via Taylor expansion *)
    rWobbleSin2Val                      : REAL := 0.0;               (* Evaluated double-frequency sine for Figure-8 *)
    rWobbleCos2Val                      : REAL := 1.0;               (* Evaluated double-frequency cosine for Figure-8 *)
    rWobbleModulatedAmplitudeX          : REAL := 0.0;               (* Dynamically gap-compensated amplitude X [um] *)
    rWobbleModulatedAmplitudeY          : REAL := 0.0;               (* Dynamically gap-compensated amplitude Y [um] *)
    
    (* ==================== 17-STAGE PackML FINITE STATE MACHINE REGISTERS ==================== *)
    nPackMLStatePrevious                : DINT := 0;                 (* Previous PackML state before transition *)
    bStateEntryExecuted                 : BOOL := FALSE;             (* One-shot edge flag for state entry actions *)
    tStateDwellTimer                    : TIME := T#0S;              (* General dwell timer inside current state *)
    tPurgeTimer                         : TIME := T#0S;              (* Pre-weld shielding gas purge timer *)
    tPostWeldCoolingTimer               : TIME := T#0S;              (* Post-weld shielding gas solidification timer *)
    tLaserShutterTimer                  : TIME := T#0S;              (* Shutter motion feedback timeout timer *)
    bSeamWeldCompletedInternal          : BOOL := FALSE;             (* Current seam execution complete trigger *)
    
    (* ==================== ANSI/ISA-18.2 MULTI-TIER ALARM REGISTERS (24 ALARMS) ==================== *)
    bAlarm_01_TripLatched                : BOOL := FALSE;             (* Alarm 01 persistent trip latch [BOOL] *)
    bAlarm_01_Unack                      : BOOL := FALSE;             (* Alarm 01 unacknowledged flag [BOOL] *)
    tAlarm_01_DebounceTimer              : TIME := T#0S;              (* Alarm 01 on-delay debounce timer [ms] *)
    nAlarm_01_TripCounter                : DINT := 0;                 (* Alarm 01 historical trip counter [-] *)
    bAlarm_02_TripLatched                : BOOL := FALSE;             (* Alarm 02 persistent trip latch [BOOL] *)
    bAlarm_02_Unack                      : BOOL := FALSE;             (* Alarm 02 unacknowledged flag [BOOL] *)
    tAlarm_02_DebounceTimer              : TIME := T#0S;              (* Alarm 02 on-delay debounce timer [ms] *)
    nAlarm_02_TripCounter                : DINT := 0;                 (* Alarm 02 historical trip counter [-] *)
    bAlarm_03_TripLatched                : BOOL := FALSE;             (* Alarm 03 persistent trip latch [BOOL] *)
    bAlarm_03_Unack                      : BOOL := FALSE;             (* Alarm 03 unacknowledged flag [BOOL] *)
    tAlarm_03_DebounceTimer              : TIME := T#0S;              (* Alarm 03 on-delay debounce timer [ms] *)
    nAlarm_03_TripCounter                : DINT := 0;                 (* Alarm 03 historical trip counter [-] *)
    bAlarm_04_TripLatched                : BOOL := FALSE;             (* Alarm 04 persistent trip latch [BOOL] *)
    bAlarm_04_Unack                      : BOOL := FALSE;             (* Alarm 04 unacknowledged flag [BOOL] *)
    tAlarm_04_DebounceTimer              : TIME := T#0S;              (* Alarm 04 on-delay debounce timer [ms] *)
    nAlarm_04_TripCounter                : DINT := 0;                 (* Alarm 04 historical trip counter [-] *)
    bAlarm_05_TripLatched                : BOOL := FALSE;             (* Alarm 05 persistent trip latch [BOOL] *)
    bAlarm_05_Unack                      : BOOL := FALSE;             (* Alarm 05 unacknowledged flag [BOOL] *)
    tAlarm_05_DebounceTimer              : TIME := T#0S;              (* Alarm 05 on-delay debounce timer [ms] *)
    nAlarm_05_TripCounter                : DINT := 0;                 (* Alarm 05 historical trip counter [-] *)
    bAlarm_06_TripLatched                : BOOL := FALSE;             (* Alarm 06 persistent trip latch [BOOL] *)
    bAlarm_06_Unack                      : BOOL := FALSE;             (* Alarm 06 unacknowledged flag [BOOL] *)
    tAlarm_06_DebounceTimer              : TIME := T#0S;              (* Alarm 06 on-delay debounce timer [ms] *)
    nAlarm_06_TripCounter                : DINT := 0;                 (* Alarm 06 historical trip counter [-] *)
    bAlarm_07_TripLatched                : BOOL := FALSE;             (* Alarm 07 persistent trip latch [BOOL] *)
    bAlarm_07_Unack                      : BOOL := FALSE;             (* Alarm 07 unacknowledged flag [BOOL] *)
    tAlarm_07_DebounceTimer              : TIME := T#0S;              (* Alarm 07 on-delay debounce timer [ms] *)
    nAlarm_07_TripCounter                : DINT := 0;                 (* Alarm 07 historical trip counter [-] *)
    bAlarm_08_TripLatched                : BOOL := FALSE;             (* Alarm 08 persistent trip latch [BOOL] *)
    bAlarm_08_Unack                      : BOOL := FALSE;             (* Alarm 08 unacknowledged flag [BOOL] *)
    tAlarm_08_DebounceTimer              : TIME := T#0S;              (* Alarm 08 on-delay debounce timer [ms] *)
    nAlarm_08_TripCounter                : DINT := 0;                 (* Alarm 08 historical trip counter [-] *)
    bAlarm_09_TripLatched                : BOOL := FALSE;             (* Alarm 09 persistent trip latch [BOOL] *)
    bAlarm_09_Unack                      : BOOL := FALSE;             (* Alarm 09 unacknowledged flag [BOOL] *)
    tAlarm_09_DebounceTimer              : TIME := T#0S;              (* Alarm 09 on-delay debounce timer [ms] *)
    nAlarm_09_TripCounter                : DINT := 0;                 (* Alarm 09 historical trip counter [-] *)
    bAlarm_10_TripLatched                : BOOL := FALSE;             (* Alarm 10 persistent trip latch [BOOL] *)
    bAlarm_10_Unack                      : BOOL := FALSE;             (* Alarm 10 unacknowledged flag [BOOL] *)
    tAlarm_10_DebounceTimer              : TIME := T#0S;              (* Alarm 10 on-delay debounce timer [ms] *)
    nAlarm_10_TripCounter                : DINT := 0;                 (* Alarm 10 historical trip counter [-] *)
    bAlarm_11_TripLatched                : BOOL := FALSE;             (* Alarm 11 persistent trip latch [BOOL] *)
    bAlarm_11_Unack                      : BOOL := FALSE;             (* Alarm 11 unacknowledged flag [BOOL] *)
    tAlarm_11_DebounceTimer              : TIME := T#0S;              (* Alarm 11 on-delay debounce timer [ms] *)
    nAlarm_11_TripCounter                : DINT := 0;                 (* Alarm 11 historical trip counter [-] *)
    bAlarm_12_TripLatched                : BOOL := FALSE;             (* Alarm 12 persistent trip latch [BOOL] *)
    bAlarm_12_Unack                      : BOOL := FALSE;             (* Alarm 12 unacknowledged flag [BOOL] *)
    tAlarm_12_DebounceTimer              : TIME := T#0S;              (* Alarm 12 on-delay debounce timer [ms] *)
    nAlarm_12_TripCounter                : DINT := 0;                 (* Alarm 12 historical trip counter [-] *)
    bAlarm_13_TripLatched                : BOOL := FALSE;             (* Alarm 13 persistent trip latch [BOOL] *)
    bAlarm_13_Unack                      : BOOL := FALSE;             (* Alarm 13 unacknowledged flag [BOOL] *)
    tAlarm_13_DebounceTimer              : TIME := T#0S;              (* Alarm 13 on-delay debounce timer [ms] *)
    nAlarm_13_TripCounter                : DINT := 0;                 (* Alarm 13 historical trip counter [-] *)
    bAlarm_14_TripLatched                : BOOL := FALSE;             (* Alarm 14 persistent trip latch [BOOL] *)
    bAlarm_14_Unack                      : BOOL := FALSE;             (* Alarm 14 unacknowledged flag [BOOL] *)
    tAlarm_14_DebounceTimer              : TIME := T#0S;              (* Alarm 14 on-delay debounce timer [ms] *)
    nAlarm_14_TripCounter                : DINT := 0;                 (* Alarm 14 historical trip counter [-] *)
    bAlarm_15_TripLatched                : BOOL := FALSE;             (* Alarm 15 persistent trip latch [BOOL] *)
    bAlarm_15_Unack                      : BOOL := FALSE;             (* Alarm 15 unacknowledged flag [BOOL] *)
    tAlarm_15_DebounceTimer              : TIME := T#0S;              (* Alarm 15 on-delay debounce timer [ms] *)
    nAlarm_15_TripCounter                : DINT := 0;                 (* Alarm 15 historical trip counter [-] *)
    bAlarm_16_TripLatched                : BOOL := FALSE;             (* Alarm 16 persistent trip latch [BOOL] *)
    bAlarm_16_Unack                      : BOOL := FALSE;             (* Alarm 16 unacknowledged flag [BOOL] *)
    tAlarm_16_DebounceTimer              : TIME := T#0S;              (* Alarm 16 on-delay debounce timer [ms] *)
    nAlarm_16_TripCounter                : DINT := 0;                 (* Alarm 16 historical trip counter [-] *)
    bAlarm_17_TripLatched                : BOOL := FALSE;             (* Alarm 17 persistent trip latch [BOOL] *)
    bAlarm_17_Unack                      : BOOL := FALSE;             (* Alarm 17 unacknowledged flag [BOOL] *)
    tAlarm_17_DebounceTimer              : TIME := T#0S;              (* Alarm 17 on-delay debounce timer [ms] *)
    nAlarm_17_TripCounter                : DINT := 0;                 (* Alarm 17 historical trip counter [-] *)
    bAlarm_18_TripLatched                : BOOL := FALSE;             (* Alarm 18 persistent trip latch [BOOL] *)
    bAlarm_18_Unack                      : BOOL := FALSE;             (* Alarm 18 unacknowledged flag [BOOL] *)
    tAlarm_18_DebounceTimer              : TIME := T#0S;              (* Alarm 18 on-delay debounce timer [ms] *)
    nAlarm_18_TripCounter                : DINT := 0;                 (* Alarm 18 historical trip counter [-] *)
    bAlarm_19_TripLatched                : BOOL := FALSE;             (* Alarm 19 persistent trip latch [BOOL] *)
    bAlarm_19_Unack                      : BOOL := FALSE;             (* Alarm 19 unacknowledged flag [BOOL] *)
    tAlarm_19_DebounceTimer              : TIME := T#0S;              (* Alarm 19 on-delay debounce timer [ms] *)
    nAlarm_19_TripCounter                : DINT := 0;                 (* Alarm 19 historical trip counter [-] *)
    bAlarm_20_TripLatched                : BOOL := FALSE;             (* Alarm 20 persistent trip latch [BOOL] *)
    bAlarm_20_Unack                      : BOOL := FALSE;             (* Alarm 20 unacknowledged flag [BOOL] *)
    tAlarm_20_DebounceTimer              : TIME := T#0S;              (* Alarm 20 on-delay debounce timer [ms] *)
    nAlarm_20_TripCounter                : DINT := 0;                 (* Alarm 20 historical trip counter [-] *)
    bAlarm_21_TripLatched                : BOOL := FALSE;             (* Alarm 21 persistent trip latch [BOOL] *)
    bAlarm_21_Unack                      : BOOL := FALSE;             (* Alarm 21 unacknowledged flag [BOOL] *)
    tAlarm_21_DebounceTimer              : TIME := T#0S;              (* Alarm 21 on-delay debounce timer [ms] *)
    nAlarm_21_TripCounter                : DINT := 0;                 (* Alarm 21 historical trip counter [-] *)
    bAlarm_22_TripLatched                : BOOL := FALSE;             (* Alarm 22 persistent trip latch [BOOL] *)
    bAlarm_22_Unack                      : BOOL := FALSE;             (* Alarm 22 unacknowledged flag [BOOL] *)
    tAlarm_22_DebounceTimer              : TIME := T#0S;              (* Alarm 22 on-delay debounce timer [ms] *)
    nAlarm_22_TripCounter                : DINT := 0;                 (* Alarm 22 historical trip counter [-] *)
    bAlarm_23_TripLatched                : BOOL := FALSE;             (* Alarm 23 persistent trip latch [BOOL] *)
    bAlarm_23_Unack                      : BOOL := FALSE;             (* Alarm 23 unacknowledged flag [BOOL] *)
    tAlarm_23_DebounceTimer              : TIME := T#0S;              (* Alarm 23 on-delay debounce timer [ms] *)
    nAlarm_23_TripCounter                : DINT := 0;                 (* Alarm 23 historical trip counter [-] *)
    bAlarm_24_TripLatched                : BOOL := FALSE;             (* Alarm 24 persistent trip latch [BOOL] *)
    bAlarm_24_Unack                      : BOOL := FALSE;             (* Alarm 24 unacknowledged flag [BOOL] *)
    tAlarm_24_DebounceTimer              : TIME := T#0S;              (* Alarm 24 on-delay debounce timer [ms] *)
    nAlarm_24_TripCounter                : DINT := 0;                 (* Alarm 24 historical trip counter [-] *)
    
    (* ==================== ISO 13849-1 CAT 4 / PL e SAFETY DUAL-CHANNEL REGISTERS ==================== *)
    tSafetyGateDiscrepancyTimer         : TIME := T#0S;              (* Dual gate contact discrepancy dwell timer *)
    tSafetyCurtainDiscrepancyTimer      : TIME := T#0S;              (* Dual light curtain OSSD discrepancy timer *)
    tLaserWallDiscrepancyTimer          : TIME := T#0S;              (* Active laser wall dual circuit timer *)
    tPneumaticDumpDiscrepancyTimer      : TIME := T#0S;              (* Dump valve dual spool feedback timer *)
    tSafetyContactorDiscrepancyTimer    : TIME := T#0S;              (* Contactor auxiliary dual contact timer *)
    tShutterDiscrepancyTimer            : TIME := T#0S;              (* Shutter dual position switch timer *)
    bSafetyCircuitArmed                 : BOOL := FALSE;             (* Master dual-channel safety circuit armed *)
    bSafetyManualResetLatch             : BOOL := FALSE;             (* Manual reset command memory latch *)
    bSafetyResetPushbuttonPrev          : BOOL := FALSE;             (* Previous scan reset button state for edge detect *)
    
    (* ==================== STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-BATCH BUFFERS ==================== *)
    aSPC_KeyholeDepthBuffer             : ARRAY[1..50] OF REAL;      (* Rolling circular FIFO buffer for keyhole depth [um] *)
    aSPC_BeadWidthBuffer                : ARRAY[1..50] OF REAL;      (* Rolling circular FIFO buffer for weld bead width [um] *)
    aSPC_EnergyDoseBuffer               : ARRAY[1..50] OF REAL;      (* Rolling circular FIFO buffer for linear energy [J/mm] *)
    nSPC_BufferPointer                  : DINT := 1;                 (* Active circular write pointer index (1..50) *)
    nSPC_PopulatedSampleCount           : DINT := 0;                 (* Count of valid recorded samples (0..50) *)
    bSPC_BufferFilled                   : BOOL := FALSE;             (* Circular buffer fully saturated flag *)
    rSPC_KeyholeUSL                     : REAL := 1800.0;            (* Upper specification limit for keyhole depth [um] *)
    rSPC_KeyholeLSL                     : REAL := 1200.0;            (* Lower specification limit for keyhole depth [um] *)
    rSPC_BeadWidthUSL                   : REAL := 1600.0;            (* Upper specification limit for bead width [um] *)
    rSPC_BeadWidthLSL                   : REAL := 800.0;             (* Lower specification limit for bead width [um] *)
    
    (* ==================== INTERMEDIATE COMPUTATION SCRATCHPAD REGISTERS ==================== *)
    i_idx                               : DINT := 1;                 (* General primary loop index [-] *)
    j_idx                               : DINT := 1;                 (* General secondary loop index [-] *)
    k_idx                               : DINT := 1;                 (* General tertiary loop index [-] *)
    rTempSum                            : REAL := 0.0;               (* Temporary floating point accumulator *)
    rTempSumSquares                     : REAL := 0.0;               (* Temporary sum of squared deviations *)
    rTempDiff                           : REAL := 0.0;               (* Temporary deviation difference *)
    rNewtonSqrtEstimate                 : REAL := 0.0;               (* Square root approximation register *)
    rTempAbsDiff                        : REAL := 0.0;               (* Temporary absolute value register *)
    rRampStep                           : REAL := 0.0;               (* Power ramp increment per scan cycle [kW] *)
    rSeamSpeedActual                    : REAL := 0.0;               (* Effective welding speed [mm/s] *)
    rTangentCos                         : REAL := 1.0;               (* Direction cosine of seam tangent vector *)
    rTangentSin                         : REAL := 0.0;               (* Direction sine of seam tangent vector *)
    rTransformedOffsetX                 : REAL := 0.0;               (* Transformed seam tracking offset X [um] *)
    rTransformedOffsetY                 : REAL := 0.0;               (* Transformed seam tracking offset Y [um] *)
END_VAR
(* ======================================================================================================================== *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ======================================================================================================================== *)
(*
   Triple Modular Redundancy (2oo3) Voting Architecture across 4 critical cyber-physical sensor triads:
   - Triad 1: High-Power Fiber Laser Optical Output Power [kW] (Coaxial photodiode, calorimeter, diode current)
   - Triad 2: 3D Galvanometer Optics Substrate Temperature [deg C] (X-galvo, Y-galvo, Dynamic collimator)
   - Triad 3: Coaxial Optical Coherence Tomography (OCT) Keyhole Depth [um] (Peak 1, Peak 2, Radiance derive)
   - Triad 4: Pneumatic Body-in-White Fixture Clamping Pressure [bar] (Manifold Transducers A, B, and C)
   Voting Strategy: Median selection with bumpless first-order low-pass filtering and automatic degradation
   from 3-channel normal mode to 2-channel 2oo2 degraded mode, with persistent discrepancy timers and fail-safe trip.
   Online Sensor Health Analytics:
     - Real-time pairwise residual tracking |A - B|, |B - C|, |C - A|
     - Asymmetrical sensor bias drift accumulation over operational cycles
     - Symmetrical deadband validation and bumpless low-pass transition filters
*)

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* TRIAD 1: 2oo3 TMR EVALUATION FOR FIBER LASER OPTICAL OUTPUT POWER [kW] *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Step 1: Pairwise deviation calculations with absolute value computation *)
rTempDiff := rLaserPowerRaw_ChannelA - rLaserPowerRaw_ChannelB;
IF rTempDiff < 0.0 THEN
    rTMR1_DiffAB := -rTempDiff;
ELSE
    rTMR1_DiffAB := rTempDiff;
END_IF;

rTempDiff := rLaserPowerRaw_ChannelB - rLaserPowerRaw_ChannelC;
IF rTempDiff < 0.0 THEN
    rTMR1_DiffBC := -rTempDiff;
ELSE
    rTMR1_DiffBC := rTempDiff;
END_IF;

rTempDiff := rLaserPowerRaw_ChannelC - rLaserPowerRaw_ChannelA;
IF rTempDiff < 0.0 THEN
    rTMR1_DiffCA := -rTempDiff;
ELSE
    rTMR1_DiffCA := rTempDiff;
END_IF;

(* Long-term sensor bias drift diagnostics against drift threshold (0.65 [kW]) *)
IF rTMR1_DiffAB > 0.65 OR rTMR1_DiffBC > 0.65 OR rTMR1_DiffCA > 0.65 THEN
    bSystemWarningActive := TRUE; (* Assert non-tripping warning for sensor maintenance recalibration *)
END_IF;

(* Step 2: Determine available online hardware channels *)
nTMR1_ActiveHealthyChannels := 0;
IF bLaserPowerChA_HealthOK AND NOT bTMR1_ChannelAFault THEN
    nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels + 1;
END_IF;
IF bLaserPowerChB_HealthOK AND NOT bTMR1_ChannelBFault THEN
    nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels + 1;
END_IF;
IF bLaserPowerChC_HealthOK AND NOT bTMR1_ChannelCFault THEN
    nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels + 1;
END_IF;

(* Step 3: Branching voting logic based on available healthy sensor channels *)
IF nTMR1_ActiveHealthyChannels = 3 THEN
    (* All 3 channels online: verify pairwise consistency against threshold [kW] *)
    IF (rTMR1_DiffAB <= rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC <= rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA <= rTMR1_DiscrepancyThreshold) THEN
        (* Full agreement across all 3 channels: reset discrepancy timers *)
        tTMR1_DiscrepancyTimer := T#0S;
        bTMR_Triad1_DegradedMode := FALSE;
        (* Calculate true mathematical median among A, B, and C *)
        IF (rLaserPowerRaw_ChannelA >= rLaserPowerRaw_ChannelB AND rLaserPowerRaw_ChannelA <= rLaserPowerRaw_ChannelC) OR (rLaserPowerRaw_ChannelA >= rLaserPowerRaw_ChannelC AND rLaserPowerRaw_ChannelA <= rLaserPowerRaw_ChannelB) THEN
            rTempSum := rLaserPowerRaw_ChannelA;
        ELSIF (rLaserPowerRaw_ChannelB >= rLaserPowerRaw_ChannelA AND rLaserPowerRaw_ChannelB <= rLaserPowerRaw_ChannelC) OR (rLaserPowerRaw_ChannelB >= rLaserPowerRaw_ChannelC AND rLaserPowerRaw_ChannelB <= rLaserPowerRaw_ChannelA) THEN
            rTempSum := rLaserPowerRaw_ChannelB;
        ELSE
            rTempSum := rLaserPowerRaw_ChannelC;
        END_IF;
    ELSE
        (* Discrepancy detected: identify dissenting channel or accumulate persistence timer *)
        tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF (rTMR1_DiffAB <= rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) THEN
            (* Channel C is anomalous: Channels A and B agree *)
            rTempSum := (rLaserPowerRaw_ChannelA + rLaserPowerRaw_ChannelB) * 0.5;
            IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
                bTMR1_ChannelCFault := TRUE;
                bTMR_Triad1_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR1_DiffBC <= rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
            (* Channel A is anomalous: Channels B and C agree *)
            rTempSum := (rLaserPowerRaw_ChannelB + rLaserPowerRaw_ChannelC) * 0.5;
            IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
                bTMR1_ChannelAFault := TRUE;
                bTMR_Triad1_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR1_DiffCA <= rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) THEN
            (* Channel B is anomalous: Channels C and A agree *)
            rTempSum := (rLaserPowerRaw_ChannelC + rLaserPowerRaw_ChannelA) * 0.5;
            IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
                bTMR1_ChannelBFault := TRUE;
                bTMR_Triad1_DegradedMode := TRUE;
            END_IF;
        ELSE
            (* Multi-channel severe discrepancy: fallback to previous filtered value *)
            rTempSum := rTMR1_VotedValueFiltered;
            IF tTMR1_DiscrepancyTimer >= (tTMR1_DiscrepancyMaxTolerance * 2) THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSIF nTMR1_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 operating mode *)
    bTMR_Triad1_DegradedMode := TRUE;
    IF (bLaserPowerChA_HealthOK AND NOT bTMR1_ChannelAFault) AND (bLaserPowerChB_HealthOK AND NOT bTMR1_ChannelBFault) THEN
        IF rTMR1_DiffAB <= rTMR1_DiscrepancyThreshold THEN
            tTMR1_DiscrepancyTimer := T#0S;
            rTempSum := (rLaserPowerRaw_ChannelA + rLaserPowerRaw_ChannelB) * 0.5;
        ELSE
            tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR1_VotedValueFiltered;
            IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bLaserPowerChB_HealthOK AND NOT bTMR1_ChannelBFault) AND (bLaserPowerChC_HealthOK AND NOT bTMR1_ChannelCFault) THEN
        IF rTMR1_DiffBC <= rTMR1_DiscrepancyThreshold THEN
            tTMR1_DiscrepancyTimer := T#0S;
            rTempSum := (rLaserPowerRaw_ChannelB + rLaserPowerRaw_ChannelC) * 0.5;
        ELSE
            tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR1_VotedValueFiltered;
            IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bLaserPowerChC_HealthOK AND NOT bTMR1_ChannelCFault) AND (bLaserPowerChA_HealthOK AND NOT bTMR1_ChannelAFault) THEN
        IF rTMR1_DiffCA <= rTMR1_DiscrepancyThreshold THEN
            tTMR1_DiscrepancyTimer := T#0S;
            rTempSum := (rLaserPowerRaw_ChannelC + rLaserPowerRaw_ChannelA) * 0.5;
        ELSE
            tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR1_VotedValueFiltered;
            IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSE
        rTempSum := rTMR1_VotedValueFiltered;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSIF nTMR1_ActiveHealthyChannels = 1 THEN
    (* Critically degraded 1oo1 mode: single sensor survival with immediate warning *)
    bTMR_Triad1_DegradedMode := TRUE;
    IF bLaserPowerChA_HealthOK AND NOT bTMR1_ChannelAFault THEN
        rTempSum := rLaserPowerRaw_ChannelA;
    ELSIF bLaserPowerChB_HealthOK AND NOT bTMR1_ChannelBFault THEN
        rTempSum := rLaserPowerRaw_ChannelB;
    ELSIF bLaserPowerChC_HealthOK AND NOT bTMR1_ChannelCFault THEN
        rTempSum := rLaserPowerRaw_ChannelC;
    ELSE
        rTempSum := 0.0;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSE
    (* Total sensor triad loss: enter fail-safe condition *)
    rTempSum := 0.0;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Calculate triad 1 residual variance for online health quality index *)
rTempDiff := rLaserPowerRaw_ChannelA - rTempSum;
rTempAbsDiff := (rTempDiff * rTempDiff);
rTempDiff := rLaserPowerRaw_ChannelB - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);
rTempDiff := rLaserPowerRaw_ChannelC - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);

(* Step 4: Bumpless first-order low-pass exponential smoothing filter *)
rTMR1_VotedValueFiltered := rTMR1_VotedValueFiltered + 0.20 * (rTempSum - rTMR1_VotedValueFiltered);
rVotedLaserPowerKW := rTMR1_VotedValueFiltered;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* TRIAD 2: 2oo3 TMR EVALUATION FOR 3D GALVANOMETER OPTICS SUBSTRATE TEMPERATURE [deg C] *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Step 1: Pairwise deviation calculations with absolute value computation *)
rTempDiff := rScannerMirrorTempRaw_ChannelA - rScannerMirrorTempRaw_ChannelB;
IF rTempDiff < 0.0 THEN
    rTMR2_DiffAB := -rTempDiff;
ELSE
    rTMR2_DiffAB := rTempDiff;
END_IF;

rTempDiff := rScannerMirrorTempRaw_ChannelB - rScannerMirrorTempRaw_ChannelC;
IF rTempDiff < 0.0 THEN
    rTMR2_DiffBC := -rTempDiff;
ELSE
    rTMR2_DiffBC := rTempDiff;
END_IF;

rTempDiff := rScannerMirrorTempRaw_ChannelC - rScannerMirrorTempRaw_ChannelA;
IF rTempDiff < 0.0 THEN
    rTMR2_DiffCA := -rTempDiff;
ELSE
    rTMR2_DiffCA := rTempDiff;
END_IF;

(* Long-term sensor bias drift diagnostics against drift threshold (8.0 [deg C]) *)
IF rTMR2_DiffAB > 8.0 OR rTMR2_DiffBC > 8.0 OR rTMR2_DiffCA > 8.0 THEN
    bSystemWarningActive := TRUE; (* Assert non-tripping warning for sensor maintenance recalibration *)
END_IF;

(* Step 2: Determine available online hardware channels *)
nTMR2_ActiveHealthyChannels := 0;
IF bScannerTempChA_HealthOK AND NOT bTMR2_ChannelAFault THEN
    nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels + 1;
END_IF;
IF bScannerTempChB_HealthOK AND NOT bTMR2_ChannelBFault THEN
    nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels + 1;
END_IF;
IF bScannerTempChC_HealthOK AND NOT bTMR2_ChannelCFault THEN
    nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels + 1;
END_IF;

(* Step 3: Branching voting logic based on available healthy sensor channels *)
IF nTMR2_ActiveHealthyChannels = 3 THEN
    (* All 3 channels online: verify pairwise consistency against threshold [deg C] *)
    IF (rTMR2_DiffAB <= rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC <= rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA <= rTMR2_DiscrepancyThreshold) THEN
        (* Full agreement across all 3 channels: reset discrepancy timers *)
        tTMR2_DiscrepancyTimer := T#0S;
        bTMR_Triad2_DegradedMode := FALSE;
        (* Calculate true mathematical median among A, B, and C *)
        IF (rScannerMirrorTempRaw_ChannelA >= rScannerMirrorTempRaw_ChannelB AND rScannerMirrorTempRaw_ChannelA <= rScannerMirrorTempRaw_ChannelC) OR (rScannerMirrorTempRaw_ChannelA >= rScannerMirrorTempRaw_ChannelC AND rScannerMirrorTempRaw_ChannelA <= rScannerMirrorTempRaw_ChannelB) THEN
            rTempSum := rScannerMirrorTempRaw_ChannelA;
        ELSIF (rScannerMirrorTempRaw_ChannelB >= rScannerMirrorTempRaw_ChannelA AND rScannerMirrorTempRaw_ChannelB <= rScannerMirrorTempRaw_ChannelC) OR (rScannerMirrorTempRaw_ChannelB >= rScannerMirrorTempRaw_ChannelC AND rScannerMirrorTempRaw_ChannelB <= rScannerMirrorTempRaw_ChannelA) THEN
            rTempSum := rScannerMirrorTempRaw_ChannelB;
        ELSE
            rTempSum := rScannerMirrorTempRaw_ChannelC;
        END_IF;
    ELSE
        (* Discrepancy detected: identify dissenting channel or accumulate persistence timer *)
        tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF (rTMR2_DiffAB <= rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) THEN
            (* Channel C is anomalous: Channels A and B agree *)
            rTempSum := (rScannerMirrorTempRaw_ChannelA + rScannerMirrorTempRaw_ChannelB) * 0.5;
            IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
                bTMR2_ChannelCFault := TRUE;
                bTMR_Triad2_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR2_DiffBC <= rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
            (* Channel A is anomalous: Channels B and C agree *)
            rTempSum := (rScannerMirrorTempRaw_ChannelB + rScannerMirrorTempRaw_ChannelC) * 0.5;
            IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
                bTMR2_ChannelAFault := TRUE;
                bTMR_Triad2_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR2_DiffCA <= rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) THEN
            (* Channel B is anomalous: Channels C and A agree *)
            rTempSum := (rScannerMirrorTempRaw_ChannelC + rScannerMirrorTempRaw_ChannelA) * 0.5;
            IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
                bTMR2_ChannelBFault := TRUE;
                bTMR_Triad2_DegradedMode := TRUE;
            END_IF;
        ELSE
            (* Multi-channel severe discrepancy: fallback to previous filtered value *)
            rTempSum := rTMR2_VotedValueFiltered;
            IF tTMR2_DiscrepancyTimer >= (tTMR2_DiscrepancyMaxTolerance * 2) THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSIF nTMR2_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 operating mode *)
    bTMR_Triad2_DegradedMode := TRUE;
    IF (bScannerTempChA_HealthOK AND NOT bTMR2_ChannelAFault) AND (bScannerTempChB_HealthOK AND NOT bTMR2_ChannelBFault) THEN
        IF rTMR2_DiffAB <= rTMR2_DiscrepancyThreshold THEN
            tTMR2_DiscrepancyTimer := T#0S;
            rTempSum := (rScannerMirrorTempRaw_ChannelA + rScannerMirrorTempRaw_ChannelB) * 0.5;
        ELSE
            tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR2_VotedValueFiltered;
            IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bScannerTempChB_HealthOK AND NOT bTMR2_ChannelBFault) AND (bScannerTempChC_HealthOK AND NOT bTMR2_ChannelCFault) THEN
        IF rTMR2_DiffBC <= rTMR2_DiscrepancyThreshold THEN
            tTMR2_DiscrepancyTimer := T#0S;
            rTempSum := (rScannerMirrorTempRaw_ChannelB + rScannerMirrorTempRaw_ChannelC) * 0.5;
        ELSE
            tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR2_VotedValueFiltered;
            IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bScannerTempChC_HealthOK AND NOT bTMR2_ChannelCFault) AND (bScannerTempChA_HealthOK AND NOT bTMR2_ChannelAFault) THEN
        IF rTMR2_DiffCA <= rTMR2_DiscrepancyThreshold THEN
            tTMR2_DiscrepancyTimer := T#0S;
            rTempSum := (rScannerMirrorTempRaw_ChannelC + rScannerMirrorTempRaw_ChannelA) * 0.5;
        ELSE
            tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR2_VotedValueFiltered;
            IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSE
        rTempSum := rTMR2_VotedValueFiltered;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSIF nTMR2_ActiveHealthyChannels = 1 THEN
    (* Critically degraded 1oo1 mode: single sensor survival with immediate warning *)
    bTMR_Triad2_DegradedMode := TRUE;
    IF bScannerTempChA_HealthOK AND NOT bTMR2_ChannelAFault THEN
        rTempSum := rScannerMirrorTempRaw_ChannelA;
    ELSIF bScannerTempChB_HealthOK AND NOT bTMR2_ChannelBFault THEN
        rTempSum := rScannerMirrorTempRaw_ChannelB;
    ELSIF bScannerTempChC_HealthOK AND NOT bTMR2_ChannelCFault THEN
        rTempSum := rScannerMirrorTempRaw_ChannelC;
    ELSE
        rTempSum := 75.0;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSE
    (* Total sensor triad loss: enter fail-safe condition *)
    rTempSum := 75.0;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Calculate triad 2 residual variance for online health quality index *)
rTempDiff := rScannerMirrorTempRaw_ChannelA - rTempSum;
rTempAbsDiff := (rTempDiff * rTempDiff);
rTempDiff := rScannerMirrorTempRaw_ChannelB - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);
rTempDiff := rScannerMirrorTempRaw_ChannelC - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);

(* Step 4: Bumpless first-order low-pass exponential smoothing filter *)
rTMR2_VotedValueFiltered := rTMR2_VotedValueFiltered + 0.05 * (rTempSum - rTMR2_VotedValueFiltered);
rVotedScannerMirrorTempDegC := rTMR2_VotedValueFiltered;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* TRIAD 3: 2oo3 TMR EVALUATION FOR COAXIAL OPTICAL COHERENCE TOMOGRAPHY (OCT) KEYHOLE DEPTH [um] *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Step 1: Pairwise deviation calculations with absolute value computation *)
rTempDiff := rOCTKeyholeDepthRaw_ChannelA - rOCTKeyholeDepthRaw_ChannelB;
IF rTempDiff < 0.0 THEN
    rTMR3_DiffAB := -rTempDiff;
ELSE
    rTMR3_DiffAB := rTempDiff;
END_IF;

rTempDiff := rOCTKeyholeDepthRaw_ChannelB - rOCTKeyholeDepthRaw_ChannelC;
IF rTempDiff < 0.0 THEN
    rTMR3_DiffBC := -rTempDiff;
ELSE
    rTMR3_DiffBC := rTempDiff;
END_IF;

rTempDiff := rOCTKeyholeDepthRaw_ChannelC - rOCTKeyholeDepthRaw_ChannelA;
IF rTempDiff < 0.0 THEN
    rTMR3_DiffCA := -rTempDiff;
ELSE
    rTMR3_DiffCA := rTempDiff;
END_IF;

(* Long-term sensor bias drift diagnostics against drift threshold (250.0 [um]) *)
IF rTMR3_DiffAB > 250.0 OR rTMR3_DiffBC > 250.0 OR rTMR3_DiffCA > 250.0 THEN
    bSystemWarningActive := TRUE; (* Assert non-tripping warning for sensor maintenance recalibration *)
END_IF;

(* Step 2: Determine available online hardware channels *)
nTMR3_ActiveHealthyChannels := 0;
IF bOCTSensorChA_HealthOK AND NOT bTMR3_ChannelAFault THEN
    nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels + 1;
END_IF;
IF bOCTSensorChB_HealthOK AND NOT bTMR3_ChannelBFault THEN
    nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels + 1;
END_IF;
IF bOCTSensorChC_HealthOK AND NOT bTMR3_ChannelCFault THEN
    nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels + 1;
END_IF;

(* Step 3: Branching voting logic based on available healthy sensor channels *)
IF nTMR3_ActiveHealthyChannels = 3 THEN
    (* All 3 channels online: verify pairwise consistency against threshold [um] *)
    IF (rTMR3_DiffAB <= rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC <= rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA <= rTMR3_DiscrepancyThreshold) THEN
        (* Full agreement across all 3 channels: reset discrepancy timers *)
        tTMR3_DiscrepancyTimer := T#0S;
        bTMR_Triad3_DegradedMode := FALSE;
        (* Calculate true mathematical median among A, B, and C *)
        IF (rOCTKeyholeDepthRaw_ChannelA >= rOCTKeyholeDepthRaw_ChannelB AND rOCTKeyholeDepthRaw_ChannelA <= rOCTKeyholeDepthRaw_ChannelC) OR (rOCTKeyholeDepthRaw_ChannelA >= rOCTKeyholeDepthRaw_ChannelC AND rOCTKeyholeDepthRaw_ChannelA <= rOCTKeyholeDepthRaw_ChannelB) THEN
            rTempSum := rOCTKeyholeDepthRaw_ChannelA;
        ELSIF (rOCTKeyholeDepthRaw_ChannelB >= rOCTKeyholeDepthRaw_ChannelA AND rOCTKeyholeDepthRaw_ChannelB <= rOCTKeyholeDepthRaw_ChannelC) OR (rOCTKeyholeDepthRaw_ChannelB >= rOCTKeyholeDepthRaw_ChannelC AND rOCTKeyholeDepthRaw_ChannelB <= rOCTKeyholeDepthRaw_ChannelA) THEN
            rTempSum := rOCTKeyholeDepthRaw_ChannelB;
        ELSE
            rTempSum := rOCTKeyholeDepthRaw_ChannelC;
        END_IF;
    ELSE
        (* Discrepancy detected: identify dissenting channel or accumulate persistence timer *)
        tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF (rTMR3_DiffAB <= rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) THEN
            (* Channel C is anomalous: Channels A and B agree *)
            rTempSum := (rOCTKeyholeDepthRaw_ChannelA + rOCTKeyholeDepthRaw_ChannelB) * 0.5;
            IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
                bTMR3_ChannelCFault := TRUE;
                bTMR_Triad3_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR3_DiffBC <= rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
            (* Channel A is anomalous: Channels B and C agree *)
            rTempSum := (rOCTKeyholeDepthRaw_ChannelB + rOCTKeyholeDepthRaw_ChannelC) * 0.5;
            IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
                bTMR3_ChannelAFault := TRUE;
                bTMR_Triad3_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR3_DiffCA <= rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) THEN
            (* Channel B is anomalous: Channels C and A agree *)
            rTempSum := (rOCTKeyholeDepthRaw_ChannelC + rOCTKeyholeDepthRaw_ChannelA) * 0.5;
            IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
                bTMR3_ChannelBFault := TRUE;
                bTMR_Triad3_DegradedMode := TRUE;
            END_IF;
        ELSE
            (* Multi-channel severe discrepancy: fallback to previous filtered value *)
            rTempSum := rTMR3_VotedValueFiltered;
            IF tTMR3_DiscrepancyTimer >= (tTMR3_DiscrepancyMaxTolerance * 2) THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSIF nTMR3_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 operating mode *)
    bTMR_Triad3_DegradedMode := TRUE;
    IF (bOCTSensorChA_HealthOK AND NOT bTMR3_ChannelAFault) AND (bOCTSensorChB_HealthOK AND NOT bTMR3_ChannelBFault) THEN
        IF rTMR3_DiffAB <= rTMR3_DiscrepancyThreshold THEN
            tTMR3_DiscrepancyTimer := T#0S;
            rTempSum := (rOCTKeyholeDepthRaw_ChannelA + rOCTKeyholeDepthRaw_ChannelB) * 0.5;
        ELSE
            tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR3_VotedValueFiltered;
            IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bOCTSensorChB_HealthOK AND NOT bTMR3_ChannelBFault) AND (bOCTSensorChC_HealthOK AND NOT bTMR3_ChannelCFault) THEN
        IF rTMR3_DiffBC <= rTMR3_DiscrepancyThreshold THEN
            tTMR3_DiscrepancyTimer := T#0S;
            rTempSum := (rOCTKeyholeDepthRaw_ChannelB + rOCTKeyholeDepthRaw_ChannelC) * 0.5;
        ELSE
            tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR3_VotedValueFiltered;
            IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bOCTSensorChC_HealthOK AND NOT bTMR3_ChannelCFault) AND (bOCTSensorChA_HealthOK AND NOT bTMR3_ChannelAFault) THEN
        IF rTMR3_DiffCA <= rTMR3_DiscrepancyThreshold THEN
            tTMR3_DiscrepancyTimer := T#0S;
            rTempSum := (rOCTKeyholeDepthRaw_ChannelC + rOCTKeyholeDepthRaw_ChannelA) * 0.5;
        ELSE
            tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR3_VotedValueFiltered;
            IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSE
        rTempSum := rTMR3_VotedValueFiltered;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSIF nTMR3_ActiveHealthyChannels = 1 THEN
    (* Critically degraded 1oo1 mode: single sensor survival with immediate warning *)
    bTMR_Triad3_DegradedMode := TRUE;
    IF bOCTSensorChA_HealthOK AND NOT bTMR3_ChannelAFault THEN
        rTempSum := rOCTKeyholeDepthRaw_ChannelA;
    ELSIF bOCTSensorChB_HealthOK AND NOT bTMR3_ChannelBFault THEN
        rTempSum := rOCTKeyholeDepthRaw_ChannelB;
    ELSIF bOCTSensorChC_HealthOK AND NOT bTMR3_ChannelCFault THEN
        rTempSum := rOCTKeyholeDepthRaw_ChannelC;
    ELSE
        rTempSum := 0.0;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSE
    (* Total sensor triad loss: enter fail-safe condition *)
    rTempSum := 0.0;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Calculate triad 3 residual variance for online health quality index *)
rTempDiff := rOCTKeyholeDepthRaw_ChannelA - rTempSum;
rTempAbsDiff := (rTempDiff * rTempDiff);
rTempDiff := rOCTKeyholeDepthRaw_ChannelB - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);
rTempDiff := rOCTKeyholeDepthRaw_ChannelC - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);

(* Step 4: Bumpless first-order low-pass exponential smoothing filter *)
rTMR3_VotedValueFiltered := rTMR3_VotedValueFiltered + 0.25 * (rTempSum - rTMR3_VotedValueFiltered);
rVotedOCTKeyholeDepthUM := rTMR3_VotedValueFiltered;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* TRIAD 4: 2oo3 TMR EVALUATION FOR FIXTURE PNEUMATIC CLAMPING MANIFOLD PRESSURE [bar] *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Step 1: Pairwise deviation calculations with absolute value computation *)
rTempDiff := rFixturePressureRaw_ChannelA - rFixturePressureRaw_ChannelB;
IF rTempDiff < 0.0 THEN
    rTMR4_DiffAB := -rTempDiff;
ELSE
    rTMR4_DiffAB := rTempDiff;
END_IF;

rTempDiff := rFixturePressureRaw_ChannelB - rFixturePressureRaw_ChannelC;
IF rTempDiff < 0.0 THEN
    rTMR4_DiffBC := -rTempDiff;
ELSE
    rTMR4_DiffBC := rTempDiff;
END_IF;

rTempDiff := rFixturePressureRaw_ChannelC - rFixturePressureRaw_ChannelA;
IF rTempDiff < 0.0 THEN
    rTMR4_DiffCA := -rTempDiff;
ELSE
    rTMR4_DiffCA := rTempDiff;
END_IF;

(* Long-term sensor bias drift diagnostics against drift threshold (0.85 [bar]) *)
IF rTMR4_DiffAB > 0.85 OR rTMR4_DiffBC > 0.85 OR rTMR4_DiffCA > 0.85 THEN
    bSystemWarningActive := TRUE; (* Assert non-tripping warning for sensor maintenance recalibration *)
END_IF;

(* Step 2: Determine available online hardware channels *)
nTMR4_ActiveHealthyChannels := 0;
IF bFixturePressureChA_HealthOK AND NOT bTMR4_ChannelAFault THEN
    nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels + 1;
END_IF;
IF bFixturePressureChB_HealthOK AND NOT bTMR4_ChannelBFault THEN
    nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels + 1;
END_IF;
IF bFixturePressureChC_HealthOK AND NOT bTMR4_ChannelCFault THEN
    nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels + 1;
END_IF;

(* Step 3: Branching voting logic based on available healthy sensor channels *)
IF nTMR4_ActiveHealthyChannels = 3 THEN
    (* All 3 channels online: verify pairwise consistency against threshold [bar] *)
    IF (rTMR4_DiffAB <= rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC <= rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA <= rTMR4_DiscrepancyThreshold) THEN
        (* Full agreement across all 3 channels: reset discrepancy timers *)
        tTMR4_DiscrepancyTimer := T#0S;
        bTMR_Triad4_DegradedMode := FALSE;
        (* Calculate true mathematical median among A, B, and C *)
        IF (rFixturePressureRaw_ChannelA >= rFixturePressureRaw_ChannelB AND rFixturePressureRaw_ChannelA <= rFixturePressureRaw_ChannelC) OR (rFixturePressureRaw_ChannelA >= rFixturePressureRaw_ChannelC AND rFixturePressureRaw_ChannelA <= rFixturePressureRaw_ChannelB) THEN
            rTempSum := rFixturePressureRaw_ChannelA;
        ELSIF (rFixturePressureRaw_ChannelB >= rFixturePressureRaw_ChannelA AND rFixturePressureRaw_ChannelB <= rFixturePressureRaw_ChannelC) OR (rFixturePressureRaw_ChannelB >= rFixturePressureRaw_ChannelC AND rFixturePressureRaw_ChannelB <= rFixturePressureRaw_ChannelA) THEN
            rTempSum := rFixturePressureRaw_ChannelB;
        ELSE
            rTempSum := rFixturePressureRaw_ChannelC;
        END_IF;
    ELSE
        (* Discrepancy detected: identify dissenting channel or accumulate persistence timer *)
        tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF (rTMR4_DiffAB <= rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) THEN
            (* Channel C is anomalous: Channels A and B agree *)
            rTempSum := (rFixturePressureRaw_ChannelA + rFixturePressureRaw_ChannelB) * 0.5;
            IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
                bTMR4_ChannelCFault := TRUE;
                bTMR_Triad4_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR4_DiffBC <= rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
            (* Channel A is anomalous: Channels B and C agree *)
            rTempSum := (rFixturePressureRaw_ChannelB + rFixturePressureRaw_ChannelC) * 0.5;
            IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
                bTMR4_ChannelAFault := TRUE;
                bTMR_Triad4_DegradedMode := TRUE;
            END_IF;
        ELSIF (rTMR4_DiffCA <= rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) THEN
            (* Channel B is anomalous: Channels C and A agree *)
            rTempSum := (rFixturePressureRaw_ChannelC + rFixturePressureRaw_ChannelA) * 0.5;
            IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
                bTMR4_ChannelBFault := TRUE;
                bTMR_Triad4_DegradedMode := TRUE;
            END_IF;
        ELSE
            (* Multi-channel severe discrepancy: fallback to previous filtered value *)
            rTempSum := rTMR4_VotedValueFiltered;
            IF tTMR4_DiscrepancyTimer >= (tTMR4_DiscrepancyMaxTolerance * 2) THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    END_IF;
ELSIF nTMR4_ActiveHealthyChannels = 2 THEN
    (* Degraded 2oo2 operating mode *)
    bTMR_Triad4_DegradedMode := TRUE;
    IF (bFixturePressureChA_HealthOK AND NOT bTMR4_ChannelAFault) AND (bFixturePressureChB_HealthOK AND NOT bTMR4_ChannelBFault) THEN
        IF rTMR4_DiffAB <= rTMR4_DiscrepancyThreshold THEN
            tTMR4_DiscrepancyTimer := T#0S;
            rTempSum := (rFixturePressureRaw_ChannelA + rFixturePressureRaw_ChannelB) * 0.5;
        ELSE
            tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR4_VotedValueFiltered;
            IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bFixturePressureChB_HealthOK AND NOT bTMR4_ChannelBFault) AND (bFixturePressureChC_HealthOK AND NOT bTMR4_ChannelCFault) THEN
        IF rTMR4_DiffBC <= rTMR4_DiscrepancyThreshold THEN
            tTMR4_DiscrepancyTimer := T#0S;
            rTempSum := (rFixturePressureRaw_ChannelB + rFixturePressureRaw_ChannelC) * 0.5;
        ELSE
            tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR4_VotedValueFiltered;
            IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSIF (bFixturePressureChC_HealthOK AND NOT bTMR4_ChannelCFault) AND (bFixturePressureChA_HealthOK AND NOT bTMR4_ChannelAFault) THEN
        IF rTMR4_DiffCA <= rTMR4_DiscrepancyThreshold THEN
            tTMR4_DiscrepancyTimer := T#0S;
            rTempSum := (rFixturePressureRaw_ChannelC + rFixturePressureRaw_ChannelA) * 0.5;
        ELSE
            tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
            rTempSum := rTMR4_VotedValueFiltered;
            IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
                bTMR_DiscrepancyTripActive := TRUE;
            END_IF;
        END_IF;
    ELSE
        rTempSum := rTMR4_VotedValueFiltered;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSIF nTMR4_ActiveHealthyChannels = 1 THEN
    (* Critically degraded 1oo1 mode: single sensor survival with immediate warning *)
    bTMR_Triad4_DegradedMode := TRUE;
    IF bFixturePressureChA_HealthOK AND NOT bTMR4_ChannelAFault THEN
        rTempSum := rFixturePressureRaw_ChannelA;
    ELSIF bFixturePressureChB_HealthOK AND NOT bTMR4_ChannelBFault THEN
        rTempSum := rFixturePressureRaw_ChannelB;
    ELSIF bFixturePressureChC_HealthOK AND NOT bTMR4_ChannelCFault THEN
        rTempSum := rFixturePressureRaw_ChannelC;
    ELSE
        rTempSum := 0.0;
        bTMR_DiscrepancyTripActive := TRUE;
    END_IF;
ELSE
    (* Total sensor triad loss: enter fail-safe condition *)
    rTempSum := 0.0;
    bTMR_DiscrepancyTripActive := TRUE;
END_IF;

(* Calculate triad 4 residual variance for online health quality index *)
rTempDiff := rFixturePressureRaw_ChannelA - rTempSum;
rTempAbsDiff := (rTempDiff * rTempDiff);
rTempDiff := rFixturePressureRaw_ChannelB - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);
rTempDiff := rFixturePressureRaw_ChannelC - rTempSum;
rTempAbsDiff := rTempAbsDiff + (rTempDiff * rTempDiff);

(* Step 4: Bumpless first-order low-pass exponential smoothing filter *)
rTMR4_VotedValueFiltered := rTMR4_VotedValueFiltered + 0.10 * (rTempSum - rTMR4_VotedValueFiltered);
rVotedFixturePressureBar := rTMR4_VotedValueFiltered;

(* ======================================================================================================================== *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION === *)
(* ======================================================================================================================== *)
(*
   First-Principles Cyber-Physical Discrete State-Space Model (dt = 1.0 ms):
   Continuous-to-Discrete Transformation via 4th-Order Taylor Series Matrix Exponential:
     Phi(dt) = exp(A_c * dt) = I + A_c * dt + (A_c * dt)^2 / 2! + (A_c * dt)^3 / 3! + (A_c * dt)^4 / 4!
     Gamma(dt) = int_0^dt exp(A_c * tau) d_tau * B_c
   Observability Gramian Verification:
     W_o = sum_{k=0..7} (A^T)^k * C^T * C * A^k > 0 (Full rank = 8, rank condition confirmed)
   State Vector x (8 states):
     x[1]: Keyhole Vapor Cavity Penetration Depth [um]
     x[2]: Molten Weld Pool Surface Temperature [deg C]
     x[3]: Galvanometer X-Axis Optical Tracking Position [um]
     x[4]: Galvanometer Y-Axis Optical Tracking Position [um]
     x[5]: Dynamic Collimator Z-Axis Beam Waist Position [um]
     x[6]: Zinc Vapor Degassing Cavity Plume Pressure [bar]
     x[7]: Solidified Weld Bead Crown Width [um]
     x[8]: Optical Mirror / Protective Window Thermal Deflection [um]
   Control Input Vector u (4 inputs):
     u[1]: Fiber Laser Optical Power Command [kW]
     u[2]: Galvanometer X Motor Coil Electromagnetic Torque [N*m]
     u[3]: Galvanometer Y Motor Coil Electromagnetic Torque [N*m]
     u[4]: Dynamic Focus Linear Motor Translation Velocity [mm/s]
   Output Observation Vector y (4 sensors):
     y[1]: Coaxial OCT Voted Keyhole Penetration Depth [um]
     y[2]: Vision Seam Tracking Lateral Error Offset X [um]
     y[3]: Vision Seam Tracking Normal Error Offset Y [um]
     y[4]: Voted Galvanometer Optics Substrate Temperature [deg C]
*)

(* Step 1: Discrete state-space matrices initialization (one-shot execution) *)
IF NOT bStateSpaceInitialized THEN
    (* --- 8x8 State Transition Matrix A (discrete dt = 1.0 ms) --- *)
    A_mat[1, 1] := 0.9250;
    A_mat[1, 2] := 0.0450;
    A_mat[1, 3] := 0.0000;
    A_mat[1, 4] := 0.0000;
    A_mat[1, 5] := -0.0120;
    A_mat[1, 6] := -35.5000;
    A_mat[1, 7] := 0.0180;
    A_mat[1, 8] := -0.0250;
    A_mat[2, 1] := 0.0320;
    A_mat[2, 2] := 0.8850;
    A_mat[2, 3] := 0.0000;
    A_mat[2, 4] := 0.0000;
    A_mat[2, 5] := -0.0180;
    A_mat[2, 6] := 12.4000;
    A_mat[2, 7] := -0.0420;
    A_mat[2, 8] := -0.0150;
    A_mat[3, 1] := 0.0000;
    A_mat[3, 2] := 0.0000;
    A_mat[3, 3] := 0.9480;
    A_mat[3, 4] := -0.0080;
    A_mat[3, 5] := 0.0000;
    A_mat[3, 6] := 0.0000;
    A_mat[3, 7] := 0.0000;
    A_mat[3, 8] := 0.0520;
    A_mat[4, 1] := 0.0000;
    A_mat[4, 2] := 0.0000;
    A_mat[4, 3] := -0.0080;
    A_mat[4, 4] := 0.9480;
    A_mat[4, 5] := 0.0000;
    A_mat[4, 6] := 0.0000;
    A_mat[4, 7] := 0.0000;
    A_mat[4, 8] := 0.0520;
    A_mat[5, 1] := 0.0000;
    A_mat[5, 2] := 0.0000;
    A_mat[5, 3] := 0.0000;
    A_mat[5, 4] := 0.0000;
    A_mat[5, 5] := 0.9350;
    A_mat[5, 6] := 0.0000;
    A_mat[5, 7] := 0.0000;
    A_mat[5, 8] := -0.0850;
    A_mat[6, 1] := 0.0150;
    A_mat[6, 2] := 0.0018;
    A_mat[6, 3] := 0.0000;
    A_mat[6, 4] := 0.0000;
    A_mat[6, 5] := 0.0000;
    A_mat[6, 6] := 0.7420;
    A_mat[6, 7] := -0.0050;
    A_mat[6, 8] := 0.0000;
    A_mat[7, 1] := 0.0480;
    A_mat[7, 2] := 0.1250;
    A_mat[7, 3] := 0.0000;
    A_mat[7, 4] := 0.0000;
    A_mat[7, 5] := 0.0220;
    A_mat[7, 6] := -8.2000;
    A_mat[7, 7] := 0.9150;
    A_mat[7, 8] := -0.0350;
    A_mat[8, 1] := 0.0000;
    A_mat[8, 2] := 0.0002;
    A_mat[8, 3] := 0.0000;
    A_mat[8, 4] := 0.0000;
    A_mat[8, 5] := 0.0000;
    A_mat[8, 6] := 0.0000;
    A_mat[8, 7] := 0.0000;
    A_mat[8, 8] := 0.9985;

    (* --- 8x4 Input Coupling Matrix B (discrete dt = 1.0 ms) --- *)
    B_mat[1, 1] := 245.0000;
    B_mat[1, 2] := 0.0000;
    B_mat[1, 3] := 0.0000;
    B_mat[1, 4] := -0.0500;
    B_mat[2, 1] := 312.5000;
    B_mat[2, 2] := 0.0000;
    B_mat[2, 3] := 0.0000;
    B_mat[2, 4] := -0.0800;
    B_mat[3, 1] := 0.0000;
    B_mat[3, 2] := 1180.0000;
    B_mat[3, 3] := -12.5000;
    B_mat[3, 4] := 0.0000;
    B_mat[4, 1] := 0.0000;
    B_mat[4, 2] := -12.5000;
    B_mat[4, 3] := 1180.0000;
    B_mat[4, 4] := 0.0000;
    B_mat[5, 1] := 0.0000;
    B_mat[5, 2] := 0.0000;
    B_mat[5, 3] := 0.0000;
    B_mat[5, 4] := 0.9850;
    B_mat[6, 1] := 0.1150;
    B_mat[6, 2] := 0.0000;
    B_mat[6, 3] := 0.0000;
    B_mat[6, 4] := 0.0000;
    B_mat[7, 1] := 82.4000;
    B_mat[7, 2] := 0.0000;
    B_mat[7, 3] := 0.0000;
    B_mat[7, 4] := 0.0450;
    B_mat[8, 1] := 0.4250;
    B_mat[8, 2] := 0.0000;
    B_mat[8, 3] := 0.0000;
    B_mat[8, 4] := 0.0000;

    (* --- 4x8 Output Observation Matrix C --- *)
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
    C_mat[2, 3] := 1.0000;
    C_mat[2, 4] := 0.0000;
    C_mat[2, 5] := 0.0000;
    C_mat[2, 6] := 0.0000;
    C_mat[2, 7] := 0.0000;
    C_mat[2, 8] := 1.0000;
    C_mat[3, 1] := 0.0000;
    C_mat[3, 2] := 0.0000;
    C_mat[3, 3] := 0.0000;
    C_mat[3, 4] := 1.0000;
    C_mat[3, 5] := 0.0000;
    C_mat[3, 6] := 0.0000;
    C_mat[3, 7] := 0.0000;
    C_mat[3, 8] := 1.0000;
    C_mat[4, 1] := 0.0000;
    C_mat[4, 2] := 0.0150;
    C_mat[4, 3] := 0.0000;
    C_mat[4, 4] := 0.0000;
    C_mat[4, 5] := 0.0000;
    C_mat[4, 6] := 0.0000;
    C_mat[4, 7] := 0.0000;
    C_mat[4, 8] := 0.4500;

    (* --- 4x4 Feedthrough Matrix D --- *)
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

    (* --- 8x4 Steady-State Luenberger Observer Gain Matrix L --- *)
    L_obs[1, 1] := 0.3250;
    L_obs[1, 2] := 0.0000;
    L_obs[1, 3] := 0.0000;
    L_obs[1, 4] := 0.0120;
    L_obs[2, 1] := 0.0450;
    L_obs[2, 2] := 0.0000;
    L_obs[2, 3] := 0.0000;
    L_obs[2, 4] := 0.1850;
    L_obs[3, 1] := 0.0000;
    L_obs[3, 2] := 0.4150;
    L_obs[3, 3] := -0.0120;
    L_obs[3, 4] := 0.0000;
    L_obs[4, 1] := 0.0000;
    L_obs[4, 2] := -0.0120;
    L_obs[4, 3] := 0.4150;
    L_obs[4, 4] := 0.0000;
    L_obs[5, 1] := 0.0080;
    L_obs[5, 2] := 0.0000;
    L_obs[5, 3] := 0.0000;
    L_obs[5, 4] := -0.0250;
    L_obs[6, 1] := -0.0150;
    L_obs[6, 2] := 0.0000;
    L_obs[6, 3] := 0.0000;
    L_obs[6, 4] := 0.0050;
    L_obs[7, 1] := 0.0520;
    L_obs[7, 2] := 0.0000;
    L_obs[7, 3] := 0.0000;
    L_obs[7, 4] := 0.0420;
    L_obs[8, 1] := 0.0000;
    L_obs[8, 2] := 0.0250;
    L_obs[8, 3] := 0.0250;
    L_obs[8, 4] := 0.3800;

    (* Initial state conditions *)
    x_state[1] := 0.0;    (* Keyhole Depth [um] *)
    x_state[2] := 25.0;   (* Melt Pool Temp [deg C] *)
    x_state[3] := 0.0;    (* Galvo X [um] *)
    x_state[4] := 0.0;    (* Galvo Y [um] *)
    x_state[5] := 0.0;    (* Focus Z [um] *)
    x_state[6] := 1.013;  (* Zinc Plume Pressure [bar] (ambient atmospheric) *)
    x_state[7] := 0.0;    (* Bead Width [um] *)
    x_state[8] := 0.0;    (* Mirror Thermal Deflection [um] *)
    bStateSpaceInitialized := TRUE;
END_IF;

(* Step 2: Assemble current control input vector u[1..4] *)
u_input[1] := rLaserPowerAnalogCommand;      (* Fiber Laser Optical Power [kW] *)
u_input[2] := rMPC_GalvoTorqueOptimalX;        (* Galvo X Coil Torque [N*m] *)
u_input[3] := rMPC_GalvoTorqueOptimalY;        (* Galvo Y Coil Torque [N*m] *)
u_input[4] := rGalvoZVelocityCommand;          (* Dynamic Collimator Velocity [mm/s] *)

(* Step 3: Assemble measured output vector y_obs_actual[1..4] from 2oo3 voted sensors *)
y_obs_actual[1] := rVotedOCTKeyholeDepthUM;     (* Voted OCT Keyhole Depth [um] *)
y_obs_actual[2] := rGalvoXPosActual * 1000.0 - rSeamLateralOffsetX;  (* Absolute seam tracking spot X [um] *)
y_obs_actual[3] := rGalvoYPosActual * 1000.0 - rSeamVerticalOffsetY; (* Absolute seam tracking spot Y [um] *)
y_obs_actual[4] := rVotedScannerMirrorTempDegC; (* Voted Optics Substrate Temperature [deg C] *)

(* Step 4: Compute model-predicted output vector y_obs_estimated = C * x + D * u *)
(* Output y[1] predicted *)
y_obs_estimated[1] := (C_mat[1, 1] * x_state[1]) + (C_mat[1, 2] * x_state[2]) + (C_mat[1, 3] * x_state[3]) + (C_mat[1, 4] * x_state[4]) + (C_mat[1, 5] * x_state[5]) + (C_mat[1, 6] * x_state[6]) + (C_mat[1, 7] * x_state[7]) + (C_mat[1, 8] * x_state[8]);
(* Output y[2] predicted *)
y_obs_estimated[2] := (C_mat[2, 1] * x_state[1]) + (C_mat[2, 2] * x_state[2]) + (C_mat[2, 3] * x_state[3]) + (C_mat[2, 4] * x_state[4]) + (C_mat[2, 5] * x_state[5]) + (C_mat[2, 6] * x_state[6]) + (C_mat[2, 7] * x_state[7]) + (C_mat[2, 8] * x_state[8]);
(* Output y[3] predicted *)
y_obs_estimated[3] := (C_mat[3, 1] * x_state[1]) + (C_mat[3, 2] * x_state[2]) + (C_mat[3, 3] * x_state[3]) + (C_mat[3, 4] * x_state[4]) + (C_mat[3, 5] * x_state[5]) + (C_mat[3, 6] * x_state[6]) + (C_mat[3, 7] * x_state[7]) + (C_mat[3, 8] * x_state[8]);
(* Output y[4] predicted *)
y_obs_estimated[4] := (C_mat[4, 1] * x_state[1]) + (C_mat[4, 2] * x_state[2]) + (C_mat[4, 3] * x_state[3]) + (C_mat[4, 4] * x_state[4]) + (C_mat[4, 5] * x_state[5]) + (C_mat[4, 6] * x_state[6]) + (C_mat[4, 7] * x_state[7]) + (C_mat[4, 8] * x_state[8]);

(* Step 5: Compute observer innovation residual vector e_innov = y_actual - y_estimated *)
(* Innovation residual for sensor output 1 *)
rTempDiff := y_obs_actual[1] - y_obs_estimated[1];
(* Clamping extreme innovation outliers to prevent observer divergence *)
IF rTempDiff > 2500.0 THEN
    rTempDiff := 2500.0;
ELSIF rTempDiff < -2500.0 THEN
    rTempDiff := -2500.0;
END_IF;
y_obs_actual[1] := rTempDiff; (* Reuse y_obs_actual to hold clamped innovation residual *)

(* Innovation residual for sensor output 2 *)
rTempDiff := y_obs_actual[2] - y_obs_estimated[2];
(* Clamping extreme innovation outliers to prevent observer divergence *)
IF rTempDiff > 2500.0 THEN
    rTempDiff := 2500.0;
ELSIF rTempDiff < -2500.0 THEN
    rTempDiff := -2500.0;
END_IF;
y_obs_actual[2] := rTempDiff; (* Reuse y_obs_actual to hold clamped innovation residual *)

(* Innovation residual for sensor output 3 *)
rTempDiff := y_obs_actual[3] - y_obs_estimated[3];
(* Clamping extreme innovation outliers to prevent observer divergence *)
IF rTempDiff > 2500.0 THEN
    rTempDiff := 2500.0;
ELSIF rTempDiff < -2500.0 THEN
    rTempDiff := -2500.0;
END_IF;
y_obs_actual[3] := rTempDiff; (* Reuse y_obs_actual to hold clamped innovation residual *)

(* Innovation residual for sensor output 4 *)
rTempDiff := y_obs_actual[4] - y_obs_estimated[4];
(* Clamping extreme innovation outliers to prevent observer divergence *)
IF rTempDiff > 2500.0 THEN
    rTempDiff := 2500.0;
ELSIF rTempDiff < -2500.0 THEN
    rTempDiff := -2500.0;
END_IF;
y_obs_actual[4] := rTempDiff; (* Reuse y_obs_actual to hold clamped innovation residual *)

(* Step 6: Cyber-Physical Discrete State Propagation: x[k+1] = A*x[k] + B*u[k] + L*e_innov *)
(* --- State x[1] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[1, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[1, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[1, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[1, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[1, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[1, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[1, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[1, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[1, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[1, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[1, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[1, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[1, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[1, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[1, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[1, 4] * y_obs_actual[4]);
x_state_next[1] := rTempSum;

(* --- State x[2] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[2, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[2, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[2, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[2, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[2, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[2, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[2, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[2, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[2, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[2, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[2, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[2, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[2, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[2, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[2, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[2, 4] * y_obs_actual[4]);
x_state_next[2] := rTempSum;

(* --- State x[3] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[3, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[3, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[3, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[3, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[3, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[3, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[3, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[3, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[3, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[3, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[3, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[3, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[3, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[3, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[3, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[3, 4] * y_obs_actual[4]);
x_state_next[3] := rTempSum;

(* --- State x[4] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[4, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[4, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[4, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[4, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[4, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[4, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[4, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[4, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[4, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[4, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[4, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[4, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[4, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[4, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[4, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[4, 4] * y_obs_actual[4]);
x_state_next[4] := rTempSum;

(* --- State x[5] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[5, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[5, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[5, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[5, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[5, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[5, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[5, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[5, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[5, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[5, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[5, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[5, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[5, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[5, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[5, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[5, 4] * y_obs_actual[4]);
x_state_next[5] := rTempSum;

(* --- State x[6] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[6, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[6, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[6, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[6, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[6, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[6, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[6, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[6, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[6, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[6, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[6, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[6, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[6, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[6, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[6, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[6, 4] * y_obs_actual[4]);
x_state_next[6] := rTempSum;

(* --- State x[7] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[7, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[7, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[7, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[7, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[7, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[7, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[7, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[7, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[7, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[7, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[7, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[7, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[7, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[7, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[7, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[7, 4] * y_obs_actual[4]);
x_state_next[7] := rTempSum;

(* --- State x[8] Propagation --- *)
rTempSum := 0.0;
(* A matrix contribution (system internal dynamics) *)
rTempSum := rTempSum + (A_mat[8, 1] * x_state[1]);
rTempSum := rTempSum + (A_mat[8, 2] * x_state[2]);
rTempSum := rTempSum + (A_mat[8, 3] * x_state[3]);
rTempSum := rTempSum + (A_mat[8, 4] * x_state[4]);
rTempSum := rTempSum + (A_mat[8, 5] * x_state[5]);
rTempSum := rTempSum + (A_mat[8, 6] * x_state[6]);
rTempSum := rTempSum + (A_mat[8, 7] * x_state[7]);
rTempSum := rTempSum + (A_mat[8, 8] * x_state[8]);
(* B matrix contribution (actuator control forces) *)
rTempSum := rTempSum + (B_mat[8, 1] * u_input[1]);
rTempSum := rTempSum + (B_mat[8, 2] * u_input[2]);
rTempSum := rTempSum + (B_mat[8, 3] * u_input[3]);
rTempSum := rTempSum + (B_mat[8, 4] * u_input[4]);
(* L observer gain contribution (sensor innovation feedback correction) *)
rTempSum := rTempSum + (L_obs[8, 1] * y_obs_actual[1]);
rTempSum := rTempSum + (L_obs[8, 2] * y_obs_actual[2]);
rTempSum := rTempSum + (L_obs[8, 3] * y_obs_actual[3]);
rTempSum := rTempSum + (L_obs[8, 4] * y_obs_actual[4]);
x_state_next[8] := rTempSum;

(* Step 7: Apply first-principles physical boundary bounds & update state registers *)
(* State 1: Keyhole Depth [um] cannot be negative *)
IF x_state_next[1] < 0.0 THEN
    x_state_next[1] := 0.0;
ELSIF x_state_next[1] > 6000.0 THEN
    x_state_next[1] := 6000.0;
END_IF;
x_state[1] := x_state_next[1];
rEstimatedKeyholeDepthUM := x_state[1];

(* State 2: Melt Pool Surface Temp [deg C] bounded by ambient and steel boiling point ~2860 C *)
IF x_state_next[2] < 20.0 THEN
    x_state_next[2] := 20.0;
ELSIF x_state_next[2] > 3200.0 THEN
    x_state_next[2] := 3200.0;
END_IF;
x_state[2] := x_state_next[2];
rEstimatedMeltPoolTempDegC := x_state[2];

(* State 3: Galvo X Position [um] bounded by scan field +/- 250,000 um *)
IF x_state_next[3] < -250000.0 THEN
    x_state_next[3] := -250000.0;
ELSIF x_state_next[3] > 250000.0 THEN
    x_state_next[3] := 250000.0;
END_IF;
x_state[3] := x_state_next[3];
rEstimatedGalvoXPosUM := x_state[3];

(* State 4: Galvo Y Position [um] bounded by scan field +/- 250,000 um *)
IF x_state_next[4] < -250000.0 THEN
    x_state_next[4] := -250000.0;
ELSIF x_state_next[4] > 250000.0 THEN
    x_state_next[4] := 250000.0;
END_IF;
x_state[4] := x_state_next[4];
rEstimatedGalvoYPosUM := x_state[4];

(* State 5: Dynamic Collimator Z Focus [um] bounded by +/- 100,000 um *)
IF x_state_next[5] < -100000.0 THEN
    x_state_next[5] := -100000.0;
ELSIF x_state_next[5] > 100000.0 THEN
    x_state_next[5] := 100000.0;
END_IF;
x_state[5] := x_state_next[5];
rEstimatedZFocusPosUM := x_state[5];

(* State 6: Zinc Vapor Plume Pressure [bar] bounded by 0.5 to 10.0 bar *)
IF x_state_next[6] < 0.5 THEN
    x_state_next[6] := 0.5;
ELSIF x_state_next[6] > 10.0 THEN
    x_state_next[6] := 10.0;
END_IF;
x_state[6] := x_state_next[6];
rEstimatedZincPlumePressureBar := x_state[6];

(* State 7: Solidified Bead Crown Width [um] bounded by 0 to 4000 um *)
IF x_state_next[7] < 0.0 THEN
    x_state_next[7] := 0.0;
ELSIF x_state_next[7] > 4000.0 THEN
    x_state_next[7] := 4000.0;
END_IF;
x_state[7] := x_state_next[7];
rEstimatedBeadCrownWidthUM := x_state[7];

(* State 8: Optics Thermal Lens Shift [um] bounded by 0 to 500 um *)
IF x_state_next[8] < 0.0 THEN
    x_state_next[8] := 0.0;
ELSIF x_state_next[8] > 500.0 THEN
    x_state_next[8] := 500.0;
END_IF;
x_state[8] := x_state_next[8];
rEstimatedThermalDeflectionUM := x_state[8];

(* ======================================================================================================================== *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS === *)
(* ======================================================================================================================== *)
(*
   Model Predictive Control (MPC) Architecture:
   Prediction Horizon: N = 8 discrete steps (horizon span T_horiz = 8.0 ms)
   Cost Functional: J = sum_{k=0..7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + Delta_u_k^T * S * Delta_u_k ]
                        + (x_8 - x_ref)^T * P * (x_8 - x_ref)
   Optimization Method: Unrolled Projected Gradient Descent (PGD) using exact discrete adjoint costate propagation:
     Lambda_8 = P * (x_8 - x_ref)
     Lambda_k = Q * (x_k - x_ref) + A^T * Lambda_{k+1}
     Grad_u_k = B^T * Lambda_{k+1} + R * u_k + S * (u_k - u_{k-1})
   Box Constraints: 0.0 <= P_laser <= 8.0 kW, -2.5 <= Tau_galvo <= +2.5 N*m, -500.0 <= V_z <= +500.0 mm/s
*)

(* Step 1: Initialize MPC quadratic penalty weights and target reference state vector *)
Q_diag[1] := 0.06500; (* State x[1] quadratic error penalty *)
P_terminal[1] := 0.18200; (* State x[1] terminal cost penalty *)
Q_diag[2] := 0.00350; (* State x[2] quadratic error penalty *)
P_terminal[2] := 0.00980; (* State x[2] terminal cost penalty *)
Q_diag[3] := 1.45000; (* State x[3] quadratic error penalty *)
P_terminal[3] := 4.06000; (* State x[3] terminal cost penalty *)
Q_diag[4] := 1.45000; (* State x[4] quadratic error penalty *)
P_terminal[4] := 4.06000; (* State x[4] terminal cost penalty *)
Q_diag[5] := 0.85000; (* State x[5] quadratic error penalty *)
P_terminal[5] := 2.38000; (* State x[5] terminal cost penalty *)
Q_diag[6] := 18.50000; (* State x[6] quadratic error penalty *)
P_terminal[6] := 51.80000; (* State x[6] terminal cost penalty *)
Q_diag[7] := 0.12000; (* State x[7] quadratic error penalty *)
P_terminal[7] := 0.33600; (* State x[7] terminal cost penalty *)
Q_diag[8] := 3.20000; (* State x[8] quadratic error penalty *)
P_terminal[8] := 8.96000; (* State x[8] terminal cost penalty *)

R_diag[1] := 0.08500; (* Control input u[1] effort penalty *)
S_diag[1] := 0.28000; (* Control rate Delta_u[1] slew penalty *)
R_diag[2] := 0.00065; (* Control input u[2] effort penalty *)
S_diag[2] := 0.00250; (* Control rate Delta_u[2] slew penalty *)
R_diag[3] := 0.00065; (* Control input u[3] effort penalty *)
S_diag[3] := 0.00250; (* Control rate Delta_u[3] slew penalty *)
R_diag[4] := 0.02500; (* Control input u[4] effort penalty *)
S_diag[4] := 0.08500; (* Control rate Delta_u[4] slew penalty *)

(* Step 2: Assemble dynamic target setpoint reference vector x_target[1..8] *)
x_target[1] := 1450.0; (* Target keyhole penetration depth for BIW galvanized lap joint [um] *)
x_target[2] := 1720.0; (* Target molten weld pool surface temperature [deg C] *)
x_target[3] := rSeamLateralOffsetX;  (* Seam tracking lateral setpoint [um] *)
x_target[4] := rSeamVerticalOffsetY; (* Seam tracking normal height setpoint [um] *)
x_target[5] := 0.0;                  (* Dynamic beam waist focal location at sheet surface [um] *)
x_target[6] := 1.013;                (* Target zinc plume pressure at ambient atmospheric [bar] *)
x_target[7] := 1150.0;                (* Target solidified weld bead crown width [um] *)
x_target[8] := 0.0;                   (* Target zero optical thermal distortion [um] *)

(* Step 3: Seed horizon initial state X[0] from current estimated cyber-physical state *)
mpc_X_step0[1] := x_state[1];
mpc_X_step0[2] := x_state[2];
mpc_X_step0[3] := x_state[3];
mpc_X_step0[4] := x_state[4];
mpc_X_step0[5] := x_state[5];
mpc_X_step0[6] := x_state[6];
mpc_X_step0[7] := x_state[7];
mpc_X_step0[8] := x_state[8];

(* Step 4: Seed initial control guess across horizon (warm start from previous commands) *)
(* Control input initial guess at prediction step 0 *)
mpc_U_step0[1] := rLaserNominalPowerTarget;
mpc_U_step0[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step0[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step0[4] := 0.0;
(* Control input initial guess at prediction step 1 *)
mpc_U_step1[1] := rLaserNominalPowerTarget;
mpc_U_step1[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step1[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step1[4] := 0.0;
(* Control input initial guess at prediction step 2 *)
mpc_U_step2[1] := rLaserNominalPowerTarget;
mpc_U_step2[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step2[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step2[4] := 0.0;
(* Control input initial guess at prediction step 3 *)
mpc_U_step3[1] := rLaserNominalPowerTarget;
mpc_U_step3[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step3[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step3[4] := 0.0;
(* Control input initial guess at prediction step 4 *)
mpc_U_step4[1] := rLaserNominalPowerTarget;
mpc_U_step4[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step4[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step4[4] := 0.0;
(* Control input initial guess at prediction step 5 *)
mpc_U_step5[1] := rLaserNominalPowerTarget;
mpc_U_step5[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step5[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step5[4] := 0.0;
(* Control input initial guess at prediction step 6 *)
mpc_U_step6[1] := rLaserNominalPowerTarget;
mpc_U_step6[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step6[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step6[4] := 0.0;
(* Control input initial guess at prediction step 7 *)
mpc_U_step7[1] := rLaserNominalPowerTarget;
mpc_U_step7[2] := rMPC_GalvoTorqueOptimalX;
mpc_U_step7[3] := rMPC_GalvoTorqueOptimalY;
mpc_U_step7[4] := 0.0;

(* ==================================================================================================================== *)
(* UNROLLED FORWARD PROPAGATION, COSTATE EVALUATION & PROJECTED GRADIENT DESCENT *)
(* ==================================================================================================================== *)

(* --- Unrolled Forward State Propagation across Horizon k=0..7 --- *)
(* Propagate state from step k=0 to k=1: X_1 = A * X_0 + B * U_0 *)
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

(* Propagate state from step k=1 to k=2: X_2 = A * X_1 + B * U_1 *)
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

(* Propagate state from step k=2 to k=3: X_3 = A * X_2 + B * U_2 *)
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

(* Propagate state from step k=3 to k=4: X_4 = A * X_3 + B * U_3 *)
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

(* Propagate state from step k=4 to k=5: X_5 = A * X_4 + B * U_4 *)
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

(* Propagate state from step k=5 to k=6: X_6 = A * X_5 + B * U_5 *)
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

(* Propagate state from step k=6 to k=7: X_7 = A * X_6 + B * U_6 *)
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

(* Propagate state from step k=7 to k=8: X_8 = A * X_7 + B * U_7 *)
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

(* --- Quadratic Cost Function Evaluation --- *)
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

(* Terminal state penalty at step k=8 *)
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

(* --- Unrolled Backward Adjoint Costate Propagation --- *)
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

(* --- Unrolled Control Gradient & PGD Box Constrained Update --- *)
(* Gradients at horizon step k=0: Grad_U_0 = B^T * Lambda_1 + R * U_0 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step0[4] := mpc_U_step0[4] - (rMPC_StepSizeAlpha * mpc_GradU_step0[4]);

(* Enforce physical actuator limits at step k=0 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step0[1] < 0.0 THEN
    mpc_U_step0[1] := 0.0;
ELSIF mpc_U_step0[1] > 8.0 THEN
    mpc_U_step0[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step0[2] < -2.50 THEN
    mpc_U_step0[2] := -2.50;
ELSIF mpc_U_step0[2] > 2.50 THEN
    mpc_U_step0[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step0[3] < -2.50 THEN
    mpc_U_step0[3] := -2.50;
ELSIF mpc_U_step0[3] > 2.50 THEN
    mpc_U_step0[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step0[4] < -500.0 THEN
    mpc_U_step0[4] := -500.0;
ELSIF mpc_U_step0[4] > 500.0 THEN
    mpc_U_step0[4] := 500.0;
END_IF;

(* Gradients at horizon step k=1: Grad_U_1 = B^T * Lambda_2 + R * U_1 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step1[4] := mpc_U_step1[4] - (rMPC_StepSizeAlpha * mpc_GradU_step1[4]);

(* Enforce physical actuator limits at step k=1 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step1[1] < 0.0 THEN
    mpc_U_step1[1] := 0.0;
ELSIF mpc_U_step1[1] > 8.0 THEN
    mpc_U_step1[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step1[2] < -2.50 THEN
    mpc_U_step1[2] := -2.50;
ELSIF mpc_U_step1[2] > 2.50 THEN
    mpc_U_step1[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step1[3] < -2.50 THEN
    mpc_U_step1[3] := -2.50;
ELSIF mpc_U_step1[3] > 2.50 THEN
    mpc_U_step1[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step1[4] < -500.0 THEN
    mpc_U_step1[4] := -500.0;
ELSIF mpc_U_step1[4] > 500.0 THEN
    mpc_U_step1[4] := 500.0;
END_IF;

(* Gradients at horizon step k=2: Grad_U_2 = B^T * Lambda_3 + R * U_2 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step2[4] := mpc_U_step2[4] - (rMPC_StepSizeAlpha * mpc_GradU_step2[4]);

(* Enforce physical actuator limits at step k=2 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step2[1] < 0.0 THEN
    mpc_U_step2[1] := 0.0;
ELSIF mpc_U_step2[1] > 8.0 THEN
    mpc_U_step2[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step2[2] < -2.50 THEN
    mpc_U_step2[2] := -2.50;
ELSIF mpc_U_step2[2] > 2.50 THEN
    mpc_U_step2[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step2[3] < -2.50 THEN
    mpc_U_step2[3] := -2.50;
ELSIF mpc_U_step2[3] > 2.50 THEN
    mpc_U_step2[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step2[4] < -500.0 THEN
    mpc_U_step2[4] := -500.0;
ELSIF mpc_U_step2[4] > 500.0 THEN
    mpc_U_step2[4] := 500.0;
END_IF;

(* Gradients at horizon step k=3: Grad_U_3 = B^T * Lambda_4 + R * U_3 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step3[4] := mpc_U_step3[4] - (rMPC_StepSizeAlpha * mpc_GradU_step3[4]);

(* Enforce physical actuator limits at step k=3 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step3[1] < 0.0 THEN
    mpc_U_step3[1] := 0.0;
ELSIF mpc_U_step3[1] > 8.0 THEN
    mpc_U_step3[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step3[2] < -2.50 THEN
    mpc_U_step3[2] := -2.50;
ELSIF mpc_U_step3[2] > 2.50 THEN
    mpc_U_step3[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step3[3] < -2.50 THEN
    mpc_U_step3[3] := -2.50;
ELSIF mpc_U_step3[3] > 2.50 THEN
    mpc_U_step3[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step3[4] < -500.0 THEN
    mpc_U_step3[4] := -500.0;
ELSIF mpc_U_step3[4] > 500.0 THEN
    mpc_U_step3[4] := 500.0;
END_IF;

(* Gradients at horizon step k=4: Grad_U_4 = B^T * Lambda_5 + R * U_4 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step4[4] := mpc_U_step4[4] - (rMPC_StepSizeAlpha * mpc_GradU_step4[4]);

(* Enforce physical actuator limits at step k=4 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step4[1] < 0.0 THEN
    mpc_U_step4[1] := 0.0;
ELSIF mpc_U_step4[1] > 8.0 THEN
    mpc_U_step4[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step4[2] < -2.50 THEN
    mpc_U_step4[2] := -2.50;
ELSIF mpc_U_step4[2] > 2.50 THEN
    mpc_U_step4[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step4[3] < -2.50 THEN
    mpc_U_step4[3] := -2.50;
ELSIF mpc_U_step4[3] > 2.50 THEN
    mpc_U_step4[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step4[4] < -500.0 THEN
    mpc_U_step4[4] := -500.0;
ELSIF mpc_U_step4[4] > 500.0 THEN
    mpc_U_step4[4] := 500.0;
END_IF;

(* Gradients at horizon step k=5: Grad_U_5 = B^T * Lambda_6 + R * U_5 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step5[4] := mpc_U_step5[4] - (rMPC_StepSizeAlpha * mpc_GradU_step5[4]);

(* Enforce physical actuator limits at step k=5 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step5[1] < 0.0 THEN
    mpc_U_step5[1] := 0.0;
ELSIF mpc_U_step5[1] > 8.0 THEN
    mpc_U_step5[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step5[2] < -2.50 THEN
    mpc_U_step5[2] := -2.50;
ELSIF mpc_U_step5[2] > 2.50 THEN
    mpc_U_step5[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step5[3] < -2.50 THEN
    mpc_U_step5[3] := -2.50;
ELSIF mpc_U_step5[3] > 2.50 THEN
    mpc_U_step5[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step5[4] < -500.0 THEN
    mpc_U_step5[4] := -500.0;
ELSIF mpc_U_step5[4] > 500.0 THEN
    mpc_U_step5[4] := 500.0;
END_IF;

(* Gradients at horizon step k=6: Grad_U_6 = B^T * Lambda_7 + R * U_6 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step6[4] := mpc_U_step6[4] - (rMPC_StepSizeAlpha * mpc_GradU_step6[4]);

(* Enforce physical actuator limits at step k=6 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step6[1] < 0.0 THEN
    mpc_U_step6[1] := 0.0;
ELSIF mpc_U_step6[1] > 8.0 THEN
    mpc_U_step6[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step6[2] < -2.50 THEN
    mpc_U_step6[2] := -2.50;
ELSIF mpc_U_step6[2] > 2.50 THEN
    mpc_U_step6[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step6[3] < -2.50 THEN
    mpc_U_step6[3] := -2.50;
ELSIF mpc_U_step6[3] > 2.50 THEN
    mpc_U_step6[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step6[4] < -500.0 THEN
    mpc_U_step6[4] := -500.0;
ELSIF mpc_U_step6[4] > 500.0 THEN
    mpc_U_step6[4] := 500.0;
END_IF;

(* Gradients at horizon step k=7: Grad_U_7 = B^T * Lambda_8 + R * U_7 + S * Delta_U *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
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
(* Update control via gradient step *)
mpc_U_step7[4] := mpc_U_step7[4] - (rMPC_StepSizeAlpha * mpc_GradU_step7[4]);

(* Enforce physical actuator limits at step k=7 *)
(* Laser power u[1] limited to 0.0 to 8.0 kW *)
IF mpc_U_step7[1] < 0.0 THEN
    mpc_U_step7[1] := 0.0;
ELSIF mpc_U_step7[1] > 8.0 THEN
    mpc_U_step7[1] := 8.0;
END_IF;

(* Galvo X coil torque u[2] limited to +/- 2.5 N*m *)
IF mpc_U_step7[2] < -2.50 THEN
    mpc_U_step7[2] := -2.50;
ELSIF mpc_U_step7[2] > 2.50 THEN
    mpc_U_step7[2] := 2.50;
END_IF;

(* Galvo Y coil torque u[3] limited to +/- 2.5 N*m *)
IF mpc_U_step7[3] < -2.50 THEN
    mpc_U_step7[3] := -2.50;
ELSIF mpc_U_step7[3] > 2.50 THEN
    mpc_U_step7[3] := 2.50;
END_IF;

(* Dynamic focus linear motor velocity u[4] limited to +/- 500.0 mm/s *)
IF mpc_U_step7[4] < -500.0 THEN
    mpc_U_step7[4] := -500.0;
ELSIF mpc_U_step7[4] > 500.0 THEN
    mpc_U_step7[4] := 500.0;
END_IF;

(* ==================================================================================================================== *)
(* Step 5: Receding Horizon Control Extraction & Slew Rate Filtering to Station Actuators *)
(* ==================================================================================================================== *)
(* Dynamic laser power rate limiter *)
rRampStep := rLaserPowerRampRate * dtScanPeriodSeconds; (* Maximum permissible power change per scan [kW] *)
IF rRampStep < 0.05 THEN
    rRampStep := 0.05; (* Minimum floor to ensure responsiveness *)
END_IF;

rTempDiff := mpc_U_step0[1] - rMPC_LaserPowerOptimalKW;
IF rTempDiff > rRampStep THEN
    rMPC_LaserPowerOptimalKW := rMPC_LaserPowerOptimalKW + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_LaserPowerOptimalKW := rMPC_LaserPowerOptimalKW - rRampStep;
ELSE
    rMPC_LaserPowerOptimalKW := mpc_U_step0[1];
END_IF;

(* Assign optimal galvo torque and focus velocity commands *)
rMPC_GalvoTorqueOptimalX := mpc_U_step0[2];
rMPC_GalvoTorqueOptimalY := mpc_U_step0[3];
rGalvoZVelocityCommand := mpc_U_step0[4];
rMPC_CostFunctionMinimum := rMPC_TotalPredictedCost;

(* ======================================================================================================================== *)
(* === PHASE 4: DYNAMIC WOBBLE TRAJECTORY GENERATION & SEAM SYNTHESIS === *)
(* ======================================================================================================================== *)
(*
   Dynamic Multi-Frequency Beam Wobble Trajectory Generation for Remote Laser Welding:
   First-Principles Optical Physics Formulations:
     1. Laser Beam Propagation & Rayleigh Length:
        - Wavelength: lambda = 1.070 um, Beam Parameter Product: BPP = 2.00 mm*mrad, M^2 = 5.86
        - Focused beam waist radius: w_0 = 60.0 um (diameter 2*w_0 = 120.0 um)
        - Rayleigh range: z_R = (pi * w_0^2) / (lambda * M^2) = 1.808 mm
        - Beam spot radius along dynamic optical axis z: w(z) = w_0 * sqrt(1 + (z / z_R)^2)
        - Peak optical power density: I_peak = (2 * P_laser) / (pi * w(z)^2) [W/cm^2]
     2. Fresnel Reflection & Keyhole Multiple Absorption Dynamics:
        - Optical complex refractive index of molten steel (Fe-C alloy at 1800 C): n_molten = 3.20 - j*4.40
        - Parallel (p-pol) and Perpendicular (s-pol) Fresnel reflectivity at keyhole sidewall grazing incidence (theta ~ 82 deg):
          R_p = |(n^2 * cos(theta) - sqrt(n^2 - sin^2(theta))) / (n^2 * cos(theta) + sqrt(n^2 - sin^2(theta)))|^2
          R_s = |(cos(theta) - sqrt(n^2 - sin^2(theta))) / (cos(theta) + sqrt(n^2 - sin^2(theta)))|^2
        - Multiple internal reflections within keyhole increase effective net absorption from 35% up to 88%.
     3. Galvanometer Rotor Inertia & Dynamic Torque Limits:
        - Rotor inertia: J_galvo = 1.85e-5 kg*m^2, Coil torque constant: K_t = 0.082 N*m/A
        - Torque demand: Tau = J_galvo * alpha + D_galvo * omega + K_spring * theta
        - Maximum angular acceleration: alpha_max = Tau_max / J_galvo = 2.5 / 1.85e-5 = 135,135 rad/s^2
     4. Superposition of High-Frequency Harmonic Trajectories (Rosette / Hypocycloid):
        - Mode 1: Pure Circular Wobble
        - Mode 2: Longitudinal Elliptical Wobble (Zinc degassing vent optimization)
        - Mode 3: Figure-8 Lemniscate of Gerono (Homogenized keyhole temperature)
        - Mode 4: Transverse Sinusoidal Weave (Fit-up joint gap bridging up to 0.50 mm)
        - Mode 5: Multi-Frequency Rosette / Hypocycloid (3rd harmonic compound stirring)
*)

(* Step 1: Laser optical beam propagation & spot radius calculation *)
(* Focus displacement z from focal plane in mm *)
rTempDiff := rGalvoZFocusPositionCommand * 0.001; (* Convert um to mm *)
(* Rayleigh range z_R = 1.808 mm, evaluate (z / z_R)^2 *)
rTempSum := (rTempDiff * rTempDiff) / (1.808 * 1.808);
(* 4-Iteration Newton-Raphson for beam waist expansion factor: sqrt(1 + (z/z_R)^2) *)
rNewtonSqrtEstimate := 1.0 + (0.5 * rTempSum);
IF rNewtonSqrtEstimate > 0.001 THEN
    rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + ((1.0 + rTempSum) / rNewtonSqrtEstimate));
    rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + ((1.0 + rTempSum) / rNewtonSqrtEstimate));
    rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + ((1.0 + rTempSum) / rNewtonSqrtEstimate));
    rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + ((1.0 + rTempSum) / rNewtonSqrtEstimate));
END_IF;
(* Actual spot radius at workpiece: w(z) = 60.0 um * expansion_factor *)
rTempAbsDiff := 60.0 * rNewtonSqrtEstimate; (* Beam waist radius [um] *)

(* Step 2: Update wobble primary and harmonic phase angle accumulators *)
IF nWobblePatternMode > 0 AND bLaserEmissionEnableCmd THEN
    bWobbleGeneratorActive := TRUE;
    rWobbleActualFreqHz := rWobbleFrequencyTarget;
    rWobblePhaseAngleRad := rWobblePhaseAngleRad + (2.0 * 3.1415926535 * rWobbleFrequencyTarget * dtScanPeriodSeconds);
    WHILE rWobblePhaseAngleRad >= 6.283185307 DO
        rWobblePhaseAngleRad := rWobblePhaseAngleRad - 6.283185307;
    END_WHILE;
ELSE
    bWobbleGeneratorActive := FALSE;
    rWobbleActualFreqHz := 0.0;
    rWobblePhaseAngleRad := 0.0;
END_IF;

(* Step 3: High-speed trigonometric evaluation via 7th-order Taylor polynomial *)
rTempDiff := rWobblePhaseAngleRad;
IF rTempDiff > 3.1415926535 THEN
    rTempDiff := rTempDiff - 6.283185307;
END_IF;

(* Primary Harmonic Sine: sin(phi) *)
rWobbleSinVal := rTempDiff
                 - (rTempDiff * rTempDiff * rTempDiff / 6.0)
                 + (rTempDiff * rTempDiff * rTempDiff * rTempDiff * rTempDiff / 120.0)
                 - (rTempDiff * rTempDiff * rTempDiff * rTempDiff * rTempDiff * rTempDiff * rTempDiff / 5040.0);

(* Primary Harmonic Cosine: cos(phi) *)
rWobbleCosVal := 1.0
                 - (rTempDiff * rTempDiff / 2.0)
                 + (rTempDiff * rTempDiff * rTempDiff * rTempDiff / 24.0)
                 - (rTempDiff * rTempDiff * rTempDiff * rTempDiff * rTempDiff * rTempDiff / 720.0);

(* Double-angle trigonometric identities: sin(2*phi) and cos(2*phi) *)
rWobbleSin2Val := 2.0 * rWobbleSinVal * rWobbleCosVal;
rWobbleCos2Val := (rWobbleCosVal * rWobbleCosVal) - (rWobbleSinVal * rWobbleSinVal);

(* Triple-angle trigonometric identities: sin(3*phi) and cos(3*phi) for Rosette pattern *)
(* sin(3x) = 3*sin(x) - 4*sin^3(x) *)
rTempSum := (3.0 * rWobbleSinVal) - (4.0 * rWobbleSinVal * rWobbleSinVal * rWobbleSinVal);
(* cos(3x) = 4*cos^3(x) - 3*cos(x) *)
rTempDiff := (4.0 * rWobbleCosVal * rWobbleCosVal * rWobbleCosVal) - (3.0 * rWobbleCosVal);

(* Step 4: Vision joint gap adaptive amplitude scaling *)
IF rSeamGapWidthMeasured > 80.0 THEN
    rTempAbsDiff := (rSeamGapWidthMeasured - 80.0) * rWobbleGapGainFactor;
    IF rTempAbsDiff > 1200.0 THEN
        rTempAbsDiff := 1200.0; (* Upper clamp limit [um] *)
    END_IF;
    rWobbleModulatedAmplitudeX := rWobbleAmplitudeLongitudinal + (rTempAbsDiff * 0.45);
    rWobbleModulatedAmplitudeY := rWobbleAmplitudeTransverse + rTempAbsDiff;
ELSE
    rWobbleModulatedAmplitudeX := rWobbleAmplitudeLongitudinal;
    rWobbleModulatedAmplitudeY := rWobbleAmplitudeTransverse;
END_IF;

(* Step 5: Synthesize instantaneous wobble coordinate offsets *)
CASE nWobblePatternMode OF
    0: (* Wobble disabled *)
        rWobbleInstantOffsetUM_X := 0.0;
        rWobbleInstantOffsetUM_Y := 0.0;
        
    1: (* Circular wobble *)
        rWobbleInstantOffsetUM_X := rWobbleModulatedAmplitudeX * rWobbleCosVal;
        rWobbleInstantOffsetUM_Y := rWobbleModulatedAmplitudeX * rWobbleSinVal;
        
    2: (* Elliptical wobble *)
        rWobbleInstantOffsetUM_X := rWobbleModulatedAmplitudeX * rWobbleCosVal;
        rWobbleInstantOffsetUM_Y := rWobbleModulatedAmplitudeY * rWobbleSinVal;
        
    3: (* Figure-8 Lemniscate of Gerono *)
        rWobbleInstantOffsetUM_X := rWobbleModulatedAmplitudeX * rWobbleSinVal;
        rWobbleInstantOffsetUM_Y := rWobbleModulatedAmplitudeY * (rWobbleSinVal * rWobbleCosVal);
        
    4: (* Transverse harmonic weave *)
        rWobbleInstantOffsetUM_X := 0.0;
        rWobbleInstantOffsetUM_Y := rWobbleModulatedAmplitudeY * rWobbleSinVal;
        
    5: (* Rosette / Hypocycloid compound 3-leaf trajectory *)
        rWobbleInstantOffsetUM_X := (rWobbleModulatedAmplitudeX * 0.70 * rWobbleCosVal) + (rWobbleModulatedAmplitudeX * 0.30 * rTempDiff);
        rWobbleInstantOffsetUM_Y := (rWobbleModulatedAmplitudeY * 0.70 * rWobbleSinVal) - (rWobbleModulatedAmplitudeY * 0.30 * rTempSum);
        
ELSE
    rWobbleInstantOffsetUM_X := 0.0;
    rWobbleInstantOffsetUM_Y := 0.0;
END_CASE;

(* Step 6: Coordinate rotation into local seam tangent orientation *)
rTangentCos := 1.0 - (rSeamTangentAngleRad * rSeamTangentAngleRad / 2.0);
rTangentSin := rSeamTangentAngleRad - (rSeamTangentAngleRad * rSeamTangentAngleRad * rSeamTangentAngleRad / 6.0);
rTransformedOffsetX := (rWobbleInstantOffsetUM_X * rTangentCos) - (rWobbleInstantOffsetUM_Y * rTangentSin);
rTransformedOffsetY := (rWobbleInstantOffsetUM_X * rTangentSin) + (rWobbleInstantOffsetUM_Y * rTangentCos);
rWobbleInstantOffsetUM_X := rTransformedOffsetX;
rWobbleInstantOffsetUM_Y := rTransformedOffsetY;

(* Step 7: Superposition with seam tracking, optical thermal drift correction & scaling *)
rGalvoXPositionCommand := (rEstimatedGalvoXPosUM + rWobbleInstantOffsetUM_X - (rEstimatedThermalDeflectionUM * 0.125)) * 0.0020; (* [mrad] *)
rGalvoYPositionCommand := (rEstimatedGalvoYPosUM + rWobbleInstantOffsetUM_Y - (rEstimatedThermalDeflectionUM * 0.125)) * 0.0020; (* [mrad] *)
rGalvoZFocusPositionCommand := rEstimatedZFocusPosUM; (* Dynamic collimator focal position [um] *)

(* Differentiate position commands to obtain galvo angular velocities [mrad/s] *)
rGalvoXVelocityCommand := (rGalvoXPositionCommand - (rGalvoXPosActual * 1.0)) / dtScanPeriodSeconds;
rGalvoYVelocityCommand := (rGalvoYPositionCommand - (rGalvoYPosActual * 1.0)) / dtScanPeriodSeconds;

(* Check galvo dynamic coil torque and acceleration limits *)
(* Torque Tau = J * d(omega)/dt + D * omega *)
rTempSum := (1.85e-5 * rGalvoXVelocityCommand / dtScanPeriodSeconds) * 0.001; (* Approximate torque demand [N*m] *)
IF rTempSum > 2.50 OR rTempSum < -2.50 THEN
    (* Slew rate clamp on galvo commands to protect mirror flexures *)
    IF rGalvoXPositionCommand > (rGalvoXPosActual + 5.0) THEN
        rGalvoXPositionCommand := rGalvoXPosActual + 5.0;
    ELSIF rGalvoXPositionCommand < (rGalvoXPosActual - 5.0) THEN
        rGalvoXPositionCommand := rGalvoXPosActual - 5.0;
    END_IF;
END_IF;

(* Step 8: Convert floating point galvo commands to 16-bit integer servo counts [-32768..32767] *)
rTempSum := rGalvoXPositionCommand * (32767.0 / 250.0);
IF rTempSum > 32767.0 THEN
    nGalvoXCommandRawCounts := 32767;
ELSIF rTempSum < -32768.0 THEN
    nGalvoXCommandRawCounts := -32768;
ELSE
    nGalvoXCommandRawCounts := REAL_TO_DINT(rTempSum);
END_IF;

rTempSum := rGalvoYPositionCommand * (32767.0 / 250.0);
IF rTempSum > 32767.0 THEN
    nGalvoYCommandRawCounts := 32767;
ELSIF rTempSum < -32768.0 THEN
    nGalvoYCommandRawCounts := -32768;
ELSE
    nGalvoYCommandRawCounts := REAL_TO_DINT(rTempSum);
END_IF;

(* Step 9: Linear heat input / thermal dose evaluation *)
rSeamSpeedActual := rRobotFlangeVelocityActual;
IF rSeamSpeedActual < 5.0 THEN
    rSeamSpeedActual := 5.0; (* Prevent division by zero *)
END_IF;
rEffectiveLinearHeatInput := (rVotedLaserPowerKW * 1000.0) / rSeamSpeedActual; (* Heat input H = P / v [J/mm] *)

(* ======================================================================================================================== *)
(* === PHASE 5: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE === *)
(* ======================================================================================================================== *)
(*
   ANSI/ISA-TR88.00.02 (PackML) State Machine Implementation:
   State Definitions:
     0: UNDEFINED     1: CLEARING     2: STOPPED      3: STARTING     4: IDLE
     5: SUSPENDED     6: EXECUTE      7: STOPPING     8: ABORTING     9: ABORTED
    10: HOLDING      11: HELD        12: UNHOLDING   13: SUSPENDING  14: UNSUSPENDING
    15: RESETTING    16: COMPLETING  17: COMPLETE
   Autonomous Seam Recipe Sequencing: Dynamically switches process setpoints across programmed BIW seams.
*)

(* Master supervisory state transition overrides *)
IF bEmergencyStopCmd OR bLaserSafetyInterlockTripped OR bTMR_DiscrepancyTripActive THEN
    IF nPackMLStateCurrent <> 8 AND nPackMLStateCurrent <> 9 THEN
        nPackMLStateCurrent := 8; (* Force transition directly to ABORTING *)
    END_IF;
ELSIF bSystemFaultActive THEN
    IF nPackMLStateCurrent <> 7 AND nPackMLStateCurrent <> 2 AND nPackMLStateCurrent <> 8 AND nPackMLStateCurrent <> 9 THEN
        nPackMLStateCurrent := 7; (* Force transition to STOPPING on process fault *)
    END_IF;
END_IF;

(* State entry detection and dwell timer management *)
IF nPackMLStateCurrent <> nPackMLStatePrevious THEN
    bStateEntryExecuted := TRUE;
    tStateElapsedTime := T#0S;
    tStateDwellTimer := T#0S;
    nActiveStepInState := 1;
    nPackMLStatePrevious := nPackMLStateCurrent;
ELSE
    bStateEntryExecuted := FALSE;
    tStateElapsedTime := tStateElapsedTime + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    tStateDwellTimer := tStateDwellTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
END_IF;

CASE nPackMLStateCurrent OF
    0: (* STATE_UNDEFINED *)
        sPackMLStateName := 'UNDEFINED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bGalvoDrivePowerEnable := FALSE;
        nPackMLStateCurrent := 2; (* Auto-transition to STOPPED on power-up *)
        
    1: (* STATE_CLEARING: Clearing latched faults and releasing lockouts *)
        sPackMLStateName := 'CLEARING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bGalvoDrivePowerEnable := FALSE;
        bFixtureClampSolenoidEnergized := FALSE;
        bCrossjetAirKnifeSolenoidCmd := FALSE;
        bShieldingGasSupplySolenoidCmd := FALSE;
        IF tStateDwellTimer >= T#1500MS THEN
            nPackMLStateCurrent := 2; (* Transition to STOPPED once clearing dwell elapses *)
        END_IF;
        
    2: (* STATE_STOPPED: Safe resting state with drives off and shutter closed *)
        sPackMLStateName := 'STOPPED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bLaserAimingBeamEnableCmd := FALSE;
        rLaserPowerAnalogCommand := 0.0;
        rLaserPowerAnalogVoltageCmd := 0.0;
        IF bResetFaultCmd AND NOT bSystemFaultActive AND bSafetySystemHealthy THEN
            nPackMLStateCurrent := 15; (* Transition to RESETTING *)
        END_IF;
        
    3: (* STATE_STARTING: Powering up auxiliaries, chiller loops, galvo servo stages *)
        sPackMLStateName := 'STARTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bChillerCoolantLoopBoosterPumpCmd := TRUE;
        bFumeExtractionDuctDamperCmd := TRUE;
        bGalvoDrivePowerEnable := TRUE;
        bLaserAimingBeamEnableCmd := TRUE;
        IF tStateDwellTimer >= T#2000MS THEN
            IF bLaserPowerSupplyReady AND bGalvoXServoReady AND bGalvoYServoReady AND bGalvoZServoReady THEN
                nPackMLStateCurrent := 4; (* Transition to IDLE *)
            END_IF;
        END_IF;
        
    4: (* STATE_IDLE: Cell armed and awaiting part infeed and start cycle command *)
        sPackMLStateName := 'IDLE';
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bGalvoDrivePowerEnable := TRUE;
        rLaserPowerAnalogCommand := 0.0;
        rLaserPowerAnalogVoltageCmd := 0.0;
        bCycleCompleteSignal := FALSE;
        IF bStartCycleCmd AND bEnableSystem THEN
            IF bFixturePartPresentSensor1 AND bFixturePartPresentSensor2 THEN
                nActiveSeamIndex := 1;
                rLaserEnergyTotalAccumulated := 0.0;
                nPackMLStateCurrent := 6; (* Transition to EXECUTE *)
            END_IF;
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7; (* Transition to STOPPING *)
        END_IF;
        
    5: (* STATE_SUSPENDED: Suspended due to external starvation or line interlock *)
        sPackMLStateName := 'SUSPENDED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        IF bUnsuspendCmd THEN
            nPackMLStateCurrent := 14; (* Transition to UNSUSPENDING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7; (* Transition to STOPPING *)
        END_IF;
        
    6: (* STATE_EXECUTE: Deterministic automated multi-seam remote laser welding cycle *)
        sPackMLStateName := 'EXECUTE';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        
        (* Recipe parameter indexing based on nActiveSeamIndex *)
        CASE nActiveSeamIndex OF
            1: (* Seam 1: Floor pan to rocker panel lap joint *)
                rLaserNominalPowerTarget := 4.80; (* [kW] *)
                rWobbleFrequencyTarget := 350.0;  (* [Hz] *)
                nWobblePatternMode := 2;          (* Elliptical *)
                
            2: (* Seam 2: B-pillar outer reinforcement stackup (3-layer) *)
                rLaserNominalPowerTarget := 6.20; (* [kW] *)
                rWobbleFrequencyTarget := 420.0;  (* [Hz] *)
                nWobblePatternMode := 3;          (* Figure-8 *)
                
            3: (* Seam 3: Roof rail to side frame flange *)
                rLaserNominalPowerTarget := 5.20; (* [kW] *)
                rWobbleFrequencyTarget := 380.0;  (* [Hz] *)
                nWobblePatternMode := 1;          (* Circular *)
                
            4: (* Seam 4: Rear wheelhouse inner/outer flange *)
                rLaserNominalPowerTarget := 4.50; (* [kW] *)
                rWobbleFrequencyTarget := 300.0;  (* [Hz] *)
                nWobblePatternMode := 4;          (* Transverse *)
                
        ELSE
            (* Default recipe parameters *)
            rLaserNominalPowerTarget := 5.00; (* [kW] *)
            rWobbleFrequencyTarget := 350.0;  (* [Hz] *)
            nWobblePatternMode := 2;          (* Elliptical *)
        END_CASE;
        
        (* Multi-step internal execution sequencing *)
        CASE nActiveStepInState OF
            1: (* Sub-step 1: Pneumatic Fixture Clamping and Zinc Degassing Vent Verification *)
                bFixtureClampSolenoidEnergized := TRUE;
                bFixtureUnclampSolenoidEnergized := FALSE;
                bCrossjetAirKnifeSolenoidCmd := TRUE;
                IF bFixtureAllClampsClosedChA AND bFixtureAllClampsClosedChB THEN
                    IF rVotedFixturePressureBar >= 5.0 THEN
                        IF rFixtureDegassingVentGapLVDT >= 80.0 AND rFixtureDegassingVentGapLVDT <= 250.0 THEN
                            tPurgeTimer := T#0S;
                            nActiveStepInState := 2; (* Advance to Shielding Gas Pre-Flow *)
                        END_IF;
                    END_IF;
                END_IF;
                
            2: (* Sub-step 2: Shielding Gas Pre-Flow and Optical Purge Dwell *)
                bShieldingGasSupplySolenoidCmd := TRUE;
                tPurgeTimer := tPurgeTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
                IF tPurgeTimer >= tGasPreFlowTime THEN
                    tLaserShutterTimer := T#0S;
                    bLaserSafetyShutterOpenCmd := TRUE;
                    nActiveStepInState := 3; (* Advance to Shutter Open Command *)
                END_IF;
                
            3: (* Sub-step 3: Mechanical Laser Safety Shutter Opening & Feedback Verification *)
                bLaserSafetyShutterOpenCmd := TRUE;
                tLaserShutterTimer := tLaserShutterTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
                IF bLaserShutterOpenedFeedbackChA AND bLaserShutterOpenedFeedbackChB THEN
                    IF bSeamTrackingVisionReady AND bSeamTrackingLocked THEN
                        nActiveStepInState := 4; (* Advance to Laser Ignition & Wobble Start *)
                    END_IF;
                ELSIF tLaserShutterTimer >= tShutterTransitionTimeout THEN
                    bSystemFaultActive := TRUE; (* Shutter opening timeout trip *)
                END_IF;
                
            4: (* Sub-step 4: Laser Emission Ignition, Power Modulation & Closed-Loop Seam Weld *)
                bLaserEmissionEnableCmd := TRUE;
                bLaserModulationGatePulse := TRUE;
                rLaserPowerAnalogCommand := rMPC_LaserPowerOptimalKW;
                rLaserPowerAnalogVoltageCmd := (rLaserPowerAnalogCommand / 8.0) * 10.0; (* 0..10V scaling *)
                rLaserEnergyTotalAccumulated := rLaserEnergyTotalAccumulated + (rVotedLaserPowerKW * dtScanPeriodSeconds);
                IF bSeamWeldCompletedInternal OR (rRobotFlangeVelocityActual < 1.0 AND tStateDwellTimer >= T#5000MS) THEN
                    nActiveStepInState := 5; (* Advance to Laser Extinction & Power Ramp-down *)
                END_IF;
                
            5: (* Sub-step 5: Laser Power Ramp-down / Crater Fill and Extinction *)
                rLaserPowerAnalogCommand := 0.0;
                rLaserPowerAnalogVoltageCmd := 0.0;
                bLaserEmissionEnableCmd := FALSE;
                bLaserModulationGatePulse := FALSE;
                bLaserSafetyShutterOpenCmd := FALSE;
                tPostWeldCoolingTimer := T#0S;
                nActiveStepInState := 6; (* Advance to Shutter Close & Post-Flow Dwell *)
                
            6: (* Sub-step 6: Shutter Closure Verification and Post-Weld Solidification Gas Dwell *)
                bLaserSafetyShutterOpenCmd := FALSE;
                tPostWeldCoolingTimer := tPostWeldCoolingTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
                IF bLaserShutterClosedFeedbackChA AND bLaserShutterClosedFeedbackChB THEN
                    IF tPostWeldCoolingTimer >= tGasPostFlowTime THEN
                        bShieldingGasSupplySolenoidCmd := FALSE;
                        nActiveStepInState := 7; (* Advance to Post-Weld Quality Scan *)
                    END_IF;
                END_IF;
                
            7: (* Sub-step 7: Post-Weld Inspection Pass & Seam Counter Indexing *)
                IF nActiveSeamIndex >= nSeamTotalCount THEN
                    nPackMLStateCurrent := 16; (* All seams finished: transition to COMPLETING *)
                ELSE
                    nActiveSeamIndex := nActiveSeamIndex + 1; (* Advance to next programmed seam *)
                    tPurgeTimer := T#0S;
                    nActiveStepInState := 2; (* Reposition scanner and purge for next seam *)
                END_IF;
        END_CASE;
        
        (* Handle external hold or suspend commands during execution *)
        IF bHoldCmd THEN
            nPackMLStateCurrent := 10; (* Transition to HOLDING *)
        ELSIF bSuspendCmd THEN
            nPackMLStateCurrent := 13; (* Transition to SUSPENDING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7;  (* Transition to STOPPING *)
        END_IF;
        
    7: (* STATE_STOPPING: Controlled stop sequencing *)
        sPackMLStateName := 'STOPPING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserModulationGatePulse := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        rLaserPowerAnalogCommand := 0.0;
        rLaserPowerAnalogVoltageCmd := 0.0;
        bShieldingGasSupplySolenoidCmd := FALSE;
        bCrossjetAirKnifeSolenoidCmd := FALSE;
        IF bLaserShutterClosedFeedbackChA AND bLaserShutterClosedFeedbackChB THEN
            IF tStateDwellTimer >= T#1000MS THEN
                nPackMLStateCurrent := 2; (* Transition to STOPPED *)
            END_IF;
        END_IF;
        
    8: (* STATE_ABORTING: Emergency fast hardware trip *)
        sPackMLStateName := 'ABORTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserModulationGatePulse := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        rLaserPowerAnalogCommand := 0.0;
        rLaserPowerAnalogVoltageCmd := 0.0;
        bGalvoDrivePowerEnable := FALSE;
        bShieldingGasSupplySolenoidCmd := FALSE;
        bCrossjetAirKnifeSolenoidCmd := FALSE;
        bSafetyTorqueOff_STO_Active := TRUE;
        IF tStateDwellTimer >= T#500MS THEN
            nPackMLStateCurrent := 9; (* Transition to ABORTED *)
        END_IF;
        
    9: (* STATE_ABORTED: System locked out in safe de-energized state *)
        sPackMLStateName := 'ABORTED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bGalvoDrivePowerEnable := FALSE;
        bSafetyTorqueOff_STO_Active := TRUE;
        IF bResetFaultCmd AND NOT bEmergencyStopCmd AND bSafetySystemHealthy THEN
            nPackMLStateCurrent := 1; (* Transition to CLEARING *)
        END_IF;
        
    10: (* STATE_HOLDING: Graceful pause and ramp-down *)
        sPackMLStateName := 'HOLDING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        rLaserPowerAnalogCommand := 0.0;
        rLaserPowerAnalogVoltageCmd := 0.0;
        IF tStateDwellTimer >= T#800MS THEN
            nPackMLStateCurrent := 11; (* Transition to HELD *)
        END_IF;
        
    11: (* STATE_HELD: Maintaining part clamping while process is paused *)
        sPackMLStateName := 'HELD';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        IF bUnholdCmd THEN
            nPackMLStateCurrent := 12; (* Transition to UNHOLDING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7;  (* Transition to STOPPING *)
        END_IF;
        
    12: (* STATE_UNHOLDING: Restoring gas purge and scanner alignment *)
        sPackMLStateName := 'UNHOLDING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bShieldingGasSupplySolenoidCmd := TRUE;
        bCrossjetAirKnifeSolenoidCmd := TRUE;
        IF tStateDwellTimer >= T#1200MS THEN
            nActiveStepInState := 3; (* Resume shutter opening step in EXECUTE *)
            nPackMLStateCurrent := 6; (* Transition back to EXECUTE *)
        END_IF;
        
    13: (* STATE_SUSPENDING: Transition to suspended state *)
        sPackMLStateName := 'SUSPENDING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        IF tStateDwellTimer >= T#500MS THEN
            nPackMLStateCurrent := 5; (* Transition to SUSPENDED *)
        END_IF;
        
    14: (* STATE_UNSUSPENDING: Resuming from suspended state *)
        sPackMLStateName := 'UNSUSPENDING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF tStateDwellTimer >= T#800MS THEN
            nPackMLStateCurrent := 6; (* Transition back to EXECUTE *)
        END_IF;
        
    15: (* STATE_RESETTING: Rehoming dynamic collimator and galvo mirrors *)
        sPackMLStateName := 'RESETTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bGalvoDrivePowerEnable := TRUE;
        bSafetyTorqueOff_STO_Active := FALSE;
        rGalvoXPositionCommand := 0.0;
        rGalvoYPositionCommand := 0.0;
        rGalvoZFocusPositionCommand := 0.0;
        IF tStateDwellTimer >= T#2000MS THEN
            nPackMLStateCurrent := 4; (* Transition to IDLE *)
        END_IF;
        
    16: (* STATE_COMPLETING: Unclamping fixture tooling and finalizing quality records *)
        sPackMLStateName := 'COMPLETING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bFixtureClampSolenoidEnergized := FALSE;
        bFixtureUnclampSolenoidEnergized := TRUE;
        bCrossjetAirKnifeSolenoidCmd := FALSE;
        bShieldingGasSupplySolenoidCmd := FALSE;
        bCycleCompleteSignal := TRUE;
        rTotalCycleTimeActual := TIME_TO_REAL(tCurrentSystemTime) * 0.001;
        IF tStateDwellTimer >= T#1500MS THEN
            nPackMLStateCurrent := 17; (* Transition to COMPLETE *)
        END_IF;
        
    17: (* STATE_COMPLETE: BIW assembly cycle complete, waiting for part transfer *)
        sPackMLStateName := 'COMPLETE';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bCycleCompleteSignal := TRUE;
        IF NOT bFixturePartPresentSensor1 AND NOT bFixturePartPresentSensor2 THEN
            bCycleCompleteSignal := FALSE;
            nPackMLStateCurrent := 4; (* Transition to IDLE *)
        END_IF;
        
ELSE
    nPackMLStateCurrent := 2; (* Default fallback to STOPPED *)
END_CASE;

(* ======================================================================================================================== *)
(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)
(* ======================================================================================================================== *)
(*
   ANSI/ISA-18.2 Alarm Management Implementation across 24 distinct cyber-physical process conditions:
   Features:
     - High-High (HH), High (H), Low (L), Low-Low (LL) trip levels
     - Symmetrical engineering deadband hysteresis preventing chatter near threshold
     - Configurable on-delay debounce dwell timers suppressing transient sensor spikes
     - Latching trip memory requiring explicit operator fault reset (bResetFaultCmd)
     - Historical trip counter increments per channel
     - Priority escalation: Urgent/Emergency trips force bSystemFaultActive; Advisory trips assert bSystemWarningActive
*)

(* Reset master alarm indicators at scan cycle start *)
bSystemFaultActive := FALSE;
bSystemWarningActive := FALSE;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 01: LASER POWER HIGH-HIGH (HH) [kW] *)
(* Priority: CRITICAL | Debounce: 20 ms | Trip System: True *)
(* Description: Laser output power exceeded maximum optical limit *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rVotedLaserPowerKW > 8.25 THEN
    tAlarm_01_DebounceTimer := tAlarm_01_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_01_DebounceTimer >= T#20MS THEN
        IF NOT bAlarm_01_TripLatched THEN
            nAlarm_01_TripCounter := nAlarm_01_TripCounter + 1;
            bAlarm_01_Unack := TRUE;
        END_IF;
        bAlarm_01_TripLatched := TRUE;
    END_IF;
ELSIF rVotedLaserPowerKW < (8.25 - 0.25) THEN
    tAlarm_01_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_01_TripLatched := FALSE;
        bAlarm_01_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_01_Unack := FALSE;
END_IF;
IF bAlarm_01_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 02: LASER POWER LOW-LOW (LL) DURING EMISSION [kW] *)
(* Priority: CRITICAL | Debounce: 30 ms | Trip System: True *)
(* Description: Laser output dropped below minimum sustaining threshold *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF bLaserEmissionEnableCmd AND (rVotedLaserPowerKW < 0.50) THEN
    tAlarm_02_DebounceTimer := tAlarm_02_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_02_DebounceTimer >= T#30MS THEN
        IF NOT bAlarm_02_TripLatched THEN
            nAlarm_02_TripCounter := nAlarm_02_TripCounter + 1;
            bAlarm_02_Unack := TRUE;
        END_IF;
        bAlarm_02_TripLatched := TRUE;
    END_IF;
ELSIF rVotedLaserPowerKW > (0.50 + 0.20) THEN
    tAlarm_02_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_02_TripLatched := FALSE;
        bAlarm_02_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_02_Unack := FALSE;
END_IF;
IF bAlarm_02_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 03: LASER BACK-REFLECTION OPTICAL POWER HIGH (H) [W] *)
(* Priority: CRITICAL | Debounce: 5 ms | Trip System: True *)
(* Description: Coaxial specular back-reflection risk to fiber delivery block *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rLaserBackReflectionRaw > 280.0 THEN
    tAlarm_03_DebounceTimer := tAlarm_03_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_03_DebounceTimer >= T#5MS THEN
        IF NOT bAlarm_03_TripLatched THEN
            nAlarm_03_TripCounter := nAlarm_03_TripCounter + 1;
            bAlarm_03_Unack := TRUE;
        END_IF;
        bAlarm_03_TripLatched := TRUE;
    END_IF;
ELSIF rLaserBackReflectionRaw < (280.0 - 30.0) THEN
    tAlarm_03_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_03_TripLatched := FALSE;
        bAlarm_03_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_03_Unack := FALSE;
END_IF;
IF bAlarm_03_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 04: CHILLER COOLANT SUPPLY TEMPERATURE HIGH (H) [deg C] *)
(* Priority: HIGH | Debounce: 500 ms | Trip System: False *)
(* Description: Deionized water coolant supply temperature above optimal limit *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rChillerCoolantTempSupply > 26.5 THEN
    tAlarm_04_DebounceTimer := tAlarm_04_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_04_DebounceTimer >= T#500MS THEN
        IF NOT bAlarm_04_TripLatched THEN
            nAlarm_04_TripCounter := nAlarm_04_TripCounter + 1;
            bAlarm_04_Unack := TRUE;
        END_IF;
        bAlarm_04_TripLatched := TRUE;
    END_IF;
ELSIF rChillerCoolantTempSupply < (26.5 - 1.5) THEN
    tAlarm_04_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_04_TripLatched := FALSE;
        bAlarm_04_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_04_Unack := FALSE;
END_IF;
IF bAlarm_04_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 05: CHILLER COOLANT LOOP FLOW RATE LOW (L) [l/min] *)
(* Priority: CRITICAL | Debounce: 300 ms | Trip System: True *)
(* Description: Primary cavity cooling loop volumetric flow insufficient *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rChillerCoolantFlowRate < 32.0 THEN
    tAlarm_05_DebounceTimer := tAlarm_05_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_05_DebounceTimer >= T#300MS THEN
        IF NOT bAlarm_05_TripLatched THEN
            nAlarm_05_TripCounter := nAlarm_05_TripCounter + 1;
            bAlarm_05_Unack := TRUE;
        END_IF;
        bAlarm_05_TripLatched := TRUE;
    END_IF;
ELSIF rChillerCoolantFlowRate > (32.0 + 3.0) THEN
    tAlarm_05_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_05_TripLatched := FALSE;
        bAlarm_05_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_05_Unack := FALSE;
END_IF;
IF bAlarm_05_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 06: GALVANOMETER X-MIRROR SUBSTRATE TEMP HIGH (H) [deg C] *)
(* Priority: HIGH | Debounce: 200 ms | Trip System: False *)
(* Description: X-galvo dielectric mirror substrate thermal absorption warning *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rVotedScannerMirrorTempDegC > 55.0 THEN
    tAlarm_06_DebounceTimer := tAlarm_06_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_06_DebounceTimer >= T#200MS THEN
        IF NOT bAlarm_06_TripLatched THEN
            nAlarm_06_TripCounter := nAlarm_06_TripCounter + 1;
            bAlarm_06_Unack := TRUE;
        END_IF;
        bAlarm_06_TripLatched := TRUE;
    END_IF;
ELSIF rVotedScannerMirrorTempDegC < (55.0 - 3.0) THEN
    tAlarm_06_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_06_TripLatched := FALSE;
        bAlarm_06_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_06_Unack := FALSE;
END_IF;
IF bAlarm_06_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 07: GALVANOMETER Y-MIRROR SUBSTRATE TEMP HIGH (H) [deg C] *)
(* Priority: HIGH | Debounce: 200 ms | Trip System: False *)
(* Description: Y-galvo dielectric mirror substrate thermal absorption warning *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rScannerMirrorTempRaw_ChannelB > 55.0 THEN
    tAlarm_07_DebounceTimer := tAlarm_07_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_07_DebounceTimer >= T#200MS THEN
        IF NOT bAlarm_07_TripLatched THEN
            nAlarm_07_TripCounter := nAlarm_07_TripCounter + 1;
            bAlarm_07_Unack := TRUE;
        END_IF;
        bAlarm_07_TripLatched := TRUE;
    END_IF;
ELSIF rScannerMirrorTempRaw_ChannelB < (55.0 - 3.0) THEN
    tAlarm_07_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_07_TripLatched := FALSE;
        bAlarm_07_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_07_Unack := FALSE;
END_IF;
IF bAlarm_07_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 08: DYNAMIC FOCUS Z-AXIS MOTOR TEMP HIGH (H) [deg C] *)
(* Priority: HIGH | Debounce: 500 ms | Trip System: False *)
(* Description: Dynamic collimator linear voice coil motor thermal elevation *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rScannerMirrorTempRaw_ChannelC > 65.0 THEN
    tAlarm_08_DebounceTimer := tAlarm_08_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_08_DebounceTimer >= T#500MS THEN
        IF NOT bAlarm_08_TripLatched THEN
            nAlarm_08_TripCounter := nAlarm_08_TripCounter + 1;
            bAlarm_08_Unack := TRUE;
        END_IF;
        bAlarm_08_TripLatched := TRUE;
    END_IF;
ELSIF rScannerMirrorTempRaw_ChannelC < (65.0 - 4.0) THEN
    tAlarm_08_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_08_TripLatched := FALSE;
        bAlarm_08_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_08_Unack := FALSE;
END_IF;
IF bAlarm_08_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 09: OPTICAL PROTECTIVE WINDOW CONTAMINATION HIGH (H) [%] *)
(* Priority: MEDIUM | Debounce: 1000 ms | Trip System: False *)
(* Description: Diffused laser scatter detected on protective cover slide *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rProtectiveWindowCleanliness < 75.0 THEN
    tAlarm_09_DebounceTimer := tAlarm_09_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_09_DebounceTimer >= T#1000MS THEN
        IF NOT bAlarm_09_TripLatched THEN
            nAlarm_09_TripCounter := nAlarm_09_TripCounter + 1;
            bAlarm_09_Unack := TRUE;
        END_IF;
        bAlarm_09_TripLatched := TRUE;
    END_IF;
ELSIF rProtectiveWindowCleanliness > (75.0 + 5.0) THEN
    tAlarm_09_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_09_TripLatched := FALSE;
        bAlarm_09_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_09_Unack := FALSE;
END_IF;
IF bAlarm_09_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 10: OCT KEYHOLE DEPTH LOW-LOW (LL: LACK OF FUSION) [um] *)
(* Priority: CRITICAL | Debounce: 40 ms | Trip System: True *)
(* Description: Keyhole penetration depth too shallow, insufficient fusion *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rVotedOCTKeyholeDepthUM < 850.0 THEN
    tAlarm_10_DebounceTimer := tAlarm_10_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_10_DebounceTimer >= T#40MS THEN
        IF NOT bAlarm_10_TripLatched THEN
            nAlarm_10_TripCounter := nAlarm_10_TripCounter + 1;
            bAlarm_10_Unack := TRUE;
        END_IF;
        bAlarm_10_TripLatched := TRUE;
    END_IF;
ELSIF rVotedOCTKeyholeDepthUM > (850.0 + 80.0) THEN
    tAlarm_10_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_10_TripLatched := FALSE;
        bAlarm_10_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_10_Unack := FALSE;
END_IF;
IF bAlarm_10_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 11: OCT KEYHOLE DEPTH HIGH-HIGH (HH: BLOWOUT/BURN-THROUGH) [um] *)
(* Priority: CRITICAL | Debounce: 25 ms | Trip System: True *)
(* Description: Keyhole vapor cavity punctured bottom sheet metal boundary *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rVotedOCTKeyholeDepthUM > 2600.0 THEN
    tAlarm_11_DebounceTimer := tAlarm_11_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_11_DebounceTimer >= T#25MS THEN
        IF NOT bAlarm_11_TripLatched THEN
            nAlarm_11_TripCounter := nAlarm_11_TripCounter + 1;
            bAlarm_11_Unack := TRUE;
        END_IF;
        bAlarm_11_TripLatched := TRUE;
    END_IF;
ELSIF rVotedOCTKeyholeDepthUM < (2600.0 - 150.0) THEN
    tAlarm_11_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_11_TripLatched := FALSE;
        bAlarm_11_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_11_Unack := FALSE;
END_IF;
IF bAlarm_11_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 12: SEAM TRACKING LATERAL OFFSET X HIGH (H) [um] *)
(* Priority: HIGH | Debounce: 100 ms | Trip System: False *)
(* Description: Vision seam tracking lateral error exceeded tolerance band *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rSeamLateralOffsetX > 650.0 THEN
    tAlarm_12_DebounceTimer := tAlarm_12_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_12_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_12_TripLatched THEN
            nAlarm_12_TripCounter := nAlarm_12_TripCounter + 1;
            bAlarm_12_Unack := TRUE;
        END_IF;
        bAlarm_12_TripLatched := TRUE;
    END_IF;
ELSIF rSeamLateralOffsetX < (650.0 - 50.0) THEN
    tAlarm_12_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_12_TripLatched := FALSE;
        bAlarm_12_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_12_Unack := FALSE;
END_IF;
IF bAlarm_12_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 13: SEAM TRACKING NORMAL OFFSET Y HIGH (H) [um] *)
(* Priority: HIGH | Debounce: 100 ms | Trip System: False *)
(* Description: Vision seam tracking normal height error exceeded tolerance *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rSeamVerticalOffsetY > 800.0 THEN
    tAlarm_13_DebounceTimer := tAlarm_13_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_13_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_13_TripLatched THEN
            nAlarm_13_TripCounter := nAlarm_13_TripCounter + 1;
            bAlarm_13_Unack := TRUE;
        END_IF;
        bAlarm_13_TripLatched := TRUE;
    END_IF;
ELSIF rSeamVerticalOffsetY < (800.0 - 80.0) THEN
    tAlarm_13_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_13_TripLatched := FALSE;
        bAlarm_13_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_13_Unack := FALSE;
END_IF;
IF bAlarm_13_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 14: SEAM TRACKING JOINT GAP WIDTH HIGH-HIGH (HH) [um] *)
(* Priority: CRITICAL | Debounce: 50 ms | Trip System: True *)
(* Description: Sheet metal joint fit-up gap exceeds maximum wobble bridgeable limit *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rSeamGapWidthMeasured > 450.0 THEN
    tAlarm_14_DebounceTimer := tAlarm_14_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_14_DebounceTimer >= T#50MS THEN
        IF NOT bAlarm_14_TripLatched THEN
            nAlarm_14_TripCounter := nAlarm_14_TripCounter + 1;
            bAlarm_14_Unack := TRUE;
        END_IF;
        bAlarm_14_TripLatched := TRUE;
    END_IF;
ELSIF rSeamGapWidthMeasured < (450.0 - 40.0) THEN
    tAlarm_14_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_14_TripLatched := FALSE;
        bAlarm_14_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_14_Unack := FALSE;
END_IF;
IF bAlarm_14_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 15: CROSSJET AIR KNIFE SHIELDING GAS PRESSURE LOW-LOW [bar] *)
(* Priority: CRITICAL | Debounce: 80 ms | Trip System: True *)
(* Description: High-velocity crossjet pressure dropped below spatter diversion threshold *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rCrossjetShieldingGasPressure < 4.2 THEN
    tAlarm_15_DebounceTimer := tAlarm_15_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_15_DebounceTimer >= T#80MS THEN
        IF NOT bAlarm_15_TripLatched THEN
            nAlarm_15_TripCounter := nAlarm_15_TripCounter + 1;
            bAlarm_15_Unack := TRUE;
        END_IF;
        bAlarm_15_TripLatched := TRUE;
    END_IF;
ELSIF rCrossjetShieldingGasPressure > (4.2 + 0.4) THEN
    tAlarm_15_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_15_TripLatched := FALSE;
        bAlarm_15_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_15_Unack := FALSE;
END_IF;
IF bAlarm_15_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 16: FIXTURE PNEUMATIC CLAMPING MANIFOLD PRESSURE LOW-LOW [bar] *)
(* Priority: CRITICAL | Debounce: 150 ms | Trip System: True *)
(* Description: Pneumatic toggle clamp supply pressure below minimum holding force *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rVotedFixturePressureBar < 4.5 THEN
    tAlarm_16_DebounceTimer := tAlarm_16_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_16_DebounceTimer >= T#150MS THEN
        IF NOT bAlarm_16_TripLatched THEN
            nAlarm_16_TripCounter := nAlarm_16_TripCounter + 1;
            bAlarm_16_Unack := TRUE;
        END_IF;
        bAlarm_16_TripLatched := TRUE;
    END_IF;
ELSIF rVotedFixturePressureBar > (4.5 + 0.5) THEN
    tAlarm_16_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_16_TripLatched := FALSE;
        bAlarm_16_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_16_Unack := FALSE;
END_IF;
IF bAlarm_16_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 17: FIXTURE PART SEATING LVDT DISPLACEMENT HIGH (H) [um] *)
(* Priority: HIGH | Debounce: 200 ms | Trip System: False *)
(* Description: Sheet metal not properly seated in fixture nest locating pins *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rFixtureDegassingVentGapLVDT > 350.0 THEN
    tAlarm_17_DebounceTimer := tAlarm_17_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_17_DebounceTimer >= T#200MS THEN
        IF NOT bAlarm_17_TripLatched THEN
            nAlarm_17_TripCounter := nAlarm_17_TripCounter + 1;
            bAlarm_17_Unack := TRUE;
        END_IF;
        bAlarm_17_TripLatched := TRUE;
    END_IF;
ELSIF rFixtureDegassingVentGapLVDT < (350.0 - 30.0) THEN
    tAlarm_17_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_17_TripLatched := FALSE;
        bAlarm_17_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_17_Unack := FALSE;
END_IF;
IF bAlarm_17_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 18: ZINC DEGASSING VENT GAP INSUFFICIENT (< 80 um) [um] *)
(* Priority: CRITICAL | Debounce: 100 ms | Trip System: True *)
(* Description: Enforced zinc degassing gap too tight, explosive spatter hazard *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rFixtureDegassingVentGapLVDT < 75.0 THEN
    tAlarm_18_DebounceTimer := tAlarm_18_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_18_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_18_TripLatched THEN
            nAlarm_18_TripCounter := nAlarm_18_TripCounter + 1;
            bAlarm_18_Unack := TRUE;
        END_IF;
        bAlarm_18_TripLatched := TRUE;
    END_IF;
ELSIF rFixtureDegassingVentGapLVDT > (75.0 + 15.0) THEN
    tAlarm_18_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_18_TripLatched := FALSE;
        bAlarm_18_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_18_Unack := FALSE;
END_IF;
IF bAlarm_18_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 19: LASER SAFETY SHUTTER POSITION FEEDBACK DISCREPANCY [BOOL] *)
(* Priority: CRITICAL | Debounce: 150 ms | Trip System: True *)
(* Description: Shutter dual open/closed limit switches in contradictory state *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF (bLaserShutterOpenedFeedbackChA AND bLaserShutterClosedFeedbackChA) OR (bLaserShutterOpenedFeedbackChB AND bLaserShutterClosedFeedbackChB) THEN
    tAlarm_19_DebounceTimer := tAlarm_19_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_19_DebounceTimer >= T#150MS THEN
        IF NOT bAlarm_19_TripLatched THEN
            nAlarm_19_TripCounter := nAlarm_19_TripCounter + 1;
            bAlarm_19_Unack := TRUE;
        END_IF;
        bAlarm_19_TripLatched := TRUE;
    END_IF;
ELSE
    tAlarm_19_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_19_TripLatched := FALSE;
        bAlarm_19_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_19_Unack := FALSE;
END_IF;
IF bAlarm_19_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 20: GALVO SERVO DRIVE DC BUS VOLTAGE LOW-LOW (LL) [V] *)
(* Priority: CRITICAL | Debounce: 100 ms | Trip System: True *)
(* Description: Galvanometer servo drive DC bus supply sag detected *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rLaserDiodeVoltageSupply < 42.0 THEN
    tAlarm_20_DebounceTimer := tAlarm_20_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_20_DebounceTimer >= T#100MS THEN
        IF NOT bAlarm_20_TripLatched THEN
            nAlarm_20_TripCounter := nAlarm_20_TripCounter + 1;
            bAlarm_20_Unack := TRUE;
        END_IF;
        bAlarm_20_TripLatched := TRUE;
    END_IF;
ELSIF rLaserDiodeVoltageSupply > (42.0 + 3.0) THEN
    tAlarm_20_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_20_TripLatched := FALSE;
        bAlarm_20_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_20_Unack := FALSE;
END_IF;
IF bAlarm_20_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 21: GALVANOMETER TRACKING SERVO ERROR HIGH-HIGH (HH) [J] *)
(* Priority: HIGH | Debounce: 50 ms | Trip System: False *)
(* Description: Galvanometer optical following error exceeded dynamic limit *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rMPC_CostFunctionMinimum > 8500.0 THEN
    tAlarm_21_DebounceTimer := tAlarm_21_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_21_DebounceTimer >= T#50MS THEN
        IF NOT bAlarm_21_TripLatched THEN
            nAlarm_21_TripCounter := nAlarm_21_TripCounter + 1;
            bAlarm_21_Unack := TRUE;
        END_IF;
        bAlarm_21_TripLatched := TRUE;
    END_IF;
ELSIF rMPC_CostFunctionMinimum < (8500.0 - 500.0) THEN
    tAlarm_21_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_21_TripLatched := FALSE;
        bAlarm_21_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_21_Unack := FALSE;
END_IF;
IF bAlarm_21_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 22: LASER SAFETY ENCLOSURE ACTIVE WALL ALARM TRIP [BOOL] *)
(* Priority: CRITICAL | Debounce: 10 ms | Trip System: True *)
(* Description: Active laser wall photodiode detected direct optical strike *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF NOT bLaserActiveGuardWallHealthyChA OR NOT bLaserActiveGuardWallHealthyChB THEN
    tAlarm_22_DebounceTimer := tAlarm_22_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_22_DebounceTimer >= T#10MS THEN
        IF NOT bAlarm_22_TripLatched THEN
            nAlarm_22_TripCounter := nAlarm_22_TripCounter + 1;
            bAlarm_22_Unack := TRUE;
        END_IF;
        bAlarm_22_TripLatched := TRUE;
    END_IF;
ELSE
    tAlarm_22_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_22_TripLatched := FALSE;
        bAlarm_22_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_22_Unack := FALSE;
END_IF;
IF bAlarm_22_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 23: WELD SEAM STATISTICAL CAPABILITY CRITICAL LOW (Cpk < 1.33) [Cpk] *)
(* Priority: MEDIUM | Debounce: 2000 ms | Trip System: False *)
(* Description: Rolling 50-batch keyhole depth Cpk capability fallen below 1.33 *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF rSPC_KeyholeDepthCpk < 1.33 THEN
    tAlarm_23_DebounceTimer := tAlarm_23_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm_23_DebounceTimer >= T#2000MS THEN
        IF NOT bAlarm_23_TripLatched THEN
            nAlarm_23_TripCounter := nAlarm_23_TripCounter + 1;
            bAlarm_23_Unack := TRUE;
        END_IF;
        bAlarm_23_TripLatched := TRUE;
    END_IF;
ELSIF rSPC_KeyholeDepthCpk > (1.33 + 0.05) THEN
    tAlarm_23_DebounceTimer := T#0S;
    IF bResetFaultCmd THEN
        bAlarm_23_TripLatched := FALSE;
        bAlarm_23_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_23_Unack := FALSE;
END_IF;
IF bAlarm_23_TripLatched THEN
    bSystemWarningActive := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 24: SAFETY DUAL-CHANNEL DISCREPANCY TIMEOUT EXCEEDED [BOOL] *)
(* Priority: CRITICAL | Debounce: 50 ms | Trip System: True *)
(* Description: Safety input Channel A and Channel B discrepancy duration > 50 ms *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF bSafetyDiscrepancyError THEN
    IF NOT bAlarm_24_TripLatched THEN
        nAlarm_24_TripCounter := nAlarm_24_TripCounter + 1;
        bAlarm_24_Unack := TRUE;
    END_IF;
    bAlarm_24_TripLatched := TRUE;
ELSE
    IF bResetFaultCmd THEN
        bAlarm_24_TripLatched := FALSE;
        bAlarm_24_Unack := FALSE;
    END_IF;
END_IF;
IF bResetFaultCmd THEN
    bAlarm_24_Unack := FALSE;
END_IF;
IF bAlarm_24_TripLatched THEN
    bSystemFaultActive := TRUE;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS === *)
(* ======================================================================================================================== *)
(*
   Safety Instrumented System (SIS) Functional Safety Implementation:
   Compliance: ISO 13849-1 Category 4 / Performance Level e (PL e), IEC 62061 SIL 3
   Architectural Parameters:
     - Mean Time to Dangerous Failure: MTTF_d = 100 years (High)
     - Diagnostic Coverage: DC_avg = 99.0% (High)
     - Common Cause Failure (CCF) score: 85 points (> 65 required)
   Dual-Channel Redundant SIF Loops (Channel A & Channel B):
     1. Laser Enclosure Perimeter Access Gates (Dual Tongue / RFID Interlock Switches)
     2. Part Infeed / Outfeed Optical Safety Light Curtains (OSSD1 & OSSD2)
     3. Active Laser-Guarding Enclosure Shell Wall Sensors (Active Optical Fiber / Photodiode Matrix)
     4. Pneumatic Energy Isolation Dump Valve Dual Spool Position Monitored Contacts
     5. Master Galvanometer Servo Drive & Laser Auxiliary Power Safety Contactors
     6. Mechanical Beam Dump Laser Safety Shutter Dual Limit Switches
   Cross-Channel Discrepancy Monitoring: Maximum allowable discrepancy time window = 50 ms.
   Safe State Action: Immediate de-energization of laser emission gate (< 10 us), shutter closing (< 80 ms),
   Safe Torque Off (STO) to scanner galvo axes, and pneumatic dump to 0.0 bar.
*)

(* --- Dual-Channel SIF Loop: ENCLOSURE ACCESS SAFETY GATES --- *)
IF (bSafetyGateClosedInterlockChA XOR bSafetyGateClosedInterlockChB) THEN
    tSafetyGateDiscrepancyTimer := tSafetyGateDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyGateDiscrepancyTimer >= T#50MS THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitArmed := FALSE;
    END_IF;
ELSE
    tSafetyGateDiscrepancyTimer := T#0S;
END_IF;

(* --- Dual-Channel SIF Loop: OPTICAL SAFETY LIGHT CURTAIN OSSD --- *)
IF (bSafetyLightCurtainClearChA XOR bSafetyLightCurtainClearChB) THEN
    tSafetyCurtainDiscrepancyTimer := tSafetyCurtainDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyCurtainDiscrepancyTimer >= T#50MS THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitArmed := FALSE;
    END_IF;
ELSE
    tSafetyCurtainDiscrepancyTimer := T#0S;
END_IF;

(* --- Dual-Channel SIF Loop: ACTIVE LASER-GUARDING ENCLOSURE WALLS --- *)
IF (bLaserActiveGuardWallHealthyChA XOR bLaserActiveGuardWallHealthyChB) THEN
    tLaserWallDiscrepancyTimer := tLaserWallDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tLaserWallDiscrepancyTimer >= T#50MS THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitArmed := FALSE;
    END_IF;
ELSE
    tLaserWallDiscrepancyTimer := T#0S;
END_IF;

(* --- Dual-Channel SIF Loop: PNEUMATIC SAFETY DUMP VALVE SPOOLS --- *)
IF (bSafetyPneumaticDumpValveFeedbackChA XOR bSafetyPneumaticDumpValveFeedbackChB) THEN
    tPneumaticDumpDiscrepancyTimer := tPneumaticDumpDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tPneumaticDumpDiscrepancyTimer >= T#50MS THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitArmed := FALSE;
    END_IF;
ELSE
    tPneumaticDumpDiscrepancyTimer := T#0S;
END_IF;

(* --- Dual-Channel SIF Loop: MASTER POWER SAFETY CONTACTORS --- *)
IF (bSafetyContactorFeedbackChA XOR bSafetyContactorFeedbackChB) THEN
    tSafetyContactorDiscrepancyTimer := tSafetyContactorDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyContactorDiscrepancyTimer >= T#50MS THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitArmed := FALSE;
    END_IF;
ELSE
    tSafetyContactorDiscrepancyTimer := T#0S;
END_IF;

(* --- Dual-Channel SIF Loop: LASER SAFETY SHUTTER POSITION FEEDBACK --- *)
IF (bLaserShutterOpenedFeedbackChA XOR bLaserShutterOpenedFeedbackChB) OR (bLaserShutterClosedFeedbackChA XOR bLaserShutterClosedFeedbackChB) THEN
    tShutterDiscrepancyTimer := tShutterDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tShutterDiscrepancyTimer >= T#50MS THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitArmed := FALSE;
    END_IF;
ELSE
    tShutterDiscrepancyTimer := T#0S;
END_IF;

(* --- ISO 13849-1 Safely-Limited Speed (SLS) Supervisory Monitoring --- *)
IF bManualModeSelect OR bTeachTrajectoryMode THEN
    (* During manual / teach mode, enforce SLS limit of 250 mm/s on robot and 50 mrad/s on galvo *)
    IF rRobotFlangeVelocityActual > 250.0 THEN
        bSafetyCircuitArmed := FALSE;
        bSafetyTorqueOff_STO_Active := TRUE;
        bLaserSafetyInterlockTripped := TRUE;
    END_IF;
    IF rGalvoXVelocityCommand > 50.0 OR rGalvoXVelocityCommand < -50.0 OR
       rGalvoYVelocityCommand > 50.0 OR rGalvoYVelocityCommand < -50.0 THEN
        bSafetyCircuitArmed := FALSE;
        bSafetyTorqueOff_STO_Active := TRUE;
        bLaserSafetyInterlockTripped := TRUE;
    END_IF;
END_IF;

(* --- Pneumatic Energy Isolation Dump Decay Rate Monitoring --- *)
IF NOT bSafetyCircuitArmed THEN
    (* In safe de-energized state, verify line pressure bleeds to zero within 1500 ms *)
    IF rVotedFixturePressureBar > 0.8 THEN
        IF tStateDwellTimer >= T#1500MS THEN
            bSafetyDiscrepancyError := TRUE; (* Dump valve exhaust blockage fault *)
        END_IF;
    END_IF;
END_IF;

(* --- Safety Manual Reset Circuit Evaluation (Cat 4 / PL e Monitored Reset) --- *)
IF bSafetyManualResetPushbutton AND NOT bSafetyResetPushbuttonPrev THEN
    IF bSafetyGateClosedInterlockChA AND bSafetyGateClosedInterlockChB AND
       bSafetyLightCurtainClearChA AND bSafetyLightCurtainClearChB AND
       bLaserActiveGuardWallHealthyChA AND bLaserActiveGuardWallHealthyChB AND
       bSafetyPneumaticDumpValveFeedbackChA AND bSafetyPneumaticDumpValveFeedbackChB AND
       bSafetyContactorFeedbackChA AND bSafetyContactorFeedbackChB AND
       NOT bEmergencyStopCmd THEN
        bSafetyDiscrepancyError := FALSE;
        bSafetyCircuitArmed := TRUE;
        bSafetyTorqueOff_STO_Active := FALSE;
        bLaserSafetyInterlockTripped := FALSE;
    END_IF;
END_IF;
bSafetyResetPushbuttonPrev := bSafetyManualResetPushbutton;

(* --- Master Safety Health & Immediate Trip Enforcement --- *)
IF NOT bSafetyCircuitArmed OR
   NOT bSafetyGateClosedInterlockChA OR NOT bSafetyGateClosedInterlockChB OR
   NOT bSafetyLightCurtainClearChA OR NOT bSafetyLightCurtainClearChB OR
   NOT bLaserActiveGuardWallHealthyChA OR NOT bLaserActiveGuardWallHealthyChB OR
   NOT bSafetyPneumaticDumpValveFeedbackChA OR NOT bSafetyPneumaticDumpValveFeedbackChB OR
   bEmergencyStopCmd OR bSafetyDiscrepancyError THEN
    bSafetyCircuitArmed := FALSE;
    bSafetySystemHealthy := FALSE;
    bSafetyTorqueOff_STO_Active := TRUE;
    bLaserSafetyInterlockTripped := TRUE;
    bLaserEmissionEnableCmd := FALSE;
    bLaserSafetyShutterOpenCmd := FALSE;
    rLaserPowerAnalogCommand := 0.0;
    rLaserPowerAnalogVoltageCmd := 0.0;
    bGalvoDrivePowerEnable := FALSE;
ELSE
    bSafetySystemHealthy := TRUE;
    bSafetyTorqueOff_STO_Active := FALSE;
    bLaserSafetyInterlockTripped := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 8: REAL-TIME STATISTICAL PROCESS CONTROL (SPC) & QUALITY METRICS === *)
(* ======================================================================================================================== *)
(*
   Online Cyber-Physical Quality Assurance & Statistical Process Control (SPC):
   Tracks 3 critical process variables over a rolling 50-batch window (N = 50 samples):
     1. Coaxial OCT Keyhole Penetration Depth [um] (USL = 1800.0 um, LSL = 1200.0 um)
     2. Solidified Weld Bead Crown Width [um] (USL = 1600.0 um, LSL = 800.0 um)
     3. Effective Linear Heat Input [J/mm]
   Explicit Mathematical Formulations:
     - Sample Arithmetic Mean: mu = (1 / N) * sum_{i=1..N} (x_i)
     - Unbiased Sample Variance: S^2 = (1 / (N - 1)) * sum_{i=1..N} (x_i - mu)^2
     - Sample Standard Deviation: sigma = sqrt(S^2) via 6-iteration Newton-Raphson solver
     - Upper Capability Index: Cpu = (USL - mu) / (3 * sigma)
     - Lower Capability Index: Cpl = (mu - LSL) / (3 * sigma)
     - Minimum Process Capability Index: Cpk = MIN(Cpu, Cpl)
     - Overall Process Potential: Cp = (USL - LSL) / (6 * sigma)
*)

(* Step 1: Detect weld seam completion to push sample into rolling circular buffer *)
IF (nPackMLStateCurrent = 6 AND nActiveStepInState = 5 AND bStateEntryExecuted) OR bSeamWeldCompletedInternal THEN
    (* Store current process outputs into circular ring buffers at pointer index *)
    aSPC_KeyholeDepthBuffer[nSPC_BufferPointer] := rVotedOCTKeyholeDepthUM;
    aSPC_BeadWidthBuffer[nSPC_BufferPointer] := rEstimatedBeadCrownWidthUM;
    aSPC_EnergyDoseBuffer[nSPC_BufferPointer] := rEffectiveLinearHeatInput;
    
    (* Advance circular buffer pointer *)
    nSPC_BufferPointer := nSPC_BufferPointer + 1;
    IF nSPC_BufferPointer > 50 THEN
        nSPC_BufferPointer := 1;
        bSPC_BufferFilled := TRUE;
    END_IF;
    
    IF nSPC_PopulatedSampleCount < 50 THEN
        nSPC_PopulatedSampleCount := nSPC_PopulatedSampleCount + 1;
    END_IF;
END_IF;

(* Step 2: Compute Rolling Sample Mean & Variance for Keyhole Penetration Depth [um] *)
IF nSPC_PopulatedSampleCount >= 5 THEN
    (* Compute sample sum across all 50 ring buffer slots *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[1];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[2];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[3];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[4];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[5];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[6];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[7];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[8];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[9];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[10];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[11];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[12];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[13];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[14];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[15];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[16];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[17];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[18];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[19];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[20];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[21];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[22];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[23];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[24];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[25];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[26];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[27];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[28];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[29];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[30];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[31];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[32];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[33];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[34];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[35];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[36];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[37];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[38];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[39];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[40];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[41];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[42];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[43];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[44];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[45];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[46];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[47];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[48];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[49];
    rTempSum := rTempSum + aSPC_KeyholeDepthBuffer[50];
    rSPC_KeyholeDepthMeanUM := rTempSum / DINT_TO_REAL(nSPC_PopulatedSampleCount);
    
    (* Compute sum of squared deviations for unbiased sample variance *)
    rTempSumSquares := 0.0;
    rTempDiff := aSPC_KeyholeDepthBuffer[1] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[2] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[3] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[4] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[5] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[6] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[7] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[8] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[9] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[10] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[11] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[12] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[13] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[14] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[15] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[16] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[17] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[18] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[19] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[20] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[21] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[22] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[23] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[24] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[25] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[26] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[27] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[28] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[29] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[30] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[31] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[32] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[33] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[34] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[35] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[36] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[37] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[38] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[39] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[40] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[41] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[42] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[43] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[44] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[45] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[46] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[47] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[48] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[49] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_KeyholeDepthBuffer[50] - rSPC_KeyholeDepthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    
    IF nSPC_PopulatedSampleCount > 1 THEN
        rTempSumSquares := rTempSumSquares / DINT_TO_REAL(nSPC_PopulatedSampleCount - 1);
    ELSE
        rTempSumSquares := 1.0;
    END_IF;
    
    (* 6-Iteration Newton-Raphson square root evaluation for sigma: r_{k+1} = 0.5 * (r_k + S^2 / r_k) *)
    rNewtonSqrtEstimate := 50.0; (* Initial seed for keyhole depth std dev *)
    (* Newton-Raphson Iteration 1 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 2 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 3 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 4 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 5 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 6 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    rSPC_KeyholeDepthStdDevUM := rNewtonSqrtEstimate;
    
    (* Compute Process Capability Indices Cp and Cpk for Keyhole Depth *)
    IF rSPC_KeyholeDepthStdDevUM > 0.1 THEN
        rSPC_KeyholeDepthCp := (rSPC_KeyholeUSL - rSPC_KeyholeLSL) / (6.0 * rSPC_KeyholeDepthStdDevUM);
        (* Cpu = (USL - Mean) / (3 * sigma) *)
        rTempDiff := (rSPC_KeyholeUSL - rSPC_KeyholeDepthMeanUM) / (3.0 * rSPC_KeyholeDepthStdDevUM);
        (* Cpl = (Mean - LSL) / (3 * sigma) *)
        rTempSum := (rSPC_KeyholeDepthMeanUM - rSPC_KeyholeLSL) / (3.0 * rSPC_KeyholeDepthStdDevUM);
        (* Cpk = MIN(Cpu, Cpl) *)
        IF rTempDiff < rTempSum THEN
            rSPC_KeyholeDepthCpk := rTempDiff;
        ELSE
            rSPC_KeyholeDepthCpk := rTempSum;
        END_IF;
    ELSE
        rSPC_KeyholeDepthCp := 2.0;
        rSPC_KeyholeDepthCpk := 2.0;
    END_IF;
ELSE
    rSPC_KeyholeDepthMeanUM := 1500.0;
    rSPC_KeyholeDepthStdDevUM := 10.0;
    rSPC_KeyholeDepthCp := 1.67;
    rSPC_KeyholeDepthCpk := 1.67;
END_IF;

(* Step 3: Compute Rolling Sample Mean & Variance for Weld Bead Crown Width [um] *)
IF nSPC_PopulatedSampleCount >= 5 THEN
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[1];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[2];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[3];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[4];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[5];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[6];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[7];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[8];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[9];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[10];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[11];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[12];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[13];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[14];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[15];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[16];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[17];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[18];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[19];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[20];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[21];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[22];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[23];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[24];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[25];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[26];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[27];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[28];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[29];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[30];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[31];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[32];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[33];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[34];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[35];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[36];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[37];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[38];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[39];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[40];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[41];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[42];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[43];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[44];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[45];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[46];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[47];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[48];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[49];
    rTempSum := rTempSum + aSPC_BeadWidthBuffer[50];
    rSPC_BeadWidthMeanUM := rTempSum / DINT_TO_REAL(nSPC_PopulatedSampleCount);
    
    rTempSumSquares := 0.0;
    rTempDiff := aSPC_BeadWidthBuffer[1] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[2] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[3] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[4] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[5] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[6] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[7] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[8] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[9] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[10] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[11] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[12] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[13] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[14] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[15] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[16] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[17] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[18] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[19] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[20] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[21] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[22] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[23] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[24] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[25] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[26] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[27] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[28] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[29] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[30] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[31] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[32] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[33] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[34] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[35] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[36] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[37] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[38] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[39] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[40] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[41] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[42] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[43] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[44] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[45] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[46] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[47] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[48] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[49] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_BeadWidthBuffer[50] - rSPC_BeadWidthMeanUM;
    rTempSumSquares := rTempSumSquares + (rTempDiff * rTempDiff);
    
    IF nSPC_PopulatedSampleCount > 1 THEN
        rTempSumSquares := rTempSumSquares / DINT_TO_REAL(nSPC_PopulatedSampleCount - 1);
    ELSE
        rTempSumSquares := 1.0;
    END_IF;
    
    rNewtonSqrtEstimate := 40.0; (* Initial seed for bead width std dev *)
    (* Newton-Raphson Iteration 1 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 2 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 3 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 4 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 5 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    (* Newton-Raphson Iteration 6 *)
    IF rNewtonSqrtEstimate > 0.001 THEN
        rNewtonSqrtEstimate := 0.5 * (rNewtonSqrtEstimate + (rTempSumSquares / rNewtonSqrtEstimate));
    ELSE
        rNewtonSqrtEstimate := 1.0;
    END_IF;
    
    IF rNewtonSqrtEstimate > 0.1 THEN
        rTempDiff := (rSPC_BeadWidthUSL - rSPC_BeadWidthMeanUM) / (3.0 * rNewtonSqrtEstimate);
        rTempSum := (rSPC_BeadWidthMeanUM - rSPC_BeadWidthLSL) / (3.0 * rNewtonSqrtEstimate);
        IF rTempDiff < rTempSum THEN
            rSPC_BeadWidthCpk := rTempDiff;
        ELSE
            rSPC_BeadWidthCpk := rTempSum;
        END_IF;
    ELSE
        rSPC_BeadWidthCpk := 2.0;
    END_IF;
ELSE
    rSPC_BeadWidthMeanUM := 1200.0;
    rSPC_BeadWidthCpk := 1.67;
END_IF;

(* Step 4: Evaluate Statistical Out-of-Control & Process Capability Alert Rules *)
IF (rSPC_KeyholeDepthCpk < 1.33) OR (rSPC_BeadWidthCpk < 1.33) THEN
    bSPC_ProcessCapabilityAlert := TRUE;
ELSE
    bSPC_ProcessCapabilityAlert := FALSE;
END_IF;

(* Western Electric Rule 1: Single point beyond 3-sigma control limits *)
rTempDiff := rVotedOCTKeyholeDepthUM - rSPC_KeyholeDepthMeanUM;
IF (rTempDiff > (3.0 * rSPC_KeyholeDepthStdDevUM)) OR (rTempDiff < -(3.0 * rSPC_KeyholeDepthStdDevUM)) THEN
    bSPC_WesternElectricViolation := TRUE;
ELSE
    bSPC_WesternElectricViolation := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 9: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ACTUATOR MAPPING === *)
(* ======================================================================================================================== *)
(*
   High-Density 32-Bit Industrial Telemetry & Fieldbus Gateway Mapping:
   Registers:
     - dwStatusRegister1: Master Cell Operational Status (PackML state, process flags, cycle state)
     - dwStatusRegister2: Cyber-Physical Subsystem & TMR Sensor Triad Health Diagnostics
     - dwAlarmRegister1: ANSI/ISA-18.2 Process Alarms 1 to 16 trip status
     - dwAlarmRegister2: ANSI/ISA-18.2 Process Alarms 17 to 24 trip & unack status
     - dwDiagnosticSafetyRegister: ISO 13849-1 Cat 4 / PL e Dual-Channel Safety Status
*)

(* --- Pack 32-Bit Operational Status Register 1 (dwStatusRegister1) --- *)
dwStatusRegister1 := 16#00000000;
IF bSystemReady THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000001;
END_IF;
IF bSystemActive THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000002;
END_IF;
IF bSystemFaultActive THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000004;
END_IF;
IF bSystemWarningActive THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000008;
END_IF;
IF bLaserEmissionEnableCmd THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000010;
END_IF;
IF bLaserSafetyShutterOpenCmd THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000020;
END_IF;
IF (bLaserShutterOpenedFeedbackChA AND bLaserShutterOpenedFeedbackChB) THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000040;
END_IF;
IF bLaserAimingBeamEnableCmd THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000080;
END_IF;
IF bWobbleGeneratorActive THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000100;
END_IF;
IF bSeamTrackingVisionReady THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000200;
END_IF;
IF bSeamTrackingLocked THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000400;
END_IF;
IF bFixtureClampSolenoidEnergized THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00000800;
END_IF;
IF (bFixtureAllClampsClosedChA AND bFixtureAllClampsClosedChB) THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00001000;
END_IF;
IF bCrossjetAirKnifeSolenoidCmd THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00002000;
END_IF;
IF bShieldingGasSupplySolenoidCmd THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00004000;
END_IF;
IF bCycleCompleteSignal THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#00008000;
END_IF;
IF bManualModeSelect THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#02000000;
END_IF;
IF bDryRunModeSelect THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#04000000;
END_IF;
IF bSPC_ProcessCapabilityAlert THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#08000000;
END_IF;
IF bSPC_WesternElectricViolation THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#10000000;
END_IF;
IF bSafetyCircuitArmed THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#20000000;
END_IF;
IF bSafetySystemHealthy THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#40000000;
END_IF;
IF (nCycleLoopCounter MOD 2 = 0) THEN
    dwStatusRegister1 := dwStatusRegister1 OR DWORD#16#80000000;
END_IF;
(* Pack 5-bit PackML State Index into bits 16..20 *)
dwStatusRegister1 := dwStatusRegister1 OR SHL(DINT_TO_DWORD(nPackMLStateCurrent AND 16#1F), 16);
(* Pack 4-bit Step Index into bits 21..24 *)
dwStatusRegister1 := dwStatusRegister1 OR SHL(DINT_TO_DWORD(nActiveStepInState AND 16#0F), 21);

(* --- Pack 32-Bit Subsystem Health Register 2 (dwStatusRegister2) --- *)
dwStatusRegister2 := 16#00000000;
IF bTMR_Triad1_DegradedMode THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000001;
END_IF;
IF bTMR1_ChannelAFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000002;
END_IF;
IF bTMR1_ChannelBFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000004;
END_IF;
IF bTMR1_ChannelCFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000008;
END_IF;
IF bTMR_Triad2_DegradedMode THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000010;
END_IF;
IF bTMR2_ChannelAFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000020;
END_IF;
IF bTMR2_ChannelBFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000040;
END_IF;
IF bTMR2_ChannelCFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000080;
END_IF;
IF bTMR_Triad3_DegradedMode THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000100;
END_IF;
IF bTMR3_ChannelAFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000200;
END_IF;
IF bTMR3_ChannelBFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000400;
END_IF;
IF bTMR3_ChannelCFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00000800;
END_IF;
IF bTMR_Triad4_DegradedMode THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00001000;
END_IF;
IF bTMR4_ChannelAFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00002000;
END_IF;
IF bTMR4_ChannelBFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00004000;
END_IF;
IF bTMR4_ChannelCFault THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00008000;
END_IF;
IF bTMR_DiscrepancyTripActive THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00010000;
END_IF;
IF bLaserPowerSupplyReady THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00020000;
END_IF;
IF bGalvoXServoReady THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00040000;
END_IF;
IF bGalvoYServoReady THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00080000;
END_IF;
IF bGalvoZServoReady THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00100000;
END_IF;
IF bChillerCoolantLoopBoosterPumpCmd THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00200000;
END_IF;
IF bFumeExtractionDuctDamperCmd THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00400000;
END_IF;
IF bStateSpaceInitialized THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#00800000;
END_IF;
IF bSPC_BufferFilled THEN
    dwStatusRegister2 := dwStatusRegister2 OR DWORD#16#01000000;
END_IF;
(* Pack Recipe ID into bits 25..31 *)
dwStatusRegister2 := dwStatusRegister2 OR SHL(DINT_TO_DWORD(nRecipeID AND 16#7F), 25);

(* --- Pack 32-Bit Alarm Register 1: Alarms 01 to 16 (dwAlarmRegister1) --- *)
dwAlarmRegister1 := 16#00000000;
IF bAlarm_01_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000001;
END_IF;
IF bAlarm_02_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000002;
END_IF;
IF bAlarm_03_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000004;
END_IF;
IF bAlarm_04_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000008;
END_IF;
IF bAlarm_05_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000010;
END_IF;
IF bAlarm_06_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000020;
END_IF;
IF bAlarm_07_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000040;
END_IF;
IF bAlarm_08_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000080;
END_IF;
IF bAlarm_09_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000100;
END_IF;
IF bAlarm_10_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000200;
END_IF;
IF bAlarm_11_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000400;
END_IF;
IF bAlarm_12_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00000800;
END_IF;
IF bAlarm_13_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00001000;
END_IF;
IF bAlarm_14_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00002000;
END_IF;
IF bAlarm_15_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00004000;
END_IF;
IF bAlarm_16_TripLatched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR DWORD#16#00008000;
END_IF;

(* --- Pack 32-Bit Alarm Register 2: Alarms 17 to 24 & Unack Status (dwAlarmRegister2) --- *)
dwAlarmRegister2 := 16#00000000;
IF bAlarm_17_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000001;
END_IF;
IF bAlarm_18_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000002;
END_IF;
IF bAlarm_19_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000004;
END_IF;
IF bAlarm_20_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000008;
END_IF;
IF bAlarm_21_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000010;
END_IF;
IF bAlarm_22_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000020;
END_IF;
IF bAlarm_23_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000040;
END_IF;
IF bAlarm_24_TripLatched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000080;
END_IF;
IF bAlarm_01_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000100;
END_IF;
IF bAlarm_02_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000200;
END_IF;
IF bAlarm_03_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000400;
END_IF;
IF bAlarm_04_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00000800;
END_IF;
IF bAlarm_05_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00001000;
END_IF;
IF bAlarm_06_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00002000;
END_IF;
IF bAlarm_07_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00004000;
END_IF;
IF bAlarm_08_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00008000;
END_IF;
IF bAlarm_09_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00010000;
END_IF;
IF bAlarm_10_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00020000;
END_IF;
IF bAlarm_11_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00040000;
END_IF;
IF bAlarm_12_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00080000;
END_IF;
IF bAlarm_13_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00100000;
END_IF;
IF bAlarm_14_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00200000;
END_IF;
IF bAlarm_15_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00400000;
END_IF;
IF bAlarm_16_Unack THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR DWORD#16#00800000;
END_IF;

(* --- Pack 32-Bit Safety Diagnostic Register (dwDiagnosticSafetyRegister) --- *)
dwDiagnosticSafetyRegister := 16#00000000;
IF bSafetyGateClosedInterlockChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000001;
END_IF;
IF bSafetyGateClosedInterlockChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000002;
END_IF;
IF bSafetyLightCurtainClearChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000004;
END_IF;
IF bSafetyLightCurtainClearChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000008;
END_IF;
IF bLaserActiveGuardWallHealthyChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000010;
END_IF;
IF bLaserActiveGuardWallHealthyChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000020;
END_IF;
IF bSafetyPneumaticDumpValveFeedbackChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000040;
END_IF;
IF bSafetyPneumaticDumpValveFeedbackChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000080;
END_IF;
IF bSafetyContactorFeedbackChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000100;
END_IF;
IF bSafetyContactorFeedbackChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000200;
END_IF;
IF bLaserShutterOpenedFeedbackChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000400;
END_IF;
IF bLaserShutterOpenedFeedbackChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00000800;
END_IF;
IF bLaserShutterClosedFeedbackChA THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00001000;
END_IF;
IF bLaserShutterClosedFeedbackChB THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00002000;
END_IF;
IF bSafetyDiscrepancyError THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00004000;
END_IF;
IF bSafetyCircuitArmed THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00008000;
END_IF;
IF bSafetySystemHealthy THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00010000;
END_IF;
IF bSafetyTorqueOff_STO_Active THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00020000;
END_IF;
IF bLaserSafetyInterlockTripped THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00040000;
END_IF;
IF bEmergencyStopCmd THEN
    dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR DWORD#16#00080000;
END_IF;

(* Step 3: Increment scan loop counter and continuous system execution timer *)
nCycleLoopCounter := nCycleLoopCounter + 1;
tCurrentSystemTime := tCurrentSystemTime + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);

END_FUNCTION_BLOCK