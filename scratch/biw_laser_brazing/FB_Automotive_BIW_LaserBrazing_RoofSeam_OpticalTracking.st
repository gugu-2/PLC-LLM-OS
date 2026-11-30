FUNCTION_BLOCK FB_Automotive_BIW_LaserBrazing_RoofSeam_OpticalTracking
(*
========================================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE - SYNTHETIC IEC 61131-3 DATASET ENGINE
  SYSTEM DESIGNATION: CPS-AUTO-BIW-BRAZE-4KWMULTIWAV-OPTTRACK-WIREFEED-ZINCOBS-V7
  DOMAIN ASSIGNMENT: Automotive & Commercial Vehicles: Robotic BIW Roof Seam Laser Brazing
  TARGET ASSET: Robotic Automated Laser Brazing Cell for Galvanized Steel Body-in-White (BIW) Roof Seams
                (4 kW Multi-Wavelength Laser, Coaxial High-Speed Optical Seam Tracking with Joint Gap/Misfit
                Profilometry, Dynamic Cold-Wire Feeder Closed-Loop Wire-Feed-to-TCP Speed Synchronization,
                Zinc Outgassing Vapor Pressure Observer, Molten Braze Wetting Contact Angle Observer,
                and ISO 13849-1 Cat 4 PL e Safety Enclosure)
========================================================================================================================
  ARCHITECTURAL SPECIFICATION & FIRST-PRINCIPLES CYBER-PHYSICAL FORMULATIONS:
    1. HIGH-POWER MULTI-WAVELENGTH LASER SYSTEM (4.0 kW CONTINUOUS OPTICAL POWER):
       - Hybrid Diode-Fiber dual-wavelength / multi-beam optical shaping architecture:
         * Ring preheat beam: lambda = 980 nm +/- 10 nm (0.0 to 1.8 kW) with broad annular beam profile (diameter 2.5 mm)
           delivering controlled surface heating to pre-evaporate zinc coating ahead of brazing front.
         * Core brazing beam: lambda = 1070 nm +/- 10 nm (0.0 to 2.5 kW) with narrow circular beam profile (diameter 1.2 mm)
           focused precisely on filler wire tip and root of roof ditch groove to melt filler wire smoothly.
       - Fast power modulation capability: 0.0 kW to 4.0 kW with step response time < 80 us.
       - Active back-reflection optical sensor monitoring with rapid optical interlock trip (< 10 us).
       - Triple Modular Redundant (2oo3 TMR) optical power sensing triad:
         Triad Channel A (coaxial beam splitter photodiode), Triad Channel B (calorimeter), Triad Channel C (power monitor).
       - Linear heat input formulation: E_braze = P_laser_total / v_tcp [J/mm] (nominal operating window 45 to 70 J/mm).
    2. COAXIAL HIGH-SPEED OPTICAL SEAM TRACKING & PROFILOMETRY:
       - High-speed CMOS structured-light laser triangulation sensor coaxially integrated with braze optics,
         sampling at 1000 Hz with lead distance d_lead = 18.0 mm ahead of molten braze wetting front.
       - Multi-parameter joint geometry extraction:
         * Lateral seam center position offset dx [mm] (tolerance window +/- 0.15 mm).
         * Normal stand-off vertical distance offset dy [mm] (focal plane adjustment window +/- 0.20 mm).
         * Joint gap width g_gap [mm] (nominal roof ditch gap 0.05 to 0.40 mm).
         * Vertical sheet misfit / step height h_step [mm] between roof outer panel and body side outer panel.
         * Seam tangent direction angle alpha_seam [rad] and 3D ditch curvature kappa_seam [1/m].
       - Coaxial protective cover glass contamination detection via optical transmission attenuation monitor.
    3. DYNAMIC COLD-WIRE FEEDER CLOSED-LOOP SPEED SYNCHRONIZATION:
       - Filler wire: CuSi3 (Copper-Silicon 3%) or CuAl8 (Copper-Aluminum 8%), nominal wire diameter d_w = 1.0 or 1.2 mm.
       - Dual-drive push-pull master-slave servo motor configuration (master push motor at barrel, slave pull motor at torch).
       - Dynamic wire feed speed v_w [m/min] electronically geared to robot tool center point travel speed v_tcp [m/min]:
           v_w(t) = r_vw0 * v_tcp(t) * [1.0 + k_gap * g_gap(t) + k_misfit * |h_step(t)|]
         where r_vw0 is nominal wire-to-travel feed ratio (0.85 to 1.20) and k_gap modulates filler deposition volume.
       - Continuous wire slip detection: Delta_v_slip = |v_push - v_pull| with rapid wire jam interlock trip (< 25 ms).
       - Low-voltage tactile/resistive wire tip sensing circuit detecting groove touch-sense for automated seam ignition.
       - Anti-stickback wire snip and retract sequence: reverse wire retract (8.0 mm) followed by pneumatic mechanical
         shear cut to guarantee uniform ball-free wire tip preparation for subsequent BIW body roof.
    4. ZINC OUTGASSING VAPOR PRESSURE CYBER-PHYSICAL OBSERVER:
       - Galvanized steel sheet coatings (hot-dip galvanized HDG or electro-galvanized EG, zinc mass 40 to 140 g/m^2).
       - Thermodynamic clash: Zinc boiling point T_boil_Zn = 906 deg C (generating vapor pressure > 1.0 bar),
         while CuSi3 braze melting range is 965 to 1030 deg C, and steel melting point is 1538 deg C.
       - If molten braze covers seam before zinc sublimates, trapped zinc gas blows out through liquid copper pool,
         causing severe spatter, pinhole porosity, and Class-A surface cosmetic rejection.
       - Clausius-Clapeyron sublimation vapor pressure formulation:
           P_Zn(T_surf) = P_0 * exp( -Delta_H_vap / (R * (T_surf + 273.15)) )
         where Delta_H_vap = 115.3 kJ/mol, R = 8.314 J/(mol*K), and P_0 = 1.18e5 bar.
       - Plume vapor pressure observer dynamically modulates preheat laser power P_pre and robot lead speed
         to safely vent zinc vapor ahead of the liquid braze wetting front.
    5. MOLTEN BRAZE WETTING CONTACT ANGLE OBSERVER:
       - Young-Dupré surface tension thermodynamic equilibrium at triple-phase contact line:
           gamma_SV - gamma_SL = gamma_LV * cos(theta_wet)
         where gamma_SV is solid-vapor interfacial energy, gamma_SL is solid-liquid interfacial energy,
         gamma_LV is liquid-vapor surface tension (~1.12 N/m for liquid CuSi3), and theta_wet is wetting contact angle.
       - Dynamic wetting spread velocity governed by Hoffman-Voinov-Tanner hydrodynamic law:
           v_spread = (gamma_LV / mu_liquid) * (theta_wet^3 - theta_0^3)
         where mu_liquid is dynamic viscosity of molten braze (~0.0035 Pa*s).
       - Optimal Class-A automotive roof seam wetting window: 25.0 deg <= theta_wet <= 42.0 deg.
         If theta_wet > 55 deg: balling defect, lack of braze bonding. If theta_wet < 15 deg: braze sag, burn-through.
       - Crown fillet meniscus transition radius R_fillet >= 1.5 mm ensuring zero visible roof seam after E-coat & paint.
    6. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING SUITE:
       - Triad 1: Multi-Wavelength Laser Total Optical Power [kW] (Coaxial photodiode, calorimeter, DC current monitor).
       - Triad 2: High-Speed Optical Seam Tracking Joint Gap Width [mm] (CMOS line 1, stereoscopic line 2, reflectance).
       - Triad 3: Dynamic Cold-Wire Feeder Feed Speed [m/min] (Master push resolver, slave pull encoder, tactile wheel).
       - Triad 4: Shielding Gas (Argon) Delivery Mass Flow Rate [l/min] (Thermal flow A, orifice flow B, vortex flow C).
       - Pairwise discrepancy residual tracking with configurable trip timers and bumpless degradation.
    7. 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE SYSTEM OBSERVER (x[k+1] = A*x[k] + B*u[k] + L*(y - C*x - D*u)):
       - State Vector x = [x1: Wetting Contact Angle [deg], x2: Braze Pool Temperature [deg C],
                           x3: Optical Seam Lateral Offset [um], x4: Optical Seam Stand-off [um],
                           x5: Zinc Outgassing Plume Pressure [bar], x6: Wire-to-Melt Relative Velocity [mm/s],
                           x7: Braze Crown Wetting Width [um], x8: Optical Thermal Lens Deflection [um]]^T.
       - Control Input Vector u = [u1: Laser Total Power [kW], u2: Dynamic Wire Feed Speed [m/min],
                                   u3: Seam Tracker Lateral Correction Velocity [mm/s],
                                   u4: Seam Tracker Stand-off Correction Velocity [mm/s]]^T.
       - Output Observation Vector y = [y1: Voted Joint Gap Width [um], y2: Braze Pool IR Pyrometer Temp [deg C],
                                        y3: Optical Measured Lateral Offset [um], y4: Tactile Wire Feed Speed [mm/s]]^T.
    8. UNROLLED RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8):
       - Quadratic cost minimization: sum_{k=0..7} [(x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k] + terminal P.
       - Projected Gradient Descent (PGD) unrolled across 8 prediction steps with box constraints and actuator slew limits.
    9. DETERMINISTIC 17-STAGE ANSI/ISA-TR88.00.02 (PackML) PRODUCTION FINITE STATE MACHINE:
       - Complete cycle orchestration: Cleared, Stopped, Starting, Idle, Suspended, Execute, Stopping, Aborting, Aborted,
         Holding, Held, Unholding, Suspending, Unsuspending, Resetting, Completing, Complete.
       - High-speed execute sub-phases: Pre-Seam Clamp -> Optical Profile Search -> Zinc Preheat -> Wire Touch-Sense ->
         Closed-Loop Brazing -> Seam Tail Crater-Fill -> Wire Retract & Snip -> Gas Purge -> Seam Complete.
   10. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT SUITE:
       - 28 prioritized alarms with High-High (HH), High (H), Low (L), Low-Low (LL) thresholds, deadband hysteresis,
         debounce delay timers, priority escalation, and latching reset controls.
   11. ISO 13849-1 CATEGORY 4 / PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF):
       - Dual-channel cross-monitored interlocks for safety enclosure gates, laser optical shutter status, light curtains,
         zinc fume extraction flow switches, shielding gas pressure switches, and emergency stops with < 40 ms trip.
   12. ROLLING 50-ROOF STATISTICAL PROCESS CONTROL (SPC) ENGINE:
       - 50-roof FIFO buffer tracking wetting contact angle, joint gap width, zinc vapor pressure, and linear heat input.
       - Sample mean, sample variance, standard deviation via Newton-Raphson square root, and capability metrics: Cp, Cpk.
   13. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & DIAGNOSTICS REGISTERS:
       - Modbus/Profinet/EtherNet/IP packed 32-bit registers for fieldbus gateway transmission.
========================================================================================================================
*)
VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & OPERATOR CONTROLS ==================== *)
    bEnableSystem                       : BOOL;         (* Master system enable command from Line PLC [BOOL] *)
    bStartCycleCmd                      : BOOL;         (* Station cycle start pushbutton / supervisory trigger [BOOL] *)
    bStopCycleCmd                       : BOOL;         (* Controlled cycle stop command (finishes current roof seam) [BOOL] *)
    bEmergencyStopCmd                   : BOOL;         (* Emergency Stop command from HMI or safety bus [BOOL] *)
    bResetFaultCmd                      : BOOL;         (* Station master fault reset and alarm acknowledge [BOOL] *)
    bHoldCmd                            : BOOL;         (* Supervisory process hold command [BOOL] *)
    bUnholdCmd                          : BOOL;         (* Supervisory process unhold command [BOOL] *)
    bSuspendCmd                         : BOOL;         (* Starvation or downstream backpressure suspend command [BOOL] *)
    bUnsuspendCmd                       : BOOL;         (* Station resume from suspended state [BOOL] *)
    bManualModeSelect                   : BOOL;         (* Manual maintenance mode select [BOOL] *)
    bDryRunModeSelect                   : BOOL;         (* Dry-run test mode without laser emission or wire feed [BOOL] *)
    bBypassSafetyInterlocks             : BOOL;         (* Maintenance authorized safety bypass with key switch [BOOL] *)
    bPurgeGasCmd                        : BOOL;         (* Manual shielding gas purge command [BOOL] *)
    bWireInchingForwardCmd              : BOOL;         (* Manual wire inching jog forward command [BOOL] *)
    bWireInchingReverseCmd              : BOOL;         (* Manual wire inching jog reverse command [BOOL] *)
    bWireSnipManualTrigger              : BOOL;         (* Manual trigger for pneumatic wire snip mechanism [BOOL] *)
    bOpticalCalibrationRoutineCmd       : BOOL;         (* Optical seam tracker zero-datum calibration trigger [BOOL] *)
    nRecipeID                           : DINT;         (* Active BIW roof seam brazing recipe ID index (1..64) [DINT] *)
    nSeamTotalCount                     : DINT;         (* Total programmed brazing seams for current BIW roof [DINT] *)
    nActiveSeamIndex                    : DINT;         (* Current executing brazing seam index (1..nSeamTotalCount) [DINT] *)
    tCycleTimeoutPreset                 : TIME;         (* Maximum permissible total roof brazing cycle time [ms] *)
    tGasPreFlowTime                     : TIME;         (* Shielding gas pre-flow dwell before laser ignition [ms] *)
    tGasPostFlowTime                    : TIME;         (* Shielding gas post-flow dwell after laser shutoff [ms] *)
    tWireIgnitionDwellTime              : TIME;         (* Wire contact touch-sense ignition dwell time [ms] *)
    tCraterFillDownslopeTime            : TIME;         (* Seam tail power and wire speed downslope ramp time [ms] *)
    
    (* ==================== 4 kW MULTI-WAVELENGTH LASER SOURCE SIGNALS ==================== *)
    bLaserPowerSupplyReady              : BOOL;         (* Multi-wavelength laser main DC power supply ready [BOOL] *)
    bLaserDiodeModulesEnabled           : BOOL;         (* Laser pump diode modules energized [BOOL] *)
    bLaserShutterOpenedFeedbackChA      : BOOL;         (* Mechanical laser safety shutter open feedback Channel A [BOOL] *)
    bLaserShutterOpenedFeedbackChB      : BOOL;         (* Mechanical laser safety shutter open feedback Channel B [BOOL] *)
    bLaserShutterClosedFeedbackChA     : BOOL;         (* Mechanical laser safety shutter closed feedback Channel A [BOOL] *)
    bLaserShutterClosedFeedbackChB     : BOOL;         (* Mechanical laser safety shutter closed feedback Channel B [BOOL] *)
    bLaserFiberInterlockChA             : BOOL;         (* Delivery fiber continuity safety loop Channel A [BOOL] *)
    bLaserFiberInterlockChB             : BOOL;         (* Delivery fiber continuity safety loop Channel B [BOOL] *)
    rLaserNominalPowerTarget            : REAL;         (* Programmed total laser power setpoint target [kW] *)
    rLaserRingPowerRatioTarget          : REAL;         (* Programmed ratio of annular preheat ring power [0.0..1.0] [%] *)
    rLaserPowerRampRate                 : REAL;         (* Laser power up/down ramp slew rate [kW/s] *)
    rLaserBackReflectionRaw             : REAL;         (* Coaxial back-reflection optical photodetector reading [W] *)
    rLaserChillerWaterTempSupply        : REAL;         (* Laser resonator deionized cooling water supply temp [deg C] *)
    rLaserChillerWaterFlowRate          : REAL;         (* Laser cooling circuit water volumetric flow rate [l/min] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 1: MULTI-WAVELENGTH LASER POWER ==================== *)
    rLaserPowerRaw_ChannelA             : REAL;         (* Coaxial beam splitter optical photodiode laser power sensor [kW] *)
    rLaserPowerRaw_ChannelB             : REAL;         (* External integrating sphere laser calorimeter sensor [kW] *)
    rLaserPowerRaw_ChannelC             : REAL;         (* Laser power supply current-derived calculated power [kW] *)
    bLaserPowerChA_HealthOK             : BOOL;         (* Laser power sensor Channel A hardware OK [BOOL] *)
    bLaserPowerChB_HealthOK             : BOOL;         (* Laser power sensor Channel B hardware OK [BOOL] *)
    bLaserPowerChC_HealthOK             : BOOL;         (* Laser power sensor Channel C hardware OK [BOOL] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 2: OPTICAL SEAM TRACKING JOINT GAP ==================== *)
    rSeamGapRaw_ChannelA                : REAL;         (* Coaxial CMOS triangulation primary joint gap width [mm] *)
    rSeamGapRaw_ChannelB                : REAL;         (* Secondary stereoscopic laser line joint gap width [mm] *)
    rSeamGapRaw_ChannelC                : REAL;         (* Diffuse reflectance centroid algorithm joint gap width [mm] *)
    bSeamGapChA_HealthOK                : BOOL;         (* Optical seam gap sensor Channel A hardware OK [BOOL] *)
    bSeamGapChB_HealthOK                : BOOL;         (* Optical seam gap sensor Channel B hardware OK [BOOL] *)
    bSeamGapChC_HealthOK                : BOOL;         (* Optical seam gap sensor Channel C hardware OK [BOOL] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 3: DYNAMIC COLD-WIRE FEED SPEED ==================== *)
    rWireFeedSpeedRaw_ChannelA          : REAL;         (* Master push motor resolver wire feed speed [m/min] *)
    rWireFeedSpeedRaw_ChannelB          : REAL;         (* Slave pull motor high-resolution encoder wire feed speed [m/min] *)
    rWireFeedSpeedRaw_ChannelC          : REAL;         (* Tactile contact measuring wheel actual wire feed speed [m/min] *)
    bWireFeedChA_HealthOK               : BOOL;         (* Wire feed sensor Channel A hardware OK [BOOL] *)
    bWireFeedChB_HealthOK               : BOOL;         (* Wire feed sensor Channel B hardware OK [BOOL] *)
    bWireFeedChC_HealthOK               : BOOL;         (* Wire feed sensor Channel C hardware OK [BOOL] *)
    
    (* ==================== 2oo3 TMR SENSOR TRIAD 4: SHIELDING GAS (ARGON) FLOW ==================== *)
    rShieldingGasFlowRaw_ChannelA       : REAL;         (* Thermal mass flow meter A shielding gas flow [l/min] *)
    rShieldingGasFlowRaw_ChannelB       : REAL;         (* Differential pressure orifice flow meter B gas flow [l/min] *)
    rShieldingGasFlowRaw_ChannelC       : REAL;         (* Vortex shedding flow meter C shielding gas flow [l/min] *)
    bShieldingGasChA_HealthOK           : BOOL;         (* Gas flow sensor Channel A hardware OK [BOOL] *)
    bShieldingGasChB_HealthOK           : BOOL;         (* Gas flow sensor Channel B hardware OK [BOOL] *)
    bShieldingGasChC_HealthOK           : BOOL;         (* Gas flow sensor Channel C hardware OK [BOOL] *)
    
    (* ==================== REAL-TIME SEAM TRACKING & MISFIT PROFILOMETRY ==================== *)
    bSeamTrackingVisionReady            : BOOL;         (* Optical seam tracking profilometer online and initialized [BOOL] *)
    bSeamTrackingLocked                 : BOOL;         (* Optical seam tracking locked onto roof ditch groove [BOOL] *)
    rSeamLateralOffsetX                 : REAL;         (* Seam lateral tracking offset deviation dx [mm] *)
    rSeamVerticalOffsetY                : REAL;         (* Seam vertical stand-off height tracking offset dy [mm] *)
    rSeamMismatchHeight                 : REAL;         (* Measured vertical sheet misfit / step height h_step [mm] *)
    rSeamTangentAngleRad                : REAL;         (* Local seam tangent direction angle [rad] *)
    rSeamCurvatureRadius                : REAL;         (* Local 3D roof ditch curvature radius [m] *)
    rOpticCoverGlassContamination       : REAL;         (* Protective cover slide optical attenuation [%] *)
    rRobotTCPVelocityActual             : REAL;         (* Actual industrial robot tool center point forward travel speed [m/min] *)
    rRobotTCPAccelerationActual         : REAL;         (* Actual industrial robot tool center point acceleration [m/s^2] *)
    
    (* ==================== WIRE FEEDER MECHANICAL & ELECTRICAL FEEDBACK ==================== *)
    bWireSpoolLowWarning                : BOOL;         (* CuSi3 wire spool barrel level low warning switch [BOOL] *)
    bWireSpoolEmptyFault                : BOOL;         (* CuSi3 wire spool barrel exhausted empty fault switch [BOOL] *)
    bWireTipTouchSenseCircuitActive     : BOOL;         (* Low-voltage electrical contact circuit closed (wire touches roof) [BOOL] *)
    rWireTensionActualN                 : REAL;         (* Dynamic wire tension between push and pull drives [N] *)
    rWireMotorCurrentPushAmps           : REAL;         (* Master push servo motor drive current [A] *)
    rWireMotorCurrentPullAmps           : REAL;         (* Slave pull servo motor drive current [A] *)
    bWireSnipCylinderRetractedChA       : BOOL;         (* Pneumatic wire cutter cylinder retracted reed switch Ch A [BOOL] *)
    bWireSnipCylinderRetractedChB       : BOOL;         (* Pneumatic wire cutter cylinder retracted reed switch Ch B [BOOL] *)
    bWireSnipCylinderExtendedChA        : BOOL;         (* Pneumatic wire cutter cylinder extended reed switch Ch A [BOOL] *)
    bWireSnipCylinderExtendedChB        : BOOL;         (* Pneumatic wire cutter cylinder extended reed switch Ch B [BOOL] *)
    
    (* ==================== THERMAL & OPTICAL PROCESS SENSORS ==================== *)
    rBrazePoolPyrometerTempDegC         : REAL;         (* Coaxial two-color IR pyrometer molten braze pool temperature [deg C] *)
    rOpticsCollimatorHousingTempDegC    : REAL;         (* Brazing head collimator housing thermistor temperature [deg C] *)
    rOpticsFocusHousingTempDegC         : REAL;         (* Brazing head focusing lens housing thermistor temperature [deg C] *)
    rWireGuideTipTempDegC               : REAL;         (* Copper wire contact tip guide temperature [deg C] *)
    
    (* ==================== FIXTURE TOOLING & ROOF CLAMPING SENSORS ==================== *)
    bFixtureRoofClampedChA              : BOOL;         (* BIW roof tooling pneumatic toggle clamps engaged Channel A [BOOL] *)
    bFixtureRoofClampedChB              : BOOL;         (* BIW roof tooling pneumatic toggle clamps engaged Channel B [BOOL] *)
    rFixturePneumaticPressureBar        : REAL;         (* BIW roof clamp tooling main pneumatic supply pressure [bar] *)
    rRoofPanelThicknessMeasuredMM       : REAL;         (* LVDT sheet thickness check of galvanized steel roof panel [mm] *)
    
    (* ==================== SAFETY INSTRUMENTED SYSTEM (SIS) HARDWARE INPUTS ==================== *)
    bSafetyGate1_ClosedChA              : BOOL;         (* Brazing enclosure operator safety door 1 closed Ch A [BOOL] *)
    bSafetyGate1_ClosedChB              : BOOL;         (* Brazing enclosure operator safety door 1 closed Ch B [BOOL] *)
    bSafetyGate2_ClosedChA              : BOOL;         (* Brazing enclosure parts transfer gate 2 closed Ch A [BOOL] *)
    bSafetyGate2_ClosedChB              : BOOL;         (* Brazing enclosure parts transfer gate 2 closed Ch B [BOOL] *)
    bSafetyEStopChA                     : BOOL;         (* Dual-channel emergency stop circuit Channel A [BOOL] *)
    bSafetyEStopChB                     : BOOL;         (* Dual-channel emergency stop circuit Channel B [BOOL] *)
    bZincFumeExhaustAirFlowSwitchChA    : BOOL;         (* Zinc vapor extraction ventilation air flow switch Ch A [BOOL] *)
    bZincFumeExhaustAirFlowSwitchChB    : BOOL;         (* Zinc vapor extraction ventilation air flow switch Ch B [BOOL] *)
    rZincFumeExhaustVelocityMPS         : REAL;         (* Zinc vapor extraction duct air velocity [m/s] *)
    bShieldingGasPressureSwitchChA      : BOOL;         (* Shielding gas header pressure switch Channel A [BOOL] *)
    bShieldingGasPressureSwitchChB      : BOOL;         (* Shielding gas header pressure switch Channel B [BOOL] *)
    bSafetyResetPushbutton              : BOOL;         (* Safety circuit manual blue reset pushbutton [BOOL] *)
    (* ==================== DYNAMIC 250 Hz GALVO SCANNER OSCILLATION SIGNALS ==================== *)
    bGalvoScannerEnableCmd              : BOOL;         (* Master enable for 2-axis high-speed galvo scanner oscillation [BOOL] *)
    rGalvoOscillationFreqHz             : REAL;         (* Dynamic galvo scanner oscillation frequency [Hz] (nominal 250.0 Hz) [Hz] *)
    rGalvoOscillationAmpTransverseMM    : REAL;         (* Transverse beam oscillation amplitude across roof ditch [mm] *)
    rGalvoOscillationAmpLongitudinalMM  : REAL;         (* Longitudinal beam oscillation amplitude along seam axis [mm] *)
    nGalvoOscillationPattern            : DINT;         (* 1:Transverse Line, 2:Circular Wobble, 3:Lemniscate Figure-8 [DINT] *)
    rGalvoMirrorX_PositionFeedbackMRad  : REAL;         (* Galvanometer mirror X angular position feedback [mrad] *)
    rGalvoMirrorY_PositionFeedbackMRad  : REAL;         (* Galvanometer mirror Y angular position feedback [mrad] *)
    bGalvoDriverFaultChA                : BOOL;         (* Galvo X-axis amplifier servo fault Channel A [BOOL] *)
    bGalvoDriverFaultChB                : BOOL;         (* Galvo Y-axis amplifier servo fault Channel B [BOOL] *)
    
    (* ==================== IN-LINE PYROMETER CLOSED-LOOP TEMPERATURE SIGNALS ==================== *)
    bPyrometerClosedLoopControlEnable   : BOOL;         (* Active pyrometer feedback power trim enable [BOOL] *)
    rPyrometerTargetTempDegC            : REAL;         (* Target braze pool surface temperature setpoint [deg C] *)
    rPyrometerPID_Kp                    : REAL;         (* Closed-loop proportional gain [kW/deg C] *)
    rPyrometerPID_Ki                    : REAL;         (* Closed-loop integral gain [kW/(deg C*s)] *)
    rPyrometerPID_Kd                    : REAL;         (* Closed-loop derivative gain [kW*s/deg C] *)
    rPyrometerLaserPowerTrimMaxKW       : REAL;         (* Maximum permissible closed-loop power trim authority [kW] *)
    
    (* ==================== SAFETY ENCLOSURE NEGATIVE PRESSURE SIGNALS ==================== *)
    rEnclosureDifferentialPressurePa    : REAL;         (* Enclosure static negative differential pressure [Pa] *)
    rEnclosurePressureLL_TripLimitPa    : REAL;         (* Enclosure containment loss low-low trip limit [Pa] *)
    bEnclosureExhaustDamperOpenChA      : BOOL;         (* Fume extraction ventilation damper opened Ch A [BOOL] *)
    bEnclosureExhaustDamperOpenChB      : BOOL;         (* Fume extraction ventilation damper opened Ch B [BOOL] *)
    
    (* ==================== DUAL-CAPSTAN WIRE FEED FORWARD COMPENSATION SIGNALS ==================== *)
    bDualCapstanFeedForwardEnable       : BOOL;         (* Dynamic acceleration feed-forward enable [BOOL] *)
    rWireFeedForwardLeadTimeSec         : REAL;         (* Lead-lag feed-forward lead time constant T_lead [s] *)
    rWireFeedForwardLagTimeSec          : REAL;         (* Lead-lag feed-forward lag filter time constant T_lag [s] *)
    nFillerWireAlloyType                : DINT;         (* Filler wire material index: 1:CuSi3, 2:CuAl8 [DINT] *)
END_VAR
VAR_OUTPUT
    (* ==================== SYSTEM STATUS & PACKML OPERATIONAL WORDS ==================== *)
    bSystemReady                        : BOOL;         (* Brazing system healthy, interlocks clear, ready for cycle [BOOL] *)
    bSystemActive                       : BOOL;         (* Brazing station cycle currently active [BOOL] *)
    bSystemFaulted                      : BOOL;         (* Unlatched master station fault active [BOOL] *)
    bBrazingInExecution                 : BOOL;         (* Active laser braze emission and wire feed in progress [BOOL] *)
    nPackMLStateCurrent                 : DINT;         (* Current ANSI/ISA-TR88.00.02 (PackML) state index [1..17] [DINT] *)
    nActiveStepInState                  : DINT;         (* Sub-phase execution sequence step index [DINT] *)
    tStateElapsedTime                   : TIME;         (* Time elapsed in current PackML state [ms] *)
    bCycleCompleteSignal                : BOOL;         (* All programmed roof seams completed successfully [BOOL] *)
    rTotalCycleTimeActual               : REAL;         (* Measured total elapsed roof brazing cycle time [s] *)
    
    (* ==================== MULTI-WAVELENGTH LASER CONTROL OUTPUTS ==================== *)
    bLaserEmissionEnableCmd             : BOOL;         (* Laser optical emission main safety gate enable command [BOOL] *)
    bLaserPilotBeamEnableCmd            : BOOL;         (* Red (650 nm) aiming alignment pilot diode enable [BOOL] *)
    bLaserSafetyShutterOpenCmd          : BOOL;         (* Motorized laser safety shutter open command [BOOL] *)
    bLaserModulationGatePulse           : BOOL;         (* Fast hardware modulation gate pulse command [BOOL] *)
    rLaserPowerAnalogCommandTotal       : REAL;         (* Multi-wavelength total laser power command [kW] *)
    rLaserPowerCoreCommand              : REAL;         (* Core 1070 nm wire-melting laser power command [kW] *)
    rLaserPowerRingPreheatCommand       : REAL;         (* Annular 980 nm zinc pre-evaporation ring power command [kW] *)
    rLaserPowerAnalogVoltageCmd         : REAL;         (* Analog voltage to laser power supply [0.0..10.0 V] [V] *)
    rLaserEnergyTotalAccumulated        : REAL;         (* Total optical energy delivered during current roof seam [kJ] *)
    
    (* ==================== DYNAMIC WIRE FEEDER DRIVE COMMANDS ==================== *)
    bWireFeedMotorEnableCmd             : BOOL;         (* Wire feeder servo amplifier power stages enable [BOOL] *)
    bWireFeederForwardRunCmd            : BOOL;         (* Wire feeder dynamic forward feed run command [BOOL] *)
    bWireFeederReverseRetractCmd        : BOOL;         (* Wire feeder high-speed reverse retract command [BOOL] *)
    rWireFeedSpeedCommandMPM            : REAL;         (* Dynamic commanded wire feed speed [m/min] *)
    rWireFeedSpeedCommandMMPS           : REAL;         (* Commanded wire feed speed in engineering units [mm/s] *)
    rWireToTravelSpeedRatioActual       : REAL;         (* Actual instantaneous ratio v_wire / v_tcp [-] *)
    bWireSnipSolenoidCmd                : BOOL;         (* Pneumatic wire cutter shear blade extend command [BOOL] *)
    bWireSlipAlarmTripped               : BOOL;         (* Push-pull differential wire slip fault active [BOOL] *)
    
    (* ==================== OPTICAL SEAM TRACKING CORRECTION COMMANDS ==================== *)
    bSeamTrackingCorrectionsActive      : BOOL;         (* Optical seam tracking closed-loop corrections active [BOOL] *)
    rSeamCorrVelocityLateralX           : REAL;         (* Closed-loop lateral position correction velocity [mm/s] *)
    rSeamCorrVelocityVerticalZ          : REAL;         (* Closed-loop vertical stand-off correction velocity [mm/s] *)
    rCumulativeSeamLateralDispMM        : REAL;         (* Accumulated seam lateral displacement compensation [mm] *)
    rCumulativeSeamVerticalDispMM       : REAL;         (* Accumulated seam vertical stand-off compensation [mm] *)
    
    (* ==================== 2oo3 TMR VOTED PROCESS SENSOR VALUES ==================== *)
    rVotedLaserPowerKW                  : REAL;         (* 2oo3 TMR voted actual laser optical power [kW] *)
    rVotedSeamGapMM                     : REAL;         (* 2oo3 TMR voted optical seam joint gap width [mm] *)
    rVotedWireFeedSpeedMPM              : REAL;         (* 2oo3 TMR voted wire feed speed [m/min] *)
    rVotedShieldingGasFlowLPM           : REAL;         (* 2oo3 TMR voted shielding gas volumetric flow rate [l/min] *)
    bTMR_Triad1_DegradedMode            : BOOL;         (* Triad 1 (Laser Power) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_Triad2_DegradedMode            : BOOL;         (* Triad 2 (Seam Gap) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_Triad3_DegradedMode            : BOOL;         (* Triad 3 (Wire Feed) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_Triad4_DegradedMode            : BOOL;         (* Triad 4 (Shielding Gas) degraded from 3-channel to 2oo2 [BOOL] *)
    bTMR_DiscrepancyTripActive          : BOOL;         (* Sensor discrepancy exceeded allowable window, trip [BOOL] *)
    
    (* ==================== CYBER-PHYSICAL STATE ESTIMATES & OBSERVER SIGNALS ==================== *)
    rEstimatedContactAngleDeg           : REAL;         (* State x1: Cyber-physical estimated wetting contact angle [deg] *)
    rEstimatedBrazePoolTempDegC         : REAL;         (* State x2: Cyber-physical estimated braze pool temperature [deg C] *)
    rEstimatedLateralOffsetUM           : REAL;         (* State x3: State-space estimated seam lateral offset [um] *)
    rEstimatedStandOffOffsetUM          : REAL;         (* State x4: State-space estimated seam vertical stand-off [um] *)
    rEstimatedZincPlumePressureBar      : REAL;         (* State x5: Estimated zinc outgassing plume vapor pressure [bar] *)
    rEstimatedWireRelativeVelocityMMPS  : REAL;         (* State x6: Estimated wire-to-melt relative velocity [mm/s] *)
    rEstimatedCrownWettingWidthUM       : REAL;         (* State x7: Estimated braze crown wetting width [um] *)
    rEstimatedThermalLensShiftUM        : REAL;         (* State x8: Estimated optical protective window thermal shift [um] *)
    rWettingFrontVelocityMMPS           : REAL;         (* Hoffman-Voinov-Tanner computed braze wetting front velocity [mm/s] *)
    rZincDegassingRiskFactor            : REAL;         (* Normalized zinc blowhole / spatter risk factor [0.0..1.0] [%] *)
    rBrazeBeadMeniscusRadiusMM          : REAL;         (* Computed braze bead concave meniscus transition radius [mm] *)
    
    (* ==================== MODEL PREDICTIVE CONTROL (MPC) OPTIMIZER SIGNALS ==================== *)
    rMPC_LaserPowerOptimalKW            : REAL;         (* MPC receding horizon optimal laser power command [kW] *)
    rMPC_WireFeedSpeedOptimalMPM        : REAL;         (* MPC receding horizon optimal wire feed speed [m/min] *)
    rMPC_LateralCorrVelocityOptimal     : REAL;         (* MPC optimal lateral seam correction velocity [mm/s] *)
    rMPC_StandOffCorrVelocityOptimal    : REAL;         (* MPC optimal vertical stand-off correction velocity [mm/s] *)
    rMPC_CostFunctionMinimum            : REAL;         (* Quadratic optimization cost function value [J] *)
    
    (* ==================== AUXILIARY PROCESS ACTUATION OUTPUTS ==================== *)
    bShieldingGasMainSolenoidCmd        : BOOL;         (* Shielding gas main delivery solenoid valve command [BOOL] *)
    bZincFumeExhaustBoosterFanCmd       : BOOL;         (* Zinc fume extraction hood high-velocity booster fan [BOOL] *)
    bOpticsCrossjetAirKnifeSolenoidCmd  : BOOL;         (* Brazing head optical protective air-knife solenoid [BOOL] *)
    bWireTouchSenseCircuitEnableCmd     : BOOL;         (* Enable low-voltage touch-sense circuit for wire tip [BOOL] *)
    
    (* ==================== STATISTICAL PROCESS CONTROL (SPC) METRICS ==================== *)
    rSPC_ContactAngleMeanDeg            : REAL;         (* 50-roof rolling sample mean wetting contact angle [deg] *)
    rSPC_ContactAngleStdDevDeg          : REAL;         (* 50-roof rolling sample standard deviation contact angle [deg] *)
    rSPC_ContactAngleCpk                : REAL;         (* Process capability index Cpk for wetting contact angle [-] *)
    rSPC_JointGapMeanMM                 : REAL;         (* 50-roof rolling sample mean joint gap width [mm] *)
    rSPC_JointGapCpk                    : REAL;         (* Process capability index Cpk for joint gap width [-] *)
    rSPC_ZincPlumePressureMeanBar       : REAL;         (* 50-roof rolling sample mean zinc plume vapor pressure [bar] *)
    rSPC_ZincPlumePressureCpk           : REAL;         (* Process capability index Cpk for zinc degassing pressure [-] *)
    rSPC_LinearHeatInputMeanJ_MM        : REAL;         (* 50-roof rolling sample mean linear heat input [J/mm] *)
    rSPC_LinearHeatInputCpk             : REAL;         (* Process capability index Cpk for linear heat input [-] *)
    bSPC_ProcessCapabilityAlert         : BOOL;         (* Process capability alert (any monitored Cpk < 1.33) [BOOL] *)
    
    (* ==================== ISO 13849-1 CAT 4 / PL e SAFETY STATUS ==================== *)
    bSafetySystemHealthy                : BOOL;         (* Safety category 4 PL e dual-channel system healthy [BOOL] *)
    bSafetyTorqueOff_STO_Active         : BOOL;         (* Safe Torque Off commanded to wire feeder and robot [BOOL] *)
    bLaserSafetyInterlockTripped        : BOOL;         (* Hardware safety circuit de-energized, laser disabled [BOOL] *)
    bSafetyDiscrepancyError             : BOOL;         (* Dual-channel input discrepancy timeout exceeded [BOOL] *)
    
    (* ==================== BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS ==================== *)
    dwStatusRegister1                   : DWORD;        (* 32-bit packed system operational status word 1 [DWORD] *)
    dwStatusRegister2                   : DWORD;        (* 32-bit packed subsystem status word 2 [DWORD] *)
    dwAlarmRegister1                    : DWORD;        (* 32-bit packed alarm status word 1 (Alarms 1..16) [DWORD] *)
    dwAlarmRegister2                    : DWORD;        (* 32-bit packed alarm status word 2 (Alarms 17..28) [DWORD] *)
    dwDiagnosticSafetyRegister          : DWORD;        (* 32-bit packed safety diagnostic register [DWORD] *)
    (* ==================== DYNAMIC GALVO SCANNER CONTROLLER OUTPUTS ==================== *)
    bGalvoScannerActive                 : BOOL;         (* Galvo 250 Hz scanner actively oscillating [BOOL] *)
    rGalvoMirrorX_CommandVoltageV       : REAL;         (* Galvanometer mirror X analog command voltage [-10.0..+10.0 V] [V] *)
    rGalvoMirrorY_CommandVoltageV       : REAL;         (* Galvanometer mirror Y analog command voltage [-10.0..+10.0 V] [V] *)
    rGalvoInstantaneousPositionX_MM     : REAL;         (* Focal spot transverse deflection offset [mm] *)
    rGalvoInstantaneousPositionY_MM     : REAL;         (* Focal spot longitudinal deflection offset [mm] *)
    rGalvoDynamicOscillationPhaseRad    : REAL;         (* Running phase angle of 250 Hz scanner oscillation [rad] *)
    
    (* ==================== IN-LINE PYROMETER REGULATOR OUTPUTS ==================== *)
    rPyrometerTempErrorDegC             : REAL;         (* Molten braze pool temperature error setpoint - actual [deg C] *)
    rPyrometerLaserPowerTrimKW          : REAL;         (* Active pyrometer feedback power trim command [kW] *)
    rPyrometerPID_P_Term                : REAL;         (* Proportional power correction component [kW] *)
    rPyrometerPID_I_Term                : REAL;         (* Integral power correction component [kW] *)
    rPyrometerPID_D_Term                : REAL;         (* Derivative power correction component [kW] *)
    
    (* ==================== ENCLOSURE CONTAINMENT & DUAL-CAPSTAN OUTPUTS ==================== *)
    bEnclosureNegativePressureOK        : BOOL;         (* Enclosure differential negative pressure within safety limits [BOOL] *)
    bEnclosureContainmentLossAlarm      : BOOL;         (* Enclosure pressure containment breach warning [BOOL] *)
    rDualCapstanFeedForwardSpeedTrimMPM : REAL;         (* Dynamic feed-forward wire speed rate trim [m/min] *)
END_VAR
VAR
    (* ==================== SYSTEM TIME & EXECUTION CADENCE VARIABLES ==================== *)
    dtScanPeriodSeconds                 : REAL := 0.001; (* Base PLC scan cycle time dt = 1.0 ms [s] *)
    nCycleLoopCounter                   : DINT := 0;    (* Master deterministic scan loop execution counter [-] *)
    tCurrentSystemTime                  : TIME := T#0S; (* Continuous system time accumulator [ms] *)
    
    (* ==================== 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE MATRICES ==================== *)
    (* State Vector x: [1:ContactAngle[deg], 2:PoolTemp[C], 3:LateralOffset[um], 4:StandOff[um],
                        5:ZincPlume[bar], 6:WireRelVel[mm/s], 7:CrownWidth[um], 8:ThermalLensShift[um]] *)
    A_mat                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix 8x8 *)
    B_mat                               : ARRAY[1..8, 1..4] OF REAL; (* Input coupling matrix 8x4 *)
    C_mat                               : ARRAY[1..4, 1..8] OF REAL; (* Output observation matrix 4x8 *)
    D_mat                               : ARRAY[1..4, 1..4] OF REAL; (* Feedthrough direct transmission matrix 4x4 *)
    L_obs                               : ARRAY[1..8, 1..4] OF REAL; (* Luenberger / Kalman observer gain matrix 8x4 *)
    x_state                             : ARRAY[1..8] OF REAL;       (* Current estimated cyber-physical state vector *)
    x_state_next                        : ARRAY[1..8] OF REAL;       (* Next step propagated state vector *)
    y_obs_actual                        : ARRAY[1..4] OF REAL;       (* Measured output vector from voted sensors *)
    y_obs_estimated                     : ARRAY[1..4] OF REAL;       (* Model-predicted output vector *)
    u_input                             : ARRAY[1..4] OF REAL;       (* Control input vector [u1:P_laser, u2:v_wire, u3:v_x, u4:v_z] *)
    bStateSpaceInitialized              : BOOL := FALSE;             (* State-space matrices initialized flag *)
    rStateInnovationResidual            : ARRAY[1..4] OF REAL;       (* Innovation vector (y - C*x - D*u) *)
    
    (* ==================== RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) VARIABLES ==================== *)
    (* Prediction Horizon N=8 steps (span 8.0 ms). State tracking Q, input effort R, input slew S, terminal P *)
    Q_diag                              : ARRAY[1..8] OF REAL;       (* Diagonal state error penalty weights *)
    R_diag                              : ARRAY[1..4] OF REAL;       (* Diagonal control effort penalty weights *)
    S_diag                              : ARRAY[1..4] OF REAL;       (* Diagonal control rate slew penalty weights *)
    P_terminal                          : ARRAY[1..8] OF REAL;       (* Terminal state error penalty weights *)
    x_target                            : ARRAY[1..8] OF REAL;       (* Dynamic reference target state vector *)
    
    (* MPC Horizon Unrolled State Predictor Vectors (Steps 0 to 8) *)
    mpc_X_step0                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=0 *)
    mpc_X_step1                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=1 *)
    mpc_X_step2                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=2 *)
    mpc_X_step3                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=3 *)
    mpc_X_step4                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=4 *)
    mpc_X_step5                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=5 *)
    mpc_X_step6                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=6 *)
    mpc_X_step7                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=7 *)
    mpc_X_step8                        : ARRAY[1..8] OF REAL;       (* Predicted state vector at horizon step k=8 *)
    
    (* MPC Horizon Unrolled Control Input Vectors (Steps 0 to 7) *)
    mpc_U_step0                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=0 *)
    mpc_GradU_step0                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=0 *)
    mpc_U_step1                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=1 *)
    mpc_GradU_step1                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=1 *)
    mpc_U_step2                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=2 *)
    mpc_GradU_step2                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=2 *)
    mpc_U_step3                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=3 *)
    mpc_GradU_step3                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=3 *)
    mpc_U_step4                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=4 *)
    mpc_GradU_step4                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=4 *)
    mpc_U_step5                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=5 *)
    mpc_GradU_step5                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=5 *)
    mpc_U_step6                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=6 *)
    mpc_GradU_step6                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=6 *)
    mpc_U_step7                        : ARRAY[1..4] OF REAL;       (* Optimized control input vector at step k=7 *)
    mpc_GradU_step7                    : ARRAY[1..4] OF REAL;       (* Objective gradient vector wrt u at step k=7 *)
    
    (* MPC Horizon Unrolled Adjoint Costate Vectors (Steps 0 to 8) *)
    mpc_Lambda_step0                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=0 *)
    mpc_Lambda_step1                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=1 *)
    mpc_Lambda_step2                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=2 *)
    mpc_Lambda_step3                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=3 *)
    mpc_Lambda_step4                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=4 *)
    mpc_Lambda_step5                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=5 *)
    mpc_Lambda_step6                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=6 *)
    mpc_Lambda_step7                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=7 *)
    mpc_Lambda_step8                     : ARRAY[1..8] OF REAL;       (* Adjoint costate vector at horizon step k=8 *)
    
    (* MPC Actuator Limits & Optimizer Hyperparameters *)
    rMPC_StepSizeAlpha                  : REAL := 0.045;             (* Projected gradient descent step size alpha *)
    rLaserPowerMinKW                    : REAL := 0.00;              (* Lower box constraint for laser power [kW] *)
    rLaserPowerMaxKW                    : REAL := 4.00;              (* Upper box constraint for laser power [kW] *)
    rWireFeedSpeedMinMPM                : REAL := 0.00;              (* Lower box constraint for wire feed speed [m/min] *)
    rWireFeedSpeedMaxMPM                : REAL := 6.50;              (* Upper box constraint for wire feed speed [m/min] *)
    rSeamCorrVelMaxMMPS                 : REAL := 120.0;             (* Maximum optical correction velocity limit [mm/s] *)
    rLaserPowerSlewLimitKW_s            : REAL := 80.0;              (* Maximum laser power slew rate [kW/s] *)
    rWireSpeedSlewLimitMPM_s            : REAL := 25.0;              (* Maximum wire speed slew rate [m/min/s] *)
    
    (* ==================== 2oo3 TMR SENSOR VOTING STRUCTURES & TIMERS ==================== *)
    (* --- Triad 1 Internal Voting Variables --- *)
    rTMR1_DiffAB                        : REAL := 0.0;     (* Pairwise absolute discrepancy |A - B| *)
    rTMR1_DiffBC                        : REAL := 0.0;     (* Pairwise absolute discrepancy |B - C| *)
    rTMR1_DiffCA                        : REAL := 0.0;     (* Pairwise absolute discrepancy |C - A| *)
    rTMR1_DiscrepancyThreshold          : REAL := 0.0;     (* Allowable discrepancy threshold window *)
    tTMR1_DiscrepancyTimer              : TIME := T#0S;    (* Active discrepancy dwell accumulation timer *)
    tTMR1_DiscrepancyMaxTolerance       : TIME := T#0S;    (* Maximum permissible discrepancy duration before fault *)
    bTMR1_ChannelAFault                 : BOOL := FALSE;   (* Channel A persistent discrepancy trip *)
    bTMR1_ChannelBFault                 : BOOL := FALSE;   (* Channel B persistent discrepancy trip *)
    bTMR1_ChannelCFault                 : BOOL := FALSE;   (* Channel C persistent discrepancy trip *)
    nTMR1_ActiveHealthyChannels         : DINT := 3;       (* Count of healthy operational channels [0..3] *)
    rTMR1_VotedValueFiltered            : REAL := 0.0;     (* Low-pass bumpless filtered voted value *)
    rTMR1_ChannelABiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch A *)
    rTMR1_ChannelBBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch B *)
    rTMR1_ChannelCBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch C *)
    (* --- Triad 2 Internal Voting Variables --- *)
    rTMR2_DiffAB                        : REAL := 0.0;     (* Pairwise absolute discrepancy |A - B| *)
    rTMR2_DiffBC                        : REAL := 0.0;     (* Pairwise absolute discrepancy |B - C| *)
    rTMR2_DiffCA                        : REAL := 0.0;     (* Pairwise absolute discrepancy |C - A| *)
    rTMR2_DiscrepancyThreshold          : REAL := 0.0;     (* Allowable discrepancy threshold window *)
    tTMR2_DiscrepancyTimer              : TIME := T#0S;    (* Active discrepancy dwell accumulation timer *)
    tTMR2_DiscrepancyMaxTolerance       : TIME := T#0S;    (* Maximum permissible discrepancy duration before fault *)
    bTMR2_ChannelAFault                 : BOOL := FALSE;   (* Channel A persistent discrepancy trip *)
    bTMR2_ChannelBFault                 : BOOL := FALSE;   (* Channel B persistent discrepancy trip *)
    bTMR2_ChannelCFault                 : BOOL := FALSE;   (* Channel C persistent discrepancy trip *)
    nTMR2_ActiveHealthyChannels         : DINT := 3;       (* Count of healthy operational channels [0..3] *)
    rTMR2_VotedValueFiltered            : REAL := 0.0;     (* Low-pass bumpless filtered voted value *)
    rTMR2_ChannelABiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch A *)
    rTMR2_ChannelBBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch B *)
    rTMR2_ChannelCBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch C *)
    (* --- Triad 3 Internal Voting Variables --- *)
    rTMR3_DiffAB                        : REAL := 0.0;     (* Pairwise absolute discrepancy |A - B| *)
    rTMR3_DiffBC                        : REAL := 0.0;     (* Pairwise absolute discrepancy |B - C| *)
    rTMR3_DiffCA                        : REAL := 0.0;     (* Pairwise absolute discrepancy |C - A| *)
    rTMR3_DiscrepancyThreshold          : REAL := 0.0;     (* Allowable discrepancy threshold window *)
    tTMR3_DiscrepancyTimer              : TIME := T#0S;    (* Active discrepancy dwell accumulation timer *)
    tTMR3_DiscrepancyMaxTolerance       : TIME := T#0S;    (* Maximum permissible discrepancy duration before fault *)
    bTMR3_ChannelAFault                 : BOOL := FALSE;   (* Channel A persistent discrepancy trip *)
    bTMR3_ChannelBFault                 : BOOL := FALSE;   (* Channel B persistent discrepancy trip *)
    bTMR3_ChannelCFault                 : BOOL := FALSE;   (* Channel C persistent discrepancy trip *)
    nTMR3_ActiveHealthyChannels         : DINT := 3;       (* Count of healthy operational channels [0..3] *)
    rTMR3_VotedValueFiltered            : REAL := 0.0;     (* Low-pass bumpless filtered voted value *)
    rTMR3_ChannelABiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch A *)
    rTMR3_ChannelBBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch B *)
    rTMR3_ChannelCBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch C *)
    (* --- Triad 4 Internal Voting Variables --- *)
    rTMR4_DiffAB                        : REAL := 0.0;     (* Pairwise absolute discrepancy |A - B| *)
    rTMR4_DiffBC                        : REAL := 0.0;     (* Pairwise absolute discrepancy |B - C| *)
    rTMR4_DiffCA                        : REAL := 0.0;     (* Pairwise absolute discrepancy |C - A| *)
    rTMR4_DiscrepancyThreshold          : REAL := 0.0;     (* Allowable discrepancy threshold window *)
    tTMR4_DiscrepancyTimer              : TIME := T#0S;    (* Active discrepancy dwell accumulation timer *)
    tTMR4_DiscrepancyMaxTolerance       : TIME := T#0S;    (* Maximum permissible discrepancy duration before fault *)
    bTMR4_ChannelAFault                 : BOOL := FALSE;   (* Channel A persistent discrepancy trip *)
    bTMR4_ChannelBFault                 : BOOL := FALSE;   (* Channel B persistent discrepancy trip *)
    bTMR4_ChannelCFault                 : BOOL := FALSE;   (* Channel C persistent discrepancy trip *)
    nTMR4_ActiveHealthyChannels         : DINT := 3;       (* Count of healthy operational channels [0..3] *)
    rTMR4_VotedValueFiltered            : REAL := 0.0;     (* Low-pass bumpless filtered voted value *)
    rTMR4_ChannelABiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch A *)
    rTMR4_ChannelBBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch B *)
    rTMR4_ChannelCBiasDrift             : REAL := 0.0;     (* Accumulated bias drift tracking Ch C *)
    
    (* ==================== DYNAMIC BRAZING CYBER-PHYSICAL INTERNALS ==================== *)
    rNominalWireToTravelRatio           : REAL := 1.050;   (* Base electronic gear ratio v_w / v_tcp [-] *)
    rDynamicWireToTravelRatio           : REAL := 1.050;   (* Gap-modulated instantaneous ratio [-] *)
    rFillerWireCrossSectionAreaMM2      : REAL := 0.7854;  (* Cross section area of 1.0 mm CuSi3 wire [mm^2] *)
    rCalculatedJointGrooveAreaMM2       : REAL := 0.8500;  (* Real-time optical calculated groove area [mm^2] *)
    rWireFeedPushPullSlipActual         : REAL := 0.0;     (* Measured differential push-pull slip [m/min] *)
    tWireSlipTimer                      : TIME := T#0S;    (* Wire slip persistence timer [ms] *)
    rZincVaporPressureP0                : REAL := 118000.0;(* Clausius-Clapeyron pre-exponential factor P0 [bar] *)
    rZincDeltaH_Vap                     : REAL := 115300.0;(* Enthalpy of vaporization of zinc [J/mol] *)
    rUniversalGasConstantR              : REAL := 8.31446; (* Universal molar gas constant [J/(mol*K)] *)
    rZincPlumeSaturationTempDegC        : REAL := 906.0;   (* Boiling point of zinc at 1.0 atm [deg C] *)
    rCuSi3LiquidusTempDegC              : REAL := 1025.0;  (* Liquidus temperature of CuSi3 alloy [deg C] *)
    rSteelMeltingTempDegC               : REAL := 1538.0;  (* Melting point of galvanized steel base [deg C] *)
    rCuSi3SurfaceTensionGammaLV         : REAL := 1.120;   (* Molten CuSi3 liquid-vapor surface tension [N/m] *)
    rCuSi3DynamicViscosityMu            : REAL := 0.0035;  (* Molten CuSi3 dynamic viscosity [Pa*s] *)
    rEquilibriumContactAngleTheta0      : REAL := 28.5;    (* Static equilibrium wetting contact angle [deg] *)
    rWireSnipDwellTimer                 : TIME := T#0S;    (* Pneumatic wire cutter shear stroke timer [ms] *)
    rWireRetractDwellTimer              : TIME := T#0S;    (* Wire reverse retract stroke timer [ms] *)
    bWireRetractCompleted               : BOOL := FALSE;   (* Reverse retract sequence complete flag *)
    bWireSnipCompleted                  : BOOL := FALSE;   (* Mechanical shear cut sequence complete flag *)
    
    (* ==================== PACKML FINITE STATE MACHINE INTERNALS ==================== *)
    nPackMLStatePrevious                : DINT := 2;       (* Previous cycle PackML state index *)
    bPackMLStateFirstScan               : BOOL := TRUE;    (* One-shot edge detection on state transition *)
    tPackMLStateTimer                   : TIME := T#0S;    (* Master state dwell timer *)
    nExecuteSubPhase                    : DINT := 0;       (* Sub-phase execution sequence step [0..7] *)
    tSubPhaseTimer                      : TIME := T#0S;    (* Sub-phase dwell timer *)
    rSeamLengthTraversedMM              : REAL := 0.0;     (* Cumulative roof seam length traversed [mm] *)
    rProgrammedSeamLengthMM             : REAL := 1850.0;  (* Total nominal BIW roof seam ditch length [mm] *)
    
    (* ==================== ANSI/ISA-18.2 ALARM ENGINE VARIABLES (28 ALARMS) ==================== *)
    (* Alarm 01 Configuration & State *)
    bAlarm01_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm01_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm01_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm01_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm01_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm01_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 02 Configuration & State *)
    bAlarm02_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm02_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm02_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm02_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm02_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm02_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 03 Configuration & State *)
    bAlarm03_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm03_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm03_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm03_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm03_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm03_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 04 Configuration & State *)
    bAlarm04_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm04_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm04_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm04_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm04_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm04_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 05 Configuration & State *)
    bAlarm05_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm05_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm05_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm05_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm05_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm05_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 06 Configuration & State *)
    bAlarm06_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm06_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm06_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm06_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm06_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm06_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 07 Configuration & State *)
    bAlarm07_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm07_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm07_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm07_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm07_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm07_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 08 Configuration & State *)
    bAlarm08_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm08_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm08_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm08_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm08_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm08_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 09 Configuration & State *)
    bAlarm09_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm09_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm09_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm09_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm09_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm09_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 10 Configuration & State *)
    bAlarm10_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm10_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm10_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm10_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm10_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm10_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 11 Configuration & State *)
    bAlarm11_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm11_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm11_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm11_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm11_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm11_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 12 Configuration & State *)
    bAlarm12_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm12_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm12_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm12_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm12_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm12_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 13 Configuration & State *)
    bAlarm13_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm13_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm13_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm13_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm13_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm13_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 14 Configuration & State *)
    bAlarm14_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm14_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm14_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm14_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm14_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm14_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 15 Configuration & State *)
    bAlarm15_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm15_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm15_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm15_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm15_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm15_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 16 Configuration & State *)
    bAlarm16_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm16_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm16_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm16_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm16_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm16_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 17 Configuration & State *)
    bAlarm17_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm17_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm17_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm17_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm17_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm17_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 18 Configuration & State *)
    bAlarm18_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm18_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm18_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm18_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm18_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm18_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 19 Configuration & State *)
    bAlarm19_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm19_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm19_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm19_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm19_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm19_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 20 Configuration & State *)
    bAlarm20_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm20_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm20_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm20_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm20_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm20_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 21 Configuration & State *)
    bAlarm21_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm21_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm21_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm21_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm21_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm21_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 22 Configuration & State *)
    bAlarm22_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm22_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm22_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm22_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm22_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm22_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 23 Configuration & State *)
    bAlarm23_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm23_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm23_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm23_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm23_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm23_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 24 Configuration & State *)
    bAlarm24_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm24_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm24_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm24_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm24_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm24_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 25 Configuration & State *)
    bAlarm25_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm25_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm25_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm25_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm25_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm25_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 26 Configuration & State *)
    bAlarm26_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm26_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm26_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm26_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm26_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm26_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 27 Configuration & State *)
    bAlarm27_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm27_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm27_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm27_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm27_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm27_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    (* Alarm 28 Configuration & State *)
    bAlarm28_ConditionActive          : BOOL := FALSE;   (* Raw trigger condition *)
    bAlarm28_Latched                  : BOOL := FALSE;   (* Latched alarm state requiring reset *)
    bAlarm28_Acknowledged             : BOOL := FALSE;   (* Operator acknowledged flag *)
    tAlarm28_DebounceTimer            : TIME := T#0S;    (* On-delay debounce timer *)
    tAlarm28_DebouncePreset           : TIME := T#50MS;  (* Debounce qualification preset *)
    nAlarm28_PriorityLevel            : DINT := 2;       (* 1:Diagnostic, 2:Low, 3:Medium, 4:High, 5:Trip *)
    
    (* ==================== ISO 13849-1 CAT 4 / PL e SAFETY INTERNALS ==================== *)
    tSafetyGate1_DiscrepancyTimer       : TIME := T#0S;    (* Dual-channel discrepancy dwell timer gate 1 *)
    tSafetyGate2_DiscrepancyTimer       : TIME := T#0S;    (* Dual-channel discrepancy dwell timer gate 2 *)
    tSafetyEStop_DiscrepancyTimer       : TIME := T#0S;    (* Dual-channel discrepancy dwell timer E-stop *)
    tLaserShutter_DiscrepancyTimer      : TIME := T#0S;    (* Dual-channel discrepancy dwell timer shutter *)
    tExhaustFlow_DiscrepancyTimer       : TIME := T#0S;    (* Dual-channel discrepancy dwell timer exhaust *)
    tGasPressure_DiscrepancyTimer       : TIME := T#0S;    (* Dual-channel discrepancy dwell timer gas *)
    tSafetyDiscrepancyMaxLimit          : TIME := T#40MS;  (* Category 4 maximum allowable discrepancy time *)
    bSafetyCircuitLatchedTrip           : BOOL := FALSE;   (* Hardware safety master latch requiring manual reset *)
    bSafetyManualResetPermissive        : BOOL := FALSE;   (* Blue pushbutton rising edge reset permissive *)
    bSafetyResetPushbuttonPrev          : BOOL := FALSE;   (* Edge evaluation of reset pushbutton *)
    
    (* ==================== ROLLING 50-ROOF STATISTICAL PROCESS CONTROL (SPC) BUFFERS ==================== *)
    (* Circular buffers holding last 50 completed BIW roof assemblies *)
    aSPC_ContactAngleBuffer             : ARRAY[1..50] OF REAL;  (* Buffer: Wetting Contact Angle [deg] *)
    aSPC_JointGapBuffer                 : ARRAY[1..50] OF REAL;  (* Buffer: Joint Gap Width [mm] *)
    aSPC_ZincPlumePressureBuffer        : ARRAY[1..50] OF REAL;  (* Buffer: Zinc Plume Vapor Pressure [bar] *)
    aSPC_LinearHeatInputBuffer          : ARRAY[1..50] OF REAL;  (* Buffer: Linear Heat Input [J/mm] *)
    nSPC_BufferWriteIndex               : DINT := 1;             (* Circular buffer head pointer [1..50] *)
    nSPC_SamplePopulationCount          : DINT := 0;             (* Accumulated roof count up to 50 *)
    bSPC_BufferFullFlag                 : BOOL := FALSE;         (* Buffer full flag (reached 50 roofs) *)
    
    (* Internal temporary calculation registers for mathematical operations *)
    rTempSum                            : REAL := 0.0;     (* Inner product accumulator *)
    rTempDiff                           : REAL := 0.0;     (* Vector difference accumulator *)
    rMPC_TotalPredictedCost             : REAL := 0.0;     (* MPC total quadratic cost accumulator *)
    rTempMath1                          : REAL := 0.0;     (* Scratchpad register 1 *)
    rTempMath2                          : REAL := 0.0;     (* Scratchpad register 2 *)
    rTempMath3                          : REAL := 0.0;     (* Scratchpad register 3 *)
    rTempMath4                          : REAL := 0.0;     (* Scratchpad register 4 *)
    rTempMath5                          : REAL := 0.0;     (* Scratchpad register 5 *)
    rTempMath6                          : REAL := 0.0;     (* Scratchpad register 6 *)
    rTempSqrtRoot                       : REAL := 0.0;     (* Newton-Raphson square root accumulator *)
    rTempSqrtPrev                       : REAL := 0.0;     (* Newton-Raphson previous iteration *)
    iIterCount                          : DINT := 0;       (* Generic loop index *)
    jIterCount                          : DINT := 0;       (* Secondary loop index *)
    kIterCount                          : DINT := 0;       (* Tertiary loop index *)
    (* ==================== GALVO SCANNER & PYROMETER INTERNAL REGISTERS ==================== *)
    rGalvoPhaseAccumulatorRad           : REAL := 0.0;     (* Continuous 250 Hz phase angle accumulator [rad] *)
    rGalvoAngularFrequencyOmega         : REAL := 1570.7963;(* Angular frequency omega = 2*pi*250 = 1570.7963 rad/s *)
    rGalvoSinPhase                      : REAL := 0.0;     (* Instantaneous sin(phi) *)
    rGalvoCosPhase                      : REAL := 0.0;     (* Instantaneous cos(phi) *)
    rGalvoSin2Phase                     : REAL := 0.0;     (* Instantaneous sin(2*phi) for figure-8 *)
    rPyrometerIntegralState             : REAL := 0.0;     (* Discrete PID integral state accumulator *)
    rPyrometerPrevTempErrorDegC         : REAL := 0.0;     (* Previous scan temperature error for derivative *)
    rPyrometerFilteredDerivative        : REAL := 0.0;     (* First-order low-pass filtered derivative state *)
    rDualCapstanFeedForwardState        : REAL := 0.0;     (* Lead-lag feed-forward internal state *)
    rDualCapstanPrevTCP_Velocity        : REAL := 0.0;     (* Previous scan robot TCP velocity for dv/dt *)
    rEnclosurePressureFilteredPa        : REAL := -45.0;   (* First-order filtered enclosure differential pressure *)
    tEnclosurePressureDiscrepancyTimer  : TIME := T#0S;    (* Pressure loss qualification timer *)
END_VAR

(* ======================================================================================================================== *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ======================================================================================================================== *)
(*
   Triple Modular Redundancy (2oo3) Voting Architecture across 4 critical cyber-physical sensor triads:
   - Triad 1: Multi-Wavelength Laser Total Optical Power [kW] (Coaxial photodiode, calorimeter, diode current)
   - Triad 2: High-Speed Optical Seam Tracking Joint Gap Width [mm] (CMOS triangulation, stereo line, reflectance)
   - Triad 3: Dynamic Cold-Wire Feeder Feed Speed [m/min] (Master push resolver, slave pull encoder, tactile wheel)
   - Triad 4: Shielding Gas (Argon) Delivery Mass Flow Rate [l/min] (Thermal flow A, orifice flow B, vortex flow C)
   Voting Strategy: Median selection with bumpless first-order low-pass filtering and automatic degradation
   from 3-channel normal mode to 2-channel 2oo2 degraded mode, with persistent discrepancy timers and fail-safe trip.
   Online Sensor Health Analytics:
     - Real-time pairwise residual tracking |A - B|, |B - C|, |C - A|
     - Asymmetrical sensor bias drift accumulation over operational cycles
     - Symmetrical deadband validation and bumpless low-pass transition filters
*)

(* ======================================================================================================================== *)
(* --- 2oo3 TMR TRIAD 1: MULTI-WAVELENGTH LASER TOTAL OPTICAL POWER [kW] --- *)
(* ======================================================================================================================== *)
rTMR1_DiscrepancyThreshold := 0.35; (* Maximum allowable pairwise discrepancy threshold [kW] *)
tTMR1_DiscrepancyMaxTolerance := T#60MS; (* Permissible persistent discrepancy duration before channel isolation *)

(* Step 1.1.1: Compute pairwise residuals between raw channels *)
IF (rLaserPowerRaw_ChannelA >= rLaserPowerRaw_ChannelB) THEN
    rTMR1_DiffAB := rLaserPowerRaw_ChannelA - rLaserPowerRaw_ChannelB;
ELSE
    rTMR1_DiffAB := rLaserPowerRaw_ChannelB - rLaserPowerRaw_ChannelA;
END_IF;

IF (rLaserPowerRaw_ChannelB >= rLaserPowerRaw_ChannelC) THEN
    rTMR1_DiffBC := rLaserPowerRaw_ChannelB - rLaserPowerRaw_ChannelC;
ELSE
    rTMR1_DiffBC := rLaserPowerRaw_ChannelC - rLaserPowerRaw_ChannelB;
END_IF;

IF (rLaserPowerRaw_ChannelC >= rLaserPowerRaw_ChannelA) THEN
    rTMR1_DiffCA := rLaserPowerRaw_ChannelC - rLaserPowerRaw_ChannelA;
ELSE
    rTMR1_DiffCA := rLaserPowerRaw_ChannelA - rLaserPowerRaw_ChannelC;
END_IF;

(* Step 1.1.2: Discrepancy dwell accumulation and persistent fault isolation *)
IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) OR (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) OR (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
    tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF (tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance) THEN
        (* Identify the dissenting channel via residual cross-correlation *)
        IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
            bTMR1_ChannelAFault := TRUE; (* Channel A deviates from both B and C *)
        END_IF;
        IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) THEN
            bTMR1_ChannelBFault := TRUE; (* Channel B deviates from both A and C *)
        END_IF;
        IF (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
            bTMR1_ChannelCFault := TRUE; (* Channel C deviates from both A and B *)
        END_IF;
    END_IF;
ELSE
    (* Healthy agreement: decay discrepancy timer gradually *)
    IF (tTMR1_DiscrepancyTimer > T#2MS) THEN
        tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer - T#2MS;
    ELSE
        tTMR1_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Step 1.1.3: Hardware self-test diagnostics override *)
IF NOT bLaserPowerChA_HealthOK THEN
    bTMR1_ChannelAFault := TRUE;
END_IF;
IF NOT bLaserPowerChB_HealthOK THEN
    bTMR1_ChannelBFault := TRUE;
END_IF;
IF NOT bLaserPowerChC_HealthOK THEN
    bTMR1_ChannelCFault := TRUE;
END_IF;

(* Step 1.1.4: Active healthy channel enumeration *)
nTMR1_ActiveHealthyChannels := 3;
IF bTMR1_ChannelAFault THEN
    nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels - 1;
END_IF;
IF bTMR1_ChannelBFault THEN
    nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels - 1;
END_IF;
IF bTMR1_ChannelCFault THEN
    nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels - 1;
END_IF;

(* Step 1.1.5: 2oo3 Median voting and bumpless graceful degradation *)
IF (nTMR1_ActiveHealthyChannels = 3) THEN
    bTMR_Triad1_DegradedMode := FALSE;
    (* All 3 channels healthy: exact median selection *)
    IF ((rLaserPowerRaw_ChannelA >= rLaserPowerRaw_ChannelB) AND (rLaserPowerRaw_ChannelA <= rLaserPowerRaw_ChannelC)) OR ((rLaserPowerRaw_ChannelA >= rLaserPowerRaw_ChannelC) AND (rLaserPowerRaw_ChannelA <= rLaserPowerRaw_ChannelB)) THEN
        rTempMath1 := rLaserPowerRaw_ChannelA;
    ELSIF ((rLaserPowerRaw_ChannelB >= rLaserPowerRaw_ChannelA) AND (rLaserPowerRaw_ChannelB <= rLaserPowerRaw_ChannelC)) OR ((rLaserPowerRaw_ChannelB >= rLaserPowerRaw_ChannelC) AND (rLaserPowerRaw_ChannelB <= rLaserPowerRaw_ChannelA)) THEN
        rTempMath1 := rLaserPowerRaw_ChannelB;
    ELSE
        rTempMath1 := rLaserPowerRaw_ChannelC;
    END_IF;
ELSIF (nTMR1_ActiveHealthyChannels = 2) THEN
    bTMR_Triad1_DegradedMode := TRUE; (* Degraded 2oo2 operating mode *)
    IF NOT bTMR1_ChannelAFault AND NOT bTMR1_ChannelBFault THEN
        rTempMath1 := 0.5 * (rLaserPowerRaw_ChannelA + rLaserPowerRaw_ChannelB);
    ELSIF NOT bTMR1_ChannelBFault AND NOT bTMR1_ChannelCFault THEN
        rTempMath1 := 0.5 * (rLaserPowerRaw_ChannelB + rLaserPowerRaw_ChannelC);
    ELSIF NOT bTMR1_ChannelAFault AND NOT bTMR1_ChannelCFault THEN
        rTempMath1 := 0.5 * (rLaserPowerRaw_ChannelA + rLaserPowerRaw_ChannelC);
    ELSE
        rTempMath1 := 0.0;
    END_IF;
ELSIF (nTMR1_ActiveHealthyChannels = 1) THEN
    bTMR_Triad1_DegradedMode := TRUE;
    (* Single remaining channel: critical degraded mode *)
    IF NOT bTMR1_ChannelAFault THEN
        rTempMath1 := rLaserPowerRaw_ChannelA;
    ELSIF NOT bTMR1_ChannelBFault THEN
        rTempMath1 := rLaserPowerRaw_ChannelB;
    ELSIF NOT bTMR1_ChannelCFault THEN
        rTempMath1 := rLaserPowerRaw_ChannelC;
    ELSE
        rTempMath1 := 0.0;
    END_IF;
ELSE
    (* Zero healthy channels: fail-safe clamp and emergency trip *)
    bTMR_Triad1_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
    rTempMath1 := 0.0;
END_IF;

(* Step 1.1.6: First-order bumpless low-pass output filter *)
IF (rTMR1_VotedValueFiltered = 0.0) AND (nTMR1_ActiveHealthyChannels > 0) THEN
    rTMR1_VotedValueFiltered := rTempMath1; (* Initialize on startup *)
ELSE
    rTMR1_VotedValueFiltered := (0.18 * rTempMath1) + ((1.0 - 0.18) * rTMR1_VotedValueFiltered);
END_IF;
rVotedLaserPowerKW := rTMR1_VotedValueFiltered;

(* Step 1.1.7: Asymmetrical sensor bias drift integration *)
IF NOT bTMR1_ChannelAFault THEN
    rTMR1_ChannelABiasDrift := 0.9995 * rTMR1_ChannelABiasDrift + 0.0005 * (rLaserPowerRaw_ChannelA - rVotedLaserPowerKW);
    IF (rTMR1_ChannelABiasDrift > 0.45) OR (rTMR1_ChannelABiasDrift < -0.45) THEN
        bTMR1_ChannelAFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR1_ChannelBFault THEN
    rTMR1_ChannelBBiasDrift := 0.9995 * rTMR1_ChannelBBiasDrift + 0.0005 * (rLaserPowerRaw_ChannelB - rVotedLaserPowerKW);
    IF (rTMR1_ChannelBBiasDrift > 0.45) OR (rTMR1_ChannelBBiasDrift < -0.45) THEN
        bTMR1_ChannelBFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR1_ChannelCFault THEN
    rTMR1_ChannelCBiasDrift := 0.9995 * rTMR1_ChannelCBiasDrift + 0.0005 * (rLaserPowerRaw_ChannelC - rVotedLaserPowerKW);
    IF (rTMR1_ChannelCBiasDrift > 0.45) OR (rTMR1_ChannelCBiasDrift < -0.45) THEN
        bTMR1_ChannelCFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* --- 2oo3 TMR TRIAD 2: HIGH-SPEED OPTICAL SEAM TRACKING JOINT GAP WIDTH [mm] --- *)
(* ======================================================================================================================== *)
rTMR2_DiscrepancyThreshold := 0.08; (* Maximum allowable pairwise discrepancy threshold [mm] *)
tTMR2_DiscrepancyMaxTolerance := T#45MS; (* Permissible persistent discrepancy duration before channel isolation *)

(* Step 1.2.1: Compute pairwise residuals between raw channels *)
IF (rSeamGapRaw_ChannelA >= rSeamGapRaw_ChannelB) THEN
    rTMR2_DiffAB := rSeamGapRaw_ChannelA - rSeamGapRaw_ChannelB;
ELSE
    rTMR2_DiffAB := rSeamGapRaw_ChannelB - rSeamGapRaw_ChannelA;
END_IF;

IF (rSeamGapRaw_ChannelB >= rSeamGapRaw_ChannelC) THEN
    rTMR2_DiffBC := rSeamGapRaw_ChannelB - rSeamGapRaw_ChannelC;
ELSE
    rTMR2_DiffBC := rSeamGapRaw_ChannelC - rSeamGapRaw_ChannelB;
END_IF;

IF (rSeamGapRaw_ChannelC >= rSeamGapRaw_ChannelA) THEN
    rTMR2_DiffCA := rSeamGapRaw_ChannelC - rSeamGapRaw_ChannelA;
ELSE
    rTMR2_DiffCA := rSeamGapRaw_ChannelA - rSeamGapRaw_ChannelC;
END_IF;

(* Step 1.2.2: Discrepancy dwell accumulation and persistent fault isolation *)
IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) OR (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) OR (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
    tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF (tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance) THEN
        (* Identify the dissenting channel via residual cross-correlation *)
        IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
            bTMR2_ChannelAFault := TRUE; (* Channel A deviates from both B and C *)
        END_IF;
        IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) THEN
            bTMR2_ChannelBFault := TRUE; (* Channel B deviates from both A and C *)
        END_IF;
        IF (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
            bTMR2_ChannelCFault := TRUE; (* Channel C deviates from both A and B *)
        END_IF;
    END_IF;
ELSE
    (* Healthy agreement: decay discrepancy timer gradually *)
    IF (tTMR2_DiscrepancyTimer > T#2MS) THEN
        tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer - T#2MS;
    ELSE
        tTMR2_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Step 1.2.3: Hardware self-test diagnostics override *)
IF NOT bSeamGapChA_HealthOK THEN
    bTMR2_ChannelAFault := TRUE;
END_IF;
IF NOT bSeamGapChB_HealthOK THEN
    bTMR2_ChannelBFault := TRUE;
END_IF;
IF NOT bSeamGapChC_HealthOK THEN
    bTMR2_ChannelCFault := TRUE;
END_IF;

(* Step 1.2.4: Active healthy channel enumeration *)
nTMR2_ActiveHealthyChannels := 3;
IF bTMR2_ChannelAFault THEN
    nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels - 1;
END_IF;
IF bTMR2_ChannelBFault THEN
    nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels - 1;
END_IF;
IF bTMR2_ChannelCFault THEN
    nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels - 1;
END_IF;

(* Step 1.2.5: 2oo3 Median voting and bumpless graceful degradation *)
IF (nTMR2_ActiveHealthyChannels = 3) THEN
    bTMR_Triad2_DegradedMode := FALSE;
    (* All 3 channels healthy: exact median selection *)
    IF ((rSeamGapRaw_ChannelA >= rSeamGapRaw_ChannelB) AND (rSeamGapRaw_ChannelA <= rSeamGapRaw_ChannelC)) OR ((rSeamGapRaw_ChannelA >= rSeamGapRaw_ChannelC) AND (rSeamGapRaw_ChannelA <= rSeamGapRaw_ChannelB)) THEN
        rTempMath1 := rSeamGapRaw_ChannelA;
    ELSIF ((rSeamGapRaw_ChannelB >= rSeamGapRaw_ChannelA) AND (rSeamGapRaw_ChannelB <= rSeamGapRaw_ChannelC)) OR ((rSeamGapRaw_ChannelB >= rSeamGapRaw_ChannelC) AND (rSeamGapRaw_ChannelB <= rSeamGapRaw_ChannelA)) THEN
        rTempMath1 := rSeamGapRaw_ChannelB;
    ELSE
        rTempMath1 := rSeamGapRaw_ChannelC;
    END_IF;
ELSIF (nTMR2_ActiveHealthyChannels = 2) THEN
    bTMR_Triad2_DegradedMode := TRUE; (* Degraded 2oo2 operating mode *)
    IF NOT bTMR2_ChannelAFault AND NOT bTMR2_ChannelBFault THEN
        rTempMath1 := 0.5 * (rSeamGapRaw_ChannelA + rSeamGapRaw_ChannelB);
    ELSIF NOT bTMR2_ChannelBFault AND NOT bTMR2_ChannelCFault THEN
        rTempMath1 := 0.5 * (rSeamGapRaw_ChannelB + rSeamGapRaw_ChannelC);
    ELSIF NOT bTMR2_ChannelAFault AND NOT bTMR2_ChannelCFault THEN
        rTempMath1 := 0.5 * (rSeamGapRaw_ChannelA + rSeamGapRaw_ChannelC);
    ELSE
        rTempMath1 := 0.15;
    END_IF;
ELSIF (nTMR2_ActiveHealthyChannels = 1) THEN
    bTMR_Triad2_DegradedMode := TRUE;
    (* Single remaining channel: critical degraded mode *)
    IF NOT bTMR2_ChannelAFault THEN
        rTempMath1 := rSeamGapRaw_ChannelA;
    ELSIF NOT bTMR2_ChannelBFault THEN
        rTempMath1 := rSeamGapRaw_ChannelB;
    ELSIF NOT bTMR2_ChannelCFault THEN
        rTempMath1 := rSeamGapRaw_ChannelC;
    ELSE
        rTempMath1 := 0.15;
    END_IF;
ELSE
    (* Zero healthy channels: fail-safe clamp and emergency trip *)
    bTMR_Triad2_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
    rTempMath1 := 0.15;
END_IF;

(* Step 1.2.6: First-order bumpless low-pass output filter *)
IF (rTMR2_VotedValueFiltered = 0.0) AND (nTMR2_ActiveHealthyChannels > 0) THEN
    rTMR2_VotedValueFiltered := rTempMath1; (* Initialize on startup *)
ELSE
    rTMR2_VotedValueFiltered := (0.22 * rTempMath1) + ((1.0 - 0.22) * rTMR2_VotedValueFiltered);
END_IF;
rVotedSeamGapMM := rTMR2_VotedValueFiltered;

(* Step 1.2.7: Asymmetrical sensor bias drift integration *)
IF NOT bTMR2_ChannelAFault THEN
    rTMR2_ChannelABiasDrift := 0.9995 * rTMR2_ChannelABiasDrift + 0.0005 * (rSeamGapRaw_ChannelA - rVotedSeamGapMM);
    IF (rTMR2_ChannelABiasDrift > 0.10) OR (rTMR2_ChannelABiasDrift < -0.10) THEN
        bTMR2_ChannelAFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR2_ChannelBFault THEN
    rTMR2_ChannelBBiasDrift := 0.9995 * rTMR2_ChannelBBiasDrift + 0.0005 * (rSeamGapRaw_ChannelB - rVotedSeamGapMM);
    IF (rTMR2_ChannelBBiasDrift > 0.10) OR (rTMR2_ChannelBBiasDrift < -0.10) THEN
        bTMR2_ChannelBFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR2_ChannelCFault THEN
    rTMR2_ChannelCBiasDrift := 0.9995 * rTMR2_ChannelCBiasDrift + 0.0005 * (rSeamGapRaw_ChannelC - rVotedSeamGapMM);
    IF (rTMR2_ChannelCBiasDrift > 0.10) OR (rTMR2_ChannelCBiasDrift < -0.10) THEN
        bTMR2_ChannelCFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* --- 2oo3 TMR TRIAD 3: DYNAMIC COLD-WIRE FEEDER FEED SPEED [m/min] --- *)
(* ======================================================================================================================== *)
rTMR3_DiscrepancyThreshold := 0.40; (* Maximum allowable pairwise discrepancy threshold [m/min] *)
tTMR3_DiscrepancyMaxTolerance := T#50MS; (* Permissible persistent discrepancy duration before channel isolation *)

(* Step 1.3.1: Compute pairwise residuals between raw channels *)
IF (rWireFeedSpeedRaw_ChannelA >= rWireFeedSpeedRaw_ChannelB) THEN
    rTMR3_DiffAB := rWireFeedSpeedRaw_ChannelA - rWireFeedSpeedRaw_ChannelB;
ELSE
    rTMR3_DiffAB := rWireFeedSpeedRaw_ChannelB - rWireFeedSpeedRaw_ChannelA;
END_IF;

IF (rWireFeedSpeedRaw_ChannelB >= rWireFeedSpeedRaw_ChannelC) THEN
    rTMR3_DiffBC := rWireFeedSpeedRaw_ChannelB - rWireFeedSpeedRaw_ChannelC;
ELSE
    rTMR3_DiffBC := rWireFeedSpeedRaw_ChannelC - rWireFeedSpeedRaw_ChannelB;
END_IF;

IF (rWireFeedSpeedRaw_ChannelC >= rWireFeedSpeedRaw_ChannelA) THEN
    rTMR3_DiffCA := rWireFeedSpeedRaw_ChannelC - rWireFeedSpeedRaw_ChannelA;
ELSE
    rTMR3_DiffCA := rWireFeedSpeedRaw_ChannelA - rWireFeedSpeedRaw_ChannelC;
END_IF;

(* Step 1.3.2: Discrepancy dwell accumulation and persistent fault isolation *)
IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) OR (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) OR (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
    tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF (tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance) THEN
        (* Identify the dissenting channel via residual cross-correlation *)
        IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
            bTMR3_ChannelAFault := TRUE; (* Channel A deviates from both B and C *)
        END_IF;
        IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) THEN
            bTMR3_ChannelBFault := TRUE; (* Channel B deviates from both A and C *)
        END_IF;
        IF (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
            bTMR3_ChannelCFault := TRUE; (* Channel C deviates from both A and B *)
        END_IF;
    END_IF;
ELSE
    (* Healthy agreement: decay discrepancy timer gradually *)
    IF (tTMR3_DiscrepancyTimer > T#2MS) THEN
        tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer - T#2MS;
    ELSE
        tTMR3_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Step 1.3.3: Hardware self-test diagnostics override *)
IF NOT bWireFeedChA_HealthOK THEN
    bTMR3_ChannelAFault := TRUE;
END_IF;
IF NOT bWireFeedChB_HealthOK THEN
    bTMR3_ChannelBFault := TRUE;
END_IF;
IF NOT bWireFeedChC_HealthOK THEN
    bTMR3_ChannelCFault := TRUE;
END_IF;

(* Step 1.3.4: Active healthy channel enumeration *)
nTMR3_ActiveHealthyChannels := 3;
IF bTMR3_ChannelAFault THEN
    nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels - 1;
END_IF;
IF bTMR3_ChannelBFault THEN
    nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels - 1;
END_IF;
IF bTMR3_ChannelCFault THEN
    nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels - 1;
END_IF;

(* Step 1.3.5: 2oo3 Median voting and bumpless graceful degradation *)
IF (nTMR3_ActiveHealthyChannels = 3) THEN
    bTMR_Triad3_DegradedMode := FALSE;
    (* All 3 channels healthy: exact median selection *)
    IF ((rWireFeedSpeedRaw_ChannelA >= rWireFeedSpeedRaw_ChannelB) AND (rWireFeedSpeedRaw_ChannelA <= rWireFeedSpeedRaw_ChannelC)) OR ((rWireFeedSpeedRaw_ChannelA >= rWireFeedSpeedRaw_ChannelC) AND (rWireFeedSpeedRaw_ChannelA <= rWireFeedSpeedRaw_ChannelB)) THEN
        rTempMath1 := rWireFeedSpeedRaw_ChannelA;
    ELSIF ((rWireFeedSpeedRaw_ChannelB >= rWireFeedSpeedRaw_ChannelA) AND (rWireFeedSpeedRaw_ChannelB <= rWireFeedSpeedRaw_ChannelC)) OR ((rWireFeedSpeedRaw_ChannelB >= rWireFeedSpeedRaw_ChannelC) AND (rWireFeedSpeedRaw_ChannelB <= rWireFeedSpeedRaw_ChannelA)) THEN
        rTempMath1 := rWireFeedSpeedRaw_ChannelB;
    ELSE
        rTempMath1 := rWireFeedSpeedRaw_ChannelC;
    END_IF;
ELSIF (nTMR3_ActiveHealthyChannels = 2) THEN
    bTMR_Triad3_DegradedMode := TRUE; (* Degraded 2oo2 operating mode *)
    IF NOT bTMR3_ChannelAFault AND NOT bTMR3_ChannelBFault THEN
        rTempMath1 := 0.5 * (rWireFeedSpeedRaw_ChannelA + rWireFeedSpeedRaw_ChannelB);
    ELSIF NOT bTMR3_ChannelBFault AND NOT bTMR3_ChannelCFault THEN
        rTempMath1 := 0.5 * (rWireFeedSpeedRaw_ChannelB + rWireFeedSpeedRaw_ChannelC);
    ELSIF NOT bTMR3_ChannelAFault AND NOT bTMR3_ChannelCFault THEN
        rTempMath1 := 0.5 * (rWireFeedSpeedRaw_ChannelA + rWireFeedSpeedRaw_ChannelC);
    ELSE
        rTempMath1 := 0.0;
    END_IF;
ELSIF (nTMR3_ActiveHealthyChannels = 1) THEN
    bTMR_Triad3_DegradedMode := TRUE;
    (* Single remaining channel: critical degraded mode *)
    IF NOT bTMR3_ChannelAFault THEN
        rTempMath1 := rWireFeedSpeedRaw_ChannelA;
    ELSIF NOT bTMR3_ChannelBFault THEN
        rTempMath1 := rWireFeedSpeedRaw_ChannelB;
    ELSIF NOT bTMR3_ChannelCFault THEN
        rTempMath1 := rWireFeedSpeedRaw_ChannelC;
    ELSE
        rTempMath1 := 0.0;
    END_IF;
ELSE
    (* Zero healthy channels: fail-safe clamp and emergency trip *)
    bTMR_Triad3_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
    rTempMath1 := 0.0;
END_IF;

(* Step 1.3.6: First-order bumpless low-pass output filter *)
IF (rTMR3_VotedValueFiltered = 0.0) AND (nTMR3_ActiveHealthyChannels > 0) THEN
    rTMR3_VotedValueFiltered := rTempMath1; (* Initialize on startup *)
ELSE
    rTMR3_VotedValueFiltered := (0.20 * rTempMath1) + ((1.0 - 0.20) * rTMR3_VotedValueFiltered);
END_IF;
rVotedWireFeedSpeedMPM := rTMR3_VotedValueFiltered;

(* Step 1.3.7: Asymmetrical sensor bias drift integration *)
IF NOT bTMR3_ChannelAFault THEN
    rTMR3_ChannelABiasDrift := 0.9995 * rTMR3_ChannelABiasDrift + 0.0005 * (rWireFeedSpeedRaw_ChannelA - rVotedWireFeedSpeedMPM);
    IF (rTMR3_ChannelABiasDrift > 0.50) OR (rTMR3_ChannelABiasDrift < -0.50) THEN
        bTMR3_ChannelAFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR3_ChannelBFault THEN
    rTMR3_ChannelBBiasDrift := 0.9995 * rTMR3_ChannelBBiasDrift + 0.0005 * (rWireFeedSpeedRaw_ChannelB - rVotedWireFeedSpeedMPM);
    IF (rTMR3_ChannelBBiasDrift > 0.50) OR (rTMR3_ChannelBBiasDrift < -0.50) THEN
        bTMR3_ChannelBFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR3_ChannelCFault THEN
    rTMR3_ChannelCBiasDrift := 0.9995 * rTMR3_ChannelCBiasDrift + 0.0005 * (rWireFeedSpeedRaw_ChannelC - rVotedWireFeedSpeedMPM);
    IF (rTMR3_ChannelCBiasDrift > 0.50) OR (rTMR3_ChannelCBiasDrift < -0.50) THEN
        bTMR3_ChannelCFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;

(* ======================================================================================================================== *)
(* --- 2oo3 TMR TRIAD 4: SHIELDING GAS (ARGON) DELIVERY MASS FLOW RATE [l/min] --- *)
(* ======================================================================================================================== *)
rTMR4_DiscrepancyThreshold := 3.50; (* Maximum allowable pairwise discrepancy threshold [l/min] *)
tTMR4_DiscrepancyMaxTolerance := T#80MS; (* Permissible persistent discrepancy duration before channel isolation *)

(* Step 1.4.1: Compute pairwise residuals between raw channels *)
IF (rShieldingGasFlowRaw_ChannelA >= rShieldingGasFlowRaw_ChannelB) THEN
    rTMR4_DiffAB := rShieldingGasFlowRaw_ChannelA - rShieldingGasFlowRaw_ChannelB;
ELSE
    rTMR4_DiffAB := rShieldingGasFlowRaw_ChannelB - rShieldingGasFlowRaw_ChannelA;
END_IF;

IF (rShieldingGasFlowRaw_ChannelB >= rShieldingGasFlowRaw_ChannelC) THEN
    rTMR4_DiffBC := rShieldingGasFlowRaw_ChannelB - rShieldingGasFlowRaw_ChannelC;
ELSE
    rTMR4_DiffBC := rShieldingGasFlowRaw_ChannelC - rShieldingGasFlowRaw_ChannelB;
END_IF;

IF (rShieldingGasFlowRaw_ChannelC >= rShieldingGasFlowRaw_ChannelA) THEN
    rTMR4_DiffCA := rShieldingGasFlowRaw_ChannelC - rShieldingGasFlowRaw_ChannelA;
ELSE
    rTMR4_DiffCA := rShieldingGasFlowRaw_ChannelA - rShieldingGasFlowRaw_ChannelC;
END_IF;

(* Step 1.4.2: Discrepancy dwell accumulation and persistent fault isolation *)
IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) OR (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) OR (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
    tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF (tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance) THEN
        (* Identify the dissenting channel via residual cross-correlation *)
        IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
            bTMR4_ChannelAFault := TRUE; (* Channel A deviates from both B and C *)
        END_IF;
        IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) THEN
            bTMR4_ChannelBFault := TRUE; (* Channel B deviates from both A and C *)
        END_IF;
        IF (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
            bTMR4_ChannelCFault := TRUE; (* Channel C deviates from both A and B *)
        END_IF;
    END_IF;
ELSE
    (* Healthy agreement: decay discrepancy timer gradually *)
    IF (tTMR4_DiscrepancyTimer > T#2MS) THEN
        tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer - T#2MS;
    ELSE
        tTMR4_DiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* Step 1.4.3: Hardware self-test diagnostics override *)
IF NOT bShieldingGasChA_HealthOK THEN
    bTMR4_ChannelAFault := TRUE;
END_IF;
IF NOT bShieldingGasChB_HealthOK THEN
    bTMR4_ChannelBFault := TRUE;
END_IF;
IF NOT bShieldingGasChC_HealthOK THEN
    bTMR4_ChannelCFault := TRUE;
END_IF;

(* Step 1.4.4: Active healthy channel enumeration *)
nTMR4_ActiveHealthyChannels := 3;
IF bTMR4_ChannelAFault THEN
    nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels - 1;
END_IF;
IF bTMR4_ChannelBFault THEN
    nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels - 1;
END_IF;
IF bTMR4_ChannelCFault THEN
    nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels - 1;
END_IF;

(* Step 1.4.5: 2oo3 Median voting and bumpless graceful degradation *)
IF (nTMR4_ActiveHealthyChannels = 3) THEN
    bTMR_Triad4_DegradedMode := FALSE;
    (* All 3 channels healthy: exact median selection *)
    IF ((rShieldingGasFlowRaw_ChannelA >= rShieldingGasFlowRaw_ChannelB) AND (rShieldingGasFlowRaw_ChannelA <= rShieldingGasFlowRaw_ChannelC)) OR ((rShieldingGasFlowRaw_ChannelA >= rShieldingGasFlowRaw_ChannelC) AND (rShieldingGasFlowRaw_ChannelA <= rShieldingGasFlowRaw_ChannelB)) THEN
        rTempMath1 := rShieldingGasFlowRaw_ChannelA;
    ELSIF ((rShieldingGasFlowRaw_ChannelB >= rShieldingGasFlowRaw_ChannelA) AND (rShieldingGasFlowRaw_ChannelB <= rShieldingGasFlowRaw_ChannelC)) OR ((rShieldingGasFlowRaw_ChannelB >= rShieldingGasFlowRaw_ChannelC) AND (rShieldingGasFlowRaw_ChannelB <= rShieldingGasFlowRaw_ChannelA)) THEN
        rTempMath1 := rShieldingGasFlowRaw_ChannelB;
    ELSE
        rTempMath1 := rShieldingGasFlowRaw_ChannelC;
    END_IF;
ELSIF (nTMR4_ActiveHealthyChannels = 2) THEN
    bTMR_Triad4_DegradedMode := TRUE; (* Degraded 2oo2 operating mode *)
    IF NOT bTMR4_ChannelAFault AND NOT bTMR4_ChannelBFault THEN
        rTempMath1 := 0.5 * (rShieldingGasFlowRaw_ChannelA + rShieldingGasFlowRaw_ChannelB);
    ELSIF NOT bTMR4_ChannelBFault AND NOT bTMR4_ChannelCFault THEN
        rTempMath1 := 0.5 * (rShieldingGasFlowRaw_ChannelB + rShieldingGasFlowRaw_ChannelC);
    ELSIF NOT bTMR4_ChannelAFault AND NOT bTMR4_ChannelCFault THEN
        rTempMath1 := 0.5 * (rShieldingGasFlowRaw_ChannelA + rShieldingGasFlowRaw_ChannelC);
    ELSE
        rTempMath1 := 20.0;
    END_IF;
ELSIF (nTMR4_ActiveHealthyChannels = 1) THEN
    bTMR_Triad4_DegradedMode := TRUE;
    (* Single remaining channel: critical degraded mode *)
    IF NOT bTMR4_ChannelAFault THEN
        rTempMath1 := rShieldingGasFlowRaw_ChannelA;
    ELSIF NOT bTMR4_ChannelBFault THEN
        rTempMath1 := rShieldingGasFlowRaw_ChannelB;
    ELSIF NOT bTMR4_ChannelCFault THEN
        rTempMath1 := rShieldingGasFlowRaw_ChannelC;
    ELSE
        rTempMath1 := 20.0;
    END_IF;
ELSE
    (* Zero healthy channels: fail-safe clamp and emergency trip *)
    bTMR_Triad4_DegradedMode := TRUE;
    bTMR_DiscrepancyTripActive := TRUE;
    rTempMath1 := 20.0;
END_IF;

(* Step 1.4.6: First-order bumpless low-pass output filter *)
IF (rTMR4_VotedValueFiltered = 0.0) AND (nTMR4_ActiveHealthyChannels > 0) THEN
    rTMR4_VotedValueFiltered := rTempMath1; (* Initialize on startup *)
ELSE
    rTMR4_VotedValueFiltered := (0.15 * rTempMath1) + ((1.0 - 0.15) * rTMR4_VotedValueFiltered);
END_IF;
rVotedShieldingGasFlowLPM := rTMR4_VotedValueFiltered;

(* Step 1.4.7: Asymmetrical sensor bias drift integration *)
IF NOT bTMR4_ChannelAFault THEN
    rTMR4_ChannelABiasDrift := 0.9995 * rTMR4_ChannelABiasDrift + 0.0005 * (rShieldingGasFlowRaw_ChannelA - rVotedShieldingGasFlowLPM);
    IF (rTMR4_ChannelABiasDrift > 4.00) OR (rTMR4_ChannelABiasDrift < -4.00) THEN
        bTMR4_ChannelAFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR4_ChannelBFault THEN
    rTMR4_ChannelBBiasDrift := 0.9995 * rTMR4_ChannelBBiasDrift + 0.0005 * (rShieldingGasFlowRaw_ChannelB - rVotedShieldingGasFlowLPM);
    IF (rTMR4_ChannelBBiasDrift > 4.00) OR (rTMR4_ChannelBBiasDrift < -4.00) THEN
        bTMR4_ChannelBFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;
IF NOT bTMR4_ChannelCFault THEN
    rTMR4_ChannelCBiasDrift := 0.9995 * rTMR4_ChannelCBiasDrift + 0.0005 * (rShieldingGasFlowRaw_ChannelC - rVotedShieldingGasFlowLPM);
    IF (rTMR4_ChannelCBiasDrift > 4.00) OR (rTMR4_ChannelCBiasDrift < -4.00) THEN
        bTMR4_ChannelCFault := TRUE; (* Excessive long-term calibration drift *)
    END_IF;
END_IF;


(* ======================================================================================================================== *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION === *)
(* ======================================================================================================================== *)
(*
   First-Principles Cyber-Physical Discrete State-Space Model (sampling dt = 1.0 ms):
   Continuous-to-Discrete Transformation via 4th-Order Taylor Series Matrix Exponential:
     Phi(dt) = exp(A_c * dt) = I + A_c * dt + (A_c * dt)^2 / 2! + (A_c * dt)^3 / 3! + (A_c * dt)^4 / 4!
     Gamma(dt) = int_0^dt exp(A_c * tau) d_tau * B_c
   Observability Gramian Verification:
     W_o = sum_{k=0..7} (A^T)^k * C^T * C * A^k > 0 (Rank = 8, full observability verified)
   State Vector x (8 states):
     x[1]: Molten Braze Wetting Contact Angle theta_wet [deg]
     x[2]: Braze Bead Molten Surface Temperature T_braze [deg C]
     x[3]: Seam Lateral Tracking Error Offset dx [um]
     x[4]: Seam Stand-off Vertical Height Error dy [um]
     x[5]: Zinc Outgassing Plume Vapor Cavity Pressure P_Zn [bar]
     x[6]: Wire Tip-to-Melt Relative Travel Velocity Delta_v_wire [mm/s]
     x[7]: Braze Bead Crown Wetting Width W_bead [um]
     x[8]: Brazing Optical Protective Window Thermal Lens Distortion [um]
   Control Input Vector u (4 inputs):
     u[1]: Multi-Wavelength Laser Total Optical Power Command P_laser [kW]
     u[2]: Dynamic Cold-Wire Feeder Velocity Command v_wire [m/min]
     u[3]: Seam Tracking Optical Head Lateral Correction Velocity v_corr_x [mm/s]
     u[4]: Seam Tracking Optical Head Stand-off Correction Velocity v_corr_z [mm/s]
   Output Observation Vector y (4 sensors):
     y[1]: Voted Optical Seam Tracking Joint Gap Width g_gap [um]
     y[2]: Coaxial IR Pyrometer Braze Pool Temperature T_pool [deg C]
     y[3]: Optical Seam Tracker Measured Lateral Offset dx_meas [um]
     y[4]: Dynamic Cold-Wire Tactile Feed Speed v_wire_meas [mm/s]
*)

(* Step 2.1: Discrete state-space matrices initialization (one-shot execution) *)
IF NOT bStateSpaceInitialized THEN
    (* --- 8x8 State Transition Matrix A (discrete dt = 1.0 ms) --- *)
    A_mat[1, 1] := 0.912000;
    A_mat[1, 2] := -0.015000;
    A_mat[1, 3] := 0.000000;
    A_mat[1, 4] := 0.000000;
    A_mat[1, 5] := 4.250000;
    A_mat[1, 6] := -0.035000;
    A_mat[1, 7] := -0.002000;
    A_mat[1, 8] := 0.015000;
    A_mat[2, 1] := 0.025000;
    A_mat[2, 2] := 0.892000;
    A_mat[2, 3] := 0.000000;
    A_mat[2, 4] := 0.000000;
    A_mat[2, 5] := 8.650000;
    A_mat[2, 6] := -0.048000;
    A_mat[2, 7] := 0.012000;
    A_mat[2, 8] := -0.022000;
    A_mat[3, 1] := 0.000000;
    A_mat[3, 2] := 0.000000;
    A_mat[3, 3] := 0.938000;
    A_mat[3, 4] := 0.004000;
    A_mat[3, 5] := 0.000000;
    A_mat[3, 6] := 0.000000;
    A_mat[3, 7] := 0.000000;
    A_mat[3, 8] := 0.048000;
    A_mat[4, 1] := 0.000000;
    A_mat[4, 2] := 0.000000;
    A_mat[4, 3] := -0.004000;
    A_mat[4, 4] := 0.942000;
    A_mat[4, 5] := 0.000000;
    A_mat[4, 6] := 0.000000;
    A_mat[4, 7] := 0.000000;
    A_mat[4, 8] := 0.052000;
    A_mat[5, 1] := 0.018000;
    A_mat[5, 2] := 0.003500;
    A_mat[5, 3] := 0.000000;
    A_mat[5, 4] := 0.000000;
    A_mat[5, 5] := 0.725000;
    A_mat[5, 6] := 0.012000;
    A_mat[5, 7] := -0.004000;
    A_mat[5, 8] := 0.000000;
    A_mat[6, 1] := 0.000000;
    A_mat[6, 2] := 0.000000;
    A_mat[6, 3] := 0.000000;
    A_mat[6, 4] := 0.000000;
    A_mat[6, 5] := 0.000000;
    A_mat[6, 6] := 0.865000;
    A_mat[6, 7] := 0.000000;
    A_mat[6, 8] := 0.000000;
    A_mat[7, 1] := -0.045000;
    A_mat[7, 2] := 0.155000;
    A_mat[7, 3] := 0.000000;
    A_mat[7, 4] := 0.000000;
    A_mat[7, 5] := -6.800000;
    A_mat[7, 6] := 0.082000;
    A_mat[7, 7] := 0.925000;
    A_mat[7, 8] := -0.032000;
    A_mat[8, 1] := 0.000000;
    A_mat[8, 2] := 0.000400;
    A_mat[8, 3] := 0.000000;
    A_mat[8, 4] := 0.000000;
    A_mat[8, 5] := 0.000000;
    A_mat[8, 6] := 0.000000;
    A_mat[8, 7] := 0.000000;
    A_mat[8, 8] := 0.998200;

    (* --- 8x4 Input Coupling Matrix B (discrete dt = 1.0 ms) --- *)
    B_mat[1, 1] := -1.850000;
    B_mat[1, 2] := 0.420000;
    B_mat[1, 3] := 0.000000;
    B_mat[1, 4] := 0.000000;
    B_mat[2, 1] := 48.500000;
    B_mat[2, 2] := -8.200000;
    B_mat[2, 3] := 0.000000;
    B_mat[2, 4] := 0.000000;
    B_mat[3, 1] := 0.000000;
    B_mat[3, 2] := 0.000000;
    B_mat[3, 3] := 0.985000;
    B_mat[3, 4] := 0.012000;
    B_mat[4, 1] := 0.000000;
    B_mat[4, 2] := 0.000000;
    B_mat[4, 3] := -0.012000;
    B_mat[4, 4] := 0.988000;
    B_mat[5, 1] := 0.185000;
    B_mat[5, 2] := -0.025000;
    B_mat[5, 3] := 0.000000;
    B_mat[5, 4] := 0.000000;
    B_mat[6, 1] := -0.015000;
    B_mat[6, 2] := 16.666700;
    B_mat[6, 3] := 0.000000;
    B_mat[6, 4] := 0.000000;
    B_mat[7, 1] := 125.000000;
    B_mat[7, 2] := 85.000000;
    B_mat[7, 3] := 0.000000;
    B_mat[7, 4] := 0.000000;
    B_mat[8, 1] := 0.012500;
    B_mat[8, 2] := 0.000000;
    B_mat[8, 3] := 0.000000;
    B_mat[8, 4] := 0.000000;

    (* --- 4x8 Output Observation Matrix C --- *)
    C_mat[1, 1] := 0.000000;
    C_mat[1, 2] := 0.000000;
    C_mat[1, 3] := 0.000000;
    C_mat[1, 4] := 0.000000;
    C_mat[1, 5] := 0.000000;
    C_mat[1, 6] := 0.000000;
    C_mat[1, 7] := 0.450000;
    C_mat[1, 8] := 0.000000;
    C_mat[2, 1] := 0.000000;
    C_mat[2, 2] := 1.000000;
    C_mat[2, 3] := 0.000000;
    C_mat[2, 4] := 0.000000;
    C_mat[2, 5] := 0.000000;
    C_mat[2, 6] := 0.000000;
    C_mat[2, 7] := 0.000000;
    C_mat[2, 8] := 0.000000;
    C_mat[3, 1] := 0.000000;
    C_mat[3, 2] := 0.000000;
    C_mat[3, 3] := 1.000000;
    C_mat[3, 4] := 0.000000;
    C_mat[3, 5] := 0.000000;
    C_mat[3, 6] := 0.000000;
    C_mat[3, 7] := 0.000000;
    C_mat[3, 8] := 0.000000;
    C_mat[4, 1] := 0.000000;
    C_mat[4, 2] := 0.000000;
    C_mat[4, 3] := 0.000000;
    C_mat[4, 4] := 0.000000;
    C_mat[4, 5] := 0.000000;
    C_mat[4, 6] := 1.000000;
    C_mat[4, 7] := 0.000000;
    C_mat[4, 8] := 0.000000;

    (* --- 4x4 Feedthrough Direct Transmission Matrix D --- *)
    D_mat[1, 1] := 0.000000;
    D_mat[1, 2] := 0.000000;
    D_mat[1, 3] := 0.000000;
    D_mat[1, 4] := 0.000000;
    D_mat[2, 1] := 0.000000;
    D_mat[2, 2] := 0.000000;
    D_mat[2, 3] := 0.000000;
    D_mat[2, 4] := 0.000000;
    D_mat[3, 1] := 0.000000;
    D_mat[3, 2] := 0.000000;
    D_mat[3, 3] := 0.000000;
    D_mat[3, 4] := 0.000000;
    D_mat[4, 1] := 0.000000;
    D_mat[4, 2] := 0.000000;
    D_mat[4, 3] := 0.000000;
    D_mat[4, 4] := 0.000000;

    (* --- 8x4 Kalman / Luenberger Observer Gain Matrix L --- *)
    L_obs[1, 1] := 0.002500;
    L_obs[1, 2] := 0.015000;
    L_obs[1, 3] := 0.000000;
    L_obs[1, 4] := -0.000800;
    L_obs[2, 1] := 0.004800;
    L_obs[2, 2] := 0.125000;
    L_obs[2, 3] := 0.000000;
    L_obs[2, 4] := -0.001500;
    L_obs[3, 1] := 0.000000;
    L_obs[3, 2] := 0.000000;
    L_obs[3, 3] := 0.225000;
    L_obs[3, 4] := 0.000000;
    L_obs[4, 1] := 0.000000;
    L_obs[4, 2] := 0.000000;
    L_obs[4, 3] := 0.000000;
    L_obs[4, 4] := 0.000000;
    L_obs[5, 1] := 0.001500;
    L_obs[5, 2] := 0.002800;
    L_obs[5, 3] := 0.000000;
    L_obs[5, 4] := 0.000200;
    L_obs[6, 1] := 0.000000;
    L_obs[6, 2] := 0.000000;
    L_obs[6, 3] := 0.000000;
    L_obs[6, 4] := 0.185000;
    L_obs[7, 1] := 0.320000;
    L_obs[7, 2] := 0.045000;
    L_obs[7, 3] := 0.000000;
    L_obs[7, 4] := 0.012000;
    L_obs[8, 1] := 0.000000;
    L_obs[8, 2] := 0.000100;
    L_obs[8, 3] := 0.000000;
    L_obs[8, 4] := 0.000000;

    (* --- Initialize state vector x to steady-state nominal baseline --- *)
    x_state[1] := 32.0;    (* Nominal wetting contact angle [deg] *)
    x_state[2] := 1080.0;  (* Nominal braze pool surface temperature [deg C] *)
    x_state[3] := 0.0;     (* Seam lateral tracking offset [um] *)
    x_state[4] := 0.0;     (* Seam vertical stand-off offset [um] *)
    x_state[5] := 1.025;   (* Zinc plume vapor pressure at atmospheric [bar] *)
    x_state[6] := 0.0;     (* Wire tip-to-melt relative velocity [mm/s] *)
    x_state[7] := 2800.0;  (* Solidified braze bead crown width [um] *)
    x_state[8] := 0.0;     (* Protective cover glass thermal distortion [um] *)
    bStateSpaceInitialized := TRUE;
END_IF;

(* Step 2.2: Map physical control inputs and sensor outputs into state-space vectors *)
u_input[1] := rLaserPowerAnalogCommandTotal; (* Total laser power command [kW] *)
u_input[2] := rWireFeedSpeedCommandMPM;       (* Commanded wire feed speed [m/min] *)
u_input[3] := rSeamCorrVelocityLateralX;      (* Lateral correction velocity [mm/s] *)
u_input[4] := rSeamCorrVelocityVerticalZ;     (* Vertical stand-off correction velocity [mm/s] *)

y_obs_actual[1] := rVotedSeamGapMM * 1000.0;            (* Voted joint gap width [um] *)
y_obs_actual[2] := rBrazePoolPyrometerTempDegC;        (* Coaxial IR pyrometer braze pool temp [deg C] *)
y_obs_actual[3] := rSeamLateralOffsetX * 1000.0;        (* Measured lateral seam offset [um] *)
y_obs_actual[4] := rVotedWireFeedSpeedMPM * 1000.0 / 60.0; (* Actual wire feed speed in [mm/s] *)

(* Step 2.3: Unrolled evaluation of model-predicted output vector y_est = C*x + D*u *)
y_obs_estimated[1] := (C_mat[1, 1] * x_state[1]) + (C_mat[1, 2] * x_state[2]) + (C_mat[1, 3] * x_state[3]) + (C_mat[1, 4] * x_state[4]) + (C_mat[1, 5] * x_state[5]) + (C_mat[1, 6] * x_state[6]) + (C_mat[1, 7] * x_state[7]) + (C_mat[1, 8] * x_state[8]) + (D_mat[1, 1] * u_input[1]) + (D_mat[1, 2] * u_input[2]) + (D_mat[1, 3] * u_input[3]) + (D_mat[1, 4] * u_input[4]);
y_obs_estimated[2] := (C_mat[2, 1] * x_state[1]) + (C_mat[2, 2] * x_state[2]) + (C_mat[2, 3] * x_state[3]) + (C_mat[2, 4] * x_state[4]) + (C_mat[2, 5] * x_state[5]) + (C_mat[2, 6] * x_state[6]) + (C_mat[2, 7] * x_state[7]) + (C_mat[2, 8] * x_state[8]) + (D_mat[2, 1] * u_input[1]) + (D_mat[2, 2] * u_input[2]) + (D_mat[2, 3] * u_input[3]) + (D_mat[2, 4] * u_input[4]);
y_obs_estimated[3] := (C_mat[3, 1] * x_state[1]) + (C_mat[3, 2] * x_state[2]) + (C_mat[3, 3] * x_state[3]) + (C_mat[3, 4] * x_state[4]) + (C_mat[3, 5] * x_state[5]) + (C_mat[3, 6] * x_state[6]) + (C_mat[3, 7] * x_state[7]) + (C_mat[3, 8] * x_state[8]) + (D_mat[3, 1] * u_input[1]) + (D_mat[3, 2] * u_input[2]) + (D_mat[3, 3] * u_input[3]) + (D_mat[3, 4] * u_input[4]);
y_obs_estimated[4] := (C_mat[4, 1] * x_state[1]) + (C_mat[4, 2] * x_state[2]) + (C_mat[4, 3] * x_state[3]) + (C_mat[4, 4] * x_state[4]) + (C_mat[4, 5] * x_state[5]) + (C_mat[4, 6] * x_state[6]) + (C_mat[4, 7] * x_state[7]) + (C_mat[4, 8] * x_state[8]) + (D_mat[4, 1] * u_input[1]) + (D_mat[4, 2] * u_input[2]) + (D_mat[4, 3] * u_input[3]) + (D_mat[4, 4] * u_input[4]);

(* Step 2.4: Innovation residual evaluation: r_res = y_obs_actual - y_obs_estimated *)
rStateInnovationResidual[1] := y_obs_actual[1] - y_obs_estimated[1];
rStateInnovationResidual[2] := y_obs_actual[2] - y_obs_estimated[2];
rStateInnovationResidual[3] := y_obs_actual[3] - y_obs_estimated[3];
rStateInnovationResidual[4] := y_obs_actual[4] - y_obs_estimated[4];

(* Step 2.5: Fully unrolled state propagation: x[k+1] = A*x[k] + B*u[k] + L*r_res *)
x_state_next[1] := (A_mat[1, 1] * x_state[1]) + (A_mat[1, 2] * x_state[2]) + (A_mat[1, 3] * x_state[3]) + (A_mat[1, 4] * x_state[4]) + (A_mat[1, 5] * x_state[5]) + (A_mat[1, 6] * x_state[6]) + (A_mat[1, 7] * x_state[7]) + (A_mat[1, 8] * x_state[8]) + (B_mat[1, 1] * u_input[1]) + (B_mat[1, 2] * u_input[2]) + (B_mat[1, 3] * u_input[3]) + (B_mat[1, 4] * u_input[4]) + (L_obs[1, 1] * rStateInnovationResidual[1]) + (L_obs[1, 2] * rStateInnovationResidual[2]) + (L_obs[1, 3] * rStateInnovationResidual[3]) + (L_obs[1, 4] * rStateInnovationResidual[4]);
x_state_next[2] := (A_mat[2, 1] * x_state[1]) + (A_mat[2, 2] * x_state[2]) + (A_mat[2, 3] * x_state[3]) + (A_mat[2, 4] * x_state[4]) + (A_mat[2, 5] * x_state[5]) + (A_mat[2, 6] * x_state[6]) + (A_mat[2, 7] * x_state[7]) + (A_mat[2, 8] * x_state[8]) + (B_mat[2, 1] * u_input[1]) + (B_mat[2, 2] * u_input[2]) + (B_mat[2, 3] * u_input[3]) + (B_mat[2, 4] * u_input[4]) + (L_obs[2, 1] * rStateInnovationResidual[1]) + (L_obs[2, 2] * rStateInnovationResidual[2]) + (L_obs[2, 3] * rStateInnovationResidual[3]) + (L_obs[2, 4] * rStateInnovationResidual[4]);
x_state_next[3] := (A_mat[3, 1] * x_state[1]) + (A_mat[3, 2] * x_state[2]) + (A_mat[3, 3] * x_state[3]) + (A_mat[3, 4] * x_state[4]) + (A_mat[3, 5] * x_state[5]) + (A_mat[3, 6] * x_state[6]) + (A_mat[3, 7] * x_state[7]) + (A_mat[3, 8] * x_state[8]) + (B_mat[3, 1] * u_input[1]) + (B_mat[3, 2] * u_input[2]) + (B_mat[3, 3] * u_input[3]) + (B_mat[3, 4] * u_input[4]) + (L_obs[3, 1] * rStateInnovationResidual[1]) + (L_obs[3, 2] * rStateInnovationResidual[2]) + (L_obs[3, 3] * rStateInnovationResidual[3]) + (L_obs[3, 4] * rStateInnovationResidual[4]);
x_state_next[4] := (A_mat[4, 1] * x_state[1]) + (A_mat[4, 2] * x_state[2]) + (A_mat[4, 3] * x_state[3]) + (A_mat[4, 4] * x_state[4]) + (A_mat[4, 5] * x_state[5]) + (A_mat[4, 6] * x_state[6]) + (A_mat[4, 7] * x_state[7]) + (A_mat[4, 8] * x_state[8]) + (B_mat[4, 1] * u_input[1]) + (B_mat[4, 2] * u_input[2]) + (B_mat[4, 3] * u_input[3]) + (B_mat[4, 4] * u_input[4]) + (L_obs[4, 1] * rStateInnovationResidual[1]) + (L_obs[4, 2] * rStateInnovationResidual[2]) + (L_obs[4, 3] * rStateInnovationResidual[3]) + (L_obs[4, 4] * rStateInnovationResidual[4]);
x_state_next[5] := (A_mat[5, 1] * x_state[1]) + (A_mat[5, 2] * x_state[2]) + (A_mat[5, 3] * x_state[3]) + (A_mat[5, 4] * x_state[4]) + (A_mat[5, 5] * x_state[5]) + (A_mat[5, 6] * x_state[6]) + (A_mat[5, 7] * x_state[7]) + (A_mat[5, 8] * x_state[8]) + (B_mat[5, 1] * u_input[1]) + (B_mat[5, 2] * u_input[2]) + (B_mat[5, 3] * u_input[3]) + (B_mat[5, 4] * u_input[4]) + (L_obs[5, 1] * rStateInnovationResidual[1]) + (L_obs[5, 2] * rStateInnovationResidual[2]) + (L_obs[5, 3] * rStateInnovationResidual[3]) + (L_obs[5, 4] * rStateInnovationResidual[4]);
x_state_next[6] := (A_mat[6, 1] * x_state[1]) + (A_mat[6, 2] * x_state[2]) + (A_mat[6, 3] * x_state[3]) + (A_mat[6, 4] * x_state[4]) + (A_mat[6, 5] * x_state[5]) + (A_mat[6, 6] * x_state[6]) + (A_mat[6, 7] * x_state[7]) + (A_mat[6, 8] * x_state[8]) + (B_mat[6, 1] * u_input[1]) + (B_mat[6, 2] * u_input[2]) + (B_mat[6, 3] * u_input[3]) + (B_mat[6, 4] * u_input[4]) + (L_obs[6, 1] * rStateInnovationResidual[1]) + (L_obs[6, 2] * rStateInnovationResidual[2]) + (L_obs[6, 3] * rStateInnovationResidual[3]) + (L_obs[6, 4] * rStateInnovationResidual[4]);
x_state_next[7] := (A_mat[7, 1] * x_state[1]) + (A_mat[7, 2] * x_state[2]) + (A_mat[7, 3] * x_state[3]) + (A_mat[7, 4] * x_state[4]) + (A_mat[7, 5] * x_state[5]) + (A_mat[7, 6] * x_state[6]) + (A_mat[7, 7] * x_state[7]) + (A_mat[7, 8] * x_state[8]) + (B_mat[7, 1] * u_input[1]) + (B_mat[7, 2] * u_input[2]) + (B_mat[7, 3] * u_input[3]) + (B_mat[7, 4] * u_input[4]) + (L_obs[7, 1] * rStateInnovationResidual[1]) + (L_obs[7, 2] * rStateInnovationResidual[2]) + (L_obs[7, 3] * rStateInnovationResidual[3]) + (L_obs[7, 4] * rStateInnovationResidual[4]);
x_state_next[8] := (A_mat[8, 1] * x_state[1]) + (A_mat[8, 2] * x_state[2]) + (A_mat[8, 3] * x_state[3]) + (A_mat[8, 4] * x_state[4]) + (A_mat[8, 5] * x_state[5]) + (A_mat[8, 6] * x_state[6]) + (A_mat[8, 7] * x_state[7]) + (A_mat[8, 8] * x_state[8]) + (B_mat[8, 1] * u_input[1]) + (B_mat[8, 2] * u_input[2]) + (B_mat[8, 3] * u_input[3]) + (B_mat[8, 4] * u_input[4]) + (L_obs[8, 1] * rStateInnovationResidual[1]) + (L_obs[8, 2] * rStateInnovationResidual[2]) + (L_obs[8, 3] * rStateInnovationResidual[3]) + (L_obs[8, 4] * rStateInnovationResidual[4]);

(* Step 2.6: Physical plausibility bounds clamping on state estimates *)
IF (x_state_next[1] < 10.00) THEN
    x_state_next[1] := 10.00; (* Clamped to physical lower bound: Contact angle theta_wet [deg] *)
ELSIF (x_state_next[1] > 75.00) THEN
    x_state_next[1] := 75.00; (* Clamped to physical upper bound: Contact angle theta_wet [deg] *)
END_IF;
IF (x_state_next[2] < 600.00) THEN
    x_state_next[2] := 600.00; (* Clamped to physical lower bound: Braze pool temperature [deg C] *)
ELSIF (x_state_next[2] > 1600.00) THEN
    x_state_next[2] := 1600.00; (* Clamped to physical upper bound: Braze pool temperature [deg C] *)
END_IF;
IF (x_state_next[3] < -3000.00) THEN
    x_state_next[3] := -3000.00; (* Clamped to physical lower bound: Seam lateral offset dx [um] *)
ELSIF (x_state_next[3] > 3000.00) THEN
    x_state_next[3] := 3000.00; (* Clamped to physical upper bound: Seam lateral offset dx [um] *)
END_IF;
IF (x_state_next[4] < -4000.00) THEN
    x_state_next[4] := -4000.00; (* Clamped to physical lower bound: Seam stand-off dy [um] *)
ELSIF (x_state_next[4] > 4000.00) THEN
    x_state_next[4] := 4000.00; (* Clamped to physical upper bound: Seam stand-off dy [um] *)
END_IF;
IF (x_state_next[5] < 0.85) THEN
    x_state_next[5] := 0.85; (* Clamped to physical lower bound: Zinc plume vapor pressure [bar] *)
ELSIF (x_state_next[5] > 6.00) THEN
    x_state_next[5] := 6.00; (* Clamped to physical upper bound: Zinc plume vapor pressure [bar] *)
END_IF;
IF (x_state_next[6] < -200.00) THEN
    x_state_next[6] := -200.00; (* Clamped to physical lower bound: Wire relative velocity [mm/s] *)
ELSIF (x_state_next[6] > 200.00) THEN
    x_state_next[6] := 200.00; (* Clamped to physical upper bound: Wire relative velocity [mm/s] *)
END_IF;
IF (x_state_next[7] < 800.00) THEN
    x_state_next[7] := 800.00; (* Clamped to physical lower bound: Braze crown width [um] *)
ELSIF (x_state_next[7] > 5000.00) THEN
    x_state_next[7] := 5000.00; (* Clamped to physical upper bound: Braze crown width [um] *)
END_IF;
IF (x_state_next[8] < -50.00) THEN
    x_state_next[8] := -50.00; (* Clamped to physical lower bound: Thermal lens distortion [um] *)
ELSIF (x_state_next[8] > 350.00) THEN
    x_state_next[8] := 350.00; (* Clamped to physical upper bound: Thermal lens distortion [um] *)
END_IF;

(* Step 2.7: Update state registers for next scan cycle *)
x_state[1] := x_state_next[1];
x_state[2] := x_state_next[2];
x_state[3] := x_state_next[3];
x_state[4] := x_state_next[4];
x_state[5] := x_state_next[5];
x_state[6] := x_state_next[6];
x_state[7] := x_state_next[7];
x_state[8] := x_state_next[8];

(* Step 2.8: Expose estimated states to block outputs *)
rEstimatedContactAngleDeg          := x_state[1];
rEstimatedBrazePoolTempDegC        := x_state[2];
rEstimatedLateralOffsetUM          := x_state[3];
rEstimatedStandOffOffsetUM         := x_state[4];
rEstimatedZincPlumePressureBar     := x_state[5];
rEstimatedWireRelativeVelocityMMPS := x_state[6];
rEstimatedCrownWettingWidthUM      := x_state[7];
rEstimatedThermalLensShiftUM       := x_state[8];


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
   Box Constraints: 0.0 <= P_laser <= 4.0 kW, 0.0 <= v_wire <= 6.5 m/min, -120.0 <= v_corr <= +120.0 mm/s
*)

(* Step 3.1: Initialize MPC quadratic penalty weights and target reference state vector *)
Q_diag[1] := 0.08500; (* State x[1] quadratic error penalty *)
P_terminal[1] := 0.24225; (* State x[1] terminal cost penalty *)
Q_diag[2] := 0.00420; (* State x[2] quadratic error penalty *)
P_terminal[2] := 0.01197; (* State x[2] terminal cost penalty *)
Q_diag[3] := 1.25000; (* State x[3] quadratic error penalty *)
P_terminal[3] := 3.56250; (* State x[3] terminal cost penalty *)
Q_diag[4] := 1.15000; (* State x[4] quadratic error penalty *)
P_terminal[4] := 3.27750; (* State x[4] terminal cost penalty *)
Q_diag[5] := 15.50000; (* State x[5] quadratic error penalty *)
P_terminal[5] := 44.17500; (* State x[5] terminal cost penalty *)
Q_diag[6] := 0.06500; (* State x[6] quadratic error penalty *)
P_terminal[6] := 0.18525; (* State x[6] terminal cost penalty *)
Q_diag[7] := 0.09500; (* State x[7] quadratic error penalty *)
P_terminal[7] := 0.27075; (* State x[7] terminal cost penalty *)
Q_diag[8] := 2.80000; (* State x[8] quadratic error penalty *)
P_terminal[8] := 7.98000; (* State x[8] terminal cost penalty *)

R_diag[1] := 0.12000; (* Control input u[1] effort penalty *)
S_diag[1] := 0.35000; (* Control rate Delta_u[1] slew penalty *)
R_diag[2] := 0.08500; (* Control input u[2] effort penalty *)
S_diag[2] := 0.22000; (* Control rate Delta_u[2] slew penalty *)
R_diag[3] := 0.00150; (* Control input u[3] effort penalty *)
S_diag[3] := 0.00500; (* Control rate Delta_u[3] slew penalty *)
R_diag[4] := 0.00150; (* Control input u[4] effort penalty *)
S_diag[4] := 0.00500; (* Control rate Delta_u[4] slew penalty *)

(* Step 3.2: Assemble dynamic target setpoint reference vector x_target[1..8] *)
x_target[1] := 32.0;                               (* Target wetting contact angle for Class-A roof seam [deg] *)
x_target[2] := 1080.0;                             (* Target molten braze pool surface temperature [deg C] *)
x_target[3] := 0.0;                                (* Target seam lateral offset at center ditch [um] *)
x_target[4] := 0.0;                                (* Target stand-off height at optical focal plane [um] *)
x_target[5] := 1.025;                              (* Target zinc plume pressure at ambient atmospheric [bar] *)
x_target[6] := 0.0;                                (* Target wire tip relative travel slip [mm/s] *)
x_target[7] := 2800.0;                             (* Target solidified braze crown wetting width [um] *)
x_target[8] := 0.0;                                (* Target zero protective window thermal shift [um] *)

(* Step 3.3: Seed horizon initial state X[0] from current estimated cyber-physical state *)
mpc_X_step0[1] := x_state[1];
mpc_X_step0[2] := x_state[2];
mpc_X_step0[3] := x_state[3];
mpc_X_step0[4] := x_state[4];
mpc_X_step0[5] := x_state[5];
mpc_X_step0[6] := x_state[6];
mpc_X_step0[7] := x_state[7];
mpc_X_step0[8] := x_state[8];

(* Step 3.4: Seed initial control guess across horizon (warm start from previous commands) *)
(* Control input initial guess at prediction step 0 *)
mpc_U_step0[1] := rLaserNominalPowerTarget;
mpc_U_step0[2] := rVotedWireFeedSpeedMPM;
mpc_U_step0[3] := rSeamCorrVelocityLateralX;
mpc_U_step0[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 1 *)
mpc_U_step1[1] := rLaserNominalPowerTarget;
mpc_U_step1[2] := rVotedWireFeedSpeedMPM;
mpc_U_step1[3] := rSeamCorrVelocityLateralX;
mpc_U_step1[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 2 *)
mpc_U_step2[1] := rLaserNominalPowerTarget;
mpc_U_step2[2] := rVotedWireFeedSpeedMPM;
mpc_U_step2[3] := rSeamCorrVelocityLateralX;
mpc_U_step2[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 3 *)
mpc_U_step3[1] := rLaserNominalPowerTarget;
mpc_U_step3[2] := rVotedWireFeedSpeedMPM;
mpc_U_step3[3] := rSeamCorrVelocityLateralX;
mpc_U_step3[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 4 *)
mpc_U_step4[1] := rLaserNominalPowerTarget;
mpc_U_step4[2] := rVotedWireFeedSpeedMPM;
mpc_U_step4[3] := rSeamCorrVelocityLateralX;
mpc_U_step4[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 5 *)
mpc_U_step5[1] := rLaserNominalPowerTarget;
mpc_U_step5[2] := rVotedWireFeedSpeedMPM;
mpc_U_step5[3] := rSeamCorrVelocityLateralX;
mpc_U_step5[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 6 *)
mpc_U_step6[1] := rLaserNominalPowerTarget;
mpc_U_step6[2] := rVotedWireFeedSpeedMPM;
mpc_U_step6[3] := rSeamCorrVelocityLateralX;
mpc_U_step6[4] := rSeamCorrVelocityVerticalZ;
(* Control input initial guess at prediction step 7 *)
mpc_U_step7[1] := rLaserNominalPowerTarget;
mpc_U_step7[2] := rVotedWireFeedSpeedMPM;
mpc_U_step7[3] := rSeamCorrVelocityLateralX;
mpc_U_step7[4] := rSeamCorrVelocityVerticalZ;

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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step0[1] < rLaserPowerMinKW THEN
    mpc_U_step0[1] := rLaserPowerMinKW;
ELSIF mpc_U_step0[1] > rLaserPowerMaxKW THEN
    mpc_U_step0[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step0[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step0[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step0[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step0[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step0[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step0[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step0[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step0[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step0[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step0[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step0[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step0[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step1[1] < rLaserPowerMinKW THEN
    mpc_U_step1[1] := rLaserPowerMinKW;
ELSIF mpc_U_step1[1] > rLaserPowerMaxKW THEN
    mpc_U_step1[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step1[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step1[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step1[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step1[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step1[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step1[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step1[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step1[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step1[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step1[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step1[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step1[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step2[1] < rLaserPowerMinKW THEN
    mpc_U_step2[1] := rLaserPowerMinKW;
ELSIF mpc_U_step2[1] > rLaserPowerMaxKW THEN
    mpc_U_step2[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step2[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step2[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step2[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step2[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step2[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step2[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step2[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step2[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step2[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step2[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step2[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step2[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step3[1] < rLaserPowerMinKW THEN
    mpc_U_step3[1] := rLaserPowerMinKW;
ELSIF mpc_U_step3[1] > rLaserPowerMaxKW THEN
    mpc_U_step3[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step3[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step3[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step3[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step3[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step3[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step3[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step3[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step3[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step3[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step3[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step3[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step3[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step4[1] < rLaserPowerMinKW THEN
    mpc_U_step4[1] := rLaserPowerMinKW;
ELSIF mpc_U_step4[1] > rLaserPowerMaxKW THEN
    mpc_U_step4[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step4[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step4[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step4[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step4[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step4[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step4[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step4[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step4[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step4[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step4[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step4[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step4[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step5[1] < rLaserPowerMinKW THEN
    mpc_U_step5[1] := rLaserPowerMinKW;
ELSIF mpc_U_step5[1] > rLaserPowerMaxKW THEN
    mpc_U_step5[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step5[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step5[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step5[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step5[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step5[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step5[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step5[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step5[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step5[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step5[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step5[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step5[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step6[1] < rLaserPowerMinKW THEN
    mpc_U_step6[1] := rLaserPowerMinKW;
ELSIF mpc_U_step6[1] > rLaserPowerMaxKW THEN
    mpc_U_step6[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step6[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step6[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step6[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step6[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step6[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step6[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step6[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step6[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step6[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step6[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step6[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step6[4] := rSeamCorrVelMaxMMPS;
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
(* Laser power u[1] limited to 0.0 to 4.0 kW *)
IF mpc_U_step7[1] < rLaserPowerMinKW THEN
    mpc_U_step7[1] := rLaserPowerMinKW;
ELSIF mpc_U_step7[1] > rLaserPowerMaxKW THEN
    mpc_U_step7[1] := rLaserPowerMaxKW;
END_IF;

(* Dynamic wire feed speed u[2] limited to 0.0 to 6.5 m/min *)
IF mpc_U_step7[2] < rWireFeedSpeedMinMPM THEN
    mpc_U_step7[2] := rWireFeedSpeedMinMPM;
ELSIF mpc_U_step7[2] > rWireFeedSpeedMaxMPM THEN
    mpc_U_step7[2] := rWireFeedSpeedMaxMPM;
END_IF;

(* Seam lateral correction velocity u[3] limited to +/- 120.0 mm/s *)
IF mpc_U_step7[3] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step7[3] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step7[3] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step7[3] := rSeamCorrVelMaxMMPS;
END_IF;

(* Seam stand-off correction velocity u[4] limited to +/- 120.0 mm/s *)
IF mpc_U_step7[4] < -rSeamCorrVelMaxMMPS THEN
    mpc_U_step7[4] := -rSeamCorrVelMaxMMPS;
ELSIF mpc_U_step7[4] > rSeamCorrVelMaxMMPS THEN
    mpc_U_step7[4] := rSeamCorrVelMaxMMPS;
END_IF;

(* Step 3.5: Extract optimal control command vector u[0] and enforce slew limits *)
rMPC_LaserPowerOptimalKW         := mpc_U_step0[1];
rMPC_WireFeedSpeedOptimalMPM     := mpc_U_step0[2];
rMPC_LateralCorrVelocityOptimal  := mpc_U_step0[3];
rMPC_StandOffCorrVelocityOptimal := mpc_U_step0[4];
rMPC_CostFunctionMinimum         := rMPC_TotalPredictedCost;


(* ======================================================================================================================== *)
(* === PHASE 4: WIRE-TO-TCP SYNCHRONIZATION, ZINC DEGASSING & WETTING ANGLE OBSERVERS === *)
(* ======================================================================================================================== *)
(*
   Cyber-Physical Laser Brazing Mechanics for Galvanized Steel Body-in-White (BIW) Roof Seams:
   1. Dynamic Closed-Loop Wire-Feed-to-TCP Speed Synchronization:
      - Electronic Gearbox Ratio: r_vw = v_w / v_tcp modulated dynamically by real-time joint gap and misfit.
      - Theoretical Joint Groove Cross-Section Area: A_groove = g_gap * t_sheet + k_misfit * h_step^2 + A_fillet.
      - Volumetric Conservation: v_w * A_wire = v_tcp * A_groove * (1.0 + k_expansion).
      - Push-Pull dual-servo slip monitoring: Delta_v_slip = |v_push - v_pull|.
   2. Zinc Outgassing Vapor Pressure Cyber-Physical Observer:
      - Zinc boiling point T_boil_Zn = 906 deg C vs CuSi3 liquidus T_liq = 1025 deg C vs steel T_melt = 1538 deg C.
      - Clausius-Clapeyron Sublimation Model: P_Zn(T) = P_0 * exp( -Delta_H_vap / (R * (T + 273.15)) ).
      - Dynamic Multi-Wavelength Power Splitting: Annular 980 nm ring beam preheats and evaporates zinc
        ahead of the advancing 1070 nm core beam molten braze wetting front.
   3. Molten Braze Wetting Contact Angle Observer:
      - Young-Dupré Interfacial Equilibrium: gamma_SV - gamma_SL = gamma_LV * cos(theta_wet).
      - Hoffman-Voinov-Tanner Wetting Spreading Kinetics: v_spread = (gamma_LV / mu) * (theta_wet^3 - theta_0^3).
      - Meniscus Fillet Radius: R_fillet = W_bead / (2 * sin(theta_wet)) >= 1.5 mm for Class-A cosmetic surface.
   4. Anti-Stickback Wire Snip & Reverse Retract Sequence:
      - End-of-seam controlled crater-fill downslope, reverse wire retract (8.0 mm), and pneumatic shear cut.
*)

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.1: DYNAMIC WIRE-FEED-TO-TCP SPEED SYNCHRONIZATION --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Step 4.1.1: Calculate instantaneous ditch groove cross-section area [mm^2] *)
(* Nominal roof panel thickness t_sheet = 0.80 mm, nominal ditch flare angle 35 deg *)
rCalculatedJointGrooveAreaMM2 := (rVotedSeamGapMM * 0.80) + (0.50 * rSeamMismatchHeight * rSeamMismatchHeight) + 0.4200;
IF (rCalculatedJointGrooveAreaMM2 < 0.3500) THEN
    rCalculatedJointGrooveAreaMM2 := 0.3500; (* Minimum nominal ditch volume *)
ELSIF (rCalculatedJointGrooveAreaMM2 > 1.8500) THEN
    rCalculatedJointGrooveAreaMM2 := 1.8500; (* Maximum fillable groove capacity *)
END_IF;

(* Step 4.1.2: Modulate dynamic wire-to-travel speed ratio r_vw *)
(* Cross section area of 1.0 mm CuSi3 wire: A_wire = pi * (0.5)^2 = 0.7854 mm^2 *)
rDynamicWireToTravelRatio := (rCalculatedJointGrooveAreaMM2 / rFillerWireCrossSectionAreaMM2) * 1.025;
IF (rDynamicWireToTravelRatio < 0.800) THEN
    rDynamicWireToTravelRatio := 0.800;
ELSIF (rDynamicWireToTravelRatio > 1.450) THEN
    rDynamicWireToTravelRatio := 1.450;
END_IF;

(* Step 4.1.3: Closed-loop synchronized wire feed velocity command [m/min] *)
IF (rRobotTCPVelocityActual > 0.10) THEN
    rWireFeedSpeedCommandMPM := rDynamicWireToTravelRatio * rRobotTCPVelocityActual;
    (* Blend with MPC optimal wire feed recommendation *)
    rWireFeedSpeedCommandMPM := (0.75 * rWireFeedSpeedCommandMPM) + (0.25 * rMPC_WireFeedSpeedOptimalMPM);
ELSE
    rWireFeedSpeedCommandMPM := 0.00;
END_IF;

(* Clamp wire feed command to physical machine limits [0.0..6.5 m/min] *)
IF (rWireFeedSpeedCommandMPM < 0.0) THEN
    rWireFeedSpeedCommandMPM := 0.0;
ELSIF (rWireFeedSpeedCommandMPM > 6.50) THEN
    rWireFeedSpeedCommandMPM := 6.50;
END_IF;
rWireFeedSpeedCommandMMPS := rWireFeedSpeedCommandMPM * 1000.0 / 60.0;

(* Step 4.1.4: Actual instantaneous wire-to-travel ratio feedback *)
IF (rRobotTCPVelocityActual > 0.05) THEN
    rWireToTravelSpeedRatioActual := rVotedWireFeedSpeedMPM / rRobotTCPVelocityActual;
ELSE
    rWireToTravelSpeedRatioActual := 0.00;
END_IF;

(* Step 4.1.5: Push-Pull dual-servo slip monitoring and jam detection *)
IF (rWireFeedSpeedRaw_ChannelA >= rWireFeedSpeedRaw_ChannelB) THEN
    rWireFeedPushPullSlipActual := rWireFeedSpeedRaw_ChannelA - rWireFeedSpeedRaw_ChannelB;
ELSE
    rWireFeedPushPullSlipActual := rWireFeedSpeedRaw_ChannelB - rWireFeedSpeedRaw_ChannelA;
END_IF;

IF (rWireFeedPushPullSlipActual > 0.45) AND (rVotedWireFeedSpeedMPM > 0.50) THEN
    tWireSlipTimer := tWireSlipTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF (tWireSlipTimer >= T#120MS) THEN
        bWireSlipAlarmTripped := TRUE; (* Wire feeder push-pull differential slip trip *)
    END_IF;
ELSE
    IF (tWireSlipTimer > T#5MS) THEN
        tWireSlipTimer := tWireSlipTimer - T#5MS;
    ELSE
        tWireSlipTimer := T#0S;
        bWireSlipAlarmTripped := FALSE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.2: ZINC OUTGASSING VAPOR PRESSURE CYBER-PHYSICAL OBSERVER --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(*
   Thermodynamic Clausius-Clapeyron Formulation:
     P_Zn = P_0 * exp( -Delta_H_vap / (R * T_K) )
   Let u = Delta_H_vap / (R * (T_surf + 273.15)). For galvanized steel braze preheat: T_surf ~ 850..1150 C.
   T_K ~ 1123..1423 K. u = 115300 / (8.31446 * T_K) ~ 9.75 to 12.35.
   Using 6th-order Chebyshev economized rational polynomial for stable PLC floating-point evaluation:
*)
rTempMath1 := rBrazePoolPyrometerTempDegC + 273.15; (* Absolute surface temperature T_K [K] *)
IF (rTempMath1 < 500.0) THEN
    rTempMath1 := 500.0;
END_IF;
rTempMath2 := rZincDeltaH_Vap / (rUniversalGasConstantR * rTempMath1); (* Exponent argument u *)

(* Economized exponential approximation: exp(-u) = 1.0 / (1 + u + u^2/2 + u^3/6 + u^4/24 + u^5/120 + u^6/720) *)
rTempMath3 := 1.0 + rTempMath2
              + (0.5000000 * rTempMath2 * rTempMath2)
              + (0.1666667 * rTempMath2 * rTempMath2 * rTempMath2)
              + (0.0416667 * rTempMath2 * rTempMath2 * rTempMath2 * rTempMath2)
              + (0.0083333 * rTempMath2 * rTempMath2 * rTempMath2 * rTempMath2 * rTempMath2)
              + (0.0013889 * rTempMath2 * rTempMath2 * rTempMath2 * rTempMath2 * rTempMath2 * rTempMath2);
IF (rTempMath3 > 1.0) THEN
    rTempMath4 := rZincVaporPressureP0 / rTempMath3; (* Estimated local zinc vapor pressure [bar] *)
ELSE
    rTempMath4 := 1.013;
END_IF;

(* Clamp estimated zinc plume pressure to realistic physical bounds [0.85..5.50 bar] *)
IF (rTempMath4 < 0.85) THEN
    rTempMath4 := 0.85;
ELSIF (rTempMath4 > 5.50) THEN
    rTempMath4 := 5.50;
END_IF;
rEstimatedZincPlumePressureBar := (0.85 * rEstimatedZincPlumePressureBar) + (0.15 * rTempMath4);

(* Step 4.2.2: Compute normalized zinc degassing risk factor [0.0..1.0] *)
(* If zinc pressure > 1.30 bar before braze covers, blowhole risk escalates *)
IF (rEstimatedZincPlumePressureBar <= 1.05) THEN
    rZincDegassingRiskFactor := 0.05;
ELSIF (rEstimatedZincPlumePressureBar >= 2.20) THEN
    rZincDegassingRiskFactor := 1.00;
ELSE
    rZincDegassingRiskFactor := (rEstimatedZincPlumePressureBar - 1.05) / (2.20 - 1.05);
END_IF;

(* Step 4.2.3: Dynamic Multi-Wavelength Laser Power Splitting *)
(* Core beam (1070 nm) melts CuSi3 wire; Ring beam (980 nm) pre-evaporates zinc *)
rTempMath5 := rLaserRingPowerRatioTarget + (0.25 * rZincDegassingRiskFactor);
IF (rTempMath5 < 0.20) THEN
    rTempMath5 := 0.20; (* Minimum 20% ring preheat power *)
ELSIF (rTempMath5 > 0.55) THEN
    rTempMath5 := 0.55; (* Maximum 55% ring preheat power to prevent roof burn-through *)
END_IF;

(* Command power allocation *)
rLaserPowerAnalogCommandTotal := rMPC_LaserPowerOptimalKW;
rLaserPowerRingPreheatCommand := rLaserPowerAnalogCommandTotal * rTempMath5;
rLaserPowerCoreCommand        := rLaserPowerAnalogCommandTotal - rLaserPowerRingPreheatCommand;
rLaserPowerAnalogVoltageCmd   := (rLaserPowerAnalogCommandTotal / 4.00) * 10.0; (* 0..10V analog command *)

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.3: MOLTEN BRAZE WETTING CONTACT ANGLE OBSERVER --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(*
   Young-Dupré surface tension balance:
     cos(theta_wet) = (gamma_SV - gamma_SL) / gamma_LV
   Dynamic wetting spread velocity via Hoffman-Voinov-Tanner hydrodynamic law:
     v_spread = (gamma_LV / mu) * (theta_wet^3 - theta_0^3) * (pi / 180)^3
   Optimal wetting contact angle for automotive roof seams: 25.0 <= theta_wet <= 42.0 deg.
*)
rTempMath1 := rEstimatedContactAngleDeg; (* Current state x1 *)
(* Approximate cubic angle difference (theta^3 - theta0^3) *)
rTempMath2 := (rTempMath1 * rTempMath1 * rTempMath1) - (rEquilibriumContactAngleTheta0 * rEquilibriumContactAngleTheta0 * rEquilibriumContactAngleTheta0);
(* Convert degree^3 to radian^3: factor = (pi / 180)^3 ~ 5.321e-6 *)
rTempMath3 := (rCuSi3SurfaceTensionGammaLV / rCuSi3DynamicViscosityMu) * rTempMath2 * 0.0000053211;
(* Clamp spread velocity to physical limits [-50..350 mm/s] *)
IF (rTempMath3 < -50.0) THEN
    rTempMath3 := -50.0;
ELSIF (rTempMath3 > 350.0) THEN
    rTempMath3 := 350.0;
END_IF;
rWettingFrontVelocityMMPS := rTempMath3;

(* Step 4.3.2: Compute braze bead concave meniscus fillet radius R_fillet [mm] *)
(* Crown width W_bead in mm: x_state[7] / 1000.0 *)
rTempMath4 := rEstimatedCrownWettingWidthUM / 1000.0;
(* Unrolled Taylor expansion of sin(theta_wet_rad): sin(u) = u - u^3/6 + u^5/120 *)
rTempMath5 := rEstimatedContactAngleDeg * 0.01745329; (* Radians *)
rTempMath6 := rTempMath5 - (rTempMath5 * rTempMath5 * rTempMath5 / 6.0) + (rTempMath5 * rTempMath5 * rTempMath5 * rTempMath5 * rTempMath5 / 120.0);
IF (rTempMath6 < 0.15) THEN
    rTempMath6 := 0.15; (* Prevent division by zero *)
END_IF;
rBrazeBeadMeniscusRadiusMM := rTempMath4 / (2.0 * rTempMath6);

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.4: CLOSED-LOOP SEAM TRACKING OPTICAL CORRECTIONS --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
IF bSeamTrackingLocked AND bBrazingInExecution THEN
    bSeamTrackingCorrectionsActive := TRUE;
    (* Lateral correction velocity from MPC *)
    rSeamCorrVelocityLateralX := rMPC_LateralCorrVelocityOptimal;
    (* Vertical stand-off correction velocity from MPC *)
    rSeamCorrVelocityVerticalZ := rMPC_StandOffCorrVelocityOptimal;
    (* Accumulate real-time compensation displacements *)
    rCumulativeSeamLateralDispMM := rCumulativeSeamLateralDispMM + (rSeamCorrVelocityLateralX * dtScanPeriodSeconds);
    rCumulativeSeamVerticalDispMM := rCumulativeSeamVerticalDispMM + (rSeamCorrVelocityVerticalZ * dtScanPeriodSeconds);
ELSE
    bSeamTrackingCorrectionsActive := FALSE;
    rSeamCorrVelocityLateralX := 0.00;
    rSeamCorrVelocityVerticalZ := 0.00;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.5: ANTI-STICKBACK WIRE SNIP & REVERSE RETRACT MECHANICAL SEQUENCE --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Triggered when brazing executes sub-phase 6 (Crater-fill complete, wire retract & snip) *)
IF (nExecuteSubPhase = 6) THEN
    IF NOT bWireRetractCompleted THEN
        (* Step 1: High-speed reverse wire retract stroke *)
        bWireFeederForwardRunCmd     := FALSE;
        bWireFeederReverseRetractCmd := TRUE;
        rWireFeedSpeedCommandMPM     := 2.50; (* Retract speed 2.5 m/min *)
        rWireRetractDwellTimer       := rWireRetractDwellTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF (rWireRetractDwellTimer >= T#180MS) THEN
            bWireFeederReverseRetractCmd := FALSE;
            rWireFeedSpeedCommandMPM     := 0.00;
            bWireRetractCompleted        := TRUE;
            rWireSnipDwellTimer          := T#0S;
        END_IF;
    ELSIF NOT bWireSnipCompleted THEN
        (* Step 2: Extend pneumatic shear cutter cylinder *)
        bWireSnipSolenoidCmd := TRUE;
        rWireSnipDwellTimer  := rWireSnipDwellTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF (rWireSnipDwellTimer >= T#250MS) THEN
            bWireSnipSolenoidCmd := FALSE; (* Retract snip blade *)
            bWireSnipCompleted   := TRUE;
        END_IF;
    END_IF;
ELSE
    (* Reset sequence flags when outside subphase 6 *)
    bWireRetractCompleted := FALSE;
    bWireSnipCompleted    := FALSE;
    rWireRetractDwellTimer:= T#0S;
    rWireSnipDwellTimer   := T#0S;
    IF NOT bWireSnipManualTrigger THEN
        bWireSnipSolenoidCmd := FALSE;
    ELSE
        bWireSnipSolenoidCmd := TRUE;
    END_IF;
END_IF;
(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.6: DYNAMIC 250 Hz GALVO SCANNER OSCILLATION & PATTERN GENERATOR --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(*
   Dynamic 2-Axis Galvanometer Mirror Beam Oscillation (Wobble) at 250.0 Hz:
     - Transverse oscillation across roof seam ditch distributes laser energy across roof and side panels.
     - Longitudinal wobble along seam travel modulates energy density at CuSi3 wire melting meniscus.
     - Discrete phase update: phi[k+1] = MOD(phi[k] + omega * dt, 2*pi)
         where omega = 2 * pi * 250.0 = 1570.7963 rad/s. For dt = 0.001 s, delta_phi = 1.5707963 rad.
     - Unrolled 5th-order Taylor series sine/cosine for deterministic floating-point PLC execution:
         sin(u) = u - u^3/6 + u^5/120
         cos(u) = 1 - u^2/2 + u^4/24
*)
IF bGalvoScannerEnableCmd AND bBrazingInExecution THEN
    bGalvoScannerActive := TRUE;
    (* Accumulate running phase angle of 250 Hz oscillation *)
    rGalvoPhaseAccumulatorRad := rGalvoPhaseAccumulatorRad + (rGalvoAngularFrequencyOmega * dtScanPeriodSeconds);
    WHILE rGalvoPhaseAccumulatorRad >= 6.2831853 DO
        rGalvoPhaseAccumulatorRad := rGalvoPhaseAccumulatorRad - 6.2831853;
    END_WHILE;
    rGalvoDynamicOscillationPhaseRad := rGalvoPhaseAccumulatorRad;

    (* Range reduction for Taylor series: normalize to [-pi, +pi] *)
    IF rGalvoPhaseAccumulatorRad > 3.14159265 THEN
        rTempMath1 := rGalvoPhaseAccumulatorRad - 6.2831853;
    ELSE
        rTempMath1 := rGalvoPhaseAccumulatorRad;
    END_IF;

    (* Unrolled 5th-order Taylor Series Sine *)
    rGalvoSinPhase := rTempMath1 - (rTempMath1 * rTempMath1 * rTempMath1 / 6.0) + (rTempMath1 * rTempMath1 * rTempMath1 * rTempMath1 * rTempMath1 / 120.0);
    (* Unrolled 4th-order Taylor Series Cosine *)
    rGalvoCosPhase := 1.0 - (rTempMath1 * rTempMath1 / 2.0) + (rTempMath1 * rTempMath1 * rTempMath1 * rTempMath1 / 24.0);
    (* Double-angle sine for figure-8 pattern: sin(2*phi) = 2*sin(phi)*cos(phi) *)
    rGalvoSin2Phase := 2.0 * rGalvoSinPhase * rGalvoCosPhase;

    (* Select oscillation trajectory pattern *)
    CASE nGalvoOscillationPattern OF
        1: (* Pattern 1: Transverse Linear Oscillation (Perpendicular to roof ditch) *)
            rGalvoInstantaneousPositionX_MM := rGalvoOscillationAmpTransverseMM * rGalvoSinPhase;
            rGalvoInstantaneousPositionY_MM := 0.0;

        2: (* Pattern 2: Circular Wobble Trajectory *)
            rGalvoInstantaneousPositionX_MM := rGalvoOscillationAmpTransverseMM * rGalvoSinPhase;
            rGalvoInstantaneousPositionY_MM := rGalvoOscillationAmpLongitudinalMM * rGalvoCosPhase;

        3: (* Pattern 3: Lemniscate of Gerono (Figure-8 Pattern) *)
            rGalvoInstantaneousPositionX_MM := rGalvoOscillationAmpTransverseMM * rGalvoSinPhase;
            rGalvoInstantaneousPositionY_MM := rGalvoOscillationAmpLongitudinalMM * rGalvoSin2Phase;

        ELSE
            (* Default fallback: Transverse oscillation *)
            rGalvoInstantaneousPositionX_MM := rGalvoOscillationAmpTransverseMM * rGalvoSinPhase;
            rGalvoInstantaneousPositionY_MM := 0.0;
    END_CASE;

    (* Scale physical deflection position to galvanometer servo DAC command voltage [-10.0..+10.0 V] *)
    (* Scale factor: 2.50 mm deflection corresponds to 10.0 V DAC drive *)
    rGalvoMirrorX_CommandVoltageV := (rGalvoInstantaneousPositionX_MM / 2.50) * 10.0;
    rGalvoMirrorY_CommandVoltageV := (rGalvoInstantaneousPositionY_MM / 2.50) * 10.0;
    IF rGalvoMirrorX_CommandVoltageV < -10.0 THEN rGalvoMirrorX_CommandVoltageV := -10.0; END_IF;
    IF rGalvoMirrorX_CommandVoltageV > 10.0 THEN rGalvoMirrorX_CommandVoltageV := 10.0; END_IF;
    IF rGalvoMirrorY_CommandVoltageV < -10.0 THEN rGalvoMirrorY_CommandVoltageV := -10.0; END_IF;
    IF rGalvoMirrorY_CommandVoltageV > 10.0 THEN rGalvoMirrorY_CommandVoltageV := 10.0; END_IF;
ELSE
    bGalvoScannerActive := FALSE;
    rGalvoInstantaneousPositionX_MM := 0.0;
    rGalvoInstantaneousPositionY_MM := 0.0;
    rGalvoMirrorX_CommandVoltageV := 0.0;
    rGalvoMirrorY_CommandVoltageV := 0.0;
    rGalvoPhaseAccumulatorRad := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.7: IN-LINE PYROMETER LASER POWER CLOSED-LOOP REGULATOR --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(*
   Closed-loop feedback control of molten braze pool surface temperature:
     - Two-color coaxial IR pyrometer samples liquid CuSi3 puddle temperature T_pool.
     - Target setpoint rPyrometerTargetTempDegC = 1080.0 deg C.
     - Temperature error: e_T = T_target - T_actual.
     - Proportional term: P = Kp * e_T.
     - Integral term: I[k] = I[k-1] + Ki * e_T * dt with anti-windup clamping.
     - Derivative term: D = Kd * (e_T - e_prev) / dt with first-order low-pass filter.
     - Power trim command rPyrometerLaserPowerTrimKW applied to laser power output.
*)
IF bPyrometerClosedLoopControlEnable AND bBrazingInExecution THEN
    rPyrometerTempErrorDegC := rPyrometerTargetTempDegC - rBrazePoolPyrometerTempDegC;
    
    (* Proportional component *)
    rPyrometerPID_P_Term := rPyrometerPID_Kp * rPyrometerTempErrorDegC;
    
    (* Integral component with anti-windup clamping *)
    rPyrometerIntegralState := rPyrometerIntegralState + (rPyrometerPID_Ki * rPyrometerTempErrorDegC * dtScanPeriodSeconds);
    IF rPyrometerIntegralState > rPyrometerLaserPowerTrimMaxKW THEN
        rPyrometerIntegralState := rPyrometerLaserPowerTrimMaxKW;
    ELSIF rPyrometerIntegralState < -rPyrometerLaserPowerTrimMaxKW THEN
        rPyrometerIntegralState := -rPyrometerLaserPowerTrimMaxKW;
    END_IF;
    rPyrometerPID_I_Term := rPyrometerIntegralState;
    
    (* Filtered derivative component *)
    rTempMath1 := (rPyrometerTempErrorDegC - rPyrometerPrevTempErrorDegC) / dtScanPeriodSeconds;
    rPyrometerFilteredDerivative := (0.80 * rPyrometerFilteredDerivative) + (0.20 * rTempMath1);
    rPyrometerPID_D_Term := rPyrometerPID_Kd * rPyrometerFilteredDerivative;
    rPyrometerPrevTempErrorDegC := rPyrometerTempErrorDegC;
    
    (* Total power trim summation *)
    rPyrometerLaserPowerTrimKW := rPyrometerPID_P_Term + rPyrometerPID_I_Term + rPyrometerPID_D_Term;
    IF rPyrometerLaserPowerTrimKW > rPyrometerLaserPowerTrimMaxKW THEN
        rPyrometerLaserPowerTrimKW := rPyrometerLaserPowerTrimMaxKW;
    ELSIF rPyrometerLaserPowerTrimKW < -rPyrometerLaserPowerTrimMaxKW THEN
        rPyrometerLaserPowerTrimKW := -rPyrometerLaserPowerTrimMaxKW;
    END_IF;
    
    (* Apply trim to commanded total laser power *)
    rLaserPowerAnalogCommandTotal := rLaserPowerAnalogCommandTotal + rPyrometerLaserPowerTrimKW;
    IF rLaserPowerAnalogCommandTotal < 0.20 THEN
        rLaserPowerAnalogCommandTotal := 0.20; (* Keep minimum simmer *)
    ELSIF rLaserPowerAnalogCommandTotal > 4.00 THEN
        rLaserPowerAnalogCommandTotal := 4.00; (* Laser source hardware limit *)
    END_IF;
ELSE
    rPyrometerTempErrorDegC := 0.0;
    rPyrometerPID_P_Term := 0.0;
    rPyrometerPID_I_Term := 0.0;
    rPyrometerPID_D_Term := 0.0;
    rPyrometerLaserPowerTrimKW := 0.0;
    rPyrometerIntegralState := 0.0;
    rPyrometerFilteredDerivative := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.8: ENCLOSURE NEGATIVE DIFFERENTIAL PRESSURE CONTAINMENT OBSERVER --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(*
   Safety enclosure negative pressure monitoring prevents hazardous zinc fume leakage:
     - Nominal operating window: -25.0 Pa to -80.0 Pa relative to atmosphere.
     - Low-Low containment breach limit: rEnclosurePressureLL_TripLimitPa = -15.0 Pa.
     - First-order digital low-pass filtering: P_filt = 0.90 * P_filt + 0.10 * P_raw.
     - Persistent loss of negative pressure (> 500 ms) trips containment loss alarm.
*)
rEnclosurePressureFilteredPa := (0.90 * rEnclosurePressureFilteredPa) + (0.10 * rEnclosureDifferentialPressurePa);
IF rEnclosurePressureFilteredPa <= -20.0 THEN
    bEnclosureNegativePressureOK := TRUE;
    bEnclosureContainmentLossAlarm := FALSE;
    tEnclosurePressureDiscrepancyTimer := T#0S;
ELSE
    bEnclosureNegativePressureOK := FALSE;
    IF bZincFumeExhaustBoosterFanCmd THEN
        tEnclosurePressureDiscrepancyTimer := tEnclosurePressureDiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        IF tEnclosurePressureDiscrepancyTimer >= T#500MS THEN
            bEnclosureContainmentLossAlarm := TRUE;
        END_IF;
    ELSE
        tEnclosurePressureDiscrepancyTimer := T#0S;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* --- 4.9: DUAL-CAPSTAN WIRE FEED FORWARD LEAD-LAG ACCELERATION COMPENSATOR --- *)
(* ------------------------------------------------------------------------------------------------------------------------ *)
(*
   Dynamic lead-lag feed-forward compensation for robot TCP velocity transients:
     - Lead time constant T_lead = 0.080 s, Lag time constant T_lag = 0.020 s.
     - Discrete state: x_ff[k] = (1 - dt/T_lag) * x_ff[k-1] + (dt/T_lag) * v_tcp[k].
     - Dynamic trim: delta_v = (T_lead / T_lag) * (v_tcp[k] - x_ff[k]).
     - Filler alloy density compensation:
         CuSi3 (index 1): density 8.5 g/cm^3, factor = 1.000
         CuAl8 (index 2): density 7.8 g/cm^3, factor = 0.920 (lower mass deposition required)
*)
IF bDualCapstanFeedForwardEnable AND (rRobotTCPVelocityActual > 0.05) THEN
    (* Discrete lag state update *)
    rTempMath1 := dtScanPeriodSeconds / 0.020; (* dt / T_lag *)
    rDualCapstanFeedForwardState := ((1.0 - rTempMath1) * rDualCapstanFeedForwardState) + (rTempMath1 * rRobotTCPVelocityActual);
    
    (* Lead acceleration dynamic trim *)
    rTempMath2 := (0.080 / 0.020) * (rRobotTCPVelocityActual - rDualCapstanFeedForwardState);
    
    (* Alloy density compensation factor *)
    IF nFillerWireAlloyType = 2 THEN
        rTempMath3 := 0.920; (* CuAl8 lighter alloy *)
    ELSE
        rTempMath3 := 1.000; (* CuSi3 standard wire *)
    END_IF;
    
    rDualCapstanFeedForwardSpeedTrimMPM := rTempMath2 * rTempMath3 * 60.0; (* Convert to m/min *)
    IF rDualCapstanFeedForwardSpeedTrimMPM > 0.85 THEN
        rDualCapstanFeedForwardSpeedTrimMPM := 0.85;
    ELSIF rDualCapstanFeedForwardSpeedTrimMPM < -0.85 THEN
        rDualCapstanFeedForwardSpeedTrimMPM := -0.85;
    END_IF;
    
    (* Apply feed-forward trim to commanded wire feed speed *)
    rWireFeedSpeedCommandMPM := rWireFeedSpeedCommandMPM + rDualCapstanFeedForwardSpeedTrimMPM;
    IF rWireFeedSpeedCommandMPM < 0.0 THEN
        rWireFeedSpeedCommandMPM := 0.0;
    ELSIF rWireFeedSpeedCommandMPM > 6.50 THEN
        rWireFeedSpeedCommandMPM := 6.50;
    END_IF;
    rWireFeedSpeedCommandMMPS := (rWireFeedSpeedCommandMPM * 1000.0) / 60.0;
ELSE
    rDualCapstanFeedForwardSpeedTrimMPM := 0.0;
    rDualCapstanFeedForwardState := rRobotTCPVelocityActual;
END_IF;


(* ======================================================================================================================== *)
(* === PHASE 5: 16/17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE === *)
(* ======================================================================================================================== *)
(*
   ANSI/ISA-TR88.00.02 (PackML) Machine State Architecture for BIW Roof Laser Brazing:
     State  1: Cleared       - Initial power-on clean state prior to configuration
     State  2: Stopped       - Safe quiescent stopped state, waiting for Reset
     State  3: Starting      - Optical sensor warmup, gas pre-charge, wire feeder pre-tension
     State  4: Idle          - Ready for start cycle command from cell supervisor
     State  5: Suspended     - Station suspended due to downstream transfer delay or starvation
     State  6: Execute       - Active roof ditch brazing sequence (9 deterministic sub-phases)
     State  7: Stopping      - Controlled ramp-down of laser, wire feed, and gas flow
     State  8: Aborting      - Fast hardware shutdown upon process anomaly
     State  9: Aborted       - Quiescent aborted state awaiting operator fault clearance
     State 10: Holding       - Controlled pause ramp-down without process abort
     State 11: Held          - Quiescent held state preserving seam coordinate registration
     State 12: Unholding     - Controlled re-acceleration to active brazing parameters
     State 13: Suspending    - Controlled entry into suspended state
     State 14: Unsuspending  - Resumption from suspended state back to execute
     State 15: Resetting     - System homing, wire snip clearance, alarm qualification
     State 16: Completing    - Post-weld crater fill, wire cut, seam data logging
     State 17: Complete      - All seams on current BIW roof completed successfully
*)

(* PackML State Dwell Timer and Edge Evaluation *)
IF nPackMLStateCurrent <> nPackMLStatePrevious THEN
    bPackMLStateFirstScan := TRUE;
    tPackMLStateTimer := T#0S;
    nPackMLStatePrevious := nPackMLStateCurrent;
ELSE
    bPackMLStateFirstScan := FALSE;
    tPackMLStateTimer := tPackMLStateTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
END_IF;
tStateElapsedTime := tPackMLStateTimer;

(* Master Safety Trip Transition Override to Aborting *)
IF bLaserSafetyInterlockTripped OR bEmergencyStopCmd OR bSafetyDiscrepancyError THEN
    IF nPackMLStateCurrent <> 8 AND nPackMLStateCurrent <> 9 THEN
        nPackMLStateCurrent := 8; (* Force Immediate ABORTING *)
        nExecuteSubPhase := 0;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeedMotorEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bWireFeederReverseRetractCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rLaserPowerCoreCommand := 0.0;
        rLaserPowerRingPreheatCommand := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rWireFeedSpeedCommandMMPS := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
    END_IF;
END_IF;

CASE nPackMLStateCurrent OF

    1: (* ==================== STATE 1: CLEARED ==================== *)
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeedMotorEnableCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        bZincFumeExhaustBoosterFanCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        IF bEnableSystem AND NOT bSystemFaulted THEN
            nPackMLStateCurrent := 2; (* Transition to STOPPED *)
        END_IF;

    2: (* ==================== STATE 2: STOPPED ==================== *)
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeedMotorEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bWireFeederReverseRetractCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF bResetFaultCmd AND bEnableSystem AND NOT bLaserSafetyInterlockTripped THEN
            nPackMLStateCurrent := 15; (* Transition to RESETTING *)
        END_IF;

    15: (* ==================== STATE 15: RESETTING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bZincFumeExhaustBoosterFanCmd := TRUE;
        bOpticsCrossjetAirKnifeSolenoidCmd := TRUE;
        (* Verify wire cutter cylinder retracted *)
        IF NOT bWireSnipCylinderRetractedChA OR NOT bWireSnipCylinderRetractedChB THEN
            bWireSnipSolenoidCmd := FALSE; (* Retract command *)
        END_IF;
        (* Reset accumulated seam length and displacement offsets *)
        rSeamLengthTraversedMM := 0.0;
        rCumulativeSeamLateralDispMM := 0.0;
        rCumulativeSeamVerticalDispMM := 0.0;
        rLaserEnergyTotalAccumulated := 0.0;
        rTotalCycleTimeActual := 0.0;
        bCycleCompleteSignal := FALSE;
        (* Once dwell expires and safety is healthy, go to IDLE *)
        IF tPackMLStateTimer >= T#1500MS THEN
            IF bSafetySystemHealthy AND NOT bSystemFaulted THEN
                nPackMLStateCurrent := 4; (* Transition to IDLE *)
            ELSE
                nPackMLStateCurrent := 2; (* Return to STOPPED on fault *)
            END_IF;
        END_IF;

    4: (* ==================== STATE 4: IDLE ==================== *)
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeedMotorEnableCmd := TRUE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        bLaserPilotBeamEnableCmd := TRUE; (* Aiming beam on for alignment *)
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF bStartCycleCmd AND bEnableSystem AND bFixtureRoofClampedChA AND bFixtureRoofClampedChB THEN
            nPackMLStateCurrent := 3; (* Transition to STARTING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7; (* Transition to STOPPING *)
        END_IF;

    3: (* ==================== STATE 3: STARTING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bZincFumeExhaustBoosterFanCmd := TRUE;
        bOpticsCrossjetAirKnifeSolenoidCmd := TRUE;
        bShieldingGasMainSolenoidCmd := TRUE;
        bLaserSafetyShutterOpenCmd := TRUE; (* Open shutter early *)
        bWireFeedMotorEnableCmd := TRUE;
        nExecuteSubPhase := 0;
        tSubPhaseTimer := T#0S;
        IF tPackMLStateTimer >= tGasPreFlowTime THEN
            IF bShieldingGasChA_HealthOK AND (rShieldingGasFlowVotedLPM >= 12.0) THEN
                nPackMLStateCurrent := 6; (* Transition to EXECUTE *)
            END_IF;
        END_IF;
        IF bStopCycleCmd THEN
            nPackMLStateCurrent := 7; (* Transition to STOPPING *)
        END_IF;

    6: (* ==================== STATE 6: EXECUTE ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := TRUE;
        bZincFumeExhaustBoosterFanCmd := TRUE;
        bOpticsCrossjetAirKnifeSolenoidCmd := TRUE;
        bShieldingGasMainSolenoidCmd := TRUE;
        bLaserSafetyShutterOpenCmd := TRUE;
        bWireFeedMotorEnableCmd := TRUE;
        nActiveStepInState := nExecuteSubPhase;
        tSubPhaseTimer := tSubPhaseTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
        rTotalCycleTimeActual := rTotalCycleTimeActual + dtScanPeriodSeconds;

        CASE nExecuteSubPhase OF
            0: (* SubPhase 0: Robot TCP Position & Clamping Verification *)
                bLaserEmissionEnableCmd := FALSE;
                bWireFeederForwardRunCmd := FALSE;
                rLaserPowerAnalogCommandTotal := 0.0;
                rWireFeedSpeedCommandMPM := 0.0;
                IF bRobotAtSeamStartPosition AND bFixtureRoofClampedChA AND bFixtureRoofClampedChB THEN
                    nExecuteSubPhase := 1;
                    tSubPhaseTimer := T#0S;
                END_IF;

            1: (* SubPhase 1: Pre-Flow Gas & Optical Profile Pre-Search *)
                bLaserEmissionEnableCmd := FALSE;
                bWireFeederForwardRunCmd := FALSE;
                bLaserPilotBeamEnableCmd := TRUE;
                IF tSubPhaseTimer >= tGasPreFlowTime THEN
                    IF bSeamTrackingProfileValid THEN
                        nExecuteSubPhase := 2;
                        tSubPhaseTimer := T#0S;
                    END_IF;
                END_IF;

            2: (* SubPhase 2: Seam Profile Acquisition & 3D Groove Alignment *)
                bLaserEmissionEnableCmd := FALSE;
                bWireFeederForwardRunCmd := FALSE;
                bSeamTrackingCorrectionsActive := TRUE;
                (* Engage tracking corrections to center optics over roof groove *)
                rSeamCorrVelocityLateralX := -0.85 * rSeamGapCenterOffsetRaw_X;
                rSeamCorrVelocityVerticalZ := -0.85 * rSeamStandOffDistanceRaw_Z;
                IF (ABS(rSeamGapCenterOffsetRaw_X) <= 0.15) AND (ABS(rSeamStandOffDistanceRaw_Z) <= 0.20) THEN
                    nExecuteSubPhase := 3;
                    tSubPhaseTimer := T#0S;
                END_IF;

            3: (* SubPhase 3: Zinc Outgassing Annular Ring Preheat Ignition *)
                bLaserEmissionEnableCmd := TRUE;
                bWireFeederForwardRunCmd := FALSE;
                (* Fire annular 980 nm beam to vaporize surface zinc ahead of wire touch *)
                rLaserPowerRingPreheatCommand := 1.25; (* 1.25 kW ring power *)
                rLaserPowerCoreCommand := 0.20;        (* Low simmer core power *)
                rLaserPowerAnalogCommandTotal := rLaserPowerRingPreheatCommand + rLaserPowerCoreCommand;
                bWireTouchSenseCircuitEnableCmd := TRUE;
                IF tSubPhaseTimer >= T#120MS THEN
                    nExecuteSubPhase := 4;
                    tSubPhaseTimer := T#0S;
                END_IF;

            4: (* SubPhase 4: Wire Touch-Sense & Arc/Melt Ignition Dwell *)
                bLaserEmissionEnableCmd := TRUE;
                bWireFeederForwardRunCmd := TRUE;
                (* Wire inching at low ignition feed rate *)
                rWireFeedSpeedCommandMPM := 0.85;
                rWireFeedSpeedCommandMMPS := (rWireFeedSpeedCommandMPM * 1000.0) / 60.0;
                rLaserPowerCoreCommand := 1.65;
                rLaserPowerRingPreheatCommand := 1.10;
                rLaserPowerAnalogCommandTotal := rLaserPowerCoreCommand + rLaserPowerRingPreheatCommand;
                IF bWireTipTouchSenseCircuitActive OR (tSubPhaseTimer >= tWireIgnitionDwellTime) THEN
                    bWireTouchSenseCircuitEnableCmd := FALSE;
                    nExecuteSubPhase := 5; (* Advance to full closed-loop brazing *)
                    tSubPhaseTimer := T#0S;
                END_IF;

            5: (* SubPhase 5: High-Speed Closed-Loop Multi-Wavelength Brazing with MPC *)
                bLaserEmissionEnableCmd := TRUE;
                bWireFeederForwardRunCmd := TRUE;
                bSeamTrackingCorrectionsActive := TRUE;
                (* Apply MPC optimal control solutions *)
                rLaserPowerAnalogCommandTotal := rMPC_LaserPowerOptimalKW;
                rLaserPowerCoreCommand := rLaserPowerAnalogCommandTotal * (1.0 - rLaserRingPowerRatioTarget);
                rLaserPowerRingPreheatCommand := rLaserPowerAnalogCommandTotal * rLaserRingPowerRatioTarget;
                rWireFeedSpeedCommandMPM := rMPC_WireFeedSpeedOptimalMPM;
                rWireFeedSpeedCommandMMPS := (rWireFeedSpeedCommandMPM * 1000.0) / 60.0;
                rSeamCorrVelocityLateralX := rMPC_LateralCorrVelocityOptimal;
                rSeamCorrVelocityVerticalZ := rMPC_StandOffCorrVelocityOptimal;
                (* Accumulate traversed seam length based on robot TCP velocity *)
                rSeamLengthTraversedMM := rSeamLengthTraversedMM + (rRobotTCPVelocityActual * 1000.0 * dtScanPeriodSeconds);
                rLaserEnergyTotalAccumulated := rLaserEnergyTotalAccumulated + (rLaserPowerAnalogCommandTotal * dtScanPeriodSeconds);
                (* Check if nominal BIW roof ditch seam length reached or robot indicates seam end *)
                IF (rSeamLengthTraversedMM >= rProgrammedSeamLengthMM) OR bRobotSeamEndReached THEN
                    nExecuteSubPhase := 6; (* Advance to crater fill *)
                    tSubPhaseTimer := T#0S;
                END_IF;

            6: (* SubPhase 6: Seam Tail Crater-Fill Downslope *)
                bLaserEmissionEnableCmd := TRUE;
                bWireFeederForwardRunCmd := TRUE;
                (* Downslope laser power and wire feed to avoid end crater piping *)
                IF tSubPhaseTimer < tCraterFillDownslopeTime THEN
                    rTempMath1 := 1.0 - (TIME_TO_REAL(tSubPhaseTimer) / TIME_TO_REAL(tCraterFillDownslopeTime));
                    IF rTempMath1 < 0.0 THEN rTempMath1 := 0.0; END_IF;
                    rLaserPowerAnalogCommandTotal := rMPC_LaserPowerOptimalKW * rTempMath1;
                    rLaserPowerCoreCommand := rLaserPowerAnalogCommandTotal * 0.70;
                    rLaserPowerRingPreheatCommand := rLaserPowerAnalogCommandTotal * 0.30;
                    rWireFeedSpeedCommandMPM := rMPC_WireFeedSpeedOptimalMPM * rTempMath1;
                    rWireFeedSpeedCommandMMPS := (rWireFeedSpeedCommandMPM * 1000.0) / 60.0;
                ELSE
                    rLaserPowerAnalogCommandTotal := 0.0;
                    rLaserPowerCoreCommand := 0.0;
                    rLaserPowerRingPreheatCommand := 0.0;
                    rWireFeedSpeedCommandMPM := 0.0;
                    rWireFeedSpeedCommandMMPS := 0.0;
                    bLaserEmissionEnableCmd := FALSE;
                    bWireFeederForwardRunCmd := FALSE;
                    nExecuteSubPhase := 7; (* Advance to wire retract and snip *)
                    tSubPhaseTimer := T#0S;
                END_IF;

            7: (* SubPhase 7: Anti-Stickback Wire Retract & Pneumatic Snip *)
                bLaserEmissionEnableCmd := FALSE;
                bSeamTrackingCorrectionsActive := FALSE;
                rSeamCorrVelocityLateralX := 0.0;
                rSeamCorrVelocityVerticalZ := 0.0;
                IF tSubPhaseTimer < T#80MS THEN
                    (* Step 7.1: High-speed reverse retract to break molten bridge *)
                    bWireFeederReverseRetractCmd := TRUE;
                    bWireFeederForwardRunCmd := FALSE;
                    rWireFeedSpeedCommandMPM := -2.50;
                    rWireFeedSpeedCommandMMPS := -41.67;
                    bWireSnipSolenoidCmd := FALSE;
                ELSIF tSubPhaseTimer < T#350MS THEN
                    (* Step 7.2: Stop retract and fire pneumatic wire shear cutter *)
                    bWireFeederReverseRetractCmd := FALSE;
                    rWireFeedSpeedCommandMPM := 0.0;
                    rWireFeedSpeedCommandMMPS := 0.0;
                    bWireSnipSolenoidCmd := TRUE;
                ELSIF tSubPhaseTimer < T#650MS THEN
                    (* Step 7.3: Retract pneumatic wire shear cylinder *)
                    bWireSnipSolenoidCmd := FALSE;
                ELSE
                    nExecuteSubPhase := 8; (* Advance to gas post-flow *)
                    tSubPhaseTimer := T#0S;
                END_IF;

            8: (* SubPhase 8: Shielding Gas Post-Flow Purge & Seam Transition *)
                bLaserEmissionEnableCmd := FALSE;
                bWireFeederForwardRunCmd := FALSE;
                bWireFeederReverseRetractCmd := FALSE;
                rLaserPowerAnalogCommandTotal := 0.0;
                rWireFeedSpeedCommandMPM := 0.0;
                bShieldingGasMainSolenoidCmd := TRUE;
                IF tSubPhaseTimer >= tGasPostFlowTime THEN
                    bShieldingGasMainSolenoidCmd := FALSE;
                    nPackMLStateCurrent := 16; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

        (* Supervisory hold/suspend/stop transitions while in Execute *)
        IF bHoldCmd THEN
            nPackMLStateCurrent := 10; (* Transition to HOLDING *)
        ELSIF bSuspendCmd THEN
            nPackMLStateCurrent := 13; (* Transition to SUSPENDING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7;  (* Transition to STOPPING *)
        END_IF;

    10: (* ==================== STATE 10: HOLDING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        (* Ramp down laser and wire feed *)
        rLaserPowerAnalogCommandTotal := rLaserPowerAnalogCommandTotal * 0.85;
        rWireFeedSpeedCommandMPM := rWireFeedSpeedCommandMPM * 0.85;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF (rLaserPowerAnalogCommandTotal <= 0.05) OR (tPackMLStateTimer >= T#250MS) THEN
            bLaserEmissionEnableCmd := FALSE;
            bWireFeederForwardRunCmd := FALSE;
            rLaserPowerAnalogCommandTotal := 0.0;
            rWireFeedSpeedCommandMPM := 0.0;
            nPackMLStateCurrent := 11; (* Transition to HELD *)
        END_IF;

    11: (* ==================== STATE 11: HELD ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF bUnholdCmd THEN
            nPackMLStateCurrent := 12; (* Transition to UNHOLDING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7;  (* Transition to STOPPING *)
        END_IF;

    12: (* ==================== STATE 12: UNHOLDING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bShieldingGasMainSolenoidCmd := TRUE;
        bOpticsCrossjetAirKnifeSolenoidCmd := TRUE;
        IF tPackMLStateTimer >= T#500MS THEN
            nPackMLStateCurrent := 6; (* Resume EXECUTE at current subphase *)
        END_IF;

    13: (* ==================== STATE 13: SUSPENDING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF tPackMLStateTimer >= T#300MS THEN
            nPackMLStateCurrent := 5; (* Transition to SUSPENDED *)
        END_IF;

    5: (* ==================== STATE 5: SUSPENDED ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        IF bUnsuspendCmd THEN
            nPackMLStateCurrent := 14; (* Transition to UNSUSPENDING *)
        ELSIF bStopCycleCmd THEN
            nPackMLStateCurrent := 7;  (* Transition to STOPPING *)
        END_IF;

    14: (* ==================== STATE 14: UNSUSPENDING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bShieldingGasMainSolenoidCmd := TRUE;
        bOpticsCrossjetAirKnifeSolenoidCmd := TRUE;
        IF tPackMLStateTimer >= T#500MS THEN
            nPackMLStateCurrent := 6; (* Resume EXECUTE *)
        END_IF;

    16: (* ==================== STATE 16: COMPLETING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bWireFeederReverseRetractCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF tPackMLStateTimer >= T#1000MS THEN
            nPackMLStateCurrent := 17; (* Transition to COMPLETE *)
        END_IF;

    17: (* ==================== STATE 17: COMPLETE ==================== *)
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        bCycleCompleteSignal := TRUE;
        IF bResetFaultCmd OR (tPackMLStateTimer >= T#2000MS) THEN
            nPackMLStateCurrent := 15; (* Transition to RESETTING *)
        END_IF;

    7: (* ==================== STATE 7: STOPPING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bWireFeederReverseRetractCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF tPackMLStateTimer >= T#1000MS THEN
            nPackMLStateCurrent := 2; (* Transition to STOPPED *)
        END_IF;

    8: (* ==================== STATE 8: ABORTING ==================== *)
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bLaserPilotBeamEnableCmd := FALSE;
        bWireFeedMotorEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bWireFeederReverseRetractCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        bWireSnipSolenoidCmd := FALSE;
        bWireTouchSenseCircuitEnableCmd := FALSE;
        bSeamTrackingCorrectionsActive := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rLaserPowerCoreCommand := 0.0;
        rLaserPowerRingPreheatCommand := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rWireFeedSpeedCommandMMPS := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF tPackMLStateTimer >= T#500MS THEN
            nPackMLStateCurrent := 9; (* Transition to ABORTED *)
        END_IF;

    9: (* ==================== STATE 9: ABORTED ==================== *)
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        bBrazingInExecution := FALSE;
        bLaserEmissionEnableCmd := FALSE;
        bLaserSafetyShutterOpenCmd := FALSE;
        bLaserPilotBeamEnableCmd := FALSE;
        bWireFeedMotorEnableCmd := FALSE;
        bWireFeederForwardRunCmd := FALSE;
        bWireFeederReverseRetractCmd := FALSE;
        bShieldingGasMainSolenoidCmd := FALSE;
        bOpticsCrossjetAirKnifeSolenoidCmd := FALSE;
        rLaserPowerAnalogCommandTotal := 0.0;
        rWireFeedSpeedCommandMPM := 0.0;
        rSeamCorrVelocityLateralX := 0.0;
        rSeamCorrVelocityVerticalZ := 0.0;
        IF bResetFaultCmd AND NOT bLaserSafetyInterlockTripped AND NOT bEmergencyStopCmd THEN
            nPackMLStateCurrent := 1; (* Transition to CLEARED *)
        END_IF;

    ELSE
        (* Unknown state fallback to ABORTING *)
        nPackMLStateCurrent := 8;
END_CASE;

(* Linear Scaler: Analog Voltage Command to Laser Power Supply [0.0..10.0 V] *)
rLaserPowerAnalogVoltageCmd := (rLaserPowerAnalogCommandTotal / 4.0) * 10.0;
IF rLaserPowerAnalogVoltageCmd < 0.0 THEN
    rLaserPowerAnalogVoltageCmd := 0.0;
ELSIF rLaserPowerAnalogVoltageCmd > 10.0 THEN
    rLaserPowerAnalogVoltageCmd := 10.0;
END_IF;


(* ======================================================================================================================== *)
(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)
(* ======================================================================================================================== *)
(*
   ANSI/ISA-18.2 Alarm Management Architecture across 28 Cyber-Physical Process Points:
     - Tier 1: Diagnostic / Predictive Advisory (Priority 1) - Maintenance logging, zero cycle interruption
     - Tier 2: Low Process Warning (Priority 2) - Out-of-spec trend notification on HMI
     - Tier 3: Medium Process Warning (Priority 3) - Slew rate limiting, auto-correction trim
     - Tier 4: High Process Alarm (Priority 4) - Controlled PackML stop at end of current roof seam
     - Tier 5: Emergency Trip Fault (Priority 5) - Immediate PackML Abort, laser de-energization, STO trip
   All analog trip boundaries incorporate symmetric hysteresis deadbands to prevent trip chattering.
   All digital/switch trips incorporate on-delay debounce filter timers.
*)

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 01: ALM_01_SHUTTER_DISCREPANCY - Priority 5 *)
(* Designation: Laser Optical Shutter Discrepancy Fault *)
(* Rationale: Mechanical shutter feedback disagrees with open command or dual-channel feedback discrepancy *)
nAlarm01_PriorityLevel := 5;
tAlarm01_DebouncePreset := T#60MS;
bAlarm01_ConditionActive := (bLaserSafetyShutterOpenCmd AND (NOT bLaserShutterOpenedFeedbackChA OR NOT bLaserShutterOpenedFeedbackChB)) OR (NOT bLaserSafetyShutterOpenCmd AND (NOT bLaserShutterClosedFeedbackChA OR NOT bLaserShutterClosedFeedbackChB));

(* On-delay Debounce Timer Logic *)
IF bAlarm01_ConditionActive THEN
    tAlarm01_DebounceTimer := tAlarm01_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm01_DebounceTimer >= tAlarm01_DebouncePreset THEN
        bAlarm01_Latched := TRUE;
    END_IF;
ELSE
    tAlarm01_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm01_ConditionActive THEN
        bAlarm01_Latched := FALSE;
        bAlarm01_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm01_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 02: ALM_02_LASER_BACK_REFLECTION_HH - Priority 5 *)
(* Designation: Laser Back-Reflection Optical Trip (High-High) *)
(* Rationale: Coaxial back-reflection photodetector exceeds safe fiber return threshold (> 400.0 W) *)
nAlarm02_PriorityLevel := 5;
tAlarm02_DebouncePreset := T#5MS;
bAlarm02_ConditionActive := (rLaserBackReflectionRaw >= 400.0);

(* On-delay Debounce Timer Logic *)
IF bAlarm02_ConditionActive THEN
    tAlarm02_DebounceTimer := tAlarm02_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm02_DebounceTimer >= tAlarm02_DebouncePreset THEN
        bAlarm02_Latched := TRUE;
    END_IF;
ELSE
    tAlarm02_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm02_ConditionActive THEN
        bAlarm02_Latched := FALSE;
        bAlarm02_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm02_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 03: ALM_03_CHILLER_WATER_FLOW_LL - Priority 5 *)
(* Designation: Laser Chiller Cooling Water Flow Low-Low Trip *)
(* Rationale: Deionized cooling water circuit volumetric flow below safety threshold (< 18.0 l/min) *)
nAlarm03_PriorityLevel := 5;
tAlarm03_DebouncePreset := T#100MS;
bAlarm03_ConditionActive := (rLaserChillerWaterFlowRate <= 18.0) AND bLaserPowerSupplyReady;

(* On-delay Debounce Timer Logic *)
IF bAlarm03_ConditionActive THEN
    tAlarm03_DebounceTimer := tAlarm03_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm03_DebounceTimer >= tAlarm03_DebouncePreset THEN
        bAlarm03_Latched := TRUE;
    END_IF;
ELSE
    tAlarm03_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm03_ConditionActive THEN
        bAlarm03_Latched := FALSE;
        bAlarm03_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm03_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 04: ALM_04_CHILLER_WATER_TEMP_HH - Priority 5 *)
(* Designation: Laser Chiller Water Temperature High-High Trip *)
(* Rationale: Resonator deionized cooling water supply temperature exceeds maximum limit (> 28.0 deg C) *)
nAlarm04_PriorityLevel := 5;
tAlarm04_DebouncePreset := T#200MS;
bAlarm04_ConditionActive := (rLaserChillerWaterTempSupply >= 28.0);

(* On-delay Debounce Timer Logic *)
IF bAlarm04_ConditionActive THEN
    tAlarm04_DebounceTimer := tAlarm04_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm04_DebounceTimer >= tAlarm04_DebouncePreset THEN
        bAlarm04_Latched := TRUE;
    END_IF;
ELSE
    tAlarm04_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm04_ConditionActive THEN
        bAlarm04_Latched := FALSE;
        bAlarm04_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm04_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 05: ALM_05_LASER_POWER_SUPPLY_FAULT - Priority 5 *)
(* Designation: Laser Power Supply / Diode Module Trip *)
(* Rationale: Laser main DC power supply not ready or diode pump module bank de-energized during cycle *)
nAlarm05_PriorityLevel := 5;
tAlarm05_DebouncePreset := T#50MS;
bAlarm05_ConditionActive := (NOT bLaserPowerSupplyReady OR NOT bLaserDiodeModulesEnabled) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm05_ConditionActive THEN
    tAlarm05_DebounceTimer := tAlarm05_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm05_DebounceTimer >= tAlarm05_DebouncePreset THEN
        bAlarm05_Latched := TRUE;
    END_IF;
ELSE
    tAlarm05_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm05_ConditionActive THEN
        bAlarm05_Latched := FALSE;
        bAlarm05_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm05_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 06: ALM_06_TMR_TRIAD1_PERSISTENT_ERR - Priority 4 *)
(* Designation: 2oo3 TMR Triad 1 (Laser Power) Persistent Discrepancy Error *)
(* Rationale: Laser optical power triple modular redundancy discrepancy timer exceeded limit (> 100 ms) *)
nAlarm06_PriorityLevel := 4;
tAlarm06_DebouncePreset := T#50MS;
bAlarm06_ConditionActive := bDiscrepancyError_Triad1;

(* On-delay Debounce Timer Logic *)
IF bAlarm06_ConditionActive THEN
    tAlarm06_DebounceTimer := tAlarm06_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm06_DebounceTimer >= tAlarm06_DebouncePreset THEN
        bAlarm06_Latched := TRUE;
    END_IF;
ELSE
    tAlarm06_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm06_ConditionActive THEN
        bAlarm06_Latched := FALSE;
        bAlarm06_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 07: ALM_07_TMR_TRIAD2_PERSISTENT_ERR - Priority 4 *)
(* Designation: 2oo3 TMR Triad 2 (Joint Gap Width) Persistent Discrepancy Error *)
(* Rationale: Optical seam tracking joint gap sensor triad discrepancy timer exceeded limit (> 100 ms) *)
nAlarm07_PriorityLevel := 4;
tAlarm07_DebouncePreset := T#50MS;
bAlarm07_ConditionActive := bDiscrepancyError_Triad2;

(* On-delay Debounce Timer Logic *)
IF bAlarm07_ConditionActive THEN
    tAlarm07_DebounceTimer := tAlarm07_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm07_DebounceTimer >= tAlarm07_DebouncePreset THEN
        bAlarm07_Latched := TRUE;
    END_IF;
ELSE
    tAlarm07_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm07_ConditionActive THEN
        bAlarm07_Latched := FALSE;
        bAlarm07_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 08: ALM_08_TMR_TRIAD3_PERSISTENT_ERR - Priority 4 *)
(* Designation: 2oo3 TMR Triad 3 (Wire Feed Speed) Persistent Discrepancy Error *)
(* Rationale: Cold-wire feed speed sensor triad discrepancy timer exceeded limit (> 100 ms) *)
nAlarm08_PriorityLevel := 4;
tAlarm08_DebouncePreset := T#50MS;
bAlarm08_ConditionActive := bDiscrepancyError_Triad3;

(* On-delay Debounce Timer Logic *)
IF bAlarm08_ConditionActive THEN
    tAlarm08_DebounceTimer := tAlarm08_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm08_DebounceTimer >= tAlarm08_DebouncePreset THEN
        bAlarm08_Latched := TRUE;
    END_IF;
ELSE
    tAlarm08_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm08_ConditionActive THEN
        bAlarm08_Latched := FALSE;
        bAlarm08_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 09: ALM_09_TMR_TRIAD4_PERSISTENT_ERR - Priority 4 *)
(* Designation: 2oo3 TMR Triad 4 (Shielding Gas Flow) Persistent Discrepancy Error *)
(* Rationale: Shielding gas delivery flow rate sensor triad discrepancy timer exceeded limit (> 100 ms) *)
nAlarm09_PriorityLevel := 4;
tAlarm09_DebouncePreset := T#50MS;
bAlarm09_ConditionActive := bDiscrepancyError_Triad4;

(* On-delay Debounce Timer Logic *)
IF bAlarm09_ConditionActive THEN
    tAlarm09_DebounceTimer := tAlarm09_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm09_DebounceTimer >= tAlarm09_DebouncePreset THEN
        bAlarm09_Latched := TRUE;
    END_IF;
ELSE
    tAlarm09_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm09_ConditionActive THEN
        bAlarm09_Latched := FALSE;
        bAlarm09_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 10: ALM_10_SHIELDING_GAS_FLOW_LL - Priority 5 *)
(* Designation: Shielding Gas (Argon) Delivery Flow Rate Low-Low Fault *)
(* Rationale: Argon gas delivery flow rate below oxidation shielding envelope threshold (< 12.0 l/min) *)
nAlarm10_PriorityLevel := 5;
tAlarm10_DebouncePreset := T#80MS;
bAlarm10_ConditionActive := (rShieldingGasFlowVotedLPM <= 12.0) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm10_ConditionActive THEN
    tAlarm10_DebounceTimer := tAlarm10_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm10_DebounceTimer >= tAlarm10_DebouncePreset THEN
        bAlarm10_Latched := TRUE;
    END_IF;
ELSE
    tAlarm10_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm10_ConditionActive THEN
        bAlarm10_Latched := FALSE;
        bAlarm10_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm10_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 11: ALM_11_SHIELDING_GAS_PRESSURE_LOW - Priority 5 *)
(* Designation: Shielding Gas Header Pressure Low Trip *)
(* Rationale: Main shielding gas supply line pressure switch open (supply pressure < 3.5 bar) *)
nAlarm11_PriorityLevel := 5;
tAlarm11_DebouncePreset := T#50MS;
bAlarm11_ConditionActive := (NOT bShieldingGasPressureSwitchChA OR NOT bShieldingGasPressureSwitchChB) AND bShieldingGasMainSolenoidCmd;

(* On-delay Debounce Timer Logic *)
IF bAlarm11_ConditionActive THEN
    tAlarm11_DebounceTimer := tAlarm11_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm11_DebounceTimer >= tAlarm11_DebouncePreset THEN
        bAlarm11_Latched := TRUE;
    END_IF;
ELSE
    tAlarm11_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm11_ConditionActive THEN
        bAlarm11_Latched := FALSE;
        bAlarm11_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm11_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 12: ALM_12_OPTICAL_TRACKING_PROFILE_LOST - Priority 4 *)
(* Designation: Optical Seam Tracking Profile Acquisition Lost *)
(* Rationale: 3D optical triangulation sensor lost valid roof ditch profilometry features during brazing *)
nAlarm12_PriorityLevel := 4;
tAlarm12_DebouncePreset := T#40MS;
bAlarm12_ConditionActive := (NOT bSeamTrackingProfileValid) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm12_ConditionActive THEN
    tAlarm12_DebounceTimer := tAlarm12_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm12_DebounceTimer >= tAlarm12_DebouncePreset THEN
        bAlarm12_Latched := TRUE;
    END_IF;
ELSE
    tAlarm12_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm12_ConditionActive THEN
        bAlarm12_Latched := FALSE;
        bAlarm12_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 13: ALM_13_SEAM_GAP_WIDTH_HH - Priority 4 *)
(* Designation: BIW Roof Ditch Joint Gap Width High-High Limit Exceeded *)
(* Rationale: Voted joint gap width exceeds permissible filler bridging tolerance (> 0.65 mm) *)
nAlarm13_PriorityLevel := 4;
tAlarm13_DebouncePreset := T#60MS;
bAlarm13_ConditionActive := (rSeamGapVotedMM >= 0.65) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm13_ConditionActive THEN
    tAlarm13_DebounceTimer := tAlarm13_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm13_DebounceTimer >= tAlarm13_DebouncePreset THEN
        bAlarm13_Latched := TRUE;
    END_IF;
ELSE
    tAlarm13_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm13_ConditionActive THEN
        bAlarm13_Latched := FALSE;
        bAlarm13_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 14: ALM_14_ROOF_SHEET_MISFIT_HH - Priority 3 *)
(* Designation: BIW Roof Sheet Misfit / Step Height High-High Limit Exceeded *)
(* Rationale: Vertical sheet misalignment between roof and side panel exceeds Class-A tolerance (> 0.50 mm) *)
nAlarm14_PriorityLevel := 3;
tAlarm14_DebouncePreset := T#80MS;
bAlarm14_ConditionActive := (ABS(rRoofSheetMisfitStepHeightMM) >= 0.50) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm14_ConditionActive THEN
    tAlarm14_DebounceTimer := tAlarm14_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm14_DebounceTimer >= tAlarm14_DebouncePreset THEN
        bAlarm14_Latched := TRUE;
    END_IF;
ELSE
    tAlarm14_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm14_ConditionActive THEN
        bAlarm14_Latched := FALSE;
        bAlarm14_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 15: ALM_15_COVER_GLASS_CONTAMINATION_H - Priority 2 *)
(* Designation: Optical Protective Cover Glass Contamination Warning (High) *)
(* Rationale: Protective cover window optical transmission attenuation exceeds maintenance threshold (> 35.0%) *)
nAlarm15_PriorityLevel := 2;
tAlarm15_DebouncePreset := T#250MS;
bAlarm15_ConditionActive := (rCoverGlassContaminationFactor >= 0.35);

(* On-delay Debounce Timer Logic *)
IF bAlarm15_ConditionActive THEN
    tAlarm15_DebounceTimer := tAlarm15_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm15_DebounceTimer >= tAlarm15_DebouncePreset THEN
        bAlarm15_Latched := TRUE;
    END_IF;
ELSE
    tAlarm15_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm15_ConditionActive THEN
        bAlarm15_Latched := FALSE;
        bAlarm15_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 16: ALM_16_OPTICS_HOUSING_TEMP_HH - Priority 4 *)
(* Designation: Brazing Head Collimator / Focus Housing Over-Temperature *)
(* Rationale: Collimator or focusing lens housing temperature exceeds thermal safe limit (> 55.0 deg C) *)
nAlarm16_PriorityLevel := 4;
tAlarm16_DebouncePreset := T#100MS;
bAlarm16_ConditionActive := (rOpticsCollimatorHousingTempDegC >= 55.0) OR (rOpticsFocusHousingTempDegC >= 55.0);

(* On-delay Debounce Timer Logic *)
IF bAlarm16_ConditionActive THEN
    tAlarm16_DebounceTimer := tAlarm16_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm16_DebounceTimer >= tAlarm16_DebouncePreset THEN
        bAlarm16_Latched := TRUE;
    END_IF;
ELSE
    tAlarm16_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm16_ConditionActive THEN
        bAlarm16_Latched := FALSE;
        bAlarm16_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 17: ALM_17_WIRE_DIFFERENTIAL_SLIP_HH - Priority 4 *)
(* Designation: Cold-Wire Push-Pull Differential Feed Slip Fault (High-High) *)
(* Rationale: Velocity differential between master push motor and slave pull motor exceeds limit (> 150.0 mm/s) *)
nAlarm17_PriorityLevel := 4;
tAlarm17_DebouncePreset := T#50MS;
bAlarm17_ConditionActive := bWireSlipAlarmTripped AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm17_ConditionActive THEN
    tAlarm17_DebounceTimer := tAlarm17_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm17_DebounceTimer >= tAlarm17_DebouncePreset THEN
        bAlarm17_Latched := TRUE;
    END_IF;
ELSE
    tAlarm17_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm17_ConditionActive THEN
        bAlarm17_Latched := FALSE;
        bAlarm17_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 18: ALM_18_WIRE_MOTOR_CURRENT_OVERLOAD - Priority 4 *)
(* Designation: Cold-Wire Feeder Servo Motor Drive Current Overload *)
(* Rationale: Push or pull servo motor current exceeds continuous torque jam rating (> 4.8 A) *)
nAlarm18_PriorityLevel := 4;
tAlarm18_DebouncePreset := T#80MS;
bAlarm18_ConditionActive := ((rWireMotorCurrentPushAmps >= 4.8) OR (rWireMotorCurrentPullAmps >= 4.8)) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm18_ConditionActive THEN
    tAlarm18_DebounceTimer := tAlarm18_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm18_DebounceTimer >= tAlarm18_DebouncePreset THEN
        bAlarm18_Latched := TRUE;
    END_IF;
ELSE
    tAlarm18_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm18_ConditionActive THEN
        bAlarm18_Latched := FALSE;
        bAlarm18_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 19: ALM_19_WIRE_SPOOL_EMPTY_FAULT - Priority 5 *)
(* Designation: CuSi3 Cold-Wire Spool Barrel Exhausted Empty Interlock Fault *)
(* Rationale: Wire spool barrel level empty sensor tripped during active cycle *)
nAlarm19_PriorityLevel := 5;
tAlarm19_DebouncePreset := T#100MS;
bAlarm19_ConditionActive := bWireSpoolEmptyFault;

(* On-delay Debounce Timer Logic *)
IF bAlarm19_ConditionActive THEN
    tAlarm19_DebounceTimer := tAlarm19_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm19_DebounceTimer >= tAlarm19_DebouncePreset THEN
        bAlarm19_Latched := TRUE;
    END_IF;
ELSE
    tAlarm19_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm19_ConditionActive THEN
        bAlarm19_Latched := FALSE;
        bAlarm19_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm19_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 20: ALM_20_WIRE_SNIP_CYLINDER_TIMEOUT - Priority 3 *)
(* Designation: Pneumatic Wire Shear Snip Cylinder Travel Timeout *)
(* Rationale: Pneumatic cutter reed switch feedback not confirmed within cycle window (> 800 ms) *)
nAlarm20_PriorityLevel := 3;
tAlarm20_DebouncePreset := T#80MS;
bAlarm20_ConditionActive := (bWireSnipSolenoidCmd AND NOT bWireSnipCylinderExtendedChA AND NOT bWireSnipCylinderExtendedChB AND (tStateElapsedTime >= T#800MS));

(* On-delay Debounce Timer Logic *)
IF bAlarm20_ConditionActive THEN
    tAlarm20_DebounceTimer := tAlarm20_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm20_DebounceTimer >= tAlarm20_DebouncePreset THEN
        bAlarm20_Latched := TRUE;
    END_IF;
ELSE
    tAlarm20_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm20_ConditionActive THEN
        bAlarm20_Latched := FALSE;
        bAlarm20_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 21: ALM_21_WETTING_CONTACT_ANGLE_HH - Priority 3 *)
(* Designation: Molten Braze Wetting Contact Angle High-High (Lack of Wetting) *)
(* Rationale: Dynamic wetting contact angle theta_wet exceeds upper boundary (> 52.0 deg), lack of bonding risk *)
nAlarm21_PriorityLevel := 3;
tAlarm21_DebouncePreset := T#120MS;
bAlarm21_ConditionActive := (rEstimatedContactAngleDeg >= 52.0) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm21_ConditionActive THEN
    tAlarm21_DebounceTimer := tAlarm21_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm21_DebounceTimer >= tAlarm21_DebouncePreset THEN
        bAlarm21_Latched := TRUE;
    END_IF;
ELSE
    tAlarm21_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm21_ConditionActive THEN
        bAlarm21_Latched := FALSE;
        bAlarm21_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 22: ALM_22_WETTING_CONTACT_ANGLE_LL - Priority 3 *)
(* Designation: Molten Braze Wetting Contact Angle Low-Low (Braze Sag / Burnthrough) *)
(* Rationale: Dynamic wetting contact angle theta_wet below lower boundary (< 18.0 deg), excessive spread risk *)
nAlarm22_PriorityLevel := 3;
tAlarm22_DebouncePreset := T#120MS;
bAlarm22_ConditionActive := (rEstimatedContactAngleDeg <= 18.0) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm22_ConditionActive THEN
    tAlarm22_DebounceTimer := tAlarm22_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm22_DebounceTimer >= tAlarm22_DebouncePreset THEN
        bAlarm22_Latched := TRUE;
    END_IF;
ELSE
    tAlarm22_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm22_ConditionActive THEN
        bAlarm22_Latched := FALSE;
        bAlarm22_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 23: ALM_23_BRAZE_POOL_TEMP_HH - Priority 4 *)
(* Designation: Braze Bead Molten Surface Temperature High-High Overheating *)
(* Rationale: IR pyrometer measured pool surface temperature exceeds CuSi3 vaporization limit (> 1220.0 deg C) *)
nAlarm23_PriorityLevel := 4;
tAlarm23_DebouncePreset := T#50MS;
bAlarm23_ConditionActive := (rBrazePoolPyrometerTempDegC >= 1220.0) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm23_ConditionActive THEN
    tAlarm23_DebounceTimer := tAlarm23_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm23_DebounceTimer >= tAlarm23_DebouncePreset THEN
        bAlarm23_Latched := TRUE;
    END_IF;
ELSE
    tAlarm23_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm23_ConditionActive THEN
        bAlarm23_Latched := FALSE;
        bAlarm23_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 24: ALM_24_ZINC_PLUME_PRESSURE_HH - Priority 4 *)
(* Designation: Zinc Outgassing Plume Vapor Cavity Pressure High-High Fault *)
(* Rationale: Clausius-Clapeyron observed zinc vapor cavity pressure exceeds blowout threshold (> 1.85 bar) *)
nAlarm24_PriorityLevel := 4;
tAlarm24_DebouncePreset := T#60MS;
bAlarm24_ConditionActive := (rEstimatedZincPlumePressureBar >= 1.85) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm24_ConditionActive THEN
    tAlarm24_DebounceTimer := tAlarm24_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm24_DebounceTimer >= tAlarm24_DebouncePreset THEN
        bAlarm24_Latched := TRUE;
    END_IF;
ELSE
    tAlarm24_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm24_ConditionActive THEN
        bAlarm24_Latched := FALSE;
        bAlarm24_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 25: ALM_25_ZINC_FUME_EXHAUST_VELOCITY_LL - Priority 5 *)
(* Designation: Zinc Fume Extraction Duct Ventilation Air Velocity Low Trip *)
(* Rationale: Exhaust hood duct air velocity below health & safety capture velocity (< 8.0 m/s) *)
nAlarm25_PriorityLevel := 5;
tAlarm25_DebouncePreset := T#150MS;
bAlarm25_ConditionActive := ((rZincFumeExhaustVelocityMPS <= 8.0) OR NOT bZincFumeExhaustAirFlowSwitchChA OR NOT bZincFumeExhaustAirFlowSwitchChB) AND bZincFumeExhaustBoosterFanCmd;

(* On-delay Debounce Timer Logic *)
IF bAlarm25_ConditionActive THEN
    tAlarm25_DebounceTimer := tAlarm25_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm25_DebounceTimer >= tAlarm25_DebouncePreset THEN
        bAlarm25_Latched := TRUE;
    END_IF;
ELSE
    tAlarm25_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm25_ConditionActive THEN
        bAlarm25_Latched := FALSE;
        bAlarm25_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm25_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 26: ALM_26_FIXTURE_CLAMP_PRESSURE_LL - Priority 5 *)
(* Designation: BIW Roof Clamping Tooling Pneumatic Supply Pressure Low Trip *)
(* Rationale: Main pneumatic clamping manifold pressure below holding force threshold (< 4.8 bar) *)
nAlarm26_PriorityLevel := 5;
tAlarm26_DebouncePreset := T#100MS;
bAlarm26_ConditionActive := ((rFixturePneumaticPressureBar <= 4.8) OR NOT bFixtureRoofClampedChA OR NOT bFixtureRoofClampedChB) AND bBrazingInExecution;

(* On-delay Debounce Timer Logic *)
IF bAlarm26_ConditionActive THEN
    tAlarm26_DebounceTimer := tAlarm26_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm26_DebounceTimer >= tAlarm26_DebouncePreset THEN
        bAlarm26_Latched := TRUE;
    END_IF;
ELSE
    tAlarm26_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm26_ConditionActive THEN
        bAlarm26_Latched := FALSE;
        bAlarm26_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm26_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 27: ALM_27_SAFETY_CIRCUIT_TRIP - Priority 5 *)
(* Designation: Safety Instrumented System (SIS) Cat 4 Interlock Trip *)
(* Rationale: Emergency stop pushbutton pressed, enclosure safety gate opened, or safety discrepancy detected *)
nAlarm27_PriorityLevel := 5;
tAlarm27_DebouncePreset := T#10MS;
bAlarm27_ConditionActive := bLaserSafetyInterlockTripped OR bEmergencyStopCmd OR bSafetyDiscrepancyError;

(* On-delay Debounce Timer Logic *)
IF bAlarm27_ConditionActive THEN
    tAlarm27_DebounceTimer := tAlarm27_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm27_DebounceTimer >= tAlarm27_DebouncePreset THEN
        bAlarm27_Latched := TRUE;
    END_IF;
ELSE
    tAlarm27_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm27_ConditionActive THEN
        bAlarm27_Latched := FALSE;
        bAlarm27_Acknowledged := TRUE;
    END_IF;
END_IF;

(* Priority Escalation: Active latched condition forces system fault *)
IF bAlarm27_Latched THEN
    bSystemFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------------ *)
(* Alarm 28: ALM_28_CYCLE_TIMEOUT_EXCEEDED - Priority 4 *)
(* Designation: Station Master BIW Roof Brazing Cycle Dwell Timeout Exceeded *)
(* Rationale: Total active cycle elapsed time exceeds maximum programmed station cycle budget (> 45.0 s) *)
nAlarm28_PriorityLevel := 4;
tAlarm28_DebouncePreset := T#100MS;
bAlarm28_ConditionActive := (rTotalCycleTimeActual >= 45.0) AND bSystemActive;

(* On-delay Debounce Timer Logic *)
IF bAlarm28_ConditionActive THEN
    tAlarm28_DebounceTimer := tAlarm28_DebounceTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tAlarm28_DebounceTimer >= tAlarm28_DebouncePreset THEN
        bAlarm28_Latched := TRUE;
    END_IF;
ELSE
    tAlarm28_DebounceTimer := T#0S;
END_IF;

(* Latch Reset on Operator Master Acknowledge *)
IF bResetFaultCmd THEN
    IF NOT bAlarm28_ConditionActive THEN
        bAlarm28_Latched := FALSE;
        bAlarm28_Acknowledged := TRUE;
    END_IF;
END_IF;

(* ==================================================================================================================== *)
(* BIT-PACKING INTO 32-BIT MODBUS/PROFINET INDUSTRIAL ALARM REGISTERS *)
(* ==================================================================================================================== *)
dwAlarmRegister1 := 16#00000000;
IF bAlarm01_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 0);
END_IF;
IF bAlarm02_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 1);
END_IF;
IF bAlarm03_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 2);
END_IF;
IF bAlarm04_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 3);
END_IF;
IF bAlarm05_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 4);
END_IF;
IF bAlarm06_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 5);
END_IF;
IF bAlarm07_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 6);
END_IF;
IF bAlarm08_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 7);
END_IF;
IF bAlarm09_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 8);
END_IF;
IF bAlarm10_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 9);
END_IF;
IF bAlarm11_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 10);
END_IF;
IF bAlarm12_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 11);
END_IF;
IF bAlarm13_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 12);
END_IF;
IF bAlarm14_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 13);
END_IF;
IF bAlarm15_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 14);
END_IF;
IF bAlarm16_Latched THEN
    dwAlarmRegister1 := dwAlarmRegister1 OR SHL(DWORD#1, 15);
END_IF;

dwAlarmRegister2 := 16#00000000;
IF bAlarm17_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 0);
END_IF;
IF bAlarm18_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 1);
END_IF;
IF bAlarm19_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 2);
END_IF;
IF bAlarm20_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 3);
END_IF;
IF bAlarm21_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 4);
END_IF;
IF bAlarm22_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 5);
END_IF;
IF bAlarm23_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 6);
END_IF;
IF bAlarm24_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 7);
END_IF;
IF bAlarm25_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 8);
END_IF;
IF bAlarm26_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 9);
END_IF;
IF bAlarm27_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 10);
END_IF;
IF bAlarm28_Latched THEN
    dwAlarmRegister2 := dwAlarmRegister2 OR SHL(DWORD#1, 11);
END_IF;


(* ======================================================================================================================== *)
(* === PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS === *)
(* ======================================================================================================================== *)
(*
   Safety Instrumented Function (SIF) Architecture meeting ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3:
     - Dual-Channel 1oo2D / 2oo2 cross-monitored redundant input structure across 6 independent safety circuits.
     - Maximum allowable inter-channel discrepancy dwell time: tSafetyDiscrepancyMaxLimit = 40.0 ms.
     - SIF 1: Safety Enclosure Access Gate 1 Interlock (Cat 4 / PL e dual tongue-switch interlock).
     - SIF 2: Parts Transfer Gate 2 Light Curtain / Muting Interlock (Cat 4 / PL e).
     - SIF 3: Main Cell Emergency Stop Circuit (Cat 4 dual-channel positive break contacts).
     - SIF 4: Laser Optical Safety Shutter Position Feedback (Ch A / Ch B redundant microswitches).
     - SIF 5: Zinc Fume Extraction Duct Ventilation Flow Switches (dual redundant differential pressure).
     - SIF 6: Argon Shielding Gas Delivery Supply Pressure Switches (dual redundant manifold switches).
     - Safe State Reaction Time < 10.0 ms: Immediate Laser Optical Shutter De-energize & Safe Torque Off (STO).
*)

(* Dual-Channel Evaluation: Safety Enclosure Gate 1 *)
(* Operator access door safety interlock switch Ch A vs Ch B *)
IF (bSafetyGate1_ClosedChA AND NOT bSafetyGate1_ClosedChB) OR (NOT bSafetyGate1_ClosedChA AND bSafetyGate1_ClosedChB) THEN
    tSafetyGate1_DiscrepancyTimer := tSafetyGate1_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyGate1_DiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
ELSE
    tSafetyGate1_DiscrepancyTimer := T#0S;
END_IF;

(* Dual-Channel Evaluation: Parts Transfer Gate 2 *)
(* Automated BIW skid transfer roller door safety switch Ch A vs Ch B *)
IF (bSafetyGate2_ClosedChA AND NOT bSafetyGate2_ClosedChB) OR (NOT bSafetyGate2_ClosedChA AND bSafetyGate2_ClosedChB) THEN
    tSafetyGate2_DiscrepancyTimer := tSafetyGate2_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyGate2_DiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
ELSE
    tSafetyGate2_DiscrepancyTimer := T#0S;
END_IF;

(* Dual-Channel Evaluation: Cell Emergency Stop Pushbuttons *)
(* Dual-channel emergency stop circuit Ch A vs Ch B (NC contact pairs) *)
IF (bSafetyEStopChA AND NOT bSafetyEStopChB) OR (NOT bSafetyEStopChA AND bSafetyEStopChB) THEN
    tSafetyEStop_DiscrepancyTimer := tSafetyEStop_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tSafetyEStop_DiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
ELSE
    tSafetyEStop_DiscrepancyTimer := T#0S;
END_IF;

(* Dual-Channel Evaluation: Laser Mechanical Safety Shutter *)
(* Laser shutter opened feedback Ch A vs Ch B microswitches *)
IF (bLaserShutterOpenedFeedbackChA AND NOT bLaserShutterOpenedFeedbackChB) OR (NOT bLaserShutterOpenedFeedbackChA AND bLaserShutterOpenedFeedbackChB) THEN
    tLaserShutter_DiscrepancyTimer := tLaserShutter_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tLaserShutter_DiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
ELSE
    tLaserShutter_DiscrepancyTimer := T#0S;
END_IF;

(* Dual-Channel Evaluation: Zinc Fume Extraction Ventilation Flow *)
(* Exhaust duct dynamic differential pressure flow switch Ch A vs Ch B *)
IF (bZincFumeExhaustAirFlowSwitchChA AND NOT bZincFumeExhaustAirFlowSwitchChB) OR (NOT bZincFumeExhaustAirFlowSwitchChA AND bZincFumeExhaustAirFlowSwitchChB) THEN
    tExhaustFlow_DiscrepancyTimer := tExhaustFlow_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tExhaustFlow_DiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
ELSE
    tExhaustFlow_DiscrepancyTimer := T#0S;
END_IF;

(* Dual-Channel Evaluation: Argon Shielding Gas Header Pressure *)
(* Main shielding gas supply line pressure switch Ch A vs Ch B *)
IF (bShieldingGasPressureSwitchChA AND NOT bShieldingGasPressureSwitchChB) OR (NOT bShieldingGasPressureSwitchChA AND bShieldingGasPressureSwitchChB) THEN
    tGasPressure_DiscrepancyTimer := tGasPressure_DiscrepancyTimer + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);
    IF tGasPressure_DiscrepancyTimer >= tSafetyDiscrepancyMaxLimit THEN
        bSafetyDiscrepancyError := TRUE;
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
ELSE
    tGasPressure_DiscrepancyTimer := T#0S;
END_IF;

(* Direct Safety Interlock Violation Checks *)
IF NOT bSafetyGate1_ClosedChA OR NOT bSafetyGate1_ClosedChB THEN
    IF NOT bBypassSafetyInterlocks THEN
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
END_IF;

IF NOT bSafetyGate2_ClosedChA OR NOT bSafetyGate2_ClosedChB THEN
    IF NOT bBypassSafetyInterlocks THEN
        bSafetyCircuitLatchedTrip := TRUE;
    END_IF;
END_IF;

IF NOT bSafetyEStopChA OR NOT bSafetyEStopChB OR bEmergencyStopCmd THEN
    bSafetyCircuitLatchedTrip := TRUE;
END_IF;

IF NOT bLaserFiberInterlockChA OR NOT bLaserFiberInterlockChB THEN
    bSafetyCircuitLatchedTrip := TRUE;
END_IF;

(* Category 4 / PL e Overall System Health Qualification *)
IF bSafetyGate1_ClosedChA AND bSafetyGate1_ClosedChB AND
   bSafetyGate2_ClosedChA AND bSafetyGate2_ClosedChB AND
   bSafetyEStopChA AND bSafetyEStopChB AND
   bLaserFiberInterlockChA AND bLaserFiberInterlockChB AND
   NOT bSafetyDiscrepancyError AND NOT bSafetyCircuitLatchedTrip THEN
    bSafetySystemHealthy := TRUE;
ELSE
    bSafetySystemHealthy := FALSE;
END_IF;

(* Fail-Safe Actuator Enforcement *)
IF NOT bSafetySystemHealthy OR bSafetyCircuitLatchedTrip THEN
    bLaserSafetyInterlockTripped := TRUE;
    bSafetyTorqueOff_STO_Active  := TRUE;
    bLaserEmissionEnableCmd      := FALSE;
    bLaserSafetyShutterOpenCmd   := FALSE;
    bWireFeedMotorEnableCmd      := FALSE;
    bWireFeederForwardRunCmd     := FALSE;
    bWireFeederReverseRetractCmd := FALSE;
    rLaserPowerAnalogCommandTotal := 0.0;
    rLaserPowerCoreCommand       := 0.0;
    rLaserPowerRingPreheatCommand := 0.0;
    rWireFeedSpeedCommandMPM     := 0.0;
    rWireFeedSpeedCommandMMPS    := 0.0;
    rSeamCorrVelocityLateralX    := 0.0;
    rSeamCorrVelocityVerticalZ   := 0.0;
ELSE
    bLaserSafetyInterlockTripped := FALSE;
    bSafetyTorqueOff_STO_Active  := FALSE;
END_IF;

(* Manual Blue Reset Pushbutton Edge Evaluation *)
bSafetyManualResetPermissive := bSafetyGate1_ClosedChA AND bSafetyGate1_ClosedChB AND
                               bSafetyGate2_ClosedChA AND bSafetyGate2_ClosedChB AND
                               bSafetyEStopChA AND bSafetyEStopChB AND
                               bLaserFiberInterlockChA AND bLaserFiberInterlockChB;

IF bSafetyResetPushbutton AND NOT bSafetyResetPushbuttonPrev THEN
    IF bSafetyManualResetPermissive THEN
        bSafetyCircuitLatchedTrip := FALSE;
        bSafetyDiscrepancyError := FALSE;
    END_IF;
END_IF;
bSafetyResetPushbuttonPrev := bSafetyResetPushbutton;

(* Safety Diagnostic 32-Bit Register Bit-Packing *)
dwDiagnosticSafetyRegister := 16#00000000;
IF bSafetyGate1_ClosedChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000001; END_IF;
IF bSafetyGate1_ClosedChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000002; END_IF;
IF bSafetyGate2_ClosedChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000004; END_IF;
IF bSafetyGate2_ClosedChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000008; END_IF;
IF bSafetyEStopChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000010; END_IF;
IF bSafetyEStopChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000020; END_IF;
IF bLaserFiberInterlockChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000040; END_IF;
IF bLaserFiberInterlockChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000080; END_IF;
IF bLaserShutterOpenedFeedbackChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000100; END_IF;
IF bLaserShutterOpenedFeedbackChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000200; END_IF;
IF bZincFumeExhaustAirFlowSwitchChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000400; END_IF;
IF bZincFumeExhaustAirFlowSwitchChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00000800; END_IF;
IF bShieldingGasPressureSwitchChA THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00001000; END_IF;
IF bShieldingGasPressureSwitchChB THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00002000; END_IF;
IF bSafetyDiscrepancyError THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00010000; END_IF;
IF bSafetyCircuitLatchedTrip THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00020000; END_IF;
IF bSafetyTorqueOff_STO_Active THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00040000; END_IF;
IF bLaserSafetyInterlockTripped THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#00080000; END_IF;
IF bSafetySystemHealthy THEN dwDiagnosticSafetyRegister := dwDiagnosticSafetyRegister OR 16#80000000; END_IF;


(* ======================================================================================================================== *)
(* === PHASE 8: ROLLING 50-ROOF STATISTICAL PROCESS CONTROL (SPC) ENGINE === *)
(* ======================================================================================================================== *)
(*
   Automotive BIW Statistical Process Control (SPC) & Quality Capability Engine:
     - FIFO Circular Buffer storing last N=50 completed BIW roof ditch assemblies.
     - 4 Monitored Cyber-Physical Process Metrics:
       1. Molten Braze Wetting Contact Angle theta_wet [deg] (Spec Window: 20.0 to 45.0 deg)
       2. BIW Roof Ditch Joint Gap Width g_gap [mm] (Spec Window: 0.05 to 0.50 mm)
       3. Zinc Outgassing Plume Vapor Cavity Pressure P_Zn [bar] (Spec Window: 0.95 to 1.60 bar)
       4. Linear Heat Input E_braze = P_laser / v_tcp [J/mm] (Spec Window: 45.0 to 75.0 J/mm)
     - Rigorous Mathematical Formulations:
       * Sample Mean: x_bar = (1/N) * sum_{i=1..N} x_i
       * Sample Variance: s^2 = (1/(N-1)) * sum_{i=1..N} (x_i - x_bar)^2
       * Standard Deviation: s = sqrt(s^2) solved via 10 unrolled Newton-Raphson iterations:
           z_{k+1} = 0.5 * (z_k + s^2 / z_k)
       * Process Potential Cp = (USL - LSL) / (6 * s)
       * Process Capability Cpk = MIN( (USL - x_bar)/(3*s), (x_bar - LSL)/(3*s) )
       * Capability threshold alert: flagged if any Cpk < 1.33 (Automotive OEM Class-A Quality Standard).
*)

(* Capture Completed Seam Metrics into Circular Buffer on Completing State First Scan *)
IF (nPackMLStateCurrent = 16) AND bPackMLStateFirstScan THEN
    (* Compute final linear heat input for current roof seam [J/mm] *)
    IF rRobotTCPVelocityActual > 0.005 THEN
        rTempMath1 := (rLaserPowerAnalogCommandTotal * 1000.0) / (rRobotTCPVelocityActual * 1000.0);
    ELSE
        rTempMath1 := 55.0; (* Nominal fallback default *)
    END_IF;

    (* Store into circular buffer at current write pointer *)
    aSPC_ContactAngleBuffer[nSPC_BufferWriteIndex]     := rEstimatedContactAngleDeg;
    aSPC_JointGapBuffer[nSPC_BufferWriteIndex]         := rSeamGapVotedMM;
    aSPC_ZincPlumePressureBuffer[nSPC_BufferWriteIndex]:= rEstimatedZincPlumePressureBar;
    aSPC_LinearHeatInputBuffer[nSPC_BufferWriteIndex]  := rTempMath1;

    (* Advance circular buffer write index *)
    nSPC_BufferWriteIndex := nSPC_BufferWriteIndex + 1;
    IF nSPC_BufferWriteIndex > 50 THEN
        nSPC_BufferWriteIndex := 1;
        bSPC_BufferFullFlag := TRUE;
    END_IF;

    IF NOT bSPC_BufferFullFlag THEN
        nSPC_SamplePopulationCount := nSPC_SamplePopulationCount + 1;
    ELSE
        nSPC_SamplePopulationCount := 50;
    END_IF;
END_IF;

(* Statistical Capability Calculations executed when minimum sample size N >= 5 available *)
IF nSPC_SamplePopulationCount >= 5 THEN
    bSPC_ProcessCapabilityAlert := FALSE; (* Reset alert flag prior to re-evaluation *)

    (* ---------------------------------------------------------------------------------------------------------------- *)
    (* SPC Calculation: Wetting Contact Angle [deg] *)
    (* Specification Limits: LSL = 20.00, USL = 45.00 *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempSum := rTempSum + aSPC_ContactAngleBuffer[iIterCount];
    END_FOR;
    rSPC_ContactAngleMeanDeg := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount);

    (* Compute Sample Variance *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempDiff := aSPC_ContactAngleBuffer[iIterCount] - rSPC_ContactAngleMeanDeg;
        rTempSum := rTempSum + (rTempDiff * rTempDiff);
    END_FOR;
    rTempMath2 := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount - 1); (* Sample Variance s^2 *)

    (* Solve Standard Deviation via Unrolled 10-Iteration Newton-Raphson: z_{k+1} = 0.5 * (z_k + s^2 / z_k) *)
    IF rTempMath2 > 0.000001 THEN
        rTempSqrtRoot := 3.5000; (* Initial seed *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 1 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 2 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 3 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 4 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 5 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 6 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 7 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 8 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 9 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 10 *)
    ELSE
        rTempSqrtRoot := 0.001; (* Minimum clamp *)
    END_IF;
    rSPC_ContactAngleStdDevDeg := rTempSqrtRoot;

    (* Process Capability Indices Cp, Cpu, Cpl, Cpk *)
    rTempMath3 := (45.00 - 20.00) / (6.0 * rTempSqrtRoot); (* Process Potential Cp *)
    rTempMath4 := (45.00 - rSPC_ContactAngleMeanDeg) / (3.0 * rTempSqrtRoot); (* Upper Capability Cpu *)
    rTempMath5 := (rSPC_ContactAngleMeanDeg - 20.00) / (3.0 * rTempSqrtRoot); (* Lower Capability Cpl *)
    IF rTempMath4 < rTempMath5 THEN
        rSPC_ContactAngleCpk := rTempMath4;
    ELSE
        rSPC_ContactAngleCpk := rTempMath5;
    END_IF;

    (* Alert Check: If Cpk < 1.33 flag capability alert *)
    IF rSPC_ContactAngleCpk < 1.33 THEN
        bSPC_ProcessCapabilityAlert := TRUE;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------------------- *)
    (* SPC Calculation: BIW Roof Ditch Joint Gap Width [mm] *)
    (* Specification Limits: LSL = 0.05, USL = 0.50 *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempSum := rTempSum + aSPC_JointGapBuffer[iIterCount];
    END_FOR;
    rSPC_JointGapMeanMM := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount);

    (* Compute Sample Variance *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempDiff := aSPC_JointGapBuffer[iIterCount] - rSPC_JointGapMeanMM;
        rTempSum := rTempSum + (rTempDiff * rTempDiff);
    END_FOR;
    rTempMath2 := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount - 1); (* Sample Variance s^2 *)

    (* Solve Standard Deviation via Unrolled 10-Iteration Newton-Raphson: z_{k+1} = 0.5 * (z_k + s^2 / z_k) *)
    IF rTempMath2 > 0.000001 THEN
        rTempSqrtRoot := 0.0500; (* Initial seed *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 1 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 2 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 3 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 4 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 5 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 6 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 7 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 8 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 9 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 10 *)
    ELSE
        rTempSqrtRoot := 0.001; (* Minimum clamp *)
    END_IF;
    rTempMath6 := rTempSqrtRoot;

    (* Process Capability Indices Cp, Cpu, Cpl, Cpk *)
    rTempMath3 := (0.50 - 0.05) / (6.0 * rTempSqrtRoot); (* Process Potential Cp *)
    rTempMath4 := (0.50 - rSPC_JointGapMeanMM) / (3.0 * rTempSqrtRoot); (* Upper Capability Cpu *)
    rTempMath5 := (rSPC_JointGapMeanMM - 0.05) / (3.0 * rTempSqrtRoot); (* Lower Capability Cpl *)
    IF rTempMath4 < rTempMath5 THEN
        rSPC_JointGapCpk := rTempMath4;
    ELSE
        rSPC_JointGapCpk := rTempMath5;
    END_IF;

    (* Alert Check: If Cpk < 1.33 flag capability alert *)
    IF rSPC_JointGapCpk < 1.33 THEN
        bSPC_ProcessCapabilityAlert := TRUE;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------------------- *)
    (* SPC Calculation: Zinc Outgassing Plume Vapor Cavity Pressure [bar] *)
    (* Specification Limits: LSL = 0.95, USL = 1.60 *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempSum := rTempSum + aSPC_ZincPlumePressureBuffer[iIterCount];
    END_FOR;
    rSPC_ZincPlumePressureMeanBar := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount);

    (* Compute Sample Variance *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempDiff := aSPC_ZincPlumePressureBuffer[iIterCount] - rSPC_ZincPlumePressureMeanBar;
        rTempSum := rTempSum + (rTempDiff * rTempDiff);
    END_FOR;
    rTempMath2 := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount - 1); (* Sample Variance s^2 *)

    (* Solve Standard Deviation via Unrolled 10-Iteration Newton-Raphson: z_{k+1} = 0.5 * (z_k + s^2 / z_k) *)
    IF rTempMath2 > 0.000001 THEN
        rTempSqrtRoot := 0.1000; (* Initial seed *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 1 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 2 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 3 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 4 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 5 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 6 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 7 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 8 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 9 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 10 *)
    ELSE
        rTempSqrtRoot := 0.001; (* Minimum clamp *)
    END_IF;
    rTempMath6 := rTempSqrtRoot;

    (* Process Capability Indices Cp, Cpu, Cpl, Cpk *)
    rTempMath3 := (1.60 - 0.95) / (6.0 * rTempSqrtRoot); (* Process Potential Cp *)
    rTempMath4 := (1.60 - rSPC_ZincPlumePressureMeanBar) / (3.0 * rTempSqrtRoot); (* Upper Capability Cpu *)
    rTempMath5 := (rSPC_ZincPlumePressureMeanBar - 0.95) / (3.0 * rTempSqrtRoot); (* Lower Capability Cpl *)
    IF rTempMath4 < rTempMath5 THEN
        rSPC_ZincPlumePressureCpk := rTempMath4;
    ELSE
        rSPC_ZincPlumePressureCpk := rTempMath5;
    END_IF;

    (* Alert Check: If Cpk < 1.33 flag capability alert *)
    IF rSPC_ZincPlumePressureCpk < 1.33 THEN
        bSPC_ProcessCapabilityAlert := TRUE;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------------------- *)
    (* SPC Calculation: Linear Heat Input E_braze [J/mm] *)
    (* Specification Limits: LSL = 45.00, USL = 75.00 *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempSum := rTempSum + aSPC_LinearHeatInputBuffer[iIterCount];
    END_FOR;
    rSPC_LinearHeatInputMeanJ_MM := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount);

    (* Compute Sample Variance *)
    rTempSum := 0.0;
    FOR iIterCount := 1 TO nSPC_SamplePopulationCount DO
        rTempDiff := aSPC_LinearHeatInputBuffer[iIterCount] - rSPC_LinearHeatInputMeanJ_MM;
        rTempSum := rTempSum + (rTempDiff * rTempDiff);
    END_FOR;
    rTempMath2 := rTempSum / DINT_TO_REAL(nSPC_SamplePopulationCount - 1); (* Sample Variance s^2 *)

    (* Solve Standard Deviation via Unrolled 10-Iteration Newton-Raphson: z_{k+1} = 0.5 * (z_k + s^2 / z_k) *)
    IF rTempMath2 > 0.000001 THEN
        rTempSqrtRoot := 4.5000; (* Initial seed *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 1 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 2 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 3 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 4 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 5 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 6 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 7 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 8 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 9 *)
        rTempSqrtRoot := 0.5 * (rTempSqrtRoot + (rTempMath2 / rTempSqrtRoot)); (* Newton-Raphson Iteration 10 *)
    ELSE
        rTempSqrtRoot := 0.001; (* Minimum clamp *)
    END_IF;
    rTempMath6 := rTempSqrtRoot;

    (* Process Capability Indices Cp, Cpu, Cpl, Cpk *)
    rTempMath3 := (75.00 - 45.00) / (6.0 * rTempSqrtRoot); (* Process Potential Cp *)
    rTempMath4 := (75.00 - rSPC_LinearHeatInputMeanJ_MM) / (3.0 * rTempSqrtRoot); (* Upper Capability Cpu *)
    rTempMath5 := (rSPC_LinearHeatInputMeanJ_MM - 45.00) / (3.0 * rTempSqrtRoot); (* Lower Capability Cpl *)
    IF rTempMath4 < rTempMath5 THEN
        rSPC_LinearHeatInputCpk := rTempMath4;
    ELSE
        rSPC_LinearHeatInputCpk := rTempMath5;
    END_IF;

    (* Alert Check: If Cpk < 1.33 flag capability alert *)
    IF rSPC_LinearHeatInputCpk < 1.33 THEN
        bSPC_ProcessCapabilityAlert := TRUE;
    END_IF;

END_IF;


(* ======================================================================================================================== *)
(* === PHASE 9: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS === *)
(* ======================================================================================================================== *)
(*
   High-Performance Bit-Packed Gateway Telemetry Architecture:
     - Real-time bit-packing for Modbus-TCP, Profinet IRT, and EtherNet/IP CIP fieldbus maps.
     - dwStatusRegister1: Master Machine State, PackML State, Execution Sub-phase, Actuator Command Words.
     - dwStatusRegister2: TMR Voting Status, Degradation Flags, Safety Status, SPC Quality Alerts, Recipe Words.
     - Continuous Scan Cadence Accounting: Cycle loop counter, cumulative system time.
*)

(* Pack dwStatusRegister1: Master Operational Status Word *)
dwStatusRegister1 := 16#00000000;
IF bEnableSystem THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000001; END_IF;
IF bSystemReady THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000002; END_IF;
IF bSystemActive THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000004; END_IF;
IF bSystemFaulted THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000008; END_IF;
IF bBrazingInExecution THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000010; END_IF;
IF bCycleCompleteSignal THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000020; END_IF;
IF bManualModeSelect THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000040; END_IF;
IF bDryRunModeSelect THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00000080; END_IF;

(* Pack PackML State (Bits 8..12) and Active Step (Bits 13..16) *)
dwStatusRegister1 := dwStatusRegister1 OR SHL(DINT_TO_DWORD(nPackMLStateCurrent AND 16#1F), 8);
dwStatusRegister1 := dwStatusRegister1 OR SHL(DINT_TO_DWORD(nActiveStepInState AND 16#0F), 13);

(* Pack Robotic Cell & Seam Tracking Feedback (Bits 17..21) *)
IF bRobotAtSeamStartPosition THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00020000; END_IF;
IF bRobotSeamEndReached THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00040000; END_IF;
IF bFixtureRoofClampedChA AND bFixtureRoofClampedChB THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00080000; END_IF;
IF bSeamTrackingProfileValid THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00100000; END_IF;
IF bSeamTrackingCorrectionsActive THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00200000; END_IF;

(* Pack Laser & Wire Feeder Actuation Status (Bits 22..31) *)
IF bLaserPowerSupplyReady THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00400000; END_IF;
IF bLaserDiodeModulesEnabled THEN dwStatusRegister1 := dwStatusRegister1 OR 16#00800000; END_IF;
IF bLaserSafetyShutterOpenCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#01000000; END_IF;
IF bLaserEmissionEnableCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#02000000; END_IF;
IF bLaserPilotBeamEnableCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#04000000; END_IF;
IF bWireFeedMotorEnableCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#08000000; END_IF;
IF bWireFeederForwardRunCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#10000000; END_IF;
IF bWireFeederReverseRetractCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#20000000; END_IF;
IF bWireTipTouchSenseCircuitActive THEN dwStatusRegister1 := dwStatusRegister1 OR 16#40000000; END_IF;
IF bWireSnipSolenoidCmd THEN dwStatusRegister1 := dwStatusRegister1 OR 16#80000000; END_IF;

(* Pack dwStatusRegister2: Subsystem, TMR Health & Recipe Word *)
dwStatusRegister2 := 16#00000000;
IF bShieldingGasMainSolenoidCmd THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000001; END_IF;
IF bZincFumeExhaustBoosterFanCmd THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000002; END_IF;
IF bOpticsCrossjetAirKnifeSolenoidCmd THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000004; END_IF;
IF bWireSpoolLowWarning THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000008; END_IF;
IF bWireSpoolEmptyFault THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000010; END_IF;
IF bWireSlipAlarmTripped THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000020; END_IF;

(* 2oo3 TMR Health and Bumpless Degradation Bits (Bits 6..13) *)
IF bDiscrepancyError_Triad1 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000040; END_IF;
IF bDiscrepancyError_Triad2 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000080; END_IF;
IF bDiscrepancyError_Triad3 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000100; END_IF;
IF bDiscrepancyError_Triad4 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000200; END_IF;
IF bDegraded2oo2Mode_Triad1 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000400; END_IF;
IF bDegraded2oo2Mode_Triad2 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00000800; END_IF;
IF bDegraded2oo2Mode_Triad3 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00001000; END_IF;
IF bDegraded2oo2Mode_Triad4 THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00002000; END_IF;

(* Safety System State & SPC Alert Bits (Bits 14..20) *)
IF bSafetySystemHealthy THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00004000; END_IF;
IF bSafetyTorqueOff_STO_Active THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00008000; END_IF;
IF bLaserSafetyInterlockTripped THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00010000; END_IF;
IF bSafetyDiscrepancyError THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00020000; END_IF;
IF bSafetyCircuitLatchedTrip THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00040000; END_IF;
IF bSPC_ProcessCapabilityAlert THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00080000; END_IF;
IF bSPC_BufferFullFlag THEN dwStatusRegister2 := dwStatusRegister2 OR 16#00100000; END_IF;

(* Pack Recipe ID (Bits 21..26) and Active Seam Index (Bits 27..31) *)
dwStatusRegister2 := dwStatusRegister2 OR SHL(DINT_TO_DWORD(nRecipeID AND 16#3F), 21);
dwStatusRegister2 := dwStatusRegister2 OR SHL(DINT_TO_DWORD(nActiveSeamIndex AND 16#1F), 27);

(* ==================================================================================================================== *)
(* SCAN CADENCE & DETERMINISTIC TIME ACCUMULATION *)
(* ==================================================================================================================== *)
nCycleLoopCounter := nCycleLoopCounter + 1;
tCurrentSystemTime := tCurrentSystemTime + REAL_TO_TIME(dtScanPeriodSeconds * 1000.0);


END_FUNCTION_BLOCK