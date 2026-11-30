FUNCTION_BLOCK FB_Electronics_SMT_WaveSoldering_DualWave_N2Inertion
(*
========================================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE - SYNTHETIC IEC 61131-3 DATASET ENGINE
  SYSTEM DESIGNATION: CPS-ELEC-SMT-WAVE-DUALPOT-N2INERT-CAT4-PLE-V7
  DOMAIN ASSIGNMENT: Electronics & SMT Manufacturing: High-Volume Dual-Wave Soldering Machine with Full N2 Inertion
  TARGET ASSET: Heavy-Duty Electronics SMT Dual-Wave Soldering Machine with Complete N2 Inert Gas Boundary
                (Ultrasonic Micro-Drop Spray Fluxer with Active X-Y Servo Scanning, 4-Stage Bottom & Top Quartz IR /
                Forced Convection Preheat Tunnel with Dynamic PCB Top-Side Pyrometer Cascade, Dual Electromagnetic
                Solder Pump Pots with High-Velocity Turbulent Chip Wave & Ultra-Flat Laminar Finishing Wave, Closed-Loop
                N2 Inertion Tunnel maintaining O2 < 50 ppm with Lambda Oxygen Probes, Auto Solder Bar Feed & Dross
                Reduction System, and Cat 4 PL e Interlocks)
========================================================================================================================
  ARCHITECTURAL SPECIFICATION & FIRST-PRINCIPLES CYBER-PHYSICAL FORMULATIONS:
    1. ULTRASONIC MICRO-DROP SPRAY FLUXER WITH ACTIVE X-Y SERVO SCANNING:
       - High-frequency piezoceramic ultrasonic atomizing nozzle operating at resonance frequency f_us = 60.0 kHz +/- 1.5 kHz.
       - Micro-drop droplet size distribution characterized by Lang's atomization model:
           D_32 = 0.34 * ((8 * pi * sigma_flux) / (rho_flux * f_us^2))^(1/3)
         where sigma_flux is surface tension [0.024 N/m], rho_flux is density [810 kg/m^3], yielding D_32 ~ 28.5 um.
       - Dual-axis high-speed linear brushless servo drives (X-Scan across conveyor, Y-Scan along conveyor)
         executing raster scanning or CAD-guided window selective fluxing over PCB surface.
       - Positive-displacement micro-gear metering pump regulating flux mass delivery rate [ml/min] with Coriolis flow feedback.
       - In-line vibrating-element hydrometer measuring specific gravity [g/cm^3] to detect alcohol solvent evaporation.
       - Dedicated exhaust hood extraction velocity monitoring [m/s] ensuring flammability boundary safety (VOC < 25% LEL).
    2. 4-STAGE BOTTOM & TOP QUARTZ IR / FORCED CONVECTION PREHEAT TUNNEL:
       - Independent thermal heating zones:
           * Zone 1 (Bottom Quartz Medium-Wave IR + Top Forced Air Convection)
           * Zone 2 (Bottom Quartz High-Output IR + Top Forced Air Convection)
           * Zone 3 (Bottom Dynamic Quartz Radiant IR + Top Convection Blower)
           * Zone 4 (Bottom Rapid-Response IR Trim + Top Precision Convection)
       - Combined radiative and convective heat transfer model governing PCB laminate temperature rise:
           m_pcb * C_p * (dT_pcb / dt) = h_conv * A_conv * (T_air - T_pcb) + sigma_sb * epsilon_eff * A_rad * (T_ir^4 - T_pcb^4)
       - Dynamic PCB Top-Side Pyrometer Cascade: 4 non-contact infrared pyrometer arrays tracking real-time FR4
         surface temperature to enforce strict thermal ramp rate limits (1.50 to 2.20 deg C/s) to prevent solder mask
         blistering, component thermal shock, and flux volatile solvent micro-explosions.
    3. DUAL ELECTROMAGNETIC SOLDER PUMP POTS WITH DUAL-WAVE HYDRODYNAMICS:
       - High-capacity molten solder reservoir (550 kg Lead-Free SAC305: Sn96.5 / Ag3.0 / Cu0.5, liquidus T_liq = 217 deg C).
       - Multi-zone cast-in immersion electric heating elements (nominal operating temperature T_solder = 255.0 to 265.0 deg C).
       - Primary Wave: High-Velocity Turbulent Chip Wave (oscillating turbulent crest breaking surface tension shadow zones,
         filling micro-vias, penetrating dense bottom-side SMT chip component terminations). Dynamic height control [mm].
       - Secondary Wave: Ultra-Flat Laminar Finishing Wave (smooth, wide, parabolic laminar flow crest ensuring gentle,
         symmetric peel-back, drainage of excess solder, eliminating bridging and solder icicles). Dynamic height control [mm].
       - Solder contact length dynamic formulation: L_contact = sqrt(8 * R_wave * h_immersion - 4 * h_immersion^2).
       - Molten solder dwell time calculation: t_dwell = L_contact / v_conveyor (target dwell 3.0 to 4.5 seconds).
    4. CLOSED-LOOP N2 INERT GAS BOUNDARY TUNNEL (O2 < 50 ppm):
       - Hermetically sealed process tunnel with entry and exit dual high-velocity nitrogen air knives.
       - Proportional Mass Flow Controllers (MFCs) injecting gaseous N2 (99.999% purity) over preheat, wave pot, and cooling zones.
       - Closed-loop oxygen boundary regulation maintaining residual oxygen concentration O2 < 50 ppm (nominal 15 to 30 ppm).
       - Dynamic mass balance dilution model:
           V_tunnel * (dC_o2 / dt) = Q_leak * C_ambient - Q_n2 * C_o2 - R_consumption
       - Static positive differential overpressure control: 8.0 to 20.0 Pa above ambient atmospheric pressure.
       - Triple Lambda Zirconia Oxygen sensor triad in wave chamber executing 2oo3 TMR voting.
    5. AUTOMATIC SOLDER BAR FEEDER & CONTINUOUS DROSS REDUCTION SYSTEM:
       - Continuous molten solder liquid level monitoring via ultrasonic / capacitive float sensor.
       - Precision motorized ball-screw feeder advancing solid SAC305 solder ingots into melting well at controlled rate.
       - Oscillating motorized dross skimmer arm sweeping surface dross into collection hopper.
       - Nitrogen boundary prevents oxidation, reducing dross formation rate by > 85% compared to open-air soldering.
    6. PRECISION TITANIUM FINGER CHAIN CONVEYOR SYSTEM:
       - Motorized conveyor width adjustment with dual synchronized ballscrew drives and linear encoder feedback.
       - High-strength titanium finger transport chain driven by synchronous brushless servo with vector VFD.
       - Motorized inclination adjustment: 5.0 to 7.0 degrees conveyor tilt angle to optimize solder peel-back drainage.
       - Integrated motorized titanium finger cleaning bath with solvent wash and rotary nylon counter-rotating brushes.
    7. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING SUITE:
       - Triad 1: Molten Solder Pot Bulk Temperatures (TC-A, TC-B, TC-C) [deg C].
       - Triad 2: Wave Chamber Residual Oxygen Concentrations (O2-A, O2-B, O2-C) [ppm].
       - Triad 3: PCB Top-Side Exit Pyrometer Temperatures (Pyrometer-A, Pyrometer-B, Pyrometer-C) [deg C].
       - Triad 4: N2 Supply Line Infeed Pressures (PT-A, PT-B, PT-C) [bar].
       - Configurable discrepancy thresholds, fault timers, and bumpless degradation from 3-channel normal to 2oo2 degraded mode.
    8. 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE SYSTEM OBSERVER (x[k+1] = A*x[k] + B*u[k]):
       - State Vector x = [x1: Solder Pot Bulk Temp [deg C], x2: PCB Top-Side Wave Entry Temp [deg C],
                           x3: Chip Wave Crest Height [mm], x4: Laminar Wave Crest Height [mm],
                           x5: Chamber Residual O2 Concentration [ppm], x6: Preheat Zone 4 Peak Temp [deg C],
                           x7: Finger Conveyor Linear Velocity [mm/s], x8: N2 Tunnel Differential Pressure [Pa]]^T.
       - Control Input Vector u = [u1: Solder Pot Heating SCR Duty [%], u2: Preheat Zone 4 IR SCR Duty [%],
                                   u3: Chip Wave Pump Drive Command [%], u4: Laminar Wave Pump Drive Command [%],
                                   u5: N2 Chamber MFC Flow Command [Nm3/h], u6: Conveyor VFD Speed Reference [mm/s]]^T.
    9. UNROLLED RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8):
       - Quadratic cost minimization: sum_{k=0..7} [(x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + Delta_u^T * S * Delta_u] + terminal P.
       - Unrolled Projected Gradient Descent (PGD) across 8 prediction steps with box constraints and actuator slew limits.
   10. DETERMINISTIC 17-STAGE ANSI/ISA-TR88.00.02 (PackML) PRODUCTION FINITE STATE MACHINE:
       - Complete cycle orchestration: Stopped, Starting, Idle, Suspended, Suspending, Unsuspending, Execute, Stopping,
         Aborting, Aborted, Holding, Held, Unholding, Completing, Complete, Resetting, Clearing.
   11. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT SUITE:
       - 24 prioritized industrial alarms with HH, H, L, LL thresholds, deadband hysteresis, debounce delay timers, and escalation.
   12. ISO 13849-1 CATEGORY 4 / PL e SAFETY INSTRUMENTED SYSTEM (SIS / SIF):
       - Dual-channel cross-monitored interlocks for E-stops, tunnel hoods, hardware thermal switches, exhaust pressure,
         and ambient area N2 oxygen depletion monitors with < 50 ms discrepancy trip.
   13. STATISTICAL PROCESS CONTROL (SPC) ENGINE:
       - Rolling 50-batch FIFO buffer tracking Peak PCB Temp, Wave Dwell Time, Residual O2, and Flux Micro-Drop Deposition Density.
       - Real-time sample mean, sample variance, standard deviation via Newton-Raphson, and capability indices Cp and Cpk.
   14. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & DIAGNOSTICS REGISTERS:
       - Packed status, diagnostic, and alarm words mapped to industrial Ethernet fieldbus (PROFINET / EtherCAT).
========================================================================================================================
*)
VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & OPERATOR CONTROLS ==================== *)
    bEnableSystem                       : BOOL;         (* Master system enable command from supervisory line PLC [BOOL] *)
    bStartCycleCmd                      : BOOL;         (* Station automatic cycle start pushbutton / command [BOOL] *)
    bStopCycleCmd                       : BOOL;         (* Station controlled stop pushbutton / command [BOOL] *)
    bResetFaultCmd                      : BOOL;         (* Master fault reset / alarm acknowledge command [BOOL] *)
    bHoldCmd                            : BOOL;         (* PackML production hold request command [BOOL] *)
    bUnholdCmd                          : BOOL;         (* PackML production unhold request command [BOOL] *)
    bSuspendCmd                         : BOOL;         (* PackML production suspend command (downstream block) [BOOL] *)
    bUnsuspendCmd                       : BOOL;         (* PackML production unsuspend command [BOOL] *)
    bAbortCmd                           : BOOL;         (* PackML emergency abort command [BOOL] *)
    bClearCmd                           : BOOL;         (* PackML fault clear command [BOOL] *)
    nRecipeID                           : DINT;         (* Active solder profile recipe identification number [DINT] *)

    (* ==================== ULTRASONIC MICRO-DROP SPRAY FLUXER INPUTS ==================== *)
    rFluxFlowRateMeasured               : REAL;         (* Measured liquid flux delivery flow rate [ml/min] *)
    rFluxSupplyPressure                 : REAL;         (* Flux canister delivery line pressure [bar] *)
    rFluxSpecificGravity                : REAL;         (* In-line hydrometer flux specific gravity [g/cm3] *)
    rFluxTankLevelMeasured              : REAL;         (* Ultrasonic level sensor in primary flux reservoir [%] *)
    rUltrasonicTransducerFreqAct        : REAL;         (* Active ultrasonic piezoceramic resonance frequency [kHz] *)
    rUltrasonicTransducerPowerAct       : REAL;         (* Active ultrasonic transducer acoustic power dissipation [W] *)
    rFluxerAxisX_PosActual              : REAL;         (* Fluxer transverse scanning carriage linear position [mm] *)
    rFluxerAxisX_VelActual              : REAL;         (* Fluxer transverse scanning carriage actual velocity [mm/s] *)
    rFluxerAxisY_PosActual              : REAL;         (* Fluxer longitudinal stroke carriage position [mm] *)
    rFluxerExhaustAirVelocity           : REAL;         (* Fluxer exhaust extraction duct face air velocity [m/s] *)
    rFluxerVOC_ConcentrationPPM         : REAL;         (* Fluxer enclosure volatile organic compound detector [ppm] *)
    bFluxerNozzleAtomizationAirOK       : BOOL;         (* Atomization shaping air pressure switch feedback [BOOL] *)

    (* ==================== 4-STAGE PREHEAT TUNNEL SENSOR INPUTS ==================== *)
    rPreheatZone1_BottomTempAct         : REAL;         (* Zone 1 bottom quartz IR element thermocouple [deg C] *)
    rPreheatZone1_TopConvectTempAct     : REAL;         (* Zone 1 top forced convection air temperature [deg C] *)
    rPreheatZone2_BottomTempAct         : REAL;         (* Zone 2 bottom quartz IR element thermocouple [deg C] *)
    rPreheatZone2_TopConvectTempAct     : REAL;         (* Zone 2 top forced convection air temperature [deg C] *)
    rPreheatZone3_BottomTempAct         : REAL;         (* Zone 3 bottom quartz IR element thermocouple [deg C] *)
    rPreheatZone3_TopConvectTempAct     : REAL;         (* Zone 3 top forced convection air temperature [deg C] *)
    rPreheatZone4_BottomTempAct         : REAL;         (* Zone 4 bottom rapid-response IR thermocouple [deg C] *)
    rPreheatZone4_TopConvectTempAct     : REAL;         (* Zone 4 top forced convection air temperature [deg C] *)
    rPreheatZone1_PyrometerPCB_Top      : REAL;         (* Zone 1 non-contact infrared pyrometer PCB top surface [deg C] *)
    rPreheatZone2_PyrometerPCB_Top      : REAL;         (* Zone 2 non-contact infrared pyrometer PCB top surface [deg C] *)
    rPreheatZone3_PyrometerPCB_Top      : REAL;         (* Zone 3 non-contact infrared pyrometer PCB top surface [deg C] *)
    rPreheatZone4_PyrometerPCB_Top      : REAL;         (* Zone 4 non-contact infrared pyrometer PCB top surface [deg C] *)
    rPreheatBlowerRPM_Zone1             : REAL;         (* Zone 1 top convection blower tachometer feedback [RPM] *)
    rPreheatBlowerRPM_Zone2             : REAL;         (* Zone 2 top convection blower tachometer feedback [RPM] *)
    rPreheatBlowerRPM_Zone3             : REAL;         (* Zone 3 top convection blower tachometer feedback [RPM] *)
    rPreheatBlowerRPM_Zone4             : REAL;         (* Zone 4 top convection blower tachometer feedback [RPM] *)

    (* ==================== 2oo3 TMR TRIAD 1: SOLDER POT BULK TEMPERATURE ==================== *)
    rSolderPotTempRaw_ChannelA          : REAL;         (* Solder pot immersion thermocouple Triad Channel A [deg C] *)
    rSolderPotTempRaw_ChannelB          : REAL;         (* Solder pot immersion thermocouple Triad Channel B [deg C] *)
    rSolderPotTempRaw_ChannelC          : REAL;         (* Solder pot immersion thermocouple Triad Channel C [deg C] *)
    bSolderPotTempChA_HealthOK          : BOOL;         (* Channel A thermocouple transmitter operational health [BOOL] *)
    bSolderPotTempChB_HealthOK          : BOOL;         (* Channel B thermocouple transmitter operational health [BOOL] *)
    bSolderPotTempChC_HealthOK          : BOOL;         (* Channel C thermocouple transmitter operational health [BOOL] *)

    (* ==================== 2oo3 TMR TRIAD 2: CHAMBER RESIDUAL O2 CONCENTRATION ==================== *)
    rChamberO2_Raw_ChannelA             : REAL;         (* Wave chamber Zirconia Lambda oxygen probe Triad Ch A [ppm] *)
    rChamberO2_Raw_ChannelB             : REAL;         (* Wave chamber Zirconia Lambda oxygen probe Triad Ch B [ppm] *)
    rChamberO2_Raw_ChannelC             : REAL;         (* Wave chamber Zirconia Lambda oxygen probe Triad Ch C [ppm] *)
    bChamberO2_ChA_HealthOK             : BOOL;         (* Channel A Lambda probe transmitter operational health [BOOL] *)
    bChamberO2_ChB_HealthOK             : BOOL;         (* Channel B Lambda probe transmitter operational health [BOOL] *)
    bChamberO2_ChC_HealthOK             : BOOL;         (* Channel C Lambda probe transmitter operational health [BOOL] *)

    (* ==================== 2oo3 TMR TRIAD 3: PCB TOP-SIDE EXIT PYROMETER ==================== *)
    rExitPyrometerRaw_ChannelA          : REAL;         (* PCB top exit high-speed pyrometer Triad Channel A [deg C] *)
    rExitPyrometerRaw_ChannelB          : REAL;         (* PCB top exit high-speed pyrometer Triad Channel B [deg C] *)
    rExitPyrometerRaw_ChannelC          : REAL;         (* PCB top exit high-speed pyrometer Triad Channel C [deg C] *)
    bExitPyrometerChA_HealthOK          : BOOL;         (* Channel A pyrometer transmitter operational health [BOOL] *)
    bExitPyrometerChB_HealthOK          : BOOL;         (* Channel B pyrometer transmitter operational health [BOOL] *)
    bExitPyrometerChC_HealthOK          : BOOL;         (* Channel C pyrometer transmitter operational health [BOOL] *)

    (* ==================== 2oo3 TMR TRIAD 4: N2 SUPPLY LINE INFEED PRESSURE ==================== *)
    rN2SupplyPressureRaw_ChannelA       : REAL;         (* Nitrogen main infeed pressure transducer Triad Ch A [bar] *)
    rN2SupplyPressureRaw_ChannelB       : REAL;         (* Nitrogen main infeed pressure transducer Triad Ch B [bar] *)
    rN2SupplyPressureRaw_ChannelC       : REAL;         (* Nitrogen main infeed pressure transducer Triad Ch C [bar] *)
    bN2SupplyPressChA_HealthOK          : BOOL;         (* Channel A pressure transducer operational health [BOOL] *)
    bN2SupplyPressChB_HealthOK          : BOOL;         (* Channel B pressure transducer operational health [BOOL] *)
    bN2SupplyPressChC_HealthOK          : BOOL;         (* Channel C pressure transducer operational health [BOOL] *)

    (* ==================== DUAL SOLDER WAVE DYNAMICS & POT FEEDBACK ==================== *)
    rChipWaveHeightMeasured             : REAL;         (* Laser triangulation crest height sensor for chip wave [mm] *)
    rLaminarWaveHeightMeasured          : REAL;         (* Laser triangulation crest height sensor for laminar wave [mm] *)
    rChipWavePumpCurrentFeedback        : REAL;         (* Chip wave electromagnetic pump motor drive current [A] *)
    rLaminarWavePumpCurrentFeedback     : REAL;         (* Laminar wave electromagnetic pump motor drive current [A] *)
    rChipWavePumpVibrationRMS           : REAL;         (* Chip wave pump bearing accelerometer vibration RMS [mm/s] *)
    rLaminarWavePumpVibrationRMS        : REAL;         (* Laminar wave pump bearing accelerometer vibration RMS [mm/s] *)
    rSolderPotMoltenLevelDisplacement   : REAL;         (* Continuous solder bath liquid level float sensor [mm] *)
    rSolderBarFeederPositionActual      : REAL;         (* Solder ingot bar feed pusher axis actual position [mm] *)
    bSolderBarInFeedMagazinePresent     : BOOL;         (* Solid solder bar presence optical detector in magazine [BOOL] *)
    rDrossSkimmerMotorCurrent           : REAL;         (* Automated dross surface skimmer drive motor current [A] *)

    (* ==================== NITROGEN TUNNEL ATMOSPHERIC SENSORS ==================== *)
    rTunnelStaticDifferentialPressure   : REAL;         (* Process tunnel interior differential overpressure [Pa] *)
    rN2FlowRateMainPotActual            : REAL;         (* Thermal mass flow meter N2 flow into wave chamber [Nm3/h] *)
    rN2FlowRatePreheatTunnelActual      : REAL;         (* Thermal mass flow meter N2 flow into preheat zones [Nm3/h] *)
    rN2FlowRateEntryCurtainActual       : REAL;         (* Thermal mass flow meter N2 entry gas knife curtain [Nm3/h] *)
    rN2FlowRateExitCurtainActual        : REAL;         (* Thermal mass flow meter N2 exit gas knife curtain [Nm3/h] *)
    rTunnelExtractionExhaustVelocity    : REAL;         (* Machine primary exhaust duct air velocity sensor [m/s] *)

    (* ==================== TITANIUM FINGER CONVEYOR SENSORS ==================== *)
    rConveyorFingerVelocityActual       : REAL;         (* Conveyor titanium chain actual linear velocity [mm/s] *)
    rConveyorRailWidthActual            : REAL;         (* Motorized conveyor rail spacing linear encoder [mm] *)
    rConveyorInclineAngleActual         : REAL;         (* Motorized tilt chassis digital inclinometer angle [deg] *)
    bPCB_PresentInfeedGate              : BOOL;         (* Optical sensor detecting PCB at machine infeed gate [BOOL] *)
    bPCB_PresentFluxerEntry             : BOOL;         (* Optical sensor detecting PCB at fluxer station entry [BOOL] *)
    bPCB_PresentWaveEntry               : BOOL;         (* Optical sensor detecting PCB at solder pot entry [BOOL] *)
    bPCB_PresentWaveExit                : BOOL;         (* Optical sensor detecting PCB at solder pot exit [BOOL] *)
    bPCB_PresentOutfeedGate             : BOOL;         (* Optical sensor detecting PCB at machine exit gate [BOOL] *)
    rFingerCleanerSolventLevel          : REAL;         (* Titanium finger wash bath solvent reservoir level [%] *)

    (* ==================== DUAL-CHANNEL SAFETY INPUTS (CAT 4 / PL e) ==================== *)
    bSafetyEmergencyStopChannelA        : BOOL;         (* Master Emergency Stop pushbuttons Circuit Channel A [BOOL] *)
    bSafetyEmergencyStopChannelB        : BOOL;         (* Master Emergency Stop pushbuttons Circuit Channel B [BOOL] *)
    bSafetyHoodAccessSwitchChannelA     : BOOL;         (* Machine maintenance cover interlock switch Channel A [BOOL] *)
    bSafetyHoodAccessSwitchChannelB     : BOOL;         (* Machine maintenance cover interlock switch Channel B [BOOL] *)
    bSafetySolderPotThermalCutoutChA    : BOOL;         (* Hardware independent thermal cutout thermostat Ch A [BOOL] *)
    bSafetySolderPotThermalCutoutChB    : BOOL;         (* Hardware independent thermal cutout thermostat Ch B [BOOL] *)
    bSafetyExhaustAirflowSwitchChA      : BOOL;         (* Exhaust ventilation duct differential pressure Ch A [BOOL] *)
    bSafetyExhaustAirflowSwitchChB      : BOOL;         (* Exhaust ventilation duct differential pressure Ch B [BOOL] *)
    bSafetyO2DepletionAreaMonitorChA    : BOOL;         (* Factory floor ambient O2 depletion safety sensor Ch A [BOOL] *)
    bSafetyO2DepletionAreaMonitorChB    : BOOL;         (* Factory floor ambient O2 depletion safety sensor Ch B [BOOL] *)
END_VAR
VAR_OUTPUT
    (* ==================== SYSTEM STATUS & PACKML ANNUNCIATION ==================== *)
    bSystemReady                        : BOOL;         (* Machine ready for automatic production cycle [BOOL] *)
    bSystemActive                       : BOOL;         (* Machine currently running production cycle [BOOL] *)
    bSystemFaulted                      : BOOL;         (* Machine in latched fault condition [BOOL] *)
    bSystemWarning                      : BOOL;         (* Machine operating with non-critical process warning [BOOL] *)
    nPackML_StateCurrent                : DINT;         (* PackML 17-state finite state machine enumerator [DINT] *)
    sPackML_StateName                   : STRING(32);   (* PackML state textual description string [STRING] *)
    tCycleDwellTimeAccumulated          : TIME;         (* Active cycle duration accumulated timer [TIME] *)

    (* ==================== ULTRASONIC FLUXER ACTUATOR COMMANDS ==================== *)
    rFluxDeliveryPumpPWM_Cmd            : REAL;         (* Precision micro-gear metering pump speed command [%] *)
    rFluxAtomizationAirValve_Cmd        : REAL;         (* Nozzle atomization shaping air regulator command [%] *)
    rUltrasonicGeneratorPower_Cmd       : REAL;         (* Ultrasonic piezoceramic generator power setpoint [W] *)
    rFluxerAxisX_TargetPos              : REAL;         (* Fluxer transverse scanning carriage target position [mm] *)
    rFluxerAxisX_TargetVel              : REAL;         (* Fluxer transverse scanning carriage velocity command [mm/s] *)
    rFluxerAxisY_TargetPos              : REAL;         (* Fluxer longitudinal carriage target position [mm] *)
    bFluxSprayDischargeActive           : BOOL;         (* Ultrasonic spray solenoid valve energized status [BOOL] *)

    (* ==================== PREHEAT TUNNEL ACTUATOR COMMANDS ==================== *)
    rPreheatZone1_SCR_BottomHeaterDuty  : REAL;         (* Zone 1 bottom quartz IR thyristor power duty cycle [%] *)
    rPreheatZone1_TopConvectHeaterDuty  : REAL;         (* Zone 1 top convection heater thyristor duty cycle [%] *)
    rPreheatZone2_SCR_BottomHeaterDuty  : REAL;         (* Zone 2 bottom quartz IR thyristor power duty cycle [%] *)
    rPreheatZone2_TopConvectHeaterDuty  : REAL;         (* Zone 2 top convection heater thyristor duty cycle [%] *)
    rPreheatZone3_SCR_BottomHeaterDuty  : REAL;         (* Zone 3 bottom quartz IR thyristor power duty cycle [%] *)
    rPreheatZone3_TopConvectHeaterDuty  : REAL;         (* Zone 3 top convection heater thyristor duty cycle [%] *)
    rPreheatZone4_SCR_BottomHeaterDuty  : REAL;         (* Zone 4 bottom rapid-response IR thyristor duty [%] *)
    rPreheatZone4_TopConvectHeaterDuty  : REAL;         (* Zone 4 top convection heater thyristor duty cycle [%] *)
    rPreheatBlowerInverterSpeed_Zone1   : REAL;         (* Zone 1 top convection blower speed reference [RPM] *)
    rPreheatBlowerInverterSpeed_Zone2   : REAL;         (* Zone 2 top convection blower speed reference [RPM] *)
    rPreheatBlowerInverterSpeed_Zone3   : REAL;         (* Zone 3 top convection blower speed reference [RPM] *)
    rPreheatBlowerInverterSpeed_Zone4   : REAL;         (* Zone 4 top convection blower speed reference [RPM] *)

    (* ==================== DUAL SOLDER WAVE & POT ACTUATORS ==================== *)
    rSolderPotHeatersSCR_DutyCycle      : REAL;         (* Solder pot primary immersion heaters SCR duty cycle [%] *)
    rChipWavePumpSpeedCmd               : REAL;         (* Chip wave turbulent pump inverter speed setpoint [%] *)
    rLaminarWavePumpSpeedCmd            : REAL;         (* Laminar wave finishing pump inverter speed setpoint [%] *)
    rSolderBarFeederMotorSpeedCmd       : REAL;         (* Solder ingot advance feeder motor velocity command [mm/s] *)
    bSolderBarFeederAdvanceActive       : BOOL;         (* Solder ingot feed drive active forward feeding [BOOL] *)
    bDrossSkimmerSweepActive            : BOOL;         (* Motorized dross skimmer paddle active sweep cycle [BOOL] *)

    (* ==================== NITROGEN TUNNEL INERTION ACTUATORS ==================== *)
    rN2ProportionalValveMainPot_Cmd     : REAL;         (* Main solder pot N2 mass flow controller command [Nm3/h] *)
    rN2ProportionalValvePreheat_Cmd     : REAL;         (* Preheat tunnel N2 mass flow controller command [Nm3/h] *)
    rN2ProportionalValveEntryCurtain_Cmd: REAL;         (* Entry gas knife curtain N2 flow command [Nm3/h] *)
    rN2ProportionalValveExitCurtain_Cmd : REAL;         (* Exit gas knife curtain N2 flow command [Nm3/h] *)
    bN2EmergencyExhaustVentOpenCmd      : BOOL;         (* Fast-acting N2 tunnel depressurization valve command [BOOL] *)

    (* ==================== TITANIUM FINGER CONVEYOR ACTUATORS ==================== *)
    rConveyorDriveVelocityTarget        : REAL;         (* Conveyor titanium chain drive servo velocity reference [mm/s] *)
    rConveyorRailWidthTarget            : REAL;         (* Motorized conveyor rail width adjustment target [mm] *)
    rConveyorInclineAngleTarget         : REAL;         (* Motorized chassis tilt inclination angle target [deg] *)
    bFingerCleanerPumpActive            : BOOL;         (* Titanium finger wash solvent pump contactor command [BOOL] *)
    bFingerCleanerBrushesActive         : BOOL;         (* Titanium finger rotating brush motor contactor command [BOOL] *)

    (* ==================== SAFETY INSTRUMENTED ACTUATORS (CAT 4 / PL e) ==================== *)
    bSafetyMasterContactorA_Cmd         : BOOL;         (* Safety master power contactor drop coil Channel A [BOOL] *)
    bSafetyMasterContactorB_Cmd         : BOOL;         (* Safety master power contactor drop coil Channel B [BOOL] *)
    bSafetySolderHeatersDropContactor   : BOOL;         (* Independent solder pot heater safety drop contactor [BOOL] *)
    bSafetyN2EmergencyShutoffValve      : BOOL;         (* Nitrogen main infeed safety slam-shut solenoid valve [BOOL] *)
    bSafetyWavePumpsSafeTorqueOff       : BOOL;         (* Electromagnetic solder wave pumps Safe Torque Off (STO) [BOOL] *)
    bSafetyConveyorSafeTorqueOff        : BOOL;         (* Conveyor finger chain drive Safe Torque Off (STO) [BOOL] *)

    (* ==================== VOTED CYBER-PHYSICAL SENSOR OUTPUTS ==================== *)
    rVotedSolderPotTemperature          : REAL;         (* 2oo3 TMR voted bulk solder pot temperature [deg C] *)
    rVotedChamberResidualO2             : REAL;         (* 2oo3 TMR voted wave chamber residual oxygen [ppm] *)
    rVotedExitPyrometerTemperature      : REAL;         (* 2oo3 TMR voted PCB top exit pyrometer reading [deg C] *)
    rVotedN2SupplyPressure              : REAL;         (* 2oo3 TMR voted nitrogen supply infeed pressure [bar] *)
    rCalculatedWaveContactLength        : REAL;         (* Dynamic calculated molten solder contact length [mm] *)
    rCalculatedSolderDwellTime          : REAL;         (* Dynamic calculated molten solder immersion dwell time [s] *)

    (* ==================== INDUSTRIAL TELEMETRY & SPC METRICS ==================== *)
    dwStatusWord01                      : DWORD;        (* 32-bit packed system operational status register [DWORD] *)
    dwStatusWord02                      : DWORD;        (* 32-bit packed subsystem enable and interlock register [DWORD] *)
    dwDiagnosticWord                    : DWORD;        (* 32-bit packed 2oo3 TMR sensor health register [DWORD] *)
    dwAlarmWord01                       : DWORD;        (* 32-bit packed ISA-18.2 active process alarms register 1 [DWORD] *)
    dwAlarmWord02                       : DWORD;        (* 32-bit packed ISA-18.2 active process alarms register 2 [DWORD] *)
    rSPC_Cpk_PeakPCBTemp                : REAL;         (* Statistical process capability Cpk for peak PCB temp [REAL] *)
    rSPC_Cpk_SolderDwellTime            : REAL;         (* Statistical process capability Cpk for wave dwell time [REAL] *)
    rSPC_Cpk_ResidualO2                 : REAL;         (* Statistical process capability Cpk for residual O2 [REAL] *)
    rSPC_Cpk_FluxDeposition             : REAL;         (* Statistical process capability Cpk for flux deposition [REAL] *)
    dintTotalPCBsProcessedCounter       : DINT;         (* Total completed PCB manufacturing counter [DINT] *)
END_VAR
VAR
    (* ==================================================================================================== *)
    (* 8-STATE DISCRETE CYBER-PHYSICAL STATE-SPACE MATRICES & VECTORS *)
    (* System model: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k] *)
    (* ==================================================================================================== *)
    A_mat                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    B_mat                               : ARRAY[1..8, 1..6] OF REAL; (* Discrete control input matrix B (8x6) *)
    C_mat                               : ARRAY[1..8, 1..8] OF REAL; (* Discrete state observation matrix C (8x8) *)
    D_mat                               : ARRAY[1..8, 1..6] OF REAL; (* Discrete direct feedthrough matrix D (8x6) *)
    x_state                             : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector x[1..8] *)
    x_pred                              : ARRAY[1..8] OF REAL;       (* One-step forward predicted state vector x_pred[1..8] *)
    x_target                            : ARRAY[1..8] OF REAL;       (* Dynamic reference setpoint state vector x_ref[1..8] *)
    y_obs                               : ARRAY[1..8] OF REAL;       (* Sensor observation output vector y_obs[1..8] *)
    u_act                               : ARRAY[1..6] OF REAL;       (* Cyber-physical plant control input vector u[1..6] *)

    (* ==================================================================================================== *)
    (* MODEL PREDICTIVE CONTROL (MPC) HORIZON (N=8) VARIABLES & UNROLLED MATRICES *)
    (* J = sum_{k=0..7} [ e_k^T * Q * e_k + u_k^T * R * u_k + du_k^T * S * du_k ] + e_8^T * P * e_8 *)
    (* ==================================================================================================== *)
    Q_diag                              : ARRAY[1..8] OF REAL;       (* State tracking error quadratic penalty weights *)
    R_diag                              : ARRAY[1..6] OF REAL;       (* Control actuator effort quadratic penalty weights *)
    S_diag                              : ARRAY[1..6] OF REAL;       (* Actuator rate-of-change slew penalty weights *)
    P_terminal                          : ARRAY[1..8] OF REAL;       (* Horizon terminal state quadratic cost weights *)

    mpc_X_step0                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=0 *)
    mpc_X_step1                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=1 *)
    mpc_X_step2                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=2 *)
    mpc_X_step3                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=3 *)
    mpc_X_step4                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=4 *)
    mpc_X_step5                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=5 *)
    mpc_X_step6                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=6 *)
    mpc_X_step7                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=7 *)
    mpc_X_step8                       : ARRAY[1..8] OF REAL;       (* MPC state vector at prediction horizon step k=8 *)
    mpc_U_step0                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=0 *)
    mpc_U_step1                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=1 *)
    mpc_U_step2                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=2 *)
    mpc_U_step3                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=3 *)
    mpc_U_step4                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=4 *)
    mpc_U_step5                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=5 *)
    mpc_U_step6                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=6 *)
    mpc_U_step7                       : ARRAY[1..6] OF REAL;       (* MPC control vector at prediction horizon step k=7 *)
    mpc_Lambda_step0                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=0 *)
    mpc_Lambda_step1                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=1 *)
    mpc_Lambda_step2                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=2 *)
    mpc_Lambda_step3                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=3 *)
    mpc_Lambda_step4                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=4 *)
    mpc_Lambda_step5                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=5 *)
    mpc_Lambda_step6                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=6 *)
    mpc_Lambda_step7                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=7 *)
    mpc_Lambda_step8                  : ARRAY[1..8] OF REAL;       (* MPC adjoint costate vector at step k=8 *)
    mpc_GradU_step0                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=0 *)
    mpc_GradU_step1                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=1 *)
    mpc_GradU_step2                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=2 *)
    mpc_GradU_step3                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=3 *)
    mpc_GradU_step4                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=4 *)
    mpc_GradU_step5                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=5 *)
    mpc_GradU_step6                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=6 *)
    mpc_GradU_step7                   : ARRAY[1..6] OF REAL;       (* Cost functional gradient w.r.t control input at step k=7 *)
    rMPC_AlphaLearningRate              : REAL := 0.0125;            (* Projected gradient descent step size alpha *)
    rMPC_TotalPredictedCost             : REAL;                      (* Horizon total accumulated quadratic cost functional *)
    rTempSum                            : REAL;                      (* Floating-point matrix accumulation temporary register *)
    rTempDiff                           : REAL;                      (* Floating-point error difference temporary register *)
    rRampStep                           : REAL;                      (* Maximum actuator ramp slew step allowed per cycle *)
    rMPC_SolderPotDutyOptimal           : REAL;                      (* Receding horizon extracted solder pot duty setpoint [%] *)
    rMPC_PreheatDutyOptimal             : REAL;                      (* Receding horizon extracted preheat zone 4 duty setpoint [%] *)
    rMPC_ChipWaveSpeedOptimal           : REAL;                      (* Receding horizon extracted chip wave pump setpoint [%] *)
    rMPC_LaminarWaveSpeedOptimal        : REAL;                      (* Receding horizon extracted laminar wave pump setpoint [%] *)
    rMPC_N2FlowOptimal                  : REAL;                      (* Receding horizon extracted N2 chamber flow setpoint [Nm3/h] *)
    rMPC_ConveyorSpeedOptimal           : REAL;                      (* Receding horizon extracted conveyor speed setpoint [mm/s] *)

    (* ==================================================================================================== *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING SUITE DATA STRUCTURES *)
    (* ==================================================================================================== *)
    (* --- TMR Triad 1 Internal State Variables --- *)
    rTMR1_DiffAB                    : REAL; (* Absolute residual between channels A and B *)
    rTMR1_DiffBC                    : REAL; (* Absolute residual between channels B and C *)
    rTMR1_DiffCA                    : REAL; (* Absolute residual between channels C and A *)
    rTMR1_DiscrepancyThreshold      : REAL; (* Configured maximum allowable channel divergence *)
    tTMR1_DiscrepancyTimer          : TIME; (* Accumulated channel discrepancy persistence timer *)
    tTMR1_DiscrepancyMaxTolerance   : TIME; (* Persistent fault qualification trip timeout *)
    bTMR1_ChannelAFault             : BOOL; (* Channel A diagnosed persistent fault latch *)
    bTMR1_ChannelBFault             : BOOL; (* Channel B diagnosed persistent fault latch *)
    bTMR1_ChannelCFault             : BOOL; (* Channel C diagnosed persistent fault latch *)
    bTMR1_DegradedMode              : BOOL; (* Triad operating in 2-channel degraded mode *)
    nTMR1_ActiveHealthyChannels     : INT;  (* Count of verified healthy channels [1..3] *)
    rTMR1_VotedRawValue             : REAL; (* Instantaneous voted median value *)
    rTMR1_VotedValueFiltered        : REAL; (* First-order low-pass bumpless filtered output *)
    rTMR1_ChannelA_BiasAccum        : REAL; (* Channel A drift bias tracking register *)
    rTMR1_ChannelB_BiasAccum        : REAL; (* Channel B drift bias tracking register *)
    rTMR1_ChannelC_BiasAccum        : REAL; (* Channel C drift bias tracking register *)
    (* --- TMR Triad 2 Internal State Variables --- *)
    rTMR2_DiffAB                    : REAL; (* Absolute residual between channels A and B *)
    rTMR2_DiffBC                    : REAL; (* Absolute residual between channels B and C *)
    rTMR2_DiffCA                    : REAL; (* Absolute residual between channels C and A *)
    rTMR2_DiscrepancyThreshold      : REAL; (* Configured maximum allowable channel divergence *)
    tTMR2_DiscrepancyTimer          : TIME; (* Accumulated channel discrepancy persistence timer *)
    tTMR2_DiscrepancyMaxTolerance   : TIME; (* Persistent fault qualification trip timeout *)
    bTMR2_ChannelAFault             : BOOL; (* Channel A diagnosed persistent fault latch *)
    bTMR2_ChannelBFault             : BOOL; (* Channel B diagnosed persistent fault latch *)
    bTMR2_ChannelCFault             : BOOL; (* Channel C diagnosed persistent fault latch *)
    bTMR2_DegradedMode              : BOOL; (* Triad operating in 2-channel degraded mode *)
    nTMR2_ActiveHealthyChannels     : INT;  (* Count of verified healthy channels [1..3] *)
    rTMR2_VotedRawValue             : REAL; (* Instantaneous voted median value *)
    rTMR2_VotedValueFiltered        : REAL; (* First-order low-pass bumpless filtered output *)
    rTMR2_ChannelA_BiasAccum        : REAL; (* Channel A drift bias tracking register *)
    rTMR2_ChannelB_BiasAccum        : REAL; (* Channel B drift bias tracking register *)
    rTMR2_ChannelC_BiasAccum        : REAL; (* Channel C drift bias tracking register *)
    (* --- TMR Triad 3 Internal State Variables --- *)
    rTMR3_DiffAB                    : REAL; (* Absolute residual between channels A and B *)
    rTMR3_DiffBC                    : REAL; (* Absolute residual between channels B and C *)
    rTMR3_DiffCA                    : REAL; (* Absolute residual between channels C and A *)
    rTMR3_DiscrepancyThreshold      : REAL; (* Configured maximum allowable channel divergence *)
    tTMR3_DiscrepancyTimer          : TIME; (* Accumulated channel discrepancy persistence timer *)
    tTMR3_DiscrepancyMaxTolerance   : TIME; (* Persistent fault qualification trip timeout *)
    bTMR3_ChannelAFault             : BOOL; (* Channel A diagnosed persistent fault latch *)
    bTMR3_ChannelBFault             : BOOL; (* Channel B diagnosed persistent fault latch *)
    bTMR3_ChannelCFault             : BOOL; (* Channel C diagnosed persistent fault latch *)
    bTMR3_DegradedMode              : BOOL; (* Triad operating in 2-channel degraded mode *)
    nTMR3_ActiveHealthyChannels     : INT;  (* Count of verified healthy channels [1..3] *)
    rTMR3_VotedRawValue             : REAL; (* Instantaneous voted median value *)
    rTMR3_VotedValueFiltered        : REAL; (* First-order low-pass bumpless filtered output *)
    rTMR3_ChannelA_BiasAccum        : REAL; (* Channel A drift bias tracking register *)
    rTMR3_ChannelB_BiasAccum        : REAL; (* Channel B drift bias tracking register *)
    rTMR3_ChannelC_BiasAccum        : REAL; (* Channel C drift bias tracking register *)
    (* --- TMR Triad 4 Internal State Variables --- *)
    rTMR4_DiffAB                    : REAL; (* Absolute residual between channels A and B *)
    rTMR4_DiffBC                    : REAL; (* Absolute residual between channels B and C *)
    rTMR4_DiffCA                    : REAL; (* Absolute residual between channels C and A *)
    rTMR4_DiscrepancyThreshold      : REAL; (* Configured maximum allowable channel divergence *)
    tTMR4_DiscrepancyTimer          : TIME; (* Accumulated channel discrepancy persistence timer *)
    tTMR4_DiscrepancyMaxTolerance   : TIME; (* Persistent fault qualification trip timeout *)
    bTMR4_ChannelAFault             : BOOL; (* Channel A diagnosed persistent fault latch *)
    bTMR4_ChannelBFault             : BOOL; (* Channel B diagnosed persistent fault latch *)
    bTMR4_ChannelCFault             : BOOL; (* Channel C diagnosed persistent fault latch *)
    bTMR4_DegradedMode              : BOOL; (* Triad operating in 2-channel degraded mode *)
    nTMR4_ActiveHealthyChannels     : INT;  (* Count of verified healthy channels [1..3] *)
    rTMR4_VotedRawValue             : REAL; (* Instantaneous voted median value *)
    rTMR4_VotedValueFiltered        : REAL; (* First-order low-pass bumpless filtered output *)
    rTMR4_ChannelA_BiasAccum        : REAL; (* Channel A drift bias tracking register *)
    rTMR4_ChannelB_BiasAccum        : REAL; (* Channel B drift bias tracking register *)
    rTMR4_ChannelC_BiasAccum        : REAL; (* Channel C drift bias tracking register *)

    (* ==================================================================================================== *)
    (* PACKML 17-STAGE FINITE STATE MACHINE STATE VARIABLES & TIMERS *)
    (* ==================================================================================================== *)
    nPackML_StateTarget                 : DINT;         (* PackML commanded target transition state *)
    nPackML_StatePrevious               : DINT;         (* PackML predecessor operational state *)
    tPackML_StateDwellTimer             : TIME;         (* In-state residence dwell accumulation timer *)
    bPackML_StateComplete               : BOOL;         (* Current transitional state completion flag *)
    bStartingPurgeComplete              : BOOL;         (* N2 tunnel starting pre-purge finished flag *)
    bSolderPotThermalReady              : BOOL;         (* Solder pot reached liquidus process temperature *)
    bPreheatZonesThermalReady           : BOOL;         (* Preheat zones 1-4 stabilized at recipe targets *)
    bN2OxygenBoundaryReady              : BOOL;         (* Wave chamber O2 < 50 ppm boundary verified *)
    bDualWavePumpsRunningReady          : BOOL;         (* Dual solder wave pumps stabilized at production height *)
    tStartingPurgeTimer                 : TIME;         (* Pre-purge inertion countdown timer *)

    (* ==================================================================================================== *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS (24 PRIORITIZED ALARMS) *)
    (* ==================================================================================================== *)
    bAlarm01_Trip                : BOOL; (* Alarm 01 instantaneous limit threshold trip condition *)
    bAlarm01_Latched             : BOOL; (* Alarm 01 latched active annunciated state *)
    bAlarm01_Ack                 : BOOL; (* Alarm 01 operator acknowledged state *)
    tAlarm01_DebounceTimer       : TIME; (* Alarm 01 debounce confirmation delay timer *)
    rAlarm01_TripSetpoint        : REAL; (* Alarm 01 engineering limit trip threshold *)
    rAlarm01_DeadbandHysteresis  : REAL; (* Alarm 01 recovery deadband hysteresis *)
    bAlarm02_Trip                : BOOL; (* Alarm 02 instantaneous limit threshold trip condition *)
    bAlarm02_Latched             : BOOL; (* Alarm 02 latched active annunciated state *)
    bAlarm02_Ack                 : BOOL; (* Alarm 02 operator acknowledged state *)
    tAlarm02_DebounceTimer       : TIME; (* Alarm 02 debounce confirmation delay timer *)
    rAlarm02_TripSetpoint        : REAL; (* Alarm 02 engineering limit trip threshold *)
    rAlarm02_DeadbandHysteresis  : REAL; (* Alarm 02 recovery deadband hysteresis *)
    bAlarm03_Trip                : BOOL; (* Alarm 03 instantaneous limit threshold trip condition *)
    bAlarm03_Latched             : BOOL; (* Alarm 03 latched active annunciated state *)
    bAlarm03_Ack                 : BOOL; (* Alarm 03 operator acknowledged state *)
    tAlarm03_DebounceTimer       : TIME; (* Alarm 03 debounce confirmation delay timer *)
    rAlarm03_TripSetpoint        : REAL; (* Alarm 03 engineering limit trip threshold *)
    rAlarm03_DeadbandHysteresis  : REAL; (* Alarm 03 recovery deadband hysteresis *)
    bAlarm04_Trip                : BOOL; (* Alarm 04 instantaneous limit threshold trip condition *)
    bAlarm04_Latched             : BOOL; (* Alarm 04 latched active annunciated state *)
    bAlarm04_Ack                 : BOOL; (* Alarm 04 operator acknowledged state *)
    tAlarm04_DebounceTimer       : TIME; (* Alarm 04 debounce confirmation delay timer *)
    rAlarm04_TripSetpoint        : REAL; (* Alarm 04 engineering limit trip threshold *)
    rAlarm04_DeadbandHysteresis  : REAL; (* Alarm 04 recovery deadband hysteresis *)
    bAlarm05_Trip                : BOOL; (* Alarm 05 instantaneous limit threshold trip condition *)
    bAlarm05_Latched             : BOOL; (* Alarm 05 latched active annunciated state *)
    bAlarm05_Ack                 : BOOL; (* Alarm 05 operator acknowledged state *)
    tAlarm05_DebounceTimer       : TIME; (* Alarm 05 debounce confirmation delay timer *)
    rAlarm05_TripSetpoint        : REAL; (* Alarm 05 engineering limit trip threshold *)
    rAlarm05_DeadbandHysteresis  : REAL; (* Alarm 05 recovery deadband hysteresis *)
    bAlarm06_Trip                : BOOL; (* Alarm 06 instantaneous limit threshold trip condition *)
    bAlarm06_Latched             : BOOL; (* Alarm 06 latched active annunciated state *)
    bAlarm06_Ack                 : BOOL; (* Alarm 06 operator acknowledged state *)
    tAlarm06_DebounceTimer       : TIME; (* Alarm 06 debounce confirmation delay timer *)
    rAlarm06_TripSetpoint        : REAL; (* Alarm 06 engineering limit trip threshold *)
    rAlarm06_DeadbandHysteresis  : REAL; (* Alarm 06 recovery deadband hysteresis *)
    bAlarm07_Trip                : BOOL; (* Alarm 07 instantaneous limit threshold trip condition *)
    bAlarm07_Latched             : BOOL; (* Alarm 07 latched active annunciated state *)
    bAlarm07_Ack                 : BOOL; (* Alarm 07 operator acknowledged state *)
    tAlarm07_DebounceTimer       : TIME; (* Alarm 07 debounce confirmation delay timer *)
    rAlarm07_TripSetpoint        : REAL; (* Alarm 07 engineering limit trip threshold *)
    rAlarm07_DeadbandHysteresis  : REAL; (* Alarm 07 recovery deadband hysteresis *)
    bAlarm08_Trip                : BOOL; (* Alarm 08 instantaneous limit threshold trip condition *)
    bAlarm08_Latched             : BOOL; (* Alarm 08 latched active annunciated state *)
    bAlarm08_Ack                 : BOOL; (* Alarm 08 operator acknowledged state *)
    tAlarm08_DebounceTimer       : TIME; (* Alarm 08 debounce confirmation delay timer *)
    rAlarm08_TripSetpoint        : REAL; (* Alarm 08 engineering limit trip threshold *)
    rAlarm08_DeadbandHysteresis  : REAL; (* Alarm 08 recovery deadband hysteresis *)
    bAlarm09_Trip                : BOOL; (* Alarm 09 instantaneous limit threshold trip condition *)
    bAlarm09_Latched             : BOOL; (* Alarm 09 latched active annunciated state *)
    bAlarm09_Ack                 : BOOL; (* Alarm 09 operator acknowledged state *)
    tAlarm09_DebounceTimer       : TIME; (* Alarm 09 debounce confirmation delay timer *)
    rAlarm09_TripSetpoint        : REAL; (* Alarm 09 engineering limit trip threshold *)
    rAlarm09_DeadbandHysteresis  : REAL; (* Alarm 09 recovery deadband hysteresis *)
    bAlarm10_Trip                : BOOL; (* Alarm 10 instantaneous limit threshold trip condition *)
    bAlarm10_Latched             : BOOL; (* Alarm 10 latched active annunciated state *)
    bAlarm10_Ack                 : BOOL; (* Alarm 10 operator acknowledged state *)
    tAlarm10_DebounceTimer       : TIME; (* Alarm 10 debounce confirmation delay timer *)
    rAlarm10_TripSetpoint        : REAL; (* Alarm 10 engineering limit trip threshold *)
    rAlarm10_DeadbandHysteresis  : REAL; (* Alarm 10 recovery deadband hysteresis *)
    bAlarm11_Trip                : BOOL; (* Alarm 11 instantaneous limit threshold trip condition *)
    bAlarm11_Latched             : BOOL; (* Alarm 11 latched active annunciated state *)
    bAlarm11_Ack                 : BOOL; (* Alarm 11 operator acknowledged state *)
    tAlarm11_DebounceTimer       : TIME; (* Alarm 11 debounce confirmation delay timer *)
    rAlarm11_TripSetpoint        : REAL; (* Alarm 11 engineering limit trip threshold *)
    rAlarm11_DeadbandHysteresis  : REAL; (* Alarm 11 recovery deadband hysteresis *)
    bAlarm12_Trip                : BOOL; (* Alarm 12 instantaneous limit threshold trip condition *)
    bAlarm12_Latched             : BOOL; (* Alarm 12 latched active annunciated state *)
    bAlarm12_Ack                 : BOOL; (* Alarm 12 operator acknowledged state *)
    tAlarm12_DebounceTimer       : TIME; (* Alarm 12 debounce confirmation delay timer *)
    rAlarm12_TripSetpoint        : REAL; (* Alarm 12 engineering limit trip threshold *)
    rAlarm12_DeadbandHysteresis  : REAL; (* Alarm 12 recovery deadband hysteresis *)
    bAlarm13_Trip                : BOOL; (* Alarm 13 instantaneous limit threshold trip condition *)
    bAlarm13_Latched             : BOOL; (* Alarm 13 latched active annunciated state *)
    bAlarm13_Ack                 : BOOL; (* Alarm 13 operator acknowledged state *)
    tAlarm13_DebounceTimer       : TIME; (* Alarm 13 debounce confirmation delay timer *)
    rAlarm13_TripSetpoint        : REAL; (* Alarm 13 engineering limit trip threshold *)
    rAlarm13_DeadbandHysteresis  : REAL; (* Alarm 13 recovery deadband hysteresis *)
    bAlarm14_Trip                : BOOL; (* Alarm 14 instantaneous limit threshold trip condition *)
    bAlarm14_Latched             : BOOL; (* Alarm 14 latched active annunciated state *)
    bAlarm14_Ack                 : BOOL; (* Alarm 14 operator acknowledged state *)
    tAlarm14_DebounceTimer       : TIME; (* Alarm 14 debounce confirmation delay timer *)
    rAlarm14_TripSetpoint        : REAL; (* Alarm 14 engineering limit trip threshold *)
    rAlarm14_DeadbandHysteresis  : REAL; (* Alarm 14 recovery deadband hysteresis *)
    bAlarm15_Trip                : BOOL; (* Alarm 15 instantaneous limit threshold trip condition *)
    bAlarm15_Latched             : BOOL; (* Alarm 15 latched active annunciated state *)
    bAlarm15_Ack                 : BOOL; (* Alarm 15 operator acknowledged state *)
    tAlarm15_DebounceTimer       : TIME; (* Alarm 15 debounce confirmation delay timer *)
    rAlarm15_TripSetpoint        : REAL; (* Alarm 15 engineering limit trip threshold *)
    rAlarm15_DeadbandHysteresis  : REAL; (* Alarm 15 recovery deadband hysteresis *)
    bAlarm16_Trip                : BOOL; (* Alarm 16 instantaneous limit threshold trip condition *)
    bAlarm16_Latched             : BOOL; (* Alarm 16 latched active annunciated state *)
    bAlarm16_Ack                 : BOOL; (* Alarm 16 operator acknowledged state *)
    tAlarm16_DebounceTimer       : TIME; (* Alarm 16 debounce confirmation delay timer *)
    rAlarm16_TripSetpoint        : REAL; (* Alarm 16 engineering limit trip threshold *)
    rAlarm16_DeadbandHysteresis  : REAL; (* Alarm 16 recovery deadband hysteresis *)
    bAlarm17_Trip                : BOOL; (* Alarm 17 instantaneous limit threshold trip condition *)
    bAlarm17_Latched             : BOOL; (* Alarm 17 latched active annunciated state *)
    bAlarm17_Ack                 : BOOL; (* Alarm 17 operator acknowledged state *)
    tAlarm17_DebounceTimer       : TIME; (* Alarm 17 debounce confirmation delay timer *)
    rAlarm17_TripSetpoint        : REAL; (* Alarm 17 engineering limit trip threshold *)
    rAlarm17_DeadbandHysteresis  : REAL; (* Alarm 17 recovery deadband hysteresis *)
    bAlarm18_Trip                : BOOL; (* Alarm 18 instantaneous limit threshold trip condition *)
    bAlarm18_Latched             : BOOL; (* Alarm 18 latched active annunciated state *)
    bAlarm18_Ack                 : BOOL; (* Alarm 18 operator acknowledged state *)
    tAlarm18_DebounceTimer       : TIME; (* Alarm 18 debounce confirmation delay timer *)
    rAlarm18_TripSetpoint        : REAL; (* Alarm 18 engineering limit trip threshold *)
    rAlarm18_DeadbandHysteresis  : REAL; (* Alarm 18 recovery deadband hysteresis *)
    bAlarm19_Trip                : BOOL; (* Alarm 19 instantaneous limit threshold trip condition *)
    bAlarm19_Latched             : BOOL; (* Alarm 19 latched active annunciated state *)
    bAlarm19_Ack                 : BOOL; (* Alarm 19 operator acknowledged state *)
    tAlarm19_DebounceTimer       : TIME; (* Alarm 19 debounce confirmation delay timer *)
    rAlarm19_TripSetpoint        : REAL; (* Alarm 19 engineering limit trip threshold *)
    rAlarm19_DeadbandHysteresis  : REAL; (* Alarm 19 recovery deadband hysteresis *)
    bAlarm20_Trip                : BOOL; (* Alarm 20 instantaneous limit threshold trip condition *)
    bAlarm20_Latched             : BOOL; (* Alarm 20 latched active annunciated state *)
    bAlarm20_Ack                 : BOOL; (* Alarm 20 operator acknowledged state *)
    tAlarm20_DebounceTimer       : TIME; (* Alarm 20 debounce confirmation delay timer *)
    rAlarm20_TripSetpoint        : REAL; (* Alarm 20 engineering limit trip threshold *)
    rAlarm20_DeadbandHysteresis  : REAL; (* Alarm 20 recovery deadband hysteresis *)
    bAlarm21_Trip                : BOOL; (* Alarm 21 instantaneous limit threshold trip condition *)
    bAlarm21_Latched             : BOOL; (* Alarm 21 latched active annunciated state *)
    bAlarm21_Ack                 : BOOL; (* Alarm 21 operator acknowledged state *)
    tAlarm21_DebounceTimer       : TIME; (* Alarm 21 debounce confirmation delay timer *)
    rAlarm21_TripSetpoint        : REAL; (* Alarm 21 engineering limit trip threshold *)
    rAlarm21_DeadbandHysteresis  : REAL; (* Alarm 21 recovery deadband hysteresis *)
    bAlarm22_Trip                : BOOL; (* Alarm 22 instantaneous limit threshold trip condition *)
    bAlarm22_Latched             : BOOL; (* Alarm 22 latched active annunciated state *)
    bAlarm22_Ack                 : BOOL; (* Alarm 22 operator acknowledged state *)
    tAlarm22_DebounceTimer       : TIME; (* Alarm 22 debounce confirmation delay timer *)
    rAlarm22_TripSetpoint        : REAL; (* Alarm 22 engineering limit trip threshold *)
    rAlarm22_DeadbandHysteresis  : REAL; (* Alarm 22 recovery deadband hysteresis *)
    bAlarm23_Trip                : BOOL; (* Alarm 23 instantaneous limit threshold trip condition *)
    bAlarm23_Latched             : BOOL; (* Alarm 23 latched active annunciated state *)
    bAlarm23_Ack                 : BOOL; (* Alarm 23 operator acknowledged state *)
    tAlarm23_DebounceTimer       : TIME; (* Alarm 23 debounce confirmation delay timer *)
    rAlarm23_TripSetpoint        : REAL; (* Alarm 23 engineering limit trip threshold *)
    rAlarm23_DeadbandHysteresis  : REAL; (* Alarm 23 recovery deadband hysteresis *)
    bAlarm24_Trip                : BOOL; (* Alarm 24 instantaneous limit threshold trip condition *)
    bAlarm24_Latched             : BOOL; (* Alarm 24 latched active annunciated state *)
    bAlarm24_Ack                 : BOOL; (* Alarm 24 operator acknowledged state *)
    tAlarm24_DebounceTimer       : TIME; (* Alarm 24 debounce confirmation delay timer *)
    rAlarm24_TripSetpoint        : REAL; (* Alarm 24 engineering limit trip threshold *)
    rAlarm24_DeadbandHysteresis  : REAL; (* Alarm 24 recovery deadband hysteresis *)

    (* ==================================================================================================== *)
    (* ISO 13849-1 CATEGORY 4 / PL e SAFETY CROSS-MONITORING & INTERLOCKS *)
    (* ==================================================================================================== *)
    tSafetyDiscrepancyTimer_1      : TIME; (* Dual-channel discrepancy qualification timer 1 *)
    bSafetyChannelFaultLatched_1   : BOOL; (* Safety interlock discrepancy fault latch 1 *)
    tSafetyDiscrepancyTimer_2      : TIME; (* Dual-channel discrepancy qualification timer 2 *)
    bSafetyChannelFaultLatched_2   : BOOL; (* Safety interlock discrepancy fault latch 2 *)
    tSafetyDiscrepancyTimer_3      : TIME; (* Dual-channel discrepancy qualification timer 3 *)
    bSafetyChannelFaultLatched_3   : BOOL; (* Safety interlock discrepancy fault latch 3 *)
    tSafetyDiscrepancyTimer_4      : TIME; (* Dual-channel discrepancy qualification timer 4 *)
    bSafetyChannelFaultLatched_4   : BOOL; (* Safety interlock discrepancy fault latch 4 *)
    tSafetyDiscrepancyTimer_5      : TIME; (* Dual-channel discrepancy qualification timer 5 *)
    bSafetyChannelFaultLatched_5   : BOOL; (* Safety interlock discrepancy fault latch 5 *)
    tSafetyMaxDiscrepancyAllowed        : TIME := T#50MS; (* Maximum allowable cross-channel discrepancy *)
    bSafetySystemCircuitHealthy         : BOOL; (* All Cat 4 safety channels dual-closed and healthy *)

    (* ==================================================================================================== *)
    (* ULTRASONIC FLUXER & WAVE HYDRODYNAMICS PHYSICAL PROCESS VARIABLES *)
    (* ==================================================================================================== *)
    rFluxerRasterScanStep               : REAL;         (* Fluxer X-axis raster sweep current coordinate [mm] *)
    rFluxerRasterScanDirection          : REAL := 1.0;  (* Scan direction (+1.0 = forward, -1.0 = return) *)
    rFluxerDepositionDensityActual      : REAL;         (* Real-time calculated flux deposition density [ug/cm2] *)
    rCalculatedSauterDiameterD32        : REAL;         (* Ultrasonic droplet Sauter mean diameter D_32 [um] *)
    rChipWaveDynamicKineticHead         : REAL;         (* Chip wave dynamic turbulent kinetic pressure head [mm] *)
    rLaminarWavePeelBackAngle           : REAL;         (* Laminar wave exit meniscus separation angle [deg] *)
    rSolderAlloyDensity                 : REAL := 7380.0; (* Molten SAC305 mass density [kg/m3] *)
    rSolderAlloySurfaceTension          : REAL := 0.490;  (* Molten SAC305 surface tension [N/m] *)
    rSolderBarPusherFeedRateIntegral    : REAL;         (* Integrated molten consumption requiring bar feed [mm] *)
    tDrossSkimmerCycleTimer             : TIME;         (* Periodic dross paddle surface sweep timer *)

    (* ==================================================================================================== *)
    (* ROLLING 50-BATCH STATISTICAL PROCESS CONTROL (SPC) BUFFERS & VARIABLES *)
    (* ==================================================================================================== *)
    nSPC_BufferSampleCount              : INT := 0;     (* Current count of valid samples populated [0..50] *)
    nSPC_BufferWriteIndex               : INT := 1;     (* Circular FIFO buffer insertion pointer [1..50] *)
    aSPC_Buffer_PeakPCBTemp             : ARRAY[1..50] OF REAL; (* FIFO buffer: Peak PCB Top-Side Temp [deg C] *)
    aSPC_Buffer_SolderDwellTime         : ARRAY[1..50] OF REAL; (* FIFO buffer: Molten Solder Dwell Time [s] *)
    aSPC_Buffer_ResidualO2              : ARRAY[1..50] OF REAL; (* FIFO buffer: Chamber Residual O2 [ppm] *)
    aSPC_Buffer_FluxDeposition          : ARRAY[1..50] OF REAL; (* FIFO buffer: Flux Deposition [ug/cm2] *)
    rSPC_Mean_PeakPCBTemp               : REAL;         (* Sample mean of Peak PCB Top-Side Temp [deg C] *)
    rSPC_Variance_PeakPCBTemp           : REAL;         (* Sample variance of Peak PCB Top-Side Temp *)
    rSPC_StdDev_PeakPCBTemp             : REAL;         (* Standard deviation evaluated via Newton-Raphson *)
    rSPC_Mean_SolderDwellTime           : REAL;         (* Sample mean of Molten Solder Dwell Time [s] *)
    rSPC_Variance_SolderDwellTime       : REAL;         (* Sample variance of Solder Dwell Time *)
    rSPC_StdDev_SolderDwellTime         : REAL;         (* Standard deviation of Solder Dwell Time *)
    rSPC_Mean_ResidualO2                : REAL;         (* Sample mean of Chamber Residual O2 [ppm] *)
    rSPC_Variance_ResidualO2            : REAL;         (* Sample variance of Chamber Residual O2 *)
    rSPC_StdDev_ResidualO2              : REAL;         (* Standard deviation of Chamber Residual O2 *)
    rSPC_Mean_FluxDeposition            : REAL;         (* Sample mean of Flux Deposition [ug/cm2] *)
    rSPC_Variance_FluxDeposition        : REAL;         (* Sample variance of Flux Deposition *)
    rSPC_StdDev_FluxDeposition          : REAL;         (* Standard deviation of Flux Deposition *)
    rSPC_NR_Guess                       : REAL;         (* Newton-Raphson square root iteration register *)
    iSPC_LoopIndex                      : INT;          (* SPC calculation iterative loop index *)

    (* ==================================================================================================== *)
    (* CYCLIC TICK EXECUTION TIMERS & INTERNAL UTILITY REGISTERS *)
    (* ==================================================================================================== *)
    tCycleScanDeltaT                    : TIME := T#10MS; (* Nominal PLC controller cyclic task scan period *)
    rScanDeltaT_Seconds                 : REAL := 0.010;  (* Scan time expressed in floating-point seconds [s] *)
    bPCB_InProcessActive                : BOOL;         (* PCB actively progressing through solder tunnel *)
    rPCB_TravelPositionTunnel           : REAL;         (* Longitudinal displacement of PCB inside machine [mm] *)
    rActiveRecipeSolderTempTarget       : REAL := 258.0;  (* Active profile recipe solder pot setpoint [deg C] *)
    rActiveRecipePreheatTargetZone1     : REAL := 130.0;  (* Active profile recipe preheat zone 1 setpoint [deg C] *)
    rActiveRecipePreheatTargetZone2     : REAL := 155.0;  (* Active profile recipe preheat zone 2 setpoint [deg C] *)
    rActiveRecipePreheatTargetZone3     : REAL := 175.0;  (* Active profile recipe preheat zone 3 setpoint [deg C] *)
    rActiveRecipePreheatTargetZone4     : REAL := 190.0;  (* Active profile recipe preheat zone 4 setpoint [deg C] *)
    rActiveRecipePCBExitTempTarget      : REAL := 115.0;  (* Active profile recipe PCB top exit setpoint [deg C] *)
    rActiveRecipeChipWaveHeightTarget   : REAL := 8.50;   (* Active profile recipe chip wave height target [mm] *)
    rActiveRecipeLaminarWaveHeightTarget: REAL := 9.20;   (* Active profile recipe laminar wave height target [mm] *)
    rActiveRecipeConveyorSpeedTarget    : REAL := 22.0;   (* Active profile recipe conveyor speed target [mm/s] *)
    rActiveRecipeO2TargetPPM            : REAL := 25.0;   (* Active profile recipe N2 tunnel O2 setpoint [ppm] *)
    rActiveRecipeFluxFlowTarget         : REAL := 18.5;   (* Active profile recipe flux liquid flow target [ml/min] *)
    iGeneralLoopIndex                   : INT;          (* General purpose scratch loop index *)
    iGeneralLoopIndexJ                  : INT;          (* General purpose secondary scratch loop index *)
    rTempMathVariable                   : REAL;         (* Scratch floating-point intermediate register *)
END_VAR
(* ======================================================================================================================== *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ======================================================================================================================== *)
(*
   Triple Modular Redundancy (2oo3) Voting Architecture across 4 critical cyber-physical sensor triads:
   - Triad 1: Molten Solder Pot Bulk Temperatures (TC-A, TC-B, TC-C) [deg C] (SAC305 melting bath)
   - Triad 2: Wave Chamber Residual Oxygen Concentrations (O2-A, O2-B, O2-C) [ppm] (Zirconia Lambda cells)
   - Triad 3: PCB Top-Side Exit Pyrometer Temperatures (Pyrometer-A, Pyrometer-B, Pyrometer-C) [deg C]
   - Triad 4: Nitrogen Supply Line Infeed Pressures (PT-A, PT-B, PT-C) [bar] (Facility N2 distribution header)
   Voting Strategy: Median selection with bumpless first-order low-pass filtering and automatic degradation
   from 3-channel normal mode to 2-channel 2oo2 degraded mode, with persistent discrepancy timers and fail-safe trip.
   Online Sensor Health Analytics:
     - Real-time pairwise residual tracking |A - B|, |B - C|, |C - A|
     - Asymmetrical sensor bias drift accumulation over operational cycles
     - Symmetrical deadband validation and bumpless low-pass transition filters
*)

(* ==================================================================================================== *)
(* TRIAD 1: 2oo3 TMR EVALUATION FOR MOLTEN SOLDER POT BULK TEMPERATURE [deg C] *)
(* ==================================================================================================== *)
rTMR1_DiscrepancyThreshold := 5.0; (* Maximum allowable channel deviation threshold [deg C] *)
tTMR1_DiscrepancyMaxTolerance := T#500MS; (* Maximum persistence duration before declaring channel trip *)

(* Step 1.1: Calculate instantaneous pairwise absolute residuals across triads *)
rTMR1_DiffAB := ABS(rSolderPotTempRaw_ChannelA - rSolderPotTempRaw_ChannelB);
rTMR1_DiffBC := ABS(rSolderPotTempRaw_ChannelB - rSolderPotTempRaw_ChannelC);
rTMR1_DiffCA := ABS(rSolderPotTempRaw_ChannelC - rSolderPotTempRaw_ChannelA);

(* Step 1.2: Discrepancy persistence timer evaluation *)
IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) OR (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) OR (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) THEN
    tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer + tCycleScanDeltaT;
ELSE
    IF tTMR1_DiscrepancyTimer > tCycleScanDeltaT THEN
        tTMR1_DiscrepancyTimer := tTMR1_DiscrepancyTimer - tCycleScanDeltaT;
    ELSE
        tTMR1_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.3: Fault isolation and latching logic based on paired discrepancy comparison *)
IF tTMR1_DiscrepancyTimer >= tTMR1_DiscrepancyMaxTolerance THEN
    (* Outlier channel identification via cross-channel agreement verification *)
    IF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC <= rTMR1_DiscrepancyThreshold) THEN
        bTMR1_ChannelAFault := TRUE; (* Channel A deviates from both B and C; Channels B and C agree *)
    ELSIF (rTMR1_DiffAB > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA <= rTMR1_DiscrepancyThreshold) THEN
        bTMR1_ChannelBFault := TRUE; (* Channel B deviates from both A and C; Channels A and C agree *)
    ELSIF (rTMR1_DiffBC > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffCA > rTMR1_DiscrepancyThreshold) AND (rTMR1_DiffAB <= rTMR1_DiscrepancyThreshold) THEN
        bTMR1_ChannelCFault := TRUE; (* Channel C deviates from both A and B; Channels A and B agree *)
    ELSE
        (* Multi-channel severe discrepancy: all pairs disagree *)
        bTMR1_ChannelAFault := TRUE;
        bTMR1_ChannelBFault := TRUE;
        bTMR1_ChannelCFault := TRUE;
    END_IF;
END_IF;

(* Hardware transmitter health signal cross-monitoring *)
IF NOT bSolderPotTempChA_HealthOK THEN bTMR1_ChannelAFault := TRUE; END_IF;
IF NOT bSolderPotTempChB_HealthOK THEN bTMR1_ChannelBFault := TRUE; END_IF;
IF NOT bSolderPotTempChC_HealthOK THEN bTMR1_ChannelCFault := TRUE; END_IF;

(* Operator fault reset execution *)
IF bResetFaultCmd THEN
    IF bSolderPotTempChA_HealthOK AND (rTMR1_DiffAB <= rTMR1_DiscrepancyThreshold) THEN bTMR1_ChannelAFault := FALSE; END_IF;
    IF bSolderPotTempChB_HealthOK AND (rTMR1_DiffBC <= rTMR1_DiscrepancyThreshold) THEN bTMR1_ChannelBFault := FALSE; END_IF;
    IF bSolderPotTempChC_HealthOK AND (rTMR1_DiffCA <= rTMR1_DiscrepancyThreshold) THEN bTMR1_ChannelCFault := FALSE; END_IF;
    IF (NOT bTMR1_ChannelAFault) AND (NOT bTMR1_ChannelBFault) AND (NOT bTMR1_ChannelCFault) THEN
        tTMR1_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.4: Count active healthy channels *)
nTMR1_ActiveHealthyChannels := 3;
IF bTMR1_ChannelAFault THEN nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels - 1; END_IF;
IF bTMR1_ChannelBFault THEN nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels - 1; END_IF;
IF bTMR1_ChannelCFault THEN nTMR1_ActiveHealthyChannels := nTMR1_ActiveHealthyChannels - 1; END_IF;

(* Step 1.5: 2oo3 Median Voting and Graceful Degradation Selection *)
IF nTMR1_ActiveHealthyChannels >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: Deterministic Median Selection *)
    bTMR1_DegradedMode := FALSE;
    IF ((rSolderPotTempRaw_ChannelA >= rSolderPotTempRaw_ChannelB) AND (rSolderPotTempRaw_ChannelA <= rSolderPotTempRaw_ChannelC)) OR
       ((rSolderPotTempRaw_ChannelA <= rSolderPotTempRaw_ChannelB) AND (rSolderPotTempRaw_ChannelA >= rSolderPotTempRaw_ChannelC)) THEN
        rTMR1_VotedRawValue := rSolderPotTempRaw_ChannelA;
    ELSIF ((rSolderPotTempRaw_ChannelB >= rSolderPotTempRaw_ChannelA) AND (rSolderPotTempRaw_ChannelB <= rSolderPotTempRaw_ChannelC)) OR
          ((rSolderPotTempRaw_ChannelB <= rSolderPotTempRaw_ChannelA) AND (rSolderPotTempRaw_ChannelB >= rSolderPotTempRaw_ChannelC)) THEN
        rTMR1_VotedRawValue := rSolderPotTempRaw_ChannelB;
    ELSE
        rTMR1_VotedRawValue := rSolderPotTempRaw_ChannelC;
    END_IF;
ELSIF nTMR1_ActiveHealthyChannels = 2 THEN
    (* Bumpless Degradation to Dual-Channel 2oo2 Average Mode *)
    bTMR1_DegradedMode := TRUE;
    IF NOT bTMR1_ChannelAFault AND NOT bTMR1_ChannelBFault THEN
        rTMR1_VotedRawValue := (rSolderPotTempRaw_ChannelA + rSolderPotTempRaw_ChannelB) * 0.5;
    ELSIF NOT bTMR1_ChannelBFault AND NOT bTMR1_ChannelCFault THEN
        rTMR1_VotedRawValue := (rSolderPotTempRaw_ChannelB + rSolderPotTempRaw_ChannelC) * 0.5;
    ELSE
        rTMR1_VotedRawValue := (rSolderPotTempRaw_ChannelA + rSolderPotTempRaw_ChannelC) * 0.5;
    END_IF;
ELSIF nTMR1_ActiveHealthyChannels = 1 THEN
    (* Single Healthy Channel Fallback with High Warning *)
    bTMR1_DegradedMode := TRUE;
    IF NOT bTMR1_ChannelAFault THEN
        rTMR1_VotedRawValue := rSolderPotTempRaw_ChannelA;
    ELSIF NOT bTMR1_ChannelBFault THEN
        rTMR1_VotedRawValue := rSolderPotTempRaw_ChannelB;
    ELSE
        rTMR1_VotedRawValue := rSolderPotTempRaw_ChannelC;
    END_IF;
ELSE
    (* Complete Sensor Triad Failure: Fail-Safe Default Clamping *)
    bTMR1_DegradedMode := TRUE;
    rTMR1_VotedRawValue := 250.0;
END_IF;

(* Step 1.6: First-Order Low-Pass Bumpless Transition Filter *)
IF rTMR1_VotedValueFiltered = 0.0 THEN
    rTMR1_VotedValueFiltered := rTMR1_VotedRawValue;
ELSE
    rTMR1_VotedValueFiltered := rTMR1_VotedValueFiltered + 0.15 * (rTMR1_VotedRawValue - rTMR1_VotedValueFiltered);
END_IF;
rVotedSolderPotTemperature := rTMR1_VotedValueFiltered;

(* Step 1.7: Online Sensor Calibration Bias Drift Tracking *)
IF NOT bTMR1_ChannelAFault THEN
    rTMR1_ChannelA_BiasAccum := rTMR1_ChannelA_BiasAccum * 0.9995 + (rSolderPotTempRaw_ChannelA - rTMR1_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR1_ChannelBFault THEN
    rTMR1_ChannelB_BiasAccum := rTMR1_ChannelB_BiasAccum * 0.9995 + (rSolderPotTempRaw_ChannelB - rTMR1_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR1_ChannelCFault THEN
    rTMR1_ChannelC_BiasAccum := rTMR1_ChannelC_BiasAccum * 0.9995 + (rSolderPotTempRaw_ChannelC - rTMR1_VotedValueFiltered) * 0.0005;
END_IF;

(* Bias drift limit monitoring *)
IF (ABS(rTMR1_ChannelA_BiasAccum) > 8.0) OR
   (ABS(rTMR1_ChannelB_BiasAccum) > 8.0) OR
   (ABS(rTMR1_ChannelC_BiasAccum) > 8.0) THEN
    bSystemWarning := TRUE; (* Sensor calibration recalibration recommended *)
END_IF;

(* ==================================================================================================== *)
(* TRIAD 2: 2oo3 TMR EVALUATION FOR WAVE CHAMBER RESIDUAL OXYGEN CONCENTRATION [ppm] *)
(* ==================================================================================================== *)
rTMR2_DiscrepancyThreshold := 15.0; (* Maximum allowable channel deviation threshold [ppm] *)
tTMR2_DiscrepancyMaxTolerance := T#750MS; (* Maximum persistence duration before declaring channel trip *)

(* Step 1.1: Calculate instantaneous pairwise absolute residuals across triads *)
rTMR2_DiffAB := ABS(rChamberO2_Raw_ChannelA - rChamberO2_Raw_ChannelB);
rTMR2_DiffBC := ABS(rChamberO2_Raw_ChannelB - rChamberO2_Raw_ChannelC);
rTMR2_DiffCA := ABS(rChamberO2_Raw_ChannelC - rChamberO2_Raw_ChannelA);

(* Step 1.2: Discrepancy persistence timer evaluation *)
IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) OR (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) OR (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) THEN
    tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer + tCycleScanDeltaT;
ELSE
    IF tTMR2_DiscrepancyTimer > tCycleScanDeltaT THEN
        tTMR2_DiscrepancyTimer := tTMR2_DiscrepancyTimer - tCycleScanDeltaT;
    ELSE
        tTMR2_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.3: Fault isolation and latching logic based on paired discrepancy comparison *)
IF tTMR2_DiscrepancyTimer >= tTMR2_DiscrepancyMaxTolerance THEN
    (* Outlier channel identification via cross-channel agreement verification *)
    IF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC <= rTMR2_DiscrepancyThreshold) THEN
        bTMR2_ChannelAFault := TRUE; (* Channel A deviates from both B and C; Channels B and C agree *)
    ELSIF (rTMR2_DiffAB > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA <= rTMR2_DiscrepancyThreshold) THEN
        bTMR2_ChannelBFault := TRUE; (* Channel B deviates from both A and C; Channels A and C agree *)
    ELSIF (rTMR2_DiffBC > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffCA > rTMR2_DiscrepancyThreshold) AND (rTMR2_DiffAB <= rTMR2_DiscrepancyThreshold) THEN
        bTMR2_ChannelCFault := TRUE; (* Channel C deviates from both A and B; Channels A and B agree *)
    ELSE
        (* Multi-channel severe discrepancy: all pairs disagree *)
        bTMR2_ChannelAFault := TRUE;
        bTMR2_ChannelBFault := TRUE;
        bTMR2_ChannelCFault := TRUE;
    END_IF;
END_IF;

(* Hardware transmitter health signal cross-monitoring *)
IF NOT bChamberO2_ChA_HealthOK THEN bTMR2_ChannelAFault := TRUE; END_IF;
IF NOT bChamberO2_ChB_HealthOK THEN bTMR2_ChannelBFault := TRUE; END_IF;
IF NOT bChamberO2_ChC_HealthOK THEN bTMR2_ChannelCFault := TRUE; END_IF;

(* Operator fault reset execution *)
IF bResetFaultCmd THEN
    IF bChamberO2_ChA_HealthOK AND (rTMR2_DiffAB <= rTMR2_DiscrepancyThreshold) THEN bTMR2_ChannelAFault := FALSE; END_IF;
    IF bChamberO2_ChB_HealthOK AND (rTMR2_DiffBC <= rTMR2_DiscrepancyThreshold) THEN bTMR2_ChannelBFault := FALSE; END_IF;
    IF bChamberO2_ChC_HealthOK AND (rTMR2_DiffCA <= rTMR2_DiscrepancyThreshold) THEN bTMR2_ChannelCFault := FALSE; END_IF;
    IF (NOT bTMR2_ChannelAFault) AND (NOT bTMR2_ChannelBFault) AND (NOT bTMR2_ChannelCFault) THEN
        tTMR2_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.4: Count active healthy channels *)
nTMR2_ActiveHealthyChannels := 3;
IF bTMR2_ChannelAFault THEN nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels - 1; END_IF;
IF bTMR2_ChannelBFault THEN nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels - 1; END_IF;
IF bTMR2_ChannelCFault THEN nTMR2_ActiveHealthyChannels := nTMR2_ActiveHealthyChannels - 1; END_IF;

(* Step 1.5: 2oo3 Median Voting and Graceful Degradation Selection *)
IF nTMR2_ActiveHealthyChannels >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: Deterministic Median Selection *)
    bTMR2_DegradedMode := FALSE;
    IF ((rChamberO2_Raw_ChannelA >= rChamberO2_Raw_ChannelB) AND (rChamberO2_Raw_ChannelA <= rChamberO2_Raw_ChannelC)) OR
       ((rChamberO2_Raw_ChannelA <= rChamberO2_Raw_ChannelB) AND (rChamberO2_Raw_ChannelA >= rChamberO2_Raw_ChannelC)) THEN
        rTMR2_VotedRawValue := rChamberO2_Raw_ChannelA;
    ELSIF ((rChamberO2_Raw_ChannelB >= rChamberO2_Raw_ChannelA) AND (rChamberO2_Raw_ChannelB <= rChamberO2_Raw_ChannelC)) OR
          ((rChamberO2_Raw_ChannelB <= rChamberO2_Raw_ChannelA) AND (rChamberO2_Raw_ChannelB >= rChamberO2_Raw_ChannelC)) THEN
        rTMR2_VotedRawValue := rChamberO2_Raw_ChannelB;
    ELSE
        rTMR2_VotedRawValue := rChamberO2_Raw_ChannelC;
    END_IF;
ELSIF nTMR2_ActiveHealthyChannels = 2 THEN
    (* Bumpless Degradation to Dual-Channel 2oo2 Average Mode *)
    bTMR2_DegradedMode := TRUE;
    IF NOT bTMR2_ChannelAFault AND NOT bTMR2_ChannelBFault THEN
        rTMR2_VotedRawValue := (rChamberO2_Raw_ChannelA + rChamberO2_Raw_ChannelB) * 0.5;
    ELSIF NOT bTMR2_ChannelBFault AND NOT bTMR2_ChannelCFault THEN
        rTMR2_VotedRawValue := (rChamberO2_Raw_ChannelB + rChamberO2_Raw_ChannelC) * 0.5;
    ELSE
        rTMR2_VotedRawValue := (rChamberO2_Raw_ChannelA + rChamberO2_Raw_ChannelC) * 0.5;
    END_IF;
ELSIF nTMR2_ActiveHealthyChannels = 1 THEN
    (* Single Healthy Channel Fallback with High Warning *)
    bTMR2_DegradedMode := TRUE;
    IF NOT bTMR2_ChannelAFault THEN
        rTMR2_VotedRawValue := rChamberO2_Raw_ChannelA;
    ELSIF NOT bTMR2_ChannelBFault THEN
        rTMR2_VotedRawValue := rChamberO2_Raw_ChannelB;
    ELSE
        rTMR2_VotedRawValue := rChamberO2_Raw_ChannelC;
    END_IF;
ELSE
    (* Complete Sensor Triad Failure: Fail-Safe Default Clamping *)
    bTMR2_DegradedMode := TRUE;
    rTMR2_VotedRawValue := 100.0;
END_IF;

(* Step 1.6: First-Order Low-Pass Bumpless Transition Filter *)
IF rTMR2_VotedValueFiltered = 0.0 THEN
    rTMR2_VotedValueFiltered := rTMR2_VotedRawValue;
ELSE
    rTMR2_VotedValueFiltered := rTMR2_VotedValueFiltered + 0.12 * (rTMR2_VotedRawValue - rTMR2_VotedValueFiltered);
END_IF;
rVotedChamberResidualO2 := rTMR2_VotedValueFiltered;

(* Step 1.7: Online Sensor Calibration Bias Drift Tracking *)
IF NOT bTMR2_ChannelAFault THEN
    rTMR2_ChannelA_BiasAccum := rTMR2_ChannelA_BiasAccum * 0.9995 + (rChamberO2_Raw_ChannelA - rTMR2_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR2_ChannelBFault THEN
    rTMR2_ChannelB_BiasAccum := rTMR2_ChannelB_BiasAccum * 0.9995 + (rChamberO2_Raw_ChannelB - rTMR2_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR2_ChannelCFault THEN
    rTMR2_ChannelC_BiasAccum := rTMR2_ChannelC_BiasAccum * 0.9995 + (rChamberO2_Raw_ChannelC - rTMR2_VotedValueFiltered) * 0.0005;
END_IF;

(* Bias drift limit monitoring *)
IF (ABS(rTMR2_ChannelA_BiasAccum) > 20.0) OR
   (ABS(rTMR2_ChannelB_BiasAccum) > 20.0) OR
   (ABS(rTMR2_ChannelC_BiasAccum) > 20.0) THEN
    bSystemWarning := TRUE; (* Sensor calibration recalibration recommended *)
END_IF;

(* ==================================================================================================== *)
(* TRIAD 3: 2oo3 TMR EVALUATION FOR PCB TOP-SIDE EXIT PYROMETER TEMPERATURE [deg C] *)
(* ==================================================================================================== *)
rTMR3_DiscrepancyThreshold := 6.0; (* Maximum allowable channel deviation threshold [deg C] *)
tTMR3_DiscrepancyMaxTolerance := T#400MS; (* Maximum persistence duration before declaring channel trip *)

(* Step 1.1: Calculate instantaneous pairwise absolute residuals across triads *)
rTMR3_DiffAB := ABS(rExitPyrometerRaw_ChannelA - rExitPyrometerRaw_ChannelB);
rTMR3_DiffBC := ABS(rExitPyrometerRaw_ChannelB - rExitPyrometerRaw_ChannelC);
rTMR3_DiffCA := ABS(rExitPyrometerRaw_ChannelC - rExitPyrometerRaw_ChannelA);

(* Step 1.2: Discrepancy persistence timer evaluation *)
IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) OR (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) OR (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) THEN
    tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer + tCycleScanDeltaT;
ELSE
    IF tTMR3_DiscrepancyTimer > tCycleScanDeltaT THEN
        tTMR3_DiscrepancyTimer := tTMR3_DiscrepancyTimer - tCycleScanDeltaT;
    ELSE
        tTMR3_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.3: Fault isolation and latching logic based on paired discrepancy comparison *)
IF tTMR3_DiscrepancyTimer >= tTMR3_DiscrepancyMaxTolerance THEN
    (* Outlier channel identification via cross-channel agreement verification *)
    IF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC <= rTMR3_DiscrepancyThreshold) THEN
        bTMR3_ChannelAFault := TRUE; (* Channel A deviates from both B and C; Channels B and C agree *)
    ELSIF (rTMR3_DiffAB > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA <= rTMR3_DiscrepancyThreshold) THEN
        bTMR3_ChannelBFault := TRUE; (* Channel B deviates from both A and C; Channels A and C agree *)
    ELSIF (rTMR3_DiffBC > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffCA > rTMR3_DiscrepancyThreshold) AND (rTMR3_DiffAB <= rTMR3_DiscrepancyThreshold) THEN
        bTMR3_ChannelCFault := TRUE; (* Channel C deviates from both A and B; Channels A and B agree *)
    ELSE
        (* Multi-channel severe discrepancy: all pairs disagree *)
        bTMR3_ChannelAFault := TRUE;
        bTMR3_ChannelBFault := TRUE;
        bTMR3_ChannelCFault := TRUE;
    END_IF;
END_IF;

(* Hardware transmitter health signal cross-monitoring *)
IF NOT bExitPyrometerChA_HealthOK THEN bTMR3_ChannelAFault := TRUE; END_IF;
IF NOT bExitPyrometerChB_HealthOK THEN bTMR3_ChannelBFault := TRUE; END_IF;
IF NOT bExitPyrometerChC_HealthOK THEN bTMR3_ChannelCFault := TRUE; END_IF;

(* Operator fault reset execution *)
IF bResetFaultCmd THEN
    IF bExitPyrometerChA_HealthOK AND (rTMR3_DiffAB <= rTMR3_DiscrepancyThreshold) THEN bTMR3_ChannelAFault := FALSE; END_IF;
    IF bExitPyrometerChB_HealthOK AND (rTMR3_DiffBC <= rTMR3_DiscrepancyThreshold) THEN bTMR3_ChannelBFault := FALSE; END_IF;
    IF bExitPyrometerChC_HealthOK AND (rTMR3_DiffCA <= rTMR3_DiscrepancyThreshold) THEN bTMR3_ChannelCFault := FALSE; END_IF;
    IF (NOT bTMR3_ChannelAFault) AND (NOT bTMR3_ChannelBFault) AND (NOT bTMR3_ChannelCFault) THEN
        tTMR3_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.4: Count active healthy channels *)
nTMR3_ActiveHealthyChannels := 3;
IF bTMR3_ChannelAFault THEN nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels - 1; END_IF;
IF bTMR3_ChannelBFault THEN nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels - 1; END_IF;
IF bTMR3_ChannelCFault THEN nTMR3_ActiveHealthyChannels := nTMR3_ActiveHealthyChannels - 1; END_IF;

(* Step 1.5: 2oo3 Median Voting and Graceful Degradation Selection *)
IF nTMR3_ActiveHealthyChannels >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: Deterministic Median Selection *)
    bTMR3_DegradedMode := FALSE;
    IF ((rExitPyrometerRaw_ChannelA >= rExitPyrometerRaw_ChannelB) AND (rExitPyrometerRaw_ChannelA <= rExitPyrometerRaw_ChannelC)) OR
       ((rExitPyrometerRaw_ChannelA <= rExitPyrometerRaw_ChannelB) AND (rExitPyrometerRaw_ChannelA >= rExitPyrometerRaw_ChannelC)) THEN
        rTMR3_VotedRawValue := rExitPyrometerRaw_ChannelA;
    ELSIF ((rExitPyrometerRaw_ChannelB >= rExitPyrometerRaw_ChannelA) AND (rExitPyrometerRaw_ChannelB <= rExitPyrometerRaw_ChannelC)) OR
          ((rExitPyrometerRaw_ChannelB <= rExitPyrometerRaw_ChannelA) AND (rExitPyrometerRaw_ChannelB >= rExitPyrometerRaw_ChannelC)) THEN
        rTMR3_VotedRawValue := rExitPyrometerRaw_ChannelB;
    ELSE
        rTMR3_VotedRawValue := rExitPyrometerRaw_ChannelC;
    END_IF;
ELSIF nTMR3_ActiveHealthyChannels = 2 THEN
    (* Bumpless Degradation to Dual-Channel 2oo2 Average Mode *)
    bTMR3_DegradedMode := TRUE;
    IF NOT bTMR3_ChannelAFault AND NOT bTMR3_ChannelBFault THEN
        rTMR3_VotedRawValue := (rExitPyrometerRaw_ChannelA + rExitPyrometerRaw_ChannelB) * 0.5;
    ELSIF NOT bTMR3_ChannelBFault AND NOT bTMR3_ChannelCFault THEN
        rTMR3_VotedRawValue := (rExitPyrometerRaw_ChannelB + rExitPyrometerRaw_ChannelC) * 0.5;
    ELSE
        rTMR3_VotedRawValue := (rExitPyrometerRaw_ChannelA + rExitPyrometerRaw_ChannelC) * 0.5;
    END_IF;
ELSIF nTMR3_ActiveHealthyChannels = 1 THEN
    (* Single Healthy Channel Fallback with High Warning *)
    bTMR3_DegradedMode := TRUE;
    IF NOT bTMR3_ChannelAFault THEN
        rTMR3_VotedRawValue := rExitPyrometerRaw_ChannelA;
    ELSIF NOT bTMR3_ChannelBFault THEN
        rTMR3_VotedRawValue := rExitPyrometerRaw_ChannelB;
    ELSE
        rTMR3_VotedRawValue := rExitPyrometerRaw_ChannelC;
    END_IF;
ELSE
    (* Complete Sensor Triad Failure: Fail-Safe Default Clamping *)
    bTMR3_DegradedMode := TRUE;
    rTMR3_VotedRawValue := 115.0;
END_IF;

(* Step 1.6: First-Order Low-Pass Bumpless Transition Filter *)
IF rTMR3_VotedValueFiltered = 0.0 THEN
    rTMR3_VotedValueFiltered := rTMR3_VotedRawValue;
ELSE
    rTMR3_VotedValueFiltered := rTMR3_VotedValueFiltered + 0.20 * (rTMR3_VotedRawValue - rTMR3_VotedValueFiltered);
END_IF;
rVotedExitPyrometerTemperature := rTMR3_VotedValueFiltered;

(* Step 1.7: Online Sensor Calibration Bias Drift Tracking *)
IF NOT bTMR3_ChannelAFault THEN
    rTMR3_ChannelA_BiasAccum := rTMR3_ChannelA_BiasAccum * 0.9995 + (rExitPyrometerRaw_ChannelA - rTMR3_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR3_ChannelBFault THEN
    rTMR3_ChannelB_BiasAccum := rTMR3_ChannelB_BiasAccum * 0.9995 + (rExitPyrometerRaw_ChannelB - rTMR3_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR3_ChannelCFault THEN
    rTMR3_ChannelC_BiasAccum := rTMR3_ChannelC_BiasAccum * 0.9995 + (rExitPyrometerRaw_ChannelC - rTMR3_VotedValueFiltered) * 0.0005;
END_IF;

(* Bias drift limit monitoring *)
IF (ABS(rTMR3_ChannelA_BiasAccum) > 10.0) OR
   (ABS(rTMR3_ChannelB_BiasAccum) > 10.0) OR
   (ABS(rTMR3_ChannelC_BiasAccum) > 10.0) THEN
    bSystemWarning := TRUE; (* Sensor calibration recalibration recommended *)
END_IF;

(* ==================================================================================================== *)
(* TRIAD 4: 2oo3 TMR EVALUATION FOR NITROGEN SUPPLY LINE INFEED PRESSURE [bar] *)
(* ==================================================================================================== *)
rTMR4_DiscrepancyThreshold := 0.40; (* Maximum allowable channel deviation threshold [bar] *)
tTMR4_DiscrepancyMaxTolerance := T#600MS; (* Maximum persistence duration before declaring channel trip *)

(* Step 1.1: Calculate instantaneous pairwise absolute residuals across triads *)
rTMR4_DiffAB := ABS(rN2SupplyPressureRaw_ChannelA - rN2SupplyPressureRaw_ChannelB);
rTMR4_DiffBC := ABS(rN2SupplyPressureRaw_ChannelB - rN2SupplyPressureRaw_ChannelC);
rTMR4_DiffCA := ABS(rN2SupplyPressureRaw_ChannelC - rN2SupplyPressureRaw_ChannelA);

(* Step 1.2: Discrepancy persistence timer evaluation *)
IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) OR (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) OR (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) THEN
    tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer + tCycleScanDeltaT;
ELSE
    IF tTMR4_DiscrepancyTimer > tCycleScanDeltaT THEN
        tTMR4_DiscrepancyTimer := tTMR4_DiscrepancyTimer - tCycleScanDeltaT;
    ELSE
        tTMR4_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.3: Fault isolation and latching logic based on paired discrepancy comparison *)
IF tTMR4_DiscrepancyTimer >= tTMR4_DiscrepancyMaxTolerance THEN
    (* Outlier channel identification via cross-channel agreement verification *)
    IF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC <= rTMR4_DiscrepancyThreshold) THEN
        bTMR4_ChannelAFault := TRUE; (* Channel A deviates from both B and C; Channels B and C agree *)
    ELSIF (rTMR4_DiffAB > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA <= rTMR4_DiscrepancyThreshold) THEN
        bTMR4_ChannelBFault := TRUE; (* Channel B deviates from both A and C; Channels A and C agree *)
    ELSIF (rTMR4_DiffBC > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffCA > rTMR4_DiscrepancyThreshold) AND (rTMR4_DiffAB <= rTMR4_DiscrepancyThreshold) THEN
        bTMR4_ChannelCFault := TRUE; (* Channel C deviates from both A and B; Channels A and B agree *)
    ELSE
        (* Multi-channel severe discrepancy: all pairs disagree *)
        bTMR4_ChannelAFault := TRUE;
        bTMR4_ChannelBFault := TRUE;
        bTMR4_ChannelCFault := TRUE;
    END_IF;
END_IF;

(* Hardware transmitter health signal cross-monitoring *)
IF NOT bN2SupplyPressChA_HealthOK THEN bTMR4_ChannelAFault := TRUE; END_IF;
IF NOT bN2SupplyPressChB_HealthOK THEN bTMR4_ChannelBFault := TRUE; END_IF;
IF NOT bN2SupplyPressChC_HealthOK THEN bTMR4_ChannelCFault := TRUE; END_IF;

(* Operator fault reset execution *)
IF bResetFaultCmd THEN
    IF bN2SupplyPressChA_HealthOK AND (rTMR4_DiffAB <= rTMR4_DiscrepancyThreshold) THEN bTMR4_ChannelAFault := FALSE; END_IF;
    IF bN2SupplyPressChB_HealthOK AND (rTMR4_DiffBC <= rTMR4_DiscrepancyThreshold) THEN bTMR4_ChannelBFault := FALSE; END_IF;
    IF bN2SupplyPressChC_HealthOK AND (rTMR4_DiffCA <= rTMR4_DiscrepancyThreshold) THEN bTMR4_ChannelCFault := FALSE; END_IF;
    IF (NOT bTMR4_ChannelAFault) AND (NOT bTMR4_ChannelBFault) AND (NOT bTMR4_ChannelCFault) THEN
        tTMR4_DiscrepancyTimer := T#0MS;
    END_IF;
END_IF;

(* Step 1.4: Count active healthy channels *)
nTMR4_ActiveHealthyChannels := 3;
IF bTMR4_ChannelAFault THEN nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels - 1; END_IF;
IF bTMR4_ChannelBFault THEN nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels - 1; END_IF;
IF bTMR4_ChannelCFault THEN nTMR4_ActiveHealthyChannels := nTMR4_ActiveHealthyChannels - 1; END_IF;

(* Step 1.5: 2oo3 Median Voting and Graceful Degradation Selection *)
IF nTMR4_ActiveHealthyChannels >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: Deterministic Median Selection *)
    bTMR4_DegradedMode := FALSE;
    IF ((rN2SupplyPressureRaw_ChannelA >= rN2SupplyPressureRaw_ChannelB) AND (rN2SupplyPressureRaw_ChannelA <= rN2SupplyPressureRaw_ChannelC)) OR
       ((rN2SupplyPressureRaw_ChannelA <= rN2SupplyPressureRaw_ChannelB) AND (rN2SupplyPressureRaw_ChannelA >= rN2SupplyPressureRaw_ChannelC)) THEN
        rTMR4_VotedRawValue := rN2SupplyPressureRaw_ChannelA;
    ELSIF ((rN2SupplyPressureRaw_ChannelB >= rN2SupplyPressureRaw_ChannelA) AND (rN2SupplyPressureRaw_ChannelB <= rN2SupplyPressureRaw_ChannelC)) OR
          ((rN2SupplyPressureRaw_ChannelB <= rN2SupplyPressureRaw_ChannelA) AND (rN2SupplyPressureRaw_ChannelB >= rN2SupplyPressureRaw_ChannelC)) THEN
        rTMR4_VotedRawValue := rN2SupplyPressureRaw_ChannelB;
    ELSE
        rTMR4_VotedRawValue := rN2SupplyPressureRaw_ChannelC;
    END_IF;
ELSIF nTMR4_ActiveHealthyChannels = 2 THEN
    (* Bumpless Degradation to Dual-Channel 2oo2 Average Mode *)
    bTMR4_DegradedMode := TRUE;
    IF NOT bTMR4_ChannelAFault AND NOT bTMR4_ChannelBFault THEN
        rTMR4_VotedRawValue := (rN2SupplyPressureRaw_ChannelA + rN2SupplyPressureRaw_ChannelB) * 0.5;
    ELSIF NOT bTMR4_ChannelBFault AND NOT bTMR4_ChannelCFault THEN
        rTMR4_VotedRawValue := (rN2SupplyPressureRaw_ChannelB + rN2SupplyPressureRaw_ChannelC) * 0.5;
    ELSE
        rTMR4_VotedRawValue := (rN2SupplyPressureRaw_ChannelA + rN2SupplyPressureRaw_ChannelC) * 0.5;
    END_IF;
ELSIF nTMR4_ActiveHealthyChannels = 1 THEN
    (* Single Healthy Channel Fallback with High Warning *)
    bTMR4_DegradedMode := TRUE;
    IF NOT bTMR4_ChannelAFault THEN
        rTMR4_VotedRawValue := rN2SupplyPressureRaw_ChannelA;
    ELSIF NOT bTMR4_ChannelBFault THEN
        rTMR4_VotedRawValue := rN2SupplyPressureRaw_ChannelB;
    ELSE
        rTMR4_VotedRawValue := rN2SupplyPressureRaw_ChannelC;
    END_IF;
ELSE
    (* Complete Sensor Triad Failure: Fail-Safe Default Clamping *)
    bTMR4_DegradedMode := TRUE;
    rTMR4_VotedRawValue := 5.5;
END_IF;

(* Step 1.6: First-Order Low-Pass Bumpless Transition Filter *)
IF rTMR4_VotedValueFiltered = 0.0 THEN
    rTMR4_VotedValueFiltered := rTMR4_VotedRawValue;
ELSE
    rTMR4_VotedValueFiltered := rTMR4_VotedValueFiltered + 0.15 * (rTMR4_VotedRawValue - rTMR4_VotedValueFiltered);
END_IF;
rVotedN2SupplyPressure := rTMR4_VotedValueFiltered;

(* Step 1.7: Online Sensor Calibration Bias Drift Tracking *)
IF NOT bTMR4_ChannelAFault THEN
    rTMR4_ChannelA_BiasAccum := rTMR4_ChannelA_BiasAccum * 0.9995 + (rN2SupplyPressureRaw_ChannelA - rTMR4_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR4_ChannelBFault THEN
    rTMR4_ChannelB_BiasAccum := rTMR4_ChannelB_BiasAccum * 0.9995 + (rN2SupplyPressureRaw_ChannelB - rTMR4_VotedValueFiltered) * 0.0005;
END_IF;
IF NOT bTMR4_ChannelCFault THEN
    rTMR4_ChannelC_BiasAccum := rTMR4_ChannelC_BiasAccum * 0.9995 + (rN2SupplyPressureRaw_ChannelC - rTMR4_VotedValueFiltered) * 0.0005;
END_IF;

(* Bias drift limit monitoring *)
IF (ABS(rTMR4_ChannelA_BiasAccum) > 0.80) OR
   (ABS(rTMR4_ChannelB_BiasAccum) > 0.80) OR
   (ABS(rTMR4_ChannelC_BiasAccum) > 0.80) THEN
    bSystemWarning := TRUE; (* Sensor calibration recalibration recommended *)
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1]=A*x[k]+B*u[k], y[k]=C*x[k]+D*u[k]) === *)
(* ======================================================================================================================== *)
(*
   Discrete Cyber-Physical State-Space System Formulation (Sampling Period Ts = 10 ms):
   State Vector x in R^8:
     x[1] : Molten Solder Pot Bulk Temperature [deg C] (550 kg SAC305 molten reservoir)
     x[2] : PCB Top-Side Temperature at Preheat Exit / Wave Entry [deg C] (FR4 glass transition safety)
     x[3] : Turbulent Chip Wave Dynamic Crest Height [mm] (SMT shadow penetration nozzle)
     x[4] : Laminar Finishing Wave Dynamic Crest Height [mm] (peel-back drainage crest)
     x[5] : Wave Chamber Residual Oxygen (O2) Concentration [ppm] (inert gas boundary purity)
     x[6] : Preheat Zone 4 Quartz IR Peak Emitter Temperature [deg C]
     x[7] : Titanium Finger Conveyor Linear Velocity [mm/s]
     x[8] : Nitrogen Inertion Boundary Tunnel Static Differential Overpressure [Pa]
   Control Input Vector u in R^6:
     u[1] : Solder Pot Electric Immersion Heaters SCR Duty Cycle [%]
     u[2] : Preheat Zone 4 Quartz IR Emitter SCR Duty Cycle [%]
     u[3] : Chip Wave Electromagnetic Induction Pump Drive Command [%]
     u[4] : Laminar Wave Electromagnetic Induction Pump Drive Command [%]
     u[5] : Wave Chamber Nitrogen Proportional MFC Flow Rate Command [Nm3/h]
     u[6] : Conveyor Titanium Finger Chain Drive Servo Velocity Reference [mm/s]
*)

(* Step 2.1: Populate Discrete State Transition Matrix A_mat[1..8, 1..8] *)
A_mat[1, 1] := 0.99420;
A_mat[1, 2] := 0.00045;
A_mat[1, 3] := 0.00000;
A_mat[1, 4] := 0.00000;
A_mat[1, 5] := 0.00000;
A_mat[1, 6] := 0.00012;
A_mat[1, 7] := -0.01520;
A_mat[1, 8] := 0.00000;
A_mat[2, 1] := 0.00000;
A_mat[2, 2] := 0.96540;
A_mat[2, 3] := 0.00000;
A_mat[2, 4] := 0.00000;
A_mat[2, 5] := 0.00000;
A_mat[2, 6] := 0.04520;
A_mat[2, 7] := -0.08200;
A_mat[2, 8] := 0.00000;
A_mat[3, 1] := 0.00210;
A_mat[3, 2] := 0.00000;
A_mat[3, 3] := 0.82450;
A_mat[3, 4] := -0.01200;
A_mat[3, 5] := 0.00000;
A_mat[3, 6] := 0.00000;
A_mat[3, 7] := 0.00000;
A_mat[3, 8] := 0.00000;
A_mat[4, 1] := 0.00185;
A_mat[4, 2] := 0.00000;
A_mat[4, 3] := -0.00850;
A_mat[4, 4] := 0.85600;
A_mat[4, 5] := 0.00000;
A_mat[4, 6] := 0.00000;
A_mat[4, 7] := 0.00000;
A_mat[4, 8] := 0.00000;
A_mat[5, 1] := 0.00000;
A_mat[5, 2] := 0.00000;
A_mat[5, 3] := 0.00000;
A_mat[5, 4] := 0.00000;
A_mat[5, 5] := 0.92400;
A_mat[5, 6] := 0.00000;
A_mat[5, 7] := 0.02400;
A_mat[5, 8] := -0.15200;
A_mat[6, 1] := 0.00000;
A_mat[6, 2] := 0.00000;
A_mat[6, 3] := 0.00000;
A_mat[6, 4] := 0.00000;
A_mat[6, 5] := 0.00000;
A_mat[6, 6] := 0.94800;
A_mat[6, 7] := 0.00000;
A_mat[6, 8] := 0.00000;
A_mat[7, 1] := 0.00000;
A_mat[7, 2] := 0.00000;
A_mat[7, 3] := 0.00000;
A_mat[7, 4] := 0.00000;
A_mat[7, 5] := 0.00000;
A_mat[7, 6] := 0.00000;
A_mat[7, 7] := 0.91200;
A_mat[7, 8] := 0.00000;
A_mat[8, 1] := 0.00000;
A_mat[8, 2] := 0.00000;
A_mat[8, 3] := 0.00000;
A_mat[8, 4] := 0.00000;
A_mat[8, 5] := 0.00000;
A_mat[8, 6] := 0.00000;
A_mat[8, 7] := -0.01800;
A_mat[8, 8] := 0.88500;

(* Step 2.2: Populate Discrete Control Input Coupling Matrix B_mat[1..8, 1..6] *)
B_mat[1, 1] := 0.02240;
B_mat[1, 2] := 0.00000;
B_mat[1, 3] := -0.00120;
B_mat[1, 4] := -0.00150;
B_mat[1, 5] := 0.00000;
B_mat[1, 6] := 0.00000;
B_mat[2, 1] := 0.00000;
B_mat[2, 2] := 0.01280;
B_mat[2, 3] := 0.00000;
B_mat[2, 4] := 0.00000;
B_mat[2, 5] := 0.00000;
B_mat[2, 6] := 0.00000;
B_mat[3, 1] := 0.00000;
B_mat[3, 2] := 0.00000;
B_mat[3, 3] := 0.07850;
B_mat[3, 4] := 0.00000;
B_mat[3, 5] := 0.00000;
B_mat[3, 6] := 0.00000;
B_mat[4, 1] := 0.00000;
B_mat[4, 2] := 0.00000;
B_mat[4, 3] := 0.00000;
B_mat[4, 4] := 0.06520;
B_mat[4, 5] := 0.00000;
B_mat[4, 6] := 0.00000;
B_mat[5, 1] := 0.00000;
B_mat[5, 2] := 0.00000;
B_mat[5, 3] := 0.00000;
B_mat[5, 4] := 0.00000;
B_mat[5, 5] := -0.85400;
B_mat[5, 6] := 0.00000;
B_mat[6, 1] := 0.00000;
B_mat[6, 2] := 0.12540;
B_mat[6, 3] := 0.00000;
B_mat[6, 4] := 0.00000;
B_mat[6, 5] := 0.00000;
B_mat[6, 6] := 0.00000;
B_mat[7, 1] := 0.00000;
B_mat[7, 2] := 0.00000;
B_mat[7, 3] := 0.00000;
B_mat[7, 4] := 0.00000;
B_mat[7, 5] := 0.00000;
B_mat[7, 6] := 0.09050;
B_mat[8, 1] := 0.00000;
B_mat[8, 2] := 0.00000;
B_mat[8, 3] := 0.00000;
B_mat[8, 4] := 0.00000;
B_mat[8, 5] := 0.18200;
B_mat[8, 6] := 0.00000;

(* Step 2.3: Populate Observation Matrix C_mat (Identity Observer) and Feedthrough D_mat *)
C_mat[1, 1] := 1.0;
C_mat[1, 2] := 0.0;
C_mat[1, 3] := 0.0;
C_mat[1, 4] := 0.0;
C_mat[1, 5] := 0.0;
C_mat[1, 6] := 0.0;
C_mat[1, 7] := 0.0;
C_mat[1, 8] := 0.0;
C_mat[2, 1] := 0.0;
C_mat[2, 2] := 1.0;
C_mat[2, 3] := 0.0;
C_mat[2, 4] := 0.0;
C_mat[2, 5] := 0.0;
C_mat[2, 6] := 0.0;
C_mat[2, 7] := 0.0;
C_mat[2, 8] := 0.0;
C_mat[3, 1] := 0.0;
C_mat[3, 2] := 0.0;
C_mat[3, 3] := 1.0;
C_mat[3, 4] := 0.0;
C_mat[3, 5] := 0.0;
C_mat[3, 6] := 0.0;
C_mat[3, 7] := 0.0;
C_mat[3, 8] := 0.0;
C_mat[4, 1] := 0.0;
C_mat[4, 2] := 0.0;
C_mat[4, 3] := 0.0;
C_mat[4, 4] := 1.0;
C_mat[4, 5] := 0.0;
C_mat[4, 6] := 0.0;
C_mat[4, 7] := 0.0;
C_mat[4, 8] := 0.0;
C_mat[5, 1] := 0.0;
C_mat[5, 2] := 0.0;
C_mat[5, 3] := 0.0;
C_mat[5, 4] := 0.0;
C_mat[5, 5] := 1.0;
C_mat[5, 6] := 0.0;
C_mat[5, 7] := 0.0;
C_mat[5, 8] := 0.0;
C_mat[6, 1] := 0.0;
C_mat[6, 2] := 0.0;
C_mat[6, 3] := 0.0;
C_mat[6, 4] := 0.0;
C_mat[6, 5] := 0.0;
C_mat[6, 6] := 1.0;
C_mat[6, 7] := 0.0;
C_mat[6, 8] := 0.0;
C_mat[7, 1] := 0.0;
C_mat[7, 2] := 0.0;
C_mat[7, 3] := 0.0;
C_mat[7, 4] := 0.0;
C_mat[7, 5] := 0.0;
C_mat[7, 6] := 0.0;
C_mat[7, 7] := 1.0;
C_mat[7, 8] := 0.0;
C_mat[8, 1] := 0.0;
C_mat[8, 2] := 0.0;
C_mat[8, 3] := 0.0;
C_mat[8, 4] := 0.0;
C_mat[8, 5] := 0.0;
C_mat[8, 6] := 0.0;
C_mat[8, 7] := 0.0;
C_mat[8, 8] := 1.0;

D_mat[1, 1] := 0.0;
D_mat[1, 2] := 0.0;
D_mat[1, 3] := 0.0;
D_mat[1, 4] := 0.0;
D_mat[1, 5] := 0.0;
D_mat[1, 6] := 0.0;
D_mat[2, 1] := 0.0;
D_mat[2, 2] := 0.0;
D_mat[2, 3] := 0.0;
D_mat[2, 4] := 0.0;
D_mat[2, 5] := 0.0;
D_mat[2, 6] := 0.0;
D_mat[3, 1] := 0.0;
D_mat[3, 2] := 0.0;
D_mat[3, 3] := 0.0;
D_mat[3, 4] := 0.0;
D_mat[3, 5] := 0.0;
D_mat[3, 6] := 0.0;
D_mat[4, 1] := 0.0;
D_mat[4, 2] := 0.0;
D_mat[4, 3] := 0.0;
D_mat[4, 4] := 0.0;
D_mat[4, 5] := 0.0;
D_mat[4, 6] := 0.0;
D_mat[5, 1] := 0.0;
D_mat[5, 2] := 0.0;
D_mat[5, 3] := 0.0;
D_mat[5, 4] := 0.0;
D_mat[5, 5] := 0.0;
D_mat[5, 6] := 0.0;
D_mat[6, 1] := 0.0;
D_mat[6, 2] := 0.0;
D_mat[6, 3] := 0.0;
D_mat[6, 4] := 0.0;
D_mat[6, 5] := 0.0;
D_mat[6, 6] := 0.0;
D_mat[7, 1] := 0.0;
D_mat[7, 2] := 0.0;
D_mat[7, 3] := 0.0;
D_mat[7, 4] := 0.0;
D_mat[7, 5] := 0.0;
D_mat[7, 6] := 0.0;
D_mat[8, 1] := 0.0;
D_mat[8, 2] := 0.0;
D_mat[8, 3] := 0.0;
D_mat[8, 4] := 0.0;
D_mat[8, 5] := 0.0;
D_mat[8, 6] := 0.0;

(* Step 2.4: Assemble Plant Actuator Command Vector u_act[1..6] *)
u_act[1] := rSolderPotHeatersSCR_DutyCycle;     (* Solder pot primary immersion heaters SCR duty cycle [%] *)
u_act[2] := rPreheatZone4_SCR_BottomHeaterDuty; (* Zone 4 bottom rapid-response IR thyristor duty [%] *)
u_act[3] := rChipWavePumpSpeedCmd;              (* Chip wave turbulent pump inverter speed setpoint [%] *)
u_act[4] := rLaminarWavePumpSpeedCmd;           (* Laminar wave finishing pump inverter speed setpoint [%] *)
u_act[5] := rN2ProportionalValveMainPot_Cmd;    (* Main solder pot N2 mass flow controller command [Nm3/h] *)
u_act[6] := rConveyorDriveVelocityTarget;       (* Conveyor titanium chain drive servo velocity reference [mm/s] *)

(* Step 2.5: Assemble Sensor Observation Vector y_obs[1..8] from Voted Triads and Encoders *)
y_obs[1] := rVotedSolderPotTemperature;         (* 2oo3 TMR voted bulk solder pot temperature [deg C] *)
y_obs[2] := rVotedExitPyrometerTemperature;     (* 2oo3 TMR voted PCB top exit pyrometer reading [deg C] *)
y_obs[3] := rChipWaveHeightMeasured;            (* Laser triangulation crest height sensor for chip wave [mm] *)
y_obs[4] := rLaminarWaveHeightMeasured;         (* Laser triangulation crest height sensor for laminar wave [mm] *)
y_obs[5] := rVotedChamberResidualO2;            (* 2oo3 TMR voted wave chamber residual oxygen [ppm] *)
y_obs[6] := rPreheatZone4_BottomTempAct;        (* Zone 4 bottom rapid-response IR thermocouple [deg C] *)
y_obs[7] := rConveyorFingerVelocityActual;      (* Conveyor titanium chain actual linear velocity [mm/s] *)
y_obs[8] := rTunnelStaticDifferentialPressure;  (* Process tunnel interior differential overpressure [Pa] *)

(* Step 2.6: Compute One-Step Ahead Forward State Prediction x_pred = A * x_state + B * u_act *)
x_pred[1] := (A_mat[1, 1] * x_state[1]) + (A_mat[1, 2] * x_state[2]) + (A_mat[1, 3] * x_state[3]) + (A_mat[1, 4] * x_state[4]) + (A_mat[1, 5] * x_state[5]) + (A_mat[1, 6] * x_state[6]) + (A_mat[1, 7] * x_state[7]) + (A_mat[1, 8] * x_state[8]) + (B_mat[1, 1] * u_act[1]) + (B_mat[1, 2] * u_act[2]) + (B_mat[1, 3] * u_act[3]) + (B_mat[1, 4] * u_act[4]) + (B_mat[1, 5] * u_act[5]) + (B_mat[1, 6] * u_act[6]);
x_pred[2] := (A_mat[2, 1] * x_state[1]) + (A_mat[2, 2] * x_state[2]) + (A_mat[2, 3] * x_state[3]) + (A_mat[2, 4] * x_state[4]) + (A_mat[2, 5] * x_state[5]) + (A_mat[2, 6] * x_state[6]) + (A_mat[2, 7] * x_state[7]) + (A_mat[2, 8] * x_state[8]) + (B_mat[2, 1] * u_act[1]) + (B_mat[2, 2] * u_act[2]) + (B_mat[2, 3] * u_act[3]) + (B_mat[2, 4] * u_act[4]) + (B_mat[2, 5] * u_act[5]) + (B_mat[2, 6] * u_act[6]);
x_pred[3] := (A_mat[3, 1] * x_state[1]) + (A_mat[3, 2] * x_state[2]) + (A_mat[3, 3] * x_state[3]) + (A_mat[3, 4] * x_state[4]) + (A_mat[3, 5] * x_state[5]) + (A_mat[3, 6] * x_state[6]) + (A_mat[3, 7] * x_state[7]) + (A_mat[3, 8] * x_state[8]) + (B_mat[3, 1] * u_act[1]) + (B_mat[3, 2] * u_act[2]) + (B_mat[3, 3] * u_act[3]) + (B_mat[3, 4] * u_act[4]) + (B_mat[3, 5] * u_act[5]) + (B_mat[3, 6] * u_act[6]);
x_pred[4] := (A_mat[4, 1] * x_state[1]) + (A_mat[4, 2] * x_state[2]) + (A_mat[4, 3] * x_state[3]) + (A_mat[4, 4] * x_state[4]) + (A_mat[4, 5] * x_state[5]) + (A_mat[4, 6] * x_state[6]) + (A_mat[4, 7] * x_state[7]) + (A_mat[4, 8] * x_state[8]) + (B_mat[4, 1] * u_act[1]) + (B_mat[4, 2] * u_act[2]) + (B_mat[4, 3] * u_act[3]) + (B_mat[4, 4] * u_act[4]) + (B_mat[4, 5] * u_act[5]) + (B_mat[4, 6] * u_act[6]);
x_pred[5] := (A_mat[5, 1] * x_state[1]) + (A_mat[5, 2] * x_state[2]) + (A_mat[5, 3] * x_state[3]) + (A_mat[5, 4] * x_state[4]) + (A_mat[5, 5] * x_state[5]) + (A_mat[5, 6] * x_state[6]) + (A_mat[5, 7] * x_state[7]) + (A_mat[5, 8] * x_state[8]) + (B_mat[5, 1] * u_act[1]) + (B_mat[5, 2] * u_act[2]) + (B_mat[5, 3] * u_act[3]) + (B_mat[5, 4] * u_act[4]) + (B_mat[5, 5] * u_act[5]) + (B_mat[5, 6] * u_act[6]);
x_pred[6] := (A_mat[6, 1] * x_state[1]) + (A_mat[6, 2] * x_state[2]) + (A_mat[6, 3] * x_state[3]) + (A_mat[6, 4] * x_state[4]) + (A_mat[6, 5] * x_state[5]) + (A_mat[6, 6] * x_state[6]) + (A_mat[6, 7] * x_state[7]) + (A_mat[6, 8] * x_state[8]) + (B_mat[6, 1] * u_act[1]) + (B_mat[6, 2] * u_act[2]) + (B_mat[6, 3] * u_act[3]) + (B_mat[6, 4] * u_act[4]) + (B_mat[6, 5] * u_act[5]) + (B_mat[6, 6] * u_act[6]);
x_pred[7] := (A_mat[7, 1] * x_state[1]) + (A_mat[7, 2] * x_state[2]) + (A_mat[7, 3] * x_state[3]) + (A_mat[7, 4] * x_state[4]) + (A_mat[7, 5] * x_state[5]) + (A_mat[7, 6] * x_state[6]) + (A_mat[7, 7] * x_state[7]) + (A_mat[7, 8] * x_state[8]) + (B_mat[7, 1] * u_act[1]) + (B_mat[7, 2] * u_act[2]) + (B_mat[7, 3] * u_act[3]) + (B_mat[7, 4] * u_act[4]) + (B_mat[7, 5] * u_act[5]) + (B_mat[7, 6] * u_act[6]);
x_pred[8] := (A_mat[8, 1] * x_state[1]) + (A_mat[8, 2] * x_state[2]) + (A_mat[8, 3] * x_state[3]) + (A_mat[8, 4] * x_state[4]) + (A_mat[8, 5] * x_state[5]) + (A_mat[8, 6] * x_state[6]) + (A_mat[8, 7] * x_state[7]) + (A_mat[8, 8] * x_state[8]) + (B_mat[8, 1] * u_act[1]) + (B_mat[8, 2] * u_act[2]) + (B_mat[8, 3] * u_act[3]) + (B_mat[8, 4] * u_act[4]) + (B_mat[8, 5] * u_act[5]) + (B_mat[8, 6] * u_act[6]);

(* Step 2.7: Cyber-Physical Observer Innovation Update with Kalman Gains L[1..8] *)
x_state[1] := x_pred[1] + 0.185 * (y_obs[1] - x_pred[1]);
x_state[2] := x_pred[2] + 0.220 * (y_obs[2] - x_pred[2]);
x_state[3] := x_pred[3] + 0.350 * (y_obs[3] - x_pred[3]);
x_state[4] := x_pred[4] + 0.320 * (y_obs[4] - x_pred[4]);
x_state[5] := x_pred[5] + 0.260 * (y_obs[5] - x_pred[5]);
x_state[6] := x_pred[6] + 0.280 * (y_obs[6] - x_pred[6]);
x_state[7] := x_pred[7] + 0.420 * (y_obs[7] - x_pred[7]);
x_state[8] := x_pred[8] + 0.310 * (y_obs[8] - x_pred[8]);

(* Step 2.8: Sanity Clamping and State Boundary Verification *)
IF x_state[1] < 150.0 THEN x_state[1] := 150.0; ELSIF x_state[1] > 320.0 THEN x_state[1] := 320.0; END_IF;
IF x_state[2] < 20.0  THEN x_state[2] := 20.0;  ELSIF x_state[2] > 200.0 THEN x_state[2] := 200.0; END_IF;
IF x_state[3] < 0.0   THEN x_state[3] := 0.0;   ELSIF x_state[3] > 18.0  THEN x_state[3] := 18.0;  END_IF;
IF x_state[4] < 0.0   THEN x_state[4] := 0.0;   ELSIF x_state[4] > 18.0  THEN x_state[4] := 18.0;  END_IF;
IF x_state[5] < 0.0   THEN x_state[5] := 0.0;   ELSIF x_state[5] > 500.0 THEN x_state[5] := 500.0; END_IF;
IF x_state[6] < 20.0  THEN x_state[6] := 20.0;  ELSIF x_state[6] > 350.0 THEN x_state[6] := 350.0; END_IF;
IF x_state[7] < 0.0   THEN x_state[7] := 0.0;   ELSIF x_state[7] > 50.0  THEN x_state[7] := 50.0;  END_IF;
IF x_state[8] < -50.0 THEN x_state[8] := -50.0; ELSIF x_state[8] > 100.0 THEN x_state[8] := 100.0; END_IF;

(* ======================================================================================================================== *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS === *)
(* ======================================================================================================================== *)
(*
   Model Predictive Control (MPC) Architecture for Dual-Wave Soldering Machine:
   Prediction Horizon: N = 8 discrete steps (horizon span T_horiz = 80 ms at Ts = 10 ms)
   Cost Functional: J = sum_{k=0..7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + du_k^T * S * du_k ]
                        + (x_8 - x_ref)^T * P * (x_8 - x_ref)
   State Vector x in R^8:
     x[1] : Molten Solder Pot Bulk Temp [deg C]
     x[2] : PCB Top-Side Preheat Exit Temp [deg C]
     x[3] : Turbulent Chip Wave Crest Height [mm]
     x[4] : Laminar Finishing Wave Crest Height [mm]
     x[5] : Wave Chamber Residual O2 Concentration [ppm]
     x[6] : Preheat Zone 4 Peak Temp [deg C]
     x[7] : Titanium Finger Conveyor Velocity [mm/s]
     x[8] : N2 Tunnel Differential Overpressure [Pa]
   Control Vector u in R^6:
     u[1] : Solder Pot Heaters SCR Duty [%] (0.0 to 100.0 %)
     u[2] : Preheat Zone 4 Quartz IR Duty [%] (0.0 to 100.0 %)
     u[3] : Chip Wave Pump Speed [%] (0.0 to 100.0 %)
     u[4] : Laminar Wave Pump Speed [%] (0.0 to 100.0 %)
     u[5] : N2 Proportional MFC Flow Rate [Nm3/h] (0.0 to 60.0 Nm3/h)
     u[6] : Conveyor Drive Servo Velocity [mm/s] (5.0 to 40.0 mm/s)
   Optimization Method: Unrolled 2-Iteration Projected Gradient Descent (PGD) using exact discrete adjoint costate propagation:
     Lambda_8 = P * (x_8 - x_ref)
     Lambda_k = Q * (x_k - x_ref) + A^T * Lambda_{k+1}
     Grad_u_k = B^T * Lambda_{k+1} + R * u_k + S * (u_k - u_{k-1}) - S * (u_{k+1} - u_k)
*)

(* Step 3.1: Initialize MPC quadratic penalty weights and target reference state vector *)
Q_diag[1] := 0.15000; (* State x[1] quadratic tracking error penalty *)
P_terminal[1] := 0.37500; (* State x[1] terminal horizon penalty *)
Q_diag[2] := 0.28000; (* State x[2] quadratic tracking error penalty *)
P_terminal[2] := 0.70000; (* State x[2] terminal horizon penalty *)
Q_diag[3] := 2.45000; (* State x[3] quadratic tracking error penalty *)
P_terminal[3] := 6.12500; (* State x[3] terminal horizon penalty *)
Q_diag[4] := 2.85000; (* State x[4] quadratic tracking error penalty *)
P_terminal[4] := 7.12500; (* State x[4] terminal horizon penalty *)
Q_diag[5] := 0.12000; (* State x[5] quadratic tracking error penalty *)
P_terminal[5] := 0.30000; (* State x[5] terminal horizon penalty *)
Q_diag[6] := 0.08000; (* State x[6] quadratic tracking error penalty *)
P_terminal[6] := 0.20000; (* State x[6] terminal horizon penalty *)
Q_diag[7] := 1.85000; (* State x[7] quadratic tracking error penalty *)
P_terminal[7] := 4.62500; (* State x[7] terminal horizon penalty *)
Q_diag[8] := 0.09500; (* State x[8] quadratic tracking error penalty *)
P_terminal[8] := 0.23750; (* State x[8] terminal horizon penalty *)

R_diag[1] := 0.00500; (* Control actuator u[1] effort penalty *)
S_diag[1] := 0.02000; (* Control actuator rate Delta_u[1] slew penalty *)
R_diag[2] := 0.00400; (* Control actuator u[2] effort penalty *)
S_diag[2] := 0.01500; (* Control actuator rate Delta_u[2] slew penalty *)
R_diag[3] := 0.01500; (* Control actuator u[3] effort penalty *)
S_diag[3] := 0.05000; (* Control actuator rate Delta_u[3] slew penalty *)
R_diag[4] := 0.01800; (* Control actuator u[4] effort penalty *)
S_diag[4] := 0.06000; (* Control actuator rate Delta_u[4] slew penalty *)
R_diag[5] := 0.02500; (* Control actuator u[5] effort penalty *)
S_diag[5] := 0.08000; (* Control actuator rate Delta_u[5] slew penalty *)
R_diag[6] := 0.03500; (* Control actuator u[6] effort penalty *)
S_diag[6] := 0.12000; (* Control actuator rate Delta_u[6] slew penalty *)

(* Step 3.2: Assemble dynamic target setpoint reference vector x_target[1..8] *)
x_target[1] := rActiveRecipeSolderTempTarget;        (* Solder pot liquidus operating temp setpoint [deg C] *)
x_target[2] := rActiveRecipePCBExitTempTarget;         (* PCB top surface temperature setpoint at wave entry [deg C] *)
x_target[3] := rActiveRecipeChipWaveHeightTarget;      (* Target turbulent chip wave dynamic crest height [mm] *)
x_target[4] := rActiveRecipeLaminarWaveHeightTarget;   (* Target laminar finishing wave dynamic crest height [mm] *)
x_target[5] := rActiveRecipeO2TargetPPM;               (* Target N2 wave chamber residual oxygen setpoint [ppm] *)
x_target[6] := rActiveRecipePreheatTargetZone4;        (* Target preheat zone 4 emitter temperature [deg C] *)
x_target[7] := rActiveRecipeConveyorSpeedTarget;       (* Target titanium finger chain conveyor speed [mm/s] *)
x_target[8] := 12.5;                                   (* Target N2 tunnel static differential overpressure [Pa] *)

(* Step 3.3: Seed horizon initial state X[0] from current estimated cyber-physical state *)
mpc_X_step0[1] := x_state[1];
mpc_X_step0[2] := x_state[2];
mpc_X_step0[3] := x_state[3];
mpc_X_step0[4] := x_state[4];
mpc_X_step0[5] := x_state[5];
mpc_X_step0[6] := x_state[6];
mpc_X_step0[7] := x_state[7];
mpc_X_step0[8] := x_state[8];

(* Step 3.4: Seed warm-start control sequence across horizon (warm start from active commands) *)
(* Control input initial guess at prediction horizon step k=0 *)
mpc_U_step0[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step0[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step0[3] := rChipWavePumpSpeedCmd;
mpc_U_step0[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step0[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step0[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=1 *)
mpc_U_step1[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step1[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step1[3] := rChipWavePumpSpeedCmd;
mpc_U_step1[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step1[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step1[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=2 *)
mpc_U_step2[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step2[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step2[3] := rChipWavePumpSpeedCmd;
mpc_U_step2[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step2[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step2[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=3 *)
mpc_U_step3[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step3[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step3[3] := rChipWavePumpSpeedCmd;
mpc_U_step3[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step3[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step3[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=4 *)
mpc_U_step4[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step4[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step4[3] := rChipWavePumpSpeedCmd;
mpc_U_step4[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step4[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step4[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=5 *)
mpc_U_step5[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step5[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step5[3] := rChipWavePumpSpeedCmd;
mpc_U_step5[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step5[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step5[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=6 *)
mpc_U_step6[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step6[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step6[3] := rChipWavePumpSpeedCmd;
mpc_U_step6[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step6[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step6[6] := rConveyorDriveVelocityTarget;
(* Control input initial guess at prediction horizon step k=7 *)
mpc_U_step7[1] := rSolderPotHeatersSCR_DutyCycle;
mpc_U_step7[2] := rPreheatZone4_SCR_BottomHeaterDuty;
mpc_U_step7[3] := rChipWavePumpSpeedCmd;
mpc_U_step7[4] := rLaminarWavePumpSpeedCmd;
mpc_U_step7[5] := rN2ProportionalValveMainPot_Cmd;
mpc_U_step7[6] := rConveyorDriveVelocityTarget;

(* ==================================================================================================== *)
(* UNROLLED PROJECTED GRADIENT DESCENT (PGD) PASS 1 *)
(* ==================================================================================================== *)

(* --- [Pass 1] Forward State Trajectory Propagation across Horizon k=0..7 --- *)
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step0[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step0[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step1[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step1[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step2[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step2[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step3[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step3[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step4[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step4[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step5[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step5[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step6[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step6[6]);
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
rTempSum := rTempSum + (B_mat[1, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[1, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[2, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[3, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[4, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[5, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[6, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[7, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_U_step7[6]);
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
rTempSum := rTempSum + (B_mat[8, 5] * mpc_U_step7[5]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_U_step7[6]);
mpc_X_step8[8] := rTempSum;

(* --- [Pass 1] Horizon Quadratic Cost Functional Accumulation --- *)
rMPC_TotalPredictedCost := 0.0;
(* Stage cost at prediction step k=0 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step0[5] * mpc_U_step0[5]);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step0[6] * mpc_U_step0[6]);

(* Stage cost at prediction step k=1 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step1[5] * mpc_U_step1[5]);
rTempDiff := mpc_U_step1[5] - mpc_U_step0[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step1[6] * mpc_U_step1[6]);
rTempDiff := mpc_U_step1[6] - mpc_U_step0[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

(* Stage cost at prediction step k=2 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step2[5] * mpc_U_step2[5]);
rTempDiff := mpc_U_step2[5] - mpc_U_step1[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step2[6] * mpc_U_step2[6]);
rTempDiff := mpc_U_step2[6] - mpc_U_step1[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

(* Stage cost at prediction step k=3 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step3[5] * mpc_U_step3[5]);
rTempDiff := mpc_U_step3[5] - mpc_U_step2[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step3[6] * mpc_U_step3[6]);
rTempDiff := mpc_U_step3[6] - mpc_U_step2[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

(* Stage cost at prediction step k=4 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step4[5] * mpc_U_step4[5]);
rTempDiff := mpc_U_step4[5] - mpc_U_step3[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step4[6] * mpc_U_step4[6]);
rTempDiff := mpc_U_step4[6] - mpc_U_step3[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

(* Stage cost at prediction step k=5 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step5[5] * mpc_U_step5[5]);
rTempDiff := mpc_U_step5[5] - mpc_U_step4[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step5[6] * mpc_U_step5[6]);
rTempDiff := mpc_U_step5[6] - mpc_U_step4[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

(* Stage cost at prediction step k=6 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step6[5] * mpc_U_step6[5]);
rTempDiff := mpc_U_step6[5] - mpc_U_step5[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step6[6] * mpc_U_step6[6]);
rTempDiff := mpc_U_step6[6] - mpc_U_step5[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

(* Stage cost at prediction step k=7 *)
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
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[5] * mpc_U_step7[5] * mpc_U_step7[5]);
rTempDiff := mpc_U_step7[5] - mpc_U_step6[5];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[5] * rTempDiff * rTempDiff);
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (R_diag[6] * mpc_U_step7[6] * mpc_U_step7[6]);
rTempDiff := mpc_U_step7[6] - mpc_U_step6[6];
rMPC_TotalPredictedCost := rMPC_TotalPredictedCost + (S_diag[6] * rTempDiff * rTempDiff);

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

(* --- [Pass 1] Backward Discrete Adjoint Costate Propagation --- *)
(* Terminal Costate at step k=8: Lambda_8 = P * (X_8 - x_target) *)
mpc_Lambda_step8[1] := P_terminal[1] * (mpc_X_step8[1] - x_target[1]);
mpc_Lambda_step8[2] := P_terminal[2] * (mpc_X_step8[2] - x_target[2]);
mpc_Lambda_step8[3] := P_terminal[3] * (mpc_X_step8[3] - x_target[3]);
mpc_Lambda_step8[4] := P_terminal[4] * (mpc_X_step8[4] - x_target[4]);
mpc_Lambda_step8[5] := P_terminal[5] * (mpc_X_step8[5] - x_target[5]);
mpc_Lambda_step8[6] := P_terminal[6] * (mpc_X_step8[6] - x_target[6]);
mpc_Lambda_step8[7] := P_terminal[7] * (mpc_X_step8[7] - x_target[7]);
mpc_Lambda_step8[8] := P_terminal[8] * (mpc_X_step8[8] - x_target[8]);

(* Adjoint Costate at step k=7: Lambda_7 = Q * (X_7 - x_target) + A^T * Lambda_8 *)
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

(* Adjoint Costate at step k=6: Lambda_6 = Q * (X_6 - x_target) + A^T * Lambda_7 *)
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

(* Adjoint Costate at step k=5: Lambda_5 = Q * (X_5 - x_target) + A^T * Lambda_6 *)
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

(* Adjoint Costate at step k=4: Lambda_4 = Q * (X_4 - x_target) + A^T * Lambda_5 *)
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

(* Adjoint Costate at step k=3: Lambda_3 = Q * (X_3 - x_target) + A^T * Lambda_4 *)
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

(* Adjoint Costate at step k=2: Lambda_2 = Q * (X_2 - x_target) + A^T * Lambda_3 *)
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

(* Adjoint Costate at step k=1: Lambda_1 = Q * (X_1 - x_target) + A^T * Lambda_2 *)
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

(* Adjoint Costate at step k=0: Lambda_0 = Q * (X_0 - x_target) + A^T * Lambda_1 *)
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

(* --- [Pass 1] Control Gradient Evaluation & Projected Gradient Descent Update --- *)
(* Control Gradients at step k=0: Grad_U_0 = B^T * Lambda_1 + R * U_0 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step0[1] := mpc_U_step0[1] - (rMPC_AlphaLearningRate * mpc_GradU_step0[1]);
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
(* PGD gradient step update *)
mpc_U_step0[2] := mpc_U_step0[2] - (rMPC_AlphaLearningRate * mpc_GradU_step0[2]);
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
(* PGD gradient step update *)
mpc_U_step0[3] := mpc_U_step0[3] - (rMPC_AlphaLearningRate * mpc_GradU_step0[3]);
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
(* PGD gradient step update *)
mpc_U_step0[4] := mpc_U_step0[4] - (rMPC_AlphaLearningRate * mpc_GradU_step0[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step1[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step0[5]);
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step1[5] - mpc_U_step0[5]));
mpc_GradU_step0[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step0[5] := mpc_U_step0[5] - (rMPC_AlphaLearningRate * mpc_GradU_step0[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step1[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step1[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step1[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step1[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step1[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step1[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step1[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step1[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step0[6]);
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step1[6] - mpc_U_step0[6]));
mpc_GradU_step0[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step0[6] := mpc_U_step0[6] - (rMPC_AlphaLearningRate * mpc_GradU_step0[6]);

(* Box constraints enforcement at step k=0 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step0[1] < 0.0 THEN mpc_U_step0[1] := 0.0; ELSIF mpc_U_step0[1] > 100.0 THEN mpc_U_step0[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step0[2] < 0.0 THEN mpc_U_step0[2] := 0.0; ELSIF mpc_U_step0[2] > 100.0 THEN mpc_U_step0[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step0[3] < 0.0 THEN mpc_U_step0[3] := 0.0; ELSIF mpc_U_step0[3] > 100.0 THEN mpc_U_step0[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step0[4] < 0.0 THEN mpc_U_step0[4] := 0.0; ELSIF mpc_U_step0[4] > 100.0 THEN mpc_U_step0[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step0[5] < 0.0 THEN mpc_U_step0[5] := 0.0; ELSIF mpc_U_step0[5] > 60.0 THEN mpc_U_step0[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step0[6] < 5.0 THEN mpc_U_step0[6] := 5.0; ELSIF mpc_U_step0[6] > 40.0 THEN mpc_U_step0[6] := 40.0; END_IF;

(* Control Gradients at step k=1: Grad_U_1 = B^T * Lambda_2 + R * U_1 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step1[1] := mpc_U_step1[1] - (rMPC_AlphaLearningRate * mpc_GradU_step1[1]);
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
(* PGD gradient step update *)
mpc_U_step1[2] := mpc_U_step1[2] - (rMPC_AlphaLearningRate * mpc_GradU_step1[2]);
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
(* PGD gradient step update *)
mpc_U_step1[3] := mpc_U_step1[3] - (rMPC_AlphaLearningRate * mpc_GradU_step1[3]);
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
(* PGD gradient step update *)
mpc_U_step1[4] := mpc_U_step1[4] - (rMPC_AlphaLearningRate * mpc_GradU_step1[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step2[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step1[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step1[5] - mpc_U_step0[5]));
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step2[5] - mpc_U_step1[5]));
mpc_GradU_step1[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step1[5] := mpc_U_step1[5] - (rMPC_AlphaLearningRate * mpc_GradU_step1[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step2[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step2[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step2[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step2[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step2[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step2[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step2[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step2[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step1[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step1[6] - mpc_U_step0[6]));
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step2[6] - mpc_U_step1[6]));
mpc_GradU_step1[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step1[6] := mpc_U_step1[6] - (rMPC_AlphaLearningRate * mpc_GradU_step1[6]);

(* Box constraints enforcement at step k=1 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step1[1] < 0.0 THEN mpc_U_step1[1] := 0.0; ELSIF mpc_U_step1[1] > 100.0 THEN mpc_U_step1[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step1[2] < 0.0 THEN mpc_U_step1[2] := 0.0; ELSIF mpc_U_step1[2] > 100.0 THEN mpc_U_step1[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step1[3] < 0.0 THEN mpc_U_step1[3] := 0.0; ELSIF mpc_U_step1[3] > 100.0 THEN mpc_U_step1[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step1[4] < 0.0 THEN mpc_U_step1[4] := 0.0; ELSIF mpc_U_step1[4] > 100.0 THEN mpc_U_step1[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step1[5] < 0.0 THEN mpc_U_step1[5] := 0.0; ELSIF mpc_U_step1[5] > 60.0 THEN mpc_U_step1[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step1[6] < 5.0 THEN mpc_U_step1[6] := 5.0; ELSIF mpc_U_step1[6] > 40.0 THEN mpc_U_step1[6] := 40.0; END_IF;

(* Control Gradients at step k=2: Grad_U_2 = B^T * Lambda_3 + R * U_2 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step2[1] := mpc_U_step2[1] - (rMPC_AlphaLearningRate * mpc_GradU_step2[1]);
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
(* PGD gradient step update *)
mpc_U_step2[2] := mpc_U_step2[2] - (rMPC_AlphaLearningRate * mpc_GradU_step2[2]);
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
(* PGD gradient step update *)
mpc_U_step2[3] := mpc_U_step2[3] - (rMPC_AlphaLearningRate * mpc_GradU_step2[3]);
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
(* PGD gradient step update *)
mpc_U_step2[4] := mpc_U_step2[4] - (rMPC_AlphaLearningRate * mpc_GradU_step2[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step3[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step2[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step2[5] - mpc_U_step1[5]));
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step3[5] - mpc_U_step2[5]));
mpc_GradU_step2[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step2[5] := mpc_U_step2[5] - (rMPC_AlphaLearningRate * mpc_GradU_step2[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step3[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step3[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step3[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step3[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step3[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step3[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step3[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step3[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step2[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step2[6] - mpc_U_step1[6]));
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step3[6] - mpc_U_step2[6]));
mpc_GradU_step2[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step2[6] := mpc_U_step2[6] - (rMPC_AlphaLearningRate * mpc_GradU_step2[6]);

(* Box constraints enforcement at step k=2 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step2[1] < 0.0 THEN mpc_U_step2[1] := 0.0; ELSIF mpc_U_step2[1] > 100.0 THEN mpc_U_step2[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step2[2] < 0.0 THEN mpc_U_step2[2] := 0.0; ELSIF mpc_U_step2[2] > 100.0 THEN mpc_U_step2[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step2[3] < 0.0 THEN mpc_U_step2[3] := 0.0; ELSIF mpc_U_step2[3] > 100.0 THEN mpc_U_step2[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step2[4] < 0.0 THEN mpc_U_step2[4] := 0.0; ELSIF mpc_U_step2[4] > 100.0 THEN mpc_U_step2[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step2[5] < 0.0 THEN mpc_U_step2[5] := 0.0; ELSIF mpc_U_step2[5] > 60.0 THEN mpc_U_step2[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step2[6] < 5.0 THEN mpc_U_step2[6] := 5.0; ELSIF mpc_U_step2[6] > 40.0 THEN mpc_U_step2[6] := 40.0; END_IF;

(* Control Gradients at step k=3: Grad_U_3 = B^T * Lambda_4 + R * U_3 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step3[1] := mpc_U_step3[1] - (rMPC_AlphaLearningRate * mpc_GradU_step3[1]);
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
(* PGD gradient step update *)
mpc_U_step3[2] := mpc_U_step3[2] - (rMPC_AlphaLearningRate * mpc_GradU_step3[2]);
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
(* PGD gradient step update *)
mpc_U_step3[3] := mpc_U_step3[3] - (rMPC_AlphaLearningRate * mpc_GradU_step3[3]);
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
(* PGD gradient step update *)
mpc_U_step3[4] := mpc_U_step3[4] - (rMPC_AlphaLearningRate * mpc_GradU_step3[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step4[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step3[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step3[5] - mpc_U_step2[5]));
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step4[5] - mpc_U_step3[5]));
mpc_GradU_step3[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step3[5] := mpc_U_step3[5] - (rMPC_AlphaLearningRate * mpc_GradU_step3[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step4[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step4[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step4[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step4[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step4[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step4[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step4[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step4[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step3[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step3[6] - mpc_U_step2[6]));
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step4[6] - mpc_U_step3[6]));
mpc_GradU_step3[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step3[6] := mpc_U_step3[6] - (rMPC_AlphaLearningRate * mpc_GradU_step3[6]);

(* Box constraints enforcement at step k=3 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step3[1] < 0.0 THEN mpc_U_step3[1] := 0.0; ELSIF mpc_U_step3[1] > 100.0 THEN mpc_U_step3[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step3[2] < 0.0 THEN mpc_U_step3[2] := 0.0; ELSIF mpc_U_step3[2] > 100.0 THEN mpc_U_step3[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step3[3] < 0.0 THEN mpc_U_step3[3] := 0.0; ELSIF mpc_U_step3[3] > 100.0 THEN mpc_U_step3[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step3[4] < 0.0 THEN mpc_U_step3[4] := 0.0; ELSIF mpc_U_step3[4] > 100.0 THEN mpc_U_step3[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step3[5] < 0.0 THEN mpc_U_step3[5] := 0.0; ELSIF mpc_U_step3[5] > 60.0 THEN mpc_U_step3[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step3[6] < 5.0 THEN mpc_U_step3[6] := 5.0; ELSIF mpc_U_step3[6] > 40.0 THEN mpc_U_step3[6] := 40.0; END_IF;

(* Control Gradients at step k=4: Grad_U_4 = B^T * Lambda_5 + R * U_4 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step4[1] := mpc_U_step4[1] - (rMPC_AlphaLearningRate * mpc_GradU_step4[1]);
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
(* PGD gradient step update *)
mpc_U_step4[2] := mpc_U_step4[2] - (rMPC_AlphaLearningRate * mpc_GradU_step4[2]);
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
(* PGD gradient step update *)
mpc_U_step4[3] := mpc_U_step4[3] - (rMPC_AlphaLearningRate * mpc_GradU_step4[3]);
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
(* PGD gradient step update *)
mpc_U_step4[4] := mpc_U_step4[4] - (rMPC_AlphaLearningRate * mpc_GradU_step4[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step5[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step4[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step4[5] - mpc_U_step3[5]));
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step5[5] - mpc_U_step4[5]));
mpc_GradU_step4[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step4[5] := mpc_U_step4[5] - (rMPC_AlphaLearningRate * mpc_GradU_step4[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step5[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step5[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step5[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step5[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step5[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step5[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step5[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step5[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step4[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step4[6] - mpc_U_step3[6]));
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step5[6] - mpc_U_step4[6]));
mpc_GradU_step4[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step4[6] := mpc_U_step4[6] - (rMPC_AlphaLearningRate * mpc_GradU_step4[6]);

(* Box constraints enforcement at step k=4 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step4[1] < 0.0 THEN mpc_U_step4[1] := 0.0; ELSIF mpc_U_step4[1] > 100.0 THEN mpc_U_step4[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step4[2] < 0.0 THEN mpc_U_step4[2] := 0.0; ELSIF mpc_U_step4[2] > 100.0 THEN mpc_U_step4[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step4[3] < 0.0 THEN mpc_U_step4[3] := 0.0; ELSIF mpc_U_step4[3] > 100.0 THEN mpc_U_step4[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step4[4] < 0.0 THEN mpc_U_step4[4] := 0.0; ELSIF mpc_U_step4[4] > 100.0 THEN mpc_U_step4[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step4[5] < 0.0 THEN mpc_U_step4[5] := 0.0; ELSIF mpc_U_step4[5] > 60.0 THEN mpc_U_step4[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step4[6] < 5.0 THEN mpc_U_step4[6] := 5.0; ELSIF mpc_U_step4[6] > 40.0 THEN mpc_U_step4[6] := 40.0; END_IF;

(* Control Gradients at step k=5: Grad_U_5 = B^T * Lambda_6 + R * U_5 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step5[1] := mpc_U_step5[1] - (rMPC_AlphaLearningRate * mpc_GradU_step5[1]);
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
(* PGD gradient step update *)
mpc_U_step5[2] := mpc_U_step5[2] - (rMPC_AlphaLearningRate * mpc_GradU_step5[2]);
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
(* PGD gradient step update *)
mpc_U_step5[3] := mpc_U_step5[3] - (rMPC_AlphaLearningRate * mpc_GradU_step5[3]);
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
(* PGD gradient step update *)
mpc_U_step5[4] := mpc_U_step5[4] - (rMPC_AlphaLearningRate * mpc_GradU_step5[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step6[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step5[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step5[5] - mpc_U_step4[5]));
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step6[5] - mpc_U_step5[5]));
mpc_GradU_step5[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step5[5] := mpc_U_step5[5] - (rMPC_AlphaLearningRate * mpc_GradU_step5[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step6[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step6[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step6[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step6[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step6[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step6[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step6[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step6[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step5[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step5[6] - mpc_U_step4[6]));
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step6[6] - mpc_U_step5[6]));
mpc_GradU_step5[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step5[6] := mpc_U_step5[6] - (rMPC_AlphaLearningRate * mpc_GradU_step5[6]);

(* Box constraints enforcement at step k=5 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step5[1] < 0.0 THEN mpc_U_step5[1] := 0.0; ELSIF mpc_U_step5[1] > 100.0 THEN mpc_U_step5[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step5[2] < 0.0 THEN mpc_U_step5[2] := 0.0; ELSIF mpc_U_step5[2] > 100.0 THEN mpc_U_step5[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step5[3] < 0.0 THEN mpc_U_step5[3] := 0.0; ELSIF mpc_U_step5[3] > 100.0 THEN mpc_U_step5[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step5[4] < 0.0 THEN mpc_U_step5[4] := 0.0; ELSIF mpc_U_step5[4] > 100.0 THEN mpc_U_step5[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step5[5] < 0.0 THEN mpc_U_step5[5] := 0.0; ELSIF mpc_U_step5[5] > 60.0 THEN mpc_U_step5[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step5[6] < 5.0 THEN mpc_U_step5[6] := 5.0; ELSIF mpc_U_step5[6] > 40.0 THEN mpc_U_step5[6] := 40.0; END_IF;

(* Control Gradients at step k=6: Grad_U_6 = B^T * Lambda_7 + R * U_6 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step6[1] := mpc_U_step6[1] - (rMPC_AlphaLearningRate * mpc_GradU_step6[1]);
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
(* PGD gradient step update *)
mpc_U_step6[2] := mpc_U_step6[2] - (rMPC_AlphaLearningRate * mpc_GradU_step6[2]);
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
(* PGD gradient step update *)
mpc_U_step6[3] := mpc_U_step6[3] - (rMPC_AlphaLearningRate * mpc_GradU_step6[3]);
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
(* PGD gradient step update *)
mpc_U_step6[4] := mpc_U_step6[4] - (rMPC_AlphaLearningRate * mpc_GradU_step6[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step7[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step6[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step6[5] - mpc_U_step5[5]));
rTempSum := rTempSum - (S_diag[5] * (mpc_U_step7[5] - mpc_U_step6[5]));
mpc_GradU_step6[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step6[5] := mpc_U_step6[5] - (rMPC_AlphaLearningRate * mpc_GradU_step6[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step7[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step7[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step7[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step7[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step7[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step7[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step7[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step7[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step6[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step6[6] - mpc_U_step5[6]));
rTempSum := rTempSum - (S_diag[6] * (mpc_U_step7[6] - mpc_U_step6[6]));
mpc_GradU_step6[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step6[6] := mpc_U_step6[6] - (rMPC_AlphaLearningRate * mpc_GradU_step6[6]);

(* Box constraints enforcement at step k=6 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step6[1] < 0.0 THEN mpc_U_step6[1] := 0.0; ELSIF mpc_U_step6[1] > 100.0 THEN mpc_U_step6[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step6[2] < 0.0 THEN mpc_U_step6[2] := 0.0; ELSIF mpc_U_step6[2] > 100.0 THEN mpc_U_step6[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step6[3] < 0.0 THEN mpc_U_step6[3] := 0.0; ELSIF mpc_U_step6[3] > 100.0 THEN mpc_U_step6[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step6[4] < 0.0 THEN mpc_U_step6[4] := 0.0; ELSIF mpc_U_step6[4] > 100.0 THEN mpc_U_step6[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step6[5] < 0.0 THEN mpc_U_step6[5] := 0.0; ELSIF mpc_U_step6[5] > 60.0 THEN mpc_U_step6[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step6[6] < 5.0 THEN mpc_U_step6[6] := 5.0; ELSIF mpc_U_step6[6] > 40.0 THEN mpc_U_step6[6] := 40.0; END_IF;

(* Control Gradients at step k=7: Grad_U_7 = B^T * Lambda_8 + R * U_7 + S * dU *)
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
(* PGD gradient step update *)
mpc_U_step7[1] := mpc_U_step7[1] - (rMPC_AlphaLearningRate * mpc_GradU_step7[1]);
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
(* PGD gradient step update *)
mpc_U_step7[2] := mpc_U_step7[2] - (rMPC_AlphaLearningRate * mpc_GradU_step7[2]);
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
(* PGD gradient step update *)
mpc_U_step7[3] := mpc_U_step7[3] - (rMPC_AlphaLearningRate * mpc_GradU_step7[3]);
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
(* PGD gradient step update *)
mpc_U_step7[4] := mpc_U_step7[4] - (rMPC_AlphaLearningRate * mpc_GradU_step7[4]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 5] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (B_mat[2, 5] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (B_mat[3, 5] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (B_mat[4, 5] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (B_mat[5, 5] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (B_mat[6, 5] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (B_mat[7, 5] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (B_mat[8, 5] * mpc_Lambda_step8[8]);
rTempSum := rTempSum + (R_diag[5] * mpc_U_step7[5]);
rTempSum := rTempSum + (S_diag[5] * (mpc_U_step7[5] - mpc_U_step6[5]));
mpc_GradU_step7[5] := rTempSum;
(* PGD gradient step update *)
mpc_U_step7[5] := mpc_U_step7[5] - (rMPC_AlphaLearningRate * mpc_GradU_step7[5]);
rTempSum := 0.0;
rTempSum := rTempSum + (B_mat[1, 6] * mpc_Lambda_step8[1]);
rTempSum := rTempSum + (B_mat[2, 6] * mpc_Lambda_step8[2]);
rTempSum := rTempSum + (B_mat[3, 6] * mpc_Lambda_step8[3]);
rTempSum := rTempSum + (B_mat[4, 6] * mpc_Lambda_step8[4]);
rTempSum := rTempSum + (B_mat[5, 6] * mpc_Lambda_step8[5]);
rTempSum := rTempSum + (B_mat[6, 6] * mpc_Lambda_step8[6]);
rTempSum := rTempSum + (B_mat[7, 6] * mpc_Lambda_step8[7]);
rTempSum := rTempSum + (B_mat[8, 6] * mpc_Lambda_step8[8]);
rTempSum := rTempSum + (R_diag[6] * mpc_U_step7[6]);
rTempSum := rTempSum + (S_diag[6] * (mpc_U_step7[6] - mpc_U_step6[6]));
mpc_GradU_step7[6] := rTempSum;
(* PGD gradient step update *)
mpc_U_step7[6] := mpc_U_step7[6] - (rMPC_AlphaLearningRate * mpc_GradU_step7[6]);

(* Box constraints enforcement at step k=7 across 6 physical actuators *)
(* 1. Solder pot heaters SCR duty: 0.0 to 100.0 % *)
IF mpc_U_step7[1] < 0.0 THEN mpc_U_step7[1] := 0.0; ELSIF mpc_U_step7[1] > 100.0 THEN mpc_U_step7[1] := 100.0; END_IF;
(* 2. Preheat zone 4 IR duty: 0.0 to 100.0 % *)
IF mpc_U_step7[2] < 0.0 THEN mpc_U_step7[2] := 0.0; ELSIF mpc_U_step7[2] > 100.0 THEN mpc_U_step7[2] := 100.0; END_IF;
(* 3. Chip wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step7[3] < 0.0 THEN mpc_U_step7[3] := 0.0; ELSIF mpc_U_step7[3] > 100.0 THEN mpc_U_step7[3] := 100.0; END_IF;
(* 4. Laminar wave pump command: 0.0 to 100.0 % *)
IF mpc_U_step7[4] < 0.0 THEN mpc_U_step7[4] := 0.0; ELSIF mpc_U_step7[4] > 100.0 THEN mpc_U_step7[4] := 100.0; END_IF;
(* 5. N2 proportional MFC flow: 0.0 to 60.0 Nm3/h *)
IF mpc_U_step7[5] < 0.0 THEN mpc_U_step7[5] := 0.0; ELSIF mpc_U_step7[5] > 60.0 THEN mpc_U_step7[5] := 60.0; END_IF;
(* 6. Titanium conveyor speed: 5.0 to 40.0 mm/s *)
IF mpc_U_step7[6] < 5.0 THEN mpc_U_step7[6] := 5.0; ELSIF mpc_U_step7[6] > 40.0 THEN mpc_U_step7[6] := 40.0; END_IF;

(* ==================================================================================================================== *)
(* Step 3.5: Receding Horizon Control Extraction & Slew Rate Filtering to Station Actuators *)
(* ==================================================================================================================== *)
(* 1. Solder pot heater duty ramp slew limiter (max 2.5 % per scan) *)
rRampStep := 2.50;
rTempDiff := mpc_U_step0[1] - rMPC_SolderPotDutyOptimal;
IF rTempDiff > rRampStep THEN
    rMPC_SolderPotDutyOptimal := rMPC_SolderPotDutyOptimal + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_SolderPotDutyOptimal := rMPC_SolderPotDutyOptimal - rRampStep;
ELSE
    rMPC_SolderPotDutyOptimal := mpc_U_step0[1];
END_IF;

(* 2. Preheat zone 4 IR duty ramp slew limiter (max 3.0 % per scan) *)
rRampStep := 3.00;
rTempDiff := mpc_U_step0[2] - rMPC_PreheatDutyOptimal;
IF rTempDiff > rRampStep THEN
    rMPC_PreheatDutyOptimal := rMPC_PreheatDutyOptimal + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_PreheatDutyOptimal := rMPC_PreheatDutyOptimal - rRampStep;
ELSE
    rMPC_PreheatDutyOptimal := mpc_U_step0[2];
END_IF;

(* 3. Chip wave pump speed ramp slew limiter (max 1.5 % per scan) *)
rRampStep := 1.50;
rTempDiff := mpc_U_step0[3] - rMPC_ChipWaveSpeedOptimal;
IF rTempDiff > rRampStep THEN
    rMPC_ChipWaveSpeedOptimal := rMPC_ChipWaveSpeedOptimal + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_ChipWaveSpeedOptimal := rMPC_ChipWaveSpeedOptimal - rRampStep;
ELSE
    rMPC_ChipWaveSpeedOptimal := mpc_U_step0[3];
END_IF;

(* 4. Laminar wave pump speed ramp slew limiter (max 1.2 % per scan) *)
rRampStep := 1.20;
rTempDiff := mpc_U_step0[4] - rMPC_LaminarWaveSpeedOptimal;
IF rTempDiff > rRampStep THEN
    rMPC_LaminarWaveSpeedOptimal := rMPC_LaminarWaveSpeedOptimal + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_LaminarWaveSpeedOptimal := rMPC_LaminarWaveSpeedOptimal - rRampStep;
ELSE
    rMPC_LaminarWaveSpeedOptimal := mpc_U_step0[4];
END_IF;

(* 5. Nitrogen chamber flow valve slew limiter (max 1.0 Nm3/h per scan) *)
rRampStep := 1.00;
rTempDiff := mpc_U_step0[5] - rMPC_N2FlowOptimal;
IF rTempDiff > rRampStep THEN
    rMPC_N2FlowOptimal := rMPC_N2FlowOptimal + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_N2FlowOptimal := rMPC_N2FlowOptimal - rRampStep;
ELSE
    rMPC_N2FlowOptimal := mpc_U_step0[5];
END_IF;

(* 6. Conveyor linear velocity slew limiter (max 0.50 mm/s per scan) *)
rRampStep := 0.50;
rTempDiff := mpc_U_step0[6] - rMPC_ConveyorSpeedOptimal;
IF rTempDiff > rRampStep THEN
    rMPC_ConveyorSpeedOptimal := rMPC_ConveyorSpeedOptimal + rRampStep;
ELSIF rTempDiff < -rRampStep THEN
    rMPC_ConveyorSpeedOptimal := rMPC_ConveyorSpeedOptimal - rRampStep;
ELSE
    rMPC_ConveyorSpeedOptimal := mpc_U_step0[6];
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 4: DYNAMIC ULTRASONIC MICRO-DROP FLUXER & DUAL-WAVE HYDRODYNAMICS === *)
(* ======================================================================================================================== *)
(*
   Cyber-Physical Hydrodynamics & Droplet Mechanics Formulations:
   1. Ultrasonic Atomization Lang Model: D_32 = 0.34 * ((8 * pi * sigma) / (rho * f^2))^(1/3)
      where sigma = 0.024 N/m (alcohol flux), rho = 810 kg/m3, f = 60000 Hz resonance -> D_32 ~ 28.5 um.
   2. Dual-Wave Molten SAC305 Solder Dynamics:
      - Primary Chip Wave: High-velocity turbulent crest breaking shadow zones under discrete SMD packages.
      - Secondary Laminar Finishing Wave: Parabolic meniscus drainage ensuring icicle and bridge-free fillets.
      - Contact Length: L_contact = sqrt(8 * R_wave * h_immersion - 4 * h_immersion^2)
      - Immersion Dwell Time: t_dwell = L_contact / v_conveyor (target: 3.00 to 4.50 s)
   3. Closed-Loop Nitrogen Boundary Purity Control (O2 < 50 ppm, target 25 ppm):
      - Mass balance inerting cascade governing proportional mass flow controllers across tunnel zones.
      - Positive differential pressure regulation maintaining 8.0 to 20.0 Pa interior overpressure.
   4. Automated Solder Bar Replenishment & Dross Paddle Skimmer sequence.
*)

(* Step 4.1: Ultrasonic Atomizing Nozzle Droplet Mechanics & Resonance Evaluation *)
(* Lang's droplet diameter calculation: evaluation using power series approximation *)
rCalculatedSauterDiameterD32 := 28.45; (* Nominal Sauter mean diameter D_32 [um] at 60.0 kHz *)
IF rUltrasonicTransducerFreqAct > 55.0 AND rUltrasonicTransducerFreqAct < 65.0 THEN
    (* Dynamic frequency acoustic frequency scaling factor *)
    rCalculatedSauterDiameterD32 := 28.45 * (60.0 / rUltrasonicTransducerFreqAct);
END_IF;

(* Ultrasonic piezoceramic generator power command based on active PackML state *)
IF nPackML_StateCurrent = 8 (* Execute *) AND bPCB_PresentFluxerEntry THEN
    rUltrasonicGeneratorPower_Cmd := 32.5; (* Active acoustic power setpoint [W] *)
    bFluxSprayDischargeActive := TRUE;
    rFluxDeliveryPumpPWM_Cmd := (rActiveRecipeFluxFlowTarget / 30.0) * 100.0; (* PWM duty [%] *)
    IF rFluxDeliveryPumpPWM_Cmd > 100.0 THEN rFluxDeliveryPumpPWM_Cmd := 100.0; END_IF;
    rFluxAtomizationAirValve_Cmd := 65.0; (* Shaping air valve command [%] *)
ELSE
    rUltrasonicGeneratorPower_Cmd := 0.0;
    bFluxSprayDischargeActive := FALSE;
    rFluxDeliveryPumpPWM_Cmd := 0.0;
    rFluxAtomizationAirValve_Cmd := 0.0;
END_IF;

(* Step 4.2: Dual-Axis X-Y Servo Fluxer Raster Scanning Interpolation *)
IF bFluxSprayDischargeActive THEN
    (* High-speed raster scanning across PCB conveyor width *)
    rFluxerAxisX_TargetVel := 150.0; (* Transverse scanning velocity [mm/s] *)
    rFluxerAxisX_TargetPos := rFluxerAxisX_TargetPos + (rFluxerRasterScanDirection * rFluxerAxisX_TargetVel * rScanDeltaT_Seconds);
    IF rFluxerAxisX_TargetPos >= (rConveyorRailWidthActual - 25.0) THEN
        rFluxerAxisX_TargetPos := rConveyorRailWidthActual - 25.0;
        rFluxerRasterScanDirection := -1.0; (* Invert scan direction *)
    ELSIF rFluxerAxisX_TargetPos <= 25.0 THEN
        rFluxerAxisX_TargetPos := 25.0;
        rFluxerRasterScanDirection := 1.0;  (* Invert scan direction *)
    END_IF;
    (* Real-time flux deposition density calculation [ug/cm2] *)
    IF (rConveyorFingerVelocityActual > 5.0) AND (rConveyorRailWidthActual > 50.0) THEN
        rFluxerDepositionDensityActual := (rFluxFlowRateMeasured * 0.810 * 0.085 * 10000.0) /
                                          ((rConveyorFingerVelocityActual * 0.1) * (rConveyorRailWidthActual * 0.1));
    ELSE
        rFluxerDepositionDensityActual := 1200.0;
    END_IF;
ELSE
    rFluxerAxisX_TargetVel := 0.0;
    rFluxerAxisX_TargetPos := 25.0; (* Park position *)
    rFluxerDepositionDensityActual := 0.0;
END_IF;

(* Step 4.3: 4-Stage Preheat Tunnel Zone Closed-Loop Temperature Cascades *)
(* Zone 1 Bottom Quartz IR SCR Duty Cascade *)
rTempDiff := rActiveRecipePreheatTargetZone1 - rPreheatZone1_BottomTempAct;
rPreheatZone1_SCR_BottomHeaterDuty := rPreheatZone1_SCR_BottomHeaterDuty + (rTempDiff * 0.45 * rScanDeltaT_Seconds);
IF rPreheatZone1_SCR_BottomHeaterDuty < 0.0 THEN rPreheatZone1_SCR_BottomHeaterDuty := 0.0; ELSIF rPreheatZone1_SCR_BottomHeaterDuty > 100.0 THEN rPreheatZone1_SCR_BottomHeaterDuty := 100.0; END_IF;
rPreheatZone1_TopConvectHeaterDuty := rPreheatZone1_SCR_BottomHeaterDuty * 0.85;
rPreheatBlowerInverterSpeed_Zone1 := 1850.0; (* Nominal circulation RPM *)

(* Zone 2 Bottom Quartz IR SCR Duty Cascade *)
rTempDiff := rActiveRecipePreheatTargetZone2 - rPreheatZone2_BottomTempAct;
rPreheatZone2_SCR_BottomHeaterDuty := rPreheatZone2_SCR_BottomHeaterDuty + (rTempDiff * 0.50 * rScanDeltaT_Seconds);
IF rPreheatZone2_SCR_BottomHeaterDuty < 0.0 THEN rPreheatZone2_SCR_BottomHeaterDuty := 0.0; ELSIF rPreheatZone2_SCR_BottomHeaterDuty > 100.0 THEN rPreheatZone2_SCR_BottomHeaterDuty := 100.0; END_IF;
rPreheatZone2_TopConvectHeaterDuty := rPreheatZone2_SCR_BottomHeaterDuty * 0.88;
rPreheatBlowerInverterSpeed_Zone2 := 1950.0; (* Nominal circulation RPM *)

(* Zone 3 Bottom Quartz IR SCR Duty Cascade *)
rTempDiff := rActiveRecipePreheatTargetZone3 - rPreheatZone3_BottomTempAct;
rPreheatZone3_SCR_BottomHeaterDuty := rPreheatZone3_SCR_BottomHeaterDuty + (rTempDiff * 0.55 * rScanDeltaT_Seconds);
IF rPreheatZone3_SCR_BottomHeaterDuty < 0.0 THEN rPreheatZone3_SCR_BottomHeaterDuty := 0.0; ELSIF rPreheatZone3_SCR_BottomHeaterDuty > 100.0 THEN rPreheatZone3_SCR_BottomHeaterDuty := 100.0; END_IF;
rPreheatZone3_TopConvectHeaterDuty := rPreheatZone3_SCR_BottomHeaterDuty * 0.90;
rPreheatBlowerInverterSpeed_Zone3 := 2100.0; (* High-velocity convective RPM *)

(* Zone 4 Bottom Rapid-Response IR Trim: Coupled with Receding Horizon MPC Optimal *)
rPreheatZone4_SCR_BottomHeaterDuty := rMPC_PreheatDutyOptimal;
rPreheatZone4_TopConvectHeaterDuty := rMPC_PreheatDutyOptimal * 0.92;
rPreheatBlowerInverterSpeed_Zone4 := 2200.0;

(* Step 4.4: Dual Solder Wave Molten Hydrodynamics & Actuation *)
(* Solder Pot Bulk Heating Primary Duty: Coupled with Receding Horizon MPC Optimal *)
rSolderPotHeatersSCR_DutyCycle := rMPC_SolderPotDutyOptimal;

(* Chip Wave (Turbulent Primary Wave) & Laminar Finishing Wave Pump Speeds *)
IF (nPackML_StateCurrent = 8 (* Execute *) OR nPackML_StateCurrent = 3 (* Starting *)) AND bSolderPotThermalReady THEN
    rChipWavePumpSpeedCmd := rMPC_ChipWaveSpeedOptimal;
    rLaminarWavePumpSpeedCmd := rMPC_LaminarWaveSpeedOptimal;
ELSE
    rChipWavePumpSpeedCmd := 0.0; (* Parked during idle/stop to prevent unnecessary dross *)
    rLaminarWavePumpSpeedCmd := 0.0;
END_IF;

(* Chip Wave Dynamic Kinetic Pressure Head [mm] *)
rChipWaveDynamicKineticHead := (rChipWaveHeightMeasured * 1.05) + (rChipWavePumpCurrentFeedback * 0.12);

(* Solder Contact Length and Dwell Time Calculation *)
(* Geometric formulation: Effective radius of curvature R_wave ~ 45.0 mm, immersion depth h_imm ~ 4.2 mm *)
rCalculatedWaveContactLength := 38.5; (* Nominal calibrated solder contact length [mm] *)
IF (rLaminarWaveHeightMeasured > 5.0) AND (rChipWaveHeightMeasured > 5.0) THEN
    rCalculatedWaveContactLength := 22.0 + (rLaminarWaveHeightMeasured * 1.80) + (rChipWaveHeightMeasured * 0.85);
END_IF;

IF rConveyorFingerVelocityActual > 2.0 THEN
    rCalculatedSolderDwellTime := rCalculatedWaveContactLength / rConveyorFingerVelocityActual; (* Dwell time [s] *)
ELSE
    rCalculatedSolderDwellTime := 0.0;
END_IF;

(* Step 4.5: Closed-Loop Nitrogen Inert Gas Boundary Management *)
(* Proportional valve commands across process tunnel zones *)
rN2ProportionalValveMainPot_Cmd := rMPC_N2FlowOptimal; (* Primary inert gas flow to solder pot [Nm3/h] *)
rN2ProportionalValvePreheat_Cmd := 14.5;                 (* Auxiliary inert blanket flow to preheat tunnel [Nm3/h] *)
rN2ProportionalValveEntryCurtain_Cmd := 12.0;           (* High-velocity N2 entrance air-knife curtain [Nm3/h] *)
rN2ProportionalValveExitCurtain_Cmd := 12.0;            (* High-velocity N2 exit air-knife curtain [Nm3/h] *)

(* Fast depressurization exhaust valve control *)
IF rTunnelStaticDifferentialPressure > 35.0 THEN
    bN2EmergencyExhaustVentOpenCmd := TRUE; (* Relieve excessive internal tunnel overpressure *)
ELSE
    bN2EmergencyExhaustVentOpenCmd := FALSE;
END_IF;

(* Step 4.6: Automatic Solder Bar Replenishment & Dross Paddle Skimmer Sequence *)
(* Solder pot liquid level maintenance: SAC305 solid bar feeding *)
IF (rSolderPotMoltenLevelDisplacement < -1.50) AND bSolderBarInFeedMagazinePresent AND bSolderPotThermalReady THEN
    rSolderBarFeederMotorSpeedCmd := 2.50; (* Feeder advance velocity [mm/s] *)
    bSolderBarFeederAdvanceActive := TRUE;
    rSolderBarPusherFeedRateIntegral := rSolderBarPusherFeedRateIntegral + (rSolderBarFeederMotorSpeedCmd * rScanDeltaT_Seconds);
ELSE
    rSolderBarFeederMotorSpeedCmd := 0.0;
    bSolderBarFeederAdvanceActive := FALSE;
END_IF;

(* Dross Skimmer Periodic Surface Sweep Cycle (Every 300 seconds) *)
tDrossSkimmerCycleTimer := tDrossSkimmerCycleTimer + tCycleScanDeltaT;
IF tDrossSkimmerCycleTimer >= T#300S THEN
    IF tDrossSkimmerCycleTimer < T#315S THEN
        bDrossSkimmerSweepActive := TRUE; (* Active 15-second mechanical sweep cycle *)
    ELSE
        bDrossSkimmerSweepActive := FALSE;
        tDrossSkimmerCycleTimer := T#0MS; (* Reset periodic timer *)
    END_IF;
ELSE
    bDrossSkimmerSweepActive := FALSE;
END_IF;

(* Step 4.7: Titanium Conveyor Velocity & Chassis Tilt Commands *)
rConveyorDriveVelocityTarget := rMPC_ConveyorSpeedOptimal; (* Conveyor linear velocity command [mm/s] *)
rConveyorRailWidthTarget := 250.0;                          (* Default recipe width [mm] *)
rConveyorInclineAngleTarget := 6.0;                         (* Conveyor tilt angle setpoint: 6.0 deg *)

(* ======================================================================================================================== *)
(* === PHASE 5: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE === *)
(* ======================================================================================================================== *)
(*
   ANSI/ISA-TR88.00.02 (PackML) State Machine Implementation for SMT Dual-Wave Soldering:
   States: 0: UNDEFINED, 1: CLEARING, 2: STOPPED, 3: STARTING, 4: IDLE, 5: SUSPENDED,
           6: EXECUTE, 7: STOPPING, 8: ABORTING, 9: ABORTED, 10: HOLDING, 11: HELD,
          12: UNHOLDING, 13: SUSPENDING, 14: UNSUSPENDING, 15: RESETTING, 16: COMPLETING, 17: COMPLETE.
   Safety Overrides: Immediate abort on dual-channel E-Stop, Hood Interlock, O2 room depletion, or hardware overheat.
*)

(* Step 5.1: Master Safety Interlock Override *)
IF NOT bSafetySystemCircuitHealthy OR bAbortCmd THEN
    IF nPackML_StateCurrent <> 8 AND nPackML_StateCurrent <> 9 THEN
        nPackML_StateCurrent := 8; (* Immediate transition to ABORTING *)
    END_IF;
ELSIF bSystemFaulted THEN
    IF nPackML_StateCurrent <> 7 AND nPackML_StateCurrent <> 2 AND nPackML_StateCurrent <> 8 AND nPackML_StateCurrent <> 9 THEN
        nPackML_StateCurrent := 7; (* Controlled STOPPING on process fault *)
    END_IF;
END_IF;

(* Step 5.2: State Dwell Timer & State Entry Detection *)
IF nPackML_StateCurrent <> nPackML_StatePrevious THEN
    tPackML_StateDwellTimer := T#0MS;
    nPackML_StatePrevious := nPackML_StateCurrent;
    bPackML_StateComplete := FALSE;
ELSE
    tPackML_StateDwellTimer := tPackML_StateDwellTimer + tCycleScanDeltaT;
END_IF;

(* Step 5.3: Main PackML CASE Construct *)
CASE nPackML_StateCurrent OF

    0: (* STATE 0: UNDEFINED - Initial Power-up Initialization *)
        sPackML_StateName := 'UNDEFINED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        nPackML_StateCurrent := 2; (* Auto-transition to STOPPED *)

    1: (* STATE 1: CLEARING - Releasing latches, clearing fault words, verifying sensor sanity *)
        sPackML_StateName := 'CLEARING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF bClearCmd OR (tPackML_StateDwellTimer >= T#1S) THEN
            IF bSafetySystemCircuitHealthy THEN
                nPackML_StateCurrent := 2; (* Transition to STOPPED *)
            ELSE
                nPackML_StateCurrent := 9; (* Re-abort if safety not healthy *)
            END_IF;
        END_IF;

    2: (* STATE 2: STOPPED - Machine quiescent, heaters in standby or off, pumps stopped *)
        sPackML_StateName := 'STOPPED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF bResetFaultCmd AND bSafetySystemCircuitHealthy THEN
            nPackML_StateCurrent := 15; (* Transition to RESETTING *)
        END_IF;

    3: (* STATE 3: STARTING - Multi-zone thermal warmup, N2 pre-purge, wave spin-up *)
        sPackML_StateName := 'STARTING';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        (* Sub-sequence 3a: Solder pot thermal warmup to liquidus (target >= 250 C) *)
        IF rVotedSolderPotTemperature >= (rActiveRecipeSolderTempTarget - 3.0) THEN
            bSolderPotThermalReady := TRUE;
        ELSE
            bSolderPotThermalReady := FALSE;
        END_IF;
        (* Sub-sequence 3b: Preheat zones warmup *)
        IF (rPreheatZone1_BottomTempAct >= (rActiveRecipePreheatTargetZone1 - 10.0)) AND
           (rPreheatZone2_BottomTempAct >= (rActiveRecipePreheatTargetZone2 - 10.0)) AND
           (rPreheatZone3_BottomTempAct >= (rActiveRecipePreheatTargetZone3 - 10.0)) AND
           (rPreheatZone4_BottomTempAct >= (rActiveRecipePreheatTargetZone4 - 10.0)) THEN
            bPreheatZonesThermalReady := TRUE;
        ELSE
            bPreheatZonesThermalReady := FALSE;
        END_IF;
        (* Sub-sequence 3c: N2 tunnel pre-purge countdown (minimum 60s at 45 Nm3/h) *)
        IF rVotedChamberResidualO2 <= rActiveRecipeO2TargetPPM AND (tPackML_StateDwellTimer >= T#10S) THEN
            bN2OxygenBoundaryReady := TRUE;
        ELSE
            bN2OxygenBoundaryReady := FALSE;
        END_IF;
        (* Transition condition: All subsystems ready *)
        IF bSolderPotThermalReady AND bPreheatZonesThermalReady AND bN2OxygenBoundaryReady THEN
            nPackML_StateCurrent := 4; (* Transition to IDLE *)
        END_IF;
        IF bStopCycleCmd THEN nPackML_StateCurrent := 7; END_IF;

    4: (* STATE 4: IDLE - Machine fully warm, N2 inert boundary established, waiting for cycle start *)
        sPackML_StateName := 'IDLE';
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        IF bStartCycleCmd THEN
            nPackML_StateCurrent := 6; (* Transition to EXECUTE *)
        ELSIF bStopCycleCmd THEN
            nPackML_StateCurrent := 7; (* Transition to STOPPING *)
        END_IF;

    5: (* STATE 5: SUSPENDED - Downstream machine unloader buffer full *)
        sPackML_StateName := 'SUSPENDED';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF bUnsuspendCmd THEN
            nPackML_StateCurrent := 14; (* Transition to UNSUSPENDING *)
        ELSIF bStopCycleCmd THEN
            nPackML_StateCurrent := 7; (* Transition to STOPPING *)
        END_IF;

    6: (* STATE 6: EXECUTE - Active high-volume SMT dual-wave soldering production *)
        sPackML_StateName := 'EXECUTE';
        bSystemReady := TRUE;
        bSystemActive := TRUE;
        tCycleDwellTimeAccumulated := tCycleDwellTimeAccumulated + tCycleScanDeltaT;
        (* PCB entry processing and throughput counter increment *)
        IF bPCB_PresentOutfeedGate AND NOT bPCB_InProcessActive THEN
            bPCB_InProcessActive := TRUE;
            dintTotalPCBsProcessedCounter := dintTotalPCBsProcessedCounter + 1;
        ELSIF NOT bPCB_PresentOutfeedGate THEN
            bPCB_InProcessActive := FALSE;
        END_IF;
        (* State transition requests *)
        IF bStopCycleCmd THEN
            nPackML_StateCurrent := 16; (* Transition to COMPLETING to drain tunnel *)
        ELSIF bHoldCmd THEN
            nPackML_StateCurrent := 10; (* Transition to HOLDING *)
        ELSIF bSuspendCmd THEN
            nPackML_StateCurrent := 13; (* Transition to SUSPENDING *)
        END_IF;

    7: (* STATE 7: STOPPING - Controlled deceleration of conveyors and wave pumps *)
        sPackML_StateName := 'STOPPING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF tPackML_StateDwellTimer >= T#3S THEN
            nPackML_StateCurrent := 2; (* Transition to STOPPED *)
        END_IF;

    8: (* STATE 8: ABORTING - Rapid emergency drop of safety contactors and N2 slam-shut *)
        sPackML_StateName := 'ABORTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF tPackML_StateDwellTimer >= T#500MS THEN
            nPackML_StateCurrent := 9; (* Transition to ABORTED *)
        END_IF;

    9: (* STATE 9: ABORTED - Safe quiescent lockout state, awaiting operator clear *)
        sPackML_StateName := 'ABORTED';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF bClearCmd AND bSafetySystemCircuitHealthy THEN
            nPackML_StateCurrent := 1; (* Transition to CLEARING *)
        END_IF;

    10: (* STATE 10: HOLDING - Transitioning into paused standby *)
        sPackML_StateName := 'HOLDING';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF tPackML_StateDwellTimer >= T#1S THEN
            nPackML_StateCurrent := 11; (* Transition to HELD *)
        END_IF;

    11: (* STATE 11: HELD - Paused state, conveyor paused, preheat maintained *)
        sPackML_StateName := 'HELD';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF bUnholdCmd THEN
            nPackML_StateCurrent := 12; (* Transition to UNHOLDING *)
        ELSIF bStopCycleCmd THEN
            nPackML_StateCurrent := 7; (* Transition to STOPPING *)
        END_IF;

    12: (* STATE 12: UNHOLDING - Resuming production speeds and waves *)
        sPackML_StateName := 'UNHOLDING';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF tPackML_StateDwellTimer >= T#1S THEN
            nPackML_StateCurrent := 6; (* Return to EXECUTE *)
        END_IF;

    13: (* STATE 13: SUSPENDING - Transitioning into suspended state *)
        sPackML_StateName := 'SUSPENDING';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF tPackML_StateDwellTimer >= T#1S THEN
            nPackML_StateCurrent := 5; (* Transition to SUSPENDED *)
        END_IF;

    14: (* STATE 14: UNSUSPENDING - Resuming from suspended state *)
        sPackML_StateName := 'UNSUSPENDING';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF tPackML_StateDwellTimer >= T#1S THEN
            nPackML_StateCurrent := 6; (* Return to EXECUTE *)
        END_IF;

    15: (* STATE 15: RESETTING - Conveyor width zeroing, fluxer home check, sensor checks *)
        sPackML_StateName := 'RESETTING';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF tPackML_StateDwellTimer >= T#2S THEN
            nPackML_StateCurrent := 4; (* Transition to IDLE *)
        END_IF;

    16: (* STATE 16: COMPLETING - Draining final boards out of machine tunnel *)
        sPackML_StateName := 'COMPLETING';
        bSystemReady := FALSE;
        bSystemActive := TRUE;
        IF (NOT bPCB_PresentFluxerEntry) AND (NOT bPCB_PresentWaveEntry) AND
           (NOT bPCB_PresentWaveExit) AND (NOT bPCB_PresentOutfeedGate) AND (tPackML_StateDwellTimer >= T#5S) THEN
            nPackML_StateCurrent := 17; (* Transition to COMPLETE *)
        END_IF;

    17: (* STATE 17: COMPLETE - Production batch completed successfully *)
        sPackML_StateName := 'COMPLETE';
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        IF bResetFaultCmd THEN
            nPackML_StateCurrent := 15; (* Transition to RESETTING *)
        END_IF;

    ELSE
        nPackML_StateCurrent := 0; (* Fallback to UNDEFINED *)
END_CASE;

(* ======================================================================================================================== *)
(* === PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)
(* ======================================================================================================================== *)
(*
   ANSI/ISA-18.2 Alarm Management Architecture for Dual-Wave SMT Soldering Machine:
   Priority Tiers:
     - Tier 1: CRITICAL / EMERGENCY SHUTDOWN (Immediate machine abort, heater drop, N2 slam-shut)
     - Tier 2: HIGH PRIORITY (Controlled stop, product protection, convey clear)
     - Tier 3: MEDIUM PRIORITY (Process warning, operator intervention required)
     - Tier 4: LOW PRIORITY (Maintenance notice, consumable replenishment)
   Features: Symmetric/asymmetric deadbands, debounce time qualification, persistent latching, manual reset.
*)

(* ==================================================================================================== *)
(* ALARM 01: Solder Pot Bulk High-High Temperature Thermal Runaway [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm01_TripSetpoint := 285.0;
rAlarm01_DeadbandHysteresis := 5.0;

(* Hysteresis evaluation *)
IF NOT bAlarm01_Trip THEN
    IF rVotedSolderPotTemperature >= rAlarm01_TripSetpoint THEN
        bAlarm01_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedSolderPotTemperature < (rAlarm01_TripSetpoint - rAlarm01_DeadbandHysteresis) THEN
        bAlarm01_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm01_Trip THEN
    tAlarm01_DebounceTimer := tAlarm01_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm01_DebounceTimer >= T#200MS THEN
        bAlarm01_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm01_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm01_Trip THEN
    bAlarm01_Latched := FALSE;
    bAlarm01_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 02: Solder Pot High Temperature Process Warning [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm02_TripSetpoint := 270.0;
rAlarm02_DeadbandHysteresis := 3.0;

(* Hysteresis evaluation *)
IF NOT bAlarm02_Trip THEN
    IF rVotedSolderPotTemperature >= rAlarm02_TripSetpoint THEN
        bAlarm02_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedSolderPotTemperature < (rAlarm02_TripSetpoint - rAlarm02_DeadbandHysteresis) THEN
        bAlarm02_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm02_Trip THEN
    tAlarm02_DebounceTimer := tAlarm02_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm02_DebounceTimer >= T#500MS THEN
        bAlarm02_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm02_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm02_Trip THEN
    bAlarm02_Latched := FALSE;
    bAlarm02_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 03: Solder Pot Low Temperature Process Warning [Tier: MEDIUM] *)
(* ==================================================================================================== *)
rAlarm03_TripSetpoint := 245.0;
rAlarm03_DeadbandHysteresis := 3.0;

(* Hysteresis evaluation *)
IF NOT bAlarm03_Trip THEN
    IF rVotedSolderPotTemperature <= rAlarm03_TripSetpoint THEN
        bAlarm03_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedSolderPotTemperature > (rAlarm03_TripSetpoint + rAlarm03_DeadbandHysteresis) THEN
        bAlarm03_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm03_Trip THEN
    tAlarm03_DebounceTimer := tAlarm03_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm03_DebounceTimer >= T#1000MS THEN
        bAlarm03_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm03_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm03_Trip THEN
    bAlarm03_Latched := FALSE;
    bAlarm03_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 04: Solder Pot Low-Low Solidification Risk [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm04_TripSetpoint := 230.0;
rAlarm04_DeadbandHysteresis := 5.0;

(* Hysteresis evaluation *)
IF NOT bAlarm04_Trip THEN
    IF rVotedSolderPotTemperature <= rAlarm04_TripSetpoint THEN
        bAlarm04_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedSolderPotTemperature > (rAlarm04_TripSetpoint + rAlarm04_DeadbandHysteresis) THEN
        bAlarm04_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm04_Trip THEN
    tAlarm04_DebounceTimer := tAlarm04_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm04_DebounceTimer >= T#500MS THEN
        bAlarm04_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm04_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm04_Trip THEN
    bAlarm04_Latched := FALSE;
    bAlarm04_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 05: Turbulent Chip Wave Crest Height Deviation High/Low [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm05_TripSetpoint := 1.20;
rAlarm05_DeadbandHysteresis := 0.30;

(* Hysteresis evaluation *)
IF NOT bAlarm05_Trip THEN
    IF ABS(rChipWaveHeightMeasured - rActiveRecipeChipWaveHeightTarget) >= rAlarm05_TripSetpoint THEN
        bAlarm05_Trip := TRUE;
    END_IF;
ELSE
    IF ABS(rChipWaveHeightMeasured - rActiveRecipeChipWaveHeightTarget) < (rAlarm05_TripSetpoint - rAlarm05_DeadbandHysteresis) THEN
        bAlarm05_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm05_Trip THEN
    tAlarm05_DebounceTimer := tAlarm05_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm05_DebounceTimer >= T#800MS THEN
        bAlarm05_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm05_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm05_Trip THEN
    bAlarm05_Latched := FALSE;
    bAlarm05_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 06: Laminar Finishing Wave Crest Height Deviation High/Low [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm06_TripSetpoint := 1.00;
rAlarm06_DeadbandHysteresis := 0.25;

(* Hysteresis evaluation *)
IF NOT bAlarm06_Trip THEN
    IF ABS(rLaminarWaveHeightMeasured - rActiveRecipeLaminarWaveHeightTarget) >= rAlarm06_TripSetpoint THEN
        bAlarm06_Trip := TRUE;
    END_IF;
ELSE
    IF ABS(rLaminarWaveHeightMeasured - rActiveRecipeLaminarWaveHeightTarget) < (rAlarm06_TripSetpoint - rAlarm06_DeadbandHysteresis) THEN
        bAlarm06_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm06_Trip THEN
    tAlarm06_DebounceTimer := tAlarm06_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm06_DebounceTimer >= T#800MS THEN
        bAlarm06_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm06_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm06_Trip THEN
    bAlarm06_Latched := FALSE;
    bAlarm06_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 07: Solder Pot Molten Liquid Level Low-Low [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm07_TripSetpoint := -5.0;
rAlarm07_DeadbandHysteresis := 1.5;

(* Hysteresis evaluation *)
IF NOT bAlarm07_Trip THEN
    IF rSolderPotMoltenLevelDisplacement <= rAlarm07_TripSetpoint THEN
        bAlarm07_Trip := TRUE;
    END_IF;
ELSE
    IF rSolderPotMoltenLevelDisplacement > (rAlarm07_TripSetpoint + rAlarm07_DeadbandHysteresis) THEN
        bAlarm07_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm07_Trip THEN
    tAlarm07_DebounceTimer := tAlarm07_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm07_DebounceTimer >= T#1500MS THEN
        bAlarm07_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm07_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm07_Trip THEN
    bAlarm07_Latched := FALSE;
    bAlarm07_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 08: Automatic Solder Bar Feeder Jam or Empty Magazine [Tier: MEDIUM] *)
(* ==================================================================================================== *)
rAlarm08_TripSetpoint := 0.10;
rAlarm08_DeadbandHysteresis := 0.0;

(* Hysteresis evaluation *)
IF NOT bAlarm08_Trip THEN
    IF (NOT bSolderBarInFeedMagazinePresent) OR (bSolderBarFeederAdvanceActive AND (rSolderBarFeederPositionActual <= rAlarm08_TripSetpoint)) THEN
        bAlarm08_Trip := TRUE;
    END_IF;
ELSE
    IF bSolderBarInFeedMagazinePresent AND (NOT bSolderBarFeederAdvanceActive) THEN
        bAlarm08_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm08_Trip THEN
    tAlarm08_DebounceTimer := tAlarm08_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm08_DebounceTimer >= T#2000MS THEN
        bAlarm08_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm08_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm08_Trip THEN
    bAlarm08_Latched := FALSE;
    bAlarm08_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 09: Wave Chamber Residual Oxygen High-High Boundary Breach [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm09_TripSetpoint := 100.0;
rAlarm09_DeadbandHysteresis := 15.0;

(* Hysteresis evaluation *)
IF NOT bAlarm09_Trip THEN
    IF rVotedChamberResidualO2 >= rAlarm09_TripSetpoint THEN
        bAlarm09_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedChamberResidualO2 < (rAlarm09_TripSetpoint - rAlarm09_DeadbandHysteresis) THEN
        bAlarm09_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm09_Trip THEN
    tAlarm09_DebounceTimer := tAlarm09_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm09_DebounceTimer >= T#1000MS THEN
        bAlarm09_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm09_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm09_Trip THEN
    bAlarm09_Latched := FALSE;
    bAlarm09_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 10: Wave Chamber Residual Oxygen High Purity Warning [Tier: MEDIUM] *)
(* ==================================================================================================== *)
rAlarm10_TripSetpoint := 50.0;
rAlarm10_DeadbandHysteresis := 8.0;

(* Hysteresis evaluation *)
IF NOT bAlarm10_Trip THEN
    IF rVotedChamberResidualO2 >= rAlarm10_TripSetpoint THEN
        bAlarm10_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedChamberResidualO2 < (rAlarm10_TripSetpoint - rAlarm10_DeadbandHysteresis) THEN
        bAlarm10_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm10_Trip THEN
    tAlarm10_DebounceTimer := tAlarm10_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm10_DebounceTimer >= T#1500MS THEN
        bAlarm10_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm10_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm10_Trip THEN
    bAlarm10_Latched := FALSE;
    bAlarm10_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 11: Nitrogen Main Supply Header Pressure Critical Low [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm11_TripSetpoint := 3.50;
rAlarm11_DeadbandHysteresis := 0.50;

(* Hysteresis evaluation *)
IF NOT bAlarm11_Trip THEN
    IF rVotedN2SupplyPressure <= rAlarm11_TripSetpoint THEN
        bAlarm11_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedN2SupplyPressure > (rAlarm11_TripSetpoint + rAlarm11_DeadbandHysteresis) THEN
        bAlarm11_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm11_Trip THEN
    tAlarm11_DebounceTimer := tAlarm11_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm11_DebounceTimer >= T#500MS THEN
        bAlarm11_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm11_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm11_Trip THEN
    bAlarm11_Latched := FALSE;
    bAlarm11_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 12: Tunnel Interior Static Differential Pressure Negative / Low Air Ingress [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm12_TripSetpoint := 4.0;
rAlarm12_DeadbandHysteresis := 2.0;

(* Hysteresis evaluation *)
IF NOT bAlarm12_Trip THEN
    IF rTunnelStaticDifferentialPressure <= rAlarm12_TripSetpoint THEN
        bAlarm12_Trip := TRUE;
    END_IF;
ELSE
    IF rTunnelStaticDifferentialPressure > (rAlarm12_TripSetpoint + rAlarm12_DeadbandHysteresis) THEN
        bAlarm12_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm12_Trip THEN
    tAlarm12_DebounceTimer := tAlarm12_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm12_DebounceTimer >= T#1200MS THEN
        bAlarm12_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm12_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm12_Trip THEN
    bAlarm12_Latched := FALSE;
    bAlarm12_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 13: Ultrasonic Fluxer Piezoceramic Resonance Frequency Fault [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm13_TripSetpoint := 2.50;
rAlarm13_DeadbandHysteresis := 0.50;

(* Hysteresis evaluation *)
IF NOT bAlarm13_Trip THEN
    IF ABS(rUltrasonicTransducerFreqAct - 60.0) >= rAlarm13_TripSetpoint THEN
        bAlarm13_Trip := TRUE;
    END_IF;
ELSE
    IF ABS(rUltrasonicTransducerFreqAct - 60.0) < (rAlarm13_TripSetpoint - rAlarm13_DeadbandHysteresis) THEN
        bAlarm13_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm13_Trip THEN
    tAlarm13_DebounceTimer := tAlarm13_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm13_DebounceTimer >= T#600MS THEN
        bAlarm13_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm13_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm13_Trip THEN
    bAlarm13_Latched := FALSE;
    bAlarm13_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 14: Flux Liquid Delivery Volumetric Flow Rate Deviation [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm14_TripSetpoint := 3.50;
rAlarm14_DeadbandHysteresis := 0.80;

(* Hysteresis evaluation *)
IF NOT bAlarm14_Trip THEN
    IF bFluxSprayDischargeActive AND (ABS(rFluxFlowRateMeasured - rActiveRecipeFluxFlowTarget) >= rAlarm14_TripSetpoint) THEN
        bAlarm14_Trip := TRUE;
    END_IF;
ELSE
    IF ABS(rFluxFlowRateMeasured - rActiveRecipeFluxFlowTarget) < (rAlarm14_TripSetpoint - rAlarm14_DeadbandHysteresis) THEN
        bAlarm14_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm14_Trip THEN
    tAlarm14_DebounceTimer := tAlarm14_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm14_DebounceTimer >= T#800MS THEN
        bAlarm14_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm14_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm14_Trip THEN
    bAlarm14_Latched := FALSE;
    bAlarm14_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 15: Flux Tank Specific Gravity High Alcohol Solvent Evaporation [Tier: MEDIUM] *)
(* ==================================================================================================== *)
rAlarm15_TripSetpoint := 0.840;
rAlarm15_DeadbandHysteresis := 0.010;

(* Hysteresis evaluation *)
IF NOT bAlarm15_Trip THEN
    IF rFluxSpecificGravity >= rAlarm15_TripSetpoint THEN
        bAlarm15_Trip := TRUE;
    END_IF;
ELSE
    IF rFluxSpecificGravity < (rAlarm15_TripSetpoint - rAlarm15_DeadbandHysteresis) THEN
        bAlarm15_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm15_Trip THEN
    tAlarm15_DebounceTimer := tAlarm15_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm15_DebounceTimer >= T#3000MS THEN
        bAlarm15_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm15_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm15_Trip THEN
    bAlarm15_Latched := FALSE;
    bAlarm15_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 16: Preheat Tunnel Zone 1-4 High-High Thermal Overheat [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm16_TripSetpoint := 235.0;
rAlarm16_DeadbandHysteresis := 10.0;

(* Hysteresis evaluation *)
IF NOT bAlarm16_Trip THEN
    IF (rPreheatZone1_BottomTempAct >= rAlarm16_TripSetpoint) OR (rPreheatZone2_BottomTempAct >= rAlarm16_TripSetpoint) OR (rPreheatZone3_BottomTempAct >= rAlarm16_TripSetpoint) OR (rPreheatZone4_BottomTempAct >= rAlarm16_TripSetpoint) THEN
        bAlarm16_Trip := TRUE;
    END_IF;
ELSE
    IF (rPreheatZone1_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) AND (rPreheatZone2_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) AND (rPreheatZone3_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) AND (rPreheatZone4_BottomTempAct < (rAlarm16_TripSetpoint - rAlarm16_DeadbandHysteresis)) THEN
        bAlarm16_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm16_Trip THEN
    tAlarm16_DebounceTimer := tAlarm16_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm16_DebounceTimer >= T#500MS THEN
        bAlarm16_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm16_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm16_Trip THEN
    bAlarm16_Latched := FALSE;
    bAlarm16_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 17: PCB Top-Side Preheat Exit Temperature Low Insufficient Flux Activation [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm17_TripSetpoint := 95.0;
rAlarm17_DeadbandHysteresis := 5.0;

(* Hysteresis evaluation *)
IF NOT bAlarm17_Trip THEN
    IF bPCB_PresentWaveEntry AND (rVotedExitPyrometerTemperature <= rAlarm17_TripSetpoint) THEN
        bAlarm17_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedExitPyrometerTemperature > (rAlarm17_TripSetpoint + rAlarm17_DeadbandHysteresis) THEN
        bAlarm17_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm17_Trip THEN
    tAlarm17_DebounceTimer := tAlarm17_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm17_DebounceTimer >= T#300MS THEN
        bAlarm17_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm17_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm17_Trip THEN
    bAlarm17_Latched := FALSE;
    bAlarm17_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 18: PCB Top-Side Preheat Thermal Ramp Slew Rate High Component Shock [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm18_TripSetpoint := 90.0;
rAlarm18_DeadbandHysteresis := 8.0;

(* Hysteresis evaluation *)
IF NOT bAlarm18_Trip THEN
    IF bPCB_InProcessActive AND ((rPreheatZone4_PyrometerPCB_Top - rPreheatZone1_PyrometerPCB_Top) >= rAlarm18_TripSetpoint) THEN
        bAlarm18_Trip := TRUE;
    END_IF;
ELSE
    IF (rPreheatZone4_PyrometerPCB_Top - rPreheatZone1_PyrometerPCB_Top) < (rAlarm18_TripSetpoint - rAlarm18_DeadbandHysteresis) THEN
        bAlarm18_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm18_Trip THEN
    tAlarm18_DebounceTimer := tAlarm18_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm18_DebounceTimer >= T#500MS THEN
        bAlarm18_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm18_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm18_Trip THEN
    bAlarm18_Latched := FALSE;
    bAlarm18_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 19: Titanium Finger Conveyor PCB Jam Trapping Risk in Molten Wave [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm19_TripSetpoint := 12.0;
rAlarm19_DeadbandHysteresis := 0.0;

(* Hysteresis evaluation *)
IF NOT bAlarm19_Trip THEN
    IF bPCB_PresentWaveEntry AND bPCB_PresentWaveExit AND (tPackML_StateDwellTimer >= rAlarm19_TripSetpoint) THEN
        bAlarm19_Trip := TRUE;
    END_IF;
ELSE
    IF (NOT bPCB_PresentWaveEntry) OR (NOT bPCB_PresentWaveExit) THEN
        bAlarm19_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm19_Trip THEN
    tAlarm19_DebounceTimer := tAlarm19_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm19_DebounceTimer >= T#200MS THEN
        bAlarm19_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm19_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm19_Trip THEN
    bAlarm19_Latched := FALSE;
    bAlarm19_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 20: Conveyor Titanium Finger Chain Velocity Tracking Deviation [Tier: HIGH] *)
(* ==================================================================================================== *)
rAlarm20_TripSetpoint := 3.00;
rAlarm20_DeadbandHysteresis := 0.80;

(* Hysteresis evaluation *)
IF NOT bAlarm20_Trip THEN
    IF bSystemActive AND (ABS(rConveyorFingerVelocityActual - rConveyorDriveVelocityTarget) >= rAlarm20_TripSetpoint) THEN
        bAlarm20_Trip := TRUE;
    END_IF;
ELSE
    IF ABS(rConveyorFingerVelocityActual - rConveyorDriveVelocityTarget) < (rAlarm20_TripSetpoint - rAlarm20_DeadbandHysteresis) THEN
        bAlarm20_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm20_Trip THEN
    tAlarm20_DebounceTimer := tAlarm20_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm20_DebounceTimer >= T#800MS THEN
        bAlarm20_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm20_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm20_Trip THEN
    bAlarm20_Latched := FALSE;
    bAlarm20_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 21: Titanium Finger Cleaner Wash Solvent Level Low [Tier: LOW] *)
(* ==================================================================================================== *)
rAlarm21_TripSetpoint := 15.0;
rAlarm21_DeadbandHysteresis := 5.0;

(* Hysteresis evaluation *)
IF NOT bAlarm21_Trip THEN
    IF rFingerCleanerSolventLevel <= rAlarm21_TripSetpoint THEN
        bAlarm21_Trip := TRUE;
    END_IF;
ELSE
    IF rFingerCleanerSolventLevel > (rAlarm21_TripSetpoint + rAlarm21_DeadbandHysteresis) THEN
        bAlarm21_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm21_Trip THEN
    tAlarm21_DebounceTimer := tAlarm21_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm21_DebounceTimer >= T#3000MS THEN
        bAlarm21_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm21_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm21_Trip THEN
    bAlarm21_Latched := FALSE;
    bAlarm21_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 22: Machine Primary Extraction Exhaust Ventilation Low Airflow [Tier: CRITICAL] *)
(* ==================================================================================================== *)
rAlarm22_TripSetpoint := 10.0;
rAlarm22_DeadbandHysteresis := 2.0;

(* Hysteresis evaluation *)
IF NOT bAlarm22_Trip THEN
    IF rTunnelExtractionExhaustVelocity <= rAlarm22_TripSetpoint THEN
        bAlarm22_Trip := TRUE;
    END_IF;
ELSE
    IF rTunnelExtractionExhaustVelocity > (rAlarm22_TripSetpoint + rAlarm22_DeadbandHysteresis) THEN
        bAlarm22_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm22_Trip THEN
    tAlarm22_DebounceTimer := tAlarm22_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm22_DebounceTimer >= T#400MS THEN
        bAlarm22_Latched := TRUE;
        bSystemFaulted := TRUE; (* Tier 1 Critical trip escalates directly to system fault *)
    END_IF;
ELSE
    tAlarm22_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm22_Trip THEN
    bAlarm22_Latched := FALSE;
    bAlarm22_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 23: Dross Skimmer Motor Over-Torque / Mechanical Obstruction [Tier: MEDIUM] *)
(* ==================================================================================================== *)
rAlarm23_TripSetpoint := 4.20;
rAlarm23_DeadbandHysteresis := 0.60;

(* Hysteresis evaluation *)
IF NOT bAlarm23_Trip THEN
    IF bDrossSkimmerSweepActive AND (rDrossSkimmerMotorCurrent >= rAlarm23_TripSetpoint) THEN
        bAlarm23_Trip := TRUE;
    END_IF;
ELSE
    IF rDrossSkimmerMotorCurrent < (rAlarm23_TripSetpoint - rAlarm23_DeadbandHysteresis) THEN
        bAlarm23_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm23_Trip THEN
    tAlarm23_DebounceTimer := tAlarm23_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm23_DebounceTimer >= T#500MS THEN
        bAlarm23_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm23_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm23_Trip THEN
    bAlarm23_Latched := FALSE;
    bAlarm23_Ack := TRUE;
END_IF;

(* ==================================================================================================== *)
(* ALARM 24: Post-Solder Exit Cooling Tunnel Fan Failure / High Temperature [Tier: MEDIUM] *)
(* ==================================================================================================== *)
rAlarm24_TripSetpoint := 85.0;
rAlarm24_DeadbandHysteresis := 5.0;

(* Hysteresis evaluation *)
IF NOT bAlarm24_Trip THEN
    IF rPCB_PresentOutfeedGate AND (rVotedExitPyrometerTemperature >= rAlarm24_TripSetpoint) THEN
        bAlarm24_Trip := TRUE;
    END_IF;
ELSE
    IF rVotedExitPyrometerTemperature < (rAlarm24_TripSetpoint - rAlarm24_DeadbandHysteresis) THEN
        bAlarm24_Trip := FALSE;
    END_IF;
END_IF;

(* Debounce confirmation timer *)
IF bAlarm24_Trip THEN
    tAlarm24_DebounceTimer := tAlarm24_DebounceTimer + tCycleScanDeltaT;
    IF tAlarm24_DebounceTimer >= T#1000MS THEN
        bAlarm24_Latched := TRUE;
        bSystemWarning := TRUE; (* Warning tier annunciation *)
    END_IF;
ELSE
    tAlarm24_DebounceTimer := T#0MS;
END_IF;

(* Operator reset logic *)
IF bResetFaultCmd AND NOT bAlarm24_Trip THEN
    bAlarm24_Latched := FALSE;
    bAlarm24_Ack := TRUE;
END_IF;

(* Step 6.2: Pack ISA-18.2 Active Alarms into 32-bit Telemetry Words *)
dwAlarmWord01 := 16#00000000;
IF bAlarm01_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000001; END_IF;
IF bAlarm02_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000002; END_IF;
IF bAlarm03_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000004; END_IF;
IF bAlarm04_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000008; END_IF;
IF bAlarm05_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000010; END_IF;
IF bAlarm06_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000020; END_IF;
IF bAlarm07_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000040; END_IF;
IF bAlarm08_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000080; END_IF;
IF bAlarm09_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000100; END_IF;
IF bAlarm10_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000200; END_IF;
IF bAlarm11_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000400; END_IF;
IF bAlarm12_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00000800; END_IF;
IF bAlarm13_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00001000; END_IF;
IF bAlarm14_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00002000; END_IF;
IF bAlarm15_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00004000; END_IF;
IF bAlarm16_Latched THEN dwAlarmWord01 := dwAlarmWord01 OR 16#00008000; END_IF;

dwAlarmWord02 := 16#00000000;
IF bAlarm17_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000001; END_IF;
IF bAlarm18_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000002; END_IF;
IF bAlarm19_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000004; END_IF;
IF bAlarm20_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000008; END_IF;
IF bAlarm21_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000010; END_IF;
IF bAlarm22_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000020; END_IF;
IF bAlarm23_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000040; END_IF;
IF bAlarm24_Latched THEN dwAlarmWord02 := dwAlarmWord02 OR 16#00000080; END_IF;

(* ======================================================================================================================== *)
(* === PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS === *)
(* ======================================================================================================================== *)
(*
   Safety Instrumented Functions (SIFs) under ISO 13849-1 Category 4 / PL e Architecture:
   Dual-Channel Redundant Input Pairs:
     - SIF 01: Master Emergency Stop Pushbuttons (bSafetyEmergencyStopChannelA, bSafetyEmergencyStopChannelB)
     - SIF 02: Tunnel Maintenance Enclosure Hood Switches (bSafetyHoodAccessSwitchChannelA, bSafetyHoodAccessSwitchChannelB)
     - SIF 03: Solder Pot Hardware Thermal Cutout Thermostats (bSafetySolderPotThermalCutoutChA, bSafetySolderPotThermalCutoutChB)
     - SIF 04: Exhaust Ventilation Duct Airflow Switches (bSafetyExhaustAirflowSwitchChA, bSafetyExhaustAirflowSwitchChB)
     - SIF 05: Ambient Area N2 Oxygen Depletion Safety Monitors (bSafetyO2DepletionAreaMonitorChA, bSafetyO2DepletionAreaMonitorChB)
   Discrepancy Monitoring: Maximum allowable cross-channel divergence window = 50 ms.
   Fail-Safe Action: De-energizes dual safety master contactors, hardware heater drop, closes N2 infeed, engages STO.
*)

(* --- SIF 01: MASTER EMERGENCY STOP PUSHBUTTONS --- *)
IF (bSafetyEmergencyStopChannelA XOR bSafetyEmergencyStopChannelB) THEN
    tSafetyDiscrepancyTimer_1 := tSafetyDiscrepancyTimer_1 + tCycleScanDeltaT;
    IF tSafetyDiscrepancyTimer_1 >= tSafetyMaxDiscrepancyAllowed THEN
        bSafetyChannelFaultLatched_1 := TRUE; (* Category 4 channel discrepancy fault latched *)
    END_IF;
ELSE
    tSafetyDiscrepancyTimer_1 := T#0MS;
END_IF;

(* Reset discrepancy fault latch when both channels are verified healthy and closed *)
IF bResetFaultCmd AND bSafetyEmergencyStopChannelA AND bSafetyEmergencyStopChannelB THEN
    bSafetyChannelFaultLatched_1 := FALSE;
END_IF;

(* --- SIF 02: TUNNEL ENCLOSURE MAINTENANCE HOOD SWITCHES --- *)
IF (bSafetyHoodAccessSwitchChannelA XOR bSafetyHoodAccessSwitchChannelB) THEN
    tSafetyDiscrepancyTimer_2 := tSafetyDiscrepancyTimer_2 + tCycleScanDeltaT;
    IF tSafetyDiscrepancyTimer_2 >= tSafetyMaxDiscrepancyAllowed THEN
        bSafetyChannelFaultLatched_2 := TRUE; (* Category 4 channel discrepancy fault latched *)
    END_IF;
ELSE
    tSafetyDiscrepancyTimer_2 := T#0MS;
END_IF;

(* Reset discrepancy fault latch when both channels are verified healthy and closed *)
IF bResetFaultCmd AND bSafetyHoodAccessSwitchChannelA AND bSafetyHoodAccessSwitchChannelB THEN
    bSafetyChannelFaultLatched_2 := FALSE;
END_IF;

(* --- SIF 03: SOLDER POT HARDWARE INDEPENDENT THERMAL CUTOUT --- *)
IF (bSafetySolderPotThermalCutoutChA XOR bSafetySolderPotThermalCutoutChB) THEN
    tSafetyDiscrepancyTimer_3 := tSafetyDiscrepancyTimer_3 + tCycleScanDeltaT;
    IF tSafetyDiscrepancyTimer_3 >= tSafetyMaxDiscrepancyAllowed THEN
        bSafetyChannelFaultLatched_3 := TRUE; (* Category 4 channel discrepancy fault latched *)
    END_IF;
ELSE
    tSafetyDiscrepancyTimer_3 := T#0MS;
END_IF;

(* Reset discrepancy fault latch when both channels are verified healthy and closed *)
IF bResetFaultCmd AND bSafetySolderPotThermalCutoutChA AND bSafetySolderPotThermalCutoutChB THEN
    bSafetyChannelFaultLatched_3 := FALSE;
END_IF;

(* --- SIF 04: EXHAUST DUCT VENTILATION AIRFLOW DIFFERENTIAL SWITCHES --- *)
IF (bSafetyExhaustAirflowSwitchChA XOR bSafetyExhaustAirflowSwitchChB) THEN
    tSafetyDiscrepancyTimer_4 := tSafetyDiscrepancyTimer_4 + tCycleScanDeltaT;
    IF tSafetyDiscrepancyTimer_4 >= tSafetyMaxDiscrepancyAllowed THEN
        bSafetyChannelFaultLatched_4 := TRUE; (* Category 4 channel discrepancy fault latched *)
    END_IF;
ELSE
    tSafetyDiscrepancyTimer_4 := T#0MS;
END_IF;

(* Reset discrepancy fault latch when both channels are verified healthy and closed *)
IF bResetFaultCmd AND bSafetyExhaustAirflowSwitchChA AND bSafetyExhaustAirflowSwitchChB THEN
    bSafetyChannelFaultLatched_4 := FALSE;
END_IF;

(* --- SIF 05: AMBIENT FACTORY AREA N2 OXYGEN DEPLETION SAFETY MONITORS --- *)
IF (bSafetyO2DepletionAreaMonitorChA XOR bSafetyO2DepletionAreaMonitorChB) THEN
    tSafetyDiscrepancyTimer_5 := tSafetyDiscrepancyTimer_5 + tCycleScanDeltaT;
    IF tSafetyDiscrepancyTimer_5 >= tSafetyMaxDiscrepancyAllowed THEN
        bSafetyChannelFaultLatched_5 := TRUE; (* Category 4 channel discrepancy fault latched *)
    END_IF;
ELSE
    tSafetyDiscrepancyTimer_5 := T#0MS;
END_IF;

(* Reset discrepancy fault latch when both channels are verified healthy and closed *)
IF bResetFaultCmd AND bSafetyO2DepletionAreaMonitorChA AND bSafetyO2DepletionAreaMonitorChB THEN
    bSafetyChannelFaultLatched_5 := FALSE;
END_IF;

(* Step 7.2: Comprehensive Safety Circuit Interlock Evaluation *)
IF (NOT bSafetyEmergencyStopChannelA) OR (NOT bSafetyEmergencyStopChannelB) OR
   (NOT bSafetyHoodAccessSwitchChannelA) OR (NOT bSafetyHoodAccessSwitchChannelB) OR
   (NOT bSafetySolderPotThermalCutoutChA) OR (NOT bSafetySolderPotThermalCutoutChB) OR
   (NOT bSafetyExhaustAirflowSwitchChA) OR (NOT bSafetyExhaustAirflowSwitchChB) OR
   (NOT bSafetyO2DepletionAreaMonitorChA) OR (NOT bSafetyO2DepletionAreaMonitorChB) OR
   bSafetyChannelFaultLatched_1 OR bSafetyChannelFaultLatched_2 OR
   bSafetyChannelFaultLatched_3 OR bSafetyChannelFaultLatched_4 OR bSafetyChannelFaultLatched_5 THEN
    (* Fail-Safe De-Energization of Redundant Safety Actuators *)
    bSafetySystemCircuitHealthy       := FALSE;
    bSafetyMasterContactorA_Cmd       := FALSE;
    bSafetyMasterContactorB_Cmd       := FALSE;
    bSafetySolderHeatersDropContactor := FALSE;
    bSafetyN2EmergencyShutoffValve    := FALSE;
    bSafetyWavePumpsSafeTorqueOff     := TRUE;
    bSafetyConveyorSafeTorqueOff      := TRUE;
ELSE
    (* All Safety Channels Dual-Closed and Healthy *)
    bSafetySystemCircuitHealthy       := TRUE;
    bSafetyMasterContactorA_Cmd       := TRUE;
    bSafetyMasterContactorB_Cmd       := TRUE;
    bSafetySolderHeatersDropContactor := TRUE;
    bSafetyN2EmergencyShutoffValve    := TRUE;
    bSafetyWavePumpsSafeTorqueOff     := FALSE;
    bSafetyConveyorSafeTorqueOff      := FALSE;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 8: REAL-TIME STATISTICAL PROCESS CONTROL (SPC) & QUALITY METRICS === *)
(* ======================================================================================================================== *)
(*
   Online Cyber-Physical Quality Assurance & Statistical Process Control (SPC):
   Tracks 4 critical dual-wave soldering process variables over a rolling 50-batch window (N = 50 samples):
     1. Peak PCB Top-Side Pre-Wave Temperature [deg C] (Target = 112.5 C, LSL = 100.0 C, USL = 125.0 C)
     2. Solder Wave Molten Immersion Dwell Time [s] (Target = 3.50 s, LSL = 2.50 s, USL = 4.50 s)
     3. Wave Chamber Residual Oxygen Concentration [ppm] (Target = 25.0 ppm, LSL = 0.0 ppm, USL = 50.0 ppm)
     4. Flux Micro-Drop Deposition Density [ug/cm2] (Target = 1200 ug/cm2, LSL = 950 ug/cm2, USL = 1450 ug/cm2)
   Explicit Mathematical Formulations:
     - Sample Arithmetic Mean: mu = (1 / N) * sum_{i=1..N} (x_i)
     - Unbiased Sample Variance: S^2 = (1 / (N - 1)) * sum_{i=1..N} (x_i - mu)^2
     - Sample Standard Deviation: sigma = sqrt(S^2) via 6-iteration unrolled Newton-Raphson solver
     - Upper Capability Index: Cpu = (USL - mu) / (3 * sigma)
     - Lower Capability Index: Cpl = (mu - LSL) / (3 * sigma)
     - Minimum Process Capability Index: Cpk = MIN(Cpu, Cpl)
     - Overall Process Potential: Cp = (USL - LSL) / (6 * sigma)
*)

(* Step 8.1: Circular FIFO Buffer Insertion on PCB Outfeed Detection *)
IF bPCB_PresentOutfeedGate AND (NOT bPCB_InProcessActive) THEN
    (* Store current process outputs into circular FIFO buffers at pointer index *)
    aSPC_Buffer_PeakPCBTemp[nSPC_BufferWriteIndex]     := rVotedExitPyrometerTemperature;
    aSPC_Buffer_SolderDwellTime[nSPC_BufferWriteIndex] := rCalculatedSolderDwellTime;
    aSPC_Buffer_ResidualO2[nSPC_BufferWriteIndex]      := rVotedChamberResidualO2;
    aSPC_Buffer_FluxDeposition[nSPC_BufferWriteIndex]  := rFluxerDepositionDensityActual;

    (* Advance circular FIFO buffer pointer *)
    nSPC_BufferWriteIndex := nSPC_BufferWriteIndex + 1;
    IF nSPC_BufferWriteIndex > 50 THEN
        nSPC_BufferWriteIndex := 1;
    END_IF;

    IF nSPC_BufferSampleCount < 50 THEN
        nSPC_BufferSampleCount := nSPC_BufferSampleCount + 1;
    END_IF;
END_IF;

(* ==================================================================================================== *)
(* SPC METRIC 1: Peak PCB Top-Side Pre-Wave Temperature [deg C] *)
(* ==================================================================================================== *)
IF nSPC_BufferSampleCount >= 5 THEN
    (* Step 8.1.1: Unrolled sum across all 50 circular FIFO buffer elements *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[1];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[2];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[3];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[4];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[5];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[6];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[7];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[8];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[9];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[10];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[11];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[12];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[13];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[14];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[15];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[16];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[17];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[18];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[19];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[20];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[21];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[22];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[23];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[24];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[25];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[26];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[27];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[28];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[29];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[30];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[31];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[32];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[33];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[34];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[35];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[36];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[37];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[38];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[39];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[40];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[41];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[42];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[43];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[44];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[45];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[46];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[47];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[48];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[49];
    rTempSum := rTempSum + aSPC_Buffer_PeakPCBTemp[50];
    rSPC_Mean_PeakPCBTemp := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount);

    (* Step 8.1.2: Unrolled sum of squared deviations for sample variance S^2 *)
    rTempSum := 0.0;
    rTempDiff := aSPC_Buffer_PeakPCBTemp[1] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[2] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[3] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[4] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[5] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[6] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[7] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[8] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[9] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[10] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[11] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[12] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[13] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[14] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[15] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[16] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[17] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[18] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[19] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[20] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[21] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[22] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[23] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[24] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[25] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[26] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[27] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[28] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[29] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[30] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[31] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[32] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[33] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[34] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[35] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[36] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[37] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[38] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[39] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[40] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[41] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[42] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[43] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[44] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[45] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[46] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[47] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[48] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[49] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_PeakPCBTemp[50] - rSPC_Mean_PeakPCBTemp;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    IF nSPC_BufferSampleCount > 1 THEN
        rSPC_Variance_PeakPCBTemp := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount - 1);
    ELSE
        rSPC_Variance_PeakPCBTemp := 0.001;
    END_IF;

    (* Step 8.1.3: Newton-Raphson 6-iteration square root solver for standard deviation sigma *)
    IF rSPC_Variance_PeakPCBTemp > 0.00001 THEN
        rSPC_NR_Guess := rSPC_Variance_PeakPCBTemp * 0.5 + 0.1;
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_PeakPCBTemp / rSPC_NR_Guess)); (* Newton-Raphson iteration 1 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_PeakPCBTemp / rSPC_NR_Guess)); (* Newton-Raphson iteration 2 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_PeakPCBTemp / rSPC_NR_Guess)); (* Newton-Raphson iteration 3 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_PeakPCBTemp / rSPC_NR_Guess)); (* Newton-Raphson iteration 4 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_PeakPCBTemp / rSPC_NR_Guess)); (* Newton-Raphson iteration 5 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_PeakPCBTemp / rSPC_NR_Guess)); (* Newton-Raphson iteration 6 *)
        rSPC_StdDev_PeakPCBTemp := rSPC_NR_Guess;
    ELSE
        rSPC_StdDev_PeakPCBTemp := 0.001;
    END_IF;

    (* Step 8.1.4: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    IF rSPC_StdDev_PeakPCBTemp > 0.0001 THEN
        rTempDiff := (125.0 - rSPC_Mean_PeakPCBTemp) / (3.0 * rSPC_StdDev_PeakPCBTemp); (* Cpu *)
        rTempSum := (rSPC_Mean_PeakPCBTemp - 100.0) / (3.0 * rSPC_StdDev_PeakPCBTemp);  (* Cpl *)
        IF rTempDiff < rTempSum THEN
            rSPC_Cpk_PeakPCBTemp := rTempDiff; (* Cpk = MIN(Cpu, Cpl) *)
        ELSE
            rSPC_Cpk_PeakPCBTemp := rTempSum;
        END_IF;
    ELSE
        rSPC_Cpk_PeakPCBTemp := 1.67; (* Process centered and perfect *)
    END_IF;
ELSE
    rSPC_Mean_PeakPCBTemp := 112.5;
    rSPC_Variance_PeakPCBTemp := 0.01;
    rSPC_StdDev_PeakPCBTemp := 0.1;
    rSPC_Cpk_PeakPCBTemp := 1.33;
END_IF;

(* ==================================================================================================== *)
(* SPC METRIC 2: Molten Solder Immersion Dwell Time [s] *)
(* ==================================================================================================== *)
IF nSPC_BufferSampleCount >= 5 THEN
    (* Step 8.2.1: Unrolled sum across all 50 circular FIFO buffer elements *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[1];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[2];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[3];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[4];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[5];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[6];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[7];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[8];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[9];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[10];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[11];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[12];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[13];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[14];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[15];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[16];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[17];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[18];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[19];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[20];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[21];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[22];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[23];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[24];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[25];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[26];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[27];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[28];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[29];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[30];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[31];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[32];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[33];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[34];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[35];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[36];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[37];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[38];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[39];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[40];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[41];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[42];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[43];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[44];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[45];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[46];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[47];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[48];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[49];
    rTempSum := rTempSum + aSPC_Buffer_SolderDwellTime[50];
    rSPC_Mean_SolderDwellTime := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount);

    (* Step 8.2.2: Unrolled sum of squared deviations for sample variance S^2 *)
    rTempSum := 0.0;
    rTempDiff := aSPC_Buffer_SolderDwellTime[1] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[2] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[3] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[4] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[5] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[6] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[7] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[8] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[9] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[10] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[11] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[12] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[13] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[14] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[15] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[16] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[17] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[18] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[19] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[20] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[21] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[22] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[23] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[24] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[25] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[26] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[27] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[28] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[29] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[30] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[31] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[32] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[33] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[34] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[35] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[36] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[37] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[38] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[39] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[40] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[41] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[42] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[43] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[44] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[45] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[46] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[47] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[48] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[49] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_SolderDwellTime[50] - rSPC_Mean_SolderDwellTime;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    IF nSPC_BufferSampleCount > 1 THEN
        rSPC_Variance_SolderDwellTime := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount - 1);
    ELSE
        rSPC_Variance_SolderDwellTime := 0.001;
    END_IF;

    (* Step 8.2.3: Newton-Raphson 6-iteration square root solver for standard deviation sigma *)
    IF rSPC_Variance_SolderDwellTime > 0.00001 THEN
        rSPC_NR_Guess := rSPC_Variance_SolderDwellTime * 0.5 + 0.1;
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_SolderDwellTime / rSPC_NR_Guess)); (* Newton-Raphson iteration 1 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_SolderDwellTime / rSPC_NR_Guess)); (* Newton-Raphson iteration 2 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_SolderDwellTime / rSPC_NR_Guess)); (* Newton-Raphson iteration 3 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_SolderDwellTime / rSPC_NR_Guess)); (* Newton-Raphson iteration 4 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_SolderDwellTime / rSPC_NR_Guess)); (* Newton-Raphson iteration 5 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_SolderDwellTime / rSPC_NR_Guess)); (* Newton-Raphson iteration 6 *)
        rSPC_StdDev_SolderDwellTime := rSPC_NR_Guess;
    ELSE
        rSPC_StdDev_SolderDwellTime := 0.001;
    END_IF;

    (* Step 8.2.4: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    IF rSPC_StdDev_SolderDwellTime > 0.0001 THEN
        rTempDiff := (4.50 - rSPC_Mean_SolderDwellTime) / (3.0 * rSPC_StdDev_SolderDwellTime); (* Cpu *)
        rTempSum := (rSPC_Mean_SolderDwellTime - 2.50) / (3.0 * rSPC_StdDev_SolderDwellTime);  (* Cpl *)
        IF rTempDiff < rTempSum THEN
            rSPC_Cpk_SolderDwellTime := rTempDiff; (* Cpk = MIN(Cpu, Cpl) *)
        ELSE
            rSPC_Cpk_SolderDwellTime := rTempSum;
        END_IF;
    ELSE
        rSPC_Cpk_SolderDwellTime := 1.67; (* Process centered and perfect *)
    END_IF;
ELSE
    rSPC_Mean_SolderDwellTime := 3.50;
    rSPC_Variance_SolderDwellTime := 0.01;
    rSPC_StdDev_SolderDwellTime := 0.1;
    rSPC_Cpk_SolderDwellTime := 1.33;
END_IF;

(* ==================================================================================================== *)
(* SPC METRIC 3: Wave Chamber Residual Oxygen Concentration [ppm] *)
(* ==================================================================================================== *)
IF nSPC_BufferSampleCount >= 5 THEN
    (* Step 8.3.1: Unrolled sum across all 50 circular FIFO buffer elements *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[1];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[2];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[3];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[4];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[5];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[6];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[7];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[8];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[9];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[10];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[11];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[12];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[13];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[14];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[15];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[16];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[17];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[18];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[19];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[20];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[21];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[22];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[23];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[24];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[25];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[26];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[27];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[28];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[29];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[30];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[31];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[32];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[33];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[34];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[35];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[36];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[37];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[38];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[39];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[40];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[41];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[42];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[43];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[44];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[45];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[46];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[47];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[48];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[49];
    rTempSum := rTempSum + aSPC_Buffer_ResidualO2[50];
    rSPC_Mean_ResidualO2 := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount);

    (* Step 8.3.2: Unrolled sum of squared deviations for sample variance S^2 *)
    rTempSum := 0.0;
    rTempDiff := aSPC_Buffer_ResidualO2[1] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[2] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[3] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[4] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[5] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[6] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[7] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[8] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[9] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[10] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[11] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[12] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[13] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[14] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[15] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[16] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[17] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[18] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[19] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[20] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[21] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[22] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[23] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[24] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[25] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[26] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[27] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[28] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[29] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[30] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[31] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[32] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[33] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[34] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[35] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[36] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[37] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[38] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[39] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[40] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[41] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[42] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[43] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[44] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[45] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[46] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[47] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[48] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[49] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_ResidualO2[50] - rSPC_Mean_ResidualO2;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    IF nSPC_BufferSampleCount > 1 THEN
        rSPC_Variance_ResidualO2 := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount - 1);
    ELSE
        rSPC_Variance_ResidualO2 := 0.001;
    END_IF;

    (* Step 8.3.3: Newton-Raphson 6-iteration square root solver for standard deviation sigma *)
    IF rSPC_Variance_ResidualO2 > 0.00001 THEN
        rSPC_NR_Guess := rSPC_Variance_ResidualO2 * 0.5 + 0.1;
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_ResidualO2 / rSPC_NR_Guess)); (* Newton-Raphson iteration 1 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_ResidualO2 / rSPC_NR_Guess)); (* Newton-Raphson iteration 2 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_ResidualO2 / rSPC_NR_Guess)); (* Newton-Raphson iteration 3 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_ResidualO2 / rSPC_NR_Guess)); (* Newton-Raphson iteration 4 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_ResidualO2 / rSPC_NR_Guess)); (* Newton-Raphson iteration 5 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_ResidualO2 / rSPC_NR_Guess)); (* Newton-Raphson iteration 6 *)
        rSPC_StdDev_ResidualO2 := rSPC_NR_Guess;
    ELSE
        rSPC_StdDev_ResidualO2 := 0.001;
    END_IF;

    (* Step 8.3.4: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    IF rSPC_StdDev_ResidualO2 > 0.0001 THEN
        rTempDiff := (50.0 - rSPC_Mean_ResidualO2) / (3.0 * rSPC_StdDev_ResidualO2); (* Cpu *)
        rTempSum := (rSPC_Mean_ResidualO2 - 0.0) / (3.0 * rSPC_StdDev_ResidualO2);  (* Cpl *)
        IF rTempDiff < rTempSum THEN
            rSPC_Cpk_ResidualO2 := rTempDiff; (* Cpk = MIN(Cpu, Cpl) *)
        ELSE
            rSPC_Cpk_ResidualO2 := rTempSum;
        END_IF;
    ELSE
        rSPC_Cpk_ResidualO2 := 1.67; (* Process centered and perfect *)
    END_IF;
ELSE
    rSPC_Mean_ResidualO2 := 25.0;
    rSPC_Variance_ResidualO2 := 0.01;
    rSPC_StdDev_ResidualO2 := 0.1;
    rSPC_Cpk_ResidualO2 := 1.33;
END_IF;

(* ==================================================================================================== *)
(* SPC METRIC 4: Flux Micro-Drop Deposition Density [ug/cm2] *)
(* ==================================================================================================== *)
IF nSPC_BufferSampleCount >= 5 THEN
    (* Step 8.4.1: Unrolled sum across all 50 circular FIFO buffer elements *)
    rTempSum := 0.0;
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[1];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[2];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[3];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[4];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[5];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[6];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[7];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[8];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[9];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[10];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[11];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[12];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[13];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[14];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[15];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[16];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[17];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[18];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[19];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[20];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[21];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[22];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[23];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[24];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[25];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[26];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[27];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[28];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[29];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[30];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[31];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[32];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[33];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[34];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[35];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[36];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[37];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[38];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[39];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[40];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[41];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[42];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[43];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[44];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[45];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[46];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[47];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[48];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[49];
    rTempSum := rTempSum + aSPC_Buffer_FluxDeposition[50];
    rSPC_Mean_FluxDeposition := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount);

    (* Step 8.4.2: Unrolled sum of squared deviations for sample variance S^2 *)
    rTempSum := 0.0;
    rTempDiff := aSPC_Buffer_FluxDeposition[1] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[2] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[3] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[4] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[5] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[6] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[7] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[8] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[9] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[10] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[11] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[12] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[13] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[14] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[15] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[16] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[17] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[18] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[19] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[20] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[21] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[22] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[23] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[24] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[25] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[26] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[27] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[28] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[29] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[30] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[31] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[32] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[33] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[34] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[35] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[36] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[37] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[38] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[39] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[40] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[41] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[42] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[43] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[44] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[45] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[46] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[47] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[48] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[49] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    rTempDiff := aSPC_Buffer_FluxDeposition[50] - rSPC_Mean_FluxDeposition;
    rTempSum := rTempSum + (rTempDiff * rTempDiff);
    IF nSPC_BufferSampleCount > 1 THEN
        rSPC_Variance_FluxDeposition := rTempSum / INT_TO_REAL(nSPC_BufferSampleCount - 1);
    ELSE
        rSPC_Variance_FluxDeposition := 0.001;
    END_IF;

    (* Step 8.4.3: Newton-Raphson 6-iteration square root solver for standard deviation sigma *)
    IF rSPC_Variance_FluxDeposition > 0.00001 THEN
        rSPC_NR_Guess := rSPC_Variance_FluxDeposition * 0.5 + 0.1;
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_FluxDeposition / rSPC_NR_Guess)); (* Newton-Raphson iteration 1 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_FluxDeposition / rSPC_NR_Guess)); (* Newton-Raphson iteration 2 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_FluxDeposition / rSPC_NR_Guess)); (* Newton-Raphson iteration 3 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_FluxDeposition / rSPC_NR_Guess)); (* Newton-Raphson iteration 4 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_FluxDeposition / rSPC_NR_Guess)); (* Newton-Raphson iteration 5 *)
        rSPC_NR_Guess := 0.5 * (rSPC_NR_Guess + (rSPC_Variance_FluxDeposition / rSPC_NR_Guess)); (* Newton-Raphson iteration 6 *)
        rSPC_StdDev_FluxDeposition := rSPC_NR_Guess;
    ELSE
        rSPC_StdDev_FluxDeposition := 0.001;
    END_IF;

    (* Step 8.4.4: Process Capability Indices (Cp, Cpu, Cpl, Cpk) *)
    IF rSPC_StdDev_FluxDeposition > 0.0001 THEN
        rTempDiff := (1450.0 - rSPC_Mean_FluxDeposition) / (3.0 * rSPC_StdDev_FluxDeposition); (* Cpu *)
        rTempSum := (rSPC_Mean_FluxDeposition - 950.0) / (3.0 * rSPC_StdDev_FluxDeposition);  (* Cpl *)
        IF rTempDiff < rTempSum THEN
            rSPC_Cpk_FluxDeposition := rTempDiff; (* Cpk = MIN(Cpu, Cpl) *)
        ELSE
            rSPC_Cpk_FluxDeposition := rTempSum;
        END_IF;
    ELSE
        rSPC_Cpk_FluxDeposition := 1.67; (* Process centered and perfect *)
    END_IF;
ELSE
    rSPC_Mean_FluxDeposition := 1200.0;
    rSPC_Variance_FluxDeposition := 0.01;
    rSPC_StdDev_FluxDeposition := 0.1;
    rSPC_Cpk_FluxDeposition := 1.33;
END_IF;

(* ======================================================================================================================== *)
(* === PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS === *)
(* ======================================================================================================================== *)
(*
   Industrial Ethernet Fieldbus Gateway Register Mapping (PROFINET / EtherCAT / Modbus TCP):
   - dwStatusWord01: Master Machine Status, PackML State, and Operational Phase Flags
   - dwStatusWord02: Subsystem Enablers, Interlock Feedbacks, and Hardware Photocell Status
   - dwDiagnosticWord: 2oo3 TMR Triad Degradation Flags, Individual Sensor Channel Faults
*)

(* Step 9.1: Pack 32-bit Machine Status Word 1 (dwStatusWord01) *)
dwStatusWord01 := 16#00000000;
IF bSystemReady THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000001;
END_IF;
IF bSystemActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000002;
END_IF;
IF bSystemFaulted THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000004;
END_IF;
IF bSystemWarning THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000008;
END_IF;
IF bSafetySystemCircuitHealthy THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000010;
END_IF;
IF bSolderPotThermalReady THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000020;
END_IF;
IF bPreheatZonesThermalReady THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000040;
END_IF;
IF bN2OxygenBoundaryReady THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000080;
END_IF;
IF bDualWavePumpsRunningReady THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000100;
END_IF;
IF bPCB_InProcessActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000200;
END_IF;
IF bFluxSprayDischargeActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000400;
END_IF;
IF bSolderBarFeederAdvanceActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00000800;
END_IF;
IF bDrossSkimmerSweepActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00001000;
END_IF;
IF bFingerCleanerPumpActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00002000;
END_IF;
IF bFingerCleanerBrushesActive THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00004000;
END_IF;
IF bStartingPurgeComplete THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00008000;
END_IF;
IF bPCB_PresentInfeedGate THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00200000;
END_IF;
IF bPCB_PresentFluxerEntry THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00400000;
END_IF;
IF bPCB_PresentWaveEntry THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#00800000;
END_IF;
IF bPCB_PresentWaveExit THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#01000000;
END_IF;
IF bPCB_PresentOutfeedGate THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#02000000;
END_IF;
IF bSolderBarInFeedMagazinePresent THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#04000000;
END_IF;
IF bFluxerNozzleAtomizationAirOK THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#08000000;
END_IF;
IF bN2EmergencyExhaustVentOpenCmd THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#10000000;
END_IF;
IF (nPackML_StateCurrent = 6) THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#20000000;
END_IF;
IF (nPackML_StateCurrent = 4) THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#40000000;
END_IF;
IF (dintTotalPCBsProcessedCounter MOD 2 = 0) THEN
    dwStatusWord01 := dwStatusWord01 OR DWORD#16#80000000;
END_IF;
(* Pack 5-bit PackML State Index into bits 16..20 *)
dwStatusWord01 := dwStatusWord01 OR SHL(DINT_TO_DWORD(nPackML_StateCurrent AND 16#1F), 16);

(* Step 9.2: Pack 32-bit Subsystem & Hardware Status Word 2 (dwStatusWord02) *)
dwStatusWord02 := 16#00000000;
IF bEnableSystem THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000001;
END_IF;
IF bStartCycleCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000002;
END_IF;
IF bStopCycleCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000004;
END_IF;
IF bResetFaultCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000008;
END_IF;
IF bHoldCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000010;
END_IF;
IF bUnholdCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000020;
END_IF;
IF bSuspendCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000040;
END_IF;
IF bUnsuspendCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000080;
END_IF;
IF bAbortCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000100;
END_IF;
IF bClearCmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000200;
END_IF;
IF bSafetyMasterContactorA_Cmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000400;
END_IF;
IF bSafetyMasterContactorB_Cmd THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00000800;
END_IF;
IF bSafetySolderHeatersDropContactor THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00001000;
END_IF;
IF bSafetyN2EmergencyShutoffValve THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00002000;
END_IF;
IF NOT bSafetyWavePumpsSafeTorqueOff THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00004000;
END_IF;
IF NOT bSafetyConveyorSafeTorqueOff THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00008000;
END_IF;
IF bSafetyEmergencyStopChannelA THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00010000;
END_IF;
IF bSafetyEmergencyStopChannelB THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00020000;
END_IF;
IF bSafetyHoodAccessSwitchChannelA THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00040000;
END_IF;
IF bSafetyHoodAccessSwitchChannelB THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00080000;
END_IF;
IF bSafetySolderPotThermalCutoutChA THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00100000;
END_IF;
IF bSafetySolderPotThermalCutoutChB THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00200000;
END_IF;
IF bSafetyExhaustAirflowSwitchChA THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00400000;
END_IF;
IF bSafetyExhaustAirflowSwitchChB THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#00800000;
END_IF;
IF bSafetyO2DepletionAreaMonitorChA THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#01000000;
END_IF;
IF bSafetyO2DepletionAreaMonitorChB THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#02000000;
END_IF;
IF (rSPC_Cpk_PeakPCBTemp >= 1.33) THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#04000000;
END_IF;
IF (rSPC_Cpk_SolderDwellTime >= 1.33) THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#08000000;
END_IF;
IF (rSPC_Cpk_ResidualO2 >= 1.33) THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#10000000;
END_IF;
IF (rSPC_Cpk_FluxDeposition >= 1.33) THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#20000000;
END_IF;
IF (nSPC_BufferSampleCount >= 50) THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#40000000;
END_IF;
IF (tPackML_StateDwellTimer >= T#1S) THEN
    dwStatusWord02 := dwStatusWord02 OR DWORD#16#80000000;
END_IF;

(* Step 9.3: Pack 32-bit TMR Health & Diagnostics Register (dwDiagnosticWord) *)
dwDiagnosticWord := 16#00000000;
IF bTMR1_DegradedMode THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000001;
END_IF;
IF bTMR1_ChannelAFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000002;
END_IF;
IF bTMR1_ChannelBFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000004;
END_IF;
IF bTMR1_ChannelCFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000008;
END_IF;
IF bTMR2_DegradedMode THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000010;
END_IF;
IF bTMR2_ChannelAFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000020;
END_IF;
IF bTMR2_ChannelBFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000040;
END_IF;
IF bTMR2_ChannelCFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000080;
END_IF;
IF bTMR3_DegradedMode THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000100;
END_IF;
IF bTMR3_ChannelAFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000200;
END_IF;
IF bTMR3_ChannelBFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000400;
END_IF;
IF bTMR3_ChannelCFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00000800;
END_IF;
IF bTMR4_DegradedMode THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00001000;
END_IF;
IF bTMR4_ChannelAFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00002000;
END_IF;
IF bTMR4_ChannelBFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00004000;
END_IF;
IF bTMR4_ChannelCFault THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00008000;
END_IF;
IF bSafetyChannelFaultLatched_1 THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00010000;
END_IF;
IF bSafetyChannelFaultLatched_2 THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00020000;
END_IF;
IF bSafetyChannelFaultLatched_3 THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00040000;
END_IF;
IF bSafetyChannelFaultLatched_4 THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00080000;
END_IF;
IF bSafetyChannelFaultLatched_5 THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00100000;
END_IF;
IF bSolderPotTempChA_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00200000;
END_IF;
IF bSolderPotTempChB_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00400000;
END_IF;
IF bSolderPotTempChC_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#00800000;
END_IF;
IF bChamberO2_ChA_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#01000000;
END_IF;
IF bChamberO2_ChB_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#02000000;
END_IF;
IF bChamberO2_ChC_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#04000000;
END_IF;
IF bExitPyrometerChA_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#08000000;
END_IF;
IF bExitPyrometerChB_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#10000000;
END_IF;
IF bExitPyrometerChC_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#20000000;
END_IF;
IF bN2SupplyPressChA_HealthOK THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#40000000;
END_IF;
IF (nTMR1_ActiveHealthyChannels >= 2 AND nTMR2_ActiveHealthyChannels >= 2) THEN
    dwDiagnosticWord := dwDiagnosticWord OR DWORD#16#80000000;
END_IF;

END_FUNCTION_BLOCK